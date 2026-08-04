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
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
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

  @override
  void initState() {
    super.initState();
    // 启动时从本地存储加载计算历史（Web 端 = LocalStorage）
    HistoryService.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomePage(onNavigate: (index) => setState(() => _currentIndex = index)),
          const ConvertPage(),
          const ThicknessPage(),
          const PipePage(),
          const HistoryPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz),
            label: '换算',
          ),
          NavigationDestination(
            icon: Icon(Icons.straighten),
            label: '壁厚',
          ),
          NavigationDestination(
            icon: Icon(Icons.water_drop_outlined),
            selectedIcon: Icon(Icons.water_drop),
            label: '管道',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: '历史',
          ),
        ],
      ),
    );
  }
}
