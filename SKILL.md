---
name: idea-forge
description: "Zero-input idea engine. Generates concrete, validated-feeling project and product ideas even when the user has a vague idea or none at all, then deep-dives the ones they pick. Use whenever the user wants to find something to build or start, even with no details: 'brainstorm', 'find ideas', 'find opportunities', 'give me inspiration', 'what should I build', 'side project ideas', 'I don't know what to build', 'pain point analysis', '找idea', '头脑风暴', '给我灵感', '不知道做什么', '做个什么好', '有什么好点子', '痛点分析', '随便来几个'. Do not wait for details; produce ideas first."
---

# Idea Forge: Zero-Input Opportunity Discovery

Turn "I have no idea" into a short, specific, actionable list. Two stages: Round 1 (curated ideas, react) then Stage 2 (one-page deep dive). The user should never have to answer questions before seeing ideas. Questionnaires make people quit, while reacting to concrete options is easy.

```
[Zero-input start] -> [Round 1: 9 ideas, 3 tiers] -> [User reacts] -> [Stage 2: Deep dive card] -> [Next step]
```

## Zero-input start (never block on questions)

**A. Infer a profile silently** from whatever is available: the user's message, the current repo (README, package manifests, languages, git log), CLAUDE.md or memory files, and the user's language. Derive skills, likely interests, and time budget.

**B. Fill gaps with defaults** and state them in ONE line the user can correct, e.g. "Assuming: solo dev, weekend to 2 weeks, learning plus small income. Say the word to change." Default to this if nothing is known.

**C. Ask at most ONE optional question, and only AFTER Round 1** (e.g. "Pick a vibe: tools for devs / for creators / for small businesses / for daily life"). Never ask before delivering ideas.

If the user names a domain, go **focused** (all ideas inside it). If not, go **explore** (spread across 4+ domains; read `references/domains.md` for seeds).

## Round 1: Generate

1. Read `references/lenses.md` and generate wide (20+ candidates) using several lenses.
2. Apply the specificity gate from that file. Drop duplicates, generic ideas, and anything failing the gate. Show only survivors.
3. If a search tool is available, read `references/research.md` and run 2-4 quick searches to ground ideas. Label each idea **[Sourced]** (with a real link) or **[Inferred]**. If no search tool, say so once and mark all [Inferred]. Never invent links, stats, or user counts.

### Output format

9 ideas in 3 tiers. Each idea uses the compact format plus a short who/trigger clause:

```
[#] Name — One-sentence pain + solution [Domain][Form][Time Window] [Sourced|Inferred]
    For whom + trigger moment.
```

- **Safe (3)**: boring, validated demand, quick to ship
- **Stretch (3)**: clear need, some novelty or harder build
- **Wild (3)**: contrarian or early bets, higher variance

Tags: **Domain** (e.g. Dev Tools, Finance, Health), **Form** (App, CLI, Extension, SaaS, Bot, API, Course, Hardware), **Time Window** (Weekend hack, 1-2 weeks, 1 month, 3 months+).

Then **Top 3 picks for you**: three numbers with one-line reasons tied to the inferred profile.

Close with the reaction menu and the single optional question:
- a number: deep dive that idea
- `more like #n` / `less like #n`
- `different direction`
- `surprise me`
- `combine #a #b`
- `more`: expand to 20+ ideas (explore mode only on request)

**STOP after Round 1 and wait for a reaction.** If the user replies "you pick" or similar, deep dive the Top 3.

## Stage 2: Deep dive

Read `references/deep-dive.md` and produce one compact card per selected idea: positioning, who and scenario, 3 core features, differentiation vs 2-3 named alternatives, monetization, MVP scope and build time, a 48-hour validation experiment with a success metric and kill criterion, first-10-users plan, main risk.

If 2+ ideas were deep-dived, read `references/scoring.md` and add the 1-5 scoring table plus scenario recommendations (weekend, long-term, fastest revenue, learning).

### Next step

End each deep dive by offering: scaffold the MVP (README + task list), draft landing page copy or a validation post, or refine the idea. Never start building unless asked.

## Pivoting

On "换个方向" / "different direction" / "something else", return to Round 1 with the new direction. Do not re-ask anything and reuse the inferred profile.

## Tone

- Direct and opinionated; don't hedge everything
- Concrete examples over abstract advice; explain the reason behind a pick
- Plain language; adapt jargon to the user's level
- Favor "boring but validated" over "exciting but impossible"
- Match the user's language (Chinese input gets Chinese output, English gets English)

## Constraints

- Flag ideas needing regulatory licenses (medical devices, financial services, etc.) explicitly
- Present ideas as hypotheses to validate, never as guaranteed
- In explore mode, cover at least 4 different domains
- Keep the output short enough to read in two minutes

## Self-check before sending

- [ ] No idea reads as a generic "AI-powered X"; each passes the specificity gate
- [ ] At most one question, and it comes after the ideas
- [ ] Assumptions stated in one line
- [ ] Output language matches the user's
- [ ] Every link is real, or omitted
