# Architecture Decision Records

This directory holds travel-planner's **architecture decision records** (ADRs) — short
documents that capture a significant, cross-cutting design decision: its context, the
options weighed, the decision, and the consequences.

## Convention

- **File name:** `ADR-NNN-kebab-title.md` — zero-padded 3-digit number, assigned
  monotonically. Numbers are never reused or renumbered. A number is taken before its record
  is written: § *Number declarations* states how.
- **Sections:** Status · Context · Decision drivers · Options considered · Decision ·
  Consequences · References. Where a decision opens downstream work, *Scheduling content* below
  says what the record states of it. This list is the expected spine, not a closed set — a record
  may carry further sections, and carrying one is not a divergence to be recorded.
  `scripts/test-adr-conformance.sh` reads the list from this bullet, and its banner states the
  form the bullet has to keep.
- **Scheduling content.** A record states what its decision makes false or necessary elsewhere, and
  schedules none of that work. The surface a decision reaches, the change that surface then owes,
  and a coupling the decision forces between changes — that they cannot land apart, or that one may
  not go live before another, each with its reason — are consequences. Consequences is their usual
  home and no rule of placement: the bound is on what a passage states, never on the heading or the
  list it stands under. A passage is a schedule when it states work assigned to a wave, a release or
  a milestone; work assigned to a card, a slice or a person; or an item named as a unit of the plan.
  Work is assigned where the passage pairs a piece of it with one of those, in whatever words it
  does so — owned by, carried by, tracked under, routed to — and a card here is any tracker item,
  whatever its type. A wave or a card named without pairing work with it — to decline it, or as the
  name of notes or of a record — assigns nothing. An item is named as a unit of the plan where its
  name is that of a slice, a build or a step, and not of what changes. Not a schedule: an item that
  names a surface and the change it owes, whatever list or heading it stands under; a pointer to
  where the plan is kept; an item declined, with its reason; a disposition of a residual; and the
  record, file or decision that carries an obligation. An owner assigned in a table of consequences
  is a schedule. The owner a record names on a residual is outside this bound, whatever it names: a
  residual is what the record itself leaves open or accepts, and its owner stays. A schedule belongs
  to a release plan, which changes when the backlog changes. An Accepted ADR does not change with
  it, so a schedule written into one becomes a second account of the plan, and the stale one. A
  record's own entry into the corpus — its index row, and the change that sets its status — is not
  work the decision opens, and this file's lifecycle and index rules govern it. Where an Accepted
  ADR carries a schedule, removing it removes the schedule alone: the consequences and coupling
  facts written beside it are what this bullet asks a record to state, and they stay, as they did in
  `ADR-023` § *What this decision makes false elsewhere*. *What an amendment may add* below bounds
  the amendment that removes it.
- **Status lifecycle:** `Proposed` → `Accepted` → `Superseded`. An Accepted ADR is
  immutable **as to its decisions** — to change a decision, author a new ADR and mark the
  old one `Superseded by ADR-MMM` rather than editing the original; where only one decision,
  or part of one, changes, the partial form below applies.
- **Amendment — correcting an Accepted ADR without changing a decision.** An Accepted ADR
  **is** edited in place to correct a claim it got wrong, narrow a scope or coverage
  statement, or repair a citation whose target has moved. None of those is a change of
  decision, and none needs a new ADR. The amendment travels with the document: its account takes
  the consolidated-decision form below, and an account written before that form stands where it
  was written — named in the `Status:` line, `amended <N> times` and then a
  `**First/Second/… amendment**` paragraph, as `ADR-008` does, or a dated
  `**Amendment (YYYY-MM-DD, Day) — …**` paragraph in the section it corrects, as `ADR-007` does.
  Say what was corrected and why, and **correct the claim in place rather than softening it**.
  What an amendment may never do is reverse, narrow or re-open a *decision*: that is the
  supersession path above.
