# Process Equip Toolbox (过控工程工具箱)

> Local engineering calculation toolbox for **Process Equipment & Control Engineering** students — 专业计算助手，即开即用，无后端。

## Features (MVP)

- **Unit conversion** — pressure, temperature, viscosity, power, flow rate
- **Wall thickness (GB150)** — internal-pressure cylinder with standard-plate rounding recommendation and material×temperature allowable stress (Q245R / Q345R / S30408)
- **Pipe pressure drop** — Re → flow regime → friction factor (laminar 64/Re, turbulent Haaland) → Δp, optional local-loss coefficients
- **Calculation history** — local storage, details, copy, delete, export `.txt`

## Tech Stack

Flutter / Dart · Web target · Material 3 light theme (`#1565C0`) · `shared_preferences`

## Quick Start

```bash
flutter run -d chrome          # dev (Chrome debugging)
flutter build web --release    # release build → build/web/
```

## Docs

| File | Content |
|---|---|
| `docs/PRD.md` | 需求与验收用例（中文，source of truth） |
| `docs/PLAN.md` | 关卡式执行计划 0-11（中文，一期 0-7 已通关） |
| `IDEA.md` | Project idea, scope & key decisions (EN) |
| `AGENTS.md` / `CLAUDE.md` | Agent guidance (EN) |

## Directory Structure

```
├── docs/          # 需求与计划（中文）
├── data/          # 公式数据（raw/ 原始资料不入库）
├── references/    # 教材例题、标准摘录、ζ表
├── scripts/       # 辅助脚本（验收用例标准答案验算）
├── lib/           # Flutter 源码（flutter create 生成）
└── web/           # Flutter Web 入口（生成）
```

## Status

**Phase 1 (MVP) shipped** 🎉 — all 7 acceptance cases in PRD §6 pass (34 automated tests + manual Chrome verification), deployed to GitHub Pages:
https://1143429981-lang.github.io/process-equip-toolbox/

**Phase 2 first batch** (confirmed 2026-08-05): ellipsoidal-head wall thickness (GB150) · fluid property lookup (water/air) · dark mode · wide-screen two-column layout + print styles. Roadmap: `docs/PLAN.md` checkpoints 8-11.
