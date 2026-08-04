import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../data/conversion_data.dart';
import '../services/history_service.dart';
import '../utils/format_num.dart';

/// 单位换算 Tab（PRD §3.2）
/// 类别选择 + 数值输入 + 实时结果网格 + 每行复制按钮
class ConvertPage extends StatefulWidget {
  const ConvertPage({super.key});

  @override
  State<ConvertPage> createState() => _ConvertPageState();
}

class _ConvertPageState extends State<ConvertPage> {
  /// 当前选中的类别索引
  int _groupIndex = 0;

  /// 当前输入数值所属的单位（在该类别单位列表中的索引）
  int _unitIndex = 0;

  /// 输入控制器
  final TextEditingController _inputCtrl = TextEditingController();

  /// 解析后的输入值；null 表示输入非法或为空
  double? _inputValue;

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  UnitGroup get _group => conversionGroups[_groupIndex];

  /// 输入变化：解析数值 + 刷新结果
  void _onInputChanged(String text) {
    setState(() {
      if (text.trim().isEmpty) {
        _inputValue = null;
        return;
      }
      _inputValue = double.tryParse(text);
    });
  }

  /// 把当前输入值换算成 [targetIndex] 单位的值；null 表示当前输入非法
  double? _convertTo(int targetIndex) {
    final v = _inputValue;
    if (v == null) return null;
    final base = _group.units[_unitIndex].toBase(v);
    return _group.units[targetIndex].fromBase(base);
  }

  /// 复制单行结果
  Future<void> _copyResult(int targetIndex) async {
    final v = _convertTo(targetIndex);
    if (v == null) return;
    final text = '${formatNum(v)} ${_group.units[targetIndex].name}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已复制'), duration: Duration(seconds: 1)),
    );
  }

  /// 计算书文本（保存历史用）
  String? _buildDetailText() {
    final v = _inputValue;
    if (v == null) return null;
    final base = _group.units[_unitIndex].toBase(v);
    final buf = StringBuffer('【过控工程工具箱】单位换算（${_group.name}）\n');
    for (var i = 0; i < _group.units.length; i++) {
      final val = _group.units[i].fromBase(base);
      buf.writeln('${_group.units[i].name} = ${formatNum(val)}');
    }
    return buf.toString();
  }

  /// 保存到历史（PRD §3.5）
  Future<void> _saveToHistory() async {
    final v = _inputValue;
    if (v == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先输入数值'), duration: Duration(seconds: 1)),
      );
      return;
    }
    final detail = _buildDetailText();
    if (detail == null) return;
    // 摘要：输入单位+值 → 第一个其他单位的结果
    final otherIdx = _unitIndex == 0 ? 1 : 0;
    await HistoryService.instance.add(HistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: '换算',
      summary:
          '${formatNum(v)} ${_group.units[_unitIndex].name} → ${formatNum(_convertTo(otherIdx) ?? 0)} ${_group.units[otherIdx].name}',
      detail: detail,
      time: DateTime.now(),
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已保存到历史'), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = _group;
    return Scaffold(
      appBar: AppBar(title: const Text('单位换算')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ---- 类别选择 ----
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < conversionGroups.length; i++)
                ChoiceChip(
                  label: Text(conversionGroups[i].name),
                  selected: _groupIndex == i,
                  selectedColor: AppColors.resultBg,
                  labelStyle: TextStyle(
                    color: _groupIndex == i ? AppColors.primary : AppColors.textMain,
                    fontWeight: _groupIndex == i ? FontWeight.w600 : FontWeight.normal,
                  ),
                  onSelected: (_) => setState(() {
                    _groupIndex = i;
                    _unitIndex = 0; // 切类别后单位回到第一个
                    _inputValue = null;
                    _inputCtrl.clear();
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // ---- 输入卡片：数值 + 单位选择 ----
          Card(
            elevation: 0,
            color: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // 数值输入
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true, signed: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
                      ],
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMain,
                      ),
                      decoration: InputDecoration(
                        labelText: '输入数值',
                        hintText: '例如 100',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        errorText: _inputCtrl.text.isNotEmpty && _inputValue == null
                            ? '请输入有效数字'
                            : null,
                        errorStyle: const TextStyle(color: AppColors.error),
                      ),
                      onChanged: _onInputChanged,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // 单位下拉
                  DropdownButton<int>(
                    value: _unitIndex,
                    items: [
                      for (var i = 0; i < group.units.length; i++)
                        DropdownMenuItem(value: i, child: Text(group.units[i].name)),
                    ],
                    onChanged: (v) => setState(() => _unitIndex = v ?? 0),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ---- 结果网格：全部单位换算结果 ----
          if (_inputValue != null)
            for (var i = 0; i < group.units.length; i++)
              _buildResultRow(group, i)
            else
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    '输入数值后，这里会实时显示全部单位的换算结果',
                    style: TextStyle(color: AppColors.textSub),
                  ),
                ),
              ),

          if (_inputValue != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saveToHistory,
                icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                label: const Text('保存到历史'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 单行结果：单位名 + 换算值 + 复制按钮
  Widget _buildResultRow(UnitGroup group, int index) {
    final isCurrent = index == _unitIndex;
    final value = _convertTo(index);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: isCurrent ? AppColors.resultBg : AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isCurrent ? AppColors.primary.withValues(alpha: 0.4) : Colors.transparent,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Text(
              group.units[index].name,
              style: const TextStyle(fontSize: 16, color: AppColors.textMain),
            ),
            if (isCurrent)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Text(
                  '当前单位',
                  style: TextStyle(fontSize: 12, color: AppColors.primary),
                ),
              ),
            const Spacer(),
            Text(
              formatNum(value ?? 0),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textMain,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy, size: 18, color: AppColors.textSub),
              tooltip: '复制',
              onPressed: () => _copyResult(index),
            ),
          ],
        ),
      ),
    );
  }
}
