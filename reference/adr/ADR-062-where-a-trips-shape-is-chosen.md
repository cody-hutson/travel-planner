# ADR-062: Where a trip's shape is chosen — a step of its own before the plan, settled once four facts are stated

- **Status:** Proposed
- **Deciders:** repo maintainer
- **Driving work:** #2787, under #2781, in the *Where a trip's overall shape is chosen is decided*
  milestone. The operator approved #2781 on 2026-12-21.
- **What its words mean.** A trip's *shape* is four facts: its dates, its length, whether the
  travellers fly or drive, and its stays, which are where they sleep and in what order. An *option*
  is one whole trip: a shape, and the idea behind it.
- **What this record is not.** It builds nothing, so no verb, file, class row or check exists
  because of it. The verb's name, the file's form and the prompts belong to the change that builds
  them (`ADR-042`). How a trip records several stays or a drive, and what its planning days are
  worked out from, is the decision on #2786. What a change of stay has to gain is a rule the plans
  do not have yet (*Consequences*, item 2).

## Context

While a destination is under consideration, the agents write overviews and the hub compares
destinations. Once it is chosen, `/trip plan` goes straight to the day-by-day plan. No step between
the two builds whole-trip options, no file holds one, and options made up in a chat reach the next
session only if somebody logs them.

Three things bear on the choice.

- **A trip with nothing booked often cannot state its shape.** Its planning days are worked out from
  flight legs, and its file has room for one stay and none for a drive.
- **No agent looks for a place to sleep, or for what a night costs.** Every prompt that uses the
  lodging takes it as given.
- **The group's page is built from the trip's file.** What may never be shown has to be kept out by
  whoever writes there (`ADR-030` § 5). And a heading the publish script does not know counts as
  part of the plan the approvers approve.

## Decision drivers

- **A person sees a few real trips, reacts, and moves on,** and one who already knows is not held
  up.
- **The person chooses,** and no run chooses in their place.
- **State is read from what the trip records,** never from which files exist (`ADR-026` § 4,
  `ADR-031` § 1).
- **One home for each fact,** and no second record of what the facts already show.
- **What nothing can work out again is kept** (`ADR-049` Decision 1). A person's reason is that.
- **Fewer moving parts,** and the choice that is cheaper to undo.

## Options considered

**Where the shape is chosen**

1. **In IDEATION, where the hub already writes a "trip concept summary".** Rejected: there the
   destination is still under consideration, and the site's page says so (`ADR-031` § 2). A chosen
   destination moves a trip to DISCOVERY. That summary says whether to go, not how.
2. **A mode of its own.** Rejected: every rule that branches on the mode would gain a branch, in the
   prompts, the site's map and the publish script, and a trip whose shape is known would still pass
   through it.
3. **A stage inside the full plan.** Rejected: the run would stop part-way at a choice, with some of
   its files written.
4. **The first leg of `/trip plan`, with no verb.** Rejected: a person who turns every option down,
   or wants to look again later, could ask only for a plan.
5. **A step of its own, owed by what the trip records.** Chosen. `/trip ideas` has this form for the
   destination, and `ADR-060` § 2 chose it for the look.

**What says that a shape is settled**

6. **A mark, set when the person picks.** Rejected: a second record of what the facts show, which
   can disagree with them, and which every older trip would lack.
7. **A new block that holds the shape together.** Rejected: a second home for the dates and the
   stays, and one that would count toward the approvers' plan.
8. **A plan or an options file being there.** Rejected: a file shows what ran, not what was chosen.
9. **The four facts, read where they stand.** Chosen.

**What `/trip plan` does when the shape is open**

10. **Plan anyway.** Rejected: the run would choose in the person's place, which is today's gap.
11. **Run the step, then stop at the pick.** Rejected: a run asked for a plan would spend its
    research and end without one, and a run nobody can answer would do so every time it ran.
12. **Stop, and say what is missing.** Chosen.

**Who writes the options**

13. **A new agent.** Rejected: it would need all the hub is given, and is one more moving part.
14. **The agent that ranks destinations.** Rejected: its question closes when a destination is
    chosen.
15. **The hub, from what the research agents bring it.** Chosen.

**Where the reason stands**

