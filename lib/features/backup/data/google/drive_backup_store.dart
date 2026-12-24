import 'dart:convert';

import 'package:googleapis/drive/v3.dart';
import 'package:http/http.dart' as http;

import '../backup_codec.dart';

class DriveBackupStore {
  DriveBackupStore(http.Client client) : _files = DriveApi(client).files;

  static const _folder = 'appDataFolder';

  final FilesResource _files;

  Future<List<Json>> readNewestFirst() async {
    final found = await _files.list(
      spaces: _folder,
      orderBy: 'modifiedTime desc',
      $fields: 'files(id)',
    );
    return Future.wait([
      for (final file in found.files ?? <File>[]) _read(file.id!),
    ]);
  }

  Future<void> save(String name, Json backup) async {
    final bytes = utf8.encode(jsonEncode(backup));
    final media = Media(
      Stream.value(bytes),
      bytes.length,
      contentType: 'application/json',
    );
    final found = await _files.list(
      spaces: _folder,
      q: "name = '$name'",
      $fields: 'files(id)',
    );
    final existing = found.files?.firstOrNull?.id;
    if (existing == null) {
      await _files.create(
        File(name: name, parents: [_folder]),
        uploadMedia: media,
      );
    } else {
      await _files.update(File(), existing, uploadMedia: media);
    }
  }

  Future<Json> _read(String id) async {
    final media = await _files.get(
      id,
      downloadOptions: DownloadOptions.fullMedia,
    ) as Media;
    return jsonDecode(await utf8.decodeStream(media.stream)) as Json;
  }
}
