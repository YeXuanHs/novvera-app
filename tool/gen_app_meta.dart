// Generates lib/generated/app_meta.dart from publish/version.json.
//
// version.json is the single source of truth for the app version and the relay
// endpoint. Baking both into Dart at build time stops the About page, the
// updater and the shipped binary from disagreeing with each other.
//
// Run from the repo root:  dart run tool/gen_app_meta.dart
import 'dart:convert';
import 'dart:io';

void main() {
  final src = File('publish/version.json');
  if (!src.existsSync()) {
    stderr.writeln('missing ${src.path}');
    exit(1);
  }
  final meta = jsonDecode(src.readAsStringSync()) as Map<String, dynamic>;
  final version = (meta['version'] ?? '').toString().trim();
  final relay = (meta['relay'] ?? '').toString().trim();
  if (version.isEmpty) {
    stderr.writeln('version.json: missing "version"');
    exit(1);
  }

  final out = File('lib/generated/app_meta.dart');
  out.parent.createSync(recursive: true);
  out.writeAsStringSync('''
// GENERATED FILE — do not edit by hand.
// Source: publish/version.json (run tool/gen_app_meta.dart).

/// App version shown in About and compared against publish/version.json.
const String kAppVersion = '$version';

/// Relay endpoint (stats + relay). Empty means the feature is disabled.
const String kRelayBaseUrl = '$relay';
''');
  stdout.writeln('generated ${out.path} (version=$version, relay=${relay.isEmpty ? '<none>' : relay})');
}
