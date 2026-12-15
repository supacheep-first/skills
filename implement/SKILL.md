---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
---

Implement the work described by the user in the spec or tickets.

Use /tdd where possible, at pre-agreed seams.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

Once done, use /code-review to review the work.

Commit your work to the current branch.

## Working a ticket loop

When the work comes from a set of tickets (`/to-tickets`), they are a **build loop**, not a checklist. Open `HOW-TO-WORK.md` next to them first: it holds the board, the rules, and the answers earlier sessions already got from the user.

The loop runs in one of three **modes**, set by a `**โหมด:**` line in `HOW-TO-WORK.md`. No such line means **normal mode**, with the user there to answer. `**โหมด:** autopilot` means the user is away and nobody answers mid-loop; the file's own autopilot sections then run the loop. `**โหมด:** hermes <name>` means a hermes session named `<name>` runs the loop and handed you one ticket: read [HERMES.md](HERMES.md) before step 1; it replaces the steps it names, and nothing of autopilot applies. Wherever a step below splits by mode, read the mode from the file with `grep -m1 '^\*\*โหมด:\*\*' <the HOW-TO-WORK.md path you were given>`, never from memory; a grep that can't open the file says nothing about the mode.

Everything below applies **inside this loop only**. It says nothing about how to work outside it.

1. **Take one ticket from the frontier** — open, every blocker closed, unclaimed, and not waiting on the user (`**Status:** รอ first — …`, see the end of **Stop and ask**). A waiting ticket isn't closed, so every ticket it blocks waits too. If the user named one, use that.
2. 🔴 **Decide who builds it — before you open a single source file.** A ticket from `/to-tickets` is defined work by construction (What to build · acceptance criteria · traps · a spec it points at), so the default is to **hand it to the specialist dev agents, one per repo, launched in parallel** — not to build it yourself. Check the project's own agent registry for who those are.
   Build it yourself only when the spec is still forming as you go; **if you choose that, write the reason into the ticket's `Rounds`** so the next session can see it was a decision, not a drift. Building it yourself, read **§ The ladder** of `~/.claude/skills/ponytail/SKILL.md` before the first line of code — the dev agents read it on their own; you don't. Read that section only; invoking `/ponytail` would govern the whole session, and its no-essays rule would gut the `Rounds` and the report.
   **This step is worthless after the fact.** Read source first and delegation always *feels* uneconomical — the context is already in your head. That feeling is an artifact of the order you opened files in, not evidence about the work.
   You still own everything else: the three gates, the review, the feature map, closing the ticket, and shutting the agents down when it closes.
3. **Claim it before any work**: write your name *and today's date* into **Assignee**. A claim dated before today is dead — take the ticket, don't wait for anyone to release it. Then name the session `<slug>-issue-<NN>` (see **Name the session**).
4. Build the whole vertical slice: it has to be demoable on its own.
5. **Pass all three gates, in order. A failed gate means staying on this ticket, never moving to the next one**, until it passes or the ticket waits on the user (end of **Stop and ask**).
   - **Gate 1** — this repo's runnable check is green.
   - **Gate 2** — `/code-review` leaves no blocker. Pass the spec's path yourself if the review can't find it. **Append what it found to the ticket, one line per round** (`round 1: <finding>`) — the next round reads that line instead of relying on memory.
   - **Gate 3** — an e2e spec covers *this ticket's own* behaviour and passes **against `local`** (the project's own local e2e command). The `dev`/staging variant of that command is the user's own command to re-run after a PR/deploy — not a gate you wait on. `local` usually has no fixtures of its own: copy the `dev` env file into a `local` one (gitignored) and point only the base/API URLs at localhost — the local backend typically still hits the same shared dev database (VPN/tunnel, whatever this project uses), so the fixture data is valid there too. A plain spec file: no report, no screenshots, no PDF. Extend an existing flow or helper before writing a new file; what you leave behind is the regression asset the end-of-feature DoD run reuses instead of writing from scratch. Portable by construction: never import a hardcoded browser-attach helper (one that needs a specific machine's Chrome left open — that's for the DoD/CI-only run), read every value through the project's own e2e env module (no new ad-hoc `process.env` names), and data the spec cannot create itself goes through that project's env-var-per-target convention.
     The ticket's own e2e spec misses what the diff breaks next door, so the same `local` run also takes the e2e folders the project's `AGENTS.md` names for this diff: those paired with the files it touches, plus any it runs on every ticket. Shared code in the diff, or a file those rules don't place, means the whole suite, as that `AGENTS.md` scopes it. Before the first edit, run the folders the ticket will touch and note `passed` / `skipped` in `Rounds`: green also means no more `skipped` than that.
     A ticket with no user-facing behaviour (a prefactor, one batch of a wide refactor) writes no new spec: the gate is the folder run above, still green.
     When the ticket or `HOW-TO-WORK.md` names another gate 3 for this ticket's type (a backend or docs ticket), that one replaces this gate.
