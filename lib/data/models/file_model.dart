import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import '../../core/utils/file_utils.dart';

class FileModel {
  final String path;
  final String name;
  final DocumentType type;
  final int size;
  final DateTime lastModified;
  final Uint8List? bytes;

  FileModel({
    required this.path,
    required this.name,
    required this.type,
    required this.size,
    required this.lastModified,
    this.bytes,
  });

  factory FileModel.fromFileSystemEntity(FileSystemEntity entity) {
    final stat = entity.statSync();
    return FileModel(
      path: entity.path,
      name: p.basename(entity.path),
      type: FileUtils.getFileType(entity.path),
      size: stat.size,
      lastModified: stat.modified,
    );
  }
}
