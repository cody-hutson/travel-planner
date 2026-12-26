# ADR-008: Publish-path content guard — a value-keyed predicate on the plaintext limb

- **Status:** Accepted (2026-08-23); Decision and Coverage boundary amended **three times** the same
  day; **citation form amended a fourth time (2026-08-28)**, **a fifth time (2026-08-29)** and **a sixth time (2026-08-30)**;
  **Decision, Coverage boundary and residual list amended a seventh time (2026-09-11)**; **residual 10 retracted and the class-source narrowing re-derived, an eighth time (2026-09-12)**;
  **a pointer at the validator's publish-bound source set, a ninth time (2026-09-26)**.
  **Superseded in part (2026-10-29, Thursday)** — § *Decision* 3, as far as it sets the projection
  count at three, and § *Decision* 4, as far as it closes the projection enum at three values, by
  [ADR-050](ADR-050-reading-by-shape-as-a-fourth-arm.md). This amendment records a decision taken
  there and takes none here: the rest of both decisions, and every other decision of this record,
  stands. The superseded text is retained as decided, with an inline marker at it pointing forward,
  per `reference/adr/README.md` § *Convention*.
  **First amendment** — an independent adversarial design review confirmed four defects in the first
  implementation: the guard matched the visible-text projection rather than the published bytes, the
  name arm applied no stoplist, the class bound to a `[DERIVED]` cache with no freshness check, and
  the conjunctive window was calibrated on a single-occurrence fixture.
  **Second amendment** — acceptance review found the `[THIRD-PARTY]` half of the class substantially
  inert against real data, on three compounding fail-open gaps: the arm was a two-**field allowlist**
  where `reference/data-model.md` § *Lifecycle facets* states an entry-class bound with *no
  default-allow*; the `[THIRD-PARTY]` mark was read only off the **entry heading**, though
  `agents/00-enrichment.md` § *Missing or blank profile* → *A party member who will never file*
  requires it on every value and names mark-stripping as a known agent error; and the field it did
  match, `Specific:`, is the **profile** label, bound against the **derived** file.
  **Third amendment** — a Stage 9 re-gate found two documentation defects and took one scope
  decision. The defects: this document, and the shipped source comment it is repeated in, both stated
  the exit-4 fail-open as reaching *"the name arm only"*, which the entry-denylist change had already
  falsified against this document's own rule table; and the Coverage boundary stated the closed-enum
  exclusion as `Category:`-scoped while the Decision section stated it, correctly, as field-blind. The
  decision: **#123's AC 3 is narrowed to the Passport member**, so the `[THIRD-PARTY]` arm — which
  ships and fires as described — is no longer claimed as **complete** coverage of that member
  (residual 8).
  **Fourth amendment** — citation form only, and the whole population of it. This document cited three
  files by line number at **20 anchor tokens** across **17 citation sites**: `reference/data-model.md`
  (9 tokens, 4 anchor values, 7 sites), `agents/00-enrichment.md` (7 tokens, 6 sites) and
  `agents/06-validator.md` (4 tokens, 4 sites). The engine-wide data-architecture release rewrites the
  first and edits the other two, and a line anchor cannot survive a contended edit; every anchor is
  therefore converted to the **section-anchor form this document's own References section already used
  alongside them** — three of them into `reference/data-model.md` (§ *Needs*, § *Lifecycle facets*,
  § *Worked example — a per-traveler file*), which do resolve, and three into the two agent prompts,
  which **do not**: each of those three named a **bold lead-in** rather than a heading, so the
  verification claimed for them here was wrong, and the fifth amendment below repairs them. All
  twenty are converted in one act rather than the nine an earlier probe surfaced, so this
  document ends with **one** citation convention rather than two. **No decision, rule, residual,
  coverage claim or exit code is changed, and none is re-opened.** The cited text is unchanged and
  still resolves; only the way it is addressed is. Recorded here rather than by supersession because
  an Accepted ADR is immutable **as to its decisions** — the `reference/adr/README.md` convention binds
  a *change of decision* to a new ADR — and this document has been corrected in place three times
  before on exactly that footing. `ADR-009` records the decisions that release took; it does not
  supersede this one.
  **Fifth amendment** — the three agent-prompt citations the fourth amendment introduced, repointed to
  the headings that exist. Each named a **bold lead-in** inside a section rather than the section
  itself, so none of the three resolved; the fourth amendment's claim that all six were verified is
  corrected in place above rather than softened. They now read `agents/00-enrichment.md`
  § *Missing or blank profile* → its third branch, and `agents/06-validator.md` § *What You Audit* →
  its profile-privacy clause and → its third-party mirror case. **The third one was not a spelling
  slip.** `agents/06-validator.md` does carry a `Satisfaction Metrics Report` heading, but the
  sentence cited to it — that a third-party need *"by design has no governing trip-level constraint
  to key to"* — is not in it; that sentence and its mirror-case paragraph both sit in § *What You
  Audit*. Repointing to the similarly-named heading would have produced a citation that **resolves
  and is wrong**, which no resolution sweep can see. **Eleven sites**, across this document (8),
  `scripts/test-publish-guard.sh` (2) and `scripts/publish-trip-site.sh` (1) — every one a comment or
  prose line, no executable line touched. The lead-ins are kept as **within-section locators**, the
  form this document already used at the `Visa / entry` note. **No heading was renamed to match a
  citation**; the citations were moved to the headings. **No decision, rule, residual, coverage claim
  or exit code is changed, and none is re-opened.**
  **Sixth amendment** — citation form only, and the last of it. Three citations of
  `reference/data-model.md` in this document carried the bare basename where the other nine carried
  the path: the § *Needs* citation in the Decision's non-member list, the § *Worked example — a
  per-traveler file* citation in the derived-model paragraph, and the § *Needs* citation of the
  third-party exception. The fourth amendment replaced their line anchors and left the path form as
  it found it. All three now carry `reference/`, so this document names that file one way throughout.
  **No decision, rule, residual, coverage claim or exit code is changed, and none is re-opened.**
  **Seventh amendment (2026-09-11)** — the privacy-control-integrity release, consolidated. Four
  cards changed behaviour this document describes and a fifth recommends a separate record; rather
  than four parallel edits to one Accepted ADR, **one card is the single editor** and this is that
  amendment. It reconciles rather than concatenates: where two cards handed conflicting text for the
  same sentence — a projection tag declared a closed **two**-value enum, and a third projection
  requiring a third value — the later measurement supersedes, and the **three**-value form is what
  ships.

  **Two claims in this document were verified FALSE and are corrected in place, not softened.**
  (i) The record declaration in decision 1 named `<member>` as `passport` or `third-party`. Column 1
  of the record stream is only ever `entry` or `field`, measured over all six emitters with a control
  arm firing; the two named values are never produced, and the abort no longer prints that column.
  (ii) *What is caught* claimed a bad merge stripping **both** marks was caught as UNDETERMINED,
  citing a suite arm. That arm's fixture carries the stripped marks **and** a recorded supersession,
  and its verdict rests entirely on the second — remove only the supersession line and the same
  fixture publishes. The arm passed while the thing its own message named was unguarded. The coverage
  claim is retracted, the arm is split, and the gap is carried as residual 9.

  **What else changed.** The guard matches three projections rather than two, and character
  references are resolved on every arm. The abort names a position in the **evaluand** with the model
  coordinate demoted to provenance, and the line map it rests on is stated as a precondition. The
  orphaned-mark backstop is asked **per mark** rather than per file. An enumerated zero now carries a
  control arm inside the predicate. The field limb reads a wrapped value line by line, as the entry
  limb already did. The entry's structural sub-headings are no longer class values — two of them were
  aborting publishes on ordinary English words. The rewording limit is stated as two measured numbers
  rather than one qualitative sentence. The residual list goes from eight to **eleven**: residual 5
  narrows to nothing but paraphrase, residual 6 is dispositioned FIXED with one survivor, and three
  are new — the connective-vocabulary narrowing this release accepts, the silent mark strip, and the
  class-source over-capture that remains one shape over.

  The architecture below — value-keying, the class-source seam, the 0/1/2 contract — is unchanged
  through all seven. Its **scope** is corrected, and the coverage boundary states the measured
  boundary rather than the intended one. Where any amendment disagreed with an earlier claim in this
  document, the claim is **corrected in place**, not softened.
  **Ninth amendment (2026-09-26)** — a pointer at the validator's publish-bound source set, which
  option 2 below and the coverage boundary's first layer state as the sources
  `reference/site-layout-spec.md` § 9.1 names. The records of the *site serves every phase*
  milestone, each `Proposed`, add members to that set, each from the Wave-1 slice that lands it:
  [the private-site record](ADR-030-what-the-private-site-may-show.md) moves the destination shortlist
  to `bound`, [the group-snapshot record](ADR-037-group-snapshot.md) adds the group snapshot, and
  [the contact and emergency record](ADR-038-contact-emergency-group-visibility.md)
  adds the group contacts file. The slice that lands each member also adds it to the validator's
  inline list, and § 9.1 remains the authority. Both sentences are retained, with an inline pointer
  at option 2's. **No decision, rule, residual, coverage claim or exit code is changed, and none is
  re-opened.**
