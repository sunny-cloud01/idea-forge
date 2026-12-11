# noidea

<p align="center">
  <a href="README.md">English</a> | <a href="README_CN.md">中文</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Claude%20Code-Skill-6C4DFF?style=flat-square&logo=anthropic" alt="Claude Code Skill">
  <img src="https://img.shields.io/badge/license-MIT-blue?style=flat-square" alt="License: MIT">
  <img src="https://img.shields.io/badge/version-3.0.0-333?style=flat-square" alt="Version 3.0.0">
</p>

A [Claude Code](https://claude.ai/code) skill (also installable for Cursor, Copilot, Windsurf and 10+ other agents) that turns "I have no idea" into a short list of specific, actionable project ideas. You don't fill in a questionnaire. It infers your profile, shows ideas first, and asks at most one optional question afterwards.

> Formerly **Idea Forge** (`idea-forge`). Since v3.0.0 the command is `/noidea`. Re-running the installer moves an old install to the new name: it migrates the Copilot / AGENTS.md block and removes the old `idea-forge` skill files (asks first unless `-f`). `IDEA_FORGE_REF` still works as an alias of `NOIDEA_REF`.

## What This Skill Does

1. **Zero-input start**: infers your skills and interests from your message, repo and language, states its assumptions in one line, and never blocks on questions
2. **Round 1 in 3 tiers**: 9 curated ideas, split into Safe, Stretch and Wild, plus Top 3 picks for you
3. **React, don't answer**: steer with short commands instead of describing what you want
4. **Evidence labels**: every idea is marked `[Sourced: <url>]` (with the link that backs it) or `[Inferred]`
5. **Deep-dive card**: one page per picked idea, ending in a 48-hour validation experiment
6. **Ranking**: 1-5 scoring table and scenario recommendations when you compare 2+ ideas

## Workflow

```
Zero-input start → Round 1 (9 ideas, 3 tiers) → You react → Deep-dive card → Next step
```

1. Say anything, even "给我灵感". The skill infers a profile and states its assumptions in one line.
2. **Round 1** shows 9 ideas: **Safe** (3, proven category, quick to ship), **Stretch** (3, some novelty), **Wild** (3, contrarian or early bets). Each idea passes a specificity gate (a named user, a trigger moment, no generic "AI-powered X").
3. React with a command:

| Command                   | Effect                                |
| ------------------------- | ------------------------------------- |
| a number (e.g. `3`)       | Deep dive that idea                   |
| `more like #n`            | More ideas close to #n                |
| `less like #n`            | Move away from #n                     |
| `different direction`     | New Round 1 in another direction      |
| `surprise me`             | Unexpected picks                      |
| `combine #a #b`           | Merge two ideas                       |
| `more`                    | Another 9 ideas, no repeats    |
| `you pick`                | Deep dive the Top 3                   |

4. The **deep-dive card** covers positioning, who and scenario, 3 core features, differentiation against named alternatives, monetization, MVP scope, a **48-hour validation experiment** (success metric plus kill criterion), first 10 users, and the main risk.
5. Pick 2+ ideas and you also get a scoring table and recommendations (weekend, long-term, fastest revenue, learning).

## Modes

| Mode        | Trigger                                                          | Behavior                                  |
| ----------- | ---------------------------------------------------------------- | ----------------------------------------- |
| **Focused** | You name a domain (e.g. "remote work tools", "独居饮食")         | All ideas inside that domain              |
| **Explore** | No direction ("给我灵感", "I don't know what to build")          | Ideas spread across 4+ domains            |

## Installation

### One-Click Install

```bash
# Install to Claude Code (default)
./install.sh

# Install to a specific agent
./install.sh -t cursor
./install.sh -t windsurf
./install.sh -t copilot
./install.sh -t cline

# Global install (available to all projects)
./install.sh -t claude -g

# Install to all agents in current project
./install.sh -a
```

### Supported Agents

| Agent              | Flag       | Install Path                           |
| ------------------ | ---------- | -------------------------------------- |
| **Claude Code**    | `claude`   | `.claude/skills/noidea/SKILL.md` + `references/` |
| **Cursor**         | `cursor`   | `.cursor/rules/noidea.mdc`         |
| **Windsurf**       | `windsurf` | `.windsurf/rules/noidea.md`        |
| **GitHub Copilot** | `copilot`  | `.github/copilot-instructions.md`      |
| **Cline**          | `cline`    | `.clinerules/noidea.md`            |
| **Hermes Agent**   | `hermes`   | `.hermes/skills/noidea/SKILL.md` + `references/` |
| **OpenCode**       | `opencode` | `.opencode/skills/noidea/SKILL.md` + `references/` |
| **Reasonix**       | `reasonix` | `.reasonix/skills/noidea.md`       |
| **Aider**          | `aider`    | `.aider.conf.md`                       |
| **OpenAI Codex**   | `codex`    | `.codex/rules/noidea.md`           |
| **Gemini CLI**     | `gemini`   | `.gemini/rules/noidea.md`          |
| **Roo Code**       | `roo`      | `.roo/rules/noidea.md`             |
| **AGENTS.md**      | `agents`   | `AGENTS.md` (generic, multi-tool)      |

Run `./install.sh --list` to see all supported agents and their paths.

**How references are installed.** `SKILL.md` loads detail files from `references/` only when needed (progressive disclosure).

- Skill-folder agents (Claude Code, Hermes, OpenCode): `references/*.md` is copied next to `SKILL.md`.
- Single-file agents (Cursor, Windsurf, Copilot, Cline, Aider, Codex, Gemini, Roo, Reasonix, AGENTS.md): the reference files are appended to the one file under their own headings.
- Remote install downloads `SKILL.md` and every reference file, and fails if any download fails.
- Copilot and AGENTS.md files are shared with your own instructions. noidea writes only between `<!-- noidea:start -->` and `<!-- noidea:end -->` markers; reinstalling updates that block and leaves the rest of the file alone.
- Uninstall (`-u`) removes `SKILL.md`, `references/` and the skill folder for skill-folder agents. For Copilot and AGENTS.md it removes only the marked block, and deletes the file only if nothing else is left. `-u -a` removes it from every agent.

### Remote Install (via curl)

```bash
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash -s -- -t cursor -g
```

Remote installs download `SKILL.md` and all `references/` files first and abort with a non-zero exit if any fail. Set `NOIDEA_REF=<tag-or-commit>` to pin a version (default: `main`), e.g. `curl -fsSL … | NOIDEA_REF=<commit-sha> bash`.

To upgrade an existing install, add `-f`. Without it the installer asks before overwriting (it reads your answer from the terminal), and skips the file if there is no terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash -s -- -f
```

### Uninstall

```bash
./install.sh -u                  # Remove from Claude Code (default)
./install.sh -u -t cursor        # Remove from Cursor
./install.sh -u -t claude -g     # Remove global install
./install.sh -u -a               # Remove from every agent in this project
```

## Usage

Invoke the skill with:

```
/noidea
```

Or just say:

- "brainstorm some project ideas"
- "what should I build?"
- "I don't know what to build"
- "find opportunities in healthcare AI"
- "给我灵感"
- "痛点分析：远程办公"

No details are required. The skill picks focused or explore mode from your input.

## Example Output

```
Assuming (from your repo: TypeScript, GitHub Actions): solo dev, weekend to 2 weeks, learning plus small income. Say the word to change.

SAFE
[1] InvoiceNag — Freelancers chase late invoices by hand; a CLI drafts and schedules
    polite reminders from a CSV [Finance][CLI][Weekend hack] [Inferred]
    For freelance designers, the day an invoice turns 7 days overdue.

STRETCH
[4] PRReadme — Reviewers skim huge PRs; a GitHub Action posts a "what changed and why"
    summary comment [Dev Tools][Extension][1-2 weeks] [Sourced: <HN thread URL>]
    For small teams, when a PR passes 400 changed lines.

WILD
[7] ShelfLife — Households throw away food because expiry dates live on packages;
    a receipt-photo bot tracks them [Daily Life][Bot][1 month] [Inferred]
    For solo renters, right after a grocery run.

Top 3 for you: #1 (ships this weekend), #4 (matches your repo), #7 (best story)

Reply with a number, "more like #4", "different direction", "surprise me" or "combine #1 #4".
```

A deep-dive card then ends with a validation experiment, for example: "Post a mock-up in two freelancer communities. Success: 10 replies asking for access. Kill: fewer than 3 in 48 hours."

## Design Principles

Lessons borrowed from open-source skills such as Anthropic's skill-creator and obra/superpowers:

- **Progressive disclosure**: `SKILL.md` stays short; lenses, research, scoring and domain seeds live in `references/` and load only when needed.
- **Concise SKILL.md with a pushy description**: the description is the trigger, so it lists many English and Chinese phrasings.
- **Produce first, then ask**: brainstorming skills often ask many questions first. noidea inverts that and asks at most one optional question after the ideas.
- **Specificity gate**: ideas without a named user and trigger moment are dropped, which removes generic "AI-powered X for Y" output.
- **Honest evidence**: `[Sourced: <url>]` or `[Inferred]` labels, and no invented links or statistics.
- **Short curated rounds**: 9 ideas in 3 tiers read in two minutes, and reacting is easier than describing.

## Repository Structure

```
noidea/
├── SKILL.md          # Core skill: flow, output format, constraints
├── references/       # Loaded on demand
│   ├── lenses.md     # Idea lenses and specificity gate
│   ├── research.md   # Search queries and evidence labels
│   ├── deep-dive.md  # Deep-dive card and 48-hour validation
│   ├── scoring.md    # Scoring matrix and recommendations
│   └── domains.md    # Domain seeds for explore mode
├── install.sh        # Multi-agent installer (copies or inlines references/)
├── README.md / README_CN.md
├── CONTRIBUTING.md
├── CHANGELOG.md
└── CLAUDE.md
```

## Contributing

Contributions welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

Ways to contribute:

- Add domain seeds to `references/domains.md`
- Improve lenses and the scoring rubric
- Add case studies of real projects built from noidea
- Translate to additional languages

## License

MIT © 2026 — See [LICENSE](LICENSE) for details.

## Acknowledgments

Built for [Claude Code](https://claude.ai/code) — the AI-powered CLI for software engineering.
