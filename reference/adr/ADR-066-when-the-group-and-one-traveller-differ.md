# ADR-066: A plan follows the group for what is shared and each traveller for what is theirs

- **Status:** Accepted (2026-12-23)
- **Deciders:** repo maintainer
- **Driving work:** #1459, under #1496, in the *A party's preferences meet each traveller's own*
  milestone.
- **What its words mean.** Decision 1 defines *the group's line* and *a traveller's answer*. *The
  reconcile* is the step that reads every traveller's answers and writes
  `outputs/traveler-model.md`.
- **What this record is not.** It builds nothing, and nothing works differently because of it. It
  scores, weighs and counts nobody.

## Context

An organizer writes what the group likes in the trip's file. Each traveller says what they like on
their own forms. Where the two differ, only the budget says which governs, and nobody is told.

**What runs today,** read at `1e8e4dd`:

- **Outside budget, the group's lines are read and no rule says what they govern.** The planning
  agents read the trip's file whole. No prompt in `agents/` names `## Soft Preferences` or the
  `Dietary preferences` line, and the activities prompt alone names `## Trip Style`.
- **Most of a traveller's softer answers stop at the model.** The enrichment prompt carries `Pace`,
  `Day rhythm`, `Novelty vs comfort`, `Planning style`, `Cuisine appetite` and `Comfort range`
  there, and no other prompt names one of them.
- **Parts of an answer ship.** A person's budget lean "refines, never replaces" the group's, and a
  food replacement has to say how it sits against both, which the validator checks. `Dislikes` leans
  that traveller's own picks and drops nothing for the party. A desire only one person holds is
  protected. One group plan is the default.
- **An allergy is safe in its own place.** The food prompt calls "dietary and health notes" hard
  filters, the hub applies every need first, and the validator reports a venue that conflicts with a
  dietary restriction. No prompt says which side the `Dietary preferences` line stands on.

## Decision drivers

- **One traveller's taste is not a veto,** and does not vanish without a word either.
- **A need is never put at risk by the heading it was typed under.**
- **What a person said about themself stays off the group's page.**
- **A difference stops no run** (`ADR-051`).
- **A test in place of a list** (`ADR-047`), because the headings hold mixed subjects.

## Options considered

**Which governs**

1. **The group's line, always.** Rejected: what a traveller said about themself would change
   nothing, against what ships for budget, `Dislikes` and desires.
2. **The traveller's answer, always.** Rejected: two travellers who differ leave a shared dinner
   with no answer, and one person's taste becomes a veto.
3. **The group's line only for whoever gave no answer.** Rejected: it has the same hole at the
   shared dinner, and where everybody answers, the organizer's line would never apply.
4. **A rule for each heading.** Rejected: a line on pace can stand under any of them, and its force
   would turn on which.
5. **Ask the organizer each time.** Rejected: many small questions, and a run nobody can answer
   would stop at the first.
6. **What most travellers say.** Rejected: it counts people, and outvotes whoever most needs room.
7. **The group's line, unless every traveller differs from it.** Rejected: one more traveller, or
   one who never answered, would turn the whole plan round, and a reader's judgement (option 12)
   would overrule what the organizer wrote about this trip.
8. **Whose part of the plan it is.** Chosen.

**How a difference is noticed**

9. **Exact comparison.** Rejected here: both sides are free words. "Balanced" and "easy days" never
   match, so it would report everybody.
10. **Labels on the group's lines, matching the travellers' fields.** Rejected: the words under the
    labels would still be free, and trips already made would gain nothing.
11. **Each planning agent for itself.** Rejected: their accounts of one difference can disagree.
12. **A reader's judgement, in one place, that may only report.** Chosen.

**Where the report stands**

13. **The itinerary.** Rejected: the group's page is built from it.
14. **The validation report or the satisfaction metrics.** Rejected: both come after the plan. The
    validator judges no preference, and a later trip reads the metrics (`ADR-027` § 1).
15. **The change summary, the trip log, or a file of its own.** Rejected: the first two only grow,
    so a settled difference would stay, and a new file is one more to write and erase.
16. **The run's words alone.** Rejected: they go with the chat.
17. **The traveller model, among the updates kept for information.** Chosen.

## Decision

### 1. Which governs

> **What the travellers do together follows the group's line. What is one traveller's own follows
> that traveller's answer.**