- **Superseding one decision, or part of one.** Where a later record supersedes one decision of
  an Accepted ADR, or part of one, and the rest of that ADR stands, the earlier ADR is **not**
  marked `Superseded`: its `Status:` value and its index cell stay `Accepted`, because the record
  is still in force. Three things carry the change instead. The superseding record names, in its
  own Decision section, the record and the decision it supersedes and states that the rest
  stands. The earlier ADR's `Status:` line records the supersession — the decision, the
  superseding record and the date — as an amendment that **records** a decision taken elsewhere
  and takes none itself, the one kind of amendment that may concern a decision. And the
  superseded text is retained as decided, never rewritten, with an inline marker at it pointing
  forward. The `Status:` line is the supersession's account: an amendment that only records a partial
  supersession needs no entry in the `## Amendment history` section described below, though it may
  have one. One that also corrects a claim takes an entry for the correction. Every other amendment
  takes one (`CLAUDE.md` § *Rules over an enumeration*). The supersession is recorded when it takes
  effect and not before: for a rule implemented in code, that is the change that ships the
  replacement. `ADR-009`'s eighth amendment is the first instance of this form.
- **Consolidated-decision form — an amended ADR reads at its current state.** This form is decided
  by [the record on what an Accepted ADR may gain](ADR-042-accepted-record-growth.md), and every
  amendment of an Accepted ADR made after this bullet was added takes it. The amendment's account
  is an entry in a closing `## Amendment history` section, placed after `References`; no new
  account is written into the `Status:` line or into a section, and the corrected claim stands
  corrected in the sentence that makes it. An entry opens `**Amendment (YYYY-MM-DD, Day) — …**`,
  or `**<Ordinal> amendment (YYYY-MM-DD, Day) — …**` where the amendment is cited by an ordinal.
  It names the section it corrected, says what was corrected and why, and quotes the wording it
  replaced where that wording still stands, in the ADR or in an earlier account. Entries stand
  oldest first, and entries of one date in the order the amendments were made. The `Status:` line
  carries the lifecycle value with its date, and the record of each partial supersession. An
  account written before this form stays where it stands, in an ADR amended in either earlier form
  or in both, until a consolidation moves it; an ADR changed with no account takes no entry for
  that history. Consolidating is optional and nothing schedules it: one change moves every earlier
  account of an ADR to an entry and rewrites its sections to what those amendments left in force,
  and it changes no decision. The partial form above governs a partial supersession in every ADR,
  consolidated or not, wherever it and this form differ, and the text a supersession retains stays
  where it stands, with its marker. No consolidation, relocation or reduction of an ADR removes or
  rewords a rejected alternative or the reason given for rejecting it, wherever in the ADR it
  stands.
- **What an amendment may add.** The bound is on what a span states, never on its size: a span an
  amendment adds or rewrites is outside it when it states something a reader must follow that the
  ADR did not already say — a rule, an obligation, a permitted case, an account of a mechanism the
  ADR did not give. A new decision is a new ADR. A correction replaces a false statement with a
  true one, and corrects only a claim the ADR already made; where the true form is settled design
  — a table, grammar, enumeration, procedure, measured boundary or ledger — the correction is one
  sentence naming where that shape is stated, the specification document for its subject under
  `reference/` or the suite group that pins it, and the shape is never restated in the ADR. Inside
  the bound by construction: an amendment's own account; a consolidation's moves; a relocation's
  removal of settled design and its pointer to the home; a rejected alternative recorded with its
  reason; and a removal that reverses, narrows or re-opens no decision and removes no rejected
  alternative. A machine-readable declaration of a decision the ADR already states is admitted when
  it restates exactly what the decision states and adds nothing a reader must follow; a declaration
  that adds a member is a new decision. Settled design belongs in the specification document for
  its subject, which names the ADR that decided it, as `reference/data-architecture.md` § 12 does
  for its own. The amendment rule above, the consolidated-decision form and this bound apply to an
  ADR from its ratification on `main`; a change made before then, while the ADR is `Proposed` or
  accepted only on a release's branch, is revision and not amendment. The practice here is two
  steps: an ADR lands `Proposed`, and a later change on `main` sets `Accepted` with its date in the
  `Status:` line and the index row. An ADR that a release lands `Accepted` is ratified when that
  release merges.
- **When to write one:** for decisions that are cross-cutting or hard to reverse — roster
  or pipeline changes, the secret/publish model, cross-agent contracts. One-line fixes and
  ordinary feature slices do not need an ADR.

## Number declarations

A number is spent when it is published. The convention above forbids reuse and renumbering, so
a record withdrawn after its number was assigned does not give the number back — the sequence
keeps a gap where it stood. That leaves two states a reader cannot tell apart by looking: a gap
somebody decided to carry, and a number that was simply lost.

