# ADR-070: What each trip record is, which key finds it, and how records join, superseding ADR-009 Decisions 2 and 3 in part

- **Status:** Accepted (2026-12-26)
- **Deciders:** repo maintainer
- **Driving work:** #2973, under #2972, in the *What each trip record is, and how records join, is decided*
  milestone.
- **What its words mean.** A *record* is one thing the planner keeps track of, such as one event or one
  place to sleep. A *key* tells one record from another. An *id* is a key that means nothing by itself, such
  as `evt-3f9a`. Two records *join* when one names the other's key.
- **What this record is not.** It builds nothing. Decision 14 says when each part takes effect.

## Context

A trip is kept in many files. People and agents can usually tell when a line in one means the same dinner as
a line in another. A script cannot.

- **The plan names nothing by key.** The event table gives every event an id and the plan gives none, so a
  check has to guess from names.
- **Place ids come too late.** The hub, which writes the plan, gives them out after the research. A research
  entry says `venue: unminted` until its own step runs again, which may be never.
- **A wish has no id,** so a reworded wish is a new wish. `ADR-009` Decision 2 meant wishes and needs to
  have ids, and none was built.
- **A price does not say whose it is.** One from the museum's own page and one from a listing look the same,
  and nothing says which wins.

## Decision drivers

- **The plan must read as well as it does today.** Structure never costs the writing.
- **One home for each fact, and one writer for each file** (`ADR-009`).
- **A wrong join is worse than no join.** A pair left apart can be seen. A pair merged by mistake loses one
  of the two silently.
- **It works for anyone's trips,** and for many.
- **No trip under way is disturbed,** and no group is asked to approve an unchanged plan again.
- **Fewer moving parts,** and the choice that is cheaper to undo.

## Options considered

**Who gives a place its id**

1. **The hub, as today.** Rejected: the ids arrive after everything that needs them.
2. **Each research step.** Rejected: steps that run side by side would give one café two ids, and one that
   never runs again would keep its blanks.
3. **An id worked out from the name, address or link.** Rejected: it changes when any of them is corrected.
4. **A script, writing the ids into the research files.** Rejected: those files would have two writers.
5. **A script with a file of its own.** Chosen.

**How the plan carries ids**

1. **In sight.** Rejected: travellers would read them.
2. **A list of ids under each day, or at the top of the file.** Rejected: the list and the lines drift
   apart.
3. **A hidden note at the end of the line it belongs to.** Chosen.

**Where a wish keeps its id**

1. **In the traveller's form.** Rejected: a person edits that file by hand and may send it on, so an id
   there is clutter that gets lost.
2. **In the traveller model.** Rejected where there is a form: it is rebuilt from the forms, so the id would
   go each time.
3. **In a small file beside the form.** Chosen: a trip already keeps interview entries that way.

## Decision

### 1. The records

| Record | One row is | Key | File | Writer | Read by |
|---|---|---|---|---|---|
| Event | one thing the plan places, or offers instead | `evt-` id | `outputs/event-status.md` | the hub; first rows by enrichment, a status change by `/trip-record event` | scheduling, hub, validator, page build, publish script |
| Place (`Venue`) | one physical place; its file has one row for each mention | `ven-` id | `outputs/venue-register.md`, new | the id script | hub, validator |
| Stay | one place the group, or part of it, sleeps | its letter | `trip-context.md` § *Accommodation* | `/trip-record` | transport, scheduling, hub, validator |
| Leg | one arrival, departure or other bookable journey | `leg-` id | `outputs/transport-brief.md` | the transport step | hub, validator |
| Journey time | one measured time between two ends | both ends and the mode, with the date and people where given | the transit table of that file | the transport step | scheduling, hub, validator |
| Finding (`Candidate`) | one research entry about one place | file, dated section and entry name | the research files | the step that researched it | id script, hub |
| Wish (`Desire`) | one thing one traveller wants from this trip | traveller and `wsh-` id | words: the traveller's form; id: `travelers/.<traveller>.wishes`, new | the traveller; for the id, `/trip-record` | the model rebuild's script |
| Need | one limit one traveller has | traveller, category and the words of the need | the traveller's form or person record | the traveller | model rebuild, hub, validator |
| Constraint | one rule the trip keeps | its name | `trip-context.md` | `/trip-record` | every planning step |
| Destination | one place the trip goes to | trip, and the words as typed | `trip-context.md` § *Destination* | `/trip-record destination` | every step |
| Outcome | how one event or stay went | that event's id, or that stay's letter and check-in date | none yet | none yet | none yet |

Trip, Traveller, Person, Group, Day and Origin keep the keys they have. A cost is part of the record it
prices (`ADR-011`). The files keep the names `Venue`, `Candidate`, `Desire` and `Constraint`. The
validator's findings are about the plan, and are something else. An Outcome is about an event or a stay,
never about a person.

