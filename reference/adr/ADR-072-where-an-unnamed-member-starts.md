# ADR-072: Where an unnamed member starts is not kept — transport counts them on the main booking, and each time the organizer is told in one plain line that this is a guess

- **Status:** Proposed
- **Deciders:** repo maintainer
- **Driving work:** #2713, in the *Plans keep each traveller's budget, and a re-plan keeps price tiers
  and legs right* milestone.
- **What its words mean.** An *unnamed member* is a party member who will never file a profile, whose
  needs the organizer gives: an entry of `outputs/traveler-model.md` marked `[OPERATOR-PROVIDED]` and
  `[THIRD-PARTY]` and not `[ROSTERED]`. The *count* is how many of them there are. The *main booking* is
  `Origin A`. A *ride* is one arrival or departure stream of the transport brief. The *organizer* is the
  operator, speaking for the group. The *line* is the sentence this record has the organizer told.
- **What this record is.** A decision on whether the planner may keep a number saying how many unnamed
  members start from each place. The answer is no, and the planner says each time what it does not know.
- **What this record is not.** It changes no earlier record. It does not say how a fare is split.

## Context

Five people are going to Lisbon. Wren and Ash fly from Bristol, the main booking. Sol flies from Dublin,
Pat from Leeds. The fifth flies from Leeds with Pat, and will never file a profile.

Nothing records where that person starts. `ADR-006` lets the planner keep their needs and no more, and
`ADR-041` adds only that they are counted. So transport counts them on the main booking. The ride from
the Bristol flight is planned for three when two are on it. The ride from the Leeds flight is planned for
one when two are.

The brief marks that count `(assumed)` and flags it `VERIFY`. But no command shows the brief to the
organizer, so the flag reaches the steps that read the file, and not the one person who knows the answer.

Where the trip records one origin, there is no flag at all. A fourth person who joins three from another
city is counted on the main booking, and nothing says that this is a guess or that no ride is planned for
them.

An origin is not a need. `ADR-006` names its second class "Identity (logistics facets)" and decides two of
them, a passport's country and dates. This record reads that class by what it decides, so an origin is in
neither.

## Decision drivers

- **The organizer knows the answer.** They have to be asked at a moment when they can still act on it.
- **Keep as little as the trip can do with.** The person did not agree to any of it.
- **Nothing on a page,** said outright or left to be worked out.
- **Most such people travel with the family that brings them.** For those, nothing is wrong, and what is
  said must not sound as if something were.

## Options considered

1. **No origin: the `VERIFY` flag stays the accepted cost,** as it is today. Rejected: a trip with one
   origin has no flag, and on the others it sits in a file nobody is shown.
2. **No origin, and a plain line to the organizer on every trip with an unnamed member.** Chosen. It keeps
   nothing new, it ends the silence on a trip with one origin, and it comes in time to book the right ride.
3. **A number beside each origin in `trip-context.md`.** Rejected: the site is built from that file. "One
   more from Leeds" beside four names says where the fifth person starts.
4. **A number in the header of `outputs/traveler-model.md`, outside every entry.** The strongest of the
   others: that file is never rendered, and transport already reads it for the count. It would put the
   second seat in the Leeds ride at every plan. Rejected: where the party has one unnamed member, the
   number is where that person starts. It would also show in the brief beside a named traveller and a city,
   and every ride on the page would have to lose its numbers so as not to point at the one they are on.
   Probably few trips need it.
5. **The origin on the person's own entry.** Rejected: it says where a named person starts, and the entry
   would no longer hold needs only.
6. **A number in the transport brief.** Rejected: there may be no brief yet when the organizer says it, and
   an agent's own output would be the only record of what they said.
7. **A roster row for them,** with their name or without. Rejected, as `ADR-041` did: the row is
   published, and it claims a profile nobody filed.

## Decision

1. **Where an unnamed member starts is recorded nowhere,** as a place, a letter or a number. There is no
   per-origin count, so there is none to keep off a page.
2. **The needs-only boundary of `ADR-006` stands as it is, and so does the count of `ADR-041`.** An origin
   count would have been more than an extension of that count: where the party has one unnamed member it is
   that person's origin, which `ADR-006` does not let the planner keep.
3. **Transport counts every unnamed member on the main booking's rides,** as today. Where the trip has
   another origin, the count is marked `(assumed)` and flagged `VERIFY`. Where the published total is too
   small to hold them all, that is flagged `VERIFY`. Both flags are for whoever reads the brief.
4. **The organizer is told, in one plain line,** whenever a run plans an arrival or a departure for a party
   with an unnamed member, on one origin or several:

   > 1 person who won't fill in a form is counted on the rides of the group from Bristol. If they travel
   > with that group, there is nothing to do. If they come from another city or at another time, those
   > rides are planned for one too many, and the ride they need for one too few or not at all: put that
   > right yourself when you book.

   The words are the same on every trip. For more than one member it opens "2 people who won't fill in a
   form are counted", and its third sentence "For each who comes from another city or at another time". The
   common case comes first, so a family whose child travels with it reads that there is nothing to do. The line names nobody. It names the group they are counted with,
   and no ride that may be short, because nothing records which.
5. **Where the line goes.** Into the transport brief, and into what the run says to the organizer at its
   end. It reaches no other file: not the plan, a page, the change summary, or anything else the group
   sees. Transport ends its reply with it, and the verb that sent transport shows it. It asks nothing and
   stops nothing.
6. **What the organizer can do.** Book the right ride by hand, and leave the plan as it is: a second seat
   written there can show on the page that someone travels with the person named. Or ask the person to
   file a profile: they then hold a roster row, and their origin is recorded like anyone else's. Without a profile they get no
   row (`ADR-041`), so putting them on the roster is not a third way.
7. **This supersedes no part of an earlier record.** It takes effect with the change that writes the line
   into transport's prompt, the trip command and the hub's prompt.

## Consequences

- **What it costs.** On a trip like the one above, the ride stays wrong at every plan, and the organizer
  puts it right at every booking. What they say about it in chat is not kept.
- **A family is told each time,** though nothing is wrong. The planner cannot tell them apart from the
  others without keeping what this record refuses to keep.
- **When nothing is said.** A run that plans no arrival or departure gives no line. Neither does the
  command that shows a trip's status. A trip that already has its plan gives the line only when its rides
  are planned again; so does one a member joins later.
- **Nothing mechanical guards it.** If the line were copied into the plan, a reader would learn that one
  person has no form, which the published total already lets them work out (`ADR-041`), and the city the
  main group leaves from.
- **Probably few trips meet the wrong ride.** It takes an unnamed member who is not on the main booking.
  Nobody has measured how many trips that is.
- **What would reopen it.** An organizer who meets the same wrong ride at plan after plan and is tired of
  putting it right. The fourth option above says where the number would go.
- **Reversibility.** CHEAP. The line can be taken out, and a later record can admit the number.

## References

- `ADR-006` § *Decision*, its amendment of 2026-09-03 and § *Q3*; `ADR-041` Decisions 2 and 4 to 8.
- `reference/data-architecture.md` § 5.1.
- `agents/04-transport.md` § *Arrival Transport*; `skills/trip/SKILL.md` § *Standing clause*;
  `agents/05-hub-planner.md` § *Input*; `templates/trip-context.template.md` § *Additional origins*.
