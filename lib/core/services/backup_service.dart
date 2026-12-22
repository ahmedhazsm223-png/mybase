import 'dart:convert';
import 'dart:io';

import 'package:mybase/core/di/services.dart';
import 'package:mybase/core/packages/app_paths.dart';
import 'package:mybase/core/packages/cloud_database.dart';
import 'package:mybase/core/packages/share.dart';
import 'package:mybase/core/result/result.dart';

/// Saves app data as a JSON file (share it / restore from it), or in the
/// cloud for a signed-in user. Any app can use it: you give the data as a
/// Map and get a Map back.
///
/// ```dart
/// final backup = BackupService(appName: 'shop', version: 2);
/// await backup.shareFile({'cart': cart.toJson()});
/// final r = await backup.restoreFromPickedFile();
/// ```
class BackupService {
  BackupService({required this.appName, this.version = 1, CloudDatabase? cloud})
    : _cloud = cloud;

  final String appName;

  /// Bump when your data shape changes; [restore] gives it back to you.
  final int version;
  final CloudDatabase? _cloud;

  Map<String, dynamic> _wrap(Map<String, dynamic> data) => {
    'app': appName,
    'version': version,
    'createdAt': DateTime.now().toIso8601String(),
    'data': data,
  };

  /// Checks the file is a backup of this app; returns its data.
  Result<({int version, Map<String, dynamic> data})> _unwrap(Object? json) {
    if (json is! Map || json['app'] != appName || json['data'] is! Map) {
      return const Err(Failure('This is not a backup of this app.'));
    }
    return Ok((
      version: (json['version'] as num?)?.toInt() ?? 1,
      data: Map<String, dynamic>.from(json['data'] as Map),
    ));
  }

  /// Writes the backup file and returns its path.
  Future<Result<String>> saveFile(Map<String, dynamic> data) =>
      Result.guard(() async {
        final dir = await AppPaths.folder('backups');
        final stamp = DateTime.now()
            .toIso8601String()
            .substring(0, 19)
            .replaceAll(':', '-');
        final f = File('${dir.path}/${appName}_backup_$stamp.json');
        await f.writeAsString(jsonEncode(_wrap(data)));
        return f.path;
      });

  /// Saves, then opens the share menu (Drive, WhatsApp to self, email…).
  Future<Result<void>> shareFile(Map<String, dynamic> data) async {
    final r = await saveFile(data);
    return r.when(
      ok: (path) => Result.guard(() => AppShare.files([path])),
      err: Err.new,
    );
  }

  Future<Result<({int version, Map<String, dynamic> data})>> restoreFromFile(
    String path,
  ) async {
    try {
      return _unwrap(jsonDecode(await File(path).readAsString()));
    } catch (e) {
      return Err(Failure('The backup file could not be read.', error: e));
    }
  }

  /// Lets the user pick a .json backup, then reads it.
  Future<Result<({int version, Map<String, dynamic> data})>>
  restoreFromPickedFile() async {
    final files = await Services.picker.files(
      multiple: false,
      extensions: ['json'],
    );
    if (files.isEmpty) return const Err(Failure('No file picked.'));
    return restoreFromFile(files.first.path);
  }

  /// Cloud backup in "backups/{userId}". Needs Firebase and a signed-in user.
  Future<Result<void>> saveToCloud(String userId, Map<String, dynamic> data) {
    final cloud = _cloud;
    if (cloud == null) {
      return Future.value(const Err(Failure('Cloud is not set up.')));
    }
    return cloud.set('backups', userId, {
      ..._wrap(data),
      'savedAt': cloud.serverTime,
    });
  }

  Future<Result<({int version, Map<String, dynamic> data})>> restoreFromCloud(
    String userId,
  ) async {
    final cloud = _cloud;
    if (cloud == null) return const Err(Failure('Cloud is not set up.'));
    final r = await cloud.get('backups', userId);
    return r.when(
      ok:
          (doc) =>
              doc == null
                  ? const Err(Failure('No cloud backup yet.'))
                  : _unwrap(doc.data),
      err: Err.new,
    );
  }
}
