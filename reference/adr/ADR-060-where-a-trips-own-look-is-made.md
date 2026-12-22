# ADR-060: Where a trip's own look is made — a step of its own once the trip has a destination, its people and a plan mode; the organizer picks the look, it freezes at the pick, and once a destination is chosen the site is built in no other

- **Status:** Accepted (2026-12-21)
- **Deciders:** repo maintainer
- **Driving work:** #2405, under #1298, in the *Each trip's own look has a decided home* milestone.
  The operator directed on 2026-11-21 that a trip's look is made when the trip is initiated, for its
  people and its destination, and stays stable once the trip is defined; and ruled on 2026-12-12 and
  2026-12-21 who designs it, who picks it and what a build may use.
- **What this record is.** A decision about **when a trip's look is made, by which step, what file
  holds it, when it stops changing, what reads it**, and which part of a page's design is the trip's
  rather than the engine's.
- **What this record is not.** It says nothing of how a designer works or what a look should draw on:
  by the ruling of 2026-12-21 that is the designer's. It builds nothing, so no verb, agent, file,
  class row or check exists because of it. The file's form belongs to the specification that describes
  the file (`ADR-042` § 3).

## Context

A trip's look is made today inside the site build. `reference/site-layout-spec.md` § 10 lists it as
one step of the build, and the only record of the result is the CSS inside the page that build
writes. Nothing else holds it, no step makes it on its own, and nobody is asked to choose it.

Three things follow. A page built from nothing is designed again, so a look the group already knows
can be lost: `ADR-034` refused to rename the page's file for this reason. The rule that an update
keeps approved design has nothing to compare the page with once it is written. And the look has no
moment: whoever builds first decides it, whether or not the organizer has seen a choice.

Before a destination is chosen there is no such look to make. `ADR-031` § 2 gives the page a neutral
default while the destination is undecided, and `reference/site-layout-spec.md` § 7 keeps it in
IDEATION where a destination is recorded but still under consideration.

## Decision drivers

- **The look belongs to the trip.** It is made for its people and its destination, and stays.
- **Once a destination is chosen, the site is designed for it.** The operator, on 2026-12-21: "Trips
  website should always be designed for the trip/destination."
- **The organizer chooses it,** and no run chooses in their place.
- **The designer designs.** This record states what is owed and what bounds it, never the craft.
- **The approvers approve the plan** (`ADR-059`), and a colour is not the plan.
- **Shape follows declared state, never which files exist** (`ADR-031`).
- **One home for each value,** the engine's or the trip's, and no list kept twice.

## Options considered

**Where the look is made**

1. **Inside the build, as today.** Rejected: the look has no moment of its own, no choice is put to
   the organizer, and a page built from nothing is designed again.
2. **By the command that creates the trip.** Rejected: `/trip-new` records no destination, so there is
   nothing yet to design for.
3. **Automatically, by whichever act completes the trip's definition.** Rejected: a person recording a
   destination would start a design nobody asked for, and the run would then stop at a choice.
4. **A step of its own, named by those acts and run by none of them.** Chosen.

**What a look draws on**

5. **A list in this record of what the designer reads and weighs.** Rejected by the ruling of
   2026-12-21: "I don't want to define what the designer should do. The designer skill/persona should
   do this work like a real designer would."
6. **The outcome owed, and the privacy rules already accepted.** Chosen.

**What holds it**

7. **The built page.** Rejected: it is an output, rebuilt from its sources and never read as one.
8. **A stylesheet or page template for each trip.** Rejected: structure and accessibility would then
   differ by trip, and every engine change would have to be made in each.
9. **One file of values for each trip, over one structure for every trip.** Chosen.

**When it stops changing**

10. **At the first build or the first publish.** Rejected: between the pick and that moment a run could
    change what the organizer chose.
11. **Reopened when a late form arrives.** Rejected: the look would change under a group that already
    knows it, on an event the organizer did not start.
12. **At the pick.** Chosen.

**What a build does when the trip has no look for its destination**

13. **Use the last look, or the neutral default.** Rejected by the ruling of 2026-12-21: either way the
    site is not designed for the destination.
14. **Design one during the build.** Rejected: it is option 1 again.
15. **Stop, and name the step.** Chosen.

**Whether approvers approve it**

16. **Count it as a source of the plan.** Rejected: a colour would hold a republish until the approvers
    approved again.
17. **Add it to the group-only sections.** Rejected: a public page is refused for carrying one, so every
    public page would be refused.
18. **Name it as an exception in the script.** Rejected: that is the second list `ADR-059` refused.
19. **Leave it out by a test read where the plan's sources are already declared.** Chosen.

## Decision

### 1. When a look is owed