### 2. Places

**A script gives out place ids.** Any command that runs research, transport or the hub runs it: after the
research and before the hub, and again after the hub. It alone writes the register. A register row is one
*mention* of a place, with the place's id and how it was matched, and stays from run to run. A mention is a
research entry, a stay, or a row of the event table or of the hub's link table,
`outputs/links-reference.md`. A row is found again by its mention's key in its own file, and keeps the name,
address and map id it was matched on. But a stay whose name or address is changed, and not just filled in
where it was blank, is a new mention, whatever its letter. A town is filled in where the full address still
names it, and changed where it does not. Where the stay had no full address before, the script lists the old
mention and the new for the hub. A row of the event table is a new mention too, once the hub gives it
another place's id. Ids already on file are taken in first. Then a mention that matches nothing gets a new
id, one that no file holds.

**The register settles it.** A research entry's `venue:` line only copies what was known when it was
written, and nobody updates it. `unminted` there, or no line, means "no id yet at the time". Where the two
differ, the register wins. A place's name, link and closed days stay in the hub's link table.

**The hub uses the register's ids.** It gives a new one only to a place the register lacks, or where the
script did not run, and the script's next run takes that in. Findings with the same name in one section are
told apart by address. Where that fails they get no id, the script says so, and the hub gives one to any it
places.

### 3. When two mentions are one place

The script joins two mentions in three cases only. The first that applies decides:

1. Both already carry the same id: the register's, or their own file's where the register has none.
2. Both carry a map link holding one map service's own id for the place, and the ids are equal.
3. Their names are equal, and so are their full addresses. Case, accents and extra spaces are ignored, and
   punctuation counts as a space. Nothing is shortened or spelled out. A name or address that is missing,
   still a form's bracket, or only a street or an area equals nothing. A research entry's name is its
   heading up to the ` — `, without its number.

Case 3 never joins places that have different ids from one map service. A mention that fits places kept
apart, this way or by the hub's line below, joins none of them, and is listed. Everything else stays apart.
Where only the name, the address or a map *search* agrees, or an event's words hold another's whole name,
the script lists the pair in the register for the hub, with the reason.

**The hub settles listed pairs** by the tests it uses today, with three changes. Different ids no longer
prove two places. An equal address, or a map search for only an address or an area, no longer proves one,
because shops in one building share it. An event that gives only a name is at the one place with that name,
unless its town, hours or day speak against it. The plan gives that place's address, or its open decisions
say that only the name ties the two. In doubt the hub keeps the pair apart and says so in its open
decisions.

**A settled pair stays settled.** Where the hub finds one place, it writes `ven-… is ven-…` under its link
table. Where it is sure of two, it writes `ven-… is not ven-…`. The script copies the line into the
register, lists that pair no more, and lets no case undo it, until the hub writes the other. It lists the
pair again when a name, an address or a map id of either is changed or filled in. Of two ids made one, the
one that stands first in the register stays. The other points to it and is never given again. If the hub
parts them, both stand, each with the mentions it had, and the script lists what was matched since. Where
mentions share one id from the start, the hub parts them by giving one a new id in its own table and writing
the line. The script then lists the others.

### 4. Journeys

**Leg ids stay with the transport step.** One step writes every leg, in one file, so nothing has to be
matched.

**A row of the transit table is not a Leg.** It is found by what it times. It gets no id, and neither do its
ends. `Stay B` is that stay. An airport or station fits any leg that uses it. Any other end is found only
where one place on file has exactly that name.

### 5. Wishes and needs

**A wish keeps its id while it is the same wish.** It gets the id when the form is saved. The file beside
the form holds each id with the words last saved, only to match on. At a later save, equal words keep the
id. Changed words keep it only where the person saving says it is the same wish; the command shows them
beside the old wishes that no longer match, and asks. Otherwise the old id ends and the new words get a new
one. Taking a wish out ends its id. The rebuild's script hands the ids on with the answers, and the hub gets
them in the traveller projection. A form edited by hand is matched at the next save. Until a form is saved,
its wishes are matched on their words, as today. The same words twice in one form are one wish. A wish the
organizer gives for a traveller with no form gets its id from the rebuild, in the traveller model, and each
rebuild carries it over until the wish ends.

**A need gets no id.** Its key is the traveller, the category and the words, as when a form and a saved
record are put together today. A need whose words change is a different limit, and a check made against the
old words must not count for the new ones. The form field alone is no key, since one person can fill it
twice. Two needs written as one are one record until somebody splits them. For a person with no form, the
entry in the traveller model is the need, under the same key.

### 6. Ids in the plan

Three kinds of line end in a hidden note:

