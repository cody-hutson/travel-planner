---
name: trip-new
description: Start a new trip for a destination and year — scaffolds the folder, context, log and traveler intake. Creates only; never overwrites an existing trip.
argument-hint: [destination-year]
disable-model-invocation: true
allowed-tools: Bash(ls:*), Bash(date:*), Bash(mkdir:*), Read, Write
disallowed-tools: [Bash(${CLAUDE_SKILL_DIR}/../../scripts/publish-trip-site.sh:*), Bash(bash:*), Bash(sh:*), Edit, NotebookEdit]
---

# New trip setup

Scaffolds a new trip: the trip directory, `outputs/`, `travelers/`, `trip-context.md` from the
template, and `trip-log.md` with its first session entry. Sets the starting mode from what the user
has actually stated, records who is going, hands off to traveler intake, and offers to connect the
people already saved from earlier trips.

**Engine root — where every path in this file resolves from.** This engine's own assets — the
agent prompts, the reference documents, the templates and the shell entry points — live under
`${CLAUDE_SKILL_DIR}/../..`, which is the directory holding them whatever working directory you
were invoked from. That holds when this verb's directory is a link placed beside the engine: the
harness names the link, and `..` is resolved after the link is followed, so the path still lands
in the engine — read it as the kernel does, never by collapsing the text. **Every engine path named anywhere in this file, its frontmatter included, and
every engine path named inside any engine document you open from it, is repository-relative to
that root and never to your working directory.** Resolve it against the root before you hand it to
a tool: a bare relative path follows the session's working directory, and that directory is
arbitrary. Operator trip data is a separate root and is named where it is used.

**A script's own data reads are a different question from where the script is, and rooting its
path does not answer it.** Where a verb's invocation section tells you where to stand when you run
it, that instruction is about the working directory the script resolves its own store against, and
it stands unchanged.

**The bare spelling of a path inside prose is deliberate and is not a defect to repair.** A path in
a document the agent reads is returned as text — there is no include directive at either surface —
so rooting it there would buy no mechanism while putting an unexpanded variable in front of every
human reader. The rooted spelling belongs where a path reaches a tool as written: the frontmatter
grants and the fenced invocations.

**This command creates. It never overwrites.** Re-running it against a trip that already exists adds
only the members that are missing and leaves every existing file exactly as it is. `trips/` lives
under `<data-root>`, so nothing in this repository could restore it — a rewritten `trip-context.md`
or `trip-log.md` is gone for good. That severity is not this file's own rating:
`reference/adr/ADR-007-command-entry-point.md` § 2, **bound 5** — *no command may overwrite or
delete existing trip content* — types a clobber **IRREVERSIBLE**, and names *create only what is
missing* as the first of the three shapes that satisfy it. **This command takes that shape, and the
rule above is the whole of what makes it hold.**

**What `disallowed-tools` does at runtime was an open question here, and `ADR-007` has closed it.**
Its 2026-09-11 amendment discharged the tool-list question by **quoting the published contract**
rather than summarising it, and the account it confirms is the one `ADR-007` § *Context* had already
given, **clause for clause**. `allowed-tools` is turn-scoped **pre-approval and not restriction**:
every tool stays callable, and a tool left off the list routes through the usual permission settings
rather than being forbidden. `disallowed-tools` is turn-scoped **removal** — the real restriction of
the pair. **Durable blocking still needs a permission-settings deny rule — a different artifact, and
one this repo does not ship**, so the removal these entries carry ends at the next message.
`scripts/test-command-taxonomy.sh` reads the line on a different axis: its invocation classifier
walks the command directory and matches this file's `disallowed-tools:` line on the publish-script
grant token that line carries, counting it into a **tool-grant tally** — one term of a
parse-coverage identity that guard asserts and fails on. That reading is of what this file
**declares**, so what it establishes is that the entry was written, and a green check there is **not
a privilege guarantee** and must not be read as one. Where else the field appears is **re-derived
from the tree rather than listed here**.

**What the settled account gives this file is narrower than enforcement, and that is all it relies
on.** The declaration is turn-scoped and clears at the next message, and a tool left off
`allowed-tools` is not thereby forbidden — it routes through the usual permission settings instead.
**Omission is not prohibition.** **So the create-only rule above is written as a rule this command
follows, never as a property its frontmatter guarantees**, which is the form `ADR-007` § *Context*
requires of a command's conduct — and it therefore holds on the rule alone, with nothing left
depending on the frontmatter. The `Edit` and `NotebookEdit` denials **corroborate** it as a
*declared* removal whose reach ends with the turn. They are not what makes it true, and no bound
stated anywhere in this file rests on them.