16. **In the trip's file, or its mode notes.** Rejected: a reason can carry money, a need or a name,
    and the group's page is built from that file. The mode notes are replaced with the mode.
17. **In the options file.** Rejected: a person who states a shape without seeing options has no
    such file, so the reason would not always be there.
18. **In the trip log.** Chosen.

## Decision

### 1. A step of its own, and no new mode

The options are made by **a verb of its own**, on the declared-intent side of `ADR-007`. It changes
no mode. It runs whenever the person asks, on an active trip in a plan mode with a destination
recorded, a trip that already has a plan included. In IDEATION, or with no destination, it offers
nothing and says what is missing. Whole-trip options are put to the person by this step and by no
other path.

### 2. When a shape is owed

A trip owes a shape where the full plan would run, which is DISCOVERY or ENRICHMENT with a
destination recorded, **and one of the four facts is not stated**. In no other state is one owed: in
IDEATION the destination may still change, and ITERATION and RESEQUENCING say there is a plan.

### 3. What settled means

**A shape is settled when all four facts are stated, each in the place the trip records it.** That
is the whole test. No mark is kept, and it does not matter how a fact got there: from a pick, in the
person's own words, by hand or from a booking.

- **Stated means chosen, booked or not.** A flight chosen and not bought is stated. So is a stay
  whose place and nights are chosen and whose property is not. What the trip holds as only under
  consideration is not stated, and neither is what the engine reads as a placeholder.
- **Dates are days, not a season.** Two dates state the length, and one with a length states the
  other. A new length is recorded as the date it moves, which the person names.
- **Fly or drive** is met by any other way of travelling the person states.
- **With several origins, the facts are the anchor origin's,** as the trip's planning days are. A
  traveller with other dates keeps their own window (`ADR-028` § 2) and holds up nothing.

Where each fact stands, and what makes a set of stays complete, is the decision on #2786. This
record adds one demand and no field: **each of the four can be stated while nothing is booked**, a
chosen flight included, and told from one only considered and from one booked.

### 4. What `/trip plan` does when a shape is owed

**It dispatches nothing until all four are on record.** It says which facts are stated and which are
not, and gives both ways on: state the missing ones, or see options. Where the person has already
said them, recording them and planning are put to the person together. It guesses nothing and
records nothing unasked, so a run nobody can answer ends there (`ADR-051`). In every other state it
does what it does today, with every agent it runs today.

`/trip replan` on a trip that has a plan never stops for this. In any mode, where it finds no plan
to change and a fact is not stated, it stops in the same way, and so does `/trip reorder`, because a
hub leg would otherwise write a first plan. `/trip check` never stops for it.

### 5. What the step owes the person

- **A few options that are really different.** Any two differ in route, in fly or drive, or in what
  the trip is for. Where one idea fits, or none, the step says so.
- **The same facts for each:** the dates against any fixed event; the stays in order with their
  nights, how many changes there are and what each one gains; fly or drive, with the driving time;
  days away and working days off, travel days included; the cost per person and in total, split into
  travel, lodging, food and activities, and by origin where there are several; the main things to
  do; and the trade-off. Every cost names its source or says it could not be priced.
- **Nothing settled is opened, unless the person opens it.** What is stated or booked is the same in
  every option, and only the rest differs. With all four stated, it asks which to open.
- **What binds a plan binds an option:** the hard constraints, the travellers' needs, and the rule
  on what a change of stay must gain. An option that breaks one is not shown.
- **What is not known is said, not guessed,** where people start from included.
- **No repeats.** The hub reads the earlier sets and the log's reasons. An idea turned down, not
  merely passed over, is not offered again unless what it was turned down for has changed, and then
  the step says so.
- **A recommendation:** the option the step would take, and why.

A combination of options is written out as an option, with the same facts, before it is taken. In a
run nobody can answer, the step writes the options, stops at the pick and says so.

### 6. Who makes the options

The travellers' answers are reconciled first, as `/trip ideas` and `/trip plan` do. The **hub**
composes the options. The transport, scheduling, activities and food agents find what it needs, at
the depth an option needs. They return it to the step and write no file, because research for an
option nobody picks would then stand in the files the full plan reads. The transport agent also
finds where to sleep and what it costs: where the nights fall and the driving between them are one
question. Each is given of the travellers' answers what `ADR-030` § 6 and `ADR-061` allow.