- **Deciders:** repo maintainer
- **Driving work:** #123, the plaintext content guard. Establishes the mechanism, the class-source
  seam that #278 later re-keys, and — above all — the coverage boundary this layer does and does
  not hold. Discharges the sequencing constraint `ADR-007` § 4 places on the publish-addressing
  slice (#266).

## Context

`scripts/publish-trip-site.sh` has two publish limbs. The encrypted limb runs `verify_ciphertext`
immediately before every push, and `cmd_update` runs it again on every re-publish. The
`--plaintext` limb — the one whose output is immediately world-readable, with no passphrase in
front of it — copies the rendered HTML straight into the publish directory with **no content
inspection at any point**. The guarded limb is the one that needed guarding least.

The obvious remedy, calling the existing guard from one more place, does not work. `verify_ciphertext`
is a *ciphertext* predicate — "is this encrypted?" — not a *content* predicate — "is this safe to
publish?". All four of its checks invert on plaintext input:

| Check | Requires | On a plaintext publish |
|---|---|---|
| (a) | StatiCrypt encrypted-payload markers | absent → fails |
| (b) | a passphrase prompt | absent → fails |
| (c) | visible text ≤ 200 chars | an itinerary runs to hundreds+ → fails |
| (d) | no source token appears in the output | on plaintext the source **is** the output → fails |

`scripts/test-publish-guard.sh` case A already encodes this: it asserts that certifying the
plaintext source as its own ciphertext **must fail**. Wiring the old guard into the plaintext limb
would abort every plaintext publish — removing the feature rather than guarding it.

The class of content that must not be published is defined in `agents/06-validator.md`, in prose, and
holds exactly two members today: a traveler's **Passport** value (issuing country and validity —
`reference/data-model.md` fixes it at "country + validity only — never a number"), and **every
`[THIRD-PARTY]`-marked value** in `outputs/traveler-model.md`, which describes a party member who was
never able to consent to the record, let alone its publication (`ADR-006`).

That definition pulls in two directions at once, and both pulls are explicit:

- It requires the **anonymized** form to be caught — *"a rest floor or a walking ceiling that reaches
  a published artifact with the name stripped is still a finding"*. In a small named party, stripping
  the name does not strip the identification.
- It **forbids** keying on the word "passport". The check binds to *"a specific traveler's captured
  value"*, and destination-level guidance that belongs on a published plan — a packing-list line,
  tax-free-shopping notes, the `Visa / entry` requirements enriched into `trip-context.md`
  `## Destination Baseline` — *"is correct content and is never flagged"*.

A keyword scan fails the second. A name-keyed scan fails the first. The mechanism has to satisfy both
at once, and that — not the call site — is the whole difficulty.

One further constraint shapes the choice. Publishing is irreversible in practice: content persists in
third-party caches and clones after a takedown, which is why `unpublish` says so in its own output.
The guard therefore has to be fail-closed in the strong sense — an *undetermined* result is a failure,
never a clean pass — which is the rule `agents/06-validator.md` already states for the same class.

## Decision drivers

- **Fail-closed on an irreversible action.** A false abort costs a re-run; a false pass publishes a
  passport value to the open web permanently. The file states the doctrine itself: *"A false abort is
  safe; a false pass leaks — bias to abort."*
- **The class needs exactly one home.** #278 will replace the membership rule with a declared
  publishability attribute. A guard that scatters class knowledge across its matching logic cannot
  absorb that change without a rewrite.
- **This layer must not become a second definition of the class.** The validator's audit and this
  guard read different artifacts at different times; the guard is a second layer, not a replacement.
- **It has to run where the publish runs.** The plaintext limb is an operator action in a terminal,
  never a Claude action (`ADR-007` § 2). There is no agent session to call and no network to rely on.
- **It must not print what it matches.** #123's AC 8 routes the regression suite into a GitHub Actions
  log on a public repository, and the strings this guard matches are passport values and third-party
  health needs.
- **An unusable fail-closed control is fail-open in practice.** This is the fourth place in this
  record where the same driver decides a call: a control that aborts correct content with no remedy
  available to the operator gets worked around rather than satisfied. It is why a bounded, declared
  and asserted narrowing was preferred to an accepted permanent abort at residual 6 and residual 11,
  why the short-value branch takes the fail-open side at residual 2, and why the witness proposed for
  residual 9 was rejected on the false aborts it would have introduced rather than accepted for the
  fail-open it would have closed.

## Options considered

1. **Marker scan** — scan the render for the literal marks (`[THIRD-PARTY]`, the label `Passport:`,
   the word "passport"). **Rejected.** *Kill-reason: it breaches the class definition in both
   directions at once.* It flags a legitimate packing-list line, a tax-free-shopping note and the
   `Visa / entry` baseline — all three of which the validator names explicitly as content that is
   never a finding — and it **misses** the anonymized carry-through, which by construction carries no
   marker at all. A predicate that over-blocks correct content *and* misses the named finding is not a
   cheaper option; it is a non-conforming one.

2. **Delegate to the validator agent** — invoke the `agents/06-validator.md` profile-privacy audit at
   publish time, or gate on the verdict it recorded in `outputs/validation-report.md`. **Rejected.**
   *Kill-reason: three independent breaches, any one of them fatal.* **(i) Not invocable** — the
   plaintext limb is a bash script an operator runs in their own terminal; there is no agent session
   for it to call. **(ii) Not deterministic** — a probabilistic judge fails in both directions under a
   fail-closed requirement: unreachable means every publish aborts, and a hallucinated "clean" is a
   silent fail-open in the only control standing on this limb. **(iii) Wrong artifact, wrong time** —
   the validator audits the five publish-bound *sources* named in `reference/site-layout-spec.md` § 9.1;
   this guard must certify the *render*, and `CLAUDE.md` routes a site tweak to a direct edit of the
   HTML with no agent involved, so the render can change after the last validation pass. The
   `validation-report.md` variant fails on (iii) alone: it certifies a different artifact at an
   earlier time. **[Pointer — ninth amendment (2026-09-26).** The set the validator audits grows with
   the publish-bound set, each member from the Wave-1 slice that lands it; § 9.1 remains the
   authority.**]**

3. **Value-keyed extraction and match** — read the class's own home, extract each traveler's captured
   *values*, and match those values against the render. **Chosen — see below.**

## Decision

**The predicate is keyed by the traveler's captured value, and the traveler's name is only ever
another member of the value set — never the join key.** That single choice dissolves the tension in
the class definition. The word "passport" is never a key, so a packing-list line and a `Visa / entry`
note are *structurally outside the class* rather than stoplisted after the fact — they were never
members. And the anonymized form is caught precisely *because* the name was never the join key:
strip the name from a rest floor and the value is unchanged, so the match is unchanged.

Four parts, all in `scripts/publish-trip-site.sh`:

**1. `nonpublishable_values <trip_dir> [site_html]` — the single home of the class.** It emits one
record per non-publishable value: `<limb>` (`entry` or `field` — the declaring parse limb of the row
that put the value in class, never a member name), `<field>` (a de-identified model locator),
`<rule>`, and the value. **An earlier revision of this sentence read `<member>` (`passport` or
`third-party`), and that was wrong from the first implementation.** Every record emitter writes one
of those two literals in column 1 and `passport` and `third-party` are never produced — measured over
all six emitters, with the control arm firing (`entry` and `field` present, the two named values
absent) — so the abort's leading coordinate was never a model coordinate at all, it was a parser
internal. The abort no longer prints that column. It returns `0` when the class is enumerated —
*possibly empty* — and `2` when the class cannot be determined. This function is the seam #278
re-keys: swapping the membership rule for a declared attribute is a change to this body alone.