A trip owes a look when it is **defined** and has none for its destination. It is defined once its
mode is a plan mode, its destination is recorded, and its roster names at least one person, a
placeholder naming nobody. All three are read from what the trip records, never from which files
exist. This is the initiation the direction names: before it a trip has no destination, or no people,
to design for. Run earlier, the step offers no directions and names what is missing.

In IDEATION no look is owed and none is made, even where a destination is recorded: there it is still
under consideration, a look made for it would read as chosen, and the neutral default stands.

### 2. A step of its own

The look is made by **a verb of its own**, on the declared-intent side of `ADR-007`. An act that
completes the definition — recording the destination, the mode or a person are examples — **names the
step and does not run it**. The build designs nothing.

### 3. Who designs, who grades, who picks

A **designer** agent owes the organizer three directions for this trip, and a **design-reviewer** agent
grades them. A design sheet shows the three, and **the organizer picks one**. How a direction is
arrived at is the designer's. What `ADR-030` and `internal-hard` already forbid binds this step as it
binds any writer of a file the build reads: it opens no traveller's file, no person record and no
traveller model, and what it is given of the travellers' answers reaches it as the projection
`ADR-030` § 6 requires.

Where none is picked, nothing is recorded: a look that stands goes on standing, and one that is owed is
still owed. In a run nobody can answer, the step therefore stops at the pick and says so (`ADR-051`).

### 4. One file, holding values only

The picked look is **one file in the trip**: its palette, the faces for the engine's type roles, its
icon family, its motif and its tone, and the destination it was made for. It holds no traveller's
value and names no traveller. Only these values differ from trip to trip; a change to them leaves the
page's structure as it was. The step is the file's one writer. The file is updated in place, and no
planning pass rebuilds it.

Its class is **`bound`**, because the build reads no other (`ADR-030` § 10), so the check that runs
before every publish reads it with the other `bound` files.

### 5. It freezes at the pick

From the pick, the look changes only by **an explicit act of the organizer** at this step. A rebuild,
a replan, a late form and a change to the roster leave it as it is. A look has no source it could be
made from again, so one that is replaced is preserved, or named before the write (`ADR-049`
Decision 1, `ADR-007` § 2).

What a page derives from the look and the plan together, such as a day's gradient or a card's art, is
not frozen: it follows the frozen values as the plan changes. What comes from the plan alone, such as
an energy label, was never part of the look.

### 6. A look is for one destination

A look stands while the destination it records is the trip's. A changed destination owes a new look.
The two are compared as written, because nothing in the engine judges whether two spellings are one
place. Where only the spelling changed, the organizer says so at this step, and the look stands for
the new spelling with no new pick.

No change of state deletes a look. A trip that returns to IDEATION shows the neutral default and
leaves the file unread, and the look stands again if the same destination is chosen again. An archived
trip's look is neither made nor changed.

### 7. No other look, once a destination is chosen

In a plan mode with a destination recorded, the site is built **only in a look made for that
destination**. Where the trip has none, or has one for another place, `/trip site` stops in its own
section: it writes nothing, names the step and runs nothing in its place. It uses neither the last
look nor the neutral default. Nor is a page patched for that destination in any other look, by
whatever path the patch is made.

This binds what is built, not what is pushed. A page already built can still be pushed again: a
changed passphrase pushes one, and that may not wait for a design.

Nor does it hold taking a person's details off the page. Where a refusal, a removal or a withdrawal is
waiting for the next update (`ADR-030` § 6), or an erasure has run, the page last published may be
made again without those details and with nothing else on it changed, in the look it already has. It
stays the page of the place it was made for, and § 8 records its look for no other.

**This supersedes `ADR-034` § 1 and `ADR-031` §§ 1 and 2 in part.** Both have the build run in every
plan mode with a destination; it runs there only where the trip has a look for that destination. And
where `ADR-031` § 1 has a build go on, degraded, without an admitted file, a missing look stops it.
The rest of both stands: the state is still admitted, no page's shape is read from which files exist,
and any other missing file is still a degraded read. `ADR-051` is untouched, because this stop asks
nothing. The supersession takes effect, and is recorded in both, in the change that ships the stop.

### 8. A look a page already carries

Where a trip in a plan mode has no look for its destination and its page for that destination already
carries one, the step **records that look** and offers no directions. It designs nothing, so it does
not wait for the roster to name anyone; and it asks nothing, so a run nobody can answer does it too.
Once recorded it is changed as § 5 says, like any other. A page whose values are the neutral default
that `reference/site-layout-spec.md` § 7 declares carries no look, whatever its file is named. Where
the step cannot tell, it asks the organizer; unanswered, it records nothing and a look is still
owed.

### 9. The approvers do not approve it

