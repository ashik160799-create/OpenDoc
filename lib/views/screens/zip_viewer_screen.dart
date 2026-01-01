import 'dart:io';
import 'package:flutter/material.dart';
import 'package:archive/archive_io.dart';
import '../../data/models/file_model.dart';

class ZipViewerScreen extends StatefulWidget {
  final FileModel file;

  const ZipViewerScreen({super.key, required this.file});

  @override
  State<ZipViewerScreen> createState() => _ZipViewerScreenState();
}

class _ZipViewerScreenState extends State<ZipViewerScreen> {
  List<String> _entries = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadZip();
  }

  Future<void> _loadZip() async {
    // Run in isolate or simple async if small.
    // Decoding zip can be heavy.
    try {
      final file = File(widget.file.path);
      if (!await file.exists()) {
        setState(() {
          _error = 'File not found';
          _isLoading = false;
        });
        return;
      }

      // Use inputStream to avoid reading whole file to memory if possible
      final inputStream = InputFileStream(widget.file.path);
      final archive = ZipDecoder().decodeBuffer(inputStream);

      final fileNames = archive.files.map((e) => e.name).toList();

      if (mounted) {
        setState(() {
          _entries = fileNames;
          _isLoading = false;
        });
      }

      await inputStream.close();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error reading zip: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.file.name)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : ListView.builder(
              itemCount: _entries.length,
              itemBuilder: (context, index) {
                final entry = _entries[index];
                final isDir = entry.endsWith('/');
                return ListTile(
                  leading: Icon(isDir ? Icons.folder : Icons.insert_drive_file),
                  title: Text(entry),
                );
              },
            ),
    );
  }
}
