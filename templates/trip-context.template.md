---
artifact: trip-context.md
schema-version: 1
trip: <trip-slug>
writer: block-owned
lifecycle: persist-mutable
provenance: human
publish: bound
---

# Trip Context — [DESTINATION] [MONTH] [YEAR]

> Single source of truth for all agents.
> Layer 1 (user-provided) and `[DERIVED]` fields are completed before
> any agent runs. Fields marked [ENRICH] are completed by the enrichment agent.
> Activity lists, food selections, and itinerary content never appear in this file.
> The fence above is this artifact's declaration. Replace `<trip-slug>` with the
> trip's directory name; leave every other field exactly as it stands — they are
> facts about the artifact class, not about this trip. Field shapes and permitted
> values: `reference/data-architecture.md` → "Universal frontmatter".
>
> **The `intake-form` block below is not a field you fill in.** It tells the engine which
> blocks of this file an interviewer may ask about, and in a trip's own file it only notes
> which form the file was copied from. Leave it exactly as it stands.

```intake-form
form: templates/trip-context.template.md
form-version: 2
writer: block-owned
write-ownership: CLAUDE.md § Write ownership — trip-context.md
classification: reference/data-model.md § Field Scope → The classification
output: trip-context.md
```

---

## Mode

**Current mode:** [IDEATION / DISCOVERY / ENRICHMENT / ITERATION / RESEQUENCING]

