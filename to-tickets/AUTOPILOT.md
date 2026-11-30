# Autopilot loop

The user said the build loop will run on **autopilot**: unattended, with nobody answering questions mid-loop. Settle the checklist before publishing, then write the sections into `HOW-TO-WORK.md`.

## Before publishing: leave `/implement` nothing to ask

Every question nobody is there to answer parks a ticket. Ask the user now and write each answer into `## Answers already given`, or into the ticket it belongs to. This is done when each line below has its answer, or cannot arise in these tickets.

- The repos each ticket may edit, with branch and base per repo, and the merge order.
- Database: the tables and columns the tickets may add, or none.
- e2e: which database it runs against, and whether it may create data there.
- git: commit · push · MR · merge, each allowed or not.
- Each new name (field · endpoint · env variable), written into the ticket that adds it.
- Each new dependency, kept or replaced.
- Gate 1 and gate 3 as the repos' real commands, per ticket type.
- The gate 3 environment: command · port · health URL · database · env variable names. The ticket that makes gate 3 runnable comes first on the board.
- Each screen ticket's design, or the user's word that there is none.
- Each acceptance criterion with the command that proves it.
- The tickets that need a security review.
- What the builders would otherwise look up: real response JSON, the params the server accepts, signatures of helpers to reuse.
- The spec's open questions: none left.

## Write into `HOW-TO-WORK.md`

Put `**โหมด:** autopilot` on the first line under the title: `/implement` reads the mode with grep. Then add the sections below, with `<slug>` filled in and `<map dir>` as the loop's command writes it (the folder holding `issues/`, relative to the workspace root).

<autopilot-sections>

Nobody answers questions during this loop. A question answered in `## Answers already given` is never asked again; one that isn't goes to `## Stuck`: never guess, never wait.

## Many tickets per session

1. A session entering the loop, including one the user starts to answer a `รอ first` ticket, once: name it (`/implement` § Name the session) and create the heartbeat (`## Wake-ups`).
2. A ticket closed, or waiting in `รอ first`: write it down before the compact, since the next ticket starts from the files alone.
   - the ticket's `Rounds`
   - a new item at the end of `## Answers already given`, titled `Left by ticket NN`: what later tickets build on (file · heading · helper · signature), and each value that differs from the ticket
   - `## Env left running`: PID and port of each process the session started; delete the rows of those it shut down
   - the map's artifact, when it has one: updated and published
3. Frontier empty → `## Loop end`. Otherwise arm the compact, then end the turn:
   ```
   nohup sh ~/.claude/skills/implement/compact-next.sh "$CMUX_SURFACE_ID" '<slug> autopilot: closed tickets · waiting tickets · next frontier ticket' '/implement <map dir>/issues/HOW-TO-WORK.md' >/dev/null 2>&1 &
   ```
   It waits for the turn to end, sends `/compact`, waits for the compact to finish, then sends the `/implement` line, logging to `$TMPDIR/compact-next-<surface>.log`. No `$CMUX_SURFACE_ID` (not in cmux): nothing can type into the session, so skip the compact and take the next ticket in this turn.
4. After the compact, read this file again in full before taking the next ticket; the compact's summary is no substitute. Check with `CronList` that the heartbeat is still there; gone → create it again.

## Wake-ups

- The heartbeat: `CronCreate` every 15 minutes, with this prompt: `heartbeat <slug>: something running (an agent yet to report · a background task · compact-next: the last armed line of $TMPDIR/compact-next-<surface>.log names a live PID and has lines after it) → answer in one line and end the turn · that armed line is the log's last → compact-next missed the turn's end: kill its PID and go on as nothing running · nothing running → read <map dir>/issues/HOW-TO-WORK.md and carry on · loop ended → CronDelete this job`
- End a turn only while something will wake the session: an agent that will report back, a background task still running, or `compact-next.sh` armed. Nothing → keep working in this turn, until `## Loop end` stops the loop.

## Stuck

A ticket is stuck when `/implement` sets it waiting on the user (end of **Stop and ask**), or when a gate is still red after three rounds of fixes.

1. Close the agents working on it, then park the unfinished work so the next ticket starts on a clean tree: in each repo it touched, commit it to `<work branch>-wip-<NN>` (a hook refuses → save `git diff` as `<NN>.patch` beside the tickets) and switch back to the work branch. The ticket's one line says where it went.
2. Set the ticket waiting as `/implement` says.
3. Take another frontier ticket. When the gate 3 environment parked this one, check it before building the next ticket that needs it; still down → park that one too, unbuilt.

## รอ first

One row per ticket waiting on the user. `Waits on` is its `รอ first —` reason. `Continue with` is what the user types: `/implement <map dir>/issues/HOW-TO-WORK.md <NN>` for a check, which the session then shows, or the same plus the answer for a question.

| Ticket | Waits on | Continue with |
|---|---|---|

## Env left running

Kill only the PIDs listed here.

| What | PID | Port |
|---|---|---|

## Loop end

The frontier is empty:

1. Write `## Build status` only as `/implement` says: once every ticket is closed. Tickets still waiting leave it unwritten, and `## รอ first` is what the user reads. Its whole-app e2e opened a fix ticket → the loop isn't over: back to `## Many tickets per session` step 3.
2. Shut down each process in `## Env left running` by its PID.
3. Close every agent the loop started, and `CronDelete` the heartbeat.
4. Never arm `compact-next.sh` again: it would send `/implement` with nothing to take, over and over.
5. Stop.

</autopilot-sections>
