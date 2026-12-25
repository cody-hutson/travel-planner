# ADR-067: A trip can hold several stays — the planning days read the one the group sleeps at, and a drive is a journey leg, superseding ADR-028 Decisions 1, 2, 3 and 6 and ADR-022 D2.2 in part

- **Status:** Accepted (2026-12-25)
- **Deciders:** repo maintainer
- **Driving work:** #2786, in the *A trip records every stay* milestone.
- **What its words mean.** Decision 1 defines a *stay*. *Stay A* is what `## Accommodation` has
  always held. The *night of* a date begins that evening. The *planning days* are
  `### Effective Planning Days [DERIVED]`. An *unanswered* label holds the form's bracket, an em dash,
  nothing, `No` alone, or `None` or `N/A`, alone or with a remark after `,` `:` `;` `(`, a dash or spaced hyphen.

## Context

`## Accommodation` holds one place, with one check-in time and one check-out time. `ADR-028`
§ *Decision* 3 makes those times inputs of the planning days. Three kinds of trip do not fit:

- **A trip that moves.** `scripts/publish-trip-site.sh` works the planning days out from the first check-in
  and check-out it meets. Run on a trip with three stays, it printed the first stay's check-out for the last
  day.
- **A trip by road or rail.** A leg's line is written for flights, and a drive told in prose gives the
  planning days nothing to read.
- **A trip that knows only its days.** A leg with a day and no time is not read.

**Two facts about the engine bound the answer.**

- `CLAUDE.md` § *Write ownership* gives an untagged sub-block its parent section's writer, and gives a
  new `##` section none until a row names one.
- The itinerary key drops every line in `## Accommodation` that opens `- **Booking status:**` at the
  left margin. That is why confirming a hotel does not read as a change of plan. The planning days are
  inside the key.

## Decision drivers

- **A trip with one stay needs no edit:** the change itself touches neither its file, its key nor a planning
  day it has.
- **Two readers never differ** on which stay is meant, and where the file does not say, both say so.
- **Never a silent wrong time, and never a made-up one.** What is missing is named.
- **Confirming a booking is never a change of plan,** on any stay.
- **A person can type it** without renumbering, in a shape the file already uses.

## Options considered

| Option | Verdict, and why |
|---|---|
| **1. Lettered units under `### Additional stays`, the first stay's lines left as they are** | **Adopted.** One-stay files are untouched. It is the shape `### Additional origins` has, and the writer row, erase report and itinerary key reach it as they stand |
| **2. Every stay a unit, the first included** | Rejected. Every existing trip would need an edit, and its key would move |
| **3. A table, one row per stay** | Rejected. Status becomes a cell, so confirming a hotel moves the key (run). Its columns are hard to type |
| **4. Units nested under a bullet,** as an origin's legs are | Rejected. The status line is then indented, and confirming a hotel moves the key (run) |
| **5. A new `##` section** | Rejected. It needs its own writer row and erase row, and the key keeps a status line there (run) |
| **6. A separate file** | Rejected. A new class, writer, schema and key member |

**Which stay the planning days read.** *The first and last, in the file or by date:* rejected, because one
person's early night would set the group's first day. *The confirmed one:* rejected, because confirming a
hotel would then move the key. *The one most people are named at:* rejected, because the roster would become
an input. **Adopted: the stay the group shares that night** (Decision 2).

**Who is at which stay.** *Not recorded:* rejected, because a split group then has no answer. *A subgroup
named in `## Group`:* rejected, because that line is free prose. **Adopted: roster names on the stay,** as
`Departing travelers:` does.

**Whose dates a line on Stay A gives.** *By a list of headings that mean another place:* rejected, because a
heading not listed is read in silence. *Nobody's, while it is the only stay:* rejected, because a stay left
when another is cancelled keeps its dates. *Stay A's only above its name:* rejected, because people add the
line at the end. **Adopted: by where the line stands** (Decision 1).

**Where a trip's days stand before a flight is picked.** *A line of its own:* rejected, because the day
would stand twice once a flight is picked. **Adopted: a leg may give a day and no time** (Decision 3).

**How a line shows a time nobody has given.** *Words, such as `check-in time not set`:* rejected, because a
time typed by hand leaves them standing and false. *Words that the publish script works out again:* rejected,
because it runs after the page is built, reaches only trips that declare approvers, and would change `ADR-059`
§ 8. **Adopted: the form's own bracket,** which claims nothing (Decision 3).

**Where a stay's place stands before there is a property.** *A new `Place:` line:* rejected, because the
town would stand twice once there is an address. **Adopted: `Address:`** (Decision 1).

## Decision