**Mode notes:**
[Context on why this mode is active and what specifically is in scope.
Example: "Flights and hotel confirmed. Planning activities and food only."
Example: "Day 3 afternoon needs to be replaced. Day 3 anchor meal is locked.
All other days are locked."]

---

## Destination

- **Primary destination:** [City, Country]
- **Secondary destinations:** [Day trips, multi-city legs, or "none"]
- **Neighborhood base:** [If known — e.g., "Ginza/Chuo area, Tokyo"]

---

## Logistics

- **Primary traveler:** [Name, home city/state/country]
  > The traveler whose Outbound and Return legs below describe their journey —
  > the **anchor origin** (`Origin A`). On a single-origin trip that is the whole
  > party. On a multi-origin trip it names only this origin's journey; the others
  > are recorded under `### Additional origins`. This is **not** a seniority or
  > decision-rights label — the planner role is recorded in the `## Group` roster.
  > **Who departs on this origin is not listed here.** It is every `## Group`
  > roster member not named under `### Additional origins` below — that section
  > states the rule, and the anchor deliberately carries no `Departing travelers:`
  > line of its own, so the party has one home rather than two.
- **Confirmation code(s):** [Airline / hotel / rail confirmation codes]

### Outbound
> Write a leg's day as soon as it is known; its time can follow. A journey only being weighed
> is a note, not a leg.

- **Leg 1:** [Origin airport code] -> [Connecting airport code]
  - Flight: [#] | Departs: [Day, Date, Time TZ] | Arrives: [Day, Date, Time TZ]
- **Leg 2:** [Connecting airport code] -> [Destination airport code]
  - Flight: [#] | Departs: [Day, Date, Time TZ] | Arrives: [Day, Date, Time TZ]
- **Notes:** [Layover duration, bags, seat class, anything relevant]

### Return
- **Leg 1:** [Destination airport code] -> [Connecting airport code]
  - Flight: [#] | Departs: [Day, Date, Time TZ] | Arrives: [Day, Date, Time TZ]
- **Leg 2:** [Connecting airport code] -> [Origin airport code]
  - Flight: [#] | Departs: [Day, Date, Time TZ] | Arrives: [Day, Date, Time TZ]
- **Notes:** [Anything relevant]

### Additional origins

> Omit this whole section for a single-origin trip — one origin is the default
> shape, and the Outbound/Return legs above are it.
> One block per **origin**, never one per traveler. Name travelers by their
> `## Group` roster entry — the name only. Their `Leaving from:`, journey comfort
> and passport are asked on the person form and read from that traveler's own
> composed source — the durable record where they have one, their trip profile
> otherwise. Either way they are never copied here.

#### Origin B — [City, Country ([airport code])]
- **Departing travelers:** [Names exactly as they appear in the `## Group` roster]
- **Outbound**
  - **Leg 1:** [Origin airport code] -> [Connecting airport code]
    - Flight: [#] | Departs: [Day, Date, Time TZ] | Arrives: [Day, Date, Time TZ]
  - **Leg 2:** [Connecting airport code] -> [Destination airport code]
    - Flight: [#] | Departs: [Day, Date, Time TZ] | Arrives: [Day, Date, Time TZ]
  - **Notes:** [Layover duration, bags, seat class, anything relevant]
- **Return**
  - **Leg 1:** [Destination airport code] -> [Connecting airport code]
    - Flight: [#] | Departs: [Day, Date, Time TZ] | Arrives: [Day, Date, Time TZ]
  - **Leg 2:** [Connecting airport code] -> [Origin airport code]
    - Flight: [#] | Departs: [Day, Date, Time TZ] | Arrives: [Day, Date, Time TZ]
  - **Notes:** [Anything relevant]
- **Confirmation code(s):** [Only if this origin books separately — otherwise omit]

> Add one `#### Origin <letter>` block per additional origin. The anchor origin is
> the unlabelled Outbound/Return pair above and is always `Origin A`. Every
> traveler not named in a block here resolves to it; `outputs/traveler-presence.md`
> says on what basis.
> Each origin's **arrival** is its last Outbound leg's `Arrives:`; its **departure**
> is its first Return leg's `Departs:`. Leg labels are identical to the anchor's on
> purpose — anything that can read the legs above can read these.

### Effective Planning Days [DERIVED]
> Computed, never authored. Do not manually edit. `/trip-record` reads what follows from
> the engine's own template and never from this copy: it recomputes a line in the act
> that records a change to one of the inputs declared for it here, by the derivation
> stated with them, and leaves every other line as it stands.
> - *Arrival day* ← the last `### Outbound` leg's `Arrives:`, and `Check-in time:`, `Stay dates:`
>   and `Who stays here:`. Its date is that `Arrives:` date, and it shows that leg's arrival time
>   and the check-in time.
> - *Full planning days* ← the `Arrives:` and `Departs:` dates the lines around it take:
>   the days after the one and before the other, and how many there are.
> - *Departure day* ← the first `### Return` leg's `Departs:`, and `Check-out time:`, `Stay dates:`
>   and `Who stays here:`. Its date is that `Departs:` date, and it shows that leg's departure time
>   and the check-out time. The word after the departure time is how the leg's line opens, in lower
>   case: `drive`, also for `Car`, `train`, `bus`, `coach`, `ferry`, `boat` or `ship`, with one word
>   before it at most, as in `Night train`. A line that opens any other way gives `flight`.
>   The hotel-departure time is not an input.
> - *Total* ← `Arrives:`, `Check-in time:`, `Departs:`, `Check-out time:`, `Stay dates:` and
>   `Who stays here:`, every input of the lines above it: the full days, the arrival and departure
>   days as two partial days, and their sum.
> - *Timezone delta* ← the zone annotations of the first `### Outbound` leg's `Departs:`
>   and the last one's `Arrives:`, and nothing else in those values: from the first zone to
>   the second, the hours between them and the direction. It is computed only where both
>   annotations carry an explicit UTC offset; where an annotation it did not change carries
>   none, the line is not recomputable and that annotation is the input named.
>
> **Whose check-in and check-out.** The check-in is that of the base of the night of the `Arrives:`
> date, and the check-out that of the base of the night before the `Departs:` date. Only a group stay
> can be a base: one that names no one under `Who stays here:`, or says `Everyone`, `All` or `The
> whole group` there. A stay covers a night when its check-in date is on or before that date and its
> check-out date after it; the only group stay covers every night until it is given dates, and so
> does a trip's one stay whose dates, given once, nobody can read. Where several cover one night, the
> base is the one with the most nights, then the earlier check-in date, then the earlier letter.
> Where the trip has a stay and that night has no base, or its base's dates begin before the
> `Arrives:` date or end after the `Departs:` date, the line says `no group check-in recorded for
> that day` or `no group check-out recorded for that day`. Booking status chooses nothing.
>
> **What is read as a stay.** The lines under `## Accommodation` are Stay A. A further stay is a
> `#### Stay <letter>` block, from B on, under `### Additional stays`, its lines at the left margin.
> While none holds an answer, Stay A is the only stay: `### Stay 1` is like any other heading, Stay
> A's lines in another shape and a second name below its first under one heading are passed over, and
> `### Additional stays` with every answer straight under it holds Stay A's. Beside a further stay none of
> these can be read. Nor, on any trip, can a heading or line this form lacks that may be another
> stay, such as `### Stay 2` with an answer under it, even alone; any other answer under `### Additional
> stays` or a heading like it; or another name under another `###` heading: no arrival or departure
> line is worked out, and it is named. Over the first hotel, take out the heading alone; else it and
> its place, or reword it in another section; tell `/trip-record fact` of a further stay. Headings
> such as `### Stay 2` in another section, a second `## Accommodation` or `### Additional stay notes`
> count only with a stay's line answered, the first never in the notes. Can go unseen: a stay in
> a block quote, in another section such as `## Second hotel`, with neither name nor dates, told in a
> sentence, or, beside a further stay, Stay A's lines in another shape under a `###` heading.
>
> **Dates and names stand with the stay's other lines.** On Stay A, `Stay dates:` and `Who stays
> here:` count above its other answers, or below the first of them with only lines of this form
> between and no other name or address in that list. Elsewhere, such as under another heading, a line
> in bold or a person's own line, they may be about another place: passed over while Stay A is the
> only stay, else not read, but named. Moved straight under `## Accommodation`, they count.
>
> **What is no answer.** On a stay's lines and under `### Additional stays`: a bracket, an em dash, a quote,
> nothing, `No` alone, and `None` or `N/A`, alone or with a remark after a comma, colon, semicolon,
> dash or round bracket, or a hyphen after a space. `None planned` is an answer. A booking status or
> a blank copy of a line counts for nothing. A time or dates given twice in one stay cannot be read.
>
> **A time not known yet.** A day needs only its date. Where a leg gives a day and no time, or a
> check-in or check-out time is not answered, or no stay is recorded, or one of several group stays has no
> dates, the line is worked out and keeps the bracket below in that time's place. A value nobody can read
> stops its line; dates of a stay that names people, or the only stay's given once, stop none.
>
> A leg's `Departs:` and `Arrives:` are read in the shape its flight line declares,
> `[Day, Date, Time TZ]`, or as its day and date alone; `Check-in time:` and `Check-out time:`
> are read as the clock time their value opens with; `Stay dates:` is read as two dates and
> the count of nights between them, or as a count and `dates not set`; and `Who stays here:`
> is read as roster names. A derived line writes a date as the month's three-letter name,
> the day and the weekday in brackets. A value in none of these shapes is not an input this
> block can read.
>
> **Scope: the anchor origin (`Origin A`).** On a multi-origin trip this is **not**
> a group-wide guarantee — a traveler on another origin may arrive later or leave
> earlier. Anything that needs to know who is present on a given day must read each
> traveler's own derived window in `outputs/traveler-presence.md`,
> not this block.

- **[Date]:** Arrival day — arrives ~[arrival time] local; check-in [check-in time]
- **[Date] – [Date]:** Full planning days ([N] days)
- **[Date]:** Departure day — [departure time] flight; check-out [check-out time]
- **Total:** [N] full days + [N] partial days = [N] effective planning days
- **Timezone delta:** [Origin TZ] to [Destination TZ] = [+/- N hours], [eastbound/westbound]

---

## Accommodation

- **Property name:** [Hotel / aparthotel / rental / hostel]
- **Booking status:** [Confirmed / Under consideration / Not yet booked]
- **Address:** [Full address — or the town or area, until there is a property]
- **Room type:** [Description — sleeps N, bed configuration]
- **Key amenities:** [Kitchenette, laundry, pool — anything that affects planning]
- **Check-in time:** [Time — affects Day 1 window]
- **Check-out time:** [Time — affects final day window]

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

### Transit Access [ENRICH]
- [Station/stop name] — [X] min walk — [Line name(s)] — connects to [key areas]
- [Station/stop name] — [X] min walk — [Line name(s)] — connects to [key areas]

### Walkable Proximity [ENRICH]
- [Landmark / area — X min walk — relevance to this trip]
- [Landmark / area — X min walk — relevance to this trip]

---

## Group

> Roster only. Each traveler's needs and desires live in their own file at
> `trips/<destination>-<year>/travelers/<traveler>.md` (human-authored, one per
> traveler) — not in this table. The enrichment agent reconciles those files
> into `outputs/traveler-model.md`. See `reference/data-model.md` for the model.
>
> **Write no need here, in a cell or in the notes below:** the trip's site is built
> from this file. Where a traveler has not filed a profile yet, tell
> `/trip-record travelers` what they need: the plan reads it from there.

| Person | Role / Relationship | Traveler file |
|--------|---------------------|---------------|
| [Name] | Primary traveler / planner | `travelers/[name].md` |
| [Name] | [Relationship] | `travelers/[name].md` |
| [Name] | [Relationship] | `travelers/[name].md` |
| [Name] | [Relationship] | `travelers/[name].md` |

- **Total travelers:** [N]
- **Travel mode:** [Group moves together / subgroups as noted below]
- **Subgroup notes:** [If any members have independent plans for any portion —
  note which days and which members. Subgroups require parallel itinerary tracks,
  not just "free time."]

---

## Hard Constraints

> Non-negotiable. Every agent treats these as primary design drivers.
> A constraint that is not honored on every applicable day is not being honored.
> The validator audits every day against every constraint.
> This section is the trip-level constraint source of truth: per-traveler needs
> in `travelers/<traveler>.md` *link* here via "Applies to" — they never copy
> the constraint text. One source per fact (see `reference/data-model.md`).

### [Constraint Name]
- **Description:** [What the constraint is]
- **Applies to:** [Which group member(s)]
- **Practical impact:** [What this means for scheduling and activity selection]
- **Time blocks affected:** [All day / morning / midday / evening / specific days]
- **Mitigation approach:** [How to accommodate — be specific about windows and
  required indoor refuge strategy]
- **Bailout requirement:** [Yes / No — if Yes, every outdoor block >3 hrs needs
  a pre-planned indoor escape for this constraint]

### [Constraint Name]
- **Description:**
- **Applies to:**
- **Practical impact:**
- **Time blocks affected:**
- **Mitigation approach:**
- **Bailout requirement:**

> Add or remove blocks as needed.
> If no hard constraints exist, write "None identified" and confirm before proceeding.

---

## Soft Preferences

> Honor where possible. Can be traded off against hard constraints,
> sequencing logic, or group energy without escalation.

- [Preference — description and why it matters]
- [Preference]
- [Preference]

---

## Trip Style

> Shape the tone and selection of the full itinerary. Be specific.
> "Mix of tourist and local" is too vague. "Landmark versions of the classics
> but genuinely local execution on food and neighborhoods" is useful.

- [Style descriptor]
- [Style descriptor]
- [Style descriptor]

---

## Budget Posture

- **Overall tier:** [Budget / Mid-range / Mid-to-upscale / Luxury / Mixed]
- **Meals:** [Comfort range per person; splurge appetite]
- **Experiences:** [Willingness to pay for premium — be specific]
- **Low-stakes acceptable:** [Convenience stores / food courts / market stalls — yes/no/sometimes]
- **Spend priorities:** [What this group wants to spend on vs. where to stay lean]

---

## Dietary & Health

> Trip-level dietary/health constraint source of truth. Per-traveler dietary and
> health *needs* in `travelers/<traveler>.md` link here via "Applies to" rather
> than duplicating these entries. One source per fact (see `reference/data-model.md`).

- **Allergies:** [All known — or "none known; confirm before finalizing food list"]
- **Dietary restrictions:** [Religious, ethical, medical — or "none"]
- **Dietary preferences:** [Adventurous / conservative / specific aversions /
  strong preferences]
- **Mobility notes:** [Any limitation affecting walking distance, stairs, terrain, standing time]
- **Other health notes:** [Anything affecting pacing, environment, or activity type]

---

## Weather Context [ENRICH]

- **Season at destination during travel dates:**
- **Average high / low:** [F and C]
- **Humidity:** [%]
- **Precipitation pattern:** [Frequency, type, typical timing in day]
- **Heat index / feels-like range:** [If relevant]
- **Best outdoor activity windows:** [Specific time ranges]
- **Avoid outdoors:** [Time ranges and reason]
- **Seasonal hazards:** [Typhoon season, monsoon, extreme cold, wildfire smoke, etc.]
- **Specific implication for this group:** [Given hard constraints and composition]

---

## Destination Baseline [ENRICH]

- **Language:** [English prevalence by context: transit / restaurants / markets / taxis / hotels]
- **Currency:** [Name, code — then one dated rate per home currency, e.g. 1 EUR = 1.1172 USD (European Central Bank, 2026-11-30), or "no dated rate for USD"]
- **Payment norms:** [Cash vs. card by context — restaurants / markets / transit / taxis]
- **Tipping culture:** [By context — restaurants / taxis / hotels / guides]
- **Key etiquette:** [3-5 specific, actionable notes relevant to this group's activity profile]
- **Visa / entry:** [Entry rules for visitors to the destination; any current restrictions — a traveller's own documents are in outputs/traveler-documents.md]
- **Pre-arrival apps:** [5 max — each with one-line rationale specific to this destination]
- **Connectivity:** [SIM / eSIM recommendation; local wifi norms]

---

## Events & Calendar [ENRICH]

- **Public holidays during travel dates:**
  - [Holiday name — date — practical effect: what's closed / crowded / shifted]
  - [Holiday name — date — practical effect]
- **Closure cascade rules:** [Any holidays that shift regular closure days at specific
  venue types — e.g., "If Monday is a holiday, some museums close Tuesday instead"]
- **Festivals or major events:** [Name — dates — opportunity or obstacle or both]
- **Tourism season context:** [Peak / shoulder / off-season — crowd and pricing implications]
- **Known weekly closure patterns:** [By venue category — e.g., "many museums closed Monday"]
- **Seasonal availability:** [What is open, closed, or at peak quality in this month]

---

## Possible Day Trips

| Destination | Approx. transit time | Appeal | Status |
|-------------|---------------------|--------|--------|
| [Name] | [Time one way] | [One line] | [TBD / Interested / Confirmed / Ruled out] |

---

## Locked Elements

> Treat as fixed. Agents do not re-litigate these.
> Applies in ENRICHMENT, ITERATION, and RESEQUENCING modes.

- [e.g., "Hotel confirmed — no alternative suggestions needed"]
- [e.g., "Day 4 dinner: [Restaurant name], 7 PM confirmed reservation"]
- [e.g., "Day 2: [Day trip] — tickets purchased"]
- [None — all elements open]

---

## Current Itinerary Status

> Used in ITERATION and RESEQUENCING modes.
> Leave blank in IDEATION or DISCOVERY.

- **Itinerary file:** [outputs/final-itinerary.md / Not yet generated]
- **Current version:** [v1 / v2 / etc.]
- **Locked elements in current plan:** [What cannot be changed]
- **Open for change:** [What can be modified]
- **Specific change requested:** [Precise description — which day, which block,
  what to replace/add/remove, and any constraint that triggered the change]

---

## Validation Requirements

> Specific items the validator must check for this trip.
> Populated after the hub produces the first itinerary draft.
> May also contain known concerns from research phase.

### Known Closure Risks
- [Any venue or venue category known to have irregular hours or closure patterns]
- [Any venue where recent reports suggest hours may have changed]

### Reservation Status to Confirm
- [Any venue marked "reservation required" where availability needs verification]
- [Any venue where the booking window may already be partially or fully closed]

### Price Staleness Flags
- [Any price reference sourced from a guide or source older than 12 months]
- [Any venue category known for frequent price changes at this destination]

### Travel Restriction Checks
- [Any entry requirement that may have changed recently]
- [Any health advisory or safety notice to verify as of travel date]

### Venue Deduplication Watch
- [Any venue appearing in multiple days of the initial draft — flag for review]
- [Any hotel-adjacent venue that may be over-represented as a fallback]

---

## Notes for All Agents

> Behavioral guidance applying to every agent on this trip.
> Read this section last — it is the override and emphasis layer.

- [Any universal instruction]
- [Any assumption requiring validation before proceeding]
- [Any prior research or decisions already established]
- [Common failure mode for this destination or group type to proactively avoid]
- [Agent-specific notes: e.g., "food agent: confirm dietary restrictions before
  generating full list"]
- [Deduplication note: e.g., "Tsukiji and Ginza are hotel-proximity venues —
  cap at 2 appearances each across the full itinerary"]
