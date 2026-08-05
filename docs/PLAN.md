# 过控工程工具箱 · 执行计划（PLAN）

> 配套 PRD.md 使用：**PRD 管「做什么」**（功能/界面/公式），**本文件管「怎么做」**（步骤/命令/验证）
> 版本 v2.0 ｜ 2026-08-05 ｜ 一期 MVP 已全部完成上线，二期第一批范围已确认
> v1.0 ｜ 2026-08-04 ｜ 一期 MVP 关卡 0-7 计划（已全部通关 ✅）

## 0. 进度总览

### ✅ 一期 MVP 全部通关（2026-08-04）

| 关卡 | 内容 | 状态 |
|---|---|---|
| 0 | 环境搭建（Flutter SDK + Chrome） | ✅ |
| 1 | 项目骨架 + 底部导航 5 入口 | ✅ |
| 2 | 单位换算（5 组，即输即换） | ✅ |
| 3 | 壁厚计算 GB150（许用应力温度联动） | ✅ |
| 4 | 管道压降（Haaland + 局部阻力 ζ） | ✅ |
| 5 | 计算历史 + 导出 txt | ✅ |
| 6 | 部署上线（GitHub Pages） | ✅ |
| 7 | 验收总测 + README | ✅ |

一期成果：PRD §6 全部 7 个验收用例通过（自动化 34 测试 + 宝 Chrome 逐条验证）；
线上地址 https://1143429981-lang.github.io/process-equip-toolbox/（Actions 自动部署）。

### 🔜 二期第一批（2026-08-05 确认：打印双栏 + 封头物性 + 深色模式）

| 关卡 | 内容 | 预计 | 验证标准（通过才进下一关） |
|---|---|---|---|
| 8 | 椭球形封头壁厚计算（GB150） | 1-2天 | 教材例题数字对上；圆整推荐正常 |
| 9 | 流体物性查询库（水/空气） | 1-2天 | 20℃ 水 ρ≈998.2、μ≈1.005e-3 抽查对上 |
| 10 | 深色模式开关（浅/深） | 1-2天 | 深浅切换全页面正常，无配色死角 |
| 11 | 宽屏双栏 + 打印样式 | 2-3天 | 桌面端输入左/结果右；Ctrl+P 计算书可直接打印 |

> 二期第二批排队：LMTD 换热器简易估算（配合传热学课程）。
> 远期暂缓：导出 PDF、离线物料库、3D 设备简图、安卓 APK。

**下一步 = 关卡8：椭球形封头壁厚计算**（需先向宝要椭球封头教材例题作为验收对照）。

---

# 一期关卡记录（0-7，已通关 ✅）

## 1. 关卡0：环境搭建（✅ 2026-08-04 通关）

**目标**：电脑能跑 Flutter 网页项目

1. 开 VPN（全局）
2. 装 Flutter SDK：
```bash
git clone -b stable https://github.com/flutter/flutter.git D:/dev/flutter
setx PATH "D:\dev\flutter\bin;%PATH%"
```
3. **重开终端**，验证：
```bash
flutter --version
```
4. 建测试项目跑通网页：
```bash
cd D:/dev
flutter create hello_web
cd hello_web
flutter run -d chrome
```
5. 浏览器弹出计数器页面、点 +1 能加 → **关卡0通过**
6. 把 `flutter --version` 和 `flutter doctor` 输出贴给开发对话的助手检查

⚠️ `flutter doctor` 里 **Android toolchain 红色/黄色警告是正常的**（没装安卓SDK，跑网页不需要），忽略，只看 web 部分。
💡 VS Code 里装 Flutter + Dart 两个插件（扩展商店搜）

## 2. 关卡1：项目骨架+导航（✅ 2026-08-04 通关）

1. 在已有目录建项目（PRD/PLAN 已在那）：
```bash
cd D:/projects/process-equip-toolbox
flutter create . --platforms web --project-name pro_equip_toolbox
```
2. 清理模板 counter 代码，重写 `lib/main.dart`：MaterialApp（主题色 #1565C0，浅色）+ Scaffold + NavigationBar 4个Tab + IndexedStack
3. 建 `lib/pages/`：`home_page.dart`（欢迎首页）、`convert_page.dart`、`thickness_page.dart`、`pipe_page.dart`、`history_page.dart`（先空页面）
4. 验证：`flutter run -d chrome`，5个页面互相切换正常
5. 交付：贴截图给助手看

