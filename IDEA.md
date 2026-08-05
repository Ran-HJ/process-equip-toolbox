# IDEA.md — Project Idea & Key Decisions

> Why this project exists and the reasoning behind key choices.
> 项目「是什么」看 README.md，「怎么做」看 AGENTS.md 与 docs/PLAN.md，本文档只回答「为什么」。

## Purpose

Turn the knowledge of Process Equipment & Control Engineering (GB150 pressure-vessel design, fluid mechanics) into a **practical, local-only calculation tool** that students actually use — while learning Flutter/Dart development and building a portfolio piece. The app doubles as a course-design aid (课程设计计算书) and a potential entry for 过程装备实践与创新大赛 / 大创.

## Goals

- [x] MVP (v1.0): unit conversion + GB150 wall thickness + pipe pressure drop + calculation history ✅ 2026-08-04
- [x] Deploy a shareable web version (course-design demos, portfolio link) ✅ GitHub Pages 2026-08-04
- [ ] Phase 2 first batch (confirmed 2026-08-05): ellipsoidal head, fluid property lookup, dark mode, wide-screen layout + print styles
- [ ] Later: LMTD estimator, PDF export, offline property library, 3D sketches, Android APK

## Key Decisions (recorded for future reference / 答辩 / 报告)

1. **Flutter over Flet** — Flet (Python) starts faster but its Android APK packaging is painful (Docker/build service) and UI freedom is limited. Flutter gives one codebase → web + APK, a richer ecosystem, and better portfolio value. User has C background; Dart is a quick learn.
2. **Web-first, no Android SDK** — fastest iteration loop; saves ~15 GB disk. APK later is one `flutter build apk` once the Android toolchain is added.
3. **Haaland over Blasius** — Blasius only fits smooth pipes Re<1e5; Haaland is explicit and covers rough industrial pipes across the full Re range (with roughness ε input).
4. **GB150.2 allowable-stress data is never invented** — engineering data must come from the textbook/standard (user provides); placeholders until then. This keeps the tool trustworthy for coursework.
5. **Acceptance cases are ground truth** — docs/PRD.md §6, standard answers cross-checked by `scripts/verify_acceptance.py`, so development verification is objective and reproducible.

## Notes

- UI labels and code comments in Chinese (teaching style, user is a student); agent-facing docs in English.
- Phase-2 features (docs/PRD.md §7) require explicit user approval.
