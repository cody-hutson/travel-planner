# ADR-074: A traveller's spending limit is checked in private — three answers, one private home, repairs made before the plan is written, and the local fares and dated rate the comparison needs, superseding ADR-018 §§ 3 and 7, ADR-001 § 3 and ADR-049 Decision 1 in part

- **Status:** Proposed
- **Deciders:** repo maintainer
- **Driving work:** #2619, in the *Plans keep each traveller's budget, and a re-plan keeps price tiers
  and legs right* milestone.
- **What its words mean.** A *cap* is a need of the category `Budget cap`: the most a traveller says
  they will spend, a day or on the whole trip. The *line* is the unallocated line of
  `outputs/cost-estimate.md`. A *journey* is a row of the transit table, the *Point-to-Point Transit
  Matrix* of `outputs/transport-brief.md`.
- **What this record is.** How a cap is compared with what the plan costs, who repairs a plan that
  breaks one, where the answer is kept, where the reason for a change is kept, and what the estimate gains
  so that the answer is worth having.
- **What this record is not.** It does not say how a shared ride's fare is divided: that is `ADR-073`.
  It gives no score, and it reads no price out of what somebody is willing to spend (`ADR-018` § 8).

## Context

A traveller can write a hard limit into their form. It reaches `outputs/traveler-model.md` as a need, and
no check reads it: the validator's prompt says so. A plan can cost one person more than they said
they have, and nobody is told.

Four things stand in the way of a simple check.

**The obvious place to report it tells the group.** Every failed need is a Critical in
`outputs/validation-report.md`, and the hub repairs a Critical in files the group reads. *"Dinner
replaced with a lower-cost one"* in a party of three tells two people about the third. A limit on
money is personal in a way a closed museum is not.

**The estimate is too low to compare.** It leaves out every local journey and says so. A week of metro
rides and two taxis is real money to the person with the least of it.

**A cap can get into the file the trip's page is built from.** Today's rules send a need that applies to
one trip to `trip-context.md`, with the traveller's name on it, and the research agents read the need
themselves and say in their lists what fits whom.

**A cap is often in another currency,** and the one line that holds a rate carries neither its date nor
its source.

## Decision drivers

- A cap that is broken is found, and the person who can do something about it is told.
- No other traveller can learn that a cap exists, whose it is, or how much.
- "We could not tell" is never shown as "it is fine".
- The estimate stays free of anybody's private answers (`ADR-011` § 6, `ADR-018` § 8).
- Nothing is invented: no rate, no fare, no score.

## Options considered

1. **A pass or fail row beside the other needs, and a Critical when it fails.** The card's first idea,
   and today's pattern. Rejected: the Critical and its repair are read by the group, and a pair of
   answers has to call "we could not tell" one or the other.
2. **A Critical with its reason taken out,** such as "a private need fails on day 4". Rejected: with
   three travellers it says almost as much, and it stands only on trips that have a cap.
3. **The hub repairs in a second pass, after the validator finds a break.** Rejected: every plan that
   breaks a cap would leave a second version row and a second change entry, with the repair in them and
   nothing else.
4. **Report it to the organizer and repair nothing.** Rejected: a need draws the box a plan is made in,
   and this one would be the only need a plan may break. Decision 4 keeps one part of it, for a run that
   moves nothing else and for a reorder.
5. **The hub compares and repairs before it writes; the validator compares again and records the answer
   in one private table.** Chosen.

## Decision

1. **Three answers:** `kept`, `broken`, `cannot be decided`. `reference/data-model.md` holds the order in
   which they are taken, and both agents cite it. *Broken* rests on the traveller's high figure alone.
   *Kept* needs every cost priced, the whole line added (`ADR-073` Decision 7), one unit of local money
   added for each item, which is a place in the plan or an arrival or departure ride, and one twentieth of
   the cap to spare, or one tenth where a rate is used. The unit is there because those prices are read in
   whole units, rounded down; the fare of a journey in between keeps its cents. The twentieth is there
   because a price can rise before the trip, and the tenth because a rate moves as well. Whatever neither
   rule settles cannot be decided.
2. **One home for the answer, and one for the cap.** The answer stands in the *Budget caps* table of
   `outputs/satisfaction-metrics.md`, which is `internal-hard`, and in no other file or reply. The list of
   Decision 5, in the same file, may point to the table and says no more of a cap. The table is there on
   every trip, and where there is no cap it says so, there. It gives by how much a cap is broken and by
   what, or what is known, what is left and what is missing. The cap itself stays with its traveller's
   needs and is never written into `trip-context.md`, which the trip's page is built from: no agent asks
   for it there and no verb puts it there.
3. **No Critical.** A cap stands outside the rule that every failed need is a constraint Critical. It is
   no less serious. The reason is where a Critical is written and repaired: in a report that no page shows
   and the organizer may pass on, and in files the group reads.