## 3. 关卡2：单位换算（✅ 2026-08-04 通关）

1. 建 `lib/data/conversion_data.dart`：定义5个单位组（类别→单位列表→换算因子；**温度是非比例换算，单独处理**）
2. 建 `lib/pages/convert_page.dart`：类别选择 + 数值输入 + 实时结果网格 + 每行复制按钮
3. 输入防呆：只允许数字和小数点
4. **验收用例**：100 kPa → 0.1 MPa、1 bar、0.987 atm、14.5 psi、750 mmHg
5. 交付：换算页可正常使用，贴结果截图

## 4. 关卡3：壁厚计算（✅ 2026-08-04 通关）

1. 建 `lib/data/gb150_data.dart`：
   - 许用应力表（Q245R/Q345R/S30408 × 温度）——已由宝拍照录入 GB/T 150.2-2024 附录C
   - 钢板标准厚度序列 [6,8,10,12,14,16,18,20,22,25,28,30,32,36,40,45,50,55,60]
   - 圆整函数（向上取 ≥ 设计厚度的最小标准厚度）
2. 建 `lib/pages/thickness_page.dart`：表单（含温度选择联动材料）+ 结果卡片 + 校核结论
3. **验收用例**：p=1.6, Di=1000, [σ]t=137.9, φ=0.85, C2=2, δn=12 → δ=6.87、设计8.87、推荐10、✔满足；δn=8 → ✘不满足
4. 交付：能算通例题，贴结果

## 5. 关卡4：管道压降（✅ 2026-08-04 通关）

1. 建 `lib/utils/flow_math.dart`：Re、流态判断（层流64/Re、过渡提示、湍流Haaland）、Δp 总公式
2. 建 `lib/pages/pipe_page.dart`：主输入 + 「高级选项」折叠区（局部阻力：管件数量→Σζ，或手输Σζ）
3. 建 `lib/utils/format_num.dart`：显示格式化（4位内），判断用原始值
4. **验收用例**：d=50, L=100, v=1.5, ρ=1000, μ=1.005e-3, ε=0 → Re≈74600湍流、Δp≈43kPa；加 ε=0.05 + 90°弯头×4 → Δp 约 +3.4kPa
5. 交付：例题全过，贴结果

## 6. 关卡5：历史+导出txt（✅ 2026-08-04 通关）

1. 加依赖：`flutter pub add shared_preferences`
2. 建 `lib/services/history_service.dart`：记录存 JSON 数组，增/删/清空/读取
3. 各计算页加「保存到历史」按钮；建 `lib/pages/history_page.dart`：列表+详情+复制+删除+清空+导出
4. 导出：`dart:html` Blob + 触发浏览器下载，文件名 `过控工具箱_计算记录_YYYYMMDD.txt`
5. **验收**：保存→刷新页面→记录还在；导出txt可下载且内容完整
6. 交付：历史页完整可用

## 7. 关卡6：部署上线（✅ 2026-08-04 通关）

