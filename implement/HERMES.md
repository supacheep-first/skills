# Hermes mode

`HOW-TO-WORK.md` carries `**โหมด:** hermes <name>`: a **hermes** session named `<name>` runs the loop and handed you one ticket. `<name>` is your user; read it from that line each time you message, since a restarted hermes rewrites it. Everything in `SKILL.md` holds except where a section below names the step it replaces. Nothing of autopilot applies: no heartbeat, no `compact-next.sh`, no autopilot sections.

## One ticket

Take only the ticket number in your command; never pick from the frontier. When it ends (§ Ticket end), stop. The next ticket comes from `<name>`, perhaps into this same session after a `/compact`.

**Name the session** as `SKILL.md` says, with one change: a current name of `<slug>-issue-<other NN>` is this session's own earlier ticket, so rename to the new one without asking.

## Asking

Every point in `SKILL.md` that asks the user (Stop and ask · the environment won't come up · a review blocker twice · a better Shape) goes to `<name>` instead: write the question as one line in `Rounds`, then `SendMessage` `<name>` with the ticket, the question, the options with your recommendation, and each option's cost. Wait for the reply. It comes by `SendMessage` or typed into this session.

- `<name>` answers a fact itself. The reply `park` means the answer has to come from the user: park (§ Park) with the question as the reason.
- The user (first) may type into this session directly. Their answer is final: apply it, and forward it to `<name>` in one line.
- `SendMessage` can't reach `<name>` → wait anyway: hermes reads this screen every 30 minutes.

## Step 6: show, then park

Park instead of waiting (§ Park), reason `อ่าน diff: <categories>`. Then end the turn on the stop itself, drawn exactly as normal mode draws it for a risk category: the views, then the raw hunks. They are the last thing on this screen, since the user reads them in this tab.

The map's first screen ticket: start nothing and leave nothing running, since a held port blocks other maps' gate 3. Park with reason `ลองใบแรก` (both cases: join with ` · `). The app starts when the user comes back to this tab, after `<name>`'s go (§ Back from รอ first).

## Park

1. Close the agents working on the ticket.
2. Work still uncommitted (a question, not a step 6 stop): in each repo the ticket touched, commit it to `<work branch>-wip-<NN>` (a hook refuses → save `git diff` as `<NN>.patch` beside the tickets), then switch back to the work branch. The ticket's one line says where it went.
3. § Ticket end, with `**Status:** รอ first — <reason>`, your name cleared from **Assignee**, and a row in `## รอ first`: `Continue with` = `answer in tab <this session's name>`.

Then the session stays open and idle: `<name>` keeps it for the user.

## Back from รอ first

The answer arrives typed into this tab or forwarded by `<name>`. Typed here → forward it to `<name>` first.

- An ok with nothing to change → close the ticket (step 7, minus the map refresh: § Ticket end) and delete its row in `## รอ first`. This touches no worktree.
- Anything that touches a worktree, a lock or a port (a change asked for, the wip branch brought back, the app started for `ลองใบแรก`) → **wait for `<name>`'s go**: another worker may hold that worktree now. After the go, claim the ticket again and go on as `SKILL.md`'s paragraph on a ticket coming back says. Write each change into `Rounds` as `round N: first อ่าน: …` / `round N: first ลอง: …`. Reaching step 6 again → show, then park again.

## Ticket end

Closed or parked, in this order:

1. The ticket's `Rounds`, with a `gotcha: <what cost time · why>` line for each trap. This replaces step 7's map refresh: `<name>` refreshes the feature map once, at the loop's end.
2. A new item at the end of `## Answers already given`, titled `Left by ticket NN`: what later tickets build on (file · helper · signature · commit sha), real response JSON you got, and each value that differs from the ticket.
3. Shut down every process you started, by PID, and delete its row in `## Env left running`. Free every lock the project's `AGENTS.md` had you take.
4. Close every agent of the ticket, and confirm they are gone.
5. Leave the map's artifact alone: `<name>` is its only publisher.
6. `SendMessage` `<name>`: `ticket NN: done | รอ first — <reason> · <repo>@<sha> …`. Then stop; a step 6 park first draws its stop (§ Step 6).

## Loop end

A command with no ticket number, from `<name>`, means the loop's end: every ticket closed → run the whole-app e2e and write `## Build status` as `SKILL.md` says. A fix ticket that run opens → report it to `<name>` and stop; don't take it.