Takes an optional `[destination-year]` argument, such as `lisbon-2027`. The argument is text. It is
never executed, and it proposes a name rather than settling a decision.

`--trip <slug>` is accepted and **never consumed here.** It is not a slug proposal —
`/trip-new --trip lisbon-2027` does not mean "create `lisbon-2027`" — and the positional
`[destination-year]` argument is the only slug proposal this command reads. Because this command
creates rather than selects, **a `--trip` naming a slug no existing trip carries is ordinary input
here: neither a conflict nor a stop.** Where `--trip` and the positional argument are both supplied
and **disagree, say so and ask which was meant.** Do not pick one.

**Resolve the data root before you read anything.** `reference/trip-resolution.md` § *Resolving a trip*, gate `G0-root`,
using the `data-root-pointer:` path carried in this file's contract header below. Then **run each entry
below as a tool call**, substituting the resolved root for `<data-root>`. They are not pre-execution
blocks and nothing has run ahead of you: an entry yields no evidence until you issue it.

## Existing trips

`ls -1 "<data-root>/trips" 2>&1 || printf 'TRIPS-DIR-UNREADABLE\n'; true`

```trip-contract-header
Contract: reference/trip-resolution.md § Resolving a trip
contract-depth: G2
population-role: CREATE
data-root-pointer: ${HOME}/.travel-planner/data-root
```

| verb | lifecycle | mode | destination | depth |
|---|---|---|---|---|
| new (create) | not read at this depth | not read at this depth | not read at this depth | G2 |
| new (resume) | not read at this depth | not read at this depth | not read at this depth | G2 |

## What to do with this

The block under § *Existing trips* is this file's evidence entry, a tool call you issue as the
data-root paragraph above directs. **The resolved trip population comes from it, as the contract
states.** Do not list `trips/` again to re-derive that population, and do not read an existing
trip's files to decide anything here.

The fenced block above is this file's contract declaration, and the requirement table that follows
it states what each of its two branches requires. The block cites the one normative home of the
resolution rules and states the depth this file runs at and the role it plays. Both are declarations,
not procedures: nothing either one states is re-derived below.

Work Gate A and then Gate B, in that order. Do not skip ahead to the scaffold.

## Gate A — the slug

Ordered, and the order is load-bearing.

**1. Take the proposed slug and trim it.** The slug is `<destination>-<year>`, lowercase and
hyphenated — `lisbon-2027`, `tokyo-2026`. It is the trip's folder name.

- If the user passed a positional argument, that is the proposed slug.
- If they did not, and the conversation has settled a destination and a year, propose that.
- **If neither, ask:** *"What shall I call this trip? A place and a year, like `lisbon-2027`, or an
  idea and a year, like `beach-2027`. If it's a place, is it settled?"* Never invent a slug, and never
  create a directory under a placeholder name.

**2. Check its shape. Four conjuncts, and all four must hold.** The slug is valid only if it is
**non-empty**; **and every** character is a letter, a digit, `.`, `_` or `-`; **and the first**
character is a letter or a digit; **and it is not a reserved `trip:` sentinel** — the values
`reference/data-architecture.md` § 4.4 declares as meaning *belongs to no trip*, currently
`cross-trip`. A sentinel type-checks as a slug, so the three shape conjuncts above do not exclude
it, and a real `trips/cross-trip/` would collide with the value that means the opposite.

**3. If any conjunct fails → STOP. Create nothing** — no directory, no file. Say plainly **what was
rejected and why**, state the shape a slug takes (the four conjuncts above), and **ask for a
corrected one.** The argument is text, and **a rejected slug is never repaired by guessing** at what
was meant.

**4. Lowercase the slug that passes.** This is the normalised slug, and it happens **before** the
existence comparison in Gate B. The order is the point: that comparison is what stands between a
new trip and a live one, and on a case-folding volume `Lisbon-2027` and `lisbon-2027` are
the same directory. Comparing before normalising lets a case variant read as absent and scaffold
straight into a live trip. Carry the normalised slug forward — it is what Gate B compares and what
every member below uses.

**5. Only now does the existence comparison run.** Gate B is next.