1. 打包：`flutter build web --release`（产物在 `build/web/`）
2. 部署方式：**GitHub Pages**（仓库 github.com/1143429981-lang/process-equip-toolbox，public）+ Actions 自动部署（deploy.yml：flutter-action→test→build web --release **--base-href /process-equip-toolbox/**→upload-pages-artifact→deploy-pages；网页 Settings→Pages→Source=GitHub Actions）
3. 验证：浏览器打开链接能用，手机访问布局正常
4. 注意：部署后如有更新，重新 build + push 即可（文件自带指纹，浏览器缓存一般不用操心）

## 8. 关卡7：验收总测 + README（✅ 2026-08-04 通关）

1. 按 PRD 第6节跑全部验收用例，逐条打勾 —— 宝在 Chrome 逐条验证通过
2. 宝把自己当用户完整玩一遍：首页→换算→壁厚→管道→历史→导出
3. 修体验问题（壁厚页未输入 δₙ 结论三态判断修复等）
4. 写 `README.md`（英文，项目介绍/功能/公式/使用截图）
5. 与宝确认二期范围 → 2026-08-05 确认第一批 A+B+C（见 §9）

---

# 二期关卡计划（8-11）

## 9. 关卡8：椭球形封头壁厚计算（1-2天）

**目标**：GB150 内压**标准/任意椭圆封头**壁厚计算，复用壁厚页的许用应力联动

1. 扩展 `lib/data/gb150_data.dart`：椭圆封头形状系数 K 表（按 Di/(2hi)：1.0→K=0.5 … 2.0（标准椭圆）→K=1.0 …），标准椭圆封头默认 K=1
2. 新建/扩展计算页（建议并入壁厚页做「筒体/封头」切换，或独立页，开发时定）：
   - 字段：p、T（联动 [σ]ᵗ）、Di、材料、φ（默认0.85）、C₂（默认2.0）、δₙ（可留空）+ 封头类型（标准椭圆 K=1 / 手动 hi 算 K）
   - 公式：δ = p·Di·K / (2[σ]ᵗ·φ − p)
   - 输出：δ、设计厚度 = δ+C₂、推荐名义厚度（圆整复用钢板序列）、校核结论（三态）
3. 保存到历史 / 复制结果，历史类型标签区分「壁厚-封头」
4. **验收**：宝提供的椭球封头教材例题数字对上（⚠️ 需宝先给例题）
5. 交付：封头计算可正常使用，贴结果

## 10. 关卡9：流体物性查询库（1-2天）

**目标**：水/空气的「温度 → 密度/动力粘度」查询页，管道页可直接引用

1. 数据：`lib/data/property_data.dart` —— **数据来源：化工原理/过程设备设计教材附录（宝拍照提供，禁止编造）**，录入时标注来源
   - 水：温度 0~100℃（或表内温度点）→ ρ、μ（抽查：20℃ ρ≈998.2 kg/m³、μ≈1.005e-3 Pa·s）
   - 空气：温度 → ρ、μ
2. 新建 `lib/pages/property_page.dart`（或并入换算页）：介质选择 + 温度输入 → 显示 ρ、μ
3. 管道压降页加「从物性库取值」快捷入口（可选增强）
4. **验收**：抽查点数字与教材表一致
5. 交付：查询页可用，贴抽查结果

## 11. 关卡10：深色模式开关（1-2天）

**目标**：浅/深主题切换（Material3）

1. 改造 `lib/app_colors.dart`：浅色/深色两套配色（深色背景 #121212 系，主色 #1565C0 适配深色）
2. `MaterialApp` 接入 `ThemeMode`（light/dark/system），`theme` + `darkTheme` 双主题
3. 入口：AppBar 右上角明/暗切换图标（或设置弹窗），状态持久化（shared_preferences）
4. 全页面检查无配色死角（结果卡片、错误提示、历史页等）
5. **验收**：切深色后逐页截图检查，无白底/看不清文字
6. 交付：宝 Chrome 验证深浅切换

## 12. 关卡11：宽屏双栏 + 打印样式（2-3天，课程设计刚需）

**目标**：桌面端体验 + 计算书可直接打印

1. 宽屏双栏：宽度 ≥1024px 时计算页输入区左 / 结果区右（Row/两栏 Grid），<1024px 保持现状上下垂直；首页/历史页大屏自适应
2. 打印样式（web/index.html 或 CSS）：
   - `@media print`：隐藏底部导航、按钮、「保存到历史」等交互元素
   - 计算书内容白底黑字、结果区不截断，Ctrl+P 直接打印
   - 页面加「打印」按钮 = 触发 window.print()
3. **验收**：桌面宽屏布局正常；Ctrl+P 预览只见计算书内容
4. 交付：宝打印预览验证

## 13. 宝需要准备的材料（二期关卡8/9 前给到）

- [x] **许用应力表**（GB150.2-2024 附录C，一期已拍照录入 ✅）
- [ ] **椭球封头教材例题**（含答案，关卡8 验收对照用）
- [ ] **水/空气物性表**（化工原理教材附录拍照，关卡9 用）
- [x] 一期壁厚/管道例题（PRD §6 用例已覆盖 ✅）

## 14. 常见问题急救

| 症状 | 解法 |
|---|---|
| `flutter` 命令找不到 | 重开终端；或重新执行 `setx PATH "D:\dev\flutter\bin;%PATH%"` |
| `flutter pub get` 卡住 | 开 VPN 重试 |
| 浏览器没自动弹出 | 终端按提示打开 http://localhost:端口 |
| 端口被占用 | `flutter run -d chrome --web-port 8080` |
| 页面白屏报错 | 看浏览器 F12 Console，截图给助手 |
| VS Code 里跑 | 打开项目文件夹 → F5（选 Chrome） |
| 部署后页面 404 | 检查 build 是否带 `--base-href /process-equip-toolbox/`，workflow 见 skill 模板 |