The fence below is what tells them apart. Each row declares a number the sequence carries as a
deliberate gap, and `scripts/test-corpus-hygiene.sh` group **D** grades the numbering against
it. A number inside the span that no record file occupies and no row here declares is a
finding; so is a row whose number turns out to be occupied, to sit outside the span, or not to
be a number at all. That second direction is what keeps a declaration from outliving the gap it
excepts and becoming a standing exemption for whatever next takes that number.

The same group grades what nothing in this repository previously asserted: that a number is
carried by at most one record file and at most one index row, and that the index below and the
directory around it name the same records in both directions.

Two columns, both required, whitespace-separated — the same shape as the count-assertion
declaration in `reference/data-architecture.md`. A line whose first non-blank character is `#`
is a comment; a blank line is ignored. The left column is the number and the right a single
reason token; a row carrying only a number is not a declaration, and its number still reads
undeclared. Why a particular gap exists belongs in the record that withdrew it, not here.

```adr-number-declaration
# number  reason
020       superseded-record-never-merged
```

`ADR-020` is the only number declared today. It was assigned to the record `ADR-021`
supersedes, on a branch that has since been swept; `ADR-021` § *Costs and residual risks*
carries the account.

**Taking a number.** A number is taken on `main` before the record that will carry it is
written, by a row in the fence below — the *register*. The row is the claim. It reaches `main` in
a pull request of its own, which adds the row and nothing else, and the number is held from the
moment that pull request merges. The number taken is the one after the register's last row. The
left column is that number and the right column the file name the record will have — the name
alone, in the form § *Convention* gives, with no directory before it. The row stands at the foot
of the fence, so the rows read in number order.

**What holds it.** `scripts/test-corpus-hygiene.sh` grades the register against the directory,
in the group it calls the number register: a record numbered from the register's first row on is
a finding unless the row for its number names that record's file. That suite is a required
check. It grades a branch as it was pushed and, where the branch has a pull request open, that
branch merged into `main` as `main` then stood. A record with no row is a finding on the branch
as pushed, whether or not the branch has merged `main`; a record at a number that a row on
`main` gives to another is a finding on the merge. Neither grading is repeated when `main`
moves, and `.github/workflows/corpus-hygiene.yml` states what that leaves open.

**When claims meet.** Rows written for one number on separate branches stand at the same place
in this file, and the host does not merge a branch that conflicts there. The row already on
`main` stands. The later claimant keeps that row, takes the next number, and renames its record
if it has written one. Keeping both rows is a finding, and so is keeping the row on `main` over
a record still filed under its number. Putting the later row in place of the earlier one is not
a finding, because no tree records which row came first: it is what this rule forbids, and what
a reviewer of the change looks for. A row names its record so that the claims meet at all —
rows that said only that a number was taken would be the same line, and would merge as one.

**What a row becomes.** A row is never removed. When the record lands its row stays, and stops
being a hold. A release that renames its own record before it lands edits its own row in the
same change. A row that names another record's file is changed only by a pull request that
changes nothing else, so that the change is the whole of what its reviewer reads. A number whose
record will not be written is not given back: the right column becomes a single reason token in
place of the file name, as a gap declared above carries one. A reason token carries no `/`, does
not end `.md` and does not carry `ADR-` in any letter case; a right column that does is taken
for a file name written wrongly, and is a finding. Group **D** reads the register too, so a
number taken here and not yet landed is not a gap when a later record is numbered above it.
`ADR_NUM_EXEMPT` in `scripts/test-adr-conformance.sh` does not read it: that value has to carry
such a number on every branch that numbers a record above it, from the commit that writes the
record until the change that lands the held one.

