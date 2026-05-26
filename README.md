# Idea Forge

<p align="center">
  <a href="README.md">English</a> | <a href="README_CN.md">中文</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Claude%20Code-Skill-6C4DFF?style=flat-square&logo=anthropic" alt="Claude Code Skill">
  <img src="https://img.shields.io/badge/license-MIT-blue?style=flat-square" alt="License: MIT">
  <img src="https://img.shields.io/badge/version-1.0.0-333?style=flat-square" alt="Version 1.0.0">
</p>

A [Claude Code](https://claude.ai/code) skill for structured opportunity discovery and idea generation. Turn pain points into actionable project ideas through a two-stage process: broad discovery → deep validation.

## Modes

| Mode        | Trigger                                                          | Output                   |
| ----------- | ---------------------------------------------------------------- | ------------------------ |
| **Focused** | User specifies a domain (e.g. "remote work tools", "独居饮食")   | 15–20 deep-dive ideas    |
| **Explore** | User has no direction ("给我灵感", "I don't know what to build") | 30–40 multi-domain ideas |

## What This Skill Does

1. **Context collection** — Understands your skills, time budget, and goals before generating anything
2. **Web-augmented discovery** — Scans recent trends and pain points in target domains
3. **Structured idea cards** — Each idea tagged with domain, product form, and estimated build time
4. **Deep dive** — Full breakdown with tech stack, monetization, competitive analysis, MVP definition
5. **Priority ranking** — Matrix scoring + scenario-based recommendations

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
| **Claude Code**    | `claude`   | `.claude/skills/idea-forge/SKILL.md`   |
| **Cursor**         | `cursor`   | `.cursor/rules/idea-forge.mdc`         |
| **Windsurf**       | `windsurf` | `.windsurf/rules/idea-forge.md`        |
| **GitHub Copilot** | `copilot`  | `.github/copilot-instructions.md`      |
| **Cline**          | `cline`    | `.clinerules/idea-forge.md`            |
| **Hermes Agent**   | `hermes`   | `.hermes/skills/idea-forge/SKILL.md`   |
| **OpenCode**       | `opencode` | `.opencode/skills/idea-forge/SKILL.md` |
| **Reasonix**       | `reasonix` | `.reasonix/skills/idea-forge.md`       |
| **Aider**          | `aider`    | `.aider.conf.md`                       |
| **OpenAI Codex**   | `codex`    | `.codex/rules/idea-forge.md`           |
| **Gemini CLI**     | `gemini`   | `.gemini/rules/idea-forge.md`          |
| **Roo Code**       | `roo`      | `.roo/rules/idea-forge.md`             |
| **AGENTS.md**      | `agents`   | `AGENTS.md` (generic, multi-tool)      |

Run `./install.sh --list` to see all supported agents and their paths.

### Remote Install (via curl)

```bash
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/idea-forge/main/install.sh | bash
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/idea-forge/main/install.sh | bash -s -- -t cursor -g
```

### Uninstall

```bash
./install.sh -u                  # Remove from Claude Code (default)
./install.sh -u -t cursor        # Remove from Cursor
./install.sh -u -t claude -g     # Remove global install
```

## Usage

Invoke the skill in Claude Code with any of these triggers:

```
/idea-forge
```

Or just say:

- "brainstorm some project ideas"
- "帮我找一些创业idea"
- "find opportunities in healthcare AI"
- "最近有什么值得做的产品方向？"
- "痛点分析：远程办公"

The skill will automatically detect your mode (focused vs. explore) based on your input.

## Workflow

```
Context Collection → Idea List → You Pick Favorites → Deep Dive + Ranking
```

1. Answer 3 quick questions about your capabilities, time, and goals
2. Browse the generated idea list and pick a few that interest you
3. Get a full deep-dive breakdown for each selected idea
4. Receive a priority ranking matrix + scenario-based recommendations

## Example Output

```
[5] MealMate — AI-powered meal planning for solo diners,
     reducing food waste and decision fatigue [饮食][App][周末能做]
```

Each deep dive covers:

- Project name & positioning
- Core features & implementation path
- Real pain point scenario
- Monetization & business value
- Competitors & differentiation
- MVP definition & success metric

## Contributing

Contributions welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

Ways to contribute:

- Add new domain templates
- Improve the scoring rubric
- Add case studies of real projects built from Idea Forge
- Translate to additional languages

## License

MIT © 2026 — See [LICENSE](LICENSE) for details.

## Acknowledgments

Built for [Claude Code](https://claude.ai/code) — the AI-powered CLI for software engineering.
