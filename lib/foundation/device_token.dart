import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:novvera/foundation/log.dart';

/// Device-level install identity.
///
/// The stats server dedupes on this token, so the counter means "distinct
/// devices" rather than "distinct requests". That only holds if the token is
/// stable across reinstalls, which is why it is derived from hardware
/// identifiers rather than stored locally (an appdata file would be wiped on
/// reinstall and a fresh token would inflate the count).
///
/// Recipe: SHA-256(`<salt>|<platform>|<hardware id>`) -> hex.
/// The salt is baked into the binary and keeps tokens from being forged from
/// bare device ids by a third party.
class DeviceToken {
  DeviceToken._();

  static const _channel = MethodChannel('novvera/method_channel');

  /// App-specific salt; changing it resets every device's token (and therefore
  /// the server's counter), so treat it as permanent.
  static const _salt = 'novvera-device-token-v1';

  static String? _cached;

  /// Returns the stable device token, or null if the hardware id is unknown.
  static Future<String?> get() async {
    if (_cached != null) return _cached;
    try {
      final id = await _channel.invokeMethod<String>('getDeviceId');
      final normalized = (id ?? '').trim();
      if (normalized.isEmpty) return null;
      final platform = _platformKey();
      final digest = sha256.convert(
        utf8.encode('$_salt|$platform|$normalized'),
      );
      _cached = digest.toString();
      return _cached;
    } catch (e, s) {
      Log.error('DeviceToken', '$e\n$s');
      return null;
    }
  }

  static String _platformKey() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isWindows) return 'windows';
    if (Platform.isLinux) return 'linux';
    if (Platform.isMacOS) return 'macos';
    return 'unknown';
  }
}
