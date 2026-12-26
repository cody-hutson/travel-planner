# ADR-070: What each trip record is, which key finds it, and how records join, superseding ADR-009 Decisions 2 and 3 in part

- **Status:** Proposed
- **Deciders:** repo maintainer
- **Driving work:** #2973, under #2972, in the *What each trip record is, and how records join, is
  decided* milestone.
- **What its words mean.** A *record* is one thing the planner keeps track of, such as one event or
  one place to sleep. A *key* tells one record from another. An *id* is a key that means nothing by
  itself, such as `evt-3f9a`. Two records *join* when one names the other's key.
- **What this record is not.** It builds nothing. No file, script, prompt line or check exists
  because of it. Decision 14 says when each part takes effect.

## Context

A trip is kept in many files. People and agents can usually tell when a line in one means the same dinner
as a line in another. A script cannot.

- **The plan names nothing by key.** The event table gives every event an id and the plan gives none, so a
  check has to guess from names.
- **Place ids come too late.** The hub gives them out after the research is written. A research entry says
  `venue: unminted` until its own step runs again, which may be never.
- **A wish is found by its exact words,** so a reworded wish is a new wish. `ADR-009` Decision 2 meant
  wishes and needs to have ids, and none was built.
- **A price does not say where it came from.** One from the museum's own page and one from general
  knowledge look the same, and nothing says which wins.

## Decision drivers

- **The plan must read as well as it does today.** Structure never costs the writing.
- **One home for each fact, and one writer for each file** (`ADR-009`).
- **A wrong join is worse than no join.** A pair left apart can be seen. A pair merged by mistake loses
  one of the two silently.
- **It works for anyone's trips,** and for many.
- **No trip under way is disturbed,** and no group is asked to approve an unchanged plan again.
- **Fewer moving parts,** and the choice that is cheaper to undo.

## Options considered

**Who gives a place its id**

1. **The hub, as today.** Rejected: the ids arrive after everything that needs them.
2. **Each research step.** Rejected: steps that run side by side would give one café two ids, and one that
   never runs again would keep its blanks.
3. **An id worked out from the name, address or link.** Rejected: it changes when any of them is
   corrected.
4. **A script, writing the ids into the research files.** Rejected: those files would have two writers.
5. **A script with a file of its own.** Chosen.

**How the plan carries ids**

1. **In sight.** Rejected: travellers would read them.
2. **A list of ids under each day, or at the top of the file.** Rejected: the list and the lines
   drift apart.
3. **A hidden note at the end of the line it belongs to.** Chosen.

**Where a wish keeps its id**

1. **In the traveller's form.** Rejected: a person edits that file by hand and may send it on, so an id
   there is clutter that gets lost.
2. **In the traveller model.** Rejected: it is rebuilt from the forms, so the id would go each time.
3. **In a small file beside the form.** Chosen: a trip already keeps interview entries that way.

## Decision

### 1. The records

| Record | One row is | Key | File | Writer | Read by |
|---|---|---|---|---|---|
| Event | one thing the plan places, or offers instead | `evt-` id | `outputs/event-status.md` | the hub; first rows by enrichment, a status change by `/trip-record event` | scheduling, hub, validator, publish script |
| Place (`Venue`) | one physical place | `ven-` id | `outputs/venue-register.md`, new | the id script | hub, validator |
| Stay | one place the group, or part of it, sleeps | its letter | `trip-context.md` § *Accommodation* | `/trip-record` | transport, scheduling, hub, validator |
| Leg | one arrival, departure or other bookable journey | `leg-` id | `outputs/transport-brief.md` | the transport step | hub, validator |
| Journey time | one measured time between two ends | both ends and the mode, with the date and people where given | the transit table of that file | the transport step | scheduling, hub, validator |
| Finding (`Candidate`) | one research entry about one place | file, dated section and entry name | the research files | the step that researched it | id script, hub |
| Wish (`Desire`) | one thing one traveller wants from this trip | traveller and `wsh-` id | words: the traveller's form; id: `travelers/.<traveller>.wishes`, new | the traveller; for the id, `/trip-record` | the model rebuild's script |
| Need | one limit one traveller has | traveller, category and the words of the need | the traveller's form or person record | the traveller | model rebuild, hub, validator |
| Constraint | one rule the trip keeps | its name | `trip-context.md` | `/trip-record` | every planning step |
| Destination | one place the trip goes to | trip, and the words as typed | `trip-context.md` § *Destination* | `/trip-record destination` | every step |
| Outcome | how one event or stay went | that event's id, or that stay's letter and check-in date | none yet | none yet | none yet |

