# ADR-059: The declared approvers approve the plan only — approvals bind the plan's sources with the group-only sources left out, the organizer's confirmation binds the whole page, every page meets one gate, and a change dropped before it publishes is announced as not made

- **Status:** Accepted (2026-12-19)
- **Deciders:** repo maintainer
- **Driving work:** #2572 and #2573, in the *Approvers approve the plan only, and a traveller's
  refusal or withdrawal is recorded in one step* milestone, and the notice's card, #2720. The
  operator ruled what the declared approvers approve on 2026-11-14 and refined it on 2026-12-06.
  v0.84.1 shipped the gate that carries the refined ruling; this record states the decision as it
  shipped, with the notice this milestone adds.
- **What this record is.** A decision about **what the declared approvers' approval binds**, what
  the organizer's confirmation binds, how every page the site builds meets the gate, and what the
  site says of a change dropped before it publishes.
- **What this record is not.** It states each rule as a decision. The records, their grammar and
  each fail-closed reading are stated beside the functions of `scripts/publish-trip-site.sh` that
  apply them, and `scripts/test-publish-guard.sh` pins them. It decides no approval channel, and it
  widens nothing a page may show: what a section may hold is still `ADR-030`'s to say.

## Context

`ADR-029` § *Decision* 3, step 6, gated a republish on a trip that declares approvers on the
declared approvals for one digest, taken over the visible page (`ADR-029` § *Decision* 5). So every
visible change waited for the threshold, a traveller's own choice about what the group sees of them
included, in either direction.

