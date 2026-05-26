# Contributing to Idea Forge

Thanks for your interest in improving Idea Forge.

## Ways to Contribute

- **New domain templates** — Add specialized knowledge for domains like healthcare, education, fintech
- **Scoring improvements** — Improve the evaluation matrix dimensions and scoring logic
- **Case studies** — Share real projects built from Idea Forge suggestions (what worked, what didn't)
- **Translations** — Translate the skill to additional languages
- **Bug reports** — If the skill produces poor suggestions or gets stuck, open an issue

## How to Submit Changes

1. Fork the repo
2. Make your changes to `SKILL.md`
3. Test the skill locally in Claude Code
4. Open a pull request with a clear description of what changed and why

## Testing Your Changes

Copy your modified `SKILL.md` to your local skills directory:

```bash
cp SKILL.md ~/.claude/skills/idea-forge/SKILL.md
```

Then invoke the skill in Claude Code and verify it behaves as expected.

## Guidelines

- Keep the two-stage workflow intact (discovery → deep dive)
- Maintain the compact idea format: `[编号] Name — Pain + Solution [领域][形态][时间窗口]`
- Preserve both Chinese and English trigger phrases
- Add new sections rather than removing existing ones unless there's a clear reason
- Follow the existing tone: direct, opinionated, concrete

## Code of Conduct

This project follows the [Contributor Covenant](CODE_OF_CONDUCT.md). Be respectful and constructive.
