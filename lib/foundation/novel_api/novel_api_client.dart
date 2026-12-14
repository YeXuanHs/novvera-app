import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:novvera/foundation/log.dart';
import 'package:novvera/generated/app_meta.dart' show kRelayBaseUrl;
import 'package:novvera/network/app_dio.dart';

/// Novel backend client — relay edition.
///
/// This build performs **no upstream scraping itself**. Every source call is a
/// plain HTTP request to the relay (`/api?source=&action=&...`), which owns the
/// per-site logic: CF challenges, wenku8's v2 envelope, huanmeng's HTML
/// parsing, cover resolution, caching.
///
/// The app-facing shape is unchanged — `get(source, path, query)` — because
/// `builtin_sources.dart` and the rest of the UI depend on the same path
/// vocabulary (the client-side variant of this repo, maintained separately,
/// keeps the local implementation behind this identical interface).
class NovelApiClient {
  NovelApiClient._();

  static final NovelApiClient instance = NovelApiClient._();

  /// Rank type default per source. The relay takes `type` from the query, so
  /// the defaults the local clients used to apply live here now.
  static const _defaultRankType = {
    'wenku8': 'allvisit',
    'linovelib': 'monthvisit',
    'huanmeng': 'top',
  };

  Dio? _dio;

  Dio get _http {
    return _dio ??= AppDio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 180),
        headers: {'Accept': 'application/json'},
      ),
    );
  }

  /// No local bootstrap any more: the relay holds the sessions.
  Future<void> init() async {}

  Future<bool> healthCheck() async {
    try {
      final res = await _http.get(
        _endpoint({'action': 'ping'}),
      );
      final body = _unwrap(res.data);
      return body['pong'] == true;
    } catch (e) {
      Log.warning('NovelApi', 'health check failed: $e');
      return false;
    }
  }

  /// Kept for API compatibility. Accounts are managed server-side now, so this
  /// only verifies the relay is reachable.
  Future<void> ensureAccount() async {
    await healthCheck();
  }

  /// Translate a client path into a relay `action` + query, then call it.
  ///
  /// Path vocabulary (unchanged from the local implementation):
  ///   /meta/home | /home          -> home
  ///   /meta/rank-types            -> rank
  ///   /search                     -> search
  ///   /books/{aid}                -> detail
  ///   /books/{aid}/catalog        -> catalog
  ///   /books/{aid}/chapters/{v}/{c} -> chapter
  Future<Map<String, dynamic>> get(
    String source,
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final q = query ?? const {};

    String action;
    final params = <String, String>{'source': source};

    if (path == '/meta/home' || path == '/home') {
      action = 'home';
    } else if (path == '/meta/rank-types') {
      action = 'rank';
      params['type'] =
          (q['type'] ?? _defaultRankType[source] ?? 'allvisit').toString();
      params['page'] = '${int.tryParse('${q['page'] ?? 1}') ?? 1}';
    } else if (path == '/search') {
      action = 'search';
      params['key'] = (q['keyword'] ?? '').toString();
      params['type'] = (q['type'] ?? 'articlename').toString();
      params['page'] = '${int.tryParse('${q['page'] ?? 1}') ?? 1}';
    } else {
      final book = RegExp(r'^/books/([^/]+)$').firstMatch(path);
      final catalog = RegExp(r'^/books/([^/]+)/catalog$').firstMatch(path);
      final chap =
          RegExp(r'^/books/([^/]+)/chapters/(\d+)/(\d+)$').firstMatch(path);
      if (book != null) {
        action = 'detail';
        params['aid'] = book.group(1)!;
      } else if (catalog != null) {
        action = 'catalog';
        params['aid'] = catalog.group(1)!;
      } else if (chap != null) {
        action = 'chapter';
        params['aid'] = chap.group(1)!;
        params['vol'] = chap.group(2)!;
        params['chap'] = chap.group(3)!;
      } else {
        throw Exception('Unknown path: $path');
      }
    }

    params['action'] = action;
    try {
      final res = await _http.get(_endpoint(params));
      return _unwrap(res.data);
    } catch (e, s) {
      Log.error('NovelApi', '$source$path\n$e\n$s');
      rethrow;
    }
  }

  /// Builds `{relay}/api?...`. Throws when no relay is configured: this build
  /// has no local fallback by design, so a missing endpoint is a hard error
  /// rather than a silent return to on-device scraping.
  String _endpoint(Map<String, String> params) {
    if (kRelayBaseUrl.isEmpty) {
      throw StateError(
        'relay 未配置：这个版本通过中继服务获取数据，'
        '请在 publish/version.json 里设置 "relay" 后重新构建。',
      );
    }
    final base = kRelayBaseUrl.endsWith('/')
        ? kRelayBaseUrl.substring(0, kRelayBaseUrl.length - 1)
        : kRelayBaseUrl;
    return '$base/api?${Uri(queryParameters: params).query}';
  }

  /// Relay wraps payloads as `{ok: true, data: ...}`.
  Map<String, dynamic> _unwrap(dynamic raw) {
    final body = raw is String
        ? (jsonDecode(raw) as Map).cast<String, dynamic>()
        : (raw as Map).cast<String, dynamic>();
    if (body['ok'] == false) {
      final code = body['code'] ?? 'ERROR';
      final msg = body['error'] ?? '请求失败';
      throw Exception('$code: $msg');
    }
    final data = body['data'];
    if (data is Map) return data.cast<String, dynamic>();
    if (data is List) return {'items': data};
    return <String, dynamic>{};
  }
}