- **The line that places or offers an event,** the first if there are two: `<!-- evt-3f9a -->`. The event's
  time is the first on the line. In a table row the note stands in the first cell.
- **A `*Stay:*` line:** the letter of each stay it names, in its order: `<!-- stay-A stay-B -->`. A trip
  with one stay has no such line, and every night is that stay's.
- **A *Transit Notes* line that opens with a clock time and takes people from one place to another:**
  `<!-- from stay-A to evt-3f9a -->`. An end is the first of these that fits: a stay, an event, the leg of a
  flight or train, or `other`. Two journeys on one line take two notes. The ends are where people set off
  and arrive, even where the line's time was measured between other places.

**No id stands anywhere else in the plan.** Where its text has to name a place or an event, it gives the
name and the address. A note never stands on a heading, and never in the overview, the booking list, the
compliance lines or the open decisions. Every event with a day has one line, except an `option` the plan
does not offer. An event with no day has no line. Nor has the table's row for a stay itself, such as its
check-in. Its `Event` cell opens with the stay, as `Stay B`, which finds it. The booking list repeats the
event table's open bookings, so their ids are read in that table.

One worked day, invented:

```markdown
**Day 3 — June 12, 2027 — Saturday — The harbour, then the hill**
*Stay:* Old harbour to Hill village <!-- stay-A stay-B -->

**Anchor**
Harbour Museum — old harbour — 10:00 AM — 2 hours — Start on the top floor. <!-- evt-3f9a -->

**Food Anchors**
- Lunch: Sail Loft — the bean stew — indoors — booked, 12:30 PM <!-- evt-8c21 -->

**Transit Notes**
- 2:15 PM — From the hotel, take the hill bus, 40 minutes; bags go underneath <!-- from stay-A to stay-B -->
```

From `evt-3f9a` a script finds the event's row, with its time, status and place id, and from that the link
and every finding about the museum.

### 7. Ids never reach the page

An id counts as a plan element that is left out on purpose, and the layout spec lists it there (`ADR-032`).
The page writer leaves ids out, the page check drops them before it reads a name, and the publish check
refuses a page that holds one. Whatever else reads a plan line for its words drops them too. Ids name
nobody, so erasure works on the plan as before. It also reaches the wishes file, which is renamed and
cleaned as the form is, and the register, where names are replaced as in the research.

### 8. Older plans, changes and trips under way

| What a reader meets | What it means |
|---|---|
| The table gives the event another day or time | It moved. The table is right and the plan is behind. Where the table gives no time, only the day is compared. |
| The plan names an id the table lacks | The event was removed or replaced. The table is right. A replacement has a new id. |
| The table has an event with a day, and a marked plan does not | The plan is behind, except for an `option` or a stay's own row. |
| A line's words fit another event's name, and not its note's | The table is right, and a check names the line. |
| The plan has no ids at all | It was written before this. It works as today, and a check says it could not match it. |
| The words of a `*Stay:*` line fit another stay's name or address, and not its letter's | The words win. The plan is behind for that night. |

So the hub writes every new, moved or removed event into the table, on a reorder too, and always before the
plan. A missing event is never looked up by name. An event's id is never given again: a new one is checked
against the table, the change summary and every kept version of the plan. A stay's letter can be given again
after the stay is removed (`ADR-067`), which is why the day's words are read too.

**Ids arrive when the hub next writes the plan.** It then marks every day, and adds only the notes to a day
it otherwise leaves alone. A line there that fits no single event gets no note, and the hub says which.
Notes, stay letters in the event table and lines that settle a pair change the bytes an approval covers
(`ADR-059`). So only a write that changes the plan anyway adds them, and an unchanged plan keeps its
approvals.

### 9. Links that stay where they are

Who an event is for stays in the plan's own headings and member names. Who sleeps where stays under
`Who stays here:`. Which events meet a wish belongs in the coverage table of
`outputs/satisfaction-metrics.md`, which gains both ids.

### 10. Where a fact came from

A fenced entry marker of any class may carry source lines after its `cost:` line, if it has one, and one for
each fact that can go out of date:

`source: <fact> <kind> <date> <link>`

- **Fact:** one word: `price`, `hours`, `closed`, `booking`, `entry` (door rules and dress) or
  `coordinates`. Only the line's grammar in `reference/data-architecture.md` § 4.5 can add a word.
- **Kind:** `official` for the place's own word, `listing` for anyone else's page, `general` for general
  knowledge, `none-found` for looked and found nothing. `general` takes no date and no link, `none-found`
  only the day it was looked for. A missing link is left out.
- **Date:** the source's own, as exact as the source gives it: `2026-08` or `2026` will do. Where it gives
  none, the place's own page and a service that was asked count from the day they were read. Any other
  listing then has no date, and the link follows the kind.