**What the two are.** *The group's line* is any statement in the trip's file of what the party as a
whole likes or wants of the trip, wherever it stands. That is the test. Today's examples stand under
`## Soft Preferences`, `## Trip Style`, `## Budget Posture` and `Dietary preferences`, all under
this one rule. Such a line can stand under `## Notes for All Agents` too, and governs the others
where they disagree. A fact, a booking, a limit, the party's `Travel mode`, who is where on which
day, or how the agents should work is not a group's line. Nor is a line about named people, which is
the organizer's word about them alone. *A traveller's answer* is what they said about themself, on
their trip form or in their lasting record. While they have filed nothing, it is what the organizer
stated in their place.

**The test: whose part is it?** A part is anything in the plan that can go one way or another: a
place, a start time, a dish. It is *a traveller's own* when it can go their way and leave everybody
else's day as it stands: their dish, their free hour, a slot, or a track beside the group's plan,
which belongs to whoever is on it. Every other part is *shared*, and so is one you cannot place. For
someone travelling alone every part is shared: the line is their own word about this trip, and a
narrower answer, such as one splurge, still refines it.

**The order.** The first of these that applies governs.

1. **What always comes first:** a need, a hard constraint, a booked or settled event, and today's
   rule for a moment marked for everyone. This rule changes none of them.
2. **A desire marked `anchor` is built for:** inside the group's line where it fits, or else in the
   traveller's own part, or else once in the shared plan against the line, where anybody may sit it
   out. In a party of two the last two swap. One wanted every day is never met against the line.
3. **In a shared part, the group's line,** or, where none speaks to it, the plan as today. A `wish`,
   a `nice-to-have` and every softer answer are met inside the line or in the traveller's own part,
   and take nobody else off it.
4. **In a traveller's own part,** their desires, then their other answers, then a line that names
   them, then the group's line, which also settles a track whose people differ.

**It counts nobody.** The answer is the same whether one traveller differs from the line or all of
them do. In a shared part, no traveller's answer governs another's.

**It chooses between the two and changes neither.** Both statements stand as written. A line still
gives way to what it gives way to today, such as the order of a day.

**What is not named.** A statement, a part or a heading not named here is placed by the tests above.
Words that might be a need are held as Decision 3 says.

### 2. What a traveller who differs is owed

A traveller *differs* when the group's line, followed with no thought for them, would give them what
they would rather not have or rule out what they want. A line for landmarks rules out no
lesser-known place, so somebody who likes those does not differ. Where the line wins, the agents
look for room for them, in this order:

1. a choice that keeps the group's line and suits them too;
2. their own way inside the shared part: another dish, a shorter stay, a later start;
3. a slot or a track of their own beside it, by the rules a split has today. Nobody who needs
   company is sent alone.

Where none fits, the group's line holds. So a difference ends in one of two ways: some part of the
plan goes that traveller's way, or the run names the traveller and the field to the organizer as
having none. A `nice-to-have` is owed neither, and is not reported: missing it is no loss. Nor is
anything owed or reported in a party of one.

Inside a shared part the plan names nobody: the plain dish, the cheaper plate or the later start is
written as open to anyone. A track of their own names who is on it, as today. No plan says that a
part is there because somebody's answer differs. `ADR-030` §§ 2 and 5 keep needs and money off every
page.

### 3. A need is outside this rule, by what the words say

An allergy, a health limit, a religious or ethical diet, a spending limit and every other hard
constraint is a need and not a preference. What is written where needs are asked for is one.
Anywhere else, **what the words say decides, never the line they stand on,** in the trip's file and
in a traveller's answers alike. This does not reach the free text under *Anything else*: no prompt
names it, and `ADR-061` Decision 3, once built, keeps it from the reconcile and names the line to
the organizer instead. "No shellfish, it puts Jordan in hospital" is a need under *Soft Preferences*
too.

Words that might be about health, safety, faith, conscience or a limit on money are held as a need
until somebody says otherwise. A liking put strongly, such as "I can't do mornings" or "keep it
cheap", is not one. A need held in doubt gives that person a safe choice in each shared part, or
their own way round it, and the group keeps its line. Where nobody is named, every shared part has
that choice. The reconcile says where the words stand, quoting nothing, so that they can be moved to
where needs are recorded. The rest of the line, `Dietary preferences` included, is the group's line.

