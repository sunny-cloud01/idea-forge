# Changelog

## [2.0.0]

### Changed

- Rewrote SKILL.md around a zero-input flow: infer a profile, state assumptions in one line, show ideas first
- Round 1 now returns 9 ideas in three tiers (Safe, Stretch, Wild) with a "for whom + trigger" line and Top 3 picks
- Ideas carry `[Sourced]` or `[Inferred]` evidence labels and must pass a specificity gate
- Deep dive is a one-page card ending in a 48-hour validation experiment with a kill criterion
- install.sh bumped to 2.0.0 and now ships `references/`: copied for skill-folder agents (claude, hermes, opencode), inlined for single-file agents, downloaded in remote installs, removed on uninstall
- Remote installs are all-or-nothing: if SKILL.md or any reference fails to download, the installer exits non-zero and installs nothing. Piped runs never read the current directory as a source. Set `IDEA_FORGE_REF` to pin a tag or commit. Uninstall no longer needs network access. Temp files are cleaned up on exit
- Updated Cursor and Copilot headers and the installer banner to the new description
- Rewrote README.md and README_CN.md, CLAUDE.md and CONTRIBUTING.md

### Added

- `references/` with `lenses.md`, `research.md`, `deep-dive.md`, `scoring.md`, `domains.md`, loaded on demand
- Reaction commands: number, `more like #n`, `less like #n`, `different direction`, `surprise me`, `combine #a #b`, `more`
- Design principles section in both READMEs
- Temp-dir smoke test instructions

### Removed

- Phase 0 questionnaire (three up-front questions)
- Fixed 15-20 and 30-40 idea counts per mode

## [1.0.0] — 2026-05-26

### Added

- Initial release of Idea Forge skill
- Two modes: Focused (domain-specific) and Explore (cross-domain)
- Three-phase context collection (capabilities, time budget, goals)
- Web-augmented idea discovery with fallback to training knowledge
- Compact idea format with domain, product form, and time window tags
- Six-module deep dive per selected idea
- Evaluation matrix scoring (technical feasibility, market timing, differentiation, ROI)
- Scenario-based recommendations
- Bilingual support (Chinese and English)
