# 过控工程工具箱 · 执行计划（PLAN）

> 配套 PRD.md 使用：**PRD 管「做什么」**（功能/界面/公式），**本文件管「怎么做」**（步骤/命令/验证）
> 版本 v1.0 ｜ 2026-08-04 ｜ 节奏建议：每天 1~3 小时，每关验证通过才进下一关

## 0. 关卡总览

| 关卡 | 内容 | 预计 | 验证标准（通过才进下一关） |
|---|---|---|---|
| 0 | 环境搭建 | 1-2天 | Chrome 弹出 Flutter 计数器页面，能点+1 |
| 1 | 项目骨架+导航 | 1-2天 | 首页+4个Tab能切换 |
| 2 | 单位换算 | 3-4天 | 100kPa → 0.1MPa/1bar/14.5psi/750mmHg |
| 3 | 壁厚计算(GB150) | 3-4天 | 例题 δ=6.87mm，推荐厚度10mm，✔满足 |
| 4 | 管道压降 | 3-4天 | 光滑管Δp≈43kPa；粗糙+局部阻力能算 |
| 5 | 历史+导出txt | 2-3天 | 刷新记录还在；txt能下载 |
| 6 | 部署上线 | 1-2天 | 链接能打开，手机也能访问 |
| 7 | 验收总测+README | 1-2天 | 全部验收用例通过，宝亲自试用满意 |

## 1. 关卡0：环境搭建（1-2天）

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

## 2. 关卡1：项目骨架+导航（1-2天）

1. 在已有目录建项目（PRD/PLAN 已在那）：
```bash
cd D:/projects/process-equip-toolbox
flutter create . --platforms web --project-name pro_equip_toolbox
```
2. 清理模板 counter 代码，重写 `lib/main.dart`：MaterialApp（主题色 #1565C0，浅色）+ Scaffold + NavigationBar 4个Tab + IndexedStack
3. 建 `lib/pages/`：`home_page.dart`（欢迎首页）、`convert_page.dart`、`thickness_page.dart`、`pipe_page.dart`、`history_page.dart`（先空页面）
4. 验证：`flutter run -d chrome`，5个页面互相切换正常
5. 交付：贴截图给助手看

## 3. 关卡2：单位换算（3-4天）

1. 建 `lib/data/conversion_data.dart`：定义5个单位组（类别→单位列表→换算因子；**温度是非比例换算，单独处理**）
2. 建 `lib/pages/convert_page.dart`：类别选择 + 数值输入 + 实时结果网格 + 每行复制按钮
3. 输入防呆：只允许数字和小数点
4. **验收用例**：100 kPa → 0.1 MPa、1 bar、0.987 atm、14.5 psi、750 mmHg
5. 交付：换算页可正常使用，贴结果截图

## 4. 关卡3：壁厚计算（3-4天）

1. 建 `lib/data/gb150_data.dart`：
   - 许用应力表（Q245R/Q345R/S30408 × 温度）——**数据需要宝提供（见第9节）**
   - 钢板标准厚度序列 [6,8,10,12,14,16,18,20,22,25,28,30,32,36,40,45,50,55,60]
   - 圆整函数（向上取 ≥ 设计厚度的最小标准厚度）
2. 建 `lib/pages/thickness_page.dart`：表单（含温度选择联动材料）+ 结果卡片 + 校核结论
3. **验收用例**：p=1.6, Di=1000, [σ]t=137.9, φ=0.85, C2=2, δn=12 → δ=6.87、设计8.87、推荐10、✔满足；δn=8 → ✘不满足
4. 交付：能算通例题，贴结果

## 5. 关卡4：管道压降（3-4天）

1. 建 `lib/utils/flow_math.dart`：Re、流态判断（层流64/Re、过渡提示、湍流Haaland）、Δp 总公式
2. 建 `lib/pages/pipe_page.dart`：主输入 + 「高级选项」折叠区（局部阻力：管件数量→Σζ，或手输Σζ）
3. 建 `lib/utils/format_num.dart`：显示格式化（4位内），判断用原始值
4. **验收用例**：d=50, L=100, v=1.5, ρ=1000, μ=1.005e-3, ε=0 → Re≈74600湍流、Δp≈43kPa；加 ε=0.05 + 90°弯头×4 → Δp 约 +3.4kPa
5. 交付：例题全过，贴结果

## 6. 关卡5：历史+导出txt（2-3天）

1. 加依赖：`flutter pub add shared_preferences`
2. 建 `lib/services/history_service.dart`：记录存 JSON 数组，增/删/清空/读取
3. 各计算页加「保存到历史」按钮；建 `lib/pages/history_page.dart`：列表+详情+复制+删除+清空+导出
4. 导出：`dart:html` Blob + 触发浏览器下载，文件名 `过控工具箱_计算记录_YYYYMMDD.txt`
5. **验收**：保存→刷新页面→记录还在；导出txt可下载且内容完整
6. 交付：历史页完整可用

## 7. 关卡6：部署上线（1-2天）

1. 打包：`flutter build web --release`（产物在 `build/web/`）
2. 部署方式二选一（到时候商量）：
   - **Vercel**：拖入项目文件夹即可，免费、自动HTTPS、国内访问一般
   - **GitHub Pages**：需要 GitHub 账号，建公开仓库推 `build/web/`
3. 验证：浏览器打开链接能用，手机访问布局正常
4. 注意：部署后如有更新，重新 build + 重新部署（文件自带指纹，浏览器缓存一般不用操心）

## 8. 关卡7：验收总测 + README（1-2天）

1. 按 PRD 第6节跑全部验收用例，逐条打勾
2. 宝把自己当用户完整玩一遍：首页→换算→壁厚→管道→历史→导出
3. 修体验问题
4. 写 `README.md`（英文，项目介绍/功能/公式/使用截图）
5. 跟宝商量：是否进二期、是否要打包安卓 APK

## 9. 宝需要准备的材料（关卡3前给到）

- [ ] **许用应力表**：《过程设备设计》教材附录（或 GB150.2）里 Q245R/Q345R/S30408 的许用应力表，拍照发来
- [ ] **教材例题**：壁厚、管道压降各 2-3 道（含答案），做验收对照

## 10. 常见问题急救

| 症状 | 解法 |
|---|---|
| `flutter` 命令找不到 | 重开终端；或重新执行 `setx PATH "D:\dev\flutter\bin;%PATH%"` |
| `flutter pub get` 卡住 | 开 VPN 重试 |
| 浏览器没自动弹出 | 终端按提示打开 http://localhost:端口 |
| 端口被占用 | `flutter run -d chrome --web-port 8080` |
| 页面白屏报错 | 看浏览器 F12 Console，截图给助手 |
| VS Code 里跑 | 打开项目文件夹 → F5（选 Chrome） |