### 7. One file for the options

The options are **one file in the trip, `outputs/trip-options.md`**: written by the hub,
`accumulate-append`, `derived`, and `publish: internal`.

- **Each run adds a dated set,** naming the destination it was made for. No earlier set is changed.
- **It names no traveller and states no traveller's need.** An option that does not fit somebody's
  dates says so and names nobody. An erasure still looks there, and should find nothing.
- **It is never rendered.** Costs stay off every page (`ADR-030` § 2).
- **It is for the person, and for the step when it runs again.** No planning step reads it, and it
  is not marked with the pick, so a recorded shape has one account.

### 8. How the choice is recorded

**One act records a shape**, whether the person picked an option, combined two, or stated the shape
without seeing any, and the destination with it where they state both. **Nothing is recorded without
the person's say-so** on words that spell it out; how they give it is the entry point's to decide
(`ADR-007`). Each part has one home and that home's one writer, today `/trip-record`:

| What | Where |
|---|---|
| the four facts | the place each has (§ 3) |
| what the trip is for: the option's one-line idea, with no name, money or need in it | `trip-context.md` § *Trip Style* |
| what was chosen, the reason the person gave, and each idea turned down with its reason | `trip-log.md` |

Where they differ, the trip's file governs, and the plan's cost is the estimate's (`ADR-018`). A new
shape's idea replaces the last one, named first.

The act says which of the four are still not stated. Turning every option down writes the log entry
and leaves the shape as it was. No reason is supplied for a person who gave none.

**"You choose" is an answer.** Said of options shown and not turned down, it takes the one the step
recommends, and is recorded as the person's choice. Said otherwise, it asks for the options, and the
step says that the same words will count then. Nothing else takes an option for them.

### 9. What changes a settled shape

Only the person does, and looking at options changes nothing until a choice is recorded. The
planning agents read the four facts as fixed, booked or not.

- **A new date, length, stay or way of travelling** is recorded as said, and is the shape from then
  on. No options are forced. The act names what the new value leaves open, each `locked` or `firmed`
  event whose date in the plan on file no longer fits, and the verb that plans for it, with the mode
  change it needs, if any. It moves no event.
- **A booking that falls through** changes a booking, not the shape. The choice stands until the
  person states another.
- **Another primary destination** ends the stays, every origin's way of travelling and the option's
  idea, which were chosen for the old one, unless the person says it is the same place under another
  name. The act that records it names them, copies them into the trip log as they stand (`ADR-007`
  § 2), and returns their places to not stated. The dates stand, wherever they were held. What is
  booked, or may be, is named and left, since only the person can cancel it, and counts as stated
  until they do. Where the mode says there is a plan, it is for the old place, so the act names the
  return to DISCOVERY.
- **A traveller who joins with other dates** changes their own window and nothing of the shape.
- **A return to IDEATION** changes nothing.

`/trip replan` and `/trip reorder` change what fills the days. Neither changes one of the four
facts, and the order of the stays is one of them. Asked to, they change nothing until the new fact
is recorded as § 8 says.

### 10. The shape and the look

Both can be owed at once, and **neither waits for the other**. An act that names a next step gives
the ways on to a plan before the look, because only the site waits for the look (`ADR-060` § 7). A
change of shape leaves the look as it is: a look is made for a destination (`ADR-060` §§ 5 and 6).

### 11. The comparison of destinations

Whether the hub's comparison of destinations gets a file is the decision on #2181, and nothing here
binds it. The two are not one file. That one compares places, and may one day be shown to the group.
This one holds ways to do the chosen place, and carries costs.

## Consequences

- **Runs that work today acquire a stop.** `/trip plan` in DISCOVERY or ENRICHMENT makes no plan
  until the trip's record says when, for how long, how people travel and where they sleep. A
  scheduled run ends without one and says why. That reaches a trip with flights booked and nowhere
  to sleep stated, and one planned before this that is planned again from the start. `/trip replan`
  and `/trip reorder` stop too where there is no plan to change. Each is asked only for what is
  missing.
