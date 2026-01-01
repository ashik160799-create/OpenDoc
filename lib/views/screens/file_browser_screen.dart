import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../core/utils/file_utils.dart';
import '../../data/models/file_model.dart';
import 'pdf_viewer_screen.dart';
import 'image_viewer_screen.dart';

class FileBrowserScreen extends StatefulWidget {
  const FileBrowserScreen({super.key});

  @override
  State<FileBrowserScreen> createState() => _FileBrowserScreenState();
}

class _FileBrowserScreenState extends State<FileBrowserScreen> {
  Directory? _currentDir;
  List<FileSystemEntity> _entities = [];

  @override
  void initState() {
    super.initState();
    _initDir();
  }

  Future<void> _initDir() async {
    if (kIsWeb) return; // Web doesn't support directory browsing
    if (Platform.isAndroid) {
      // Start at external storage
      final dir = Directory('/storage/emulated/0/');
      if (await dir.exists()) {
        _navigateTo(dir);
      } else {
        final appDir = await getExternalStorageDirectory();
        if (appDir != null) _navigateTo(appDir);
      }
    } else {
      final dir = await getApplicationDocumentsDirectory();
      _navigateTo(dir);
    }
  }

  void _navigateTo(Directory dir) {
    setState(() {
      _currentDir = dir;
      try {
        _entities = dir.listSync()
          ..sort((a, b) {
            // Folders first
            if (a is Directory && b is File) return -1;
            if (a is File && b is Directory) return 1;
            return a.path.compareTo(b.path);
          });
      } catch (e) {
        _entities = [];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentDir?.path == '/storage/emulated/0' || _currentDir == null,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (_currentDir != null) {
          final parent = _currentDir!.parent;
          if (parent.path != _currentDir!.path && parent.path != '/') {
            _navigateTo(parent);
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _currentDir?.path.split(Platform.pathSeparator).last ?? 'Files',
          ),
          leading:
              (_currentDir?.path == '/storage/emulated/0' ||
                  _currentDir == null)
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    if (_currentDir != null) {
                      final parent = _currentDir!.parent;
                      _navigateTo(parent);
                    }
                  },
                ),
        ),
        body: kIsWeb
            ? const Center(
                child: Text(
                  "File browsing is not supported on Web. Use Dashboard to open files.",
                ),
              )
            : _currentDir == null
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: _entities.length,
                itemBuilder: (context, index) {
                  final entity = _entities[index];
                  final isDir = entity is Directory;
                  final name = p.basename(entity.path);

                  // Skip hidden
                  if (name.startsWith('.')) return const SizedBox.shrink();

                  return ListTile(
                    leading: Icon(
                      isDir
                          ? Icons.folder
                          : FileUtils.getFileIcon(
                              FileUtils.getFileType(entity.path),
                            ),
                      color: isDir
                          ? Colors.amber
                          : FileUtils.getFileColor(
                              FileUtils.getFileType(entity.path),
                            ),
                    ),
                    title: Text(name),
                    onTap: () {
                      if (isDir) {
                        _navigateTo(Directory(entity.path));
                      } else {
                        final type = FileUtils.getFileType(entity.path);
                        final fileModel = FileModel.fromFileSystemEntity(
                          entity,
                        );

                        if (type == DocumentType.pdf) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PdfViewerScreen(file: fileModel),
                            ),
                          );
                        } else if (type == DocumentType.image) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ImageViewerScreen(file: fileModel),
                            ),
                          );
                        } else {
                          // Try open file or show message
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Preview not available'),
                            ),
                          );
                        }
                      }
                    },
                  );
                },
              ),
      ),
    );
  }
}
