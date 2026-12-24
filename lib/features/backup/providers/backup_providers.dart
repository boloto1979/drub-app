import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/providers/isar_provider.dart';
import '../data/backup_repository.dart';
import '../data/file_backup_service.dart';

part 'backup_providers.g.dart';

@riverpod
Future<FileBackupService> fileBackupService(Ref ref) async {
  final isar = await ref.watch(isarProvider.future);
  return FileBackupService(BackupRepository(isar));
}