**The `[THIRD-PARTY]` member is an entry denylist, not a field allowlist**, and the polarity is the
correction that matters most here — because it is the polarity #278 inherits. Under a
`[THIRD-PARTY]` entry, **every stated field value is in class**, which is what
`reference/data-model.md` § *Lifecycle facets* says in its own words: *"The bound is the entry class,
not a list of fields, so it holds for every facet below and for any facet a later release adds …
there is no default-allow outside it."* The first implementation enumerated exactly two things per
entry — the heading name and the value of a line labelled `Specific:` — so every other field
default-**allowed**.
Excluded **as non-members**, and this is the whole list: the `Passport:` **label**; the `Applies to:`
link in both its parenthesized derived form and its standalone profile form, together with the quoted
constraint name in the derived need-line head (`reference/data-model.md` § *Needs* — *"This is the link,
**never a copy** of the constraint text"* — its target lives in the publish-bound `trip-context.md`,
so keying on it would abort on correct published content); a value made **entirely** of the closed
need-category enum, which is schema vocabulary rather than a captured value; and every field of a
non-`[THIRD-PARTY]` entry other than `Passport:`, which is why the designed escalation path for a
first-party `[OPERATOR-PROVIDED]` need stays open.

**The parse binds to the entry, not to a label — because the corpus does not specify one.** The
label the first implementation used, `Specific:`, is the **profile** label. Measured over this
repository: line-anchored, it occurs 3× in `reference/data-model.md`, all three under
`# Traveler — Jordan` / `# Traveler — Pat` (i.e. `travelers/<name>.md`), and 2× in
`templates/traveler-intake.template.md`, which governs that same profile — and **0×** in
`agents/00-enrichment.md`, the spec that *writes* the derived model, and **0×** in
`agents/06-validator.md`, which defines the class. The derived model's own worked example
(`reference/data-model.md` § *Worked example — a per-traveler file*) writes a need as
`- Need → Hard Constraints "<c>" (Applies to: <n>); specific: <v>.` — a **mid-line, lowercase**
label, 4 occurrences, none line-anchored. The guard was parsing the derived file with the profile's
label.

The deeper finding is that a third-party need's line shape is **underspecified**, and that is what
decides the design rather than a second label. A third-party need cannot carry the first-party
derived shape at all: `reference/data-model.md` § *Needs* (the stated third-party exception) bars it from ever
escalating to a trip-level constraint or onto an `Applies to:` roster, and `agents/06-validator.md`
§ *What You Audit* → *the third-party mirror case* says it *"by design has no governing
trip-level constraint to key to"*. So the link head and the `Applies to:` are both
unavailable to it, and what remains — a category and a specific — is serialized nowhere. Probed
across every `.md` in the repository: of 44 fenced example blocks, 12 carry a `## <Name>` heading and
**0** carry a `[THIRD-PARTY]` entry. There is no worked example to bind to. Any label binding is
therefore a guess, and a guard bound to a guessed shape is the defect this replaces. The entry
denylist needs no label: it strips the link constructs and an optional label prefix, then takes
whatever the line states — which reads the derived need line, the profile-style block and a bare
bullet identically. **This is a finding about the corpus, not only about the guard**, and #278 is
where it becomes structural.

**The mark is read at both granularities, and the ordering is load-bearing.** `[THIRD-PARTY]` is
consulted on the entry heading **and** on each value line, as a union.
`agents/00-enrichment.md` § *Missing or blank profile* → *A party member who will never file* requires
the mark on *"every value sourced this way"*, and — in that same section's supersede-don't-merge
paragraph — names mark-stripping as a **known agent error** that *"silently strip[s] the key the
publication guard depends on"* — the exact state in which a heading-only read enumerates zero
third-party records and publishes. The value-level mark is read off the **raw** line, *before*
`clean()` runs: `clean()` deletes every bracketed provenance mark as metadata, so a mark consulted
after it has already been erased. Two backstops sit behind this. A `[THIRD-PARTY]` mark present in
the file that resolves to **no** class record is `2` — an unresolved *presence* is no more an empty
class than an absence is. And a recorded third-party **supersession** with no per-traveler profile to
support it is `2`: the sanctioned provenance change is triggered by the person filing their own
profile (`agents/00-enrichment.md` § *Missing or blank profile* → *When that person later files their
own profile — supersede, do not merge*), so a supersession with no profile behind it is
indistinguishable from the bad merge that same paragraph forbids by name.

It reads **two sources, not one**. `outputs/traveler-model.md` is a `[DERIVED]` projection —
`CLAUDE.md` makes `travelers/<traveler>.md` authoritative and has the enrichment agent refresh the
model from those files whenever they change — so the Passport member is read from the per-traveler
files as well. `[THIRD-PARTY]` members are read from the model alone, because such a subject has no
file anywhere by construction. Binding only to the projection was measured to publish a passport that
was sitting in `travelers/rowan.md` at `rc=0`, reporting the class as *genuinely empty*: a silent
fail-open wearing the costume of a clean determinate measurement.

The projection is also **checked for freshness**, using this file's own `_epoch_of_file` / `_is_stale`
idiom — the one `cmd_list` already uses to flag a locally-rebuilt site against its deployment. A
per-traveler profile newer than the model is `2`, because the model has not absorbed it. An **empty**
class read from a model that predates the render is `2` as well, because that is the exact shape of
the measured fail-open. The second rule is deliberately conditioned on emptiness: in the normal
authoring order the render is written *after* the model, so an unconditional "render newer than
model" gate would refuse every correct publish rather than more of them, and an unusable fail-closed
control becomes fail-open in practice.

**2. The match rule travels *with* the record, assigned at membership time.** Membership and
matchability are one decision, so they are made in one place — which is what leaves the predicate a
pure consumer with no class knowledge.

| Member | Shape | Match rule |
|---|---|---|
| `Passport` value | short structured field | every distinctive token of the value must appear, and the occurrences must fall inside a 25-word window **within one structural block**; fewer than 2 distinctive tokens is undetermined |
| `[THIRD-PARTY]` field value, ≥ 5 words | prose | contiguous 5-word containment; a pure-stopword window is not a key |
| `[THIRD-PARTY]` field value, < 5 words | short field | whole-phrase whole-word match; a value with no distinctive token is a *declared non-key* |
| `[THIRD-PARTY]` name | proper noun | whole-word match, **stoplisted like its two siblings**; a name that reduces to no distinctive token is a *declared non-key* |

**The rule is chosen from the value's own word count, and that is a mitigation rather than a
preference.** Under an entry denylist most third-party fields are short, and the prose rule reports
anything under five words as *below its keyability floor* — which the predicate surfaces as
UNDETERMINED, aborting **every** publish of that trip forever, with no remedy. That is the unusable
fail-closed control this document already argues against in the name-arm note below, and it would
have arrived as a side effect of widening the class. Two things prevent it: the short branch above,
which is determinate on a short value; and the closed-enum exclusion, which keeps a `Category:` line
from keying on `rest`, `timing` or `other` and aborting on ordinary itinerary English. A category
carrying text **beyond** the enum is a captured value and still keys. `Category:` is the *example*,
not the scope: the exclusion is **field-blind** — it tests the value text alone and applies under any
label. See the Coverage boundary, where scoping it to `Category:` is recorded as the wrong fix.

The block scoping and the stoplist on the name arm are both corrections, not refinements. The
25-word window alone was calibrated on a fixture carrying **one** occurrence of each token; a real
itinerary repeats both, so an N-day trip offers N² candidate pairings and a day-boundary pairing
lands inside 25 words. Measured: `Passport: Irish, valid to 2027` against a clean render that
mentions an Irish pub each day under 2027 date headings aborts **from two days onward and never
recovers**, while the same render with a 2033 validity publishes — isolating the cause to token
recurrence. A flat word window cannot tell *both facts in one sentence* from *one fact at the end of
Tuesday and the other in Wednesday's heading*; a block boundary can. Likewise `is_stop` was called in
the conjunctive and phrase branches but not the token branch, so a member named **Will** — a word in
this guard's own stoplist — aborted every publish of that trip, permanently, with no remedy that did
not require deleting the record the guard exists to protect.

