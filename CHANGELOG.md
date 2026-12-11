# Changelog

## [Unreleased]

### Fixed

- `codex` now uses the documented `AGENTS.md` hierarchy (`~/.codex/AGENTS.md` for global installs); `gemini` now uses `GEMINI.md` / `~/.gemini/GEMINI.md`. Both preserve user content through the managed noidea marker block
- Default project installs and uninstalls now resolve from the Git project root even when run from a nested directory. `-l` still explicitly uses the current directory
- Round 1 now visibly includes a concise why-now reason and first-10-user channel for every idea
- Passive profile inference no longer reads arbitrary memory files. It uses the message and language plus at most one README, package manifest, or user-named repository instruction file, and names every file used

### Docs

- Rewrote README.md and README_CN.md: problem statement, quick start, how it works, Round 1 and deep-dive examples, commands, full install options, FAQ

## [3.0.0] - 2026-12-11

### Changed (breaking)

- Renamed the project from **Idea Forge** (`idea-forge`) to **noidea**. The skill name and command are now `noidea` / `/noidea`, and install paths use `noidea` (e.g. `.claude/skills/noidea/`, `.cursor/rules/noidea.mdc`)
- Remote installs download from `sunny-cloud01/noidea`. The version pin is `NOIDEA_REF`; `IDEA_FORGE_REF` still works as an alias
- Shared-file markers are now `<!-- noidea:start -->` / `<!-- noidea:end -->`

### Added

- Migration from idea-forge: installing migrates old `<!-- idea-forge:* -->` markers in Copilot / AGENTS.md and removes the old `idea-forge` skill file and its `references/` (asks first unless `-f`). Uninstall removes both new and old copies
- New installer banner and the trigger phrase "no idea what to build"

## [2.0.1] - 2026-12-11

### Fixed

- Uninstalling `copilot` or `agents` no longer deletes the whole `copilot-instructions.md` / `AGENTS.md`. Idea Forge now writes only between `<!-- idea-forge:start -->` and `<!-- idea-forge:end -->` markers; reinstalling updates that block instead of overwriting the file (`agents`) or appending another copy (`copilot`). Unmarked copies from older versions are left untouched with a warning
- Upgrading with the curl one-liner no longer exits silently: prompts read from the terminal, and print a "re-run with -f" hint when there is none
- A local checkout with a missing reference file now aborts and names the file, instead of silently installing `main` from GitHub. Remote installs print the URL they download from
- `IDEA_FORGE_REF` only accepts tag, branch or commit names (no `..`)
- `-t` without a value prints a clear error; unknown targets no longer exit silently
- `-a` outside a git repo requires `-l` or `-g` instead of writing 13 files into `$HOME`; `-u -a` uninstalls from every agent
- Uninstall reports when it keeps `references/` because it contains other files
- Single-file outputs no longer embed SKILL.md's YAML frontmatter (the Cursor `.mdc` had two frontmatter blocks); help text colors render

### Changed

- `[Sourced]` is now `[Sourced: <url>]`, so every sourced idea carries its link; the self-check verifies it
- Profile inference reads at most 2-3 cheap signals (no commit history) and the "Assuming" line names them
- Description says "specific, testable" instead of "validated-feeling", and triggers on "brainstorm project ideas" rather than bare "brainstorm"; Safe tier is "proven category"
- `more` returns another 9 ideas; added `Service` form tag; Stage 2 confirms named alternatives when search is available
- README: upgrade instructions with `-f`, `IDEA_FORGE_REF` example, shared-file markers; Chinese README gains the remote-install note

## [2.0.0] - 2026-12-11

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