**Where this rule comes from, in two halves with different provenance.** The **charset** half mirrors
`slug_for()` in `scripts/publish-trip-site.sh`, whose rejection case is exactly
`''|*[!A-Za-z0-9._-]*`. The **first-character anchor is an addition this command makes** —
`slug_for()` does not carry it, and that charset rule on its own accepts `..`, `.hidden` and `-rf`.
Do not describe the anchor as a rule the publish script already applies; it is not.

**Why the anchor is sufficient rather than merely helpful.** The charset excludes `/` and `\`, so a
slug that passes is always a **single path segment**. The only single segments that can traverse are
`.` and `..`, and both begin with a character that is neither a letter nor a digit — so the
first-character anchor closes traversal completely. It independently rejects a leading `-`, which
would otherwise reach `mkdir` as an option rather than as an operand.

**What an unvalidated slug costs, stated in terms.** The slug becomes a directory name. A slug that
is not a plain single segment **does not stay inside `trips/`**, and `trips/` is exactly what this
repository's ignore rule is scoped to. Escape it and the trip's traveler data — real names, ages,
home cities, dietary and medical needs — lands in tracked space in a **public repository**. That is
why this gate stops rather than repairs.

## Gate B — does it already exist?

Compare the normalised slug against the resolved trip population, **case-folded on both sides.**

**Test every member of the population, whatever its size.** The question here is *"does this name
collide?"*, never *"which trip did you mean?"* — so this command poses no which-trip question
anywhere, and **a population of zero collides with nothing and goes straight to Create.** That is the
normal path for this command, not an error condition.

- **No collision** → **Create**, under the normalised lowercase slug.
- **A collision** → **Resume**, under the name **exactly as the population spelled it** — that is the
  directory that is actually there.

**List neither `people/` nor `groups/` until this gate has answered,** not even in the same step: a
trip that exists looks in neither.

## Create

**Reads:** `templates/trip-context.template.md` — the copy source member 4 reads before it writes,
and reading it before the write is what makes member 4's *keeps every other field exactly as it
ships* rule checkable rather than merely asserted; `<store-root>/people/` and
`<store-root>/groups/` — each the store listing, its entry names with nothing opened, taken with
`Bash(ls:*)` as `ls -1 "<store-root>/people"` and `ls -1 "<store-root>/groups"`, the store root
being the one `reference/data-model.md`'s store-root rule yields, which is `<data-root>` for a trip
that does not exist yet; and, **only where the first listing names a record**,
`skills/trip-new/saved-people.md` — the procedure for offering it, read whole before any record is
opened — `<store-root>/people/psn-<token>.md` and `<store-root>/groups/grp-<token>.md`, **each from
its first line to its title line and no further**, with the `## Members` ids of a group the person
names or picks, and, once they approve a connection, `templates/traveler-intake.template.md`, the
form a traveler's file is made from, which is read as well for the person typing. Always,
`skills/trip-new/what-was-said.md` and `skills/trip-new/questions.md`, whole, before this section asks
anything. It reads **no existing trip file**: the trip population is carried by the block above, and
on this branch no trip directory exists to read. Dispatches no agent.

**First, see whether anybody is saved.** Take the two store listings side by side before this section
asks anything.

| The `people/` listing | What setup does |
|---|---|
| names a `psn-<token>.md` | reads `skills/trip-new/saved-people.md` whole and follows it: it governs *Who's going?* and everything said or written about a saved person or group |
| names none, or fails with *No such file or directory* | nobody is saved. Everything below runs as it stands and adds nothing about saved people, whatever `groups/` holds, because a group is only a list of people's ids |
| fails any other way | everything below runs as it stands, and beside *Who's going?* setup says that it could not look at the saved people and so can offer none. That is never reported as nobody saved |

Build all nine members, in this order. Where somebody is saved, that file's offer follows member 9.

| # | Member | How |
|---|---|---|
| 1 | `trips/<slug>/` | created by member 4's write |
| 2 | `trips/<slug>/outputs/` | `mkdir -p` |
| 3 | `trips/<slug>/travelers/` | `mkdir -p` — **the directory only.** A file is made inside it for a connected traveler, after member 9, and for the person typing if they gave answers |
| 4 | `trips/<slug>/trip-context.md` | `Read` `templates/trip-context.template.md`, then `Write` it with exactly six things filled: `trip:`, the title line, `Current mode`, `Mode notes`, the `## Group` roster, and `- **Total travelers:**` |
| 5 | `trips/<slug>/trip-log.md` | `Write` — the frontmatter fence below, then one initial session entry, dated from the `date` call below |
| 6 | the mode value | the three-rule ladder under *The starting mode* |
| 7 | the mode basis | written into `Mode notes` **and** into the log entry |
| 8 | the roster and the traveler count | the rules under *Travelers — count and names* |
| 9 | the traveler-intake hand-off | rendered with the resolved slug |