A **single** rule across the whole class was tried first and falsified: a passport value is 2–5 words
*by construction*, so a uniform word-count floor makes every plaintext publish undetermined — forever,
for every trip. The conjunctive rule is also strictly more sensitive for that member than containment
would be: it catches a reworded ("… passport valid until 2033") and an order-swapped ("2033 is the
expiry on her … document") carry-through that no contiguous run would match, while still passing a
clean render that says "passport" three times. Both parameters were chosen on a measured sweep rather
than by taste, and both discriminate: at a floor of 3 an incidental run aborts a clean render; with an
unbounded window an innocent render that mentions one token early and the other late flips to a false
abort.

**3. `verify_publishable_content <site_html> <trip_dir>` — a pure consumer, matching three projections.**
*(Superseded in part (2026-10-29, Thursday) by [ADR-050](ADR-050-reading-by-shape-as-a-fourth-arm.md),
as far as this decision sets the projection count at three; the rest of this decision stands.)*
It returns `0` (nothing non-publishable reached the published file), `1` (a hit), or `2`
(undetermined). Three codes where the sibling guard has two, because the regression suite has to tell
a *hit* from an *undetermined*: under a binary contract a guard that aborted for the wrong reason
would still pass its own tests. The call site collapses both non-zero codes into one `die`, so the
command's behaviour stays binary.

**The evaluand is the published file, not the painted page.** `cmd_publish` copies the whole file, so
each record is matched against *three* projections of it and a hit on any is a hit:

| Arm | Projection | Covers |
|---|---|---|
| visible | `strip_to_text_blocks` | text nodes — what a reader sees |
| published | `strip_to_published_text` | HTML comment bodies, every attribute value, `<script>`/`<style>` bodies |
| joined | `strip_to_joined_text` | visible text with single-line INLINE tags removed and no space inserted, so a tag that splits a word cannot hide the value. A separate arm rather than a change to the visible projection: the rejoin cannot be made conditional on anything the markup offers, and applying it to the arm that carries the verdict would fuse two legitimate adjacent links into one false token. Character references are resolved on **every** arm before tokenization. |

*(Superseded in part (2026-10-29, Thursday) by [ADR-050](ADR-050-reading-by-shape-as-a-fourth-arm.md),
which adds a fourth arm; the three rows stand.)*

Together these cover every content-bearing byte; what neither covers is tag names and attribute
names, which are machinery and carry no trip content. Matching only the visible projection was
measured to publish a class value carried in a comment, a meta description, an img alt, an inline
script, an aria-label, a style comment, or a `data-*` attribute — **7 of 8 surfaces tried**. (The
eighth, `<title>`, is visible text and was already caught.) Two of the seven — the img `alt` and the
meta description — are read aloud by assistive technology and shown in every link preview, so they
are not even hidden. This is `verify_ciphertext` check (d)'s own idiom: that check greps the **raw
bytes**, all but the one encrypted message, precisely because the visible projection is not what gets
published. (d) mitigates its false positives by subtracting a content-free decoy built by `make_boilerplate` from the same
StatiCrypt build; this repo has no site build to run a decoy through, so the same subtraction is made
**structurally** — tag names and attribute names are dropped at extraction rather than differenced
away afterwards.

Fail-closed means `2` — abort — whenever the class or the render cannot be determined, as it is
when the traveler model is absent, is not a readable regular file, is empty, or parses with **zero
`## <Name>` entries recognized**; when a per-traveler profile is newer than the model, or is
unreadable, or either mtime cannot be read; when the class reads empty from a model older than the
render; when a class value is below its rule's keyability floor; and when the render is unreadable
or yields under 20 words of visible text. But a model that **parses with a
genuinely empty class, and is not stale, returns `0` and publishes**. That distinction is
load-bearing: a parsed-and-empty class is a *measurement*, an unrecognized or stale file is a
*degradation*, and collapsing them would make a broken parser indistinguishable from a trip that has
nothing to hide.

**4. The abort names a position in the EVALUAND, keeps the model coordinate as provenance, and never
echoes the value.**

A locator names a position in the artifact the guard was asked to certify — `<site.html>:<line>` for
the published file, `<change-summary.md>:<line>` for the summary — followed for the HTML guard by a
projection tag from a closed **three**-value enum: `visible text`,
`retrievable markup (comment, attribute or script body)`, or `joined markup (an inline tag split a
word)`. *(Superseded in part (2026-10-29, Thursday) by
[ADR-050](ADR-050-reading-by-shape-as-a-fourth-arm.md), which adds a fourth value; the rest of this
decision stands.)* The order is the arms' own order, so a hit is attributed to the weakest projection that saw
it — the one the operator can read on the page before opening the source. The model coordinate is
retained under `provenance`, because the operator still needs to know *what* leaked in order to judge
the render edit, but it is no longer the leading, actionable coordinate.

The reason is a user consequence, not a presentation preference. The model and the render are
independent artifacts and the guard re-reads both, so an abort naming only the model makes "delete
the record" the discoverable fix — and that clears the abort while leaving the value in the published
file. Every HIT arm therefore states the direction in terms: *fix the RENDER at that line; deleting
the model record clears this abort WITHOUT clearing the leak.*

Direction is stated **both** ways. An abort about the **model** — a value below its keyability floor,
a declared non-key, a matcher failure, an orphaned mark, a parse whose own control fixture read empty
— carries **no** render locator, because it fires when nothing matched and no render position exists;
synthesising one would be inventing a coordinate. Each names its own remedy surface instead: the
record for the floor and the non-key, the matcher for a matcher failure, the model for an orphaned
mark.

The locator is **computed and emitted, never stored**, and never written into tracked markdown. That
constraint is load-bearing rather than stylistic: this repository forbids a `path:line` reference in
tracked markdown because a line citation into a living document goes stale, and its own suites state
the reconciling rule — a line number is legitimate as the **output** of a probe and illegitimate as a
stored **input**.

The locator carries no class content: a path, an integer, and a closed-enum tag, and nothing else.
Never the matched value, never a member or traveler name, never heading text, never surrounding
words. This preserves the "never echoes the value" half of the original decision unchanged, and
replaces only its "names the member" half — which never named a member in the first place, per
decision 1 above.

The original divergence stands: `verify_ciphertext` prints the token it matched and this guard does
not. Under AC 8 this suite runs in a public Actions log, so echoing would make the guard leak exactly
what it exists to protect. The report does not name the traveler either — a `[THIRD-PARTY]` entry's
*name* is itself a member of this class, so naming the person would be the same leak by another
route.

**The line map is a precondition, not an assumption.** The render-side locator is computed by
extending the block-sentinel idiom from block boundaries to line boundaries: a line sentinel is
injected once per line **after** the strip, counted by the matcher, and dropped from the token stream
exactly as the block sentinel is. The ordering is load-bearing — injecting before the strip lets a
multi-line tag and a `<script>` deletion swallow the sentinels inside them, producing a line number
that is consistently, plausibly, silently too small.

**Any transform applied to a projection must therefore be line-count-preserving**: a transform that
consumes newlines re-emits them. Without that rule, an added transform shifts every locator
downstream of it while the suite stays green, because the token stream remains valid while the line
map rots. That clause is what binds the character-reference decoder: it resolves references **only**
to printable ASCII and maps everything else to a space, because a reference decoding to a newline
would shift every reported line after it.

Residual, beside the block sentinel's: a render containing the literal line-sentinel token would
split one source line into two and shift reported lines after it. Unlike the block sentinel's
residual this cannot affect **matching** at all — the token stream is identical either way — so its
only effect is a misreported position.

The guard is called once, in the plaintext limb, **before** the typed-`PUBLISH` confirmation and
before anything is copied to the publish directory. Before the prompt rather than after: either
placement satisfies "nothing is copied", but asking someone to type `PUBLISH` and *then* refusing
trains the operator to read the prompt as noise. `verify_ciphertext` is unchanged, and still guards
the encrypted limb of `publish` and all of `update`.

## Consequences

**Positive**

- The unguarded limb is guarded, and it is the limb whose output is immediately world-readable.
- **De-attribution** is handled by construction: the name was never the join key, so stripping it
  changes nothing about the match (L3).
- **Correct destination-level content is a non-member by construction — and that is a statement about
  MEMBERSHIP, not about OUTCOME.** An earlier revision of this document claimed both directions of
  the class definition were satisfied "by construction rather than by a stoplist", with destination
  content *"never a member"*. The membership half is true and is the mechanism's real achievement:
  the word "passport" is never a key, so a packing-list line and a `Visa / entry` note are outside
  the class rather than stoplisted after the fact. **The outcome half is false, and measurement
  contradicts it.** The *matcher* re-introduces the over-block the *membership* design was built to
  prevent: 3 of 3 renders carrying both Passport tokens inside one legitimate structural block
  falsely abort, against 2 of 2 controls that publish — and one of the three is a `Visa / entry`
  line, the exact class `agents/06-validator.md` § *What You Audit* → *Profile-privacy
  non-publication* → *What is not a finding* names as *"correct content [that] is never flagged"*.
  It is fail-**closed**, so it leaks nothing; it is a false abort on protected content, and this
  document's own argument at the name-arm note — *an unusable fail-closed control is
  fail-open in practice, because it gets worked around* — applies to it unchanged. **It has since
  been dispositioned: FIXED, with one irreducible survivor**, and residual 6 below carries the
  measurement. The correction to the outcome half of the original claim stands unchanged — it was
  the matcher that re-introduced the over-block the membership design prevents, and that remained
  true for three revisions of this document.
- The class has one home with a stable contract, so #278 re-keys it in a single function body — the
  predicate, the call site and every test assertion are untouched.
- `verify_ciphertext` is not read, called or edited by any of this, so the encrypted limb's behaviour
  is unchanged by construction rather than by testing.
- The trust boundary `ADR-007` § 4 deferred can now open: the control that was missing exists, and the
  publish-addressing slice (#266) is unblocked.

**Trade-offs, and one is a real cost**

- **A trip whose non-publishable class cannot be determined cannot be plaintext-published.** That is
  the correct direction and it is cheap to remedy — `--plaintext` is the opt-out from the privacy
  default, the encrypted path is unaffected, and the remedy is to publish encrypted, which is what the
  system wants anyway. A trip that never ran enrichment cannot opt out of encryption.
- **False positives are accepted, and one is known.** A third-party member's name is matched
  whole-word, so a person whose name coincides with a venue on their own trip aborts the publish. The
  obvious fix — subtracting venue names from a trip-specific corpus — was **rejected**: that corpus is
  trip-specific, so it would silently remove from the class exactly the person most likely to collide.
  A fail-open inside a fail-closed guard is the wrong trade, whatever it buys. The one narrowing made
  is the stoplist now shared with the other two arms, and it is a **declared non-key** rather than a
  silent skip — see residual 2 below. A name that is merely *uncommon* still keys and can still
  over-block; that remains accepted.
- The guard's parser binds to structural markers (`## <Name>`, `[THIRD-PARTY]`, `Passport:`) that are
  guaranteed only by agent prose in `agents/00-enrichment.md` and
  `templates/traveler-intake.template.md`; no schema pins them. The third-party arm no longer binds
  to a **need-field label** at all — it takes what an entry's lines state — precisely because the
  corpus specifies no such label for this artifact, and the first implementation guessed one and
  guessed wrong. That removes the largest instance of this residual without removing the residual: a
  total format drift is still caught loudly by the zero-entries rule, and a **partial** drift — the
  `Passport:` label renamed, or the `## <Name>` heading form changed — still degrades quietly.
  Reading the per-traveler profiles widens the surface slightly: the profile parse binds to the same
  `Passport:` label and has no zero-entries backstop of its own, since a trip with no profiles is
  legitimate. **That an entry-class bound had to be inferred from prose in three separate documents,
  with no worked example of the entry it governs, is itself the finding** — and it is a strong
  candidate for what #278 makes structural.
- The suite now runs in CI with a strict skip mode, so a transient npm-registry outage turns the check
  red. Accepted deliberately: the alternative is a green that proves less than it appears to.

**Coverage boundary — the part most likely to be forgotten and then over-claimed**

This section states the **measured** boundary. Every claim in it is pinned by a case in
`scripts/test-publish-guard.sh` groups L, M, N and O, each with a control arm, because a boundary
that is asserted rather than measured is the thing this section exists to prevent. An acceptance
review found the previous revision of this section diverging from the measurement in **six** places —
five silent omissions and one affirmative claim the measurement contradicted. All six are corrected
here: three by fixing the guard (the field allowlist, the heading-only mark, the model-shape
mismatch) and three by stating a residual that was previously absent or under-described (encoding
transforms, the same-block over-block, the line-based floor).

A **second** acceptance review, run on the revision that made those corrections, found six further
divergences and **two internal self-contradictions** — a section written to state the measured
boundary had come to disagree with the Decision section above it. Both self-contradictions are
corrected in the third amendment: the field-blind enum exclusion, immediately below, and the exit-4
scope, in residual 2. **Four divergences remain open and are named rather than fixed**, because the
Stage 9 re-gate scoped that amendment to the false statements and the self-contradictions. They are
listed here so this section does not read as complete: the `Applies to:` exclusion is **label-bound**,
so identical constraint text under any other label falsely aborts; the third-party supersede detector
is a loose whole-file two-substring test, and its `exit 5` also short-circuits a genuine hit into
UNDETERMINED; a **fully silent** mark strip — both marks gone, no supersession recorded, a real
profile present — returns `0` and appears in none of the residuals below; and the line-based floor
mitigation flipped a short value with partial carry-through from abort to publish. The first two are
fail-**closed** (false aborts); the last two are fail-**open**.

**What is caught.** A class value anywhere in the published bytes — visible text, an HTML comment,
any attribute value, a `<script>` or `<style>` body — on any of the 8 surfaces measured (group M1). A
value that reaches the render **de-attributed**, with the traveler name stripped, by construction:
the name was never the join key, so removing it changes nothing (L3). **Any** stated field of a
`[THIRD-PARTY]` entry, not a nominated subset of them (O1) — excluding the entry's own structural
sub-headings, which name a section rather than stating a value (O7). A third-party value whose
entry-heading mark has been stripped but whose value-level mark survives (O2). A third-party need
written in the **real derived-model shape** rather than the profile shape (O3). A **recorded
supersession with no profile to support it**, as UNDETERMINED (O4b), and a `[THIRD-PARTY]` mark that
resolves to no record, as UNDETERMINED — now asked **per mark**, so an orphaned mark is no longer
absolved by an unrelated entry having parsed (O4c, L11b). A passport value that is reworded or
order-swapped **within one block** (N1d). Either line of a **wrapped** field value, matched as
siblings, so a render carrying only the continuation half no longer publishes (O9b). A passport that
exists only in `travelers/<traveler>.md` and has not reached the projection yet (M3d). A projection
that is stale against its first-party sources, or that reads empty while predating the render (M3b).
An enumerated zero whose own parse control fixture also read zero, as UNDETERMINED rather than as a
clean empty class (O8a).

A class value is also caught when it reaches the file **encoded** rather than spelled out: a numeric
or hexadecimal character reference is decoded before tokenization, and a value split by an inline tag
is rejoined on a dedicated projection. The decoder resolves references **only** to printable ASCII
and maps everything else to a space, which is not a convenience — a reference decoding to a newline
would shift every reported line downstream of it while the token stream stayed valid and the suite
stayed green.

**A bad merge that strips BOTH marks while retaining the values is NOT caught, and an earlier
revision of this list said it was.** It named O4b for that coverage. O4b's fixture carries two things
— the stripped marks *and* a recorded supersession — and its verdict rests entirely on the second:
hold everything else constant, remove only the supersession line, and the same fixture goes
`rc=2` → `rc=0` and publishes. So O4b passed while the thing its own failure message named was
unguarded, and it would have gone on passing if the strip hole had widened. The claim is retracted
here rather than softened; O4b's message now names the supersession, and the arm it was missing ships
as O4e, which pins the gap as a measurement rather than asserting a coverage that does not exist. The
gap itself is residual 9 below.

**What is deliberately NOT in class**, each pinned by a control arm that must publish: a first-party
`[OPERATOR-PROVIDED]` need, whose escalation to `trip-context.md` is the designed path (O5b, O3c); a
field value under an **unmarked** entry (O1c); and **any** value, under **any** label, that reduces
entirely to the closed need-category enum. That exclusion is **field-blind**, exactly as the Decision
section states it: `enum_only()` takes only the value text, and no field parameter is passed or
consulted, so `- Specific: heat` and `- Trigger: rest` are out of class on the same footing as
`- Category: rest`. An earlier revision of this section wrote it as *"a `Category:` value"* — a
narrower boundary than the one that ships, wrong in the **fail-open** direction, and in direct
contradiction of the Decision section above. O6b/O6c pin only the `Category:` case, so the suite
measures the narrow reading and not the shipped one.

**Scoping that exclusion to `Category:` is the obvious fix, and it is wrong.** Recorded here because
it was proposed as a one-line change and passed by three review layers. None of `heat`, `mobility`,
`dietary`, `health`, `rest`, `budget`, `timing`, `sensory` or `other` is in `_GUARD_STOP` — measured,
0 of 9 against a 115-token stoplist, with a control arm confirming `will`, `valid`, `passport` and
`the` are in it. So under a `Category:`-scoped exclusion `- Specific: heat` becomes an in-class
**one-token key** on the token rule, and the guard aborts every publish whose itinerary contains the
word "heat" — permanently, with no remedy that does not delete the record the guard exists to
protect. That is the unusable fail-closed control CD-2 (the **Will** defect) existed to remove,
re-created at a wider blast radius: a broad fail-**closed** traded for a narrow fail-**open**, which
is the worse of the two by this document's own argument. The real problem is that a short value drawn
from common English vocabulary is not safely keyable by string matching at all. That is a
class-definition problem, not a guard defect, and it belongs to #278.

**What is not caught, and why. Eleven residuals — five deliberate, three that are open defects stated
rather than claimed solved, two now dispositioned as fixed with a stated survivor, and one that is a
scope decision taken at the Stage 9 re-gate:**

1. **Paraphrase — and the limit is measured, per rule, rather than qualitative.** A value the hub
   **reworded** on its way into `final-itinerary.md` breaks the match and is **missed**; a paraphrase
   is a judgement no string match can make. #278 states the same limit in its own words, and that is
   the reason #278 exists.

   **An earlier revision stated this as though a rewrite were needed. It is not, and the threshold
   differs by rule**, so the boundary is stated as two numbers rather than one:
   - `phrase` — the entry limb, and any value of `GUARD_NGRAM` tokens or more. **One** substituted
     word defeats any value of **nine tokens or fewer**, and is caught at ten and above. Derivable
     rather than arbitrary: a substitution at position *k* leaves surviving runs of *k−1* and *n−k*,
     so the value survives only when one of those still reaches *F*, i.e. when *n ≥ 2F*. Measured
     over n = 5…12, flipping at exactly 10.
   - `conjunctive` — the `Passport` and `Documents` rows. **One** substituted **distinctive** word
     defeats the match **at any length**, because the rule requires every distinctive token of the
     value to occur, so removing one ends it. Measured over the same n = 5…12, missed at all eight.
     Control: substituting a **stoplisted** word instead leaves the match intact, so this is the
     distinctive-token requirement and not fragility in general.

   The conjunctive row is the member residual 8 records AC 3 as narrowed to, so the sharper of the
   two limits applies to the row the narrowing kept — which is precisely why the earlier qualitative
   phrasing understated the exposure. A suite arm grades the sweep, so these numbers fail the day
   they stop being true.

   **Paraphrase is not the only missed transform** — an earlier revision of this section implied it
   was. It later named **three** transform classes; residual 5 below says what the guard reads of the
   two mechanical ones, and where that is recorded.

   **No reading applies a style sheet.** Text a rule in the page's own styles keeps from rendering, such
   as an element styled `display: none`, is read as the file carries it, on each projection.
   [ADR-058](ADR-058-the-guard-reads-the-page-as-a-browser-tokenizes-it.md) records the text HTML's own
   rules keep from rendering that one of its readings drops, and the text it reads as written.
2. **The exit-4 declared non-key — a stopword-only third-party name, OR a stopword-only short
   third-party value.** `is_stop` applies to the name arm as it always did to the other two, so a
   member named **Will** is a *declared non-key* and their name reaching the render is not caught
   here. **The fail-open reaches both arms of this member, not the name arm alone.** Within the
   matcher, exit 4 is emitted from the `token` rule and from nowhere else (the `exit 4` in the model
   parse is the unrelated orphaned-mark backstop and means UNDETERMINED — same digit, opposite
   polarity), and the rule table above assigns `token` to two kinds of record: every third-party
   **name**, and every third-party **field value under five words**. So a short need value with no distinctive token in it — `Timing: not on the day`,
   `Specific: no more than most` — is a declared non-key too, and the need text reaching the render
   is not caught either (3 of 3 measured, against a control carrying one distinctive token that is
   caught). An earlier revision of this residual said the value arm was *untouched*. That was true
   only while the third-party value rule was a hard-coded `phrase`, which has no exit-4 path; the
   entry denylist replaced it with the word-count choice in the rule table above, and that is what
   extended exit 4 to the value arm — so the claim contradicted this document's own rule table for a
   full revision, and the identical claim shipped in `scripts/publish-trip-site.sh` alongside it.
   Both are corrected here rather than softened.

   What exit 4 does **not** reach: the **Passport** member, always matched under `conjunctive`, which
   has no exit-4 path at all — under two distinctive tokens is `3`, undetermined, and aborts; and a
   third-party value of five words or more, which takes `phrase` and ends at `1`, not `4`.

   The widening is deliberate in its direction even though it was not stated: `phrase` on a four-word
   value exits `3`, and a sub-floor undetermined aborts every publish of that trip forever with no
   remedy — an unusable fail-closed control is fail-open in practice because it gets worked around.
   Note the residual is **narrowed, not solved**: `_GUARD_STOP` is normalization vocabulary, not a
   list of names, and it was **not** extended here, so May, Art, Grace and Rosa still key — and can
   still over-block.
3. **A passport value split across two structural blocks (new).** Scoping the conjunctive window to a
   block is what stops a clean multi-day itinerary aborting forever, and it costs this: a value whose
   two facts land in different blocks — say adjacent table cells — no longer pairs. A carry-through
   into prose, which is the realistic shape, sits in one block and is still caught (N1d).
4. **Tag names and attribute names.** No projection covers them. They are markup machinery and
   carry no trip content; this is the structural form of `verify_ciphertext`'s boilerplate
   subtraction, and it keeps every attribute name out of the published-bytes arm's stream (M1h), so
   a member named like an attribute the page carries does not abort the publish (M1r). A render
   containing the literal sentinel `zzguardblockzz` would split a block that should not have split —
   a missed match, never a false abort.
5. **Paraphrase, and what the guard reads of the two mechanical transform classes.** This residual
   used to name three classes — paraphrase, entity encoding and mid-word tag splitting — and stated
   that the latter two were *"open, not accepted: unlike paraphrase they are mechanical and a
   normalizer could close them."* Each projection resolves a numeric character reference written with
   its semicolon, and a hexadecimal one written with a lowercase `x`, before tokenization, and a third
   projection removes an inline tag splitting a word with no space in its place.
   [ADR-058](ADR-058-the-guard-reads-the-page-as-a-browser-tokenizes-it.md) adds readings that read
   further shapes of both as a browser does: a numeric reference in HTML's other forms, a reference to
   a character of the classes those readings drop, and a word split by a tag that spans lines or carries a `>`
   inside a quoted value, by a comment that carries a `<` or a `>`, or by text inside one of the
   elements its Decision 5 names, where the word itself lies outside every element that Decision writes out. That says what the guard reads of each class, not that either is
   closed. Paraphrase is
   residual 1 above.
6. **The same-block over-block, dispositioned: FIXED, with one irreducible survivor.** The
   conjunctive rule paired both class tokens inside a flat word window, so on a trip to the country
   named in the passport, in the passport's own year, ordinary destination guidance aborted the
   publish. The window is now derived from the value's own key span rather than from a flat constant,
   and a match additionally requires one of the value's own non-distinctive tokens in the matched
   block. Measured over a nineteen-fixture discrimination matrix built for this purpose — nine
   over-block candidates, six true carry-throughs, three clean renders and one paraphrase — every
   over-block candidate aborted before the change and **one** does after, while **all six**
   carry-throughs still abort and no clean render aborts at any calibration setting.

   The survivor is irreducible rather than mis-tuned, and that is asserted rather than argued: it and
   one of the carry-throughs have the **same** measured within-block span and both carry the same
   connective token of the value, so no setting of the window and no connective test can separate
   them. A suite assertion grades the equality, so the claim fails the day it stops being true.
7. **The coverage floor is LINE-based, and a run that SPANS the wrap is still missed.** The model
   parse reads one line at a time, so a **wrapped** field value contributes each of its lines as a
   separate record rather than as one value, and each line is matched on its own: a contiguous
   5-word run of any *single line* is caught, a run that **spans the wrap point** is not, and a
   continuation line under five words falls to the short-value rule.

   **An earlier revision described this as one floor, and it was two.** It said the entry denylist
   *"improved this … but did not eliminate it"*, which was true of the **entry** limb and said
   nothing about the **field** limb — where the improvement had not happened at all. On the field
   limb the value was whatever followed the colon on the **first line**, and the continuation matched
   no field label, sat under no marked entry, and fell through to **no record at all**: a render
   carrying only the continuation half of a wrapped `Passport:` published, while the first line and
   the whole value both aborted. That is an under-block on the member AC 3 was narrowed to, so it was
   raised rather than documented, and the field limb now emits each continuation line as a sibling
   record. Both limbs read a wrapped value line by line.

   The closure is a **sibling record** and deliberately not a **joined value**. Joining the lines
   would also catch the spanning run — the limit stated at the top of this residual — but it
   lengthens the value fed to `conjunctive` and so widens the window residual 6 just narrowed;
   landing both in one release would make neither measurable. Measured neutral in the shipped form:
   with and without the continuation line, the over-block candidate, the carry-through and the clean
   render all return the same verdict. The join is the follow-on, once residual 6's calibration has
   settled.
8. **The `[THIRD-PARTY]` member is not claimed as completely covered — a SCOPE DECISION, not a
   defect statement.** #123's AC 3 originally required this class to cover *"every `[THIRD-PARTY]`-
   marked value"*. At the Stage 9 re-gate the operator **narrowed AC 3 to the Passport member**, and
   this document must not read as though the narrowing did not happen. **The third-party arm still
   ships, and it still fires on the cases it covers** — every stated field of a marked entry (O1),
   the value-granularity mark (O2), the real derived-model shape (O3), the bad-merge and orphaned-mark
   backstops (O4b, O4c). What is retracted is the claim of **complete** coverage of that member.

   Two things sit under the retraction, and neither is a coding error.
   **(a) A short, common-vocabulary value is not reliably keyable by string matching.** A third-party
   need is often four words of ordinary English, and every route out of that is bad in one direction:
   key it and an itinerary using the same ordinary word aborts forever (the `Category:`-scoping trap
   recorded above); do not key it and it publishes (residual 2's value arm, and the field-blind enum
   exclusion). The exclusion and the short-value branch pick the fail-open side deliberately, and the
   result is that the arm's coverage is real but partial.
   **(b) The corpus underspecifies the shape this arm parses.** Measured across every tracked `.md`
   in this repository: **44** fenced example blocks, **12** carrying a `## <Name>` heading, and
   **0** carrying a `[THIRD-PARTY]` entry. There is no worked example of the artifact this arm reads,
   so the entry denylist takes what a line states rather than binding to a shape — which is the right
   response to the underspecification and is not the same thing as covering the member.

   **#278 is where this is carried.** A declared publishability attribute settles the class by
   construction rather than by string match, which is the only move that resolves (a), and making the
   third-party entry shape structural is what resolves (b). Neither is reachable from inside
   `nonpublishable_values`. Read residual 2 and the enum-exclusion note above as the two measured
   instances of this one residual.
9. **A FULLY SILENT mark strip publishes — an OPEN DEFECT, and the one this document previously
   claimed was caught.** Two models differing only in whether the provenance marks survived, matched
   against one render: marked → `rc=1`, fully stripped → `rc=0`, and the stripped model is
   byte-identical in every observable to a model that genuinely has no third-party content. That is a
   zero-population verdict reached on a branch an empty population also reaches, which is exactly the
   shape ADR-019's Discriminating-Evidence Rule exists to eliminate.

   **No parse improvement can reach it**, and that is a property of the class rather than of the
   code: a `[THIRD-PARTY]` subject has no file anywhere by construction, so the model is the sole
   source and a full strip leaves no residue in it. Closing it needs a **witness** from outside the
   model.

   **The two witnesses available today were built and measured, and both were rejected on evidence.**
   Requiring an unbacked entry to carry a provenance mark rests on the enrichment contract admitting
   an unbacked entry only through the operator fallback — but its **flagged-gap** branch writes an
   entry with no file and no bracketed mark, so that premise is false as stated and the rule would
   refuse every trip carrying a `PROFILE MISSING` entry. Exempting the gap marker does not rescue it:
   measured against this guard's own suite at the release baseline, the rule still aborts thirteen of
   its assertions, nine of them the must-publish controls that prove the guard is not an
   always-abort — including the pair carrying this document's founding distinction, that a
   parsed-and-empty class is a measurement and publishes. A witness drawn from the same source cannot
   separate the two, because in that source they are the same file.

   **The closure is a model-side census attestation** — the enrichment agent emitting the count of
   third-party entries it wrote, which the guard compares against the records it enumerated. That is a
   change to the agent contract and to the model schema, not to this predicate, and every existing
   model would have to migrate. It is carried as the follow-on rather than attempted here. The gap is
   pinned by a suite arm that measures the publish and names its own inversion, so it cannot quietly
   stop being true.

   **What did close, and is not this residual:** the *orphaned* mark — a mark the parse resolves to no
   record — is now refused **per mark** rather than per file, so it is no longer absolved by an
   unrelated entry having parsed; and an enumerated zero whose own parse control fixture also reads
   zero is refused as a broken probe. Both are fail-closed paths this residual does not cover.
10. **An entry's structural scaffolding was in class; narrowing it by TYPOGRAPHY ALONE was a
   fail-open, and the corrected predicate still leaves shapes over.** The entry denylist takes what
   a line states, which is correct for a value line and wrong for the markdown scaffolding the
   derived model writes an entry body in. Two bold sub-headings — the ordinary English words
   `derived` and `desires` — became distinctive match keys, and a render carrying either aborted the
   publish on this repository's own shipped worked example.

   **An earlier revision of this residual called that narrowing "a false positive from class-source
   over-capture, never a leak". That sentence was false as shipped, and it is retracted here rather
   than softened.** The first narrowing excluded any line whose entire content was one
   strong-emphasis span. That reads TYPOGRAPHY and infers SEMANTICS, and the two do not imply each
   other: a third-party **value** written as a whole-line emphasis span was excluded exactly as a
   section name was, and was dropped from the class before the matcher ever saw it. Measured end to
   end on one value in three renderings — `- **Trigger: <value>**`, `- **<value>**`, and `**<value>**`
   on a line of its own — against a render carrying that value verbatim: **`rc=1` ABORT at the
   pre-narrowing baseline, `rc=0` PUBLISH after it.** A value that aborted before the narrowing
   published after it. The direction is what makes it a leak rather than a false positive:
   over-capture refuses correct content, while this released the content the class exists to
   withhold.

   `**Needs**` had always been excluded, but only by the accident that `needs` is a member of the
   closed need-category enum; its two siblings had no such accident. The exclusion was vocabulary-
   shaped where the thing being excluded is a section heading — but whole-line emphasis is not what a
   section heading **is**, only what one looks like. **The corrected predicate is that shape plus two
   bounds, and all three must hold.** The line is **not a list item**: a list item states something,
   and the only entry-body line shape the corpus specifies at all — the derived `- **Documents:**`
   line — is a list item carrying a value. And the span is a **bare label**: no sentence punctuation
   anywhere inside it, at most three words, at most 40 characters. Both bounds are borrowed rather
   than invented — 40 is the same short-run bound the label-prefix rule in the same function already
   applies, and three words sits one word above the longest structural section name the corpus
   declares and strictly below the word count at which this guard's own rule selection calls a value
   prose, so the exclusion cannot reach a value this guard itself classifies as prose. Both
   directions are asserted together, on one model carrying one value in all three renderings beside
   all three shipped sub-headings, so neither a revert nor a bare shape test passes it.

   **The stoplist remedy was measured and rejected**, rather than passed over. Adding the offending
   token to the normalization vocabulary clears one word and leaves the other aborting: it fixes an
   instance of the mechanism and not the mechanism, and it weakens the matcher for every value in the
   class rather than for the lines that are not values.

   **Two remedies wider than a shape test were measured and rejected as well.** STRUCTURAL POSITION
   — is the line preceded by a blank, followed by a blank, and then by content? — returns an
   **identical** signature on all 21 in-entry whole-line emphasis spans across both shipped models
   and on a third-party value planted in the same position, so it discriminates nothing here; the
   probe itself fires, on a no-blank-line variant, so that is a measurement and not a dead arm. A
   VALUE-VOCABULARY test collapses into a literal list of the three sub-heading names — which would
   be a second home for a class that has no corpus original, since nothing in the schema or the
   enrichment contract names those sub-headings at all, and which could not be read from the corpus
   either, because this is a NARROWING control and narrowing controls stay in code behind a diff.

   **What remains open, and it is three things rather than one.** First, the irreducible remainder
   of any shape test: a third-party value that is itself a bare, unpunctuated span of at most three
   words and under 40 characters — `**Vertigo**` alone on a line — is **still excluded**, because at
   that point a value and a section name are the same object. Second, a markdown **table header
   row** inside a marked entry is still emitted as a class record, so the entry's column names are
   still keys. It takes all of them in one render to abort, which is why no single ordinary word
   trips it, and it is pinned by a suite arm rather than left in prose. Distinguishing a header row
   from a data row needs lookahead the line-at-a-time parse does not have, so it is stated rather
   than guessed at. Third, the exclusion closes **one of five equivalent renderings**: `__X__`,
   `***X***`, `*X*` and `_X_` render the same emphasis and all remain **in** class, so an author who
   switches spelling re-opens the false positive. That third one is the fail-closed direction and is
   left as it is deliberately — widening the exclusion to cover them would widen the first residual
   above by four more shapes, and nothing in the corpus reserves any of these renderings for a
   section name. That decline is **pinned by suite arms `O7n`–`O7q`**, one per rendering, rather
   than left in prose: each holds its own span in the alternative spelling beside its `**` twin, so
   widening `bold_only` to any one rendering reddens that rendering's own arm rather than passing
   behind the rest.
11. **A carry-through that drops the value's own connective vocabulary.** The conjunctive rule now
   requires one of the value's non-distinctive tokens in the matched block, so a carry-through that
   keeps both facts and discards the words joining them — a paraphrase of the validity predicate — is
   not matched. This is a **narrowing of what the guard catches**, stated as its own residual rather
   than folded into the paraphrase residual above, so the boundary stays measured rather than argued.
   It is bounded by how much connective tissue the value carries: a value with none has nothing to
   require, the condition is vacuously satisfied, and only the proportional window applies. Both
   directions are asserted.

   The trade is stated because it is a real loss. The alternative was leaving a fail-closed control
   that refuses correct content forever — which this document argues three separate times is
   fail-open in practice, because an unusable control gets worked around rather than satisfied.

**This layer does not subsume the validator's audit.** Three layers hold this invariant and they are
not interchangeable:

| Layer | Surface | Artifact audited | When | Catches paraphrase? |
|---|---|---|---|---|
| 1 — agent judgement | `agents/06-validator.md` | the five § 9.1 publish-bound sources | at validation | yes, judged; for a passport or documents value, only where the line ties it to a traveller |
| 2 — **this guard** | `verify_publishable_content` | the **published file**, all three projections *(superseded in part (2026-10-29, Thursday) by [ADR-050](ADR-050-reading-by-shape-as-a-fourth-arm.md), which adds a fourth)* | at every publish | **no** |
| 3 — structural (#278) | a declared field attribute | the build's field selection | by construction | n/a — prevented, not detected |

The validator's dynamic-set clause — *"if the site build ever reads a new source, that source joins
this audit set"* — governs the **sources**; this guard governs the **published file**. Shipping layer
2 does not discharge layer 1, and a future reader should not conclude that it does — least of all for
residuals 1 to 3 and 9 to 10 above, where layers 1 and 3 are the only cover.

**The summary's guard is a conformance predicate, not a runtime guard.** `verify_summary_content`
applies this document's class to `outputs/change-summary.md` under the same return-code contract as
this guard, and the suite exercises it on every run — but nothing on a publish path calls it. That is
correct rather than a gap: the change summary is classed `internal`, it never reaches a rendered page,
and this guard's subject is the published file. Read the table above with that in mind — its `When`
column belongs to the surfaces the table names, and the summary is not among them. The predicate
establishes that the summary **conforms** to the class; it does not stand between the summary and a
publish, because the summary has no publish to stand in front of. The stronger bound on that artifact
is the derivation bound stated in `agents/05-hub-planner.md`: the generator may read only
`publish: bound` classes, so a non-publishable value is never read at all — a bound that holds by
construction rather than by inspection. The function's own header says as much in a local numbering
that is not this table's, so read each layer by what it does rather than by the number it carries.

## References

- The gap this closes, and its acceptance criteria: #123. The class re-key that supersedes the
  membership rule here: #278. The slice this unblocks: #266.
- Class definition (both members, the anonymized clause, the never-a-finding clause, and the
  fail-closed rule): `agents/06-validator.md` → *Profile-privacy non-publication*.
- Field shapes the parser binds to: `agents/00-enrichment.md` and `reference/data-model.md` → *Needs*,
  *Lifecycle facets*.
- Publish-bound artifact set and its intentional exclusions: `reference/site-layout-spec.md` § 9.1 / § 9.3.
- Consent model for third-party capture: `ADR-006-third-party-data-capture.md`.
- The operator-only bound on the plaintext limb, and the deferred trust boundary:
  `ADR-007-command-entry-point.md` § 2 and § 4.
- Implementation and regression coverage: `scripts/publish-trip-site.sh`,
  `scripts/test-publish-guard.sh` groups **L** (the predicate and its class source), **M** (published
  bytes, the name-arm stoplist, class freshness), **N** (the block-scoped conjunctive window) and
  **O** (the `[THIRD-PARTY]` entry denylist, value-granularity mark reading, the real derived-model
  shape, the bad-merge and orphaned-mark backstops, and the two over-block controls),
  `.github/workflows/publish-guard.yml`.
- The entry-class bound with no default-allow, and the `Applies to:` link-never-a-copy rule:
  `reference/data-model.md` § *Lifecycle facets* and § *Needs*. The only worked example of
  `outputs/traveler-model.md`, which is where the derived need-line shape is read from:
  `reference/data-model.md` § *Worked example — a per-traveler file*. The third-party entry's marks,
  cardinality and needs-only bound, the value-granularity requirement, the named mark-stripping
  error, and the supersede-don't-merge rule: `agents/00-enrichment.md` § *Missing or blank profile*
  → *A party member who will never file*. That a third-party need has no governing constraint to key
  to: `agents/06-validator.md` § *What You Audit* → *the third-party mirror case*.
- First-party source of the Passport member, and the label shape the profile parse binds to:
  `templates/traveler-intake.template.md`; the `[DERIVED]` status of the projection and the
  refresh contract: `CLAUDE.md` → *Satisfaction-layer artifacts*.

## Amendment history

**Amendment (2026-10-23, Friday) — § *Decision* 3: the sentence listing when the
guard returns `2` stops reading as the whole set; no decision changes.** The sentence opened
"Fail-closed means `2` — abort — when", and the list after it read as every path to `2`. It was not
every path: at the release baseline the guard also returned `2` with no rendered site or trip dir to
read, when it could not stage its own work, on a matcher that could not run — § *Decision* 4 names
that one — and on a publishability declaration it could not read or apply. It now also returns `2`
when a projection of the render fails, or when the published or the joined projection yields no
words, because a projection that did not run has not read the render. Each is an instance of the
rule § *Context* states, that an undetermined result is a failure, never a clean pass, and of the
contract § *Decision* 3 gives the code `2`. The sentence now leads with that contract and keeps its
list as instances of it. The paths themselves are settled design and this record does not restate
them: the guard states them in `scripts/publish-trip-site.sh`, and `scripts/test-publish-guard.sh`
pins the ones it grades, the projection paths among them in group L.

**Amendment (2026-10-29, Thursday) — the `Status:` line, § *Decision* 3 and 4, and the layer table:
the partial supersession by [ADR-050](ADR-050-reading-by-shape-as-a-fourth-arm.md) recorded; no
decision changes here.** ADR-050 adds a fourth projection to the set § *Decision* 3 matches and a
fourth value to the enum § *Decision* 4 closes, and leaves the rest of both standing. This amendment
records that decision and takes none: the `Status:` line carries the supersession, and an inline
marker points forward at Decision 3's heading, its projection table, Decision 4's enum sentence and
the layer table's row for this guard. The superseded text is retained as decided, so no wording is
replaced.

**Amendment (2026-10-29, Thursday) — § *Coverage boundary*, residual 4: the arm it cites, and its
count word; no decision changes.** Residual 4 said that dropping attribute names "is what stops the
published-bytes arm aborting on ordinary CSS and script", and cited M1d for it. M1d cannot fail for
that reason: with `attrs` made to keep each attribute name, M1d still passes, while M1h, which reads
that the attribute's own name is dropped, and M1r, whose renders expect a member named like an
attribute the page carries to publish, both fail. The sentence now cites M1h and M1r. It also
read "Neither projection covers them", which was written when the guard matched two projections;
none of them covers these names, so it reads "No projection".

**Amendment (2026-11-26, Thursday) — § *Coverage boundary*, residual 5, the sentence of residual 1 that
points to it, and a paragraph of residual 1 on style sheets: the claim that entity encoding and mid-word
tag splitting were closed is corrected; no decision changes.** Residual 5 said of the two classes *"They are closed"* and ended *"What remains
is residual 1 above, and nothing else."*, and residual 1 said *"two of those have since been closed"*.
A transform class is read shape by shape: the changes that resolved a numeric reference and closed up an
inline tag read the shapes measured when they were made, and [ADR-058](ADR-058-the-guard-reads-the-page-as-a-browser-tokenizes-it.md)
adds readings that read further shapes of both as a browser does. Each sentence now says what the
guard reads and where that is recorded, and the claim that nothing but paraphrase remains is
withdrawn; paraphrase is still residual 1. Residual 5's sentence *"A numeric or hexadecimal character
reference is resolved before tokenization on every projection"* now names the forms each projection
resolves — a reference written with its semicolon, and a lowercase `x` for a hexadecimal one — and
leaves HTML's other numeric forms to ADR-058's readings. Residual 1 gains a paragraph saying that no
reading applies a style sheet. The `Status:` line's account of the seventh amendment
records what that amendment did, and stands as written.

**Amendment (2026-12-22, Tuesday) — § *Decision* 3's account of `verify_ciphertext` check (d); no decision
changes here.** It said the check greps *"the **raw bytes**"*. Since the map library came into the page, the check
reads all of them but the one encrypted message, which is hexadecimal and where a short word made of
0-9 and a-f falls by chance. What that gives up is stated at `_published_around_message` in
`scripts/publish-trip-site.sh`. This guard reads no encrypted page, so nothing it decides moves.

**Amendment (2026-12-24, Thursday) — the layer table: what layer 1 catches; no decision changes.** The cell
read "yes, judged". Under [ADR-061](ADR-061-what-a-page-writer-can-come-to-hold.md) Decision 8 the
validator is given neither the passport answer nor the documents line. So a country standing alone, or
an expiry in other words, passes all three layers unless the line ties it to a traveller.
