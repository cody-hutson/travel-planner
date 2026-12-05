# ADR-059: The declared approvers approve the plan only — the approval code binds the page with its group-only sections left out, the organizer's confirmation binds the whole page, and a page before a plan reads as every page does, superseding ADR-029 Decision 3 steps 6 and 7 and ADR-038 § 4's "no other change" in part

- **Status:** Proposed
- **Deciders:** repo maintainer
- **Driving work:** #2572, in the *Approvers approve the plan only, and a traveller's refusal or
  withdrawal is recorded in one step* milestone. The operator ruled what the declared approvers
  approve on 2026-11-14, before any record said it, and two things the ruling did not have in front
  of it have shipped since: a page built before a plan exists, and an interim refusal of that page on
  a trip that declares approvers. This record states the ruling as ruled, says what it means for the
  page before a plan, and names the rules the gate that carries it must keep.
- **What this record is.** A decision about **what the declared approvers' approval binds** and what
  the organizer's confirmation binds, on every page the site builds.
- **What this record is not.** It chooses no mechanism: no field name, no file, no function. It
  decides no approval channel. It widens nothing a page may show: what a section may hold is still
  `ADR-030`'s to say, and only what is held for the group's approval narrows.

## Context

`ADR-029` § *Decision* 3, step 6, gates a republish on a trip that declares approvers: `update`
proceeds only once distinct declared approvers, each counted by their latest record, reach the
threshold for the outgoing digest. That digest is of the whole visible page (`ADR-029` Decision 5,
read as `ADR-058` reads a page). So every visible change waits for the threshold, a traveller's own
choice about what the group sees of them included, in either direction.

