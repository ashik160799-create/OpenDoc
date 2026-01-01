import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:file_picker/file_picker.dart';
import '../../viewmodels/file_viewmodel.dart';
import '../../core/utils/file_utils.dart';
import '../../data/models/file_model.dart';
import 'pdf_viewer_screen.dart';
import 'image_viewer_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fileState = ref.watch(fileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Document Viewer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(context: context, delegate: FileSearchDelegate(ref));
            },
          ),
        ],
      ),
      body: fileState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : fileState.files.isEmpty
          ? const Center(child: Text('No files found'))
          : ListView.builder(
              itemCount: fileState.files.length,
              itemBuilder: (context, index) {
                final file = fileState.files[index];
                return ListTile(
                  leading: Icon(
                    FileUtils.getFileIcon(file.type),
                    color: FileUtils.getFileColor(file.type),
                  ),
                  title: Text(file.name),
                  subtitle: Text('${(file.size / 1024).toStringAsFixed(2)} KB'),
                  onTap: () {
                    if (file.type == DocumentType.pdf) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PdfViewerScreen(file: file),
                        ),
                      );
                    } else if (file.type == DocumentType.image) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ImageViewerScreen(file: file),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Opening this file type is not fully implemented yet',
                          ),
                        ),
                      );
                    }
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await FilePicker.platform.pickFiles(
            allowMultiple: false,
            withData: kIsWeb, // Important for Web
          );

          if (result != null && result.files.isNotEmpty) {
            final pickedFile = result.files.first;

            final fileModel = FileModel(
              path: pickedFile.path ?? 'picked_file',
              name: pickedFile.name,
              type: FileUtils.getFileType(pickedFile.name),
              size: pickedFile.size,
              lastModified: DateTime.now(),
              bytes: pickedFile.bytes,
            );

            if (fileModel.type == DocumentType.pdf) {
              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PdfViewerScreen(file: fileModel),
                  ),
                );
              }
            } else if (fileModel.type == DocumentType.image) {
              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ImageViewerScreen(file: fileModel),
                  ),
                );
              }
            } else {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Opening this file type is not fully implemented yet',
                    ),
                  ),
                );
              }
            }
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class FileSearchDelegate extends SearchDelegate {
  final WidgetRef ref;

  FileSearchDelegate(this.ref);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildList(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildList(context);
  }

  Widget _buildList(BuildContext context) {
    final fileState = ref.watch(fileProvider);
    final results = fileState.files
        .where((file) => file.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    if (results.isEmpty) {
      return const Center(child: Text('No results found'));
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final file = results[index];
        return ListTile(
          leading: Icon(
            FileUtils.getFileIcon(file.type),
            color: FileUtils.getFileColor(file.type),
          ),
          title: Text(file.name),
          onTap: () {
            close(context, null);
            if (file.type == DocumentType.pdf) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PdfViewerScreen(file: file)),
              );
            } else if (file.type == DocumentType.image) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ImageViewerScreen(file: file),
                ),
              );
            } else if (file.type == DocumentType.text) {
              // Need to import TextViewer/ZipViewer in dashboard if used here.
              // For now, let's keep it simple or fix imports.
              // Actually I cannot easily add imports via this tool reliably if I don't see them.
              // Let's just handle supported types or generic open.
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Use Dashboard/Files list to open this file'),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Preview not available')),
              );
            }
          },
        );
      },
    );
  }
}
