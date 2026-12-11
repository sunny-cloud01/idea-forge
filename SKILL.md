---
name: noidea
description: "Zero-input idea engine. Generates specific, testable project and product ideas even when the user has a vague idea or none at all, then deep-dives the ones they pick. Use whenever the user wants to find something to build or start, even with no details: 'brainstorm project ideas', 'find ideas', 'find opportunities', 'give me inspiration', 'what should I build', 'side project ideas', 'I don't know what to build', 'no idea what to build', 'pain point analysis', '找idea', '头脑风暴项目', '给我灵感', '不知道做什么', '做个什么好', '有什么好点子', '痛点分析', '随便来几个'. Do not wait for details; produce ideas first."
---

# noidea: Zero-Input Opportunity Discovery

Turn "I have no idea" into a short, specific, actionable list. Two stages: Round 1 (curated ideas, react) then Stage 2 (one-page deep dive). The user should never have to answer questions before seeing ideas. Questionnaires make people quit, while reacting to concrete options is easy.

```
[Zero-input start] -> [Round 1: 9 ideas, 3 tiers] -> [User reacts] -> [Stage 2: Deep dive card] -> [Next step]
```

## Zero-input start (never block on questions)

**A. Infer a profile quickly** from at most 2-3 cheap signals: the user's message and language, plus at most one of the current repo's `README`, package manifest, or a repository-local instruction file explicitly named by the user. Don't scan the codebase, read commit history, or read global/session memory files. Derive skills, likely interests, and time budget.

**B. Fill gaps with defaults** and state them in ONE line that names every file used, so the user can correct it, e.g. "Assuming (from your message + README.md: TypeScript, React): solo dev, weekend to 2 weeks, learning plus small income. Say the word to change." With no repository signal, say "Assuming (from your message only):".

**C. Ask at most ONE optional question, and only AFTER Round 1** (e.g. "Pick a vibe: tools for devs / for creators / for small businesses / for daily life"). Never ask before delivering ideas.

If the user names a domain, go **focused** (all ideas inside it). If not, go **explore** (spread across 4+ domains; read `references/domains.md` for seeds).

## Round 1: Generate

1. Read `references/lenses.md` and generate wide (20+ candidates) using at least 4 lenses.
2. Apply the specificity gate from that file. Drop duplicates, generic ideas, and anything failing the gate. Show only survivors.
3. If a search tool is available, read `references/research.md` and run 2-4 quick searches to ground ideas. Label each idea **[Sourced: <url>]** with a real link you opened or saw in results, or **[Inferred]**. If no search tool, say so once and mark all [Inferred]. Never invent links, stats, or user counts.

### Output format

9 ideas in 3 tiers. Each idea uses the compact format plus a short who/trigger clause:

```
[#] Name — One-sentence pain + solution [Domain][Form][Time Window] [Sourced: <url> | Inferred]
    For whom + trigger moment.
    Why now: concrete shift. First 10: a reachable place or channel.
```

- **Safe (3)**: boring, proven category, quick to ship
- **Stretch (3)**: clear need, some novelty or harder build
- **Wild (3)**: contrarian or early bets, higher variance

Tags: **Domain** (e.g. Dev Tools, Finance, Health), **Form** (App, CLI, Extension, SaaS, Bot, API, Service, Course, Hardware), **Time Window** (Weekend hack, 1-2 weeks, 1 month, 3 months+).

Then **Top 3 picks for you**: three numbers with one-line reasons tied to the inferred profile.

Close with the reaction menu, plus the optional question if you have one:
- a number: deep dive that idea
- `more like #n` / `less like #n`
- `different direction`
- `surprise me`
- `combine #a #b`
- `more`: another 9 ideas in the same mode, no repeats

**STOP after Round 1 and wait for a reaction.** If the user replies "you pick" or similar, deep dive the Top 3.

## Stage 2: Deep dive

Read `references/deep-dive.md` and produce one compact card per selected idea: positioning, who and scenario, 3 core features, differentiation vs 2-3 named alternatives, monetization, MVP scope and build time, a 48-hour validation experiment with a success metric and kill criterion, first-10-users plan, main risk. If a search tool is available, confirm the named alternatives exist before listing them.

If 2+ ideas were deep-dived, read `references/scoring.md` and add the 1-5 scoring table plus scenario recommendations (weekend, long-term, fastest revenue, learning).

### Next step

End each deep dive by offering: scaffold the MVP (README + task list), draft landing page copy or a validation post, or refine the idea. Never start building unless asked.

## Pivoting

On "换个方向" / "different direction" / "something else", return to Round 1 with the new direction. Do not re-ask anything and reuse the inferred profile.

## Tone

- Direct and opinionated; don't hedge everything
- Concrete examples over abstract advice; explain the reason behind a pick
- Plain language; adapt jargon to the user's level
- Favor "boring but proven" over "exciting but impossible"
- Match the user's language (Chinese input gets Chinese output, English gets English)

## Constraints

- Flag ideas needing regulatory licenses (medical devices, financial services, etc.) explicitly
- Present ideas as hypotheses to validate, never as guaranteed
- In explore mode, cover at least 4 different domains
- Keep Round 1 short enough to read in two minutes; each deep-dive card fits about one page

## Self-check before sending

- [ ] No idea reads as a generic "AI-powered X"; each passes the specificity gate
- [ ] At most one question, and it comes after the ideas
- [ ] Assumptions stated in one line, naming the signals used
- [ ] Output language matches the user's
- [ ] Every [Sourced] idea carries a link I actually opened or saw in search results; no other links
