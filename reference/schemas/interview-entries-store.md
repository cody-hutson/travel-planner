# Artifact schema — C26 `people/.<person>.interviews`

A person's file of interview entries in the people store — the record C25 keeps on a trip, kept beside a durable person record instead. It is the **third class in the model that is not per-trip**, and its real store lives under the operator's data root, so the tracked witness under `examples/` is the only instance this gate can reach. `reference/adr/ADR-046-interview-rating-and-engagement-record.md` D4 is authoritative for the decisions behind it, and `reference/schemas/interview-entries-trip.md` (C25) carries every rationale this file does not repeat.

The fenced block below is the machine-readable half; `scripts/validate-artifacts.sh` reads it and holds no copy of it. Everything outside the fence is rationale.

```artifact-schema
class-id: C26
artifact: people/.<person>.interviews
schema-version: 1
path-pattern: people/.*.interviews
path-pattern: examples/*/people/.*.interviews
witness: examples/people-library-demo/people/.psn-3c7e.interviews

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

- **The body, `generated`, `provenance` and `writer` are C25's.** The grammar is stated once in `skills/trip-record/SKILL.md` § `interview`, *The file of interview entries*; `generated` is the date of the file's last write; the rows are acts; the writer is `trip-record`.
- **`trip:` is the reserved sentinel `cross-trip`**, reused from C22 rather than extended, so `reference/data-architecture.md` § 4.4's narrowing gains its third member and `/trip-new`'s refusal covers this class with no edit.
- **The key is the person id, borne in the filename** after the leading dot, and § 4.3 bars copying it into a field. **A merge leaves the file where it is**, keyed by the stub's id: nothing carries it to the survivor (D4 item 8), and `erase` of the survivor reaches it through the stub, at one hop.
- **`publish: internal-hard`, and the class is the fifth member** (D4 item 7: C22's class, the profile it sits beside). Nothing renders it, and its counts read beside a record say how one person responded at each field.
- **A row for a `PERSON`-class field is pooled.** A section that holds any `PERSON`-class field is one `pooled` row with the section's label count, the class read live from `reference/data-model.md` § *Field Scope* (`ADR-046` D2 item 4), so no row here names such a field.
- **Coverage.** This class declares `witness:`. `examples/people-library-demo/people/.psn-3c7e.interviews` sits beside that record and holds synthetic counts only, a pooled row among them: the entry kept from the return `examples/interview-returns/found.txt` carries.