Trip, Traveller, Person, Group, Day and Origin keep the keys they have. The files keep the names `Venue`,
`Candidate`, `Desire` and `Constraint`. The validator's findings are about the plan, and are something
else. An Outcome is about an event or a stay, never about a person.

### 2. Places

**A script gives out place ids.** Any command that runs research, transport or the hub runs it: after the
research and before the hub, and again after the hub. It alone writes the register. A register row is one
*mention* of a place, with the place's id and how it was matched, and stays from run to run. A mention is
a research entry, a stay, or a row of the event table or of the hub's link table. Ids already on file are
taken in first. Then a mention that matches nothing gets a new id, one that no file holds.

**The register is the source.** The `venue:` line in a research entry only copies what was known when the
entry was written. `unminted` there, or no line, means "no id yet at the time", and nobody updates it
later. Where the line and the register differ, the register wins. A place's name, link and hours stay in
the hub's link table.

**The hub uses the register's ids.** It gives a new one only to a place the register lacks, or where the
script did not run, and the script's next run takes that in. Findings with the same name in one section
are told apart by address. Where that fails they get no id, the script says so, and the hub gives one to
any it places.

### 3. When two mentions are one place

The script joins two mentions in three cases only. The first that applies decides:

1. Both already carry the same id: the register's, or their own file's where the register has none.
2. Both carry a map link holding one map service's own id for the place, and the ids are equal.
3. Their names are equal, and so are their full street addresses. Case, accents and extra spaces are
   ignored, and punctuation counts as a space. Nothing is shortened or spelled out. A name or address that
   is missing, still a form's bracket, or only an area equals nothing.

Different ids from one map service rule out case 3. Everything else stays apart. Where only the name, the
address or a map *search* agrees, or an event's words hold another's whole name, the script lists the pair
for the hub with the reason.

**The hub settles listed pairs** by the tests it uses today, with three changes. Different ids no longer
prove two places. An equal address, or a map search for only an address or an area, no longer proves
one, because shops in one building share it. An event that gives only a name is at the one place with
that name, unless its town, hours or day speak against it. The plan gives that place's address, so a
wrong one is seen. In doubt the hub keeps the pair apart and says so in its open decisions. Where it
finds one place, it writes `ven-… is ven-…` under its link table. The script copies that into the
register, which holds the merge until the hub writes `ven-… is not ven-…`. The id given first stays. The
other points to it and is never given again.

### 4. Journeys

**Leg ids stay with the transport step.** One step writes every leg, in one file, so nothing has to be
matched.

**A row of the transit table is not a Leg.** Its key is what it times. It gets no id, and neither do its
ends. `Stay B` is that stay. Any other end is found only where one place on file has exactly that name.

### 5. Wishes and needs

**A wish keeps its id while it is the same wish.** It gets the id when the form is saved. The file
beside the form holds each id with the words last saved, only to match on. At a later save, equal words
keep the id. Changed words keep it only where the person saving says it is the same wish; the command
shows the pair and asks. Otherwise the old id ends and the new words get a new one. Taking a wish out
ends its id. The rebuild's script hands the ids on with the answers, and the hub gets them in the
traveller projection. A form edited by hand is matched at the next save. Until a form is saved, its
wishes are matched on their words, as today. The same words twice in one form are one wish. A wish given
for a traveller with no form gets its id from the rebuild, in the traveller model, and each rebuild
carries it over until the wish ends.

**A need gets no id.** Its key is the traveller, the category and the words, as when a form and a saved
record are put together today. A need whose words change is a different limit, and a check made against
the old words must not count for the new ones. The form field alone is no key, since one person can fill
it twice. Two needs written as one are one record until somebody splits them. For a person with no form,
the entry in the traveller model is the need, under the same key.

### 6. Ids in the plan

Three kinds of line end in a hidden note:

- **The line that places or offers an event,** the first if there are two: `<!-- evt-3f9a -->`. In a table
  row the note stands in the first cell.
