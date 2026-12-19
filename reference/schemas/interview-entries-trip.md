# Artifact schema — C25 `travelers/.<traveler>.interviews`

A traveller's file of interview entries on one trip — one entry a session, holding the session's counts of its own further turns and its rating, and none of the person's words. `persist-mutable` and `recorded`: updated in place, and nothing upstream can reconstruct it. `reference/adr/ADR-046-interview-rating-and-engagement-record.md` D4 is authoritative for the decisions behind it, and `reference/schemas/interview-entries-store.md` (C26) is the same record kept in the people store.

The fenced block below is the machine-readable half; `scripts/validate-artifacts.sh` reads it and holds no copy of it. Everything outside the fence is rationale.

```artifact-schema
class-id: C25
artifact: travelers/.<traveler>.interviews
schema-version: 1
path-pattern: trips/*/travelers/.*.interviews
path-pattern: examples/*/travelers/.*.interviews
witness: examples/people-library-demo/travelers/.noor.interviews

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

- **The fence constrains the frontmatter, and the body is the writer's contract.** The entry grammar — `entry saved <date> tier <W|T>`, then the form, the styles, one `field` or `pooled` row for each field put, an optional `rating` line and `end entry` — is stated once, in `skills/trip-record/SKILL.md` § `interview`, *The file of interview entries*, and both verbs that write it cite that statement. It is not typed here, exactly as no schema in this directory types a body.
- **`generated` is `required`, and it is the date of the file's last write**, as C13's is: the writer sets it when it creates the file and refreshes it whenever it adds an entry or a rating. § 4.4 omits it only on human-authored classes, and this class is `provenance: recorded`.
- **`provenance: recorded`.** Its rows are acts — turns a session took, a number a person gave — that no input can reconstruct, so a regeneration would destroy them rather than reproduce them. That is § 4.4's discriminator for the member set C13 founded.
- **The key is in the filename, and nowhere else.** The traveller's canonical key (`reference/data-architecture.md` § 3.2) is the stem after the leading dot, and § 4.3 bars copying it into a field. The leading dot is what keeps the file out of every listing that reads `travelers/` as traveller files. **A traveller file renamed by hand leaves its entries file under the old key**: no verb renames one, `erase` reaches the file by the key the traveller file then bears, and the orphan goes by the operator's hand or with the trip's directory.
- **No row for a field nobody put.** A field the person volunteered and the interviewer never put has no row, and a further turn on it is not counted (`ADR-046` D2).
- **`publish: internal`, as C3's** (D4 item 7: an entry takes the publish class of the profile it sits beside). The publish guard reads `travelers/*.md`, so this file is outside its walk, and that leaves C3's ground for `internal` intact: the file holds no field value (D2 item 6), and no build input set reaches `travelers/`.
- **`writer` is typed, not enumerated.** The assignment lives in `reference/data-architecture.md` § 1.1 and this schema does not restate it; an instance carries `trip-record`.
- **The two `path-pattern:` lines are the two trip roots**, anchored as C13's are, so the selector reaches no file that merely shares the suffix.
- **Coverage.** This class declares `witness:`. `examples/people-library-demo/travelers/.noor.interviews` holds synthetic counts only — one entry from a session that could write, with its rating, and one saved from a returned block, the kept entry of `examples/interview-conversations/rt-low-rated.txt` with its rating of 2.
