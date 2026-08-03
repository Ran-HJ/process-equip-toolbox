# CLAUDE.md

Guidance for Claude Code when working in this repository.

This project follows `AGENTS.md` (same content applies here). Key points:

- **Process Equip Toolbox**: Flutter Web app, local-only engineering calculators for 过程装备与控制工程 students (unit conversion, GB150 wall thickness, pipe pressure drop, history + txt export).
- `docs/PRD.md` (Chinese) = requirements + acceptance cases (Section 6) — the source of truth.
- `docs/PLAN.md` (Chinese) = checkpoint-based execution plan (关卡0–7) with verification gates.
- `IDEA.md` (English) = project idea & key decisions (the "why" behind scope/stack choices).
- Never invent GB150.2 allowable-stress data — wait for the user's table.
- Display numbers via a 4-decimal formatter; judge with raw doubles.
- Inputs: positive numbers only, filter + red error hints.
- MVP only; phase-2 features require explicit user approval.
- UI labels and code comments in Chinese; agent-facing docs in English.
- Directories: `docs/` (Chinese docs), `data/` (machine data; `raw/` gitignored), `references/` (textbook/standard material), `scripts/` (helpers), `lib/` = `pages/` `data/` `utils/` `services/`. New folders by content type; new `lib/` subfolder only when ≥2 files justify it.
- Web only — Android toolchain warnings from `flutter doctor` are expected, ignore them.