### 1. How a trip holds its stays

**Stay A is the section's own lines, unchanged** but for the hint on `Address:`, which becomes the one
below. A further stay is a `#### Stay <letter>` unit under `### Additional stays`, which stands in
`## Accommodation` before `### Transit Access [ENRICH]`. Its lines start at the left margin. The template
carries this text, verbatim:

```
### Additional stays

> Omit this whole section for a trip with one stay — one stay is the default shape, and the
> lines above are it.
> One block per **stay**: a place where someone on the trip sleeps, from one check-in to one
> check-out. A place left and come back to is two stays. A place kept while some of the group
> sleep elsewhere is one, and so are bookings that follow on at one property.

#### Stay B
- **Stay dates:** [Day, Date to Day, Date, N nights]
- **Who stays here:** [Only if part of the group — names exactly as they appear in the `## Group` roster — otherwise omit]
- **Why this stay:** [Chosen by the group / Suggested by the planner / Forced by an event or full hotels — and what moving here gains]
- **Property name:** [Hotel / aparthotel / rental / hostel]
- **Booking status:** [Confirmed / Under consideration / Not yet booked]
- **Address:** [Full address — or the town or area, until there is a property]
- **Room type:** [Description — sleeps N, bed configuration]
- **Key amenities:** [Kitchenette, laundry, pool — anything that affects planning]
- **Check-in time:** [Time — affects the day the group arrives here]
- **Check-out time:** [Time — affects the day the group leaves here]

> Add one `#### Stay <letter>` block per further stay. The lines above this section are always
> `Stay A`; once the group has a second stay, add a `Stay dates:` line to them too.
> A letter is a name and not an order: the dates say which stay comes first.
> A stay that names people is theirs alone. Leave the names off the one the group shares.
> Keep to these headings and lines, from the left margin: anything else written here can stop
> the planning days. A note goes under `## Notes for All Agents`, and so does a place only being
> weighed for nights a stay already covers.
> On a trip with several stays, each `[ENRICH]` block below holds one group of lines per stay,
> under a line reading `**Stay A**`, `**Stay B**` and so on.
```

- **`Stay dates:`** is read as `Thu, Jun 11 to Sun, Jun 14, 3 nights`: the check-in date, the check-out
  date, and the count between them, which must agree. Before the dates are known it is
  `3 nights, dates not set`.
- **`Why this stay:`** opens with one of its phrases. Any other words are the reason, and do not say who
  chose.
- The new lines may stand on Stay A too, and need not while it is the only stay.
- **A stay with no property yet** has its place on `Address:`, as the town or area the person named.
  `Property name:` keeps the form's bracket. The full address replaces the town when there is one.
- **A stay counts** when a line of it other than `Booking status:` is answered.
- **A letter, once given, stays with its stay.** A new stay takes Stay A's lines while they are blank, then
  the first lettered block that holds no answer, and otherwise the letter after the highest in the file. No
  stay is re-lettered or moved.
- **Taking stays out.** Stay A's lines go back to the form's brackets, and any new line on it goes; another
  stay's unit goes. An only stay left in Stay B stays there, and is read by its dates.
- **The lodging labels become `block`-scoped,** the new ones included, because each now belongs to a
  repeated unit. No key changes (`ADR-053`). A time or dates answered twice in one stay cannot be
  read; a blank copy of a label counts for nothing.
- **What stands under `### Additional stays` is read or named, unless it is a quote or says nothing.** It holds quoted notes,
  `#### Stay <letter>` headings from B on, and under each its labelled lines, at the left margin. An answer
  may run on to an indented line. Anything else there that says something is *not readable* (Decision 3). So
  is a heading that means this section or a further stay in another shape or place: in `## Accommodation` with
  a line below that says something; elsewhere, or this section's titled as notes, only with one of those lines answered;
  in `## Notes for All Agents` only this section's, beside a further stay. So is a second `## Accommodation`
  section that answers one, and a second, different `Property name:` in a lettered stay or under another
  `###` heading in `## Accommodation`. A blank line, a booking status, a lodging label with no answer, a word such
  as `None` and a heading with nothing under it say nothing.
- **With one stay, `### Stay 1` is like any other heading:** its lines are Stay A's. `### Stay 2` is not,
  even alone: another stay may come first. `### Additional stays` with every answer straight under it
  holds Stay A's.
- **On Stay A, `Stay dates:` and `Who stays here:` count where they stand with its other answers:** above them,
  or below the first with only the form's lines between and no second name or address in that list. Elsewhere
  they may be another place's.
