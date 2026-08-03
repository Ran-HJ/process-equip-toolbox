# AGENTS.md

Guidance for AI coding agents working in this repository.

## Repository purpose

**Process Equip Toolbox (过控工程工具箱)** — a Flutter Web app with local-only engineering calculators for Process Equipment & Control Engineering students:
unit conversion, pressure-vessel wall thickness (GB150), pipe friction/pressure drop, and calculation history with export.

Not an installable package. Web target only for now (Android APK is a future option).

## Documents (source of truth)

- `docs/PRD.md` — requirements in Chinese: features, UI, formulas, **acceptance cases (Section 6) are the verification source of truth**. Do not silently change them; ask the user first.
- `docs/PLAN.md` — execution plan in Chinese: checkpoint-based levels (关卡0–7), exact commands, verification gates. Follow its order; do not skip checkpoints.
- `README.md` — English project overview.
- `IDEA.md` — English project idea & key decisions (the "why" behind scope/stack choices; consult when reasoning about them).

## Tech stack & commands

- Flutter (Dart), web platform only, Chrome for debugging, Material 3 light theme (primary `#1565C0`)
- Storage: `shared_preferences` (LocalStorage on web)
- Run: `flutter run -d chrome` ｜ Build: `flutter build web --release`
- Add deps: `flutter pub add <pkg>`
- Android SDK is NOT installed — `flutter doctor` showing red/yellow Android toolchain warnings is expected; ignore.

## Directory conventions (where new files/folders go)

- `docs/` — Chinese docs (PRD/PLAN). Agent-facing docs stay at repo root (README/IDEA/AGENTS/CLAUDE).
- `data/` — machine-readable formula data (CSV/JSON: allowable stress, unit factors). `data/raw/` = original photos/scans, gitignored, never committed.
- `references/` — human-readable reference material (textbook examples, standard excerpts, ζ tables).
- `scripts/` — helper scripts (e.g. verify_acceptance.py). Add utility scripts here, never in `lib/`.
- `lib/` — Flutter source (created by `flutter create`), sub-layout:
  - `pages/` — one file per screen (home, convert, thickness, pipe, history)
  - `data/` — static data tables (conversion_data.dart, gb150_data.dart)
  - `utils/` — pure computation helpers (flow_math.dart, format_num.dart)
  - `services/` — storage & services (history_service.dart)

New folder rule: place content by type (data vs references vs scripts vs docs); create a new `lib/` subfolder only when a clear category emerges (≥2 files) — no premature structure.

## Hard rules

1. **Never invent allowable-stress data** (Q245R/Q345R/S30408 vs temperature, GB150.2). The user must provide the table (textbook appendix photo or standard). Until then, keep placeholders and note them.
2. **Floating point**: display through `formatNum(x, 4)`; comparisons/judgements always use raw doubles, never formatted values.
3. **Inputs**: positive numbers only — `FilteringTextInputFormatter` + validation with red error hints; never crash on bad input.
4. **Scope control**: implement MVP only (PRD Section 1–5). Phase-2 items (PRD Section 7) need explicit user approval.
5. **UI text and code comments in Chinese** (user is a Chinese engineering student; teaching style, keep it simple).
6. Agent-facing docs in English; user-facing docs (PRD/PLAN) stay Chinese.
7. After each feature, verify against PRD acceptance cases before reporting done.

## Workflow

Follow PLAN.md checkpoints. After finishing each 关卡, run its verification, report real output (screenshots / numbers) to the user, and wait for confirmation before the next checkpoint.