### 4. How a difference is noticed

**The reconcile notices it, by judgement,** before anything is planned. It sets each group's line,
and each line about a named traveller, beside every answer that says how that person likes a trip to
be: time together, where they like to sleep and how they like to travel, as well as pace, food,
money and desires. An unanswered field never differs, and is not agreement either.

**The judgement may only report.** It changes no line, no answer and nothing a plan is made from.
Each agent applies Decision 1 to what it reads, and never takes a missing report for agreement.

**It can be wrong:** miss a difference, see one that is not there, and change from one run to the
next. In doubt it reports.

### 5. The report

**Each line names a traveller, the field of theirs that differs, and where the group's line
stands,** such as the second line under *Trip Style*. It carries neither value, and does not say
which way they differ (`ADR-015` clause 7).

- **Where:** in `outputs/traveler-model.md`, in the block of update signals, in the part kept for
  information. A line ahead of that part would be taken as a reason to replan. No page is built from
  that file, an erasure takes a name out of that block, and each reconcile writes it afresh.
- **Who is told, and when:** the organizer. A run that makes a plan shows the lines as soon as the
  reconcile returns, before any agent plans, and so does every verb that shows that block. A line
  that every answer on it differs from is said first. The run asks nothing: the organizer can stop
  it and change the line.
- **After the plan:** whoever Decision 2 left with nothing is named in the run's closing words,
  which are lost if nobody reads them. As today, an `anchor` or `wish` with no place also reads
  `not covered` in `outputs/satisfaction-metrics.md`, and an `anchor` with none is noted in the
  itinerary's open decisions, which no page shows.
- **Never:** in the itinerary, that note aside, or on the group's page, in the change summary or the
  validation report, in an interview, or in anything given to a traveller. Telling them is the
  organizer's to do.

### 6. Budget owes the same report

"Refines, never replaces" stands, and Decision 1 says what it comes to: the group's tier sets what
is shared, and a traveller's lean sets their own picks. **A difference is reported as any other
is.** The report carries no figure, and neither side becomes a source for a price (`ADR-018` § 8).

### 7. Travel style has a trip-level counterpart

`reference/data-model.md` says that a traveller's travel style has "no trip-level twin". **That is
not true:** `## Trip Style` speaks to the same ground. It says the same of interests and tastes,
which is untrue too: its own row for `Dietary preferences` says a person's `Cuisine appetite`
informs it. The words hold only for what one person has seen or done at this destination before.

What the words guarded stands: a traveller's answer belongs to their own file, and is neither copied
into the trip's nor replaced by it.

### 8. Cases

- **A line about named people** applies to their own parts alone, after their own answers, and the
  organizer is told where the two differ.
- **A line about some of the party, unnamed,** such as "one or two of us don't care for museums", is
  a group's line that asks for a way out. The plan offers one to everybody, and nobody is guessed to
  be meant.
- **A `[THIRD-PARTY]` member** has needs on file and nothing else (`ADR-006`), so no report names
  them.
- **A traveller there for some days:** the rule runs on those.
- **Two travellers who differ in opposite directions:** the line governs what they share, and each
  is owed Decision 2.
- **A day the group splits:** the group's own plan keeps the line. A track beside it is its people's
  own.
- **A moment marked for everyone** is shared, so the line governs it. Whoever marked it is not split
  from it, as today, and Decision 2 gives nobody else a track out of it.
- **The organizer changes a line after a plan exists:** the plan stands until it is planned again,
  and the act that records the change says so. Booked and settled events stay.

## Consequences

- **What it costs.** A traveller's wish can lose to the group's line, and only the organizer hears
  of it. A line stands even where nobody on the trip agrees with it, until the organizer changes it.
  The organizer learns by name whose money differs. A large group can get a long list, some of it
  wrong.

**What this makes false or necessary elsewhere.** A prompt has to conform where a group's line or a
traveller's answer could change what it writes for a plan. Today:

- **`agents/00-enrichment.md`:** the comparison and its lines; saying where a need stands on a
  preference line, as it does for `## Group`; and its rule never to promote a desire into a
  constraint.
- **`agents/01-activities.md`:** both sides, where its *Input* names neither `## Soft Preferences`
  nor `Novelty vs comfort` or `Interests`; and a candidate for whoever differs.
