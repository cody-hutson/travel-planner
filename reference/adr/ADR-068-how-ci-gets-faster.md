# ADR-068: CI gets faster by doing its work once and side by side, and a test goes only on proof

- **Status:** Proposed (2026-12-24)
- **Deciders:** repo maintainer
- **Driving work:** #2702, under #2465, in the *What each CI check catches and costs is measured, and
  a decision picks the route* milestone. On 2026-12-12 the operator ruled that the suites are tuned
  in place, that a test is retired only when a planted defect proves something else catches what it
  catches, and that the suites' checks of themselves stay on every pull request. On 2026-12-24 the
  operator approved option 14 for the publish guard's suite, the second condition of Decision 3, and
  Decision 4 for the eight arms that the first bar did not reach.
- **What this record is not.** It changes no workflow and no suite, and makes no check faster.

## Context

A **check** is one CI job. An **arm** is one verdict a suite prints, with its own id. A **proof** is an
arm about another arm: it shows that a checker can fail.

The proposals for CI pulled in different directions, and none was measured. So every arm of the six
suites was measured at `1e8e4dd` (v0.93.0), and every figure here is for that commit unless it names
another commit or a date. The tables are comments on #2702. At `29fb569`, before its release, 0.96.0
adds 136 arms and drops none. They are named on #2702 as not measured, and take about 35 s together.
[[CHECK ONCE MORE WHEN 0.96.0 IS ON MAIN]]

**The wait.** A pull request waits 44.6 minutes at the median and 50.9 at the 90th percentile (17
heads, 2026-12-22 to 2026-12-23). The target is 5.5 and 7. `test-publish-guard.sh` set the wait on
all 43 heads measured. It takes 2,579 s; `test-artifact-schema.sh` takes 738 s,
`test-command-taxonomy.sh` 549 s, and every other check less than 2.3 minutes at the 90th percentile.

**Why it grew.** The publish guard's suite took 647 s on 2026-11-28. By 2026-12-23 it had gained 889
arms, and nothing said so. Worked out, about half of the added time is proofs that run another arm
again with a fault planted or a function removed. At `1e8e4dd` about a quarter of the whole, worked
out at 655 s, is two documents read line by line some 47,500 times.

**What the arms are, and what turned them red.**

| An arm judges | Arms | Seconds | What was tried | Went red as claimed |
|---|---|---|---|---|
| the text of a tracked file | 722 | 261 | the defect it names, planted in that file | 696 of the 704 that can fail; the other 8 claim more than they check |
| what a shipped script does | 1,570 | 1,723 | the script's jobs switched off in turn, then narrower faults for the arms left | 1,537; 30 more only because their own set-up or control failed, and 3 in no run |
| another arm or checker | 3,457 | 1,936 | 1,591 plant their own fault on every run; for the rest, each checker was made blind, then made to object to everything | 1,591, and 1,690 of the other 1,866; 29 more only because their own set-up failed |

The seconds are medians over the runs on `main` whose files equal that commit's. The tables on #2702 also
take in other runs, and add to 278, 1,722 and 1,991.

- **Text arms cost little.** They take 20 s of the publish guard's suite, so retiring all of them
  would shorten no wait.
- **At `1e8e4dd`, eighteen text arms cannot fail on what they report.** Another arm caught the planted
  defect for ten, and for five of those it is `LG1`. For `CV1` three did, but only when every class
  lost its witness. `PS3` had nothing wrong to catch. For `LG` and the five `MD3`, nothing did. #2702
  names all eighteen, and the arms of the next two points.
- **At `1e8e4dd`, eight text arms claim more than they check.** Each stayed green on a defect
  that its words name.
