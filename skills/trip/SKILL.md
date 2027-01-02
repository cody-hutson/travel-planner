---
name: trip
description: Plan, research, check, replan or reorder a trip, capture ideas, build its site, validate its artifacts, report where it stands. The entry point.
argument-hint: status|plan|replan|reorder|research|check|ideas|site|schema
disable-model-invocation: true
allowed-tools: Bash(ls:*), Bash(grep:*), Bash(${CLAUDE_SKILL_DIR}/../../scripts/validate-artifacts.sh:*), Bash(${CLAUDE_SKILL_DIR}/../../scripts/check-round-trip.sh:*), Bash(${CLAUDE_SKILL_DIR}/../../scripts/project-traveler-data.sh:*), Bash(${CLAUDE_SKILL_DIR}/../../scripts/place-traveler-answers.sh:*), Bash(${CLAUDE_SKILL_DIR}/../../scripts/inline-site-map.sh:*), Read, Task, Edit, Write, Bash(touch:*)
disallowed-tools: [Bash(${CLAUDE_SKILL_DIR}/../../scripts/publish-trip-site.sh:*), Bash(bash:*), Bash(sh:*), NotebookEdit, Bash(curl:*), Bash(wget:*), WebFetch]
---

# /trip

`/trip [verb] [--trip <slug>] [verb args...]`

The verb is the one the user typed, or — on an empty argument string — the `status` default
step 3 declares, which is the one verb this file supplies. § *Selecting the verb* below is the
whole of how it is reached: a literal lookup, lexical at every step, against the recognition
set read live. That is why the wording around the token is never read to decide a verb — the
lookup has nowhere to put it.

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

**Resolve the data root before you read anything.** `reference/trip-resolution.md` § *Resolving a trip*, gate `G0-root`,
using the `data-root-pointer:` path carried in this file's contract header below. Then **run each entry
below as a tool call**, substituting the resolved root for `<data-root>`. They are not pre-execution
blocks and nothing has run ahead of you: an entry yields no evidence until you issue it.

## Trips in your data home

`ls -1 "<data-root>/trips" 2>&1 || printf 'TRIPS-DIR-UNREADABLE\n'; true`

## Trip records

`grep -H -E '^\*\*Current mode:\*\*|^- \*\*Primary destination:\*\*|^\*\*Lifecycle:\*\*' "<data-root>/trips"/*/trip-context.md 2>&1 || printf 'NO-TRIP-CONTEXT-READABLE\n'; true`

## Contract header

```trip-contract-header
Contract: reference/trip-resolution.md § Resolving a trip
contract-depth: G8
population-role: RESOLVE
data-root-pointer: ${HOME}/.travel-planner/data-root
```

| verb | lifecycle | mode | destination | depth |
|---|---|---|---|---|
| status | ANY | any | any | G8 |
| plan | ACTIVE | IDEATION, DISCOVERY, ENRICHMENT | DECIDED | G8 |
| replan | ACTIVE | DISCOVERY, ENRICHMENT, ITERATION | DECIDED | G8 |
| reorder | ACTIVE | ITERATION, RESEQUENCING | DECIDED | G7 |
| research | ACTIVE | IDEATION, DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING | DECIDED | G7 |
| check | ACTIVE | any | DECIDED | G7 |
| ideas | ACTIVE | IDEATION | UNDECIDED | G7 |
| site | ACTIVE | IDEATION, DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING | any | G8 |
| schema | ANY | any | any | G7 |

The fence above and the requirement table beside it are together this file's contract
declaration: the fence carries the citation line, `contract-depth` and `population-role`,
and the table is the fourth field that declaration carries. **The table sits outside the
fence so that it renders as a markdown table.** The contract's worked example names that
field on a line that is entirely a placeholder — it describes the field rather than
rendering it — so the example fixes this block's field set and does not settle where the
table is drawn. The choice between the two renderings is this file's to make, and it is
made for the reader: rows a browser renders as a table cost nothing and read better than
the same rows as literal text.

**Whether the table sits inside or outside the fence is not a property the resolution
contract's checker can see, and that was verified from its source rather than assumed.**
`scripts/test-trip-resolution-contract.sh` opens a fence by its info string at exactly one
pin, and that pin reads `CLAUDE.md`. Every assertion it makes about a consumer — the
citation line, `contract-depth`, `population-role`, and the depth cells it reads at
pipe-field five — is a whole-file line scan carrying no fence state at all, so it reads the
rows above exactly as it read them when they sat inside the fence. **A check that located
this file's declared verb set by opening this fence would see the difference.** A locator
wanting an anchor that survives the rendering should take the requirement table's own
header row, which is frozen below and does not move with it.

**Frozen.** The citation line, byte-for-byte. `contract-depth: G8` as a **bare** token on
its own line — a code-span rendering of that line is graded as an *absent* declaration, so
the tolerance for a code span belongs to a depth **cell** and never to this line.
`population-role: RESOLVE`. The fence tag. The table's five columns, their order, and
their header row.

**Five columns, and a sixth is never added — the freeze has teeth rather than only a rule,
and the teeth are direction-dependent, because the guards carrying them read this table
differently.** `scripts/test-trip-resolution-contract.sh` reads a verb row's depth at
pipe-field five. A sixth column inserted **at or to the left of** `depth` moves every depth
out of that field; no row then carries a depth it recognises, and it reports this file as
carrying **no per-verb requirement table at all** — a finding that names the wrong defect,
in red. A sixth column **appended to the right of** `depth` does not reach that limb at
all: the trailing field falls into the parser's remainder variable, the fifth field still
reads the depth, and the row census and the declared maximum both come out unchanged, so it
emits nothing. What catches the appended direction is `scripts/test-command-taxonomy.sh`,
whose table anchor requires exactly the five column names and whose row check requires
exactly five fields, so a widened header has no anchor for it to find. A widening therefore
does fail loudly instead of quietly changing what a verb is allowed to do — which is the
property the freeze is for — but it fails from whichever guard the direction reaches, and
the finding it names differs with the direction.

The ladder this cites is stated in one place and is not restated here. The blocks above
are this file's evidence entries, tool calls you issue as the data-root paragraph above
directs, and their output is the whole of the trip state this file **resolves against**:
no verb re-runs either block and no verb re-derives what they already carry.

**The `destination` cell.** `UNDECIDED` is the value `G6` yields on a placeholder. A cell
reading `DECIDED` names `G6`'s decided disposition — the complement of `UNDECIDED` in the
value set the contract declares for `trip.destination`, which is the value or `UNDECIDED` —
and it is written as a value rather than as `any` because `any` admits the
non-nominal state by `G7`'s own rule, and a verb that must not run without a settled
destination has to say so in its own row. `G6` declares the token. What the guards read of
this column is its **name**: `scripts/test-command-taxonomy.sh` matches the header row against
the five column names and freezes them, and of the cells beneath they read the depth cell and
the verb cell. The one destination cell read is the `site` row's: `scripts/check-round-trip.sh`
holds it to the dispositions `G6` declares.

**The read ceiling, stated for this file.** Exactly two prohibitions hold file-general, and
both are checkable against every `**Reads:**` line below: **no verb reads `trip-context.md`
in full** — a verb that reads that file at all names the block it reads — and **no verb reads
`trip-log.md`**, but for the one line § *What was said before a first plan* looks for. Otherwise it
is read only by agents a verb dispatches and is attributed to them there. **There is no third file-general prohibition, and in particular none over
`trips/<slug>/outputs/`:** `check` takes an existence probe there and `site` reads its content
sources, its status source and its own outgoing markup, each declared in that verb's own line.
Stating one would put a second description of the read scope beside the `**Reads:**` lines,
free to disagree with them — which is the whole reason the ceiling is this short. What a verb
reads is declared in its own `**Reads:**` line, which is its whole read scope, and a read no
section names is out of scope whether or not a file-general prohibition reaches it. The two
above are stated because they bind verbs whose lines do not mention those files at all.

This file's grants for the evidence entries above are its declared minimum privilege, each
for a use the table above names: `Bash(ls:*)` for the listing block, and `Bash(grep:*)` for
the record block, which reads the lifecycle, the mode and the destination by value. Neither
grant is speculative and neither is unused.
**The header block fixes how many evidence entries this file carries, and it already carries
all of them** — no slice adds another, and a verb needing to know whether an artifact exists
asks at verb time with `Read` or `Bash(ls:*)`, never with a block.

**What `disallowed-tools` does at runtime was an open question here, and `ADR-007` has
closed it.** Its 2026-09-11 amendment discharged the tool-list question by **quoting the
published contract** rather than summarising it, and the account it confirms is the one
`ADR-007` § *Context* had already given — **clause for clause**, so the question this file
once left open is settled in § *Context*'s favour, and the sentence that called it unsettled
is withdrawn rather than softened. `allowed-tools` is turn-scoped **pre-approval and not
restriction**: every tool stays callable, and a tool left off the list routes through the
usual permission settings rather than being forbidden. `disallowed-tools` is turn-scoped
**removal** — the real restriction of the pair, and a firmer thing to say about these
entries than this passage used to say. **Durable blocking still needs a permission-settings
deny rule, a different artifact and one this repo does not ship**, so the removal these
entries carry ends at the next message. `scripts/test-command-taxonomy.sh` reads the line
on a different axis: its invocation classifier matches this file's `disallowed-tools:` line
on the publish-script grant token that line carries and counts it into a **tool-grant
tally**, one term of a parse-coverage identity that guard asserts and fails on. It reads
the line as a **declaration**, so what it establishes is that the entry was written — and a
green check there is not a privilege guarantee and must not be read as one.

**What the settled account gives this file is narrower than enforcement, and that is all it
relies on.** The declaration is turn-scoped and clears at the next message, and **omission
is not prohibition**. So every *never* below names a **rule this file follows, never a
property its frontmatter guarantees**, which is the form `ADR-007` § *Context* requires of
a command's conduct — and each holds on the rule alone. **The account is stated once,
here.** A verb section names the control it actually rests on and does not restate it.

## Standing clause — binding every verb of this command, present and future

This clause sits outside every verb section on purpose: a rule written inside one verb
protects only the verbs that existed when it was written.

`/trip` never publishes. It never invokes `scripts/publish-trip-site.sh` — not directly,
not through `bash` or `sh`, not through any wrapper, alias or generated command line. It
never sets `ALLOW_PLAINTEXT`. It never passes `--yes` to `unpublish`. Where publishing is
what the user wants, name `/trip-publish` and stop; do not reach the script from here.

**Never overwrites and never deletes existing trip content.** `ADR-007` §2 bound 5 holds on
every verb here: a trip's working tree lives under `<data-root>`, so nothing in this repository
could restore a clobber. `Write` is reached where the target path does not exist. `Edit`
is reached where it exists — either only the named lines change, or the write adds lines that
were not there before while changing none that were. The probe that establishes which condition holds runs before either tool is
reached; it is a read, so the verb's `**Reads:**` line declares it. Where a derived artifact
genuinely must be replaced, the version being replaced is preserved first, or what will not
survive is said before writing. Regenerating a file, rewriting it from scratch, reordering it
or deleting a unit of it is none of these shapes and takes no licence from them.

**Writes only under `trips/<slug>/`**, where `<slug>` is `trip.slug` exactly as `E1` spelled
it. No path is ever built from the `--trip` value.

**The block of `trip-context.md` a verb of this file may claim.** `CLAUDE.md` →
*Write ownership — trip-context.md, block by block* carries a carve-out over `## Mode`.
**Read the membership of that carve-out live from that section.** It is not written into this
file and no verb section here carries a copy of it, because a copy is a second source able to
disagree with the enumeration that governs it. A verb the carve-out admits writes
`Current mode` and `Mode notes` and no other byte of that file. Every other verb of this file
writes no byte of it at all and says so in its own section. A `[ENRICH]` field written by an
agent a verb dispatched is that agent's under *ownership follows the writer, not the caller*,
and is not this file's write.

