# ADR-057: What the census decides of a required check's run — a path filter and a branch pattern refused, a computed advisory context accepted with an owner, and every `uses:` line in a required job pinned to a commit, superseding ADR-043 D5 and D7 in part

- **Status:** Accepted (2026-11-27)
- **Deciders:** repo maintainer
- **Driving work:** the *release scaffolding's own limits are each dispositioned and checked*
  milestone — its card on the run-time limits the required-check census printed as caveats, and
  its card on the actions a required job runs by a reference that can move. The operator ruled at
  that milestone's Collective Review: refuse the path filter and the branch pattern, accept the
  computed advisory context with the repository maintainer as its owner, pin every `uses:` line,
  and record all of it in one record that supersedes [ADR-043](ADR-043-required-check-census-parser.md)
  in part. This record transcribes those rulings.
- **What this record is.** A decision about what `scripts/pin-required-checks.py --census` decides
  of whether a required check reports on a pull request into `main`, and of what such a check
  runs. It is addressed to whoever edits the census, a workflow that holds a required job, or the
  census paragraph of `CONTRIBUTING.md`.
- **What this record is not.** It adds no required context and changes no host setting: every rule
  below runs inside the census step of `Workflow SAST (actionlint)`. It leaves the rest of ADR-043
  as decided.

## Context

**ADR-043 printed three cases as limits, each reading CLEAN.** Its D7 kept them under *WHAT A
PARSER CANNOT DECIDE*: a `paths:` filter on the `pull_request` trigger, which only each pull
request's diff settles; a pattern in a branch filter, which is GitHub's filter grammar to decide;
and the context an advisory job reports when its `name:` is computed at run time. Its D5 left a
`branches:` filter carrying a pattern, and a `branches-ignore:` filter holding an entry that opens
with `!`, to that grammar. Self-test arms held each at CLEAN — X96, X116, X119, X120 and X105 — and
the card this record answers asked that each be refused where the file shows it, graded against
the check runs where only the run can tell, or accepted with an owner and a reason.

**What a skipped workflow does to a required check is documented, not measured here.** GitHub
documents that a workflow its path or branch filter skips leaves its checks pending, which blocks a
pull request that requires them. It also documents that a negative pattern, an entry opening with
`!`, after a positive match excludes the ref — so `branches: [main, '!main']` leaves `main` out
although it names `main` literally. The milestone's adversarial design review found that shape
reading CLEAN under the refusal first drafted for it.

**The computed advisory context has more shapes than D7 named.** Besides an expression in `name:`,
a matrix extends a job's name with its values when it runs, as the census's own `RUNTIME-MATRIX`
text says of a required job, and a call to a reusable workflow reports under names composed with
the called workflow's jobs. Both naming rules are inferred from the census's refusal texts: neither
was measured, and the documentation pages read state neither.

**None of the refused shapes stood on the tree.** At `5ec5848`, read through PyYAML, no workflow's
`pull_request` trigger carried a path filter or a branch pattern, and no job carried a computed
`name:`, a `strategy` or a job-level `uses:`. A refusal of any of them lands without turning a
required check red.

**The actions the required jobs ran were named by a moving tag.** At `5ec5848` each `uses:` line
named `actions/checkout` or `actions/setup-node` by its major tag, which the action's publisher can
move, so what ran inside a required check could change with no change to this repository. GitHub's
secure-use guidance recommends a full-length commit. Dependabot, already configured here for
`github-actions`, updates a commit reference together with a version comment on the same line, and
moves a commit that no tag names to the action's latest commit rather than to its latest release.

## Decision drivers

- **Fail closed**, ADR-043's driver carried: where what GitHub does with a shape was not measured,
  the census refuses or reports a finding, and never reads the shape as clean.
- **Offline, inside the existing step.** No new context, no token and no network. A check that read
  the runs would be a job of its own, so a host change, and it would see a blocked pull request only
  after it was blocked, where the pending check already shows.
- **A refusal that costs nothing the tree carries.** Each refusal binds a shape no workflow carries,
  and its remedy changes no run into `main`.
- **Legitimate advisory shapes stay legal.** ADR-043 D3 keeps an advisory matrix job legal.
- **One form for a pinned action**, so a reader meets one shape and Dependabot makes one kind of
  update.

## Options considered

**A path filter on a required job's workflow.**

| Option | Outcome |
|---|---|
| Refuse it, `RUNTIME-PATHS` | **selected**: every instance shows in the file. A filter matching every path is refused although harmless, and deleting it changes no run |
| Grade it against the check runs a pull request reported | rejected: it needs a token, the network and a job of its own, which is a new context, and it sees a blocked pull request only once it is blocked |
| Accept it with an owner | rejected: the next required job under a path filter wedges every pull request it skips, on a tree the census calls clean |