**The date.** Member 5's entry is dated `YYYY-MM-DD`. Get it by running `date +%F` as a tool call
here in the body, **not** as a pre-execution block: the contract retired that carrier, and a line
opening with its marker outside a fence fails `scripts/test-command-taxonomy.sh` group `I` on push.

Member 4 keeps **every other field of the template exactly as it ships.** A bracketed placeholder is
a legitimate *not yet answered* — the form the user fills in through conversation — and never a gap
to fill opportunistically. Write the mode's actual value, never the template's bracketed list of
options.

The title line `# Trip Context — [DESTINATION] [MONTH] [YEAR]` takes the trip's own destination and
year. Leave the month bracketed if it is not known yet.

**Three fields are deliberately not written — ownership, not oversight.** `CLAUDE.md`
§ *Write ownership* names this command as a writer of exactly two rows: the title line with the
`## Group` roster and `- **Total travelers:**`, and `## Mode` with `Current mode` and `Mode notes`.
Everything else in that file belongs to another writer.

- `- **Primary destination:**` — **not written, in any mode.** `## Destination` is `/trip-record`'s
  block. Even when the user named a destination and that statement is exactly what set the mode, this
  command does not write the field: the destination reaches the title line and `Mode notes`, both of
  which this command owns, and stops there. **A freshly scaffolded trip therefore has no decided
  destination whatever its mode**, and `/trip-record destination` is what changes that.
- `- **Travel mode:**` and `- **Subgroup notes:**` — **not written.** The ownership row names the
  roster and the traveler count, not every line under `## Group`. These two fall to the default row,
  which is `/trip-record`. They stay bracketed.

No `**Lifecycle:**` line is written, and none is added to the template.

Member 5 writes the fence and then the entry, and the two together are the file's whole content at
creation. **Write the block as it stands**, filling `<slug>` and the entry's angle-bracket
placeholders and nothing else. The entry half follows the `trip-log.md` structure `CLAUDE.md`
documents:

```markdown
---
artifact: trip-log.md
schema-version: 1
trip: <slug>
writer: operator
lifecycle: accumulate-append
provenance: human
publish: internal
---

# Trip Log — <Destination> <Year>

## Session <YYYY-MM-DD> — Trip setup
**Topics:** Trip setup — directory scaffolded, starting mode set, party recorded
**Decisions:**
- Starting mode <MODE> — <the basis, naming what the user stated>
**Rejected:**
- <the mode considered and not taken, and why — omit this line if nothing was in contention>
**Next steps:** <the mode-consequent next move, plus traveler intake>
**Open questions:** <any unresolved conflict — omit if none>
<the lines `what-was-said.md` § *What is written* gives — omit if none>
```

Use the bare `YYYY-MM-DD` form exactly as the `date +%F` call returned it.

**`trip:` is the only fence field this command fills**, and it takes the normalised slug Gate A
carried forward. Every other field is a fact about the artifact class rather than about this trip —
`reference/data-architecture.md` § *In-model — artifact classes* decides them on this
class's row, and `reference/schemas/trip-log.md` declares the field set and the enum each value is
drawn from. Write them exactly as they stand, and cite those two rather than re-deriving one.
**`generated:` is absent by design** — `reference/data-architecture.md` § *Universal frontmatter*
omits it on human-authored classes, and this class's schema types it optional for that reason. The
`date +%F` value is at hand here for the entry heading and is **not** a field of this fence.

**The fence reaches member 5 and nothing else — Resume writes none into a log that already exists.**
Step 4 there leaves an existing `trip-log.md` alone, and that is unchanged: a log carrying no
`schema-version` is read as version 0 under `reference/data-architecture.md` § *Tolerant read* and
stays valid indefinitely, so there is nothing to repair. Writing one would be a rewrite of exactly
the file the create-only rule at the top of this file exists to protect, and `trips/` lives under
`<data-root>`, where nothing in this repository could restore it.

## Resume — repair only