**Where a mode write lands in a verb's chain — one rule, and it places every one of them.** A
verb the carve-out admits writes the mode at the first point in its own chain where both of
these hold: the transition is **observable in an artifact this run has already produced**, and
**no leg still to run is one that must run under the outgoing mode**. It never lands later
than the first leg of that chain that branches on the incoming value — a mode written after
the legs that read it is the silent no-fire the carve-out exists to end.

The rule is stated here once and **applied** rather than restated. A verb section names the
value, the artifact whose production makes the transition observable, and the leg of its own
chain that produces that artifact; the placement follows from the rule. A section states that
placement only as the conclusion of the derivation it just showed — a placement carrying its
derivation cannot drift from the rule without the drift being visible in the same sentence,
which a bare placement stated on its own could. The two clauses above are what make the
placements differ — a chain whose remaining
legs must run under the outgoing mode carries the write to its end, and a chain whose
remaining legs branch on the incoming value takes it before the first of them.

**The write is conditional on the artifact, not on the verb.** Where this run did not produce
the artifact that would make the transition observable — the chain halted before that leg, or
the mode this run executed in produces no such artifact at all — **no mode is written and none
is announced.** That is the carve-out's own admission test applied literally, and it is a
branch a verb reaches from a state its own row admits, not a formality.

**Announcing it.** A verb that writes the mode states the transition in its own output and
names, **by path**, the artifact it just produced as the evidence; it writes `Mode notes` in
the same act from that same artifact. The evidence is never the wording of the request, never
the mode being requested, and never a statement the operator made — that is `/trip-record`'s
evidence and its territory. Where the value would not change, write nothing: the `Mode notes`
already in the file records the act that set it, and replacing it with a restatement
overwrites that record.

**Every verb of this file that dispatches more than one agent announces its set before the
first dispatch.** This rule sits here, not inside a verb, because it binds every such verb
this file carries and every one a later slice adds. Before dispatching anything, the verb
states in its output: each coupling condition it evaluated and the verdict it reached, with
the evidence that decided it; the agent set it is about to dispatch, in dispatch order, each
member named with the condition that admitted it; the legs that run whatever the conditions
say; the mode transition it expects to make and the artifact that will make it observable;
and the per-event status bound below. This is **disclosure, not confirmation** — it does not
stop for a yes, and the user is relieved of holding the dependency graph without being
relieved of knowing what ran.

**The announced set is a ceiling, not a floor.** The asymmetry is the point.

| what the run turns out to need | what the verb does |
|---|---|
| an agent the announcement did **not** name | **Stop before dispatching it.** Say the announced set was incomplete, name the agent and the condition that was missed, and stop. Do not silently widen. |
| **fewer** agents than announced — an announced member has nothing to do | **Run on.** Name each announced member that did not run, and why. Narrowing is not a defect; widening is. |

A disclosure the run then exceeds is a false statement about what happened, and it re-imports
the misrouting `ADR-007` exists to remove. A disclosure the run undershoots was conservative,
costs nothing, and is reported.

**The per-event status bound, placed on every dispatch whose chain reaches the hub.** The verb
states it in the announcement and binds it on the dispatch: only `planned` events change
freely; a `locked` or `firmed` event is preserved **unless the user's own argument text names
it**; an `option` is never auto-promoted into a primary slot. *Names it* is a **literal test
against the argument string** — never an inference from the wording of the request, and never
from which events would be convenient to move. `outputs/event-status.md` is persist-mutable:
the hub reads existing status and never regenerates it, so a human flip survives the pass.
**No verb of this file writes that file itself.**

**The traveller projection.** A dispatch the test in `CLAUDE.md` § *Dispatching agents* admits
is given, inline in its prompt, the stdout of

```
${CLAUDE_SKILL_DIR}/../../scripts/project-traveler-data.sh --trip <slug>
```

with `--data-root <trip.data_root>` appended. Its reads — `reference/data-architecture.md` § 5.6's
fence, the trip directory, and `trips/<slug>/outputs/traveler-model.md`, or, where none is on file,
what the placing script below reads — are the dispatching verb's own. Pass it
through verbatim: never quote, summarise or write it to any file. Exit 0 and 3 are passed as
printed, and what the script writes on stderr is shown to the operator on those too; on any other
outcome, a refused run included, relay it, dispatch nothing, and pass no
traveller file in its place. The dispatch tells the agent to open no
`outputs/traveler-model.md`, `travelers/` file or `people/` record itself.

**The traveller model.** `reference/model-rebuild.md` says how it is rebuilt and when a step may
be given it. A verb that rebuilds it runs that file's § *The rebuild*, whole and in its order. A
verb that dispatches an agent which reads it, and rebuilds nothing, takes § *Before a step is given
the model* first: on `older`, or where the script stops, it dispatches nothing, shows the message
and names `/trip-record travelers`. The commands are these, each with `--data-root <trip.data_root>`
appended:

```
${CLAUDE_SKILL_DIR}/../../scripts/place-traveler-answers.sh --trip <slug>
${CLAUDE_SKILL_DIR}/../../scripts/place-traveler-answers.sh --trip <slug> --model
${CLAUDE_SKILL_DIR}/../../scripts/place-traveler-answers.sh --trip <slug> --model --since <n>:<n>
```

The first prints what each traveller answered. That goes into one dispatch, as that file says,
and is never shown, quoted, summarised or written to any file. The last is step 4 of a rebuild,
with the two numbers its step 1 printed for it. What any of them writes on stderr is shown to
the operator, in its own words, on every run. On a trip with an older model the first stops
once, and is run again with `--looked` when the operator has read what it shows and says to go
on. Their reads are the dispatching verb's own: the trip's `travelers/*.md`, the person record
each names and the survivor of a merged one, `trips/<slug>/outputs/traveler-model.md`, where that is
an older one the `## Group` table of `trips/<slug>/trip-context.md` too,
`reference/data-model.md`, § 5.6 of `reference/data-architecture.md`,
`scripts/intake-form-lines.txt`, `scripts/passport-words.txt`, and the schemas of the two forms
and the model. Every dispatch but the documents step's tells the agent to open no `travelers/`
file, `people/` record or `outputs/traveler-documents.md`, and no `outputs/validation-report.md`
that this run did not write, the validator's look at its `schema-version` apart.

**What each agent opens.** `trips/<slug>/trip-context.md`; for a spoke, `trips/<slug>/trip-log.md` and its
own file; and this, under `trips/<slug>/outputs/`, where it exists. Where a row and the agent's prompt
differ, the prompt is right.

| agent | opens |
|---|---|
| activities, food, nightlife | `traveler-model.md`, `links-reference.md`, `venue-matrix.md` |
| transport | `traveler-presence.md`, `traveler-model.md`, `final-itinerary.md`, the research lists a dispatch names |
| scheduling | `traveler-presence.md`, `transport-brief.md`, `traveler-model.md`; on `ITERATION` and `RESEQUENCING` also `activities-list.md`, `food-list.md`, `event-status.md`, the research lists a dispatch names |
| hub | the spokes' files, the traveller projection, `traveler-presence.md`, `final-itinerary.md`, `event-status.md`, `links-reference.md`, `venue-matrix.md`, `satisfaction-metrics.md`, `cost-estimate.md`, `change-summary.md` |
| validator | the spokes' files, `traveler-model.md`, `traveler-presence.md`, `final-itinerary.md` and the last version kept beside it, `event-status.md`, `links-reference.md`, `venue-matrix.md`, `satisfaction-metrics.md`, `cost-estimate.md`, `destination-shortlist.md`, an older `validation-report.md` for its `schema-version` alone |

**A journey nobody priced.** Where scheduling's line `**Journeys with no row:**` names one, transport runs
once more, before the hub, for those journeys alone. The announcement names that pass and its condition.
A missing owed line is said, and so is a journey still without a price.

**What transport says to the organizer.** Where transport's reply ends in a line
`**For the organizer:**`, the verb that dispatched it shows that line once, as written, at the
run's end, and writes it to no file. It stops nothing.

**Private answers.** Every verb whose chain reaches the validator ends by saying, on every
trip: *Before you share this plan, read the needs section and the reasons in
`outputs/satisfaction-metrics.md` yourself. It is private: don't pass it on.* A need it
shows back to the organizer apart, nothing a verb says or writes speaks of a traveller's
spending limit. Asked of one, or why anything changed, it names that file, unopened, and
gives no reason. What leaves *Reasons* goes unsaid (`ADR-074`).

**An exchange rate** the operator gives goes to the research role as given, with the day.
`replan`, given one or asked for one, runs that role first, on the `**Currency:**` line alone.

**Derived-state freshness — this file's relations, and which verbs observe them.** The
contract's last gate is evaluated **after** resolution, never changes `trip.resolution`, and
no gate may be added that blocks on it. Which relations a consumer evaluates is that
consumer's own declaration; the two below are this file's.

**A verb takes a freshness observation only where its own row's depth cell reads the deepest
gate this file's table declares.** That is the depth cell's stated meaning — the deepest gate
this file runs — applied per verb, and it makes the set of observing verbs a **derivation
from** the table rather than a second list beside it that someone has to keep in step.
Raising a row to that depth admits the verb; lowering it removes the verb; the two cannot
drift apart because there are not two of them. A verb below that depth does not run this
gate, takes no observation, and its `**Reads:**` line says nothing about one. The observation
is **not** lifted to ladder time for the whole file: taken on every invocation regardless of
whether the verb reports it, it would be exactly the unscoped preload on every invocation
that `ADR-007` §2 bound 1 exists to remove.

**Every observing verb either renders the list or announces into it, and its own section says
which.** A verb that renders says so; a verb that announces reports the entries its own run
changed and **names where the full list is reported** instead of rendering a second copy. The
property that matters is that no two verbs both render, and it is stated by each section
about itself — so it is checked by reading the sections, not by trusting a tally kept
somewhere else that the sections could drift away from.

**The observation is of ORDER, never of time.** One listing per relation, newest-first, over
that relation's operands — `Bash(ls:*)` with `-1t`, which is the grant the listing block above
already holds and a second named use of it rather than a widening. The verdict is whether the
derived side is the **first line** of that listing. `scripts/publish-trip-site.sh` resolves a
trip's site by exactly this listing, so this report and that publish resolve the same build
rather than two builds free to differ. **No epoch is read and no duration is computed**, and
that is a defect avoided rather than a preference: the script records that the two `stat`
dialects do not merely differ but **collide**, that the collision yielded a non-comparable
epoch, and that the comparison **errored rather than fired**. An order has no dialect. It also
has no threshold — no *older than N* rule can be written on top of an order, because an order
is not a duration. What order costs, stated here rather than discovered later: a listing
cannot tell a tie from a lead, so two operands sharing a stamp may order either way.
**Whether that state is reachable at all is a property of the filesystem rather than a
constant, and this was measured rather than assumed** — on the filesystem this repo was
checked out on, stamps carry nanoseconds, and a newest-first listing put the later of two
back-to-back writes first in 40 of 40 same-second pairs, with the write order reversed
flipping the verdict in all 40. So a tie is a state a coarser filesystem admits, not one
established here, and the cost above is stated as a bound rather than as an observed
defect. It is tolerable either way **because the output is a
report** — the next observation corrects it and nothing waits on it. It is the first place
where report-only is a property this file depends on rather than a restriction it accepts.

**The verdicts are `BEHIND`, `CURRENT` and `UNDETERMINED`**, compared by **exact token
equality, never by substring**. `UNDETERMINED` is not `UNDECIDED`: the second is the value the
destination gate yields on a placeholder and is an admission value this file's own requirement
table reads, while the first says a measurement could not be made. No verdict token is a
member of any vocabulary a gate admits from — not the lifecycle values, not the modes, not the
destination dispositions, not the gate dispositions, not the resolution values, not the
population roles, not the depth tokens, not the per-event statuses — so a verdict can never be
read as something a row admits.

| relation | the derived side | the source side, by rule | when an operand is not observable |
|---|---|---|---|
| `itinerary-to-build` | the newest `trips/<slug>/outputs/*-travel-site.html` | the trip-scoped paths `site`'s own `**Reads:**` line declares as inputs to the build in the resolved state, read live from that line | `UNDETERMINED`, naming the operand |
| `research-to-placement` | `trips/<slug>/outputs/final-itinerary.md` | the accumulating spoke output files `research`'s agent key already derives, read live from that derivation | `UNDETERMINED`, naming the operand |

