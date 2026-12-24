import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class GoogleBackupPreferences {
  GoogleBackupPreferences(this._prefs);

  static const _emailKey = 'google_backup_email';
  static const _lastBackupKey = 'google_backup_last';
  static const _automaticKey = 'google_backup_automatic';
  static const _pendingKey = 'google_backup_pending';
  static const _deviceKey = 'google_backup_device';

  final SharedPreferences _prefs;

  String? get email => _prefs.getString(_emailKey);

  bool get automatic => _prefs.getBool(_automaticKey) ?? true;

  bool get pending => _prefs.getBool(_pendingKey) ?? true;

  DateTime? get lastBackupAt {
    final saved = _prefs.getInt(_lastBackupKey);
    return saved == null ? null : DateTime.fromMillisecondsSinceEpoch(saved);
  }

  Future<String> deviceId() async {
    final saved = _prefs.getString(_deviceKey);
    if (saved != null) return saved;
    final random = Random.secure();
    final created = [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    await _prefs.setString(_deviceKey, created);
    return created;
  }

  Future<void> connect(String email) async {
    if (email != this.email) await _prefs.remove(_lastBackupKey);
    await _prefs.setString(_emailKey, email);
  }

  Future<void> disconnect() async {
    await _prefs.remove(_emailKey);
    await _prefs.remove(_lastBackupKey);
    await _prefs.remove(_automaticKey);
  }

  Future<void> setAutomatic(bool value) =>
      _prefs.setBool(_automaticKey, value);

  Future<void> setPending(bool value) => _prefs.setBool(_pendingKey, value);

  Future<void> setLastBackupAt(DateTime value) =>
      _prefs.setInt(_lastBackupKey, value.millisecondsSinceEpoch);
}