- **No line** means the source was not recorded.

The line is the date's only home, so the entry's `[Source date: …]` text goes when the line arrives.

### 11. Which value wins

The first rule that applies decides:

1. A traveller's own answer, on what they need, want or can do.
2. A booking the group holds, on what was booked.
3. The place's own official word.
4. The newest date, compared as far as both dates go, and of two readings of one page the later. A value
   with no date loses to one that has a date, `general` loses to any page, and `none-found` is no value.
5. Otherwise both are shown and a person picks.

If one rule fits both values, use rule 4. The loser is named. Where any newer source says the place is
closed, the hub shows both as an open decision. This ranks facts. What the group wants (`ADR-066`), and a
saved record against a form, keep their own rules. A fact from an earlier trip is only a suggestion, shown
with its trip and date.

### 12. Across trips

Nothing new is kept outside a trip, and no index is stored (`ADR-017`).

- **A person** joins by the saved person id.
- **A place** joins by case 2 or 3 of Decision 3, where the address includes the town and country. Anything
  less is "maybe the same", and a person decides.
- **A destination** has no key across trips. A person reads its words and says if it matches (`ADR-017`).
- **Nothing else joins.** Place, event and wish ids and stay letters mean something only inside their trip.

### 13. Connections to other services

Whatever adds a connection states six things: what it sends; what it brings back; which key it matches on;
how old an answer may be, counted from the day it was asked, before it is asked again; what the planner does
when it fails; and what it never sends. A fact about a place comes back as a Finding with a source line, in
a file the connection names, so Decision 11 ranks it. A failure never stops a plan. No connection sends
where the group sleeps, or a traveller's name or answers. **Whether a trip's list of places may leave the
machine is not decided here.**

### 14. What this replaces, and when

- **`ADR-009` Decision 2, the key table:** Need moves from an id to a natural key, against that Decision's
  rule. Every other key in it stands. This counts from acceptance, as do Decision 4 and the keys in Decision
  1's table: no need ever had an id, and a key by itself builds nothing. The files that table calls new come
  with their writers. A measured journey time has no id either (Decision 4), though that rule, read to the
  letter, would give it one.
- **Decision 2.3:** the clause that has the hub give out every place id at its first enumeration, from when
  the script is built.
- **Decision 3, "three body rules, and only three":** the plan's lines may also end in a hidden note, from
  when the hub writes the notes.
- **Decision 3, second body rule:** the marker may also carry source lines, from when they are built.
- **`ADR-011` § 3, "the prose money line stays, unchanged":** its source date moves to the source line, from
  the same time.

The rest of both records stands. Whatever else this record decides takes effect when it is built. In
`reference/data-architecture.md`, §§ 1.1, 2, 3.3, 3.4, 4.4, 4.5, 4.5.1, 6, 7.6 and 8 to 12 change with the
part each describes.

### 15. The early test

The hub wrote one demo trip's plan three times without the notes, and three times with them in each round.
**Joins pass** if in all three marked plans of a round a script finds the right note for every event placed
on a day, every `*Stay:*` line and every journey on the test's answer list, with none invented and no id
anywhere else. **Writing passes** if a reader who cannot tell which is which rates the marked plan worse in
at most one of three pairs.

**Round one failed:** one plan showed place ids. **Round two failed:** nothing said whether a journey starts
where people are or where its time was measured. Decision 6 now answers both. **Round three passed:** every
note owed was right in all three plans, and no id was in sight. Before it, the count was widened to accept a
journey told by way of another stop. Only round two's failed plan needs that to pass. Two AI readers rated
no marked plan worse. In the first reading every marked plan stood first, so the second had each pair
swapped. It is weak evidence: one small invented trip, the writing judged in this round only, and nothing
tried but the notes of Decision 6.

## Consequences

- **A script can check a plan.** It can say which event, night or journey is missing, moved or doubled.
- **The script settles little at first.** The activity, food and nightlife prompts ask for no address or map
  link today. Until each entry gives one, or says none was found, most pairs reach the hub.
- **A wrong stay can match.** Where a stay is replaced by one in the same district, letter and words both
  fit until the next replan.
- **Some wrong joins stay silent.** A hotel and its restaurant with one name and one address are one place
  until the hub parts them. So are stays that follow each other under one letter with the same name and no
  address.
- **Undoing it is cheap.** The notes, the register and the wishes files can be deleted. Source lines stay.

**What stays open:** an id that finds one place in every trip; what fills Outcome, and what a finished trip
keeps; how the plan's line for a booked journey between two stays finds that journey's `leg-` id.

## References

- `ADR-009`; `ADR-011`; `ADR-017`; `ADR-032`; `ADR-059`; `ADR-066`; `ADR-067`.