**Both source sides are rules rather than lists, which is what keeps them from going stale.**
A later slice giving `site` a new build input adds it to `site`'s own `**Reads:**` line — which
this file's read-declaration discipline already requires of it — and the first relation follows
with no edit here. A spoke a later release adds is admitted by `research`'s derivation and the
second follows the same way. Neither source side is written out here, and neither is counted.

**Four columns, and this table never gains a fifth.** The requirement table's fifth column is
`depth`, and the gate that decides whether a verb runs reads it. This table has no fifth
column and in particular **no disposition column**: there is nowhere in it for a verdict to be
turned into a `RUN`, a `REDIRECT` or a `REFUSE`, and making somewhere is the edit this rule
forbids. The four-column shape is self-guarding as well as declared — a fifth cell here would
sit exactly where the checker reads a verb row's depth, which is how a table that is not a
verb table starts being counted as one.

**What `itinerary-to-build` cannot observe** — listed, because a detector that does not say
what it cannot see invites the reader to assume it sees everything.

- **Materiality.** A whitespace fix to an input and a rewritten day are the same observation.
  The report **names the leading source** so the reader can judge; the detector never judges.
- **The reverse direction.** A hand edit to the site moves the build's mtime, so the relation
  reads `CURRENT` while the site now says something the plan does not. It is
  **one-directional by construction.** What catches the reverse is a content-level check —
  `site`'s own round-trip completeness pass — and that runs only when `site` runs.
- **Which element diverged.** File granularity, not element granularity. The round-trip check
  answers that question; this does not.
- **A build that was never made.** An absent operand yields `UNDETERMINED`, and the render
  says no site has been built. It is **never `BEHIND`**: *never built* and *built and behind*
  are different conditions with different remedies, and giving them one branch is the collapse
  `ADR-007` §2 bound 6 forbids — the bound's own words are that absence is a different
  condition and *is never the same branch*.
- **Anything about publication.** The relation stops at the local build.
- **Which build is the published one.** Two builds can coexist after a destination rename. The
  rule takes the newest, which is the member the publish script takes — so where the older one
  is deployed, this reports on the other build, and the report and the publish at least agree
  about which build they mean.

**What `research-to-placement` cannot observe.**

- **Whether the appended research is worth placing.** An append recording *nothing new found*
  reads the same as an append carrying eight venues.
- **Which append is unplaced.** File granularity again: the file accumulates dated sections and
  a listing does not see inside them.
- **A considered-and-rejected append.** The relation clears here — the itinerary is
  replaced on synthesis, so a pass that read the research and deliberately placed none of
  it still moves the itinerary to newest — but it clears as a **stamp** result rather than
  because the placement was checked, which is weaker than *correct by construction*. What
  it compares is when each operand was last written, never whether the derived side took
  the source in, and the two come apart in **both** directions: a copy whose stamp lands
  after the source while its content predates it reads `CURRENT` with the research
  unplaced, and a source restored with its stamp preserved reads newest and yields
  `BEHIND` on research already placed. **Ordering fidelity is the gap**, and the tie named
  above is only its narrowest case.
- **A clearance for the wrong reason.** Any write moving the itinerary's mtime clears the
  relation, a hand edit included. Declared rather than defended.
- **Anything before the first synthesis.** No itinerary yields `UNDETERMINED` for the **whole
  relation**, not `BEHIND` for every spoke — which is what keeps it quiet on a trip nobody has
  planned yet instead of reporting the entire roster as unplaced. Bound 6 again, and for the
  same reason.
- **A spoke output that is a gate result rather than research.** A stub written to record that
  a gate found nobody holding a desire is newer than the itinerary and reads as unplaced
  research.

**No verb of this file branches on a freshness verdict, and none adds a gate that blocks on
one.** This is the file-scope form of the report-only rule the contract's last gate states, and
it sits in the standing clause because it has to bind verbs that do not exist yet. Rendering
**by case** is not branching: a verdict may choose which sentence is printed, and may not
choose whether a verb runs, what it dispatches, what it writes, or where it writes. No verdict
reaches a stop, a refusal, a redirect or a write — not as a condition, not as a value
interpolated into a path, and not as the reason given for one.

**Why blocking is not merely unused here, with the weak part named too.** The gate is evaluated
after resolution, so every disposition that decides whether a verb runs has already been
produced, from evidence a verdict plays no part in — there is no ordering in which a verdict
reaches one. Making such an ordering would mean rearranging the ladder, and the ladder is
stated in exactly one place that no command file restates or amends. The declaration above has
no field a disposition could occupy and never gains one. And every path either relation
observes lives under `<data-root>/trips/<slug>/`, never inside the engine —
so **a checkout contains no operand**, and a freshness gate cannot be built in the place this
repo makes checks authoritative, there being nothing there for it to fail on. What none of that
reaches is the sentence *"where the build is behind, stop"* written into a verb section by a
later author. The rule above forbids it in prose, and prose is what this file has until a
verb-section parser asserts that no command file puts a verdict token in a conditional yielding
a stop, a refusal or a redirect. That assertion is named here as the residual — not claimed as
already made.

**An act on a verb the operator did not type runs only after a confirmation that names the
verb and its target, answered before the act.** The verb is the token in this file's
requirement table. The target is the operand that verb's own `## <verb> <signature>` heading
declares and, where it declares none, the trip `E1` resolved. Inference may reach such a
verb, may name it and may prepare it; it may not act on its own selection. Where a verb's
own section already states a confirmation shape — an echoed outgoing-to-incoming pair, a
preview over a source's own answered set, a typed identifier, a display name beside a member
count — that shape stands unchanged and this rule is added beneath it, never substituted for
it. **A verb is outside this rule where its own `**Reads:**` block declares each of three
things: that it writes nothing, that it dispatches no agent, and that it performs no act
whose effect lands outside the trip's own files.** That is the inference line
`reference/adr/ADR-007-command-entry-point.md` § 1 draws, read here rather than restated; a
block declaring none of the three leaves its verb inside this rule, because a property
nobody has declared is not one this rule may assume. **This rule is followed, not
enforced.** No frontmatter key expresses a boundary finer than the file, the tool lists are
turn-scoped and gate tools rather than acts, and no arrangement of them makes a confirmation
happen — so the strength here is the strength of a rule, which is what § 1's amendment
states and is the whole of what this file claims. A confirmation is what an inferred
selection needs **before** an act the bounds already permit. It is never what makes an act
they forbid available: it admits no `ALLOW_PLAINTEXT`, no `--yes` to `unpublish`, and no
overwrite or deletion of existing trip content, each of which the publishing and overwrite
paragraphs above and `ADR-007` § 2 forbid unconditionally.

**A run nobody can answer writes only what its verb writes without asking.** A run is
non-interactive where no later message can reach the session: print mode, or a scheduled task.
An answer arrives only in a later message, and `allowed-tools` clears when one does
(`reference/adr/ADR-007-command-entry-point.md` § *Context*). So where a verb's section
reaches a write without asking anything, the write runs in this turn, under this turn's
grants, because typing the verb is what asked for it. Where the section asks first — a
question, a choice of routes, a confirmation, a typed token — the verb stops there: it names
what it would have asked, writes nothing past that point, and takes no default, no assumed
answer and no flag in the answer's place. What it wrote before that point stands, and it says
so. A write the harness denies is relayed as a denial and never reported as done. **A session
need not recognise print mode for this to hold**, because a question nobody answers writes
nothing either way, and a verb's own non-interactive row stands, and stops no later than this
rule would. `reference/adr/ADR-051-a-verb-runs-until-it-asks.md` records the decision; this
rule is its operative statement. **This rule is followed, not enforced.**

## Selecting the verb

A literal lookup. Every step below is lexical, and the matching step — step 4 — has a
terminal else-branch, which is what separates a lookup from a classification.

1. Take `$ARGUMENTS` as a literal string.
2. Remove `--trip` together with the value that follows it, from wherever in the string it
   appears — it is accepted in any position. `--trip` is a contract-level token: it is
   removed before the verb is selected and it is passed to no verb. A `--trip` with no
   value after it is a malformed invocation — say that `--trip` was given without a slug,
   give the command again with `--trip <slug>` in it, and stop.
3. The verb is the first remaining whitespace-delimited token, ASCII-case-folded. If no
   token remains, the verb is `status`.
4. Match that token by **exact string equality** against the recognition set: the verbs of
   this command named in `CLAUDE.md` → Step 1, in the `Command` column, whose cells render
   as `` `/trip <token>` ``. Read that column now — from context when this repository is the
   workspace, otherwise from `${CLAUDE_SKILL_DIR}/../../CLAUDE.md` (`reference/load-class-model.md` § 2 states why an
   installed engine cannot assume it is loaded). Not a
   prefix match, not a nearest match, not a fuzzy match, not a substring match.
5. Everything after the verb token is that verb's argument string. Do not interpret it
   here.

Never infer the verb from the wording of the request, from the trip's mode, from which
files exist, or from anything other than the token step 3 produced.

The recognition set and the set this file implements are read from different places and
neither is derived from the other, so they are not guaranteed to coincide — they may agree
exactly at any given revision, and that agreement is an observation rather than a
guarantee. The recognition set is `CLAUDE.md`'s Step-1 `Command` column; the
set this file implements is the requirement table above. Both are read live, so a verb that is
recognised but not yet implemented is a fact this file reports rather than a fact it
records, and neither set is written down here as a number.

`trip.slug` is the directory name exactly as `E1` spelled it. The `--trip` value is a
selector matched against the members `E1` listed — it is never a path component, and no
path is ever built from it on this command.

## When the token is not a verb of this command

This refusal happens before the gate ladder runs — before its first gate — so no trip
state has been established and none is asserted. It sets no `trip.resolution` and no
`trip.stop_gate`: those are outputs of a ladder that did not run, and giving this refusal
a gate id would widen the contract's field set. Say nothing about whether a trip exists,
which trip is active, or what mode it is in.

Render exactly this, and nothing else:

1. The token, verbatim, as the user typed it.
2. The verbs of this command, read live from Step 1's `Command` column — not from a list
   written into this file.
3. One sentence naming the engine's guided-entry surface at its root — the surface that
   takes a request in ordinary words and answers with the verb that serves it — and saying
   that it names a verb and runs none. Name no verb in that sentence.
4. Stop.

On this path, do not guess. Do not offer a near-match suggestion — no "did you mean" — for
a suggestion is a classification with an extra step and a reflexive accept, on the least
inspected path in this file. Do not fall back to any pipeline verb. Do not infer a verb
from the wording of the request.

## When the verb is recognised but this revision does not implement it

A distinct outcome from the one above, and it must not be collapsed into it. The token
matched the recognition set, and it names no row of the requirement table in this file.

Name the verb, say that it is recognised and that this file does not implement it at this
revision, and stop. Do not give a reason drawn from the resolved trip state: the resolved
state is not why, and naming it would be a false reason.

## status

**Reads:** the blocks above, and — for the freshness report alone — one
newest-first listing per relation this file declares, over that relation's operands under
`trips/<slug>/outputs/`, taken at verb time with `Bash(ls:*)`. That listing is a filesystem
observation and is therefore declared here: under the definition the rest of this file uses,
an observation of a path is a read, so a verb that takes one says so rather than saying
nothing. **It is the only path observation this verb takes, it observes order and never
content, and it feeds the freshness report and nothing else.** In particular the **verb index
takes none**: the index is evaluated against the resolved record and this file's own
requirement table, never against which artifacts exist, so a probe taken on its behalf would
have it report a state it does not claim to report. That prohibition is the index's, and it is
scoped to the index by the reason that gives it — a scope this line states rather than leaving
to be inferred from a wider silence. It does not read
`trips/<slug>/trip-context.md` — the lifecycle, the mode and the destination it renders are
carried **by value** by the record block above, and a read here would give the render a
second source of fields the ladder has already resolved, free to disagree with it. It reads
no **content** under `trips/<slug>/outputs/` and opens no artifact there. It
does not read `agents/<name>.md`, having no agent to supply a prompt to. For
`research-to-placement`'s source side alone it reads the rows of
`reference/data-architecture.md` § 1.1's class table, taken with `Read` over a line range from
its `### 1.1 ` heading and never the whole file, where `research`'s derivation finds them;
that is an engine document and shows nothing of the trip. A table that cannot be read makes
that relation `UNDETERMINED`, naming the file.
**Reading a column live is not reading a file.** Step 1's `Command` column and this file's
requirement table are taken from what is in context — this file's body is the body being run,
and `CLAUDE.md` is loaded beside it when this repository is the workspace; an installed engine
opens `${CLAUDE_SKILL_DIR}/../../CLAUDE.md` for that column instead, a read the installed
form adds beside the contract read every invocation makes — so *live* there names a read of context, or of that one file. **Dispatches no agent**, so it attributes no
agent read either: `trips/<slug>/trip-log.md` is read on neither side of that attribution,
there being no second side. **It writes nothing and runs no script, so it performs no act
whose effect lands outside the trip's own files.**

