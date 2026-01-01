import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../data/models/file_model.dart';

class PdfViewerScreen extends StatefulWidget {
  final FileModel file;

  const PdfViewerScreen({super.key, required this.file});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final PdfViewerController _pdfViewerController = PdfViewerController();
  Annotation? _selectedAnnotation;

  void _handleAnnotationSelected(Annotation annotation) {
    setState(() {
      _selectedAnnotation = annotation;
    });
  }

  void _handleAnnotationDeselected(Annotation annotation) {
    setState(() {
      _selectedAnnotation = null;
    });
  }

  Future<void> _deleteSelectedAnnotation() async {
    if (_selectedAnnotation != null) {
      _pdfViewerController.removeAnnotation(_selectedAnnotation!);

      // Save the changes locally if not on web
      // Note: saveDocument() returns the PDF bytes with changes
      final List<int> bytes = await _pdfViewerController.saveDocument();

      if (!kIsWeb) {
        try {
          final File file = File(widget.file.path);
          await file.writeAsBytes(bytes);
        } catch (e) {
          if (kDebugMode) {
            print('Error saving file: $e');
          }
        }
      }

      setState(() {
        _selectedAnnotation = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Annotation removed')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.file.name),
        actions: [
          if (_selectedAnnotation != null)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Remove Annotation',
              onPressed: _deleteSelectedAnnotation,
            ),
        ],
      ),
      body: (kIsWeb || widget.file.bytes != null) && widget.file.bytes != null
          ? SfPdfViewer.memory(
              widget.file.bytes!,
              controller: _pdfViewerController,
              onAnnotationSelected: (Annotation annotation) {
                _handleAnnotationSelected(annotation);
              },
              onAnnotationDeselected: (Annotation annotation) {
                _handleAnnotationDeselected(annotation);
              },
            )
          : SfPdfViewer.file(
              File(widget.file.path),
              controller: _pdfViewerController,
              onAnnotationSelected: (Annotation annotation) {
                _handleAnnotationSelected(annotation);
              },
              onAnnotationDeselected: (Annotation annotation) {
                _handleAnnotationDeselected(annotation);
              },
            ),
    );
  }
}