```adr-number-register
# number  record
044       ADR-044-record-number-register.md
045       ADR-045-interview-conversation-conduct.md
046       ADR-046-interview-rating-and-engagement-record.md
047       ADR-047-rules-over-an-enumeration.md
048       ADR-048-guard-arm-falsifiability-rule.md
049       ADR-049-what-a-rebuild-owes.md
050       ADR-050-reading-by-shape-as-a-fourth-arm.md
051       ADR-051-a-verb-runs-until-it-asks.md
052       ADR-052-a-body-ends-where-the-browser-ends-it.md
053       ADR-053-a-field-keeps-its-key.md
054       ADR-054-a-roster-row-names-what-its-agent-writes.md
055       ADR-055-a-publish-stands-on-the-live-site-and-runs-alone.md
056       ADR-056-what-a-verb-reads-before-it-acts.md
057       ADR-057-required-check-run-limits-dispositioned.md
058       ADR-058-the-guard-reads-the-page-as-a-browser-tokenizes-it.md
059       ADR-059-the-declared-approvers-approve-the-plan-only.md
060       ADR-060-where-a-trips-own-look-is-made.md
061       ADR-061-what-a-page-writer-can-come-to-hold.md
062       ADR-062-where-a-trips-shape-is-chosen.md
063       ADR-063-what-trip-setup-reads.md
064       ADR-064-one-trip-skill.md
065       ADR-065-who-saves-a-returned-person-form.md
066       ADR-066-when-the-group-and-one-traveller-differ.md
067       ADR-067-a-trip-can-hold-several-stays.md
068       ADR-068-how-ci-gets-faster.md
069       ADR-069-a-rebuild-keeps-a-stand-in.md
070       ADR-070-what-each-trip-record-is-and-how-records-join.md
071       ADR-071-the-trip-command-may-write.md
072       ADR-072-where-an-unnamed-member-starts.md
073       ADR-073-a-shared-rides-fare-is-split-over-everyone-riding.md
074       ADR-074-a-spending-limit-is-checked-in-private.md
075       ADR-075-what-was-said-before-a-trip-exists.md
076       ADR-076-a-comparison-of-places-is-a-reply-not-a-file.md
077       ADR-077-the-page-check-reads-the-card.md
```

Records numbered below the register's first row predate it and carry no row. Why a register,
and what it was chosen over, is decided in
[the record on how a number is taken](ADR-044-record-number-register.md).

## Index

Each record has exactly one row below, in the group for the subsystem it was decided for — the
capability its `Driving work` field names. The [coverage map](coverage-map.md) names, as measured at
`e743113`, the capability each record then present was decided for, the records that otherwise bind
a capability nothing was decided for, the capabilities no record binds, and which specification
documents cite the records that bind them. A new record's row goes at the foot of its group's table,
so each group stays in number order.

### The decision tier and the repository's own rules

| ADR | Title | Status |
|-----|-------|--------|
| [ADR-013](ADR-013-count-assertion-basis.md) | Count assertions carry a re-derivable basis — the four admitted basis forms, and the declared residual | Accepted |
| [ADR-019](ADR-019-discriminating-evidence-rule.md) | The Discriminating-Evidence Rule — an assertion's PASS must require evidence its subject could only have produced by running | Accepted |
| [ADR-042](ADR-042-accepted-record-growth.md) | Accepted records after acceptance — what an amendment may add, the consolidated-decision form, and where settled design belongs | Accepted |
| [ADR-043](ADR-043-required-check-census-parser.md) | The required-check census reads a parsed document — PyYAML on the runner, a marker read from the comment layer, and a refusal wherever it cannot vouch | Accepted |
| [ADR-044](ADR-044-record-number-register.md) | A record's number is taken on `main` before the record is written — a register row that names its record, a required check that grades it, and the shapes it was chosen over | Accepted |
| [ADR-047](ADR-047-rules-over-an-enumeration.md) | Rules over an enumeration — precedence at the rule, one owner for the members, a criterion where the list is what goes stale, and what no check can see | Accepted |
| [ADR-048](ADR-048-guard-arm-falsifiability-rule.md) | The guard-arm falsifiability rule — no verdict guard reaches PASS through a disjunction, graded by group FZ in each guard suite over its own top-level code, with the tautological class declared out of reach | Accepted |
| [ADR-057](ADR-057-required-check-run-limits-dispositioned.md) | What the census decides of a required check's run — a path filter and a branch pattern refused, a computed advisory context accepted with an owner, and every `uses:` line in a required job pinned to a commit, superseding ADR-043 D5 and D7 in part | Accepted |
| [ADR-068](ADR-068-how-ci-gets-faster.md) | CI gets faster by doing its work once and side by side, and a test goes only on proof | Accepted |

### Data architecture

| ADR | Title | Status |
|-----|-------|--------|
| [ADR-009](ADR-009-data-architecture.md) | Data architecture — entity identity, serialization, publishability, topology, schema evolution | Accepted |
| [ADR-070](ADR-070-what-each-trip-record-is-and-how-records-join.md) | What each trip record is, which key finds it, and how records join, superseding ADR-009 Decisions 2 and 3 in part | Accepted |

### Commands, installation and the trip lifecycle