Read-only, and read-only as a rule this verb follows.

`status` is exactly two renders, mutually exclusive, selected by `trip.resolution`.

**`STOPPED`** — render the stop the contract produced: what could not be established, and
the remedy, in the terms the contract states for the gate that stopped. Add nothing,
interpret nothing, and assert no conclusion the gate did not observe.

The listing of trips on an ambiguous population is one of these renders. It is the
contract's own trip-population disposition, rendered — not a behaviour `status` owns. So
are the create pointer on an empty population, and the refusal when a supplied `--trip`
matched no member or matched more than one. These belong to the contract rather than to any
verb, so `status` renders what the contract produced and adds nothing of its own. What a
sibling command renders is that file's to state, not this one's.

**`RESOLVED`** — render, in this order:

1. The trip: `trip.slug` and `trip.destination`.
2. `trip.lifecycle`.
3. `trip.mode`, with one line on what that mode covers.
4. The verb index, below.
5. The freshness report, below the index.

`status` is where `trip.freshness` is reported, and it renders the **whole** list; the verbs
that announce into it report only what their own run changed. The report comes **last**, for a
reason rather than by habit: everything above it is evaluated against the resolved record and
this file's own table, both already in context, while the freshness report is the one part
derived from observing the filesystem — and folding an observation-derived list into the
ordered render above would put two evidence bases in one list. Placing it last also makes
graceful degradation structural instead of a rule someone has to remember. **Where an
observation cannot be taken, the report says so and everything above it is unaffected:** a
failed observation costs the freshness report and nothing else, and never turns a `RESOLVED`
render into a stop.

### The verb index

Evaluate the requirement table in this file against the resolved record, using the same
predicate the dispatch above uses. Read this file's own table — do **not** derive the
index from `CLAUDE.md`'s Modes table and do **not** derive it from the agent roster. Those
answer which agents run, not which verbs this command runs; joining them would produce an
advisory list that can disagree with what the verbs actually do. Reading the same rows the
dispatch reads is what keeps the index from advertising a verb the **table** would then
refuse. It is not a guarantee of no refusal at all, and claiming one would be false: a verb
the table admits can still stop inside its own section — `check` where no itinerary exists,
`site` in a plan mode with no destination, `research` on an agent key that matches nothing. Those stops are the verb's own, declared in
its own section, and they are not the index disagreeing with the table.

Order:

1. The rows that `RUN` for this resolved record — lead with them. That is the answer to
   "what can I do next".
2. The rows that `REDIRECT`, each naming the command it redirects to.
3. The rows that `REFUSE`, each with the reason from its own row, so the index never goes
   silent on a verb this file's table declares. **Where the unsatisfied cell is `lifecycle`
   — the resolved trip is `ARCHIVED` and the row left that cell at `G7`'s `ACTIVE` default
   — the reason carries its remedy: name `/trip-decommission reopen` as what returns the
   trip to `ACTIVE`.** Name it once for the set rather than once per row, and **name it
   without running it**; it is the same remedy `/trip-decommission`'s own `G7` render names
   for the same cell, which is why it is stated here as that command's rather than as a
   behaviour this one owns.

Then name the Step-1 rows whose `Command` cell carries an `EXCLUDED:` marker, read live
from that table rather than listed here — those are the actions to just ask for, and they
are stated rather than left as a gap.

The index spans this file's table: a verb Step 1 declares and this file does not implement
holds no row here, so the index does not list it. That is not the surface going silent on the verb — typing it reaches *When the
verb is recognised but this revision does not implement it*, above — it is the index
declining to advertise what this file does not implement.

`status` declares `lifecycle: ANY` deliberately, rather than leaving that cell to its
default. Orientation is precisely what an archived trip still needs, and on such a trip
the rest of this file's table refuses on the `lifecycle` cell — seven of its nine rows read
`ACTIVE` at this revision. That is conduct, not construction: **nothing grades this column but
the `site` row's cell**, which `scripts/check-round-trip.sh` holds to `ACTIVE` because
`reference/site-layout-spec.md` § 9.2 declares `ARCHIVED` a non-row of the render table. The
taxonomy guard reads the verb cell and the contract guard the depth cell, so any other row
appended later could carry `ANY` and no check would react. Stated as a count at a revision rather than as
a property of the table, because the universal form is false the first time a slice appends a
row — which is the failure this file's sibling names by name. So the index's third
entry above is where the reopen path gets named, and naming it there is what makes that
true rather than a claim resting on itself. A `status` that stopped resolving the moment a
trip was archived would withhold that answer at the one moment the user most needs it.

### The freshness report

One line per relation this file declares, each naming the relation and its verdict:

- **`CURRENT`** — the derived side is the newest of that relation's operands.
- **`BEHIND`** — it is not, and the line **names the leading source**: the operand that came
  out newest. The detector cannot judge whether the difference matters and does not try. The
  reader can, and naming the operand is what lets them.
- **`UNDETERMINED`** — an operand could not be observed, and the line **names which one**.
  This is its own verdict and is never reported as `BEHIND`: an artifact never produced and
  one that exists but trails its inputs are different conditions with different remedies.

**A verdict is added in the list above, and nowhere else** — the admission duty of
`CLAUDE.md` § *Rules over an enumeration*; `reference/channel-and-engagement-model.md` § 3
repeats the list as a registered repeat, held to it in both directions on every push, and says
what a red there asks when the list changes.

Render **every** declared relation, the ones reading `CURRENT` included. A report printing
only its complaints would leave the reader unable to tell a relation that came out clean from
one that was never evaluated, which is the same silence this file refuses elsewhere.

**State the boundary of what this covers, in the report itself.** `trip.freshness` is a
property of **the resolved trip's own artifacts**. It carries no publication state and asserts
nothing about whether anything is published, or about whether what is published matches what
is here. That is not politeness. The contract's stop-message rule forbids asserting a
conclusion the gate did not observe, and a freshness report reading clean while a months-old
build sits deployed is that same shape with the sign flipped — the reader takes *nothing is
behind* for *nothing is out of date anywhere*, which nothing here established. These relations
reach the local build and stop; whether a published site matches it is answered where
publication is resolved, and not here.

**Nothing is announced from this report but the report.** No verdict selects a remedy to run
and no line of it says a command will be run on the user's behalf. Where a verdict has an
obvious remedy the report may **name** the verb that supplies it — the way this file names
verbs everywhere else — and stop there.

## What was said before a first plan

`plan`, `replan` and `reorder` each start here, once the gates let the verb run and before they ask
anything, write anything or start an agent. `/trip-new` keeps the firm facts a person said before the trip
existed on one line of the trip's log. Until they are in the trip's own file, a plan can miss them.

1. Run `ls -1 "<data-root>/trips/<slug>/outputs/final-itinerary.md"`. Where it finds the file, the
   trip has a plan: skip the steps below.
2. Run `grep -m1 '^\*\*Said before the trip was made:' "<data-root>/trips/<slug>/trip-log.md"`, and
   read nothing else of that file. Where no line comes back, or there is no such file, skip the steps
   below. A file that is there and cannot be read is neither: say so, start no agent, and ask whether to
   go on without it. In a run nobody can answer, say so and end.
3. Look for each thing in quotation marks on that line, in the blocks of `trip-context.md` that
   `/trip-record fact` and `/trip-record group` write: for example `## Logistics`, `## Accommodation`,
   `## Hard Constraints`, `## Budget Posture`, `## Locked Elements`, `## Notes for All Agents`, and
   `Travel mode` and `Subgroup notes` under `## Group`. It is there where one of them answers all of the
   same question outside square brackets, in any words: both days and not the first alone, an amount and
   not a tier. Where the two differ, the trip's file is right, and the thing is there. Where everything
   is there, skip the steps below.
4. Show what is not there, in the person's own words, and the line that saves it, filled in:
   `/trip-record fact --trip <slug> "<their words>; <their words>"`. Say that a thing it has no place for
   goes the same way as `"note for all agents: <their words>"`, with those opening words for each. Say
   that a plan made now can miss it. Where it holds an amount, add: *"The budget guides what the plan
   picks. Nothing checks that the plan stays under it."* Ask whether they want to send that line first
   and then type this command again, or to go on without it. Start no agent and write nothing until they
   answer. Ask for nothing to be said again.
5. In a run nobody can answer, show the same words and the same line, say that no agent was started
   and nothing was saved, and end.

## plan

**Reads:** first, what § *What was said before a first plan* reads, and beyond that, `agents/<name>.md` — the prompt of each agent this verb dispatches, the path taken
from that agent's own row in `CLAUDE.md`'s roster and read to supply that agent's
instructions; `trips/<slug>/trip-context.md` — the `## Mode` block alone, read before it is
written because `Current mode` and `Mode notes` are replaced in one act and the outgoing
`Mode notes` is echoed before it goes. It reads no other block of that file and does not
re-read it for the trip's mode or destination — the record block above carries both by value.
Its other reads are the placing script's and the traveller projection's (§ *Standing clause*), the
last for the hub. Every other artifact under
`trips/<slug>/outputs/` is read by the agents that consume it, and a read here would give the
itinerary a second reader with no write to justify it. **Agent reads, attributed:** the documents step
reads `trips/<slug>/travelers/*.md`, `<store-root>/people/<person-id>.md`, the durable record a
file's `person:` line references, and the survivor where that record is a `merged-into:` stub,
`trips/<slug>/trip-context.md` and `trips/<slug>/outputs/traveler-documents.md`, the file it is about to
replace; enrichment's reconciler is given the placed answers and reads `trips/<slug>/trip-context.md`
and, where the script calls it `current`, `trips/<slug>/outputs/traveler-model.md`, the model it is
about to replace, read before it rebuilds it, for the `[THIRD-PARTY]` entry and each stand-in it
carries forward, and `trips/<slug>/outputs/traveler-presence.md`, read
before it rebuilds that file so the rebuild can say what will not survive it; its research role and
setup seed read
`trips/<slug>/trip-context.md` alone; every other agent, what § *Standing clause* lists.
**Dispatches** enrichment twice — its reconciler role, then its research role and setup seed,
given `trips/<slug>/trip-context.md` and nothing else, not `trip-log.md` — with the documents step
ahead of the first of the two, then the spokes § *Modes* admits for the resolved mode, the hub, and the validator where that mode runs it —
each in the role or roles its roster row states, each writing exactly the file or files that
row names and nothing else.
**Non-interactive: the standing clause's *run nobody can answer*.**

