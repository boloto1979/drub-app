import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:googleapis/drive/v3.dart' show DriveApi;
import 'package:http/http.dart' as http;

import 'google_backup_config.dart';

abstract interface class GoogleAuth {
  Future<String?> connect();

  Future<http.Client?> clientFor(String email, {bool renew = false});

  Future<void> signOut();
}

class GoogleSignInAuth implements GoogleAuth {
  static const _scopes = [DriveApi.driveAppdataScope];

  Future<void>? _ready;
  String? _token;

  @override
  Future<String?> connect() async {
    await _initialize();
    try {
      final account =
          await GoogleSignIn.instance.authenticate(scopeHint: _scopes);
      final client = account.authorizationClient;
      final authorized = await client.authorizationForScopes(_scopes) ??
          await client.authorizeScopes(_scopes);
      _token = authorized.accessToken;
      return account.email;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  @override
  Future<http.Client?> clientFor(String email, {bool renew = false}) async {
    await _initialize();
    final platform = GoogleSignInPlatform.instance;
    final expired = _token;
    if (renew && expired != null) {
      await platform.clearAuthorizationToken(
        ClearAuthorizationTokenParams(accessToken: expired),
      );
    }
    final authorized = await platform.clientAuthorizationTokensForScopes(
      ClientAuthorizationTokensForScopesParameters(
        request: AuthorizationRequestDetails(
          scopes: _scopes,
          userId: null,
          email: email,
          promptIfUnauthorized: false,
        ),
      ),
    );
    _token = authorized?.accessToken;
    return authorized == null ? null : _BearerClient(authorized.accessToken);
  }

  @override
  Future<void> signOut() async {
    await _initialize();
    _token = null;
    await GoogleSignIn.instance.signOut();
  }

  Future<void> _initialize() async {
    try {
      await (_ready ??= GoogleSignIn.instance.initialize(
        clientId: _orNull(GoogleBackupConfig.iosClientId),
        serverClientId: _orNull(GoogleBackupConfig.serverClientId),
      ));
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  static String? _orNull(String value) => value.isEmpty ? null : value;
}

class _BearerClient extends http.BaseClient {
  _BearerClient(this._token);

  final String _token;
  final _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _inner.send(request..headers['Authorization'] = 'Bearer $_token');

  @override
  void close() => _inner.close();
}
