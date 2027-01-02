# Artifact schema — C14 `outputs/satisfaction-metrics.md`

Coverage metrics. The one class whose `writer` is a **two-value list**, and it is a declared exception rather than a widening of the grammar (§ 4.4): the frontmatter partition is total and disjoint by construction, so no field is written by both.

The fenced block below is the machine-readable half; `scripts/validate-artifacts.sh` reads it and holds no copy of it. Everything outside the fence is rationale.

```artifact-schema
class-id: C14
artifact: outputs/satisfaction-metrics.md
schema-version: 1
path-pattern: trips/*/outputs/satisfaction-metrics.md
path-pattern: examples/*/outputs/satisfaction-metrics.md
witness: examples/data-architecture-demo/outputs/satisfaction-metrics.md

# The universal block — reference/data-architecture.md § 4.4. No class removes a
# universal field; a class may only narrow one, and each narrowing is stated below.
field artifact: required string
field schema-version: required integer
field trip: required slug
field writer: required list<slug>
field lifecycle: required enum [accumulate-append|rebuilt-each-synthesis|versioned|persist-mutable|output]
field provenance: required enum [human|researched|derived|recorded]
field publish: required enum [bound|internal|internal-hard|output]
field generated: required date
```

- **`writer` is `list<slug>`, and only here.** § 4.4 declares C14 section-owned with a two-value writer. The inline list is the single non-scalar value the artifact grammar admits, admitted **by type on this one field** rather than by widening the grammar for every class.
- **`generated` is `required` here.** § 4.4 omits it only on human-authored classes, and this class is `provenance: derived`.
- **`writer` is typed, not enumerated.** The writer assignment lives in `reference/data-architecture.md` § 1.1 and this schema does not restate it — a second copy of that assignment would be a second home for it.
- **The two `path-pattern:` lines are the two trip roots**, not a widened glob. § 1.1 states this class's path trip-relative, and a trip root is either `trips/<slug>/` (the git-ignored working directory) or `examples/<demo>/` (the worked-example stand-in). Anchoring there rather than writing `**/` is what keeps the selector off a file that merely shares a basename with the class — this schema file itself, for one.
- **The one home of a `Budget cap` result.** The *Budget caps* table stands inside the validator's Needs-compliance section on every trip, and `../data-model.md` § *A `Budget cap` — how it is compared* defines it. It is body, so this fence declares nothing of it: a field would put a cap's result where a tool prints it. The list *Reasons*, in the hub's *Balance signals* section, may point to that table and says no more of a cap. It is the one home of why a choice was made (`../data-model.md` § *Reasons — why a choice was made*), and it is body for the same reason.
- **Coverage.** This class declares `witness:`. `examples/data-architecture-demo/` supplies the first tracked instance this class has ever had, and it is the only witness in the corpus exercising the `list<slug>` type — the one declared non-scalar in the whole grammar. From this commit a stripped or unversioned witness is finding `S6`, a fail-closed coverage regression.
