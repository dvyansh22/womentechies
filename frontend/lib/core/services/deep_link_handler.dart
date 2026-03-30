import 'dart:async';

class DeepLinkHandler {
  StreamSubscription<Uri?>? _subscription;
  Uri? _lastHandledUri;

  void initialize({
    required Stream<Uri?> launchStream,
    required Future<void> Function(Uri uri) onUri,
  }) {
    _subscription?.cancel();
    _subscription = launchStream.listen((uri) async {
      if (uri == null) {
        return;
      }
      if (_lastHandledUri?.toString() == uri.toString()) {
        return;
      }

      _lastHandledUri = uri;
      await onUri(uri);
    });
  }

  bool isSosUri(Uri uri) {
    return uri.scheme == 'suraksha' && uri.host == 'sos';
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
  }
}