6. **Stop for the user's check before closing** when the ticket hits either case below; a ticket that hits both shows both in one stop. Every other ticket goes on to step 7.
   - **Its `เหตุที่เสี่ยง:` line names a risk category** (find the line with `grep '^เหตุที่เสี่ยง:'`; the categories are the **Risk categories** table in `~/.claude/skills/to-tickets/SKILL.md`, so a `screen`-only line goes on: the user saw that Shape in the quiz). Show, in this order:
     1. The approved Shape against what was built (call stack · file tree · signatures), each difference from the Shape first. Draw it as a diff of the views in `~/.claude/skills/show-me/SKILL.md` § Views (read that section from the file: the skill is user-invoked, so it can't be called from here), with every name taken from the branch (`git diff --stat`, then the hunks behind each part drawn), never from the Shape.
     2. The raw diff of only the hunks each named category covers, as the project's `AGENTS.md` maps them. No such map → ask the user in this stop which paths each category covers, and write the answer into `HOW-TO-WORK.md`'s `## Answers already given`.
     A `schema` ticket stops here even though **Database shape** (§ Stop and ask) stopped it before the migration: that stop showed a proposal, this one shows the SQL that will run.
   - **It is the map's first screen ticket** (defined in `to-tickets`): the lowest-numbered ticket whose `เหตุที่เสี่ยง:` line has `screen`. Leave the app running the way the project's `AGENTS.md` runs a screen with no backend, and give the user its URL and 2–3 things to try. No such section → ask the user how, and write the answer into `## Answers already given`.
   Once the user answers, shut down every server you started for the user: the e2e config starts its own and would attach to one left running. The user says ok → step 7. The user asks for changes → the ticket stays open: one line per change in `Rounds`, `round N: first อ่าน: <the change>` for what reading found and `round N: first ลอง: <the change>` for what trying found, `N` the next round number, exactly that form since `## Build status` counts it by grep; then fix, pass the three gates again, and stop here again.
   In autopilot mode nobody is there to check, so start nothing for the user and don't wait: the ticket waits in `รอ first` (end of **Stop and ask**) with the reason `อ่าน diff: <its categories>`, `ลองใบแรก`, or both joined by ` · `. The stop itself runs when the user comes back. In hermes mode: [HERMES.md](HERMES.md) § Step 6.
7. Refresh the feature map and record anything that cost unreasonable time as a gotcha, then close the ticket.
8. **One ticket per session** in normal mode. Stop there and report; the next session takes the next frontier ticket. End the report with the command to start it, copied from `HOW-TO-WORK.md`, path relative to the workspace root (`/implement .egghead/…/HOW-TO-WORK.md`), never absolute. In autopilot mode the session takes ticket after ticket, as the file's autopilot sections say. In hermes mode: [HERMES.md](HERMES.md) § Ticket end.

**A ticket waiting in `รอ first` comes back** when the user answers in a new session: the loop's command from `HOW-TO-WORK.md`, the ticket number, and the answer when the ticket waits on a question. Claim it. The user is here, so until this ticket closes, step 6 and **Stop and ask** run for it as in normal mode. For a check (`อ่าน diff` · `ลองใบแรก`), run step 6's stop now. For a question, write the answer into `## Answers already given`, bring back the work parked for it (its line in the ticket says where), and go on from the step that stopped. Once the user has answered, delete the ticket's row from `## รอ first` and set **Status** back to `ready-for-agent` until it closes. After that ticket, carry on in the file's mode.

When the frontier is empty, don't take more work. Tickets still waiting in `รอ first` → stop, and leave `## Build status` to the session that closes the last of them: the `## รอ first` table is what the user reads. Every ticket closed → first run the whole-app e2e that `~/.claude/PIPELINE.md` § DoD ตอนจบ asks for before DoD; a fix ticket it opens goes on the frontier, so the loop isn't done: take that ticket. Once the run needs no fix ticket, write the **`## Build status`** section at the end of `HOW-TO-WORK.md`, with that run's result, and stop.

`## Build status` opens with two outcome numbers the user reads when the work closes:

- **Planning time** — **Planning started** → **Planning ended**, from the map these tickets came from (`../map.md` beside `issues/`), or from `issues/01-<slug>.md` for `/small-feature` work. Either line missing → `not recorded`.
- **Changes of mind after the build** — the count of `round N: first อ่าน:` and `round N: first ลอง:` lines in every ticket's `Rounds`: `grep -hE '^[-* ]*round [0-9]+: first (อ่าน|ลอง):' <issues dir>/*.md | wc -l`. Beside it, write: `counts the times the user found a problem, not the effort spent reading`.

### Name the session

The session that claims a ticket names itself `<slug>-issue-<NN>` (`<slug>` = the feature dir, `<NN>` = the ticket's number prefix), so parallel sessions can be told apart. Only the claiming session, never a subagent.

1. Read the current name: `grep -h '"custom-title"' ~/.claude/projects/*/"$CLAUDE_CODE_SESSION_ID".jsonl 2>/dev/null | tail -1 | jq -r .customTitle`
2. Empty → rename. Already the target → nothing to do. Any other name → **ask the user first**; never replace it on your own. In autopilot mode the target is `<slug>-autopilot`, set once when the session enters the loop, since it takes many tickets; any other name stays as it is, since nobody is there to ask.
3. Rename the cmux tab now, and queue `/rename` for the end of this turn: one typed mid-turn is not submitted, and the claiming turn often runs the whole ticket.
   ```sh
   cmux rename-tab --surface "$CMUX_SURFACE_ID" <slug>-issue-<NN>
   nohup sh -c 'cmux events --name agent.hook.Stop --no-ack | { grep -q -m1 "\"surface_id\":\"$CMUX_SURFACE_ID\"" && sleep 1 && cmux send "/rename <slug>-issue-<NN>\n"; }' >/dev/null 2>&1 &
   ```
   No `$CMUX_SURFACE_ID` (not in cmux) → end your report with `/rename <slug>-issue-<NN>` for the user to type.

### Bring the environment up yourself

Gate 3 drives a real browser, so the app has to be running. Do this before the gate, and **read the failure before touching any code**:

1. Ask the running app first (health endpoint / the port the app serves).
2. No answer → start the backend **in the background**, then poll that endpoint until it answers or ~90s pass.
3. Still nothing → read the startup log and split the cause:
   - **can't reach the database** (VPN, network, credentials) → **stop and tell the user.** Never edit code over this.
   - anything else → report what the log said, then stop.

**Gate 3 red while Gate 1 is green is an environment suspicion first, a code suspicion second.** Chasing it as a code bug is the worst failure mode of an unattended run.

### Stop and ask — these are not yours to decide

- **Database shape**: a new file under `db/migration/`, a new `@Column` / `@SequenceGenerator`, anything that changes a legacy table. Report it, don't write it.
- **A better path than the ticket's Shape.** Found mid-build, by you or a dev agent: ask before the code changes, showing the change as a diff of the Shape's views (the same § Views as step 6), then write the approved change back into the ticket's `## Shape`, its `เหตุที่เสี่ยง:` line included.
- **Another repo's code.** The path you're about to edit lives outside the repos this ticket belongs to: its own, plus any its Shape names with a branch in `HOW-TO-WORK.md`. A document the ticket or its Shape names is part of the ticket, whoever owns it: the user approved it there.
- **Another team's documents.** You may fix the spec of the feature you are building (its own `api-spec.md` / `business-logic.md`) when a gate proves it wrong — that is how a discovery here reaches the people upstream. You may not touch documents another team owns.
- **`git push`.** Committing is fine; publishing is the user's call. (This is a rule of this loop, not a rule about pushing in general.)
- **The same review blocker twice.** Two rounds on one finding means the ticket is wrong, not the code. Stop.
- **An e2e spec that has to create or modify real data.** Ask once, before writing it; **write the answer into `HOW-TO-WORK.md`** so later tickets read it instead of asking again.

Whenever one of these, a stop in **Bring the environment up yourself**, or the check in step 6 needs the user:

- **Normal mode:** ask, and wait. The session ends before the user answers → **clear your name from Assignee** and write one line in the ticket saying what blocked it, so it returns to the frontier carrying its reason.
- **Autopilot mode:** nobody answers mid-loop, so never wait and never guess. Close the agents working on it, park any unfinished work as `HOW-TO-WORK.md` says (a check from step 6 has none: its work is committed), clear your name from Assignee, write that line, and set the ticket waiting: `**Status:** รอ first — <reason>`, the reason being step 6's, or else the question or blocker in one line. Add its row to `HOW-TO-WORK.md`'s `## รอ first`, then take the next frontier ticket.
- **Hermes mode:** [HERMES.md](HERMES.md) § Asking.
