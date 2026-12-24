import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PracticeImageStore {
  PracticeImageStore(this._directory);

  final Directory _directory;

  static Future<PracticeImageStore> open() async {
    final documents = await getApplicationDocumentsDirectory();
    return PracticeImageStore(
      Directory(p.join(documents.path, 'practice_images')),
    );
  }

  Future<String> copyFrom(String sourcePath) async {
    final file = await _fileFor(p.basename(sourcePath));
    await File(sourcePath).copy(file.path);
    return file.path;
  }

  Future<String> write(String name, Uint8List bytes) async {
    final file = await _fileFor(name);
    await file.writeAsBytes(bytes);
    return file.path;
  }

  Future<void> deleteAll(Iterable<String> paths) async {
    for (final path in paths) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  }

  Future<File> _fileFor(String name) async {
    await _directory.create(recursive: true);
    return File(p.join(_directory.path, name));
  }
}
