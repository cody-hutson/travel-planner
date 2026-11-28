#!/usr/bin/env python3
"""Capture, write and assert the app-pinning of a branch's required status checks.

WHAT THIS IS FOR
    `main` requires the status checks CONTEXT_ORDER below declares, each bound
    ("pinned") to the GitHub Actions app through `app_id`, so only a check run
    from that app satisfies it. The tool was written when one of them --
    `Personal-data gate` -- carried `app_id: null`, so that a check run reporting
    that context NAME from any integration satisfied it; it pinned that context
    and proved that it pinned the right thing.

WHY A TOOL RATHER THAN A ONE-LINER
    Branch protection has no version history and no restore API. It is the only
    state in this repository that does not revert by commit SHA. The write is
    therefore wrapped in three properties a one-liner does not have.

    1. A CAPTURE PRECONDITION.
       The pre-change protection object is written to disk, read back off disk,
       and re-parsed BEFORE anything is written. If any part of that fails the
       tool refuses to write at all. Without the captured artifact the change is
       recoverable only from memory; with it, recovery is a single API call. That
       refusal is what earns the cheaper reversibility tier, so it is load-bearing
       rather than defensive decoration -- and `--self-test` asserts it (guard
       arms G0-G3 drive capture failures and require that ZERO writes were
       attempted) instead of leaving it to be read and believed.

    2. A DISCRIMINATING READ-BACK ASSERTION.
       "the right number of contexts, zero nulls" is satisfied by three separate
       WRONG end states: every context pinned to the WRONG app; `app_id` stored
       as the STRING "15368"; and one context silently RENAMED. All three read the
       right number and zero. The assertion here is four conjuncts instead --
       cardinality, exact set equality, zero-null, and a uniform integer pin --
       and `--self-test` drives eleven degenerate inputs through it, each of which
       must fail, plus one correct input which must pass. It then removes each
       conjunct in turn and requires the arm that names it to flip to PASS, so no
       conjunct is carried as unfalsifiable decoration.

    3. A NARROW ENDPOINT.
       Writes address `.../protection/required_status_checks` only. The full
       `PUT .../protection` REPLACES the entire protection object, so a payload
       that simply omits `required_conversation_resolution` or
       `required_pull_request_reviews` silently resets it. Those fields are not
       parameters of the narrow endpoint, so that whole failure class is
       structurally out of reach rather than procedurally guarded. An internal
       invariant re-checks the method and the path at the point of every write.

MODES
    --self-test
        Offline. No network, no `gh`, no token. It reads exactly one file of the
        repository this script lives in -- SECURITY.md -- to hold that file's list
        of required checks to CONTEXT_ORDER in both directions (group F). Every
        census arm builds and grades a synthetic tree in a temporary directory,
        never this repository's workflows. It runs the assertion matrix, the
        conjunct-removal matrix, the orchestrator guard arms, the restore arms,
        the registration, de-registration, keyed-scope, register-then-restore
        and deregister-then-restore arms, the census arms and the SECURITY.md
        arm. This is the arm that makes the
        tool trustworthy before it is ever pointed at a live branch, and it is
        the arm to run in CI: the census step in .github/workflows/security.yml
        runs it ahead of the census on every pull request. It needs PyYAML for
        the census arms; without it the census group reports itself
        NOT-EVALUATED and the self-test fails.

    --census [--root DIR]
        Offline. Reads every workflow under .github/workflows through a YAML
        parser and set-compares the contexts of the jobs that declare
        `# gate-efficacy: posture=required` with the CONTEXT_ORDER declaration
        below, in both directions. It also finds a declared or claimed context
        that more than one job reports, and a job claiming required in a
        workflow that a pull request into main, or a push to one, does not run:
        no pull_request trigger, or a filter on it that leaves out `main` or
        `synchronize`. It also reports a `uses:` line in a job claiming
        required that names its action by anything but a full commit with
        that commit's release in a comment on the same line; a local action
        is admitted, and what an action itself runs is not read. It refuses
        a job claiming required that carries a job-level `if:`, or that needs
        a job not claiming required, because
        GitHub can skip such a job without its check blocking the merge. It
        refuses one in a workflow whose pull_request trigger carries a path
        filter, or a branch pattern that decides whether a pull request into
        main runs it, because only that pull request's diff, or GitHub's
        filter grammar, settles it. It answers the question a new suite's
        author is never asked -- does this job bind? -- at pull-request time,
        on the author's own pull request.

        It needs PyYAML and imports it only here and in the self-test. It uses
        the pure-Python SafeLoader and composes nodes without constructing
        objects, so its reading does not depend on the C bindings and no value
        is coerced to a boolean or a number. Where PyYAML cannot be imported it
        refuses at exit 2 and reads nothing.

        WHAT A CLEAN CENSUS DOES NOT ESTABLISH is printed on every exit path, in
        the limit block below, and is not restated here.

        Exit 0 clean / 1 finding(s) / 2 REFUSED -- no YAML parser, no workflow
        file, or a workflow file this census cannot vouch for; each
        refusal carries a code from REFUSAL_CODES and names the file.

    --assert --stdin | --assert --file PATH
        The four-conjunct assertion alone, over a protection object or over a
        `required_status_checks` sub-resource. Exit 0 PASS / 1 FAIL / 2 malformed.

    --plan --staging DIR
        Capture, drift-check, and compose both the write payload and the restore
        payload. Stops BEFORE the write. Read-only against the API.

    --apply --staging DIR --confirm-write
        The full sequence: self-test, capture, drift-check, compose, write,
        fresh read-back assert, and a scope-containment diff of the full
        protection object, which must differ at the app_id of each entry the
        write pins and nowhere else: two leaves for each such entry, its app_id
        as captured and at APP_ID. `--confirm-write` is mandatory: without it
        `--apply` runs every step up to the write and then stops, so the
        dangerous mode cannot be reached by a typo or a stale shell-history
        line.
        It pins a context set that already equals CONTEXT_ORDER and never adds
        one: a live set that differs -- a context declared and not yet
        registered, or one retired -- stops at the drift guard (exit 4) before
        anything is written. A declared context not yet registered is added
        by --register, and a live context the declaration no longer carries
        is removed by --deregister.

    --register --context NAME [--context NAME ...] --staging DIR --confirm-write
        Registration. Adds the named contexts to the branch's required checks
        through the required_status_checks endpoint, pinned to APP_ID, and
        changes nothing else. It admits the write only when the live set
        lies inside CONTEXT_ORDER with no duplicate and the contexts named
        are exactly the declared ones the live set lacks, and refuses at exit
        4 otherwise, before anything is written. The payload adds the delta
        the tool derives; the write is then graded against the names, so two
        sources must agree before anything is written. When the live set
        already holds every declared context it writes nothing. A live
        context not pinned to APP_ID is carried over as it is read, and
        --apply pins it afterwards. Exit 0 means the branch then passes the
        --assert conjuncts: a run that leaves such an entry unpinned, after a
        verified write or with nothing to add, prints NOT PINNED with the
        entries, names --apply next, and exits 1. After a write, that --apply
        runs from a fresh --staging directory: this one then holds the
        registration's rollback point, which --apply refuses to replace and
        --restore reads, and the output says so. Whether the host accepts
        `app_id: null` on that write was not measured. If it refuses, nothing
        changes (exit 7). If it treats null as omitted, as its documentation
        describes for an omitted `app_id`, the write lands with that entry
        pinned to an app, the read-back differs from the payload (exit 1), and
        --restore cannot return that entry by the same write; it prints the
        POST .../contexts fallback. The sequence is --apply's: self-test,
        capture (refused at exit 3 when the staging directory already holds a
        different rollback point; rsc-RESTORE.json is written from it before
        admission), admission, compose, write, a read-back that must equal the
        payload and pass the --assert conjuncts, and a scope check keyed by
        context name across `checks` and `contexts` that fails on any other
        added, removed or changed context and on any other moved setting.
        --restore is its rollback. Run it from a checkout of the protected
        branch once the change that declares the context has merged: a
        context registered before a workflow on that branch reports it blocks
        every pull request, and the mode cannot see where it runs.

    --deregister --context NAME [--context NAME ...] --staging DIR --confirm-write
        De-registration. Removes the named contexts from the branch's required
        checks through the required_status_checks endpoint and changes nothing
        else: every other entry is carried as it is read, its app_id included,
        and strict with it. It admits the write only when each context named is
        in the live set, once, the live set holds no context twice, and the
        contexts named are not the whole live set, and it refuses at exit 4
        otherwise, before anything is written. CONTEXT_ORDER is not one of its
        tests: a rollback removes a context the declaration still carries, and
        a rename removes one it no longer does, and the output says which. The
        sequence is --register's: self-test, capture (rsc-RESTORE.json is written
        from it before admission), admission, compose, write, a read-back that
        must equal the payload, and a scope check keyed by context name across
        `checks` and `contexts` that fails on any other removed, added or
        changed context and on any other moved setting. Exit 0 means the
        contexts named are gone and nothing else moved; it does not mean
        --assert holds, which a rollback's first step leaves failing by design.
        --restore is its rollback. Wherever it refuses at exit 5 or exit 3 it
        prints the hand path: remove each context named, by its exact string,
        from the branch protection rule's required-contexts list, then read
        protection back. Run it from a checkout of the protected branch before
        the change that retires or renames the context merges: until then that
        change's own head no longer reports the context, so it waits on a check
        that cannot report.

    --restore --staging DIR --confirm-write
        Rollback. Re-applies the sub-resource captured before the write it
        rolls back -- rsc-PRE.json, composed into the payload rsc-RESTORE.json
        holds -- verbatim, `app_id: null` included, to the same narrow
        endpoint, and reads it back: the read-back must equal that payload
        (exit 1 otherwise, exit 7 when it cannot be read). The body it sends
        is that payload, composed from rsc-PRE.json, never the bytes of an
        rsc-RESTORE.json already in the directory, so a member that file
        carries beside strict and the checks is not sent. It refuses at exit 3
        when rsc-PRE.json is missing or unreadable, or when an
        rsc-RESTORE.json already in the directory is not the payload
        rsc-PRE.json composes; an rsc-RESTORE.json with no rsc-PRE.json beside
        it is refused too, and copying it to rsc-PRE.json is how to say that
        it is the capture. It refuses at exit 3 as well, nothing written, when
        it cannot write the rsc-RESTORE.json it composes where none is there,
        so a staging directory it cannot write to refuses unless that file is
        already present, as --apply, --register and --deregister leave it,
        and when it cannot stage the body it sends in the system's temporary
        directory.
        It does not run the self-test: a rollback is never refused for a
        reason that has nothing to do with it, and its arms run in CI on
        every pull request. Whether the host accepts `app_id: null` on that
        write was not measured. If it refuses, nothing changes (exit 7). If
        it treats null as omitted, as its documentation describes for an
        omitted `app_id`, the write lands with that entry pinned to an app,
        the read-back differs (exit 1), and the same write cannot return it.
        Either way the restore prints the fallback: PATCH the pinned
        contexts, then POST each unpinned context name to
        .../required_status_checks/contexts.

EXIT CODES
    0  the mode's assertion held
    1  an assertion failed
    2  input was malformed or refused (a read that returned a shape with no
       checks array; for --census, a run with no YAML parser or no workflow
       file, or a workflow file this census cannot vouch for --
       each refusal carries a code from REFUSAL_CODES and names the file.
       "I cannot vouch for this file" is a refusal, never a finding, so it
       never shares exit 1)
    3  CAPTURE REFUSED -- no rollback artifact, one whose provenance does not
       hold, or a staging directory that already holds a different one, so
       nothing was written; for --restore, also a file it could not write or
       stage before the write
    4  the live required-context set has drifted from the expected set, or is
       not one --register or --deregister admits
    5  the self-test did not pass, so no mode that writes, nor --plan, may run
       (--plan, --apply, --register, --deregister; --restore does not consult
       it)
    6  a write was required but `--confirm-write` was not given (nothing written)
    7  the write itself, or its read-back, failed at the transport layer

STAGING DIRECTORY
    Pass `--staging <dir>`; the tool writes `<dir>/prot-PRE.json`,
    `<dir>/rsc-PRE.json`, `<dir>/rsc-PATCH.json`, `<dir>/rsc-RESTORE.json` and,
    after a write, `<dir>/prot-POST.json`. --restore stages the body it sends
    in a file in the system's temporary directory and removes it before that
    step ends, however it ends. No path is compiled in, so the artifacts land
    wherever the operator keeps them -- deliberately NOT in this repository,
    which is public and where a protection snapshot would both disclose
    configuration and rot as corpus.

    A staging directory holds one rollback point. --plan, --apply, --register and
    --deregister refuse at exit 3, before writing anything, when the rsc-PRE.json
    already there differs from their new capture, its checks compared in any
    order: that file is the rollback point of an earlier run, and --restore
    reads it. Restore from it, or pass a fresh directory. They refuse the same
    way when that file cannot be read and keyed as a sub-resource, or carries no
    checks: it may be an earlier run's rollback point, and --restore cannot read
    it either, so keep it, inspect it by hand, and pass a fresh directory. An
    equal capture -- a dry run followed by the confirmed run -- replaces it.
"""

import argparse
import hashlib
import io
import json
import os
import re
import subprocess
import sys
import tempfile

# --------------------------------------------------------------------------
# The expected end state.
#
# CONTEXT_ORDER is the required-context set this tool is written against. It is
# a constant ON PURPOSE: the write payload is composed from a LIVE read, but the
# assertion is graded against a set that was established deliberately. If the
# live set drifts -- a context added, one retired -- the drift guard aborts
# rather than pinning whatever happens to be there, because a set that changed
# is a set someone has to look at. SECURITY.md's Branch Protection Posture
# record lists the same set, and the self-test's group F fails whenever the two
# disagree, in either direction.
#
# The `uses:` lines of these contexts' jobs name each action by a full commit with
# its release beside it, and the census's UNPINNED finding holds that on every pull
# request. How the commits are kept current is stated in SECURITY.md's Branch
# Protection Posture record, beside the same list of contexts.
# --------------------------------------------------------------------------
APP_ID = 15368

CONTEXT_ORDER = (
    "Workflow SAST (actionlint)",
    "Markdown link integrity (markdown-link-check)",
    "Secret scanning (gitleaks)",
    "Personal-data gate",
    "Publish guard suite (test-publish-guard.sh)",
    "Artifact schema suite (test-artifact-schema.sh)",
    "Command taxonomy suite (test-command-taxonomy.sh)",
    "Trip resolution contract suite (test-trip-resolution-contract.sh)",
    "Corpus hygiene suite (test-corpus-hygiene.sh)",
    "Shell script lint (shellcheck)",
)
EXPECTED_CONTEXTS = frozenset(CONTEXT_ORDER)
EXPECTED_COUNT = len(CONTEXT_ORDER)

_RE_SECURITY_HEADING = re.compile(r"^## Branch Protection Posture\s*$")
_RE_SECURITY_ROW = re.compile(
    "^\\|\\s*Required status checks\\s*\\|\\s*([0-9]+)\\s*\N{EM DASH}\\s*([^|]*?)\\s*\\|")

# Group F's controls: (id, what it models, want_ok). Each is built in memory from
# the live SECURITY.md row and graded against that row's own list, so a control
# tests the reader and the grader whatever the live file says, and each first
# asserts that its change landed.
SECURITY_CONTROLS = (
    ("F1", "SECURITY.md gains a name the declared list lacks, its stated count raised to match: must fail, naming that name in the SECURITY.md-only direction", False),
    ("F2", "SECURITY.md gains a name and its stated count is left as it was: must fail on the count, the row parse's own integrity check", False),
    ("F3", "the declared list renames one entry and SECURITY.md does not: must fail, naming a name in each direction", False),
    ("F4", "SPECIFICITY: the row's names written in reverse order, the set unchanged: must pass", True),
    ("F5", "the section heading renamed: must fail, the row not found, never read as an empty list", False),
    ("F6", "the row written twice in the section: must fail, two answers", False),
)


def security_contexts(text):
    """(names, problem) for the required checks SECURITY.md's posture table lists.

    The list is the second cell of the one table row whose first cell is
    `Required status checks`, inside the one `## Branch Protection Posture`
    section, written as `N -- name, name, ...` with an em dash. N is checked against
    the names read, so a name that itself carries a comma is caught as a mis-read
    rather than graded as two names. `problem` is None when the row reads cleanly.
    """
    lines = text.split("\n")
    heads = [i for i, line in enumerate(lines) if _RE_SECURITY_HEADING.match(line)]
    if len(heads) != 1:
        return None, ("the `## Branch Protection Posture` heading appears {} time(s), "
                      "want 1".format(len(heads)))
    start = heads[0] + 1
    end = next((i for i in range(start, len(lines)) if lines[i].startswith("## ")),
               len(lines))
    rows = [m for m in (_RE_SECURITY_ROW.match(lines[i]) for i in range(start, end)) if m]
    if len(rows) != 1:
        return None, ("the `Required status checks` row appears {} time(s) in that "
                      "section, want 1".format(len(rows)))
    stated = int(rows[0].group(1))
    names = rows[0].group(2).split(", ")
    if stated != len(names):
        return None, "the row states {} but lists {} name(s)".format(stated, len(names))
    if len(set(names)) != len(names):
        return None, "the row lists a name twice"
    return names, None


def security_grade(text, declared):
    """(ok, detail): SECURITY.md's list against `declared`, in both directions."""
    names, problem = security_contexts(text)
    if problem:
        return False, problem
    listed, wanted = set(names), set(declared)
    if listed == wanted:
        return True, "{} listed, set-equal to the declaration in both directions".format(
            len(listed))
    return False, "in SECURITY.md only: {}; in the declaration only: {}".format(
        sorted(listed - wanted), sorted(wanted - listed))


def _security_mutants(text):
    """(baseline, {id: (text, declared)}) for F1-F6, built from `text` in memory.

    The baseline is (text, the row's own list); every control is graded against a
    list derived from the row rather than against CONTEXT_ORDER, so a drift in the
    live file fails F0 alone. None when the row cannot be found.
    """
    lines = text.split("\n")
    at = [i for i, line in enumerate(lines) if _RE_SECURITY_ROW.match(line)]
    if not at:
        return None
    i = at[0]
    row = lines[i]
    m = _RE_SECURITY_ROW.match(row)
    names = tuple(m.group(2).split(", "))

    def with_row(new_row, extra_after=False):
        out = list(lines)
        if extra_after:
            out.insert(i + 1, new_row)
        else:
            out[i] = new_row
        return "\n".join(out)

    renamed = (names[0] + " RENAMED",) + names[1:]
    return (text, names), {
        "F1": (with_row(row[:m.start(1)] + str(len(names) + 1) + row[m.end(1):m.end(2)]
                        + ", F1 synthetic check" + row[m.end(2):]), names),
        "F2": (with_row(row[:m.end(2)] + ", F2 synthetic check" + row[m.end(2):]), names),
        "F3": (text, renamed),
        "F4": (with_row(row[:m.start(2)] + ", ".join(reversed(names)) + row[m.end(2):]),
               names),
        "F5": (text.replace("## Branch Protection Posture", "## Branch Protection", 1),
               names),
        "F6": (with_row(row, extra_after=True), names),
    }


def _security_group(out, failures):
    """Group F of the self-test: SECURITY.md's required-check list against CONTEXT_ORDER.

    F0 reads this repository's SECURITY.md -- the one repository file the self-test
    reads -- and grades it against CONTEXT_ORDER in both directions. F1-F6 grade
    copies of the row changed in memory, each against the row's own list, and each
    first asserts its change landed. It needs no YAML parser, so it runs and
    reports when group E cannot.
    """
    out("")
    out("F -- SECURITY.md's required-check list against CONTEXT_ORDER, in both directions")
    path = os.path.join(repo_root(), "SECURITY.md")
    try:
        with open(path, encoding="utf-8") as fh:
            text = fh.read()
    except (OSError, UnicodeDecodeError) as exc:
        failures.append("F0: SECURITY.md could not be read beside scripts/ ({})".format(
            type(exc).__name__))
        out("  FAIL F0: SECURITY.md could not be read, so the list cannot be graded")
        return
    ok, detail = security_grade(text, CONTEXT_ORDER)
    if ok:
        out("  PASS F0: SECURITY.md's Branch Protection Posture row -- {}".format(detail))
    else:
        failures.append("F0: SECURITY.md and CONTEXT_ORDER disagree -- {}".format(detail))
        out("  FAIL F0: SECURITY.md and CONTEXT_ORDER disagree -- {}".format(detail))
    built = _security_mutants(text)
    for cid, what, want_ok in SECURITY_CONTROLS:
        if built is None:
            failures.append("{}: not built -- the row was not found".format(cid))
            out("  FAIL {}: not built -- {}".format(cid, what))
            continue
        baseline, mutants = built
        mtext, declared = mutants[cid]
        if (mtext, tuple(declared)) == baseline:
            failures.append("{}: the change did not land, so the control proves nothing".format(cid))
            out("  FAIL {}: the change did not land -- {}".format(cid, what))
            continue
        got_ok, got = security_grade(mtext, declared)
        if got_ok != want_ok:
            failures.append("{}: graded ok={} ({}) -- want ok={}".format(cid, got_ok, got, want_ok))
            out("  FAIL {}: graded ok={} -- {}".format(cid, got_ok, what))
        else:
            out("  PASS {}: {} -- {}".format(cid, "passes" if got_ok else "fails", what))


# Every conjunct the evaluator can emit. The self-test asserts a bijection
# between this set and the set of conjuncts the arms name, in both directions,
# so a conjunct added later arrives UNCOVERED and red rather than silently
# untested, and an arm cannot name a conjunct the evaluator never emits.
EMITTABLE = ("C0", "C1", "C2", "C2b", "C3", "C4")

SUBRESOURCE_SUFFIX = "/protection/required_status_checks"


# ==========================================================================
# The assertion
# ==========================================================================

def evaluate(raw, disabled=frozenset()):
    """Grade a read against the four conjuncts.

    `raw` is the TEXT of a read, not a parsed object, so parsing is inside the
    assertion: a `gh` invocation that errors prints nothing, and nothing must
    reach a failure rather than a plausible pass.

    `disabled` removes named conjuncts. It exists for the self-test's
    conjunct-removal matrix and has no caller in any live mode. C0 is NOT
    removable: it is the structural precondition that makes the others
    evaluable at all, and a "PASS" reached by suppressing it would be a pass
    over a read that never happened.

    Returns (rc, failed_ids, lines).
      rc 0 = PASS, 1 = a conjunct failed, 2 = malformed (C0).
    """
    lines = []

    def c0(msg):
        lines.append("FAIL C0 " + msg)
        return (2, ["C0"], lines)

    try:
        doc = json.loads(raw) if isinstance(raw, str) else raw
    except Exception as exc:                       # noqa: BLE001 - any parse error
        return c0("malformed-json: {}".format(exc))

    if not isinstance(doc, dict):
        return c0("read is not a JSON object")

    # Accept the full protection object OR the sub-resource, so the same
    # assertion grades both captures without a second code path.
    rsc = doc.get("required_status_checks", doc)
    if not isinstance(rsc, dict) or "checks" not in rsc:
        return c0("no-'checks'-key: the read returned a shape with no checks array")

    checks = rsc["checks"]
    if not isinstance(checks, list):
        return c0("checks-not-a-list: got {}".format(type(checks).__name__))

    entries = [c if isinstance(c, dict) else {} for c in checks]
    names = [c.get("context") for c in entries]
    apps = [c.get("app_id") for c in entries]
    got = set(names)
    failed = []

    # C1 cardinality. Kills the empty-haystack path: `{"checks": []}` is the
    # shape a failed or filtered read produces, and it must never reach PASS.
    if "C1" not in disabled and len(entries) != EXPECTED_COUNT:
        failed.append("C1")
        lines.append("FAIL C1 cardinality: want {} checks, got {}".format(
            EXPECTED_COUNT, len(entries)))

    # C2 exact set equality. Kills rename, drop-and-add, and typo.
    if "C2" not in disabled and got != EXPECTED_CONTEXTS:
        failed.append("C2")
        lines.append("FAIL C2 context-set: missing={} unexpected={}".format(
            sorted(EXPECTED_CONTEXTS - got), sorted(got - EXPECTED_CONTEXTS)))

    # C2b no duplicates. A duplicated context can hold cardinality at the expected
    # count while a real required check has gone missing.
    if "C2b" not in disabled and len(names) != len(got):
        failed.append("C2b")
        lines.append("FAIL C2b duplicate contexts: {} entries, {} distinct".format(
            len(names), len(got)))

    # C3 zero-null. The defect itself.
    if "C3" not in disabled:
        nulls = [n for n, a in zip(names, apps) if a is None]
        if nulls:
            failed.append("C3")
            lines.append("FAIL C3 unpinned: {} context(s) with app_id null -> {}".format(
                len(nulls), nulls))

    # C4 uniform integer pin. Kills wrong-app and string-typed. `isinstance(a, int)`
    # excludes bool explicitly, because bool is a subclass of int in Python and
    # `True == 1` would otherwise be admitted by an equality test alone.
    if "C4" not in disabled:
        bad = [(n, a) for n, a in zip(names, apps)
               if isinstance(a, bool) or not isinstance(a, int) or a != APP_ID]
        if bad:
            failed.append("C4")
            lines.append("FAIL C4 app_id is not int {}: {}".format(APP_ID, bad))

    if failed:
        return (1, failed, lines)

    lines.append(
        "PASS {n}/{n} contexts, set-equal to the expected {n}, no duplicates, "
        "0 null, every app_id == int {a}".format(n=EXPECTED_COUNT, a=APP_ID))
    return (0, [], lines)


# ==========================================================================
# The registration census
#
# A second, independent assertion over the same expected set -- and the only
# one that runs with no token at all.
#
# It answers the question a new suite's author never gets asked: "does this
# job bind?" A job declares its own answer in place, on the line above its
# key, and the census set-compares the jobs claiming `required` against
# CONTEXT_ORDER in both directions. That declaration is the only thing the
# census reads to decide whether a job binds; a posture is never inferred from
# triggers, filenames or membership, because each of those is either false by
# construction or vacuous -- a set derived from CONTEXT_ORDER can never disagree
# with it.
#
# Every workflow is read through a YAML parser, so the jobs and their contexts
# are the parser's. The marker is a comment, which no YAML document carries, so
# it is read from the lines the parser's own scanner passed over as comments,
# directly above a job key the parser located.
#
# The decision record titled
# *The required-check census reads a parsed document*, under reference/adr/,
# says why PyYAML, why the marker stays a comment, and why a missing parser
# refuses.
#
# WHAT A GREEN CENSUS DOES NOT MEAN. `GITHUB_TOKEN` cannot read the branch
# protection API, so no check running in this repository's CI can confirm that
# a context is REGISTERED. Registration remains an operator act outside any pull
# request: --apply pins the contexts already registered, --register adds a
# declared context that is not yet registered, and --deregister removes one,
# through the required_status_checks endpoint, reading each write back. The census makes an
# omission visible at pull-request time; it cannot make one impossible.
# ==========================================================================

def repo_root():
    """The repository this file lives in, derived from the file's own location.

    Not the caller's working directory: a census that graded whatever tree the
    shell happened to be sitting in could report clean against the wrong repo.
    """
    return os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def workflow_files(root):
    """(repo-relative, absolute) for every workflow file, sorted."""
    rel_dir = os.path.join(".github", "workflows")
    abs_dir = os.path.join(root, rel_dir)
    if not os.path.isdir(abs_dir):
        return []
    out = []
    for nm in sorted(os.listdir(abs_dir)):
        if nm.endswith(".yml") or nm.endswith(".yaml"):
            out.append((os.path.join(rel_dir, nm), os.path.join(abs_dir, nm)))
    return out


POSTURE_VALUES = ("required", "advisory")

# The census's emittable finding set. The self-test asserts a bijection between
# it and the codes the arms name, in both directions (E0).
CENSUS_CODES = ("UNREGISTERED", "ABSENT", "UNDECLARED", "DUPLICATE", "UNTRIGGERED",
                "UNPINNED")

# Every reason the census refuses. A refusal is exit 2 and never exit 1: "I cannot
# vouch for this" is not "the workflows and the declaration disagree". The
# self-test asserts a bijection between this set and the refusals the arms name (E10).
REFUSAL_CODES = (
    "NO-PARSER", "NO-WORKFLOWS", "UNREADABLE", "YAML11-BREAK", "UNPARSEABLE",
    "NOT-ONE-DOCUMENT", "NO-JOBS", "NO-JOB", "KEY-TWICE", "MERGE-KEY",
    "KEY-NOT-TEXT", "JOB-NOT-MAPPING", "NAME-NOT-TEXT",
    "RUNTIME-NAME", "RUNTIME-MATRIX", "RUNTIME-REUSABLE",
    "RUNTIME-CONDITION", "RUNTIME-NEEDS", "RUNTIME-PATHS", "RUNTIME-PATTERN")

PR_TRIGGER = "pull_request"
# The branch a required check guards, and the activity type a push to an open pull
# request arrives as. A `branches:` or `branches-ignore:` filter written as literal
# names decides the first, and a `types:` filter decides the second.
PR_BRANCH = "main"
PR_PUSH_TYPE = "synchronize"
# GitHub's filter-pattern characters: `*`, `?`, `+`, a bracket, the escaping
# backslash, and `!` as a pattern's first character, the only place GitHub gives it
# a meaning. Where a pattern decides whether a pull request into `main` runs the
# workflow, _trigger_refusal refuses a job claiming required, RUNTIME-PATTERN: a
# `branches:` filter with an entry opening with `!` (X120, X138) or with a pattern
# and no literal `main` (X116), and a `branches-ignore:` filter with a pattern
# (X124), unless it names `main` and no entry opens with `!` (X119). A literal
# `main` beside any other pattern in `branches-ignore:` still shuts `main` out
# whatever the pattern matches (X118), and in `branches:` admits it (X125).
_RE_PATTERN = re.compile(r"[*?+\[\]\\]|^!")
_NULL_TAG = "tag:yaml.org,2002:null"
# A step's `uses:` value pinned by commit: OWNER/NAME, an optional path inside that
# repository, `@` and a full lowercase commit (X131); and the release that commit
# stands for, in a comment on the same line after the value (X132). A tag, a branch
# and a short commit fail the first (X130, X133). A local action is this
# repository's own tree and is admitted (X136). A `docker://` reference is a kind
# of its own, because Dependabot does not follow one and the commit form does not
# apply to it (X137). Only the line is read: neither what a local or pinned action
# itself runs nor whether the commit is the release its comment names (X135).
_RE_PINNED_ACTION = re.compile(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+(?:/[^@\s]+)?@[0-9a-f]{40}")
_RE_RELEASE_COMMENT = re.compile(r"\s+#\s*v?[0-9]+\.[0-9]+\.[0-9]+\b")
LOCAL_ACTION = "./"
DOCKER_ACTION = "docker://"

_RE_MARKER = re.compile(r"^(\s*)#\s*gate-efficacy:\s*posture\s*=\s*(\S+)")
# YAML 1.1's line breaks -- the set PyYAML's marks count -- so a line index here is
# the parser's line index. str.splitlines() splits on characters YAML does not.
# The characters past `\n` are written as escapes so this file stays ASCII: a
# literal LINE SEPARATOR or PARAGRAPH SEPARATOR is invisible in most viewers, and
# a copy that lost one would narrow both patterns with no arm but X108 or X109
# noticing.
_RE_BREAK = re.compile("\r\n|[\r\n\x85\N{LINE SEPARATOR}\N{PARAGRAPH SEPARATOR}]")
# Line breaks to YAML 1.1 and ordinary characters to YAML 1.2 (X86, X108, X109).
_RE_YAML11_ONLY = re.compile("[\x85\N{LINE SEPARATOR}\N{PARAGRAPH SEPARATOR}]")

REFUSAL_TEXT = {
    "NO-PARSER": "this census reads workflows through PyYAML, and loading it failed under this interpreter, so nothing was read",
    "NO-WORKFLOWS": "no workflow file was found, and a census over an empty population asserts nothing",
    "UNREADABLE": "it could not be opened and read as UTF-8 text",
    "YAML11-BREAK": "it carries a character that YAML 1.1 reads as a line break and YAML 1.2 reads as content, so the parser here and a YAML 1.2 parser can read different names, or different jobs, from it",
    "UNPARSEABLE": "it does not parse as YAML",
    "NOT-ONE-DOCUMENT": "it does not hold exactly one YAML document, and what GitHub reads from a stream of several was not measured",
    "NO-JOBS": "it has no `jobs` mapping at its top level",
    "NO-JOB": "its `jobs` mapping holds no job",
    "KEY-TWICE": "a mapping this census reads writes the same key twice; the parsers measured keep the later copy, and what GitHub keeps was not measured",
    "MERGE-KEY": "a mapping this census reads carries a merge key, and which keys GitHub reads through it was not measured",
    "KEY-NOT-TEXT": "a key in a mapping this census reads is not a scalar",
    "JOB-NOT-MAPPING": "a job's value is not a mapping",
    "NAME-NOT-TEXT": "a job's `name:` is empty or is not a scalar, and what GitHub reports for it was not measured",
    "RUNTIME-NAME": "a job claiming required has a `name:` carrying an expression, so GitHub computes its context when the job runs",
    "RUNTIME-MATRIX": "a job claiming required carries a `strategy`: with a `matrix`, GitHub extends its context with the matrix values when it runs, and without one, what GitHub reports for the job was not measured",
    "RUNTIME-REUSABLE": "a job claiming required calls a reusable workflow, so its checks report under names composed with the called workflow's jobs",
    "RUNTIME-CONDITION": "a job claiming required carries a job-level `if:`, and GitHub documents that a job skipped by its own `if:` reports Success, so the required check could pass without the job running",
    "RUNTIME-NEEDS": "a job claiming required `needs:` a job that does not itself claim required, and GitHub documents that a job skipped because a job it needs failed may not block the merge, so the required check could pass without the job running",
    "RUNTIME-PATHS": "a job claiming required sits in a workflow whose `pull_request` trigger carries a `paths:` or `paths-ignore:` filter, and GitHub documents that a workflow its path filter skips leaves its checks pending, so whether a pull request into `main` can merge turns on that pull request's diff",
    "RUNTIME-PATTERN": "a job claiming required sits in a workflow whose `pull_request` branch filter carries a pattern that decides whether a pull request into `main` runs it, which GitHub's filter-pattern grammar settles and this census does not evaluate",
}

# NO-PARSER's remedy is not here: it turns on which interpreter failed to load the
# parser, so it is NO_PARSER_REMEDY's, chosen by _no_parser_remedy.
REFUSAL_REMEDY = {
    "NO-WORKFLOWS": "point --root at a repository whose .github/workflows holds its workflow files",
    "UNREADABLE": "save the file as UTF-8 text",
    "YAML11-BREAK": "delete the character, or write it inside a double-quoted scalar as the escape \\N, \\L or \\P, which both YAML versions read as content",
    "UNPARSEABLE": "fix the YAML; `Workflow SAST (actionlint)`, in this same job, names the line",
    "NOT-ONE-DOCUMENT": "keep one workflow per file, with no `---` line opening a second document",
    "NO-JOBS": "write the workflow's jobs under a top-level `jobs:` mapping, or move a file that is not a workflow out of .github/workflows",
    "NO-JOB": "give the `jobs` mapping at least one job",
    "KEY-TWICE": "delete the copy you did not mean",
    "MERGE-KEY": "write the job's keys out in full rather than merging them in with `<<:`",
    "KEY-NOT-TEXT": "write the key as a plain or quoted scalar",
    "JOB-NOT-MAPPING": "write the job as a mapping of its properties",
    "NAME-NOT-TEXT": "give the job a literal `name:`, or delete the key so that the job's key is its context",
    "RUNTIME-NAME": "give a job that claims required a literal `name:`, so the context it reports is the text the declaration carries",
    "RUNTIME-MATRIX": "delete a `strategy` that carries no `matrix`; otherwise declare the job advisory, or split the matrix into jobs that each carry a literal `name:`",
    "RUNTIME-REUSABLE": "declare the calling job advisory; a required check on a reusable workflow is registered under the composed name the run reports, which this census does not compute",
    "RUNTIME-CONDITION": "drop the job-level `if:`, so that the job runs whenever its workflow does, or declare the job advisory",
    "RUNTIME-NEEDS": "have each job it needs claim required too, drop the dependency, or declare the job advisory",
    "RUNTIME-PATHS": "delete the path filter from the `pull_request` trigger, so that the job runs on every pull request into `main`, or declare the job advisory",
    "RUNTIME-PATTERN": "name `main` literally in the `branches:` filter, with no entry opening with `!`, or take the pattern out of `branches-ignore:`, so that the file decides a pull request into `main` runs the job, or declare the job advisory",
}

# On the runner the census runs under the system python3, the interpreter the
# image carries PyYAML for. When that interpreter fails to load the parser, the
# image has changed and no step in this repository put it there; when any other
# interpreter fails, it is one without PyYAML that sits ahead of the system python3
# on PATH. The two causes have different remedies, so the remedy is chosen by the
# interpreter's path -- as written, not resolved, because a virtual environment's
# python3 links to the system one and is exactly the second cause.
SYSTEM_PYTHON_DIR = "/usr/bin/"

NO_PARSER_REMEDY = {
    "SYSTEM": "the interpreter that failed is the system python3. On the runner that means the image no longer carries PyYAML, and no setup-python step is behind it: the remedy is a reviewed decision about the runner or the parser -- pin the job to an image that carries PyYAML, or read the workflows with a parser that image does carry -- made in a pull request of its own. Elsewhere, install PyYAML for this interpreter",
    "OTHER": "the interpreter that failed is not the system python3, so a Python without PyYAML sits ahead of it on PATH -- on the runner, a setup-python step placed before this one puts it there. Run the census under a python3 that carries PyYAML: on the runner the system python3, and locally an interpreter with PyYAML installed",
}

FINDING_TEXT = {
    "UNREGISTERED": "claims posture=required, but no such context is declared in CONTEXT_ORDER",
    "ABSENT": "declared in CONTEXT_ORDER, but no job claims posture=required under that name",
    "UNDECLARED": "no `# gate-efficacy: posture=` marker as the first line of the comment block directly above the job key",
    "UNDECLARED-VALUE": "posture value {value!r} is not one of {allowed}",
    "DUPLICATE-ONE-CLAIM": "{others} report(s) this context without claiming required, beside {claimant}, which claims it. Which of these jobs' check runs GitHub counts for the context was not measured, so {others} shadow(s) {claimant}: the requirement may be met by a job the declaration does not bind",
    "DUPLICATE-MANY-CLAIMS": "{jobs} all report this context and more than one of them claims required. Which of their check runs GitHub counts for the context was not measured, so each shadows the others and the declaration cannot say which one binds",
    "DUPLICATE-NO-CLAIM": "{jobs} report this declared context and none of them claims required; which of their check runs GitHub counts for the context was not measured",
    "UNTRIGGERED": "claims posture=required, but its workflow has no pull_request trigger, so its check can never report on a pull request",
    "UNTRIGGERED-BRANCHES": "claims posture=required, but the `branches:` filter on its workflow's pull_request trigger names no `main` and carries no pattern, so no pull request into `main` runs it and its check stays pending on every one",
    "UNTRIGGERED-IGNORED": "claims posture=required, but the `branches-ignore:` filter on its workflow's pull_request trigger names `main`, so no pull request into `main` runs it and its check stays pending on every one",
    "UNTRIGGERED-TYPES": "claims posture=required, but the `types:` filter on its workflow's pull_request trigger names no `synchronize`, so a push to a pull request starts no run on its new head commit and the check stays pending",
    "UNPINNED": "claims posture=required, and the `uses:` of its step on line {line} is {uses}, which does not name the action by a full commit -- a tag, a branch and a short commit can each move -- so what that line runs inside this required check can change with no change to this repository",
    "UNPINNED-COMMENT": "claims posture=required, and the `uses:` of its step on line {line} is {uses}, a full commit with no release named in a comment on the same line, so neither a reader nor Dependabot can tell which release the commit stands for",
    "UNPINNED-DOCKER": "claims posture=required, and the `uses:` of its step on line {line} is {uses}, a `docker://` reference, which Dependabot does not follow, so nothing keeps what it names current, whether a tag or a digest names it",
}

MARKER_NOTE = {
    "TWO": "the comment block above this job carries {n} `# gate-efficacy: posture=` lines ({where}). Two answers is not an answer, so neither binds -- leave exactly one, and delete the line it replaces rather than writing a second beneath it",
    "NOT-TOP": "a `# gate-efficacy: posture=` line sits inside the comment block above this job but is not that block's first line. A marker binds only as the FIRST line of the contiguous comment block directly above the job key, so this one answers for no job",
    "INDENT": "the marker above this job is indented {got} space(s); it binds only at the indentation of the job key's own line, {want}",
    "NOT-OWN-LINE": "a marker sits above this job, but the job key does not begin its own line, so no marker binds to it",
}

CENSUS_PRINT = {
    "BANNER": "REGISTRATION CENSUS -- offline. No network, no gh, no token.",
    "PARSER": "read through PyYAML {version} (pure-Python SafeLoader, composed, never constructed)",
    "SCANNED": "scanned {files} workflow file(s), {jobs} job(s): {required} claiming required, {advisory} advisory, {undeclared} undeclared",
    "GRADED": "graded against CONTEXT_ORDER: {declared} declared context(s)",
    "REFUSED-RUN": "REFUSED: {code} -- {why} ({detail}).",
    "REFUSED-FILES": "REFUSED: {refused} of {files} workflow file(s) this census cannot vouch for. No verdict is issued.",
    "REFUSED-FILE": "    {file} -- {code}: {why}{detail}",
    "REMEDY": "        Remedy: {remedy}.",
    "FAILED": "CENSUS FAILED -- {n} finding(s).",
    "CLEAN": "CENSUS CLEAN -- every job declares a posture; the jobs claiming required are set-equal to CONTEXT_ORDER in both directions; no declared or claimed context is reported by more than one job; every workflow that holds a required job runs, so far as its file decides it, on each pull request into `main` and on each push to one, with no path filter or branch pattern deciding it; and every `uses:` line in a job claiming required names a full commit with its release beside it, or a local action.",
}

CENSUS_REMEDY = (
    "  UNREGISTERED  a job claims to bind and the declaration does not carry it.",
    "                Add the context to CONTEXT_ORDER in",
    "                scripts/pin-required-checks.py and to the Required status",
    "                checks row of SECURITY.md; once that change merges, the",
    "                operator registers it with --register -- or declare the job",
    "                `posture=advisory` and say why in the line beneath.",
    "  ABSENT        the declaration carries a context no job claims. The job was",
    "                renamed or removed; protection now waits on a check that",
    "                can never report. Restore the job, or take the context out",
    "                of CONTEXT_ORDER in scripts/pin-required-checks.py and out",
    "                of the Required status checks row of SECURITY.md, and have",
    "                the operator remove it from the branch's required checks",
    "                with --deregister before that change merges.",
    "  UNDECLARED    a job has not answered the question. Put exactly ONE",
    "                `# gate-efficacy: posture=required` or `=advisory` as the",
    "                FIRST line of the comment block directly above its job",
    "                key, indented to match the key. A marker anywhere else in",
    "                that block answers for no job -- otherwise a comment that",
    "                merely documents this grammar would answer for one -- and",
    "                a SECOND marker is two answers, so it is read as none.",
    "  DUPLICATE     more than one job reports one context, and which of their",
    "                check runs GitHub counts for it was not measured. Give each",
    "                job its own name, or drop the extra job.",
    "  UNTRIGGERED   a job claims required in a workflow that a pull request into",
    "                `main`, or a push to one, does not run: it has no",
    "                pull_request trigger, or a filter on that trigger leaves out",
    "                `main` or `synchronize`. Trigger the workflow on",
    "                pull_request with no such filter, or declare the job advisory.",
    "  UNPINNED      a `uses:` line in a job claiming required names its action by",
    "                a reference that can move, by a commit with no release named",
    "                beside it, or as a `docker://` image. Name the full commit",
    "                the release resolves to, with that release in a comment on",
    "                the same line -- uses: OWNER/NAME@<commit> # vX.Y.Z. A",
    "                `docker://` image has no such form and nothing keeps it",
    "                current: run the action from its repository by commit, or",
    "                declare the job advisory. SECURITY.md's Branch Protection",
    "                Posture record says how the commits are kept current.",
)


class CensusRefusal(Exception):
    """A workflow file, or the run, that the census cannot vouch for."""

    def __init__(self, code, detail=""):
        Exception.__init__(self, code)
        self.code = code
        self.detail = detail


def _load_yaml():
    """The YAML parser the census reads with: PyYAML, imported here and only here.

    A function rather than a module-level import, so --assert and --restore never
    need the parser -- --plan, --apply, --register and --deregister run the
    self-test first,
    and its census arms do -- and so the self-test can hand the census a loader
    that fails (X95) and watch it refuse.
    """
    import yaml
    return yaml


def _no_yaml():
    """A loader that cannot import the parser -- X95's, and no one else's."""
    raise ImportError("No module named 'yaml' (a loader built to fail)")


def _no_parser_remedy(executable):
    """NO-PARSER's remedy, chosen by the path of the interpreter that failed."""
    return NO_PARSER_REMEDY["SYSTEM" if executable.startswith(SYSTEM_PYTHON_DIR)
                            else "OTHER"]


def _pairs(yaml, node, where, not_mapping="NO-JOBS"):
    """(key text, key node, value node) for each entry of a mapping the census reads.

    It refuses a node that is not a mapping, a key that is not a scalar, a merge
    key, and a key written twice. The parsers measured keep the later copy of a
    repeated key; what GitHub keeps was not measured, so the census does not choose.
    """
    if not isinstance(node, yaml.MappingNode):
        raise CensusRefusal(not_mapping, "{} is not a mapping".format(where))
    out, seen = [], {}
    for key, value in node.value:
        line = key.start_mark.line + 1
        if not isinstance(key, yaml.ScalarNode):
            raise CensusRefusal("KEY-NOT-TEXT", "{}, line {}".format(where, line))
        if key.tag == "tag:yaml.org,2002:merge":
            raise CensusRefusal("MERGE-KEY", "{}, line {}".format(where, line))
        if key.value in seen:
            raise CensusRefusal("KEY-TWICE", "{} writes {!r} on lines {} and {}".format(
                where, key.value, seen[key.value], line))
        seen[key.value] = line
        out.append((key.value, key, value))
    return out


def _comment_lines(yaml, text, lines):
    """Indices of the lines the YAML scanner passed over as comments.

    A line counts when its first non-blank character is `#` AND no token the
    scanner emitted overlaps it. A quoted or block scalar may carry a line that
    begins with `#`; that line lies inside a token's span, so it is content and not
    a comment (X74, E12). The test reads the scanner's own decision rather than a
    pattern over the line.
    """
    candidates = {}
    for i, line in enumerate(lines):
        body = line.lstrip(" \t")
        if body.startswith("#"):
            candidates[i] = (len(line) - len(body), len(line.rstrip(" \t")))
    covered = set()
    for token in yaml.scan(text, Loader=yaml.SafeLoader):
        start, end = token.start_mark, token.end_mark
        for i in range(start.line, end.line + 1):
            if i in candidates and i not in covered:
                first, last = candidates[i]
                if (start.line, start.column) < (i, last) and \
                        (end.line, end.column) > (i, first):
                    covered.add(i)
    return set(candidates) - covered


def _events(yaml, node):
    """The event names a workflow's `on:` declares, written in any of its shapes."""
    if node is None:
        return set()
    if isinstance(node, yaml.ScalarNode):
        return {node.value}
    if isinstance(node, yaml.SequenceNode):
        return {item.value for item in node.value if isinstance(item, yaml.ScalarNode)}
    return {key for key, _, _ in _pairs(yaml, node, "the `on` mapping")}


def _names(yaml, node):
    """The texts a trigger filter or a `needs:` holds: one for a scalar, one each for
    a sequence of scalars, the shapes GitHub's schema gives them. None for any other
    shape -- a null, a mapping, or a sequence holding something other than text.
    """
    if isinstance(node, yaml.ScalarNode) and node.tag != _NULL_TAG:
        return [node.value]
    if isinstance(node, yaml.SequenceNode) and all(
            isinstance(item, yaml.ScalarNode) and item.tag != _NULL_TAG
            for item in node.value):
        return [item.value for item in node.value]
    return None


def _untriggered(yaml, on):
    """Why a pull request into `main`, or a push to one, does not run the workflow, as
    the file decides it: a FINDING_TEXT key, or None when nothing in the file stops it.

    Only `pull_request` is a trigger here, so a workflow triggered by
    `pull_request_target` or `merge_group` alone fails closed. This decides the
    literal cases only: where a pattern decides whether a pull request into `main`
    runs the workflow, _trigger_refusal has already refused a job claiming
    required, RUNTIME-PATTERN (X116, X119, X120, X124, X138), so the pattern
    branches below never reach a finding. A `branches:` filter admits `main` when it
    names it. A `branches-ignore:` filter shuts `main` out when it names it, unless
    an entry opens with `!`, which can negate an earlier entry under GitHub's
    pattern grammar. A `types:` filter admits a push when it names `synchronize`. A
    `branches:` or `types:` filter in a shape GitHub's schema does not give it names
    nothing, so it admits nothing; such a `branches-ignore:` filter, or a trigger
    whose value is neither null nor a mapping, is the schema's question, which
    actionlint answers in this same job.
    """
    if PR_TRIGGER not in _events(yaml, on):
        return "UNTRIGGERED"
    if not isinstance(on, yaml.MappingNode):
        return None
    trigger = {key: value for key, _, value in _pairs(yaml, on, "the `on` mapping")}
    if not isinstance(trigger[PR_TRIGGER], yaml.MappingNode):
        return None
    filters = {key: _names(yaml, value) for key, _, value in
               _pairs(yaml, trigger[PR_TRIGGER], "the `pull_request` trigger")}
    if "branches" in filters:
        names = filters["branches"]
        if names is None or not (PR_BRANCH in names
                                 or any(_RE_PATTERN.search(n) for n in names)):
            return "UNTRIGGERED-BRANCHES"
    if "branches-ignore" in filters:
        names = filters["branches-ignore"]
        if names is not None and PR_BRANCH in names and \
                not any(n.startswith("!") for n in names):
            return "UNTRIGGERED-IGNORED"
    if "types" in filters:
        names = filters["types"]
        if names is None or PR_PUSH_TYPE not in names:
            return "UNTRIGGERED-TYPES"
    return None


def _trigger_refusal(yaml, on):
    """(code, detail) when whether a pull request into `main` runs the workflow turns
    on something its file does not decide -- the pull request's diff, or a pattern
    in GitHub's filter grammar -- else None.

    Read for the `pull_request` trigger only: a filter on any other event decides
    nothing about a pull request's checks (X122). A path filter governs where it and
    a branch filter are both present, because it is read first. A `branches:` filter
    is refused when an entry opens with `!`, since GitHub documents that a negative
    pattern after a positive match excludes the ref, so a literal `main` beside it
    decides nothing (X138, X120), and when it carries a pattern and no literal
    `main` (X116); a literal `main` beside any other pattern admits `main` (X125). A
    `branches-ignore:` filter carrying a pattern is refused (X124, X119) unless it
    names `main` and no entry opens with `!`, which shuts `main` out whatever the
    pattern matches (X118). A filter in a shape GitHub's schema does not give it is
    _untriggered's to read, not this function's.
    """
    if not isinstance(on, yaml.MappingNode):
        return None
    trigger = {key: value for key, _, value in _pairs(yaml, on, "the `on` mapping")}
    pr = trigger.get(PR_TRIGGER)
    if not isinstance(pr, yaml.MappingNode):
        return None
    filters = {key: value for key, _, value in
               _pairs(yaml, pr, "the `pull_request` trigger")}
    for key in ("paths", "paths-ignore"):
        if key in filters:
            return ("RUNTIME-PATHS", "its `pull_request` trigger carries `{}:`".format(key))
    names = _names(yaml, filters["branches"]) if "branches" in filters else None
    if names is not None:
        if any(n.startswith("!") for n in names):
            return ("RUNTIME-PATTERN", "its `branches:` filter carries an entry that "
                                       "opens with `!`")
        if PR_BRANCH not in names and any(_RE_PATTERN.search(n) for n in names):
            return ("RUNTIME-PATTERN", "its `branches:` filter carries a pattern and no "
                                       "literal `main`")
    names = _names(yaml, filters["branches-ignore"]) if "branches-ignore" in filters else None
    if names is not None and any(_RE_PATTERN.search(n) for n in names):
        shut = PR_BRANCH in names and not any(n.startswith("!") for n in names)
        if not shut:
            return ("RUNTIME-PATTERN", "its `branches-ignore:` filter carries a pattern "
                                       "that decides whether `main` is shut out")
    return None


def _bind_marker(lines, comments, key_node, keys_on_line):
    """(raw, note) for one job key. `raw` is set only by a BOUND marker.

    A marker binds when it is the FIRST line of the contiguous run of comment lines
    directly above the job key, and its `#` sits at the indentation of the key's
    own line. Proximity alone is not enough: a comment that documents the grammar
    would otherwise answer for a job that never did (X10). More than one marker in
    the run binds none (X12). A key that does not begin its own line, as in a flow
    mapping written on one line, binds none, because keys sharing a line would share
    an answer. `note` explains a marker that is present and did not bind.
    """
    k = key_node.start_mark.line
    line = lines[k]
    indent = len(line) - len(line.lstrip(" "))
    column = key_node.start_mark.column
    begins = column == indent or (
        line[indent:indent + 1] == "?" and not line[indent + 1:column].strip(" \t"))
    top = k
    while top - 1 >= 0 and (top - 1) in comments:
        top -= 1
    if top == k:
        return (None, None)
    markers = [i for i in range(top, k) if _RE_MARKER.match(lines[i])]
    if not begins or keys_on_line[k] > 1:
        return (None, MARKER_NOTE["NOT-OWN-LINE"] if markers else None)
    if len(markers) > 1:
        where = ", ".join("{!r} {}".format(
            _RE_MARKER.match(lines[i]).group(2),
            "on the block's first line" if i == top
            else "{} line(s) below it".format(i - top)) for i in markers)
        return (None, MARKER_NOTE["TWO"].format(n=len(markers), where=where))
    first = _RE_MARKER.match(lines[top])
    if first and len(first.group(1)) == indent:
        return (first.group(2), None)
    if markers:
        if markers[0] != top:
            return (None, MARKER_NOTE["NOT-TOP"])
        return (None, MARKER_NOTE["INDENT"].format(got=len(first.group(1)), want=indent))
    return (None, None)


def _unpinned(yaml, props, where, lines):
    """(line, shown, kind) for each `uses:` line in a job's steps that does not name
    its action by a full commit with that commit's release in a comment on the same
    line; `kind` is the FINDING_TEXT key for that line, and `shown` is the value as
    the finding prints it.

    Read for a job claiming required only, and only the line: what a local or a
    pinned action itself runs is not read, and nor is whether the commit is the
    release its comment names (X135, X136). A step that is not a mapping is left to
    the schema, which actionlint checks in this same job. A step mapping is read
    through _pairs, so a key it writes twice, or a merge key, refuses the file.
    """
    rows = []
    steps = props.get("steps")
    if not isinstance(steps, yaml.SequenceNode):
        return rows
    for step in steps.value:
        if not isinstance(step, yaml.MappingNode):
            continue
        for p, _, node in _pairs(yaml, step, "{}'s step".format(where),
                                 not_mapping="JOB-NOT-MAPPING"):
            if p != "uses":
                continue
            line = node.start_mark.line + 1
            if not isinstance(node, yaml.ScalarNode) or node.tag == _NULL_TAG:
                rows.append((line, "a value that is not text", "UNPINNED"))
                continue
            text = node.value
            if text.startswith(LOCAL_ACTION):
                continue
            if text.startswith(DOCKER_ACTION):
                rows.append((line, repr(text), "UNPINNED-DOCKER"))
            elif not _RE_PINNED_ACTION.fullmatch(text):
                rows.append((line, repr(text), "UNPINNED"))
            elif not _RE_RELEASE_COMMENT.match(
                    lines[node.end_mark.line][node.end_mark.column:]):
                rows.append((line, repr(text), "UNPINNED-COMMENT"))
    return rows


def _read_workflow(yaml, rel, path):
    """The job records of one workflow file, or a CensusRefusal naming why not."""
    try:
        with open(path, "rb") as fh:
            text = fh.read().decode("utf-8-sig")
    except (OSError, UnicodeDecodeError) as exc:
        raise CensusRefusal("UNREADABLE", type(exc).__name__)
    odd = _RE_YAML11_ONLY.search(text)
    if odd:
        raise CensusRefusal("YAML11-BREAK", "U+{:04X} on line {}".format(
            ord(odd.group(0)), len(_RE_BREAK.split(text[:odd.start()]))))
    lines = _RE_BREAK.split(text)
    try:
        documents = list(yaml.compose_all(text, Loader=yaml.SafeLoader))
        comments = _comment_lines(yaml, text, lines)
    except Exception as exc:
        # Every way the parser can fail to read the file is a refusal: a YAML
        # error, and an exception outside that class as well -- the
        # RecursionError that deep nesting raises among them (X110) -- because
        # an exception left to escape would end the run at exit 1, the finding
        # code.
        raise CensusRefusal("UNPARSEABLE", "{}: {}".format(
            type(exc).__name__, " ".join(str(exc).split())))
    if len(documents) != 1 or documents[0] is None:
        raise CensusRefusal("NOT-ONE-DOCUMENT", "{} document(s)".format(len(documents)))
    top = {key: value for key, _, value in _pairs(yaml, documents[0], "the top level")}
    if "jobs" not in top:
        raise CensusRefusal("NO-JOBS")
    untriggered = _untriggered(yaml, top.get("on"))
    trigger_refusal = _trigger_refusal(yaml, top.get("on"))
    entries = _pairs(yaml, top["jobs"], "the `jobs` mapping")
    if not entries:
        raise CensusRefusal("NO-JOB")
    keys_on_line = {}
    for _, key_node, _ in entries:
        line = key_node.start_mark.line
        keys_on_line[line] = keys_on_line.get(line, 0) + 1
    records, needs = [], []
    for key, key_node, value in entries:
        where = "job `{}`".format(key)
        props = {p: node for p, _, node in
                 _pairs(yaml, value, where, not_mapping="JOB-NOT-MAPPING")}
        name = key
        if "name" in props:
            node = props["name"]
            if not isinstance(node, yaml.ScalarNode) or node.value == "":
                raise CensusRefusal("NAME-NOT-TEXT", where)
            name = node.value
        raw, note = _bind_marker(lines, comments, key_node, keys_on_line)
        posture = raw if raw in POSTURE_VALUES else None
        unpinned = []
        if posture == "required":
            if "${{" in name:
                raise CensusRefusal("RUNTIME-NAME", where)
            if "strategy" in props:
                raise CensusRefusal("RUNTIME-MATRIX", where)
            if "uses" in props:
                raise CensusRefusal("RUNTIME-REUSABLE", where)
            if "if" in props:
                raise CensusRefusal("RUNTIME-CONDITION", where)
            if trigger_refusal:
                raise CensusRefusal(trigger_refusal[0], "{}: {}".format(
                    where, trigger_refusal[1]))
            if "needs" in props:
                needs.append((where, props["needs"]))
            unpinned = _unpinned(yaml, props, where, lines)
        records.append({"file": rel, "key": key, "name": name, "posture": posture,
                        "raw": raw, "note": note, "line": key_node.start_mark.line + 1,
                        "untriggered": untriggered, "unpinned": unpinned})
    # A required job may need a job written below it, so the jobs it needs are
    # checked once every posture in the file is known.
    bound = set(r["key"] for r in records if r["posture"] == "required")
    for where, node in needs:
        needed = _names(yaml, node)
        if needed is None:
            raise CensusRefusal("RUNTIME-NEEDS", "{}: its `needs:` names no job as "
                                                 "text".format(where))
        unbound = [n for n in needed if n not in bound]
        if unbound:
            raise CensusRefusal("RUNTIME-NEEDS", "{} needs {}".format(
                where, ", ".join("`{}`".format(n) for n in unbound)))
    return records


def census_scan(root, load=_load_yaml):
    """(records, refused) for every workflow file under `root`.

    Records come from the files read in full; `refused` holds (file, code, detail)
    for each file this census cannot vouch for. A refused file never stops the
    rest from being read, so one run names every file at fault (E11). `load`
    returns the parser; an exception from it propagates to the caller, which
    census_verdict refuses as NO-PARSER.
    """
    yaml = load()
    records, refused = [], []
    for rel, path in workflow_files(root):
        try:
            records.extend(_read_workflow(yaml, rel, path))
        except CensusRefusal as exc:
            refused.append((rel, exc.code, exc.detail))
    return records, refused


def _job_label(job):
    return "`{}` ({}, {})".format(job["key"], job["file"], job["posture"] or "undeclared")


def census_findings(jobs):
    """(code, file, context, why) for every disagreement. Empty is clean."""
    findings = []
    for job in sorted(jobs, key=lambda j: (j["file"], j["key"])):
        if job["posture"] is not None:
            continue
        if job["raw"] is not None:
            why = FINDING_TEXT["UNDECLARED-VALUE"].format(
                value=job["raw"], allowed="|".join(POSTURE_VALUES))
        else:
            why = job["note"] or FINDING_TEXT["UNDECLARED"]
        findings.append(("UNDECLARED", job["file"], job["name"], why))
    claimed = {}
    for job in jobs:
        if job["posture"] == "required":
            claimed.setdefault(job["name"], []).append(job)
    for ctx in sorted(set(claimed) - EXPECTED_CONTEXTS):
        findings.append(("UNREGISTERED", claimed[ctx][0]["file"], ctx,
                         FINDING_TEXT["UNREGISTERED"]))
    for ctx in sorted(EXPECTED_CONTEXTS - set(claimed)):
        findings.append(("ABSENT", "-", ctx, FINDING_TEXT["ABSENT"]))
    reported = {}
    for job in jobs:
        reported.setdefault(job["name"], []).append(job)
    for ctx in sorted(reported):
        group = sorted(reported[ctx], key=lambda j: (j["file"], j["key"]))
        claims = [j for j in group if j["posture"] == "required"]
        if len(group) < 2 or not (ctx in EXPECTED_CONTEXTS or claims):
            continue
        if len(claims) == 1:
            others = ", ".join(_job_label(j) for j in group if j is not claims[0])
            why = FINDING_TEXT["DUPLICATE-ONE-CLAIM"].format(
                others=others, claimant=_job_label(claims[0]))
        elif claims:
            why = FINDING_TEXT["DUPLICATE-MANY-CLAIMS"].format(
                jobs=", ".join(_job_label(j) for j in group))
        else:
            why = FINDING_TEXT["DUPLICATE-NO-CLAIM"].format(
                jobs=", ".join(_job_label(j) for j in group))
        findings.append(("DUPLICATE", group[0]["file"], ctx, why))
    for job in sorted(jobs, key=lambda j: (j["file"], j["key"])):
        if job["posture"] == "required" and job["untriggered"]:
            findings.append(("UNTRIGGERED", job["file"], job["name"],
                             FINDING_TEXT[job["untriggered"]]))
    # A record carries `unpinned` rows only where its job claims required, so an
    # advisory job's `uses:` lines are never graded here (X134).
    for job in sorted(jobs, key=lambda j: (j["file"], j["key"])):
        for line, shown, kind in job.get("unpinned", ()):
            findings.append(("UNPINNED", job["file"], job["name"],
                             FINDING_TEXT[kind].format(line=line, uses=shown)))
    return findings


def census_verdict(root, load=_load_yaml):
    """(rc, records, findings, refusals, version) -- the census's whole result, unprinted.

    rc 0 clean, 1 findings, 2 refused. `refusals` is a list of (file, code, detail);
    a refusal of the whole run carries "-" for its file. The self-test grades this,
    and run_census prints it, so the two cannot disagree about the verdict.
    """
    try:
        yaml = load()
    except Exception as exc:
        # Any failure to load the parser is a refusal -- ImportError, or anything
        # else the import raises -- never an exception left to end the run at
        # exit 1, the finding code.
        return (2, [], [], [("-", "NO-PARSER", "{}: {}".format(
            type(exc).__name__, exc))], None)
    version = getattr(yaml, "__version__", "unknown")
    if not workflow_files(root):
        return (2, [], [], [("-", "NO-WORKFLOWS",
                             os.path.join(root, ".github", "workflows"))], version)
    records, refused = census_scan(root, lambda: yaml)
    if refused:
        return (2, records, [], refused, version)
    findings = census_findings(records)
    return (1 if findings else 0, records, findings, [], version)


def run_census(root, stream=sys.stdout, load=_load_yaml):
    """Grade the workflows against CONTEXT_ORDER. 0 clean / 1 findings / 2 refused."""
    def out(msg):
        stream.write(msg + "\n")

    def limit():
        # On EVERY exit, the refusal included: the limits are a standing property
        # of the instrument, not a gloss on a green result.
        out("")
        for line in _CENSUS_LIMIT:
            out(line)

    rc, records, findings, refusals, version = census_verdict(root, load)
    out("=" * 78)
    out(CENSUS_PRINT["BANNER"])
    out("=" * 78)
    if rc == 2 and refusals[0][0] == "-":
        code, detail = refusals[0][1], refusals[0][2]
        if code == "NO-PARSER":
            detail = "{}; interpreter {}".format(detail, sys.executable)
            remedy = _no_parser_remedy(sys.executable)
        else:
            remedy = REFUSAL_REMEDY[code]
        out(CENSUS_PRINT["REFUSED-RUN"].format(code=code, why=REFUSAL_TEXT[code],
                                               detail=detail))
        out(CENSUS_PRINT["REMEDY"].format(remedy=remedy).strip())
        limit()
        return 2
    files = workflow_files(root)
    if rc == 2:
        out(CENSUS_PRINT["REFUSED-FILES"].format(refused=len(refusals), files=len(files)))
        for rel, code, detail in refusals:
            out(CENSUS_PRINT["REFUSED-FILE"].format(
                file=rel, code=code, why=REFUSAL_TEXT[code],
                detail=" ({})".format(detail) if detail else ""))
            out(CENSUS_PRINT["REMEDY"].format(remedy=REFUSAL_REMEDY[code]))
        limit()
        return 2
    required = sum(1 for j in records if j["posture"] == "required")
    advisory = sum(1 for j in records if j["posture"] == "advisory")
    out(CENSUS_PRINT["PARSER"].format(version=version))
    out(CENSUS_PRINT["SCANNED"].format(files=len(files), jobs=len(records),
                                       required=required, advisory=advisory,
                                       undeclared=len(records) - required - advisory))
    out(CENSUS_PRINT["GRADED"].format(declared=EXPECTED_COUNT))
    out("")
    if findings:
        for code, where, ctx, why in findings:
            out("FINDING {:<12} {:<42} [{}]".format(code, ctx, where))
            out("        {}".format(why))
        out("")
        out("-" * 78)
        out(CENSUS_PRINT["FAILED"].format(n=len(findings)))
        for line in CENSUS_REMEDY:
            out(line)
    else:
        out(CENSUS_PRINT["CLEAN"])
    limit()
    return rc


# The limit block, printed on EVERY exit path. It states what a parser cannot
# decide, as structural limits with the instances measured so far, and it never
# counts them: a count of an open set goes false the moment the next instance is
# measured. E9, in the self-test, fails on a number written in
# front of a class, a way, a mechanism or a member here, in any docstring in this
# module, in any arm label and in any text the census prints; a count of a closed
# set is written as a measured tally in numerals, as in 5 of 5.
_CENSUS_LIMIT = (
    "WHAT THIS DOES NOT ESTABLISH: `GITHUB_TOKEN` cannot read the branch protection",
    "API, so this census cannot confirm that any context is REGISTERED.",
    "Registration remains an operator act outside any pull request, made with",
    "--register once the change that declares the context has merged.",
    "",
    "HOW IT READS. Every workflow file is read through a YAML parser -- PyYAML's",
    "pure-Python SafeLoader, composed to nodes and never constructed into objects --",
    "so the set of jobs, and each job's context (its `name:`, or its key where it",
    "has none), are the parser's, not a reading of lines. The posture marker is a",
    "comment, and no YAML document carries a comment, so the marker is read from",
    "the lines the parser's own scanner passed over as comments, directly above a",
    "job key the parser located. A file this census cannot vouch for is",
    "refused at exit 2 and never read as clean; each refusal names the file, its",
    "code and its remedy.",
    "",
    "WHAT A CLEAN RESULT MEANS. Every job declares a posture; the contexts of the",
    "jobs claiming required are set-equal to CONTEXT_ORDER in both directions; no",
    "declared or claimed context is reported by more than one job; every job",
    "claiming required sits in a workflow that, so far as its file decides it, runs",
    "on each pull request into `main` and on each push to one, with no path filter",
    "and no branch pattern deciding it; no job claiming required carries a",
    "job-level `if:` or needs a job that does not itself claim required; and every",
    "`uses:` line in a job claiming required names its action by a full commit,",
    "with that commit's release in a comment on the same line, or names a local",
    "action.",
    "",
    "WHAT A PARSER CANNOT DECIDE, so this census does not grade it. These are",
    "structural limits, each stated with the instances measured so far. The list",
    "carries no count, and an instance measured later extends it rather than",
    "contradicting it.",
    "Whether a required job runs on a given pull request, where the file alone does",
    "not decide it. The census grades what the file decides -- the `pull_request`",
    "trigger, its `branches:`, `branches-ignore:` and `types:` filters written as",
    "literal names, and a required job's own `if:` and `needs:` -- and refuses a",
    "required job whose run turns on more: a `paths:` or `paths-ignore:` filter on",
    "that trigger, which only each pull request's diff settles (X96, X121), and a",
    "branch filter whose pattern decides whether a pull request into `main` runs",
    "it, which GitHub's filter grammar settles and this census does not evaluate",
    "(X116, X119, X120, X124, X138). The outcome each refusal guards against -- a",
    "check left pending and a merge blocked -- is GitHub's documented behaviour, not",
    "measured by this census.",
    "Nor does it grade the context a job that claims no posture of required reports",
    "when GitHub computes it at run time: a `name:` carrying an expression (X105), a",
    "`name:` that a matrix extends with its values (X128), or the names a call to a",
    "reusable workflow composes (X129), which can equal a declared context only",
    "where that context is written in the composed form. Such a job is compared to",
    "no declared context here, so one whose context at run time is a declared",
    "context reads CLEAN, while at run time it reports that context beside the job",
    "that claims it, and which of their check runs GitHub counts was not measured.",
    "This limit is accepted, and its reason and owner are recorded in ADR-057,",
    "under reference/adr/.",
    "What the action a required job's `uses:` line names itself runs. The census",
    "grades the line -- the reference's shape and the release comment beside it --",
    "so a local action (X136), or a pinned action, can run another action or an",
    "image by a reference that moves while the census reads CLEAN. Nor does it",
    "check that a pinned commit is the release its comment names, or a commit of",
    "that action's repository at all: it makes no network call (X135).",
    "How GitHub's own parser reads the file. It was not run. Where YAML 1.1 and YAML",
    "1.2 read a character differently -- a line break to YAML 1.1 and content to",
    "YAML 1.2 -- this census refuses the file (X86, X108, X109); a disagreement not",
    "yet measured is read the way PyYAML reads it.",
    "Whether GitHub accepts the workflow at all. A parser decides the document, not",
    "the workflow schema. `Workflow SAST (actionlint)`, in this same job, checks the",
    "schema: a job carrying a key GitHub does not define reads CLEAN here and is",
    "rejected there (X127).",
)


# E9's detector, the self-test's guard on the rule stated above the limit
# block. It finds a NUMBER written in front of a class, a way, a mechanism or a
# member, with at most two ordinary words between them, as in "two further
# ways". Three shapes pass, each for a reason: a measured tally written in
# numerals, "5 of 5 members", which is how a count of a closed set is written
# here; an ordinal, which indexes an instance and stays true when another is
# found; and a number joined to the noun by a function word ("one for the
# class"), which counts something else. The function words are refused INSIDE
# the pattern rather than filtered afterwards, because a filtered match has
# already consumed its text: "one of three mechanisms" would be matched from
# "one", discarded, and the count inside it never seen.
_OPEN_COUNT_NUMBER = (r"\d+|one|two|three|four|five|six|seven|eight|nine|ten|"
                      r"eleven|twelve|twenty|both|pair of|couple of|dozen")
_OPEN_COUNT_NOUN = r"class(?:es)?|ways?|mechanisms?|members?"
_OPEN_COUNT_GLUE = (
    "a", "an", "the", "of", "for", "to", "in", "on", "at", "by", "with", "from",
    "into", "is", "are", "was", "were", "be", "been", "that", "which", "and",
    "or", "but", "than", "as", "per", "each", "every", "its", "their", "this",
    "these", "those")
_RE_OPEN_COUNT = re.compile(
    r"\b(" + _OPEN_COUNT_NUMBER + r")\s+((?:(?!(?:" + "|".join(_OPEN_COUNT_GLUE)
    + r")\s)[A-Za-z-]+\s+){0,2}?)(" + _OPEN_COUNT_NOUN + r")\b", re.IGNORECASE)
_RE_CLOSED_TALLY = re.compile(r"\d+\s+(?:out\s+)?of\s+$")


def _open_counts(text):
    """The counts E9 refuses in `text`: a number in front of a class, a way, a
    mechanism or a member. Whitespace is normalised first, so a count the limit
    block splits across its printed lines is read as the phrase it is."""
    text = " ".join(text.split())
    return [m.group(0) for m in _RE_OPEN_COUNT.finditer(text)
            if not (m.group(1).isdigit()
                    and _RE_CLOSED_TALLY.search(text[:m.start()]))]


# ==========================================================================
# Transport
# ==========================================================================

def protection_paths(repo, branch):
    """The two paths the tool addresses, built here once for every mode: the
    full protection object, which it only reads, and the required_status_checks
    sub-resource, the one path it writes."""
    base = "repos/{}/branches/{}".format(repo, branch)
    return (base + "/protection", base + SUBRESOURCE_SUFFIX)


# The one path shape gh_patch_json writes, matched in full. A suffix test also
# admits a path that doubles /protection, which is the path --restore once wrote.
# Each segment is letters, digits, ".", "_" and "-", and is never "." or "..".
_RSC_SEGMENT = r"(?!\.\.?/)[A-Za-z0-9._-]+"
_RE_RSC_WRITE_PATH = re.compile(
    r"repos/{0}/{0}/branches/{0}/protection/required_status_checks".format(_RSC_SEGMENT))


def rsc_write_path_ok(path):
    """True only for repos/OWNER/NAME/branches/BRANCH/protection/required_status_checks.

    A full match of that shape rather than a suffix test, because `endswith`
    admits the doubled path. Each segment is letters, digits, `.`, `_` and `-`,
    and is never `.` or `..`, so a branch name containing `/`, a dot-segment, a
    query string and a percent-encoded separator are each refused: the tool
    guards `main`, and refusing a shape nobody foresaw is the fail-closed
    direction.
    """
    return bool(_RE_RSC_WRITE_PATH.fullmatch(path))


def gh_fetch_json(path):
    """GET `path` through `gh api`. Returns (ok, text, err). Never raises."""
    try:
        proc = subprocess.run(["gh", "api", path],
                              capture_output=True, text=True)
    except Exception as exc:                       # noqa: BLE001 - gh may be absent
        return (False, "", "could not run gh: {}".format(exc))
    if proc.returncode != 0:
        return (False, proc.stdout, proc.stderr.strip() or
                "gh exited {}".format(proc.returncode))
    return (True, proc.stdout, "")


def gh_patch_json(path, payload_file):
    """PATCH `path` with `payload_file`. Returns (ok, text, err).

    The narrow-endpoint invariant is re-checked HERE, at the point of the write,
    rather than only where the path is built -- so a later edit that widens the
    target has to defeat the check at the write itself. The check is
    rsc_write_path_ok, a full match of the one path shape the tool writes.
    """
    if not rsc_write_path_ok(path):
        return (False, "", "INVARIANT VIOLATED: refusing to write to {!r}; this "
                           "tool writes only to repos/OWNER/NAME/branches/BRANCH"
                           "{}".format(path, SUBRESOURCE_SUFFIX))
    try:
        proc = subprocess.run(
            ["gh", "api", "-X", "PATCH", path, "--input", payload_file],
            capture_output=True, text=True)
    except Exception as exc:                       # noqa: BLE001
        return (False, "", "could not run gh: {}".format(exc))
    if proc.returncode != 0:
        return (False, proc.stdout, proc.stderr.strip() or
                "gh exited {}".format(proc.returncode))
    return (True, proc.stdout, "")


def resolve_repo(explicit):
    """`OWNER/NAME`, from --repo or from the checkout's origin remote.

    Nothing is compiled in: the tool is pointed at a repository, it does not
    carry one. That keeps an owner handle out of a public source file and keeps
    the tool usable from a fork or a renamed remote.
    """
    if explicit:
        return explicit
    try:
        proc = subprocess.run(["git", "remote", "get-url", "origin"],
                              capture_output=True, text=True)
    except Exception:                              # noqa: BLE001
        return None
    if proc.returncode != 0:
        return None
    url = proc.stdout.strip()
    if url.endswith(".git"):
        url = url[:-4]
    if ":" in url and "//" not in url:             # git@host:OWNER/NAME
        url = url.split(":", 1)[1]
    parts = [p for p in url.split("/") if p]
    if len(parts) < 2:
        return None
    return "/".join(parts[-2:])


# ==========================================================================
# Artifacts
# ==========================================================================

def canonical_digest(obj):
    blob = json.dumps(obj, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(blob).hexdigest()


class CaptureRefused(Exception):
    """Raised when a pre-change artifact could not be captured and verified."""


def capture(fetch, path, dest, label, require_checks=True):
    """Fetch, persist, READ BACK OFF DISK, and re-parse. Any failure refuses.

    The read-back is not ceremony. A fetch that succeeded and a file that was
    written are two different claims, and a truncated or unwritable file is the
    same unrecoverable state as a failed fetch.
    """
    ok, text, err = fetch(path)
    if not ok:
        raise CaptureRefused("{}: fetch failed -- {}".format(label, err))
    try:
        with open(dest, "w", encoding="utf-8") as fh:
            fh.write(text)
    except OSError as exc:
        raise CaptureRefused("{}: could not write {} -- {}".format(label, dest, exc))
    try:
        with open(dest, "r", encoding="utf-8") as fh:
            back = fh.read()
    except OSError as exc:
        raise CaptureRefused("{}: could not read back {} -- {}".format(label, dest, exc))
    try:
        obj = json.loads(back)
    except Exception as exc:                       # noqa: BLE001
        raise CaptureRefused("{}: artifact at {} does not parse -- {}".format(
            label, dest, exc))
    if not isinstance(obj, dict):
        raise CaptureRefused("{}: artifact at {} is not a JSON object".format(label, dest))
    if require_checks:
        rsc = obj.get("required_status_checks", obj)
        checks = rsc.get("checks") if isinstance(rsc, dict) else None
        if not isinstance(checks, list) or not checks:
            raise CaptureRefused(
                "{}: artifact at {} carries no non-empty checks array -- an empty "
                "capture is not a rollback artifact".format(label, dest))
    return obj


def sub_checks(obj):
    rsc = obj.get("required_status_checks", obj)
    return rsc.get("checks", []), rsc.get("strict", False)


def compose_payload(pre_obj, app_id=APP_ID):
    """Build the write payload FROM THE LIVE READ, never from a literal list."""
    checks, strict = sub_checks(pre_obj)
    return {"strict": strict,
            "checks": [{"context": c.get("context"), "app_id": app_id} for c in checks]}


def compose_restore(pre_obj):
    """Rebuild the pre-change sub-resource verbatim, `app_id: null` included."""
    checks, strict = sub_checks(pre_obj)
    return {"strict": strict,
            "checks": [{"context": c.get("context"), "app_id": c.get("app_id")}
                       for c in checks]}


def _normalise(obj):
    """Order-insensitive view of a protection object.

    The API does not promise a stable order for `checks`, and a reordered array
    would otherwise read as dozens of differing leaves and drown the one real
    difference the scope diff exists to isolate.
    """
    out = json.loads(json.dumps(obj))
    rsc = out.get("required_status_checks")
    if isinstance(rsc, dict):
        if isinstance(rsc.get("checks"), list):
            rsc["checks"] = sorted(rsc["checks"],
                                   key=lambda c: str(c.get("context")))
        if isinstance(rsc.get("contexts"), list):
            rsc["contexts"] = sorted(rsc["contexts"], key=str)
    return out


def _rollback_digest(rsc_obj):
    """The digest rollback points are compared by: canonical, with `checks` and
    `contexts` sorted as _normalise sorts them, so an equal capture returned in
    another order reads as equal."""
    return canonical_digest(_normalise({"required_status_checks": rsc_obj}))


def capture_rollback_point(fetch, prot_path, rsc_path, staging):
    """Capture the full object and the sub-resource into `staging`, and refuse,
    before either file is written, when the directory already holds a different
    rollback point. Returns (pre_full, pre_rsc); raises CaptureRefused.

    Every mode that captures does so through here, so none can depart from the
    rule: a staging directory holds one rollback point, and --restore reads it.
    When an rsc-PRE.json is already there and its _rollback_digest differs from
    the new capture's, the earlier run's rollback point is kept and nothing is
    written; an equal capture, such as a dry run followed by the confirmed run,
    replaces it. An rsc-PRE.json that cannot be read, whose checks _restore_key
    cannot key, or whose checks array is empty is refused the same way, before
    anything is fetched, because nothing can show that it is not a rollback
    point. Those are the files read_rollback_point refuses, so that refusal
    names a fresh directory alone: --restore cannot read the file either. The
    refusal of a different rollback point names --restore, which reads it.
    """
    pre_full_f = os.path.join(staging, "prot-PRE.json")
    pre_rsc_f = os.path.join(staging, "rsc-PRE.json")
    prior, unreadable = None, None
    if os.path.exists(pre_rsc_f):
        try:
            with open(pre_rsc_f, encoding="utf-8") as fh:
                prior = json.load(fh)
        except (OSError, ValueError) as exc:
            unreadable = str(exc)
        else:
            key = _restore_key(prior)
            if key is None or not key[1]:
                unreadable = "it carries no non-empty checks array of named contexts"
        if unreadable is not None:
            raise CaptureRefused(
                "an rsc-PRE.json is already in {} and cannot be read ({}), so it may "
                "be the rollback point of an earlier run, and --restore cannot read it "
                "either -- keep it, inspect it by hand, and pass a fresh --staging "
                "directory".format(staging, unreadable))
    pending = (pre_full_f + ".pending", pre_rsc_f + ".pending")
    try:
        pre_full = capture(fetch, prot_path, pending[0], "full protection object")
        pre_rsc = capture(fetch, rsc_path, pending[1], "required_status_checks")
        if prior is not None and _rollback_digest(prior) != _rollback_digest(pre_rsc):
            raise CaptureRefused(
                "this directory holds the rollback point of an earlier run; restore "
                "from it, or pass a fresh --staging directory. Its rsc-PRE.json "
                "digests to {} and this capture to {} (sha256, canonical, checks "
                "sorted)".format(_rollback_digest(prior), _rollback_digest(pre_rsc)))
        try:
            os.replace(pending[0], pre_full_f)
            os.replace(pending[1], pre_rsc_f)
        except OSError as exc:
            raise CaptureRefused("could not move the capture into {} -- {}".format(
                staging, exc))
    finally:
        for path in pending:
            if os.path.exists(path):
                os.remove(path)
    return pre_full, pre_rsc


def _restore_key(obj):
    """`strict` and the sorted (context, json.dumps(app_id)) pairs of a payload or
    a sub-resource, or None when it is not one. json.dumps keeps 15368, "15368",
    true and null apart, so a changed type reads as a difference."""
    if not isinstance(obj, dict):
        return None
    rsc = obj.get("required_status_checks", obj)
    checks = rsc.get("checks") if isinstance(rsc, dict) else None
    if not isinstance(checks, list):
        return None
    if not all(isinstance(c, dict) and isinstance(c.get("context"), str) for c in checks):
        return None
    return (rsc.get("strict", False),
            sorted((c["context"], json.dumps(c.get("app_id"))) for c in checks))


def read_rollback_point(staging):
    """rsc-PRE.json, read as the rollback point --restore re-applies.

    Raises CaptureRefused when it is missing, unreadable, not JSON, or carries no
    non-empty checks array, so a malformed file is a refusal and never a
    traceback. An rsc-RESTORE.json with no rsc-PRE.json beside it is refused too:
    nothing vouches for it, and copying it to rsc-PRE.json is how to say that it
    is the capture.
    """
    pre_f = os.path.join(staging, "rsc-PRE.json")
    if not os.path.exists(pre_f):
        if os.path.exists(os.path.join(staging, "rsc-RESTORE.json")):
            raise CaptureRefused(
                "{} holds an rsc-RESTORE.json and no rsc-PRE.json, so nothing vouches "
                "for that payload. If it is the capture, copy it to rsc-PRE.json, "
                "which says so, and re-run".format(staging))
        raise CaptureRefused("no rollback artifact in {} -- nothing to restore "
                             "from".format(staging))
    try:
        with open(pre_f, encoding="utf-8") as fh:
            text = fh.read()
    except (OSError, ValueError) as exc:
        raise CaptureRefused("rsc-PRE.json could not be read -- {}".format(exc))
    try:
        obj = json.loads(text)
    except ValueError as exc:
        raise CaptureRefused("rsc-PRE.json does not parse -- {}".format(exc))
    key = _restore_key(obj)
    if key is None or not key[1]:
        raise CaptureRefused("rsc-PRE.json carries no non-empty checks array of "
                             "named contexts, so it is not a rollback artifact")
    return obj


def _leaves(obj, prefix=""):
    if isinstance(obj, dict):
        for k in sorted(obj):
            for item in _leaves(obj[k], prefix + "." + str(k)):
                yield item
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            for item in _leaves(v, prefix + "[" + str(i) + "]"):
                yield item
    else:
        yield (prefix, obj)


def scope_diff(pre_obj, post_obj):
    """Differing leaves between two full protection objects, normalised."""
    a = dict(_leaves(_normalise(pre_obj)))
    b = dict(_leaves(_normalise(post_obj)))
    # Sort on (path, repr(value)): leaf VALUES are heterogeneous -- the one leaf
    # this change moves goes from None to int, and those two do not order
    # against each other. Sorting on the raw tuple raises TypeError on exactly
    # the diff this tool exists to produce.
    return sorted(set(a.items()) ^ set(b.items()),
                  key=lambda kv: (kv[0], repr(kv[1])))


def _pinned(app_id):
    """True only for the integer APP_ID; bool is excluded, as C4 excludes it."""
    return isinstance(app_id, int) and not isinstance(app_id, bool) and app_id == APP_ID


def pin_leaves(pre_full):
    """The differing leaves --apply's write may produce, keyed as scope_diff keys
    them. Returns (entries, leaves).

    For each entry of the captured `checks` not pinned to APP_ID, its app_id leaf
    as captured and the same leaf at APP_ID: two for each entry the write pins,
    every one an app_id. `checks` is sorted by context first, as _normalise sorts
    it, so an index here is the index scope_diff reads. An entry whose app_id is
    an object or an array has no single leaf to expect, so none is expected for
    it, and a write that pins it reads as a scope violation: the fail-closed
    direction.
    """
    entries, leaves = [], set()
    rsc = _normalise(pre_full).get("required_status_checks")
    checks = rsc.get("checks") if isinstance(rsc, dict) else None
    for i, entry in enumerate(checks if isinstance(checks, list) else []):
        if not isinstance(entry, dict) or _pinned(entry.get("app_id")):
            continue
        entries.append(str(entry.get("context")))
        app_id = entry.get("app_id")
        if not isinstance(app_id, (dict, list)):
            leaf = ".required_status_checks.checks[{}].app_id".format(i)
            leaves |= {(leaf, app_id), (leaf, APP_ID)}
    return entries, leaves


def keyed_scope(pre_full, post_full, added=(), removed=()):
    """The scope check of a write that adds or removes contexts by name, over the
    full protection objects captured before and after it. Returns (ok, problems,
    notes). registration_scope and deregistration_scope are its two directions.

    `checks` is compared keyed by context name, never by index: the contexts added
    must be exactly `added`, each pinned to APP_ID; the contexts removed must be
    exactly `removed`; no surviving entry's app_id changes; and no context is
    listed twice afterwards. A name given twice in either list, or in both, is a
    problem of the naming alone. `contexts` is compared by name the same way, in
    both directions. Where `contexts` is absent before and after it is not graded,
    and a note says so: it is the API's older form, and a correct write must not
    fail the day the host stops returning it. Present on one side only, it fails.
    Every other leaf goes through scope_diff over copies with `checks` and
    `contexts` removed, and none may differ. scope_diff cannot grade `checks`
    itself: it compares indexed leaves, so an insertion or a removal shifts every
    later index. --apply can grade with it because its write inserts and removes
    nothing: it expects exactly the app_id leaves it moves, two for each entry it
    pins (pin_leaves).
    """
    problems, notes = [], []
    added, removed = list(added), list(removed)
    want_added, want_removed = set(added), set(removed)
    if len(want_added) != len(added):
        problems.append("a context is named more than once: {}".format(sorted(added)))
    if len(want_removed) != len(removed):
        problems.append("a context is named more than once: {}".format(sorted(removed)))
    if want_added & want_removed:
        problems.append("a context is named both to add and to remove: {}".format(
            sorted(want_added & want_removed)))

    def _rsc(obj, when):
        rsc = obj.get("required_status_checks") if isinstance(obj, dict) else None
        if not isinstance(rsc, dict) or not isinstance(rsc.get("checks"), list):
            problems.append("{} the write: no required_status_checks object with a "
                            "checks array".format(when))
            return None
        return rsc

    pre_rsc, post_rsc = _rsc(pre_full, "before"), _rsc(post_full, "after")
    if pre_rsc is None or post_rsc is None:
        return False, problems, notes

    def _keyed_checks(rsc):
        keyed = {}
        for entry in rsc["checks"]:
            entry = entry if isinstance(entry, dict) else {}
            keyed.setdefault(str(entry.get("context")), []).append(entry.get("app_id"))
        return keyed

    pre_c, post_c = _keyed_checks(pre_rsc), _keyed_checks(post_rsc)
    twice = sorted(c for c, apps in post_c.items() if len(apps) > 1)
    if twice:
        problems.append("checks: listed more than once after the write: {}".format(twice))
    got_added, got_removed = set(post_c) - set(pre_c), set(pre_c) - set(post_c)
    if got_added != want_added:
        problems.append("checks: added {}, want exactly the contexts named to add "
                        "{}".format(sorted(got_added), sorted(want_added)))
    if got_removed != want_removed:
        problems.append("checks: removed {}, want exactly the contexts named to "
                        "remove {}".format(sorted(got_removed), sorted(want_removed)))
    changed = sorted(c for c in set(pre_c) & set(post_c)
                     if json.dumps(pre_c[c]) != json.dumps(post_c[c]))
    if changed:
        problems.append("checks: an existing entry changed: {}".format(
            ["{} app_id {} -> {}".format(c, json.dumps(pre_c[c]), json.dumps(post_c[c]))
             for c in changed]))
    off_app = sorted(c for c in got_added if not all(_pinned(a) for a in post_c[c]))
    if off_app:
        problems.append("checks: added and not pinned to {}: {}".format(
            APP_ID, ["{} app_id {}".format(c, json.dumps(post_c[c])) for c in off_app]))

    has_pre, has_post = "contexts" in pre_rsc, "contexts" in post_rsc
    if not has_pre and not has_post:
        notes.append("contexts: absent before and after the write, so not graded; "
                     "checks and every other leaf were")
    elif has_pre != has_post:
        problems.append("contexts: present {} the write only".format(
            "before" if has_pre else "after"))
    else:
        pre_x, post_x = pre_rsc["contexts"], post_rsc["contexts"]
        if not (isinstance(pre_x, list) and isinstance(post_x, list)
                and all(isinstance(c, str) for c in pre_x + post_x)):
            problems.append("contexts: not an array of context names on both sides")
        else:
            if len(set(post_x)) != len(post_x):
                problems.append("contexts: a name listed more than once after the "
                                "write")
            if set(post_x) - set(pre_x) != want_added:
                problems.append("contexts: added {}, want exactly the contexts named "
                                "to add {}".format(sorted(set(post_x) - set(pre_x)),
                                                   sorted(want_added)))
            if set(pre_x) - set(post_x) != want_removed:
                problems.append("contexts: removed {}, want exactly the contexts named "
                                "to remove {}".format(sorted(set(pre_x) - set(post_x)),
                                                      sorted(want_removed)))

    def _rest(obj):
        copy = json.loads(json.dumps(obj))
        copy["required_status_checks"].pop("checks", None)
        copy["required_status_checks"].pop("contexts", None)
        return copy

    moved = scope_diff(_rest(pre_full), _rest(post_full))
    if moved:
        problems.append("another setting moved: {}".format(
            ", ".join("{} = {!r}".format(k, v) for k, v in moved)))
    return not problems, problems, notes


def registration_scope(pre_full, post_full, names):
    """The registration's scope check: keyed_scope with `names` added and none
    removed. Returns (ok, problems, notes)."""
    return keyed_scope(pre_full, post_full, added=names)


def deregistration_scope(pre_full, post_full, names):
    """The de-registration's scope check: keyed_scope with `names` removed and none
    added. Returns (ok, problems, notes)."""
    return keyed_scope(pre_full, post_full, removed=names)


# ==========================================================================
# The self-test
# ==========================================================================

def _checks(pairs):
    return json.dumps({"strict": False,
                       "checks": [{"context": c, "app_id": a} for c, a in pairs]})


def _correct_pairs():
    return [(c, APP_ID) for c in CONTEXT_ORDER]


def _pre_pairs():
    return [(c, None if c == "Personal-data gate" else APP_ID) for c in CONTEXT_ORDER]


def assertion_arms():
    """Eleven degenerate inputs that must fail, and one correct input that must pass.

    The first seven (S0-S6) are the canonical matrix: S4, S5 and S6 are the three
    shapes that a weaker "the right number of contexts, zero nulls" check
    certifies as SUCCESS.
    S7-S10 are supplementary and exist so that no conjunct the evaluator can emit
    is left unfalsifiable -- an untested conjunct is indistinguishable from a
    conjunct that cannot fail.
    """
    correct = _correct_pairs()
    dropped = [p for p in correct if p[0] != "Corpus hygiene suite (test-corpus-hygiene.sh)"]
    wrong_app = [(c, 99999) for c, _ in correct]
    stringy = [(c, str(APP_ID)) for c, _ in correct]
    renamed = [(("Personal data gate" if c == "Personal-data gate" else c), a)
               for c, a in correct]
    duped = dropped + [("Personal-data gate", APP_ID)]
    extra = correct + [("Extra check (never declared)", APP_ID)]

    return [
        # id,  what it models,                                   raw,                      rc, conjuncts
        ("S0", "the live pre-change state: one context unpinned", _checks(_pre_pairs()), 1, {"C3", "C4"}),
        ("S1", "an empty checks array -- the shape a failed read produces", '{"checks": []}', 1, {"C1", "C2"}),
        ("S2", "an empty object -- the other shape a failed read produces", "{}", 2, {"C0"}),
        ("S3", "the write dropped one context ({} contexts, 0 null)".format(EXPECTED_COUNT - 1), _checks(dropped), 1, {"C1", "C2"}),
        ("S4", "every context pinned to the WRONG app ({}, 0 null)".format(EXPECTED_COUNT), _checks(wrong_app), 1, {"C4"}),
        ("S5", "app_id stored as the STRING form ({}, 0 null)".format(EXPECTED_COUNT), _checks(stringy), 1, {"C4"}),
        ("S6", "one context RENAMED by the write ({}, 0 null, right app)".format(EXPECTED_COUNT), _checks(renamed), 1, {"C2"}),
        ("S7", "a context duplicated: {} entries, {} distinct".format(EXPECTED_COUNT, EXPECTED_COUNT - 1), _checks(duped), 1, {"C2", "C2b"}),
        ("S8", "an unexpected extra context, all pinned", _checks(extra), 1, {"C1", "C2"}),
        ("S9", "checks present but not an array", '{"checks": "nine"}', 2, {"C0"}),
        ("S10", "unparseable JSON", '{"checks": [', 2, {"C0"}),
    ], ("P0", "the correct post-write shape", _checks(correct), 0, set())


def _rec_writer(log):
    def _w(path, payload_file):
        log.append((path, payload_file))
        return (True, "{}", "")
    return _w


def _fetcher(script):
    """Build a fetcher from a list of (ok, text, err) responses, consumed in order."""
    state = {"i": 0}

    def _f(path):
        i = state["i"]
        state["i"] = i + 1
        if i >= len(script):
            return (False, "", "fetcher exhausted")
        return script[i]

    return _f


def guard_arms():
    """Drive the orchestrator offline and assert the capture refusal is real.

    Each arm names the exit code the orchestrator must reach AND the number of
    writes it must have attempted. The write count is the load-bearing half: an
    orchestrator that returned the right code after having already written is
    indistinguishable, by exit code alone, from one that refused.
    """
    pre = _checks(_pre_pairs())
    post = _checks(_correct_pairs())
    full_pre = json.dumps({"required_status_checks": json.loads(pre),
                           "enforce_admins": {"enabled": False},
                           "required_conversation_resolution": {"enabled": True}})
    full_post = json.dumps({"required_status_checks": json.loads(post),
                            "enforce_admins": {"enabled": False},
                            "required_conversation_resolution": {"enabled": True}})
    # Same POST, checks array reversed -- proves the scope diff is order-insensitive.
    reordered = json.loads(full_post)
    reordered["required_status_checks"]["checks"].reverse()
    full_post_reordered = json.dumps(reordered)

    drifted = _checks(_correct_pairs()[:-1] + [("Extra check (never declared)", APP_ID)])
    full_drift = json.dumps({"required_status_checks": json.loads(drifted)})
    full_already = json.dumps({"required_status_checks": json.loads(post)})

    return [
        ("G0", "the first capture fails at the transport layer",
         [(False, "", "HTTP 403")], True, 3, 0),
        ("G1", "the capture returns unparseable text",
         [(True, "not json at all", "")], True, 3, 0),
        ("G2", "the capture returns an object with no checks array",
         [(True, "{}", "")], True, 3, 0),
        ("G3", "the SECOND capture (the sub-resource) fails",
         [(True, full_pre, ""), (False, "", "HTTP 500")], True, 3, 0),
        ("G4", "the live context set has drifted from the expected set",
         [(True, full_drift, ""), (True, drifted, "")], True, 4, 0),
        ("G5", "the branch is already correctly pinned -- no write is needed",
         [(True, full_already, ""), (True, post, "")], True, 0, 0),
        ("G6", "a write IS required but --confirm-write was not given",
         [(True, full_pre, ""), (True, pre, "")], False, 6, 0),
        ("G7", "the happy path, with the read-back array returned in a different order",
         [(True, full_pre, ""), (True, pre, ""), (True, post, ""),
          (True, full_post_reordered, "")], True, 0, 1),
    ]


class _FakeHost(object):
    """A stateful stand-in for the branch-protection API, for the self-test only.

    It is shaped after a GET of the live object: the sub-resource carries `url`,
    `strict`, `checks`, `contexts` and `contexts_url`, inside a full object that
    also carries `enforce_admins`, `required_conversation_resolution` and
    `allow_force_pushes`. Every value is synthetic: repository owner/name, branch
    main, URLs under https://api.example.invalid/. `fetch` answers the full-object
    path and the narrow path and answers anything else with a 404. `write` accepts
    the narrow path only; it replaces `checks` and `strict` from the payload,
    derives `contexts` from the new `checks` as the host does, and then applies the
    optional `mutate(state)` hook, which models a host that misbehaves.
    `reject_write=True` answers every write with a 422. Every write attempted is
    recorded with the path it addressed, whatever that path is, so an arm counts
    the attempts and reads where each one went.
    """

    REPO = "owner/name"
    BRANCH = "main"
    PROT_PATH = "repos/owner/name/branches/main/protection"
    RSC_PATH = "repos/owner/name/branches/main/protection/required_status_checks"
    DOUBLED_PATH = ("repos/owner/name/branches/main/protection/protection/"
                    "required_status_checks")

    def __init__(self, pairs, strict=False, mutate=None, reject_write=False):
        url = "https://api.example.invalid/" + self.PROT_PATH
        self.state = {
            "url": url,
            "required_status_checks": {
                "url": url + "/required_status_checks",
                "strict": strict,
                "checks": [{"context": c, "app_id": a} for c, a in pairs],
                "contexts": [c for c, _ in pairs],
                "contexts_url": url + "/required_status_checks/contexts",
            },
            "enforce_admins": {"url": url + "/enforce_admins", "enabled": False},
            "required_conversation_resolution": {"enabled": True},
            "allow_force_pushes": {"enabled": False},
        }
        self.mutate = mutate
        self.reject_write = reject_write
        self.writes = []
        self.fetches = []

    def sub(self):
        """A copy of the sub-resource, as a GET of the narrow path returns it."""
        return json.loads(json.dumps(self.state["required_status_checks"]))

    def pairs(self):
        """The host's checks, keyed as the restore's read-back compares them."""
        return sorted((c.get("context"), json.dumps(c.get("app_id")))
                      for c in self.state["required_status_checks"]["checks"])

    def fetch(self, path):
        self.fetches.append(path)
        if path == self.PROT_PATH:
            return (True, json.dumps(self.state), "")
        if path == self.RSC_PATH:
            return (True, json.dumps(self.state["required_status_checks"]), "")
        return (False, "", "HTTP 404: Not Found ({})".format(path))

    def write(self, path, payload_file):
        self.writes.append(path)
        if path != self.RSC_PATH:
            return (False, "", "HTTP 404: Not Found ({})".format(path))
        if self.reject_write:
            return (False, "", "HTTP 422: Validation Failed")
        with open(payload_file, encoding="utf-8") as fh:
            payload = json.load(fh)
        rsc = self.state["required_status_checks"]
        rsc["strict"] = payload.get("strict", False)
        rsc["checks"] = [{"context": c.get("context"), "app_id": c.get("app_id")}
                         for c in payload.get("checks", [])]
        rsc["contexts"] = [c["context"] for c in rsc["checks"]]
        if self.mutate is not None:
            self.mutate(self.state)
        return (True, json.dumps(rsc), "")


def _keyed(pairs):
    """Context and app_id pairs, keyed as the restore's read-back compares them."""
    return sorted((c, json.dumps(a)) for c, a in pairs)


def restore_arms():
    """The rollback, driven through injected I/O: --restore itself, and the capture
    that must not overwrite the rollback point --restore reads.

    Each arm is (id, label, drive). `drive` returns the limbs it found failing, in
    the order it checks them, and a summary of what it observed; an arm passes only
    when no limb failed, so a FAIL names every limb that did. H1 and H10 run on the
    stateful fake host, which answers every path but the narrow one with a 404. The
    provenance and read-back arms run on the path-agnostic recording writer and
    scripted fetcher, so each of them fails on its own defect and never on the path.
    No arm reaches gh: H0s replaces subprocess.run with a recording stub for its own
    calls, and every other arm injects its fetch and its write.
    """
    def _stage(tmp, pre=None, restore=None):
        for name, value in (("rsc-PRE.json", pre), ("rsc-RESTORE.json", restore)):
            if value is None:
                continue
            with open(os.path.join(tmp, name), "w", encoding="utf-8") as fh:
                fh.write(value if isinstance(value, str) else json.dumps(value, indent=2))

    def _restore(tmp, confirm, script):
        log, sink = [], io.StringIO()
        rc = run_restore(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH, staging=tmp,
                         confirm=confirm, fetch=_fetcher(script),
                         write=_rec_writer(log), stream=sink)
        return rc, len(log), sink.getvalue()

    def _want(problems, rc, writes, want_rc, want_writes):
        if rc != want_rc:
            problems.append("rc {}, want {}".format(rc, want_rc))
        if writes != want_writes:
            problems.append("{} write(s), want {}".format(writes, want_writes))
        return "rc {}, {} write(s)".format(rc, writes)

    def _guarded(pre, restore, confirm, script, want_rc, want_writes):
        def drive():
            problems = []
            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                _stage(tmp, pre, restore)
                rc, writes, _text = _restore(tmp, confirm, script)
            return problems, _want(problems, rc, writes, want_rc, want_writes)
        return drive

    capture_null = _FakeHost(_pre_pairs()).sub()
    capture_pinned = _FakeHost(_correct_pairs()).sub()
    read_back_dropped = _FakeHost(_correct_pairs()[:-1]).sub()

    def h0():
        ok = globals().get("rsc_write_path_ok")
        if ok is None:
            return ["absent -- rsc_write_path_ok is not defined"], ""
        problems = []
        cases = [(_FakeHost.DOUBLED_PATH, False), (_FakeHost.RSC_PATH, True),
                 (_FakeHost.PROT_PATH, False), (_FakeHost.RSC_PATH + "/contexts", False),
                 ("repos/owner/name/branches/release/x/protection/required_status_checks",
                  False),
                 ("repos/owner/name/branches/../protection/required_status_checks", False),
                 ("repos/owner/name/branches/./protection/required_status_checks", False),
                 ("repos/../name/branches/main/protection/required_status_checks", False),
                 ("repos/owner/../branches/main/protection/required_status_checks", False),
                 ("repos/owner/name/branches/main?x=1/protection/required_status_checks",
                  False),
                 ("repos/owner/name/branches/main%2Fx/protection/required_status_checks",
                  False)]
        for path, want in cases:
            got = bool(ok(path))
            if got != want:
                problems.append("{} {}, want {}".format(
                    path, "admitted" if got else "refused",
                    "admitted" if want else "refused"))
        return problems, "{} paths graded".format(len(cases))

    def h0s():
        calls = []

        def _stub_run(*args, **kwargs):
            argv = args[0] if args else kwargs.get("args", [])
            calls.append(argv)
            return subprocess.CompletedProcess(argv, 0, stdout="{}", stderr="")

        def _stub_popen(*args, **kwargs):
            calls.append(args[0] if args else kwargs.get("args"))
            raise OSError("the self-test's transport stub refuses Popen")

        problems = []
        real_run, real_popen = subprocess.run, subprocess.Popen
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            absent = os.path.join(tmp, "absent-payload.json")
            try:
                subprocess.run, subprocess.Popen = _stub_run, _stub_popen
                if subprocess.run is not _stub_run or subprocess.Popen is not _stub_popen:
                    return (["the transport stub is not bound, so gh_patch_json was "
                             "not driven"], "")
                ok_d, _text, err_d = gh_patch_json(_FakeHost.DOUBLED_PATH, absent)
                doubled_calls = len(calls)
                ok_n, _text, _err = gh_patch_json(_FakeHost.RSC_PATH, absent)
                narrow_calls = len(calls) - doubled_calls
            finally:
                subprocess.run, subprocess.Popen = real_run, real_popen
        if ok_d:
            problems.append("the doubled path was admitted")
        if "INVARIANT VIOLATED" not in err_d:
            problems.append("no INVARIANT VIOLATED refusal for the doubled path")
        if doubled_calls != 0:
            problems.append("the doubled path reached the transport ({} call(s)), "
                            "want 0".format(doubled_calls))
        if narrow_calls != 1 or not ok_n:
            problems.append("control: the narrow path reached the stubbed transport "
                            "{} time(s), want 1 -- the stub is not where the write "
                            "goes".format(narrow_calls))
        return problems, "doubled path {} call(s), narrow path {} call(s)".format(
            doubled_calls, narrow_calls)

    def h1():
        capture_pairs = [(c, APP_ID) for c in CONTEXT_ORDER[:-1]]
        capture = _FakeHost(capture_pairs).sub()
        host = _FakeHost(_correct_pairs())
        problems = []
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            _stage(tmp, capture, compose_restore(capture))
            rc = run_restore(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH, staging=tmp,
                             confirm=True, fetch=host.fetch, write=host.write,
                             stream=io.StringIO())
        summary = _want(problems, rc, len(host.writes), 0, 1)
        if [w for w in host.writes if w != _FakeHost.RSC_PATH]:
            problems.append("wrote to {}, want the narrow path only".format(host.writes))
        if not host.fetches or [f for f in host.fetches if f != _FakeHost.RSC_PATH]:
            problems.append("read back {}, want the narrow path".format(host.fetches))
        if host.pairs() != _keyed(capture_pairs):
            problems.append("the host does not hold the capture's checks")
        rsc = host.state["required_status_checks"]
        if sorted(rsc["contexts"]) != sorted(c for c, _ in capture_pairs):
            problems.append("the host does not hold the capture's contexts")
        return problems, summary

    def h7():
        problems = []
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            _stage(tmp, pre="not json at all")
            rc, writes, _text = _restore(tmp, True, [])
        return problems, _want(problems, rc, writes, 3, 0)

    def h10():
        host = _FakeHost(_pre_pairs())
        first_capture = host.pairs()
        problems = []
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            pre_f = os.path.join(tmp, "rsc-PRE.json")
            restore_f = os.path.join(tmp, "rsc-RESTORE.json")
            sink = io.StringIO()
            rc_apply = run_apply(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                 staging=tmp, confirm=True, fetch=host.fetch,
                                 write=host.write, stream=sink, run_self_test=False)
            writes_apply = len(host.writes)
            if rc_apply != 0 or writes_apply != 1:
                problems.append("the first --apply: rc {}, {} write(s), want rc 0 and "
                                "1 write".format(rc_apply, writes_apply))
            with open(pre_f, "rb") as fh:
                pre_bytes = fh.read()
            with open(restore_f, "rb") as fh:
                restore_bytes = fh.read()
            rc_plan = run_apply(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                staging=tmp, confirm=False, fetch=host.fetch,
                                write=host.write, stream=sink, run_self_test=False)
            if rc_plan != 3:
                problems.append("the second capture (--plan) returned rc {}, want 3 "
                                "-- it must refuse a directory holding a different "
                                "rollback point".format(rc_plan))
            if len(host.writes) != writes_apply:
                problems.append("the second capture wrote to the host")
            with open(pre_f, "rb") as fh:
                if fh.read() != pre_bytes:
                    problems.append("the second capture overwrote rsc-PRE.json")
            with open(restore_f, "rb") as fh:
                if fh.read() != restore_bytes:
                    problems.append("the second capture overwrote rsc-RESTORE.json")
            rc_restore = run_restore(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                     staging=tmp, confirm=True, fetch=host.fetch,
                                     write=host.write, stream=sink)
        if rc_restore != 0 or len(host.writes) != writes_apply + 1:
            problems.append("--restore: rc {}, {} write(s), want rc 0 and 1 "
                            "write".format(rc_restore, len(host.writes) - writes_apply))
        if host.pairs() != first_capture:
            problems.append("the host does not end at the first capture")
        return problems, "apply rc {}, second capture rc {}, restore rc {}, {} " \
                         "write(s)".format(rc_apply, rc_plan, rc_restore, len(host.writes))

    def h11():
        problems = []
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            _stage(tmp, capture_null, compose_restore(capture_null))
            rc, writes, text = _restore(tmp, True,
                                        [(True, json.dumps(capture_pinned), "")])
        summary = _want(problems, rc, writes, 1, 1)
        fallback = _FakeHost.RSC_PATH + "/contexts"
        if "POST" not in text or fallback not in text:
            problems.append("the POST {} fallback is not printed".format(fallback))
        if "/protection/protection" in text:
            problems.append("the output names the doubled path")
        return problems, summary

    def h12():
        # (name, the prior's bytes, whether --restore reads it). The last prior is
        # the control: a valid rollback point that differs from the new capture,
        # whose refusal may send the operator to --restore because --restore reads
        # it. It shows that the remedy limb sees a working remedy, so a clean H12
        # is a measurement and not a refusal text that names no remedy at all.
        priors = (('{"checks": ["x"]}', '{"checks": ["x"]}', False),
                  ('{"checks": [null]}', '{"checks": [null]}', False),
                  ("not json at all", "not json at all", False),
                  ('{"checks": []}', '{"checks": []}', False),
                  ("a valid, different rollback point (the control)",
                   json.dumps(capture_pinned), True))
        modes = (("--plan", run_apply, {"confirm": False}),
                 ("--apply", run_apply, {"confirm": True}),
                 ("--register", globals().get("run_register"),
                  {"confirm": True, "names": [CONTEXT_ORDER[-1]]}),
                 ("--deregister", globals().get("run_deregister"),
                  {"confirm": True, "names": [CONTEXT_ORDER[-1]]}))
        problems, runs, control = [], 0, []
        for name, prior, restorable in priors:
            for label, mode, extra in modes:
                where = "{} over a prior {}".format(label, name)
                if mode is None:
                    problems.append("{}: absent -- the mode is not defined".format(where))
                    continue
                host, sink = _FakeHost(_pre_pairs()), io.StringIO()
                with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                    pre_f = os.path.join(tmp, "rsc-PRE.json")
                    with open(pre_f, "w", encoding="utf-8") as fh:
                        fh.write(prior)
                    with open(pre_f, "rb") as fh:
                        before = fh.read()
                    try:
                        rc = mode(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                  staging=tmp, fetch=host.fetch, write=host.write,
                                  stream=sink, run_self_test=False, **extra)
                    except Exception as exc:       # noqa: BLE001 - a raise is graded
                        problems.append("{}: raised {} after {} write(s)".format(
                            where, type(exc).__name__, len(host.writes)))
                        continue
                    runs += 1
                    with open(pre_f, "rb") as fh:
                        if fh.read() != before:
                            problems.append("{}: the prior was overwritten".format(where))
                    if [n for n in os.listdir(tmp) if n.endswith(".pending")]:
                        problems.append("{}: a .pending file was left".format(where))
                    # The remedy the refusal names, graded by what --restore does in
                    # this same directory rather than by the refusal's wording alone.
                    refusal = " ".join(line for line in sink.getvalue().split("\n")
                                       if line.startswith("CAPTURE REFUSED"))
                    names_restore = "restore from" in " ".join(refusal.split()).lower()
                    try:
                        rhost = _FakeHost(_pre_pairs())
                        rc_restore = run_restore(repo=_FakeHost.REPO,
                                                 branch=_FakeHost.BRANCH, staging=tmp,
                                                 confirm=True, fetch=rhost.fetch,
                                                 write=rhost.write, stream=io.StringIO())
                    except Exception as exc:       # noqa: BLE001 - a raise is graded
                        problems.append("{}: --restore in that directory raised "
                                        "{}".format(where, type(exc).__name__))
                        rc_restore = None
                if rc != 3:
                    problems.append("{}: rc {}, want 3".format(where, rc))
                if host.writes:
                    problems.append("{}: {} write(s), want 0".format(where, len(host.writes)))
                if not refusal:
                    problems.append("{}: the output does not say CAPTURE REFUSED".format(where))
                elif "fresh --staging" not in " ".join(refusal.split()):
                    problems.append("{}: the refusal does not name a fresh --staging "
                                    "directory".format(where))
                if names_restore and rc_restore == 3:
                    problems.append("{}: the refusal says to restore from it, and "
                                    "--restore in that directory refuses at exit "
                                    "3".format(where))
                if restorable:
                    control.append("{} restore rc {}".format(label, rc_restore))
                    if not names_restore or rc_restore != 0:
                        problems.append("control, {}: the refusal {} --restore, and "
                                        "--restore in that directory returned rc {} -- "
                                        "want it named and rc 0, or this arm cannot see "
                                        "a working remedy".format(
                                            where, "names" if names_restore else
                                            "does not name", rc_restore))
        return problems, "{} run(s) returned; the control's {}".format(
            runs, ", ".join(control))

    def h13():
        payload = compose_restore(capture_null)
        want = canonical_digest(payload)
        staged_forms = (
            ("an extra top-level member", dict(payload, contexts=["Bogus context"])),
            ("an extra member in each entry",
             {"strict": payload["strict"],
              "checks": [dict(c, note="not a field of the payload")
                         for c in payload["checks"]]}))
        problems, seen = [], []
        for label, staged in staged_forms:
            sent = []

            def _sent_writer(path, payload_file, sent=sent):
                with open(payload_file, encoding="utf-8") as fh:
                    sent.append(json.load(fh))
                return (True, "{}", "")

            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                _stage(tmp, capture_null, staged)
                rc = run_restore(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                 staging=tmp, confirm=True,
                                 fetch=_fetcher([(True, json.dumps(capture_null), "")]),
                                 write=_sent_writer, stream=io.StringIO())
            seen.append("{}: rc {}, {} write(s)".format(label, rc, len(sent)))
            if rc != 0 or len(sent) != 1:
                problems.append("{}: rc {}, {} write(s), want rc 0 and 1".format(
                    label, rc, len(sent)))
            if sent and canonical_digest(sent[0]) != want:
                body = sent[0] if isinstance(sent[0], dict) else {}
                entry_keys = set()
                for entry in body.get("checks") or []:
                    entry_keys |= set(entry) if isinstance(entry, dict) else set()
                problems.append("{}: the body sent is not the payload rsc-PRE.json "
                                "composes -- it carries {} beside strict and checks, and "
                                "{} beside context and app_id".format(
                                    label, sorted(set(body) - {"strict", "checks"}),
                                    sorted(entry_keys - {"context", "app_id"})))
        return problems, "; ".join(seen)

    def h16():
        host = _FakeHost(_pre_pairs())
        problems = []
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            def _capture(confirm):
                return run_apply(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                 staging=tmp, confirm=confirm, fetch=host.fetch,
                                 write=host.write, stream=io.StringIO(),
                                 run_self_test=False)
            rc_plan = _capture(False)
            rc_apply = _capture(True)
            writes = len(host.writes)
            if (rc_plan, rc_apply, writes) != (6, 0, 1):
                problems.append("--plan rc {}, then --apply in the same directory rc "
                                "{}, {} write(s) -- want 6, 0 and 1: an equal capture "
                                "replaces the rollback point".format(rc_plan, rc_apply,
                                                                     writes))
            rc_third = _capture(False)
            if rc_third != 3 or len(host.writes) != writes:
                problems.append("a third capture after the write: rc {}, {} write(s) -- "
                                "want 3 and none".format(rc_third,
                                                         len(host.writes) - writes))
            left = sorted(n for n in os.listdir(tmp) if n.endswith(".pending"))
            if left:
                problems.append("the refused capture left {}".format(left))
        return problems, "plan rc {}, apply rc {}, third capture rc {}".format(
            rc_plan, rc_apply, rc_third)

    def h17():
        payload = compose_restore(capture_null)
        problems, seen = [], []
        for label, staged in (("rsc-RESTORE.json exactly the payload", payload),
                              ("rsc-RESTORE.json with a member beside the payload",
                               dict(payload, contexts=["Bogus context"]))):
            used = []

            def _path_writer(path, payload_file, used=used):
                used.append(payload_file)
                return (True, "{}", "")

            sink = io.StringIO()
            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                _stage(tmp, capture_null, staged)
                rc = run_restore(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                 staging=tmp, confirm=True,
                                 fetch=_fetcher([(True, json.dumps(capture_null), "")]),
                                 write=_path_writer, stream=sink)
                staged_path = os.path.realpath(os.path.join(tmp, "rsc-RESTORE.json"))
                inside = [p for p in used
                          if os.path.realpath(os.path.dirname(p)) == os.path.realpath(tmp)]
            seen.append("{}: rc {}".format(label, rc))
            if rc != 0 or len(used) != 1:
                problems.append("{}: rc {}, {} write(s), want rc 0 and 1".format(
                    label, rc, len(used)))
            if [p for p in used if os.path.realpath(p) == staged_path]:
                problems.append("{}: the write was sent from rsc-RESTORE.json "
                                "itself".format(label))
            if inside:
                problems.append("{}: the body was staged in the staging "
                                "directory".format(label))
            if [p for p in used if os.path.exists(p)]:
                problems.append("{}: the body file was left behind".format(label))
            noted = "nothing else in that file is sent" in sink.getvalue()
            if noted != (staged is not payload):
                problems.append("{}: the note that only the payload is sent is {}, "
                                "want it {}".format(label,
                                                    "printed" if noted else "absent",
                                                    "absent" if noted else "printed"))
        return problems, "; ".join(seen)

    def h18():
        problems, seen = [], []
        err = "HTTP 422: Validation Failed \N{EM DASH} the host's own text"

        def _refusing_writer(path, payload_file):
            return (False, "", err)

        for label in ("--restore", "--apply"):
            raw = io.BytesIO()
            sink = io.TextIOWrapper(raw, encoding="ascii", errors="strict",
                                    write_through=True)
            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                try:
                    if label == "--restore":
                        _stage(tmp, capture_null, compose_restore(capture_null))
                        rc = run_restore(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                         staging=tmp, confirm=True, fetch=_fetcher([]),
                                         write=_refusing_writer, stream=sink)
                    else:
                        host = _FakeHost(_pre_pairs())
                        rc = run_apply(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                       staging=tmp, confirm=True, fetch=host.fetch,
                                       write=_refusing_writer, stream=sink,
                                       run_self_test=False)
                except Exception as exc:           # noqa: BLE001 - a raise is graded
                    problems.append("{}: raised {}".format(label, type(exc).__name__))
                    continue
            seen.append("{} rc {}".format(label, rc))
            if rc != 7:
                problems.append("{}: rc {}, want 7".format(label, rc))
            if "HTTP 422" not in raw.getvalue().decode("ascii"):
                problems.append("{}: the host's error is not in the output".format(label))
        return problems, "; ".join(seen)

    def h19():
        class _ClosedPipe(io.StringIO):
            """A stream that raises on the PATCH line, as a closed pipe does."""

            def __init__(self):
                io.StringIO.__init__(self)
                self.raised = False

            def write(self, s):
                if s.startswith("PATCH "):
                    self.raised = True
                    raise BrokenPipeError(32, "Broken pipe")
                return io.StringIO.write(self, s)

        problems, used, writes = [], [], []

        def _path_writer(path, payload_file):
            used.append(payload_file)
            return (True, "{}", "")

        def _counting_writer(path, payload_file):
            writes.append(path)
            return (True, "{}", "")

        outcome, pipe, left, ctl_rc = "returned", _ClosedPipe(), [], None
        real_tempdir = tempfile.tempdir
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as body_dir:
                _stage(tmp, capture_null, compose_restore(capture_null))
                try:
                    # The body is staged in the system's temporary directory, so this
                    # arm points that at a directory of its own and lists it after.
                    tempfile.tempdir = body_dir
                    # Control: an ordinary stream, so the body is shown to be staged
                    # where this arm looks, and a clean listing is a measurement.
                    ctl_rc = run_restore(
                        repo=_FakeHost.REPO, branch=_FakeHost.BRANCH, staging=tmp,
                        confirm=True,
                        fetch=_fetcher([(True, json.dumps(capture_null), "")]),
                        write=_path_writer, stream=io.StringIO())
                    try:
                        run_restore(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                    staging=tmp, confirm=True,
                                    fetch=_fetcher([(True, json.dumps(capture_null), "")]),
                                    write=_counting_writer, stream=pipe)
                    except BrokenPipeError:
                        outcome = "raised BrokenPipeError, as the stream did"
                    except Exception as exc:       # noqa: BLE001 - a raise is graded
                        outcome = "raised {}".format(type(exc).__name__)
                        problems.append("the closed pipe: raised {} ({}), want the "
                                        "stream's own error or none".format(
                                            type(exc).__name__, exc))
                finally:
                    tempfile.tempdir = real_tempdir
                left = sorted(n for n in os.listdir(body_dir)
                              if n.startswith("rsc-RESTORE-sent."))
        if ctl_rc != 0 or len(used) != 1:
            problems.append("control: rc {}, {} write(s), want rc 0 and 1".format(
                ctl_rc, len(used)))
        elif os.path.realpath(os.path.dirname(used[0])) != os.path.realpath(body_dir):
            problems.append("control: the body was not staged in the directory this arm "
                            "lists, so a clean listing would measure nothing")
        if not pipe.raised:
            problems.append("the stream never received the PATCH line, so nothing was "
                            "measured")
        if left:
            problems.append("the request body was left behind when printing the PATCH "
                            "line raised: {}".format(left))
        return problems, "control rc {}; the closed pipe {}, {} write(s), {} body " \
                         "file(s) left".format(ctl_rc, outcome, len(writes), len(left))

    return [
        ("H0", "the write predicate: the doubled path refused, the narrow path "
               "admitted, and nine near-misses refused, a dot-segment in each of the "
               "owner, name and branch positions, a query string and a percent-encoded "
               "separator among them", h0),
        ("H0s", "gh_patch_json with its transport stubbed: the doubled path refused "
                "before the transport, the narrow path reaching it", h0s),
        ("H1", "--restore on the stateful host, its capture the declared set less one "
               "context: one write, to the narrow path, read back there, and the host "
               "returned to the capture", h1),
        ("H2", "no --confirm-write: nothing is written",
         _guarded(capture_null, compose_restore(capture_null), False, [], 6, 0)),
        ("H3", "neither rollback artifact present: refused, nothing written",
         _guarded(None, None, True, [], 3, 0)),
        ("H4", "a stale rsc-RESTORE.json beside a different rsc-PRE.json: refused, "
               "nothing written",
         _guarded(capture_null, compose_restore(capture_pinned), True,
                  [(True, json.dumps(capture_pinned), "")], 3, 0)),
        ("H5", "the read-back fails at the transport layer: the restore is unverified",
         _guarded(capture_null, compose_restore(capture_null), True,
                  [(False, "", "HTTP 502")], 7, 1)),
        ("H6", "the read-back differs from the payload written: not verified",
         _guarded(capture_pinned, compose_restore(capture_pinned), True,
                  [(True, json.dumps(read_back_dropped), "")], 1, 1)),
        ("H7", "rsc-PRE.json does not parse: refused, nothing written, nothing raised",
         h7),
        ("H8", "a capture carrying app_id null restores and verifies against the "
               "payload, never against CONTEXT_ORDER",
         _guarded(capture_null, compose_restore(capture_null), True,
                  [(True, json.dumps(capture_null), "")], 0, 1)),
        ("H9", "an rsc-RESTORE.json with no rsc-PRE.json beside it: refused, nothing "
               "written",
         _guarded(None, compose_restore(capture_null), True,
                  [(True, json.dumps(capture_null), "")], 3, 0)),
        ("H10", "--apply writes, a second capture runs in the same directory, then "
                "--restore: the second capture refused, the rollback point unchanged, "
                "and the host returned to the first capture", h10),
        ("H11", "a null the host pins on the write: not verified, and the POST "
                ".../contexts fallback printed", h11),
        ("H12", "a prior rsc-PRE.json a capture cannot key, its checks not an array of "
                "named contexts, one that does not parse, or one whose checks array is "
                "empty: --plan, --apply, --register and --deregister each refuse at "
                "exit 3, nothing written, the prior unchanged, no .pending file left, "
                "nothing raised, "
                "and the refusal names a fresh --staging directory and never says to "
                "restore from a file --restore in that directory refuses; a valid, "
                "different prior is the control, its refusal naming --restore and "
                "--restore there returning 0", h12),
        ("H13", "an rsc-RESTORE.json that agrees with rsc-PRE.json on its key but "
                "carries other members: the restore sends the payload rsc-PRE.json "
                "composes, and nothing else in that file", h13),
        ("H14", "the read-back does not parse: the restore is unverified, exit 7",
         _guarded(capture_null, compose_restore(capture_null), True,
                  [(True, "not json at all", "")], 7, 1)),
        ("H14b", "the read-back carries no checks array: the restore is unverified, "
                 "exit 7",
         _guarded(capture_null, compose_restore(capture_null), True,
                  [(True, "{}", "")], 7, 1)),
        ("H15", "the read-back equals the payload in every check and differs in "
                "strict: not verified, exit 1",
         _guarded(capture_null, compose_restore(capture_null), True,
                  [(True, json.dumps(dict(capture_null, strict=True)), "")], 1, 1)),
        ("H16", "--plan then --apply in one directory, then a third capture: the "
                "dry run's equal capture replaced, one write, and the third capture "
                "refused at exit 3 with no .pending file left", h16),
        ("H17", "rsc-RESTORE.json exactly the payload, and with a member beside it: "
                "each restore sends from a file outside the staging directory that is "
                "gone once the write returns, never from rsc-RESTORE.json itself, and "
                "says only the payload is sent where that file is not it exactly", h17),
        ("H18", "--restore and --apply on an ASCII stream, the host refusing the write "
                "with text the stream cannot encode: each exits 7 and reports the "
                "error, nothing raised", h18),
        ("H19", "--restore on a stream that raises on the PATCH line, as a closed pipe "
                "does: the request body staged for the write is removed all the same, "
                "and nothing is left in the temporary directory; a control run on an "
                "ordinary stream shows the body is staged where the arm looks", h19),
    ]


def _read_staged(staging, name):
    """A staged artifact for an arm to grade: its parsed JSON, None when the file
    is absent, or the string "<unparseable>" when it does not parse."""
    path = os.path.join(staging, name)
    if not os.path.exists(path):
        return None
    try:
        with open(path, encoding="utf-8") as fh:
            return json.load(fh)
    except (OSError, ValueError):
        return "<unparseable>"


def _protection_full(pairs, strict=False):
    """A full protection object shaped as _FakeHost holds it, for the arms that
    grade the keyed scope check as a unit; `contexts` is derived from `pairs`."""
    return json.loads(json.dumps(_FakeHost(pairs, strict=strict).state))


def register_arms():
    """The registration mode, --register, driven through injected I/O on the
    stateful fake host.

    Each arm is (id, label, drive). `drive` returns the limbs it found failing and
    a summary of what it observed, and an arm passes only when no limb failed. The
    mode is looked up by name, so where it does not exist every arm grades it
    absent rather than raising. Each arm passes run_self_test=False, as group D
    does for run_apply, so an arm never re-enters the self-test it belongs to. The
    write count is graded beside the exit code: a mode that returned the right code
    after writing is indistinguishable, by its code alone, from one that refused.
    """
    last = CONTEXT_ORDER[-1]
    first_sorted = min(CONTEXT_ORDER)
    unpinned = "Personal-data gate"
    extra = "Extra check (never declared)"

    def _live(*missing):
        return [(c, APP_ID) for c in CONTEXT_ORDER if c not in missing]

    def _sibling_moved(state):
        state["enforce_admins"]["enabled"] = True

    def _context_dropped(state):
        rsc = state["required_status_checks"]
        rsc["checks"] = rsc["checks"][:-1]
        rsc["contexts"] = [c["context"] for c in rsc["checks"]]

    def _transport_down(path):
        return (False, "", "HTTP 403")

    def _after_write(path, response):
        """A fetch for the host that answers `path` with `response` once the host
        has taken a write, and reads the host for everything else."""
        def bind(host):
            def fetch(p):
                if host.writes and p == path:
                    host.fetches.append(p)
                    return response
                return host.fetch(p)
            return fetch
        return bind

    def _arm(pairs, names, want_rc, want_writes, confirm=True, strict=False,
             mutate=None, reject_write=False, fetch=None, check=None,
             bind_fetch=None):
        def drive():
            register = globals().get("run_register")
            if register is None:
                return ["absent -- run_register is not defined"], ""
            host = _FakeHost(pairs, strict=strict, mutate=mutate,
                             reject_write=reject_write)
            capture = host.sub()
            problems, sink = [], io.StringIO()
            if bind_fetch is not None:
                fetch_used = bind_fetch(host)
            else:
                fetch_used = fetch or host.fetch
            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                rc = register(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                              staging=tmp, names=list(names), confirm=confirm,
                              fetch=fetch_used, write=host.write,
                              stream=sink, run_self_test=False)
                staged = dict((n, _read_staged(tmp, n))
                              for n in ("rsc-PATCH.json", "rsc-RESTORE.json"))
            writes = len(host.writes)
            if rc != want_rc:
                problems.append("rc {}, want {}".format(rc, want_rc))
            if writes != want_writes:
                problems.append("{} write(s), want {}".format(writes, want_writes))
            if [w for w in host.writes if w != _FakeHost.RSC_PATH]:
                problems.append("wrote to {}, want the narrow path only".format(
                    host.writes))
            if check is not None:
                check(problems, host, capture, staged, sink.getvalue())
            return problems, "rc {}, {} write(s)".format(rc, writes)
        return drive

    def _registered(problems, host, capture, staged, text):
        rc, failed, _lines = evaluate(json.dumps(host.sub()))
        if rc != 0:
            problems.append("the host fails the --assert conjuncts {} after the "
                            "registration".format(failed))
        if staged["rsc-RESTORE.json"] != compose_restore(capture):
            problems.append("rsc-RESTORE.json is not compose_restore of the capture")

    def _strict_kept(problems, host, capture, staged, text):
        _registered(problems, host, capture, staged, text)
        if host.state["required_status_checks"]["strict"] is not True:
            problems.append("strict was not kept as read")

    def _refused(problems, host, capture, staged, text):
        if staged["rsc-RESTORE.json"] != compose_restore(capture):
            problems.append("a refused run left no rsc-RESTORE.json composed from its "
                            "capture, so --restore could not vouch for the directory")
        if staged["rsc-PATCH.json"] is not None:
            problems.append("a refused run composed rsc-PATCH.json")

    def _not_pinned(problems, host, capture, staged, text):
        if host.pairs() != _keyed([(c, None if c == unpinned else APP_ID)
                                   for c in CONTEXT_ORDER]):
            problems.append("the host does not hold the unpinned entry carried over "
                            "as read beside the context added at APP_ID")
        _rc, failed, _lines = evaluate(json.dumps(host.sub()))
        if set(failed) != {"C3", "C4"}:
            problems.append("--assert on the host fails {}, want exactly C3 and "
                            "C4".format(sorted(failed)))
        for want in ("NOT PINNED", unpinned, "run --apply next"):
            if want not in text:
                problems.append("the output does not say {!r}".format(want))
        for wrong in ("NOT VERIFIED", "SCOPE VIOLATION", "Restore from"):
            if wrong in text:
                problems.append("the output says {!r}, which is not what an "
                                "unpinned carried entry means".format(wrong))

    def _nothing_to_add(problems, host, capture, staged, text):
        for want in ("NOT PINNED", unpinned, "run --apply next"):
            if want not in text:
                problems.append("the output does not say {!r}".format(want))

    def _staged(problems, host, capture, staged, text):
        patch = staged["rsc-PATCH.json"]
        want = _keyed(_live(last) + [(last, APP_ID)])
        if not isinstance(patch, dict) or _restore_key(patch) != (False, want):
            problems.append("rsc-PATCH.json is not the live entries plus {} at "
                            "APP_ID".format(last))
        if staged["rsc-RESTORE.json"] != compose_restore(capture):
            problems.append("rsc-RESTORE.json is not compose_restore of the capture")

    def _says(word):
        def check(problems, host, capture, staged, text):
            if word not in text:
                problems.append("the output does not say {!r}".format(word))
        return check

    def _unverified(word):
        def check(problems, host, capture, staged, text):
            if word not in text:
                problems.append("the output does not say {!r}".format(word))
            if [ln for ln in text.splitlines() if ln.startswith("REGISTERED")]:
                problems.append("the output reports the registration as made")
        return check

    def _null_pinned(state):
        for entry in state["required_status_checks"]["checks"]:
            if entry["app_id"] is None:
                entry["app_id"] = APP_ID

    def _read_back_differs(problems, host, capture, staged, text):
        if "REGISTRATION NOT VERIFIED -- the read-back differs" not in text:
            problems.append("the read-back's equality with the payload did not report it")
        if "SCOPE VIOLATION" in text:
            problems.append("it reached the scope check, so the equality limb did not "
                            "stop it")
        if unpinned not in text:
            problems.append("the output does not name {}".format(unpinned))

    def _refused_twice(problems, host, capture, staged, text):
        _refused(problems, host, capture, staged, text)
        if "named more than once" not in text:
            problems.append("the output does not say a context was named more than once")

    def j17():
        register = globals().get("run_register")
        if register is None:
            return ["absent -- run_register is not defined"], ""
        problems, seen = [], []
        for encoding in ("ascii", "latin-1"):
            host = _FakeHost([(c, a) for c, a in _pre_pairs() if c != last])
            raw = io.BytesIO()
            sink = io.TextIOWrapper(raw, encoding=encoding, errors="strict",
                                    write_through=True)
            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                try:
                    rc = register(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                  staging=tmp, names=[last], confirm=True,
                                  fetch=host.fetch, write=host.write, stream=sink,
                                  run_self_test=False)
                except Exception as exc:           # noqa: BLE001 - a raise is graded
                    problems.append("{} stream: raised {} after {} write(s)".format(
                        encoding, type(exc).__name__, len(host.writes)))
                    continue
            text = raw.getvalue().decode(encoding)
            seen.append("{} stream rc {}, {} write(s)".format(encoding, rc,
                                                              len(host.writes)))
            if rc != 1 or len(host.writes) != 1:
                problems.append("{} stream: rc {}, {} write(s), want rc 1 and 1".format(
                    encoding, rc, len(host.writes)))
            if "NOT PINNED" not in text or unpinned not in text:
                problems.append("{} stream: the output does not say NOT PINNED and "
                                "name {}".format(encoding, unpinned))
        return problems, "; ".join(seen)

    return [
        ("J0", "the live set is the declaration less its last context, and that "
               "context is named: one write, to the narrow path, the host then "
               "passing --assert with strict kept as read, and rsc-RESTORE.json "
               "composed from the capture",
         _arm(_live(last), [last], 0, 1, strict=True, check=_strict_kept)),
        ("J0b", "the missing context is the one that sorts first, so the insertion "
                "shifts every later index: registered, and the keyed scope check "
                "passes it", _arm(_live(first_sorted), [first_sorted], 0, 1,
                                  check=_registered)),
        ("J1", "a context already live is named: refused, nothing written",
         _arm(_live(last), [first_sorted], 4, 0, check=_refused)),
        ("J2", "one of two missing contexts is named: refused, nothing written",
         _arm(_live(last, first_sorted), [last], 4, 0, check=_refused)),
        ("J3", "the live set holds a context outside the declaration: refused, "
               "nothing written",
         _arm(_live(last) + [(extra, APP_ID)], [last], 4, 0, check=_refused)),
        ("J4", "the live set holds an unpinned context and lacks another: the "
               "missing context added, the unpinned entry carried as read, --assert "
               "failing exactly C3 and C4, and exit 1 naming --apply next",
         _arm([(c, a) for c, a in _pre_pairs() if c != last], [last], 1, 1,
              check=_not_pinned)),
        ("J5", "the live set already equals the declaration, every entry pinned: "
               "nothing written, exit 0", _arm(_live(), [last], 0, 0,
                                               check=_says("ALREADY REGISTERED"))),
        ("J5b", "the live set already equals the declaration with an unpinned entry: "
                "nothing written, and exit 1 naming --apply next, because exit 0 "
                "means --assert holds", _arm(_pre_pairs(), [last], 1, 0,
                                             check=_nothing_to_add)),
        ("J6", "no --confirm-write: nothing written, rsc-PATCH.json and "
               "rsc-RESTORE.json staged",
         _arm(_live(last), [last], 6, 0, confirm=False, check=_staged)),
        ("J7", "the first capture fails at the transport layer: refused, nothing "
               "written", _arm(_live(last), [last], 3, 0, fetch=_transport_down)),
        ("J8", "the host rejects the write: exit 7",
         _arm(_live(last), [last], 7, 1, reject_write=True)),
        ("J9", "the host moves a sibling setting during the write: the scope check "
               "fails it", _arm(_live(last), [last], 1, 1, mutate=_sibling_moved,
                                check=_says("SCOPE VIOLATION"))),
        ("J10", "the host drops a context during the write: the read-back differs "
                "from the payload", _arm(_live(last), [last], 1, 1,
                                         mutate=_context_dropped,
                                         check=_says("NOT VERIFIED"))),
        ("J11", "the live set holds a context twice: refused, nothing written",
         _arm(_live(last) + [(first_sorted, APP_ID)], [last], 4, 0, check=_refused)),
        ("J12", "the read-back fails at the transport layer: exit 7, and the "
                "registration is never reported as made",
         _arm(_live(last), [last], 7, 1, check=_unverified("READ-BACK FAILED"),
              bind_fetch=_after_write(_FakeHost.RSC_PATH, (False, "", "HTTP 502")))),
        ("J13", "the read-back does not parse: exit 7, and the registration is never "
                "reported as made",
         _arm(_live(last), [last], 7, 1, check=_unverified("READ-BACK FAILED"),
              bind_fetch=_after_write(_FakeHost.RSC_PATH,
                                      (True, "not json at all", "")))),
        ("J14", "the host pins the carried null on the write: the read-back differs "
                "from the payload and that limb reports it, exit 1, before any scope "
                "check", _arm([(c, a) for c, a in _pre_pairs() if c != last], [last],
                              1, 1, mutate=_null_pinned, check=_read_back_differs)),
        ("J15", "the post-change capture fails: exit 1, and the registration is never "
                "reported as made",
         _arm(_live(last), [last], 1, 1, check=_unverified("post-capture unavailable"),
              bind_fetch=_after_write(_FakeHost.PROT_PATH, (False, "", "HTTP 500")))),
        ("J16", "the missing context is named twice: refused, nothing written",
         _arm(_live(last), [last, last], 4, 0, check=_refused_twice)),
        ("J17", "J4's state, written to an ASCII stream and to a Latin-1 stream, "
                "neither of which encodes the em dash in the ruled NOT PINNED text: exit "
                "1 after the one write, nothing raised, and the output still says NOT "
                "PINNED and names the entry", j17),
        ("J18", "every declared context is live and pinned, and the context named is "
                "one the declaration does not carry: refused, nothing written",
         _arm(_live(), [extra], 4, 0, check=_refused)),
    ]


def deregister_arms():
    """The de-registration mode, --deregister, driven through injected I/O on the
    stateful fake host.

    Each arm is (id, label, drive), graded as register_arms grades its own. The
    mode is looked up by name, so where it does not exist every arm grades it
    absent rather than raising. Each arm passes run_self_test=False, so an arm
    never re-enters the self-test it belongs to, except N17, which hands the mode
    a stub in the self-test's place. The write count is graded beside the exit
    code, and every write must go to the narrow path. N18 drives main() itself
    with the transport replaced by a recording stub, so the exits main() reaches
    before the mode runs are graded too, and nothing reaches gh.
    """
    last = CONTEXT_ORDER[-1]
    first_sorted = min(CONTEXT_ORDER)
    never = "Never live (not a context)"
    unpinned = "Personal-data gate"
    old = "Retired check (no longer declared)"

    def _live(*missing):
        return [(c, APP_ID) for c in CONTEXT_ORDER if c not in missing]

    with_null = [(c, None if c == unpinned else APP_ID) for c in CONTEXT_ORDER]

    def _transport_down(path):
        return (False, "", "HTTP 403")

    def _sibling_moved(state):
        state["enforce_admins"]["enabled"] = True

    def _context_dropped(state):
        rsc = state["required_status_checks"]
        rsc["checks"] = rsc["checks"][:-1]
        rsc["contexts"] = [c["context"] for c in rsc["checks"]]

    def _null_pinned(state):
        for entry in state["required_status_checks"]["checks"]:
            if entry["app_id"] is None:
                entry["app_id"] = APP_ID

    def _after_write(path, response):
        """A fetch for the host that answers `path` with `response` once the host
        has taken a write, and reads the host for everything else."""
        def bind(host):
            def fetch(p):
                if host.writes and p == path:
                    host.fetches.append(p)
                    return response
                return host.fetch(p)
            return fetch
        return bind

    def _arm(pairs, names, want_rc, want_writes, confirm=True, strict=False,
             mutate=None, reject_write=False, fetch=None, check=None,
             bind_fetch=None, gate=False):
        def drive():
            deregister = globals().get("run_deregister")
            if deregister is None:
                return ["absent -- run_deregister is not defined"], ""
            host = _FakeHost(pairs, strict=strict, mutate=mutate,
                             reject_write=reject_write)
            capture = host.sub()
            problems, sink = [], io.StringIO()
            if bind_fetch is not None:
                fetch_used = bind_fetch(host)
            else:
                fetch_used = fetch or host.fetch
            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                rc = deregister(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                staging=tmp, names=list(names), confirm=confirm,
                                fetch=fetch_used, write=host.write, stream=sink,
                                run_self_test=gate)
                staged = dict((n, _read_staged(tmp, n))
                              for n in ("rsc-PATCH.json", "rsc-RESTORE.json"))
            writes = len(host.writes)
            if rc != want_rc:
                problems.append("rc {}, want {}".format(rc, want_rc))
            if writes != want_writes:
                problems.append("{} write(s), want {}".format(writes, want_writes))
            if [w for w in host.writes if w != _FakeHost.RSC_PATH]:
                problems.append("wrote to {}, want the narrow path only".format(
                    host.writes))
            if check is not None:
                check(problems, host, capture, staged, sink.getvalue())
            return problems, "rc {}, {} write(s)".format(rc, writes)
        return drive

    def _unchanged(problems, host, capture):
        if host.pairs() != _keyed([(c["context"], c["app_id"])
                                   for c in capture["checks"]]):
            problems.append("the host's checks moved, and nothing was to be written")

    def _refused(problems, host, capture, staged, text):
        _unchanged(problems, host, capture)
        if staged["rsc-RESTORE.json"] != compose_restore(capture):
            problems.append("a refused run left no rsc-RESTORE.json composed from its "
                            "capture, so --restore could not vouch for the directory")
        if staged["rsc-PATCH.json"] is not None:
            problems.append("a refused run composed rsc-PATCH.json")

    def _refused_saying(*words):
        def check(problems, host, capture, staged, text):
            _refused(problems, host, capture, staged, text)
            for word in words:
                if word not in text:
                    problems.append("the output does not say {!r}".format(word))
        return check

    def _hand_path_names(*named):
        def check(problems, host, capture, staged, text):
            lines = [ln for ln in text.splitlines() if ln.startswith("HAND PATH")]
            if not lines:
                problems.append("no HAND PATH line: the refusal leaves the operator no "
                                "way to make the removal by hand")
                return
            for want in named + ("required-contexts list", "read protection back"):
                if not [ln for ln in lines if want in ln]:
                    problems.append("the HAND PATH line does not say {!r}".format(want))
        return check

    def _staged(problems, host, capture, staged, text):
        _unchanged(problems, host, capture)
        patch = staged["rsc-PATCH.json"]
        if not isinstance(patch, dict) or \
                _restore_key(patch) != (False, _keyed(_live(last))):
            problems.append("rsc-PATCH.json is not the live entries as read less "
                            "{}".format(last))
        if staged["rsc-RESTORE.json"] != compose_restore(capture):
            problems.append("rsc-RESTORE.json is not compose_restore of the capture")

    def _deregistered(want_pairs, strict=None, says=(), never_says=()):
        def check(problems, host, capture, staged, text):
            if host.pairs() != _keyed(want_pairs):
                problems.append("the host's checks are not the live entries as read "
                                "less the contexts named, each app_id as captured")
            if strict is not None and \
                    host.state["required_status_checks"]["strict"] is not strict:
                problems.append("strict was not kept as read")
            if staged["rsc-RESTORE.json"] != compose_restore(capture):
                problems.append("rsc-RESTORE.json is not compose_restore of the capture")
            if not [ln for ln in text.splitlines() if ln.startswith("DEREGISTERED")]:
                problems.append("the output does not report the removal as made")
            for word in says:
                if word not in text:
                    problems.append("the output does not say {!r}".format(word))
            for word in never_says:
                if word in text:
                    problems.append("the output says {!r}".format(word))
        return check

    def _unverified(*words):
        def check(problems, host, capture, staged, text):
            for word in words:
                if word not in text:
                    problems.append("the output does not say {!r}".format(word))
            if [ln for ln in text.splitlines() if ln.startswith("DEREGISTERED")]:
                problems.append("the output reports the removal as made")
        return check

    def _null_pin_reported(problems, host, capture, staged, text):
        _unverified("DEREGISTRATION NOT VERIFIED -- the read-back differs",
                    unpinned)(problems, host, capture, staged, text)
        if "SCOPE VIOLATION" in text:
            problems.append("it reached the scope check, so the read-back's equality "
                            "limb did not stop it")
        if "POST" not in text:
            problems.append("the POST .../contexts fallback is not printed")

    def _read_back_alone(problems, host, capture, staged, text):
        _unverified("DEREGISTRATION NOT VERIFIED")(problems, host, capture, staged,
                                                   text)
        ok, found, _notes = deregistration_scope(_protection_full(_live()),
                                                 host.state, [last])
        if not ok:
            problems.append("the full object fails the scope check too ({}), so this "
                            "arm does not isolate the read-back".format(
                                "; ".join(found)))

    def n16():
        deregister = globals().get("run_deregister")
        if deregister is None:
            return ["absent -- run_deregister is not defined"], ""
        problems, seen = [], []
        for encoding in ("ascii", "latin-1"):
            host = _FakeHost(with_null)
            raw = io.BytesIO()
            sink = io.TextIOWrapper(raw, encoding=encoding, errors="strict",
                                    write_through=True)
            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                try:
                    rc = deregister(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                    staging=tmp, names=[last], confirm=True,
                                    fetch=host.fetch, write=host.write, stream=sink,
                                    run_self_test=False)
                except Exception as exc:           # noqa: BLE001 - a raise is graded
                    problems.append("{} stream: raised {} after {} write(s)".format(
                        encoding, type(exc).__name__, len(host.writes)))
                    continue
            text = raw.getvalue().decode(encoding)
            seen.append("{} stream rc {}, {} write(s)".format(encoding, rc,
                                                              len(host.writes)))
            if rc != 0 or len(host.writes) != 1:
                problems.append("{} stream: rc {}, {} write(s), want rc 0 and 1".format(
                    encoding, rc, len(host.writes)))
            for want in ("still declared in CONTEXT_ORDER", "DEREGISTERED"):
                if want not in text:
                    problems.append("{} stream: the output does not say {!r}".format(
                        encoding, want))
        return problems, "; ".join(seen)

    def n17():
        deregister = globals().get("run_deregister")
        if deregister is None:
            return ["absent -- run_deregister is not defined"], ""
        problems, seen = [], []
        for label, verdict, confirm, want_rc in (
                ("the stub fails", 1, True, 5),
                ("control, the stub passes", 0, False, 6)):
            host, sink = _FakeHost(_live()), io.StringIO()
            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                rc = deregister(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                staging=tmp, names=[last], confirm=confirm,
                                fetch=host.fetch, write=host.write, stream=sink,
                                run_self_test=lambda stream, v=verdict: v)
            text = sink.getvalue()
            seen.append("{}: rc {}, {} fetch(es)".format(label, rc, len(host.fetches)))
            if rc != want_rc or host.writes:
                problems.append("{}: rc {}, {} write(s), want rc {} and 0".format(
                    label, rc, len(host.writes), want_rc))
            if verdict:
                if host.fetches:
                    problems.append("{}: the host was read before the gate "
                                    "refused".format(label))
                if "ABORT: the self-test did not pass" not in text:
                    problems.append("{}: the output does not say the self-test did "
                                    "not pass".format(label))
                _hand_path_names(last)(problems, host, None, None, text)
            elif not host.fetches:
                problems.append("{}: nothing was captured, so the gate never read the "
                                "stub's verdict".format(label))
        return problems, "; ".join(seen)

    def n18():
        calls = []

        def _stub_run(*args, **kwargs):
            argv = args[0] if args else kwargs.get("args", [])
            calls.append(argv)
            return subprocess.CompletedProcess(argv, 1, stdout="", stderr="stubbed")

        def _stub_popen(*args, **kwargs):
            calls.append(args[0] if args else kwargs.get("args"))
            raise OSError("the self-test's transport stub refuses Popen")

        problems, seen = [], []
        real_run, real_popen, real_stdout = subprocess.run, subprocess.Popen, sys.stdout
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            absent = os.path.join(tmp, "absent")
            cases = (("staging directory absent",
                      ["--deregister", "--context", last, "--staging", absent,
                       "--repo", _FakeHost.REPO], True),
                     ("repository unresolved",
                      ["--deregister", "--context", last, "--staging", tmp], True),
                     ("control, --restore with the staging directory absent",
                      ["--restore", "--staging", absent, "--repo", _FakeHost.REPO],
                      False))
            for label, argv, wants_hand_path in cases:
                sink = io.StringIO()
                try:
                    subprocess.run, subprocess.Popen = _stub_run, _stub_popen
                    sys.stdout = sink
                    try:
                        rc = main(argv)
                    except SystemExit as exc:
                        rc = "SystemExit {}".format(exc.code)
                finally:
                    subprocess.run, subprocess.Popen = real_run, real_popen
                    sys.stdout = real_stdout
                text = sink.getvalue()
                seen.append("{}: rc {}".format(label, rc))
                if rc != 3:
                    problems.append("{}: rc {}, want 3".format(label, rc))
                hand = [ln for ln in text.splitlines() if ln.startswith("HAND PATH")]
                if wants_hand_path:
                    _hand_path_names(last)(problems, None, None, None, text)
                elif hand:
                    problems.append("{}: printed a HAND PATH line, which is "
                                    "--deregister's alone".format(label))
        gh_calls = [c for c in calls if c and c[0] == "gh"]
        if gh_calls:
            problems.append("main() reached gh: {}".format(gh_calls))
        return problems, "; ".join(seen) + "; {} stubbed call(s), none to gh".format(
            len(calls))

    return [
        ("N0", "the declaration is live with strict true, and its last context is "
               "named: one write, to the narrow path, the host then holding the "
               "declaration less that context with every other app_id and strict as "
               "captured, and rsc-RESTORE.json composed from the capture",
         _arm(_live(), [last], 0, 1, strict=True,
              check=_deregistered(_live(last), strict=True))),
        ("N0b", "the context named is the one that sorts first, so the removal "
                "shifts every later index: removed, and the keyed scope check "
                "passes it",
         _arm(_live(), [first_sorted], 0, 1,
              check=_deregistered(_live(first_sorted)))),
        ("N0c", "a live entry is unpinned and another is named: the unpinned entry "
                "carried as read, still null on the host, and no NOT PINNED text",
         _arm(with_null, [last], 0, 1,
              check=_deregistered([p for p in with_null if p[0] != last],
                                  never_says=("NOT PINNED",)))),
        ("N0d", "the live set holds the declaration and a retired context, which is "
                "named: removed, the host then holding the declaration, and the "
                "output saying the context is not declared",
         _arm(_live() + [(old, APP_ID)], [old], 0, 1,
              check=_deregistered(_live(),
                                  says=("not declared in CONTEXT_ORDER",)))),
        ("N0e", "a declared context is named: removed, and the output says it is "
                "still declared, the first step of a rollback",
         _arm(_live(), [last], 0, 1,
              check=_deregistered(_live(last),
                                  says=("still declared in CONTEXT_ORDER",)))),
        ("N1", "a context the live set does not carry is named: refused, nothing "
               "written, the output naming it, no rsc-PATCH.json, and rsc-RESTORE.json "
               "composed from the capture",
         _arm(_live(), [never], 4, 0,
              check=_refused_saying("named, not live", never))),
        ("N2", "a live context and one the live set does not carry are named "
               "together: refused, nothing written, the live one not removed",
         _arm(_live(), [last, never], 4, 0,
              check=_refused_saying("named, not live", never))),
        ("N3", "a live context is named twice: refused, nothing written",
         _arm(_live(), [last, last], 4, 0,
              check=_refused_saying("named more than once"))),
        ("N4", "the live set lists a context twice: refused, nothing written",
         _arm(_live() + [(first_sorted, APP_ID)], [last], 4, 0,
              check=_refused_saying("listed more than once"))),
        ("N5", "every live context is named: refused, nothing written, since the "
               "removal would leave the branch requiring no check",
         _arm(_live(), list(CONTEXT_ORDER), 4, 0,
              check=_refused_saying("every live context"))),
        ("N6", "no --confirm-write: nothing written, rsc-PATCH.json the live entries "
               "as read less the context named, and rsc-RESTORE.json staged",
         _arm(_live(), [last], 6, 0, confirm=False, check=_staged)),
        ("N7", "the first capture fails at the transport layer: refused at exit 3, "
               "nothing written, and the output prints the hand path for the context "
               "named",
         _arm(_live(), [last], 3, 0, fetch=_transport_down,
              check=_hand_path_names(last))),
        ("N8", "the host rejects the write: exit 7, and the removal is never "
               "reported as made",
         _arm(_live(), [last], 7, 1, reject_write=True,
              check=_unverified("WRITE FAILED"))),
        ("N9", "the host moves a sibling setting during the write: the scope check "
               "fails it",
         _arm(_live(), [last], 1, 1, mutate=_sibling_moved,
              check=_unverified("SCOPE VIOLATION"))),
        ("N10", "the host drops a second context during the write: the read-back "
                "differs from the payload, and the removal is never reported as made",
         _arm(_live(), [last], 1, 1, mutate=_context_dropped,
              check=_unverified("DEREGISTRATION NOT VERIFIED"))),
        ("N11", "the host pins a carried null on the write: the read-back differs from "
                "the payload and that limb reports it, exit 1, naming the entry and "
                "printing the fallback, before any scope check",
         _arm(with_null, [last], 1, 1, mutate=_null_pinned, check=_null_pin_reported)),
        ("N12", "the read-back control: after the write the narrow path answers with "
                "the capture, the context still listed, while the full object shows it "
                "gone and passes the keyed scope check, so only the read-back can fail "
                "the run: exit 1, never reported as made",
         _arm(_live(), [last], 1, 1, check=_read_back_alone,
              bind_fetch=_after_write(_FakeHost.RSC_PATH,
                                      (True, json.dumps(_FakeHost(_live()).sub()), "")))),
        ("N13", "the read-back fails at the transport layer: exit 7, and the removal "
                "is never reported as made",
         _arm(_live(), [last], 7, 1, check=_unverified("READ-BACK FAILED"),
              bind_fetch=_after_write(_FakeHost.RSC_PATH, (False, "", "HTTP 502")))),
        ("N14", "the read-back does not parse: exit 7, and the removal is never "
                "reported as made",
         _arm(_live(), [last], 7, 1, check=_unverified("READ-BACK FAILED"),
              bind_fetch=_after_write(_FakeHost.RSC_PATH,
                                      (True, "not json at all", "")))),
        ("N14b", "the read-back carries no checks array: exit 7, and the removal is "
                 "never reported as made",
         _arm(_live(), [last], 7, 1, check=_unverified("READ-BACK FAILED"),
              bind_fetch=_after_write(_FakeHost.RSC_PATH, (True, "{}", "")))),
        ("N15", "the post-change capture fails: exit 1, and the removal is never "
                "reported as made",
         _arm(_live(), [last], 1, 1, check=_unverified("post-capture unavailable"),
              bind_fetch=_after_write(_FakeHost.PROT_PATH, (False, "", "HTTP 500")))),
        ("N16", "N0c's state, written to an ASCII stream and to a Latin-1 stream, "
                "neither of which encodes the em dash in the still-declared note: exit "
                "0 after the one write, nothing raised, and the output still reports "
                "the removal", n16),
        ("N17", "the self-test does not pass: exit 5 before the host is read, nothing "
                "written, and the output prints the hand path for the context named; "
                "a stub that passes is the control, the capture then running", n17),
        ("N18", "main() under --deregister with the staging directory absent, and with "
                "no repository it can resolve: each exits 3 printing the hand path, "
                "nothing reaching gh; --restore with that directory absent is the "
                "control, printing none", n18),
    ]


def scope_arms():
    """registration_scope and deregistration_scope as a unit, over full protection
    objects built the way _FakeHost holds them.

    Each arm is (id, label, drive), graded as register_arms grades its own. The
    check is looked up by name, so where it does not exist every arm grades it
    absent rather than raising, except K-ctl, which drives scope_diff and is the
    control: it shows why the keyed check exists, since an insertion read as
    indexed leaves differs at more leaves than --apply could expect even were it
    to pin every entry, two for each. K0 to Kx grade the registration's
    direction through registration_scope, and K11 to K18 the removal's through
    deregistration_scope.
    """
    last = CONTEXT_ORDER[-1]
    first_sorted = min(CONTEXT_ORDER)
    unpinned = "Personal-data gate"
    extra = "Extra check (never declared)"

    def _live(*missing):
        return [(c, APP_ID) for c in CONTEXT_ORDER if c not in missing]

    pre = _protection_full(_live(last))
    post = _protection_full(_live(last) + [(last, APP_ID)])
    pre_first = _protection_full(_live(first_sorted))
    post_first = _protection_full(_live(first_sorted) + [(first_sorted, APP_ID)])

    def _edited(obj, edit):
        copy = json.loads(json.dumps(obj))
        edit(copy)
        return copy

    def _graded(pre_obj, post_obj, names, want_ok, want_note=False,
                check="registration_scope"):
        def drive():
            scope = globals().get(check)
            if scope is None:
                return ["absent -- {} is not defined".format(check)], ""
            ok, found, notes = scope(pre_obj, post_obj, list(names))
            problems = []
            if bool(ok) != want_ok:
                problems.append("graded ok={}, want ok={} ({})".format(
                    bool(ok), want_ok, "; ".join(found) or "no problem named"))
            if not want_ok and not found:
                problems.append("it failed and named no problem")
            if want_ok and found:
                problems.append("it passed and named problems {}".format(found))
            if want_note and not any("not graded" in n for n in notes):
                problems.append("contexts went ungraded and no note says so")
            return problems, "ok={}, {} problem(s), {} note(s)".format(
                bool(ok), len(found), len(notes))
        return drive

    def _both(*limbs):
        def drive():
            problems, summaries = [], []
            for limb in limbs:
                found, summary = limb()
                problems += found
                summaries.append(summary)
            return problems, "; ".join(summaries)
        return drive

    def k_ctl():
        diff = scope_diff(pre_first, post_first)
        ceiling = 2 * len(pre_first["required_status_checks"]["checks"])
        problems = []
        if len(diff) <= ceiling:
            problems.append("scope_diff reads {} differing leaves over an insertion "
                            "that shifts every index, want more than {}, two for each "
                            "captured entry".format(len(diff), ceiling))
        return problems, "scope_diff reads {} differing leaves, against {} were " \
                         "--apply to pin every entry".format(len(diff), ceiling)

    def _drop_contexts(obj):
        del obj["required_status_checks"]["contexts"]

    no_contexts_pre = _edited(pre, _drop_contexts)
    no_contexts_post = _edited(post, _drop_contexts)

    # The removal's direction: the declaration, live and pinned, less one context.
    full = _protection_full(_live())
    less_last = _protection_full(_live(last))

    def _removal(post_obj, want_ok, names=(last,)):
        return _graded(full, post_obj, list(names), want_ok,
                       check="deregistration_scope")

    return [
        ("K0", "a correct registration of the last context: passes",
         _graded(pre, post, [last], True)),
        ("K1", "an insertion of the context that sorts first, shifting every later "
               "index: passes, keyed by name", _graded(pre_first, post_first,
                                                       [first_sorted], True)),
        ("K-ctl", "scope_diff over K1's pair reads more leaves than --apply could "
                  "expect even pinning every entry, two for each, which is why the "
                  "keyed check exists", k_ctl),
        ("K2", "a context beside the one named is added: fails",
         _graded(pre, _protection_full(_live(last) + [(last, APP_ID),
                                                      ("Extra check (never declared)",
                                                       APP_ID)]), [last], False)),
        ("K3", "an existing context is removed: fails",
         _graded(pre, _protection_full(_live(last, CONTEXT_ORDER[0])
                                       + [(last, APP_ID)]), [last], False)),
        ("K4", "an existing entry's app_id changes, an unpinned entry pinned in "
               "passing: fails",
         _graded(_protection_full([(c, None if c == unpinned else APP_ID)
                                   for c in CONTEXT_ORDER if c != last]),
                 post, [last], False)),
        ("K5", "contexts diverges from checks, the name added to checks only: fails",
         _graded(pre, _edited(post, lambda o: o["required_status_checks"].__setitem__(
             "contexts", list(pre["required_status_checks"]["contexts"]))),
                 [last], False)),
        ("K6", "a sibling protection setting moves: fails",
         _graded(pre, _edited(post, lambda o: o["enforce_admins"].__setitem__(
             "enabled", True)), [last], False)),
        ("K7", "the context added is pinned to another app: fails",
         _graded(pre, _protection_full(_live(last) + [(last, 99999)]), [last],
                 False)),
        ("K8", "contexts absent before and after is not graded, and a note says so; "
               "absent after only, it fails",
         _both(_graded(no_contexts_pre, no_contexts_post, [last], True, want_note=True),
               _graded(pre, no_contexts_post, [last], False))),
        ("K9", "a context is listed twice after the write: fails",
         _graded(pre, _protection_full(_live(last) + [(last, APP_ID),
                                                      (CONTEXT_ORDER[0], APP_ID)]),
                 [last], False)),
        ("K10", "a correct write graded against a context named twice: fails, on the "
                "naming alone", _graded(pre, post, [last, last], False)),
        ("Kc", "contexts absent before and after, so checks alone is graded: a context "
               "beside the one named added, an existing one removed, and the one named "
               "listed twice each fail",
         _both(_graded(no_contexts_pre,
                       _edited(_protection_full(_live(last) + [(last, APP_ID),
                                                               (extra, APP_ID)]),
                               _drop_contexts), [last], False),
               _graded(no_contexts_pre,
                       _edited(_protection_full(_live(last, CONTEXT_ORDER[0])
                                                + [(last, APP_ID)]),
                               _drop_contexts), [last], False),
               _graded(no_contexts_pre,
                       _edited(_protection_full(_live(last) + [(last, APP_ID),
                                                               (last, APP_ID)]),
                               _drop_contexts), [last], False))),
        ("Kx", "checks correct and contexts wrong: contexts drops an existing name, or "
               "lists one twice, and each fails",
         _both(_graded(pre, _edited(post, lambda o: o["required_status_checks"]
                                    ["contexts"].remove(CONTEXT_ORDER[0])),
                       [last], False),
               _graded(pre, _edited(post, lambda o: o["required_status_checks"]
                                    ["contexts"].append(CONTEXT_ORDER[0])),
                       [last], False))),
        ("K11", "a correct removal of the last context: passes",
         _removal(less_last, True)),
        ("K12", "a context beside the one named is removed: fails",
         _removal(_protection_full(_live(last, CONTEXT_ORDER[0])), False)),
        ("K13", "a context is added beside the removal: fails",
         _removal(_protection_full(_live(last) + [(extra, APP_ID)]), False)),
        ("K14", "a surviving entry's app_id changes beside the removal: fails",
         _removal(_protection_full([(c, 99999 if c == CONTEXT_ORDER[0] else APP_ID)
                                    for c in CONTEXT_ORDER if c != last]), False)),
        ("K15", "contexts still lists the context removed from checks: fails",
         _removal(_edited(less_last, lambda o: o["required_status_checks"]
                          ["contexts"].append(last)), False)),
        ("K16", "strict moves beside the removal: fails",
         _removal(_protection_full(_live(last), strict=True), False)),
        ("K17", "nothing is removed, the state after equal to the state before: fails",
         _removal(full, False)),
        ("K18", "contexts absent before and after, so checks alone grades the removal: "
                "a correct removal passes with the note, and a second context removed "
                "beside it, or nothing removed, each fail",
         _both(_graded(_edited(full, _drop_contexts), _edited(less_last, _drop_contexts),
                       [last], True, want_note=True, check="deregistration_scope"),
               _graded(_edited(full, _drop_contexts),
                       _edited(_protection_full(_live(last, CONTEXT_ORDER[0])),
                               _drop_contexts), [last], False,
                       check="deregistration_scope"),
               _graded(_edited(full, _drop_contexts), _edited(full, _drop_contexts),
                       [last], False, check="deregistration_scope"))),
    ]


def seam_arms():
    """register-then-restore, register-then-apply, deregister-then-restore and the
    rename walk: each mode's rollback and the next step its output names, on one
    stateful host.

    Each arm is (id, label, drive), graded as register_arms grades its own, and
    looks the mode up by name. The rollback is verified against the capture, never
    against CONTEXT_ORDER: a host returned to a capture taken before a
    registration fails --assert by design, and M0 requires that it does. M2 and
    M3 follow the step NOT PINNED prints, and M4 holds --apply's scope check to
    the app_id leaves of the entries it pins. M6 and M7 are the de-registration's
    rollback, and M8 is the rename walk CONTRIBUTING.md prescribes: the old
    context removed, then the new one registered, from separate directories.
    """
    last = CONTEXT_ORDER[-1]

    def _register(host, tmp, sink):
        return globals()["run_register"](
            repo=_FakeHost.REPO, branch=_FakeHost.BRANCH, staging=tmp, names=[last],
            confirm=True, fetch=host.fetch, write=host.write, stream=sink,
            run_self_test=False)

    def _deregister(host, tmp, sink, names):
        return globals()["run_deregister"](
            repo=_FakeHost.REPO, branch=_FakeHost.BRANCH, staging=tmp,
            names=list(names), confirm=True, fetch=host.fetch, write=host.write,
            stream=sink, run_self_test=False)

    def _restore(host, tmp, sink):
        return run_restore(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH, staging=tmp,
                           confirm=True, fetch=host.fetch, write=host.write,
                           stream=sink)

    def _at_capture(problems, host, capture):
        if host.pairs() != _keyed([(c["context"], c["app_id"])
                                   for c in capture["checks"]]):
            problems.append("the host's checks are not the capture's")
        if sorted(host.state["required_status_checks"]["contexts"]) != \
                sorted(capture["contexts"]):
            problems.append("the host's contexts are not the capture's")
        if [w for w in host.writes if w != _FakeHost.RSC_PATH]:
            problems.append("wrote to {}, want the narrow path only".format(host.writes))

    def m0():
        if globals().get("run_register") is None:
            return ["absent -- run_register is not defined"], ""
        host = _FakeHost([(c, APP_ID) for c in CONTEXT_ORDER if c != last])
        capture = host.sub()
        problems, sink = [], io.StringIO()
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            rc_reg = _register(host, tmp, sink)
            rc_res = _restore(host, tmp, sink)
        if (rc_reg, rc_res, len(host.writes)) != (0, 0, 2):
            problems.append("register rc {}, restore rc {}, {} write(s) -- want rc 0, "
                            "rc 0 and 2".format(rc_reg, rc_res, len(host.writes)))
        _at_capture(problems, host, capture)
        rc_assert, _failed, _lines = evaluate(json.dumps(host.sub()))
        if rc_assert != 1:
            problems.append("--assert on the restored host is rc {}, want 1: the "
                            "rollback is verified against the capture".format(rc_assert))
        return problems, "register rc {}, restore rc {}, {} write(s), --assert rc " \
                         "{}".format(rc_reg, rc_res, len(host.writes), rc_assert)

    def m1():
        if globals().get("run_register") is None:
            return ["absent -- run_register is not defined"], ""
        host = _FakeHost([(c, APP_ID) for c in CONTEXT_ORDER if c != last])
        capture = host.sub()
        problems, sink = [], io.StringIO()
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            rc_reg = _register(host, tmp, sink)
            writes_reg = len(host.writes)
            before = {}
            for name in ("rsc-PRE.json", "rsc-RESTORE.json"):
                with open(os.path.join(tmp, name), "rb") as fh:
                    before[name] = fh.read()
            rc_again = _register(host, tmp, sink)
            if rc_again != 3:
                problems.append("the second --register returned rc {}, want 3 -- it "
                                "must refuse a directory holding a different rollback "
                                "point".format(rc_again))
            if len(host.writes) != writes_reg:
                problems.append("the second --register wrote to the host")
            for name, blob in sorted(before.items()):
                with open(os.path.join(tmp, name), "rb") as fh:
                    if fh.read() != blob:
                        problems.append("the second --register overwrote " + name)
            rc_res = _restore(host, tmp, sink)
        if rc_reg != 0 or writes_reg != 1:
            problems.append("the first --register: rc {}, {} write(s), want rc 0 and "
                            "1".format(rc_reg, writes_reg))
        if rc_res != 0 or len(host.writes) != writes_reg + 1:
            problems.append("--restore: rc {}, {} write(s), want rc 0 and 1".format(
                rc_res, len(host.writes) - writes_reg))
        _at_capture(problems, host, capture)
        return problems, "register rc {}, second register rc {}, restore rc {}, {} " \
                         "write(s)".format(rc_reg, rc_again, rc_res, len(host.writes))

    def _apply(host, tmp):
        return run_apply(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH, staging=tmp,
                         confirm=True, fetch=host.fetch, write=host.write,
                         stream=io.StringIO(), run_self_test=False)

    def m2():
        if globals().get("run_register") is None:
            return ["absent -- run_register is not defined"], ""
        host = _FakeHost([(c, a) for c, a in _pre_pairs() if c != last])
        problems, sink = [], io.StringIO()
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp, \
                tempfile.TemporaryDirectory(prefix="prc-selftest-") as fresh:
            rc_reg = _register(host, tmp, sink)
            text = sink.getvalue()
            rc_same = _apply(host, tmp)
            writes_before = len(host.writes)
            rc_fresh = _apply(host, fresh)
        rc_assert, _failed, _lines = evaluate(json.dumps(host.sub()))
        if rc_reg != 1 or "NOT PINNED" not in text:
            problems.append("--register: rc {}, want 1 and NOT PINNED".format(rc_reg))
        if "fresh --staging" not in text:
            problems.append("the NOT PINNED output does not say that --apply runs from "
                            "a fresh --staging directory")
        if rc_same != 3:
            problems.append("--apply in the registration's own directory: rc {}, want "
                            "3, the refusal that makes a fresh directory the "
                            "step".format(rc_same))
        if rc_fresh != 0 or len(host.writes) != writes_before + 1 or rc_assert != 0:
            problems.append("--apply from a fresh --staging directory: rc {}, {} "
                            "write(s), --assert on the host rc {}, want 0, 1 and "
                            "0".format(rc_fresh, len(host.writes) - writes_before,
                                       rc_assert))
        return problems, "register rc {}, apply in its directory rc {}, apply fresh " \
                         "rc {}, --assert rc {}".format(rc_reg, rc_same, rc_fresh,
                                                        rc_assert)

    def m3():
        if globals().get("run_register") is None:
            return ["absent -- run_register is not defined"], ""
        carried = ("Personal-data gate", CONTEXT_ORDER[0])
        host = _FakeHost([(c, None if c in carried else APP_ID)
                          for c in CONTEXT_ORDER if c != last])
        problems, sink = [], io.StringIO()
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp, \
                tempfile.TemporaryDirectory(prefix="prc-selftest-") as fresh:
            rc_reg = _register(host, tmp, sink)
            apply_sink = io.StringIO()
            rc_apply = run_apply(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                 staging=fresh, confirm=True, fetch=host.fetch,
                                 write=host.write, stream=apply_sink,
                                 run_self_test=False)
        rc_assert, _failed, _lines = evaluate(json.dumps(host.sub()))
        if rc_reg != 1:
            problems.append("--register: rc {}, want 1, NOT PINNED".format(rc_reg))
        if rc_apply != 0:
            problems.append("--apply from a fresh --staging directory: rc {}, want 0{}"
                            .format(rc_apply,
                                    " -- it reported SCOPE VIOLATION after pinning both"
                                    if "SCOPE VIOLATION" in apply_sink.getvalue() else ""))
        if rc_assert != 0 or len(host.writes) != 2:
            problems.append("--assert on the host rc {} after {} write(s), want 0 after "
                            "2".format(rc_assert, len(host.writes)))
        return problems, "register rc {}, apply rc {}, --assert rc {}, {} " \
                         "write(s)".format(rc_reg, rc_apply, rc_assert, len(host.writes))

    def m4():
        def _sibling_moved(state):
            state["enforce_admins"]["enabled"] = True

        problems, seen = [], []
        for label, carried in (("one carried entry", ("Personal-data gate",)),
                               ("two carried entries",
                                ("Personal-data gate", CONTEXT_ORDER[0]))):
            host = _FakeHost([(c, None if c in carried else APP_ID)
                              for c in CONTEXT_ORDER], mutate=_sibling_moved)
            sink = io.StringIO()
            with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
                rc = run_apply(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                               staging=tmp, confirm=True, fetch=host.fetch,
                               write=host.write, stream=sink, run_self_test=False)
            seen.append("{} rc {}".format(label, rc))
            if rc != 1 or len(host.writes) != 1 or \
                    "SCOPE VIOLATION" not in sink.getvalue():
                problems.append("{}: rc {}, {} write(s), want rc 1 after 1 and SCOPE "
                                "VIOLATION".format(label, rc, len(host.writes)))
        return problems, "; ".join(seen)

    def m5():
        carried = ("Personal-data gate", CONTEXT_ORDER[0])
        moved = CONTEXT_ORDER[1]
        problems, seen = [], []

        host = _FakeHost([(c, None if c in carried else APP_ID) for c in CONTEXT_ORDER])

        def _two_views(path):
            if host.writes and path == _FakeHost.PROT_PATH:
                host.fetches.append(path)
                view = json.loads(json.dumps(host.state))
                for entry in view["required_status_checks"]["checks"]:
                    if entry["context"] in (CONTEXT_ORDER[0], moved):
                        entry["app_id"] = None
                return (True, json.dumps(view), "")
            return host.fetch(path)

        sink = io.StringIO()
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            rc = run_apply(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH, staging=tmp,
                           confirm=True, fetch=_two_views, write=host.write,
                           stream=sink, run_self_test=False)
        seen.append("another entry's app_id moved instead rc {}".format(rc))
        if rc != 1 or "SCOPE VIOLATION" not in sink.getvalue():
            problems.append("the full object moved {}'s app_id and left {}'s, the same "
                            "count of leaves: rc {}, want 1 and SCOPE VIOLATION".format(
                                moved, CONTEXT_ORDER[0], rc))

        host2 = _FakeHost([(c, {"id": APP_ID} if c == "Personal-data gate" else APP_ID)
                           for c in CONTEXT_ORDER])
        sink2 = io.StringIO()
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            try:
                rc2 = run_apply(repo=_FakeHost.REPO, branch=_FakeHost.BRANCH,
                                staging=tmp, confirm=True, fetch=host2.fetch,
                                write=host2.write, stream=sink2, run_self_test=False)
            except Exception as exc:               # noqa: BLE001 - a raise is graded
                problems.append("a captured app_id that is an object: raised {}".format(
                    type(exc).__name__))
                rc2 = None
        seen.append("an object app_id rc {}".format(rc2))
        if rc2 is not None and (rc2 != 1 or "SCOPE VIOLATION" not in sink2.getvalue()):
            problems.append("a captured app_id that is an object: rc {}, want 1 and "
                            "SCOPE VIOLATION".format(rc2))
        return problems, "; ".join(seen)

    def _live_names(host):
        return [c["context"] for c in host.state["required_status_checks"]["checks"]]

    def m6():
        if globals().get("run_deregister") is None:
            return ["absent -- run_deregister is not defined"], ""
        host = _FakeHost([(c, APP_ID) for c in CONTEXT_ORDER])
        capture = host.sub()
        problems, sink = [], io.StringIO()
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            rc_der = _deregister(host, tmp, sink, [last])
            gone = last not in _live_names(host)
            rc_res = _restore(host, tmp, sink)
        if (rc_der, rc_res, len(host.writes)) != (0, 0, 2):
            problems.append("deregister rc {}, restore rc {}, {} write(s) -- want rc 0, "
                            "rc 0 and 2".format(rc_der, rc_res, len(host.writes)))
        if not gone:
            problems.append("{} was still on the host after --deregister".format(last))
        if "--restore --staging" not in sink.getvalue():
            problems.append("the output does not name --restore as the way back")
        _at_capture(problems, host, capture)
        return problems, "deregister rc {}, restore rc {}, {} write(s)".format(
            rc_der, rc_res, len(host.writes))

    def m7():
        if globals().get("run_deregister") is None:
            return ["absent -- run_deregister is not defined"], ""
        second = CONTEXT_ORDER[-2]
        host = _FakeHost([(c, APP_ID) for c in CONTEXT_ORDER])
        capture = host.sub()
        problems, sink, again = [], io.StringIO(), io.StringIO()
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            rc_der = _deregister(host, tmp, sink, [last])
            writes_der = len(host.writes)
            before = {}
            for name in ("rsc-PRE.json", "rsc-RESTORE.json"):
                with open(os.path.join(tmp, name), "rb") as fh:
                    before[name] = fh.read()
            rc_again = _deregister(host, tmp, again, [second])
            if rc_again != 3:
                problems.append("the second --deregister returned rc {}, want 3 -- it "
                                "must refuse a directory holding a different rollback "
                                "point".format(rc_again))
            if len(host.writes) != writes_der:
                problems.append("the second --deregister wrote to the host")
            for name, blob in sorted(before.items()):
                with open(os.path.join(tmp, name), "rb") as fh:
                    if fh.read() != blob:
                        problems.append("the second --deregister overwrote " + name)
            hand = [ln for ln in again.getvalue().splitlines()
                    if ln.startswith("HAND PATH") and second in ln]
            if not hand:
                problems.append("the second --deregister's refusal at exit 3 prints no "
                                "hand path for {}".format(second))
            rc_res = _restore(host, tmp, sink)
        if rc_der != 0 or writes_der != 1:
            problems.append("the first --deregister: rc {}, {} write(s), want rc 0 and "
                            "1".format(rc_der, writes_der))
        if rc_res != 0 or len(host.writes) != writes_der + 1:
            problems.append("--restore: rc {}, {} write(s), want rc 0 and 1".format(
                rc_res, len(host.writes) - writes_der))
        _at_capture(problems, host, capture)
        return problems, "deregister rc {}, second deregister rc {}, restore rc {}, " \
                         "{} write(s)".format(rc_der, rc_again, rc_res, len(host.writes))

    def m8():
        for fn in ("run_deregister", "run_register"):
            if globals().get(fn) is None:
                return ["absent -- {} is not defined".format(fn)], ""
        old = "Retired check (no longer declared)"
        walk = [(c, APP_ID) for c in CONTEXT_ORDER if c != last] + [(old, APP_ID)]
        problems = []
        # The order is the walk's: --register first, on the same state, refuses.
        first = _FakeHost(walk)
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp:
            rc_first = _register(first, tmp, io.StringIO())
        if rc_first != 4 or first.writes:
            problems.append("control: --register before the old context is removed "
                            "returned rc {} after {} write(s), want rc 4 and 0 -- the "
                            "walk's order is not what makes it pass".format(
                                rc_first, len(first.writes)))
        host = _FakeHost(walk)
        with tempfile.TemporaryDirectory(prefix="prc-selftest-") as tmp, \
                tempfile.TemporaryDirectory(prefix="prc-selftest-") as fresh:
            rc_der = _deregister(host, tmp, io.StringIO(), [old])
            rc_reg = _register(host, fresh, io.StringIO())
        rc_assert, _failed, _lines = evaluate(json.dumps(host.sub()))
        if rc_der != 0 or rc_reg != 0:
            problems.append("--deregister of the old context rc {}, then --register of "
                            "the new one from a fresh directory rc {}, want 0 and "
                            "0".format(rc_der, rc_reg))
        if rc_assert != 0:
            problems.append("--assert on the host after the walk is rc {}, want 0: the "
                            "declaration live and pinned".format(rc_assert))
        if len(host.writes) != 2 or [w for w in host.writes if w != _FakeHost.RSC_PATH]:
            problems.append("the walk wrote {}, want two writes to the narrow "
                            "path".format(host.writes))
        return problems, "register first rc {}; deregister rc {}, register rc {}, " \
                         "--assert rc {}, {} write(s)".format(
                             rc_first, rc_der, rc_reg, rc_assert, len(host.writes))

    return [
        ("M0", "register-then-restore on one stateful host: both exit 0, both "
               "writes narrow, the host returned to the capture in checks and "
               "contexts, and --assert on it then rc 1 by design", m0),
        ("M1", "register-then-restore with a second --register in between, in the "
               "same directory: the second refused at exit 3 with nothing written and "
               "the rollback point unchanged, and the restore returning the host to "
               "the first capture", m1),
        ("M2", "--register on a host lacking a context and holding an unpinned entry, "
               "then the step it prints: its NOT PINNED output says --apply runs from a "
               "fresh --staging directory, --apply in the registration's own directory "
               "refuses at exit 3, and from a fresh one it pins the entry and --assert "
               "holds on the host", m2),
        ("M3", "the walk with two carried entries not at APP_ID and the last context "
               "missing: --register adds the context and exits 1, NOT PINNED, and "
               "--apply from a fresh --staging directory then pins both, exits 0, and "
               "leaves --assert holding on the host", m3),
        ("M4", "--apply on a host that moves a sibling setting while it pins one "
               "carried entry, and again while it pins two: each a SCOPE VIOLATION, "
               "exit 1, the expected leaves being two for each entry pinned and "
               "nothing else", m4),
        ("M5", "--apply's scope check reads the capture's own entries: a full object "
               "that moves another entry's app_id in place of a carried one, at the "
               "same count of leaves, is a SCOPE VIOLATION, and so is a captured app_id "
               "that is an object, nothing raised", m5),
        ("M6", "deregister-then-restore on one stateful host holding the declaration: "
               "both exit 0, both writes narrow, the context gone after the first and "
               "the host returned to the capture in checks and contexts by the second, "
               "that context at its captured app_id", m6),
        ("M7", "deregister-then-restore with a second --deregister in between, in the "
               "same directory: the second refused at exit 3 with nothing written, the "
               "rollback point unchanged and the hand path printed, and the restore "
               "returning the host to the first capture", m7),
        ("M8", "the rename walk: on a host holding a retired context and lacking the "
               "declared one that replaces it, --deregister of the old context, then "
               "--register of the new from a fresh directory, each exit 0, and the host "
               "then passing --assert; --register first, on the same state, refuses at "
               "exit 4", m8),
    ]


def _synth_workflow(jobs, indent=2, lead=()):
    """Render a minimal workflow file. `jobs` is [(key, name|None, posture|None)].

    `indent` is the indentation of the `jobs:` block's children -- two by
    convention here, and four in the arm that asserts the census reads the
    file's own indentation instead of assuming one. `lead` is raw comment lines
    emitted verbatim directly above the first job key, so an arm can model a
    comment block whose marker is not the block's first line, one whose marker
    sits at an indentation that is not the job's, or -- where `lead` carries a
    marker and `posture` is set too -- one carrying two contradictory markers.

    `key` is interpolated VERBATIM, so an arm models a quoted job key by passing
    the quotes inside the key string. Nothing here needs to know about quoting.
    """
    pad, prop, item = " " * indent, " " * (indent * 2), " " * (indent * 3)
    out = ["name: Synthetic", "", "on:", "  pull_request:", "", "jobs:"]
    out.extend(lead)
    for key, name, posture in jobs:
        if posture is not None:
            out.append("{}# gate-efficacy: posture={}".format(pad, posture))
        out.append("{}{}:".format(pad, key))
        if name is not None:
            out.append("{}name: {}".format(prop, name))
        out.extend(["{}runs-on: ubuntu-latest".format(prop),
                    "{}steps:".format(prop),
                    "{}- run: 'true'".format(item), ""])
    return "\n".join(out) + "\n"


def _synth_unreadable_key(key_lines, beside=False):
    """A workflow whose one job is written with the key presentation in `key_lines`.

    `key_lines` is emitted VERBATIM in place of the job key line, so an arm
    models a presentation by passing the presentation and nothing here needs to
    know how any of them is spelled.

    The job's real answer -- `posture=required` -- sits above its key, where a
    contributor writes it. A SECOND marker, `posture=advisory`, sits directly
    above the job's own `steps:` line, at the property indentation. The parser
    reads the key as the job it names, and the second marker sits above no job
    key, so it binds nothing. It stays for the reader these arms were written
    against: the line reader missed each presentation and recorded a job off the
    `steps:` line instead, where that marker bound, so a missed key reached a
    POSTURE rather than reading UNDECLARED.

    `beside` puts a plainly written job ahead of the one under test, so the file
    holds a job every reader reads. Under the line reader each presentation sat
    at exit 0 in that position until its file-level refusal grew a second limb.
    """
    lead = ("" if not beside else
            "  # gate-efficacy: posture=advisory\n"
            "  readable:\n"
            "    name: Readable job\n"
            "    runs-on: ubuntu-latest\n"
            "    steps:\n"
            "      - run: 'true'\n")
    return ("name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
            + lead +
            "  # gate-efficacy: posture=required\n"
            + key_lines +
            "    runs-on: ubuntu-latest\n"
            "    # gate-efficacy: posture=advisory\n"
            "    steps:\n"
            "      - run: 'true'\n")


def _census_baseline():
    """A synthetic tree that is clean by construction: one job per declared
    context, all markered required, plus one job that is legitimately advisory.

    Synthetic ON PURPOSE. Arms built from the live `.github/workflows/` tree
    would change verdict whenever a workflow is added, so the self-test would
    stop being a property of this file and start being a property of the
    repository around it. The live tree is what `--census` grades; these arms
    grade `--census`.
    """
    files = {}
    for i, ctx in enumerate(CONTEXT_ORDER):
        files[".github/workflows/synth-{:02d}.yml".format(i)] = _synth_workflow(
            [("job{:02d}".format(i), ctx, "required")])
    files[".github/workflows/synth-advisory.yml"] = _synth_workflow(
        [("advisory-job", "Synthetic advisory job", "advisory")])
    return files


def census_arms():
    """Inputs the census must grade a stated way, in the `assertion_arms` shape.

    Each arm is (id, what it models, {relative path: content}, want_rc,
    want_codes[, want_refusal[, load]]). An arm wanting rc 2 names the refusal
    code it wants; X95 also carries the loader it runs under. The harness reads
    the optional elements by the tuple's length.
    X0 is the CONTROL: without an arm that reaches rc 0 over a non-empty
    population, every failing arm below is equally satisfied by a census that
    rejects everything.
    """
    base = _census_baseline()
    tenth = CONTEXT_ORDER[-1]

    unregistered = dict(base)
    unregistered[".github/workflows/synth-new.yml"] = _synth_workflow(
        [("new-suite", "New suite (test-new-suite.sh)", "required")])

    renamed = dict(base)
    renamed[".github/workflows/synth-{:02d}.yml".format(len(CONTEXT_ORDER) - 1)] = \
        _synth_workflow([("job{:02d}".format(len(CONTEXT_ORDER) - 1),
                          tenth + " RENAMED", "required")])

    unmarked_new = dict(base)
    unmarked_new[".github/workflows/synth-new.yml"] = _synth_workflow(
        [("new-suite", "New suite (test-new-suite.sh)", None)])

    advisory_new = dict(base)
    advisory_new[".github/workflows/synth-new.yml"] = _synth_workflow(
        [("new-suite", "New suite (test-new-suite.sh)", "advisory")])

    marker_stripped = dict(base)
    marker_stripped[".github/workflows/synth-{:02d}.yml".format(len(CONTEXT_ORDER) - 1)] = \
        _synth_workflow([("job{:02d}".format(len(CONTEXT_ORDER) - 1), tenth, None)])

    bad_value = dict(base)
    bad_value[".github/workflows/synth-new.yml"] = _synth_workflow(
        [("new-suite", "New suite (test-new-suite.sh)", "REQUIRED")])

    keyed = dict(base)
    keyed[".github/workflows/synth-new.yml"] = _synth_workflow(
        [("new-suite", None, "required")])

    # X9-X11 model a job indented four spaces, a job under a comment block that
    # only documents the marker grammar, and a marker at column zero. The parser
    # reads each job where it sits, and the marker binding gives the second and
    # the third no posture.
    indent4 = dict(base)
    indent4[".github/workflows/synth-indent4.yml"] = _synth_workflow(
        [("new-suite", "New suite (test-new-suite.sh)", "required")], indent=4)

    doc_leak = dict(base)
    doc_leak[".github/workflows/synth-doc-leak.yml"] = _synth_workflow(
        [("new-suite", "New suite (test-new-suite.sh)", None)],
        lead=["  # Declare each job's gate posture with a marker line. The grammar is:",
              "  # gate-efficacy: posture=advisory",
              "  # ...as the FIRST line of the comment block above the job key."])

    stray_col0 = dict(base)
    stray_col0[".github/workflows/synth-col0.yml"] = _synth_workflow(
        [("new-suite", "New suite (test-new-suite.sh)", None)],
        lead=["# gate-efficacy: posture=advisory"])

    # X12 models a comment block carrying two markers, the stale `advisory` on
    # top and the new `required` against the job key -- the order an edit
    # produces. The marker binding declines to choose, so the job declares no
    # posture.
    two_markers = dict(base)
    two_markers[".github/workflows/synth-two-markers.yml"] = _synth_workflow(
        [("new-suite", "New suite (test-new-suite.sh)", "required")],
        lead=["  # gate-efficacy: posture=advisory"])

    # X13-X19 model a quoted job key in each quoting character, a quoted key with
    # a marker above its own `steps:`, a quoted key whose `steps:` is a flow
    # sequence, a flow-style `jobs:`, a quoted `"jobs":` key, and a job key whose
    # properties are a flow mapping on its own line. The parser reads each job
    # under the key and the name the file gives it.
    quoted_key = dict(base)
    quoted_key[".github/workflows/synth-quoted.yml"] = _synth_workflow(
        [('"new-suite"', "New suite (test-new-suite.sh)", "required")])

    single_quoted = dict(base)
    single_quoted[".github/workflows/synth-squoted.yml"] = _synth_workflow(
        [("'new-suite'", "New suite (test-new-suite.sh)", "required")])

    phantom_marker = dict(base)
    phantom_marker[".github/workflows/synth-phantom.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        '  "new-suite":\n'
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    # gate-efficacy: posture=advisory\n"
        "    steps:\n"
        "      - run: 'true'\n")

    flow_steps = dict(base)
    flow_steps[".github/workflows/synth-flowsteps.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        '  "new-suite":\n'
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps: [{run: 'true'}]\n")

    flow_jobs = dict(base)
    flow_jobs[".github/workflows/synth-flowjobs.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\n"
        "jobs: {new-suite: {name: New suite (test-new-suite.sh), "
        "runs-on: ubuntu-latest, steps: [{run: 'true'}]}}\n")

    quoted_jobs = dict(base)
    quoted_jobs[".github/workflows/synth-quotedjobs.yml"] = _synth_workflow(
        [("new-suite", "New suite (test-new-suite.sh)", "required")]).replace(
            "\njobs:\n", '\n"jobs":\n')

    no_key = dict(base)
    no_key[".github/workflows/synth-nokey.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite: {name: New suite (test-new-suite.sh), "
        "runs-on: ubuntu-latest, steps: [{run: 'true'}]}\n")

    # X20-X25 model presentations of the one legal job ID `new-suite`, each alone
    # in its file and claiming required: the explicit-key form, escaped spellings,
    # and a space before the `:`. The parser reads each as the key `new-suite`,
    # whose name the declaration does not carry.
    unread_keys = (
        ("X20", "the YAML explicit-key form",
         "  ? new-suite\n  : name: New suite (test-new-suite.sh)\n"),
        ("X21", "a key spelled with a `\\u` escape",
         '  "new\\u002Dsuite":\n    name: New suite (test-new-suite.sh)\n'),
        ("X22", "a key spelled with a `\\x` escape",
         '  "new\\x2Dsuite":\n    name: New suite (test-new-suite.sh)\n'),
        ("X23", "a bare key carrying a space before its `:`",
         "  new-suite :\n    name: New suite (test-new-suite.sh)\n"),
        ("X24", "a double-quoted key carrying a space before its `:`",
         '  "new-suite" :\n    name: New suite (test-new-suite.sh)\n'),
        ("X25", "a single-quoted key carrying a space before its `:`",
         "  'new-suite' :\n    name: New suite (test-new-suite.sh)\n"),
    )
    unread_arms = []
    for aid, what, key_lines in unread_keys:
        tree = dict(base)
        tree[".github/workflows/synth-unread.yml"] = _synth_unreadable_key(key_lines)
        unread_arms.append((
            aid,
            "KEY PRESENTATION, read by the parser: {} -- alone in its file, the "
            "job claiming required. The line reader this replaced gave rc 2, "
            "having recorded a job off the `steps:` line instead; the parser "
            "reads the key as `new-suite`, a name the declaration does not "
            "carry, so the tree gets rc 1 UNREGISTERED".format(what),
            tree, 1, {"UNREGISTERED"}))

    # X26 models a key with a space before its `:`, claiming required, beside a
    # job the reader reads. The parser reads both jobs, the second as `new-suite`.
    residual = dict(base)
    residual[".github/workflows/synth-residual.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    name: Readable job\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite :\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X27-X31 model the other presentations of X20-X25 in X26's position, each
    # beside a job the reader reads. The parser reads both jobs in each file, the
    # second as `new-suite`.
    by_presentation = {aid: (what, key_lines) for aid, what, key_lines in unread_keys}
    beside_arms = []
    for aid, src in (("X27", "X20"), ("X28", "X21"), ("X29", "X22"),
                     ("X30", "X24"), ("X31", "X25")):
        what, key_lines = by_presentation[src]
        tree = dict(base)
        tree[".github/workflows/synth-beside.yml"] = _synth_unreadable_key(
            key_lines, beside=True)
        beside_arms.append((
            aid,
            "KEY PRESENTATION, read by the parser: {} -- beside a job the reader "
            "reads, the job claiming required. The line reader this replaced gave "
            "rc 2 on the unread key line; the parser reads both jobs, the second "
            "as `new-suite`, a name the declaration does not carry, so the tree "
            "gets rc 1 UNREGISTERED".format(what),
            tree, 1, {"UNREGISTERED"}))

    # X32 models an anchored job key (`key: &a`) beside a job the reader reads,
    # aliased by a third job so that actionlint accepts the file. The parser
    # reads all three jobs, and the alias reports the anchored job's context
    # with no marker of its own.
    anchored = dict(base)
    anchored[".github/workflows/synth-anchor.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    name: Readable job\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite: &a\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  clone: *a\n")

    # X33 models a key with a space before its `:` coming first, its `steps:` a
    # flow sequence, ahead of a readable job. The parser reads both jobs in order.
    flow_before = dict(base)
    flow_before[".github/workflows/synth-flowbefore.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite :\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps: [{run: 'true'}]\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    name: Readable job\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X34 models a readable job whose `name:` is a double-quoted scalar continued
    # at the job-key indentation, shaped like a marker and a `steps:` key, ahead
    # of a key with a space before its `:`. The parser reads the continuation as
    # part of the first job's name, and both jobs as jobs.
    scalar_phantom = dict(base)
    scalar_phantom[".github/workflows/synth-scalar.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        '    name: "Readable\n'
        "  # gate-efficacy: posture=advisory\n"
        "  steps:\n"
        '  job"\n'
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite :\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps: [{run: 'true'}]\n")

    # X36 models a double-quoted scalar continued at column zero inside the first
    # job, ahead of a second job claiming required under an undeclared name. The
    # parser reads the scalar to its close, and both jobs.
    truncated = dict(base)
    truncated[".github/workflows/synth-truncated.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        '    name: "Readable\n'
        'job"\n'
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X35 models two plainly written jobs in one file, the second claiming
    # required under an undeclared name. The parser reads both, and the finding
    # arrives at rc 1.
    two_readable = dict(base)
    two_readable[".github/workflows/synth-two.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    name: Readable job\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X37-X42 model a job property's value -- a double- or single-quoted scalar,
    # a flow sequence or a flow mapping -- continued onto a line at the job-key
    # indentation (X42: one column deeper), ahead of a job claiming required
    # under an undeclared name, or alone in its file (X41). The parser reads each
    # continuation as the rest of its value, and every job as a job.
    cont_double = dict(base)
    cont_double[".github/workflows/synth-cont-double.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        '    name: "Readable\n'
        '  job"\n'
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    cont_single = dict(base)
    cont_single[".github/workflows/synth-cont-single.yml"] = \
        cont_double[".github/workflows/synth-cont-double.yml"].replace(
            'name: "Readable', "name: 'Readable").replace('  job"', "  job'")

    cont_seq = dict(base)
    cont_seq[".github/workflows/synth-cont-seq.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    name: Readable job\n"
        "    runs-on: ubuntu-latest\n"
        "    steps: [\n"
        "  {run: 'true'}]\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    cont_map = dict(base)
    cont_map[".github/workflows/synth-cont-map.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    name: Readable job\n"
        "    runs-on: ubuntu-latest\n"
        "    env: {\n"
        "  A: 1}\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    cont_alone = dict(base)
    cont_alone[".github/workflows/synth-cont-alone.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    env: {\n"
        "  A: 1}\n"
        "    steps:\n"
        "      - run: 'true'\n")

    cont_deeper = dict(base)
    cont_deeper[".github/workflows/synth-cont-deeper.yml"] = \
        cont_double[".github/workflows/synth-cont-double.yml"].replace(
            '  job"', '   job"')

    # X43 models, in one file, a property's double-quoted scalar continued at the
    # job-key indentation, then a step `name:` whose plain continuation line
    # begins with `'`, then a key with a space before its `:` claiming required.
    # The parser reads the `'` as text, and both jobs.
    cont_and_unread = dict(base)
    cont_and_unread[".github/workflows/synth-cont-unread.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        '    name: "Readable\n'
        '  job"\n'
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - name: a step that keeps going\n"
        "          'til the very end\n"
        '        run: "true"\n'
        "  # gate-efficacy: posture=required\n"
        "  new-suite :\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        '      - run: "true"\n')

    # X44 models an `env:` flow mapping whose continuation line is shaped like a
    # key (`  A:`), ahead of a job claiming required under an undeclared name.
    # The parser reads `A` as a key inside the mapping, not as a job.
    cont_keyish = dict(base)
    cont_keyish[".github/workflows/synth-cont-keyish.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    name: Readable job\n"
        "    runs-on: ubuntu-latest\n"
        "    env: {\n"
        "  A:\n"
        "    1}\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X45-X46 model X36's tree with a single-quoted scalar, and with a `steps:`
    # flow sequence, closed at column zero. The parser reads each value to its
    # close, and both jobs.
    trunc_single = dict(base)
    trunc_single[".github/workflows/synth-trunc-single.yml"] = \
        truncated[".github/workflows/synth-truncated.yml"].replace(
            'name: "Readable', "name: 'Readable").replace('job"', "job'")

    trunc_seq = dict(base)
    trunc_seq[".github/workflows/synth-trunc-seq.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    name: Readable job\n"
        "    runs-on: ubuntu-latest\n"
        "    steps: [\n"
        "{run: 'true'}]\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X47 models a workflow file written in Latin-1, so it is not valid UTF-8 at
    # all. The census cannot decode it, and refuses it by name.
    not_utf8 = dict(base)
    not_utf8[".github/workflows/synth-latin1.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: Caf\u00e9 suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n").encode("latin-1")

    # X48-X63 model a job `name:` or a step `name:` wrapped as a plain scalar onto
    # a continuation line that begins with a quote or a flow bracket, then a
    # second job claiming required under an undeclared name, its key written
    # plainly or with a space before its `:`. The parser reads the character as
    # text, and both jobs.
    spans = (("'", "'til the very end", '"'),
             ('"', '"quoted phrase to come', "'"),
             ("[", "[see the note below", '"'),
             ("{", "{subject to change", '"'))
    span_arms = []
    for trigger, text, q in spans:
        run = "run: {0}true{0}".format(q)
        carriers = (
            ("a job `name:`",
             "    name: a build that keeps going\n"
             "      " + text + "\n"
             "    runs-on: ubuntu-latest\n"
             "    steps:\n"
             "      - " + run + "\n"),
            ("a step `name:`",
             "    name: Readable job\n"
             "    runs-on: ubuntu-latest\n"
             "    steps:\n"
             "      - name: a step that keeps going\n"
             "          " + text + "\n"
             "        " + run + "\n"))
        for carrier, props in carriers:
            for key_line, want_rc, want_codes, then in (
                    ("  new-suite:\n", 1, {"UNREGISTERED"},
                     "a job key this reader READS. The job is there and must "
                     "grade UNREGISTERED; a reader that spans it drops the job "
                     "with no record, no finding and no refusal"),
                    ("  new-suite :\n", 1, {"UNREGISTERED"}, None)):
                tree = dict(base)
                tree[".github/workflows/synth-span.yml"] = (
                    "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
                    "  # gate-efficacy: posture=advisory\n"
                    "  readable:\n" + props +
                    "  # gate-efficacy: posture=required\n" + key_line +
                    "    runs-on: ubuntu-latest\n"
                    "    steps:\n"
                    "      - " + run + "\n")
                if then is not None:
                    what = ("FAIL-OPEN DIRECTION: {} wrapped as a PLAIN scalar "
                            "whose continuation line begins with `{}`, then "
                            "{}".format(carrier, trigger, then))
                else:
                    what = ("SPAN, read by the parser: {} wrapped as a plain "
                            "scalar whose continuation line begins with `{}`, "
                            "then a key with a space before its `:`, claiming "
                            "required. The line reader this replaced gave rc 2; "
                            "the parser reads the `{}` as text and the key as "
                            "`new-suite`, a name the declaration does not carry, "
                            "so the tree gets rc 1 UNREGISTERED".format(
                                carrier, trigger, trigger))
                span_arms.append((
                    "X{}".format(48 + len(span_arms)),
                    what, tree, want_rc, want_codes))

    # X64-X65 model a job property's quoted scalar (X64) or open flow mapping
    # (X65) continued onto a key-shaped line one column shallower than the job
    # keys, ahead of a canonical `new-suite:` claiming required; X65 also anchors
    # its first job and aliases it from a third. The parser reads each
    # continuation as part of its value, and every job as a job.
    displaced = dict(base)
    displaced[".github/workflows/synth-displaced.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  lint :\n"
        '    name: "Lint\n'
        " # gate-efficacy: posture=advisory\n"
        " steps:\n"
        '    job"\n'
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    displaced_flow = dict(base)
    displaced_flow[".github/workflows/synth-displaced-flow.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  lint: &base\n"
        "    runs-on: ubuntu-latest\n"
        "    env: {\n"
        " # gate-efficacy: posture=advisory\n"
        " steps:\n"
        "      one}\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "  clone: *base\n")

    # X66-X67 model a quoted scalar (X66) or an open flow mapping (X67) continued
    # at exactly the job-key indentation as a marker-shaped line, a key-shaped
    # line and a `name:`-shaped line carrying the declaration's last context, in
    # a tree whose real job for that context is removed. The parser reads those
    # lines as part of the value, so no job claims that context.
    last = ".github/workflows/synth-{:02d}.yml".format(len(CONTEXT_ORDER) - 1)
    phantom_claim = dict(base)
    del phantom_claim[last]
    phantom_claim[".github/workflows/synth-phantom-claim.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        '    name: "Readable\n'
        "  # gate-efficacy: posture=required\n"
        "  claimed:\n"
        '    name: ' + tenth + '"\n'
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    phantom_claim_flow = dict(base)
    del phantom_claim_flow[last]
    phantom_claim_flow[".github/workflows/synth-phantom-claim-flow.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    name: Readable job\n"
        "    runs-on: ubuntu-latest\n"
        "    env: {\n"
        "  # gate-efficacy: posture=required\n"
        "  claimed:\n"
        "    name:" + tenth + "\n"
        "    }\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X68-X69 model a plain scalar inside a flow sequence continued onto a line
    # beginning with `'` (X68), and a job `name:` wrapped over three lines with
    # the `'` on the third (X69), each ahead of a job claiming required under an
    # undeclared name. The parser reads the `'` as text, and both jobs.
    span_flow = dict(base)
    span_flow[".github/workflows/synth-span-flow.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    runs-on: ubuntu-latest\n"
        "    steps: [{name: a step that keeps going\n"
        "        'til the very end, run: \"true\"}]\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        '      - run: "true"\n')

    span_wrap = dict(base)
    span_wrap[".github/workflows/synth-span-wrap.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  readable:\n"
        "    name: a build that keeps going\n"
        "      and going and going\n"
        "      'til the very end\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        '      - run: "true"\n'
        "  # gate-efficacy: posture=required\n"
        "  new-suite :\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        '      - run: "true"\n')

    # X70-X71 model a job claiming required whose name begins with the
    # declaration's last context: a plain `name:` continued onto a deeper line
    # (X70), and another property's quoted value continued onto a `name:`-shaped
    # line ahead of the job's own `name:` (X71), in a tree whose real job for
    # that context is removed. The parser reads the whole name, which the
    # declaration does not carry.
    name_cont = dict(base)
    del name_cont[last]
    name_cont[".github/workflows/synth-name-cont.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        "  hygiene-v2:\n"
        "    name: " + tenth + "\n"
        "      v2\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    name_in_value = dict(base)
    del name_in_value[last]
    name_in_value[".github/workflows/synth-name-in-value.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        "  hygiene-v2:\n"
        "    runs-on: ubuntu-latest\n"
        "    env:\n"
        '      NOTE: "renamed from the\n'
        "    name: " + tenth + '"\n'
        "    name: Hygiene v2\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X72 models a `jobs:` block that opens on a `!!map` tag alone on its line,
    # above a job claiming required under an undeclared name. The parser reads
    # the tag as the mapping's own, and the job beneath it.
    tag_head = dict(base)
    tag_head[".github/workflows/synth-tag-head.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "    !!map\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X73 (its tree, `second_jobs`, follows X76's) models a workflow whose own
    # `name:` is a double-quoted scalar continued at column zero and carrying a
    # `jobs:` line, ahead of the real `jobs:` block, whose job claims required
    # under an undeclared name. The parser reads the string as the workflow's
    # name, and the real block.
    # X74 models a property's double-quoted scalar continued at the job-key
    # indentation onto a line that begins with `#` and is shaped like a
    # `posture=required` marker, above a job carrying the declaration's last
    # context in a tree whose real job for that context is removed. The parser
    # reads that line as part of the scalar, so the job declares no posture.
    hash_cont = dict(base)
    del hash_cont[last]
    hash_cont[".github/workflows/synth-hash-cont.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  alpha:\n"
        "    name: An advisory probe\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n"
        "    env:\n"
        '      NOTE: "an open scalar\n'
        '  # gate-efficacy: posture=required "\n'
        "  hygiene-v2:\n"
        "    name: " + tenth + "\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X75 models jobs claiming required whose `name:` is the declaration's last
    # context wrapped in literal single quotes inside double quotes, at one layer
    # and at two, in a tree whose real job for that context is removed. The
    # parser keeps the inner quotes as part of each name, which the declaration
    # does not carry.
    name_quoted = dict(base)
    del name_quoted[last]
    name_quoted[".github/workflows/synth-name-quoted.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        "  hygiene-v2:\n"
        '    name: "\'' + tenth + '\'"\n'
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")
    name_quoted[".github/workflows/synth-name-quoted-2.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        "  hygiene-v3:\n"
        '    name: "\'\'' + tenth + '\'\'"\n'
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    # X76 models a job claiming required whose unquoted `name:` is the
    # declaration's last context followed by `U+00A0`, in a tree whose real job
    # for that context is removed. The parser keeps the character as part of the
    # name, which the declaration does not carry.
    name_ws = dict(base)
    del name_ws[last]
    name_ws[".github/workflows/synth-name-ws.yml"] = (
        "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        "  hygiene-v4:\n"
        "    name: " + tenth + " \n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    second_jobs = dict(base)
    second_jobs[".github/workflows/synth-second-jobs.yml"] = (
        'name: "Synthetic\n'
        "jobs:\n"
        "  # gate-efficacy: posture=advisory\n"
        "  phantom:\n"
        "    runs-on: ubuntu-latest\n"
        '"\n'
        "\non:\n  pull_request:\n\njobs:\n"
        "  # gate-efficacy: posture=required\n"
        "  new-suite:\n"
        "    name: New suite (test-new-suite.sh)\n"
        "    runs-on: ubuntu-latest\n"
        "    steps:\n"
        "      - run: 'true'\n")

    return [
        # id,  what it models,                                    files,        rc, codes
        ("X0", "the clean tree: every job declares, and the required set is "
               "set-equal to the declaration", base, 0, set()),
        ("X1", "a new suite that claims to bind and was never declared -- the "
               "AC3 defect itself", unregistered, 1, {"UNREGISTERED"}),
        ("X2", "a declared job renamed: TWO findings, because the remedies differ",
         renamed, 1, {"UNREGISTERED", "ABSENT"}),
        ("X3", "a new job that has not answered the question", unmarked_new, 1,
         {"UNDECLARED"}),
        ("X4", "SPECIFICITY: a new suite that declares itself advisory is "
               "legitimately unregistered", advisory_new, 0, set()),
        ("X5", "a declared job whose marker was deleted -- unanswered AND missing "
               "from the claimed set", marker_stripped, 1, {"UNDECLARED", "ABSENT"}),
        ("X6", "a marker whose value this tool does not recognise -- fails closed "
               "rather than reading as advisory", bad_value, 1, {"UNDECLARED"}),
        ("X7", "a job with no `name:`, whose KEY is therefore its context",
         keyed, 1, {"UNREGISTERED"}),
        ("X8", "STRUCTURAL: no workflow files at all -- an empty population must "
               "never reach a clean exit", {}, 2, set(), "NO-WORKFLOWS"),
        ("X9", "READER: a job indented four spaces. Valid YAML, a real job, and a "
               "census that assumes two cannot see it -- so it ships unregistered "
               "under a CLEAN verdict", indent4, 1, {"UNREGISTERED"}),
        ("X10", "DISCRIMINATOR: a job that never answered, under a comment block "
                "that merely DOCUMENTS the marker grammar. Read against X4, which "
                "is a job that DECLARED advisory: X4 is clean and this is not, and "
                "a census that cannot tell them apart has lost UNDECLARED",
         doc_leak, 1, {"UNDECLARED"}),
        ("X11", "READER: a marker at column zero -- a file-level note, not this "
                "job's answer. A marker binds at the job key's own indentation "
                "or it does not bind", stray_col0, 1, {"UNDECLARED"}),
        ("X12", "READER: TWO markers in one block, stale on top and the newly "
                "added one against the job key -- the shape an edit produces. A "
                "rule that binds either end discards the other in silence, and "
                "binding the stale `advisory` returns CLEAN over a job that "
                "claims to bind. Two answers is not an answer",
         two_markers, 1, {"UNDECLARED"}),
        ("X13", "READER: a DOUBLE-QUOTED job key. A reader that requires a bare key "
                "does not merely miss it -- it keeps scanning for the block's key "
                "indentation, finds the job's own `steps:`, and records a PHANTOM job "
                "named `steps` which it then grades. The real job ships unregistered "
                "under a finding that names a line of the file that is not a job",
         quoted_key, 1, {"UNREGISTERED"}),
        ("X14", "READER: a SINGLE-QUOTED job key, the other quoting character beside "
                "X13's double quote. The parser reads it as the job `new-suite`, the "
                "key E4 asserts, which claims required under a name the declaration "
                "does not carry: UNREGISTERED. The line reader matched a quoted key "
                "by pattern, and this arm kept a pattern admitting only the double "
                "quote from passing",
         single_quoted, 1, {"UNREGISTERED"}),
        ("X15", "FAIL-OPEN SHAPE, read by the parser: a quoted job key claiming "
                "required, with an `advisory` marker on the comment line directly "
                "above its own `steps:`. The parser reads the key as the job "
                "`new-suite`, and the `advisory` line sits above no job key, so it "
                "binds nothing and the job keeps its claim, under a name the "
                "declaration does not carry: UNREGISTERED. The line reader recorded "
                "a phantom job off that `steps:` line, bound the `advisory` marker "
                "to it and reached CLEAN at exit 0",
         phantom_marker, 1, {"UNREGISTERED"}),
        ("X16", "FAIL-OPEN SHAPE, read by the parser: a quoted job key claiming "
                "required whose `steps:` is a flow sequence, so the block carries no "
                "bare `key:` line. The parser reads the job `new-suite` all the "
                "same, under a name the declaration does not carry: UNREGISTERED. "
                "The line reader dropped the whole file in silence on that one "
                "ordinary formatting choice",
         flow_steps, 1, {"UNREGISTERED"}),
        ("X17", "FILE-LEVEL, read by the parser: a flow-style `jobs: {...}` "
                "mapping on one line, its job carrying no marker. The line reader "
                "this replaced gave rc 2, finding no line to start from; the parser "
                "reads the job `new-suite`, which declares no posture, so the tree "
                "gets rc 1 UNDECLARED",
         flow_jobs, 1, {"UNDECLARED"}),
        ("X18", "FILE-LEVEL, read by the parser: a quoted `\"jobs\":` key over a job "
                "claiming required. The line reader this replaced gave rc 2, since "
                "it began only at a bare `jobs:`; the parser reads the key's text, "
                "`jobs`, and the job `new-suite` beneath it, a name the declaration "
                "does not carry, so the tree gets rc 1 UNREGISTERED",
         quoted_jobs, 1, {"UNREGISTERED"}),
        ("X19", "FILE-LEVEL, read by the parser: a job key claiming required whose "
                "properties are a flow mapping on the key's own line. The line "
                "reader this replaced gave rc 2, finding no `key:` line; the parser "
                "reads the job `new-suite`, a name the declaration does not carry, "
                "so the tree gets rc 1 UNREGISTERED",
         no_key, 1, {"UNREGISTERED"}),
    ] + unread_arms + [
        ("X26", "KEY PRESENTATION, read by the parser: a bare key carrying a space "
                "before its `:` -- beside a job the reader reads, the job claiming "
                "required. The line reader this replaced gave rc 2 on the unread key "
                "line; the parser reads both jobs, the second as `new-suite`, a name "
                "the declaration does not carry, so the tree gets rc 1 UNREGISTERED",
         residual, 1, {"UNREGISTERED"}),
    ] + beside_arms + [
        ("X32", "ANCHORED KEY, read by the parser: a job key carrying an anchor "
                "(`key: &a`) and claiming required, beside a job the reader reads, "
                "and aliased by a third job. The line reader this replaced gave "
                "rc 2; the parser reads all three jobs, and the alias `clone` "
                "reports the anchored job's context with no marker of its own, so "
                "the tree gets rc 1 DUPLICATE, UNDECLARED and UNREGISTERED",
         anchored, 1, {"DUPLICATE", "UNDECLARED", "UNREGISTERED"}),
        ("X33", "ORDERING, read by the parser: a key with a space before its `:`, "
                "claiming required, comes first, its `steps:` a flow sequence, "
                "ahead of a readable job. The line reader this replaced gave rc 2; "
                "the parser reads both jobs in order, the first as `new-suite`, a "
                "name the declaration does not carry, so the tree gets rc 1 "
                "UNREGISTERED", flow_before, 1, {"UNREGISTERED"}),
        ("X34", "SCALAR CONTENT, read by the parser: a readable job whose `name:` "
                "is a double-quoted scalar continued at the job-key indentation, "
                "shaped like a marker and a `steps:` key, ahead of a key with a "
                "space before its `:` claiming required. The line reader this "
                "replaced gave rc 2; the parser reads the continuation as part of "
                "the first job's name and the key as `new-suite`, a name the "
                "declaration does not carry, so the tree gets rc 1 UNREGISTERED",
         scalar_phantom, 1, {"UNREGISTERED"}),
        ("X35", "SPECIFICITY for X26-X34: the plain form of their two-job file -- two "
                "plainly written jobs, BOTH read, the second claiming required under "
                "a name the declaration does not carry. The parser grades it "
                "UNREGISTERED at rc 1, as it grades each of X26-X34. Under the line "
                "reader those arms were refusals, and this one kept a reader that "
                "refused every file holding two jobs from passing them", two_readable, 1,
         {"UNREGISTERED"}),
        ("X36", "NEVER WALKED, read by the parser: a double-quoted scalar continued "
                "at column zero inside the first job, ahead of a second job claiming "
                "required under an undeclared name. The line reader this replaced "
                "ended the `jobs:` block at that line and gave CLEAN at rc 0; the "
                "parser reads the scalar to its close, and both jobs, so the tree "
                "gets rc 1 UNREGISTERED", truncated, 1, {"UNREGISTERED"}),
        ("X37", "CONTINUATION, read by the parser: a job `name:` whose double-quoted "
                "scalar continues onto a line at the job-key indentation, ahead of a "
                "job claiming required under an undeclared name. The line reader "
                "this replaced gave rc 2, unable to tell that line from a key it "
                "could not read; the parser reads it as the rest of the name, and "
                "both jobs, so the tree gets rc 1 UNREGISTERED",
         cont_double, 1, {"UNREGISTERED"}),
        ("X38", "CONTINUATION, read by the parser: the same, single-quoted. The line "
                "reader this replaced gave rc 2; the parser reads the continuation "
                "as the rest of the name, and both jobs, so the tree gets rc 1 "
                "UNREGISTERED", cont_single, 1, {"UNREGISTERED"}),
        ("X39", "CONTINUATION, read by the parser: a `steps:` flow sequence left open "
                "at the end of its line and closed at the job-key indentation, ahead "
                "of a job claiming required under an undeclared name. The line "
                "reader this replaced gave rc 2; the parser reads the closing line "
                "as the rest of the sequence, and both jobs, so the tree gets rc 1 "
                "UNREGISTERED", cont_seq, 1, {"UNREGISTERED"}),
        ("X40", "CONTINUATION, read by the parser: an `env:` flow mapping closed at "
                "the job-key indentation, ahead of a job claiming required under an "
                "undeclared name. The line reader this replaced gave rc 2; the parser "
                "reads the closing line as the rest of the mapping, and both jobs, so "
                "the tree gets rc 1 UNREGISTERED", cont_map, 1, {"UNREGISTERED"}),
        ("X41", "CONTINUATION, read by the parser: the `env:` flow mapping of X40 in "
                "a file holding one job, which claims required under an undeclared "
                "name. The line reader this replaced gave rc 2; the parser reads the "
                "closing line as the rest of the mapping, and the job, so the tree "
                "gets rc 1 UNREGISTERED", cont_alone, 1, {"UNREGISTERED"}),
        ("X42", "SPECIFICITY for X37-X41: the X37 file with its continuation ONE "
                "column deeper, at an indentation where no job key sits. The parser "
                "reads the continuation as the rest of the name and grades the file "
                "UNREGISTERED at rc 1, as it grades X37-X41 and the continuations "
                "one column SHALLOWER than the job keys in X64 and X65. Under the "
                "line reader X37-X41 were accepted false refusals, and this arm "
                "confined them from the deeper side",
         cont_deeper, 1, {"UNREGISTERED"}),
        ("X43", "SPARING-READER GUARD, read by the parser: a property's double-quoted "
                "scalar continued at the job-key indentation, then a step `name:` "
                "whose plain continuation line begins with `'`, then a key with a "
                "space before its `:` claiming required. The line reader this "
                "replaced gave rc 2; the parser reads the `'` as text and the key as "
                "`new-suite`, a name the declaration does not carry, so the tree "
                "gets rc 1 UNREGISTERED", cont_and_unread, 1, {"UNREGISTERED"}),
        ("X44", "FLOW CONTINUATION, read by the parser: an `env:` flow mapping whose "
                "continuation line is shaped like a key (`  A:`), ahead of a job "
                "claiming required under an undeclared name. The line reader this "
                "replaced recorded a phantom job `A` and gave rc 1 UNDECLARED and "
                "UNREGISTERED; the parser reads `A` as a key inside the mapping, so "
                "the false UNDECLARED is gone and the tree gets rc 1 UNREGISTERED "
                "alone", cont_keyish, 1, {"UNREGISTERED"}),
        ("X45", "NEVER WALKED, read by the parser: X36's tree with a single-quoted "
                "scalar continued at column zero. The line reader this replaced gave "
                "CLEAN at rc 0; the parser reads the scalar to its close, and both "
                "jobs, so the tree gets rc 1 UNREGISTERED", trunc_single, 1,
         {"UNREGISTERED"}),
        ("X46", "NEVER WALKED, read by the parser: X36's tree with a `steps:` flow "
                "sequence closed at column zero. The line reader this replaced gave "
                "CLEAN at rc 0; the parser reads the sequence to its close, and both "
                "jobs, so the tree gets rc 1 UNREGISTERED", trunc_seq, 1,
         {"UNREGISTERED"}),
        ("X47", "UNREADABLE: a workflow file written in Latin-1, so it is not UTF-8 "
                "at all. The census cannot decode it, so it refuses the file, "
                "UNREADABLE, by name, after reading every other file in the tree, "
                "and prints the remedy and the limit block like any refusal. Under "
                "the line reader an uncaught decode error ended the run before any "
                "verdict, naming no file", not_utf8, 2, set(), "UNREADABLE"),
    ] + span_arms + [
        ("X64", "DISPLACED INDENTATION, read by the parser: a job property's "
                "double-quoted scalar continued onto a key-shaped line one column "
                "shallower than the job keys, ahead of a canonical `new-suite:` "
                "claiming required. The line reader this replaced gave rc 2; the "
                "parser reads the continuation as part of the first job's name, and "
                "both jobs, so the tree gets rc 1 UNREGISTERED",
         displaced, 1, {"UNREGISTERED"}),
        ("X65", "DISPLACED INDENTATION, read by the parser: the same through an "
                "`env:` flow mapping left open, with an anchored first job aliased "
                "by a third. The line reader this replaced gave rc 2; the parser "
                "reads all three jobs, and the alias `clone` carries no marker of "
                "its own, so the tree gets rc 1 UNDECLARED and UNREGISTERED",
         displaced_flow, 1, {"UNDECLARED", "UNREGISTERED"}),
        ("X66", "PHANTOM CLAIM, read by the parser: a double-quoted scalar continued "
                "at the job-key indentation as a marker, a key and a `name:` line "
                "carrying the declaration's last context, whose real job this tree "
                "lacks. The line reader this replaced recorded a phantom claiming "
                "that context and gave CLEAN at rc 0; the parser reads those lines "
                "as the rest of the first job's name, so the tree gets rc 1 ABSENT",
         phantom_claim, 1, {"ABSENT"}),
        ("X67", "PHANTOM CLAIM, read by the parser: the same through an `env:` flow "
                "mapping, with no quote anywhere. The line reader this replaced gave "
                "CLEAN at rc 0; the parser reads those lines as an entry of the "
                "mapping, so the tree gets rc 1 ABSENT", phantom_claim_flow, 1,
         {"ABSENT"}),
        ("X68", "SPANNING, outside X48-X63's family: a plain scalar INSIDE a flow "
                "collection, continued onto a line beginning with `'`. Nothing is "
                "open there in YAML: the parser reads the `'` as text and both jobs, "
                "the second claiming required under a name the declaration does not "
                "carry, so the tree gets rc 1 UNREGISTERED. The line-sparing "
                "variants of the line reader measured while it shipped passed "
                "X48-X63 and lost that job here", span_flow, 1,
         {"UNREGISTERED"}),
        ("X69", "SPAN, read by the parser: a job `name:` wrapped over three lines, "
                "the `'` on the third, then a key with a space before its `:` "
                "claiming required. The line reader this replaced gave rc 2; the "
                "parser reads the wrapped name and the key as `new-suite`, a name "
                "the declaration does not carry, so the tree gets rc 1 UNREGISTERED",
         span_wrap, 1, {"UNREGISTERED"}),
        ("X70", "NAME AXIS, read by the parser: a job claiming required whose plain "
                "`name:` is the declaration's last context continued onto a deeper "
                "line, in a tree whose real job for that context is removed. The "
                "line reader this replaced kept the first line and gave CLEAN at "
                "rc 0; the parser reads the whole name, ending in `v2`, so the tree "
                "gets rc 1 ABSENT and UNREGISTERED", name_cont, 1,
         {"ABSENT", "UNREGISTERED"}),
        ("X71", "NAME AXIS, read by the parser: another property's quoted value "
                "continued onto a `name:`-shaped line carrying the declaration's "
                "last context, ahead of the job's own `name: Hygiene v2`, in a tree "
                "whose real job for that context is removed. The line reader this "
                "replaced took that line for the name and gave CLEAN at rc 0; the "
                "parser reads it as part of the value and the name as `Hygiene v2`, "
                "so the tree gets rc 1 ABSENT and UNREGISTERED", name_in_value, 1,
         {"ABSENT", "UNREGISTERED"}),
        ("X72", "TAG LINE, read by the parser: a `jobs:` block that opens on a "
                "`!!map` tag alone on its line, above a job claiming required under "
                "an undeclared name. The line reader this replaced gave rc 2; the "
                "parser reads the tag as the mapping's own, and the job beneath it, "
                "so the tree gets rc 1 UNREGISTERED", tag_head, 1,
         {"UNREGISTERED"}),
        ("X73", "NEVER WALKED, read by the parser: the workflow's own `name:`, a "
                "double-quoted scalar continued at column zero, carries a `jobs:` "
                "line, ahead of the real `jobs:` block. The line reader this "
                "replaced walked a block opening inside the string and gave CLEAN at "
                "rc 0; the parser reads the string as the workflow's name and the "
                "real block, whose job claims required under an undeclared name, so "
                "the tree gets rc 1 UNREGISTERED", second_jobs, 1,
         {"UNREGISTERED"}),
        ("X74", "POSTURE AXIS, read by the parser: a property's double-quoted scalar "
                "continued at the job-key indentation onto a line that begins with "
                "`#` and is shaped like a `posture=required` marker, above a job "
                "carrying the declaration's last context, whose real job this tree "
                "lacks. The line reader this replaced read that line as the job's "
                "marker and gave CLEAN at rc 0; the parser reads it as part of the "
                "scalar, so the job declares no posture and the tree gets rc 1 "
                "ABSENT and UNDECLARED", hash_cont, 1, {"ABSENT", "UNDECLARED"}),
        ("X75", "NAME AXIS, read by the parser: jobs claiming required whose "
                "`name:` is the declaration's last context wrapped in literal "
                "quote characters, at one layer and at two, in a tree whose real "
                "job for that context is removed. The line reader this replaced "
                "stripped every quote off each end and gave CLEAN at rc 0; the "
                "parser keeps the inner quotes as part of each name, so the tree "
                "gets rc 1 ABSENT and UNREGISTERED", name_quoted, 1,
         {"ABSENT", "UNREGISTERED"}),
        ("X76", "NAME AXIS, read by the parser: a job claiming required whose "
                "unquoted `name:` is the declaration's last context followed by "
                "`U+00A0`, in a tree whose real job for that context is removed. "
                "The line reader this replaced stripped that character as "
                "whitespace and gave CLEAN at rc 0; the parser keeps it as part of "
                "the name, so the tree gets rc 1 ABSENT and UNREGISTERED",
         name_ws, 1, {"ABSENT", "UNREGISTERED"}),
    ] + _census_arms_parsed(base)


def _census_arms_parsed(base):
    """The arms the parser-based census added, X77 onward, each one change to `base`.

    Each tree is the clean baseline with one file added, replaced or removed, so
    the verdict an arm wants is the verdict of that one change. An arm wanting
    rc 2 names the refusal it wants, so a file refused for the wrong reason fails
    its arm (E10). X95 carries the loader that cannot import the parser.
    """
    tenth = CONTEXT_ORDER[-1]
    prev = CONTEXT_ORDER[-2]
    last = ".github/workflows/synth-{:02d}.yml".format(len(CONTEXT_ORDER) - 1)
    before = ".github/workflows/synth-{:02d}.yml".format(len(CONTEXT_ORDER) - 2)
    head = "name: Synthetic\n\non:\n  pull_request:\n\njobs:\n"
    # X128's and X129's name: the last context's text before its parenthesised
    # suffix, and the suffix. A last context with no suffix leaves the stem empty,
    # which the census refuses, NAME-NOT-TEXT, so both arms then fail rather than
    # pass over a shape they no longer build.
    stem, _, rest = tenth.rpartition(" (")
    suffix = rest[:-1] if rest.endswith(")") else rest

    def job(key, name, posture, extra=""):
        text = "  # gate-efficacy: posture={}\n".format(posture) if posture else ""
        text += "  {}:\n".format(key)
        if name is not None:
            text += "    name: {}\n".format(name)
        return text + extra + "    runs-on: ubuntu-latest\n    steps:\n      - run: 'true'\n"

    def tree(add=None, drop=False, replace=None):
        files = dict(base)
        if drop:
            del files[last]
        files.update(replace or {})
        files.update(add or {})
        return files

    def wf(name):
        return ".github/workflows/synth-{}.yml".format(name)

    def on_only(on):
        return "name: Synthetic\n\n" + on + "\njobs:\n" + job("hygiene-v2", tenth, "required")

    # X130-X137's job: the one claiming required under the declaration's last
    # context, with a `- uses:` step for each reference given, written verbatim,
    # ahead of its `- run: 'true'`. The first step sits on line 12 of the file.
    def stepped(*uses):
        return (head + "  # gate-efficacy: posture=required\n  hygiene-v2:\n    name: "
                + tenth + "\n    runs-on: ubuntu-latest\n    steps:\n"
                + "".join("      - uses: {}\n".format(u) for u in uses)
                + "      - run: 'true'\n")

    pin = "actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1"
    new_suite = "New suite (test-new-suite.sh)"
    return [
        ("X77", "NEVER WALKED, the multi-document member, closed by refusal: a workflow file holding two YAML documents, each with its own `jobs:`. The line reader this replaces graded the first and never reached the second (CLEAN at rc 0); the census refuses the file, NOT-ONE-DOCUMENT, because what GitHub reads from such a file was not measured",
         tree(add={wf("multi"): head + job("a", "A", "advisory") + "---\n" + head + job("new-suite", new_suite, "required")}),
         2, set(), "NOT-ONE-DOCUMENT"),
        ("X78", "REPEATED KEY, closed by refusal: a job key written twice in one `jobs:` mapping, the first copy claiming required under the declaration's last context. The parsers measured keep the later copy and the line reader read both (CLEAN at rc 0); the census refuses, KEY-TWICE",
         tree(drop=True, add={wf("dupkey"): head + job("hygiene-v2", tenth, "required") + job("hygiene-v2", "Hygiene v2", "advisory")}),
         2, set(), "KEY-TWICE"),
        ("X79", "REPEATED KEY, the `name:` member: a job's `name:` written twice. The line reader read the first copy (CLEAN at rc 0); the census refuses, KEY-TWICE",
         tree(drop=True, add={wf("dupname"): head + "  # gate-efficacy: posture=required\n  hygiene-v2:\n    name: " + tenth + "\n    name: Hygiene v2\n    runs-on: ubuntu-latest\n    steps:\n      - run: 'true'\n"}),
         2, set(), "KEY-TWICE"),
        ("X80", "REPEATED KEY, the `jobs:` member: a workflow's `jobs:` key written twice. The line reader never walked the second block (CLEAN at rc 0); the census refuses, KEY-TWICE",
         tree(add={wf("dupjobs"): head + job("a", "A", "advisory") + "\njobs:\n" + job("new-suite", new_suite, "required")}),
         2, set(), "KEY-TWICE"),
        ("X81", "UNPARSEABLE: a workflow whose quoted scalar never closes. The line reader read it (CLEAN at rc 0); the census refuses it, UNPARSEABLE, having read every other file in the tree",
         tree(add={wf("bad"): head + job("a", '"unterminated', "advisory")}),
         2, set(), "UNPARSEABLE"),
        ("X82", "MERGE KEY, refused: a job built with `<<:` from another job's mapping. Which keys GitHub reads through it was not measured, so the census refuses, MERGE-KEY",
         tree(add={wf("merge"): head + "  # gate-efficacy: posture=advisory\n  a: &x\n    runs-on: ubuntu-latest\n    steps:\n      - run: 'true'\n  # gate-efficacy: posture=advisory\n  b:\n    <<: *x\n    name: B\n"}),
         2, set(), "MERGE-KEY"),
        ("X83", "RUN-TIME CONTEXT, the expression member: a job claiming required whose `name:` carries an expression. GitHub computes that context when the job runs, so the census refuses, RUNTIME-NAME, rather than compare a text GitHub never reports",
         tree(drop=True, add={wf("expr"): head + job("hygiene-v2", "${{ '" + tenth + "' }}", "required")}),
         2, set(), "RUNTIME-NAME"),
        ("X84", "RUN-TIME CONTEXT, the matrix member: a job claiming required that carries a `strategy` with a matrix. GitHub reports it under a context extended with the matrix values, so the census refuses, RUNTIME-MATRIX. The line reader graded the bare name (CLEAN at rc 0)",
         tree(drop=True, add={wf("matrix"): head + job("hygiene-v2", tenth, "required", "    strategy:\n      matrix:\n        os: [ubuntu-latest]\n")}),
         2, set(), "RUNTIME-MATRIX"),
        ("X85", "RUN-TIME CONTEXT, the reusable member: a job claiming required that calls a reusable workflow with `uses:`. Its checks report under names composed with the called workflow's jobs, so the census refuses, RUNTIME-REUSABLE. The line reader graded the caller's name (CLEAN at rc 0)",
         tree(drop=True, add={wf("reuse"): head + "  # gate-efficacy: posture=required\n  hygiene-v2:\n    name: " + tenth + "\n    uses: ./.github/workflows/synth-00.yml\n"}),
         2, set(), "RUNTIME-REUSABLE"),
        ("X86", "YAML VERSION DIVERGENCE, closed by refusal: a double-quoted `name:` carrying NEL (U+0085). PyYAML, a YAML 1.1 parser, folds it to a space and reads the declaration's last context, where YAML 1.2 reads the character as content; the census refuses, YAML11-BREAK",
         tree(drop=True, add={wf("nel"): head + job("hygiene-v2", '"' + tenth.replace(" (", "\x85(") + '"', "required")}),
         2, set(), "YAML11-BREAK"),
        ("X87", "TRIGGER, the dispatch member: a job claiming required under the declaration's last context, in a workflow triggered only by `workflow_dispatch`. Its check can never report on a pull request; the line reader read CLEAN at rc 0, and the census finds UNTRIGGERED",
         tree(drop=True, add={wf("trigger"): on_only("on: workflow_dispatch\n")}),
         1, {"UNTRIGGERED"}),
        ("X88", "TRIGGER, the schedule member: the same job in a workflow triggered only by `schedule`: UNTRIGGERED",
         tree(drop=True, add={wf("trigger"): on_only("on:\n  schedule:\n    - cron: '0 6 * * 1'\n")}),
         1, {"UNTRIGGERED"}),
        ("X89", "TRIGGER, the tag-push member: the same job in a workflow triggered only by a `push` restricted to tags: UNTRIGGERED",
         tree(drop=True, add={wf("trigger"): on_only("on:\n  push:\n    tags: ['v*']\n")}),
         1, {"UNTRIGGERED"}),
        ("X90", "SPECIFICITY for X87-X89: the same job in a workflow triggered by `[push, pull_request]`. A pull request triggers it, so there is no UNTRIGGERED: CLEAN at rc 0",
         tree(drop=True, add={wf("trigger"): on_only("on: [push, pull_request]\n")}),
         0, set()),
        ("X91", "DUPLICATE, the masked shape: a second job claims required under the declaration's last context, beside the job that already does. The set of claimed contexts is unchanged, so set equality held and the line reader read CLEAN at rc 0; the census counts the claims and finds DUPLICATE, naming both jobs",
         tree(add={wf("dup"): head + job("hygiene-copy", tenth, "required")}),
         1, {"DUPLICATE"}),
        ("X92", "DUPLICATE, the card's fixture: two jobs claim one declared context and the declaration's last context is claimed by none. The census finds DUPLICATE, naming both jobs, and ABSENT for the unclaimed context, where the clean tree (X0) holds each declared context with one job",
         tree(replace={last: head + job("job{:02d}".format(len(CONTEXT_ORDER) - 1), prev, "required")}),
         1, {"ABSENT", "DUPLICATE"}),
        ("X93", "DUPLICATE, the shadow: an advisory job reports the declaration's last context beside the required job that claims it. Which job's check run GitHub counts for the context was not measured, so the census finds DUPLICATE and names the advisory job as the one that shadows",
         tree(add={wf("shadow"): head + job("lookalike", tenth, "advisory")}),
         1, {"DUPLICATE"}),
        ("X94", "SPECIFICITY for X91-X93: two advisory jobs share a name the declaration does not carry. Nothing binds on that name, so there is no DUPLICATE: CLEAN at rc 0",
         tree(add={wf("two-advisory"): head + job("probe-a", "Probe", "advisory") + job("probe-b", "Probe", "advisory")}),
         0, set()),
        ("X95", "NO PARSER, refused: the census run with a loader that cannot import PyYAML. It must refuse, NO-PARSER, and read nothing, never fall back to reading lines",
         dict(base), 2, set(), "NO-PARSER", _no_yaml),
        ("X96", "RUN-TIME PATHS, refused: a job claiming required under the declaration's last context whose `pull_request` trigger carries a `paths:` filter. Whether a given pull request runs it turns on that pull request's diff, and GitHub documents that a workflow its path filter skips leaves its checks pending, so the census refuses, RUNTIME-PATHS. This arm read CLEAN at rc 0, pinned as emitted, until the census refused the filter",
         tree(drop=True, add={wf("paths"): "name: Synthetic\n\non:\n  pull_request:\n    paths: ['docs/**']\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         2, set(), "RUNTIME-PATHS"),
        ("X97", "TRIGGER, the literal-branches member: a job claiming required under the declaration's last context, in a workflow whose `pull_request` trigger carries `branches: [develop]`, literal names without `main`. No pull request into `main` runs it, so its check would stay pending on every one; the census finds UNTRIGGERED. This arm read CLEAN at rc 0 until the census read the filter",
         tree(drop=True, add={wf("branches"): "name: Synthetic\n\non:\n  pull_request:\n    branches: [develop]\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         1, {"UNTRIGGERED"}),
        ("X98", "RUN-TIME CONDITION, refused: a job claiming required under the declaration's last context that carries a job-level `if:`, false on a pull request. GitHub documents that a job skipped by its own `if:` reports Success, so the required check could pass without the job running; the census refuses, RUNTIME-CONDITION. This arm read CLEAN at rc 0 until the census read the `if:`",
         tree(drop=True, add={wf("job-if"): head + job("hygiene-v2", tenth, "required", "    if: github.event_name == 'push'\n")}),
         2, set(), "RUNTIME-CONDITION"),
        ("X99", "BINDING inside a flow mapping: `jobs:` written as a multi-line flow mapping, with a marker on a comment line directly above a key that begins its line. The marker binds, and the job claims required under an undeclared name: UNREGISTERED",
         tree(add={wf("flow-marker"): "name: Synthetic\n\non:\n  pull_request:\n\njobs: {\n  # gate-efficacy: posture=required\n  new-suite: {name: " + new_suite + ", runs-on: ubuntu-latest, steps: [{run: 'true'}]}\n}\n"}),
         1, {"UNREGISTERED"}),
        ("X100", "NOT A WORKFLOW: a file under .github/workflows with no `jobs` mapping: refused, NO-JOBS",
         tree(add={wf("no-jobs"): "name: Synthetic\n\non:\n  pull_request:\n"}),
         2, set(), "NO-JOBS"),
        ("X101", "NOT A WORKFLOW: `jobs: {}`, a mapping that holds no job: refused, NO-JOB",
         tree(add={wf("empty-jobs"): "name: Synthetic\n\non:\n  pull_request:\n\njobs: {}\n"}),
         2, set(), "NO-JOB"),
        ("X102", "KEY NOT TEXT: a job key written as a flow sequence. A job ID is a scalar, so the census refuses, KEY-NOT-TEXT",
         tree(add={wf("seq-key"): head + "  ? [a, b]\n  : runs-on: ubuntu-latest\n"}),
         2, set(), "KEY-NOT-TEXT"),
        ("X103", "JOB NOT A MAPPING: a job whose value is a scalar: refused, JOB-NOT-MAPPING",
         tree(add={wf("job-scalar"): head + "  # gate-efficacy: posture=advisory\n  a: nothing\n"}),
         2, set(), "JOB-NOT-MAPPING"),
        ("X104", "NAME NOT TEXT, an accepted false refusal: a job whose `name:` is empty. actionlint accepts it and the line reader read the key as its context (CLEAN at rc 0), but what GitHub reports for it was not measured, so the census refuses, NAME-NOT-TEXT; deleting the empty key clears it",
         tree(add={wf("empty-name"): head + "  # gate-efficacy: posture=advisory\n  a:\n    name:\n    runs-on: ubuntu-latest\n    steps:\n      - run: 'true'\n"}),
         2, set(), "NAME-NOT-TEXT"),
        ("X105", "RUN-TIME LIMIT, pinned as emitted, the advisory-expression member: an advisory job whose `name:` is an expression that evaluates to the declaration's last context, beside the job that claims it. The census compares the expression text, which matches nothing declared, so it reads CLEAN at rc 0; at run time the job reports that context, and which of the jobs' check runs GitHub counts was not measured. A close turns this red and must re-label it",
         tree(add={wf("advisory-expr"): head + job("lookalike", "${{ '" + tenth + "' }}", "advisory")}),
         0, set()),
        ("X106", "RUN-TIME NEEDS, refused: a job claiming required under the declaration's last context that `needs:` an advisory job. GitHub documents that a job skipped because a job it needs failed may not block the merge; the census refuses, RUNTIME-NEEDS. This arm read CLEAN at rc 0 until the census read the `needs:`",
         tree(drop=True, add={wf("needs"): head + job("build", "Build", "advisory") + job("hygiene-v2", tenth, "required", "    needs: build\n")}),
         2, set(), "RUNTIME-NEEDS"),
        ("X107", "TRIGGER, the types member: a job claiming required under the declaration's last context, in a workflow whose `pull_request` trigger carries `types: [opened]`, without `synchronize`. A push to a pull request then starts no run on its new head commit, so the check would stay pending; the census finds UNTRIGGERED. This arm read CLEAN at rc 0 until the census read the filter",
         tree(drop=True, add={wf("types"): "name: Synthetic\n\non:\n  pull_request:\n    types: [opened]\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         1, {"UNTRIGGERED"}),
        ("X108", "YAML VERSION DIVERGENCE, the LINE SEPARATOR member: a comment line carrying U+2028 directly ahead of the text of a job key `hidden`. PyYAML, a YAML 1.1 parser, ends the comment at that character and reads `hidden` as a job, where YAML 1.2 reads the character as part of the comment; the census refuses, YAML11-BREAK",
         tree(add={wf("line-sep"): head + job("a", "A", "advisory") + "  # a note\N{LINE SEPARATOR}  hidden:\n    runs-on: ubuntu-latest\n    steps:\n      - run: 'true'\n"}),
         2, set(), "YAML11-BREAK"),
        ("X109", "YAML VERSION DIVERGENCE, the PARAGRAPH SEPARATOR member: the comment line of X108 carrying U+2029 instead. PyYAML reads `hidden` as a job after it, where YAML 1.2 reads the character as part of the comment; the census refuses, YAML11-BREAK",
         tree(add={wf("para-sep"): head + job("a", "A", "advisory") + "  # a note\N{PARAGRAPH SEPARATOR}  hidden:\n    runs-on: ubuntu-latest\n    steps:\n      - run: 'true'\n"}),
         2, set(), "YAML11-BREAK"),
        ("X110", "UNPARSEABLE, an exception outside the parser's error class: a job property holding flow sequences nested 1000 deep. Composing it exhausts the interpreter's recursion limit, which raises RecursionError rather than a YAML error; the census refuses, UNPARSEABLE, rather than leave at exit 1, the finding code",
         tree(add={wf("deep"): head + job("a", "A", "advisory", "    env:\n      DEEP: " + "[" * 1000 + "]" * 1000 + "\n")}),
         2, set(), "UNPARSEABLE"),
        ("X111", "SPECIFICITY for X98: the same job with its `if:` on a step rather than on the job. A step-level `if:` does not skip the job, so there is no RUNTIME-CONDITION: CLEAN at rc 0",
         tree(drop=True, add={wf("step-if"): head + "  # gate-efficacy: posture=required\n  hygiene-v2:\n    name: " + tenth + "\n    runs-on: ubuntu-latest\n    steps:\n      - if: github.event_name == 'push'\n        run: 'true'\n"}),
         0, set()),
        ("X112", "SPECIFICITY for X106: a job claiming required under the declaration's last context that `needs:` the job claiming the context before it, in the same file, which itself claims required. A failure there blocks the merge on that job's own check, so there is no RUNTIME-NEEDS: CLEAN at rc 0",
         tree(drop=True, replace={before: head + job("job{:02d}".format(len(CONTEXT_ORDER) - 2), prev, "required") + job("hygiene-v2", tenth, "required", "    needs: job{:02d}\n".format(len(CONTEXT_ORDER) - 2))}),
         0, set()),
        ("X113", "SPECIFICITY for X97: a job claiming required under the declaration's last context, in a workflow whose `pull_request` trigger carries `branches: [main]`. A pull request into `main` runs it, so there is no UNTRIGGERED: CLEAN at rc 0",
         tree(drop=True, add={wf("branches-main"): "name: Synthetic\n\non:\n  pull_request:\n    branches: [main]\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         0, set()),
        ("X114", "TRIGGER, the branches-ignore member: the same job in a workflow whose `pull_request` trigger carries `branches-ignore: [main]`. It shuts `main` out, read by the same predicate X97's `branches:` filter is, so no pull request into `main` runs it; the census finds UNTRIGGERED",
         tree(drop=True, add={wf("branches-ignore"): "name: Synthetic\n\non:\n  pull_request:\n    branches-ignore: [main]\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         1, {"UNTRIGGERED"}),
        ("X115", "SPECIFICITY for X107: the same job in a workflow whose `pull_request` trigger carries `types: [opened, synchronize, reopened]`. A push to a pull request starts a run, so there is no UNTRIGGERED: CLEAN at rc 0",
         tree(drop=True, add={wf("types-sync"): "name: Synthetic\n\non:\n  pull_request:\n    types: [opened, synchronize, reopened]\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         0, set()),
        ("X116", "RUN-TIME PATTERN, refused: the same job in a workflow whose `pull_request` trigger carries `branches: ['release/**']`, a pattern and no literal `main`. Whether the filter admits `main` is GitHub's filter grammar to decide, which this census does not evaluate, so it refuses, RUNTIME-PATTERN. This arm read CLEAN at rc 0, pinned as emitted, until the census refused the pattern",
         tree(drop=True, add={wf("branches-pattern"): "name: Synthetic\n\non:\n  pull_request:\n    branches: ['release/**']\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         2, set(), "RUNTIME-PATTERN"),
        ("X117", "SPECIFICITY for X114: the same job in a workflow whose `pull_request` trigger carries `branches-ignore: [develop]`, which leaves `main` in. A pull request into `main` runs it, so there is no UNTRIGGERED: CLEAN at rc 0",
         tree(drop=True, add={wf("branches-ignore-other"): "name: Synthetic\n\non:\n  pull_request:\n    branches-ignore: [develop]\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         0, set()),
        ("X118", "TRIGGER, the branches-ignore member beside a pattern: the same job in a workflow whose `pull_request` trigger carries `branches-ignore: [main, 'x*']`. The literal `main` shuts `main` out whatever the pattern matches, and no entry opens with `!`, so the pattern decides nothing about `main` and RUNTIME-PATTERN does not refuse it; no pull request into `main` runs it, and the census finds UNTRIGGERED",
         tree(drop=True, add={wf("branches-ignore-pattern"): "name: Synthetic\n\non:\n  pull_request:\n    branches-ignore: [main, 'x*']\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         1, {"UNTRIGGERED"}),
        ("X119", "RUN-TIME PATTERN, refused, the negation member in `branches-ignore:`: the same job in a workflow whose `pull_request` trigger carries `branches-ignore: [main, '!main']`. The literal `main` would shut `main` out, but an entry that opens with `!` can negate an earlier entry under GitHub's pattern grammar, which this census does not evaluate, so it refuses, RUNTIME-PATTERN. This arm read CLEAN at rc 0, pinned as emitted, until the census refused the pattern",
         tree(drop=True, add={wf("branches-ignore-negation"): "name: Synthetic\n\non:\n  pull_request:\n    branches-ignore: [main, '!main']\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         2, set(), "RUNTIME-PATTERN"),
        ("X120", "RUN-TIME PATTERN, refused, the negation member in `branches:`: the same job in a workflow whose `pull_request` trigger carries `branches: [develop, '!main']`. An entry that opens with `!` makes whether the list admits `main` turn on how GitHub's pattern grammar reads a negation against the entries before it, which this census does not evaluate, so it refuses, RUNTIME-PATTERN. This arm read CLEAN at rc 0, pinned as emitted, until the census refused the pattern",
         tree(drop=True, add={wf("branches-negation"): "name: Synthetic\n\non:\n  pull_request:\n    branches: [develop, '!main']\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         2, set(), "RUNTIME-PATTERN"),
        ("X121", "RUN-TIME PATHS, the paths-ignore member: the same job in a workflow whose `pull_request` trigger carries `paths-ignore: ['docs/**']`. A pull request that touches only ignored paths never runs it, so the census refuses, RUNTIME-PATHS",
         tree(drop=True, add={wf("paths-ignore"): "name: Synthetic\n\non:\n  pull_request:\n    paths-ignore: ['docs/**']\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         2, set(), "RUNTIME-PATHS"),
        ("X122", "SPECIFICITY for X96: the same job in a workflow whose `push` trigger carries `paths: ['docs/**']` and whose `pull_request` trigger carries `branches: [main]`. A filter on another event decides nothing about a pull request's checks, so there is no RUNTIME-PATHS: CLEAN at rc 0",
         tree(drop=True, add={wf("paths-push"): "name: Synthetic\n\non:\n  push:\n    paths: ['docs/**']\n  pull_request:\n    branches: [main]\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         0, set()),
        ("X123", "SPECIFICITY for X96: an advisory job, beside the clean tree, in a workflow whose `pull_request` trigger carries `paths: ['docs/**']`. The refusal binds jobs claiming required only, as every run-time refusal does, so there is no RUNTIME-PATHS: CLEAN at rc 0",
         tree(add={wf("paths-advisory"): "name: Synthetic\n\non:\n  pull_request:\n    paths: ['docs/**']\n\njobs:\n" + job("docs-probe", "Docs probe", "advisory")}),
         0, set()),
        ("X124", "RUN-TIME PATTERN, the branches-ignore member without `main`: the same job in a workflow whose `pull_request` trigger carries `branches-ignore: ['ma*']`, a pattern and no literal `main`. Whether the filter shuts `main` out is GitHub's filter grammar to decide, which this census does not evaluate, so it refuses, RUNTIME-PATTERN. This shape read CLEAN at rc 0, with no arm, until the census refused the pattern",
         tree(drop=True, add={wf("branches-ignore-ma"): "name: Synthetic\n\non:\n  pull_request:\n    branches-ignore: ['ma*']\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         2, set(), "RUNTIME-PATTERN"),
        ("X125", "SPECIFICITY for X116 and X138: the same job in a workflow whose `pull_request` trigger carries `branches: [main, 'release/**']`, a literal `main` beside a pattern, with no entry that opens with `!`. The literal admits `main` whatever the pattern matches, so the file decides the run and there is no RUNTIME-PATTERN: CLEAN at rc 0",
         tree(drop=True, add={wf("branches-main-pattern"): "name: Synthetic\n\non:\n  pull_request:\n    branches: [main, 'release/**']\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         0, set()),
        ("X126", "RUN-TIME CONTEXT, the strategy member: a job claiming required under the declaration's last context that carries a `strategy` with no matrix, `fail-fast: false`. What GitHub reports for it was not measured, so the census refuses, RUNTIME-MATRIX, under a text that names this case beside X84's",
         tree(drop=True, add={wf("strategy"): head + job("hygiene-v2", tenth, "required", "    strategy:\n      fail-fast: false\n")}),
         2, set(), "RUNTIME-MATRIX"),
        ("X127", "SCHEMA LIMIT, pinned as emitted: a job claiming required under the declaration's last context that carries a key GitHub does not define, `timeout-minuts: 5`. A parser decides the document and not the workflow schema, so the census reads CLEAN at rc 0; actionlint, in the same job, rejects it",
         tree(drop=True, add={wf("schema"): head + job("hygiene-v2", tenth, "required", "    timeout-minuts: 5\n")}),
         0, set()),
        ("X128", "RUN-TIME LIMIT, accepted and pinned as emitted, the advisory-matrix member: an advisory job whose literal `name:` is the stem of the declaration's last context, with a `strategy` matrix whose value is that context's parenthesised suffix, beside the job that claims the context. The census compares the literal name, which matches nothing declared, so it reads CLEAN at rc 0; at run time GitHub extends the name with the matrix value, by a rule this census infers and did not measure, and which of the jobs' check runs GitHub counts was not measured",
         tree(add={wf("advisory-matrix"): head + job("lookalike", stem, "advisory", "    strategy:\n      matrix:\n        tool: ['" + suffix + "']\n")}),
         0, set()),
        ("X129", "RUN-TIME LIMIT, accepted and pinned as emitted, the advisory-reusable member: an advisory job that calls a reusable workflow with `uses:`, named as the stem of the declaration's last context. The census compares the caller's literal name, which matches nothing declared, so it reads CLEAN at rc 0; at run time its checks report under names composed with the called workflow's jobs, by a rule this census infers and did not measure, and such a name can equal a declared context only where that context is written in the composed form",
         tree(add={wf("advisory-reuse"): head + "  # gate-efficacy: posture=advisory\n  caller:\n    name: " + stem + "\n    uses: ./.github/workflows/synth-00.yml\n"}),
         0, set()),
        ("X130", "UNPINNED, the tag member, the card's plant: a job claiming required under the declaration's last context whose step runs `actions/checkout@v7`. Whoever publishes the action can move a tag, so what that line runs inside the required check could change with no change to this repository; the census finds UNPINNED, naming the line",
         tree(drop=True, add={wf("unpinned-tag"): stepped("actions/checkout@v7")}),
         1, {"UNPINNED"}),
        ("X131", "SPECIFICITY for X130: the same step pinned to the full commit the `actions/checkout` release v7.0.1 resolves to, with `# v7.0.1` in a comment on the same line, the form every workflow here carries. There is no UNPINNED: CLEAN at rc 0",
         tree(drop=True, add={wf("pinned"): stepped(pin + " # v7.0.1")}),
         0, set()),
        ("X132", "UNPINNED, the comment member: the same step pinned to that full commit with no comment beside it. Neither a reader nor Dependabot can tell which release the commit stands for, so the census finds UNPINNED, under the text written for a missing release comment",
         tree(drop=True, add={wf("unpinned-comment"): stepped(pin)}),
         1, {"UNPINNED"}),
        ("X133", "UNPINNED, the branch and short-commit members: the same job with a step at `actions/checkout@main` and one at a short prefix of the pinned commit. A branch moves with every push to it, and a prefix is not a full commit, so the census finds UNPINNED on each line",
         tree(drop=True, add={wf("unpinned-branch"): stepped("actions/checkout@main", "actions/checkout@3d3c42e")}),
         1, {"UNPINNED"}),
        ("X134", "SPECIFICITY, required jobs only: an advisory job, beside the clean tree, whose step runs `actions/checkout@v7`. The census grades the `uses:` lines of a job claiming required only, so there is no UNPINNED: CLEAN at rc 0",
         tree(add={wf("unpinned-advisory"): head + "  # gate-efficacy: posture=advisory\n  docs-probe:\n    name: Docs probe\n    runs-on: ubuntu-latest\n    steps:\n      - uses: actions/checkout@v7\n      - run: 'true'\n"}),
         0, set()),
        ("X135", "DIGEST LIMIT, pinned as emitted: the same step pinned to an all-zero commit, which no release has, with `# v7.0.1` beside it. The census reads the reference's shape and the comment's presence and makes no network call, so it cannot tell that the commit is not the release its comment names: CLEAN at rc 0. A census that checked the digest would turn this red and must re-label it",
         tree(drop=True, add={wf("zero-digest"): stepped("actions/checkout@" + "0" * 40 + " # v7.0.1")}),
         0, set()),
        ("X136", "SPECIFICITY, a local action: the same job with a step at `./.github/actions/local`, which is this repository's own tree and changes only by a change to it, so the census admits it and there is no UNPINNED: CLEAN at rc 0. What the local action itself runs is not read, a limit the census states",
         tree(drop=True, add={wf("local-action"): stepped("./.github/actions/local")}),
         0, set()),
        ("X137", "UNPINNED, the docker member: the same job with a step at `docker://alpine:3` and one at that image by its sha256 digest. Dependabot does not follow a `docker://` reference, so no route keeps one current, digest or not; the census finds UNPINNED on each line, under the text written for a container reference",
         tree(drop=True, add={wf("unpinned-docker"): stepped("docker://alpine:3", "docker://alpine@sha256:" + "0" * 64)}),
         1, {"UNPINNED"}),
        ("X138", "RUN-TIME PATTERN, the negation member beside a literal `main` in `branches:`: the same job in a workflow whose `pull_request` trigger carries `branches: [main, '!main']`. GitHub documents that a negative pattern after a positive match excludes the ref, so a literal `main` does not decide the run where an entry opens with `!`; the census refuses, RUNTIME-PATTERN",
         tree(drop=True, add={wf("branches-main-negation"): "name: Synthetic\n\non:\n  pull_request:\n    branches: [main, '!main']\n\njobs:\n" + job("hygiene-v2", tenth, "required")}),
         2, set(), "RUNTIME-PATTERN"),
    ]


def _materialise(files, root):
    for rel, text in files.items():
        dest = os.path.join(root, rel)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        # `bytes` so an arm can plant a file that is not UTF-8 at all. Written
        # through the same helper as every other arm deliberately: an arm that
        # needed its own materialiser would be testing that materialiser.
        mode, kw = (("wb", {}) if isinstance(text, bytes)
                    else ("w", {"encoding": "utf-8"}))
        with open(dest, mode, **kw) as fh:
            fh.write(text)


def _census_group(out, failures):
    """Group E of the self-test: the registration census, graded arm by arm.

    Returns the census arms, so E9 can read their labels. Without PyYAML the arms
    cannot run, so the group reports itself NOT-EVALUATED and fails; it never
    reports a pass over arms it did not run.
    """
    out("")
    out("E -- the registration census: the second assertion over the same expected "
        "set, and the only one that runs with no token at all")
    c_arms = census_arms()

    armed = set()
    for arm in c_arms:
        armed |= arm[4]
    if armed != set(CENSUS_CODES):
        failures.append("E0: census code coverage is not a bijection -- unexercised={} "
                        "unemittable={}".format(sorted(set(CENSUS_CODES) - armed),
                                                sorted(armed - set(CENSUS_CODES))))
        out("  FAIL E0")
    else:
        out("  PASS E0: every code the census can emit {} is named by at least one arm, "
            "and every code an arm names is one the census can emit -- a bijection, "
            "asserted both ways".format(sorted(CENSUS_CODES)))

    named = set(arm[5] for arm in c_arms if len(arm) > 5 and arm[5])
    if named != set(REFUSAL_CODES):
        failures.append("E10: refusal coverage is not a bijection -- unexercised={} "
                        "unemittable={}".format(sorted(set(REFUSAL_CODES) - named),
                                                sorted(named - set(REFUSAL_CODES))))
        out("  FAIL E10")
    else:
        out("  PASS E10: every refusal the census can emit is named by at least one arm, "
            "and every refusal an arm names is one it can emit -- a bijection, asserted "
            "both ways")

    controls = [a for a in c_arms if a[3] == 0]
    if not controls:
        failures.append("E1: no census arm reaches rc 0 -- every failing arm is equally "
                        "satisfied by a census that rejects everything")
        out("  FAIL E1")
    else:
        out("  PASS E1: {} arm(s) reach rc 0, so the failing arms below are measurements "
            "rather than the output of an always-fail census".format(len(controls)))

    try:
        _load_yaml()
    except Exception as exc:
        failures.append("E: NOT-EVALUATED -- the census arms need PyYAML, and loading "
                        "it failed under {} ({}: {}); this is not a clean "
                        "result".format(sys.executable, type(exc).__name__, exc))
        out("  FAIL E: NOT-EVALUATED -- the census arms need PyYAML, and this "
            "interpreter has none. This is not a clean result.")
        return c_arms

    seen = {}
    for arm in c_arms:
        aid, what, files, want_rc, want_codes = arm[:5]
        want_refusals = [arm[5]] if len(arm) > 5 and arm[5] else []
        load = arm[6] if len(arm) > 6 else _load_yaml
        with tempfile.TemporaryDirectory(prefix="prc-census-") as root:
            _materialise(files, root)
            rc, jobs, findings, refusals, _version = census_verdict(root, load)
            with open(os.devnull, "w") as sink:
                printed = run_census(root, stream=sink, load=load)
        seen[aid] = (jobs, refusals)
        got = set(f[0] for f in findings)
        got_refusals = sorted(set(r[1] for r in refusals))
        if (rc, got, got_refusals, printed) != (want_rc, want_codes, want_refusals, want_rc):
            failures.append("{}: rc {} codes {} refusing {} (printed rc {}) -- want rc {} "
                            "codes {} refusing {}".format(
                                aid, rc, sorted(got), got_refusals, printed, want_rc,
                                sorted(want_codes), want_refusals))
            out("  FAIL {}: rc {} on {} refusing {} -- want rc {} on {} refusing {} -- "
                "{}".format(aid, rc, sorted(got), got_refusals, want_rc,
                            sorted(want_codes), want_refusals, what))
        else:
            out("  PASS {}: rc {} on exactly {} -- {}".format(
                aid, rc, ",".join(sorted(want_codes) + want_refusals) or "no findings",
                what))

    # E2: the control arm grades the whole baseline, one job per declared context
    # and the one deliberately advisory job.
    n = len(seen["X0"][0])
    if n != EXPECTED_COUNT + 1:
        failures.append("E2: the control arm graded {} job(s), want {} -- a control "
                        "over a degenerate population proves nothing".format(
                            n, EXPECTED_COUNT + 1))
        out("  FAIL E2")
    else:
        out("  PASS E2: the control arm grades {} job(s) -- {} declared contexts plus "
            "one deliberately advisory job".format(n, EXPECTED_COUNT))

    # E3: a job indented four spaces is read as a job.
    n = len(seen["X9"][0])
    if n != EXPECTED_COUNT + 2:
        failures.append("E3: the four-space arm read {} job(s), want {}".format(
            n, EXPECTED_COUNT + 2))
        out("  FAIL E3")
    else:
        out("  PASS E3: the four-space arm reads {} job(s), the four-space job "
            "among them".format(n))

    # E4: a quoted job key is read as the job it names, under both quoting characters.
    for aid, rel in (("X13", ".github/workflows/synth-quoted.yml"),
                     ("X14", ".github/workflows/synth-squoted.yml")):
        keys = sorted(j["key"] for j in seen[aid][0] if j["file"] == rel)
        if keys != ["new-suite"]:
            failures.append("E4/{}: read key(s) {} -- want ['new-suite']".format(aid, keys))
            out("  FAIL E4/{}".format(aid))
        else:
            out("  PASS E4/{}: the quoted-key file reads as exactly ['new-suite']".format(aid))

    # E11: a refused file does not stop the rest of the tree from being read, so a
    # per-file refusal is told apart from X8's empty population.
    jobs, refusals = seen["X81"]
    codes = [(r[0], r[1]) for r in refusals]
    if len(jobs) != EXPECTED_COUNT + 1 or codes != [(".github/workflows/synth-bad.yml",
                                                     "UNPARSEABLE")]:
        failures.append("E11: X81 read {} job(s) and refused {} -- want {} job(s) and "
                        "the one unparseable file".format(len(jobs), codes,
                                                          EXPECTED_COUNT + 1))
        out("  FAIL E11")
    else:
        out("  PASS E11: X81 refuses the one file it cannot parse after reading the "
            "other {} job(s) -- a partly-read tree, not X8's empty one".format(len(jobs)))

    # E12: a comment line is the scanner's decision. In X74's file the line that
    # begins with `#` inside a quoted scalar is content, and the genuine marker is a
    # comment.
    yaml = _load_yaml()
    text = [a for a in c_arms if a[0] == "X74"][0][2][".github/workflows/synth-hash-cont.yml"]
    lines = _RE_BREAK.split(text)
    comments = _comment_lines(yaml, text, lines)
    inside = [i for i, ln in enumerate(lines)
              if ln.startswith('  # gate-efficacy: posture=required "')]
    genuine = [i for i, ln in enumerate(lines) if ln == "  # gate-efficacy: posture=advisory"]
    if len(inside) != 1 or len(genuine) != 1 or inside[0] in comments or \
            genuine[0] not in comments:
        failures.append("E12: in X74's file the scalar line {} and the genuine marker "
                        "{} were read as comment={} and comment={}".format(
                            inside, genuine, [i in comments for i in inside],
                            [i in comments for i in genuine]))
        out("  FAIL E12")
    else:
        out("  PASS E12: in X74's file the `#`-leading line inside a quoted scalar is "
            "content and the genuine marker is a comment -- the scanner decides, not a "
            "pattern over the line")

    # E13: each kind of line UNPINNED reports reaches the text written for that kind,
    # on the line the step sits on. The arms above grade codes only, so without this
    # a missing release comment or a container reference could fall back to the
    # moving-reference text, whose remedy does not apply to it, and every arm would
    # still pass. The three texts must also differ from one another.
    kinds = ("UNPINNED", "UNPINNED-COMMENT", "UNPINNED-DOCKER")
    kind_texts = [FINDING_TEXT.get(k) for k in kinds]
    distinct = None not in kind_texts and len(set(kind_texts)) == len(kinds)
    want_kinds = {"X130": [(12, "UNPINNED")],
                  "X132": [(12, "UNPINNED-COMMENT")],
                  "X133": [(12, "UNPINNED"), (13, "UNPINNED")],
                  "X137": [(12, "UNPINNED-DOCKER"), (13, "UNPINNED-DOCKER")]}
    for aid in sorted(want_kinds):
        jobs = seen[aid][0]
        rows = [r for j in jobs for r in j.get("unpinned", ())]
        got = [(line, kind) for line, _shown, kind in rows]
        whys = [f[3] for f in census_findings(jobs) if f[0] == "UNPINNED"]
        owed = [FINDING_TEXT[kind].format(line=line, uses=shown)
                for line, shown, kind in rows if kind in FINDING_TEXT]
        if not distinct:
            failures.append("E13/{}: the texts for {} are missing or not distinct, "
                            "so a kind of unpinned line has no text of its "
                            "own".format(aid, list(kinds)))
            out("  FAIL E13/{}".format(aid))
        elif got != want_kinds[aid]:
            failures.append("E13/{}: read (line, kind) {} -- want {}".format(
                aid, got, want_kinds[aid]))
            out("  FAIL E13/{}".format(aid))
        elif whys != owed:
            failures.append("E13/{}: the findings print {} -- want the text written "
                            "for each kind, {}".format(aid, whys, owed))
            out("  FAIL E13/{}".format(aid))
        else:
            out("  PASS E13/{}: UNPINNED reads {} and prints the text written for "
                "each kind, on the line it names".format(aid, got))
    return c_arms


def self_test(stream=sys.stdout):
    def out(msg):
        stream.write(msg + "\n")

    failures = []
    out("=" * 78)
    out("SELF-TEST -- offline. No network, no gh, no token. It reads one file of "
        "this repository: SECURITY.md.")
    out("=" * 78)

    arms, positive = assertion_arms()

    # -- vacuity guard ----------------------------------------------------
    canonical = [a for a in arms if a[0] in
                 ("S0", "S1", "S2", "S3", "S4", "S5", "S6")]
    out("")
    out("V -- vacuity guards")
    if len(canonical) != 7:
        failures.append("V1: canonical matrix is {} arms, want 7".format(len(canonical)))
        out("  FAIL V1")
    else:
        out("  PASS V1: the canonical matrix is 7 degenerate arms (S0-S6), the "
            "shape this tool's design was validated against")
    if len(arms) != 11:
        failures.append("V2: {} degenerate arms, want 11".format(len(arms)))
        out("  FAIL V2")
    else:
        out("  PASS V2: 11 degenerate arms in total (7 canonical + 4 supplementary), "
            "1 positive arm")

    armed = set()
    for arm in arms:
        armed |= arm[4]
    emittable = set(EMITTABLE)
    if armed != emittable:
        failures.append("V3: conjunct coverage is not a bijection -- "
                        "unexercised={} unemittable={}".format(
                            sorted(emittable - armed), sorted(armed - emittable)))
        out("  FAIL V3")
    else:
        out("  PASS V3: every conjunct the evaluator can emit {} is named by at "
            "least one arm, and every conjunct an arm names is one the evaluator "
            "can emit -- a bijection, asserted both ways".format(sorted(emittable)))

    # -- A: the degenerate matrix -----------------------------------------
    out("")
    out("A -- degenerate inputs: each must FAIL, and must fail for the stated reason")
    for aid, what, raw, want_rc, want_c in arms:
        rc, failed, _ = evaluate(raw)
        got_c = set(failed) if rc != 2 else {"C0"}
        if rc == 0:
            failures.append("{}: PASSED, and it must not ({})".format(aid, what))
            out("  FAIL {}: reached PASS -- {}".format(aid, what))
        elif rc != want_rc:
            failures.append("{}: rc {} != {}".format(aid, rc, want_rc))
            out("  FAIL {}: rc {}, want {}".format(aid, rc, want_rc))
        elif got_c != want_c:
            failures.append("{}: conjuncts {} != {}".format(aid, sorted(got_c), sorted(want_c)))
            out("  FAIL {}: failed on {}, want exactly {}".format(
                aid, sorted(got_c), sorted(want_c)))
        else:
            out("  PASS {}: rc {} on exactly {} -- {}".format(
                aid, rc, ",".join(sorted(want_c)), what))

    # -- B: the positive arm ----------------------------------------------
    out("")
    out("B -- the positive arm: the control that the assertion is not always-fail")
    pid, pwhat, praw, pwant, _ = positive
    prc, pfailed, plines = evaluate(praw)
    if prc != pwant:
        failures.append("{}: rc {} != {} ({})".format(pid, prc, pwant, ";".join(pfailed)))
        out("  FAIL {}: rc {}, want {} -- {}".format(pid, prc, pwant, ";".join(plines)))
    else:
        out("  PASS {}: rc 0 -- {}. Without this arm every A result above is "
            "satisfied by an assertion that rejects everything".format(pid, pwhat))

    # -- C: conjunct removal ----------------------------------------------
    out("")
    out("C -- conjunct removal: remove the conjuncts an arm names and it must flip "
        "to PASS, which is what makes each conjunct load-bearing rather than decorative")
    skipped = []
    for aid, what, raw, _rc, want_c in arms:
        if "C0" in want_c:
            skipped.append(aid)
            continue
        rc_off, failed_off, _ = evaluate(raw, disabled=frozenset(want_c))
        if rc_off != 0:
            failures.append("{}: still fails on {} with {} removed -- the arm is "
                            "not bound to the conjuncts it names".format(
                                aid, sorted(failed_off), sorted(want_c)))
            out("  FAIL {}: with {} removed it still fails on {}".format(
                aid, sorted(want_c), sorted(failed_off)))
        else:
            out("  PASS {}: removing {} flips it to PASS, so nothing else was "
                "incidentally catching it".format(aid, ",".join(sorted(want_c))))
    out("  DECLARED EXCLUSION: {} are C0 structural arms -- C0 is a precondition, "
        "not a removable conjunct, so the removal matrix does not cover them. "
        "Stated rather than silently skipped.".format(",".join(skipped)))

    # -- D: orchestrator guard arms ---------------------------------------
    out("")
    out("D -- orchestrator guards: the capture refusal, asserted rather than coded")
    for gid, what, script, confirm, want_rc, want_writes in guard_arms():
        tmp = tempfile.mkdtemp(prefix="prc-selftest-")
        log = []
        with open(os.devnull, "w") as sink:
            rc = run_apply(repo="owner/name", branch="main", staging=tmp,
                           confirm=confirm, fetch=_fetcher(script),
                           write=_rec_writer(log), stream=sink,
                           run_self_test=False)
        if rc != want_rc or len(log) != want_writes:
            failures.append("{}: rc {} writes {} -- want rc {} writes {}".format(
                gid, rc, len(log), want_rc, want_writes))
            out("  FAIL {}: rc {} / {} write(s) -- want rc {} / {} write(s) -- {}".format(
                gid, rc, len(log), want_rc, want_writes, what))
        else:
            out("  PASS {}: rc {} and {} write(s) attempted -- {}".format(
                gid, rc, len(log), what))

    # -- H: the rollback --------------------------------------------------
    # Every arm runs inside its own try, and a raise is a graded FAIL, so a
    # restore defect that throws cannot end the self-test before groups E and F
    # report.
    out("")
    out("H -- the rollback: --restore driven through injected I/O, on the narrow "
        "path, verified against what it wrote")
    for hid, what, drive in restore_arms():
        try:
            problems, summary = drive()
        except Exception as exc:                   # noqa: BLE001 - a raise is graded
            problems, summary = ["raised {} ({})".format(type(exc).__name__, exc)], ""
        if problems:
            failures.append("{}: {}".format(hid, "; ".join(problems)))
            out("  FAIL {}: {} -- {}".format(hid, "; ".join(problems), what))
        else:
            out("  PASS {}: {} -- {}".format(hid, summary, what))

    # -- J, N, K, M: the registration, the de-registration, their keyed scope
    # check, and the seam
    # Each arm looks its function up by name and runs inside its own try, so a
    # mode that does not exist is a graded FAIL and never a traceback that ends
    # the self-test before groups E and F report.
    for header, group_arms in (
            ("J -- the registration mode: --register driven through injected I/O",
             register_arms()),
            ("N -- the de-registration mode: --deregister driven through injected I/O",
             deregister_arms()),
            ("K -- the keyed scope check, for a registration and a de-registration, "
             "by context name across checks and contexts", scope_arms()),
            ("M -- register-then-restore, register-then-apply, deregister-then-restore "
             "and the rename walk: each mode's rollback and next step, on one "
             "stateful host", seam_arms())):
        out("")
        out(header)
        for aid, what, drive in group_arms:
            try:
                problems, summary = drive()
            except Exception as exc:               # noqa: BLE001 - a raise is graded
                problems, summary = ["raised {} ({})".format(type(exc).__name__, exc)], ""
            if problems:
                failures.append("{}: {}".format(aid, "; ".join(problems)))
                out("  FAIL {}: {} -- {}".format(aid, "; ".join(problems), what))
            else:
                out("  PASS {}: {} -- {}".format(aid, summary, what))

    c_arms = _census_group(out, failures)

    # E9 guards the census's TEXT rather than its verdicts: the limit block,
    # every docstring in this module and every arm label must not write a
    # number in front of a class, a way, a mechanism or a member. The comment
    # above `_CENSUS_LIMIT` says why the rule is enforced rather than stated.
    # E9/controls runs first and is what makes a clean E9 a measurement: the
    # detector must fire on every planted count -- the count the limit block
    # itself once shipped among them -- and on none of the near-misses, so a
    # detector that matches nothing cannot pass. Its reach is stated rather
    # than implied: it does not see a count written after its noun, as an
    # ordinal, by anaphora ("that pair") or as "twice", a count in a comment,
    # or any noun outside those four. It reads every text the census prints,
    # because each is a module constant -- REFUSAL_TEXT, REFUSAL_REMEDY,
    # NO_PARSER_REMEDY, FINDING_TEXT, MARKER_NOTE, CENSUS_PRINT, CENSUS_REMEDY --
    # rather than a string built inside a function. It goes red wherever
    # --self-test runs: in CI, where the census step runs it on every pull
    # request, and in --plan, --apply, --register and --deregister, which refuse
    # at exit 5.
    planted = ("They come apart two further ways, and naming only the first",
               "Three mechanisms for that are measured",
               "and the three classes that still escape both the reader",
               "Two members are pinned so far", "the 2 further ways",
               "both mechanisms close separately", "a pair of ways",
               "CLASS P, the second of two members",
               "it is one of three mechanisms")
    near_misses = ("5 of 5 members refused", "9 out of 9 members read",
                   "NAME AXIS, the THIRD mechanism",
                   "both parsers read as one job. Each mechanism closes separately",
                   "Six arms for six presentations rather than one for the class",
                   "Every open class named below is one measured instance")
    blind = [p for p in planted if not _open_counts(p)]
    loose = [p for p in near_misses if _open_counts(p)]
    if blind or loose:
        failures.append("E9/controls: the detector missed {} and fired on {} -- a "
                        "clean E9 would measure nothing".format(blind, loose))
        out("  FAIL E9/controls: missed {} planted count(s), fired on {} "
            "near-miss(es)".format(len(blind), len(loose)))
    else:
        out("  PASS E9/controls: the detector fires on each of the {} planted "
            "counts, the count the limit block once shipped among them, and on "
            "none of the {} near-misses -- a closed count, an ordinal, and a "
            "number and a noun in different sentences or joined by a function "
            "word".format(len(planted), len(near_misses)))

    texts = [("the limit block", " ".join(_CENSUS_LIMIT)),
             ("the module docstring", globals().get("__doc__") or "")]
    texts += [("{}()'s docstring".format(nm), obj.__doc__ or "")
              for nm, obj in sorted(globals().items())
              if hasattr(obj, "__code__")
              and getattr(obj, "__module__", None) == __name__]
    texts += [("arm {}'s label".format(a[0]), a[1])
              for a in list(arms) + [positive] + list(guard_arms()) + list(c_arms)
              + list(restore_arms()) + list(register_arms())
              + list(deregister_arms()) + list(scope_arms()) + list(seam_arms())]
    texts += [("census text {} {}".format(table, key), value)
              for table, entries in (("REFUSAL_TEXT", REFUSAL_TEXT),
                                     ("REFUSAL_REMEDY", REFUSAL_REMEDY),
                                     ("NO_PARSER_REMEDY", NO_PARSER_REMEDY),
                                     ("FINDING_TEXT", FINDING_TEXT),
                                     ("MARKER_NOTE", MARKER_NOTE),
                                     ("CENSUS_PRINT", CENSUS_PRINT))
              for key, value in sorted(entries.items())]
    texts.append(("the census remedy block", " ".join(CENSUS_REMEDY)))
    texts += [("F control {}".format(cid), what) for cid, what, _want in SECURITY_CONTROLS]
    present = set(w for w, t in texts if t.strip())
    hollow = sorted(set(("the limit block", "the module docstring",
                         "census_scan()'s docstring")) - present)
    hits = [(w, h) for w, t in texts for h in _open_counts(t)]
    if hollow:
        failures.append("E9: nothing to scan in {} -- docstrings stripped (python "
                        "-OO) or missing, so this arm cannot vouch for them".format(
                            ", ".join(hollow)))
        out("  FAIL E9: nothing to scan in {}".format(", ".join(hollow)))
    elif hits:
        for where, hit in hits:
            failures.append("E9: {} writes {!r}, a count of an open set -- state "
                            "the members as instances, or write a closed count "
                            "as a tally in numerals, 5 of 5".format(where, hit))
            out("  FAIL E9: {} writes {!r}".format(where, hit))
    else:
        out("  PASS E9: no text E9 reads -- the limit block, every text the census "
            "prints, every docstring in this module and every arm label, {} texts "
            "scanned -- writes a number in front of a class, a way, a mechanism or a "
            "member".format(len(texts)))

    _security_group(out, failures)

    out("")
    out("-" * 78)
    if failures:
        out("SELF-TEST FAILED -- {} arm(s):".format(len(failures)))
        for f in failures:
            out("  " + f)
        return 1
    out("SELF-TEST PASSED -- 11 degenerate arms all failed on exactly their named "
        "conjuncts, the positive arm passed, every named conjunct is individually "
        "load-bearing, every capture failure refused the write, the write path "
        "admitted only the narrow sub-resource's shape, the restore wrote to and "
        "read back the narrow sub-resource, sent the payload its capture composes, "
        "left no copy of that body behind when its output failed, and refused "
        "every rollback artifact it could not vouch for, a second capture refused "
        "to replace an earlier rollback point or one it could not key, and named "
        "--restore as the remedy only where --restore reads that file, the "
        "registration mode added exactly the named contexts, carried "
        "every other live entry as it was, refused every live set and every "
        "naming it does not admit, exited 0 only where --assert held, and "
        "reported a landed write on a stream that cannot encode its text, the "
        "de-registration mode removed exactly the named contexts, carried every "
        "other live entry and strict as they were, refused every name the live set "
        "does not carry and every naming it does not admit, never reported a "
        "removal its read-back did not show, and printed the hand path wherever it "
        "refused at exit 5 or 3, the "
        "keyed scope check failed every change beside the contexts named, "
        "register-then-restore returned the host to its capture, "
        "deregister-then-restore did the same, the rename walk ended with the "
        "declaration live and pinned, the --apply that "
        "NOT PINNED names pinned every carried entry from a fresh staging "
        "directory and failed a write that moved anything else, the registration "
        "census graded every arm the stated way with a control that reached rc 0, "
        "SECURITY.md's required-check list is set-equal to CONTEXT_ORDER in both "
        "directions, and no text E9 reads counts an open set.")
    return 0


# ==========================================================================
# Live modes
# ==========================================================================

def _write_line(stream, msg):
    """Write one line of a live mode's output, replacing what the stream cannot
    encode rather than raising.

    The ruled NOT PINNED text carries an em dash, and an error the host returns
    can carry anything, while an operator's stdout may be ASCII or Latin-1. A
    mode that has already written must still report how the write ended, so a
    character the stream cannot encode is replaced and never ends the run in a
    traceback.
    """
    line = msg + "\n"
    try:
        stream.write(line)
    except UnicodeEncodeError:
        encoding = getattr(stream, "encoding", None) or "ascii"
        try:
            line = line.encode(encoding, "replace").decode(encoding)
        except LookupError:
            line = line.encode("ascii", "replace").decode("ascii")
        stream.write(line)


def run_apply(repo, branch, staging, confirm, fetch=gh_fetch_json,
              write=gh_patch_json, stream=sys.stdout, run_self_test=True):
    """capture -> drift-check -> compose -> [write] -> read-back assert -> scope diff.

    `fetch` and `write` are injected so the self-test can drive every branch of
    this function with no network and count the writes it attempted.
    """
    def out(msg):
        _write_line(stream, msg)

    if run_self_test:
        if self_test(stream) != 0:
            out("ABORT: the self-test did not pass, so this tool is not trusted "
                "to grade a live write.")
            return 5

    prot_path, rsc_path = protection_paths(repo, branch)
    patch_f = os.path.join(staging, "rsc-PATCH.json")
    restore_f = os.path.join(staging, "rsc-RESTORE.json")
    post_full_f = os.path.join(staging, "prot-POST.json")

    # 1. CAPTURE. This is the precondition, not a courtesy.
    out("[1/6] capture -- the rollback artifact, before anything is written")
    try:
        pre_full, pre_rsc = capture_rollback_point(fetch, prot_path, rsc_path, staging)
    except CaptureRefused as exc:
        out("CAPTURE REFUSED: {}".format(exc))
        out("Nothing was written. Branch protection has no restore API, so without "
            "a verified pre-change artifact this change would be recoverable only "
            "from memory. Act on the reason above and re-run.")
        return 3
    out("      prot-PRE.json  sha256(canonical) = {}".format(canonical_digest(pre_full)))
    out("      rsc-PRE.json   sha256(canonical) = {}".format(canonical_digest(pre_rsc)))

    # The restore payload is written NOW, from the captured artifact, so the
    # rollback exists on disk before the write rather than after it.
    with open(restore_f, "w", encoding="utf-8") as fh:
        json.dump(compose_restore(pre_rsc), fh, indent=2)
    out("      rsc-RESTORE.json written -- rollback payload, app_id nulls preserved")

    # 2. DRIFT GUARD.
    checks, _strict = sub_checks(pre_rsc)
    live_names = set(c.get("context") for c in checks)
    out("[2/6] drift guard -- the live context set against the expected set")
    if live_names != EXPECTED_CONTEXTS:
        out("ABORT: the required-context set has drifted.")
        out("       missing    = {}".format(sorted(EXPECTED_CONTEXTS - live_names)))
        out("       unexpected = {}".format(sorted(live_names - EXPECTED_CONTEXTS)))
        out("Nothing was written. A set that changed is a set a person has to look "
            "at: re-derive CONTEXT_ORDER, re-run --self-test, and reconcile "
            "SECURITY.md's Branch Protection Posture record in the same change. A "
            "declared context the live set lacks is added with --register; a live "
            "context outside CONTEXT_ORDER is removed with --deregister.")
        return 4
    out("      {} contexts, set-equal to the expected set".format(len(checks)))

    # 3. IS THE WRITE EVEN NEEDED?
    out("[3/6] pre-state assertion")
    pre_rc, _pre_failed, pre_lines = evaluate(json.dumps(pre_rsc))
    for line in pre_lines:
        out("      " + line)
    if pre_rc == 0:
        out("ALREADY PINNED -- the end state already holds. Nothing was written.")
        return 0

    # 4. COMPOSE, from the live read.
    out("[4/6] compose the payload from the live read")
    payload = compose_payload(pre_rsc)
    if len(payload["checks"]) != EXPECTED_COUNT or \
            any(c["app_id"] != APP_ID for c in payload["checks"]):
        out("ABORT: composed payload failed its own shape check. Nothing was written.")
        return 1
    with open(patch_f, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, indent=2)
    out("      rsc-PATCH.json -- {} contexts, every app_id int {}".format(
        len(payload["checks"]), APP_ID))

    if not confirm:
        out("STOPPING BEFORE THE WRITE -- --confirm-write was not given.")
        out("Everything above ran; nothing was written. Re-run with --confirm-write "
            "to perform the one non-git-reversible action in this change.")
        return 6

    # 5. WRITE -- narrow endpoint only.
    out("[5/6] PATCH {} (narrow sub-resource; never PUT .../protection)".format(rsc_path))
    ok, _text, err = write(rsc_path, patch_f)
    if not ok:
        out("WRITE FAILED: {}".format(err))
        out("Restore from {} if the branch is in a partial state.".format(restore_f))
        return 7

    # 6. FRESH read-back, then the scope diff.
    out("[6/6] fresh read-back and scope-containment diff")
    ok, text, err = fetch(rsc_path)
    if not ok:
        out("READ-BACK FAILED: {} -- the write is UNVERIFIED.".format(err))
        return 7
    rc, _failed, lines = evaluate(text)
    for line in lines:
        out("      " + line)
    if rc != 0:
        out("The post-write state does not satisfy the assertion. Restore from {}."
            .format(restore_f))
        return rc

    try:
        post_full = capture(fetch, prot_path, post_full_f, "post-change protection")
    except CaptureRefused as exc:
        out("      post-capture unavailable ({}) -- the four conjuncts held, but "
            "the scope-containment diff could not be run.".format(exc))
        return 1
    diff = scope_diff(pre_full, post_full)
    pinning, expected = pin_leaves(pre_full)
    out("      differing leaves: {}".format(len(diff)))
    for k, v in diff:
        out("        {} = {!r}".format(k, v))
    if set(diff) != expected:
        out("SCOPE VIOLATION: the write changed something other than the app_id of "
            "each entry it pinned -- {} differing leaves, want {}, two for each of {}. "
            "Restore from {}.".format(len(diff), len(expected), pinning, restore_f))
        return 1
    out("      {} differing leaves, two for each entry pinned, every one that entry's "
        "app_id -- {}; no sibling protection setting moved".format(
            len(diff), ", ".join(pinning)))
    out("DONE -- the required-context set is pinned, and the write is scope-contained.")
    return 0


def run_register(repo, branch, staging, names, confirm, fetch=gh_fetch_json,
                 write=gh_patch_json, stream=sys.stdout, run_self_test=True):
    """self-test -> capture -> admission -> compose -> [write] -> read-back -> scope check.

    It adds the declared contexts the live set lacks, and only when the operator
    has named exactly those. The payload is composed from the delta this function
    derives; the scope check is graded against the names the operator gave, so
    the write and its check stand on separate sources that must agree before
    anything is written. The module docstring's --register entry states what it
    admits, what each exit code means and when to run it. `fetch` and `write` are
    injected so the self-test drives every branch with no network.
    """
    def out(msg):
        _write_line(stream, msg)

    if run_self_test:
        if self_test(stream) != 0:
            out("ABORT: the self-test did not pass, so this tool is not trusted "
                "to grade a live write.")
            return 5

    names = list(names or [])
    prot_path, rsc_path = protection_paths(repo, branch)
    patch_f = os.path.join(staging, "rsc-PATCH.json")
    restore_f = os.path.join(staging, "rsc-RESTORE.json")
    post_full_f = os.path.join(staging, "prot-POST.json")

    # 1. CAPTURE, through the helper every capturing mode shares.
    out("[1/7] capture -- the rollback artifact, before anything is written")
    try:
        pre_full, pre_rsc = capture_rollback_point(fetch, prot_path, rsc_path, staging)
    except CaptureRefused as exc:
        out("CAPTURE REFUSED: {}".format(exc))
        out("Nothing was written. Branch protection has no restore API, so without "
            "a verified pre-change artifact this change would be recoverable only "
            "from memory. Act on the reason above and re-run.")
        return 3
    out("      prot-PRE.json  sha256(canonical) = {}".format(canonical_digest(pre_full)))
    out("      rsc-PRE.json   sha256(canonical) = {}".format(canonical_digest(pre_rsc)))
    # Written before admission, as --apply writes it, so a refused or interrupted
    # run leaves a pair --restore's provenance check accepts.
    with open(restore_f, "w", encoding="utf-8") as fh:
        json.dump(compose_restore(pre_rsc), fh, indent=2)
    out("      rsc-RESTORE.json written -- the rollback payload, from the capture")

    # 2. ADMISSION.
    # A rule over an enumeration (CLAUDE.md § Rules over an enumeration): the
    # criterion, the order of the tests and what an unnamed state resolves to are
    # stated here.
    # Criterion: the write is admitted when the live set read at capture holds no
    # context twice, holds nothing outside CONTEXT_ORDER, and the contexts named
    # are exactly CONTEXT_ORDER minus the live set, which is not empty.
    # Precedence, the first test that holds decides:
    #   (1) the capture is refused -> exit 3 (above);
    #   (2) the live set holds a context twice -> exit 4;
    #   (3) it holds a context outside CONTEXT_ORDER -> exit 4, since this mode never
    #       removes one; where (2) and (3) both hold both are printed, and the exit
    #       is the same;
    #   (4) the delta is empty: where every context named is live, nothing is
    #       written -- exit 0 when the live set passes the --assert conjuncts, and
    #       exit 1, naming --apply, when it fails them only on entries not pinned to
    #       APP_ID; otherwise exit 4;
    #   (5) the contexts named differ from the delta -> exit 4, printing each side;
    #   (6) admitted.
    # The refusals come before (4), so a live set that cannot be registered is
    # never reported as already registered. Exit 0 means the branch passes the
    # --assert conjuncts, after a write or with nothing to add.
    # An unnamed state, one the tests above do not admit, is refused at exit 4. An
    # app_id that is not the integer APP_ID is not a test here: a live entry is
    # carried over as it is read, and --apply pins it afterwards.
    checks, strict = sub_checks(pre_rsc)
    live = [c.get("context") if isinstance(c, dict) else None for c in checks]
    unpinned = [str(c.get("context")) for c in checks
                if isinstance(c, dict) and not _pinned(c.get("app_id"))]
    out("[2/7] admission -- the live set, and the contexts named, against "
        "CONTEXT_ORDER")
    twice = sorted(set(str(n) for n in live if live.count(n) > 1))
    outside = sorted(set(str(n) for n in live if n not in EXPECTED_CONTEXTS))
    if twice or outside:
        out("REFUSED: the live set is not one --register admits.")
        if twice:
            out("       listed more than once = {}".format(twice))
        if outside:
            out("       outside CONTEXT_ORDER = {}".format(outside))
        out("Nothing was written. This mode adds declared contexts and never removes "
            "one: a live context CONTEXT_ORDER does not carry is removed with "
            "--deregister; a live set that lists a context twice is mended by an "
            "edit this tool does not make.")
        return 4
    delta = [c for c in CONTEXT_ORDER if c not in live]
    if not delta:
        stray = sorted(set(names) - set(live))
        rc, failed, _lines = evaluate(json.dumps(pre_rsc))
        if stray:
            out("REFUSED: every declared context is already live, and the contexts "
                "named include {}, which CONTEXT_ORDER does not carry.".format(stray))
            out("Nothing was written.")
            return 4
        if rc == 0:
            out("ALREADY REGISTERED -- every declared context is live and pinned. "
                "Nothing was written.")
            return 0
        if unpinned and set(failed) <= {"C3", "C4"}:
            out("NOTHING TO REGISTER — NOT PINNED: {}; run --apply next".format(
                ", ".join(unpinned)))
            out("Every declared context is live and nothing was written, but the "
                "entries above are not pinned to APP_ID, so --assert fails on them "
                "until --apply pins them.")
            return 1
        out("REFUSED: the live set fails the --assert conjuncts {} in a way this "
            "mode does not admit. Nothing was written.".format(sorted(failed)))
        return 4
    if sorted(names) != sorted(delta):
        out("REFUSED: the contexts named are not the declared contexts the live set "
            "lacks.")
        out("       named, not to be added = {}".format(sorted(set(names) - set(delta))))
        out("       to be added, not named = {}".format(sorted(set(delta) - set(names))))
        repeated = sorted(set(n for n in names if names.count(n) > 1))
        if repeated:
            out("       named more than once   = {}".format(repeated))
        out("Nothing was written. Name each declared context the live set lacks, once, "
            "exactly as CONTEXT_ORDER spells it.")
        return 4
    out("      admitted: {} to add -- {}".format(len(delta), delta))

    # 3. COMPOSE: the live entries as read, then the delta at APP_ID. Never
    # POST .../contexts, which produces an unpinned context by construction.
    out("[3/7] compose -- the live entries as read, then each context to add at "
        "APP_ID")
    payload = {"strict": strict,
               "checks": [{"context": c.get("context"), "app_id": c.get("app_id")}
                          for c in checks]
                         + [{"context": c, "app_id": APP_ID} for c in delta]}
    if len(payload["checks"]) != EXPECTED_COUNT or \
            set(c["context"] for c in payload["checks"]) != EXPECTED_CONTEXTS:
        out("ABORT: composed payload failed its own shape check. Nothing was written.")
        return 1
    with open(patch_f, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, indent=2)
    out("      rsc-PATCH.json -- {} contexts: {} carried as read, {} added at "
        "APP_ID".format(len(payload["checks"]), len(checks), len(delta)))

    if not confirm:
        out("STOPPING BEFORE THE WRITE -- --confirm-write was not given.")
        out("Everything above ran; nothing was written. Re-run with --confirm-write "
            "to perform the one non-git-reversible action in this change.")
        return 6

    # 4. WRITE -- narrow endpoint only.
    out("[4/7] PATCH {} (narrow sub-resource; never PUT .../protection, never POST "
        ".../contexts)".format(rsc_path))
    ok, _text, err = write(rsc_path, patch_f)
    if not ok:
        out("WRITE FAILED: {}".format(err))
        out("Restore from {} if the branch is in a partial state.".format(restore_f))
        return 7

    # 5. FRESH read-back: equal to the payload, then the --assert conjuncts.
    out("[5/7] fresh read-back -- it must equal the payload written, then pass the "
        "--assert conjuncts")
    ok, text, err = fetch(rsc_path)
    if not ok:
        out("READ-BACK FAILED: {} -- the write is UNVERIFIED.".format(err))
        return 7
    try:
        got = _restore_key(json.loads(text))
    except ValueError as exc:
        out("READ-BACK FAILED: it does not parse ({}) -- the write is "
            "UNVERIFIED.".format(exc))
        return 7
    if got is None:
        out("READ-BACK FAILED: it carries no checks array of named contexts -- the "
            "write is UNVERIFIED.")
        return 7
    want = _restore_key(payload)
    if got != want:
        out("REGISTRATION NOT VERIFIED -- the read-back differs from the payload "
            "written.")
        if got[0] != want[0]:
            out("  strict: written {}, read back {}".format(
                json.dumps(want[0]), json.dumps(got[0])))
        out("  written only:   {}".format(sorted(set(want[1]) - set(got[1]))))
        out("  read back only: {}".format(sorted(set(got[1]) - set(want[1]))))
        out("Restore from {}.".format(restore_f))
        return 1
    rc, failed, lines = evaluate(text)
    for line in lines:
        out("      " + line)
    if rc != 0 and (rc == 2 or set(failed) - {"C3", "C4"} or not unpinned):
        out("REGISTRATION NOT VERIFIED -- the read-back fails the --assert conjuncts "
            "{}, and not only on an entry carried over unpinned. Restore from "
            "{}.".format(sorted(failed), restore_f))
        return 1

    # 6. The post-change capture, then 7. the scope check, keyed by name.
    out("[6/7] post-change capture -- the full protection object")
    try:
        post_full = capture(fetch, prot_path, post_full_f, "post-change protection")
    except CaptureRefused as exc:
        out("      post-capture unavailable ({}) -- the read-back held, but the scope "
            "check could not be run.".format(exc))
        return 1
    out("[7/7] scope check -- keyed by context name across checks and contexts")
    ok, problems, notes = registration_scope(pre_full, post_full, names)
    for note in notes:
        out("      " + note)
    for problem in problems:
        out("      " + problem)
    if not ok:
        out("SCOPE VIOLATION: the write changed something other than adding the "
            "contexts named. Restore from {}.".format(restore_f))
        return 1
    out("      added exactly {}; no other context and no sibling setting "
        "moved".format(names))
    if rc != 0:
        out("REGISTERED — NOT PINNED: {}; run --apply next".format(
            ", ".join(unpinned)))
        out("Run it from a fresh --staging directory: this one holds the "
            "registration's rollback point, which --restore reads and --apply "
            "refuses to replace.")
        out("The contexts named were added and the write is scope-contained. The "
            "entries above were carried over as they were read and are not pinned "
            "to APP_ID, so --assert fails on them until --apply pins them.")
        return 1
    out("REGISTERED -- the contexts named are live and pinned to APP_ID, --assert "
        "holds, and the write is scope-contained.")
    return 0


def _deregister_hand_path(names, rsc_path):
    """The hand route --deregister prints wherever it refuses at exit 5 or exit 3.

    A rollback block runs --deregister as its first step, and either refusal can
    come for a reason the rollback cannot cure: a self-test that does not pass in
    the operator's environment, or a capture the host or the staging directory
    refuses. The operator then stands between a revert that wedges protection
    and a removal the tool will not make, so the refusal names the removal by
    hand and the read that confirms it, as --restore names its fallback.
    """
    named = ", ".join("'{}'".format(n) for n in names) or "each context to remove"
    return ("HAND PATH, where the removal cannot wait for this tool: remove {} from "
            "the branch protection rule's required-contexts list, each by its exact "
            "string, then read protection back (GET {}) and confirm the removal is "
            "the only change.".format(named, rsc_path))


def run_deregister(repo, branch, staging, names, confirm, fetch=gh_fetch_json,
                   write=gh_patch_json, stream=sys.stdout, run_self_test=True):
    """self-test -> capture -> admission -> compose -> [write] -> read-back -> scope check.

    It removes live contexts the operator names, and nothing else: every other
    live entry is carried as it is read, its app_id included, and strict with
    it. The read-back must equal the payload, and the scope check is graded
    against the names the operator gave, so the write and its check stand on
    separate sources that must agree. The module docstring's --deregister entry
    states what it admits, what each exit code means and when to run it, and
    _deregister_hand_path what it prints where it refuses at exit 5 or exit 3.
    `run_self_test` is True to run this module's self-test
    first, False to skip it, which every arm in group N but N17 passes so that
    an arm never re-enters the self-test it belongs to, or a callable that takes
    the stream and returns an exit code in the self-test's place, which is how
    N17 drives exit 5. `fetch` and `write` are injected so the self-test drives
    every branch with no network.
    """
    def out(msg):
        _write_line(stream, msg)

    names = list(names or [])
    prot_path, rsc_path = protection_paths(repo, branch)
    patch_f = os.path.join(staging, "rsc-PATCH.json")
    restore_f = os.path.join(staging, "rsc-RESTORE.json")
    post_full_f = os.path.join(staging, "prot-POST.json")

    if run_self_test:
        gate = run_self_test if callable(run_self_test) else self_test
        if gate(stream) != 0:
            out("ABORT: the self-test did not pass, so this tool is not trusted "
                "to grade a live write.")
            out(_deregister_hand_path(names, rsc_path))
            return 5

    # 1. CAPTURE, through the helper every capturing mode shares.
    out("[1/7] capture -- the rollback artifact, before anything is written")
    try:
        pre_full, pre_rsc = capture_rollback_point(fetch, prot_path, rsc_path, staging)
    except CaptureRefused as exc:
        out("CAPTURE REFUSED: {}".format(exc))
        out("Nothing was written. Branch protection has no restore API, so without "
            "a verified pre-change artifact this change would be recoverable only "
            "from memory. Act on the reason above and re-run.")
        out(_deregister_hand_path(names, rsc_path))
        return 3
    out("      prot-PRE.json  sha256(canonical) = {}".format(canonical_digest(pre_full)))
    out("      rsc-PRE.json   sha256(canonical) = {}".format(canonical_digest(pre_rsc)))
    # Written before admission, as --register writes it, so a refused or
    # interrupted run leaves a pair --restore's provenance check accepts.
    with open(restore_f, "w", encoding="utf-8") as fh:
        json.dump(compose_restore(pre_rsc), fh, indent=2)
    out("      rsc-RESTORE.json written -- the rollback payload, from the capture")

    # 2. ADMISSION.
    # A rule over an enumeration (CLAUDE.md § Rules over an enumeration): the
    # criterion, the order of the tests and what an unnamed state resolves to are
    # stated here.
    # Criterion: the write is admitted when the live set read at capture is a set
    # of named contexts with none listed twice, at least one context is named,
    # every context named is in that live set and is named once, and the
    # contexts named are not the whole live set.
    # Precedence, the first test that holds decides:
    #   (1) the capture is refused -> exit 3 (above);
    #   (2) the live set lists a context twice, or carries an entry with no
    #       context name -> exit 4;
    #   (3) a context named is not in the live set -> exit 4, printing it;
    #   (4) a context is named more than once -> exit 4;
    #   (5) the contexts named are every live context -> exit 4: the removal would
    #       leave the branch requiring no check, and capture accepts no empty
    #       checks array as a rollback point;
    #   (6) admitted.
    # An unnamed state, one the tests above do not admit -- no context named at
    # all is one -- is refused at exit 4. CONTEXT_ORDER is not a test here: a
    # rollback removes a context the declaration still carries, and a rename
    # removes one it no longer carries, and the output says which.
    checks, strict = sub_checks(pre_rsc)
    live = [c.get("context") if isinstance(c, dict) else None for c in checks]
    out("[2/7] admission -- the contexts named, against the live set")
    twice = sorted(set(str(n) for n in live if live.count(n) > 1))
    nameless = [i for i, n in enumerate(live) if not isinstance(n, str)]
    if twice or nameless:
        out("REFUSED: the live set is not one --deregister admits.")
        if twice:
            out("       listed more than once = {}".format(twice))
        if nameless:
            out("       no context name, at index = {}".format(nameless))
        out("Nothing was written. A live set that lists a context twice, or carries "
            "an entry with no context name, is mended by an edit this tool does not "
            "make.")
        return 4
    not_live = sorted(set(n for n in names if n not in live))
    if not_live:
        out("REFUSED: a context named is not in the live set.")
        out("       named, not live = {}".format(not_live))
        out("Nothing was written. Name each live context to remove exactly as the "
            "live set spells it, and nothing else.")
        return 4
    repeated = sorted(set(n for n in names if names.count(n) > 1))
    if repeated:
        out("REFUSED: a context is named more than once.")
        out("       named more than once = {}".format(repeated))
        out("Nothing was written. Name each context to remove once.")
        return 4
    if set(names) == set(live):
        out("REFUSED: the contexts named are every live context, so the removal "
            "would leave the branch requiring no check, and no later capture of it "
            "would be a rollback point.")
        out("Nothing was written.")
        return 4
    if not names:
        out("REFUSED: no context is named, a state this mode does not admit. "
            "Nothing was written.")
        return 4
    for name in names:
        if name in EXPECTED_CONTEXTS:
            out("      {}: still declared in CONTEXT_ORDER — the first step of a "
                "rollback; revert or rename the job that claims it next, and until "
                "then --register adds it back".format(name))
        else:
            out("      {}: not declared in CONTEXT_ORDER -- a retired or renamed "
                "job's context".format(name))
    out("      admitted: {} to remove -- {}".format(len(names), names))

    # 3. COMPOSE: the live entries as read, less the contexts named. Never DELETE
    # .../contexts, which would leave the other entries to the host's reading of
    # an older form.
    out("[3/7] compose -- the live entries as read, less each context named")
    removed = set(names)
    payload = {"strict": strict,
               "checks": [{"context": c.get("context"), "app_id": c.get("app_id")}
                          for c in checks if c.get("context") not in removed]}
    kept = [c["context"] for c in payload["checks"]]
    if not kept or len(kept) != len(checks) - len(removed) or \
            set(kept) != set(live) - removed:
        out("ABORT: composed payload failed its own shape check. Nothing was written.")
        return 1
    with open(patch_f, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, indent=2)
    out("      rsc-PATCH.json -- {} contexts: the live entries as read, less {} "
        "named".format(len(kept), len(removed)))

    if not confirm:
        out("STOPPING BEFORE THE WRITE -- --confirm-write was not given.")
        out("Everything above ran; nothing was written. Re-run with --confirm-write "
            "to perform the one non-git-reversible action in this change.")
        return 6

    # 4. WRITE -- narrow endpoint only.
    out("[4/7] PATCH {} (narrow sub-resource; never PUT .../protection, never DELETE "
        ".../contexts)".format(rsc_path))
    ok, _text, err = write(rsc_path, patch_f)
    if not ok:
        out("WRITE FAILED: {}".format(err))
        out("Restore from {} if the branch is in a partial state.".format(restore_f))
        return 7

    # 5. FRESH read-back: it must equal the payload, so the contexts named are
    # absent and every other entry, its app_id and strict read as captured. This
    # is the predicate the removal is graded by; evaluate() is not, because a
    # removal fails cardinality and set equality by design.
    out("[5/7] fresh read-back -- it must equal the payload written")
    ok, text, err = fetch(rsc_path)
    if not ok:
        out("READ-BACK FAILED: {} -- the write is UNVERIFIED.".format(err))
        return 7
    try:
        got = _restore_key(json.loads(text))
    except ValueError as exc:
        out("READ-BACK FAILED: it does not parse ({}) -- the write is "
            "UNVERIFIED.".format(exc))
        return 7
    if got is None:
        out("READ-BACK FAILED: it carries no checks array of named contexts -- the "
            "write is UNVERIFIED.")
        return 7
    want = _restore_key(payload)
    if got != want:
        out("DEREGISTRATION NOT VERIFIED -- the read-back differs from the payload "
            "written.")
        if got[0] != want[0]:
            out("  strict: written {}, read back {}".format(
                json.dumps(want[0]), json.dumps(got[0])))
        out("  written only:   {}".format(sorted(set(want[1]) - set(got[1]))))
        out("  read back only: {}".format(sorted(set(got[1]) - set(want[1]))))
        read_back = dict(got[1])
        carried_null = [c["context"] for c in payload["checks"]
                        if c.get("app_id") is None]
        pinned = sorted(c for c in carried_null if read_back.get(c, "null") != "null")
        if pinned:
            out("The read-back pins {}, which this payload carried with app_id null: "
                "the host treated the null as an omitted app_id.".format(pinned))
            out(_restore_fallback(rsc_path, "for those entries"))
        out("Restore from {}.".format(restore_f))
        return 1

    # 6. The post-change capture, then 7. the scope check, keyed by name.
    out("[6/7] post-change capture -- the full protection object")
    try:
        post_full = capture(fetch, prot_path, post_full_f, "post-change protection")
    except CaptureRefused as exc:
        out("      post-capture unavailable ({}) -- the read-back held, but the scope "
            "check could not be run.".format(exc))
        return 1
    out("[7/7] scope check -- keyed by context name across checks and contexts")
    ok, problems, notes = deregistration_scope(pre_full, post_full, names)
    for note in notes:
        out("      " + note)
    for problem in problems:
        out("      " + problem)
    if not ok:
        out("SCOPE VIOLATION: the write changed something other than removing the "
            "contexts named. Restore from {}.".format(restore_f))
        return 1
    out("      removed exactly {}; every other entry and strict read as captured, and "
        "no sibling setting moved".format(names))
    out("DEREGISTERED -- the contexts named are gone from the required checks, every "
        "other entry and strict read as captured, and the write is scope-contained. "
        "To return the branch: --restore --staging {}".format(staging))
    return 0


def _restore_fallback(rsc_path, when):
    """The hand route back to an unpinned entry, which a PATCH cannot always take."""
    return ("Fallback, {}: PATCH the pinned contexts, then POST each unpinned context "
            "NAME to {}/contexts -- that endpoint produces an unpinned context by "
            "construction, which is the pre-change shape.".format(when, rsc_path))


def run_restore(repo, branch, staging, confirm, fetch=gh_fetch_json,
                write=gh_patch_json, stream=sys.stdout):
    """provenance -> [write] -> read-back compared with the payload written.

    It re-applies rsc-PRE.json, composed as compose_restore composes it, to the
    narrow path, and sends that payload rather than the bytes of the staged
    rsc-RESTORE.json. Before any write it refuses at exit 3 when rsc-PRE.json
    cannot vouch for itself, when an rsc-RESTORE.json already in the
    directory is not the payload rsc-PRE.json composes, when it cannot write
    rsc-RESTORE.json where none is there, or when it cannot stage the body it
    sends. That body file is removed however the step that sends it ends, an
    output that fails included. After the write it reads
    the sub-resource back: unreadable is exit 7, different from the payload is
    exit 1, and only a read-back equal to the payload prints RESTORED. The
    read-back is compared with the payload and never graded by evaluate(),
    because restoring a capture that held app_id null, or one taken before a
    registration, fails the --assert conjuncts by design. It does not run the
    self-test; the module docstring's --restore entry says why.
    """
    def out(msg):
        _write_line(stream, msg)

    def refuse(reason):
        out("ROLLBACK ARTIFACT REFUSED: {}".format(reason))
        out("Nothing was written.")
        return 3

    _prot_path, rsc_path = protection_paths(repo, branch)
    restore_f = os.path.join(staging, "rsc-RESTORE.json")
    try:
        pre = read_rollback_point(staging)
    except CaptureRefused as exc:
        return refuse(exc)
    out("rsc-PRE.json   sha256(canonical) = {}".format(canonical_digest(pre)))
    payload = compose_restore(pre)
    want = _restore_key(payload)
    if os.path.exists(restore_f):
        try:
            with open(restore_f, encoding="utf-8") as fh:
                staged = json.load(fh)
        except (OSError, ValueError) as exc:
            return refuse("rsc-RESTORE.json could not be read -- {}".format(exc))
        if _restore_key(staged) != want:
            return refuse(
                "rsc-RESTORE.json in {} is not the payload rsc-PRE.json beside it "
                "composes, so the two are not from one run. rsc-PRE.json is the "
                "capture this restore re-applies: if it is the right one, remove "
                "rsc-RESTORE.json and re-run, and the payload is composed from "
                "it".format(staging))
        staged_exact = canonical_digest(staged) == canonical_digest(payload)
    else:
        try:
            with open(restore_f, "w", encoding="utf-8") as fh:
                json.dump(payload, fh, indent=2)
        except OSError as exc:
            return refuse("could not write rsc-RESTORE.json -- {}".format(exc))
        staged_exact = True
    unpinned = [c["context"] for c in payload["checks"] if c.get("app_id") is None]
    out("restore payload: {} contexts, {} of them unpinned".format(
        len(payload["checks"]), len(unpinned)))
    if not staged_exact:
        out("rsc-RESTORE.json agrees with rsc-PRE.json on strict and on each "
            "context's app_id, and is not that payload exactly: the body sent is the "
            "payload composed from rsc-PRE.json, and nothing else in that file is "
            "sent.")
    if not confirm:
        out("STOPPING -- --confirm-write was not given. Nothing was written.")
        return 6
    # The body sent is the payload composed from rsc-PRE.json, never the staged
    # file's bytes: provenance compares rsc-RESTORE.json on its key alone, so a
    # member beside that key would otherwise reach the host unchecked. It is
    # staged in the system's temporary directory rather than the staging one, so
    # a rollback from a staging directory it cannot write to still runs when
    # rsc-RESTORE.json is already there, as --apply, --register and --deregister
    # leave it; without that file, the write of it above refuses first. The
    # finally covers the whole step, from mkstemp to the write's return, so the
    # file is removed however the step ends, the PATCH line failing to print
    # included.
    body_f = None
    try:
        try:
            fd, body_f = tempfile.mkstemp(prefix="rsc-RESTORE-sent.", suffix=".json")
            with os.fdopen(fd, "w", encoding="utf-8") as fh:
                json.dump(payload, fh, indent=2)
        except OSError as exc:
            return refuse("could not stage the body to send -- {}".format(exc))
        out("PATCH {} (narrow sub-resource; never PUT .../protection)".format(rsc_path))
        ok, _text, err = write(rsc_path, body_f)
    finally:
        if body_f is not None and os.path.exists(body_f):
            os.remove(body_f)
    if not ok:
        out("RESTORE FAILED: {}".format(err))
        out(_restore_fallback(rsc_path, "if app_id: null is rejected on the write path"))
        return 7
    ok, text, err = fetch(rsc_path)
    if not ok:
        out("READ-BACK FAILED: {} -- the restore is UNVERIFIED.".format(err))
        return 7
    try:
        got = _restore_key(json.loads(text))
    except ValueError as exc:
        out("READ-BACK FAILED: it does not parse ({}) -- the restore is "
            "UNVERIFIED.".format(exc))
        return 7
    if got is None:
        out("READ-BACK FAILED: it carries no checks array of named contexts -- the "
            "restore is UNVERIFIED.")
        return 7
    if got != want:
        out("RESTORE NOT VERIFIED -- the read-back differs from the payload written.")
        if got[0] != want[0]:
            out("  strict: written {}, read back {}".format(
                json.dumps(want[0]), json.dumps(got[0])))
        out("  written only:   {}".format(sorted(set(want[1]) - set(got[1]))))
        out("  read back only: {}".format(sorted(set(got[1]) - set(want[1]))))
        read_back = dict(got[1])
        pinned = sorted(c for c in unpinned if read_back.get(c, "null") != "null")
        if pinned:
            out("The read-back pins {}, which this payload wrote with app_id null: "
                "the host treated the null as an omitted app_id, so this write "
                "cannot return those entries.".format(pinned))
            out(_restore_fallback(rsc_path, "for those entries"))
        return 1
    out("read-back: {} contexts, {} unpinned -- equal to the payload written".format(
        len(got[1]), sum(1 for _c, a in got[1] if a == "null")))
    out("RESTORED.")
    return 0


# ==========================================================================

def main(argv):
    ap = argparse.ArgumentParser(
        description="Capture, write and assert the app-pinning of a branch's "
                    "required status checks.",
        formatter_class=argparse.RawDescriptionHelpFormatter)
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--self-test", action="store_true",
                      help="offline validation of the assertion, the guards, the census "
                           "and the SECURITY.md list")
    mode.add_argument("--census", action="store_true",
                      help="offline: grade the workflows against CONTEXT_ORDER")
    mode.add_argument("--assert", dest="do_assert", action="store_true",
                      help="grade a read against the four conjuncts")
    mode.add_argument("--plan", action="store_true",
                      help="capture and compose; stop before the write")
    mode.add_argument("--apply", action="store_true",
                      help="the full sequence; needs --confirm-write to write")
    mode.add_argument("--register", action="store_true",
                      help="add the named declared-but-unregistered contexts; needs "
                           "--context and --confirm-write to write")
    mode.add_argument("--deregister", action="store_true",
                      help="remove the named contexts from the branch's required "
                           "checks; needs --context and --confirm-write to write")
    mode.add_argument("--restore", action="store_true",
                      help="re-apply the captured pre-change sub-resource")
    ap.add_argument("--context", dest="contexts", action="append",
                    help="--register and --deregister: a context, by its exact name; "
                         "repeat for each")
    ap.add_argument("--stdin", action="store_true", help="--assert reads stdin")
    ap.add_argument("--file", help="--assert reads this file")
    ap.add_argument("--root", help="--census grades this tree; default: the "
                                   "repository this file lives in")
    ap.add_argument("--staging", help="directory for the capture artifacts")
    ap.add_argument("--repo", help="OWNER/NAME; default: the origin remote")
    ap.add_argument("--branch", default="main")
    ap.add_argument("--confirm-write", dest="confirm", action="store_true",
                    help="required before any write is attempted")
    args = ap.parse_args(argv)
    if args.contexts and not (args.register or args.deregister):
        ap.error("--context is read by --register and --deregister alone")
    if args.register and not args.contexts:
        ap.error("--register needs --context NAME, once for each context to add")
    if args.deregister and not args.contexts:
        ap.error("--deregister needs --context NAME, once for each context to remove")

    if args.self_test:
        return self_test()

    if args.census:
        return run_census(args.root or repo_root())

    if args.do_assert:
        if args.stdin:
            raw = sys.stdin.read()
        elif args.file:
            with open(args.file, encoding="utf-8") as fh:
                raw = fh.read()
        else:
            ap.error("--assert needs --stdin or --file")
        rc, _failed, lines = evaluate(raw)
        for line in lines:
            print(line)
        return rc

    if not args.staging:
        ap.error("--staging is required for this mode")
    # --deregister's exits at 3 print its hand path wherever they come from, these
    # two before the mode runs included (_deregister_hand_path says why).
    if not os.path.isdir(args.staging):
        print("staging directory does not exist: {}".format(args.staging))
        if args.deregister:
            print(_deregister_hand_path(args.contexts, protection_paths(
                args.repo or "OWNER/NAME", args.branch)[1]))
        return 3
    repo = resolve_repo(args.repo)
    if not repo:
        print("could not resolve a repository; pass --repo OWNER/NAME")
        if args.deregister:
            print(_deregister_hand_path(args.contexts, protection_paths(
                "OWNER/NAME", args.branch)[1]))
        return 3
    print("repository: {}   branch: {}".format(repo, args.branch))

    if args.register:
        return run_register(repo, args.branch, args.staging, args.contexts,
                            confirm=args.confirm)
    if args.deregister:
        return run_deregister(repo, args.branch, args.staging, args.contexts,
                              confirm=args.confirm)
    if args.restore:
        return run_restore(repo, args.branch, args.staging, args.confirm)
    return run_apply(repo, args.branch, args.staging,
                     confirm=(args.confirm and args.apply))


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