| ADR | Title | Status |
|-----|-------|--------|
| [ADR-007](ADR-007-command-entry-point.md) | Command entry point — surface shape, privilege boundary, and taxonomy ownership | Accepted |
| [ADR-021](ADR-021-installable-capability.md) | The trip engine is an installable capability, not a folder you open | Accepted |
| [ADR-051](ADR-051-a-verb-runs-until-it-asks.md) | A verb runs until it asks — what a run nobody can answer writes, stated in each command file's standing clause, cited by every verb on the declared-intent side, and holding whether or not a session recognises print mode | Accepted |
| [ADR-056](ADR-056-what-a-verb-reads-before-it-acts.md) | What a verb reads before it acts — the contract its citation line names, once per invocation; the charter on the step that names it; a dispatch roster counted one hop out | Accepted |
| [ADR-064](ADR-064-one-trip-skill.md) | One trip skill — a plain yes plans and saves; publishing and erasing stay typed | Accepted |
| [ADR-071](ADR-071-the-trip-command-may-write.md) | The trip command may write, and each verb says whether it does, superseding ADR-007 § 1 in part | Accepted |
| [ADR-075](ADR-075-what-was-said-before-a-trip-exists.md) | What was said before a trip exists is shown, and saved on a yes | Proposed |

### Planning — research, the itinerary and its cost

| ADR | Title | Status |
|-----|-------|--------|
| [ADR-001](ADR-001-nightlife-agent.md) | Dedicated nightlife agent — placement, boundary, coverage | Accepted |
| [ADR-011](ADR-011-per-traveler-cost-estimation.md) | Per-traveler cost estimation — a new in-model class, and the one field the entry marker admits | Accepted |
| [ADR-018](ADR-018-cost-estimation-method.md) | Cost estimation method — the commitment axis, the C13 read edge, and ADR-011's three deferred questions | Accepted |
| [ADR-028](ADR-028-derived-planning-day-block-owners.md) | Owners for the derived planning-day blocks — the trip window to the verb that records its inputs, and each traveller's window to a presence file the reconciler rebuilds | Accepted |
| [ADR-049](ADR-049-what-a-rebuild-owes.md) | What a rebuild owes — bound 5 read per unit: a unit no surviving input can rebuild is preserved or named before the write, and erasure is the bound's one exception | Accepted |
| [ADR-054](ADR-054-a-roster-row-names-what-its-agent-writes.md) | A roster row names what its agent writes — the enrichment row's `Output File` cell names the presence file, superseding ADR-028 Decision 4 in part | Accepted |
| [ADR-062](ADR-062-where-a-trips-shape-is-chosen.md) | Where a trip's shape is chosen — a step of its own before the plan, settled once four facts are stated | Accepted |
| [ADR-067](ADR-067-a-trip-can-hold-several-stays.md) | A trip can hold several stays, and a drive is a journey leg, superseding ADR-028 Decisions 1, 2, 3 and 6 and ADR-022 D2.2 in part | Accepted |
| [ADR-069](ADR-069-a-rebuild-keeps-a-stand-in.md) | A rebuild keeps a stand-in until the organizer ends it, or the traveller states the same need or a desire of their own | Accepted |
| [ADR-073](ADR-073-a-shared-rides-fare-is-split-over-everyone-riding.md) | A shared ride's fare is split over everyone riding, superseding ADR-018 § 4 and ADR-041 Decision 8 in part | Proposed |
| [ADR-074](ADR-074-a-spending-limit-is-checked-in-private.md) | A traveller's spending limit is checked in private — three answers, one home for it and for reasons, repairs before a plan is written, superseding ADR-001, ADR-018 and ADR-049 in part | Proposed |

### The published site and the publish path