4. **The hub repairs before it writes.** It places the plan, works out the estimate, compares, and
   repairs in a fixed order: the same thing for less, another place for the same wishes with a price on
   file, the dear thing as an alternative with something cheap or free on file in its place. Each holds for
   everybody on the outing. None touches a booked or settled event, breaks a need, loses an anchor or singles
   anybody out, and none makes an `option` the plan's choice. Where nothing is left, the plan stands and the
   organizer reads why in the private table.

   **One exception, decided by the operator on 2027-01-01.** Where a plan is on file and nothing else in
   this run moves it, a broken cap moves nothing either. The test is the change summary: without the repair
   it would have no row for something added, dropped or moved. A corrected note, or a line that says where a
   night is spent, moves nothing. The private table says by how much and on what, and names a cheaper choice
   on file that the organizer can ask for, or says that there is none. Nothing happens when a cap arrives:
   the check comes with the next planning run. Where a plan or a replan changes the plan for another reason,
   the cap is fitted in at the same time.

   `ADR-066` § 3 makes a spending limit a need, and the hub prompt puts needs first, so this is an
   exception to both. The reason: the change would hold the repair and nothing else. In a party of two the
   other person could guess whose limit it was, and what somebody has guessed can't be taken back.

   **A reorder swaps nothing for a cap.** It keeps the group's selections and gives them another order, and
   that is its own rule in `CLAUDE.md` § *Modes*. The question the operator answered named no reorder, so the
   rule stands: the plan is reordered, nothing is changed for the cap, and the private table says the same
   things as above. A reorder that is itself the recovery from a disruption follows the recovery flow, as
   before. That section's register of mode-gated behaviours names it as *keep selections*, under the row
   every reorder fills, so the entry says nothing of a cap.

   **An `option` stays one until somebody asks.** `reference/data-model.md` makes its promotion a deliberate
   act. The three repairs take what is on file and is no `option`. Where none of them helps and a cheaper
   `option` would, the run changes nothing for the cap, and the private table names that option. The
   organizer asking for it is the deliberate act.
5. **What was told in private is never given as a reason.** Outside one private list, no file and no reply
   says that a traveller's money, or somebody's changed answer, moved something. On every trip a change is
   explained by what the new choice gives the day and never by why the old one went. A closed door and a
   lost booking are not named as the reason either, or a change made for a cap would be the one that gives
   none. So that change reads like any other. What a recovery lost is still said, by the recovery itself,
   because people have to know which booking is gone. A first plan follows the same rule: where the hub
   passes over a suggestion, and on an evening with no night out, it says what the day has and not why.
   Where a slot is filled again on a plan on file, a place passed over for it is named in the private list
   alone, whatever the reason: said in one plan and not in the next, it would be a clue. For the same reason the
   estimate's one line on the group's own budget tier (`ADR-018` § 8) stands on every trip or on none, and
   it stands on every trip. Neither the hub nor the audit says that a
   replacement kept its price tier, because the words would be missing where a cap took a lower one.
   The audit report repeats nothing of the private file, on any trip: where an agent may choose, it copies
   the table of needs when no row in it is private, and a cap has no row there. A replacement keeps the
   hour of what it replaces where it can, the estimate's row `No day` stands on every trip, and a single
   price is read one way: left open, each could go with a cap, and on test trips the hour did.
   Every prompt that reads the model is bound, the research agents included. What the group itself says
   about money, such as a cheaper hotel it chose, may be said.

   **The true reason is kept in that one list.** *Reasons* stands in the hub's part of
   `outputs/satisfaction-metrics.md` on every trip, and says `none` where it is empty. Kept nowhere, a
   reason would be lost to the organizer too, who could not disagree with a choice, or move a place that was
   only shut that day. The list has an entry for each place or block that left the plan, each suggestion
   passed over, each objective that gave way and each evening with no night out, whatever the reason was. It
   names nobody and gives no amount. Where a cap was the reason, the entry points to the table of Decision 2.
   Where it was something else told in private, the entry says that and no more. `reference/data-model.md`
   holds the form.

   **Asked why, every reply names that file and gives no reason.** The answer is the same for every change.
   An answer for a shut museum and none for a cap would give the cap away.

   **An entry is carried while its choice stands in the plan, and goes without a word when it doesn't.** No
   other file holds the reason, so a rebuild can't write it again. `ADR-049` Decision 1 would have it named
   before it goes, and that would say it aloud.
6. **Local journeys enter the estimate.** The transit table gains a column, `Fare`, with no marker and no
   id, as `reference/data-architecture.md` § 4.5 has a cost in a table. Each journey of the plan is
   counted once for the people on it, and a journey with no fare is counted as unpriced. A fare holds for
   the way back too, unless that has its own.
7. **Preload is part of the estimate, and never an addition to it.** It is what of the estimate is paid
   from the recommended card: the pass, or the fares of the journeys without one.
8. **A rate has a source and a date.** They stand with the rate on the `**Currency:**` line, one pair for
   each home currency. Enrichment writes it from a web search, or from what the organizer gives, or writes
   that there is none. A comparison takes a rate at most 90 days old. Without one, a cap in that currency
   cannot be decided.
