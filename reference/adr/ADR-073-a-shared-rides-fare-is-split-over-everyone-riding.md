# ADR-073: A shared ride's fare is split over everyone riding — the share of a rider the roster does not name goes on the estimate's unallocated line, superseding ADR-018 § 4 and ADR-041 Decision 8 in part

- **Status:** Proposed
- **Deciders:** repo maintainer
- **Driving work:** #2713 and #2619, in the *Plans keep each traveller's budget, and a re-plan keeps
  price tiers and legs right* milestone.
- **What its words mean.** An *unnamed rider* is someone a ride is planned for whom its
  `**Passengers:**` line counts and does not name: the `+ <n> party member(s) outside the roster` at
  the end of it. The *line* is the unallocated line of `outputs/cost-estimate.md`, which holds money
  charged to no traveller. A *cap* is the most a traveller says they will spend.
- **What this record is.** One rule for dividing the fare of a ride that carries an unnamed rider.
- **What this record is not.** It does not say how many unnamed riders a ride has, or where they start.
  It takes that number from the ride's own line, whatever the number rests on. It builds nothing.

## Context

Four people share a van. Three are on the roster. The fourth will never file a profile, so the brief
writes "and 1 party member outside the roster". The van is €60, €15 each.

The estimate answers this in two ways today, and neither is right. The brief gives an arrival's price
per person. So each named traveller is charged €15, and the other €15 is in no figure at all. It gives
a departure's price for the group only. There the whole €60 goes on the line, and nobody is charged a
cent. One van, out and back: a traveller is charged €15 in one direction and nothing in the other.

`ADR-041` Decision 8 chose the second answer: a line that ends in a count is, it says, not a set of riders
that can be told. It lists both gaps among its residuals, for later. They matter more once a traveller's
ceiling is compared with their cap: a ride charged to nobody makes every ceiling too low, and a plan over
the cap passes.

`ADR-018` § 4 already holds the principle. A group price divides equally over the people on that ride,
and is never divided when those people cannot be told. Here they can: the line names three and counts
one. What is missing is a name for one of them, not their number.

## Decision drivers

- **Fair to a traveller with a cap.** Neither charged for someone else's seat, nor told a shared ride is
  free.
- **One van, one answer,** whichever way the brief states its price.
- **The money adds up.** The shares come to the fare, with no part lost.
- **No person shown.** Nothing says who the unnamed rider is, or what they need.
- **Nothing invented.** A ride whose riders cannot be counted is still not divided.

## Options considered

1. **The whole fare on the line, as today.** Rejected: every named traveller on the ride looks cheaper
   than they are, and a cap check passes a plan that breaks the cap.
2. **Over the named riders only.** Rejected: each pays for a seat that is not theirs, and a plan inside
   a cap can be reported as over it. It also hides that someone else is riding.
3. **Over everyone riding, with the unnamed shares on the line.** Chosen.
4. **Over everyone, with the unnamed share charged to whoever brings that person.** Rejected: a form may
   say who brings them, not who pays, and a guess would put one traveller's money on another.

## Decision

1. **The riders are everyone the ride's line names or counts.** Each takes one equal share. A named
   rider's share goes in their own row. The unnamed shares go on the line.
2. **It holds for both kinds of price.** A group price is divided by the number of riders. A per-person
   price is one share already: each named rider is charged it, and it goes on the line once for each
   unnamed rider. Where the price is a range, each end is treated the same way.
3. **What the line says of them:** the ride, the money and how many shares it is. Where the brief marks
   the count `(assumed)`, it says `assumed`. It carries no name, no need and no reason.
4. **It adds up, once.** The named shares and the line come to the whole fare, as far as the brief's
   whole-unit price states it. The trip total includes the line, so it holds that fare once. What rounding
   leaves over goes on the line.
5. **Which rule governs.** First, where the riders cannot be counted, the fare goes on the line whole,
   as `ADR-018` § 4 says. Then, where the plan cannot tell whether a named rider is there on that day,
   it goes on the line whole, as `ADR-018` § 5 says. Otherwise it is divided. Anyone a line counts and
   does not name is an unnamed rider, for whatever reason the name is missing.
