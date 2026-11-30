---
name: fix-bug
description: Fix bug loop — confirm the goal with the user, reproduce with a failing test, find root cause, plan the fix, turn every rule branch into a red test, delegate to a specialist agent, review, loop to green, then hand off for DoD evidence or a live test. Use when the user reports a concrete bug (repro steps, a ticket, a hotfix branch) and wants it fixed and shipped, or when a bug turns up mid-session during other work — not for open-ended diagnosis (diagnosing-bugs) or a trivial one-line fix.
---

# fix-bug

For a reported bug with a fix to ship — not the ba→sa→wayfinder pipeline, which is for scoping new
feature work. Two entry points:

- **Fresh** — a bug report, ticket, or hotfix branch, nothing dug into yet. Start at 0.
- **Mid-flight** — a bug turns up while doing other work and root cause is already clear from that
  work. Still open with 0, then skip straight to 3; write the repro test alongside or after the fix
  instead of before it.

Eight steps, in order. Each ends red or green, plan or no plan — checkable, not vibes.

**Project facts** — which agent takes which layer, which repos are siblings, what the evidence exit
is — come from **`.claude/fix-bug.md`**, the first found walking up from the repo (a workspace of
several repos keeps one at its root). Where it and this skill disagree, the file wins. No file →
the generic defaults written below.

**Stops** — the loop waits for the user at step 0's goal, step 3's plan, and wherever a skill or
the project file asks for a yes (a PR/MR draft). Everywhere else it flows: the next step starts in
the turn the previous one finishes, and a turn ends on a result, a question at one of those stops,
or work still running — named, with where it stands (a queue position, an agent's task).

## 0. Confirm goal

Invoke `grilling` before touching anything: state the bug as one falsifiable sentence — symptom,
expected vs. actual, and how far the fix should reach (this exact report, or the whole class of
it) — and get the user's confirmation or correction. The repro test in step 1 is this goal made
executable; don't write it until the goal is settled.

## 1. Repro — go red

Write a test that reproduces the reported symptom before touching the fix. Run it: it must fail
for the reported reason, not just fail. No repro test is possible (a pure UI/visual bug) → say so
and move to Root.

Certify it before any fix: read what it asserts against the step-0 sentence — an assert weaker
than the goal (a success toast, not the saved row) lets a wrong fix go green. You certify; tell the
user only about an assert that looks off. This test is the first row of step 4's branch table; the
suite freezes there, once every branch has its row.

## 2. Root

Read the real code and real data — grep, DB, logs — over the first plausible story. Two checks
that pay for themselves:

- **Sibling check** — if this codebase runs structurally similar modules or repos side by side
  (e.g. an admin variant and a people-facing variant of the same feature), check whether the
  sibling already solved the same problem before concluding a fix needs a schema change or new
  plumbing, and reuse its approach.
- **Live check** — an assumption about "how the data always looks" is a guess until a live query
  confirms it across more than one row. Keep the edge values it turns up (nulls, legacy formats,
  codes nothing resolves) — they become rows in step 4.

Root is done when you can point to the exact mechanism producing the failure, with evidence, not
inference. Genuinely unclear after a real look → `diagnosing-bugs` is the deeper loop for that;
come back here with a mechanism in hand.

## 3. Grill — plan the fix

Invoke `grilling`, scoped to the decisions this fix actually needs: which approach, how much to
reuse vs. rewrite, and — if a second, unrelated bug turned up in Root — whether it bundles into
this fix or splits into its own ticket (splits into `handoff` to write up).

## 4. Branches — every rule red before the fix

The decisions from steps 0 and 3 are rules, and each rule splits into **branches**: the case it
holds and the case it lets through. Root's live check adds the edge values real data carries. Lay
them out as one table — branch · input · expected · test case · fixture — with step 1's repro as
the first row.

Done when every row either names a test case that went **red** on the unfixed code for that row's
reason, or reads `uncovered: <why> → proven by <what>` (a unit test, code review). A fixture enters
the table only after it has been used once for real (logged in, read back), so a bad fixture
surfaces here rather than mid-review; one that needs a write to shared data is a yes from the user,
asked here.

Certify each case the way step 1 certifies the repro, against its row's expected — an assert that
accepts any value where the row names one lets a wrong fix go green. The certified suite is
**frozen**: the implementer changes code until it passes; a test that genuinely must change comes
back to you with the reason, and you re-certify.

## 5. Delegate

A root cause + a plan + a branch table is a fully-defined ticket — hand it to the specialist agent
for that layer (`backend-dev`, `frontend-dev`, ...), the workspace's default for any fully-defined
ticket. The brief carries the branch table and names the frozen test files.

Implement it yourself when the fix is small enough to finish in a handful of tool calls (≈5) —
writing the fix and its test costs less than briefing an agent. Delegate everything past that size.
Fixing it yourself, read **§ The ladder** of `~/.claude/skills/ponytail/SKILL.md` first (its
root-cause rule included) — the specialist agents read it on their own; you don't. Read that
section only, never `/ponytail`: invoked, it governs the rest of the session.

## 6. Review loop

Run `/code-review`, handing its Spec axis the branch table to check the code against. Send findings back to whoever implemented the fix; they fix, then rerun the
repro test and the wider suite. Repeat until the review is clean and every test is green — done is
"review ran clean," not "review ran."

No cap on rounds. Two rounds failing for the same cause means Root was wrong: go back to step 2
with that failure as evidence, rather than patching a third time.

- **Flaky** — a test that passes and fails on the same code gets one rerun. Still unsure → name it
  unstable and report `not proven` (step 7).
- **Catch up** — once green, bring in the PR/MR's target branch and rerun. Not pushed yet → rebase
  onto it. Already pushed (a follow-up into an open PR/MR) → merge it in, keeping the pushed
  history intact. Red after → back into the loop.

## 7. Close

Report one status, plus one line on what actually ran: `passed` · `not proven` (a gate couldn't
run — environment down, missing fixture) · `failed` · `no code change`.

Before handing off: any doc or feature-map fact this fix made wrong gets fixed now, on the spot —
the workspace already tells you how; this is the checkpoint that stops it sliding to "later."

Then ask which exit: hand off to whatever this project uses for formal test-result evidence (a
DoD/QA agent, if one exists), or invoke `run` to boot the app for a live check. Either ends the
loop.
