# Artifact schema — C9 `outputs/transport-brief.md`

The transport brief. `researched`, on the same reading as C8.

The fenced block below is the machine-readable half; `scripts/validate-artifacts.sh` reads it and holds no copy of it. Everything outside the fence is rationale.

```artifact-schema
class-id: C9
artifact: outputs/transport-brief.md
schema-version: 1
path-pattern: trips/*/outputs/transport-brief.md
path-pattern: examples/*/outputs/transport-brief.md
witness: examples/data-architecture-demo/outputs/transport-brief.md

# The universal block — reference/data-architecture.md § 4.4. No class removes a
# universal field; a class may only narrow one, and each narrowing is stated below.
field artifact: required string
field schema-version: required integer
field trip: required slug
field writer: required slug
field lifecycle: required enum [accumulate-append|rebuilt-each-synthesis|versioned|persist-mutable|output]
field provenance: required enum [human|researched|derived|recorded]
field publish: required enum [bound|internal|internal-hard|output]
field generated: required date
```

- **`generated` is `required` here.** § 4.4 omits it only on human-authored classes, and this class is `provenance: researched`.
- **`writer` is typed, not enumerated.** The writer assignment lives in `reference/data-architecture.md` § 1.1 and this schema does not restate it — a second copy of that assignment would be a second home for it.
- **The two `path-pattern:` lines are the two trip roots**, not a widened glob. § 1.1 states this class's path trip-relative, and a trip root is either `trips/<slug>/` (the git-ignored working directory) or `examples/<demo>/` (the worked-example stand-in). Anchoring there rather than writing `**/` is what keeps the selector off a file that merely shares a basename with the class — this schema file itself, for one.
- **Coverage.** This class declares `witness:`. The witness is the migrated fixture instance, **not** the `examples/tokyo-2026/` one — that tree is preserved unedited as this release's regression witness. From this commit a stripped or unversioned witness is finding `S6`, a fail-closed coverage regression.

## The entry marker

`../data-architecture.md` § 4.5 rule 2 names this class entry-bearing and fixes the marker's form: **a fenced `artifact-entry` block carrying the entity key and, since § 4.5.1 amended that rule, one optional `cost:` line — and nothing else**, with the entry's prose untouched. One block per entry, directly under that entry's own `**Stream — …**` line:

```artifact-entry
leg: leg-<token>
cost: <amount> <currency> <basis>
```

- **The key is the Leg, because it is the only key this class's entity set has.** § 1.1 lists this class's primary entities as *Leg, Signal*. **Leg** is assigned a surrogate key by § 3.4. **Signal is named in that row and nowhere else in the document** — it holds no row in § 2's table and no place in § 3.4's assignment, which closes — so it has no key to carry. The marker takes the one key that exists. Reported rather than closed here: minting an identity for an entity the model does not carry would be deciding identity case-by-case per artifact, which § 3 forbids in terms.
- **The mint point is the writing agent, and this is the one class where that follows from the rule rather than from a stated precedent.** § 3.3 names the hub as Venue's mint point and § 3.1 the hub as Event's; **§ 3.4 declares Leg surrogate and names no mint point for it anywhere in the document.** Under one-writer-per-file the transport agent is the only writer of this artifact, and the Leg record exists nowhere else in the engine, so there is no upstream writer that could mint one first. The agent therefore mints `leg-<token>` on first write of the stream, opaque and day-independent — the same opacity guarantee `evt-<token>` and `ven-<token>` carry. **The corpus statement of that mint point belongs in `../data-architecture.md` § 3, not here**, and is routed rather than authored.
- **The degenerate case is a stream with no source, not a stream with no key** — § 4.5 rule 3. `agents/04-transport.md` § *Arrival Transport* already writes a stream for a traveler whose own window states an arrival no booked leg records, flagged `VERIFY`. That record exists, so it is minted and marked like any other; what is declared absent is the booking, in the prose the `VERIFY` flag governs. There is no `unminted` value for this class — unlike `ven-<token>`, nothing downstream mints this key later.
- **The point-to-point transit matrix carries no marker, and the silence is explicit.** Its rows are measured times and not legs (`ADR-070` Decision 4), it is table-shaped, and § 4.5's marker-form table assigns **this class** the fenced form on the ground that its entries are prose-shaped — recording in the same table that a fenced block per row *"would restructure a table for no gain"*. The declared-key-column form is assigned to C10, C11 and C13, not to C9. Adopting it here would give one class two marker forms, which § 4.5 does not authorize; adding a fence per row is what its own rationale rules out. **So the matrix carries no id, and `ADR-070` Decision 4 gives a row its key**: its two ends and mode, with its date and people where given. `agents/03-scheduling.md` § *Transit Cost & Routing Signal* consumes those durations numerically. It matches the ends as written, so a reworded end still misses. **Its optional last column, `Fare`, is what one journey costs**, in the grammar `agents/04-transport.md` § *Point-to-Point Transit Matrix* states; a table written before that column leaves its journeys unpriced in the estimate, and nothing grades a cell of it in a trip.
- **Nothing else enters the marker but the declared cost field.** Origin letter, airport codes, mode, duration, passenger list and every flag stay in the entry's labelled prose, where they already are. § 4.2's frontmatter/body test decides *frontmatter* versus *body*, and this class's frontmatter is file-scoped — one block, the first bytes of the file — so an entry-level value has no field to become. The key does, and so — since `../data-architecture.md` § 4.5.1 amended rule 2 — does one optional `cost:` line. **`cost` used to be named in this sentence** as a value barred from the marker, and its removal is the amendment landing rather than an omission. **The `**Cost:**` prose line is unchanged and stays the master**: it carries both bases — per person and group total — with any caveat the writer attached, while the marker carries one normalized scalar and its declared `basis`, so a stream priced both ways states the basis its marker means. **`agents/04-transport.md` emits the line from this release**, and because this is the one class whose master states both bases it is the one that needed a selection rule. `reference/adr/ADR-018-cost-estimation-method.md` § *Decision 4* fixes it: **`per-person` where the line states a per-person figure, `group-total` only where it does not.** The preference is not stylistic — a `group-total` has to be divided across that stream's own participant set downstream, and a stream whose set cannot be resolved is **not** divided by the roster but lands on a named `unallocated` line instead. **§ *Point-to-Point Transit Matrix* is untouched by any of this**: § 4.5 rules that a secondary table inside a fence-form class carries no marker, so it has nowhere to put a `cost:` line and gains none.
- **The entry's field-label surface is the prompt's**, per § 4.5 rule 3: `agents/04-transport.md` § *Output Format* enumerates the labels every stream carries, and this schema does not restate them — a second copy of that list is a second home for it.

**Declared here; the cost line's grammar is graded and the rest of this section is not.** The fence grammar in [`README.md`](README.md) admits no entry construct and the validator **still** emits no entry-marker finding code, so the schema gate reads none of this — which is precisely why `scripts/test-artifact-schema.sh` group `CE` grades the `cost:` line against the tracked tree instead, adding no finding code to the validator. What stays ungraded is everything else here: that a stream carries a marker at all, that its key resolves, and that its scalar agrees with the prose line it was projected from. Said plainly, so a green check is not mistaken for marker conformance.

**Info-string ownership.** § 4.5 records that the `artifact-entry` info string is shared with the venue-identity migration, **which owns it**; where the two disagree on the exact info string, the venue-identity definition wins. The spelling used here is the one `reference/schemas/activities-list.md`, `food-list.md` and `nightlife-list.md` already ship — one info string, one `<entity>: <key>` line, no second grammar.