- **A limit:** while Stay A is the only stay, such dates and names, its lines in another shape, and a second
  name under one heading are passed over. Beside a further stay none is readable, nor `### Stay 1`, but Stay A
  in another shape under a `###` heading can go unseen. So can a stay in a quote, in a section such as
  `## Second hotel`, with neither name nor dates, or told in prose. A stay's dates more than 200 days from the
  arrival are not placed, so on a longer trip with several stays right dates can stop both lines.

### 2. Which stay a night belongs to

These rules are the only way a reader picks a stay. None reads booking status, or where a unit stands in
the file.

1. **A group stay** is one that names no one under `Who stays here:`. `Everyone`, `All` or `The whole group`
   names no one. A stay that names people is theirs alone.
2. **A stay covers a night** when its check-in date is on or before that date and its check-out date after
   it. The only group stay covers every night until it is given dates, and so does a trip's one
   stay whose dates, given once, nobody can read.
3. **The base of a night** is the group stay covering it. Where several do, it is the one with the most
   nights, then the earlier check-in date, then the earlier letter, and the reader says that the file does
   not settle it. Where none does, the night has no base.
4. **Where one person sleeps** is the stay covering that night that names them, and otherwise the base. A
   person named at two stays on one night is read at the base, and the reader says the file contradicts
   itself.
5. **The group changes lodging** on the day the base differs from the base of the last night that had one.
   So a short stay for some of the group is not a change, and neither is coming back from it.

**Where every stay on a night names people,** the group shares none. Its lines say so (Decision 3), and a day
plan starts and ends at each person's own stay, by rule 4, naming each. On a trip where no night has a base,
a reader says that changes cannot be counted, and never `0`.

**A set of stays is complete** when every night from the arrival date to the night before the departure
date has a base, or a note under `## Notes for All Agents` says why it has none, such as a night on a train.
Nothing here waits for that: a night with neither is named, and not refused.

"The hotel", in a prompt that plans a day, means that night's base, and in the morning the base of the
night before.

### 3. What the planning days read

This replaces the arrival and departure lines in `ADR-028` § *Decision* 3 and restates the others:

- the arrival line ← the final anchor `### Outbound` leg's `Arrives:`, and `Check-in time:`, `Stay dates:` and `Who stays here:`;
- the departure line ← the first anchor `### Return` leg's `Departs:`, and `Check-out time:`, `Stay dates:` and `Who stays here:`;
- the full-days line ← those two dates;
- the total line ← every input of the arrival, departure and full-days lines;
- the delta line ← the anchor legs' timezone annotations.

