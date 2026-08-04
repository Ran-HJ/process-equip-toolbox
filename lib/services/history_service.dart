import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 一条计算历史记录（PRD §3.5）
class HistoryEntry {
  /// 唯一 id（时间戳毫秒）
  final String id;

  /// 类型标签：换算 / 壁厚 / 管道
  final String type;

  /// 列表摘要（一行，如「100 kPa → 0.1 MPa」）
  final String summary;

  /// 完整计算书文本（复制/导出用，格式见 PRD §3.5）
  final String detail;

  /// 保存时间
  final DateTime time;

  const HistoryEntry({
    required this.id,
    required this.type,
    required this.summary,
    required this.detail,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'summary': summary,
        'detail': detail,
        'time': time.toIso8601String(),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        id: json['id'] as String,
        type: json['type'] as String,
        summary: json['summary'] as String,
        detail: json['detail'] as String,
        time: DateTime.parse(json['time'] as String),
      );

  /// 时间显示：MM-dd HH:mm
  String get timeLabel {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(time.month)}-${two(time.day)} ${two(time.hour)}:${two(time.minute)}';
  }
}

/// 计算历史存储服务（PRD §3.5）
///  - shared_preferences 存 JSON 数组（Web 端映射 LocalStorage，刷新不丢）
///  - 单例 + ChangeNotifier，页面监听自动刷新
class HistoryService extends ChangeNotifier {
  HistoryService._();

  static final HistoryService instance = HistoryService._();

  static const _storageKey = 'calc_history';

  /// 内存中的记录（新的在前）
  List<HistoryEntry> _entries = [];

  /// 全部记录（新的在前）
  List<HistoryEntry> get entries => List.unmodifiable(_entries);

  /// 最近 N 条（首页用）
  List<HistoryEntry> recent(int n) =>
      _entries.take(n).toList(growable: false);

  /// 从本地存储加载（App 启动时调用一次）
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _entries = list
          .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.time.compareTo(a.time));
      notifyListeners();
    } catch (_) {
      // 数据损坏则丢弃，不崩溃
      _entries = [];
    }
  }

  /// 新增一条（自动放最前）
  Future<void> add(HistoryEntry entry) async {
    _entries.insert(0, entry);
    notifyListeners();
    await _persist();
  }

  /// 删除一条
  Future<void> remove(String id) async {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  /// 清空全部
  Future<void> clear() async {
    _entries = [];
    notifyListeners();
    await _persist();
  }

  /// 持久化到 shared_preferences
  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  /// 组装导出文本：全部记录拼成计算书
  String buildExportText() {
    if (_entries.isEmpty) return '（暂无计算记录）';
    final buf = StringBuffer('【过控工程工具箱】计算记录\n');
    buf.writeln('共 ${_entries.length} 条 ｜ 导出时间：${DateTime.now()}\n');
    for (var i = 0; i < _entries.length; i++) {
      final e = _entries[i];
      buf.writeln('── 第 ${i + 1} 条 ──');
      buf.writeln('类型：${e.type}　时间：${e.timeLabel}');
      buf.writeln(e.detail);
      buf.writeln();
    }
    return buf.toString();
  }
}
