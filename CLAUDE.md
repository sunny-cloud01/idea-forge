# CLAUDE.md

This is **Idea Forge**, an AI coding agent skill that generates concrete project ideas from zero or vague input.

## Project Structure

- `SKILL.md`: Core skill definition (the prompt agents execute). Keep it concise.
- `references/`: On-demand detail files loaded by SKILL.md (`lenses.md`, `research.md`, `deep-dive.md`, `scoring.md`, `domains.md`)
- `install.sh`: Multi-agent installer (13 agents). Copies `references/` for skill-folder agents, inlines it for single-file agents
- `README.md` / `README_CN.md`: Documentation (English / Chinese), must stay in sync
- `CONTRIBUTING.md`: Contribution guidelines
- `CHANGELOG.md`: Version history

## Key Commands

```bash
# Validate install script syntax
bash -n install.sh

# List all supported agents
./install.sh --list

# Smoke test: ALWAYS in a temp git repo, never inside this repo
d=$(mktemp -d) && cd "$d" && git init -q
/path/to/idea-forge/install.sh -t claude -l -f && find .claude -type f
/path/to/idea-forge/install.sh -t cursor -l -f && grep -c 'references/' .cursor/rules/idea-forge.mdc
/path/to/idea-forge/install.sh -u -t claude -l
```

## Conventions

- SKILL.md uses YAML frontmatter (`name`, `description`). Keep trigger phrases in both English and Chinese; the description is the trigger, so keep it specific
- Zero-input rule: never ask questions before showing ideas. Infer a profile, state assumptions in one line
- Ask at most ONE optional question, and only after Round 1
- Two stages: Round 1 (9 ideas in Safe / Stretch / Wild tiers, 3 each) then Stage 2 deep dive. Don't collapse them
- Idea format: `[#] Name — Pain + Solution [Domain][Form][Time Window] [Sourced|Inferred]` plus a "for whom + trigger" line
- Progressive disclosure: put long material in `references/`, keep SKILL.md short. Any new reference file must be added to `REF_FILES` in install.sh
- Bilingual support: Chinese input gets Chinese output, English gets English; update README.md and README_CN.md together
- install.sh must stay bash-compatible (no bashisms beyond arrays)
