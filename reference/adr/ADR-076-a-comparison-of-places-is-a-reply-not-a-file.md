# ADR-076: A comparison of places is a reply, not a file

- **Status:** Accepted (2027-01-02)
- **Deciders:** repo maintainer
- **Driving work:** #2181, under #1241, in the *A plain-words idea reaches a shortlist for a new trip*
  milestone. `ADR-031` § 2 sent the question here.
- **What its words mean.** The *hub* is the agent that brings the research together. A *comparison* is
  what it says about places while a trip is still an idea: for each, the case for it, what it gives up,
  who it suits best, and whether to go, consider or skip. The *ranked list* is the file `/trip ideas`
  writes from what travellers say they would love and would rather skip.
- **What this record is not.** It adds no command and changes nothing that a page shows.

## Context

The hub's prompt asks for a comparison while a trip is in `IDEATION`, and names no file for it.
`ADR-031` § 2 found this. It gave the comparison no place on the page, and left open whether it should
have a file. It set two terms for one: the file would be a new class, and what the hub says there is not
held to what the private page may show.

Who can get a comparison from a command was not written down. This is how the planner works:

- **A group still choosing cannot.** `/trip plan`, `/trip replan` and `/trip reorder` are what start the
  hub, and each refuses until a destination is recorded. `/trip ideas` runs while none is, and never
  starts the hub. No step takes the places on the ranked list to the hub or to the research agents.
- **A trip in `IDEATION` with a destination recorded can,** through `/trip plan`. It gets the hub's view
  of that place. Where the words recorded still hold a choice, such as "Lisbon or Porto", they count as
  a destination, and the hub compares the two.
- **By then the page has moved on.** It drops the ranked list once a destination is recorded, because
  the question the list answers is settled (`ADR-031` § 2).

So while the page asks where to go, no command can compare places. Somebody can still ask in the chat,
and what comes back is a reply there as well. Once a command can compare, the page no longer asks.

## Decision drivers

- **Money and a person's needs never reach the page** (`ADR-030` §§ 2 and 5). In `IDEATION` no check
  reads free text for them before a page goes out.
- **The ranked list holds the travellers' own words.** It carries no research and invents no place.
- **A file needs something that writes it.**
- **Fewer moving parts,** and the choice that is cheaper to undo.

## Options considered

1. **A file, and a command that compares places before one is chosen.** Rejected here: it is a new thing
   for the planner to do, with research on several places in each run, and not a home for something it
   already writes. It stays possible, and Decision 4 says what it would owe.
2. **A file that nothing writes yet.** Rejected: if the page shows it, every page of a group still
   choosing is built with a part missing. If the page does not, it is a class with no writer and no
   reader.
3. **The useful parts, carried by the ranked list.** Rejected: what a place is like, its season and how
   hard it is to reach would be looked up or invented, and the list does neither. It may carry no money
   and no need. An entry can also be a kind of place, with nothing yet to compare.
4. **A file that the group never sees.** It would still be there the next day. Rejected: one narrow path
   would write it, the research behind it is already kept by the agents that did it, and a new kind of
   file moves every list that counts them. `ADR-062` § 7 keeps a file for the person, because a trip whose
   shape is open meets that step on the way to its first plan. Only a trip that has a destination and is
   still an idea meets this one.
5. **No comparison in the hub's prompt.** Rejected: `/trip plan` runs in that state, so the hub would not
   be told what to give back.
6. **A reply, saved in no file.** Chosen.

## Decision

1. **The comparison is a reply.** In `IDEATION` the hub answers with its view of the place recorded or,
   where the words recorded still hold a choice, with a comparison. `/trip plan` shows that answer to the
   person who ran it, whole, and says that it was not saved. That exposes nothing new: whoever runs the
   planner can already open the plan, the cost file and the traveller model. The answer is for them, and
   is not to be pasted to the group.
2. **No file holds it.** The hub puts it in no file, and writes no `outputs/final-itinerary.md` in
   `IDEATION`. That file is the plan, which the page is built from in the plan modes. The research behind
   the comparison stays in the files of the agents that did it. What the person decides from it can be
   kept with `/trip-record log`.
3. **So it has no place on the page.** The page is built from files. That also keeps out a cost or a
   need, which a comparison may hold and the page may not.
4. **This answers what `ADR-031` § 2 left open, and changes nothing decided there.** The comparison has no
   place on the page, now by decision. Its two terms bind any later record that gives a comparison a
   file: it is a new class, and its writer leaves out, whole, whatever `ADR-030` § 2 keeps off the page.
5. **A group still choosing sees the ranked list,** as before.

## Consequences

- **Nothing a group sees changes,** and nothing is done to a trip already on file or to a page already
  published.
- **The group cannot compare places on its page.** The list says who would love a place and who would
  rather not. It does not say what the place is like, when to go, how hard it is to reach, or what is
  given up by choosing it. That is the price of this decision.
- **The answer is given once.** It ends with the chat. A second run makes a new one, which may differ.
- **Recording "Lisbon or Porto" as the destination gets a comparison, and takes the ranked list off the
  page.** Nothing takes its place: today that page is its opening banner and any notice about a change.
  That is how the field is read, and this record leaves it so.
- **It rests on the hub following its prompt.** No check watches a run.
- **What this makes false elsewhere,** and changes with it: the hub's prompt, which names no home; the
  ideation agent's, which says that the places on its list go on to be compared; `CLAUDE.md` § *Modes*;
  `skills/trip/SKILL.md` § *plan*, which left open whether this run leaves a plan behind; and one line of
  `ADR-031` § *Consequences*, which gave the comparison no place on the page *until* a later card.

## References

- [ADR-030](ADR-030-what-the-private-site-may-show.md) — § 2, what the page may show; § 5, an out value
  stays out wherever it is carried; § 6, what is checked before a page goes out.
- [ADR-031](ADR-031-site-phase-model.md) — § 2, which found the comparison and set the two terms, and
  § *Consequences*.
- [ADR-034](ADR-034-site-build-admission.md) — what a page is built from before a plan.
- [ADR-062](ADR-062-where-a-trips-shape-is-chosen.md) — the choice of a trip's shape,
  which comes after the destination and has its own step.
- `agents/05-hub-planner.md` and `agents/destination-ideation.md` — § *Mode Behavior*.
- `skills/trip/SKILL.md` — § *plan*, § *ideas*. `CLAUDE.md` — § *Modes*.
- `reference/site-layout-spec.md` — § 9.2, what the page shows in each state.
- `reference/trip-resolution.md` — `G6` and `G7`, how a destination is read and what each command admits.
