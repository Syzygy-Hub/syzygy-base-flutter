import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

/// Services' [SecureStoreAdapter] backed by the iOS Keychain and Android
/// Keystore.
class FlutterSecureStoreAdapter implements SecureStoreAdapter {
  const FlutterSecureStoreAdapter();

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}
