<div align="center">

# noidea

**Got no idea what to build? Say so. Get nine you could start this weekend.**

A zero-input ideation skill for AI coding agents. It turns a vague prompt, or no prompt at all, into specific, testable project ideas, then turns the one you pick into a plan you can validate in 48 hours.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)
[![Version](https://img.shields.io/badge/version-3.0.0-333?style=flat-square)](CHANGELOG.md)
[![Agents](https://img.shields.io/badge/agents-13-6C4DFF?style=flat-square)](#supported-agents)
[![Claude Code Skill](https://img.shields.io/badge/Claude%20Code-skill-D97757?style=flat-square&logo=anthropic&logoColor=white)](https://code.claude.com/docs/en/overview)
[![GitHub stars](https://img.shields.io/github/stars/sunny-cloud01/noidea?style=flat-square)](https://github.com/sunny-cloud01/noidea/stargazers)

**English** · [中文](README_CN.md)

</div>

---

## Why noidea

Ask a chatbot for project ideas and you usually get one of two things: a questionnaire before anything useful happens, or a list of "AI-powered X for Y" that nobody would pay for.

noidea works the other way around:

- **Ideas first, questions later.** It reads the context it already has (your message, your repo, your language), states its assumptions in one line, and shows ideas right away. It asks at most one optional question, and only after the ideas.
- **Specific or dropped.** Every idea must name a target user, the moment they feel the pain, a reason why now is the right time, and where the first 10 users come from. Ideas that fail this check are cut before you see them.
- **Honest about evidence.** When a search tool is available, ideas are grounded in real discussions and labeled `[Sourced: <url>]`. Everything else is labeled `[Inferred]`. No made-up links, quotes or numbers.
- **Built to be tested, not admired.** Each deep dive ends with a 48-hour experiment, a success metric and a kill criterion.

## Quick Start

```bash
# Claude Code: installs into the current project (or globally outside a git repo)
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash
```

Then, in your agent:

```
/noidea
```

Or just say *"I have no idea what to build"* or *"给我灵感"*. That's all the input it needs.

Installing for a different agent? See [Installation](#installation).

## How It Works

```
 ┌──────────────┐    ┌────────────────────┐    ┌────────────┐    ┌─────────────────┐
 │  Zero-input  │ →  │      Round 1       │ →  │  You react │ →  │    Deep dive    │
 │    start     │    │ 9 ideas · 3 tiers  │    │ (one word) │    │ 1-page card +   │
 │ infer & say  │    │ Safe/Stretch/Wild  │    │            │    │ 48h experiment  │
 └──────────────┘    └────────────────────┘    └────────────┘    └─────────────────┘
```

1. **Zero-input start.** noidea builds a quick profile from at most 2-3 cheap signals and tells you what it assumed, for example: *"Assuming (from your message + README.md: TypeScript, GitHub Actions): solo dev, weekend to 2 weeks, learning plus small income."* Correct it in one sentence, or ignore it.
2. **Round 1.** It generates 20+ candidates through several idea lenses (pain mining, why-now shifts, unbundling, manual-to-automated, boring vertical niches and more), filters them through the specificity check, and shows the best 9 in three tiers:

   | Tier | What you get |
   | --- | --- |
   | **Safe** | Proven category, quick to ship |
   | **Stretch** | Clear need, some novelty or a harder build |
   | **Wild** | Contrarian or early bets, higher variance |

   It closes with its **Top 3 picks for you** and why.
3. **You react.** No forms. Reply with a number or a short command (see [Commands](#commands)).
4. **Deep dive.** The idea you pick becomes a one-page card. Compare two or more and you also get a scoring table and a pick for each goal (weekend, long-term, fastest revenue, learning).

**Two modes, chosen automatically:**

| Mode | When | Behavior |
| --- | --- | --- |
| **Focused** | You name a domain ("remote work tools", "独居饮食") | All 9 ideas stay inside it |
| **Explore** | You give no direction ("给我灵感") | Ideas spread across 4+ domains |

## Example

**Round 1** (excerpt):

```
Assuming (from your message + README.md: TypeScript, GitHub Actions): solo dev, weekend to 2 weeks,
learning plus small income. Say the word to change.

SAFE
[1] InvoiceNag — Freelancers chase late invoices by hand; a CLI drafts and schedules
    polite reminders from a CSV [Finance][CLI][Weekend hack] [Inferred]
    For freelance designers, the day an invoice turns 7 days overdue.
    Why now: freelancers increasingly run invoices outside full accounting suites. First 10: two freelance communities.

STRETCH
[4] PRReadme — Reviewers skim huge PRs; a GitHub Action posts a "what changed and why"
    summary comment [Dev Tools][Extension][1-2 weeks] [Sourced: <HN thread URL>]
    For small teams, when a PR passes 400 changed lines.
    Why now: PR size is rising with AI-assisted coding. First 10: GitHub Action users in TypeScript teams.

WILD
[7] ShelfLife — Households throw away food because expiry dates live on packages;
    a receipt-photo bot tracks them [Daily Life][Bot][1 month] [Inferred]
    For solo renters, right after a grocery run.
    Why now: receipt OCR is reliable on commodity phones. First 10: local renter and zero-waste groups.

Top 3 for you: #1 (ships this weekend), #4 (matches your repo), #7 (best story)

Reply with a number, "more like #4", "different direction", "surprise me" or "combine #1 #4".
```

**Deep dive** (you reply `1`, excerpt):

```
## [1] InvoiceNag
Positioning:   A CLI that turns a CSV of unpaid invoices into scheduled, polite reminders,
               for freelancers who don't want a full accounting suite.
Who + scenario: A freelance designer with 6 clients. Invoice #23 is 7 days late, and
               writing "just following up…" for the third time feels awkward.
Core features: CSV import · tone-adjusted reminder drafts · send schedule (day 3 / 7 / 14)
MVP:           Node CLI + SMTP, about 2 days (estimate)
48h validation: Post a mock-up in two freelancer communities.
               Success: 10 replies asking for access. Kill: fewer than 3 in 48 hours.
Main risk:     Invoicing tools already send reminders; the wedge is "no new tool to adopt".
```

The full card also covers differentiation against named alternatives, monetization, and a first-10-users plan.

## Commands

| Reply | Effect |
| --- | --- |
| a number, e.g. `3` | Deep dive that idea |
| `more like #n` / `less like #n` | Steer toward or away from an idea |
| `different direction` / `换个方向` | Fresh Round 1 in another direction, nothing re-asked |
| `surprise me` | Unexpected picks |
| `combine #a #b` | Merge two ideas into one |
| `more` | Another 9 ideas, no repeats |
| `you pick` | Deep dive the Top 3 |

## Installation

### Supported agents

| Agent | Flag | Project path |
| --- | --- | --- |
| **Claude Code** | `claude` | `.claude/skills/noidea/SKILL.md` + `references/` |
| **Cursor** | `cursor` | `.cursor/rules/noidea.mdc` |
| **Windsurf** | `windsurf` | `.windsurf/rules/noidea.md` |
| **GitHub Copilot** | `copilot` | `.github/copilot-instructions.md` (marked section) |
| **Cline** | `cline` | `.clinerules/noidea.md` |
| **Hermes Agent** | `hermes` | `.hermes/skills/noidea/SKILL.md` + `references/` |
| **OpenCode** | `opencode` | `.opencode/skills/noidea/SKILL.md` + `references/` |
| **Reasonix** | `reasonix` | `.reasonix/skills/noidea.md` |
| **Aider** | `aider` | `.aider.conf.md` |
| **OpenAI Codex** | `codex` | `AGENTS.md` (`~/.codex/AGENTS.md` with `-g`) |
| **Gemini CLI** | `gemini` | `GEMINI.md` (`~/.gemini/GEMINI.md` with `-g`) |
| **Roo Code** | `roo` | `.roo/rules/noidea.md` |
| **AGENTS.md** | `agents` | `AGENTS.md` (marked section) |

Run `./install.sh --list` for global paths as well.

### Remote install

```bash
# Claude Code (default)
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash

# Any other agent, e.g. Cursor, globally
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash -s -- -t cursor -g

# Pin a version (tag or commit)
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | NOIDEA_REF=<commit-sha> bash
```

### From a clone

```bash
git clone https://github.com/sunny-cloud01/noidea.git && cd noidea
./install.sh                 # Claude Code
./install.sh -t cursor       # a specific agent
./install.sh -a              # every supported agent in the current project
```

### Options

| Option | Description |
| --- | --- |
| `-t, --target <name>` | Agent to install to (default: `claude`) |
| `-l, --local` / `-g, --global` | Current directory or home directory. Default: the Git project root if inside a repo, otherwise global |
| `-a, --all` | All 13 agents. Outside a git repo it needs `-l` or `-g` |
| `-f, --force` | Overwrite or update without asking |
| `-u, --uninstall` | Remove (combine with `-t` or `-a`) |
| `--list` | Show agents and paths |

### Upgrade and uninstall

```bash
# Upgrade: re-run with -f (without it, the installer asks before overwriting)
curl -fsSL https://raw.githubusercontent.com/sunny-cloud01/noidea/main/install.sh | bash -s -- -f

./install.sh -u              # remove from Claude Code
./install.sh -u -t cursor    # remove from Cursor
./install.sh -u -a           # remove from every agent in this project
```

<details>
<summary><b>What the installer touches</b></summary>

- **Skill-folder agents** (Claude Code, Hermes, OpenCode) get `SKILL.md` plus `references/`, which the agent reads only when needed.
- **Single-file agents** get one file with the references inlined under their own headings.
- **Shared files** (`copilot-instructions.md`, `AGENTS.md`, `GEMINI.md`) often hold your own instructions. noidea writes only between `<!-- noidea:start -->` and `<!-- noidea:end -->`. Reinstalling updates that section; uninstalling removes only that section and deletes the file only if nothing else is left.
- **Remote installs are all-or-nothing.** `SKILL.md` and every reference file are downloaded first. If any download fails, nothing is installed and the script exits non-zero.

</details>

<details>
<summary><b>Upgrading from Idea Forge</b></summary>

noidea was called **Idea Forge** (`idea-forge`) before v3.0.0. Re-run the installer and it migrates for you: the Copilot / AGENTS.md section moves to the new markers, and the old `idea-forge` skill files are removed (it asks first unless you pass `-f`). The command is now `/noidea`. `IDEA_FORGE_REF` still works as an alias of `NOIDEA_REF`.

</details>

## Design Principles

Inspired by open-source skills such as Anthropic's [skill-creator](https://github.com/anthropics/skills/tree/main/skills/skill-creator) and [obra/superpowers](https://github.com/obra/superpowers):

- **Progressive disclosure.** `SKILL.md` stays short. Lenses, research queries, scoring and domain seeds live in `references/` and load only when a step needs them.
- **The description is the trigger.** It lists many English and Chinese phrasings so the skill activates on vague requests.
- **Reacting beats describing.** Picking from nine concrete options is easier than explaining what you want from scratch.
- **Ideas are hypotheses.** Every plan ends with a cheap test and a point at which to stop.

## FAQ

**Does it need internet access?**
No. With a search tool, ideas can be `[Sourced]` from real discussions. Without one, noidea says so once and labels everything `[Inferred]`.

**Does it read my code?**
Only lightly: your message and language, plus at most one repository file: a README, package manifest, or an instruction file you explicitly name. It does not scan the codebase, read commit history, or read global/session memory. The "Assuming" line names every file it used.

**Which language does it answer in?**
Yours. Chinese in, Chinese out; English in, English out.

**Will it start writing code?**
No. After a deep dive it offers to scaffold the MVP, draft landing page copy or refine the idea, and waits for you.

## Project Structure

```
noidea/
├── SKILL.md            # The skill: flow, output format, rules
├── references/         # Loaded on demand
│   ├── lenses.md       # Idea lenses and the specificity check
│   ├── research.md     # Search queries and evidence labels
│   ├── deep-dive.md    # Deep-dive card and 48-hour validation
│   ├── scoring.md      # Scoring matrix and recommendations
│   └── domains.md      # Domain seeds for explore mode
├── install.sh          # Installer for 13 agents
└── README.md · README_CN.md · CHANGELOG.md · CONTRIBUTING.md
```

## Contributing

Contributions are welcome, especially:

- new domain seeds in `references/domains.md`
- better lenses or scoring rules
- case studies of projects you built from a noidea idea (what worked, what didn't)
- support for more agents

See [CONTRIBUTING.md](CONTRIBUTING.md) for the workflow and how to test the installer. Release notes are in [CHANGELOG.md](CHANGELOG.md).

## License

[MIT](LICENSE)
