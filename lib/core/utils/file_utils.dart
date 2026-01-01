import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

enum DocumentType { pdf, image, text, doc, xls, ppt, zip, other }

class FileUtils {
  static DocumentType getFileType(String path) {
    final extension = p.extension(path).toLowerCase();

    switch (extension) {
      case '.pdf':
        return DocumentType.pdf;
      case '.jpg':
      case '.jpeg':
      case '.png':
      case '.webp':
      case '.bmp':
        return DocumentType.image;
      case '.txt':
      case '.log':
      case '.xml':
      case '.json':
        return DocumentType.text;
      case '.doc':
      case '.docx':
        return DocumentType.doc;
      case '.xls':
      case '.xlsx':
        return DocumentType.xls;
      case '.ppt':
      case '.pptx':
        return DocumentType.ppt;
      case '.zip':
        return DocumentType.zip;
      default:
        return DocumentType.other;
    }
  }

  static String getFileName(String path) {
    return p.basename(path);
  }

  static IconData getFileIcon(DocumentType type) {
    switch (type) {
      case DocumentType.pdf:
        return Icons.picture_as_pdf;
      case DocumentType.image:
        return Icons.image;
      case DocumentType.text:
        return Icons.description;
      case DocumentType.doc:
        return Icons.article;
      case DocumentType.xls:
        return Icons.table_chart;
      case DocumentType.ppt:
        return Icons.slideshow;
      case DocumentType.zip:
        return Icons.inventory_2;
      case DocumentType.other:
        return Icons.insert_drive_file;
    }
  }

  static Color getFileColor(DocumentType type) {
    switch (type) {
      case DocumentType.pdf:
        return Colors.red;
      case DocumentType.image:
        return Colors.purple;
      case DocumentType.text:
        return Colors.blueGrey;
      case DocumentType.doc:
        return Colors.blue;
      case DocumentType.xls:
        return Colors.green;
      case DocumentType.ppt:
        return Colors.orange;
      case DocumentType.zip:
        return Colors.amber;
      case DocumentType.other:
        return Colors.grey;
    }
  }
}