`ADR-038` § 4 took part of that back. For a change that only removes or narrows what the group sees
about a person, and for no other change, it superseded step 6 once a replacement gate shipped (the
operator's R1). The other direction stayed held: a traveller who chose to share more still waited for
the approvers.

The site declares its **group-only sections** in one fence, `reference/site-layout-spec.md`
§ *Group-only components*, and `publish --plaintext` refuses a page carrying any of them (`ADR-030`
§ 6 safeguard 2). The destination shortlist is one of them, and it renders on the page built before a
plan exists: a build in IDEATION is a pre-plan page (`ADR-031` § 2, `ADR-034`). On a trip that
declares approvers, `/trip-publish update` refused such a page, by the operator's interim ruling,
until a gate covered it.

## Decision drivers

- **A traveller's own choice is theirs and the organizer's,** in either direction.
- **The plan stays the approvers'.** Nothing that changes what the plan says may leave what they
  approve.
- **One fence.** The set that decides what a public page refuses decides what approvers do not
  approve. Two lists would drift, and a section on one and not the other is either a leak or a hold.
- **Content, never a judgement.** The gate decides from what changed. A rule keyed on what the
  organizer says a change is cannot be checked.
- **An undetermined reading is held.** Where the engine cannot tell what changed, the change waits.
- **One gate, wherever it runs.**

## Options considered

1. **Keep step 6 whole, and let the organizer declare a change sharing-only.** Rejected: a declared
   bypass is a judgement about the kind of change, which nothing can check, and it would let a plan
   change through under the wrong name.
2. **R1 as ruled — narrowing only.** Rejected by the ruling: a traveller who shares more would still
   wait for the approvers, and the choice is theirs in either direction.
3. **A reading of the page with its group-only sections left out, for the approvers.** The ruling of
   2026-11-14 named it, and this record's draft chose it, with a page code and a latch. Not built: the
   operator's refinement of 2026-12-06 put the approval on the plan's sources, and on 2026-12-19 the
   operator withdrew the page code and the latch, replacing both with the organizer's confirmation of
   the page's own key, which v0.84.1 shipped.
4. **The plan's sources, keyed by source with the group-only sources left out, for the approvers; the
   whole page, for the organizer.** Chosen.

For the page before a plan:

- **(a) It meets the gate every page meets.** Chosen.
- **(b) It takes no approval, and every change to it is the organizer's.** Rejected: a change to the
  pre-plan hero — a name added to the roster, dates set — would pass with no approval at all.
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
> and what approvers do not approve. […] **Not settled here:** a traveller's name inside the plan's
> own prose, which stays plan text unless the neutral-labels card renders it as a marked element.

The sentences left out at […] say where the work lands in the plan and what a build reading the page
would carry; they are the plan's, not this record's. The operator refined the ruling on 2026-12-06,
in accepting the design v0.84.1 built: the approvers approve the plan, taken from its sources with the
group-only sources left out, and the organizer's confirmation binds the page. The rest of this
Decision states that refinement.

### 2. What the approvals bind: a version of the plan

- **A version of the plan is its sources and the trip's state.** The sources are the artifacts
  `reference/site-layout-spec.md` § 9.1 binds to the page, each read as its own bytes. The state is
  the trip's phase — before a plan, or a plan — and whether a destination is recorded, read by value
  from `trip-context.md`. A version is keyed in a domain of its own, so its key never equals a page's.
- **What is left out, by source.** A source is left out where the trip's state does not render it, or
  renders it only into the group-only sections the one fence lists; the shortlist is therefore left
  out in every state. Inside `trip-context.md`, the blocks the page does not show and the blocks that
  hold what a person shares about themselves are left out, and so is the accommodation's booking
  status, which is the organizer's; the trip's dates, in the planning-days block, are kept. Inside
  `outputs/event-status.md`, only what names each event, its venue, its day and its time is kept. The roster,
  the title and every other line count.
- **Where the reading fails, more counts, never less.** A state that cannot be read leaves nothing
  out. A source, the declaration or the binding that cannot be read holds the change as undetermined.
- **The approval line, the approval ledger, the threshold and the code the page states key on that
  version.** The organizer records each approval at a terminal, through `confirm`, as `ADR-029`
  § *Decision* 3 has it. That check records an approval only from a terminal, refuses a command run
  without one, and is no barrier against software on the operator's own machine.

### 3. What the organizer's confirmation binds: the whole page

- **The page is keyed by its own bytes**, in its own domain. The organizer confirms a page for one
  version of the plan, at a terminal, through `confirm`; the confirmation binds that pair and no
  other.
- **A new page goes out only where the organizer has confirmed it for the version it carries,** or on
  the first publish of a trip that declares no approvers. A push the gate lets through on any other
  ground serves the published page, its notice and version line refreshed.

### 4. The gate, on every page

Every push — `publish`, `update`, `rotate` and `preview` — meets one gate, under the trip's lock,
and `confirm` reads the same one before it records anything.

| The trip | The plan | The page | What lets it through |
|---|---|---|---|
| any | as published | as published | nothing is pending |
| declares approvers | as published | moved | the organizer's confirmation of the page for that version |
| declares approvers | moved, or never published | any | the declared approvals for that version reaching the threshold; the new page goes out once the organizer has confirmed it for that version |
| declares no approvers | as published | moved | the organizer's confirmation of the page |
| declares no approvers | moved | any | the organizer's confirmation of the pair |
| declares no approvers | never published | any | the first publish |

Where the gate cannot read what it needs — a record, the declaration, the binding, or, on a trip that
declares approvers, the planning-days block — the change is held as undetermined, and the hold names
the act that clears it. No bypass the organizer declares is added.

### 5. The page before a plan

- **It meets the same gate.** With the shortlist left out, its version is its state and the pre-plan
  hero's sources: the title, the roster, and the dates where set.
- **A change to the shortlist alone leaves the version as published,** so it is the organizer's
  confirmation to give, on every trip.
- **A change to the pre-plan hero on a trip that declares approvers** — a name added to the roster,
  dates set — moves the version, so it waits for the threshold.
- **A trip that reads `confirmed` in IDEATION publishes** as any trip does: the approvals for its
  version meet the threshold, and the organizer confirms the page for that version.
- **The notice renders on it**, as on a plan page: a pre-plan change is proposed, approved and
  announced as a plan change is.
- **The interim refusal was lifted in v0.84.1.** No organizer-declared bypass replaces it.

### 6. What the site states

- **The engine writes the notice and a version line into the copy each push sends**, never into the
  page the build writes. The version line carries the change's number, the date the plan was
  published, the date the page was refreshed and the plan's code, and on a trip that declares
  approvers the approvals as the organizer stated them, named as the organizer's statement and shown
  with no threshold.
- **A hosted preview.** `preview` pushes a proposed change's page, as ciphertext, beside the live
  site, and `preview --remove` takes it down.

### 7. A change dropped before it publishes

Where the working plan returns to the published one while the site shows a change as waiting, the next
push says so: *The proposed change was not made. The plan published on <date> stands.* This refines
`ADR-029` § *Decision* 3's rule for a change abandoned before any approval, as the operator ruled it:
the group is still told, and no date is rewritten.

- **Only a change the site announced as waiting is announced as not made.** A drop the site never
  showed announces nothing.
- **It reads the same whether or not the change had met its threshold,** and the approvals recorded
  for it stay in the ledger.
- **It shows for 7 days from the push that first carried it**, ended by the reader's own browser. A
  change announced and dropped again starts its 7 days again.
- **It survives `rotate`, an erasure made after the return, and a failed push finished later.** It
  ends when another change is proposed or another plan is published.
- **A revert of a published change** that the site announced as waiting and that is then given up
  reads as not made; a revert that publishes reads as updated.
- **The published plan's date, count and code do not change.**
- **Two edges are accepted.** An engine from before this notice holds a trip whose record carries it;
  and a change announced before an upgrade to it and dropped after is announced only once a push is
  made while a change is open.

### 8. Carried over at the upgrade

- **The approvals.** The first gated run on a trip after the upgrade to v0.84.1 carries its approval
  records over to the new key, and asks no traveller anything.
- **The planning days.** On an active trip that declares approvers, a gated verb's first run writes
  the `### Effective Planning Days` block once, where it is absent, by the derivation `/trip-record`
  uses, and never rewrites a block that is present.

### 9. What this supersedes, in part

Each is recorded in `reference/adr/README.md` § *Convention*'s partial form, on the earlier record's
`Status:` line and at the superseded text, its index cell staying `Accepted`. Each is dated
2026-12-19: the day v0.84.1 shipped the replacement, and, for the re-dating, whose replacement is § 7,
the day this record was accepted.

- **`ADR-029` § *Decision* 3, step 6:** a change that leaves the version as published is the
  organizer's to confirm and is not held for the approvals. `ADR-038` § 4's supersession of step 6
  takes effect with it, as far as the change falls in a source left out.
- **`ADR-029` § *Decision* 3, step 7, and § *Decision* 6's "at most two values":** the version line of
  § 6 carries the change's number and its dates beside the count and the code, on every pushed page.
- **`ADR-029` § *Decision* 5:** the digest an approval binds is the version's key, over the sources,
  not over the page.
- **`ADR-029` § *Decision* 3's re-dating of a change abandoned before any approval:** § 7.
- **`ADR-038` § 4's "for no other change":** every change that leaves the version as published is
  outside the approvals.
- **`ADR-028` § *Decision* 1, as far as its row names `/trip-record` the trip window's only writer:**
  § 8's migration writes the block once.
- **`ADR-031` § 2, the IDEATION row for `<coordination-notice>`:** IDEATION renders the notice.
- **`ADR-002` § *Decision* 3, as far as each push carries a group-approved change:** a preview push
  carries a proposed change's page, as ciphertext.
- **`ADR-010` § 5's band, as far as it names `extend-seam` on the gate surface:** there § 4's decision
  function replaces the seam; the render surface still extends the Coordination Notice component.

### 10. Not settled here

A traveller's name inside the plan's own prose stays plan text unless it is rendered as a marked
element. Owner of this residual: #2583.

## Consequences

- **A traveller's own choice waits for no approval where it falls in a source left out:** what they
  share about themselves in their own blocks, and what the group contacts and group snapshot sections
  show. A choice that changes a counted source — the roster, or a name in the plan's prose — moves
  the version and waits for the threshold, so `ADR-038` § 4's rule is met as far as the first.
- **The approvers approve the sources, not the page.** Whether the page says what the plan says is
  the organizer's confirmation to give; the preview and the round-trip check are aids to it, and
  nothing compares the two.
- **The sources and the state are the organizer's,** as the page is, and the gate cannot
  authenticate them.
- **A writer outside the product's commands** — a sync client, or a hand edit — can change a trip's
  files while a push runs, so the publish record it leaves can name a plan and a page the site does
  not carry. Such a writer can already write those files at rest, so this is not a defect in the
  gate. `reference/publishing-runbook.md` discloses it (*A sync client is a writer the lock does not
  hold back*).
- **A hosted preview can be taken down, not recalled:** whoever opened it may have kept it.
- **The organizer confirms once more where a page drifts after the threshold:** a page rebuilt after
  the approvals were met, its plan unchanged, waits for the organizer's confirmation and for no
  approval.
- **What this makes false or necessary elsewhere:** the partial supersessions of § 9, each marked;
  in `ADR-035`, the claims that step 6 holds a narrowing republish, that a pre-plan page is refused,
  and that `build-to-published` reads the gate's projection; and in `ADR-010` § 5, the account of a
  guard on a render's approval pair, which a render no longer carries.

## References

- `ADR-002` — the living-site refresh; § *Decision* 3, the republish trigger.
- `ADR-003` — group coordination; the gate rule `ADR-029` superseded in part.
- `ADR-010` — per-traveller approval collection; § *Decision* 5's band, superseded in part by § *Decision* 9.
- `ADR-028` — § *Decision* 1, the trip window's writer.
- `ADR-029` — group approval: § *Decision* 3 (the interaction), § *Decision* 5 (the digest), § *Decision*
  6 (the privacy bound).
- `ADR-030` — what the private site may show; § 6 safeguard 2, the group-only refusal.
- `ADR-031`, `ADR-034` — the pre-plan page and its admission.
- `ADR-035` — the site's transitions and the refresh obligation.
- `ADR-038` — § 4, R1.
- `reference/site-layout-spec.md` — § *Group-only components* and § 9.1.
- `reference/publishing-runbook.md` — what the live page says about a change, and the sync-client
  caution.
- `scripts/publish-trip-site.sh` — the version key, the page key, the gate and the notice, each
  stated beside the function that applies it.
- The operator's ruling of 2026-11-14 on #1241's amendment log; R1 on #1369.

## Amendment history

**Amendment (2027-01-01, Friday) — § *References*: `ADR-010` listed; no decision changes.**
§ *Decision* 9 supersedes part of that record's § *Decision* 5, and the list did not name it.