**The chain is § *Modes*' to decide, not this section's.** Read the resolved mode's row there
and dispatch what it says runs, in the pipeline order § *Dispatching agents* states. The
announcement obligation in the standing clause applies to this verb: the resolved mode is the
condition that admits each member, so the announcement names the mode, names each member, and
names the members § *Modes* withholds at that mode. Enrichment's entry names each role its
roster row states, and names `trips/<slug>/outputs/traveler-model.md` and
`trips/<slug>/outputs/traveler-presence.md` as the files its reconciler role rebuilds, so a run
that refreshes them says so before its first dispatch. The documents step and the reconciler are
steps 2 and 3 of `reference/model-rebuild.md` § *The rebuild*, and its step 4 decides whether the
chain goes on. Where the reconciler did not write both its files, or leaves a model that is not
`current`, the chain halts there: no spoke, no hub and no validator is dispatched, whatever model is
on file, and the operator is told what is not taken in. **The reconciler leg returns what its
rebuild of the presence file did not keep** — every line whose value changed, outgoing then
incoming, and every entry it removed, by its heading and with its lines, or that it created the
file — stated before its own write; render it once that leg returns.
`reference/adr/ADR-028-derived-planning-day-block-owners.md` § 2 decides this announce. **It
returns as well each stand-in its rebuild of the model keeps or ends** — a need or desire the
operator gave for a traveller — with what it holds and what ended it (`agents/00-enrichment.md`
§ *Missing or blank profile*), with what the publish guard no longer does for a need whose person has
now filed, and each row or line of `## Group` it says holds a need, by its
place: render those with it, say what changes one as `/trip-record travelers` does, and where it
names none, say nothing of it. Where the reconciler asks which row an entry is, it has written
nothing, so the chain halts as above: show the question the same way, and send the answer with the
next dispatch. In a run nobody can answer, what it names is a report and adds no stop
(`reference/adr/ADR-049-what-a-rebuild-owes.md` Decision 4). **The dispatch carries the
operator's stand-in:** each need and desire the operator states, corrects or takes back in this
run for a traveller the roster names whose entry does not carry `[THIRD-PARTY]` goes to the
reconciler as the operator-provided stand-in that section admits. So does their word on an entry
the reconciler shows by its place — whose it is, that it is no row's, or what of it to correct or
take back — and that a traveller is not travelling. A stand-in needs no restating, but for what the
first rebuild of an older model names as not kept: a rebuild keeps a need until the operator ends it
or the traveller states the same one, which then stands as theirs, and a desire until the operator
ends it or the traveller states one of their own. A member whose entry carries `[THIRD-PARTY]`,
rostered or not, is `/trip-record person`'s, and this carries nothing for them.

**Append and replace discipline.** Each spoke appends to its own output file under a new dated
section and rewrites, reorders and deletes nothing. Where the hub replaces
`outputs/final-itinerary.md`, the version being replaced is preserved as the numbered
predecessor § *Output Versioning* names before the replacement is written — bound 5's
preserve-first shape, not an exception to it.

**The mode.** The value is `ITERATION`: § *Modes* describes it as an existing plan the user
wants changes to, which is what a completed plan leaves behind. The artifact that makes the
transition observable is `trips/<slug>/outputs/final-itinerary.md`, produced by the hub leg.
Apply the placement rule: the `ITERATION` behaviours § *Modes* names — the hub's equity-aware
disruption recovery and the validator's recovery-equity check — are gated on a **disruption
recovery**, which this run is not, so no leg of this chain reaches one. It is not that the hub
and the validator never branch on `ITERATION`; they do, and `replan`'s section places its
write ahead of exactly those legs. And the validator still to run must run under the outgoing
mode — the full pass § *Modes* assigns it there, not the changed-days pass it would run under
`ITERATION` — so advancing before it would re-mode the validator into a pass it is not making.

**Where it writes no mode.** In `IDEATION` § *Modes* runs the overview-level form: the spokes
produce overview-level output, the hub answers in its reply and is told to write no plan, and the
validator is skipped. **Show that answer whole. Say that it is for the person asking, not the
group, and was not saved, and name `/trip-record log`** to keep what they decide; do not run it. The
instruction is not proof, so the conditional above decides: **where the hub leg of this run
did not produce `trips/<slug>/outputs/final-itinerary.md`**, nothing this run produced makes
`ITERATION` observable, so `plan` writes no mode and announces none — and says so, naming
`/trip-record mode` as what records a transition whose evidence is a statement only the
operator can make. Where the hub leg did produce one, the transition is observable and the
write lands where the placement rule puts it. `IDEATION` is a state this verb's own row
admits, so that path is entered rather than described, and the same test disposes of a run
that halted before the hub leg.

**`outputs/event-status.md`.** This verb reads it only through the agents it dispatches — the
hub and the validator both read it — and the hub writes it, as enrichment does once at setup
when it seeds the initial `locked` rows its roster row names; each write is its writer's under
*ownership follows the writer, not the caller*. **This verb writes no byte of it.** The
per-event status bound in the standing clause is placed on the dispatch and stated in the
announcement, because this chain reaches the hub.

**Depth.** The row declares `G8` because this verb announces derived-state freshness.
This verb's hub leg replaces `outputs/final-itinerary.md`, which is one relation's derived
side and a source of the other, so it **announces the entries its own run changed** — naming
each relation this run moved and the verdict that relation now carries — and names `status` as
where the whole list is reported, rather than rendering a second copy of it here. Where the
chain halted before the hub leg, or the hub wrote no plan, this run moved neither relation: say that,
and announce no verdict this run did not change.

## replan

**Reads:** first, what § *What was said before a first plan* reads, and beyond that, `agents/<name>.md` — the prompt of each agent this verb dispatches, the path taken
from that agent's own row in `CLAUDE.md`'s roster; `trips/<slug>/trip-context.md` — the
`## Mode` block alone, read before it is written, for the reason `plan`'s section gives. It
reads one other block of that file, `## Accommodation`, and, where a plan is on file, the `*Stay:*` lines
of `trips/<slug>/outputs/final-itinerary.md`. Where that block holds several stays, or the plan has such a
line, it reads the plan's overview and days as well. All of it is for the two conditions below that speak
of a stay or a night, and nothing else. For a substitution it reads the plan's block that holds the place. Where the resolved mode is not already `ITERATION`, it also
reads under `trips/<slug>/outputs/` itself, for the mode test below and nothing else:
`final-itinerary.md`, for whether it exists, taken with `Bash(ls:*)`
as `ls -1 "<data-root>/trips/<slug>/outputs/final-itinerary.md"` before the first dispatch;
and, on a run that dispatches the reconciler, the `## Update signals [DERIVED]` block of
`traveler-model.md` alone, immediately after that leg. That block names a field and never its
value (`agents/00-enrichment.md` § *Profile-change detection*). Beyond that mode test, on a run
whose chain reaches the hub, it takes the traveller projection's reads (§ *Standing clause*), for the hub.
**Agent reads, attributed:** on a run that rebuilds the model, the documents step and enrichment's
reconciler read what `plan`'s line gives for each, `trips/<slug>/outputs/traveler-model.md`, the model it is
about to replace, read for the reason `plan`'s line gives, and `trips/<slug>/outputs/traveler-presence.md`, read before it rebuilds that
file; every other agent, what § *Standing clause* lists.
**Dispatches** enrichment where a changed profile is what triggered the run, in its reconciler
role, with the documents step ahead of it, writing `trips/<slug>/outputs/traveler-model.md` and
`trips/<slug>/outputs/traveler-presence.md` and surfacing what that rebuild did not keep, and carrying the stand-in, as `plan`'s section
states; the spokes the coupling
conditions admit, the hub and the validator — each in the role its roster row states, each
writing exactly the file or files that row names.
**Non-interactive: the standing clause's *run nobody can answer*.**

**What it evaluates before it dispatches anything.** Each coupling condition below, with the
evidence that decided it, announced per the standing clause:

| condition | what its truth makes stale | the agent that admits |
|---|---|---|
| a **zone change** — the change moves an event into or out of a geographic zone the day was built around | the point-to-point leg set the day's routing rests on | transport |
| a **time-anchoring reservation** — the change adds, moves or drops a reservation the day's timing is pinned to | the day's timing framework and the slack around it | scheduling |
| a **day move** — the change relocates an event to a different day | the day-of-week assumptions the placed selections were checked against, and the consecutive-stop legs both the day it left and the day it lands on are priced over | scheduling, transport |
| a **venue substitution** — a placed event's place goes and its slot stays, whoever names the next place | the list of the place's own kind, which holds nothing checked for that slot and date; then the journeys to and from the stop | the research agent of that kind, then transport |
| a **change of stay** — on some night the trip file and the plan on file put the group, or someone the trip file names at a stay, at different places: a stay was added, taken out, re-dated or moved. Both are read by `reference/data-model.md` § *Which stay a night is spent at* | the journeys, windows and order of each day that starts or ends at such a stay | scheduling, transport |
| a **night the plan does not settle** — a day of the plan has no `*Stay:*` line, and by the same section the plan's words do not say where somebody sleeps that night; or its `*Stay:*` line says that the stay is not settled or not recorded, and the trip file now settles that night | the first and last journey of each day that night touches | transport |

**A change of stay finds its own days,** so nobody has to name them. This verb compares, night by night,
the stays the trip file holds with where the plan on file sleeps. The days that differ go into every
dispatch, the hub's included, each with the stay left and the stay reached by place, and with nobody
named. A day the plan itself says is not planned from its stay yet is one of them. A day whose `*Stay:*` line
says that the stay is not settled or not recorded is not: it is of a night the plan does not settle. The days
of such a night go to transport and to the hub, named as that.

**A day the plan already has right admits no agent,** with its `*Stay:*` line or without one; another
condition may still admit one for it. The hub is told, whatever the mode, that such a day keeps its outings,
apart from what this run was asked to change, and gains the lines it lacks. The announcement says which
days are which.

**Where the trip file holds one stay and no day of the plan has a `*Stay:*` line,** there is nothing to
compare: neither condition is evaluated and neither is announced. A stay that only gained its reason
differs on no night, so neither condition admits anything for it.

**A substitute is looked up before it is placed.** The kind is what the operator asks for, else the
block of the plan that holds the place that goes: food for *Food Anchors* or any other meal, nightlife
for *Nightlife*, activities for any other. That agent runs ahead of transport. Its dispatch gives the
slot, the date it has after this change, the place that goes, and any place the operator named.
Transport and scheduling, where they run, and the hub are told the sections it wrote and any place
named. All take their `ITERATION` branch, whatever the trip's mode. Where one refuses, the run stops
there, and the plan on file and a written mode stand. Where the hub replies that it left out the one
named, the run's end says so, and no more. A place that falls out leaves its slot to fill,
unless the operator drops it and asks for nothing, or wants it empty. A place added to an empty slot is
no substitution.

**The admitted set is a set.** Two rows naming the same agent admit it once — a reserved
event relocated to another day satisfies both the time-anchoring-reservation row and the
day-move row, and dispatches scheduling a single time. Where the admitted set holds both
transport and scheduling, they run in that order: `CLAUDE.md` § *Dispatching agents* binds
transport-before-scheduling on **every** verb that dispatches both spokes, and is cited
here rather than restated.

**A condition belongs to that set by satisfying a rule, not by being written into it:** a
condition belongs where its truth makes another agent's output stale, and the agent whose
output goes stale is the agent it admits. A condition a later slice recognises is admitted by
that rule and inherits the announcement and the ceiling with no edit here.

**The floor.** `hub → validator` runs whatever the conditions say. The hub is the roster's
named writer of `outputs/final-itinerary.md` and the primary writer of
`outputs/event-status.md`, and the validator is the roster's named auditor of the itinerary
the hub just produced — so a run that skipped either would leave the itinerary unreconciled
or the status-integrity guarantee unaudited. The announcement names the floor as such.

**The reconciler leg.** A changed profile is what the operator states in this run's argument
text. Nothing here looks for one, so a run that states none dispatches no reconciler, whatever
the traveller files hold — with one exception. This verb asks first what the model on file is
(§ *Standing clause*, *The traveller model*), and an older one is rebuilt whether or not a change
is stated, because no spoke and no hub may be given it. Where a change is stated or the model is
older, the reconciler runs first, ahead of any spoke, as `reference/model-rebuild.md` § *The
rebuild* orders it, and where its step 4 does not let the run go on, no spoke, no hub and no
validator is dispatched, and no mode is written.

**The mode.** The value is `ITERATION`: an existing plan the user wants changes to, with a
changed-profile delta among § *Modes*' triggers. So the write needs a plan,
`trips/<slug>/outputs/final-itinerary.md` shown on file by the probe above, and the first
artifact this run produces that shows the change, named by path in the announcement:

