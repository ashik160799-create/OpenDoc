import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/file_model.dart';
import '../../core/utils/file_utils.dart';

class FileRepository {
  Future<bool> requestPermission() async {
    if (kIsWeb) return true;

    if (Platform.isAndroid) {
      // Simple check for storage. For Android 11+ (SDK 30+), Manage External Storage might be needed for full access
      // But start with basic storage for now.
      if (await Permission.storage.request().isGranted) {
        return true;
      }
      if (await Permission.manageExternalStorage.request().isGranted) {
        return true;
      }
      // Android 13+ granular permissions could be added here
      return false;
    }

    if (Platform.isIOS || Platform.isMacOS) {
      // iOS usually doesn't need explicit storage permission for App Sandbox,
      // but if accessing outside, need interactions.
      return true;
    }

    return true;
  }

  Future<List<FileModel>> getAllFiles() async {
    if (kIsWeb) return [];

    List<FileModel> files = [];
    List<Directory> directories = [];

    try {
      if (Platform.isAndroid) {
        // Targeted scanning to avoid permission issues in /Android/Data
        final root = Directory('/storage/emulated/0/');
        if (root.existsSync()) {
          // Add common public directories
          List<String> commonPaths = [
            'Download',
            'Documents',
            'Pictures',
            'DCIM',
            'Music',
            'Movies',
          ];

          for (var path in commonPaths) {
            var dir = Directory('${root.path}$path');
            if (dir.existsSync()) {
              directories.add(dir);
            }
          }
          // Also add root for loose files
          directories.add(root);
        }
      } else if (Platform.isMacOS || Platform.isLinux || Platform.isWindows) {
        final dir = await getApplicationDocumentsDirectory();
        directories.add(dir);
        final downloadDir = await getDownloadsDirectory();
        if (downloadDir != null) directories.add(downloadDir);
      } else if (Platform.isIOS) {
        final dir = await getApplicationDocumentsDirectory();
        directories.add(dir);
      }

      for (var dir in directories) {
        await _scanDirectoryStream(dir, files);
      }
    } catch (e) {
      debugPrint("Error scanning files: $e");
    }

    return files;
  }

  Future<void> _scanDirectoryStream(
    Directory dir,
    List<FileModel> files,
  ) async {
    try {
      // Recursive true, but we need to handle errors per file which list() stream allows better
      var lister = dir.list(recursive: true, followLinks: false);

      await lister
          .listen(
            (entity) {
              if (entity is File) {
                if (FileUtils.getFileType(entity.path) != DocumentType.other) {
                  // Check for hidden files/folders in path
                  if (!entity.path
                      .split(Platform.pathSeparator)
                      .any((part) => part.startsWith('.') && part != '.')) {
                    files.add(FileModel.fromFileSystemEntity(entity));
                  }
                }
              }
            },
            onError: (e) {
              // Ignore scanning errors (permission denied etc)
            },
          )
          .asFuture();
    } catch (e) {
      // Ignore
    }
  }
}
