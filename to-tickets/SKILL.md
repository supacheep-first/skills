---
name: to-tickets
description: Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, published to the configured tracker (edges as text in one file per ticket locally, or native blocking links on a real tracker).
disable-model-invocation: true
---

# To Tickets

Break a plan, spec, or conversation into a set of **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it.

The issue tracker and triage label vocabulary should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

## Process

### 1. Gather context

Work from whatever is already in the conversation context. If the user passes a reference (a spec path, an issue number or URL) as an argument, fetch it and read its full body and comments.

If the reference is a wayfinder `map.md`, or a spec with one beside it, read the map and the spec its **Destination status** points at. The spec holds what to build; the map and its `tickets/` hold the order, the rejected paths and the traps. A map with no **Spec review** section has not been through `/review-spec`; running it is the default. When no part of the spec touches a risk category (step 3), propose skipping it, with a one-line reason; when any part does, ask whether to run it or skip it. Either way the user decides: wait for the answer.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. Ticket titles and descriptions should use the project's domain glossary vocabulary, and respect ADRs in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tickets.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first

</vertical-slice-rules>

Give each ticket its **blocking edges**: the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

**Give a Shape to each ticket that touches a risk category or adds a screen.** A **Shape** is the shape of the code before any of it exists: the decisions the builder would otherwise make silently and the review would catch at the most expensive moment to change them. **Risk categories** are where **expected pain** runs high: the chance a decision changes after the build, times the cost of changing it then. This table is their one definition; other skills point here.

| Word | Touches |
|---|---|
| `schema` | a schema or migration |
| `contract` | a contract another repo consumes |
| `auth` | a permission check, or a path personal data flows through |
| `module` | a module later tickets build on, new or changed |

Such a ticket names its reasons on a plain line, first under `## Shape`: `เหตุที่เสี่ยง:` then each word it touches, plus `screen` for a new screen, joined by ` · ` (`เหตุที่เสี่ยง: contract · screen`). `screen` is not a risk category: a new screen gets a Shape so it reuses the components already there. Every other ticket goes without a Shape and without the line: a copy tweak, a one-off script, a bug with an obvious repro, one batch of a wide refactor.