**Reads:** `trips/<slug>/` — the member listing step 1 takes with `ls`, read only to establish which
scaffold members are present, which is a filesystem observation and is therefore declared;
`templates/trip-context.template.md` — the copy source, read only on the branch where
`trip-context.md` is genuinely absent and step 2 reaches `Write`. It reads **no member's content**.
That is step 3's contract-conformance rule rather than a courtesy: this branch observes member
**existence** only, and reading a field would change the depth this file declares in its contract
header block. So it does not read an existing `trips/<slug>/trip-context.md` or
`trips/<slug>/trip-log.md` — not for the mode, not for `Mode notes`, not for the roster, and not to
decide anything here. It looks in neither `people/` nor `groups/`: saved people are offered when a
trip is created and at no other time. Dispatches no agent.

The trip already exists. **Nothing is rewritten.**

1. **Say by name which directory was matched**, and which members exist versus which are missing.
   Establish that by listing `trips/<slug>/` with `ls` — a different directory and a different
   question from the population listing above, so it is not a re-derivation of that population.
2. Create only the missing ones. `outputs/` and `travelers/` use `mkdir -p`, which no-ops when the
   directory is already there. `Write` `trip-context.md` or `trip-log.md` **only if genuinely
   absent.**
3. If `trip-context.md` exists — **leave it.** Do not re-derive the mode, do not touch `Mode notes`,
   do not touch the roster, and **do not read it to decide anything here.** *This is a
   contract-conformance rule, not a courtesy.* This branch observes member **existence** only, never
   member **content**; reading a field here would change the depth this file declares in its contract
   header block, and with it the evidence prefix it must carry and the tool grant that prefix
   obliges. Deleting this rule breaks the file's declaration, not just its manners.
4. If `trip-log.md` exists — **leave it.** No setup entry is appended; this is not new-trip setup,
   and session logging is already covered by the existing request types.
5. Render the traveler-intake hand-off below.
6. Name `/trip --trip <slug>` for this trip, `/trip-record profile <name>` for a wish said here, `fact`
   for a fact, `travelers` for a need, and `/trip-new` with another name for a new trip.

This branch is also the repair path for a trip created before `travelers/` was part of the scaffold.

## The starting mode

Set the mode from what the user has **stated in this conversation.** Three rules, first match wins.

| Order | What must be affirmatively stated | Mode |
|---|---|---|
| 1 | A booked transport or lodging anchor — a flight, train, or place to stay the user says is booked, confirmed or paid, specific enough to be an anchor (a date, or a named property) | **ENRICHMENT** |
| 2 | A committed destination — where the trip is going, stated as a decision rather than a candidate | **DISCOVERY** |
| 3 | Neither of the above | **IDEATION** |

Only these three values are reachable here. `ITERATION` and `RESEQUENCING` both presuppose an
existing plan, and at setup there is none.

This command owns the mode **only at creation.** Any later change goes through `/trip-record mode`.

### What counts as evidence

- **Stated, not inferred.** It has to be something the user said in this conversation. This is a new
  trip; there is no prior session to recall.
- **A bracketed placeholder is never evidence.** `trip-context.md` was written from the template
  moments ago, so its fields still read `[like this]`. Never read one back and treat a placeholder as
  an answer.
- **Absence is never evidence for the rung below.** "They did not mention flights" does not make it
  DISCOVERY. Rule 2 needs its own affirmative destination statement.
- **The slug proposes; the user confirms.** `/trip-new lisbon-2027` names Lisbon. That alone does
  **not** reach rule 2 — someone still weighing Lisbon against Porto types a slug anyway, because the
  folder needs a name. Ask once: *"Is Lisbon settled, or still one of the options?"*

### When the evidence is thin, and when it conflicts

Two different situations, and they get different treatment.

**Thin evidence is not ambiguity.** Nothing affirmative for rule 1 or rule 2 resolves to
**IDEATION** by rule 3, deterministically. **Do not ask.** Leaving IDEATION later costs one field
edit, whereas a wrongly-promoted ENRICHMENT tells every agent to plan around anchors nobody booked.
**Default downward, never upward.**

**Conflicting evidence is real ambiguity** — something satisfies a higher rung and something
contradicts it, as in *"flights are booked but we might switch to Porto."* It is never resolved
silently.

1. Where `questions.md` asks, ask once, naming both modes **and what each one means**: DISCOVERY runs
   the full pipeline with all agents; ENRICHMENT runs the full pipeline with agents planning around
   fixed anchors.
2. If they answer, take their answer.
3. If they decline, or the answer does not resolve it, take the **lower** of the two candidates and
   record the unresolved conflict. Never invent a resolution.

