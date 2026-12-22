// The ONLY file that imports image_picker and file_picker.
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

/// A file the user picked.
typedef PickedFile = ({String path, String name});

/// Picks photos, videos and files.
abstract interface class MediaPicker {
  /// A photo from the camera or gallery, made smaller.
  Future<PickedFile?> photo({
    bool camera = false,
    double maxSize = 1600,
    int quality = 80,
  });
  Future<List<PickedFile>> photos({double maxSize = 1600, int quality = 80});
  Future<PickedFile?> video({bool camera = false});
  Future<List<PickedFile>> files({
    bool multiple = true,
    List<String>? extensions,
  });
}

class DeviceMediaPicker implements MediaPicker {
  DeviceMediaPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  static PickedFile _of(XFile x) => (path: x.path, name: x.name);

  @override
  Future<PickedFile?> photo({
    bool camera = false,
    double maxSize = 1600,
    int quality = 80,
  }) async {
    final x = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: maxSize,
      maxHeight: maxSize,
      imageQuality: quality,
    );
    return x == null ? null : _of(x);
  }

  @override
  Future<List<PickedFile>> photos({
    double maxSize = 1600,
    int quality = 80,
  }) async =>
      (await _picker.pickMultiImage(
        maxWidth: maxSize,
        maxHeight: maxSize,
        imageQuality: quality,
      )).map(_of).toList();

  @override
  Future<PickedFile?> video({bool camera = false}) async {
    final x = await _picker.pickVideo(
      source: camera ? ImageSource.camera : ImageSource.gallery,
    );
    return x == null ? null : _of(x);
  }

  @override
  Future<List<PickedFile>> files({
    bool multiple = true,
    List<String>? extensions,
  }) async {
    final r = await FilePicker.pickFiles(
      allowMultiple: multiple,
      type: extensions == null ? FileType.any : FileType.custom,
      allowedExtensions: extensions,
    );
    return [
      for (final f in r?.files ?? const <PlatformFile>[])
        if (f.path != null) (path: f.path!, name: f.name),
    ];
  }
}
