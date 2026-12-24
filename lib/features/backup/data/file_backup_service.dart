import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../practice/data/practice_image_store.dart';
import 'backup_codec.dart';
import 'backup_repository.dart';

enum ExportResult { shared, saved, cancelled }

enum ImportResult { success, cancelled, error, versionMismatch }

class FileBackupService {
  FileBackupService(this._repository);

  static const _fileName = 'drub_backup.json';

  final BackupRepository _repository;

  Future<ExportResult> exportBackup() async {
    final backup = await _repository.build();
    final content = const JsonEncoder.withIndent('  ').convert(backup);
    return Platform.isLinux ? _saveAs(content) : _share(content);
  }

  Future<ExportResult> _saveAs(String content) async {
    final path = await FilePicker.platform.saveFile(fileName: _fileName);
    if (path == null) return ExportResult.cancelled;
    await File(path).writeAsString(content);
    return ExportResult.saved;
  }

  Future<ExportResult> _share(String content) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$_fileName');
    await file.writeAsString(content);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'Drub Backup',
    );
    return ExportResult.shared;
  }

  Future<ImportResult> importBackup() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (picked == null || picked.files.isEmpty) return ImportResult.cancelled;

    try {
      final raw = await File(picked.files.first.path!).readAsString();
      await _repository.restore(
        jsonDecode(raw) as Json,
        await PracticeImageStore.open(),
      );
      return ImportResult.success;
    } on UnsupportedBackupVersion {
      return ImportResult.versionMismatch;
    } catch (_) {
      return ImportResult.error;
    }
  }
}
