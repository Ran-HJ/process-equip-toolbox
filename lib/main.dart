import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'pages/convert_page.dart';
import 'pages/history_page.dart';
import 'pages/home_page.dart';
import 'pages/pipe_page.dart';
import 'pages/thickness_page.dart';
import 'services/history_service.dart';

void main() {
  runApp(const ProEquipToolboxApp());
}

/// 应用根组件：主题 + 主壳
class ProEquipToolboxApp extends StatelessWidget {
  const ProEquipToolboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '过控工程工具箱',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamilyFallback: const ['Toolbox Sans SC'],
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xffdce3ef)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.textMain,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const MainShell(),
    );
  }
}

/// 主壳：底部导航 + IndexedStack 页面栈
/// IndexedStack 保证切换 Tab 时各页状态不丢失
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Tab 索引常量（首页卡片跳转时用）
  static const int homeIndex = 0;
  static const int convertIndex = 1;
  static const int thicknessIndex = 2;
  static const int pipeIndex = 3;
  static const int historyIndex = 4;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  bool _english = false;
  final _pipeKey = GlobalKey<PipePageState>();

  void _select(int index) => setState(() => _currentIndex = index);

  void _openPipeTool(void Function(PipePageState) open) {
    _select(MainShell.pipeIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final page = _pipeKey.currentState;
      if (mounted && page != null && _currentIndex == MainShell.pipeIndex) {
        open(page);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // 启动时从本地存储加载计算历史（Web 端 = LocalStorage）
    HistoryService.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final shell = Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomePage(
            onNavigate: _select,
            onCoolingWater: () =>
                _openPipeTool((page) => page.openCoolingWater()),
            onPump: () => _openPipeTool((page) => page.openPump()),
            english: _english,
            onLanguage: () => setState(() => _english = !_english),
          ),
          const ConvertPage(),
          const ThicknessPage(),
          PipePage(key: _pipeKey),
          const HistoryPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        backgroundColor: Colors.white,
        height: 65,
        onDestinationSelected: _select,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: _english ? 'Home' : '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz),
            label: _english ? 'Units' : '换算',
          ),
          NavigationDestination(
            icon: Icon(Icons.straighten),
            label: _english ? 'Thickness' : '壁厚',
          ),
          NavigationDestination(
            icon: Icon(Icons.water_drop_outlined),
            selectedIcon: Icon(Icons.water_drop),
            label: _english ? 'Pipes' : '管道',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: _english ? 'History' : '历史',
          ),
        ],
      ),
    );
    return Title(
      title: _english ? 'Process Equip Toolbox' : '过控工程工具箱',
      color: AppColors.primary,
      child: shell,
    );
  }
}
