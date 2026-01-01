import 'dart:io';
import 'package:flutter/material.dart';
import '../../data/models/file_model.dart';

class TextViewerScreen extends StatefulWidget {
  final FileModel file;

  const TextViewerScreen({super.key, required this.file});

  @override
  State<TextViewerScreen> createState() => _TextViewerScreenState();
}

class _TextViewerScreenState extends State<TextViewerScreen> {
  String _content = '';
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFile();
  }

  Future<void> _loadFile() async {
    try {
      final file = File(widget.file.path);
      if (await file.exists()) {
        // Limit size or read stream for large files?
        // For simplicity, read as string (assuming not huge)
        // Check size
        final length = await file.length();
        if (length > 10 * 1024 * 1024) {
          // 10MB limit
          setState(() {
            _error = 'File too large to preview';
            _isLoading = false;
          });
          return;
        }

        final content = await file.readAsString();
        if (mounted) {
          setState(() {
            _content = content;
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _error = 'File not found';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error reading file: $e';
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
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Text(_content),
            ),
    );
  }
}
