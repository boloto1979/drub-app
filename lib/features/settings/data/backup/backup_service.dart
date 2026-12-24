import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../practice/data/practice_image_store.dart';
import 'backup_codec.dart';
import 'backup_repository.dart';

enum ImportResult { success, cancelled, error, versionMismatch }

class BackupService {
  BackupService(this._repository);

  final BackupRepository _repository;

  Future<void> exportBackup() async {
    final backup = await _repository.build();
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/drub_backup.json');
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(backup),
    );

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'Drub Backup',
    );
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