| ADR | Title | Status |
|-----|-------|--------|
| [ADR-002](ADR-002-living-site-refresh.md) | Living-site refresh — secret model, client-side ambient data, 0-plaintext-leak | Accepted |
| [ADR-005](ADR-005-location-invariant.md) | Location invariant — every itinerary event carries a standard, validator-gated map link | Accepted |
| [ADR-008](ADR-008-publish-content-guard.md) | Publish-path content guard — a value-keyed predicate on the plaintext limb | Accepted |
| [ADR-030](ADR-030-what-the-private-site-may-show.md) | What the private trip site may show — the coordination test, the share mark, and nothing personal on a public page | Accepted |
| [ADR-031](ADR-031-site-phase-model.md) | The site's phase model — the resolved state drives its shape through one render table, and what each state's build renders | Accepted |
| [ADR-032](ADR-032-site-round-trip-contract.md) | The site's round-trip contract across its rendered artifacts — two grains, one render table, and a walk in three passes | Accepted |
| [ADR-033](ADR-033-site-section-ceiling.md) | The site's section-growth ceiling — four tests over declared tables, and what earns a section | Accepted |
| [ADR-034](ADR-034-site-build-admission.md) | The site build's admission of the pre-plan states — one requirement row, a declared stop, the page's file name, and the pre-plan classes | Accepted |
| [ADR-035](ADR-035-site-transitions-and-refresh.md) | The site's transitions — replace, never accumulate; what a traveller was shown; and the refresh obligation | Accepted |
| [ADR-036](ADR-036-published-artifact-model-row.md) | The published artifact takes no in-model row — `ADR-026` Finding 1 declined, in terms, and routed | Accepted |
| [ADR-037](ADR-037-group-snapshot.md) | The group snapshot — what travellers share with the group before a plan, whose it is, who writes it, and where it shows | Accepted |
| [ADR-038](ADR-038-contact-emergency-group-visibility.md) | Contact and emergency information on the private site — what the group sees, the emergency contact as a third party, and the carrier | Accepted |
| [ADR-050](ADR-050-reading-by-shape-as-a-fourth-arm.md) | Reading by shape as a fourth arm — the published projection the guard before 0.60.0 wrote, kept beside the one that replaced it, read and credited last, and named by a fourth projection value, superseding ADR-008 Decisions 3 and 4 in part | Accepted |
| [ADR-052](ADR-052-a-body-ends-where-the-browser-ends-it.md) | A body ends where the browser ends it — the visible and joined readings of a script or style body ended at the browser's end tag, kept beside the readings that end it at the exact tag, read and credited after every earlier arm, and named by two further projection values, superseding ADR-050 Decisions 1, 2 and 3 in part | Accepted |
| [ADR-055](ADR-055-a-publish-stands-on-the-live-site-and-runs-alone.md) | A publish stands on the live site and runs alone — the key is checked against the page the site serves, a failed rotation is finished only while its marker names the key file and the page, and the commands on one trip run under a per-trip lock | Accepted |
| [ADR-058](ADR-058-the-guard-reads-the-page-as-a-browser-tokenizes-it.md) | The guard reads the page as a browser tokenizes it — the visible and joined readings over the browser-read copy, and the joined reading over it with the elements its Decision 5 names written out, kept beside the six, read and credited after them, and named by a seventh, an eighth and a ninth projection value, superseding ADR-052 Decisions 1, 2 and 3 in part | Accepted |
| [ADR-060](ADR-060-where-a-trips-own-look-is-made.md) | Where a trip's own look is made — a step of its own once the trip has a destination, its people and a plan mode; the organizer picks the look, it freezes at the pick, and once a destination is chosen the site is built in no other | Accepted |
| [ADR-061](ADR-061-what-a-page-writer-can-come-to-hold.md) | What a page writer can come to hold — the passport and documents values leave the traveller model, a step that writes or feeds a file the site build reads opens only what it is named, and a step whose limit is not in force stops, superseding ADR-015 Decision 5 in part | Accepted |
| [ADR-076](ADR-076-a-comparison-of-places-is-a-reply-not-a-file.md) | A comparison of places is a reply, not a file | Proposed |
| [ADR-077](ADR-077-the-page-check-reads-the-card.md) | The page check, not the validator, reads an event's card, superseding ADR-005 Decision 3 and ADR-031 § 2 in part | Proposed |

### Group coordination and approval

| ADR | Title | Status |
|-----|-------|--------|
| [ADR-003](ADR-003-group-coordination.md) | Group coordination — change representation, approval workflow, notification, privacy | Accepted |
| [ADR-010](ADR-010-per-traveler-approval-collection.md) | Per-traveler approval collection — transport over server, the attestation ceiling, and the unnamed channel | Accepted |
| [ADR-029](ADR-029-group-approval-return-and-threshold.md) | Group approval — the inbound return as an operator-mediated crossing, approvals the organizer records against a declared threshold, and one decision of ADR-003 superseded in part | Accepted |
| [ADR-059](ADR-059-the-declared-approvers-approve-the-plan-only.md) | The declared approvers approve the plan only — approvals bind the plan's sources with the group-only sources left out, the organizer's confirmation binds the whole page, every page meets one gate, and a change dropped before it publishes is announced as not made | Accepted |

### The traveller journey

