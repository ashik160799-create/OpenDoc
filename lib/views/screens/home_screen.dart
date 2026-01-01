import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:animations/animations.dart';
import '../../core/services/intent_service.dart';
import '../../core/utils/file_utils.dart';
import '../../data/models/file_model.dart';
import 'dashboard_screen.dart';
import 'file_browser_screen.dart';
import 'pdf_viewer_screen.dart';
import 'image_viewer_screen.dart';
import 'text_viewer_screen.dart';
import 'zip_viewer_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  final IntentService _intentService = IntentService();

  final List<Widget> _screens = [
    const DashboardScreen(),
    const FileBrowserScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _intentService.init(context, _onFileOpened);
  }

  @override
  void dispose() {
    _intentService.dispose();
    super.dispose();
  }

  void _onFileOpened(String path, DocumentType type) {
    if (!mounted) return;

    final fileModel = FileModel(
      path: path,
      name: FileUtils.getFileName(path),
      type: type,
      size: 0,
      lastModified: DateTime.now(),
    );

    if (type == DocumentType.pdf) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PdfViewerScreen(file: fileModel)),
      );
    } else if (type == DocumentType.image) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ImageViewerScreen(file: fileModel)),
      );
    } else if (type == DocumentType.text) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TextViewerScreen(file: fileModel)),
      );
    } else if (type == DocumentType.zip) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ZipViewerScreen(file: fileModel)),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Opened ${type.name} file')));
      // Future: Office file handling via external app or preview
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primaryAnimation, secondaryAnimation) {
          return FadeThroughTransition(
            animation: primaryAnimation,
            secondaryAnimation: secondaryAnimation,
            child: child,
          );
        },
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_open_outlined),
            selectedIcon: Icon(Icons.folder_open),
            label: 'Files',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
