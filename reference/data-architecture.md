# Data Architecture — Engine-Wide

The canonical data-architecture document for the **whole engine**. It defines the closed set of
artifact classes — per-trip and cross-trip alike — the entities behind them, how identity is
assigned, what is serialized as structure versus what stays as prose, which values may reach a
published page, how each artifact behaves across re-runs, and how a schema change is versioned and
read tolerantly.

`reference/data-model.md` remains the **satisfaction-layer specialization** of this document — the
deep model for the four satisfaction artifacts and the reconciliation rules around them. Where the
two overlap, **this document is authoritative for the shape and that one is authoritative for the
satisfaction layer's own content.**

This document governs the data **contract** only. It defines no metric formula, no scoring, no
optimization, and no control flow — see *What This Document Does Not Define*.

---

## What This Document Governs

| Dimension | Where it is fixed here |
|---|---|
| Which artifacts exist, and which are deliberately outside the model | § 1 The Artifact Classes |
| The entities the engine manipulates, and their relationships | § 2 The Entity Model |
| Which entities take surrogate keys and which take natural keys | § 3 Identity Conventions |
| What goes in frontmatter, what stays in the body | § 4 Serialization |
| What may reach a published page | § 5 Publishability |
| How each artifact behaves across re-runs — **the single home for the class tokens and their definitions**, with `CLAUDE.md` § *Output Versioning* retained as a live input (§ 6) | § 6 Lifecycle Classes |
| How a schema change is versioned and read tolerantly | § 7 Schema Versioning |
| Which model element prevents which class of contract defect | § 8 Contracts, Granularity, Enforcement |
| Current state against target state, per class | § 9 Per-Artifact Gap Analysis |
| The order in which migration lands | § 10 Migration Sequence |

---

## 1. The Artifact Classes

The enumeration is **closed at 33**: 27 in-model artifact classes, and 6 classes explicitly
declared out of the model. Every class has a target state **or** a stated out-of-model disposition.
Declaring a class out is a valid outcome; leaving one unmentioned is not.

**Every in-model class but three is per-trip**, and the exceptions are stated here rather than carried
in a column: C22 `people/<person>.md` is **cross-trip** — one record per person, held outside any trip
and referenced from many — C23 `groups/<group>.md` is cross-trip for the same reason, one record
per named set of people, and C26 `people/.<person>.interviews` is cross-trip because it sits beside
C22 in the people store. That is why § 1.1's heading no longer says *per-trip*. A `Scope` column was
the alternative and it is refused: `va_class_rows` splits a row on `|` and reads the assignment cells
only when the split yields exactly nine fields, so an eighth column empties `W`, `L`, `Prov` and `P`
for **every** row while the extraction still succeeds — a silent widening of the wrong kind.

**Class identifiers are written `C1` … `C33`** and are used throughout this document to refer to a
row of the enumeration below. `W` = the single writer · `L` = lifecycle class (§ 6) ·
`Prov` = provenance (§ 4.4) · `P` = publishability class (§ 5.1).

### 1.1 In-model — artifact classes (27)

| C | Class | W (exactly one) | L | Prov | P | Primary entities |
|---|---|---|---|---|---|---|
| 1 | `trip-context.md` | **block-owned** (`CLAUDE.md` § *Write ownership*) | `persist-mutable` | `human` | `bound` | Trip, Constraint, Logistics, Origin |
| 2 | `trip-log.md` | operator, via `/trip-record log` | `accumulate-append` | `human` | `internal` | — (narrative register, § 1.4) |
| 3 | `travelers/<traveler>.md` | human (the traveler); `/trip-new` once, with what the person typing agreed to save | `persist-mutable` | `human` | `internal` | Traveler, Need, Desire |
| 4 | `outputs/destination-shortlist.md` | destination-ideation | `rebuilt-each-synthesis` | `derived` | `bound` | Destination candidate |
| 5 | `outputs/activities-list.md` | activities | `accumulate-append` | `researched` | `internal` | Venue, Candidate |
| 6 | `outputs/food-list.md` | food | `accumulate-append` | `researched` | `internal` | Venue, Candidate |
| 7 | `outputs/nightlife-list.md` | nightlife | `accumulate-append` | `researched` | `internal` | Venue, Candidate |
| 8 | `outputs/scheduling-framework.md` | scheduling | `accumulate-append` | `researched` | `internal` | Day, Block, Signal |
| 9 | `outputs/transport-brief.md` | transport | `accumulate-append` | `researched` | `internal` | Leg, Signal |
| 10 | `outputs/links-reference.md` | hub | `rebuilt-each-synthesis` | `derived` | **`bound`** | Venue |
| 11 | `outputs/venue-matrix.md` | hub | `rebuilt-each-synthesis` | `derived` | **`bound`** | Venue, Day, Placement |
| 12 | `outputs/traveler-model.md` | enrichment | `rebuilt-each-synthesis` | `derived` | **`internal-hard`** | Traveler, Need, Desire |
| 13 | `outputs/event-status.md` | hub (primary); enrichment seeds; `/trip-record event` | `persist-mutable` | `recorded` | **`bound`** | Event |
| 14 | `outputs/satisfaction-metrics.md` | hub + validator (**section-owned**) | `rebuilt-each-synthesis` | `derived` | **`internal-hard`** | Metric |
| 15 | `outputs/final-itinerary.md` | hub | `versioned` | `derived` | **`bound`** | Day, Event, Venue |
| 16 | `outputs/final-itinerary-v<N>.md` | hub | `versioned` (frozen sibling) | `derived` | `internal` | as C15 |
| 17 | `outputs/validation-report.md` | validator | `rebuilt-each-synthesis` | `derived` | `internal` | Finding |
| 18 | `outputs/<slug>.md` — targeted-research output | the spoke that re-ran | `accumulate-append` | `researched` | `internal` | Venue, Candidate |
| 19 | `outputs/<destination>-travel-site.html` | `site-build` | `output` | `derived` | **`output`** | (render of C1, C4, C10, C11, C13, C15) |
| 20 | `outputs/change-summary.md` | hub | `accumulate-append` | `derived` | `internal` | Venue, Event, Day |
| 21 | `outputs/cost-estimate.md` | hub | `rebuilt-each-synthesis` | `derived` | `internal` | Traveler, Venue, Leg |
| 22 | `people/<person>.md` | human (the person) | `persist-mutable` | `human` | **`internal-hard`** | Person, Need |
| 23 | `groups/<group>.md` | operator, via `/trip-record group-*` | `persist-mutable` | `human` | **`internal-hard`** | Group, Person |
| 24 | `outputs/traveler-presence.md` | enrichment | `rebuilt-each-synthesis` | `derived` | `internal` | Traveler, Day |
| 25 | `travelers/.<traveler>.interviews` | `/trip-record`, via `interview` and `profile` | `persist-mutable` | `recorded` | `internal` | Traveler |
| 26 | `people/.<person>.interviews` | `/trip-record`, via `interview` and `profile` | `persist-mutable` | `recorded` | **`internal-hard`** | Person |
| 27 | `outputs/traveler-documents.md` | documents | `rebuilt-each-synthesis` | `derived` | **`internal-hard`** | Traveler |

**C22 is the first class in the enumeration that is not per-trip, and that is the whole of what is
new about it.** `people/<person>.md` is the durable person record —
`reference/adr/ADR-012-people-library.md` is authoritative for the decision and this row is its shape.
Its `trip:` field carries the reserved sentinel `cross-trip`, declared at § 4.4 beside C1's and C14's
narrowings: it type-checks as the required `slug` and no tool resolves it to a trip directory, exactly
as `block-owned` type-checks as a writer id that no tool resolves to a writer. **No universal field is
removed**, which is what keeps the class inside the model rather than beside it.

**Its primary entities are Person and Need — not Desire.** Every one of the five `## Desires` fields
classifies `TRIP` under `reference/data-model.md` § *Field Scope*, so a record carries no Desire
instance at all. C3's row reads *Traveler, Need, Desire* because a traveller file is per-trip and a
desire is anchored to one trip's destination and occasion; the durable record is where that difference
becomes visible.

**`internal-hard` rather than `internal`, and the class is the third member.** A record concentrates
the durable subset of the most sensitive values in the repository — a passport's issuing country and
validity, standing health-adjacent needs — held across trips rather than for the length of one. C3 is
`internal` because a trip's own guard walk reaches it; nothing renders a person record, and § 5.1 is
where that is declared, together with its private-site reading: a value from the record that the
private site admits reaches that site only through a `bound` carrier.

**C23 is the second class that is not per-trip, and it reuses C22's whole arrangement rather than
inventing beside it.** `groups/<group>.md` is the reusable-group record — a named set of person
references and nothing else. `reference/adr/ADR-016-reusable-groups.md` is authoritative for the
decision and this row is its shape. **Its `trip:` field carries the same reserved sentinel
`cross-trip` C22 already declares at § 4.4, reused rather than extended**, so the narrowing there
gains a second member and `/trip-new`'s refusal covers this class with no edit.

**Its `W` cell is prose rather than a writer id, and it reads the way C2's does.** The record is
written by the operator through named verbs of `/trip-record`, so the cell names the verb family the
way C2's names `/trip-record log`. **`writer: operator`, not `human`** — `human` is C3's and C22's
slug, reserved for a class whose *subject* authors it; an operator selecting references through a
command is `operator`. `generated:` is omitted, as C2 omits it.

**`internal-hard` rather than `internal`, and the class is the fourth member.** A group record holds
person ids, which are the cross-trip join key, and § 5.1's own reason applies unchanged: rendering a
group in any form publishes that these people travel together, and stripping the names does not strip
the identification. **Its primary entities are Group and Person** — the record names members and
holds nothing about them, so it carries no Need instance and no Desire instance at all.

**C21 is added here, and two nearer homes were rejected rather than not considered.**
`outputs/cost-estimate.md` is the per-traveler cost projection; `reference/adr/ADR-011-per-traveler-cost-estimation.md`
is authoritative for the decision and this row is its shape. **C14 `outputs/satisfaction-metrics.md`
was rejected** because its `publish:` class is `internal-hard` — never rendered *in any form,
including anonymized* (§ 5.1) — and a cost figure a traveller may be shown cannot live inside a
class whose whole declaration is that its values may not be shown. Folding cost into C14 would have
forced either a widening of `internal-hard` or a per-field exception inside it, and § 5.1 admits
neither. **C15 `outputs/final-itinerary.md` was rejected** because it is `publish: bound` and
`versioned`: a cost estimate placed there would reach a rendered page by its host's class, and it
would freeze into every `final-itinerary-v<N>.md` sibling — pinning a derived projection that holds
no independent state into an artifact whose lifecycle exists to preserve state. A separate
`rebuilt-each-synthesis` class is what keeps the projection regenerable and off the page.

**C17 gains its first declared lifecycle here.** `outputs/validation-report.md` had no lifecycle anywhere in
the corpus. It is `rebuilt-each-synthesis` because a finding against a superseded itinerary is noise,
which is the same reason C14 is rebuilt. This table is that declaration; the default-and-exception
reading in `CLAUDE.md` § *Output Versioning* governs an artifact that is **undeclared**, and after
this document no in-model class is.

**C25 and C26 are one record kept in two roots, and each root has its own row because the publish
class belongs to the root.** Each is a subject's file of interview entries: one entry a session, naming the
form run, the tier, the interview styles in force and, for each field put, the further turns taken on
it by kind, with the session's rating — and holding none of the person's words.
`reference/adr/ADR-046-interview-rating-and-engagement-record.md` D4 is authoritative for the decision
and these rows are its shape. **An entry takes the publish class of the profile it sits beside** (D4
item 7), so C25 is `internal` as C3 is and C26 is `internal-hard` as C22 is; C26's `trip:` carries
C22's `cross-trip` sentinel, so § 4.4's narrowing gains a third member and `/trip-new`'s refusal
covers it with no edit. **The `W` cell names one write reached through two verbs** — `interview`
where the session can write, and `profile`'s save of a returned block where it cannot — stated once
in `skills/trip-record/SKILL.md` and cited by both, which is why it is prose; `writer:` is
`trip-record`. **`persist-mutable` and `recorded`** (D4 item 6): a file updated in place whose rows
are acts — turns counted, a number given — that nothing upstream reconstructs, and `erase` removes it
whole and leaves no tombstone (D4 item 9). **The key is borne in the filename and nowhere else**, by
§ 4.3, and the leading dot keeps the file out of every listing that reads its directory as traveller
files or person records (D4 item 3). **C25 sits outside the publish guard's walk, and C3's ground for
`internal` is not weakened by it:** the guard reads `travelers/*.md`, C25 holds no field value (D2
item 6), and no build input set reaches `travelers/`. Their primary entities are Traveler and Person
alone: an entry names its subject by key and counts turns, so it carries no Need and no Desire.

**C27 is the one home of the composed `Passport` answer and of the `Documents` line**
(`reference/adr/ADR-061-what-a-page-writer-can-come-to-hold.md` Decision 2). Its one writer is the
documents step; `/trip-record erase` blanks an erased traveller's entry. Its shape is
`reference/schemas/traveler-documents.md`: one `## ` heading for each first-party roster row and nothing
else at that level, then `Passport` and `Documents`, each value whole on its own line, then the findings
on the field, which carry no value. An archived trip gains none. A model from before that decision may
hold both labels, so § 5.6 keeps their rows on C12.

### 1.2 Out of model — explicit dispositions (6)

| C | Class | Disposition |
|---|---|---|
| 28 | `engine-learnings.md` (trip root) | **OUT — ungoverned, and that is the finding.** A real per-trip file with no writer, no lifecycle and no schema, and no reference in any tracked file but this row. Declared out of the artifact model; it warrants its own intake — either governed or deliberately declared engine-external. |
| 29 | `outputs/<destination>-<topic>.html` — secondary generated render | **OUT — a second generated render**, with no corpus reference but this row. It obeys the same rule as C19 (a render is a sink, never a source) but it is not the publish target. |
| 30 | `.passphrase` | **OUT — secret material.** Never schema-bearing, never published, never read by an agent. |
| 31 | `.publish-slug` | **OUT — publish control file.** Governed by the publish surface, not by the artifact model. |
| 32 | `outputs/.staticrypt.json` | **OUT — third-party tool state**, created by the encryption step; the engine neither writes nor reads it. **The schema selector must exclude it** — it is the one non-`.md` file that lands inside `outputs/`. |
| 33 | `.publish/` | **OUT — publish staging clone** (it contains its own `.git`). Never traversed by any selector. |

### 1.3 In-repo files carrying no per-trip class

These are worked-example fixtures and emitters, not classes. They are disposed of here so the
enumeration stays closed.

| File | Disposition |
|---|---|
| `examples/tokyo-2026/outputs/casual-dining-family.md` | **IN — an instance of class C18.** `examples/tokyo-2026/README.md` already names its writer as the food agent on a targeted re-run. It is a variant of the research-list class, never an 18th class. |
| `examples/*/README.md` | **OUT — fixture documentation.** Not per-trip artifacts; excluded from the gate selector. |
| `examples/ideation-demo/traveler-leanings.md` | **OUT as a class; IN as a partial fixture instance of C12.** Its own text calls it a minimal stand-in showing the three leaning fields the agent uses — a projection of `outputs/traveler-model.md`. |
| `templates/*.template.md` | **OUT as per-trip artifacts; IN as emitters.** A template is not an instance, but it **must emit a conforming one**: a template's rendered output validates against the schema of the class it seeds — `templates/traveler-intake.template.md` → C3, `templates/trip-context.template.md` → C1. |

