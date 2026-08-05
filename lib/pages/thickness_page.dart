import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../data/gb150_data.dart';
import '../services/history_service.dart';
import '../utils/format_num.dart';
import '../utils/thickness_math.dart';

/// 壁厚计算 Tab（PRD §3.3，仅内压圆筒）
/// 材料→厚度档→温度 联动许用应力 + 表单 + 结果卡片 + 校核结论
class ThicknessPage extends StatefulWidget {
  const ThicknessPage({super.key});

  @override
  State<ThicknessPage> createState() => _ThicknessPageState();
}

class _ThicknessPageState extends State<ThicknessPage> {
  // ---- 联动选择 ----
  int _materialIndex = 0;
  int _rangeIndex = 0;
  int _tempIndex = 0;

  // ---- 输入控制器 ----
  final _pCtrl = TextEditingController(); // 设计压力 MPa
  final _diCtrl = TextEditingController(); // 内径 mm
  final _sigmaCtrl = TextEditingController(); // 许用应力 MPa（自动填充可改）
  final _phiCtrl = TextEditingController(text: '0.85'); // 焊接接头系数
  final _c2Ctrl = TextEditingController(text: '2.0'); // 腐蚀裕量 mm
  final _deltaNCtrl = TextEditingController(); // 名义厚度 mm（可空）

  bool _sigmaEdited = false; // 用户是否手动改过许用应力

  @override
  void dispose() {
    _pCtrl.dispose();
    _diCtrl.dispose();
    _sigmaCtrl.dispose();
    _phiCtrl.dispose();
    _c2Ctrl.dispose();
    _deltaNCtrl.dispose();
    super.dispose();
  }

  PlateMaterial get _material => plateMaterials[_materialIndex];
  ThicknessRange get _range => _material.ranges[_rangeIndex];

  /// 当前可用温度列表（来自标准表，升序）
  List<int> get _temps =>
      _range.stressByTemp.keys.toList()..sort();

  /// 按当前材料/厚度档/温度自动填充许用应力
  void _autoFillSigma() {
    if (_sigmaEdited) return; // 尊重手动值
    final t = _temps[_tempIndex];
    _sigmaCtrl.text = formatNum(_range.stressByTemp[t]!.toDouble(), 1);
  }

  void _onMaterialChanged(int i) {
    setState(() {
      _materialIndex = i;
      _rangeIndex = 0;
      _tempIndex = 0;
      _autoFillSigma();
    });
  }

  void _onRangeChanged(int i) {
    setState(() {
      _rangeIndex = i;
      _tempIndex = 0;
      _autoFillSigma();
    });
  }

  void _onTempChanged(int i) {
    setState(() {
      _tempIndex = i;
      _autoFillSigma();
    });
  }

  /// 解析输入；返回 null 表示非法
  double? _parse(TextEditingController c) => double.tryParse(c.text.trim());

  /// 输入合法校验（正数规则 + 分母成立）
  String? _validate() {
    final p = _parse(_pCtrl);
    final di = _parse(_diCtrl);
    final sigma = _parse(_sigmaCtrl);
    final phi = _parse(_phiCtrl);
    final c2 = _parse(_c2Ctrl);

    if (p == null || p <= 0) return '设计压力 p 需为正数';
    if (di == null || di <= 0) return '内径 Di 需为正数';
    if (sigma == null || sigma <= 0) return '许用应力 [σ]ᵗ 需为正数';
    if (phi == null || phi <= 0 || phi > 1) return '焊接接头系数 φ 需在 (0, 1] 内';
    if (c2 == null || c2 < 0) return '腐蚀裕量 C₂ 需 ≥ 0';
    if (!isValidDenominator(p: p, sigma: sigma, phi: phi)) {
      return '2[σ]ᵗ·φ 必须大于 p（当前参数下公式分母不成立）';
    }
    return null;
  }

