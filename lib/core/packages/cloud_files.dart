// The ONLY file that imports firebase_storage.
import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:mybase/core/result/result.dart';

/// Uploads files (photos, PDFs…) to the cloud and gives back a link.
abstract interface class CloudFiles {
  /// [cloudPath] like "users/abc/avatar.jpg". [onProgress] gets 0..1.
  Future<Result<String>> upload(
    String localPath,
    String cloudPath, {
    void Function(double progress)? onProgress,
  });
  Future<Result<void>> delete(String cloudPath);
}

class FirebaseCloudFiles implements CloudFiles {
  FirebaseCloudFiles([FirebaseStorage? storage])
    : _s = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _s;

  @override
  Future<Result<String>> upload(
    String localPath,
    String cloudPath, {
    void Function(double progress)? onProgress,
  }) => Result.guard(() async {
    final task = _s.ref(cloudPath).putFile(File(localPath));
    final sub =
        onProgress == null
            ? null
            : task.snapshotEvents.listen((e) {
              if (e.totalBytes > 0) {
                onProgress(e.bytesTransferred / e.totalBytes);
              }
            });
    final done = await task;
    await sub?.cancel();
    return done.ref.getDownloadURL();
  });

  @override
  Future<Result<void>> delete(String cloudPath) =>
      Result.guard(() => _s.ref(cloudPath).delete());
}