### 1.4 `trip-log.md` — in the artifact model, out of the entity model

`trip-log.md` is a class (it takes frontmatter, so tooling can find and version it) whose **body is
never schema-constrained.** It is the narrative register: reasoning, options rejected, and the
conversational context that informs later decisions. Constraining its prose would be exactly the
structure-over-judgment failure this architecture exists to prevent.

---

## 2. The Entity Model

Twelve entities; `ADR-070` Decision 1 adds five, each with its key: Stay, Journey time, Candidate,
Destination and Outcome. The attributes listed are the identity-bearing and relationship-bearing ones;
the full field set per class lives in that class's own schema.

| Entity | Identity | Key attributes | Relationships (with cardinality) |
|---|---|---|---|
| **Trip** | natural — the directory slug | `slug`, `destination`, `mode`, `lifecycle`, window | Trip 1—N Traveler · 1—N Day · 1—N Constraint · 1—N Origin |
| **Traveler** | **natural — normalized name** (§ 3.2) | `name`, `window-basis`, presence facets | Traveler 1—N Need · 1—N Desire · N—1 Origin · N—M Day (presence) |
| **Person** | **surrogate — `psn-<token>`, opaque, borne in the filename** (§ 3.2 note) | `display-name` (the H1), the durable `PERSON` and `DEFAULT` facets, `merged-into` | Person N—M Trip (through Traveler) · 1—N Need · **N—0..1 Person** (`merged-into`, a merge stub; depth pinned at 1) |
| **Group** | **surrogate — `grp-<token>`, opaque, borne in the filename** (§ 3.4) | `display-name` (the H1) | **Group N—M Person** (membership, one-directional — no back-reference on Person) |
| **Need** | natural — traveler or person, category and words | `category` (closed enum), `specific`, `applies-to` | Need N—1 (Traveler \| Person) · **N—1 Constraint** (the `Applies to` link) |
| **Desire** | surrogate, traveler-scoped | `priority-tier`, `recurrence`, `theme-tags` | Desire N—1 Traveler · N—M Desire (overlap signal) |
| **Constraint** | **natural — the constraint name** | `name`, `description`, `applies-to[]`, `time-blocks` | Constraint 1—N Need · N—M Traveler |
| **Event** | **surrogate — `evt-<token>`, opaque, day-independent** | `status` (4-enum), `requires-booking` | Event N—1 Day · N—1 Venue · N—0..1 Event (`option` → primary) |
| **Venue** | **surrogate — `ven-<token>`** (§ 3.3) | `display-name`, `canonical-url`, `neighborhood` | Venue 1—N Event · N—M Day (at most 2 appearances) |
| **Day** | natural — ISO date | `date`, `day-index`, `energy` | Day N—1 Trip · 1—N Event · N—M Traveler (presence) |
| **Leg** | surrogate | `mode`, `from`, `to`, `duration` | Leg N—1 Origin · N—1 Day |
| **Origin** | natural — the origin letter (`Origin A` …) | `letter`, `departure-point` | **Origin 1—N Traveler — cardinality is O(origins), not O(travelers)** |

**Person and Traveler are two entities, not one renamed.** A Traveler is a person **on a trip** — its
key is the normalized name, § 3.2 is unchanged, and its file stays trip-local. A Person is the durable
half: the facts that do not change when the trip does, keyed by a minted surrogate because the engine
creates the record and every natural candidate is a mutable display string (§ 3). A Traveler *may*
reference a Person and is complete without one, which is why the Trip edge above runs **through**
Traveler rather than beside it — nothing links a Person to a Trip directly.

**Need is the one entity whose scope widens**, and it widens rather than moves: a durable need is
person-scoped, a trip-only need stays traveler-scoped, and the `Applies to` link half is recomputed
per trip in either case. `reference/adr/ADR-012-people-library.md` is authoritative for both rows.

The Origin row is stated because `reference/data-model.md` already fixes that cardinality: `## Logistics`
carries one origin block per **additional** departure origin, never one per traveler. A schema that
modelled one origin per traveler would silently contradict it.

---

## 3. Identity Conventions — the stated rule

Identity is decided **by a rule applied once per entity**, never case-by-case per artifact.

> An entity takes a **surrogate key** when the **engine creates the entity record** and every natural
> candidate is a **mutable display string**. It takes a **natural key** when the entity's identity
> **originates outside the engine** and the natural candidate is **already the token the operator
> types** — the directory name, the file name, the heading, or the link target.

Two limbs; **both** must hold for the natural branch.

### 3.1 Why the Event precedent is correct — preserved, not re-decided

The hub *creates* the event record on first placement, so limb 1 holds for the engine-created branch.
Every natural candidate — the venue name plus the day, the display title — is mutable, and
resequencing routinely changes the day, so limb 2 fails. The rule therefore yields
**`evt-<token>`, opaque and day-independent** — exactly what the engine already mints. This is the
rule's validation case: it was derived to explain the existing decision, not to override it.

### 3.2 Traveler — natural key

A person's identity originates outside the engine (limb 1), and the name is *already* the filename
`travelers/<name>.md`, *already* the `## <Name>` heading in `outputs/traveler-model.md`, and
*already* the roster entry in `trip-context.md` § *Group* (limb 2).

**The normalization is not invented here — it is the rule the publish guard already executes**
(`scripts/publish-trip-site.sh`, the derived-model entry parser):

> **Canonical traveler key** = the `## <Name>` heading text, lowercased, with every non-`[a-z0-9]`
> character removed. **Uniqueness is asserted over this key**, never over the display name.
>
> **Filename correspondence.** The stem of `travelers/<file>.md`, put through the same
> normalization, MUST equal the entry's traveler key. `skills/trip-new/SKILL.md`
> § *Travelers — count and names* already derives the filename from the display name; this rule
> **cites and closes that derivation in the reverse direction** rather than authoring a second one.
>
> **The same-name case is a hard stop at intake, and the intake half now ships.** The rule is that
> the operator disambiguates the display name, which changes the key, and the engine never mints a
> suffix: a minted suffix is a surrogate key wearing a natural key's clothes, and it would break the
> correspondence above. While a trip is being made, setup settles it before its
> first write (`skills/trip-new/questions.md`). On a trip that exists,
> **`skills/trip-record/SKILL.md` § *profile* is the surface that enforces it**: its collision
> check computes this key over the stems of `trips/<slug>/travelers/*.md` and
> runs **before** the file-existence probe that used to decide alone, halting on a key already held
> by a different person rather than writing a second file under it. That check reads this rule live
> and holds no copy of it, so the trip side and the store side normalize identically by construction
> rather than by agreement.
>
> **The predicate could not have been the filename, and the gap is what the silent overwrite lived
> in.** The filename derivation replaces a run of out-of-charset characters with a single `-` while
> this key **removes** every non-`[a-z0-9]` character, so two display names can normalize to one key
> while producing two distinct filenames. A file-existence probe is structurally blind to that class
> — it sees two unrelated paths and creates both — so a collision check written on the filename would
> pass on the very cases this key fails on. The check is written on the key for that reason.
>
> **The empty key is a decided case, not an assumed one.** A display name carrying no `[a-z0-9]`
> character normalizes to the empty string, where the uniqueness assertion above has nothing to
> assert over and no filename exists for the key to correspond to. That degenerate point is a hard
> stop, decided as case **C2** in `reference/data-model.md` § *The four cases the correspondence
> does not reach*. It is cited here rather than re-decided, and it is what makes the assertion
> above total.
>
> **Reserved-key hazard.** The publish guard treats **two** normalized keys — `updatesignals` and
> `desireoverlap` — as structural sections rather than as people, reading them from a list rather
> than as a literal. The list the schema carries is declared in `reference/data-model.md`
> § *Reserved keys*, and intake MUST reject a traveler whose normalized key lands on it. **The
> intake half has not shipped**: such a traveler is still silently dropped from the non-publishable
> class — a fail-open inside a fail-closed guard, and the guard-side half of it is pinned open by
> cases `L11a`, `L11b` and `L11d` in `scripts/test-publish-guard.sh`.
>
> **The display name is a body value, never a frontmatter value.** It already has a home in the
> filename and the heading, so § 4.3's no-double-home rule bars restating it in frontmatter. This
> is binding on the intake template: prepending a frontmatter fence must never relocate a person's
> name into the fence, and any template instruction that says to put the name "at the very top"
> means the title line, not the fence.

### 3.3 Venue — surrogate key, forced by measured evidence

The venue *record* is created by a research spoke (limb 1). Limb 2 fails decisively: one venue
carries three different name strings across three in-repo artifacts — a compound display heading in
the food list, a plain name in the link reference, and a query-encoded form in the maps URL — and a
second venue witnesses the same divergence.

> **Canonical venue key** = `ven-<token>`, opaque, **minted by the hub at its first enumeration of
> the venue set — before it writes either reference file** (`agents/05-hub-planner.md`
> § *Pre-Work: Build Reference Artifacts First*). The mint point is fixed against the enumeration
> rather than against an artifact because Pre-Work writes `outputs/links-reference.md` **first** and
> `outputs/venue-matrix.md` **second**: minting at the matrix would leave the link file — the
> one-URL-per-venue SSOT that `reference/adr/ADR-005-location-invariant.md`'s location invariant
> resolves against — keyless at the moment it is written. `ADR-009` Decision 2.3 is the decision and
> this is its shape (§ 12). Minting before the first write gives both reference files the key on
> their first write, and carries the same opacity guarantee the Event ID already has, so the engine
> gains one identity convention rather than two.
>
> **The display name is a field, not a key.** Every artifact keeps the display string its readers
> need; the key is what the venue matrix's two-appearance cap, the link reference's one-URL-per-venue
> rule, and the location invariant in `reference/adr/ADR-005-location-invariant.md` all resolve
> against.
>
> **The entry ordinal is not a key and must not become one.** The research artifacts number their
> entries, and those numbers are unique *today* — but those files are `accumulate-append`: a second
> dated section either restarts or continues the numbering, and neither is stable. **A file-scoped
> ordinal is structurally incompatible with an accumulate-append lifecycle.**
>
> **Not every heading is an entry.** The food list carries more third-level headings than entries,
> because several are prose sections. **The entry selector must be an explicit marker, never a
> heading level** — see § 4.5 rule 2.

**How a key reaches an entry written before the mint.** The mint point above opens a window: the
research spokes write their entry markers before the hub has enumerated, so on a first pass every
one of those markers reads `venue: unminted` — the declared absence § 8 records for these classes.
**The spoke resolves its own marker, in place and one-way, on its next pass:** `unminted` →
`ven-<token>`. The full statement belongs to the prompts that perform it — `agents/01-activities.md`,
`agents/02-food.md` and `agents/07-nightlife.md`, each § *Output Format*, with the hub's half in
`agents/05-hub-planner.md` § *Step 1 — links-reference.md*. It is cited here, not restated.

**The grounding is a distinction this document already draws.** The entry marker is the
entry-scoped member of the class § 4.5 rule 2 defines — a declared machine-readable block carrying
the entity key, and in the fenced form the optional cost field § 4.5.1 admits, and nothing else —
and § 7.6 already separates that class from accumulated prose: a
frontmatter block is *upgraded in place* on the next write, while **body entries are never
rewritten**. Resolving a marker is the first of those two acts performed at entry scope, by the
file's single writer. **One writer per file is preserved and the append guarantee is untouched:**
the hub never reaches into a spoke's file, and the entry's heading, labelled lines and prose stand
exactly as written.

**What the window costs, stated rather than deferred.** Resolution is **one pass late**. `unminted`
is a **converging** state, not an instantaneous one — and on a single-pass trip that never re-runs a
spoke it never converges, so the marker stays `unminted` permanently. **The key is therefore a
convergence optimisation and never the join basis: the hub joins two mentions to one place by the
identity procedure at every mint**, not only at the first. That procedure is five ordered rungs in
`agents/05-hub-planner.md` § *Step 1 — links-reference.md*, stopped at the first rung that decides
and biased toward splitting an uncertain pair. **The warrant for that bias is visibility, and it is
stated once, there** — a wrong split leaves two adjacent rows a reader can see, while a merged place
is simply absent. It is *not* that a wrong split is the safe direction for the cap: the cap counts
appearances per key, so a split lowers both counts and can let a real violation through. That
section carries the full statement and the cost; this one cites it and does not restate it.
Downstream the same asymmetry is honoured rather than
worked around: `agents/06-validator.md` § *What You Audit* counts a still-`unminted` entry as its own
venue, so the two-appearance cap over-counts rather than passing silently on a merge nobody made.

**Why the two alternatives were worse.** Having the hub back-fill the spokes' markers would give
those files a second writer, against § 1.1's `W (exactly one)` column, which every class is
declared on. A
deterministic key each spoke could derive for itself would close the window entirely, but it takes
the display name as input — name-keying wearing a hash — and the divergence measured above, one
venue carrying three name strings across three artifacts, is exactly what the surrogate key exists to
escape. The window is the price of a key no display string can perturb, and it is paid once per
entry.

### 3.4 The full assignment

**Surrogate:** Event, Venue, Desire, Leg, Person (`psn-<token>`), Group (`grp-<token>`).
**Natural:** Trip (slug), Traveler (normalized name), Constraint (name), Day (ISO date), Origin (letter),
Need (category and words).

The rule by itself splits § 2's twelve **seven surrogate / five natural**. `ADR-070` moves Need across
against it, and the records it adds take the keys its Decision 1 gives. The rule does not rubber-stamp
one answer, and it reproduces every precedent the engine already runs on.

**Person takes the surrogate branch and Traveler keeps the natural one, from the same rule.** The
engine creates the person *record* — it does not exist until the store is asked for one — so limb 1
holds for the engine-created branch; and every natural candidate is a mutable display string that is
**not** already the token the operator types, because the durable record's own filename is the
surrogate. Traveler is the opposite reading on both limbs and is unchanged
(`reference/adr/ADR-012-people-library.md` § 1). One consequence is worth stating because it is what
makes the two coexist: a rename under a surrogate touches a **body value** only, so mutating a join
key in place is structurally unreachable rather than merely prohibited.

**Group takes the surrogate branch by the same rule, not by analogy to Person.** The engine creates
the group *record* — it does not exist until the store is asked for one — so limb 1 holds for the
engine-created branch; and every natural candidate is a mutable display string that is not already the
token the operator types, because the record's own filename is the surrogate. A group's display name
is **more** volatile than a person's, so the consequence stated above is worth more here than there:
a rename touches a body value only, and mutating the join key in place is structurally unreachable.
`reference/adr/ADR-016-reusable-groups.md` § 1 records it.

**Constraint keeps its natural key, which preserves the `Applies to` link syntax.**
`<Section> → "<Constraint name>"` is already the link form, and the constraint name is already the
heading an operator types. **No change to `Applies to` is required by this document.**

---

## 4. Serialization — frontmatter and the frontmatter/body boundary

### 4.1 Format

YAML frontmatter, opened and closed by `---` on its own line, as the first bytes of the file. Keys
are **kebab-case** — the only frontmatter that exists in this repo is kebab-case, and every file name
in the repo is kebab-case.

### 4.2 The boundary test — a test, not a list

> A value belongs in **frontmatter** if and only if **all three** answer *yes*:
>
> 1. **Closed or referential?** Is it drawn from a closed enum, an identifier, a date, a number, a
>    boolean, or a reference to another entity's key?
> 2. **Byte-identical under independent authorship?** Would two correct writers, given the same
>    inputs, produce the same characters?
> 3. **Does a consumer branch on it?** Does some agent, script, or the site build take a *different
>    action* depending on this value?
>
> Any *no* ⇒ **the value stays in the body.**