| the leg, in dispatch order | the artifact | what makes it evidence |
|---|---|---|
| the reconciler | `trips/<slug>/outputs/traveler-model.md` | its `## Update signals [DERIVED]` block carries, after a leg that wrote the model, a line above its `###` partition naming a changed need or a changed desire. `skills/trip-record/SKILL.md` § `travelers` owns those two classes and routes them to this verb. A rebuilt model with no such line shows nothing for the hub to recover from. A leg that stopped or declined its write produced no artifact, so a block it left standing is not this run's evidence |
| the spokes the coupling conditions admit | the research they appended | the dated section each one appended |

Nothing else this chain writes is evidence. Apply the placement rule: the hub's equity-aware
disruption recovery and the validator's recovery-equity check both branch on `ITERATION` and
are both legs of this chain, so the write precedes the first of them; and no remaining leg
must run under the outgoing mode, because this run is the iteration. So a qualifying model
takes the write straight after the reconciler, ahead of any spoke, and on a run that also
admits spokes they then run under `ITERATION`; otherwise it lands after the spokes. Writing at
the end of the chain would strand exactly the readers the carve-out exists to reach. On a run
that dispatches the reconciler, the announcement states this test rather than a result.

`Mode notes`, written in the same act, names the artifact by path and then the scope, because
the hub and the spokes read their `ITERATION` scope from it: the change the coupling
evaluation recorded, if any, and on the reconciler's artifact "for the hub, the days its
disruption recovery reaches from the update signals". It names no traveller and no field,
since a `[THIRD-PARTY]` member is never named in `trip-context.md`, and no `locked` or
`firmed` event the user's argument text does not name, since the hub's preservation test reads
this field.

**Where it writes no mode.** No mode is written and none is announced on any path below, and
the floor still runs. Say which path this run reached, and name what the last column names.
`DISCOVERY` and `ENRICHMENT` are states this verb's own row admits, and each path is reachable
from either, so these are branches the verb enters rather than sentences it carries.

| what this run found | why nothing is observable | what the run names |
|---|---|---|
| no spoke admitted and no changed profile stated | the floor runs alone, so this run produced no artifact of its own before the hub leg | `/trip-record mode` |
| no spoke admitted, a changed profile stated, and no qualifying line in a model the reconciler leg wrote | the reconciler ran, but its artifact shows no change for the hub to recover from: no composed value moved, an earlier reconcile already took the change in, or the lines are all a journey facet or `PROFILE MISSING` | `/trip-record mode`, and that where an earlier reconcile took the change in, its signal is gone until the next change, because this run's reconcile rebuilt the model without it; where the model on file was an older one, that the rebuild had nothing to compare with, so a changed need this run rests on shows no signal and the mode is the operator's to set |
| no `outputs/final-itinerary.md` on file when this run started, shown absent, not refused | `ITERATION` is an existing plan being changed, and there is none: the hub's patch and both recovery behaviours compare against a prior version | `/trip plan`, and `/trip-record mode` for a transition only the operator can state |

Where more than one row holds, the lowest governs, because the plan is what the write needs
first. A path no row names takes the standing clause's test: no artifact, no mode.
`/trip-record mode` is named because a transition with no artifact behind it rests on a
statement only the operator can make, which is that command's evidence and its territory.
Where the resolved mode already reads `ITERATION`, the value would not change: nothing is
written, nothing further is named, and neither of the mode test's reads under `outputs/` is taken.

**`outputs/event-status.md`.** Read through the agents this verb dispatches — the hub and the
validator both read it — and on a disruption recovery a `locked → planned` regression in it
**is** the trigger. The hub writes it; that write is the hub's. **This verb writes no byte of
it.** The per-event status bound is placed on the dispatch and stated in the announcement.

**Depth.** The row declares `G8` because this verb announces derived-state freshness.
This verb's hub leg replaces `outputs/final-itinerary.md`, so it **announces the entries its
own run changed** — naming each relation this run moved and the verdict that relation now
carries — and names `status` as where the whole list is reported. It is also the verb
`research` names as what places research, so `research-to-placement` clearing is this run's
observable result and is announced as that rather than as an incidental side effect. The floor
reaches the hub whatever the coupling conditions admit, so a floor-only run still moves both
relations and still announces them.

## reorder

**Reads:** first, what § *What was said before a first plan* reads, and beyond that, `agents/<name>.md` — the prompt of each agent in the chain below, the path taken
from that agent's own row in `CLAUDE.md`'s roster; `trips/<slug>/trip-context.md` — the
`## Mode` block alone, read before it is written, for the reason `plan`'s section gives. It
reads no other block of that file, and otherwise only the traveller projection's reads,
`trips/<slug>/outputs/traveler-model.md` among them (§ *Standing clause*), for the hub.
**Agent reads, attributed:** what § *Standing clause* lists for each.
**Dispatches** transport, scheduling, the hub and the validator — each in the role its roster
row states, each writing exactly the file or files that row names. It asks first what the model on
file is, and on an older one dispatches nothing (§ *Standing clause*, *The traveller model*).
**Non-interactive: the standing clause's *run nobody can answer*.**

**The chain: `transport → scheduling → hub → validator`.** Each link precedes the next because
of the artifact the next link consumes, not because the order feels right.

- **Transport precedes scheduling** because the scheduler's routing signal is arithmetic over
  the transit table in `outputs/transport-brief.md`. **Re-ordering the days changes which
  journeys exist,** and a run of scheduling alone has only the old ones to read. So the dispatch gives
  transport the order the operator gave, day by day, or says that the planner is to find one.
  What the settled order still lacks comes back to transport once (§ *Standing clause*, *A journey
  nobody priced*). Both take their `RESEQUENCING` branch, whatever the trip's mode.
- **Scheduling precedes the hub** because the hub resequences against the day order in
  `outputs/scheduling-framework.md`. Without that leg it has no new order to consume and would
  derive one, which is a second source for an artifact § *Modes* assigns to scheduling.
- **The hub precedes the validator** because the day-of-week closure pass is against the
  itinerary the hub just wrote. Run earlier it audits the order being replaced; omitted
  entirely, new closure conflicts ship and the resequence's own promise — that only `planned`
  moved — is unproven.

This is also why the resequence is its own verb rather than an argument to `replan`: under a
positional key, `replan scheduling …` dispatches scheduling without transport, on a table
without the new journeys.

**When a link refuses.** The chain **halts at the refusing link, and nothing downstream
dispatches.** The output names the link that refused, its reason, and every link that did not
run. The announcement obligation and the ceiling in the standing clause apply to this verb
unchanged — it dispatches more than one agent.

**The mode.** The value is `RESEQUENCING`. The artifact that makes the transition observable
is the new day order in `outputs/scheduling-framework.md`, produced by the scheduling leg.
Apply the placement rule: the hub's resequence and the validator's full day-of-week pass both
branch on `RESEQUENCING` and are both legs of this chain, so the write precedes the first of
them; no remaining leg must run under the outgoing mode.

**The mode disposition on a refusal, on each side of that placement.**

| the link that refused | the mode |
|---|---|
| a link **before** the write's placement — transport's first pass or `scheduling` | **Not advanced.** The artifact that would make `RESEQUENCING` observable was never produced, so the conditional forbids the write, and no mode is announced. |
| a link **after** it — transport's second pass, `hub` or `validator` | **Stands.** The days *were* resequenced in `outputs/scheduling-framework.md`; the trip **is** mid-resequence, which is what the cell should say. The output names the legs that did not run and names `/trip reorder` as the resume. |

That partition is a property of where the write is placed rather than a rule bolted on, which
is why the placement is the decision and the refusal behaviour falls out of it.

**`outputs/event-status.md`.** Read through the agents this verb dispatches — the hub and the
validator both read it. The hub writes it; that write is the hub's. **This verb writes no byte
of it.** The per-event status bound is placed on the dispatch and stated in the announcement,
because this chain reaches the hub; only `planned` events move.

## research

**Reads:** the rows of `reference/data-architecture.md` § 1.1's class table, taken with `Read`
over a line range from its `### 1.1 ` heading and never the whole file, which the agent key is
derived from; and `agents/<name>.md` — the prompt of the spoke the agent key selects, the path
taken from that spoke's own row in `CLAUDE.md`'s roster. Beyond the question below it reads nothing else: not
`trip-context.md`, whose mode and destination the record block already carries by value, and
nothing under `trips/<slug>/outputs/` — the spoke reads its own accumulated output file and
appending to it is the spoke's write, not this verb's. **Agent reads, attributed:** the spoke
reads what **its own prompt** declares and what the dispatch carries — at minimum
`trips/<slug>/trip-context.md`, `trips/<slug>/trip-log.md`,
`trips/<slug>/outputs/traveler-model.md` and its own accumulated output file, and for some
spokes more: `agents/03-scheduling.md` also declares, in `ITERATION` and `RESEQUENCING`,
`outputs/activities-list.md`, `outputs/food-list.md` and `outputs/event-status.md`. That list
is the spoke's, not this verb's, so it is cited rather than closed here — a spoke's reads are
read from its prompt at dispatch time.
**Dispatches** that one spoke, in the role its roster row states, appending to exactly the
file its `researched` class names. It asks first what the model on file is, and on an older one
dispatches nothing (§ *Standing clause*, *The traveller model*).
**Non-interactive: the standing clause's *run nobody can answer*.**

**The agent key.** Positional — the first token of the argument string, ASCII-case-folded —
matched by **exact string equality** against a set of **tokens** derived live from
`reference/data-architecture.md` § 1.1 and `CLAUDE.md`'s agent roster. The derivation has two
stages, and they must not be collapsed: a filter that yields rows, then a cell that supplies
the token. **Filter § 1.1 to the classes whose `Prov` cell is `researched` and whose `L` cell
is `accumulate-append`. Admit a roster row when its `Agent` cell, ASCII-case-folded, stands as
a whole token in the `W` cell of one of those classes; that class's `Class` cell is the file
the spoke appends to, and that token is the row's key. The token of an admitted row is its
`Agent` cell, ASCII-case-folded.** The filter yields rows; the `Agent` cell yields the
comparand — **a typed key is never compared against a row.** That set is **not written into
this file and not counted**, and it is what keeps a spoke a later release adds from needing an
edit here. Everything after the key is the topic, passed to the spoke and interpreted by it.

**That test decides, and the cells it does not read do not.** The `Output File` cell is the
row's complete write list, so a further file named there leaves the spoke in the key. The
`When to dispatch` cell says when the agent is reached for, not what it produces. `C18`, the
targeted-research class `outputs/<slug>.md`, is `researched` and `accumulate-append` and
supplies no row: its `W` cell reads *the spoke that re-ran*, which is no prompt's id, because
the class has no producer (`reference/schemas/targeted-research.md`).

**Working out the set opens no prompt.** An admitted row's `Agent` cell, case-folded, is its
prompt's `writer:` id, so the set is read from § 1.1's `W` cells and the roster's `Agent`
cells, and the one prompt opened is the one dispatched. `scripts/test-command-taxonomy.sh`
group J holds that equality and this set on every push.

A key matching nothing is **this verb's own refusal**: render the token verbatim, render the
set read live from § 1.1 and the roster, and stop. **No near-match, no *"did you mean"*, no
fallback** — the reasons § *When the token is not a verb of this command* gives hold
identically here. A class table that cannot be read, or that admits no row, is the same
refusal: name `reference/data-architecture.md` and stop. The set is never taken from the
roster's paths instead.

**It places nothing.** The spoke **appends** its research to its own output file under a new
dated section; it rewrites nothing, reorders nothing, and deletes no prior research. Research
that should change *what is placed* is `/trip replan`'s — name it and **do not run it**.

**`outputs/event-status.md`.** **This verb reads no byte of it and writes none.** Whether the
**spoke** reads it is that spoke's own prompt to say, and one of them does:
`agents/03-scheduling.md` declares a read of it in `ITERATION` and `RESEQUENCING` — both
states this verb's own row admits — to hold `locked` and `firmed` events fixed while it
re-times. That read is the
spoke's under *ownership follows the writer, not the caller*, and it is a read: no spoke this
key admits names `event-status.md` in its roster `Output File` cell, so **nothing this verb
dispatches writes it.** This chain does not reach the hub, so the per-event status bound does
not quantify over it.