6. **Rides only.** A venue's group price keeps the rule it has: nothing tells the estimate whether an
   unnamed member is there, so no share is set aside for one. Nor is anything else they cost, a ticket
   or a meal, in any figure. A journey of the transit table has no such line either, so this rule does not
   reach it: its group fare keeps the rule it has.
7. **Three answers where a ceiling is compared with a cap,** never two. Somebody pays the line, and the
   estimate does not say who.
   - **Broken:** the traveller's ceiling alone is over the cap.
   - **Kept:** their ceiling and the whole line together are inside it.
   - **Cannot be decided:** everything between. It is never reported as kept.

   Whatever makes the comparison says that an answer cannot be decided in
   `outputs/satisfaction-metrics.md` and nowhere else. Said in the estimate, the plan or the change summary,
   it would show that there is a cap. The same three answers cover a count marked `assumed`.
8. **What this supersedes, in part.** In `ADR-041` Decision 8, the last sentence, which puts such a
   fare on the line whole, and the two residuals about that fare. In `ADR-018` § 4, *"A `per-person`
   figure needs no allocation at all"*: still so for a named traveller, but an unnamed rider's share now
   goes on the line. The rest of both records stands. It takes effect with the change that writes this
   rule in the hub's estimation rules.

**In numbers.**

| The ride | Each named rider | The line |
|---|---|---|
| €60 for the group, 3 named and 1 unnamed | €15 | €15, 1 of 4 shares |
| €15 per person, the same four | €15 | €15, 1 of 4 shares |
| €90 for the group, 3 named and 2 unnamed | €18 | €36, 2 of 5 shares |
| €90 for the group, 3 named, nobody unnamed | €30 | nothing |
| €60 for the group, 2 named and 1 assumed | €20 | €20, 1 of 3 shares, assumed |
| €50 for the group, 3 named and 1 unnamed | €12 | €14, 1 of 4 shares and what rounding leaves |
| €100 for the group, 2 named and 3 unnamed | €20 | €60, 3 of 5 shares |

In the last row two parents bring three children, and each parent really pays €50. Say each has a cap of
€45 and this is their only cost. The ceiling alone, €20, is inside. With the line it is €80. So the answer
is that it cannot be decided.

## Consequences

- **A cap check reads a fuller ceiling.** A shared ride is in each named traveller's figure, so those
  figures rise, and the trip total now holds money no row held before.
- **Some caps can no longer be called kept.** A trip with money on the line answers "cannot be decided"
  where a traveller's ceiling is near their cap. That is the honest answer, and it is not a pass.
- **An assumed count can be wrong.** With two named and one assumed, if that person rides elsewhere, each of
  the two pays €30 and not €20. The word `assumed` is the warning.
- **A per-person price can hold a few coins less than the fare.** The brief floors a price to the whole
  unit. A €50 van stated per person is four times €12.
- **Nobody is easier to identify.** The estimate is never rendered (`ADR-030` § 2). The brief already says
  an unnamed person is on that ride. The number is read from there and never from the traveller model, so
  the bound `ADR-011` § 6 sets on what the estimate takes from a traveller's own files stands.
- **What this makes false or necessary elsewhere:** the *Allocation* row of `agents/05-hub-planner.md`,
  which calls such a line an undeterminable set and does not say that the trip total includes the line;
  and the cost-field clauses of `agents/04-transport.md`, which say that a per-person price needs no
  allocation.
- **Reversibility.** CHEAP while `Proposed`, and CHEAP after: one table row. Every estimate is written
  again at the next plan.

## References

- `ADR-041` Decision 8, and its declared residuals.
- `ADR-018` §§ 4 and 5; `ADR-011` § 6; `ADR-030` § 2; `reference/data-model.md`, the `Party` field.
- `agents/05-hub-planner.md` § *Output: outputs/cost-estimate.md*; `agents/04-transport.md`
  §§ *Arrival Transport* and *Departure Logistics*.