### Record why, not just what

The mode value alone does not say what was known. Write the basis in both places:

- **`trip-context.md` → `Mode notes`** — one line naming the evidence that selected the mode, plus
  any unresolved conflict. For example:
  `IDEATION — destination not settled (Lisbon and Porto both in play at setup). No transport or lodging booked.`
- **`trip-log.md` → the initial entry** — `Decisions:` carries the mode and its basis, `Rejected:`
  carries a mode considered and not taken, and `Open questions:` carries an unresolved conflict.

A later reader should be able to see whether the mode rests on a booking or on a guess.

### What the mode means for the next move

- **IDEATION** — rule 3 was reached, so no destination was stated and `- **Primary destination:**`
  still reads its template placeholder. Name **`/trip ideas --trip <slug>`** as the next move: it turns the group's
  leanings into a ranked shortlist at `outputs/destination-shortlist.md` for the group to decide
  from. **Name it; do not dispatch anything.** Only once the group has picked, name, in this order:
  **`/trip-record destination <chosen> --trip <slug>`**, which writes `## Destination` — this
  command does not own that block — then **`/trip-record mode DISCOVERY --trip <slug>`**
  (`ENRICHMENT` if travel or a stay is booked).
  Name both. Naming only the first leaves the trip in `IDEATION`, where `CLAUDE.md` § *Modes*
  skips the Validator — an under-run with nothing announcing it.
- **DISCOVERY or ENRICHMENT** — the trip is ready for the full pipeline once traveler profiles are
  in, and building the first full plan is the expensive operation, so the profiles are worth having
  first. **Where a place is settled, name `/trip-record destination` here too.** The ownership row
  above does not give this command that field — a rule it follows, not an inability — so without
  that naming the trip sits with `- **Primary destination:**` left bracketed and nothing pointing at
  the fix.

## Travelers — count and names

Ask **one** question, after the mode is settled and before member 4's write:

> *"Who's going? First names are fine. If you don't know everyone yet, tell me how many there are in
> total."*

`questions.md` holds every question setup may ask, and when.
**This command asks at most two questions before it writes anything, and three where
the last row of its first table applies.** Where somebody is saved,
`saved-people.md` words it. `what-was-said.md` shows with it what was said already.

| Input | Disposition | Basis |
|---|---|---|
| Traveler names → the `## Group` `Person` cells | **ASKED** | The roster is the only enumeration of who should have a profile. It carries the name the person gave, and a saved name only where nobody typed one |
| `- **Total travelers:**` | **DERIVED** — the stated total if one was given, otherwise the count of names | Never asked as a second question, and never allowed to disagree with the roster silently |
| Roster row count | **DERIVED** — the template's four `[Name]` rows are resized to the named set: rows deleted below the count, rows added above it | The template ships a fixed four-row roster; leaving it at four is a party of four asserted by a template |
| `Traveler file` cell → `travelers/<name>.md` | **DERIVED** from the name: lowercase it, replace every run of characters outside `A-Za-z0-9._-` with a single `-`, then trim leading and trailing `-` | Reuses Gate A's charset rather than inventing a second rule, which is also what keeps the path inside `travelers/`. It transforms a **filename** only — the `Person` cell carries the name **verbatim**. If the result is empty, leave the cell bracketed and say which name needs a filename |
| Row 1 `Role / Relationship` | **DEFERRED** — the template's literal `Primary traveler / planner` is kept exactly as it ships | Keeping a template literal is not an assertion this command made, and `/trip-record` owns the cell thereafter |
| Rows 2+ `Role / Relationship` | **DEFERRED** — stays `[Relationship]` | Nothing at scaffold reads it; `/trip-record` owns it thereafter |
| `- **Travel mode:**` and `- **Subgroup notes:**` | **DEFERRED** — stay bracketed | Not in this command's ownership row; they fall to `/trip-record` |
| Ages, origins, dates, needs, desires, dietary, budget | **DEFERRED** — to the traveler intake form, but for what `what-was-said.md` saves | The intake template is their home, and its own rule is never to invent an answer |

**When the stated total exceeds the names given.** Write roster rows for the names that were given,
and write the stated total. The two legitimately differ — *"six of us, I know four names"* — and the
difference is visible by arithmetic. **Never pad the roster with invented placeholder rows to reach
the total.** A `[Name]` row is indistinguishable from a real traveler with a missing profile, which
is exactly the confusion downstream must not inherit.