**It writes no byte of `trip-context.md`.** The carve-out does not admit this verb.

## check

**Reads:** `agents/<name>.md` — the validator's prompt, the path taken from its own row in
`CLAUDE.md`'s roster; `trips/<slug>/outputs/` — the **existence probe** on the itinerary path,
taken only to establish whether there is an itinerary to audit, which is a read and is
declared. It reads no content under that directory itself, and it reads no block of
`trip-context.md`: the audit is the validator's and the constraint set is the validator's read.
**Agent reads, attributed:** what § *Standing clause* lists for the validator,
`trips/<slug>/outputs/traveler-model.md` among it, without `cost-estimate.md`, which only the check
skipped below reads. It never writes `trips/<slug>/outputs/event-status.md`. **Dispatches** the validator alone, in the role its roster row states. **The
dispatch names no output path and instructs the validator, in terms, to write neither of the
two files its own prompt declares** — `outputs/validation-report.md` and
`outputs/satisfaction-metrics.md` — **and to return its findings in the response instead.** On
every trip it skips the budget caps check, because a reply can be passed on.
It asks first what the model on file is, and on an older one dispatches nothing (§ *Standing clause*, *The traveller model*).
**Non-interactive: the standing clause's *run nobody can answer*.**

**No output path, on purpose — and the dispatch has to say so.** § Step 1 states this audit
*"reports findings. No spokes, no hub, no edits."* `agents/06-validator.md` declares its writes
**unconditionally**: `outputs/validation-report.md` under *Output Format*, and
`outputs/satisfaction-metrics.md` — its own sections, read-merge-written — under *Input*.
Neither declaration is gated on a mode or a caller. **Naming no output path therefore
suppresses nothing**: an omission is not an instruction, and the agent's prompt is what the
agent follows. The suppression is an explicit instruction this verb places on the dispatch and
states in its output. A `check` that wrote `outputs/validation-report.md` would be replacing
an existing derived artifact and would owe the preserve-or-announce step bound 5 requires; a
`check` whose dispatch suppresses both writes owes none of it, and that is why the bound is
not engaged rather than satisfied.

**The observable post-condition, and what establishes it.** After `check` on a state its own
row admits, **no file under `trips/<slug>/` should differ** — a diff, not a reading, which is
what makes this verb gradeable by running it rather than by reading this section for the words
*writes nothing*. What establishes it is the suppression instruction above, **followed**:
nothing in the frontmatter and nothing in the dispatch mechanism enforces it, and the two
files the validator's prompt declares are precisely what a failed suppression leaves behind.
A diff showing either of them is this verb's defect and the first place to look.

**Frontmatter does not enforce this, and saying it did would be false.** `disallowed-tools` is
per file, and this file holds `Write` and `Edit` for other verbs. `ADR-007` § *Context* is explicit on
both halves: a command's conduct has to be written as a rule the command follows, never as a
property its frontmatter guarantees; and a tool left off the list is not thereby forbidden —
it routes through the usual permission settings instead. The rule above is the enforcement
this verb has until a verb-section parser asserts a read-only verb's section carries no write
instruction.

**Why the row reads `mode: any`.** It admits `UNSET` deliberately. The audit is against the
itinerary and the constraint set, neither of which is mode-derived. The validator behaviours
§ *Modes* gates to a mode — the recovery-equity check, and the full pass on all days after a
resequence — simply do not fire outside it, which is correct rather than a gap. This verb is
required to leave the trip tree unchanged, so admitting the non-nominal state costs nothing.

**Where there is nothing to audit.** Where the existence probe finds no itinerary — which is
what `IDEATION` leaves behind, a state this row admits — say so, name `/trip plan`, and stop.
Do not dispatch the validator against an itinerary that is not there.

**`outputs/event-status.md`.** The validator reads it and never writes it. **Nothing this verb
dispatches writes it, and this verb writes no byte of it.** This chain does not reach the hub,
so the per-event status bound does not quantify over it.

**It writes no byte of `trip-context.md`.** The carve-out does not admit this verb.

## ideas

**Reads:** `agents/<name>.md` — the Destination Ideation, Enrichment and Documents prompts, each
path taken from its own row in `CLAUDE.md`'s roster; the placing script's reads (§ *Standing
clause*); and the traveller projection's reads (the same section), for the ideation agent, taken once
the reconcile below has written the model. The verb itself does not open `trip-context.md`, whose mode
and destination the record block already carries by value, or the shortlist, which is the agent's to write and this verb
never reads back. **Agent reads, attributed:** the documents step and the enrichment agent, in its
reconciler role, read what `skills/trip-record/SKILL.md` § `travelers` declares for each, cited
rather than re-derived: for the second, the placed answers it is given,
`trips/<slug>/trip-context.md`, `outputs/traveler-model.md`, the model it is about to replace, read
for the reason `travelers`'s line gives, and `outputs/traveler-presence.md`, the presence file it
is about to replace; the ideation agent reads the traveller
projection for the group's leanings, `trips/<slug>/trip-context.md` for the dates and party, and
the frontmatter of `trips/<slug>/outputs/destination-shortlist.md`, read before it is replaced.
**Dispatches, in this order:** Enrichment, in its reconciler role and never the `[ENRICH]`
research role, writing `outputs/traveler-model.md` and `outputs/traveler-presence.md`, with the
documents step ahead of it, as `reference/model-rebuild.md` § *The rebuild* orders them; then
Destination Ideation, in the role its roster row states, writing
`outputs/destination-shortlist.md` alone. That artifact is `rebuilt-each-synthesis`: on a
re-run the agent replaces it with the current ranking rather than appending to it.
**The reconcile runs on every invocation**, so the shortlist ranks the answers on file now,
whether a traveller gave them on this trip's form or on the lasting record that form references.
Where the reconciler did not write both its files, or leaves a model that is not `current`, step 4 of
that rebuild halts the chain there and ideation is not dispatched.
**Non-interactive: the standing clause's *run nobody can answer*.**

**The announcement.** This verb dispatches more than one agent, so the standing clause's
announcement binds it, before the first dispatch: the set is the documents step, the enrichment
agent in its reconciler role and then Destination Ideation, each admitted unconditionally; no coupling condition is evaluated; no
mode transition is expected and none is written; and the per-event status bound does not apply,
because the chain does not reach the hub. It opens with the trip's name, and with `/trip-new` for a
new one.

**What the reconcile hands back.** Once the reconcile returns, render what its rebuild did not
keep as § `travelers` states, the dispatch carrying the stand-in as that section's does: its
*Surface what the rebuild did not keep* paragraph in `skills/trip-record/SKILL.md`, cited rather
than restated here, and the `## Update signals` block enrichment produced. Name no
planning verb for that block: this state holds no plan, so the `/trip replan` that section's
table names for a changed need, desire or window is one this state refuses, and a `PROFILE
MISSING` entry still names `/trip-record profile <name>`. Say once that a change this reconcile
takes in will not signal again, because a later reconcile reads its changes against the model
this one wrote. And say that the documents step's reply calling each traveller's papers `unknown`
is expected while no destination is recorded: it works them out from `## Destination`.

**Why the row's destination cell reads `UNDECIDED`.** A decided destination means the ideation
question is already answered, and running the pipeline anyway spends it re-ranking a settled
choice. On a decided destination this verb refuses and names the verb that does serve the
request.

**It performs no hand-off. It names the hand-off and stops there.** On completion it names the invocations `CLAUDE.md`
→ *Starting a new trip* states for the moment the group picks, **in the order that section
states them and read live from it** rather than copied here. It **runs neither**, and it
**writes no destination**: the ideation agent ends by saying it never writes a destination
into `trip-context.md` itself, and the `## Destination` block is `/trip-record`'s in
§ *Write ownership*. Named invocations in the stated order — not one compound step, and not a
suggestion to *"then set the mode"*. **Where no place was ranked, it names two others:** `/trip-record
profile <name>`, for a place to love or a skip to drop, and then this command again.

**`outputs/event-status.md`.** Not read: this verb runs pre-destination, where no itinerary
and no placed event exists. Nothing it dispatches writes it, and this verb writes no byte of
it. This chain does not reach the hub, so the per-event status bound does not quantify over it.

**It writes no byte of `trip-context.md`.** The carve-out does not admit this verb.

## site

**Reads:** in a plan mode, `trips/<slug>/outputs/final-itinerary.md`, `trips/<slug>/outputs/links-reference.md`
and `trips/<slug>/outputs/venue-matrix.md` — the plan artifacts `reference/site-layout-spec.md` § *How to build it* names as
the site's content sources; `trips/<slug>/trip-context.md` — the names and total of `## Group`,
the dates and the trip-level constraints the hero and overview render, and no other block;
`trips/<slug>/outputs/event-status.md` — the authoritative source
`reference/site-layout-spec.md` § 9.1 names for booking status, *needs booking* flags,
checklist membership and the per-card booking tiers, read because § 3 makes the site a read
surface for status; in IDEATION, `trips/<slug>/trip-context.md` — the names and total of
`## Group` and the trip's own dates, which the hero's pre-plan variant renders, and no other
block — and, while no destination is recorded, `trips/<slug>/outputs/destination-shortlist.md`,
the whole file, which the render table renders in that state alone; and none of the plan artifacts,
which the render table excludes there; `reference/site-layout-spec.md` — the responsive architecture, the card
system, the booking indicators and the § 9 round-trip rules; that same document's § 9.2
round-trip fences, § 9.3 and § 3 component catalog, together with
`agents/05-hub-planner.md`'s itinerary grammar and `agents/destination-ideation.md`'s output template, `reference/data-architecture.md` § 1.1,
`reference/trip-resolution.md`'s `G5` and `G6` and this file's `site` row — read by `scripts/check-round-trip.sh`, the
script the completeness check below invokes, rather than by this verb; the itinerary sources the
`reference/site-layout-spec.md` § *Site References* table names, read as the quality bar rather than as templates;
`trips/<slug>/outputs/*-travel-site.html` — a newest-first listing taken after the build, which
reads the pages' order and none of their contents, for the rule below that leaves `<page>` the
newest, and is no input to the build;
`trips/<slug>/outputs/<page>` — the **existence probe** that selects
creating the site from patching it, and, on the patch route, the outgoing markup read before
it is changed, because that read is what preserves design already approved — within this run it
is the only copy of the outgoing markup there will be, the trip tree living under `<data-root>`,
where this repository holds no copy of it. `<page>` is `<trip.slug>-travel-site.html` while
`trip.destination` is `UNDECIDED`, and `<destination>-travel-site.html` once a destination is
recorded — the stem rule of `reference/adr/ADR-034-site-build-admission.md` § 1 — so the first
build with a destination creates its page rather than patching the slug-named one, which stays on
disk and is not the newest. It does **not** make the no-regenerate rule below
checkable: after the write there is nothing left to diff the result against, so that rule stands
as one this verb follows, not one an inspection of the tree can settle afterwards. It does not read
`trips/<slug>/trip-log.md`: the log carries the reasoning behind choices, and the site renders
what was chosen. **Dispatches no agent** — the site is authored directly, which is why this
verb reaches `Write` for its own output rather than for an agent's.
**Non-interactive: the standing clause's *run nobody can answer*.**

**A build ends with its own page the newest.** Every reader takes the newest
`*-travel-site.html` — the walk, `publish`, `update` and `rotate`, `itinerary-to-build` and
`/trip-publish list`'s `build-to-published` — and a patch
with nothing to change writes nothing. So after any build, and before the completeness check below
runs, list `trips/<slug>/outputs/*-travel-site.html` newest first, `Bash(ls:*)` with `-1t`; where
`<page>` is not the first line, run `touch -c` on `<page>` alone, quoted as that listing printed it.
That moves its modification time and changes no byte, so the page this build stands behind is the
one every reader takes, whichever transition left another page newer — a destination cleared after
one was recorded, or one re-recorded onto an older destination page. The other page stays on disk,
inert, and `Write` stays the only create path: `-c` creates nothing.