**This supersedes `ADR-059` §§ 1 and 2 in part.** A source that puts no statement on the page, and only
sets how the page looks, is left out of the version of the plan. § 1 there has one fence decide both
what a public page refuses and what the approvers do not approve; the look is the exception, left out
of what they approve and refused by no public page. The declaration that already says where each
source renders says this of a source too, in terms, so the script holds no list of its own. It is never
inferred from a row that names no component: such a row counts today, and goes on counting. Where the
declaration cannot be read, the source counts and the change is held. The rest of `ADR-059` stands, its
§ 3 included: a changed look changes the page, so on a trip already published it waits for the
organizer's confirmation of the page, and for no approval.

The supersession takes effect, and is recorded in `ADR-059`, in the change that ships the file.

### 10. Where the engine's design ends

The **engine's** design is the same for every trip: the roles, the scale, the structure, the colours
that carry meaning and the contrast floor. The **trip's** look supplies what gives a page its
destination and the plan does not decide: the values § 4 names, as they reach the accent, the hero,
the type roles and the icons. A direction meets the contrast floor before the organizer is
shown it, so a look that is picked does not have to be reopened to meet it.

Every page of a plan-phase site, what it prints, and any review of its look or its accessibility read
the trip's values from this file and from nowhere else. The password page's styling is not decided
here.

## Consequences

- **A build that runs today acquires a stop.** In a plan mode, a trip with a destination and no look
  of its own cannot be built, unattended runs included, until the organizer has picked one or the step
  has recorded the one its page carries. Where the roster names nobody and no page carries a look, a
  person is named first. That is the price of the ruling, and it is paid once for each destination.
- **The published page stays up until the new look is on it.** After a destination is chosen or changed,
  the neutral page or the old place's page stays as last published, and can be pushed again, until a
  look is picked and the page is rebuilt and republished. `itinerary-to-build` reads the built page as
  behind meanwhile (`ADR-035`), and nothing takes the published one down.
- **The organizer gains one decision** between choosing a destination and seeing the first plan page.
- **No check says whether a look suits its trip.** The reviewer grades it and the organizer picks it;
  a script can hold only the contrast floor and the absence of a traveller's value.
- **One path still reaches the approvers.** Where the declaration of the sources cannot be read, a
  changed look is held with everything else (§ 9).
- **Erasure gains no location.** The file names no traveller.
- **What the decision makes necessary elsewhere:**
  - the step's verb, its row in `CLAUDE.md`'s request table, and its agents in that file's roster;
  - the file's class row, its schema and its row in `reference/site-layout-spec.md` § 9.1, landed
    together, with each place that restates the `bound` set;
  - its rows in that document's § 9.2, whose table today has no way to declare a source that renders
    into no component, and the walk that reads the table; and there, the account of the one state in
    which the verb stops;
  - that document's § 7, whose table names one face and no icon family;
  - a contrast floor, which no file states today, before a direction can be held to one;
  - the reading of the plan's version in `scripts/publish-trip-site.sh`, landed with the file, because
    the file would otherwise count as a source of the plan;
  - the stop and the Reads line in `skills/trip/SKILL.md` § *site*, and the naming of the step by the
    acts § 2 describes. The stop may not go live before the step does, because until then nothing
    could clear it, nor before there is a way to take a person's details off the page last published
    (§ 7);
  - `reference/site-layout-spec.md` § 10, where the build stops designing;
  - `CLAUDE.md`'s *Site tweak* row and § *Updating the site*, and § 10's step for iterating with the
    user, which patch the page directly. A change to the look goes to the step instead, and no patch
    carries a chosen destination into another look;
  - the partial supersessions of §§ 7 and 9, each marked in the change that ships its replacement.
- **Until those ship,** the build designs a trip's look as it does today.

## References

- `ADR-007` — § 1, declared intent; § 2, the bound on overwriting trip content.
- `ADR-030` — what the private site may show; § 6, its safeguards; § 10, the build reads only `bound`.
- `ADR-031` — § 1, the shape by declared state and the degraded read; § 2, the map and the neutral
  default.
- `ADR-034` — § 1, admission, and the form of a stop inside a verb's section.
- `ADR-035` — the site's transitions, and the reports that show a page as behind.
- `ADR-042` — what a record keeps and what a specification keeps.
- `ADR-049` — Decision 1, what a replaced unit is owed.
- `ADR-051` — what a run nobody can answer writes.
- `ADR-059` — § 1, the one fence; § 2, the version of the plan; § 3, the organizer's confirmation.
- `reference/site-layout-spec.md` — §§ 1–7, 9.1, 9.2 and 10.
- `reference/data-architecture.md` — § 1.1 and § 5.1, the classes.
- The operator's direction of 2026-11-21, on #2405; the rulings of 2026-12-12, in the description of the
  milestone named above; and the rulings of 2026-12-21, on #2747.