**When the user does not answer at all.** Leave the roster and `- **Total travelers:**` **exactly as
the template ships them** — bracketed — and **say so plainly**: the party is unrecorded, so nothing
downstream can enumerate who is missing a profile until it is, and `/trip-record` is where that goes.
**Invent no name and invent no count.**

**Why a bracketed `- **Total travelers:**` is not a harmless placeholder.** Three downstream
contracts are specified as if the number already existed:

1. **`agents/00-enrichment.md` — the `PROFILE MISSING` branch.** It writes one entry per traveler who
   has no profile, keyed to the name, so the gap stays visible to the hub and validator. Against four
   `[Name]` rows and a bracketed total it has no enumeration to complement: it either writes four
   ghost entries or writes none and silently loses the gap. The roster is the **denominator** for
   profile-gap detection and there is no second source for it.
2. **`outputs/traveler-presence.md` — each traveler's window.** One entry per roster member, rebuilt
   by the enrichment agent's reconciler from each traveler's own profile, read **by link** — the
   `## Group` roster carries the path, so the roster is its input.
3. **`reference/data-model.md` — the satisfaction layer.** Desire-coverage is graded per traveler and
   group-equity is a balance signal across travelers; both take the party as their denominator, and
   needs-compliance has nothing to intersect without a traveler.

**Resizing the roster is not the same instruction as deleting a placeholder.** Outside the roster, an
unfilled field is **left** as its bracketed placeholder and never removed to express an unknown.
Inside the roster, rows **are** added and deleted — because the roster's row count is *data about the
party* rather than a field awaiting an answer.

## Traveler intake — always render this

Creating `travelers/` does not discharge the intake obligation. An empty `travelers/` is
indistinguishable from a group with no constraints, and those are not the same thing.

**Setup makes up no answer and no name.** It creates the directory, and a file inside it only for a
traveler the person has agreed to connect, which is the blank form with the link to their record, and
for the person typing, whose form also holds what they said and said yes to.

Tell the user all four of these:

1. **Where a profile goes** — `trips/<slug>/travelers/<name>.md`, with the real resolved slug filled
   in, **one file per person.**
2. **The four ways to fill one in**, offered in this order:
   - **Walk through it here** — `/trip-record profile <name>`, about two to three minutes for the starred fields.
   - **Fill it in themselves** — copy `templates/traveler-intake.template.md` to the path above and
     work through it. Where setup has made somebody's file, they fill that one in, because a fresh
     copy over it would drop the link and the answers. Point them at
     `examples/people-library-demo/travelers/noor.md` as well: it is the same form with answers
     written into it, which is the comparison a blank one cannot give.
   - **Send it to someone who is not here** — send them three files: the form,
     `examples/people-library-demo/travelers/noor.md` and the portable interview card,
     `templates/interview-card.md`. They paste the form and the card into any assistant with the
     one line the form gives them, and send back the block it returns, which is saved with
     **`/trip-record profile <name>`**: it writes the seed at the path above where none is there
     yet, and merges the block into it field by field. The set works on its own because it holds
     everything the interview needs: the form carries the questions and their hints, the card how
     to run the interview and what to give back, and `noor.md` the filled-in comparison a blank
     form cannot give — they have no repository to open. On a group trip this is how most
     travelers will do it, so **never drop this option.**
   - **Reference someone you have travelled with before** — if this person already has a record in
     your people library, point this trip at that record instead of answering the durable questions
     again. It is two named steps, in this order: create the profile file by any of the three routes
     above, then **`/trip-record link <name> <person-id>`**. From then on this trip reads their
     standing answers from the record and the trip file carries only what is different this time.
     The record's id comes from the library itself — `people/README.md` is its signpost.
3. **Where the profile ends** — only the content **above** the `# END OF PROFILE` line is the
   profile. The guide below that line is instructions for whoever is helping, not content.
4. **The roster points at the gap on purpose.** With real names written, the roster reads
   `travelers/dana.md` for a file that does not exist until somebody begins it or setup makes
   it — a **named** standing reminder inside the file rather than something to tidy away. That is
   the point of having filled it in.

## What this command never does

**Each bound here is labelled by what establishes it, and the three bases are not interchangeable.**
A **rule** holds because this file says so, and nothing but this file says so. A **declared** denial
names a `disallowed-tools` entry as corroboration — a removal whose reach ends with the turn, per
the settled account stated at the top of this file. And a tool left off `allowed-tools`
establishes **nothing**: omission is not prohibition, so no bound below is claimed from one.