- **A `*Stay:*` line:** the letter of each stay it names, in its order: `<!-- stay-A stay-B -->`. A trip
  with one stay has no such line, and every night is that stay's.
- **A *Transit Notes* line that opens with a clock time and takes people from one place to another:**
  `<!-- from stay-A to evt-3f9a -->`. An end is the first of these that fits: a stay, an event, the
  leg of a flight or train, or `other`. Two journeys on one line take two notes.
  The ends are where people set off and arrive, even where the line's time was measured between other
  places. Such a note then finds no measured time, and a check can say so.

**No id stands anywhere else in the plan.** Where its text has to name a place or an event, as an open
decision may, it gives the name and the address. A note never stands on a heading, and never in the
overview, the booking list, the compliance lines or the open decisions. Every event with a day has one
line, except an `option` the plan does not offer. An event with no day has none. Nor has a stay's own
row, whatever day it gives. The hub is to open its `Event` cell with the stay's letter, which finds it.

One worked day, invented:

```markdown
**Day 3 — June 12, 2027 — Saturday — The harbour, then the hill**
*Stay:* Old harbour to Hill village <!-- stay-A stay-B -->

**Anchor**
Harbour Museum — old harbour — 10:00 AM — 2 hours — Start on the top floor. <!-- evt-3f9a -->

**Food Anchors**
- Lunch: Sail Loft — the bean stew — indoors — booked, 12:30 PM <!-- evt-8c21 -->

**Transit Notes**
- 2:15 PM — Take the hill bus, 40 minutes; bags go underneath <!-- from stay-A to stay-B -->
```

From `evt-3f9a` a script finds the event's row, with its time, status and place id, and from that the link
and every finding about the museum.

### 7. Ids never reach the page

An id is a note about the plan, like the block at the top of the file. So the layout spec lists it among
what is left out, and its plan elements do not change. The page writer leaves ids out, the page check
drops them before it reads a name, and the publish check refuses a page that holds one. Ids name nobody,
so erasure works on the plan as before. It also reaches the wishes file, which is renamed with the form,
and the register, where names are replaced as in the research.

### 8. Older plans, changes and trips under way

| What a reader meets | What it means |
|---|---|
| The table gives the event another day or time | It moved. The table is right and the plan is behind. |
| The plan names an id the table lacks | The event was removed or replaced. The table is right. A replacement has a new id. |
| The table has an event with a day, and a marked plan does not | The plan is behind. |
| The plan has no ids at all | It was written before this. It works as today, and a check says it could not match it. |
| The letter and the words of a `*Stay:*` line name different stays | The words win. The plan is behind for that night. |

So the hub writes every new, moved or removed event into the table, on a reorder too, and always before
the plan. A missing event is never looked up by name. An event's id is never given again: a new one is
checked against the table, the change summary and every kept version of the plan. A stay's letter can be
given again after the stay is removed (`ADR-067`), which is why the day's words are read too.

**Ids arrive when the hub next writes the plan,** for whatever reason. It then marks every day, and adds
only the notes to a day it otherwise leaves alone. Notes change the bytes an approval covers (`ADR-059`),
so only a write that changes the plan anyway adds them, and an unchanged plan keeps its approvals. A line
that fits no single event gets no note, and the hub says which. Ids already given stay.

### 9. Links that stay where they are

Who an event is for stays in the plan's own headings and member names. Who sleeps where stays under
`Who stays here:`. Which events meet a wish belongs in the coverage table of
`outputs/satisfaction-metrics.md`, which gains both ids. None is repeated in the plan's notes.

### 10. Where a fact came from

A fenced entry marker may carry source lines after its `cost:` line, one for each fact that can go out
of date:

`source: <fact> <kind> <YYYY-MM-DD> <link>`

- **Fact:** one word, such as `price`, `hours`, `closed` or `booking`.
- **Kind:** `official` for the place's own word, `listing` for anyone else's page, `general` for general
  knowledge, `none-found` for looked and found nothing. `general` takes no date and no link. `none-found`
  takes a date and no link. The link is left out where there is none.
- **No line** means the source was not recorded. It never means that nobody looked.