  /// 计算并返回结果；显示错误时返回 null
  ThicknessResult? _compute() {
    final err = _validate();
    if (err != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(err)));
      return null;
    }
    final deltaN = _parse(_deltaNCtrl); // 可空
    return calcThicknessResult(
      p: _parse(_pCtrl)!,
      di: _parse(_diCtrl)!,
      sigma: _parse(_sigmaCtrl)!,
      phi: _parse(_phiCtrl)!,
      c2: _parse(_c2Ctrl)!,
      deltaN: deltaN,
    );
  }

  /// 计算书文本（复制/保存共用）
  String? _buildDetailText(ThicknessResult r) {
    return '【过控工程工具箱】壁厚计算（${_material.name} ${_range.label}mm @${_temps[_tempIndex]}℃）\n'
        'p=${formatNum(_parse(_pCtrl)!)}MPa  Di=${formatNum(_parse(_diCtrl)!)}mm  '
        '[σ]t=${formatNum(_parse(_sigmaCtrl)!)}MPa  φ=${formatNum(_parse(_phiCtrl)!)}  C2=${formatNum(_parse(_c2Ctrl)!)}mm\n'
        'δ=${formatNum(r.calcThickness)}mm  设计厚度=${formatNum(r.designThickness)}mm  '
        '推荐名义厚度=${r.recommendedNominal != null ? '${formatNum(r.recommendedNominal!, 0)}mm' : '超标准范围'}  '
        '结论：${r.conclusion}';
  }

  /// 保存到历史（PRD §3.5）
  Future<void> _saveToHistory() async {
    final r = _compute();
    if (r == null) return;
    await HistoryService.instance.add(HistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: '壁厚',
      summary: 'δ=${formatNum(r.calcThickness)}mm 推荐${r.recommendedNominal != null ? formatNum(r.recommendedNominal!, 0) : '—'}mm',
      detail: _buildDetailText(r)!,
      time: DateTime.now(),
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已保存到历史'), duration: Duration(seconds: 1)),
    );
  }

  Future<void> _copyResult() async {
    final r = _compute();
    if (r == null) return;
    final text = _buildDetailText(r);
    await Clipboard.setData(ClipboardData(text: text!));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('结果已复制'), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('壁厚计算')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ---- 联动选择：材料 / 厚度档 / 温度 ----
          _buildSection(
            '材料与工况',
            children: [
              _buildDropdownRow('材料', _materialIndex,
                  plateMaterials.map((m) => m.name).toList(), _onMaterialChanged),
              _buildDropdownRow('厚度范围', _rangeIndex,
                  _material.ranges.map((r) => '${r.label} mm').toList(), _onRangeChanged),
              _buildDropdownRow('设计温度', _tempIndex,
                  _temps.map((t) => '$t ℃').toList(), _onTempChanged),
            ],
          ),
          const SizedBox(height: 16),

          // ---- 输入表单 ----
          _buildSection(
            '输入参数',
            children: [
              _buildNumberField(_pCtrl, '设计压力 p（MPa）', '如 1.6'),
              _buildNumberField(_diCtrl, '内径 Di（mm）', '如 1000'),
              _buildNumberField(_sigmaCtrl, '许用应力 [σ]ᵗ（MPa）', '选择材料后自动带出，可改',
                  suffix: IconButton(
                    icon: const Icon(Icons.autorenew, size: 18, color: AppColors.textSub),
                    tooltip: '恢复自动填充',
                    onPressed: () => setState(() {
                      _sigmaEdited = false;
                      _autoFillSigma();
                    }),
                  ),
                  onChanged: (_) => _sigmaEdited = true),
              _buildNumberField(_phiCtrl, '焊接接头系数 φ', '默认 0.85，范围 (0,1]'),
              _buildNumberField(_c2Ctrl, '腐蚀裕量 C₂（mm）', '默认 2.0'),
              _buildNumberField(_deltaNCtrl, '名义厚度 δₙ（mm）', '校核用，可留空'),
            ],
          ),
          const SizedBox(height: 16),

          // ---- 结果卡片 ----
          _buildSection(
            '计算结果（GB150.3：δ = p·Di / (2[σ]ᵗ·φ − p)）',
            children: [
              _ResultCard(onCompute: _compute),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _copyResult,
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('复制结果'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _saveToHistory,
                      icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                      label: const Text('保存到历史'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSection(String title, {required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textMain,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownRow(String label, int value, List<String> items,
      ValueChanged<int> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style: const TextStyle(color: AppColors.textSub, fontSize: 14)),
          ),
          Expanded(
            child: DropdownButtonFormField<int>(
              initialValue: value,
              isExpanded: true,
              items: [
                for (var i = 0; i < items.length; i++)
                  DropdownMenuItem(value: i, child: Text(items[i])),
              ],
              onChanged: (v) => onChanged(v ?? 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberField(
    TextEditingController ctrl,
    String label,
    String hint, {
    Widget? suffix,
    ValueChanged<String>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true, signed: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
        ],
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixIcon: suffix,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

/// 结果卡片：显示计算厚度 / 设计厚度 / 推荐名义厚度 / 校核结论
class _ResultCard extends StatefulWidget {
  const _ResultCard({required this.onCompute});

  final ThicknessResult? Function() onCompute;

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> {
  ThicknessResult? _result;

  /// 点击卡片时才计算（避免 initState/build 期间调用 SnackBar 报错）
  void _calculate() {
    setState(() => _result = widget.onCompute());
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return GestureDetector(
      onTap: _calculate,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.resultBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
        ),
        child: r == null
            ? const Center(
                child: Text('填写完整输入后，点击此处计算结果',
                    style: TextStyle(color: AppColors.textSub)),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _resultLine('计算厚度 δ', '${formatNum(r.calcThickness)} mm'),
                  const SizedBox(height: 8),
                  _resultLine('设计厚度 δ+C₂', '${formatNum(r.designThickness)} mm'),
                  const SizedBox(height: 8),
                  _resultLine(
                    '推荐名义厚度',
                    r.recommendedNominal != null
                        ? '${formatNum(r.recommendedNominal!, 0)} mm（GB/T 709 圆整）'
                        : '超出标准钢板范围',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      r.conclusion,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        // 三态：✔ 满足=绿 / ✘ 不满足=红 / 未输入名义厚度=灰（中性提示）
                        color: r.satisfied == true
                            ? const Color(0xFF2E7D32)
                            : r.satisfied == false
                                ? AppColors.error
                                : AppColors.textSub,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _resultLine(String label, String value) {
    return Row(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: AppColors.textSub)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textMain,
          ),
        ),
      ],
    );
  }
}