**The test protects narrative by construction.** Reasoning, caveats, judgment and voice fail
question 2 — two good writers never phrase a caveat identically — so prose can never be pulled into
frontmatter by a correct application of the test. That is a structural guarantee, not a reminder.

**One stated carve-out, and its reason.** A value that already has a home elsewhere in the file's
own structure — the traveler display name in the H1 and filename (§ 3.2), the trip slug in the
directory name — passes all three questions but is still barred, by § 4.3. The test admits a value
to frontmatter; the no-double-home rule decides whether it already lives somewhere.

### 4.3 The no-double-home rule

A value that lives in frontmatter **is never restated in the body**; the body cites it. And a value
that already lives in a structural position — a filename, a directory name, a heading the identity
rule keys on — **is not copied into frontmatter.** This is `reference/data-model.md`'s existing *link, don't
copy — one source per fact* rule extended to the serialization axis, and it is what keeps a migrated
artifact from acquiring two owners for one fact.

### 4.4 Universal frontmatter — every in-model class (C1–C27)

```yaml
---
artifact: <class-name>              # closed enum, one value per class row in § 1.1
schema-version: <integer>           # monotonic per class; see § 7
trip: <trip-slug>                   # natural key of the owning Trip
writer: <writer-id>                 # exactly one; the W column in § 1.1
lifecycle: <accumulate-append|rebuilt-each-synthesis|versioned|persist-mutable|output>
provenance: <human|researched|derived|recorded>
publish: <bound|internal|internal-hard|output>
generated: <YYYY-MM-DD>             # omitted on human-authored classes
---
```

Per-class fields extend this set; **no class removes a universal field.** Three classes carry a
declared exception, and all three are **narrowings of a value domain** rather than removals:

- **C14 `outputs/satisfaction-metrics.md`** — `writer` is a two-value **section-owned** list, and no other
  field is writable by both. **The two-value list is a statement about the file's sections, not
  about its frontmatter block: the block has exactly one declared writer, the validator**
  (`reference/data-model.md` § *Write split — section ownership*, the `Frontmatter block` row, and
  `agents/06-validator.md`, which authors and refreshes it). The hub carries the block through its
  own read-merge-write and preserves it byte-for-byte, never authoring it. The frontmatter
  partition is therefore total and disjoint by construction — every universal field has that one
  owner, and none is re-written by the other writer. **Read as *whichever writer created the file*
  this sentence would decide the opposite on a pass where the hub writes its sections first**,
  which is the reading it exists to close.
- **C1 `trip-context.md`** — `writer` is `block-owned`, a sentinel meaning *see `CLAUDE.md`
  § Write ownership*. It is not a writer id and no tool resolves it to one.
- **C22 `people/<person>.md`, C23 `groups/<group>.md` and C26 `people/.<person>.interviews`** — `trip` is `cross-trip`, a sentinel
  meaning *this artifact belongs to no trip*. It type-checks as the required `slug`
  (`[a-z0-9][a-z0-9-]*`) and, exactly as `block-owned` is not a writer id, **it is not a trip slug and
  no tool resolves it to a trip directory.** This is a narrowing of a universal field's value domain,
  not the removal of one, and it is the only reason a cross-trip class can sit inside a model whose
  universal block requires `trip`. **The narrowing has three member classes and one value**, which is
  what makes the consequence below a single obligation rather than one per class: **`/trip-new` must
  refuse a trip slug equal to a reserved `trip:` sentinel**, or a real `trips/cross-trip/` would
  collide with it. **C23 and C26 reuse the sentinel rather than declaring a second**, so that refusal
  covers each unchanged and neither adds a forward obligation to that command.

**The `W` cell is a bare writer-id wherever the class has exactly one, and prose wherever it names
an ownership arrangement no single id can carry** — a sentinel, a verb, a human author, or several
writers. Every per-class schema types `writer` as a `slug`, so only the first kind round-trips into
a frontmatter block; a single-writer class whose cell reads as prose is a **type disagreement
between this table and that class's own schema**, not a licence the schema grants. That divergence
is also why `scripts/test-artifact-schema.sh` excludes `writer` from its cross-home comparison and
**measures** the excluded cell count instead of omitting it silently (arm `CA7`) — the exclusion is
a recorded property of the data, and it narrows as single-writer cells are regularised.

**C19 carries its declaration in an HTML comment block rather than a YAML fence**, because the file
is HTML. The field set and its meanings are identical.

#### The `provenance` enum

**The vocabulary is seven values across three granularities; the `provenance:` frontmatter key is
artifact-scoped and its enum is the four artifact-level rows.** The field- and entry-scoped rows are
carried by the inline bracket marks, below, and never by the key.

| Value | Granularity | Means |
|---|---|---|
| `human` | artifact | Layer-1 human input, authored by the traveler or the operator. |
| `researched` | artifact | The writing agent's own original **research or analysis**. It **holds independent state** and is **not a regenerable projection** of another artifact: re-running the writer against the same inputs is not guaranteed to reproduce it, and nothing upstream can reconstruct it. |
| `derived` | artifact | A projection of authoritative inputs. It **holds no independent state**, so regenerating it is safe. |
| `recorded` | artifact | **State the engine itself maintains across runs.** Its values are **acts, not findings or projections** — an identity minted, a status transitioned, a booking held — so nothing upstream can reconstruct them and a regeneration would destroy them rather than reproduce them. |
| `enrich` | field | The enrichment agent's rollups into `trip-context.md` — a field-scoped class inside a `human` artifact. |
| `operator-provided` | entry | A value the operator supplied on someone else's behalf. |
| `third-party` | entry | A value describing a person who did not supply it and cannot consent to it. Never published, in attributed **or** anonymized form (`reference/adr/ADR-006-third-party-data-capture.md`). |

**`researched` is added here because the enum had no member for original agent work.** Before it,
the research and analysis artifacts could only be declared `derived` by elimination — and `derived`
is actively wrong for them: it is the corpus's established word for *holds no independent state*,
which is precisely what a research list is not. `enrich` was unavailable, being bound to the
enrichment agent's own rollups.

**Members of `researched`: C5, C6, C7, C8, C9, C18.** `skills/trip/SKILL.md` § *research* derives
`/trip research`'s agent key from this column and § 1.1's `W` and `L` columns, so moving a class in
or out of this set changes what that command dispatches. The discriminator is the corpus's own
language. Each of those six carries **no** `[DERIVED]` declaration anywhere. By contrast C4 is
tagged `[DERIVED]` and declared to *hold no independent state* by its own writing agent, so it stays
`derived` despite being produced by a research-capable agent — **the classification follows the
declared state property, never the producing agent.**

**Naming `researched` — a stated choice, not a silent one.** `researched` slightly under-describes C8
and C9, whose content is analytic judgment over research rather than research itself. `agent-authored`
would cover the union more literally, but it collides conceptually with `enrich`, which is also agent
authorship. The name `researched` is kept and **the definition above carries the precision** by
saying *research or analysis* in terms. This is a judgment call and is recorded as one.

**The `provenance:` key is artifact-scoped, and the four artifact-level values above are the whole
of its enum.** `enrich`, `operator-provided` and `third-party` are field- and entry-scoped: they mark
values *inside* a mixed artifact, which is a different granularity, and the inline bracket marks are
what carry them. The key admitted all six before this document narrowed it, and three of the six were
**structurally undeclarable through it** — no class row in § 1.1 carries one, and none could, because
a scalar artifact-level key has no way to say *which value* inside the artifact it describes.
Narrowing the key to its own scope loses nothing: § 5.3 composes the two granularities by union, so
what the marks carry is read at the granularity that carries it.

**`recorded` is added here because the enum had no artifact-level member for state the engine
maintains across runs**, and the two halves are one defect from opposite ends: the enum was short a
member it needed *because* three of its slots were spent on a granularity it was never able to
describe. `outputs/event-status.md` was declared `derived` — *holds no independent state, so
regenerating it is safe* — while its own lifecycle is `persist-mutable`, defined at § 6 as *survives
every re-run; synthesis reads it and never regenerates it*. Both cannot be true of one class, and it
is the only class that carried the pair. `derived` was wrong for it for the same reason it was wrong
for the research lists before `researched` existed: it is the corpus's established word for *holds no
independent state*, which is exactly what a booking record is not.

**Members of `recorded`: C13, C25, C26.** The discriminator is the property, not the writer: a class is
`recorded` when its rows are the engine's own **acts** — an `evt-<token>` minted on first placement, a
status moved from `planned` to `locked`, a reservation held, a session's turns counted and its rating
given — so that regenerating the file would
destroy state no input can reconstruct. That is what `agents/05-hub-planner.md` § *Pre-Work: Build
Reference Artifacts First* means by naming C13 the one artifact that must outlive a planning pass.

**Naming `recorded` — a stated choice, not a silent one.** `maintained` describes what happens to an
artifact *after* it is written, which is the lifecycle's axis rather than provenance's; using it here
would fuse two axes this document and § 6 deliberately keep apart. `persisted` collides outright with
the `persist-mutable` token. `recorded` takes the participle form the other artifact-level values
already take — `human`, `researched` and `derived` each say how the content came to be — and it is the
corpus's own verb for this artifact, `/trip-record event` being what transitions its rows. **It does
not make `trip-log.md` `recorded`**, and the discriminator is the one the enum already runs on:
provenance follows what **originated** the content, never which verb filed it. The trip log's body is
the operator's own narrative (§ 1.4), so C2 stays `human`; C13's rows are the engine's own acts, so it
is `recorded`. This is a judgment call and is recorded as one.

**What the pair of changes buys, and it is checkable against § 1.1.** Every class still carrying
`derived` now sits in a lifecycle that rebuilds it wholesale — `rebuilt-each-synthesis`, `versioned`
or `output` — which is § 7.6's self-upgrading row exactly. `derived` therefore means what its
definition says of every class that declares it, which it did not before.

**This narrowing does not bump `schema-version`, and the reason is stated rather than assumed.**
§ 7.4 bumps on a narrowed enum because an instance at version *n−1* may no longer validate at *n*.
Here that set is empty for every artifact the engine produced: the three removed values are emitted by
no agent prompt and no template — the artifact-level set any writer emits is `human`, `researched`,
`derived` — so nothing the engine wrote can carry one. Against the values instances actually occupy
the change is a **widening**: everything that validated before validates after, and one further value
becomes available. § 7.4's trigger is an instance that must be migrated, and there is none.

**The four existing inline bracket marks are retained** as the per-value rendered marker; the
`provenance` key is the artifact-level **declaration**. They are different granularities,
not a duplicate home — and the narrowing above is what makes that split exact rather than merely
stated. **That they correspond is a declared gap:** the word `correspond` occurs
nowhere in `reference/schemas/`, and no enforcement file reads an inline mark against a
`provenance:` value. **No new inline mark is minted for `researched` or for `recorded`**: the existing
marks exist to mark individual values inside a mixed artifact, whereas a research list is researched
and a status file recorded in their entirety, so an artifact-level declaration is the whole of each.
A correspondence assertion, when one ships, reaches only where a mark exists.

### 4.5 Body-shape rules

Only three, because over-structuring is the named risk.

**Rule 1 — every class keeps its H1 and its existing body structure.** Frontmatter is *prepended*;
nothing existing moves.

**Rule 2 — entry-bearing classes carry an explicit entry marker**, because heading level is not a
reliable selector (§ 3.3). **The marker carries the entity key, and — in the fenced form only — an
optional normalized cost. Nothing else**; the entry's prose is untouched.

**The cost field is an amendment to this rule, and it is the one field the key has ever admitted
company from.** It is decided in `reference/adr/ADR-011-per-traveler-cost-estimation.md` and its
grammar is § 4.5.1 below. Until that record, this rule read *the marker carries the entity key and
nothing else*; the sentence above is the amended form and the schemas and prompts that restated the
old one are reconciled to it.

The entry-bearing set is nine classes, and it takes **two marker forms** because the classes have two
shapes:

| Marker form | Classes | Why this form |
|---|---|---|
| **A fenced `artifact-entry` block** carrying the key | C5, C6, C7, C8, C9, C18 | These are prose-shaped: entries are headings and paragraphs, so there is no column to declare. A fence is the only marker that attaches a key to a prose entry without restructuring it. |
| **A declared key column** in the entry table | C10, C11, C13 | These are table-shaped, and the repo already does exactly this — `outputs/event-status.md` declares an `Event ID` column as its cross-run join key. A fenced block per row would restructure a table for no gain, and the per-class frontmatter grammar is scalar-only, so the key cannot be hoisted out of the table into the fence. |

Both forms satisfy the rule's wording, and the amendment above is why the two now differ in what
they admit. **The fenced form admits the optional cost field; the declared-key-column form does
not**, and that asymmetry is decided rather than incidental: a table already has columns, so a cost
belonging to a table-shaped class is a column of that table and needs no marker grammar to carry it.
C10, C11 and C13 are untouched by § 4.5.1. The `artifact-entry` fence info-string is shared with the
venue-identity migration, which owns it; where the two disagree on the fence's exact info-string,
**the venue-identity definition wins.** **§ 4.5.1 changes no info-string**: a cost line sits *inside*
the fence, and the fence's opening token is the venue-identity migration's to set.

**Two cases fall outside both forms, and the disposition is that they carry no marker.** Each was
raised by the migration slice that met it and routed here rather than decided there. Silence would
read as an omission a later slice may close; this is the decision instead.

- **A secondary table inside a fence-form class carries no marker.** The form is assigned per
  **class**, and it attaches to that class's **entries** — not to every table the artifact happens to
  hold. The live case is C9's *Point-to-Point Transit Matrix*: its rows are measured times with a `Fare` column,
  and it is a derived cost table sitting beneath the class's prose-shaped stream entries, which already carry the fenced
  form. Giving one class both forms would make the marker a property of a surface rather than of a
  class, and nothing would then tell a reader which surface to check. **What it costs, stated rather
  than deferred:** those door-to-door durations are read numerically by `agents/03-scheduling.md`
  § *Transit Cost & Routing Signal*, which makes them the highest-value join the class has, and they
  carry no id. `ADR-070` Decision 4 settles it: a row is found by its two ends and mode, with its date
  and people where given. A consumer matches the ends as written, with the display-string fragility
  § 3.3 measured.
- **C15 and C16 carry no marker, because they hold no entries of their own.** § 9 gives them an
  identity target — events by `evt-<token>`, venues by `ven-<token>` — and each of those is a
  **reference** to an entity another class masters: the Event by C13, the Venue by C11 under the
  identity § 3.3 fixes. A reference resolves against the mastering class's key and does not make the
  referring artifact entry-bearing, which is why **the entry-bearing set is nine and the itinerary is
  not in it.** **What it costs:** the join runs one way. From `outputs/event-status.md` or
  `outputs/venue-matrix.md` a reader reaches an itinerary day by key; from the itinerary back, only
  by display title. Closing that would mean structuring the most narrative artifact in the engine,
  which Decision 3 of `ADR-009` and the Day-Header Content Contract in `reference/site-layout-spec.md`
  both rule out — so it is recorded as a cost, not repaired here.

**Rule 3 — the degenerate case is part of every schema.** A class's schema defines the shape of an
entry with **no source** — the field-label surface exists whether populated or not. A profile-less
traveler's entry in C12 carries the same field labels as a populated one, with declared-absent
values, so a consumer reads *unknown* rather than inferring from a missing label.

#### 4.5.1 The cost field — the one addition rule 2 admits

**Grammar.** One optional line inside the `artifact-entry` fence, below the key line:

```artifact-entry
venue: ven-<token>
cost: <amount> <currency> <basis>
```

| Part | Domain | Meaning |
|---|---|---|
| `amount` | a non-negative integer | The **low bound** where the entry's prose carries a range, and the point value where it carries one. Minor units are not carried; a value is rounded down to the whole major unit. |
| `currency` | an ISO 4217 alpha-3 code | The currency the prose states, never a conversion. A converted figure is a second value with a rate and a date behind it, and neither has a home here. |
| `basis` | `per-person` \| `group-total` | The two bases the corpus already writes. `agents/04-transport.md` § *Output Format* emits `[Local] / [USD] per person, [Local] / [USD] group total` on every stream, so the enum is read off the corpus rather than minted for it. |

**The degenerate case is `cost: undetermined`** — rule 3 applies to this field as it does to every
other. An entry whose prose carries no money value, or carries one the grammar above cannot
normalize, declares the absence rather than omitting the line **once the entry's writer has begun
emitting the field at all**; a marker written before that emitter exists carries no `cost:` line, and
that is the field being optional rather than an absence being declared. A reader distinguishes the
two: **no line** means *this writer does not yet emit cost*, and `undetermined` means *this writer
looked and found nothing normalizable*. Collapsing them would destroy at entry scope exactly the
distinction § 5.4 protects at artifact scope.

**Why this is not a second home for a value that already exists (§ 4.3).** The entry's prose money
line — `**Price:**` in C6, `**Price range:**` in C7, `**Cost:**` in C9 — is retained unchanged, and
rule 1 forbids moving it. The two are not the same value: the prose line carries a **range in a
local currency with a human unit and any caveat the writer attached**, and the marker carries a
**single normalized scalar with a declared basis**. The marker is derivable from the prose and the
prose is not derivable from the marker, so the marker is a projection and the prose remains the
master. **That they correspond is a declared gap**, in the same terms and for the same reason § 4.4
declares it of the inline provenance marks against the `provenance:` key: no file in this repository
reads a prose money line against a `cost:` value, and none is added here. A correspondence assertion,
when one ships, reaches only the entries that carry both.

