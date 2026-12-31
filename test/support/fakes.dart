import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

class FakeSecureStore implements SecureStoreAdapter {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Records requests instead of sending them.
class RecordingTransport implements HttpTransport {
  final requests = <NetworkRequest>[];

  @override
  Future<NetworkResponse> send(
    NetworkRequest request,
    Future<void> abort,
  ) async {
    requests.add(request);
    throw StateError('The skeleton must not send requests.');
  }

  @override
  void close() {}
}
