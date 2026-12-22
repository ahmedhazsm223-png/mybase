// The ONLY file that imports flutter_secure_storage.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secrets: tokens, PIN hashes, keys. Encrypted by the phone (Android
/// Keystore / iOS Keychain). Never put secrets in [KeyValueStorage].
abstract interface class SecureStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> deleteAll();
}

class FlutterSecureStore implements SecureStorage {
  const FlutterSecureStore([this._s = const FlutterSecureStorage()]);

  final FlutterSecureStorage _s;

  @override
  Future<String?> read(String key) => _s.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      _s.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _s.delete(key: key);
  @override
  Future<void> deleteAll() => _s.deleteAll();
}