**Which classes admit the field, and it is decided by form and not by a roster.** Every class in the
**fenced** row of the table above — C5, C6, C7, C8, C9, C18 — admits it. The alternative was to admit
it only in the classes whose prompts declared a money label at the time (C5's did not; C6's, C7's and
C9's do), and that was rejected: § 4.5 assigns a marker form **per class shape**, and a cost carve-out
keyed on which classes happen to be priced would be the first per-class exception in a rule whose
whole construction is form-scoped. It would also need a maintained roster of the priced set — a
second home for a fact § 1.1's own Primary-entities column already carries, which § 4.3 forbids.
**C18 decides it on its own:** it is the residual class, the arm that gives any `outputs/*.md` no
named class claims a schema to resolve against, so a residual admitting *less* than the classes it
stands in for would put a targeted re-run of the food agent — writing exactly the shape C6 writes —
out of grammar at the one moment the residual exists to catch it.

**Admission is not obligation, and no prompt gained a cost line in the change that added this
section.** That sentence used to read in the present tense and is re-stated as history rather than
softened: the estimating slice that followed gave the emit rule to `agents/01-activities.md`,
`agents/02-food.md`, `agents/04-transport.md` and `agents/07-nightlife.md`, decided in
`reference/adr/ADR-018-cost-estimation-method.md`.

**`agents/03-scheduling.md` still does not emit one, and that is the same decision holding rather
than an omission.** A Day has no purchase, so C8's field stays admitted and unexercised, and that
prompt records the non-use as decided rather than deferred. The targeted-research spokes inherit
whichever emitter produced them. **That is the intended state: the grammar is uniform, and what a
writer emits is the writer's own declaration** — which is exactly why one class admitting the field
and writing nothing is not a gap.

**The estimate's denominator is computed, never enumerated.** C21 ranges over the entries of every
class that carries the **fenced** marker form in § 4.5's table above **and** whose § 1.1 **Primary
entities** cell names `Venue` or `Leg` — which resolves today to C5, C6, C7, C9 and C18.

**Both conjuncts do work, and the rule is wrong without either.** The entities cell excludes C8,
whose entities are Day, Block and Signal. The marker form excludes C10, C11, C15, C20 and C21 itself,
each of which names a Venue or a Leg among its entities: C10 and C11 are table-shaped and carry the
declared-key-column form instead, and C15, C20 and C21 are not in the entry-bearing set at all — so
none of them can hold a `cost:` line for an estimate to range over. Stating the entities half alone
would resolve to ten classes rather than the five above: harmless while those classes carry no marker,
and wrong the moment one gains one, because it would enter M with no cost signal possible and degrade
the coverage reading against a corpus that is telling the truth.

Reading both sets out of the surfaces that already hold them is the same move § 5.3 makes for the
non-publishable class and the schema README makes for the selector: a class that later gains a priced
entity enters the denominator without an edit here, and one that loses it leaves.

**The denominator is defined independently of whether a cost line is present, and that is the whole
point.** If M were *the entries carrying a `cost:` line*, then N = M by construction and the coverage
ratio would be 1 on every run — a measurement of nothing, reported as complete coverage. So M is the
count of entries that **may** carry one and N is the count that **do**, and C21 states both.

**That argument is not new here, and the corpus already runs it one scope down.**
`agents/06-validator.md` § *Marker coverage* fixes its own `E of T` the same way and says why in
terms: `T` is the count of fenced `artifact-entry` blocks, never the count of entries carrying the
line, because *"were T instead the count of entries carrying an eligibility line, E and T would be
equal by construction, the ratio would read `T of T` on every file, and a missing line would make the
coverage read better rather than worse."* **M is counted the same way and for the same reason —
markers, never `###` headings and never ordinals** — so a class's two coverage measurements agree on
what an entry is.

**Four limbs, and the last is the one that argument also supplies.** N = 0 ⇒ the estimate renders
`undetermined` and no total. `0 < N < M` ⇒ it renders a total **carrying its own `N of M` coverage**,
never presented as complete. `N = M` ⇒ it renders a total **and still states `N of M`**, because a
reader cannot otherwise tell full coverage from a denominator that was never computed. And **where a
file carries entries but no markers at all, M is not measurable — the estimate renders `undetermined`
and names the condition, never `0 of 0`**, which is the validator's `unverifiable` limb applied here.
That limb is reachable rather than theoretical: under § 7.2's tolerant read a pre-migration artifact
in a user's `trips/`, under their data root, carries no markers at all, and `examples/tokyo-2026/` is
pinned by § 10 and asserted by group `FW`, so its entries can never gain them.

**The first three limbs are the `measured` verdict's three arithmetic cases and the fourth is the
other verdict**, which is why the count is four rather than three: `N = M` is not a degenerate reading
of `0 < N < M` — it is the one case where a total could be presented as complete, and the rule refuses
to let it be.

An estimate that answered any limb with a total of `0` would report *this trip costs nothing*
where the truth is *nothing was readable* — the parsed-and-empty versus could-not-be-computed
distinction § 5.4 protects one layer down, met again here.
`reference/schemas/cost-estimate.md` is where all four are a schema rather than a paragraph.

---

## 5. Publishability

### 5.1 Artifact class — `publish:`, a closed four-value enum

- **`bound`** — the site build reads it. Exactly the six artifacts named in
  `reference/site-layout-spec.md` § 9.1: C1, C4, C10, C11, C13, C15. That section remains the authority
  and this field is its machine-readable projection. **That the two agree is asserted, and not by a
  schema.** Each schema still constrains `publish:` to the enum domain and carries no per-class
  *value*, so the correspondence was a declared gap for as long as the schemas were the only place
  it could have lived. It is now held one layer up: `scripts/test-artifact-schema.sh` group `PB`
  resolves the `publish-contract-artifacts` fence § 9.1 declares and requires the fence and this
  column to be the same set, agreeing per row, in both directions. **The gap the fourth amendment of
  `ADR-009` declared is closed, and its seventh amendment records the closure**; what remains open
  is narrower and is stated at the group rather than here — the class selector is derived from the
  fence, so the wholesale disappearance of every row of one publish class would narrow the selector
  with it. The schema half of the corpus is asserted against this section independently and by other
  findings — a schema's `class-id` and `artifact` each against § 1.1, as `S1` and `S8` — so the two
  layers check different things and neither stands in for the other.
- **`internal`** — never rendered.
- **`internal-hard`** — never rendered **and** carrying values that must not reach a rendered page
  **in any form, including anonymized**; on the private site only, a value
  `reference/adr/ADR-030-what-the-private-site-may-show.md` § 2 admits there renders as its `bound`
  carrier writes it, and never on a public page. Exactly C12, C14, C22, C23, C26 and C27.
- **`output`** — the render itself: a sink, never a source.

### 5.2 Field classification

A field is `publishable` (the default) or `non-publishable`. **The schema half is a declared gap:**
the token `non-publishable` stands in no fence of the twenty-eight files in `reference/schemas/`, that
directory's fence grammar is explicitly closed so a schema cannot express the marking, and no
enforcement file reads it. What shipped is the repo-side fence at § 5.6, and it does **not**
inherit — it carries one row per spelling of a label *per artifact scope*, so a passport value is
non-publishable in C3, in C12 **and** in C27 by **rows of its own in each**, not from a single declaration
carried into both. Expressing the class **in the artifacts** is the residue, and it needs a schema
grammar that can carry the marking; § 5.6 is the half that did ship, and it says so in its own terms.

### 5.3 The class source — computed, never enumerated

> **non-publishable class = { every value of a field declared `non-publishable` }
> ∪ { every value of an entry whose `provenance` is `third-party` }**

Field-scoped union entry-scoped. This is the *read at both granularities, composing by union* rule
the publish guard already implements, now sourced from the schema instead of from two literals in
shell. **This is the answer to the open question of whether publishability is per-artifact or
per-field: it is both, and the two compose by union, never by override.** A per-field-only model
cannot express an entry-scoped denial, and a per-artifact-only model cannot express a single
non-publishable field inside a publish-bound artifact.

### 5.4 Hard constraints on the guard re-key

The guard's value is its **fail-closed posture**, not its literals. A re-key to the expression above
MUST preserve every one of these paths:

| Guard behaviour | Must survive because |
|---|---|
| Missing / unreadable / empty model → **UNDETERMINED** | an empty read is not an empty class |
| Profile newer than model → **UNDETERMINED** | the derived projection has not absorbed the source |
| No `## <Name>` entry parsed → **UNDETERMINED** | format drift is not an empty class |
| Orphaned third-party mark → **UNDETERMINED** | an unresolved presence is not zero either |
| Unsupported supersession → **UNDETERMINED** | a provenance change with no profile backing it |

A parsed-and-empty class must stay distinguishable from a class that **could not be computed**. An
attribute lookup that returned empty on error would destroy that distinction and turn a fail-closed
guard into a fail-open one.

### 5.5 What this does not fix, stated plainly

**Paraphrase remains out of reach by construction.** Keying the guard to a declared attribute makes
the class *sourced*, not *complete*: a value the model never captured, or a rendered paraphrase of
one, is still unreachable. This document makes no claim otherwise.

### 5.6 The declaration

This is the **machine-readable form of § 5.3's union**, and it is the single home of the
non-publishable class. `scripts/publish-trip-site.sh` reads the fence below and holds no copy of
any row in it: `nonpublishable_values` became a parameterized evaluator when the class moved here,
and `scripts/test-publish-guard.sh` case **L8** asserts that separation on every push — the class
source and the predicate must each carry **zero** declared selectors while this fence carries all
of them.

**The fence has a second executable reader, the traveller projection.**
`scripts/project-traveler-data.sh` reads every `field` row here, whatever its artifact scope, and
prints a trip's traveller model — or, where no model is on file, the answers
`scripts/place-traveler-answers.sh` places out of its forms — with the
lines those selectors label left out, in the shapes its header's criterion reaches, keeping the
`entry` rows' content. It refuses, printing
nothing, on zero `field` rows or a malformed row. A `field` row added here joins it with no edit,
and which dispatches take it is the test in `CLAUDE.md` § *Dispatching agents*.

**The fence has a third executable reader, the source check.** `scripts/publish-trip-site.sh` runs
it before every `publish`, `update` and `rotate`, on both limbs, and before every `preview` that puts a
page up. It reads every `field` row, whatever its artifact scope, takes each selector's stated values
from the files the rows scope, and stops the publish where a file `reference/site-layout-spec.md`
§ 9.1 marks `bound` carries the label with a value, or carries a value exactly (`ADR-030` § 6 safeguard 6):
a part of it holding a number of three
or more digits, or a word of it that is an email address, a run of five or more digits joined by one or
two of a space, `.`, `/`, `(`, `)`, `+` and `-`, or a token mixing letters with at least three digits.
Any other value is matched by its label alone. A run whose groups form a calendar-valid date — a year
19xx or 20xx first or last, with a valid month, or a month and day, in year-month-day, day-month-year
or month-day-year order — is skipped, so a date the plan carries is not matched. The check reads a
bound file's lines, and a value source's, as UTF-8. Before matching, it reads every Unicode space
separator as a space and the colons U+FF1A, U+FE55, U+FE13, U+2236, U+A789, U+02D0, U+0589 and U+05C3
as a colon, drops every format character and default-ignorable character (Unicode 17.0 category Cf and property
Default_Ignorable_Code_Point; a code point a later version adds to either is not dropped), strips a
backslash before a colon, and folds full-width and Arabic-Indic digits. A bound file or a value source
that opens with a UTF-16 or UTF-32 byte-order mark, or holds a NUL byte or a carriage return not
followed by a line feed, stops as unreadable. Anything else is not folded: other scripts' letters and
digits, full-width letters, other look-alikes, a dash in place of the colon, a label behind a marker the
strip does not name, and the declared separators. The
source check does not see: an ordinary-word value restated without its label; a label mid-line, in a
table cell, with a word between the selector and its colon, with a dash in place of the colon, or behind
a leading marker other than those the strip names; a value wrapped or paraphrased; a calendar-valid
date, or any distinctive part, carried with other words around it; a number whose groups are joined
otherwise than by one or two of a space, `.`, `/`, `(`, `)`, `+` and `-`, such as by a comma or by three
characters like ` - `; a value written in characters the folding does not fold; a value held only in a
value source that is absent or unresolved, or on a value-source line the check does not read as a label
— it reads one as it reads a bound file's, by the same folding and the same strip, so it does not read,
for example, a label mid-line, in a table cell, in a code span, with a word between the selector and its
colon, or with a dash in place of the colon — which contributes no value, so the label half alone covers
it; a person reference whose merge chain runs past one hop, which is named in a
note and whose second hop is not read; a trip with no bound file present, which passes with every one
named as absent; and a person reference or merge key in a traveller file, person record or merge
target with no front matter on its first line, or below a closing `---` that a space or a tab follows,
when no line opening with the key as written, indented or quoted, carries a value on it or on the next
line that is neither blank nor a comment, indented or as a sequence entry, and none holds the id
whole — for example a flow mapping, an escaped spelling of the key, whether or not after an empty key
line, or a key after a U+2028 line separator, with the id escaped — which is read as carrying none.
A value source that is absent is named; a field class that
reads empty stops the
publish. A stop on a person reference or merge key the check could not read names the first line that
failed, never its text. The publish guard reads the same files through the same functions, so there such
a reference leaves its class UNDETERMINED. A `field` row added here joins both matches with no edit to
any shell script, wherever its scope is a trip-relative path or the person store.

**Adding a member of the class inside the queried set is one row here for each of its spellings, and
no edit to any shell script.** The evaluator asks exactly five `(limb, artifact-scope)` questions —
`entry` and `field` against `outputs/traveler-model.md`, and `field` against
`outputs/traveler-documents.md`, `travelers/<traveler>.md` and `people/<person>.md` — so a further
non-publishable field on any of those four classes, with its former labels, or a further entry mark on
the derived model, takes those rows and nothing else. **A row naming any other pair is presently a code change:** it parses,
it is queried by nothing, and rather than guard less than it declares the guard aborts the publish
as UNDETERMINED (`scripts/test-publish-guard.sh` case **L10c**). The columns below admit any of
`limb`'s two values against **any** repo-relative artifact-class path, while the evaluator matches
five literal pairs, so the distance between what the declaration admits and what the guard asks is a
**declared gap** — widening the queried set is what closes it, and until then the fail-closed abort
is what keeps it visible rather than silent. That a member is admitted by the fence and not by a
shell literal remains the property to test a future change against.

```publish-contract-values
# limb   selector        artifact-scope              rule
field    Passport        travelers/<traveler>.md     conjunctive
field    Passport        people/<person>.md          conjunctive
field    Passport        outputs/traveler-model.md   conjunctive
entry    [THIRD-PARTY]   outputs/traveler-model.md   by-wordcount
field    Documents       outputs/traveler-model.md   conjunctive
field    Passport        outputs/traveler-documents.md  conjunctive
field    Documents       outputs/traveler-documents.md  conjunctive
```

Four columns, all required, whitespace-separated. A line whose first non-blank character is `#` is a
comment and is ignored; a blank line is ignored.

| Column | Domain | Meaning |
|---|---|---|
| `limb` | `field` \| `entry` | Which half of § 5.3's union the row contributes to. `field` = *every value of a field declared non-publishable*; `entry` = *every value of an entry whose provenance is third-party*. |
| `selector` | a field label, or an entry-level mark token | What the parse binds to. A `field` selector is matched case-insensitively as a label followed by `:` at the start of a line, once the line is folded and stripped of leading markers and emphasis as the source check states above. The publish guard and the source check read a value source's labels by one function, so a form one reads the other reads. They differ in place. The source check alone takes a label outside the model's `## <Name>` entries, above the first or below a `#` heading, and a `Documents` line in a traveller file or a person record, a merge target included. The publish guard alone takes, in the model, a value that stands on, or runs on to, the indented line straight after its label, where that line has no bullet. The traveller projection reads by the criterion its own header states. An `entry` selector is matched as a literal substring of the entry heading **and** of each raw value line — the two granularities compose by union, never by override. |
| `artifact-scope` | a repo-relative artifact-class path, with `<traveler>` and `<person>` admitted as glob tokens | Which artifacts the row is evaluated against. |
| `rule` | `conjunctive` \| `phrase` \| `token` \| `by-wordcount` | The match rule that travels with the record, because membership and matchability are one decision. `conjunctive` requires every distinctive token of the value inside **one structural block**, inside a window **derived from the value's own key span** rather than a flat word count, **and** accompanied by at least one of the value's own non-distinctive tokens — a carry-through copies the value's connective tissue along with its facts, an ambient co-occurrence of the same two tokens does not. The last two conditions narrow the rule to what its own definition says it encodes, two facts in one sentence; the cost is that a paraphrase dropping the value's connective vocabulary is not matched, which falls inside the paraphrase class the guard's coverage boundary already disclaims. `by-wordcount` is the declared name of the shipped `n >= GUARD_NGRAM ? phrase : token` choice, so the declaration expresses today's behaviour rather than changing it. |

**A `field` row names a label in force, and a guarded field is guarded under every spelling.** Each
`field` selector is the current label or a former label of a field in `reference/data-model.md`, or a
label that file declares as derived content on the row's artifact. A field a row names at an artifact
has a row there for its current label and one for each former label. Group `FT` of
`scripts/test-artifact-schema.sh` holds both, so a reword that leaves this fence alone fails there.
It reads the rows that stand, so each change below can pass it, and an answer under the label left with
no row is then read past:

- The new label's rows replace the old label's instead of joining them, and the old label is not
  declared in `reference/data-model.md` § *Former labels*.
- A row is taken out that no row left calls for, such as a field's only row at an artifact.
- A field is reworded and its row left alone, and the old label is not the field's key, because the key
  was always another word or changed too. The row then passes once a derived-content sentence names that
  label on the row's artifact, or once another field has it: as its label, or as a former label with a
  row of its own here.

A field that belongs in the non-publishable class and has no row here at all is not reported either,
because the check starts from the rows. For `Passport`, `scripts/test-publish-guard.sh` turns red where
its rows are replaced or one is taken out. Beyond that, count on no check.

**The declaration is itself fail-closed, and this is a sixth UNDETERMINED path added to § 5.4's
five.** If this file is absent or unreadable, or the fence yields zero rows, `nonpublishable_values`
returns `2` and the publish aborts. A guard that cannot read its own class definition has not
measured an empty class; it has failed to measure — and an empty read falling through to a clean
publish is the exact fail-open § 5.4 exists to refuse, re-created one layer up.

**What deliberately did *not* move here.** The class's **widening** controls are declared; its
**narrowing** controls stay in the shell. `_GUARD_NEED_ENUM`, the `_GUARD_STOP` normalization
vocabulary, and `tp_value()`'s non-member exclusions all *shrink* the guarded set when extended, so
making them easy to edit would be a fail-open surface. A reader who concludes that every
class-shaped constant should follow the membership rule into this fence would weaken the control
while appearing to finish the job.

**What must never become a row here — recorded while the corpus still holds none.** The erasure
tombstone `## per-<token> [ERASED]` **must never enter this fence**: not as an `entry` selector, not
as a `field` selector, at **any** artifact scope. `reference/adr/ADR-012-people-library.md` is
authoritative for the prohibition and for its consequence — a declared tombstone becomes a
non-publishable leak token that aborts every subsequent publish of any trip carrying one,
permanently — and this paragraph cites that reasoning rather than restating it. What belongs here is
where the trap sits relative to *this* fence, which the ADR does not say: **the fail-closed abort
above does not catch it.** `entry` against `outputs/traveler-model.md` is a pair the evaluator
already queries, so such a row parses, is accepted, satisfies the every-row-is-queried check, and is
evaluated — and a tombstoned entry then contributes not only its own heading but every line beneath
it, through the entry limb's denylist. The general shape, stated once so it generalizes: the
tombstone is the one token in the engine that is simultaneously mark-shaped, **required** to be
present in publish-bound artifacts, and designed to carry no personal information. **A privacy mark
that must be published is the exact inverse of a non-publishable selector.**

**And the adjacent route is barred for the mirror-image reason.** Reserving the tombstone's key in
the guard's `_GUARD_RESERVED_KEYS` instead is not the safe version of the same idea: that list is a
**narrowing** control held in the shell for the reason stated just above, and a tombstoned entry is a
real entry whose *other* fields must still be guarded — reserving its key would suppress guarding of
the erased person's remaining values. **The correct action on the tombstone is to take none**, and
this paragraph is the record of that so a later reader does not rediscover the idea and act on it.

**Composition with per-artifact frontmatter.** This declaration is repo-side and the artifact parse
is unchanged, so it reaches an artifact carrying no frontmatter at all — which, under § 7.2's
tolerant read, is every pre-migration artifact and every trip under an operator's data root. Once
an artifact carries its own frontmatter, the two sources compose by **union, never by override**:
at version 0 the frontmatter limb contributes nothing and the declaration carries the class; at
version ≥ 1 both contribute. No artifact loses coverage by not being migrated yet, and none gains a
second home by being migrated.

---

## 6. Lifecycle Classes

**This section is the single home for the canonical class tokens and their definitions.**
`reference/data-model.md` cites it for the satisfaction artifacts and restates none of them.
`CLAUDE.md` § *Output Versioning* cites it too — its § *Satisfaction-layer artifacts* subsection
says in terms that it assigns and does not define — but the rest of that section **still states the
engine's default-and-exception model in its own words, and is retained deliberately for it.** That
statement is a **live input**, not a leftover: this section's own absence rule below reads it.
Where the two overlap, the tokens and definitions above govern.

**What is not a restatement, and what is.** The twenty-seven per-class schemas in `reference/schemas/`
each carry `field lifecycle: required enum [accumulate-append|rebuilt-each-synthesis|versioned|persist-mutable|output]`
— the identical five-value **value domain**, a vocabulary constraint rather than a per-class
assignment, so no schema restates this section (each says the same of `writer:` in terms: *typed,
not enumerated*). What does restate the assignment is **inside this document**: § 9's
`Lifecycle: current → target` column states it a third time, after § 1.1's `L` column and the
`Members` column below. It is named here rather than left unnamed, and § 9 carries the same
membership disclaimer § 7.6 already carries.

| Canonical token | Definition | Members |
|---|---|---|
| `accumulate-append` | Each re-run **appends** a new dated section; nothing is deleted. The full accumulated file is what downstream reads. | C2, C5, C6, C7, C8, C9, C18, C20 |
| `rebuilt-each-synthesis` | Regenerated from scratch each synthesis pass from authoritative inputs. Safe to regenerate because it holds no independent state. **C12 and C14 each carry a stated exception to that reason — see the notes below.** | C4, C10, C11, C12, C14, C17, C21, C24, C27 |
| `versioned` | Each synthesis produces a new numbered version; prior versions are preserved as sibling files. | C15, C16 |
| `persist-mutable` | A single file, updated **in place**, that survives every re-run. Synthesis *reads* it and never regenerates it. Not append-only: a row is deleted in the one case where its subject is removed, so no ghost row lingers. | C1, C3, C13, C22, C23, C25, C26 |
| `output` | A render, not a lifecycle-managed source. Rebuilt from the artifacts it renders; never read back as a source. | C19 |

**C12 is a member on the assignment and an exception on the reason, and the exception is what
stops a reader of that row regenerating it blind.** `outputs/traveler-model.md` is rebuilt each
synthesis pass, so the assignment stands and § 1.1's `L` column and § 9's `Lifecycle` column
agree with this section unchanged. What does not hold for C12 is the **second sentence**.
`reference/trip-lifecycle.md` § *Archived trips — what the freeze binds* is authoritative here, and it distinguishes
the model's entry classes by the provenance marks each entry carries: an entry carrying no mark
is `first-party` and is re-derived from its own source file, which is exactly the case this
row's reason describes; an entry carrying `[OPERATOR-PROVIDED]` alone is `operator-provided-only`;
an entry carrying both `[OPERATOR-PROVIDED]` and `[THIRD-PARTY]` is `both-marks`. **Neither of
the last two has a source file to be re-derived from**, so for those entries this artifact is not
a projection of an authoritative input — it is the only surviving record of one.

**A rebuild keeps what the operator said in both, and each ends in its own way.** It **keeps** the
needs and desires of the `operator-provided-only` entry, a need until the operator ends it or the
traveller states the same one, and a desire until the operator does or the traveller states one of
their own, on a marked line once a filed form makes the entry `first-party`, and its reply names
each one kept or ended (`reference/adr/ADR-069-a-rebuild-keeps-a-stand-in.md`;
`reference/adr/ADR-049-what-a-rebuild-owes.md` Decision 1, of a unit no input can rebuild); and it
**carries the `both-marks` entry forward verbatim** until that person files, when its needs are kept
on such a line too. `agents/00-enrichment.md` § *Missing or blank profile* states both. So a rebuild
run in place of an erasure would write the name back with the need. The freeze rule holds that
substituting rather than regenerating is the whole of it. **The classification is unchanged**, exactly as `CLAUDE.md` § *Output Versioning*
already says of this same artifact: the exception is per entry rather than per class, and it
qualifies this row's reason without moving its assignment.

**C14 is the second exception, and a narrow one.** In `outputs/satisfaction-metrics.md` the hub's list
*Reasons* says why each choice was made. A line of it is carried forward while the choice it explains
still stands in the plan, because no other file holds the reason. Everything else in C14 is computed
again, and the classification is unchanged (`reference/data-model.md` § *Reasons — why a choice was
made*).

**Legacy spellings — a closed record, not an open instruction.** Two legacy forms existed in the
corpus before this release, and they were **spellings, not additional classes**:

- the **Title-case prose-heading spellings** that `reference/data-model.md` § *Artifact Lifecycle
  Classification* carried — `(a) Accumulate-append-with-dated-sections`, `(b) Rebuilt-each-synthesis`,
  `(c) Versioned` — introduced as prose headings rather than tokens. That lettered enumeration is
  gone: the section now cites this one and states that it does not restate the definitions;
- a **slash-joined variant** of `rebuilt-each-synthesis`, `rebuilt/refreshed`, carried by
  `CLAUDE.md` § *Output Versioning*, `agents/05-hub-planner.md`, `agents/06-validator.md` and
  `reference/data-model.md` in **two casings**, so that a case-sensitive sweep would have missed one
  of them.

**Both were replaced in this release, and no tracked file but this one still carries either.**
Measured across all tracked files, **this document included**: the slash-joined variant stood at
**11** occurrences before this release — `CLAUDE.md` 2, `agents/05-hub-planner.md` 2,
`agents/06-validator.md` 1, `reference/data-model.md` 6, and zero anywhere else — and stands at
**1** now, that one being this section's own quotation of it in the closed record above; it is **0**
in every other tracked file. The lettered prose headings are dissolved. A count taken over a
population that excluded the measuring document would have read **0** and been wrong, which is why
the population is named. **No sweep remains to run, and a reader who takes the paragraph above as an
instruction runs a vacuous one.**

The canonical tokens above are the hyphenated lowercase forms — the form the corpus already used
everywhere for `persist-mutable`. They are recorded here because the compatibility surface reaches
past the repository: an artifact written before the migration, in a user's `trips/` directory
under their data root, may still carry a legacy spelling, and a reader that meets one collapses it
onto the canonical token above rather than treating it as a sixth class.

**Two classes are assigned by the absence of an exception, and the absence is the assignment.**
`CLAUDE.md` § *Output Versioning* states one default — agent outputs accumulate, they do not
overwrite — and then names an exception set of six files. C8 and C9 are in neither the exception set
nor any contrary declaration, so they take the default. C9's writing agent puts it beyond doubt by
instructing in terms that the brief is not to be regenerated; three of the four agents carrying that
same instruction shape are already `accumulate-append`. C4 is the converse case: it is not in
`CLAUDE.md`'s exception set either, but its own writing agent declares it refreshed and holding no
independent state, so the declaration governs and it is `rebuilt-each-synthesis`.

**C17 is the third case, and it is the one the absence rule does not reach.**
`outputs/validation-report.md` is absent from `CLAUDE.md`'s exception set exactly as C8 and C9 are,
and — unlike C4 — its writing agent declares no lifecycle either. Read by absence alone it would
take the accumulating default. It does not, and the ground is substance rather than default: a
validation report is a **findings snapshot against one itinerary**, so a finding carried past the
itinerary it was made against reads as live when it is noise. That is the same property that makes
C14 `rebuilt-each-synthesis`, and C17 is its structural sibling — both are computed from the current
itinerary and, C14's kept reasons apart, hold no independent state of their own. § 1.1's table is
that declaration; this note is why the declaration governs and the absence rule yields. **Absence
assigns only where nothing else declares** — C4 and C17 are the two artifacts where something does,
so they are bounded exceptions to the rule above rather than counter-examples to it, and a reader
who finds the rule applied to C8 and C9 but not to C17 is looking at a stated exception, not an
inconsistency.

---

## 7. Schema Versioning and Tolerant Read

### 7.1 The field

`schema-version: <integer>`, monotonic, **per artifact class**, starting at `1`. Not semver: there is
no external publisher, the only consumers are agents and scripts inside one repo, and an integer
removes the ordering-bug class that dotted versions invite. It also matches the repo's existing
bare-integer artifact versioning on `final-itinerary-v<N>`. Semver stays this repo's **release**
vocabulary; reusing it for artifacts would make a release version and a schema version visually
interchangeable and semantically unrelated.

### 7.2 Tolerant read — one rule, stated once, cited by every reader

> **Tolerant read.** A reader that encounters an artifact whose `schema-version` is:
>
> - **absent** → reads it as **version 0 (pre-migration)** and parses the body exactly as it did
>   before this architecture existed;
> - **lower than the reader's own** → reads the fields that version defined, and treats every later
>   field as **declared-absent** — never as a default value;
> - **higher than the reader's own** → reads the body, reports the artifact as newer-than-reader, and
>   **continues**.
>
> **A reader never fails on a version it does not recognize.**
>
> **The one hard stop: a reader MUST NOT WRITE an artifact whose `schema-version` is higher than its
> own.** It reports and declines.

The write-stop is the load-bearing half. Without it an un-migrated agent silently downgrades a newer
artifact — an irreversible loss under a user's data root, which this repo cannot
reach or repair.

**Every reading agent cites this rule; none restates it.** That is the pattern `reference/data-model.md`
already uses for the presence predicate and the applicable-day set: state it once, cite it
everywhere.

### 7.3 The gate's skip predicate

*Absent version ⇒ version 0* is exactly the validating gate's skip predicate. A gate **skips** an
artifact carrying no `schema-version`, and **fails closed** on one that declares a version and
violates that version's schema. The gate evaluates this rule; it does not invent a second one.

**A schema the gate could not read is not a schema the artifact satisfied.** The predicate above
governs an artifact whose schema was *resolved and read*. Where the gate cannot resolve an artifact's
class to a schema, or resolves it and cannot parse the schema that class names, it has graded
nothing — so it names the artifact and the read that failed, and **fails closed**. It never reports
such an artifact as validated.

The case this is deliberately *not*: a schema that resolves, parses, and declares no field to check.
That artifact is validated against a schema whose declared field set is empty — a real verdict about
a real schema — and it is reported exactly as it is today, silently and at rc 0. *Nothing was
checked* and *there was nothing to check* are different answers, and the gate must never render them
in the same bytes.

### 7.4 Evolution

A schema change that only **adds an optional field** does not bump the version — readers already
treat unknown fields as absent. A change that **adds a required field, removes a field, narrows an
enum, or changes a field's meaning** bumps the version by one, and the change states the migration
for instances at version *n−1*.

### 7.5 The compatibility guarantee

§ 7.2 says what a reader *does*. This says what the engine *promises*, which is the thing a future
schema change is weighed against. A trip that already exists in a user's working directory keeps
reading. The engine guarantees three things and declines to guarantee a fourth.

> 1. **An artifact carrying no `schema-version` stays readable at every future version**, and is
>    never a failure. There is no end-of-support version and no flag day. § 7.2's *absent ⇒ version
>    0* limb is the whole of the mechanism, which is why that limb is not negotiable later.
> 2. **A version bump never removes a reader's ability to read an older instance.** A change that
>    would make an older instance unreadable is not a version bump at all — it is a **new artifact
>    class**, and § 1.1 gains a row for it. This is what keeps § 7.4's bump rule from quietly
>    becoming a break rule.
> 3. **The write-stop is what makes 1 and 2 hold in practice**, and it is stated once at § 7.2. A
>    guarantee that a newer instance survives contact with an older reader is worth exactly as much
>    as that reader's refusal to write it — so the write-stop ships as a **refusal, never a
>    warning**. A warning that is ignored leaves the same destroyed file as no rule at all.
> 4. **Not guaranteed: that an older instance carries every *field* a newer reader knows.** Later
>    fields read as declared-absent, never as a default value (§ 7.2, second limb). A consumer that
>    needs a field its instance predates handles the absence; it does not substitute a default.
>    Guaranteeing otherwise would require rewriting artifacts the engine has no right to rewrite.

**Why this is stated rather than assumed.** The compatibility surface is the operator's data root
(`reference/trip-resolution.md` § *Resolving a trip*), a directory this repository cannot reach, inspect, or repair. A
schema change weighed against this guarantee is reversible; one weighed against nothing is not — the
damage is discovered by a user, in their own working directory, after it is already done.

### 7.6 The upgrade contract

**Most of this requirement is already discharged by § 6, and the residue is smaller than it looks.**
An artifact does not need a migration pass to reach the current version if its own lifecycle
regenerates it. Partitioning the 27 in-model classes by § 6 membership:

| Upgrade burden | Which lifecycle classes | Count | Mechanism |
|---|---|---|---|
| **None — self-upgrading by construction** | `rebuilt-each-synthesis` · `versioned` · `output` | **12** | All three rebuild wholesale from authoritative inputs on the next run, emitting the current version. There is no older instance to migrate, because the next pass does not preserve one. |
| **Writer-upgraded, in place** | `persist-mutable` · `accumulate-append` — **less the five classes named in the two rows below** | **10** | The owning writer upgrades the block on its next write. A `persist-mutable` class is read-then-written by its writer, which populates newly-required fields from the body it just parsed and reports the upgrade. An `accumulate-append` class upgrades its frontmatter block in place on the next append; **body entries are never rewritten**, because rewriting accumulated history to satisfy a schema would destroy the record the lifecycle exists to keep. |
| **Permanently tolerated at version 0** | C3 `travelers/<traveler>.md` · C22 `people/<person>.md` — the two human-authored `persist-mutable` classes | **2** | **Never engine-upgraded. This is a rule, not an omission.** |
| **No emitting writer — the upgrade has nobody to perform it** | C1 `trip-context.md` · C2 `trip-log.md` · C18 `outputs/<slug>.md` | **3** | **A declared gap, not a mechanism.** The writer-upgraded row assigns the upgrade to *the owning writer*; these three have no writer surface that emits their frontmatter block at all, so there is no next write for the upgrade to ride. Stated per class below. |

**12 + 10 + 2 + 3 = 27.** No class is unaccounted for. **C23 joins the second row — writer-upgraded, in
place — and it does not join the third.** It is `persist-mutable` with a real emitting writer: the
creation verb writes its frontmatter block at creation, so there is a next write for an upgrade to
ride. The third row's members are *the two human-authored `persist-mutable` classes*, excepted because
an upgrade pass would **rewrite a person's own words about themselves to satisfy a schema** — an
argument that does not reach a class that holds none. **The third row's
label and membership are unchanged, and so is the fourth.** **C25 and C26 join the second row on
C23's ground:** each is `persist-mutable`, `/trip-record` writes its frontmatter block when it creates
the file, and neither is human-authored, so the third row's argument does not reach them. **C22 lands in the third row, and AC5 puts
it there rather than a preference.** An upgrade pass that rewrote a person record to add a required field
would do the same, in a file **no agent writes a value into** (`reference/schemas/person-record.md`), which is C3's
argument reaching one entity further out. Guarantee 1 discharges the requirement for both: version 0 is
permanently valid, so neither file ever needs upgrading. **C21 lands in the first row and adds nothing to
the residue, and its position is C18's rather than C1's.** It is `rebuilt-each-synthesis`, so on the
first pass that writes one the instance is born at the current version and no older one is preserved
to migrate. **The class was declared and unproduced when this row was written**, exactly as C18 is;
`agents/05-hub-planner.md` gained its producer in the estimating slice, and the row's reasoning is
unchanged by that — the fourth row is for a class whose instances exist and have no emitter, and C21
has no instances at all outside its own witness. Its gap was a producer, not an upgrade, and the
producer is what closed it. **The upgrade is not
free of the operator across
all twenty-seven:** for C18 a hand edit is today the only path to a versioned instance, and for C1 and C2
it is the only path for an instance that predates the surface that now emits each one's block at
creation. The fourth row is where that is stated rather than assumed away.

**Membership is § 6's, not this table's.** This partitions the lifecycle classes by upgrade burden;
**§ 6 governs which artifact class sits in which lifecycle**, and a class that moves between its rows
moves between these with it. The counts above are that assignment totalled, not a second roster —
naming the members again here would give the classification the two homes § 6 exists to prevent. The
two exception rows name their members because an exception is not derivable from a lifecycle: C3 is
excepted on authorship and the three below on the absence of an emitting writer, and neither property
is one § 6 records.

**Why C3 and C22 are never upgraded, and why that still satisfies the requirement.**
`travelers/<traveler>.md` is human-authored Layer 1 — the traveler's own words.
`agents/00-enrichment.md` § *Second Role* states that boundary for the agent that reconciles their
answers: it does not write those files and does not edit a traveler's desires. An upgrade pass that rewrote a person's own file
to add a frontmatter fence would breach the engine's most explicit ownership boundary to satisfy a
convenience. **`people/<person>.md` is the same argument at cross-trip scope, and it is stronger
there** — the person record's own governing rule is that **no agent writes a value into it**, and an
upgrade pass is an agent write. Where C3's boundary is a prompt's stated restraint, C22's is the
class's defining property, so an upgrader would not be overstepping a boundary so much as falsifying
the class. **Guarantee 1 is what discharges the requirement for both:** version 0 is permanently
valid, so neither file ever needs upgrading. That is an answer, not a deferral.

**The three with no emitting writer, and what each is waiting on.** The test is a writer surface — an
agent prompt, a command file or a template — that emits this class's frontmatter block. A class leaves
that row on the commit that gives it one, which makes the row self-clearing rather than a standing
exception. **This is a gap, not an answer**, and that is what separates it from C3 above: C3 is never
upgraded because upgrading it would breach an ownership boundary, while these three are not upgraded
because nothing is positioned to do it.

- **C1 `trip-context.md`** — its `writer` is the `block-owned` sentinel, which § 4.4 states in terms
  *is not a writer id and no tool resolves it to one*. `templates/trip-context.template.md` emits the
  block, so a trip scaffolded after this ships is born at the current version; nothing upgrades an
  instance that predates it. `agents/00-enrichment.md` is the one agent with a write grant on this
  file and its own prompt bars the upgrade — *a block you do not own, you do not upgrade* — because
  the `[ENRICH]` contract is field-scoped and is not a licence to touch the fence. **That bar is
  correct and is not the gap**; the gap is that no other writer holds the block.
- **C2 `trip-log.md`** — no template, and `/trip-record log`, its declared writer, emits no block.
  `/trip-new` **does** emit the fence, at scaffold and into that member only, so a trip created
  after that ships is born at the current version and the gap **ages out** rather than reproducing
  on every new trip. What keeps C2 in this row is what keeps C1 in it: the scaffold writes the block
  once, at creation, and no writer of a log that already exists emits one — so an instance predating
  the scaffold has no next write for an upgrade to ride.
- **C18 `outputs/<slug>.md`** — the targeted-research class is named on no writer surface at all,
  and for this class that is more than a missing emitter: **no surface produces an instance of it
  either.** The one targeted-research verb dispatches a spoke to append to the one file that
  spoke's `researched` class names, and each spoke's own `## Output Format` names that same file —
  so nothing in the engine opens a new slug file to carry a topic. **C18 is therefore a
  selector-reachable class with no producer**, which is a different position from C1's and C2's and
  is stated as such in `reference/schemas/targeted-research.md` → "Reachability", its own home. What
  follows for this row is that the gap neither ages out nor reproduces: it is dormant, and it goes
  live on the commit that gives the class a producer — which is the same commit that would have to
  give it an emitter.

**Guarantee 1 is what keeps all three readable in the meantime**, exactly as it does for C3: an
artifact carrying no `schema-version` is read as version 0 and stays valid forever, and the gate skips
it (§ 7.3). The cost is not a broken read — it is that a class carrying no version cannot be graded
against its schema, so its shape stays declared and unenforced until a writer emits the block.

**No new command verb, and no migration script.** The upgrade is a property of each writer's
existing write, not a separate operation an operator invokes. A verb would add a surface to the
command taxonomy — and its guard — for work the writer-upgraded classes' writers already do on their
next run. **That holds for the three classes above too, and it is what makes them repairable rather
than deferred:** each needs its existing writer to emit the block it already declares, not a new
surface for an operator to invoke.

### 7.7 The citation-anchor register

`ADR-009` Decision 6.3 states the obligation structurally: it binds **every agent prompt that reads
any versioned artifact**, and the citation site is *that prompt's input declaration where it has
one, and its equivalent where it does not*. This register is that statement made executable — it
names the site per prompt, so the obligation can be discharged and audited rather than interpreted.

**The uniform thing is a role, not a heading.** Nine prompts realize *declare what I read* as a
heading; one realizes it as a named role. Measured across the ten prompts, the partition is
`## Input` **8**, `## Inputs` **1**, neither **1** — so a rule keyed to the exact string `## Input`
would be unexecutable in two of ten, and it is not the corpus's convention in any case: of the
existing `reference/data-model.md` citations across these prompts, most sit outside `## Input`
altogether. **The anchor is the prompt's own read-declaration site**, enumerated here:

| # | Agent prompt | Read-declaration site | Note |
|---|---|---|---|
| 1 | `agents/00-enrichment.md` | `## Second Role — Reader / Reconciler of the Per-Traveler Model` | Carries no input heading at any spelling. This role declares both its reads **and** its write, which is the better fit — the rule's load-bearing half is a write-stop. |
| 2 | `agents/01-activities.md` | `## Input` | |
| 3 | `agents/02-food.md` | `## Input` | |
| 4 | `agents/03-scheduling.md` | `## Input` | |
| 5 | `agents/04-transport.md` | `## Input` | |
| 6 | `agents/05-hub-planner.md` | `## Input` | |
| 7 | `agents/06-validator.md` | `## Input` | |
| 8 | `agents/07-nightlife.md` | `## Input` | |
| 9 | `agents/destination-ideation.md` | `## Inputs` | **Plural. Cite in place; do not rename the heading.** The citation reads identically under either spelling, so a rename buys nothing — and agent section headings *are* cited by name elsewhere in the corpus, so a rename is not free either. |
| 10 | `agents/08-documents.md` | `## Input` | |

**The citation form is the corpus's own**, not one invented here: a backticked path, an arrow, and
the section name in quotes — `` `reference/data-architecture.md` → "Tolerant read" `` — which is the
shape every existing reference-corpus citation in these prompts already uses. **A citation authored
against this register never carries a line number.** Line-anchored citations into the agent prompts
are the debt this release is retiring; a new one would add to it.

**What checks this form, and what does not — stated so a green is not read as coverage it does not
give.** The form carries no inline-link syntax — no square-bracketed text immediately followed by a
parenthesised path — so the repository's link-integrity job, `.github/workflows/security.yml` job
*Markdown link integrity (markdown-link-check)*, whose scope is that syntax and which requires each
one to *"resolve to a file that exists"*, has **an empty population over any document written in
this form.** Its green over such a document is therefore **vacuous, not passing**: it reports that
zero links were broken, which is a measurement of zero links, and it says nothing whatever about
whether these citations resolve. **Nothing in the repository resolves a `` `path` → "Section" ``
citation today.** A moved path, or a heading renamed against the table above, is caught by a reader
opening the file and by no gate.

**That is the accepted cost of the form, and the alternative is worse rather than merely
different.** A line anchor is *checkable and wrong* — the failure the first amendment of `ADR-009`
recorded across five tokens in one file — and converting these citations to inline links would
close the gap only for the ones converted, leaving a corpus in which two citation forms sit side by
side and a reader cannot tell which of them any gate stands behind. **One unchecked form applied
uniformly is more honest than a checked form and an unchecked form that look alike.** What closes
this properly is a resolver over the form itself — a check that reads the backticked path, requires
it to exist, and requires the quoted section name to be a heading of it. That is a gate, not a
prose change, and it is named here so the boundary is a declared gap rather than an unnoticed one.

**A prompt cites; it never restates.** A tenth agent added later declares its site in this table and
carries the citation — which is the reason the register is a closed table here rather than a
convention each new prompt rediscovers.

**This table names headings, so renaming one is an edit to this table.** That is the maintenance
cost the register accepts, deliberately and in exchange for the obligation being auditable at all:
a heading name is a far more stable anchor than a line number, and — unlike a line number — a stale
one is visible to any reader who opens the prompt. It is not free, and it is stated so that a later
rename repairs the register rather than silently orphaning a row.

---

## 8. Contracts, Granularity and Enforcement

Five known contract defects each name a model element that would prevent them. **Four are declared
gaps; the fifth shipped only in part, and this section declares both rather than continuing to
assert them.** The `Shipped?` column is the reconciliation — it was written against a tree in which
`reference/schemas/` held no files, and the per-class schemas that arrived later implement part of
one row of it. **The column is graded against the corpus, never against the intentions of the
release that wrote it**: a row reads `Yes` only where every class its model element binds carries
the element, and a row whose element reached some of those classes and not others reads `Partial`
with the shortfall named.

| Defect class | Model element that prevents it | Shipped? |
|---|---|---|
| A predicate two consumers read oppositely on a partial day | **`granularity:` as a declared property of every predicate and every factor** (`day` \| `time-block` \| `instant`), with **every predicate total over its declared domain.** The known mismatch — a time-block-granular constraint factor against a day-granular presence factor — would become a *declared, visible* mismatch rather than an implicit one. | **No — declared gap.** No schema carries a `granularity:` field, and totality is asserted nowhere. **That known mismatch is no longer implicit**, and this cell said it was: `reference/data-model.md` now declares the presence predicate day-granular at its own definition and sends time-block scope to the obligation's own factor. What is still absent is the general property — the mismatch is settled in prose at one predicate, not carried by the model for every predicate and factor, so the next pair to disagree gets no such sentence for free. |
| An agent that cannot read a signal another agent publishes | **`reads:` and `writes:` declared per agent, and `readers:` per artifact class — a closed set, with the two required to agree.** A signal published on a channel no consumer opens would become a *detectable* contract violation rather than a silent one. | **No — declared gap.** No schema carries `readers:`, and no agent prompt carries a machine-readable `reads:` / `writes:` declaration. A prompt's read-declaration *site* is registered in § 7.7, but that register names where a citation goes, not what an agent reads. |
| Suppliers blind to a field added upstream | **The propagation rule.** Adding a field to an artifact would oblige updating every agent in that artifact's declared `readers:` set, **derivable from the model rather than remembered.** | **No — declared gap, and it follows the row above.** The propagation rule is defined over the `readers:` set, so it cannot ship before that set does. |
| A subject with no source having no field-label surface | **§ 4.5 rule 3 — the degenerate case is part of every schema**, plus § 4.3, so shared vocabulary is single-sourced and two writers cannot describe the same distinction two ways. | **Partial — and the shortfall is C12, the class rule 3 itself names.** The schemas that declare a degenerate case and cite § 4.5 rule 3 are the research classes (`venue: unminted`), C8 (`day: undated`) and C9 (the no-source stream) — each stated as a declared absence rather than a default value. `reference/schemas/traveler-model.md` declares none and carries no body-shape rationale at all, and `PROFILE MISSING` appears nowhere under `reference/schemas/`. The field-label surface for that entry shipped in `agents/00-enrichment.md` instead, as the `Trip-level facets` block of its profile-less branch — so the *behaviour* holds and the *schema declaration* rule 3 requires does not. C18 declares none either. |
| A stated cap with no validator that audits it | **`enforced-by:` as a required property of every declared rule and every numeric cap** in the model. A rule with no enforcement point would be surfaced at authoring time instead of discovered by a later census. | **No — declared gap, and the sharpest one**, because this row states the rule the other three fail: *a rule with no enforcement point is a declared gap*. No schema carries `enforced-by:`; the caps this document states are audited by the guard suites where they are audited at all, and that correspondence is not declared anywhere a reader can query. |

**The four gaps are declared, not deferred silently — and declaring them is what this section's own
last row requires.** They are properties a later slice may add to the schema grammar; until it does,
nothing in `reference/schemas/` asserts them, and a reader grading a class against this section
grades it against the one row that shipped, **for the classes that row names.**

**The seam those four name is not closed here, and that is a decision rather than an omission.** A
schema-grammar addition that made any of them a required field would bump the version under § 7.4
and owe a migration for instances at version *n−1* — and § 7.5 records that those instances sit on
a compatibility surface — the operator's data root — which this repository cannot reach, inspect or
repair. Weighing that change needs its own evidence; it is not a rider on a correction to this
table. Closing it is assigned to no work item and has no owner; one is warranted when something
needs an element this table marks as a gap — for instance a consumer that needs `readers:`, or a
cap that needs `enforced-by:` — and until then the declaration above is the whole of the position.

---

## 9. Per-Artifact Gap Analysis

**The pre-migration baseline**, measured against the target state fixed above. **Every in-model
class had the same delta on the first four dimensions** — no artifact carried frontmatter, a schema
version, a declared provenance field, or a declared publishability class — so those are stated once
here rather than repeated twenty times.

**This release closed that universal delta.** The migrated artifacts carry all four, and
`examples/data-architecture-demo/` is the worked instance. The table below is retained as the record
of what the migration had to do; it is not a description of the tree today.

**Universal pre-migration state (all of C1–C19):**

| Dimension | Current | Target | Delta |
|---|---|---|---|
| Frontmatter | **None.** No engine artifact opens with a `---` fence. The only frontmatter in the repo belongs to the command files, whose schema is upstream-owned. | § 4.4 universal frontmatter | Prepend the fence; move nothing. |
| `schema-version` | **None.** No version field of any spelling exists in the corpus. | `schema-version: 1` | Greenfield — nothing to collide with. |
| `provenance` declaration | **None as a field.** Provenance exists only as four inline bracket marks on individual values. | § 4.4 `provenance:` | Add the declaration; **retain** the marks; assert correspondence. |
| `publish` class | **None as a field.** Publishability is inferable only from prose in the site-layout spec and from two literals in the publish guard. | § 5.1 `publish:` | Add the field as the machine-readable projection of the spec section. |

**Per-class deltas on identity and lifecycle** — the dimensions where classes differ. **The
`Lifecycle` column is § 6's assignment projected as a delta, not a second roster** — § 6 governs
which class sits in which lifecycle, and a class that moves between its rows moves here with it.
That is the same disclaimer § 7.6 carries, stated here because this column is the third place in
this document the assignment appears.

| C | Identity: current → target | Lifecycle: current → target |
|---|---|---|
| 1 | Trip slug is the directory name → unchanged, now declared | Undeclared → `persist-mutable` (**new declaration**) |
| 2 | No key → none needed (§ 1.4) | Undeclared → `accumulate-append` (**new declaration**) |
| 3 | Filename + heading, no stated correspondence → **normalized traveler key with a stated reverse correspondence and a reserved-key list** | Undeclared → `persist-mutable` (**new declaration**) |
| 4 | No key → Destination candidate keyed by name | Declared by its agent as refreshed → `rebuilt-each-synthesis` (token assigned) |
| 5–7 | Entries keyed by a **file-scoped ordinal**, unstable under append → **`ven-<token>`**, hub-minted; explicit entry marker | Default-rule accumulate → `accumulate-append` (token assigned) |
| 8 | No entity key at all → explicit entry marker carrying the key | **Undeclared** → `accumulate-append` (**new declaration**, by the absence of an exception) |
| 9 | No entity key at all → explicit entry marker carrying the key | **Undeclared** → `accumulate-append` (**new declaration**, on its agent's own do-not-regenerate instruction) |
| 10 | Venue by display name, divergent across artifacts → `ven-<token>` as a declared key column | Declared rebuilt in prose → `rebuilt-each-synthesis` (token assigned) |
| 11 | Venue by display name → `ven-<token>` as a declared key column | Declared rebuilt in prose → `rebuilt-each-synthesis` (token assigned) |
| 12 | `## <Name>` heading, normalization only in shell → the same normalization, stated as the model's rule | Declared → `rebuilt-each-synthesis` (spelling canonicalized) |
| 13 | **`Event ID` column already correct** → unchanged; it is the precedent the rule reproduces | Declared → `persist-mutable` (already the canonical token) |
| 14 | No key → Metric keyed by dimension name | Declared → `rebuilt-each-synthesis` (spelling canonicalized) |
| 15–16 | Events by display title → `evt-<token>`; venues by `ven-<token>` | Declared → `versioned` (token assigned) |
| 17 | Findings unkeyed → Finding, surrogate | **Undeclared anywhere** → `rebuilt-each-synthesis` (**new declaration**) |
| 18 | Same as C5–C7 | Not previously named as a class → `accumulate-append` |
| 19 | N/A — a render | Not previously named as a class → `output` (**new class token**) |
| 20 | n/a — post-migration class | n/a — declared `accumulate-append` at creation |
| 21 | n/a — post-migration class | n/a — declared `rebuilt-each-synthesis` at creation |
| 22 | n/a — post-migration class | n/a — declared `persist-mutable` at creation |
| 23 | n/a — post-migration class | n/a — declared `persist-mutable` at creation |
| 24 | n/a — post-migration class | n/a — declared `rebuilt-each-synthesis` at creation |
| 25 | n/a — post-migration class | n/a — declared `persist-mutable` at creation |
| 26 | n/a — post-migration class | n/a — declared `persist-mutable` at creation |
| 27 | n/a — post-migration class | n/a — declared `rebuilt-each-synthesis` at creation |

**Out-of-model classes C28–C33** carry no target state by construction; their delta is the explicit
disposition in § 1.2, which is what makes them non-silent.

---

## 10. Migration Sequence

The order is fixed by two constraints, and both are hard.

1. **The version contract lands before any artifact is migrated.** § 7's tolerant read — and
   specifically its write-stop — is what keeps a partially-migrated working directory readable. A
   migration that landed first would put artifacts into the field that un-migrated agents could
   silently downgrade, under an operator's data root this repo cannot reach.
2. **The worked example is a byte-identical regression witness and is not edited in place.** Every
   file under `examples/tokyo-2026/` is pinned by content address in the freeze declaration below,
   and `scripts/test-artifact-schema.sh` group **FW** asserts each one byte-for-byte on every push —
   the comparison is `git hash-object`'s, so byte-identity is literally what is compared. The pinned
   set is checked against the tracked set **in both directions**, so a file added under the witness
   or deleted from it fails as loudly as a file whose bytes moved. Migration adds *new* fixtures that
   instantiate the schema; it does not rewrite the witness.

   **What that assertion does not reach, stated so the freeze is not read as more than it is.** It
   is a statement about *content identity*, not about *conformance*: none of these files carries a
   `schema-version`, so the validating gate selects them and then **skips** them under § 7.2's
   tolerant read, exactly as it does every other version-0 artifact. The witness is frozen and
   unvalidated, and those are two different properties — freezing it is what makes it a regression
   witness, and migrating it is what would make it a conformance one. This constraint deliberately
   chooses the first.

#### The freeze declaration

**This fence is the machine-readable form of constraint 2, and it is the single home of the
freeze.** `scripts/test-artifact-schema.sh` group **FW** reads it, recomputes each file's content
hash from the working tree, and compares — so the freeze is asserted on every push rather than
held only as a review constraint. It is the same declaration-in-the-corpus mechanism § 5.6 uses
for the non-publishable class: the document declares, the script reads, and neither holds a copy
of the other's answer.

The digest is `git hash-object`'s — git's own content address, so the comparison is byte-for-byte
by construction and needs no external hashing tool, no network, and no second commit to diff
against. **A path set mismatch fails in both directions:** a file added under the witness, or one
deleted from it, fails as loudly as a file whose bytes moved.

```frozen-witness-digest
# blob-sha1                                  path
4d21d3f1ed0243926708c9e0c6db0cc0252efc8e  examples/tokyo-2026/README.md
4e8ca528f8d42b2772a862ca1fe2f0fe9ac6e7be  examples/tokyo-2026/trip-context.md
31ccf68d0ae6ae0fc59fefae90b3568df6d641b3  examples/tokyo-2026/trip-log.md
c060dbd10e190ae95cd2cfbf7357d4a58e88e60d  examples/tokyo-2026/outputs/casual-dining-family.md
edb650563899d0e3f0719bb284174d70e5bee063  examples/tokyo-2026/outputs/final-itinerary.md
b22d10458c35ad2e12dbd1dc068ec20444b28424  examples/tokyo-2026/outputs/food-list.md
b0763fc90e320a678912f5a89d5d33a0a0740242  examples/tokyo-2026/outputs/links-reference.md
4221c899f6729c6e712bffec1d4bb00f772fcf52  examples/tokyo-2026/outputs/scheduling-framework.md
e671aa24effdb9f3e8e1791b9d2edc70447b847f  examples/tokyo-2026/outputs/transport-brief.md
d658872d50bf7b50d60192871dc8465dbd948f14  examples/tokyo-2026/outputs/activities-list.md
```

Two columns, both required, whitespace-separated. A line whose first non-blank character is `#`
is a comment and is ignored; a blank line is ignored.

**What to do when the witness legitimately has to change.** The freeze is a review constraint,
not a prohibition — it exists so that a change is *deliberate and visible*, never so that it is
impossible. Edit the file and update its row here **in the same commit**. The diff then carries
both halves side by side, which is the whole point: a reviewer sees the content change and the
re-pin together, and a content change arriving *without* its re-pin turns the branch red. Do not
regenerate the whole fence to make a red go away — re-pin only the rows you meant to change, or
the assertion stops being a freeze and becomes a rubber stamp.

Within those bounds: the schema definitions and the validating gate precede the per-class migrations;
the publish-guard re-key precedes or accompanies the classes whose publishability it reads; and the
fixture work lands last, because a fixture can only witness a schema that already exists. **Eight
in-model classes had no in-repo instance at all** when this order was set, so the fixture step is
what gives them their first witness — and a fixture that instantiates an `accumulate-append` class
should carry at least two dated sections, or that lifecycle stays declared and unwitnessed.

**That step has landed, and the two-dated-section criterion is met by two instances of six.**
Measured across the six tracked instances declaring `lifecycle: accumulate-append`, all of them in
`examples/data-architecture-demo/`: `trip-log.md` and `outputs/activities-list.md` carry two dated
sections each, and the other four — `outputs/nightlife-list.md`, `outputs/rooftop-sunset-bars.md`,
`outputs/scheduling-framework.md` and `outputs/transport-brief.md` — carry one each. In the
criterion's own terms those four leave the lifecycle **declared and unwitnessed**: their frontmatter
is witnessed, their accumulation is not. `examples/data-architecture-demo/README.md` § *Depth* holds
the live count and is the authority if the fixture deepens again — this paragraph cites it rather
than keeping a second copy of the number, because the first copy of it went stale inside this
release when the fixture gained its second witness. Whether to deepen the fixture is an open decision and is
not taken here.

**The grading basis that step settles is read from one place.** Which classes hold a tracked
witness, which do not, and why each one that does not never will, is declared per class in
`reference/schemas/*.md` and reported by the gate on every run as its `CV:` coverage line; the two
standing exceptions are named, with their reasons stated as durable properties, in
`reference/schemas/README.md` § *Coverage*. It is not restated here — a second copy of a coverage
answer is a second home for it, which § 4.3 forbids. **What that home settles for a reader grading a
migration:** a class whose instances are per-trip files under the `trips/` tree of an operator's
data root can be migrated only at its **emitter** — the agent prompt that writes it, and the schema
that declares its shape — so a class carrying no witness is graded there and never against a
repository artifact. That is a statement about where a class can exist, not a relaxation of any
criterion.

#### The count-assertion declaration

**A second declaring fence, on the same mechanism as the freeze above and for a different
property.** `reference/adr/ADR-013-count-assertion-basis.md` ratifies the authoring convention
this fence pins: a count asserted about a countable population carries a re-derivable basis —
an anchored measurement, a derived-and-asserted region, a reconciled rule written out inline,
or a population several homes agree on. A count in none of those forms is a defect, because
nobody who doubts it can check it without redoing the measurement.

The residual — every count assertion the corpus carried when that convention became enforced —
is **declared here per path** rather than forgiven. `scripts/test-corpus-hygiene.sh` group **C**
reads this fence, re-derives the observed population from the tracked markdown tree, and
compares. **The comparison runs in both directions, and that is what makes this a pin rather
than an allowlist:** a path whose observed population rises above its row fails, a path that
falls below its row without the row being updated fails, an undeclared path carrying an
assertion fails, and a row naming a path that no longer exists fails. An allowlist entry
blinds a document permanently; this catches the *next* assertion in a document that already
has one, which is where the defect this fence exists for actually recurred.

Two columns, both required, whitespace-separated — the same shape as the freeze declaration
above. A line whose first non-blank character is `#` is a comment; a blank line is ignored.
The left column is the number of sites observed in the file named on the right, and a file
with no site carries no row.

<!-- count-assertion-basis: this fence is DATA, and the numerals in it are the declared
     population itself rather than assertions about one. It is fenced, so the detector that
     reads it does not also scan it. -->

```count-assertion-digest
# sites  path
42      CHANGELOG.md
2       CLAUDE.md
1       README.md
1       SECURITY.md
3       agents/00-enrichment.md
5       agents/01-activities.md
1       agents/03-scheduling.md
6       agents/05-hub-planner.md
4       agents/06-validator.md
2       agents/07-nightlife.md
1       agents/destination-ideation.md
1       examples/archived-trip-demo/README.md
3       examples/archived-trip-demo/outputs/traveler-model.md
1       examples/archived-trip-demo/travelers/dana.md
2       examples/archived-trip-demo/travelers/per-4f1c.md
2       examples/archived-trip-demo/trip-context.md
11      examples/data-architecture-demo/README.md
5       examples/data-architecture-demo/outputs/activities-list.md
2       examples/data-architecture-demo/outputs/change-summary.md
2       examples/data-architecture-demo/outputs/cost-estimate.md
2       examples/data-architecture-demo/outputs/event-status.md
3       examples/data-architecture-demo/outputs/final-itinerary.md
1       examples/data-architecture-demo/outputs/links-reference.md
1       examples/data-architecture-demo/outputs/nightlife-list.md
1       examples/data-architecture-demo/outputs/rooftop-sunset-bars.md
2       examples/data-architecture-demo/outputs/satisfaction-metrics.md
1       examples/data-architecture-demo/outputs/scheduling-framework.md
1       examples/data-architecture-demo/outputs/transport-brief.md
2       examples/data-architecture-demo/outputs/traveler-model.md
7       examples/data-architecture-demo/outputs/validation-report.md
1       examples/data-architecture-demo/outputs/venue-matrix.md
1       examples/data-architecture-demo/travelers/alex.md
7       examples/evening-boundary-demo/README.md
1       examples/evening-boundary-demo/outputs/activities-list.md
1       examples/evening-boundary-demo/outputs/food-list.md
1       examples/ideation-demo/traveler-leanings.md
4       examples/people-library-demo/README.md
4       examples/people-library-demo/people/psn-3c7e.md
6       examples/people-library-demo/travelers/noor.md
1       examples/single-origin-demo/README.md
1       examples/single-origin-demo/trip-context.md
2       examples/three-stay-demo/outputs/final-itinerary.md
13      examples/three-stay-demo/outputs/validation-report.md
3       examples/tokyo-2026/outputs/activities-list.md
1       examples/tokyo-2026/outputs/final-itinerary.md
1       people/README.md
2       reference/adr/ADR-006-third-party-data-capture.md
6       reference/adr/ADR-007-command-entry-point.md
20      reference/adr/ADR-008-publish-content-guard.md
37      reference/adr/ADR-009-data-architecture.md
12      reference/adr/ADR-011-per-traveler-cost-estimation.md
30      reference/adr/ADR-012-people-library.md
1       reference/command-reference.md
19      reference/data-architecture.md
10      reference/data-model.md
1       reference/replan-protocol.md
1       reference/schemas/README.md
1       reference/schemas/cost-estimate.md
2       reference/schemas/food-list.md
1       reference/schemas/scheduling-framework.md
1       reference/schemas/travel-site.md
1       reference/schemas/trip-context.md
1       reference/site-layout-spec.md
4       reference/trip-resolution.md
4       skills/trip-decommission/SKILL.md
8       skills/trip-new/SKILL.md
15      skills/trip-record/SKILL.md
6       skills/trip/SKILL.md
1       templates/person-intake.template.md
1       templates/traveler-intake.template.md
1       trips/README.md
```

**What to do when this fence legitimately has to change.** Exactly what the freeze declaration
above says, and for the same reason. If you add a count assertion deliberately, or remove one,
update that path's row **in the same commit** — the diff then carries the edit and the re-pin
side by side, and a reviewer sees the decision rather than inferring it. Prefer giving the
count a basis over declaring it: a row here records that a sentence cannot be re-derived, which
is a cost the document keeps paying. **Do not regenerate the whole fence to make a red go
away.** Re-pin only the rows you meant to change, or the assertion stops being a pin and
becomes a rubber stamp. The suite can emit a fresh census to compare against, and that is a
diagnostic rather than a repair.

#### The enumeration register

**A third declaring fence, on the same mechanism as the freeze and the count-assertion
declaration above, and for a different property.**
`reference/adr/ADR-047-rules-over-an-enumeration.md` decides the rule this fence serves, and
`CLAUDE.md` § *Rules over an enumeration* states it: a rule over an enumeration has an owner,
and another file that must repeat the members names that owner. A repeat registered here is
held to its owner.

**What the suite holds.** `scripts/test-corpus-hygiene.sh` reads this fence and, for each
`id`, reads the members off the owner and off every site and compares the sets. **The
comparison runs in both directions:** a site that lacks a member its owner names fails, and a
site that names a member its owner does not fails. **A repeat that carries no row fails as
well.** In an engine file with no row for an `id`, a paragraph that writes more than one of
that `id`'s members as code spans is read as an unregistered repeat of it; a paragraph is a
run of non-blank lines outside a fenced block, so a whole table, or a list with no blank line
in it, is a single paragraph. **That reading is of tokens, not of meaning.** Where the
paragraph does repeat the enumeration, the remedy is a `site` row in the same commit, or
wording that does not repeat the members; taking the code spans off is not one, because the
repeat then stands unseen. Where the paragraph belongs to another enumeration that shares the
tokens, neither remedy fits, and what is reconsidered is that paragraph's tokens or the
registration. A row removed while its repeat stands turns that red too. Where a repeat is
neither registered nor caught by that reading, nothing holds it.

**When the instrument is broken.** Anything that stops a reading is a failure of the
instrument: it is reported as that, it withholds every comparison for its `id`, and it never
passes. It withholds none for another `id`: the others are read and graded on the same run,
which fails all the same. A failure that belongs to no `id` — the fence absent or empty, or a
row whose `id` cannot be read — withholds every verdict. The test is whether the members could
be read, not whether the cause appears here. A row short of a field, an `id` without exactly
one owner or without a site, a site row that copies its owner row, a path that is not a tracked
markdown file, an anchor not found exactly once, a `lead` anchor with no list before the next
heading and a reading that yields no member are examples.

**The rows hold no member.** A row names where a reading is, never what it reads. Adding a
member is an edit at the owner and at each site, and the fence does not change.

Each row is `id | role | path | kind | anchor`. `role` is `owner` or `site`, and an `id` is
its owner row and at least one site row. `kind` says how the members are read, and each kind
reads code spans and nothing else: `lead` reads the first code span in the bold lead-in of
each item of the first list that follows the anchor before the next heading; `list` reads the
code spans inside the bracketed group, round or square, that opens directly after the anchor.
The anchor is everything after the fourth separator — a literal found exactly once in `path`,
with a run of whitespace matched as a single space. A line whose first non-blank character is
`#` is a comment; a blank line is ignored.

```enumeration-register
# id | role | path | kind | anchor
nightlife-verdicts | owner | agents/06-validator.md | lead | **The ladder.**
nightlife-verdicts | site  | agents/06-validator.md | list | - **Verdicts:**
occasion-members   | owner | agents/06-validator.md | list | A natural occasion falls on that night
occasion-members   | site  | agents/05-hub-planner.md | list | natural occasion does
occasion-members   | site  | agents/07-nightlife.md | list | a natural occasion falls on some night of the trip
occasion-members   | site  | agents/07-nightlife.md | lead | Resolve each member from its own source
occasion-members   | site  | CLAUDE.md | list | a natural occasion would apply to
freshness-verdicts | owner | skills/trip/SKILL.md | lead | each naming the relation and its verdict:
freshness-verdicts | site  | reference/channel-and-engagement-model.md | list | Staleness takes its verdicts from that family
freshness-verdicts | site  | skills/trip-record/SKILL.md | lead | The observation is of order, never of time, and it is the shipped one
```

**What the unregistered-repeat reading passes over.** It reads engine files, in the sense
`CLAUDE.md` § *Editing an engine file* gives the term. A record keeps what it said and a
worked example is a specimen, so neither is held to an owner that changes after it was
written. Which files those are is stated once, in `scripts/test-corpus-hygiene.sh`: one
function there says what a reading of engine prose passes over, the suite's owned-rule class
and this reading both take it, and this document holds no copy of the paths.

**What a green check establishes here, and what it does not.** The suite grades the rows of
the register and the unregistered repeats it can read, and nothing else; on this subject a
green suite is not evidence of absence. This list is the one statement of what it cannot
see, and the suite's banner, its workflow and the charter cite it.

- **That a sentence is a rule over an enumeration at all,** and whether members a rule
  already names can both hold. The first is a reading of prose and the second a reading of
  meaning; no check reaches either.
- **An enumeration nobody registered.** With no owner row there is no member set to look for.
- **A member written where no reading looks:** in prose and not as a code span, in a code
  span delimited by doubled backticks, in a code span outside the group or list its row
  points at, or — for the unregistered-repeat reading — inside a fenced block.
- **Which list a `lead` row meant.** It reads the first list after its anchor before the next
  heading, however many paragraphs stand between, so a list placed ahead of the one meant is
  the one read. A heading is a line that opens with `#` marks; an underlined heading, or one
  inside a block quote, does not bound the search.
- **What a member means, and its rank.** A site that uses an owner's token for something else
  agrees, and so does an owner or a site whose members stand in another order.
- **A further repeat inside a file that already carries a row for that `id`,** a repeat of
  one member alone, and a repeat whose members sit in separate paragraphs.
- **A repeat in a file that reading passes over,** and anything that is not tracked markdown.
  The partition is by path and not by kind: every file under the records directory is passed
  over, its index among them, and a file elsewhere is read whatever it is.
- **This document as a site.** A row cannot name the document the fence stands in: the row's
  own anchor, written in the fence, is a second occurrence of it there.

**A decision record as a site.** Where a record first stated an enumeration that an
instructing surface now owns, the record stays as decided and carries no row:
`reference/adr/ADR-001-nightlife-agent.md` § 3 names the occasion members in their earlier
words. Where a record repeats an enumeration an instructing surface already owned, a `site`
row for it is admitted, at a cost its author weighs first: when the owner gains or loses a
member that row turns red, and a record cannot follow its owner without a new decision.

**When this fence changes.** Add a row in the commit that makes a file repeat a registered
enumeration, and an `id` — its owner row and a site row — when a rule's repeats are worth
holding; remove a row with the repeat it names. A row is never added or removed to make a red
go away.

---

## 11. What This Document Does Not Define

Following the precedent set by `reference/data-model.md` § *What This Document Does Not Define*, which is why
that document has held up.

- **No metric formulas, scoring, weighting, ranking or optimization.** This document inherits that
  boundary from `reference/data-model.md` and does not relax it.
- **No control flow.** Who runs when, and in what order, belongs to the control-flow contract. This
  is the data contract.
- **`skills/*/SKILL.md` frontmatter is out of scope and out of the gate's selection set.** Those
  files carry an **upstream schema** this repo does not own and cannot change. The artifact schema
  set does not claim them, and the validating gate does not check them.
- **`templates/*.template.md` are out of the gate's selection set too.** § 1.3 already disposes of
  them as **emitters, not instances**, and binds the schema to a template's *rendered output* rather
  than to the template file. The gate therefore adjudicates the instance a template seeds and never
  the emitter. This is stated because the exclusion is otherwise only inferable: a selector written
  from § 1.1 alone picks up two files the artifact model has already declared out of scope, and it
  picks them up at the one moment they declare a version and no schema for their class exists yet.
- **No prose validation.** The schema constrains frontmatter and declared entry markers. It never
  constrains narrative body content.
- **No change to the `Applies to` link syntax, the Event ID format, the four event statuses, or the
  presence predicate's semantics.** Existing precedents are preserved; only their *declaration*
  moves into frontmatter.
- **Not the publish path's completeness.** Paraphrase remains out of reach (§ 5.5).
- **No migration.** This document specifies; the migration slices migrate.
- **Out-of-model classes C28–C33** are named and excluded, not modelled.

---

## 12. Decisions Handed to the ADR

This document is authoritative for the **model**; the engine-wide data-architecture ADR (`ADR-009`,
in `reference/adr/`) is authoritative for the **decisions**. Where they overlap they must agree: the
ADR wins on the decision, this document wins on the shape.

| Decision | Recorded where |
|---|---|
| **Document topology** — a new engine-wide document above a narrowed-in-place `reference/data-model.md` | § *What This Document Governs*; the alternative was rejected because engine-wide scope necessarily rewrites `reference/data-model.md`'s scope declaration, which shifts line anchors cited from three other files |
| **Identity rule** — origin-of-identity × natural-candidate stability | § 3 |
| **Frontmatter/body boundary** — the three-question test | § 4.2 |
| **Publishability** — artifact class **and** field classification, composing by **union** | § 5 |
| **Schema versioning** — monotonic integer plus one stated tolerant-read rule carrying a write-stop | § 7 |
| **Provenance** — a frontmatter-declared closed enum beside retained inline marks; the `provenance:` key narrowed to its own artifact scope, with `researched` and `recorded` as its added members | § 4.4 |

**No item remains open here, and the one that stood is discharged.** It asked for a decision on
several line-number citations into `reference/data-model.md` held by an Accepted ADR: pin them as
historical provenance, or amend them to anchor form. The second was taken through the governed path,
and the corpus now carries **no** line-number citation into that file in any direction — every
reference is section-anchor form. The entry is kept rather than deleted because it records a
decision that was made, and because it is a worked instance of this release's most persistent
defect: a statement true when written, left standing after the work it describes was finished.
