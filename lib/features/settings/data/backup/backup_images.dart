import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../practice/data/practice_image_store.dart';
import 'backup_codec.dart';

class BackupImages {
  BackupImages(this._store);

  final PracticeImageStore _store;
  final _restored = <String>[];

  static Future<Json?> encode(String? path) async {
    if (path == null) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    return {
      'name': p.basename(path),
      'data': base64Encode(await file.readAsBytes()),
    };
  }

  Future<String?> restore(Json goal) async {
    final image = goal['image'] as Json?;
    if (image == null) return _existingPath(goal['imagePath'] as String?);

    final extension = p.extension(p.basename(image['name'] as String));
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final path = await _store.write(
      'import_${stamp}_${_restored.length}$extension',
      base64Decode(image['data'] as String),
    );
    _restored.add(path);
    return path;
  }

  Future<void> undo() => _store.deleteAll(_restored);

  Future<String?> _existingPath(String? path) async =>
      path != null && await File(path).exists() ? path : null;
}
