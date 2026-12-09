import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Text shared to the app with "Share > SmartScam" from WhatsApp, Messages
/// and other Android apps (see MainActivity.kt).
class ShareReceiver {
  ShareReceiver._();

  static final instance = ShareReceiver._();

  static const _channel = MethodChannel('smart_scam_app/share');

  String? _pending;
  ValueChanged<String>? _listener;

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Reads text that launched the app and listens for more. Call once
  /// before `runApp`.
  Future<void> init() async {
    if (!isSupported) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'sharedText' && call.arguments is String) {
        _deliver(call.arguments as String);
      }
    });
    try {
      // Never hold up start-up waiting for the Android side.
      final text = await _channel
          .invokeMethod<String>('takeSharedText')
          .timeout(const Duration(seconds: 2), onTimeout: () => null);
      if (text != null) _deliver(text);
    } on PlatformException {
      // No shared text.
    } on MissingPluginException {
      // Not running in the Android app (e.g. tests).
    }
  }

  /// Whether shared text is waiting to be scanned.
  bool get hasPending => _pending != null;

  /// Sends shared text to [listener], including text that arrived before it
  /// started listening.
  void listen(ValueChanged<String> listener) {
    _listener = listener;
    final pending = _pending;
    _pending = null;
    if (pending != null) listener(pending);
  }

  void cancel(ValueChanged<String> listener) {
    if (_listener == listener) _listener = null;
  }

  void _deliver(String text) {
    if (text.trim().isEmpty) return;
    final listener = _listener;
    if (listener != null) {
      listener(text);
    } else {
      _pending = text;
    }
  }

  @visibleForTesting
  void debugReceive(String text) => _deliver(text);
}
