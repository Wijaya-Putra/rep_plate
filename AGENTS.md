# Rep & Plate

A personal Android app (Flutter) that tracks food and strength training toward a body-weight Goal. Vocabulary: `GLOSSARY.md`. Decisions: `docs/adr/`.

## Design

The design artifact is the visual reference: https://claude.ai/artifact/Ft2L7nLfbt6YcVzjSXpyfQ. It is not a 1:1 spec. Some screens are missing or out of date.

- Before you build or change a screen, find its board in the artifact. Follow its layout, spacing, colors, copy and flow.
- If the board is missing or older than the app, do not invent a new look. Reuse the nearest board and the shared style. Tell the user which board is missing or outdated.
- Where the app and a board disagree, the issue or spec decides. If it does not say, ask the user.
- Pop-ups and sheets all share one style, the Set type sheet.

## Agent skills

### Issue tracker

Issues and specs are GitHub Issues in Wijaya-Putra/rep_plate, managed with the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five default labels: needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