Any class with a fenced marker may carry them, as `ADR-011` decided for cost. The line is the date's only
home, so the entry's `[Source date: …]` text goes when the line arrives.

### 11. Which value wins

The first rule that applies decides:

1. A traveller's own answer, on what they need, want or can do.
2. A booking the group holds, on what was booked.
3. The place's own official word.
4. The newest date. A value with no date loses to one that has a date, and `none-found` is no value.
5. Otherwise both are shown and a person picks.

If two values fall under one rule, go on to rule 4. The loser is named. Newer news never
changes a booking. Where any newer source says the place is closed, the hub shows both as an open
decision. This ranks facts. What the group wants (`ADR-066`), and a saved record against a form, keep
their own rules. A fact from an earlier trip is only a suggestion, shown with its trip and date.

### 12. Across trips

Nothing new is kept outside a trip, and no index is stored (`ADR-017`).

- **A person** joins by the saved person id.
- **A place** joins by rule 2 or 3 of Decision 3, where the address includes the town and country. Anything less is
  "maybe the same", and a person decides.
- **A destination** is offered on its words, and a person confirms it.
- **Nothing else joins.** Place, event and wish ids and stay letters mean something only inside their
  trip.

### 13. Connections to other services

Whatever adds a connection states six things: what it sends; what it brings back; which key it matches on;
how old an answer may be before it is asked again; what the planner does when it fails; and what it never
sends. A fact about a place comes back as a Finding with a source line, so Decision 11 ranks it. A failure
never stops a plan. No connection sends where the group sleeps, or a traveller's name or answers.
**Whether a trip's list of places may leave the machine is not decided here.**

### 14. What this replaces, and when

- **`ADR-009` Decision 2, the key table:** Need moves from an id to a natural key, as the one exception to
  that Decision's rule. Every other row stands. From acceptance, because no need ever had an id.
- **Decision 2.3:** the clause that has the hub give out every place id at its first enumeration. The rest
  of it stands. From when the script is built.
- **Decision 3, "three body rules, and only three":** the plan's lines may also end in a hidden note. From
  when the hub writes the notes.
- **Decision 3, second body rule:** the marker may also carry source lines. From when they are built.
- **`ADR-011` § 3, "the prose money line stays, unchanged":** its source date moves to the source line.
  From the same time.

The rest of both records stands. In `reference/data-architecture.md`, §§ 1.1, 2, 3.3, 3.4, 4.5, 4.5.1, 8
and 9 change with the part each describes. Each supersession is written into the record it changes when it
takes effect.

### 15. The early test

Before this record was accepted, the hub wrote one demo trip's plan three times without the notes, and
three times with them in each round. **Joins pass** if in all three marked plans of a round a script finds
the right note for every event placed on a day, every `*Stay:*` line and every journey on the test's
answer list, with none invented and no id anywhere else. **Writing passes** if a reader who cannot tell
which is which rates the marked plan worse in at most one of three pairs. A failure changes Decision 6.

**Round one failed:** one plan showed place ids to its reader. **Round two failed:** nothing said whether a
journey starts where people are or where its time was measured. Decision 6 now answers both. **Round three
passed:** every note owed was right in all three plans, and no id was in sight. Two readers, the second
with each pair swapped, rated no marked plan worse. It is weak evidence, from one small invented trip.

## Consequences

- **A script can check a plan.** It can say which event, night or journey is missing, moved or doubled.
- **The script settles little at first.** The activity, food and nightlife prompts ask for no address or
  map link today. Until each entry gives one, or says none was found, most pairs reach the hub.
- **A wrong stay can match.** Where a stay is replaced by one in the same district, letter and words both
  fit until the next replan.
- **Whatever reads the plan's lines has to drop the notes** from the day the hub writes them.
- **Undoing it is cheap.** The notes and both new files can be deleted, and the rest reads as today.

**What stays open:** an id that finds one place in every trip; what fills Outcome, and what a finished
trip keeps.

## References

- `ADR-009` Decisions 2 and 3; `ADR-011` § 3; `ADR-017`; `ADR-032`; `ADR-059`; `ADR-066`; `ADR-067`;
  `ADR-069`.
- `reference/data-model.md` § *Which stay a night is spent at* and § *Composition*.
- `reference/site-layout-spec.md` § 9; `scripts/check-round-trip.sh`.
