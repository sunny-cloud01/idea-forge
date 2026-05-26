# CLAUDE.md

This is **Idea Forge**, an AI coding agent skill for structured opportunity discovery and idea generation.

## Project Structure

- `SKILL.md` — Core skill definition (the actual prompt that agents execute)
- `install.sh` — Multi-agent installer script (supports 13+ agents)
- `README.md` / `README_CN.md` — Documentation (English / Chinese)
- `CONTRIBUTING.md` — Contribution guidelines
- `CHANGELOG.md` — Version history

## Key Commands

```bash
# Validate install script syntax
bash -n install.sh

# Test install locally (to Claude Code)
./install.sh -t claude -l

# Test uninstall
./install.sh -u -t claude -l

# List all supported agents
./install.sh --list
```

## Conventions

- SKILL.md uses YAML frontmatter (`name`, `description`) — keep trigger phrases in both English and Chinese
- The two-stage workflow (discovery → deep dive) is the core design — don't collapse it
- Bilingual support: Chinese input → Chinese output, English → English
- install.sh must remain POSIX-compatible with bash (no bashisms beyond arrays)
- Keep the compact idea format: `[#] Name — Pain + Solution [Domain][Form][Time Window]`
