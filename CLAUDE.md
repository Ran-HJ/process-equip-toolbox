# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Must-read before starting work

- `docs/PRD.md` (Chinese) — requirements + formulas + acceptance cases (Section 6). Source of truth; develop against it, never change acceptance cases silently.
- `docs/PLAN.md` (Chinese) — checkpoint plan (关卡0–11). **Phase 1 (关卡0–7) is DONE and deployed**; phase 2 first batch CONFIRMED 2026-08-05: 关卡8 ellipsoidal head → 关卡9 fluid property lookup → 关卡10 dark mode → 关卡11 wide-screen + print styles. Each checkpoint has steps and verification gates — read the relevant section before coding.
- `IDEA.md` (English) — project idea & key decisions (the "why").
- `AGENTS.md` — full repo rules (this file is the condensed version).

## Hard rules

- **Never invent engineering data** (GB150.2 allowable stress, fluid properties, ζ tables). The user provides photos of textbook/standard pages — wait for them. Acceptance examples for 关卡8 (ellipsoidal-head textbook problem) and 关卡9 (water/air property tables) are still pending from the user.
- Display numbers via the 4-decimal formatter (`formatNum`); judge with raw doubles.
- Inputs: positive numbers only — filter + red error hints, never crash.
- Phase-1 MVP is shipped (PRD §6 acceptance all pass: 34 tests + `scripts/verify_acceptance.py`). Phase-2 first batch is approved; anything beyond it (LMTD, PDF export, APK…) needs explicit user approval.
- UI labels and code comments in Chinese; agent-facing docs in English.
- Directories: `docs/` (Chinese docs), `data/` (machine data; `raw/` gitignored), `references/` (textbook/standard material), `scripts/` (helpers), `lib/` = `pages/` `data/` `utils/` `services/`. New folders by content type; new `lib/` subfolder only when ≥2 files justify it.
- Web only — Android toolchain warnings from `flutter doctor` are expected, ignore them.

## Flutter Web pitfalls (learned in phase 1)

- `package:web` / `dart:js_interop` code **breaks `flutter test`** (toJS/jsify undefined) — must use conditional imports (`export 'stub.dart' if (dart.library.js_interop) 'web.dart'`). See existing `lib/services/download_service.dart` pattern.
- `widget_test.dart` boots MainShell → HistoryService.load() → SharedPreferences — always `SharedPreferences.setMockInitialValues({})` first, and `HistoryService.instance.clear()` in setUp (singleton state leaks between tests).
- GitHub Pages deploy needs `flutter build web --release --base-href /process-equip-toolbox/`, or assets 404. Workflow in `.github/workflows/deploy.yml`.

## Workflow

- Read PRD §7 + PLAN phase-2 sections before coding a checkpoint.
- Verify every checkpoint against PRD acceptance cases before reporting done; run `flutter analyze` + `flutter test` first.
- Report real numbers/output to the user and wait for confirmation before the next checkpoint.
