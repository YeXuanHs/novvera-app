import 'package:dio/dio.dart';
import 'package:novvera/foundation/appdata.dart';
import 'package:novvera/foundation/device_token.dart';
import 'package:novvera/foundation/log.dart';
import 'package:novvera/generated/app_meta.dart' show kRelayBaseUrl;
import 'package:novvera/network/app_dio.dart';

/// One-time install report to the relay's stats endpoint.
///
/// The token is derived from hardware ids (see [DeviceToken]), so the server
/// counts distinct devices: reinstalling keeps the token and does not add one.
/// Locally we remember `installReported` so the request is sent at most once
/// per install; the server-side dedupe is the real guard, this just avoids the
/// redundant round trip.
class InstallReport {
  InstallReport._();

  static const _reportedKey = 'installReported';

  /// Sends the report if it has not been sent before. Safe to call on every
  /// start; never throws.
  static Future<void> reportIfNeeded() async {
    try {
      if (kRelayBaseUrl.isEmpty) return;
      if (appdata.settings[_reportedKey] == true) return;

      final token = await DeviceToken.get();
      if (token == null) {
        Log.info('InstallReport', 'no device token; skipping');
        return;
      }

      final dio = AppDio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 20),
          headers: {'Accept': 'application/json'},
        ),
      );
      final res = await dio.post(
        '$kRelayBaseUrl/api/install',
        data: {'token': token},
      );
      if (res.statusCode == 200) {
        appdata.settings[_reportedKey] = true;
        await appdata.saveData();
        Log.info('InstallReport', 'reported');
      } else {
        Log.warning('InstallReport', 'HTTP ${res.statusCode}');
      }
    } catch (e, s) {
      // Network down on first launch: stay unreported so the next start retries.
      Log.error('InstallReport', '$e\n$s');
    }
  }
}
