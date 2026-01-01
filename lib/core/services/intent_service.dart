import 'dart:async';
import 'package:flutter/material.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import '../utils/file_utils.dart';

class IntentService {
  StreamSubscription? _intentDataStreamSubscription;

  void init(
    BuildContext context,
    Function(String path, DocumentType type) onFileOpened,
  ) {
    // For sharing or opening file while app is running in background
    _intentDataStreamSubscription = ReceiveSharingIntent.instance
        .getMediaStream()
        .listen(
          (List<SharedMediaFile> value) {
            if (value.isNotEmpty) {
              _handleFile(value.first.path, onFileOpened);
            }
          },
          onError: (err) {
            debugPrint("getMediaStream error: $err");
          },
        );

    // For sharing or opening file when app is closed
    ReceiveSharingIntent.instance.getInitialMedia().then((
      List<SharedMediaFile> value,
    ) {
      if (value.isNotEmpty) {
        _handleFile(value.first.path, onFileOpened);
      }
    });
  }

  void _handleFile(
    String path,
    Function(String path, DocumentType type) onFileOpened,
  ) {
    // Only handle if path is valid
    if (path.isNotEmpty) {
      // Determine file type
      final type = FileUtils.getFileType(path);
      onFileOpened(path, type);
    }
  }

  void dispose() {
    _intentDataStreamSubscription?.cancel();
  }
}