9. **What this supersedes, in part.** In `ADR-018` § 7, the three sentences that make preload a separate
   sum and keep the journeys of the transit table out of it. In `ADR-018` § 3, *"and the date the baseline
   was enriched"*: the date is the one the rate's source gives. Two things are added there and replace
   nothing: § 3's projection may be in any home currency and not in dollars alone, and § 10's pair for
   each traveller has a second beside it, for journeys. In `ADR-001`, the reason that the last paragraph
   of its Decision puts in a *no nightlife tonight* note: the note says what the evening has instead. In
   `ADR-049` Decision 1, that a unit no input can rebuild is kept or named before it goes, as far as an
   entry of *Reasons*. The rest of the three records stands. It takes effect with the change that writes
   these rules in the prompts.

## Consequences

- **"Cannot be decided" will be a common answer.** One unpriced meal or journey is enough. That is honest,
  and the table gives the known part, what is left and each thing with no price, so the organizer can look
  one up. A cap the plan clearly breaks is still found, because *broken* needs no full pricing.
- **Every traveller's total rises,** because the local journeys are in it now.
- **What the exception costs.** Somebody over their limit stays over it until the organizer reads the table
  and asks for a change, or until a plan or a replan changes the plan for another reason.
- **What another traveller can still guess.** Where a plan changes for other reasons too, a dear dinner that
  goes is one change among several, and no line says why it went. On a first plan the group has no older
  one to compare with. Somebody who asks the organizer why a plan changed gets the organizer's answer,
  which no rule here covers, and the organizer may have read the reason in *Reasons*.
- **What the working files can still tell.** A research agent leaves out a place that breaks another need,
  and it can't weigh a cap: that takes the sums of the whole plan. So a place that stands first in a
  replacement section, and is not the plan's choice, points to a cap for a reader who knows these rules,
  and the prices tell roughly how much. The scheduling framework names that place as well, and the report,
  silent on a lower place the hub chose itself, points the same way. On a first plan the plan file does
  it too: its *Spoke Deviations* name the place that gave way, and `outputs/links-reference.md` has both
  prices. A place left out for another need
  can still stand in the older list, and its own entry can show what that need is, such as what its kitchen
  can't leave out. Made-up trips of three, on 2027-01-02, showed both. Those files don't tell whose cap or
  need it is, but in a party of two the other one can tell. No page shows them, but the organizer may pass
  them on. Listing for everybody a place that breaks somebody's allergy would hide it, and that is the
  worse of the two.
- **Somebody shown the private file sees every reason,** and that a cap or a private answer was behind a
  change, with nobody's name. In a small party that can be enough to guess. Every planning run ends by
  telling the organizer to read the file and not to pass it on.
- **Nothing checks what stands in *Reasons*.** A finding about it would stand in a report the organizer may
  pass on, so the validator says nothing. A name or an amount written there by mistake is found by the
  organizer alone.
- **No program can prove the silence on a real trip.** A check can hold the prompts to the rule and hold a
  made-up trip to it. It cannot know what a real traveller's words mean.
- **The organizer may have to speak to somebody alone.** The table says so, in those words.
- **A cap can still stand in `trip-context.md`,** on an older trip or a new one, and the daily plan may
  repeat it under a day's *Constraint Compliance*. The trip form sends a need for one trip to that file,
  so a traveller can ask for a limit to be put there. Given to a verb or said in chat, it goes to
  `/trip-record travelers` instead. A sentence in the form itself waits for the next regrade of the graded
  interviews, whose grades a change to the form puts out of date. A cap that stands in the file is
  compared like any other, and the private table says which line of the trip file to take out and which
  lines of the plan repeat it. Nothing takes out the plan's line by itself until that day is written
  again. The site build leaves out both. That rests on the instruction alone, and a page published before
  this may still show one. The check every publish runs can't be given a row for a cap: the hub's copy of
  the traveller data is made from the same rows, so the cap would be hidden from the agent that compares
  it, and an amount of three digits would match ordinary prices.
- **What this makes false or necessary elsewhere:** the sentence of `agents/06-validator.md` that says no
  shipped check audits a cap; the *Preload* and *Currency* rows of `agents/05-hub-planner.md`, and its
  word that a reason goes with each deviation and with an evening that has no night out; the paragraph of
  `agents/04-transport.md` that says the transit table gains nothing; the `**Currency:**` line of
  `templates/trip-context.template.md`; the read lists of `skills/trip/SKILL.md`; the lines of
  `reference/data-model.md` and `agents/00-enrichment.md` that send a need for one trip to
  `trip-context.md`; and the prompts of the research agents, which say nothing of a cap today.
  An estimate written before this has no journeys in it, and the next plan writes it again.
- **Reversibility.** CHEAP. Every file this touches is written again at the next plan, and no published
  page carries any of it.

## References

- `ADR-018` §§ 3, 7 and 8; `ADR-011` § 6; `ADR-073`; `ADR-030` §§ 2 and 5; `ADR-066` Decisions 2 and 3;
  `ADR-070` Decision 4.
- `reference/data-model.md` § *Satisfaction Metrics*; `reference/data-architecture.md` § 4.5.
- `agents/00-enrichment.md`, `agents/04-transport.md`, `agents/05-hub-planner.md`,
  `agents/06-validator.md`; `skills/trip/SKILL.md` § *Standing clause*.
