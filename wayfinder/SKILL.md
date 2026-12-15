---
name: wayfinder
description: Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on your issue tracker, and resolve them one at a time until the way to the destination is clear.
disable-model-invocation: true
---

A loose idea has arrived, too big for one agent session, and wrapped in fog: the way from here to the **destination** isn't visible yet. Wayfinding is about finding that way, not charging at the destination. This skill charts the way as a **shared map** on the repo's issue tracker, then works its **decision tickets** (questions whose resolution is a decision, not slices of a build to execute) one at a time until the route is clear.

The destination varies per effort, and naming it is the first act of charting: it shapes every ticket. It might be a spec to hand off and iterate on, a decision to lock before planning starts, or a change made in place like a data-structure migration. The map is domain-agnostic: engineering work, course content, whatever fits the shape.

## Plan, don't do

Wayfinder is **planning** by default: each ticket resolves a decision, and the map is done when the way is clear, with nothing left to decide before someone goes and does the thing. The pull to just do the work is usually the signal you've reached the edge of the map and it's time to hand off. An effort can override this in its **Notes**, carrying execution into the map itself, but absent that, produce decisions, not deliverables.

## Refer by name

Every map and ticket is an issue, so it has a **name**: its title. In everything the human reads (narration, the map's Decisions-so-far), refer to it by that name, never by a bare id, number, or slug. A wall of `#42, #43, #44` is illegible; names read at a glance. The id and URL don't vanish; a name wraps its link, but they ride _inside_ the name, never stand in for it.

## The Map

The map is a single issue on this repo's issue tracker, labelled `wayfinder:map`, the canonical artifact. Its tickets are child issues of the map.

The map is an **index**, not a store. It lists the decisions made and points at the tickets that hold their detail; a decision lives in exactly one place, its ticket, so the map never restates it, only gists it and links. The one exception is a [default](#defaults): it has no ticket, so its line in Decisions-so-far is the whole record.

**Where the map, its child tickets, blocking, and frontier queries physically live is tracker-specific.** The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`. Consult the tracker doc's "Wayfinding operations" section for how _this_ repo expresses them. If no tracker has been provided, default to the local-markdown tracker: the map at `.egghead/.wayfinder/<slug>/map.md`, one file per ticket in `tickets/` beside it. `/to-tickets` later writes its build tickets into `issues/` in the same dir.

### The map body

The whole map at low resolution, loaded once per session. Open tickets are **not** listed: they are open child issues, found by query.

The body opens with **Planning started** (below any frontmatter); **Planning ended** goes into Destination status at arrival. Take both from `date '+%F %R'`, never from your own sense of the time: `/implement` reports the span in `## Build status`.

```markdown
**Planning started:** <YYYY-MM-DD HH:MM, from charting step 1>

## Destination

<the goal in three lines, in the user's own words: the problem · who hits it · how success is measured>

<what reaching the end of this map looks like: the spec, decision, or change this effort is finding its way to. One or two lines; every session orients to it before choosing a ticket.>

## Notes

<domain; skills every session should consult; standing preferences for this effort>

## Decisions so far

<!-- the index: one line per closed ticket, enough to judge relevance, then zoom the link for the detail the ticket holds; a default has no ticket, so no link -->

- [<closed ticket title>](link): <one-line gist of the answer>
- ค่าตั้งต้น: <the value, and what it decides>

## Destination status

<!-- see "Arrival": written once, by the session that finds the frontier and the fog both empty. Absent until then. -->

## Not yet specified

<!-- see "Fog of war": in-scope fog you can't ticket yet; graduates as the frontier advances -->

## Out of scope

<!-- see "Out of scope": work ruled beyond the destination; closed, never graduates -->
```

### Tickets

Each ticket is a **child issue** of the map; the tracker's issue id is its identity. Its body is the question, sized to one 100K token agent session:

```markdown
## Question

<the decision or investigation this ticket resolves>
```

Each ticket carries a `wayfinder:<type>` label, one of `research`, `prototype`, `grilling`, `task` (see [Ticket Types](#ticket-types)).

A session **claims** a ticket by assigning it to the dev driving the map, **first**, before any work, so concurrent sessions skip it. That assignee _is_ the claim: an open, unassigned ticket is unclaimed.

Blocking uses the tracker's **native** dependency relationship: essential because it renders the frontier _visually_ in the tracker's own UI, so the human sees what's takeable without opening the map. Only a tracker that lacks native blocking falls back to a body convention. A ticket is **unblocked** when every ticket blocking it is closed; the **frontier** is the open, unblocked, unclaimed children, the edge of the known.

The answer isn't part of the body; it's recorded on resolution (see [Work through the map](#work-through-the-map)). Assets created while resolving a ticket are linked from the issue, not pasted in.

### The overview

`overview.html` is the map drawn as a picture, for a reader who never saw the chat. It sits in the map's dir (on a remote tracker, linked from **Notes**), so the slug is picked at its first draw. The first draw comes from the goal and a look at the code; every later one from the tickets and Decisions-so-far. It holds nothing of its own: a decision still lives only in its ticket. Build it through the `artifact-design` skill, in the layout below.

**Write it in Thai STE100** (ASD-STE100 adapted to Thai), every word a reader sees, SVG labels included: read [`THAI-STE100.md`](THAI-STE100.md) before the first draw and before every redraw, whichever session makes it. The page carries the rule to its next editor: keep this comment right after `<title>`, and add it to a page that lacks it.

```html
<!-- ภาษา: ASD-STE100 ฉบับไทย · อ่าน ~/.claude/skills/wayfinder/THAI-STE100.md ก่อนแก้ข้อความในหน้านี้ -->
```

The layout:

1. **Top:** one sentence on what the page explains · a three-state status key (decided · deciding · undecided) · a terms-used box, one term per line.
2. **Now vs destination**, the first section: a who-calls-whom architecture picture, now on the left with ✕ on each present problem, the destination on the right with ✓. Under it, the database tables the work touches, split into **add · change · read**. The database leads because its expected pain is the highest. The project's `AGENTS.md` names where table and column names come from; when nothing is touched, say so.
3. **One topic per section:** one SVG of the mechanism · 3–5 bullets · a row of status chips, each naming a ticket with its number. Letters on the picture match the bullets under it.
4. **Undecided parts** stay in the same picture, drawn with a dashed outline.
5. **What we need from others:** a table of what · from whom · what happens without it.
6. **Appendix:** the decisions table, the facts surveyed, and what's out of scope, inside `<details>` at the end of the page.

**Redraw whenever the map changes** (a decision, a default, new tickets), never once at the end: change the picture, bullets and chips of the section the change touches, in Thai STE100, or add a section of the same shape for a new topic. The page stays a picture; a table growing in its body turns it into minutes.

## Ticket Types

Every ticket is either **HITL** (human in the loop, worked _with_ a human who speaks for themselves) or **AFK**, driven by the agent alone. A HITL ticket only resolves through that live exchange; the agent never stands in for the human's side of it (a grilling agent that answers its own questions has broken this). The one carve-out is a [default](#defaults), which never becomes a ticket.

- **Research** (AFK): Reading documentation, third-party APIs, or local resources like knowledge bases to surface a fact a decision waits on. Resolved by a subagent that calls the Skill tool with "research". Use when knowledge outside the current working directory is required.
- **Prototype** (HITL): Raise the fidelity of the discussion by making a cheap, rough, concrete artifact to react to (an outline, a rough take, a stub, or UI/logic code) by calling the Skill tool with "prototype". Links the prototype as an asset. Use when "how should it look" or "how should it behave" is the key question.
- **Grilling** (HITL): Conversation. The usual case. Always call the Skill tool twice, for "grilling" and "domain-modeling".
- **Task** (HITL or AFK): Manual work that must happen before a _decision_ can be made: nothing to decide, prototype, or research, but the discussion is blocked until it's done. Signing up for a service so its API can be judged, provisioning access, moving data so its shape can be seen. This is the one type that _does_ rather than decides, and it earns its place by unblocking a decision, not by delivering the destination. The agent drives it alone where it can (AFK); otherwise it hands the human a precise checklist (HITL). Resolved when the work is done; the answer records what was done and any resulting facts (credentials location, new URLs, row counts) later tickets depend on.

## Defaults

A technical question that is cheap to reverse and touches no risk category (the table in `to-tickets` step 3) gets a **default** instead of a ticket: propose a value in one line and move on, without grilling. Record it in Decisions-so-far as an unlinked line opening `ค่าตั้งต้น:`; the user can change it at any time.

A question of intent goes to the user every time, risk category or not: who should see what, what is allowed, whether it can be cut, how far is enough. Spend the grilling on those and on the high-pain questions.

## Fog of war

The map is _deliberately_ incomplete: don't chart what you can't yet see. Beyond the live tickets lies the **fog of war**: the dim view of decisions and investigations you can tell are coming but can't yet pin down, because they hang on questions still open. Resolving a ticket clears the fog ahead of it, graduating whatever's now specifiable into fresh tickets, one at a time, until the way to the destination is clear and no tickets remain.

The map's **Not yet specified** section is where that dim view is written down: the suspected question, the area to revisit later. It's the undiscovered frontier _toward_ the destination: everything here is in scope, just not sharp enough to ticket. Write as loosely or as fully as the view allows; it doubles as a signpost for collaborators reading where the effort is headed.

**Fog or ticket?** The test is whether you can state the question precisely now, _not_ whether you can answer it now.

- **Ticket when** the question is already sharp, even if it's blocked and you can't act on it yet.
- **Not yet specified when** you can't yet phrase it that sharply. Don't pre-slice the fog into ticket-sized pieces: it's coarser than a ticket, and one patch may graduate into several tickets, or none, once the frontier reaches it.

**Not yet specified** excludes what's already decided (Decisions so far), what's already a live ticket, and what's out of scope (the next section).

## Out of scope

Fog only ever gathers _toward_ the destination. The destination fixes the scope, so work beyond it is **out of scope**: it isn't fog, and it doesn't belong in **Not yet specified**. It gets its own **Out of scope** section on the map: work you've consciously ruled out of _this_ effort. Scope, not sharpness, lands it here.

Out-of-scope work never graduates (the frontier stops at the destination), so it returns only if the destination is redrawn, and then as a fresh effort, not a resumption.

Ruling something out of scope is a scoping act, not a step on the route. When a ticket that already exists turns out to sit past the destination (mis-scoped in while charting, or exposed by a resolution), **close it** (a closed ticket is unambiguously off the frontier) and leave one line in the **Out of scope** section: the gist plus why it's out of scope, linking the closed ticket. It stays out of **Decisions so far**, which records the route actually walked; a scope boundary isn't a step on it.

## Arrival

Closing the last ticket is not arrival. The map is done only when **both** are empty: no open tickets, and nothing left in **Not yet specified**. A frontier that has run dry while fog remains means the fog was never graduated, not that the way is clear.

At arrival the map gets one final section, **Destination status**. It says whether the destination was reached, points at the artifacts that _are_ the destination, and hands whatever is left to a named owner. Without it the next reader finds a wall of closed tickets and no way to tell what to do with them.

```markdown
## Destination status

**Planning ended:** <YYYY-MM-DD HH:MM, when this section is written>

**<Reached | Reached, with a caveat | Redrawn>.** <one or two lines: what now exists, and where it lives>

| What's left | Where | Owner |
|---|---|---|
| <residue that is no longer wayfinding> | <file, ticket, or spec section> | <person or team> |
```

Leftovers land in that table, never back in a ticket: an open question the destination artifact already carries (leave it there and link it), a discovery that belongs to another team (hand it off), a chore too cheap to ticket. **Don't reopen the map to hold them.** If a leftover turns out to need a decision after all, the destination was drawn too small: say so, and chart a fresh map rather than resuming this one.

Writing **Destination status** is the whole of that session's work, the mirror of charting: neither resolves a ticket.

## Invocation

Two modes. Either way, **never resolve more than one ticket per session**, with the exception of research tickets.

### Chart the map

User invokes with a loose idea, often with a source document (a BRD, a brief) behind it.

1. **Draft the goal.** Run `date '+%F %R'`: that is **Planning started**. Read the source (with none, the idea itself) and draft the goal in three lines: the problem · who hits it · how success will be measured. Under them, point at what the source leaves unsaid and where it contradicts itself. The user rewrites the lines in their own words; the gaps are where their thinking starts. **Done when** the user has given back all three lines: their wording, not your draft, opens **Destination**.
2. **Choose the road.** Judge the size from the goal and a quick look at the code. Size follows the `/small-feature` bar alone: work that fits one agent session and has no fog is small. Propose `/small-feature` for it; the user decides and starts it, carrying the goal over. A wrong call is cheap, since each road hands over to the other. **Done when** the user has picked the road; `/small-feature` ends this skill.
3. **Draw the overview** (see [The overview](#the-overview)), so the rest of charting happens over a picture; its destination side comes from the goal and stays dashed until step 4. **Done when** it is published with its top and its now-vs-destination section.
4. **Name the destination.** Call the Skill tool twice, for "grilling" and "domain-modeling", to pin down what this map is finding its way to: the spec, decision, or change. The destination fixes the scope, so it's settled before the frontier.
5. **Map the frontier.** Grill again, **breadth-first** this time: fan out across the whole space rather than deep on any one thread, surfacing the open decisions and the first steps takeable now. Settle the low-pain technical ones as [defaults](#defaults) on the way.
6. **Create the map** (label `wayfinder:map`): **Planning started** on top, Destination and Notes filled in, Decisions-so-far holding only the defaults, the fog sketched into **Not yet specified**.
7. **Create the tickets you can specify now** as child issues of the map, then wire blocking edges in a **second pass** (issues need ids before they can reference each other). Wiring sorts them into the frontier and the blocked; everything you can't yet specify stays in the fog: the **Not yet specified** section. Redraw the overview.
8. **Fire the research subagents.** For each `research` ticket you just created, spin up a subagent that calls the Skill tool with "research" to resolve it in parallel, capturing its findings on a throwaway `research/<name>` branch with a context pointer from the ticket.
9. Stop: charting is one session's work; it hand-resolves nothing.

### Work through the map

User invokes with a map (URL or number). A ticket is **optional**: without one, you pick the next decision, not the user.

1. Load the **map**: the low-res view, not every ticket body.
2. Choose the ticket. If the user named one, use it. Otherwise take the first frontier ticket in order. **Claim it**: assign it to yourself before any work, then name the session `<slug>-ticket-<NN>` (see **Name the session**).
3. Resolve it. **Zoom as needed**: fetch the full body of any related or closed ticket on demand; call the Skill tool for whichever skills the `## Notes` block names. If in doubt, call the Skill tool twice, for "grilling" and "domain-modeling".
4. Record the resolution: post the answer as a **resolution comment**, **close** the issue, and **append a context pointer** to the map's Decisions-so-far.
5. Add newly-surfaced tickets (create-then-wire), settling the low-pain technical ones as [defaults](#defaults) instead; graduate any fog the answer has made specifiable, clearing each graduated patch from **Not yet specified** so it lives only as its new ticket. If the answer reveals that a ticket (this one or another) sits beyond the destination, **rule it out of scope** rather than resolving it on the route. If the decision invalidates other parts of the map, update or delete those tickets. Then redraw [the overview](#the-overview).
6. **Check for arrival.** If the frontier is now empty, graduate what remains in **Not yet specified**; if nothing remains there either, you have arrived: write **Destination status** (see [Arrival](#arrival)) and stop.

The user may run unblocked tickets in parallel, so expect other sessions to be editing the tracker concurrently.

### Name the session

The session that claims a ticket names itself `<slug>-ticket-<NN>` (`<slug>` = the map's dir, `<NN>` = the ticket's number prefix), so parallel sessions can be told apart. Only the claiming session, never a subagent.

1. Read the current name: `grep -h '"custom-title"' ~/.claude/projects/*/"$CLAUDE_CODE_SESSION_ID".jsonl 2>/dev/null | tail -1 | jq -r .customTitle`
2. Empty → rename. Already the target → nothing to do. Any other name → **ask the user first**; never replace it on your own.
3. Rename the cmux tab now, and queue `/rename` for the end of this turn: one typed mid-turn is not submitted, and the claiming turn often runs the whole ticket.
   ```sh
   cmux rename-tab --surface "$CMUX_SURFACE_ID" <slug>-ticket-<NN>
   nohup sh -c 'cmux events --name agent.hook.Stop --no-ack | { grep -q -m1 "\"surface_id\":\"$CMUX_SURFACE_ID\"" && sleep 1 && cmux send "/rename <slug>-ticket-<NN>\n"; }' >/dev/null 2>&1 &
   ```
   No `$CMUX_SURFACE_ID` (not in cmux) → end your report with `/rename <slug>-ticket-<NN>` for the user to type.