- **It dispatches no agent.** A **rule**. The agent-dispatch tool is neither granted nor denied here,
  so the deny grammar does not reach it and the allow side would forbid nothing either way; the bound
  is that no construct in this file dispatches one, and naming a command is not dispatching one.
- **It runs no script, reaches `scripts/publish-trip-site.sh` by no route, and never sets
  `ALLOW_PLAINTEXT`.** The one command that copies the blank form, in
  `skills/trip-new/saved-people.md`, runs no file of code. A **rule**, corroborated by **declared**
  denials of that script and of the `bash` and `sh` wrappers. The wrapper denial is an enumeration,
  so a shell outside it is not denied by it — which is why the rule, and not the list, is what
  carries this. `ALLOW_PLAINTEXT` rests additionally on `ADR-007` § 2, **bound 3**, which forbids it
  to every command and is not negotiable by a later slice.
- **It writes no `[ENRICH]` block, no `[DERIVED]` block, and no lifecycle marker line.** A **rule**,
  resting on `CLAUDE.md` § *Write ownership*: the `[ENRICH]` fields belong to the enrichment agent,
  the `[DERIVED]` block to `/trip-record`, and the `**Lifecycle:**` line to `/trip-decommission`.
- **It writes only under `trips/<slug>/`, and only files that do not already exist.** A **rule**, and
  the one that satisfies `ADR-007` § 2, **bound 5**. It is the create-only rule stated at the top of
  this file, restated here as a bound rather than re-derived — and, as there, it holds on the rule
  alone, with nothing resting on what `disallowed-tools` does at runtime.
- **An act on a verb the operator did not type runs only after a confirmation that names the verb
  and its target, answered before the act.** A **rule**. Here that verb is this command itself,
  reached without being typed — its table's rows are branches of one verb and no section of this
  file selects between verbs — and its target is the slug Gate A normalised, since no heading of
  this file declares an operand. Inference may reach such a verb, may name it and may prepare it; it
  may not act on its own selection. Where a verb's own section already states a confirmation shape —
  an echoed outgoing-to-incoming pair, a preview over a source's own answered set, a typed
  identifier, a display name beside a member count — that shape stands unchanged and this rule is
  added beneath it, never substituted for it. **A verb is outside this rule where its
  own `**Reads:**` block declares each of three things: that it writes nothing, that it dispatches no
  agent, and that it performs no act whose effect lands outside the trip's own files.** That is the
  inference line `reference/adr/ADR-007-command-entry-point.md` § 1 draws, read here rather than
  restated; a block declaring none of the three leaves its verb inside this rule, because a property
  nobody has declared is not one this rule may assume. **This rule is followed, not enforced.** No
  frontmatter key expresses a boundary finer than the file, the tool lists are turn-scoped and gate
  tools rather than acts, and no arrangement of them makes a confirmation happen — so the strength
  here is the strength of a rule, which is what § 1's amendment states and is the whole of what this
  file claims. A confirmation is what an inferred selection needs **before** an act the bounds
  already permit. It is never what makes an act they forbid available: it admits no
  `ALLOW_PLAINTEXT`, no `--yes` to `unpublish`, and no overwrite or deletion of existing trip
  content, each of which the second and fourth bullets above and `ADR-007` § 2 forbid
  unconditionally.
- **A run nobody can answer writes only what its verb writes without asking.** A **rule**. A run is
  non-interactive where no later message can reach the session: print mode, or a scheduled task. An
  answer arrives only in a later message, and `allowed-tools` clears when one does
  (`reference/adr/ADR-007-command-entry-point.md` § *Context*). So where a verb's section reaches a
  write without asking anything, the write runs in this turn, under this turn's grants, because
  typing the verb is what asked for it. Where the section asks first — a question, a choice of
  routes, a confirmation, a typed token — the verb stops there: it names what it would have asked,
  writes nothing past that point, and takes no default, no assumed answer and no flag in the
  answer's place. What it wrote before that point stands, and it says so. A write the harness denies
  is relayed as a denial and never reported as done. **A session need not recognise print mode for
  this to hold**, because a question nobody answers writes nothing either way, and a verb's own
  non-interactive row stands, and stops no later than this rule would.
  `reference/adr/ADR-051-a-verb-runs-until-it-asks.md` records the decision; this rule is its
  operative statement. **This rule is followed, not enforced.**