`ADR-038` § 4 already took part of that back. For a change that only removes or narrows what the
group sees about a person, and for no other change, it supersedes step 6 once the replacement gate
ships (the operator's R1, with T1 timing the mark). It left the other direction held: a traveller who
chooses to share more still waited for the approvers.

The site carries a declared set of **group-only sections**: one fence in
`reference/site-layout-spec.md` § 3 lists each section's class token, and `publish --plaintext`
refuses a page carrying any of them (`ADR-030` § 6 safeguard 2). The first such section, the
destination shortlist, renders on the page built before a plan exists.

Two facts have shipped since the ruling:

- **A page before a plan.** A build in IDEATION is a pre-plan page (`ADR-031` § 2, `ADR-034`): the
  pre-plan hero — the title, the names on the roster, and the dates and total where set — and, while
  no destination is recorded, the shortlist. The gate digests what the page shows, whatever its kind,
  so on a trip that declares no approvers a pre-plan page's change waits for the organizer's
  confirmation exactly as a plan page's does. That is `ADR-035`'s content-identity relation — what
  the group was shown is the content of the page they were shown — and no record says it of the
  pre-plan case.
- **An interim refusal.** On a trip that declares approvers, `/trip-publish update` refuses a
  pre-plan page. The operator ruled it as an interim, in these words: *"On a trip with approvers,
  /trip-publish update refuses a pre-plan site and names two ways forward: record a destination
  first, or withdraw the approvers. Your 'plan only' ruling stands as written. The refusal is lifted
  when tranche 2's gate card ships<!-- count: tranche 2 is a name, not a count -->."* The refusal is
  the verb's, and a dead end stands beside it: a trip that reads `confirmed` in IDEATION cannot
  publish, because a pre-plan build writes no approval pair and the publish path refuses an approved
  declared push without one.

## Decision drivers

- **A traveller's own choice is never held for the group.** What a traveller shares or takes back
  about themselves is theirs and the organizer's, in either direction.
- **The plan stays the approvers'.** Nothing that changes what the plan says may leave what they
  approve.
- **One fence.** The set that decides what a public page refuses decides what approvers do not
  approve. Two lists would drift, and a section on one and not the other is either a leak or a hold.
- **Content, never a judgement.** The gate decides from what the page shows. A rule keyed on what the
  organizer says a change is cannot be checked.
- **A section is what a browser makes of it.** Where a section starts and ends, and what it holds,
  are read as a browser reads the page, never by a second reading of the same bytes.
- **A code means one reading.** The two readings of one page can coincide by construction, so a plan
  code is never compared with a page code: a comparison across them can only release a change no one
  approved.
- **An undetermined reading is held.** Where the engine cannot tell what changed, the change waits as
  it does today, never less.
- **One gate, wherever it runs.** A terminal run meets the gate the verb does.

## Options considered

1. **Keep step 6 whole, and let the organizer declare a change sharing-only.** Rejected: a declared
   bypass is a judgement about the kind of change, which nothing can check, and it would let a plan
   change through under the wrong name.
2. **R1 as ruled — narrowing only.** Rejected by the ruling: a traveller who shares more would still
   wait for the approvers, and the choice is theirs in either direction.
3. **A second reading of the page, with the group-only sections left out, for the approvers; the
   whole page for the organizer.** Chosen. The approvers' code moves only when the plan reading moves.

For the page before a plan:

- **(a) It reads as every page does.** Its plan reading is the page with its group-only sections left
  out, and it takes an approval code over that reading. Chosen.
- **(b) It takes no approval code, and every change to it is the organizer's.** Rejected: the gate
  would need to know which kind of page it reads, a key beside the two codes, and a change to the
  pre-plan hero would then pass with no approval at all.
- **(c) Keep the interim refusal.** Rejected: the operator ruled it an interim.

## Decision

### 1. The ruling

The operator ruled, on 2026-11-14, on the tranche's amendment log:

> **What approvers approve: the plan only.** The approval code binds the page with its group-only
> sections left out, and the organizer's confirmation binds the whole page, so a traveller's sharing
> choice in either direction is never held for the declared approvers. This keeps the operator's R1
> (recorded on #1369) and widens its "only": R1 exempted a change that only removes or narrows what
> the group sees about a person. It is a new decision, so it takes a decision record of its own,
> superseding in part `ADR-038` § 4's "no other change" and `ADR-029` § 3 step 6, each marked when
> the replacement gate ships. […] **The shortlist** is left out of what approvers approve with the
> other group-only sections: the one fence #2155 declares decides both what a public page refuses
> and what approvers do not approve. **The build carries** a second digest in each record; one new
> branch for a trip with approvers, where the plan is unchanged and the page is not; a check that a
> group-only section holds only what its source file yields, without which plan text written inside
> one would leave what approvers see; a reading of a record written before the second digest; and a
> fail-closed reading where a section cannot be bounded. **Not settled here:** a traveller's name
> inside the plan's own prose, which stays plan text unless the neutral-labels card renders it as a
> marked element.

The sentence left out at […] says where the work lands in the plan. It is the plan's to keep, not this
record's.

### 2. Two readings of one page, in two domains

The **page reading** is the reading the gate takes today (`ADR-058`). The **plan reading** is the same
reading with each group-only section the bound covers left out: an element whose own class attribute
carries a token the fence lists, from its start tag to its end, as a browser builds that element. The
approval line, the approval ledger, the threshold and the approval code a page states key on the
plan reading's code. The organizer's confirmation keys on the page reading's code.

The two codes are taken in **separate domains**. On a page whose trip state admits a section to be
left out (Decision 4), the plan code is taken over a form no page reading can take, so it never
equals a page code, even where nothing is left out. On every other page the plan code is the page
code. No comparison the gate makes pairs a code of one domain with a code of the other.

### 3. The gate on a trip that declares approvers

- The page is the published page: nothing is pending. This stands.
- **The plan reading is the published one and the page is not: the change proceeds on the
  organizer's confirmation of that page.** This is the one new branch. It admits only a published
  record that names its own plan code.
- The plan reading has moved: the declared approvals for the outgoing plan reading must reach the
  threshold. This is step 6, keyed on the plan reading. **Where the two codes differ, a threshold met
  binds the page the organizer was on when recording it, or one the organizer has confirmed since:**
  a page rebuilt after that waits for the organizer's confirmation of it, and for no further approval.

The branch is keyed on the two codes and on nothing else; the trip's state and its latch decide only
what the plan reading leaves out (Decision 4). No bypass the organizer declares is added. On a trip
that declares no approvers nothing changes: the organizer's confirmation of the page is the gate.

### 4. The page before a plan

- **What is left out, and when.** A section the fence lists is left out only in the trip state that
  renders it, read from the trip's own state record by value, as the trip resolution reads the mode
  and the destination. Today that is the shortlist and its parts, while the state record reads the
  mode IDEATION and no destination recorded. In any other state, or where the state record cannot be
  read so, such a section is plan text.
- **The latch.** The recorder writes a planned line on the published record at every push whose plan
  code is taken in the page domain, and carries it forward on every recorder path. While the published
  record carries it, no section is left out, whatever the state record reads. A state record that
  cannot be read admits no section, so its push sets the line: the latch fails closed.
- **Its plan reading** is the page with that section left out: the pre-plan hero and the page's other
  neutral elements.
- **It takes an approval code** over that reading, as a plan page does. It and the page code ride
  the page's declaration block. The coordination notice stays out of a pre-plan page, so the group
  sees neither the count nor the codes on one.
- **A change to the shortlist alone is the organizer's confirmation to give**, on every trip, while
  the shortlist is left out. On a trip that declares no approvers every change to a pre-plan page is,
  because the gate reads what a page shows whatever its kind: what the group was shown is the page's
  content (`ADR-035`'s content-identity relation), and a pre-plan page carries no relation of its own.
- **A change to the pre-plan hero on a trip that declares approvers** — a name added to the roster,
  dates set — moves the plan reading, so it waits for the threshold.
- **A trip that reads `confirmed` in IDEATION publishes.** Its build writes the approval pair from
  the approval record as a plan-mode build does, so the publish path finds the code it requires.

### 5. What the gate must keep

Each rule is stated with its fail-closed reading. The mechanism is the build's.

1. **A second code in each record the gate reads** — the baseline of what is published, the record
   staged for a push, and the confirmation record — each code in its own domain (Decision 2). A
   second code present and unreadable makes that record unusable, and the change is held as
   undetermined.
2. **Every push records the plan code it carried**, taken from the same render at the same moment as
   the page code. A republish of an unchanged page carries the published plan code forward where the
   record has one; where it has none, it writes none, and it never writes a page code in its place.
   Where the outgoing plan code cannot be taken, nothing is pushed.
3. **The one new branch** of Decision 3 admits only a published record that names its own plan code,
   taken under this engine's reading, with no push of its own outstanding. Where either code of the
   outgoing page cannot be taken, no branch proceeds: the change is held as undetermined.
4. **A record written before the second code carries no plan code.** It is read as its one code for
   the page and as no plan code: the new branch does not admit it, and the change is read through the
   approvals on the outgoing plan code, so a trip whose state admits a section to be left out is asked
   for them once, at its next change, whose push records a plan code. Never less than today.
5. **A section's extent is the extent a browser builds**, found by the page reading's own reading of
   the page: every attribute value read as a value, the fence's token read only from the element's
   own class attribute. It is admitted only where its root is a block container outside any foreign,
   table, template or select context, carries no attribute that hides or moves it, and holds only a
   structure a browser builds as the reading reads it. Any other section is plan text.
6. **The content bound.** A section is left out only where each block of text a browser shows inside
   it is one whole run of one block of its source file, as written: character references decoded as
   the page reading decodes them, typographic quotes and spaces folded. A section that holds anything
   else, or whose source cannot be read, leaves the plan reading the whole page reading.
7. **The state binding and the latch** of Decision 4: a section is never left out in a state that
   does not render it, nor while the published record carries a planned line.
8. **Leaving a section out never joins the text around it.** The section's place reads as a break.
9. **The page binding** of Decision 3: where the codes differ, a threshold met proceeds only on a
   page the organizer has confirmed, at the threshold or since.
10. **The page confirmation is read only from the record's own page line**, never from its plan
    code. A record with no page line binds no page.
11. **The organizer gives the page confirmation through `confirm`, at a terminal**, the step that
    records approvals. A refusal on the new branch names that confirmation, and no approval is asked
    for it.
12. **The publish path's presence rule** — an approved declared push carries its own approval pair —
    holds only where the plan reading moved since the published record. Held on the new branch, a
    page-only change confirmed by the organizer on a trip with no approval yet would be refused with
    no way out.
13. **A section that cannot be bounded** — one whose extent cannot be closed, one the bound has no
    rule for, or a token the leaving-out does not reach — leaves the plan reading the whole page
    reading, and the change is held as it is today.
14. **The page code travels with the approval code.** The render's declaration block and the
    coordination notice carry the outgoing page code beside the approval pair, and the publish path
    refuses a render whose stated page code is not its own. This gives detectability, not refusal: any
    change a browser shows moves a code the group can see, a legitimate shortlist edit moves it too,
    and a notice dropped from a page that carried one is visible by its absence.

### 6. What this supersedes, in part, and when

- **`ADR-029` § *Decision* 3, step 6,** in part: the threshold binds the plan reading, and a change
  confined to the sections the plan reading leaves out proceeds on the organizer's confirmation. The
  rest of step 6 stands.
- **`ADR-029` § *Decision* 3, step 7,** in part: the notice and the declaration block carry the page
  code beside the approval code (rule 14). The rest of step 7, and every other step and decision of
  `ADR-029`, stand.
- **`ADR-038` § 4's "no other change",** in part: the exemption covers every change confined to the
  group-only sections the plan reading leaves out, in either direction. R1's narrowing case lies
  inside it wherever it falls in such a section. A section the fence lists that the plan reading does
  not leave out is held as any change is, and § 4's rule stands for it, so the card that renders such
  a section ships its bound with it.

Each is a rule implemented in code, so each is marked when it takes effect — in the change that ships
the replacement gate, in `reference/adr/README.md` § *Convention*'s dated partial form, on each
record's `Status:` line and at the superseded clause, both index cells staying `Accepted`. That
change also records on `ADR-029`'s `Status:` line the supersession `ADR-038` § 4 decided (the
operator's R1, timed by T1), as far as the plan reading delivers it. Until then each reads as it does.

### 7. The interim refusal

The interim refusal lifts with the gate this record decides, and the two cannot land apart: lifted
first, a pre-plan page on a trip that declares approvers meets the dead end of *Context*; kept after,
the gate it waited for stands unused. No bypass the organizer declares replaces it.

### 8. Not settled here

A traveller's name inside the plan's own prose stays plan text unless it is rendered as a marked
element. Owner of this residual: #2583.

## Consequences

- **A traveller's sharing choice never waits for the approvers,** on a section the plan reading
  leaves out. A section the fence lists that ships without its bound is held as it is today, a
  narrowing of what it shows included, so each such section's bound ships with the card that renders
  it. At this record the shortlist is the only rendered section the plan reading leaves out; the
  group contacts and the group snapshot sections, which the fence lists, each owe their own.
- **The plan reading of a pre-plan page is its hero.** A roster or date change in IDEATION on a trip
  that declares approvers waits for the threshold, and the group sees neither the count nor the codes
  on the page to check it against. Option (b) would have spared the wait, at the cost of a key beside
  the two codes and of any approval of such a change.
- **Which trips are asked once more.** A trip that declares approvers, whose state reads IDEATION
  with no destination and whose records predate the second code, is asked for the approvals once at
  its next change. A trip in any other state reads exactly as before. A trip whose state leaves the
  pre-plan state reads its next change of the page as a plan change, because its plan code changes
  domain.
- **What the latch costs.** A trip that returns to IDEATION after a plan never regains the
  organizer-only shortlist path, and nor does a pre-plan trip whose state record was unreadable at one
  push: every shortlist change on either waits for the approvers.
- **The content bound has a residual:** whole runs of one block of its source, recombined or repeated
  inside the section, pass it. What can leave the approvers' view is such a run of the source file's
  own text, shown by a browser inside a section the fence lists; never text the source file does not
  hold. A stylesheet may show that text anywhere on the page; the reading's declared out-of-reading
  class (text a style draws or moves) applies.
- **The source file and the state record are the organizer's**, as the render is, and the gate
  cannot authenticate them. Once a push has read the trip's state record as a plan state, the cut is
  never admitted again, and nothing leaves the approvers' view by it. On any other trip, whatever its
  page shows, the shortlist section shows what the organizer's source file holds, styled as the build
  chooses, and the page code on the page moves with it.
- **The organizer confirms once more where a page drifts after the threshold:** a page rebuilt after
  the approvals were met, its plan unchanged, waits for the organizer's confirmation of the page, and
  for no approval.
- **A declared residual on the new branch:** an approver's withdrawal of the published plan code is
  recordable only after the organizer's page confirmation or the update.
- **A build that states a code taken in the other domain** is refused by the publish path until it is
  rebuilt; it is never published on that code.
- **A record an earlier engine reads** carries lines it does not read. On a page whose state admits no
  section to be left out, its verdicts are unchanged. On a pre-plan page it holds every change, and it
  refuses a build that states a plan code.
- **What this makes false elsewhere,** at the change that ships the gate:
  - `ADR-029` steps 6 and 7 and its `Status:` line.
  - **`ADR-029` § 2's detectability by count and by content, and its step 7, for a trip whose state
    record no push has read as a plan state, whatever its page shows.** The notice that carries the
    count and the codes is not rendered before a plan, and the codes ride the declaration block
    only. An approver compares what they approved with what was published by reading the page's
    source. Detectability by a record outside the engine — the group's shared thread — still holds.
    A static line carrying the codes on the pre-plan hero would restore the other two; that is a
    change to the page's layout, and the operator's.
  - `ADR-038` § 4 and its `Status:` line.
  - In `ADR-035`:
    - the R2 row;
    - the `ADR-029` § 3 conformance row;
    - the paragraph that names the organizer's confirmation as a refusal's only gate;
    - the cost that says step 6 holds such a republish;
    - the aggregation trace row;
    - the 2026-11-26 amendment's sentence that the refusal is interim and that no gate covers a
      pre-plan page.
  - The `update` precondition of `skills/trip-publish/SKILL.md`.
  - The `site` verb's rule that an IDEATION build writes no approval pair.
  - The meaning `reference/schemas/travel-site.md` gives the approval code.
  - The first consequence `skills/trip-record/SKILL.md` states when `.approvers` is recorded.

## References

- `ADR-003` — group coordination; the gate rule `ADR-029` superseded in part.
- `ADR-029` — group approval: § 2 (detectability), Decision 3 step 6 (the gate) and step 7 (the
  render), Decision 5 (the digest), Decision 6 (the approval pair).
- `ADR-030` — what the private site may show; § 6 safeguard 2, the group-only refusal.
- `ADR-031`, `ADR-034` — the pre-plan page and its admission.
- `ADR-035` — the site's transitions; the content-identity relation.
- `ADR-038` — § 4 and § 7: R1 and the timing of its mark.
- `ADR-044` — how a record's number is taken.
- `ADR-058` — the reading the gate takes of a page.
- `reference/site-layout-spec.md` § 3 — the group-only fence and the pre-plan hero.
- `reference/trip-resolution.md` — G5 and G6, the mode and the destination read by value.
- The operator's ruling of 2026-11-14 on #1241's amendment log; R1 and T1 on #1369; SL-7 on #2512.