**Which states build, and the two that do not.** The row names the five modes and reads `any`
for the destination. **`UNSET` refuses** at `G7`, because the mode cell never reads `any`: say
that the trip's mode is unset, point at `templates/trip-context.template.md` for the field's
shape and permitted values, and name `/trip-record mode` as what sets it. **A plan mode with no
destination stops here**: in DISCOVERY, ENRICHMENT, ITERATION or RESEQUENCING with
`trip.destination` `UNDECIDED` the row admits the verb, and this section builds nothing, because
no plan-phase page is built without a destination (`reference/adr/ADR-034-site-build-admission.md`
§ 1). Name the two remedies — record the destination with `/trip-record destination`, or return
the trip to IDEATION with `/trip-record mode` — run neither, and write nothing.
`reference/site-layout-spec.md` § 9.2 declares that state a non-row of the render table.

**Update, do not regenerate.** Where the site exists, **patch the affected sections** and
preserve design tweaks already approved; `Write` is reached only where the file does not
exist. A regenerate silently drops plan detail and approved design, which is the overwrite
bound 5 forbids, and it takes no licence from the append shape either.

**The notice and the version line are the engine's; this build writes only where they go.**
Every page this verb builds, in every state it builds, IDEATION included, carries
`<!--tp:notice-->` and `<!--tp:version-->`, each exactly once: `<!--tp:notice-->` immediately
after the Hero Section and before the Overview Dashboard, where `reference/site-layout-spec.md`
§ 3 places the Coordination Notice, and `<!--tp:version-->` last, immediately before `</body>`.
The page carries nothing else of either. It holds no coordination notice and no rule or script for
one; the notice's class token, the class § 3's Coordination Notice heading declares, appears nowhere
in it, whether in markup, a style rule, a script or a comment; and its frontmatter carries no
coordination field and no approval field. At each push `scripts/publish-trip-site.sh` fills the two placeholders, in the copy of the
page it pushes and never in this page, from the records it reads: the coordination state and the
date the notice states, the change's number, the approval count and the plan's code. So this verb
reads no record of the publish gate and decides no state, and a rebuild moves no date the notice
shows. A page carrying either placeholder other than exactly once, or carrying the class token, is
held at the push and nothing is pushed; a build that writes the page as this paragraph says clears
it.

**The maps are the engine's; this build writes their data.** Each map is the data block
`reference/site-layout-spec.md` § 3 *Maps* shows, and the page carries `<!--tp:map-->` once, after
its last map and before `<!--tp:version-->`. A page with no map carries neither. After every build
and every patch, and before the listing that leaves `<page>` the newest, run:

```
${CLAUDE_SKILL_DIR}/../../scripts/inline-site-map.sh "<trip.data_root>/trips/<slug>/outputs/<page>"
```

It fills the slot with the engine's map library, in `<page>` and in no other file, and changes no
other byte of it. **On exit 1 the page needs the repair the message names**: make it and run the
script again. A page built before this step existed is one such page: move each of its maps into a
data block, add `<!--tp:map-->` where this section puts it, take out the old map script, stylesheet
and tile address with every call the page makes to that script, and change nothing else.
**On exit 2 nothing was filled**: report the message, and do not present the site as current. Give the
script's last line in the reply whatever it was: no later step notices a page whose slot was never filled.

**The filled slot is about 0.4 MB, so it is never read.** On the patch route, find its line with a
search for `<!--tp:map-->`, read `<page>` by line range up to the line above it, and edit only there.

**The round-trip completeness check, run after every build and every patch.** Every element of
each artifact the build renders — of `outputs/final-itinerary.md`, **every day, and every track of
a split day**; of `outputs/destination-shortlist.md`, every heading — still resolves to a
rendered component or to a **named** exclusion. A dropped element is a defect; additive
site scaffolding with no plan source is not.

**What it runs** — a single invocation:

```
${CLAUDE_SKILL_DIR}/../../scripts/check-round-trip.sh --trip <slug>
```

**`<slug>` is `trip.slug` exactly as `E1` spelled it.** No path is built from the `--trip`
value — the standing clause's rule, applied.

**Append `--data-root <trip.data_root>` to the line above**, using the absolute path gate
`G0-root` resolved. Rooting the script's *path* makes the script reachable; it does not tell the
script where your data is, and the two are different questions. `--root` is the **engine** root
and carries the grammars and the site-layout spec the walk grades against; `--data-root` is the
**trip** root and carries the artifacts it walks and the render. The script defaults `--root` to its own
parent directory, which is correct for an installed engine, so only `--data-root` is appended
here — the same seam `schema` states below for the same reason.

**Append `--state <trip.mode>:<disposition>` to the line above as well**: σ, the state the walk
checks the page's shape against. The disposition is `UNDECIDED` where `trip.destination` is
`UNDECIDED`, and `DECIDED` otherwise — never the destination itself.

**What it reports.** The script's own findings, rendered unaltered. This verb adds no verdict of
its own and suppresses none of the script's. **Where the check does not close, say which element
did not resolve and do not present the site as current.** Where the walk reports the shortlist
unreadable in IDEATION with no destination recorded, name `/trip ideas` as the remedy.

**What the walk does not settle, so a clean run is not read as more than it is.** It grades the
site **after** the write, never the act of writing: the trip tree lives under `<data-root>`, and
this repository holds no earlier state of it to diff against. A clean walk says every element of
the plan found a home in the bytes that are there now. It does not say the patch touched only what
it meant to, and it does not make the no-regenerate rule above checkable.

**It never publishes.** The standing clause binds this verb, and it binds it **as a rule this
verb follows**. `disallowed-tools` **names** the script path, `bash` and `sh` — and what
naming them achieves at runtime is the settled account stated above, and this bound does
not rest on it. What that account gives is all this bound needs: `ADR-007` § *Context* is
explicit that the declaration is turn-scoped, that **durable blocking needs a
permission-settings deny rule, a different artifact this repo does not ship**, and that a
tool left off `allowed-tools` is not thereby
forbidden. So nothing here is unreachable by construction, and saying it was would be the same
false move `check`'s section refuses to make about its own frontmatter. It is unreached because
the rule says so. Where publishing is what the user wants, name `/trip-publish` and stop.

**`outputs/event-status.md`.** **Read** — see the read line above. **Never written**, by this
verb or by anything it dispatches, which is nothing. This verb's one write under `outputs/` is
its own `<page>` — its bytes, its map slot's among them, or, under the rule that leaves it the newest, a modification-time
write to it alone that changes no byte; every other artifact there it reads and does not
write, this file among them. This chain does not reach the hub, so the per-event status bound
does not quantify over it.

**It writes no byte of `trip-context.md`.** The carve-out does not admit this verb.

**Depth.** The row declares `G8` because this verb announces derived-state freshness.
This verb writes `trips/<slug>/outputs/<page>`, which is one
relation's derived side, so it **announces the entries its own run changed** — naming each
relation this run moved and the verdict that relation now carries — and names `status` as
where the whole list is reported.

**The announcement is not the round-trip completeness check and does not stand in for it.**
The check above is **content-level**: it establishes that every element the walk reached
resolved to a rendered component or to a named exclusion. The relation is **order-level**: it
establishes only that the build is not older than the inputs this verb's `**Reads:**` line
declares. A build can be newest and still have dropped an element, and a build can trail its
inputs while faithfully rendering everything it was built from — so neither result substitutes
for the other, and both are run and reported separately.

## schema

**Reads:** `reference/schemas/` — the schema set the check evaluates against, read by the
script this verb invokes rather than by this verb; `trips/<slug>/` — the **existence probe** on
the resolved trip path, taken to establish there is a tree to validate, which is a read and is
declared. It reads no artifact **content** itself: every content read is the script's. It reads
no block of `trip-context.md`. **Dispatches no agent** — the check is mechanical, not a
judgment, so there is no prompt to supply and no finding for a model to reach. **It writes
nothing under `trips/<slug>/` and nothing anywhere else. It runs
`scripts/validate-artifacts.sh`, which grades and reports and writes nothing — so this verb
performs no act whose effect lands outside the trip's own files.**

Read-only, and read-only as a rule this verb follows.

**What it runs** — a single invocation:

```
${CLAUDE_SKILL_DIR}/../../scripts/validate-artifacts.sh --scope dir trips/<slug>
```

**`<slug>` is `trip.slug` exactly as `E1` spelled it.** No path is built from the `--trip`
value — the standing clause's rule, applied.

**Append `--data-root <trip.data_root>` to the line above**, using the absolute path gate
`G0-root` resolved. Rooting the script's *path* makes the script reachable; it does not tell the
script where your data is, and the two are different questions. Without the flag the script resolves `trips/<slug>` against its own parent directory —
the engine, whose store skeleton holds no trip, which is exactly the dependence this contract removes. **The
flag is `--data-root` and deliberately not `--root`**, for the reason `scripts/publish-trip-site.sh`
already states of its own seam: that script has two roots to name, and so does this one. `--root`
is the **engine** root, and it carries the schema corpus the validator grades against —
`reference/data-architecture.md` and `reference/schemas/`, which are engine assets and follow the
script wherever it is installed. Pointing `--root` at your data home moves the corpus to a
directory that has none, and the validator then reports on its own missing corpus rather than on
your trip. **This
instruction is prose beside the fence rather than a longer fenced line, deliberately:** the line
in the fence is the asset-resolution slice's and is left byte-identical, so a regression in either
concern stays attributable to one change. The retained where-to-stand sentences on this
surface are the same pattern, already ratified.

**Keep `--scope dir trips/<slug>` relative.** The scope is a root-relative glob — resolved
against `--data-root` — and an absolute path there yields absolute paths into a relative matcher
— measured equal in count and different in spelling, which is the shape that reads as agreement
while measuring two different things. The root goes in `--data-root`; the scope stays as written.

**Why that script and not the guard suite.** `scripts/test-artifact-schema.sh` is the CI suite:
it takes no arguments and grades the tracked tree, which is the half CI already reaches.
The gap this verb closes is the other half — a trip under `<data-root>/trips/` that no CI
checkout contains and no CI job can see. `scripts/validate-artifacts.sh` is the validator that
suite sources, and its `--scope dir` arm is declared in its own usage as the local-trip arm.
One validator, two call sites, one definition of what conforms; this verb is the second call
site and authors none of it.

**What it reports.** The script's own per-artifact, per-field findings, rendered unaltered.
This verb adds no verdict of its own, suppresses none of the script's, and **never** converts a
finding into a refusal or a redirect.

**An unversioned artifact is not a failure.** An artifact carrying no `schema-version` is read
as version 0 and **skipped**; a *declared* version that violates its schema fails. The rule is
**cited, never restated here** — `reference/data-architecture.md` → *Tolerant read* is its one
home, and a second copy is a second source able to disagree with it. The italic section name is
deliberate: `reference/data-architecture.md` → *The citation-anchor register* sets the quoted
form for the agent prompts it enumerates, and this file is not one of them.

**Where there is nothing to validate.** Where the existence probe finds no `trips/<slug>/`
tree, say so and stop. Do not run the script against a path that is not there.

**It never publishes.** The standing clause binds this verb. The script named above is not
`scripts/publish-trip-site.sh`, reaches no network, creates no repository and writes nothing.

**Why the row reads `lifecycle: ANY`.** The check writes nothing, and an archived trip is
exactly where a reader most needs to know whether its artifacts still parse under the current
schema. Admitting the non-nominal state costs nothing here, which is the argument `check`'s
own section makes for `mode: any`.

**Why `mode: any` and `destination: any`.** Schema conformance is a property of the artifacts,
not of the planning state. A trip whose destination is still `UNDECIDED` already has a
`trip-context.md` and may have traveler profiles, and naming modes would exclude trips whose
artifacts are perfectly validatable.

**Depth.** The row declares `G7`, not `G8`: this verb takes no freshness observation, so it
neither renders the list nor announces into it. Order between a build and its inputs is
orthogonal to whether either conforms to its schema.

**`outputs/event-status.md`.** Read only as one artifact among those the script validates;
**never written**, by this verb or by anything it dispatches, which is nothing. This chain does
not reach the hub, so the per-event status bound does not quantify over it.

**It writes no byte of `trip-context.md`.** The carve-out does not admit this verb.
