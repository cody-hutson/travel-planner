# Artifact schema — C27 `outputs/traveler-documents.md`

Each traveller's composed passport answer and documents line, one entry per first-party roster row, with the findings composition made on the field. `internal-hard`: both values are non-publishable (`reference/data-architecture.md` § 5.6). `reference/adr/ADR-061-what-a-page-writer-can-come-to-hold.md` Decision 2 gives the file its one writer, the documents step, and keeps it from every other dispatched agent. `/trip-record erase` blanks an erased traveller's entry, and nothing else writes it. An archived trip is not reconciled, so it gains none.

The fenced block below is the machine-readable half; `scripts/validate-artifacts.sh` reads it and holds no copy of it. The shape of the body stands below it.

```artifact-schema
class-id: C27
artifact: outputs/traveler-documents.md
schema-version: 1
path-pattern: trips/*/outputs/traveler-documents.md
path-pattern: examples/*/outputs/traveler-documents.md
witness: examples/data-architecture-demo/outputs/traveler-documents.md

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

- **`generated` is `required` here.** § 4.4 omits it only on human-authored classes, and this class is `provenance: derived`.
- **`writer` is typed, not enumerated.** The writer assignment lives in `reference/data-architecture.md` § 1.1 and this schema does not restate it.
- **The two `path-pattern:` lines are the two trip roots**, as [`traveler-model.md`](traveler-model.md) states for its own. Without this schema the residual targeted-research class would claim the file by its `trips/*/outputs/*.md` selector, which is why the class and its schema land together.
- **Coverage.** This class declares `witness:`. `examples/data-architecture-demo/` supplies it: nobody on its roster has stated a passport, so every entry reads `UNKNOWN`. No tracked Markdown file has a `Passport:` line with a value (`scripts/test-artifact-schema.sh` arm `HZ4`).

## The body

This is the one home of the file's shape. The fence types the frontmatter alone, as every schema's here does, so nothing below is graded by `scripts/validate-artifacts.sh`.

After the frontmatter: `# Traveller Documents [DERIVED]`, one `>` line saying that the file is never published, then the entries.

```markdown
## <Name>
- **Passport:** [the composed answer, as the source words it, or UNKNOWN; then the mark [CONTESTED] where composition set it]
- **Documents:** <the documents line, in the grammar of its derivation> · checked <YYYY-MM-DD>
- **Finding:** Passport — <DISPOSITION>; <remedy>.
```

1. **Every `## ` heading is a traveller, and nothing else stands at that level.** It is the roster cell of `## Group`, character for character, with no mark after it.
2. **One entry for each first-party roster row, in roster order,** whether or not that person filed a form. A `[THIRD-PARTY]` member has none, and no line says so. So a first-party roster row with no entry here means that the file is older than the roster.
3. **`Passport`, then `Documents`, each exactly once.** Then no `Finding` line, or one for each finding. Nothing else stands in an entry.
4. **Each value is whole on its label's own line.** Every reader reads one line, so a value that ran on would be read in part.
5. **No value stands in the frontmatter, in a heading, in the `>` line or on a `Finding` line.**
6. **A `Finding` line is a report line of `reference/data-model.md` § *The report — where it lands, and what it never says*, without the traveller's name,** which is the heading. Every disposition of that table that can fall on `Passport` is written so. `[CONTESTED]` stands on the `Passport` line, by that section's own rule.
7. **A blank, expired or unconfirmed answer composes to `UNKNOWN`,** and its documents line reads `unknown — no passport country on file · checked <date>`. For a traveller whose whole trip stays in the country they set out from it reads `passport — not asked, the trip stays in one country · checked <date>`.
8. **An erased row is blank:** where the roster cell is exactly `per-` and four lowercase hex digits, the entry is `## per-<token>` and the two lines, each a single em dash, with no finding. It is byte for byte what `/trip-record erase` leaves, so the next rebuild changes nothing and has no change to name.

The entries below are the worked example. Alder's answer is a placeholder in square brackets, because no tracked Markdown file has a `Passport:` line with a value, a made-up one included: arm `HZ4` checks that.

```markdown
## Alder
- **Passport:** [country, and how long it is valid, as the source words it]
- **Documents:** passport — have; entry permit — obtain; ACTION: apply before travel · checked 2026-03-02

## Dogwood
- **Passport:** UNKNOWN
- **Documents:** unknown — no passport country on file · checked 2026-03-02
- **Finding:** Passport — EXPIRED; refresh the record.

## per-3fa9
- **Passport:** —
- **Documents:** —
```
