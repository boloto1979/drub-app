import 'dart:convert';
import 'dart:io';

import 'package:drub/features/backup/data/google/google_auth.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class FakeGoogleAuth implements GoogleAuth {
  FakeGoogleAuth(this.drive);

  final FakeDrive drive;
  String? account = 'tara@example.com';
  bool accessRevoked = false;
  bool signedOut = false;

  @override
  Future<String?> connect() async {
    accessRevoked = false;
    return account;
  }

  @override
  Future<http.Client?> clientFor(String email, {bool renew = false}) async {
    if (accessRevoked) return null;
    if (renew) drive.tokenExpired = false;
    return drive.client();
  }

  @override
  Future<void> signOut() async => signedOut = true;
}

class FakeDrive {
  final files = <String, String>{};
  final _order = <String>[];
  bool offline = false;
  bool tokenExpired = false;
  String? refusal;
  int uploads = 0;

  void put(String name, Map<String, dynamic> backup) {
    files[name] = jsonEncode(backup);
    _touch(name);
  }

  Map<String, dynamic> read(String name) =>
      jsonDecode(files[name]!) as Map<String, dynamic>;

  http.Client client() => MockClient((request) async {
        if (offline) throw const SocketException('offline');
        if (tokenExpired) return _error(401, 'authError');
        if (refusal != null) return _error(403, refusal!);
        final path = request.url.path;
        final query = request.url.queryParameters;
        if (path.startsWith('/upload/')) return _upload(request);
        if (query['alt'] == 'media') {
          return _json(files[path.split('/').last]!);
        }
        if (query['spaces'] != 'appDataFolder') return _error(400, 'space');
        final name = RegExp("name = '(.+)'").firstMatch(query['q'] ?? '')?[1];
        return _json(jsonEncode({
          'files': [
            for (final file in _order)
              if (name == null || file == name) {'id': file},
          ],
        }));
      });

  Future<http.Response> _upload(http.Request request) async {
    final parts = request.body.split(RegExp(r'\r?\n'));
    final json = parts.where((line) => line.startsWith('{')).toList();
    final metadata = jsonDecode(json.first) as Map<String, dynamic>;
    final media = parts
        .where((line) => line.isNotEmpty && !line.startsWith('-'))
        .last;
    final content = media.startsWith('{')
        ? media
        : utf8.decode(base64.decode(media));
    final updating = request.method == 'PATCH';
    if (!updating && metadata['parents'].toString() != '[appDataFolder]') {
      return _error(400, 'parent');
    }
    final name = updating
        ? request.url.path.split('/').last
        : metadata['name'] as String;
    files[name] = content;
    _touch(name);
    uploads++;
    return _json(jsonEncode({'id': name}));
  }

  void _touch(String name) => _order
    ..remove(name)
    ..insert(0, name);

  http.Response _json(String body) => http.Response.bytes(
        utf8.encode(body),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  http.Response _error(int status, String reason) => http.Response(
        jsonEncode({
          'error': {
            'code': status,
            'message': reason,
            'errors': [
              {'reason': reason, 'message': reason},
            ],
          },
        }),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
}