| ADR | Title | Status |
|-----|-------|--------|
| [ADR-025](ADR-025-engagement-model-over-time.md) | The engagement model over time — the axis the engine already computes, what carries across a boundary, and identity continuity | Accepted |
| [ADR-026](ADR-026-channel-architecture.md) | The channel architecture — what a channel is, the channel-set, what each may carry, and the crossing model | Accepted |

### People and groups across trips, and what trips remember

| ADR | Title | Status |
|-----|-------|--------|
| [ADR-012](ADR-012-people-library.md) | People library — cross-trip person identity, merge semantics, erasure reach, and reference discovery | Accepted |
| [ADR-014](ADR-014-cross-trip-consent-refusal.md) | Cross-trip consent for a party member — the mechanism space, and why the refusal closes rather than defers | Accepted |
| [ADR-015](ADR-015-durable-field-validity-horizon.md) | The durable-field validity horizon — a trip-relative predicate, a declared axis, and no fifth write | Accepted |
| [ADR-016](ADR-016-reusable-groups.md) | Reusable groups — a second cross-trip store, a one-directional membership edge, and an expansion that leaves no residue | Accepted |
| [ADR-017](ADR-017-derived-trip-history.md) | Derived trip history — a resolution rather than a record, a match the operator makes, and a suggestion that is never written | Accepted |
| [ADR-027](ADR-027-post-trip-preference-memory.md) | Post-trip preference memory — outcomes resolved where they were measured, a group view over the trips the operator confirms, one durable dislike field, and no group slot | Accepted |
| [ADR-063](ADR-063-what-trip-setup-reads.md) | What trip setup reads from the people library — names, no answers | Accepted |

### Travellers, intake and the interview

| ADR | Title | Status |
|-----|-------|--------|
| [ADR-004](ADR-004-contact-emergency-privacy.md) | Traveler contact & emergency info — privacy-handling model | Accepted |
| [ADR-006](ADR-006-third-party-data-capture.md) | Third-party data capture — consent and attribution for party members without a profile | Accepted |
| [ADR-022](ADR-022-interview-session-model.md) | The interview session model — derived resumption, a three-valued read of the unanswered class, and one write per answer | Accepted |
| [ADR-023](ADR-023-interviewer-authored-home-and-form-contract.md) | The interviewer's authored home and the form contract — a declared fence, the restatement homes retired, and what the next form costs | Accepted |
| [ADR-024](ADR-024-form-contract-writer-boundary.md) | The form contract's writer boundary — the owned region as the unit, a key of region and condition, and an exclusion that executes rather than amends | Accepted |
| [ADR-039](ADR-039-interview-conduct-bundled-with-the-verb.md) | The interview's shared conduct is bundled with the interviewer verb — a file beside its command file, superseding ADR-023 D1.1 in part | Accepted |
| [ADR-040](ADR-040-transcript-only-return-and-save.md) | What a transcript-only channel returns, and who saves it — superseding ADR-022 D6.1's tier-T row in part | Accepted |
| [ADR-041](ADR-041-third-party-roster-standing.md) | A third-party member's roster standing — no `## Group` row, and one unnamed place in `Total travelers` | Accepted |
| [ADR-045](ADR-045-interview-conversation-conduct.md) | The interviewer's conversation conduct — examples by kind, own words as a predicate, a follow-up bound and a chosen interview style, superseding ADR-022 D5.3 and ADR-026 § 5's CH-2 W-test in part | Accepted |
| [ADR-046](ADR-046-interview-rating-and-engagement-record.md) | What comes back beside the profile — a rating asked at the end, an engagement record of identifiers and counts, a tagged return and a governed class, superseding ADR-040 D1 and ADR-022 D1.1 in part | Accepted |
| [ADR-053](ADR-053-a-field-keeps-its-key.md) | A field keeps its key — an authored key on its row of the classification table, its former labels declared beside it, and a test that decides which readers name a field by it | Accepted |
| [ADR-065](ADR-065-who-saves-a-returned-person-form.md) | Who saves a returned person form — a command, once the organizer says its subject filled it in | Accepted |
| [ADR-066](ADR-066-when-the-group-and-one-traveller-differ.md) | A plan follows the group for what is shared and each traveller for what is theirs | Accepted |
| [ADR-072](ADR-072-where-an-unnamed-member-starts.md) | Where an unnamed member starts is not kept, and one line tells the organizer that the seat is a guess | Proposed |