**The check-in shown** is that of the base of the night of the arrival date. **The check-out shown** is that
of the base of the night before the departure date. Where the trip has a stay and that night has no base, or
its base's dates begin before the one day or end after the other, the line says `no group check-in recorded
for that day` or `no group check-out recorded for that day`.

**When it is worked out again.** Adding, removing or re-dating a stay, or changing who is there, changes
an input, so the act that records it recomputes those lines (`ADR-028` § *Decision* 7). The order of the
units is no input.

**A day needs only its date.** Nothing has to be picked or booked for a day to stand. Each value a line
reads is in one of three states, and one that is not readable governs its line:

- **Readable:** it is shown.
- **Not known yet:** a leg gives a day and no time, as `Mon, Jun 1`; a check-in or check-out time is
  unanswered; no stay is recorded; or one of several group stays has no dates, and so could be the base of
  any night. The line is worked out from its date and keeps the form's bracket where that time would stand,
  as in `check-in [check-in time]`, never the time of another stay it reads. It still counts as a partial day.
- **Not readable:** any other words, a time or dates answered twice, even the one stay's, or, among several stays, a
  group stay's dates whose weekday or count is wrong. The line is not worked out, and `/trip-record` does what `ADR-028` § *Decision* 7 says. A heading or line
  Decision 1 calls not readable could be any night's stay, so it stops both lines, and is named by its
  heading or its line number. Where they stand with its other lines, the dates of a stay
  that names people stop no line, nor do those of a trip's one stay, given once. Where nobody can read them, those people are read at the base, the one stay
  covers every night, and `/trip-record` names the label.

**A bracket, or `recorded for that day`, sends its reader to the stays and legs themselves,** read by
Decision 2. So a time or a stay typed by hand is used at once, though the line waits for the verb.

**The publish script writes the block only once every time in it is known,** because it writes the block
where the file has none, and never changes one that stands (`ADR-059` § 8). Until then it holds, as it does
today, and names each label it waits for and, among several, its stay: `Stay dates: of Stay B`.

A leg that gives no day is as today: its line is not worked out. **Until a flight is picked,** the days go
where these lines read them, on the last Outbound leg's `Arrives:` and the first Return leg's `Departs:`.

**Each traveller's window** (`ADR-028` § *Decision* 3) gains the same two inputs. It takes the check-in of
the stay where that traveller sleeps on the night of their own arrival, and the check-out of the one where
they slept the night before they leave, by the same rules. Where there is none, the leg alone bounds the
day. A day they state with no time stands, with the bracket for its time, and the `VERIFY` of `ADR-028`
§ *Decision* 2 is still raised.

### 4. What each shape gives

Unless its row says otherwise, no stay here names anyone, and every value is given and can be read.

| The file holds | First day's check-in | Last day's check-out | What is said, and by whom |
|---|---|---|---|
| One stay with no dates | that stay's | that stay's | nothing, or where its nights are fewer than the trip's, `/trip-record` asks about the others |
| Several in a row, in any order in the file, or the same place twice with another between | the first night's | the last night's | nothing |
| A room held from the night before, or kept past the last day | none that day | none that day | nothing |
| A night on a train, or a gap | none, if it is the first night | none, if it is the last | `/trip-record`: "No stay covers the night of Jun 1." It is not a fault |
| Part of the group elsewhere, named, for a night or for the whole trip | the shared stay's | the shared stay's | nothing |
| The same, or an overlap, with no one named | the base's | the base's | `/trip-record`: "Two stays cover the night of Jun 4: Stay A and Stay B. The file does not say who sleeps at which, so the plan puts everyone at Stay A." |
| Every stay that night names people | none | none | `/trip-record`: "Every stay on the night of Jun 1 names who is there, so the group shares none. Leave the names off one to make it the group's." |
| No stay yet, or the stay shown that day does not give the time, as where only a town is known | the bracket | the bracket | `/trip-record`: which time is not known |
| A leg with a day and no time | the stay's | the stay's | the leg's own time shows the bracket; `/trip-record`: which time is not known |
| Several group stays, one with no dates | the bracket | the bracket | `/trip-record` asks once for the dates, then names the stay |
| No reader can read the leg's day or time, or the time of the stay shown that day | not worked out | not worked out | the label, and among several its stay |
| No reader can read a stay's dates, among several stays, or the one stay's dates stand twice | not worked out | not worked out | the label, and among several its stay |
| No reader can read the dates of a trip's one stay, given once, or of a stay that names people | as if that stay gave none | the same | `/trip-record` names the label |
| A further stay no reader can read, as `#### Stay b`, or with its lines indented | not worked out | not worked out | the heading or the line, and where it stands |
| A place weighed against a stay | the stay's | the stay's | `/trip-record`: "Stay A already covers those nights, so I noted this place as one you are weighing." |
| Several stays taken out, one left | that stay's, where its dates allow | the same | `/trip-record` names each it took out |
| Several origins | the anchor's nights | the anchor's nights | each traveller's own window, from their own nights |
| An archived trip | never worked out | never worked out | as today |

### 5. A drive is a journey leg

A journey to or from the destination by road, rail or water is written where a flight is, under
`### Outbound` or `### Return`, on the same line and in the same shape. In place of `Flight:` the line
opens with `Drive:` or `Car:`, `Train:`, `Bus:`, `Coach:`, `Ferry:`, `Boat:` or `Ship:`, with one word before
it at most, as in `Night train:`:

`  - Drive: [own car] | Departs: [Day, Date, Time TZ] | Arrives: [Day, Date, Time TZ]`

- **The dates and times are the leg's own,** planned or booked. Taking an unbooked leg off leaves its day
  where it stands, because the trip's days have no other home.
- **A trip that will fly, with no flight picked,** says `Flight: Not yet booked`. A reader asking how the
  group travels takes no answer from an untouched `Flight: [#]`.
- **A leg may end `| Booking status: Confirmed`,** or `Not yet booked`. It feeds no planning day. A leg that
  does not say may be booked. A journey only being weighed is a note, and no leg.
- **The departure line says that word** in lower case: `10:00 AM drive`, also for `Car:`. One word of plain
  letters may stand before it, and anything after it up to the colon, so `Overnight car ferry:` gives `drive`.
  A leg that opens any other way gives `10:00 AM flight`, as before, and `/trip-record fact` names it where it
  is plainly no flight.
- **A drive with a night on the way** is two legs and a stay. That night is before the arrival date, so it
  sets no first day.
- **A car hired at the destination** is no leg.

### 6. What this supersedes, and what stands

- **`ADR-028` § *Decision* 1,** as far as its row lists the lodging inputs as the check-in and check-out
  times alone. The row gains a closing sentence, verbatim: *"A stay's `Stay dates:` and
  `Who stays here:` are inputs of those lines too."*