- **A replan no longer adds a day or moves a stay on request.** The new fact is recorded first.
- **A changed destination clears the unbooked stays and journey,** which stand today. Two gaps stay.
  A booking left from the old place still counts, and so does any stay where the file was
  changed by hand, so a plan can be built round it. And `/trip replan` finds the old place's plan,
  before the return to DISCOVERY and after it, so it is not stopped.
- **A person gains one decision before the first plan,** and one act to record it. One who states
  the four facts with the destination gains neither.
- **Some research is done twice:** the full plan researches the chosen trip afresh.
- **Nothing enforces the step.** A chat can still make up options, an agent follows an option's
  depth as a rule, and no check judges whether two options really differ.
- **A changed shape waits for the approvers** where a changed date or stay does today. The options
  file never does.
- **What the decision makes necessary elsewhere, in this order:**
  1. **A place for each of the four facts that can be filled with nothing booked.** First, because
     the test reads them, and an option with several stays could not be recorded without them.
  2. **One home for the rule on what a change of stay must gain.** Before item 6, which would
     otherwise state that rule a second time.
  3. **The act that records a shape:** `skills/trip-record/SKILL.md`, whose `fact` verb writes these
     fields today, its request row in `CLAUDE.md` and the row that allows a plain edit, and the
     log's writer cell in `reference/data-architecture.md` § 1.1. After item 1, whose places it
     fills, and before item 6, or a pick has nowhere to go.
  4. **What a changed destination does to the stays, the way of travelling and the planning days,**
     in the same command file, its closed list and its rule on overwriting included. It then reaches
     both windows of `ADR-028` § 3, whose sentence that it reaches neither is then amended. After
     item 1, or the dates go with the legs that held them, and before item 6, because stays left
     from the old place would stand in every option, and pass the test.
  5. **The planning agents' reading of the four facts as fixed, the validator's report of a plan
     that departs from one, and the bound on `/trip replan` and `/trip reorder`.** Before item 6,
     because a person who settles a shape is owed a plan that keeps it.
  6. **The verb that makes the options and the file it writes:** the request row, the roster rows of
     the hub and the four that feed it, the depth of an option in their prompts, the lodging
     research, and `CLAUDE.md` § *Output Versioning*. **The file's class row, schema, lifecycle row,
     place in the erasure table and every count of the classes land with it, in one change,**
     because the required checks hold all but the erasure table equal.
  7. **Each place that says what follows a chosen destination,** which gives the ways on: state the
     shape, see options, or plan where all four are stated. Examples: `/trip-new`, `/trip-record
     destination` and `mode`, the ideation agent's hand-off, `README.md`'s first-run list, and
     `CLAUDE.md` § *Starting a new trip* and § *Modes*. With item 6 and not before it, or a person
     is sent to a verb that is not there. None of them reads the test: `/trip plan` does.
  8. **The stop,** in `/trip plan`, and in `/trip replan` and `/trip reorder` with no plan, and what
     each declares it reads. Last, because until items 1, 3 and 6 are there nothing could clear it.
- **Until those ship,** every command runs as it does today.
- **What stays open:** how many options are a few; how a person starts an act, typed or not; how
  facts stated before a trip exists reach it; and whether the group sees options before the pick,
  which would need a file with no cost and no need in it.

This record supersedes no part of an earlier one.

## References

- `ADR-007` — § 1, declared intent; § 2, the bound on overwriting trip content.
- `ADR-018` — what a trip's cost estimate is held to.
- `ADR-026` § 4 — a mode is never inferred from which files exist.
- `ADR-028` §§ 1 to 3 — the trip's planning days and each traveller's window.
- `ADR-030` §§ 2, 5 and 6 — what no page may show, who keeps it out, and the safeguards.
- `ADR-031` §§ 1 and 2 — shape by declared state, and what each state's page shows.
- `ADR-042` — what a record keeps and what a specification keeps.
- `ADR-049` Decision 1 — what is owed to content nothing can rebuild.
- `ADR-051` — what a run nobody can answer writes.
- `ADR-059` § 2 — the version of the plan the approvers approve.
- `ADR-060` §§ 1, 2 and 5 to 7 — the look, and the step that makes it.
- `ADR-061` Decisions 1 and 5 — what a page writer may be given and may open.
- `CLAUDE.md` §§ *Modes* and *Write ownership*; `reference/data-architecture.md` §§ 1.1, 5.1 and 6.