**A pattern in a branch filter.**

| Option | Outcome |
|---|---|
| Refuse it wherever it decides whether a pull request into `main` runs the workflow, `RUNTIME-PATTERN`, an entry opening with `!` in `branches:` included | **selected**. `branches: ['**']` is refused although it admits `main`, and naming `main` literally changes no run |
| Refuse only a pattern with no literal `main` in `branches:` | rejected at the adversarial review: `branches: [main, '!main']` leaves `main` out by GitHub's documented ordered negation, and would read CLEAN under texts claiming the case graded |
| Refuse any pattern in a `pull_request` branch filter | rejected: it refuses `branches: [main, 'release/**']`, a common shape the literal already decides |
| Evaluate GitHub's grammar for `main` | rejected: the census would own a partial grammar it never measured, and read an unmeasured shape as clean wherever the two diverge |
| Grade it against the runs, or accept it with an owner | rejected, for the path filter's reasons |

**An advisory job whose context GitHub computes at run time.**

| Option | Outcome |
|---|---|
| Accept it, with an owner and a reason | **selected** |
| Refuse every such advisory job | rejected: it refuses every advisory matrix and reusable call, legitimate and common shapes, and reverses ADR-043 D3's "an advisory matrix job stays legal" with no instance on the tree |
| Refuse only where the computed context could equal a declared one | rejected: undecidable for an expression, so a partial check would read as full coverage, and for a matrix or a reusable call it rests on a naming rule `[INFERRED]` from the census's refusal texts and never measured |
| Grade it against the runs | rejected, for the path filter's reasons |

**A `strategy` with no matrix on a required job.**

| Option | Outcome |
|---|---|
| Keep `RUNTIME-MATRIX` for any `strategy`, its text and remedy describing both cases | **selected**: the scope ADR-043 D3 gives the code is untouched |
| Accept it, reading the job's context as its name | rejected: what GitHub reports for it was not measured |
| A code of its own | rejected: it narrows the scope D3 gives `RUNTIME-MATRIX`, for a case that code already refuses |

**An action a required job runs.**

| Option | Outcome |
|---|---|
| A finding, `UNPINNED`, at exit 1 | **selected**: the census reads the line in full and establishes the defect from the file, as it does for `UNTRIGGERED` |
| A refusal at exit 2 | rejected: ADR-043 D3 keeps exit 2 for what the census cannot vouch for, and a tag reference is read in full |
| A new job that checks the pins | rejected: a new context, and so a host change |
| Pin only the lines in required jobs | rejected: two forms in the tree and two kinds of Dependabot update, and an advisory job later declared required would meet the finding on its own line |

## Decision

**1. `RUNTIME-PATHS`.** A job claiming required in a workflow whose `pull_request` trigger carries a
`paths:` or `paths-ignore:` filter is refused at exit 2. A filter on any other event is not read: it
decides nothing about a pull request's checks.

**2. `RUNTIME-PATTERN`.** A job claiming required is refused at exit 2 where a pattern in its
workflow's `pull_request` branch filter decides whether a pull request into `main` runs it. That is
the test; over a filter written as a list of names it reaches these cases, which are its examples:

- a `branches:` list holding an entry that opens with `!`;
- a `branches:` list carrying a pattern and no literal `main`;
- a `branches-ignore:` list carrying a pattern, unless it names `main` and holds no entry opening
  with `!` — that list shuts `main` out whatever the pattern matches, and stays the finding
  `UNTRIGGERED`.

A literal `main` in a `branches:` list holding no `!` entry decides the run, so a pattern beside it
is not refused. A pattern is what ADR-043 D5 defines it to be, and a filter in a shape GitHub's
schema does not give it stays D5's question. Where a path filter and a deciding branch pattern are
both present, `RUNTIME-PATHS` governs, because the path filter is read first.

**3. Both refusals bind a job claiming required only**, as every run-time refusal under ADR-043 D3
does. An advisory job under either filter stays legal.

**4. The computed advisory context is an accepted limit.** The limit is a job that claims no
posture of required and whose context GitHub computes when it runs. Its shapes are examples of that
test, and a shape not named here is in the limit by it: a `name:` carrying an expression; a `name:`
that a matrix extends with its values; and the names a call to a reusable workflow composes, which
can equal a declared context only where that context is written in the composed form. The census
compares such a job with no declared context, so one whose context at run time is declared reads
CLEAN, while at run time it reports that context beside the job that claims it, and which of their
check runs GitHub counts was not measured.

- **Reason.** Refusing would cost the legitimate advisory shapes ADR-043 D3 keeps legal. A collision
  needs a computed context that evaluates exactly to a declared one, which no workflow carried at
  `5ec5848`, and the literal shadow is already the finding `DUPLICATE`.