- **At `1e8e4dd`, eight text arms are covered by another arm.** They take 2.8 s together. `PS-A6`
  meets Decision 3 and can go into `MG5-B1`. For the seven `PF` arms only one form of the defect was
  planted, so they do not meet it and they stay (#2628).

## Decision drivers

- **A speed-up never lowers what is checked.** The operator's standing rule.
- **The time is in running the publish script and in the proofs,** so that is where it must come from.
- **A pass has to mean something.** `ADR-019`: an assertion that cannot fail is worse than none.
- **Reading an arm does not say what it catches.** The arms expected to go red when a script job was
  switched off were predicted by reading. 51 that were not predicted did, and 59 that were did not in any
  run.
- **A skipped job counts as a success on the host.** `scripts/pin-required-checks.py` therefore refuses
  a required job that carries a job-level `if:` or a `matrix`, or that needs a job that is not
  required.
- **One runner has four processors.** That bounds what running side by side can give.

## Options considered

**The route**

1. **Retire the arms that match text, and move the proofs off the pull-request path.** Rejected: the
   text arms are 20 s of the suite that sets the wait, and the proofs read files outside `scripts/`,
   so a rule that skips them on other changes would skip checks whose inputs had changed.
2. **Tune, and never retire.** Rejected: an arm that is shown to add nothing would be kept for ever.
3. **Tune in place, and retire on proof.** Chosen.

**What proves that an arm can go**

4. **Reading the pair.** Rejected: see the fourth driver.
5. **One planted defect that turns both red.** Rejected as enough. The record index's two readers,
   `IX` in the ADR suite and `D1` in the corpus-hygiene suite, catch each other's defects, and `IX`
   says more.
6. **That, and a comparison of everything the pair claims.** Chosen.

**What becomes of an arm that cannot fail**

7. **It stays a pass.** Rejected: `ADR-019`.
8. **It goes.** Rejected: what it prints tells a reader what the other arms were measured against.
9. **It prints a plain line, and no verdict.** Chosen.

**The shape of the publish guard's suite.** Minutes are what a pull request would wait, at the median
and the 90th percentile.

10. **Separate suite files.** Rejected: the arms share the pages, keys and records the suite builds,
    and #2465 bars it.
11. **Four processes in one job.** 19.6 and 24.2 minutes: four at once each ran at 0.55 of full
    speed. Rejected as the whole answer: 2,579 s over four processors is 645 s at best, and the target
    leaves about 317.
12. **That, with each document read once.** About 16.2 and 19.9. Rejected as the whole answer: it takes
    out about 454 s and leaves about 2,125 s of work. Four at once get through about 700 s in the time
    the target leaves, and no source for the rest is known.
13. **That, over as many as four jobs, joined by one more.** Rejected: the joining job would need a
    job-level `if:` to run after a failure, and `pin-required-checks.py` refuses one.
14. **The same four jobs, each a required check that answers for its own share.** About 5.3 and 6.1, once
    the artifact-schema and command-taxonomy suites run in parts too. Chosen. The slowest machine sets the
    wait, so three give 6.5 and 6.8 and miss. A fifth gains little while the stretch from `L1` to `M6`
    stays in one job. These minutes are worked out: they take the work as evenly divided and no set-up as
    repeated. A longest part 10 % over and a minute of set-up on each machine make it about 6.1 and 6.8.
    Each commit runs the suites twice, for the push and for the pull request. A merge that waits for both
    waits about 5.7 and 6.2, against 48.8 and 51.5 now, and then misses the median by about 0.2.
15. **A larger runner.** Rejected: it is billed by the minute, and option 14 comes close enough.
16. **A recorded pass, reused when nothing the suite reads has changed.** Rejected: the proofs would no
    longer run on every pull request, and a release that touches publishing would gain nothing.
17. **A longer target.** Rejected while option 14 holds the 90th percentile and is this close at the
    median.

## Decision

**1. The route.** The suites are tuned in place. Every arm and every proof runs on every pull request,
apart from the two in Decision 6. Time comes out in three ways, in this order of preference: work that is
done more than once is done once; what is left runs side by side inside its job; and only then is it
spread over more jobs.

**2. What tuning has to show.** A faster suite prints the same arm ids with the same verdicts as the one
it replaces, apart from the arms Decision 4 reaches. Over several jobs, an arm that judges the whole run
prints once in each. That is not enough by itself, because an arm that has stopped looking also passes.
So for the arms whose code or input changed, the same defect is planted in the old suite and in the new
one, or the same script job switched off, or the same checker made blind, and the same arms go red. The
defects planted here are kept on #2702.

**3. What retiring an arm needs.** All three:

- the defect the arm names is planted, and another arm goes red for that defect and not for another
  one in the same run;
- everything the arm's words claim is read against the arm that stays, and that arm covers it;
- the arm that stays is in a check that blocks a merge, if the retired one was.

An arm that was never seen red has not met this, and neither has one that is only slow.

**4. What a pass may say.** An arm that cannot fail on what it reports prints its text as a plain line,
with no verdict, and is counted in no total. Where it fails when it read nothing at all, that failure
stays. Two gaps stay open: nothing goes red when an accepted record relies on a proposed one, or when a
new arm passes on an empty population. An arm that claims more than it checks has its test corrected
where nothing else catches the defect. Its words are corrected where another arm does, or where the arm
tests the suite's own reader and not a document.

**5. The shape.** Each suite stays one file.

- **Stretches are the unit.** A stretch is a run of the suite's sections in file order, with a name of
  its own. It is not the group id that the roster (group `RS`, which checks that every group ran) goes by:
  that is only an arm's leading capitals, so `L1` and `L18` are both `L`. A selector runs a named share of
  the stretches. The shares, and the arms each one prints, are declared once, in the suite. The roster
  group and `RV31-run` run in every job. Any other stretch in no share, or in two, fails every process
  that reads the declaration.
- **Inside a job, a joining step prints the result.** It fails unless every process finished, every
  stretch of the job's share printed, no arm failed, and the joined output holds exactly the arms the
  share declares, the roster group's and `RV31-run`, by name and number of times, and no others. The step
  also joins the lists that one stretch fills and another judges.
- **`test-artifact-schema.sh` and `test-command-taxonomy.sh`** run in as many processes as bring them
  inside the target, in one job each.
- **`test-publish-guard.sh`** runs four processes to a job. It is one job if that keeps the pull request's
  own run inside the target at the median and the 90th percentile, and as many as four if it does not.
  Each job is then a required check with a literal name of its own, runs one share, and carries no `if:`,
  no `matrix` and no `needs:`. No job reads another's result.
- **Every share names the required check that runs it.** The roster group compares the stretches that
  printed with that job's share. It still compares the workflow's list of groups, both ways, with the
  groups of all the arms the shares declare. And it fails unless each share is run by exactly one job of
  that workflow, which declares itself required. So all of them green means that every stretch ran.
- **The stretch from `L1` to `M6`, in file order, stays in one job.** `M7` to `M10`, `N` and `O` stand
  inside it, and `L18` and later do not. `M6` judges every page graded in it, so the change that splits
  the stretch also joins their list before `M6` runs, and never between machines. Without that, `M6` would
  judge some of the pages and pass. After it, `M6` prints the counts it printed before.
- **A split needs two repairs, each shown to work.** On 2026-12-24 four copies at once, with nothing
  planted, failed two lock arms in 8 of 8 copies and signing arms in 4 of 8. The causes are read from
  the code and not tried. A process started in the background has lost its interrupt signal, and has to
  get it back where it is started. The suite's stand-in signing programs do not read what git sends them.

**6. On a pull request or a push, the publish guard's suite skips exactly `D` and `J1`, and no fewer.**
Both need the live host. The weekly run, still to come, allows no skip. They are compared by name and
never by count. A share declares which of the two it holds. No split, tool or runner adds a third. #2625
had asked for the set to be emptied, against #2473 and #2481. It is kept, because an arm that is silent
instead of skipped is an absence nobody stated.

- **An arm with nothing to judge is not a skip.** It prints `VACUOUS`, or fails, and never enters that set.
- **An arm that has something to judge on some days only** prints a verdict on those days and `VACUOUS`
  on the others. It is declared as one of that kind, and the suite passes either way. A list that must
  match exactly suits an arm that is always vacuous, as `test-corpus-hygiene.sh` keeps for `B1`. It would
  have been wrong for `LG` of `test-adr-conformance.sh` on 9 of 25 runs, because `LG` had nothing to judge
  on the other 16, whenever no record was `Proposed`. `LG` itself falls under Decision 4.
- **A `VACUOUS` from an arm that is not declared** fails the suite.
- **Linting the shipped scripts more deeply** neither needs nor touches the set.

**7. A document is read once for each question asked of it.** In a shipped script, one call reads a
declaration once and hands what it read to every limb that needs it. Rows offered and rows that parse
are each counted from the file's own lines, and a difference stops the publish. The content guard keeps
its two raw reads. Nothing is kept from one call to the next: a publish must see the file as it stands.

**8. A check's time is stated.** Each check declares what it may take. The publish guard's limit is set
from measurement after tuning. The others start at what they take when theirs is declared, and come
down. Every release records whether each check kept to its limit, and what was decided if it did not.
No pull request is blocked by it. A limit is never raised before the cause is known.

**How this stands to other records.** It supersedes and narrows none. `ADR-019` rules what a pass must
rest on; Decision 4 applies it to arms that record did not reach. `ADR-019` also kept planted defects
as an instrument and not as a check that runs every time, and Decisions 2 and 3 use them so.

## Consequences

**What it gives.** Once all the slow suites are built this way, the wait is worked out to fall from
about 45 minutes to about 5 or 6, and nearer 7 at the slow end if the parts are uneven, with nothing
checked less.

**What it leaves open.** Whether a merge has to wait for both runs of a commit (#2477).

**What it costs, and is accepted.**

- **More machines for each run.** The host runs a limited number of jobs at once for one account, and
  another repository shares them.
- **Tuning costs a second run.** Decision 2 asks for planted runs, which take hosted time.
- **Some work is done twice.** Processes that need the same page or key each build it. How much was
  not measured.

**What was not shown, and stays.** None of these is a reason to retire an arm.

- **Three script arms were never seen red.** `D` and `J1` need the live host. `CTL-G-PUSH-MOVED-KEPT` was
  not measured: its fault needs a forced tag push, which a safety rule refused.
- **Thirty went red only when their own set-up or control failed.** They fail closed; that they
  catch what they name is not shown. For 18 a fair fault would print a passphrase (14), put withdrawn
  pages back (3) or write a key into the wrong folder (1), and none was put on a public branch. For the
  other 12 the faults tried upset only the set-up or the control.
- **39 script arms were shown only to read a message.** The fault changed what the script says, and not
  what it does.
- **A script arm that was shown** noticed that the script had stopped doing a job. It was not shown to
  notice each smaller fault its words name.
- **147 proofs were red in no run,** and 29 only when their own set-up failed. For 86 of the 147 no
  separate checker was found to break. For the other 61 one was broken, and none went red; 26 of
  them were not printed in at least one of those runs.
- **Some proofs rest on thin evidence.** 40 count as shown because the same code went red in another
  suite. 139 rest on one run in which the checker gave no verdict at all.
- **Four of 230 checkers can break with nobody noticing.** Two hide nothing: `dr6_no_mutation` is a
  marker and `nc2v_text` words a message. With `pw2_verdict` or `pw3_verdict` broken, `PW2` or `PW3`
  is not printed and the suite passes. A fifth, `wd_stream`, is noticed when it is made blind and not when
  it objects to everything.
- **At `1e8e4dd`, four checks have no witness outside themselves:** the shell lint, the
  required-check census, the integration-note check and the pull-request-body check. With its script
  made to pass everything, each stays green and nothing else goes red.

**What it makes false elsewhere.**

- `scripts/test-publish-guard.sh`, `test-artifact-schema.sh` and `test-command-taxonomy.sh`: that one
  process runs every group in file order, and that the `Result:` line is that process's own count.
- `scripts/test-publish-guard.sh`: that its roster compares every declared group with one run of the whole
  suite.
- Every suite: that the arms Decision 4 reaches print `PASS`.
- Where more than one job is needed: `.github/workflows/publish-guard.yml`, that one job runs the suite;
  and the required checks named in `scripts/pin-required-checks.py`, in `SECURITY.md` and in the
  branch protection of `main`, that one name stands for it.
- `scripts/publish-trip-site.sh`: that a content-guard call, a plan-key read and a source check each
  read one document several times.

**Couplings.** But for the rule on proofs, these are the publish guard's.

- `S16n` compares the count of failures where group `S` opens with the count after `T8a`. That stretch
  stays in one process. Split, `S16n` fails, or counts nothing and passes.
- `RV31-run` judges one log that every commit of the run writes to. In each job it reads the joined logs of
  that job's processes.
- In every suite that is split, a proof runs in the process that ran the arm it proves, or first runs
  that arm whole and needs it to pass. An arm whose pages were never built fails, and a proof that
  only wants it red then passes.
- Branch protection drops the old name just before the change that splits the job merges, because that
  change no longer reports it. It takes the new names straight after the merge: earlier, every other open
  pull request would wait for a check that nothing reports. `scripts/pin-required-checks.py` adds no name
  while the branch still requires one it no longer declares. Between the two steps a failure in this
  suite blocks no merge. If one share keeps the old name, that share still blocks, and the others do
  once their names are on.

## References

- #2702 — what each check catches and costs, with the tables and the planted defects; #2465 — the epic,
  its target and what it bars.
- #2473 — the publish guard's suite in parts; #2625 and #2481 — vacuous arms, deeper lint and the skip
  set; #2628 — the route in option 1; #2475 — repeated reads; #2476 — a stated time for each check.
- [ADR-019](ADR-019-discriminating-evidence-rule.md) §§ *Options considered* and *Decision*.
- `scripts/pin-required-checks.py`.
