---
name: small-feature
description: Small feature that fits one session, built with care — confirm the goal, sweep for reuse, write one ticket with a branch table, one goldfish read, red tests, then hand off to /implement. Bigger than one session → /wayfinder.
disable-model-invocation: true
---

# small-feature

The front half of a small feature: it ends with one ticket, a frozen red suite, and the `/implement` command. Building, the three gates, DoD and the MR belong to `/implement` and the pipeline (`~/.claude/PIPELINE.md`) — this skill stops before them.

Three roles, as in `review-spec` (Elephant-Goldfish Model): **Elephant** is this session — it holds the chat, writes the ticket and the tests, writes no feature code. **Goldfish** is the `goldfish` agent — fresh context, reads only the ticket. **Human** decides.

**Stops** — the loop waits for the user at step 0's goal and at step 4's table. Everywhere else it flows.

**Project facts** — screen repos, repos whose branch must be asked, the feature map and its check, sibling repos, where gate commands live — come from `.claude/small-feature.md`, the first found walking up from the working directory. Read it before step 0. Where it and this skill disagree, the file wins. No file → the generic wording below.

## 0. Goal

Run `date '+%F %R'` before anything else: that is **Planning started**, kept for the ticket in step 3. `/implement` reports planning time in `## Build status` from the two times on the ticket.

Invoke `grilling`. State the feature as one falsifiable sentence — who does what, sees what, and what sits outside — and get the user's yes.

- Screen work: ask for the Penpot file link and frame now; they go into the ticket.
- Name the branch per repo the work touches. A repo whose branch the project file says to ask: ask before any checkout.
- More than one agent session can hold, or fog the conversation cannot clear → stop and propose `/wayfinder`, naming the fog.

**Done when** the user has confirmed the sentence and the branch per repo.

## 1. Reuse sweep

In order: the project's feature map, if it has one → grep for the helper or component that already does it → the sibling repo, if any → a live call: the real API response, and more than one row of real data. Keep the edge values the live call turns up (nulls, legacy formats); they become rows in step 3.

Every addition passes: needed now? · already in the codebase? · stdlib, platform or an installed dependency does it? Reuse as far as an export or visibility change gets you; a new signature that touches more than 5 places goes to the user. Code that looks unused gets reported, not deleted.

Then collect the **constraints** — what binds the approach, found now so step 2 never plans around a rule it has not read:

- Rules: every `AGENTS.md` on the path to each file you will touch, root and nested, plus the `docs/` rules those files name. Keep each rule that touches this feature, with its path.
- Tooling: for any approach the rules or the linter may refuse (a call during render, a banned pattern), run a 5-line prototype through the repo's lint and typecheck now, not at build.
- Library surface: for each behaviour the goal needs from a shared component, name the prop or signal that gives it. None → a new-API decision for the user in step 2.
- Environment: ports the tests need free, mock flags, the login route, the Penpot connection, branch state.

**Done when** each reuse line reads `reuse <what> (path:line)` or `new <what> — nothing above covers it`, and each constraint reads `<source path> — <rule or fact>`.

## 2. Plan

Invoke `grilling`, scoped to the approach and how much to reuse. A question of intent — who it belongs to, what they should see, whether it can be cut, how far is enough — goes to the user; code answers the rest.

**Done when** each decision has the user's answer, recorded as `(first <date>)`.

## 3. Ticket

Pick `<slug>` and read `.egghead/.wayfinder/<slug>/` first if it exists — it is another feature's work: take a new slug or ask.

Write two files there, absolute paths in every brief:

- `issues/01-<slug>.md` — the `<local-ticket-template>` block in `~/.claude/skills/to-tickets/SKILL.md`, with `**Planning started:** <step 0's time>` under the title. The body stands alone, since the goldfish reads nothing else: What to build · reuse lines from step 1 · a `## Constraints` section from step 1 · traps · Penpot link and frame · **branch table** (rule · branch · input · expected · test case · fixture — rules come from steps 0 and 2, edge values from step 1). Gate lines carry the commands for this ticket's kind from the project's `AGENTS.md`.
- `issues/HOW-TO-WORK.md` — as `to-tickets` §5 describes: entry command, frontier and claim rules, gates, branch per repo, and `## Answers already given` holding step 2's answers. Add `## กับดัก` for what steps 1–2 cost time to learn.

**Done when** the ticket carries **Planning started**, every table row has a rule and an expected value, and the test-case column is empty.

## 4. Goldfish — Readiness

Run `git -C <repo> status -sb` per repo and write the right ref in the list when the branch differs from step 0's. Spawn one `goldfish` agent with no `model` and no `name`:

- Brief: the Readiness brief from `~/.claude/skills/review-spec/SKILL.md § Briefs`, with one line before it: `ใบงานนี้คือ spec ที่ต้องตรวจ: <TICKET>`.
- `<READING_LIST>`: the ticket, each repo touched, the contract docs and BRD it names. Leave out `HOW-TO-WORK.md`.

Filter the report as `review-spec § Filter`: one state per finding, each citation a path you opened. Show the user the table and the findings together, in batches of at most 5 (format: `review-spec § Walk the user through it`). Answers that add behaviour become new table rows. The user can skip this step; the row then reads `ข้าม (first สั่ง)`.

Append to the ticket:

```markdown
## Goldfish

| goldfish | finding | ถึงผู้ใช้ | เปลี่ยนใบ | subagent_tokens |
|---|---|---|---|---|
```

**Done when** every ต้องตัดสิน has an answer, accepted fixes are in the ticket, the answers are in `## Answers already given`, and the user has seen the final table.

## 5. Red

Write one test per table row, in the repo's own test location: unit for logic, a Playwright spec row for screen behaviour. Run each. A row is **red** when the run reaches its assertion and the assertion fails (expected X, received Y). An error thrown before that point — an unresolved import, a TypeError on a function that does not exist, a timeout in setup — is red for the wrong reason: a broken test looks identical to missing code. A new module gets a signature-only stub in the same commit so the run reaches the assert. Read each assert against the row's expected; an assert that accepts any value where the row names one lets a wrong build go green. A fixture enters the table after one real use; one that writes shared data needs the user's yes.

A row whose expected is behaviour that already exists, and that the build must keep, starts green. Mark its test-case column `guard: <test path>` and read the assert: it must fail if that behaviour changed. A row meant to be red that runs green is no guard — the assert is too loose, or the code already does it and step 1 missed it. Fix the test, or tell the user the row is already satisfied.

A row with no test reads `uncovered: <why> → proven by <what>`.

Do not freeze while the ticket has no `## Constraints` section.

Commit the tests as one commit on the work branch (`commit-message` skill), never `--no-verify`. A hook that rejects the commit stops the skill and goes to the user. Write the sha into the ticket as `frozen @<sha>`. The implementer changes code until these pass; a test that must change comes back here with the reason.

**Done when** every row went red for its own reason, is a `guard` whose assert you read, or reads `uncovered` — and the ticket carries the frozen sha. Guards stay green through the whole build.

## 6. Hand off

Run `date '+%F %R'` and write `**Planning ended:** <that time>` under **Planning started** in the ticket.

The session ends here — building starts in a new one. First line of the report: `รอคุณ: พิมพ์คำสั่งใน session ใหม่`, then:

```
/implement .egghead/.wayfinder/<slug>/issues/HOW-TO-WORK.md
```

Add one line on what follows: `/implement` builds and passes the gates, writes `## Build status`, then DoD, then the MR. Nothing is pushed.