- **`agents/02-food.md`:** its hard-filter sentence has to part needs from tastes, and it has to
  read the group's lines on food and `Cuisine appetite`. Its floor for a replaced meal, which each
  traveller's `Splurge appetite` refines, is the group's alone where the meal is shared, except in a
  party of one. Its example of one traveller's taste is a vegetarian, whose diet is a need.
- **`agents/03-scheduling.md`:** the group's line on how full a day is and when it starts. What it
  reads from the model stays as it is, because a traveller's own hours are the hub's to place.
- **`agents/04-transport.md`:** a group's line about getting around.
- **`agents/05-hub-planner.md`:** the rule; `Pace`, `Day rhythm` and the other answers; the room
  Decision 2 owes; and the names it returns to the run. Its *Parallel Track* block says whose want
  set a track off, and the page shows it. That goes, as `ADR-030` § 5 already asks. So does what it
  and the activities prompt say, that a `Dislikes` is never a need.
- **`agents/06-validator.md`:** a need on a preference line is audited as a need, and an itinerary
  that says somebody differs is a finding. Its words on a replaced meal follow the food prompt's. It
  does not grade this rule.
- **`agents/07-nightlife.md`:** the group's line shapes what it lists, and does not open its gate:
  `ADR-001` § 3 leaves that to a traveller's desire or an occasion.
- **`agents/destination-ideation.md`** owes nothing: it ranks places, before there is a plan.
- **`reference/data-model.md`:** a home for the rule the prompts cite; its sentence that the section
  a fact is written in sets how severe it is, which stays true where needs are asked for; both "no
  trip-level twin" claims; the report, beside the budget rule and among the dispositions; and what a
  `wish` yields to, which gains the group's line in a shared part.
- **`templates/traveler-intake.template.md`:** the same of a `wish`.
- **`templates/trip-context.template.md`:** what its notes tell the organizer a line does.
- **`skills/trip/SKILL.md`:** `plan` and `replan` show that block to nobody, no verb shows a name
  the hub returns, `plan` shows where a need stands for `## Group` alone, and `replan` reconciles
  only for a changed profile. A changed line needs that too, which `CLAUDE.md` § *Modes* then has to
  say.
- **`skills/trip-record/SKILL.md`:** what `fact` says after it changes a group's line, and showing
  where a need stands outside `## Group` too.

**What cannot land apart.** The rule and the prompts that find and place things conform in one
change:

- **The rule without the report** would settle each difference in silence. The report alone changes
  no plan, and `/trip-record travelers` already shows that block, so it can come first.
- **The new reading of the `Dietary preferences` line without Decision 3,** in every prompt that
  acts on a need, would take from an allergy typed there the only hold it has.
- **The agents that find choices, without the hub,** find what nobody places. The hub without them
  has nothing to give whoever differs.
- **What a `wish` yields to** changes in the reference, on the form and in the hub together, or the
  form promises more than the plan keeps.

The "no trip-level twin" claims are false today, so their correction can land alone. Decision 3 can
come first, and so make an allergy safer. The transport and nightlife prompts and the template's
notes can follow the rule, and not come before it.

**What stays open**

- **Nothing enforces the rule.** No check can tell whether two sentences differ, or whether a plan
  gave somebody room.
- **A name or a need typed into a group's line** stands in the file the group's page is built from,
  and an erasure reports the name without removing it. Both are so today.

**Not decided here:** two of the group's lines that disagree, outside *Notes for All Agents*; the
rule of `ADR-027` § 5, which asks for exact comparison where a group's value has a slot keyed to the
traveller's own field, as none has here; whether a saved group may hold preferences (#2851); when
interests are far enough apart for a split; whom a moment marked for everyone keeps in from any
other split, where the form says everyone and the hub says whoever marked it.

This record supersedes no part of an earlier one.

## References

- #1459, the card. #674, the law on rules over an enumeration.
- `ADR-001` § 3; `ADR-006`; `ADR-015` clause 7; `ADR-018` § 8; `ADR-027` §§ 1, 3 and 5; `ADR-030` §§
  2 and 5; `ADR-047`; `ADR-051`; `ADR-061` Decision 3.
- `reference/data-model.md` §§ *Desires*, *Lifecycle facets* and *The report*; `CLAUDE.md` § *Rules
  over an enumeration*.
