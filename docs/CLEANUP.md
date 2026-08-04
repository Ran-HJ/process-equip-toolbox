# 可删除内容清单（清理指南）

> 用途：记录开发过程中**可以安全删除**的内容，以及**千万不能删**的东西。
> 最后更新：2026-08-04

---

## 一、当前可直接删除 ✅

### 1. `D:\dev\hello_web`（约 45 MB）

**是什么**：关卡 0 环境验证用的 Flutter 官方测试项目（计数器 Demo），已经跑通验证完毕。

**为什么能删**：正式项目在 `D:\projects\process-equip-toolbox`，hello_web 只是验证 Flutter SDK 好不好用的试手项目，删掉不影响任何东西。

**删除命令**（PowerShell）：

```powershell
Remove-Item -Recurse -Force D:\dev\hello_web
```

---

## 二、开发过程中会出现的可清理项 🔄

以下内容在**正式项目** `D:\projects\process-equip-toolbox` 里出现时，可放心清理：

| 路径/命令 | 是什么 | 说明 |
|---|---|---|
| `build/` 目录 | 编译产物 | 每次 `flutter run/build` 重新生成，可随时删 |
| `.dart_tool/` 目录 | 依赖缓存索引 | 下次运行自动重建，可删 |
| `flutter clean` 命令 | 一键清理以上两者 | 在项目根目录运行：`flutter clean` |

**注意**：清完后下次 `flutter run` 会重新编译（慢一两分钟），所以只在需要"瘦身"或遇到诡异编译错误时用。

---

## 三、千万别删的 ⛔

| 路径 | 是什么 | 删了会怎样 |
|---|---|---|
| `D:\dev\flutter\bin\cache`（约 842 MB） | Dart SDK + Web 引擎缓存 | 下次运行要重新下载 800+ MB，纯亏 |
| `D:\dev\flutter\` 整个文件夹 | Flutter SDK 本体 | 环境直接报废，得重装 |
| 项目里的 `lib/`、`docs/PRD.md`、`AGENTS.md` | 源代码和施工图 | 项目没了，别乱动 |

---

## 四、附带提醒（跟项目无关的占空间大户，有空可查）📦

- Python 缓存：`__pycache__` 文件夹、pip/uv 缓存（`PIP_CACHE_DIR`、uv 缓存）
- 临时文件：`%TEMP%`（`C:\Users\ranhejian\AppData\Local\Temp`）
- 这些与 Flutter 项目无关，仅提醒——已清理过就不必重复操作。

---

## 五、验证方法 ✅

删完确认没问题：

```powershell
flutter --version   # 还能正常输出版本 = SDK 没动坏
cd D:\projects\process-equip-toolbox   # 项目目录还在
```