- **`ADR-028` § *Decision* 2,** as far as a traveller's stated day with no time gives the whole line its
  bracket. Only the time takes it.
- **`ADR-028` § *Decision* 3,** as far as its arrival and departure lines, and each traveller's window,
  name a check-in and a check-out without saying whose, and its list of what reaches which names no other.
- **`ADR-028` § *Decision* 6,** as far as its list of a window's inputs stops at check-in and check-out.
- **`ADR-022` D2.2,** as far as it reaches the stay on `## Accommodation`'s own lines. An interview writes each
  of its labels as it is answered (D2.1), so a trip with one stay keeps every answer given. A further stay is
  written whole: half of one could mislead a plan.
- **Everything else in `ADR-028` stands:** the owner, the presence file, the repair, the standing rule in
  § *Decision* 7 word for word, § *Decision* 13's placeholder for what is unanswered, and the template as the
  home of the derivation and of the shapes it reads. A change of destination still reaches no planning day of
  itself; taking a stay out does. `ADR-059`'s one-time write stands, by this derivation.

## Consequences

- **A one-stay file is not touched.** It keeps every planning day it has, and its key does not move. When its
  days are next worked out, these can differ: a time nobody gave shows as a gap where the line waited; the leg
  home is called by its way of travelling; dates or names typed with the one stay's lines are read, so a day can
  show no check-in or check-out where they do not start and end with the trip, or name some of the group; and what
  Decision 1 calls not readable, such as a time answered twice or a lone `### Stay 2`, stops the lines it
  feeds and is named. Elsewhere, the plan's overview says `Changes of lodging: 0`, or why they cannot be counted, the
  validator warns where the plan moves the group to another place to sleep, an interview asks once about a further stay, and a flight
  counts as booked once the person says it is.
- **A leg on file no longer shows that something is booked.** A reader goes by its words instead.
- **`Who stays here:` puts names where an erasure only reports today.** The erase table must reach it
  **before any file can hold one**, or an erased name stays in a file the site is built from.
- **What reads the lodging block,** found by searching every tracked file for its name, its labels and its rule.
  - *Its values:* `scripts/publish-trip-site.sh`; `skills/trip-record/SKILL.md` and
    `skills/trip-record/interview-conduct.md`, which also write them; `skills/trip/SKILL.md`, for a replan; and
    every prompt from `agents/00-enrichment.md` to `agents/07-nightlife.md`.
  - *Its shape:* `templates/trip-context.template.md`, `reference/data-model.md`, which also holds the rule on
    which stay a night is spent at, `reference/region-reference.md` and `CLAUDE.md` § *Write ownership*.
  - *Its look on the site:* `reference/site-layout-spec.md`.
  - *Its tests:* `scripts/test-artifact-schema.sh` and `scripts/test-publish-guard.sh`.
- **Couplings.** What holds its shape, the verb and the script move together.
- **What a rule on lodging changes can read.** Rule 5 gives the change and its two stays; `Stay dates:` its
  dates; `Why this stay:`, on the stay moved to, the reason and who chose it. The driving time between two
  stays is worked out from their `Address:` lines.
- **Accepted: where group stays overlap, the base is a guess.** `/trip-record` says so, and one line settles it.
- **Accepted: a line of a person's own in a further stay,** such as a confirmation code, stops the planning
  days until it is moved: a code to `Confirmation code(s):`, anything else to the notes. A misspelt `Who stays
  here:` looks the same, and passing it over would show a wrong time.
- **Accepted: a night when the whole group splits, everyone named, counts as no change of lodging.**
- **Accepted: a trip that declares approvers, and whose file lacks the planning days, still waits for its
  times** before it can be published.

**Not decided here:** when a change of lodging is worth making; where a trip says it means to move, before
any stay is recorded; and how the transport brief serves a group that arrives by car.

**Decided above and not built yet:** no form shows a `Drive:` line, `Flight: Not yet booked` or a leg's
booking status, so a person types them. `/trip-record` can offer to
write a leg home that is no flight as a drive.

## References

- #2786, the card. Related: #2782, #2783, #2787, #2891.
- [ADR-028](ADR-028-derived-planning-day-block-owners.md) §§ *Decision* 1, 2, 3, 6, 7 and 13;
  [ADR-022](ADR-022-interview-session-model.md) § D2.2;
  [ADR-053](ADR-053-a-field-keeps-its-key.md);
  [ADR-059](ADR-059-the-declared-approvers-approve-the-plan-only.md) § 8;
  [ADR-062](ADR-062-where-a-trips-shape-is-chosen.md), which leaves where each stay and journey stands to this
  record.
