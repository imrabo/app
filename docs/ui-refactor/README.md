# UI refactor phases

This branch implements the mobile UI/UX backlog in independently reviewable phases.

## Phase 0 — Audit
- Screen/route and feature inventory captured in the implementation plan.
- Baseline validation blockers identified from the most recent available CI logs.
- Preserve BLoC, attachment, voice, tool execution, conversation and configuration behavior.

## Phase 1 — Design foundation
- Centralized light/dark semantic colors, typography, spacing, radius, shadows and icon sizing.
- Material 3 remains enabled; Inter remains the existing font.
- Replace zero-radius global component styling with restrained rounded surfaces.
- Add theme contract tests.
- Run the same analysis, test and Android debug build checks for pushes and pull requests on main, develop and refactor.

## Implementation rules
- Do not merge this branch into main as part of this work.
- Do not change domain, repository, BLoC, API or persistence behavior as part of visual changes.
- Migrate features incrementally and verify light/dark behavior.
- Only expose interactions that are backed by current application behavior.