- **Owner.** The repository maintainer, who owns the declaration and its registration.
- **Witnesses.** X105, X128 and X129 each hold a named shape at CLEAN, so a change that grades one
  turns its arm red.

**5. A `strategy` with no matrix stays `RUNTIME-MATRIX`.** The code's text and remedy describe both
cases, and arm X126 holds the second beside X84.

**6. Every `uses:` line in a job claiming required names its action by a full commit, with that
commit's release named in a comment on the same line.** The census reports a step's line that does
not as the finding `UNPINNED`, at exit 1. A job-level `uses:` on a job claiming required is a
reusable call, which the census already refuses as `RUNTIME-REUSABLE`, at exit 2, before it reads a
pin. A local action, written `./`, is this repository's own tree and is
admitted. A `docker://` reference is a finding: Dependabot does not follow one, so nothing keeps it
current. The `uses:` lines of advisory jobs take the same form and are not graded. What the census
grades is the line: what a local action, or a pinned action, itself runs is not read, and whether a
pinned commit is the release its comment names is not checked, because the census makes no network
call. Dependabot's weekly `github-actions` update keeps the commits current, and `SECURITY.md`
§ *Branch Protection Posture* states that route.

**7. This supersedes ADR-043 § *Decision* D5 in part**, as far as it leaves a pattern that decides
the run into `main` to GitHub's grammar, **and D7 in part**, as far as it reads a `paths:` filter and
a branch pattern as CLEAN. D7's limit on the computed advisory context stands, widened to the shapes
Decision 4 names and given its owner. The rest of both decisions, and every other part of ADR-043,
stands.

**8. The supersession is recorded in ADR-043 in the change that ships the refusals**: its `Status:`
line, an inline marker at D5, at D7 and at the § *Consequences* sentence that restates them, and an
entry in its closing `## Amendment history`.

## Consequences

**What becomes false or is re-grounded, measured at `5ec5848`.**

- **ADR-043 § *Consequences*, *What a job that claims required must look like*.** Its last sentence
  says a `paths:` filter and a branch pattern that leaves out `main`, "which the census does not
  grade", must also be absent. The census now refuses both and grades each `uses:` line, so the
  sentence carries a marker pointing here.
- **ADR-043 D3's account of `RUNTIME-NEEDS`'s remedy, and D8's clause that a job's steps are
  something the census does not read.** The printed remedy now also offers declaring the job
  advisory, and the census reads the `uses:` value of each step in a job claiming required. Each is
  corrected by amendment, and
  neither decision changes.
- **`CONTRIBUTING.md`'s census paragraph** said a `branches-ignore:` list naming `main` is admitted
  when an entry opens with `!`. Such a list is now refused, and the paragraph names the path filter
  and the branch patterns a required job's workflow may not carry.
- **The header of `.github/workflows/shell-lint.yml`** said the census cannot see a filter.
- **The census's printed texts** — the CLEAN line, *WHAT A CLEAN RESULT MEANS* and *WHAT A PARSER
  CANNOT DECIDE* — say what it now refuses, accepts and grades. Arms X96, X116, X119 and X120 move
  from CLEAN to the refusals they name, as ADR-043's Consequences said a graded limit's arm would.

**A coupling.** The pins land with `UNPINNED` or before it: the finding read against a tree whose
required jobs still name a tag turns `Workflow SAST (actionlint)`, a required context, red.

**Unchanged:** the set of required contexts, the branch protection rule, and every refusal and
finding ADR-043 decided.

**Reversibility.** CHEAP before the release merges. Once ratified on `main`, the reading is
supersede-only.

## References

- `scripts/pin-required-checks.py` — `REFUSAL_CODES`, `_trigger_refusal`, the refusal and remedy
  texts, the limit block, and the census arms named above
- [ADR-043](ADR-043-required-check-census-parser.md) — § *Decision* D3, D5, D7 and D8, and
  § *Consequences*
- `reference/adr/README.md` — § *Convention*: the partial-supersession form Decision 8 uses
- [ADR-047](ADR-047-rules-over-an-enumeration.md) — why Decisions 2 and 4 state a test and hold
  their shapes as its examples
- `CONTRIBUTING.md` — the census paragraph
- `SECURITY.md` § *Branch Protection Posture* — the required-check list, and the route that keeps
  the pins current
- `.github/workflows/security.yml` — the census step in `Workflow SAST (actionlint)`
- GitHub's documentation, read at the milestone's design: the workflow-syntax reference on `paths`,
  `branches` and their negative patterns; the secure-use guidance on third-party actions; and
  Dependabot's supported-ecosystems page, § *GitHub Actions*
