import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/file_model.dart';
import '../data/repositories/file_repository.dart';

class FileState {
  final bool isLoading;
  final List<FileModel> files;
  final String? errorMessage;

  FileState({this.isLoading = false, this.files = const [], this.errorMessage});
}

class FileNotifier extends Notifier<FileState> {
  late final FileRepository _repository;

  @override
  FileState build() {
    _repository = ref.read(fileRepositoryProvider);
    // Trigger load on build or separate init?
    // Better to start fresh.
    Future.microtask(() => loadFiles());
    return FileState();
  }

  Future<void> loadFiles() async {
    state = FileState(isLoading: true);
    final hasPermission = await _repository.requestPermission();
    if (!hasPermission) {
      state = FileState(errorMessage: "Permission denied", isLoading: false);
      return;
    }

    try {
      final files = await _repository.getAllFiles();
      state = FileState(files: files, isLoading: false);
    } catch (e) {
      state = FileState(errorMessage: e.toString(), isLoading: false);
    }
  }
}

final fileRepositoryProvider = Provider((ref) => FileRepository());

final fileProvider = NotifierProvider<FileNotifier, FileState>(
  FileNotifier.new,
);