Draw the Shape from the code as it stands, light enough for the user to argue with in the quiz. It carries the three parts below, each drawn with the view it names from `~/.claude/skills/show-me/SKILL.md` § Views (read that section from the file: the skill is user-invoked, so it can't be called from here):

- **Call stack** of the path the ticket adds or changes, as a call tree diff. The screen's part of the path is a **component tree** diff instead, 5–10 lines: which existing components it reuses, and where each new piece sits.
- **File tree** diff: each new or modified file with one line of responsibility, including every document and contract that describes the behaviour being changed, found by grepping the old value (API contract, README, javadoc, the repo's `AGENTS.md`). A document in another repo listed here is part of the ticket: the builder edits it without stopping to ask.
- **Types and signatures** of each new function, contract or data type on that path, drawn as signatures.

A Shape is complete when every new file, function and type the path needs appears in it. A Shape's new files and helpers are additions and climb the ladder below.

**Every addition climbs the ponytail ladder before it enters a ticket.** An **addition** is anything a ticket tells the builder to bring in: a dependency, plugin, polyfill, helper, abstraction, config option, new file. Stop at the first rung that holds:

1. The spec needs it now, not later.
2. The codebase already has it.
3. The stdlib does it.
4. The platform or framework already in the stack does it natively (a config option of Vite / Next, a browser API).
5. An already-installed dependency does it.

An addition that falls through all five goes in as written. One a rung covers goes in as that rung's answer, unless the source (the spec, the user, a repo being copied) names the addition explicitly: then it goes to the quiz with the rung that covers it, and the user decides. The builder's own ponytail cannot catch these later: a ticket outranks it.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own ticket blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a ticket blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify ticket; green is promised only there.

**The first screen ticket is the one slice that stops short of the backend.** When the map adds a screen, the **first screen ticket** (the first ticket that adds one) is the thinnest path the user can really click: the contract the screen calls, with examples, on the ticket's branch of the contract's repo, plus the screen running against those examples through a mock server that reads the contract. The next ticket wires the real backend, so the user clicks through the screen before any backend exists. That makes it `เหตุที่เสี่ยง: contract · screen`, so it has a Shape; its two repos (contract and app) both get a branch in its Shape and in `HOW-TO-WORK.md` from the start, which makes both part of the ticket. The project's `AGENTS.md` says how to run a screen with no backend.

### 4. Quiz the user

Present the proposed breakdown as a numbered list. For each ticket, show:

- **Title**: short descriptive name
- **Blocked by**: which other tickets (if any) must complete first
- **What it delivers**: the end-to-end behaviour this ticket makes work
- **Covered additions**: each addition the source named that a rung covers, with that rung (`<addition>` — rung 4: `<native option>` covers it). Omit when there are none.
- **Shape**: in full with its `เหตุที่เสี่ยง:` line, when the ticket has one.

Ask the user:

- Does the granularity feel right? (too coarse / too fine)
- For each Shape: is this how you would build it? Now is the cheapest moment to change it.
- Are the blocking edges correct: does each ticket only depend on tickets that genuinely gate it?
- Should any tickets be merged or split further?
- For each covered addition: keep it or take the rung's answer?

Iterate until the user approves the breakdown.

### 5. Publish the tickets to the configured tracker

**Autopilot runs only when the user says so.** The user says the loop will run on autopilot (unattended, nobody answering mid-loop) → follow [AUTOPILOT.md](AUTOPILOT.md): settle its checklist with the user before publishing, then write `**โหมด:** autopilot` and its sections into `HOW-TO-WORK.md`. The user says nothing → write neither: no mode line means normal mode. The user says a hermes runs the loop (`/hermes-implement`) → write no mode line and no hermes or worker sections: hermes writes its own mode line when the loop starts, and `implement/HERMES.md` holds the worker's side. It needs a branch and a worktree per repo in `HOW-TO-WORK.md`, plus what hermes may decide in place of the user, if more than the facts the docs answer.

Publish the approved tickets. **How** depends on the tracker `/setup-matt-pocock-skills` configured; the tickets are the same either way, only the shape of the blocking edges changes:

- **Local files** → write one file per ticket under `.egghead/.wayfinder/<feature-slug>/issues/<NN>-<slug>.md`, inside the same feature dir as the wayfinder `map.md` and `tickets/` (same slug; create the dir if there is no map), numbered from `01` in dependency order (blockers first). Each file's "Blocked by" lists the numbers/titles it depends on. Use the per-ticket file template below: one ticket per file, never a single combined file.
- **A real issue tracker (GitHub, Linear, …)** → publish one issue per ticket in dependency order (blockers first) so each ticket's blocking edges can reference real identifiers. Use the platform's native blocking / sub-issue relationship where it has one; otherwise set each ticket's "Blocked by" to the blocking issues. Apply the `ready-for-agent` triage label unless instructed otherwise; the tickets are agent-grabbable by construction.

Work the **frontier**: any ticket whose blockers are all done, minus anything already claimed (see **Assignee**) or waiting on the user (`**Status:** รอ first — …`, set by `/implement`). For a purely linear chain that means top to bottom.

**On the local-files tracker, also write `.egghead/.wayfinder/<feature-slug>/issues/HOW-TO-WORK.md`** next to the tickets: how to enter the loop (the command to type, path relative to the workspace root, never absolute: `/implement .egghead/.wayfinder/<feature-slug>/issues/HOW-TO-WORK.md`), the frontier rule, the claim rule, the three gates, one ticket per session (on autopilot, the sections of `AUTOPILOT.md` instead), and an ASCII board of the tickets with their blocking edges. It is the first file any session opens; the tickets are the detail behind it.

The template's gate lines are the default. A project whose rules name other commands for a ticket type (a backend or docs ticket) writes those commands into that ticket's gate lines and into `HOW-TO-WORK.md`. Work that crosses repos also gets the branch per repo and the merge order in `HOW-TO-WORK.md`.

Give it a **`## Answers already given`** section. It starts with one line per covered addition the user kept in the quiz, so the builder and the review read it as decided rather than raising it again. Every answer the user hands a session mid-loop goes there too — which environment to test against, whether an e2e spec may create real data, a direction already ruled out. A loop that asks the same question every ticket is no better than doing the work by hand, and no session can remember across the others.

### 6. Close the loop

The tickets are a **build loop**, the mirror of a wayfinder map: one ticket per session (ticket after ticket on autopilot), claim before work, close only through the gates (and the user's ok, on a ticket `/implement` stops for the user's check), repeat until every ticket is closed.

When the last ticket closes, that session runs the whole-app e2e `/implement` describes, then writes a **`## Build status`** section at the end of `HOW-TO-WORK.md` and does nothing else: what now works end to end, which tickets are closed, what is left, and who owns it. Without it the next reader finds a wall of closed tickets and no way to tell whether the feature is shippable.

Anything the loop produced but did not finish (a full DoD report, another team's work, an open question the spec already carries) goes in that section's table, never back into a ticket.

Do NOT close or modify any parent issue.

<local-ticket-template>

# <NN>: <Ticket title>

**What to build:** the end-to-end behaviour this ticket makes work, from the user's perspective, not a layer-by-layer implementation list.

**Blocked by:** the numbers/titles of the tickets that gate this one, or "None (can start immediately)".

**Status:** ready-for-agent

**Assignee:** _(empty = unclaimed. A session claims the ticket by writing its name **and today's date** here before any work; a claim dated earlier than today is dead and the ticket is takeable again — so an interrupted session can never park a ticket forever.)_

- [ ] Acceptance criterion 1
- [ ] Acceptance criterion 2

## Shape

เหตุที่เสี่ยง: <the risk-table words it touches, and screen for a new screen>

_(the Shape approved in the quiz; drop this section when the ticket has none. The builder follows it. A better shape found mid-build goes to the user before the code changes, and the approved change is written back here.)_

## Done when all three gates pass

- [ ] **Gate 1 — runnable check green** (this repo's own bar: typecheck / lint / build / unit tests)
- [ ] **Gate 2 — `/code-review` leaves no blocker**
- [ ] **Gate 3 — an e2e spec covers this ticket's own behaviour and `pnpm test:e2e <spec>` (local) passes, with the folders `/implement` Gate 3 adds** (a plain spec file, no report, no screenshots; extend an existing flow/helper before writing a new file; no `cdp.ts`, values only via `tests/e2e/env.ts`; `local` has no fixtures of its own — copy `.env.dev` into `.env.local`, gitignored, change only the base/API URL to localhost. `pnpm test:e2e:dev` is the user's own command after a PR/deploy, not a gate)
- [ ] **The user's check — the user said ok** _(only on a ticket `/implement` stops before close: a risk category on its `เหตุที่เสี่ยง:` line, or the first screen ticket; drop this line otherwise)_
- [ ] Feature map refreshed, and anything that cost unreasonable time recorded as a gotcha

## Rounds

_(one line per failed review round — `round 1: <finding>` — so the next round reads it instead of remembering it. The same finding twice means the ticket is wrong: stop and ask. A change the user asks for at the check gets its own line: `round N: first อ่าน: <change>` or `round N: first ลอง: <change>`.)_

</local-ticket-template>

<issue-template>

## Parent

A reference to the parent issue on the tracker (if the source was an existing issue, otherwise omit this section).

## What to build

The end-to-end behaviour this ticket makes work, from the user's perspective, not layer-by-layer implementation.

## Acceptance criteria

- [ ] Criterion 1
- [ ] Criterion 2

## Shape

The `เหตุที่เสี่ยง:` line, then the Shape approved in the quiz, when the ticket has one.

## Blocked by

- A reference to each blocking ticket, or "None (can start immediately)".

</issue-template>

In either form, file paths and signatures belong in the Shape, which records a decision the user approved. Everywhere else, avoid specific file paths or code snippets: they go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.
