---
name: idea-forge
description: "Structured opportunity discovery and idea generation. Scans a specific domain or explores broadly to surface actionable project ideas with feasibility analysis. Use when user says 'brainstorm', '找idea', '头脑风暴', 'find ideas', 'find opportunities', '痛点分析', 'pain point analysis', '给我灵感', 'give me inspiration', or wants to discover what to build next."
---

# Idea Forge — Structured Opportunity Discovery

Turn pain points into actionable project ideas through a two-stage process: broad discovery → deep validation.

## Modes

- **Focused mode**: User specifies a domain (e.g. "remote work tools", "solo dining", "SMB finance") → deep dive within that domain
- **Explore mode**: User has no direction → multi-dimensional scan across life, work, health, efficiency, entertainment, finance

Detect mode from user input. If a domain is mentioned, use focused mode. If the user says something like "I don't know what to build" or "give me some inspiration", use explore mode.

## Workflow

```
[Context Collection] → [Stage 1: Idea List] → [User Picks] → [Stage 2: Deep Dive + Ranking]
```

---

## Phase 0: Context Collection

Before generating anything, ask the user these 3 questions (one message, concise):

1. **Your capabilities** — What's your tech stack or skill set? (e.g. frontend dev / full-stack / non-technical / have a team)
2. **Time budget** — How much time can you invest? (weekend experiment / a few hours per week / full-time)
3. **Goal** — What are you optimizing for? (learning / solving your own problem / making money)

Wait for answers before proceeding. These answers shape the relevance of all subsequent output.

If the user explicitly skips or says "just start" / "随便来", use sensible defaults (full-stack dev, weekend budget, learning goal) and note the assumptions.

---

## Phase 1: Idea Discovery (Stage 1)

### Information sourcing

Attempt web search or browsing to scan recent trends, discussions, and pain points in the target domain (or across domains in explore mode). If web search fails, returns no results, or tools are unavailable, fall back to training knowledge and clearly note: "⚠️ Based on knowledge up to [cutoff date], recommend validating trends independently."

For each search attempt, do 2-3 targeted queries per domain. Effective search strategies:

- "[domain] pain points 2025/2026 reddit" — find real complaints
- "[domain] tools comparison" — identify gaps in existing solutions
- "indie hacker [domain] projects" — see what's already working small-scale

If results are thin, supplement with training knowledge rather than forcing output from insufficient data.

### Output format

Generate ideas in this compact format:

```
[#] Name — One-sentence pain point + solution logic [Domain][Form][Time Window]
```

**Tags:**

- **Domain**: The domain category (e.g. Food & Drink, Productivity, Health, Social, Education, Finance, Dev Tools)
- **Form**: Product form (e.g. App, Chrome Extension, CLI, SaaS, Bot, API, Course, Hardware)
- **Time Window**: Estimated time to MVP (e.g. Weekend hack, 1-2 weeks, 1 month, 3 months+)

### Quantity

- **Focused mode**: 15–20 ideas
- **Explore mode**: 30–40 ideas

### After listing

Ask the user to choose one of two low-friction paths:

1. **Self-select**: "Tell me which numbers or directions interest you, and I'll do a deep dive on those."
2. **AI-select**: "Let me auto-select the top 3 best recommendations based on your profile and time budget."

**STOP HERE. Wait for the user to reply with numbers, directions, or a request for automatic recommendations before proceeding to Stage 2.**

---

## Phase 2: Deep Dive (Stage 2)

For EACH idea the user selected, provide a full breakdown with these 6 modules:

### Module structure (per idea)

#### 1. Project Name & Positioning

One sentence: what it is, who it's for, what problem it solves.

#### 2. Core Features & Implementation Path

- Key features (3-5 bullet points)
- Recommended tech stack / tools
- Step-by-step path for the user's skill level (reference their Phase 0 answers)

#### 3. Real Pain Point Scenario

A vivid, specific scenario (2-3 sentences) showing a real person experiencing the pain this solves.

#### 4. Business & Practical Value

- Monetization model (subscription / one-time / freemium / ad-supported / pure utility)
- Estimated time/money savings for the user or their customers

#### 5. Competitors & Differentiation

- 2-3 existing solutions or closest alternatives
- What gap remains or how this idea differentiates

#### 6. MVP Definition

- The absolute minimum version that validates the core hypothesis
- Estimated build time (given user's stated time budget)
- One clear metric to know if it's working

---

## Phase 2 Finale: Priority Ranking

After all deep dives, provide TWO decision aids:

### A. Evaluation Matrix

| Idea | Technical Feasibility | Market Timing | Differentiation | ROI | Total |
| ---- | --------------------- | ------------- | --------------- | --- | ----- |

Score each dimension 1-5. Briefly justify the scores in a footnote.

### B. Scenario-Based Recommendations

Provide 3-4 conditional recommendations:

- "If you only have a weekend to quickly validate → pick X, because..."
- "If you want to build a defensible long-term product → pick Y, because..."
- "If you want to see revenue fastest → pick Z, because..."
- "If you want to maximize learning value → pick W, because..."

---

## Tone & Style

- Be direct and opinionated — don't hedge everything
- Use concrete examples, not abstract advice
- Match the user's language (Chinese input → Chinese output, English → English)
- Ideas should be specific enough to act on, not vague categories
- Favor "boring but validated" over "exciting but impossible"

## Constraints

- Never recommend ideas that require regulatory licenses the user likely doesn't have (medical devices, financial services) without explicitly flagging this
- Never present ideas as "guaranteed to work" — always frame as hypotheses to validate
- If in explore mode, ensure diversity across at least 4 different domains in the idea list
- If the user wants to restart or pivot ("换个方向" / "let's try something else"), return to Phase 1 with the new direction without re-asking Phase 0 questions
