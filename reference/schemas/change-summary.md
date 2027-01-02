# Artifact schema — C20 `outputs/change-summary.md`

The group-facing record of what a re-bake moved. `accumulate-append` for a safety reason rather than a stylistic one: a change nobody has confirmed yet must survive the next synthesis, and only a lifecycle that deletes nothing guarantees that.

The fenced block below is the machine-readable half; `scripts/validate-artifacts.sh` reads it and holds no copy of it. Everything outside the fence is rationale.

```artifact-schema
class-id: C20
artifact: outputs/change-summary.md
schema-version: 1
path-pattern: trips/*/outputs/change-summary.md
path-pattern: examples/*/outputs/change-summary.md
witness: examples/data-architecture-demo/outputs/change-summary.md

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

# Per-class field. § 4.4 admits per-class fields as extensions of the universal
# block; this class declares exactly one, and only older files carry it.
field status: optional enum [pending|confirmed|rejected]
```

- **Nothing writes `status` any more, and nothing ever read it.** The hub wrote `pending` on every summary, and no script, skill or agent wrote another value or read this one. The site's pending notice is decided by `.change-confirmed` read against this file's dated entries (`skills/trip/SKILL.md` § *site*), and the republish gate by `.published-itinerary` with `.change-confirmed` on a trip that declares no approvers, or with the approval sidecars `.approvers` and `.approvals` on a trip that declares them (`change_confirmation_state` in `scripts/publish-trip-site.sh`). A line that reads `pending` after the organizer decided says something false to whoever opens the file.
- **It stays declared, as `optional`, and the version stays 1.** A file an earlier engine wrote carries the field, stays valid and keeps it: its next entry is added and the field is left alone, so nothing has to be migrated. Making it optional removes no field, narrows no enum and changes no meaning, which are the changes `reference/data-architecture.md` § 7.4 bumps the version for, and no reader has to handle its absence, because there is none. An engine from before this change reports a file without it as incomplete (`A3`); nothing else about that file changes for it.
- **Whether an entry awaits a decision is read from its date** against the approval record, and that is its one home. The enum keeps its three values for the older files only.
- **`lifecycle: accumulate-append`, and the choice is load-bearing twice over.** A re-bake that shifts nothing appends nothing, so the no-op this class's own emitter is bound to is **structurally** zero bytes rather than a rule the writer has to remember. And nothing in the lifecycle deletes, so an undecided entry cannot be destroyed by a later pass. `rebuilt-each-synthesis` is disqualified by its own § 6 definition — it *"holds no independent state"*, and a pending decision is exactly independent state. `persist-mutable` is the runner-up, and it loses because an in-place update can overwrite a change nobody confirmed.
- **`publish: internal`, which is a derivation bound rather than a redaction.** ADR-003 § *Decision 2* has the organizer share the proposed change **out of band**, and § *Decision 3* has the site show the *state* rather than the summary, so this artifact is never a publish target. It therefore takes **no** row in `reference/site-layout-spec.md`'s `publish-contract-artifacts` fence: Group PB filters the § 1.1 side to the publish classes the fence carries, and `internal` is not one of them. Adding a row for this class would not make it safer; it would make Group PB disagree with the enumeration.
- **`generated` is `required` here.** § 4.4 omits it only on human-authored classes, and this class is `provenance: derived`.
- **`writer` is typed, not enumerated.** The writer assignment lives in `reference/data-architecture.md` § 1.1 and this schema does not restate it — a second copy of that assignment would be a second home for it.
- **The two `path-pattern:` lines are the two trip roots**, not a widened glob, for the reason C17's schema states in the same words. **On selection this class overlaps C18** `outputs/<slug>.md`, whose `examples/*/outputs/*.md` residual glob also matches this file: `va_select` ranks candidates by literal length and the longest wins, so the named pattern outranks the residual deterministically. No precedence list to maintain, and no path by which C18 swallows the class.
- **Coverage.** This class declares `witness:`. `no-witness-because:` was considered and rejected — its one precedent is C19, warranted as *"a generated HTML render, not a source artifact"*, and nothing about a markdown artifact the hub writes fits that warrant. From this commit a stripped or unversioned witness is finding `S6`, a fail-closed coverage regression.
- **A day's line is not a row.** It stands under a dated section's rows, or alone under its heading, and has no key. The gate reads none of the body.
