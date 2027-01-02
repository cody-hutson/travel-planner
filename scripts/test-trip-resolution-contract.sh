#!/usr/bin/env bash
#
# test-trip-resolution-contract.sh — the trip-resolution CONTRACT-CONFORMANCE guard.
#
# The trip-resolution contract has one normative home: reference/trip-resolution.md § "Resolving a trip".
# The `!` pre-execution mechanism fires inside a consuming file's own body — measured in a
# SKILL.md body, not only in the retired command form — and there is no include directive
# at either, so every consuming file must physically carry the
# evidence blocks. That duplication is forced by the platform, not chosen — and this
# suite is what makes it safe: it EXTRACTS the canonical list from reference/trip-resolution.md and asserts
# every consumer's copy is byte-identical. Copy plus assertion is not the same thing as
# copy; a divergent copy is a red check rather than a latent defect.
#
#   ./scripts/test-trip-resolution-contract.sh
#
# ── WHAT IT ASSERTS ──────────────────────────────────────────────────────────────
#   PIN  the canonical literals, read FROM reference/trip-resolution.md: the section exists and is
#        uniquely named; the evidence list is a fenced literal whose entries are
#        contiguous from E1, stderr-capturing, NOT `!`-prefixed (that carrier is
#        retired), naming `<data-root>` and never CLAUDE_PROJECT_DIR; the header block
#        yields a citation line and a data-root-pointer line. Plus the self-check that gives this suite its
#        reason to exist — THIS SCRIPT HOLDS NO COPY of any canonical entry.
#   RP   the real consumer population under skills/: citation line present, the
#        data-root-pointer line byte-identical to the contract's,
#        evidence blocks byte-identical to the canonical at their index, the prefix
#        contiguous from index 1 and EXACTLY the length the declared `contract-depth`
#        requires — no fewer blocks and no more — and `contract-depth` equal to the
#        maximum depth in the file's own verb table.
#   CTL  a synthetic five-file fixture tree, built in a temp dir ON EVERY RUN. Two arms
#        MUST NOT fire — a clean tree, and a table whose depth cells are rendered as
#        code spans; the rest are deliberate defects that MUST, ONE PER FAILURE CODE the
#        checker can emit — H1 H2 H3 H4 P1 P2 P3 D1 D2 — plus the specificity arms, proving
#        the verb-table depth is read by FIELD INDEX and not by a row-wide match, and
#        that normalising the depth cell did not widen it into "any token is a depth".
#        A code with no arm is a check indistinguishable from one that CANNOT
#        fire, which is the precise defect this suite exists to prevent; leaving one
#        unexercised inside the anti-drift guard would be that defect at its own root.
#   GD   the gate ladder's refused-read disposition, read FROM reference/trip-resolution.md: G1 carries a
#        branch for a read the harness refused, beside its ran-and-failed branch keyed on
#        E1's sentinel and its canary-absent branch; G0-root carries a refused arm; and each
#        clause that writes a refused read's remedy — those two and the refusal predicate's
#        own remedy clause — names the allowed-directories step, and only for a refusal of
#        the directory class, and no word of the forbidden-remedy class, graded as words
#        rather than as one spelling. The predicate relays a refusal of any other kind as
#        the harness's own, with no word of a directory remedy. Every code its checker emits
#        has a must-fire arm, built from a copy of the live contract, the wrong remedy among
#        them paraphrased; the group's own banner carries the reasoning.
#   NX   what a stop leaves the person with, read FROM reference/trip-resolution.md: G2's `many`
#        branch picks no trip by itself and names /trip-new for a new one, in the words its empty
#        branch uses; the rule that
#        every STOP ends with the next thing to type stands whole, its table under its heading;
#        each stop with no remedy of its own has a row with the command that fits it; a trip
#        taken because it was the only one is named; and at /trip ideas one that is done leaves
#        the person at /trip-new. Every code its checker emits has a must-fire
#        arm.
#   Three further groups assert properties of THIS FILE rather than of the contract, and
#   each carries its full reasoning at the group rather than here: PF, that no verdict in
#   this file is decided by a pipeline's exit status; MD, that every PASS here requires
#   evidence its subject could only have produced by RUNNING; and FZ, that no verdict arm
#   in this file reaches PASS through a disjunction — the shape the unable-to-fail arm
#   corrected in group CTL had.
#
# ── WHY CTL IS NOT OPTIONAL DECORATION ───────────────────────────────────────────
# This contract ships in Wave 0, BEFORE any of the five command files exists. At that
# point the real population is ZERO and every RP assertion is a universally-quantified
# statement over the empty set — vacuously true, never skipped, silently green. That is
# "a green that proves less than it looks like", which is worse than no CI because it
# reads as proof. Two mechanisms close it. RP reports its observed population count and
# renders VACUOUS rather than a bare PASS when that count is zero, so an empty run is
# never mistaken for a conformant one. And CTL has population 5 BY CONSTRUCTION on every
# invocation, at every wave — it is what makes this suite gradable at all before the
# consumers exist. A run in which CTL did not execute is a failure, not a pass.
#
# Every CTL fixture is BUILT from the canonical list extracted at runtime, never from a
# literal in this file. The defect arms MUTATE that extracted value, and each mutation
# is asserted to have actually changed the string before the arm it feeds is graded — a
# fixture that was never constructed is a green proving nothing, one level down.
#
# ── ONE CONSTRAINT THIS SUITE CARRIES, WITH ITS REASON ───────────────────────────
# It MUST NOT scan CLAUDE.md for publish-script invocations. Exactly one rendering of
# the archive hand-off conforms — a code span containing the bare script path with flags
# in prose — and the surface renders such hand-offs by POINTING AT CLAUDE.md's
# "Publishing to GitHub Pages" section, which carries the literal delete line. Extending
# an invocation scan to CLAUDE.md would therefore make the conforming hand-off itself
# the violation. The reason is recorded beside the constraint so a later contributor
# does not "complete" the scan. This suite reads the contract's home, reference/trip-resolution.md, for four purposes only: to
# assert the section exists and is uniquely named; to extract the canonical literals
# that section declares (the evidence list, the header block's citation and
# data-root-pointer lines, and the consumer table); and to read three declarations of
# that section for group GD — G0-root's and G1's bullets of the gate ladder, and the
# refusal predicate's paragraph — whose controls read the same three from copies of the
# file with one defect planted; and to read, for group NX, G2's bullet, the rule on a stop's last
# line and its table. It performs no other scan of that file, and reads no CLAUDE.md.
#
# ── SCOPE BOUNDARY AGAINST THE TAXONOMY GUARD ────────────────────────────────────
# Two guards, two invariants, no overlap. This one asserts CONTRACT CONFORMANCE (header
# present, evidence byte-identical, depth consistent). scripts/test-command-taxonomy.sh
# asserts TAXONOMY BIJECTION (Step-1 row <-> (command, verb)). Neither re-implements the
# other, which is what lets this one ship without waiting on that one.
#
# ── COVERAGE BOUNDARY ────────────────────────────────────────────────────────────
# IN SCOPE — the DECLARATION surface. A green means every consumer DECLARES the contract
# as reference/trip-resolution.md states it. OUT OF SCOPE — CONDUCT: this suite cannot assert that a model
# actually walks the gate ladder, and a green is not evidence that it did. Also out of
# scope — RUNTIME PRIVILEGE: `allowed-tools` is a turn-scoped pre-approval grant, not an
# enforced permission set, so a green here is NOT a privilege guarantee.
#
# STRICT SKIP MODE (set by CI — .github/workflows/trip-resolution-contract.yml).
#   GUARD_STRICT_SKIPS=1   a SKIP fails the run unless its group is declared below.
#   GUARD_EXPECTED_SKIPS   space-separated group ids whose skip is expected and stated.
# This suite is pure bash with no Node, no gh and no network, so it has NO legitimate
# skip and its expected-skip set is correctly EMPTY. VACUOUS is deliberately a distinct
# verdict from SKIP: a skipped GROUP is a hole in the suite, an empty POPULATION is a
# real measurement of the tree, and collapsing the two would hide one behind the other.
#
set -uo pipefail

# ── THE EXIT GUARD — a run that ends before its last line exits non-zero ─────────
# Under `set -u`, bash 3.2 ends a script on an unset name inside an arithmetic context — `$(( ))`,
# a `(( ))` command, `[[ … -eq … ]]`, a substring offset — with the status of the command BEFORE
# the abort, so a run that stopped mid-group could exit 0 having printed no Result line, and a
# required check went green over a run that was never graded. guard_on_exit, installed here,
# immediately after the shell-option lines, closes that: it removes the work directory and, unless
# GUARD_REACHED_END was set, prints an ABORT: line naming the status at the abort and exits
# non-zero. It keys on that sentinel and never on `$?`, because `$?` at the abort is the earlier
# command's and reads 0; an ERR trap was measured not to run on this abort at all. The sentinel is
# set immediately before each deliberate top-level exit, and that set of exits is the bound: an
# exit added without the sentinel prints ABORT: and exits non-zero on the path that takes it.
# WORK="" precedes the trap, so the cleanup only ever reaches this run's own directory and never
# one inherited from the caller's environment; WORK is assigned its directory below, with no trap
# of its own. A subshell does not run this trap, so an abort inside `( … )` or `$( … )` ends only
# that subshell, a separate class. MD-EXIT-ABORT, at the end of group MD, holds the guard and its
# wiring.
WORK=""
GUARD_REACHED_END=0
guard_on_exit() {
  local rc=$?
  [ -n "${WORK:-}" ] && rm -rf "$WORK"
  if [ "${GUARD_REACHED_END:-0}" != 1 ]; then
    printf 'ABORT: this run ended before its last line, with status %s at the abort and %s passed, %s failed so far; nothing after the abort ran, so this run is not a result. The shell message above names the line.\n' "$rc" "${pass:-0}" "${fail:-0}"
    [ "$rc" -ne 0 ] || rc=1
    exit "$rc"
  fi
}
trap guard_on_exit EXIT
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
# Absolute, because group PF reads this file back off disk and this suite is run from
# whatever directory the runner happens to be in.
SELF="$HERE/$(basename "${BASH_SOURCE[0]}")"
# NOTE: publish-trip-site.sh is deliberately NOT sourced. This suite needs no function
# from it, and sourcing a security-critical script to parse markdown would create shared
# fate — a syntax error there would make the CONTRACT invariant unverifiable for a reason
# with nothing to do with the contract.
set +e

pass=0; fail=0; skip=0; vacuous=0; SKIPPED=""
PASS() { printf '  \033[1;32mPASS\033[0m %s\n' "$*"; pass=$((pass+1)); }
FAIL() { printf '  \033[1;31mFAIL\033[0m %s\n' "$*"; fail=$((fail+1)); }
SKIP() { printf '  \033[1;33mSKIP\033[0m %s\n' "$*"; skip=$((skip+1)); SKIPPED="$SKIPPED${*%%:*} "; }
# ── THE DISCRIMINATING-EVIDENCE RULE (DER) — helpers, asserted by group MD ─────────
#
# THE RULE. An assertion is MUTATION-DETECTABLE iff every path to its PASS requires
# evidence the subject could only have produced by RUNNING. Equivalently: PASS may never
# be reached on a branch a DEGENERATE outcome also reaches — an absent subject, an empty
# haystack, an unreadable input, an empty population.
#
# expect_rc replaces bare truthiness with an exact expected status. `if f …; then FAIL;
# else PASS` puts the PASS on EVERY non-zero status, so rc=127 — "the function does not
# exist" — is graded identically to rc=1 — "the check correctly rejected". Measured in the
# publish-guard suite: deleting verify_ciphertext outright left four assertions reporting
# PASS against a function that no longer existed, and deleting an entire subcommand left
# the suite exiting 0. The status is the evidence, so the status is what is asserted.
expect_rc() {   # expect_rc <want> <id> <prose> -- <cmd…>
  local want="$1" id="$2" prose="$3"; shift 3
  [ "${1:-}" = "--" ] && shift
  local subject="${1:-<no-command>}" got
  "$@" >/dev/null 2>&1; got=$?
  if [ "$got" -eq 127 ] && [ "$want" -ne 127 ]; then
    FAIL "$id: $prose -- rc=127: '$subject' is NOT DEFINED. The subject is ABSENT, not rejecting, so this assertion has no subject to grade"
  elif [ "$got" -eq "$want" ]; then
    PASS "$id: $prose [rc=$got, expected $want]"
  else
    FAIL "$id: $prose -- expected rc=$want, got rc=$got"
  fi
}

# md_probe re-runs an assertion in a subshell with its SUBJECT removed and reports the
# verdict counts it produced. PASS/FAIL are rebound to silent counters inside that
# subshell, so nothing a probe emits reaches the run's counters or its output.
md_probe() {   # md_probe <subject-fn> <assertion-fn> [args…] -> "<pass> <fail>" on stdout
  local victim="$1"; shift
  ( unset -f "$victim" 2>/dev/null
    pass=0; fail=0
    PASS() { pass=$((pass+1)); }
    FAIL() { fail=$((fail+1)); }
    "$@" >/dev/null 2>&1
    printf '%d %d' "$pass" "$fail" )
}

# md_flips is the REGISTRATION primitive named by DER clause 6: for assertion X over
# subject S, removing S must flip X specifically. This suite registers nothing yet — see
# the note at the end of group MD — and it is shipped here so the first remediation calls
# it rather than having to introduce it.
md_flips() {   # md_flips <subject-fn> <id> <assertion-fn> [args…]
  local victim="$1" id="$2"; shift 2
  local out p f
  out="$(md_probe "$victim" "$@")"
  if ! [[ "$out" =~ ^[0-9]+[[:space:]][0-9]+$ ]]; then
    FAIL "MD[$id]: the oracle subshell returned '$out' rather than a '<pass> <fail>' pair — the probe itself failed, so this arm is not a measurement"
    return 0
  fi
  p="${out%% *}"; f="${out##* }"
  if [ "$f" -eq 1 ] && [ "$p" -eq 0 ]; then
    PASS "MD[$id]: with '$victim' removed the assertion reports exactly one FAIL and no PASS — it is mutation-detectable, so its verdict above required '$victim' to have RUN"
  else
    FAIL "MD[$id]: with '$victim' removed the assertion still reports pass=$p fail=$f — it is BLIND to its subject's absence, so its verdict above proves nothing about '$victim'"
  fi
  return 0
}

# A fourth verdict, and the point of it: an assertion whose POPULATION is empty is
# neither a pass nor a failure nor a skipped group. It is a measurement that could not
# say anything, and it must not read as one that did.
VACUOUS() { printf '  \033[1;36mVACUOUS\033[0m %s\n' "$*"; vacuous=$((vacuous+1)); }

# verb_id <path-to-a-consumer-file> — the consumer's identity, derived in ONE place.
# Every consumer file is named SKILL.md, so a file-basename identity names all five the
# same thing and a FINDING could not say WHICH consumer diverged. The verb directory is
# the identity; this is the only expression in this file that knows that.
verb_id() { local d="${1%/*}"; printf '%s' "${d##*/}"; }

WORK="$(mktemp -d)"

CONTRACT_DOC="$ROOT/reference/trip-resolution.md"
SECTION_HEADING='### Resolving a trip'
EVIDENCE_FENCE='trip-contract-evidence'
HEADER_FENCE='trip-contract-header'
# The two wrapper openers an evidence entry may never take again, each as it would open a
# code span: a brace group and a parenthesised subshell. Claude Code refuses both on their
# shape whatever the grants, which is why every entry is spelled as a bare list; reference/trip-resolution.md
# § "Resolving a trip" states that measurement and is its single home. They are WRITTEN
# DOWN here, unlike the entry markers PIN3 derives, because they are not a property of the
# canonical list — they are the shapes the list must not take. Among the sites that read
# them, PIN3's `wrapped` limb fails a canonical entry that opens with one, and is_evid_line
# counts a consumer line that opens with one, so a stale wrapped copy is graded rather than
# unseen.
EVID_RETIRED_OPENERS='`{
`('

# ─────────────────────────────────────────────────────────────────────────────────
# Extraction primitives. Every section-scoped read of reference/trip-resolution.md in this file goes through
# one of these or through declared_consumers (group RP). PIN1 and PIN5 read the whole file
# for a count, and group GD's controls copy it whole to plant one defect in the copy.
# Nothing else here opens it.
# ─────────────────────────────────────────────────────────────────────────────────

# Lines of the first fenced block carrying <info> inside the section headed <heading>.
# Emitted verbatim — byte-identity is the whole point, so nothing is trimmed here.
fence_block() {  # <file> <info> <heading>
  local f="$1" info="$2" heading="$3"
  local in_sec=0 in_fence=0 line
  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$in_sec" -eq 0 ]; then
      [ "$line" = "$heading" ] && in_sec=1
      continue
    fi
    if [ "$in_fence" -eq 1 ]; then
      [ "$line" = '```' ] && break
      printf '%s\n' "$line"
      continue
    fi
    # Outside a fence, the next heading of level 1-3 ends the section.
    case "$line" in
      '# '*|'## '*|'### '*) break ;;
    esac
    [ "$line" = '```'"$info" ] && in_fence=1
  done < "$f"
}

# Group GD's anchors. Each is an ADDRESS — the opener of a gate bullet or of the refusal
# predicate's paragraph, the leading words of a branch label, one of the phrases that bound
# the predicate's remedy clause or its disposition for a refusal of any other kind, or a
# token a clause is read for — and none is a copy of canonical content: GD's banner says why
# that distinction is the one PIN5 draws.
GD_G1_OPENER='- **G1 — '
GD_G0_OPENER='- **`G0-root` — '
GD_PRED_OPENER='**The refusal predicate — '
GD_LABEL_REFUSED='the read was refused'
GD_LABEL_FAILED='the read ran and failed'
GD_LABEL_CANARY='the read ran and the canary is absent'
GD_LABEL_G0_REFUSED='the pointer read, or an observation of the value it holds, was refused'
GD_REMEDY_FROM='a refused read STOPs with its own remedy:'
GD_REMEDY_TO='for a single session.'
GD_REMEDY='allowed-directories step'
GD_REMEDY_SETTING='additionalDirectories'
GD_REMEDY_FLAG='--add-dir'
GD_CANARY_REMEDY='into place'
GD_SCOPE='for a refusal of the directory class'
GD_SCOPE_DEF="outside the session's allowed working directories"
GD_OTHER_FROM='A refusal of any other kind'
GD_OTHER_TO='names no directory to admit.'
GD_OTHER_RELAY="relayed as the harness's own, with no directory remedy asserted"

# The block of the section headed <heading> that opens with <opener> — a gate-ladder bullet,
# or a bold-led paragraph such as the refusal predicate's: that line and any continuation
# lines, up to the next bullet, blank line or heading. A fenced block is stepped over rather
# than read, so a fence can neither open nor extend a block. Emitted verbatim. It is the
# section-scoped reader group GD uses, beside fence_block.
ladder_block() {  # <file> <heading> <opener>
  local f="$1" heading="$2" opener="$3" in_sec=0 in_fence=0 in_b=0 line
  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$in_sec" -eq 0 ]; then
      [ "$line" = "$heading" ] && in_sec=1
      continue
    fi
    case "$line" in
      '```'*)
        [ "$in_b" -eq 1 ] && break
        in_fence=$((1 - in_fence)); continue ;;
    esac
    [ "$in_fence" -eq 1 ] && continue
    case "$line" in '# '*|'## '*|'### '*) break ;; esac
    if [ "$in_b" -eq 1 ]; then
      case "$line" in ''|'- '*) break ;; esac
      printf '%s\n' "$line"; continue
    fi
    case "$line" in "$opener"*) in_b=1; printf '%s\n' "$line" ;; esac
  done < "$f"
}

# The branch of <bullet> whose bold label opens with <lead>, from that label to the next
# branch separator ("; **") or to the end of the bullet. Returns 1, emitting nothing, when
# no label opens with <lead>. Parameter expansion only — no pipeline, for group PF's reason.
branch_clause() {  # <bullet-text> <label-lead>
  local b="$1" lead="$2" rest
  case "$b" in *"**$lead"*) ;; *) return 1 ;; esac
  rest="${b#*"**$lead"}"
  printf '%s' "**$lead${rest%%"; **"*}"
}

# ── Group NX's reader: what a STOP leaves the person with.
NX_RULE_OPENER='**Every STOP ends with the next thing to type.**'
NX_HEAD='| Where it stopped | The last line |'
NX_SAME="You don't have to say it again:"
# The gates that stop and name no remedy of their own, as the contract's table names each. After
# the `=` stand the words its row is held to, so a row that gives another stop's command is seen.
NX_ROWS='G2, a `--trip` that matched nothing or more than one=the same command with a listed member in it, and `/trip-new`
G3=`/trip-new <slug>`
G3=puts a **blank** `trip-context.md` there
G3=Say first to look for the old one, because what it held is not put back.
G3=holds none of its lines: say which lines to put back,
G5 or G6, a line that is absent, or a mode that is not recognised=then the same command
G7, an archived trip=`/trip-decommission reopen --trip <slug>`
G7, an active trip with no place recorded, at a verb that needs one=The last line is `/trip-record destination <place> --trip <slug>`
G7, an active trip with no place recorded, at a verb that needs one=Where the mode is `IDEATION`, `/trip ideas --trip <slug>` above the last line, for somebody who has not picked a place yet.
G7, any other refusal=`/trip status --trip <slug>`
A read that did not run, or was refused for something other than its directory=the same command, once more. Say that this may not help.'

# next_line_check <contract file> — grades what G2 says where no trip was named, and the rule
# and table that give each other stop its last line. One `FINDING <code> …` line for each defect.
# G2's `many` branch ends where its `--trip` rule begins, so a `/trip-new` named in that rule
# never stands in for one the branch itself lacks.
next_line_check() {
  local f="$1" g2 zero one many rule key want row rc=0
  g2="$(ladder_block "$f" "$SECTION_HEADING" '- **G2 ')"
  zero="$(branch_clause "$g2" '`0`')"
  one="$(branch_clause "$g2" '`1`')"
  many="$(branch_clause "$g2" '`many`')"; many="${many%%" **Where "*}"
  if [ -z "$zero" ] || [ -z "$many" ]; then
    echo "FINDING NB G2's \`0\` and \`many\` branches do not read"; return 1
  fi
  case "$zero" in *'`/trip-new`'*"$NX_SAME"*) ;; *) echo "FINDING NZ the \`0\` branch does not name /trip-new with the sentence"; rc=1 ;; esac
  [ "$one" = '**`1`** → that trip resolves' ] || { echo "FINDING NO the \`1\` branch says something else than that the trip resolves"; rc=1; }
  case "$many" in *'**ask which**'*) ;; *) echo "FINDING NA the \`many\` branch does not ask which"; rc=1 ;; esac
  case "$many" in *'never guessing and never picking the most recently modified'*) ;; *) echo "FINDING NP the \`many\` branch no longer says that it picks no trip by itself"; rc=1 ;; esac
  case "$many" in *'`/trip-new` for a new one'*) ;; *) echo "FINDING NM the \`many\` branch names no way to start a new trip"; rc=1 ;; esac
  case "$many" in *'the same sentence'*) ;; *) echo "FINDING NS the \`many\` branch does not say that nothing has to be said again"; rc=1 ;; esac
  rule="$(ladder_block "$f" "$SECTION_HEADING" "$NX_RULE_OPENER")"
  case "$rule" in
    *"Its last line is one command, written out whole with this trip's own values, or the one question it waits on. Past G2 that command carries "'`--trip <slug>`'". A stop inside a verb's own section ends the same way. Where a gate above gives its own remedy, that is the last line."*) ;;
    *) echo "FINDING NR the rule that every stop ends with the next thing to type is absent, or has lost a part"; rc=1 ;;
  esac
  case "$(ladder_block "$f" "$SECTION_HEADING" "$NX_HEAD")" in
    "$NX_HEAD"$'\n''|---|---|'$'\n'*) ;;
    *) echo "FINDING NH the table of last lines has lost its heading"; rc=1 ;;
  esac
  case "$(ladder_block "$f" "$SECTION_HEADING" 'Where no `--trip` was typed and the one trip on file was taken,')" in
    *'it names that trip, and `/trip-new` for a new one.'*) ;;
    *) echo "FINDING NU a stop on the one trip there is does not name it, and the way to a new one"; rc=1 ;;
  esac
  case "$(ladder_block "$f" "$SECTION_HEADING" 'Where no `--trip` was typed and the one trip on file was taken,')" in
    *"At "'`/trip ideas`, where that trip is archived or has its place, the last command is `/trip-new`'", and not the table's."*'stands just above it, with nothing between the two.'*) ;;
    *) echo "FINDING NI somebody with an idea and one trip that is done is not left at /trip-new"; rc=1 ;;
  esac
  while IFS='=' read -r key want; do
    row="$(ladder_block "$f" "$SECTION_HEADING" "| $key |")"; row="${row%%$'\n'*}"; row="${row#"| $key |"}"
    case "$row" in *"$want"*) ;; *) echo "FINDING NT no last line that fits: $key"; rc=1 ;; esac
  done <<< "$NX_ROWS"
  return "$rc"
}

# The refusal predicate's REMEDY CLAUSE inside <paragraph>: from GD_REMEDY_FROM through
# GD_REMEDY_TO. Returns 1, emitting nothing, when either bound is absent, so a missing bound
# reads as an unreadable declaration (GB) and never as the whole paragraph — which carries
# the forbidden-remedy class in its own prohibition sentence, and would then read as the
# defect it forbids. The text past the first bound is taken by length rather than by a
# shortest-prefix pattern, so the cut is linear in the paragraph.
remedy_clause() {  # <paragraph-text>
  local p="$1" pre rest
  case "$p" in *"$GD_REMEDY_FROM"*) ;; *) return 1 ;; esac
  pre="${p%%"$GD_REMEDY_FROM"*}"
  rest="${p:$(( ${#pre} + ${#GD_REMEDY_FROM} ))}"
  case "$rest" in *"$GD_REMEDY_TO"*) ;; *) return 1 ;; esac
  printf '%s' "$GD_REMEDY_FROM${rest%%"$GD_REMEDY_TO"*}$GD_REMEDY_TO"
}

# The refusal predicate's DISPOSITION FOR A REFUSAL OF ANY OTHER KIND inside <paragraph>:
# from GD_OTHER_FROM through GD_OTHER_TO, cut the way remedy_clause cuts. Returns 1, emitting
# nothing, when either bound is absent. The paragraph around it has already been read by
# then, so an absent bound is the disposition MISSING (GN), not an unreadable declaration.
other_clause() {  # <paragraph-text>
  local p="$1" pre rest
  case "$p" in *"$GD_OTHER_FROM"*) ;; *) return 1 ;; esac
  pre="${p%%"$GD_OTHER_FROM"*}"
  rest="${p:$(( ${#pre} + ${#GD_OTHER_FROM} ))}"
  case "$rest" in *"$GD_OTHER_TO"*) ;; *) return 1 ;; esac
  printf '%s' "$GD_OTHER_FROM${rest%%"$GD_OTHER_TO"*}$GD_OTHER_TO"
}

# gd_class <clause> — the words of the FORBIDDEN-REMEDY CLASS that <clause> carries, on one
# line, space-separated; empty when it carries none. The class is AC-3's own prohibition —
# a refused read "never names writing the pointer or copying the canary" — read as a family
# of words rather than as one spelling of it: the canary, by name or by its file
# (`README.md`); copying (copy, copies, copied, copying) and putting a file `into place`;
# writing (write, writes, wrote, written, writing). Words are compared on a form of the
# clause in which every character that is not a letter or a digit is a space, so a word is
# found beside any punctuation and never inside a longer word, and each is matched in
# either case of its first letter. The shell's own matcher only, and no regex engine: this
# suite runs under bash 3.2 and bash 5 alike, and a word-boundary escape means different
# things to the regex engines behind them (R-11's lesson, one level down).
gd_class() {  # <clause>
  local c="$1" w hits=""
  w=" ${c//[^[:alnum:]]/ } "
  case "$w" in *" "[Cc]"anary "*) hits="${hits}canary " ;; esac
  case "$c" in *"README.md"*) hits="${hits}README.md " ;; esac
  case "$w" in
    *" "[Cc]"opy "*|*" "[Cc]"opies "*|*" "[Cc]"opied "*|*" "[Cc]"opying "*) hits="${hits}copying " ;;
  esac
  case "$w" in *" "[Ii]"nto place "*) hits="${hits}into-place " ;; esac
  case "$w" in
    *" "[Ww]"rite "*|*" "[Ww]"rites "*|*" "[Ww]"rote "*|*" "[Ww]"ritten "*|*" "[Ww]"riting "*) hits="${hits}writing " ;;
  esac
  printf '%s' "${hits% }"
}

# gd_dirclass <clause> — the words of the DIRECTORY-REMEDY CLASS that <clause> carries, on
# one line, space-separated; empty when it carries none. The class is every way the contract
# and the README name the fix for a directory refusal: the allowed-directories step by name,
# its settings key `additionalDirectories`, the `add-dir` that both `--add-dir` and
# `/add-dir` carry, and the README's own name for it, step 4. A refusal of any other kind
# takes no word of it. Read the way gd_class reads, over the same word form, with the first
# letter of a word in either case.
gd_dirclass() {  # <clause>
  local c="$1" w hits=""
  w=" ${c//[^[:alnum:]]/ } "
  case "$w" in *" "[Aa]"llowed directories step "*) hits="${hits}allowed-directories-step " ;; esac
  case "$w" in *" "[Aa]"dditionalDirectories "*) hits="${hits}additionalDirectories " ;; esac
  case "$w" in *" "[Aa]"dd dir "*) hits="${hits}add-dir " ;; esac
  case "$w" in *" "[Ss]"tep 4 "*) hits="${hits}step-4 " ;; esac
  printf '%s' "${hits% }"
}

# gd_scoped <clause> — 0 when <clause> gives the allowed-directories step only after the
# scope GD_SCOPE, or names no step at all: a clause naming no step is GA's, GP's or GM's
# finding, and a second code for the same defect would break the one-code specificity every
# control in group GD asserts. 1 when the step stands in the clause with no scope before it
# — the remedy then reads as the fix for any refusal, which is the one it is wrong for.
gd_scoped() {  # <clause>
  local cl="$1" pre
  case "$cl" in *"$GD_REMEDY"*) ;; *) return 0 ;; esac
  pre="${cl%%"$GD_REMEDY"*}"
  case "$pre" in *"$GD_SCOPE"*) return 0 ;; esac
  return 1
}

# ladder_refusal_check <contract> <e1-sentinel> — FINDING lines; returns 1 when any fired.
#   GB  a declaration could not be read — the G1 bullet, the G0-root bullet, the refusal
#       predicate's paragraph, or the remedy clause inside it: the declaration is
#       unreadable, which is not the same finding as absent
#   GR  G1 carries no refused branch
#   GA  G1's refused branch names no allowed-directories step
#   GX  G1's refused branch carries a word of the forbidden-remedy class
#   GF  G1 carries no ran-and-failed branch keyed on E1's sentinel
#   GC  G1 carries no canary-absent branch giving the canary copy
#   GP  G0-root carries no refused arm, or its refused arm names no allowed-directories
#       step, or carries a word of the forbidden-remedy class
#   GM  the refusal predicate's remedy clause names no allowed-directories step, or does
#       not name both of its admission mechanisms, or does not say what a refusal of the
#       directory class is, or carries a word of the forbidden-remedy class
#   GS  a clause that writes a refused read's remedy — G1's refused branch, G0-root's
#       refused arm or the predicate's remedy clause — gives the allowed-directories step
#       with no directory-class scope before it
#   GN  the refusal predicate carries no disposition for a refusal of any other kind, or
#       that disposition does not relay the refusal as the harness's own with no directory
#       remedy asserted, or carries a word of the directory-remedy class or of the
#       forbidden-remedy class
ladder_refusal_check() {
  local c="$1" sent="$2" g1 g0 pr rcl ocl cl hits found=0
  g1="$(ladder_block "$c" "$SECTION_HEADING" "$GD_G1_OPENER")"
  g0="$(ladder_block "$c" "$SECTION_HEADING" "$GD_G0_OPENER")"
  pr="$(ladder_block "$c" "$SECTION_HEADING" "$GD_PRED_OPENER")"
  rcl="$(remedy_clause "$pr")"
  if [ -z "$g1" ] || [ -z "$g0" ] || [ -z "$pr" ] || [ -z "$rcl" ]; then
    printf 'FINDING GB %s a declaration could not be read (G1 %s chars, G0-root %s chars, refusal predicate %s chars, its remedy clause %s chars)\n' \
      "${c##*/}" "${#g1}" "${#g0}" "${#pr}" "${#rcl}"
    return 1
  fi
  if cl="$(branch_clause "$g1" "$GD_LABEL_REFUSED")"; then
    case "$cl" in
      *"$GD_REMEDY"*) ;;
      *) printf 'FINDING GA %s G1'"'"'s refused branch names no %s\n' "${c##*/}" "$GD_REMEDY"; found=1 ;;
    esac
    if ! gd_scoped "$cl"; then
      printf 'FINDING GS %s G1'"'"'s refused branch gives the %s with no "%s" before it\n' "${c##*/}" "$GD_REMEDY" "$GD_SCOPE"; found=1
    fi
    hits="$(gd_class "$cl")"
    if [ -n "$hits" ]; then
      printf 'FINDING GX %s G1'"'"'s refused branch carries the forbidden-remedy class: %s\n' "${c##*/}" "$hits"; found=1
    fi
  else
    printf 'FINDING GR %s G1 carries no branch labelled "%s"\n' "${c##*/}" "$GD_LABEL_REFUSED"; found=1
  fi
  cl="$(branch_clause "$g1" "$GD_LABEL_FAILED")"
  if [ -z "$sent" ]; then
    printf 'FINDING GF %s no sentinel was supplied, so the ran-and-failed branch has nothing to be keyed on\n' "${c##*/}"; found=1
  else
    case "$cl" in
      *"$sent"*) ;;
      *) printf 'FINDING GF %s G1 carries no branch labelled "%s" keyed on the sentinel %s\n' "${c##*/}" "$GD_LABEL_FAILED" "$sent"; found=1 ;;
    esac
  fi
  cl="$(branch_clause "$g1" "$GD_LABEL_CANARY")"
  case "$cl" in
    *"$GD_CANARY_REMEDY"*) ;;
    *) printf 'FINDING GC %s G1 carries no branch labelled "%s" giving the canary copy\n' "${c##*/}" "$GD_LABEL_CANARY"; found=1 ;;
  esac
  if cl="$(branch_clause "$g0" "$GD_LABEL_G0_REFUSED")"; then
    case "$cl" in
      *"$GD_REMEDY"*) ;;
      *) printf 'FINDING GP %s G0-root'"'"'s refused arm names no %s\n' "${c##*/}" "$GD_REMEDY"; found=1 ;;
    esac
    if ! gd_scoped "$cl"; then
      printf 'FINDING GS %s G0-root'"'"'s refused arm gives the %s with no "%s" before it\n' "${c##*/}" "$GD_REMEDY" "$GD_SCOPE"; found=1
    fi
    hits="$(gd_class "$cl")"
    if [ -n "$hits" ]; then
      printf 'FINDING GP %s G0-root'"'"'s refused arm carries the forbidden-remedy class: %s\n' "${c##*/}" "$hits"; found=1
    fi
  else
    printf 'FINDING GP %s G0-root carries no arm labelled "%s"\n' "${c##*/}" "$GD_LABEL_G0_REFUSED"; found=1
  fi
  case "$rcl" in
    *"$GD_REMEDY"*) ;;
    *) printf 'FINDING GM %s the refusal predicate'"'"'s remedy clause names no %s\n' "${c##*/}" "$GD_REMEDY"; found=1 ;;
  esac
  case "$rcl" in
    *"$GD_REMEDY_SETTING"*) ;;
    *) printf 'FINDING GM %s the refusal predicate'"'"'s remedy clause names no %s\n' "${c##*/}" "$GD_REMEDY_SETTING"; found=1 ;;
  esac
  case "$rcl" in
    *"$GD_REMEDY_FLAG"*) ;;
    *) printf 'FINDING GM %s the refusal predicate'"'"'s remedy clause names no %s\n' "${c##*/}" "$GD_REMEDY_FLAG"; found=1 ;;
  esac
  case "$rcl" in
    *"$GD_SCOPE_DEF"*) ;;
    *) printf 'FINDING GM %s the refusal predicate'"'"'s remedy clause does not say what a refusal of the directory class is: no "%s"\n' "${c##*/}" "$GD_SCOPE_DEF"; found=1 ;;
  esac
  if ! gd_scoped "$rcl"; then
    printf 'FINDING GS %s the refusal predicate'"'"'s remedy clause gives the %s with no "%s" before it\n' "${c##*/}" "$GD_REMEDY" "$GD_SCOPE"; found=1
  fi
  hits="$(gd_class "$rcl")"
  if [ -n "$hits" ]; then
    printf 'FINDING GM %s the refusal predicate'"'"'s remedy clause carries the forbidden-remedy class: %s\n' "${c##*/}" "$hits"; found=1
  fi
  if ocl="$(other_clause "$pr")"; then
    case "$ocl" in
      *"$GD_OTHER_RELAY"*) ;;
      *) printf 'FINDING GN %s the refusal predicate'"'"'s disposition for a refusal of any other kind does not say it is "%s"\n' "${c##*/}" "$GD_OTHER_RELAY"; found=1 ;;
    esac
    hits="$(gd_dirclass "$ocl")"
    if [ -n "$hits" ]; then
      printf 'FINDING GN %s the refusal predicate'"'"'s disposition for a refusal of any other kind carries the directory-remedy class: %s\n' "${c##*/}" "$hits"; found=1
    fi
    hits="$(gd_class "$ocl")"
    if [ -n "$hits" ]; then
      printf 'FINDING GN %s the refusal predicate'"'"'s disposition for a refusal of any other kind carries the forbidden-remedy class: %s\n' "${c##*/}" "$hits"; found=1
    fi
  else
    printf 'FINDING GN %s the refusal predicate carries no disposition for a refusal of any other kind, from "%s" through "%s"\n' "${c##*/}" "$GD_OTHER_FROM" "$GD_OTHER_TO"; found=1
  fi
  return "$found"
}

# is_evid_line <line> — 0 iff the line OPENS with an evidence marker: one of the entry
# markers PIN3 derives from the canonical list (EVID_MARKS — each entry's opening token
# plus one space), or one of the retired wrapper openers declared above. It is the one
# predicate every consumer-side block count in this file uses, so the checker and the
# fixture-integrity counters in group CTL cannot come to disagree about what an evidence
# block is. The lists are read through a here-document rather than a pipeline, for group
# PF's reason: there is no second process, so nothing to signal and no status to aggregate.
is_evid_line() {
  local l="$1" mk
  while IFS= read -r mk || [ -n "$mk" ]; do
    [ -n "$mk" ] || continue
    case "$l" in "$mk"*) return 0 ;; esac
  done <<EOF
$EVID_MARKS
$EVID_RETIRED_OPENERS
EOF
  return 1
}

# ─────────────────────────────────────────────────────────────────────────────────
# The parameterized conformance checker. RP drives it against the REAL tree and CTL
# drives it against fixtures — the SAME code path, which is what makes CTL's arms
# evidence about RP's verdict rather than about a parallel implementation.
#
#   conformance_check <commands_dir> <canon_file> <citation_line> <canon_count> <pointer_line>
#
# Emits `FINDING <id> <file> <detail>` lines; returns 1 if any finding was emitted.
# ─────────────────────────────────────────────────────────────────────────────────
conformance_check() {
  local dir="$1" canon_file="$2" citation="$3" n="$4" pointer="$5"
  local found=0 f base line i
  local -a canon
  i=0
  while IFS= read -r line || [ -n "$line" ]; do
    i=$((i+1)); canon[$i]="$line"
  done < "$canon_file"

  for f in "$dir"/*/SKILL.md; do
    [ -e "$f" ] || continue
    base="$(verb_id "$f")"

    # -- header block: the citation line, byte-identical across every consumer -----
    local has_cite=0
    while IFS= read -r line || [ -n "$line" ]; do
      [ "$line" = "$citation" ] && { has_cite=1; break; }
    done < "$f"
    if [ "$has_cite" -eq 0 ]; then
      printf 'FINDING H1 %s contract header block absent (no citation line)\n' "$base"; found=1
    fi

    # -- the data-root pointer line, byte-identical across every consumer ----------
    # This is the one literal a consumer must hold BEFORE it can read anything: the
    # evidence entries name `<data-root>`, and the value behind that placeholder is
    # read from the pointer this line names. It is asserted byte-identical for the
    # same reason the citation line is — five files quietly naming four pointer paths
    # is four data roots, which is the drift surface this ladder exists to close. It
    # is compared against the line the CONTRACT declares, never against a literal held
    # here, so the contract stays the single home.
    local has_ptr=0
    if [ -n "$pointer" ]; then
      while IFS= read -r line || [ -n "$line" ]; do
        [ "$line" = "$pointer" ] && { has_ptr=1; break; }
      done < "$f"
      if [ "$has_ptr" -eq 0 ]; then
        printf 'FINDING H4 %s contract header carries no data-root-pointer line byte-identical to the contract'"'"'s\n' "$base"; found=1
      fi
    fi

    # -- contract-depth ------------------------------------------------------------
    local depth="" role=""
    while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in
        'contract-depth: G'[0-8]) depth="${line#contract-depth: G}" ;;
        'population-role: RESOLVE'|'population-role: CREATE') role="${line#population-role: }" ;;
      esac
    done < "$f"
    if [ -z "$depth" ]; then
      printf 'FINDING H2 %s contract-depth absent or malformed (want "contract-depth: G0".."G8")\n' "$base"; found=1
    fi
    if [ -z "$role" ]; then
      printf 'FINDING H3 %s population-role absent or malformed (want RESOLVE or CREATE)\n' "$base"; found=1
    fi

    # -- evidence prefix, byte-identical and EXACTLY the length its depth requires --
    # The required prefix length is derived from the declared depth: a file that runs
    # G3 or deeper reads trip-context.md and therefore needs the WHOLE canonical list;
    # G1-G2 needs E1 alone; G0 needs no trip and carries none. Deriving the deep case
    # from n rather than from a literal 2 is deliberate — when a later slice appends E3,
    # every deep consumer goes red until it carries the appended block, which is the
    # mechanism working rather than a defect.
    #
    # The comparison is an EQUALITY, graded in BOTH directions, because the contract
    # states an exact prefix and not a minimum. Carrying MORE of the list than the
    # declared depth requires is its own defect with its own code: a file's grants for
    # its entries are its declared minimum privilege, naming the tool each entry runs
    # and nothing wider, so a G1-G2 consumer that quietly acquires E2 either runs a
    # `grep` its grants do not name or declares `Bash(grep:*)` for a function it does
    # not have (ADR-007 §2, bound 2), and a minimum-only check stays green while that
    # happens. Equality also makes byte-identity TOTAL: with no remainder past `need`,
    # EVERY block the file carries is compared against the canonical, where a minimum
    # check left the surplus — which may be an arbitrary divergent copy — never
    # examined at all.
    #
    # When the depth is absent, H2 has already fired and the requirement is underivable,
    # so neither direction is graded: reporting a prefix defect against a depth the file
    # never declared would name the wrong thing.
    local need=0 depth_known=0
    if [ -n "$depth" ]; then
      depth_known=1
      if   [ "$depth" -ge 3 ]; then need="$n"
      elif [ "$depth" -ge 1 ]; then need=1
      else need=0
      fi
    fi
    local -a blocks
    local m=0
    while IFS= read -r line || [ -n "$line" ]; do
      if is_evid_line "$line"; then m=$((m+1)); blocks[$m]="$line"; fi
    done < "$f"
    if [ "$depth_known" -eq 1 ] && [ "$m" -lt "$need" ]; then
      printf 'FINDING P2 %s declares depth G%s (needs exactly %s evidence block(s)) but carries %s\n' \
        "$base" "$depth" "$need" "$m"; found=1
    elif [ "$depth_known" -eq 1 ] && [ "$m" -gt "$need" ]; then
      printf 'FINDING P3 %s declares depth G%s (needs exactly %s evidence block(s)) but carries %s — a surplus block is a tool grant this file has no function for\n' \
        "$base" "$depth" "$need" "$m"; found=1
    fi
    i=1
    while [ "$i" -le "$need" ] && [ "$i" -le "$m" ]; do
      if [ "${blocks[$i]}" != "${canon[$i]}" ]; then
        printf 'FINDING P1 %s evidence block %s is not byte-identical to canonical E%s\n' \
          "$base" "$i" "$i"; found=1
      fi
      i=$((i+1))
    done

    # -- contract-depth equals the maximum depth in the file's own verb table ------
    # Rows are `| verb | lifecycle | mode | destination | depth |`. The depth cell is
    # read by FIELD INDEX, not by a row-wide match: a row-wide matcher would also read
    # a `G8` mentioned in the lifecycle or mode cell and silently agree with itself.
    #
    # The cell is NORMALISED before it is matched, rather than matched with a widened
    # pattern. Padding is stripped, then a code-span rendering is stripped: the contract file's
    # own consumer table renders every depth value as a code span, so that is the only
    # rendered example a command author has to copy, and `G8` and a backticked `G8` are
    # the same value. Without this, `rows` falls to 0 on a table that is PRESENT and the
    # checker reports it absent — a finding that names the wrong defect entirely.
    # Normalising is deliberately narrower than widening the match: the pattern still
    # admits exactly G0-G8, so a backticked `G9`, `GG1` or `TBD` is still not a depth and
    # a table carrying only those still reads as declaring none.
    local maxd=-1 rows=0 c1 c3 c5 rest d
    local BT='`'
    while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in
        '|'*)
          IFS='|' read -r _ c1 _ c3 _ c5 rest <<EOF
$line
EOF
          d="${c5// /}"; d="${d//$BT/}"
          case "$d" in
            G[0-8])
              rows=$((rows+1))
              d="${d#G}"
              [ "$d" -gt "$maxd" ] && maxd="$d"
              ;;
          esac
          ;;
      esac
    done < "$f"
    #
    # D2 IS ROLE-NEUTRAL, and that is a repair rather than a preference. It used to fire
    # only for `population-role: RESOLVE`, and the control-fixture builder below made a
    # verb table only for RESOLVE fixtures, so a CREATE consumer carrying no table
    # produced NO FINDING AT ALL. The consequence was not confined to D2: with `rows` at
    # 0 the checker takes this branch and never reaches D1 either, so a CREATE consumer's
    # `contract-depth` was unchecked in BOTH directions — and `contract-depth` is what
    # fixes the evidence prefix a file carries, which is the whole basis of /trip-new's
    # narrower `Bash(ls:*)` grant (ADR-007 §2, bound 2). /trip-new was therefore the one
    # consumer whose depth declaration could not be machine-checked while being the
    # guard's FIRST real population.
    #
    # The contract carries no role qualifier on this requirement: its header block lists
    # the per-verb requirement table as a field every consumer carries, and it states
    # `contract-depth` equals the maximum depth in that file's own verb table for every
    # consumer — G2's `CREATE` exception is bounded to G2's own dispositions and reaches
    # nothing else in the section. The role is reported in the finding for diagnosis and
    # is read by nothing.
    if [ "$rows" -eq 0 ]; then
      printf 'FINDING D2 %s carries no per-verb requirement table (no row carries a depth cell reading G0-G8), so its contract-depth has nothing to be checked against [population-role: %s]\n' \
        "$base" "${role:-absent}"; found=1
    elif [ -n "$depth" ] && [ "$maxd" != "$depth" ]; then
      printf 'FINDING D1 %s contract-depth G%s does not equal the maximum depth in its own verb table (G%s)\n' \
        "$base" "$depth" "$maxd"; found=1
    fi
  done
  return "$found"
}

# ── THE HERE-STRING IS LOAD-BEARING, NOT A STYLE CHOICE. Read this before "simplifying"
# it back into a pipeline.
#
# `grep -q` exits the instant it matches, by specification. Feeding it from a pipeline
# whose writer has not finished writing kills that writer with SIGPIPE, and `pipefail` —
# set at the top of this file — then reports the PIPELINE as failed even though the match
# succeeded. The result is a test verdict that depends on process scheduling. A here-string
# is a redirection on a SIMPLE COMMAND, not a pipeline, so pipefail has no second status to
# aggregate and there is no second process to signal. The bytes grep reads are identical:
# bash appends exactly one newline, which is what the `printf '%s\n'` it replaced did.
#
# THIS HELPER IS THE INVERTED POLARITY, AND IT IS THE DANGEROUS HALF. Group RP reads
# `if has_finding "$RP_OUT" 'H1'; then FAIL`, and CTLcs/CTLhs read `if ! has_finding …;
# then PASS`. In BOTH the spurious non-zero resolves toward the quiet answer: a real
# finding goes unreported and the arm records a pass on a state that carries it. Nothing
# announces that, so it cannot be caught by re-running the way a false red can. That is
# why this is closed at the shape rather than at the arms where the defect was first seen
# in the taxonomy suite, which were all `if <test>; then PASS` sites. Group PF keeps it
# closed.
has_finding() { grep -qE "^FINDING ($2) " <<<"$1"; }
popstat()     { printf '%s\n' "$1" | sed -n "s/^POPSTAT $2 //p" | awk 'NR == 1'; }
# `show` keeps its pipeline deliberately. Its exit status is never consulted — it is called
# for its OUTPUT, so there is no verdict for a spurious status to corrupt. The defect is a
# pipeline whose STATUS is read, not a pipeline.
show()        { printf '%s\n' "$1" | grep -E "^FINDING ($2) " | sed 's/^/      /'; }

# A directory's content-and-layout state, as a file count plus a digest of every file
# under it. Group CTL snapshots the repository's OWN consumer directory with this before
# it builds its first fixture and again after its last, so CTLe's "nothing was written
# into the repository" half is a measured comparison rather than an assertion. An absent
# directory is reported as a distinct state rather than as an empty one, because a write
# that CREATES the directory must register as a change.
tree_state() {  # <dir> -> "<file-count> <digest>"
  local n d
  if [ ! -d "$1" ]; then
    printf '0 absent'
    return
  fi
  n="$(find "$1" -type f | wc -l | tr -d ' ')"
  d="$(find "$1" -type f -exec cksum {} + | LC_ALL=C sort | cksum)"
  printf '%s %s' "$n" "$d"
}

# ═════════════════════════════════════════════════════════════════════════════════
# Group PIN — the canonical literals, read from reference/trip-resolution.md. The guard holds no copy.
# ═════════════════════════════════════════════════════════════════════════════════
echo "── Group PIN — the canonical contract, extracted from reference/trip-resolution.md (never copied into this file)."

PIN_OK=1
if [ ! -r "$CONTRACT_DOC" ]; then
  FAIL "PIN0: reference/trip-resolution.md is not readable — the canonical source is absent, so nothing below can be asserted"
  PIN_OK=0
else
  # PIN1 — uniquely named. -x -F: a whole-line fixed-string match, so no regex dialect
  # and no substring can decide this.
  SECN="$(grep -c -x -F -- "$SECTION_HEADING" "$CONTRACT_DOC")"
  [ -n "$SECN" ] || SECN=0
  if [ "$SECN" -eq 1 ]; then
    PASS "PIN1: reference/trip-resolution.md carries exactly one \"$SECTION_HEADING\" section — a single normative home"
  else
    FAIL "PIN1: expected exactly one \"$SECTION_HEADING\" heading in reference/trip-resolution.md, found $SECN"
    PIN_OK=0
  fi
fi

CANON_FILE="$WORK/canonical"
: > "$CANON_FILE"
CANON_N=0
CITATION=""
if [ "$PIN_OK" -eq 1 ]; then
  # PIN2 — the evidence list: a fenced literal whose entries are indexed contiguously
  # from E1. The index prefix is stripped here; what a consumer carries is the body.
  idx_ok=1; expect=1
  while IFS= read -r raw || [ -n "$raw" ]; do
    [ -n "$raw" ] || continue
    if [[ "$raw" =~ ^E([0-9]+)\ \ (.*)$ ]]; then
      if [ "${BASH_REMATCH[1]}" != "$expect" ]; then idx_ok=0; fi
      printf '%s\n' "${BASH_REMATCH[2]}" >> "$CANON_FILE"
      CANON_N=$((CANON_N+1)); expect=$((expect+1))
    else
      idx_ok=0
    fi
  done <<EOF
$(fence_block "$CONTRACT_DOC" "$EVIDENCE_FENCE" "$SECTION_HEADING")
EOF
  if [ "$CANON_N" -ge 1 ] && [ "$idx_ok" -eq 1 ]; then
    PASS "PIN2: canonical evidence list extracted — $CANON_N entr(y/ies), indexed contiguously from E1"
  else
    FAIL "PIN2: could not extract a contiguously-indexed evidence list from the \`$EVIDENCE_FENCE\` fence (entries=$CANON_N, indexing_ok=$idx_ok)"
    PIN_OK=0
  fi

  # PIN3 — the entries' SHAPE, and it changed with the carrier. The list used to be a
  # set of `!`-prefixed pre-execution blocks; it is now a set of commands the AGENT runs
  # as tool calls, because a pre-execution block is expanded by the harness and the
  # harness substitutes no name for an operator data root. So the `!` prefix is now a
  # DEFECT rather than a requirement, and this arm grades it in that direction.
  #
  # Four content limbs, and the last two are the ones that make the defect unreachable
  # rather than merely fixed: `CLAUDE_PROJECT_DIR` is the launching-workspace root whose
  # use IS the defect, and `<data-root>` is the placeholder the ladder resolves. An entry
  # naming the first, or failing to name the second, is the original bug re-entering
  # through the one surface every consumer copies byte-identically.
  #
  # Two shape limbs follow, and they exist because of the harness rather than the shell.
  # `wrapped`: no entry may open with a retired wrapper opener (declared beside the other
  # constants at the top of this file). The shell parses the bare list exactly as it parsed
  # the group, so a wrapper adds no meaning — but Claude Code refuses a brace group that
  # contains a quote character on its shape whatever the grants, and a subshell with or
  # without them, and reference/trip-resolution.md § "Resolving a trip" records that measurement as its single
  # home. This limb is that constraint made a machine check at the declaration surface, so
  # an edit that re-wraps an entry "for safety" is a red check rather than a refusal on
  # every invocation. `nolead`: every entry must open with a command word — a backtick
  # followed by a lowercase letter — because that word is what the consumer detector keys
  # on. An entry that ever has to open with something else needs the detector moved to a
  # different key (carrying each entry's index label into its consumers is the recorded
  # alternative), never this limb relaxed.
  #
  # The detector's markers are derived here rather than written down: one per entry, its
  # opening token — the text before its first space — plus one space. A hard-coded marker
  # is the same drift surface one size smaller: it would go on matching a retired spelling
  # after the contract moved on, the consumer detector would find ZERO blocks in every file,
  # and the suite would report five short prefixes instead of one changed marker. One
  # marker per entry rather than one shared by all of them, because the only prefix the
  # entries ever shared was the wrapper the `wrapped` limb now forbids; unwrapped, each
  # entry opens with its own read. The retired wrapper openers are markers too (see
  # is_evid_line), so a stale wrapped copy left in a consumer is still counted and graded —
  # P1 at its index, P3 as a surplus — instead of passing unseen. The list carries a new
  # name rather than reusing the singular one it replaces, so a site still reading the old
  # name dies under `set -u` instead of matching nothing.
  bad=0; wrapped=0; nolead=0
  EVID_MARKS=""; EVID_MARKS_SHOWN=""
  while IFS= read -r e || [ -n "$e" ]; do
    case "$e" in '!'*) bad=$((bad+1)) ;; esac
    case "$e" in *'2>&1'*) ;; *) bad=$((bad+1)) ;; esac
    case "$e" in *'CLAUDE_PROJECT_DIR'*) bad=$((bad+1)) ;; esac
    case "$e" in *'<data-root>'*) ;; *) bad=$((bad+1)) ;; esac
    while IFS= read -r op || [ -n "$op" ]; do
      [ -n "$op" ] || continue
      case "$e" in "$op"*) wrapped=$((wrapped+1)) ;; esac
    done <<EOF
$EVID_RETIRED_OPENERS
EOF
    lead=""
    case "$e" in *' '*) lead="${e%% *}" ;; esac
    case "$lead" in
      '`'[[:lower:]]*)
        mk="$lead "
        EVID_MARKS="$EVID_MARKS$mk
"
        EVID_MARKS_SHOWN="$EVID_MARKS_SHOWN \"$mk\"" ;;
      *) nolead=$((nolead+1)) ;;
    esac
  done < "$CANON_FILE"
  if [ "$CANON_N" -ge 1 ] && [ "$bad" -eq 0 ] && [ "$wrapped" -eq 0 ] && [ "$nolead" -eq 0 ] && [ -n "$EVID_MARKS" ]; then
    PASS "PIN3: all $CANON_N canonical entries are agent-run reads — none carries the retired \`!\` pre-execution prefix, every one captures stderr, every one resolves against the \`<data-root>\` placeholder, none names CLAUDE_PROJECT_DIR, none is wrapped in a brace group or a subshell, and every one opens with a command word, from which the consumer detector derives one marker per entry:${EVID_MARKS_SHOWN}"
  else
    FAIL "PIN3: $bad canonical entr(y/ies) are \`!\`-prefixed, do not capture stderr, name CLAUDE_PROJECT_DIR, or do not name <data-root>; $wrapped open with a retired wrapper — a brace group (the harness refusal reads \"Contains brace with quote character (expansion obfuscation)\") or a subshell, both refused on their shape whatever the grants; $nolead do not open with a command word (a backtick then a lowercase letter), so the consumer detector has no marker to derive from them. Markers derived:${EVID_MARKS_SHOWN:- none}"
    PIN_OK=0
  fi

  # PIN4 — the header block's first line is the citation line.
  CITATION="$(fence_block "$CONTRACT_DOC" "$HEADER_FENCE" "$SECTION_HEADING" | awk 'NR == 1')"
  if [ -n "$CITATION" ]; then
    PASS "PIN4: contract header citation line extracted — \"$CITATION\""
  else
    FAIL "PIN4: could not extract a citation line from the \`$HEADER_FENCE\` fence"
    PIN_OK=0
  fi

  # PIN6 — the data-root pointer line. The evidence entries name `<data-root>`; this is
  # the line that says where the value behind that placeholder is read from, and it is
  # the ONE literal a consumer needs before it can open anything. Extracted from the
  # contract's own header fence so the contract remains its single home — a literal here
  # would be the second source PIN5 exists to forbid, one field over.
  #
  # Read with a while-loop, NOT `fence_block … | grep -m1 …`. A pipe into a reader that
  # stops at its first match kills the writer with SIGPIPE, and `pipefail` — set at the
  # top of this file — then reports the pipeline failed even though the match succeeded.
  # Group PF exists because that defect was found here before; this is the same shape.
  POINTER_LINE=""
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'data-root-pointer: '*) [ -z "$POINTER_LINE" ] && POINTER_LINE="$line" ;;
    esac
  done <<EOF
$(fence_block "$CONTRACT_DOC" "$HEADER_FENCE" "$SECTION_HEADING")
EOF
  if [ -n "$POINTER_LINE" ] && [ "$POINTER_LINE" != 'data-root-pointer: ' ]; then
    PASS "PIN6: contract header data-root pointer line extracted — \"$POINTER_LINE\""
  else
    FAIL "PIN6: the \`$HEADER_FENCE\` fence declares no non-empty \"data-root-pointer: \" line — the evidence entries name <data-root> and nothing says where its value is read from"
    PIN_OK=0
  fi
fi

# PIN5 — THE SELF-CHECK THIS SUITE EXISTS FOR. A guard holding its own copy of the
# canonical is a SECOND SOURCE OF TRUTH: it would go green while the documented contract
# drifted away from it. So no canonical entry may appear in this file. The second limb is
# the control arm — the same fixed-string probe MUST fire against reference/trip-resolution.md, or the zero
# on this file is a broken probe rather than a clean result.
if [ "$PIN_OK" -eq 1 ]; then
  self_hits=0; src_hits=0
  while IFS= read -r e || [ -n "$e" ]; do
    [ -n "$e" ] || continue
    h_self="$(grep -c -F -- "$e" "$0")";        [ -n "$h_self" ] || h_self=0
    h_src="$(grep -c -F -- "$e" "$CONTRACT_DOC")"; [ -n "$h_src" ]  || h_src=0
    self_hits=$((self_hits+h_self)); src_hits=$((src_hits+h_src))
  done < "$CANON_FILE"
  if [ "$self_hits" -eq 0 ] && [ "$src_hits" -ge "$CANON_N" ]; then
    PASS "PIN5: this script holds NO copy of any canonical entry (0 hits) while the same probe finds all $CANON_N in reference/trip-resolution.md ($src_hits hits) — control arm fires"
  else
    FAIL "PIN5: the one-home seam is gone or the probe is broken (this_file=$self_hits reference/trip-resolution.md=$src_hits of $CANON_N)"
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────────
# THE POPULATION EQUALITY — why a green RP is not, on its own, evidence.
#
# Every RP assertion below is universally quantified over the consumer files it finds. A
# zero population therefore satisfies all of them, and the VACUOUS verdict exists to say
# so — but VACUOUS increments a counter and nothing more, so before this slice the suite
# could exit 0 while grading no consumer at all. An empty population is not a hypothetical
# here: it is what a directory move produces, and this surface was moved.
#
# Two things close it, and they are different in kind. The exit rule at the foot of this
# file now reads `vacuous` as well as `fail`, so a vacuous group cannot report green. And
# the arms below assert the observed consumer set EQUALS the set the contract declares, in
# both directions — which is strictly stronger than a floor, because it also catches a
# consumer file that exists while the contract declares no row for it.
#
# NO FROZEN DENOMINATOR. The declared side is derived from the contract's own consumer
# table, by the table's own definition of what a consumer row is — its population-role
# cell reads RESOLVE or CREATE — so adding a sixth verb to the contract turns this red
# until the file lands, and adding the file turns it red until the contract declares it.
# No numeral appears on either side of the comparison.
# ─────────────────────────────────────────────────────────────────────────────────

# declared_consumers <contract> — the consumer verbs the contract itself declares, one per
# line. The first cell carries the invocation, which may be rendered with an argument
# signature (`/trip <verb>`), so the verb is its first whitespace-delimited token.
declared_consumers() {
  local f="$1" line c1 c3 rest v in_sec=0
  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$in_sec" -eq 0 ]; then
      [ "$line" = "$SECTION_HEADING" ] && in_sec=1
      continue
    fi
    case "$line" in '# '*|'## '*|'### '*) break ;; esac
    case "$line" in '|'*) ;; *) continue ;; esac
    IFS='|' read -r _ c1 _ c3 rest <<EOF
$line
EOF
    c3="${c3// /}"; c3="${c3//\`/}"
    case "$c3" in RESOLVE|CREATE) ;; *) continue ;; esac
    v="${c1//\`/}"; v="${v// /}"; v="${v#/}"; v="${v%%<*}"
    [ -n "$v" ] && printf '%s\n' "$v"
  done < "$f"
}

# pop_check <consumer-root> <declared-file> — the observed consumer set against the
# declared one, BOTH directions. Emits FINDING lines plus one POPSTAT line carrying the
# matched / declared / surplus counts, so the caller asserts a positive equality over two
# non-empty derived sets rather than the absence of a finding.
pop_check() {
  local dir="$1" decl="$2" f v d obs="" matched=0 declared=0 extra=0
  for f in "$dir"/*/SKILL.md; do
    [ -e "$f" ] || continue
    obs="$obs$(verb_id "$f")
"
  done
  while IFS= read -r d; do
    [ -n "$d" ] || continue
    declared=$((declared+1))
    case "
$obs" in
      *"
$d
"*) matched=$((matched+1)) ;;
      *)  printf 'FINDING Q1 %s the contract declares this consumer and no %s/SKILL.md answers to it\n' "$d" "$d" ;;
    esac
  done < "$decl"
  while IFS= read -r v; do
    [ -n "$v" ] || continue
    if ! grep -qxF -- "$v" "$decl"; then
      extra=$((extra+1))
      printf 'FINDING Q2 %s a consumer file exists that the contract declares no row for\n' "$v"
    fi
  done <<EOF
$obs
EOF
  printf 'POPSTAT MATCHED %s\n' "$matched"
  printf 'POPSTAT DECLARED %s\n' "$declared"
  printf 'POPSTAT EXTRA %s\n' "$extra"
}

# ═════════════════════════════════════════════════════════════════════════════════
# Group RP — the real consumer population.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group RP — the real consumer population under skills/."

CMD_DIR="$ROOT/skills"
RP_POP=0
if [ -d "$CMD_DIR" ]; then
  for f in "$CMD_DIR"/*/SKILL.md; do [ -e "$f" ] && RP_POP=$((RP_POP+1)); done
fi

if [ "$PIN_OK" -ne 1 ]; then
  FAIL "RP0: the canonical could not be extracted, so no consumer can be checked against it"
elif [ "$RP_POP" -eq 0 ]; then
  # Not a PASS. The assertions below are universally quantified over an empty set, so
  # they are vacuously true and prove nothing whatsoever about conformance. Saying so
  # is the whole point of this branch — the count is printed so the transition to a
  # real population is visible in the log rather than inferred.
  if [ -d "$CMD_DIR" ]; then why="the directory exists and holds no <verb>/SKILL.md"; else why="the directory does not exist"; fi
  VACUOUS "RP: observed consumer population = 0 ($why). Every RP assertion is vacuously true and proves NOTHING about conformance. Group CTL below is what makes this run meaningful."
else
  RP_OUT="$(conformance_check "$CMD_DIR" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; RP_RC=$?
  echo "  observed consumer population = $RP_POP file(s)"
  if has_finding "$RP_OUT" 'H1'; then FAIL "RP1: a consumer is missing the contract header block"; show "$RP_OUT" 'H1'
  else PASS "RP1: all $RP_POP consumer(s) carry the contract header citation line, byte-identical"; fi
  if has_finding "$RP_OUT" 'H2|H3'; then FAIL "RP2: a consumer's contract-depth or population-role is absent or malformed"; show "$RP_OUT" 'H2|H3'
  else PASS "RP2: all $RP_POP consumer(s) declare a well-formed contract-depth and population-role"; fi
  # RP8 is written in the REMEDIATED form rather than the polarity-negative one its RP
  # siblings carry. Those five are a declared residual; a NEW site joining a residual is
  # how a residual stops draining. `expect_rc 1` grades an exact status, so an absent or
  # renamed `has_finding` reports rc=127 as a FAIL naming the missing subject instead of
  # reaching this arm's PASS limb the way a genuine no-finding does. `show` prints only
  # when an H4 finding exists, so the detail is silent on a pass.
  expect_rc 1 "RP8" "all $RP_POP consumer(s) carry the contract's data-root-pointer line byte-identical — \"$POINTER_LINE\" — so every consumer resolves <data-root> from one declared source rather than from the directory the session happens to be in" -- has_finding "$RP_OUT" 'H4'
  show "$RP_OUT" 'H4'
  if has_finding "$RP_OUT" 'P1'; then FAIL "RP3: a consumer's evidence block diverges from the canonical"; show "$RP_OUT" 'P1'
  else PASS "RP3: every evidence block in all $RP_POP consumer(s) is byte-identical to the canonical at its index"; fi
  # P2 and P3 are the two directions of ONE rule, so they are surfaced together and the
  # group-level verdict is stated direction-neutrally; the finding line printed by `show`
  # is what names which direction, and each code carries its own message.
  if has_finding "$RP_OUT" 'P2|P3'; then FAIL "RP4: a consumer's evidence prefix is not exactly the one its declared depth requires"; show "$RP_OUT" 'P2|P3'
  else PASS "RP4: every consumer carries exactly the contiguous evidence prefix its declared depth requires — no fewer blocks, and no more"; fi
  if has_finding "$RP_OUT" 'D1|D2'; then FAIL "RP5: a consumer's contract-depth disagrees with its own verb table"; show "$RP_OUT" 'D1|D2'
  else PASS "RP5: every consumer's contract-depth equals the maximum depth in its own verb table"; fi
  # Self-consistency: every finding the checker emitted must have been surfaced above.
  if [ "$RP_RC" -eq 0 ]; then PASS "RP6: the checker returned 0 — no finding of any id went unsurfaced"
  else
    if has_finding "$RP_OUT" 'H1|H2|H3|H4|P1|P2|P3|D1|D2'; then PASS "RP6: the checker returned $RP_RC and every finding it emitted is accounted for above"
    else FAIL "RP6: the checker returned $RP_RC but emitted no finding the assertions above recognise"; fi
  fi
fi

# RP7 is graded OUTSIDE the population branch above, deliberately. Every other RP arm is
# quantified over the population, so a zero population satisfies it; this one is an
# assertion ABOUT the population and must therefore still run — and fail — when it is zero.
DECL_FILE="$WORK/declared-consumers"
declared_consumers "$CONTRACT_DOC" > "$DECL_FILE"
POP_OUT="$(pop_check "$CMD_DIR" "$DECL_FILE")"
POP_MATCHED="$(popstat "$POP_OUT" MATCHED)"; POP_DECLARED="$(popstat "$POP_OUT" DECLARED)"
POP_EXTRA="$(popstat "$POP_OUT" EXTRA)"
if [ "${POP_DECLARED:-0}" -ge 1 ] && [ "$RP_POP" -ge 1 ] \
   && [ "${POP_MATCHED:-0}" -eq "${POP_DECLARED:-0}" ] && [ "${POP_EXTRA:-0}" -eq 0 ]; then
  PASS "RP7: the observed consumer set EQUALS the set the contract declares — $POP_MATCHED of $POP_DECLARED declared row(s) answered by a <verb>/SKILL.md, and $POP_EXTRA consumer file(s) the contract declares no row for. Both sides are derived (the declared side from the consumer table's own RESOLVE/CREATE role cell) and both are non-empty, so this is a measured equality and not a floor a vanished population would satisfy"
else
  FAIL "RP7: the observed consumer set does not equal the contract's declared set — matched=${POP_MATCHED:-?} declared=${POP_DECLARED:-?} surplus=${POP_EXTRA:-?} observed_files=$RP_POP. A zero on either side is itself the finding: the assertions above are quantified over the population and would pass over an empty one"
  show "$POP_OUT" 'Q1|Q2'
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group CTL — the control case. Fixture-driven in $WORK; the repo is NEVER mutated,
# so the control re-proves itself on every push instead of decaying into a one-time
# demonstration. Population 5 by construction, at every wave.
#
# Every arm carries a FIXTURE-INTEGRITY assertion graded FIRST: a control built on a
# fixture that was never constructed is a green proving nothing, one level down.
#
# THE INVARIANT A LATER CONTRIBUTOR MUST HOLD: every failure code `conformance_check`
# can emit has a must-fire arm here. An emitted code with no arm is a check that has
# never been observed to fire, and an unexercised check is indistinguishable from one
# that CANNOT fire — the assertion may already be inert and the suite would stay green
# saying so. When a later slice adds a code, it adds an arm in this group in the same
# change. The arms below are keyed to their code so the correspondence is readable:
#   a  clean tree, MUST NOT FIRE      b  P1     c  H1     d  P2     op P3
#   nd H2    nr H3    nt D2 (RESOLVE)    nc D2 (CREATE)
#   dm D1 (max computation)    dd D1 (field-index read)    dc D1 (CREATE)
#   cs code-span depth cells, MUST NOT FIRE      cx D2 (code-span specificity)
#   hs H2 (code-span HEADER depth — fires, while the same rendering in the CELL passes)
#   mx P3 (marker specificity — a line opening with an entry's own marker is counted, and a
#          line opening with any other code span is not, except a retired wrapper opener,
#          which is counted by design and graded by arms wr and ws. "Any other" includes a
#          span that begins with an entry's command word but runs on into a longer word
#          where the marker has its delimiter, and CTLmx4 grades that specimen on its own)
#   wr P3 (a surplus copy in the retired wrapper shape is counted, not passed over)
#   ws P3 (the same for the other retired wrapper shape, a subshell — wr's copy is a brace
#          group, so the brace and subshell openers each have an arm of their own)
# and CTL-e is graded LAST, so the before/after comparison it makes covers every fixture
# above it rather than a prefix of them.
#
# THE DETECTOR'S BOUNDARY, STATED BY ITS GROUNDS RATHER THAN BY A COUNT. An evidence block
# is recognised by how its line OPENS — with an entry's own derived marker, or with a
# retired wrapper opener — and by nothing else. A copy of an entry that opens with neither
# is therefore not counted at all: a non-wrapped copy whose first word differs from every
# entry's, such as one prefixed `LC_ALL=C`, reads to the detector as prose, and P1, P2 and
# P3 all pass over it. Arms wr and ws cover the retired wrapped spellings, a brace group and
# a subshell — the copy a rebase is likeliest to leave beside its replacement — and nothing
# here claims more than that.
# Closing the rest would mean recognising a block by its POSITION rather than its opener,
# which was considered and not taken.
#
# THE COUNT OF ARMS IS DELIBERATELY NOT RESTATED ANYWHERE ELSE. The keys above are the
# inventory; a number copied into a second file is a copy with no assertion behind it,
# which is the exact failure mode this suite exists to catch. The workflow file therefore
# describes the invariant and points here rather than carrying its own tally.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group CTL — control case: the checker shown PASSING on a correct tree and FAILING on each deliberate defect."

if [ "$PIN_OK" -ne 1 ]; then
  FAIL "CTL0: the canonical could not be extracted, so no fixture can be built from it — the control case did not run, which is a failure and not a pass"
else
  # Every directory mk_tree is asked to build into is RECORDED here, at the point of
  # construction, and CTLe grades the recorded paths. A glob of what happens to exist
  # under the temp dir could not see a fixture built somewhere ELSE, which is the one
  # thing that arm needs to detect — so the list is built from the arguments actually
  # passed rather than discovered afterwards.
  CTL_FIXTURE_DIRS=""
  # The repository's own consumer directory, snapshotted BEFORE the first fixture is
  # built. CTLe compares it against the same measurement taken after the last one.
  CTL_CMD_BEFORE="$(tree_state "$CMD_DIR")"

  # Fixtures are BUILT from the extracted canonical, never sed-patched and never
  # literal: a literal here would be the very second source PIN5 forbids.
  mk_consumer() {  # <dir> <basename> <depth> <role> <variant>
    local d="$1" name="$2" depth="$3" role="$4" variant="$5"
    local i lim
    mkdir -p "$d/$name"
    {
      printf -- '---\ndescription: fixture\n---\n\n# %s\n\n' "$name"
      # evidence prefix
      lim="$depth"
      if [ "$variant" = "shortprefix" ]; then lim=1
      elif [ "$variant" = "overprefix" ]; then lim="$CANON_N"
      elif [ "$depth" -ge 3 ]; then lim="$CANON_N"
      elif [ "$depth" -ge 1 ]; then lim=1
      else lim=0
      fi
      i=1
      while [ "$i" -le "$lim" ]; do
        if [ "$i" -eq 1 ] && [ "$variant" = "nostderr" ]; then
          printf '%s\n\n' "$MUTATED"
        else
          printf '%s\n\n' "$(sed -n "${i}p" "$CANON_FILE")"
        fi
        i=$((i+1))
      done
      # `markerprose` follows the prefix with three prose lines: one opening with a code span
      # that is no entry's marker, one opening with the first derived marker, and one opening
      # with a code span that begins with that marker's command word but runs on into a
      # longer word where the marker has its delimiter. The detector must count the second
      # and neither of the others (arm mx).
      if [ "$variant" = "markerprose" ]; then
        printf '%s\n\n' '`/trip status` reports where the trip stands.'
        printf '%s%s\n\n' "$MX_MARK1" 'lists the trips directory in prose rather than as an entry.'
        printf '%s%s\n\n' "$MX_WIDE1" " names another command, one whose name only begins with an entry's command word."
      fi
      # `wrapsurplus` follows the complete prefix with a copy of E1 put back into the
      # retired wrapper shape — the transition artifact a rebase leaves when an old line
      # survives beside its replacement (arm wr).
      if [ "$variant" = "wrapsurplus" ]; then
        printf '%s\n\n' "$RETIRED1"
      fi
      # `wrapsurplussub` is the same artifact in the other retired wrapper shape, a subshell
      # (arm ws). It is a variant of its own rather than a second line in `wrapsurplus`: a
      # fixture carrying both copies would still fire P3 on whichever copy's opener stayed
      # declared, so deleting the other opener would leave its arm green.
      if [ "$variant" = "wrapsurplussub" ]; then
        printf '%s\n\n' "$RETIRED1SUB"
      fi
      # contract header block. Each omission is its own variant so a defect arm removes
      # exactly one field: an arm whose fixture broke several things at once proves the
      # checker fired, not WHICH assertion fired.
      [ "$variant" = "noheader" ] || printf '%s\n' "$CITATION"
      # `spandepth` renders the HEADER's depth as a code span — the rendering the verb
      # table's depth CELL accepts and this line does not. It is its own variant so the
      # arm it feeds changes exactly one thing.
      if   [ "$variant" = "nodepth" ];   then :
      elif [ "$variant" = "spandepth" ]; then printf 'contract-depth: `G%s`\n' "$depth"
      else                                    printf 'contract-depth: G%s\n' "$depth"
      fi
      [ "$variant" = "norole" ]   || printf 'population-role: %s\n' "$role"
      # The data-root pointer line, taken from the CONTRACT's own header fence — never a
      # literal here, for PIN5's reason. `nopointer` withholds it from the RESOLVE
      # consumer so CTLnp has a fixture that changes exactly one field.
      [ "$variant" = "nopointer" ] || printf '%s\n' "$POINTER_LINE"
      printf '\n'
      # The table is built for EVERY role, not only RESOLVE. Building it only for
      # RESOLVE was the second half of D2's asymmetry: the clean tree's CREATE consumer
      # carried no table, so CTLa2's silence about it was the ROLE EXEMPTION and not a
      # verdict, and no arm could have caught the exemption. `notable` withholds it from
      # the RESOLVE consumer and `notablecreate` from the CREATE one.
      if [ "$variant" != "notable" ] && [ "$variant" != "notablecreate" ]; then
        printf '| verb | lifecycle | mode | destination | depth |\n'
        printf '|---|---|---|---|---|\n'
        case "$variant" in
          depthmismatch)
            # The table tops out at G2 while the file declares G8. Two rows, not one, so
            # the arm exercises the MAXIMUM rather than a single-row equality: a checker
            # that read the first depth cell it met would report G1 and be caught.
            printf '| status | ACTIVE | any | any | G1 |\n'
            printf '| act | ACTIVE | resolved | decided | G2 |\n'
            ;;
          depthdecoy)
            # Every DEPTH cell reads G1, but a decoy `G8` sits in the mode cell of one
            # row and the lifecycle cell of the other — the two cells the checker names.
            # A row-wide matcher reads a decoy, agrees with the declared G8 and stays
            # silent; the field-index read sees G1 and fires. This fixture is the only
            # thing that tells those two implementations apart.
            printf '| status | ACTIVE | G8 | any | G1 |\n'
            printf '| act | G8 | resolved | decided | G1 |\n'
            ;;
          depthmismatchcreate)
            # The CREATE partner of `depthmismatch`: the file declares G2 while its table
            # tops out at G1. Two rows again, so the arm exercises the MAXIMUM for this
            # role rather than a single-row equality.
            printf '| new | ACTIVE | any | any | G0 |\n'
            printf '| new-from | ACTIVE | any | any | G1 |\n'
            ;;
          codespan|spandepth)
            # Every depth cell rendered as a CODE SPAN — which is exactly how the contract file's
            # own consumer table renders every depth value, and therefore the only
            # rendered example a command author has to copy. The table is PRESENT and its
            # maximum agrees with the declared depth, so this fixture MUST NOT fire.
            printf '| status | ACTIVE | any | any | `G1` |\n'
            printf '| act | ACTIVE | resolved | decided | `G%s` |\n' "$depth"
            ;;
          codespanx)
            # The SPECIFICITY partner of `codespan`. The table is physically present and
            # its depth cells are code spans, but the tokens inside them are not depths.
            # If stripping the backticks had widened the match into "a backticked token is
            # a depth", `rows` would be non-zero here and D2 would fall silent on a table
            # that declares no per-verb depth at all — the repair masking a real absence.
            printf '| status | ACTIVE | any | any | `TBD` |\n'
            printf '| act | ACTIVE | resolved | decided | `TBD` |\n'
            ;;
          *)
            printf '| status | ACTIVE | any | any | G1 |\n'
            printf '| act | ACTIVE | resolved | decided | G%s |\n' "$depth"
            ;;
        esac
      fi
      printf '\nVerb-specific text follows here.\n'
    } > "$d/$name/SKILL.md"
  }

  # The one mutation the defect arms need, derived from the extracted canonical.
  CANON1="$(sed -n '1p' "$CANON_FILE")"
  MUTATED="${CANON1/ 2>&1/}"
  # Arm mx's marker, read from the derived list rather than written as a literal.
  IFS= read -r MX_MARK1 <<<"$EVID_MARKS"
  # Arm mx's run-on specimen, built from that same derived marker and never written as a
  # literal: the marker's command word (the marker without the delimiter it ends with) run
  # on into a longer word and closed as a code span. It opens with the command word and not
  # with the marker, so a matcher that keeps the delimiter reads it as prose and a matcher
  # widened past the delimiter counts it (CTLmx4). A literal specimen would stop testing the
  # matcher the day an entry is re-spelled.
  MX_WORD1="${MX_MARK1% }"
  MX_WIDE1="${MX_WORD1}of"'`'
  # Arm wr's copy: E1 put back into the retired wrapper shape, rebuilt from the extracted
  # canonical rather than written down — a literal would be the second source PIN5 forbids.
  RW_BT='`'
  RW_INNER="${CANON1#"$RW_BT"}"
  RW_INNER="${RW_INNER%"; true$RW_BT"}"
  RETIRED1="${RW_BT}{ ${RW_INNER}; } ; true${RW_BT}"
  # Arm ws's copy: the same E1 in the other retired wrapper shape, a subshell, built from the
  # same pieces. Arm wr's copy opens with the brace opener alone, so without this one the
  # subshell opener could leave the declared set and no arm would turn red.
  RETIRED1SUB="${RW_BT}( ${RW_INNER} ) ; true${RW_BT}"

  # Each arm gets its OWN fixture directory, so no arm ever has to clear another's —
  # a control case that deletes a tree is one bad variable away from deleting the wrong
  # one, and it has no reason to.
  mk_tree() {  # <dir> <variant>
    local d="$1" v="$2"
    CTL_FIXTURE_DIRS="$CTL_FIXTURE_DIRS$d
"
    mkdir -p "$d"
    # Three variants must land on the G2/CREATE consumer rather than on `trip`.
    # `overprefix` because at depth G8 the required prefix is already the WHOLE list, so
    # `trip` has no room to carry a surplus and could not express the defect at all —
    # `trip-new` is the only member whose declared depth leaves that room, and it is also
    # the exact consumer whose narrower Bash(ls:*) grant depends on it. `notablecreate`
    # and `depthmismatchcreate` because both are about the CREATE role specifically — the
    # role D2 did not reach and D1 could not be reached through; putting either on a
    # RESOLVE consumer would re-test the branch that already worked.
    case "$v" in
      overprefix)
        mk_consumer "$d" "trip-new"      2 CREATE  overprefix
        mk_consumer "$d" "trip"          8 RESOLVE ok ;;
      notablecreate|depthmismatchcreate)
        mk_consumer "$d" "trip-new"      2 CREATE  "$v"
        mk_consumer "$d" "trip"          8 RESOLVE ok ;;
      *)
        mk_consumer "$d" "trip-new"      2 CREATE  ok
        mk_consumer "$d" "trip"          8 RESOLVE "$v" ;;
    esac
    mk_consumer "$d" "trip-record"       8 RESOLVE ok
    mk_consumer "$d" "trip-publish"      8 RESOLVE ok
    mk_consumer "$d" "trip-decommission" 8 RESOLVE ok
  }

  # ── CTL-a: the MUST-NOT-FIRE arm. It is graded FIRST because without it every
  # negative arm below is satisfied by a checker hard-wired to return 1.
  A="$WORK/ctl_a"; mk_tree "$A" ok
  a_pop=0; for f in "$A"/*/SKILL.md; do [ -e "$f" ] && a_pop=$((a_pop+1)); done
  if [ "$a_pop" -eq 5 ] && [ -f "$A/trip/SKILL.md" ] && [ -f "$A/trip-new/SKILL.md" ]; then
    PASS "CTLa1: fixture integrity — a clean five-file consumer tree was constructed (population $a_pop, built from the extracted canonical)"
  else
    FAIL "CTLa1: the clean fixture tree was not constructed (population $a_pop) — every arm below would prove nothing"
  fi
  # CTLa3 is what gives CTLa2 its meaning for the CREATE role. Until this slice the
  # clean tree's CREATE consumer carried NO verb table and D2 was conditional on RESOLVE,
  # so CTLa2's silence about trip-new was the role exemption rather than a verdict — and
  # no arm in this group could have told those two apart. The clean CREATE consumer now
  # physically carries a readable table whose maximum equals its declared depth, so the
  # MUST-NOT-FIRE arm below is a statement about the widened rule.
  a_new_cells=0
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in *'| G'[0-8]' |'*) a_new_cells=$((a_new_cells+1)) ;; esac
  done < "$A/trip-new/SKILL.md"
  if [ "$a_new_cells" -gt 0 ] \
     && grep -q -x -F -- 'population-role: CREATE' "$A/trip-new/SKILL.md" \
     && grep -q -x -F -- 'contract-depth: G2' "$A/trip-new/SKILL.md" \
     && grep -q -F -- '| G2 |' "$A/trip-new/SKILL.md"; then
    PASS "CTLa3: fixture integrity — the clean tree's CREATE consumer declares contract-depth G2 and carries $a_new_cells readable depth cell(s) topping out at G2, so CTLa2's silence about it is a verdict on the role-neutral D2 and not the role exemption it used to be"
  else
    FAIL "CTLa3: the clean tree's CREATE consumer carries no readable verb table (depth cells=$a_new_cells) — CTLa2 would be silent for the old reason and the role widening would be untested"
  fi
  A_OUT="$(conformance_check "$A" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; A_RC=$?
  if [ "$A_RC" -eq 0 ]; then
    PASS "CTLa2: MUST-NOT-FIRE — a conformant five-file tree returns 0; the checker is not hard-wired red"
  else
    FAIL "CTLa2: MUST-NOT-FIRE — a conformant tree was flagged (rc=$A_RC): $(head -3 <<<"$A_OUT" | tr '\n' ' ')"
  fi

  # ── CTL-b: one evidence block with the stderr redirect dropped MUST fire.
  if [ -n "$MUTATED" ] && [ "$MUTATED" != "$CANON1" ]; then
    PASS "CTLb1: fixture integrity — the mutation actually changed the canonical entry (the stderr redirect was present and was removed)"
  else
    FAIL "CTLb1: the mutation did not change the canonical entry — CTLb2 would be testing an identical string and prove nothing"
  fi
  B="$WORK/ctl_b"; mk_tree "$B" nostderr
  if grep -q -F -- "$MUTATED" "$B/trip/SKILL.md" && ! grep -q -F -- "$CANON1" "$B/trip/SKILL.md"; then
    PASS "CTLb2: fixture integrity — the defective consumer carries the mutated block and not the canonical one"
  else
    FAIL "CTLb2: the defective fixture does not carry the mutation — CTLb3 would prove nothing"
  fi
  B_OUT="$(conformance_check "$B" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; B_RC=$?
  if [ "$B_RC" -ne 0 ] && has_finding "$B_OUT" 'P1'; then
    PASS "CTLb3: MUST-FIRE — a consumer whose evidence block dropped the stderr redirect is caught as a byte-identity divergence (P1)"
  else
    FAIL "CTLb3: MUST-FIRE — a divergent evidence copy passed (rc=$B_RC); the byte-identity assertion is inert"
  fi

  # ── CTL-c: a removed contract header block MUST fire.
  C="$WORK/ctl_c"; mk_tree "$C" noheader
  if ! grep -q -F -- "$CITATION" "$C/trip/SKILL.md" && grep -q -F -- "$CITATION" "$C/trip-record/SKILL.md"; then
    PASS "CTLc1: fixture integrity — the header block is absent from exactly the defective consumer and present in its siblings"
  else
    FAIL "CTLc1: the header-removal fixture is not set up as claimed — CTLc2 would prove nothing"
  fi
  C_OUT="$(conformance_check "$C" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; C_RC=$?
  if [ "$C_RC" -ne 0 ] && has_finding "$C_OUT" 'H1'; then
    PASS "CTLc2: MUST-FIRE — a consumer with no contract header block is caught (H1)"
  else
    FAIL "CTLc2: MUST-FIRE — a consumer with no header block passed (rc=$C_RC)"
  fi

  # ── CTL-d: a declared depth exceeding the evidence prefix carried MUST fire.
  D="$WORK/ctl_d"; mk_tree "$D" shortprefix
  d_blocks=0
  while IFS= read -r line || [ -n "$line" ]; do
    if is_evid_line "$line"; then d_blocks=$((d_blocks+1)); fi
  done < "$D/trip/SKILL.md"
  if [ "$d_blocks" -lt "$CANON_N" ] && grep -q -x -F -- 'contract-depth: G8' "$D/trip/SKILL.md"; then
    PASS "CTLd1: fixture integrity — the defective consumer declares depth G8 while carrying only $d_blocks of $CANON_N evidence block(s)"
  else
    FAIL "CTLd1: the short-prefix fixture is not set up as claimed (blocks=$d_blocks of $CANON_N) — CTLd2 would prove nothing"
  fi
  D_OUT="$(conformance_check "$D" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; D_RC=$?
  if [ "$D_RC" -ne 0 ] && has_finding "$D_OUT" 'P2'; then
    PASS "CTLd2: MUST-FIRE — a consumer declaring a depth deeper than its evidence prefix is caught (P2)"
  else
    FAIL "CTLd2: MUST-FIRE — a declared depth exceeding the carried prefix passed (rc=$D_RC)"
  fi

  # ── CTL-nd: a consumer with no `contract-depth` line MUST fire H2.
  # H2 and H3 are the two header-field codes the shipped control group never reached.
  # An absent depth line also collapses the derived prefix requirement to zero, so this
  # fixture reaches H2 and leaves the prefix assertions untouched.
  ND="$WORK/ctl_nodepth"; mk_tree "$ND" nodepth
  if ! grep -q -x -F -- 'contract-depth: G8' "$ND/trip/SKILL.md" \
     && grep -q -x -F -- 'population-role: RESOLVE' "$ND/trip/SKILL.md" \
     && grep -q -x -F -- 'contract-depth: G8' "$ND/trip-record/SKILL.md"; then
    PASS "CTLnd1: fixture integrity — the contract-depth line is absent from exactly the defective consumer, its population-role is untouched, and the SAME probe finds the line in the sibling — so the zero is a measurement, not a broken probe"
  else
    FAIL "CTLnd1: the depth-removal fixture is not set up as claimed — CTLnd2 would prove nothing"
  fi
  ND_OUT="$(conformance_check "$ND" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; ND_RC=$?
  if [ "$ND_RC" -ne 0 ] && has_finding "$ND_OUT" 'H2'; then
    PASS "CTLnd2: MUST-FIRE — a consumer that declares no contract-depth is caught (H2)"
  else
    FAIL "CTLnd2: MUST-FIRE — a consumer with no contract-depth passed (rc=$ND_RC); the depth-declaration assertion is inert"
  fi

  # ── CTL-nr: a consumer with no `population-role` line MUST fire H3.
  NR="$WORK/ctl_norole"; mk_tree "$NR" norole
  if ! grep -q -x -F -- 'population-role: RESOLVE' "$NR/trip/SKILL.md" \
     && grep -q -x -F -- 'contract-depth: G8' "$NR/trip/SKILL.md" \
     && grep -q -x -F -- 'population-role: RESOLVE' "$NR/trip-record/SKILL.md"; then
    PASS "CTLnr1: fixture integrity — the population-role line is absent from exactly the defective consumer, its contract-depth is untouched, and the same probe finds the line in the sibling"
  else
    FAIL "CTLnr1: the role-removal fixture is not set up as claimed — CTLnr2 would prove nothing"
  fi
  NR_OUT="$(conformance_check "$NR" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; NR_RC=$?
  if [ "$NR_RC" -ne 0 ] && has_finding "$NR_OUT" 'H3'; then
    PASS "CTLnr2: MUST-FIRE — a consumer that declares no population-role is caught (H3)"
  else
    FAIL "CTLnr2: MUST-FIRE — a consumer with no population-role passed (rc=$NR_RC); G2's per-command disposition would be improvised per file with nothing to catch it"
  fi

  # ── CTL-np: a consumer carrying no data-root-pointer line MUST fire H4. Without this
  # arm H4's silence on the real tree would be indistinguishable from an assertion that
  # never runs — and the failure it guards is the quiet one: a consumer with no pointer
  # line has no way to resolve <data-root> and would fall back to whatever directory the
  # session happens to be in, which is precisely the defect the ladder removes.
  NP="$WORK/ctl_nopointer"; mk_tree "$NP" nopointer
  if ! grep -q -x -F -- "$POINTER_LINE" "$NP/trip/SKILL.md" \
     && grep -q -x -F -- 'contract-depth: G8' "$NP/trip/SKILL.md" \
     && grep -q -x -F -- "$POINTER_LINE" "$NP/trip-record/SKILL.md"; then
    PASS "CTLnp1: fixture integrity — the data-root-pointer line is absent from exactly the defective consumer, its contract-depth is untouched, and the same probe finds the line in the sibling"
  else
    FAIL "CTLnp1: the pointer-removal fixture is not set up as claimed — CTLnp2 would prove nothing"
  fi
  NP_OUT="$(conformance_check "$NP" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; NP_RC=$?
  if [ "$NP_RC" -ne 0 ] && has_finding "$NP_OUT" 'H4'; then
    PASS "CTLnp2: MUST-FIRE — a consumer carrying no data-root-pointer line is caught (H4); <data-root> would have no declared source in that file"
  else
    FAIL "CTLnp2: MUST-FIRE — a consumer with no data-root-pointer line passed (rc=$NP_RC); the placeholder every evidence entry names would have no source and the read would follow the session's working directory"
  fi

  # ── CTL-nt: a RESOLVE consumer carrying no per-verb requirement table MUST fire D2.
  # The declared role is load-bearing here rather than incidental: D2 is conditional on
  # RESOLVE, so an arm whose fixture also lost the role line would be testing H3.
  NT="$WORK/ctl_notable"; mk_tree "$NT" notable
  nt_rows=0; nt_sib=0
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in '|'*) nt_rows=$((nt_rows+1)) ;; esac
  done < "$NT/trip/SKILL.md"
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in '|'*) nt_sib=$((nt_sib+1)) ;; esac
  done < "$NT/trip-record/SKILL.md"
  if [ "$nt_rows" -eq 0 ] && [ "$nt_sib" -gt 0 ] \
     && grep -q -x -F -- 'population-role: RESOLVE' "$NT/trip/SKILL.md"; then
    PASS "CTLnt1: fixture integrity — the defective consumer declares population-role RESOLVE and carries $nt_rows table line(s), while the identical counter reads $nt_sib next door — a zero with a non-zero control arm"
  else
    FAIL "CTLnt1: the missing-table fixture is not set up as claimed (rows=$nt_rows sibling=$nt_sib) — CTLnt2 would prove nothing"
  fi
  NT_OUT="$(conformance_check "$NT" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; NT_RC=$?
  if [ "$NT_RC" -ne 0 ] && has_finding "$NT_OUT" 'D2'; then
    PASS "CTLnt2: MUST-FIRE — a RESOLVE consumer with no per-verb requirement table is caught (D2); G7's closed-set default has a table to look in"
  else
    FAIL "CTLnt2: MUST-FIRE — a RESOLVE consumer with no verb table passed (rc=$NT_RC)"
  fi

  # ── CTL-nc: a CREATE consumer carrying no per-verb requirement table MUST fire D2.
  # This is the arm the role condition made unreachable. D2 fired only for RESOLVE and
  # the builder made a table only for RESOLVE fixtures, so the CREATE consumer produced
  # no finding at all — and because `rows` at 0 takes D2's branch, D1 was unreachable for
  # that role too. /trip-new was the single consumer whose contract-depth could not be
  # machine-checked in either direction, while being this guard's FIRST real population.
  # Its designer carries a verb table anyway; the guard should not depend on that.
  NC="$WORK/ctl_notablecreate"; mk_tree "$NC" notablecreate
  nc_rows=0; nc_sib=0; nc_clean=0
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in '|'*) nc_rows=$((nc_rows+1)) ;; esac
  done < "$NC/trip-new/SKILL.md"
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in '|'*) nc_sib=$((nc_sib+1)) ;; esac
  done < "$NC/trip/SKILL.md"
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in '|'*) nc_clean=$((nc_clean+1)) ;; esac
  done < "$A/trip-new/SKILL.md"
  if [ "$nc_rows" -eq 0 ] && [ "$nc_sib" -gt 0 ] && [ "$nc_clean" -gt 0 ] \
     && grep -q -x -F -- 'population-role: CREATE' "$NC/trip-new/SKILL.md"; then
    PASS "CTLnc1: fixture integrity — the defective consumer declares population-role CREATE and carries $nc_rows table line(s), while the identical counter reads $nc_sib on its RESOLVE sibling and $nc_clean on the CLEAN tree's own CREATE consumer — two non-zero control arms, so the zero is a measurement and not the builder declining to make a CREATE table"
  else
    FAIL "CTLnc1: the CREATE missing-table fixture is not set up as claimed (rows=$nc_rows sibling=$nc_sib clean=$nc_clean) — CTLnc2 would prove nothing"
  fi
  NC_OUT="$(conformance_check "$NC" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; NC_RC=$?
  if [ "$NC_RC" -ne 0 ] && has_finding "$NC_OUT" 'D2'; then
    PASS "CTLnc2: MUST-FIRE — a CREATE consumer with no per-verb requirement table is caught (D2); the table requirement is role-neutral, which is how the contract states it"
  else
    FAIL "CTLnc2: MUST-FIRE — a CREATE consumer with no verb table passed (rc=$NC_RC); D2 is still role-asymmetric and /trip-new's contract-depth is checked by nothing"
  fi

  # ── CTL-dm: contract-depth disagreeing with the maximum depth in the file's own verb
  # table MUST fire D1. This is the assertion that had no arm ANYWHERE — RP is VACUOUS
  # until the command files land, so before this arm it had never been observed to fire
  # at any wave, and "inert" and "never exercised" were the same observation.
  DM="$WORK/ctl_depthmismatch"; mk_tree "$DM" depthmismatch
  if grep -q -x -F -- 'contract-depth: G8' "$DM/trip/SKILL.md" \
     && grep -q -x -F -- '| act | ACTIVE | resolved | decided | G2 |' "$DM/trip/SKILL.md" \
     && ! grep -q -x -F -- '| act | ACTIVE | resolved | decided | G8 |' "$DM/trip/SKILL.md" \
     && grep -q -x -F -- '| act | ACTIVE | resolved | decided | G8 |' "$DM/trip-record/SKILL.md"; then
    PASS "CTLdm1: fixture integrity — the defective consumer declares contract-depth G8 while its verb table tops out at G2; the sibling still carries the matching G8 row, so the absence is observed rather than assumed"
  else
    FAIL "CTLdm1: the depth-mismatch fixture is not set up as claimed — CTLdm2 would prove nothing"
  fi
  DM_OUT="$(conformance_check "$DM" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; DM_RC=$?
  if [ "$DM_RC" -ne 0 ] && has_finding "$DM_OUT" 'D1'; then
    PASS "CTLdm2: MUST-FIRE — a consumer whose contract-depth disagrees with the maximum depth in its own verb table is caught (D1)"
  else
    FAIL "CTLdm2: MUST-FIRE — a contract-depth disagreeing with its own verb table passed (rc=$DM_RC); the prefix a file carries would no longer be fixed by anything"
  fi
  if grep -q -F -- 'verb table (G2)' <<<"$DM_OUT"; then
    PASS "CTLdm3: the finding names G2 — the MAXIMUM over the table's {G1, G2}, not the first depth cell it met; the max computation is exercised, not merely the inequality"
  else
    FAIL "CTLdm3: D1 fired but did not name G2 as the table maximum, so the reported depth is not the maximum: $(head -2 <<<"$DM_OUT" | tr '\n' ' ')"
  fi

  # ── CTL-dd: the SPECIFICITY arm for the same assertion. The checker reads the depth
  # cell by FIELD INDEX precisely so a `G8` mentioned in the lifecycle or mode cell does
  # not silently satisfy a declared G8. That reasoning was recorded beside the code and
  # asserted by nothing: a row-wide matcher would have passed every arm above.
  DD="$WORK/ctl_depthdecoy"; mk_tree "$DD" depthdecoy
  if grep -q -x -F -- 'contract-depth: G8' "$DD/trip/SKILL.md" \
     && grep -q -x -F -- '| status | ACTIVE | G8 | any | G1 |' "$DD/trip/SKILL.md" \
     && grep -q -x -F -- '| act | G8 | resolved | decided | G1 |' "$DD/trip/SKILL.md"; then
    PASS "CTLdd1: fixture integrity — the defective consumer declares G8 and plants a decoy G8 in one row's mode cell and the other's lifecycle cell, while EVERY depth cell reads G1"
  else
    FAIL "CTLdd1: the decoy fixture is not set up as claimed — CTLdd2 would prove nothing"
  fi
  DD_OUT="$(conformance_check "$DD" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; DD_RC=$?
  if [ "$DD_RC" -ne 0 ] && has_finding "$DD_OUT" 'D1'; then
    PASS "CTLdd2: MUST-FIRE — a G8 outside the depth column does not satisfy the declared depth; the disagreement is still caught (D1)"
  else
    FAIL "CTLdd2: MUST-FIRE — a decoy G8 in a non-depth cell silenced the check (rc=$DD_RC); the depth is being read row-wide, so the assertion agrees with itself"
  fi
  if grep -q -F -- 'verb table (G1)' <<<"$DD_OUT"; then
    PASS "CTLdd3: the finding names G1 — the depth CELL, read by field index; a row-wide matcher would have read the decoy G8, agreed with the declaration and stayed silent"
  else
    FAIL "CTLdd3: D1 fired but named a maximum the depth column does not contain — the decoy was read as a depth: $(head -2 <<<"$DD_OUT" | tr '\n' ' ')"
  fi

  # ── CTL-dc: the CREATE partner of CTL-dm, and the arm that proves the widening closed
  # the defect rather than its symptom. Requiring the table (D2) only makes it PRESENT;
  # this arm is what shows it is then READ for the CREATE role. What rests on it: the
  # declared depth fixes the evidence prefix a file may carry, and /trip-new's narrower
  # `Bash(ls:*)` grant is only true while its prefix is E1 and nothing else (ADR-007 §2,
  # bound 2). Before this, /trip-new could declare any depth it liked.
  DC="$WORK/ctl_depthmismatchcreate"; mk_tree "$DC" depthmismatchcreate
  if grep -q -x -F -- 'contract-depth: G2' "$DC/trip-new/SKILL.md" \
     && grep -q -x -F -- 'population-role: CREATE' "$DC/trip-new/SKILL.md" \
     && grep -q -x -F -- '| new-from | ACTIVE | any | any | G1 |' "$DC/trip-new/SKILL.md" \
     && ! grep -q -F -- '| G2 |' "$DC/trip-new/SKILL.md" \
     && grep -q -F -- '| G2 |' "$A/trip-new/SKILL.md"; then
    PASS "CTLdc1: fixture integrity — the defective CREATE consumer declares contract-depth G2 while its verb table tops out at G1, and the SAME probe finds a G2 depth cell on the clean tree's CREATE consumer, so the absence is observed rather than assumed"
  else
    FAIL "CTLdc1: the CREATE depth-mismatch fixture is not set up as claimed — CTLdc2 would prove nothing"
  fi
  DC_OUT="$(conformance_check "$DC" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; DC_RC=$?
  if [ "$DC_RC" -ne 0 ] && has_finding "$DC_OUT" 'D1'; then
    PASS "CTLdc2: MUST-FIRE — a CREATE consumer whose contract-depth disagrees with its own verb table is caught (D1); the depth equality now reaches the one role that carries a narrower tool grant because of it"
  else
    FAIL "CTLdc2: MUST-FIRE — a CREATE consumer's contract-depth went unchecked against its own verb table (rc=$DC_RC); D2's widening made the table present without making it read"
  fi
  if grep -q -F -- 'verb table (G1)' <<<"$DC_OUT"; then
    PASS "CTLdc3: the finding names G1 — the MAXIMUM over the CREATE table's {G0, G1}, so the max computation runs for this role and not merely a presence check"
  else
    FAIL "CTLdc3: D1 fired on the CREATE consumer but did not name G1 as its table maximum: $(head -2 <<<"$DC_OUT" | tr '\n' ' ')"
  fi

  # ── CTL-op: a consumer carrying MORE of the canonical list than its declared depth
  # requires MUST fire P3. This is the converse of CTL-d, and until the prefix rule was
  # an equality it had nothing to fire: the checker asserted `m >= need` and never
  # `m == need`, so a G2/CREATE consumer that quietly acquired E2 passed green while
  # carrying a `grep` read beyond its declared minimum privilege — one its function
  # does not justify (ADR-007 §2, bound 2).
  # The same one-sided reasoning left a G0 consumer free to carry arbitrary DIVERGENT
  # copies of the canonical blocks with byte-identity never run on them — one defect,
  # two symptoms, and this arm is what holds the closure of both.
  OP="$WORK/ctl_overprefix"; mk_tree "$OP" overprefix
  op_blocks=0; op_clean=0
  while IFS= read -r line || [ -n "$line" ]; do
    if is_evid_line "$line"; then op_blocks=$((op_blocks+1)); fi
  done < "$OP/trip-new/SKILL.md"
  while IFS= read -r line || [ -n "$line" ]; do
    if is_evid_line "$line"; then op_clean=$((op_clean+1)); fi
  done < "$A/trip-new/SKILL.md"
  if [ "$CANON_N" -gt 1 ] && [ "$op_blocks" -eq "$CANON_N" ] && [ "$op_clean" -eq 1 ] \
     && grep -q -x -F -- 'contract-depth: G2' "$OP/trip-new/SKILL.md"; then
    PASS "CTLop1: fixture integrity — the defective consumer declares depth G2 (which needs E1 alone) while carrying $op_blocks of $CANON_N block(s); the SAME counter reads $op_clean on the clean tree's trip-new, so the surplus is a measured difference and not an assumed one"
  else
    FAIL "CTLop1: the over-prefix fixture is not set up as claimed (defective=$op_blocks clean=$op_clean canonical=$CANON_N) — CTLop2 would prove nothing"
  fi
  OP_OUT="$(conformance_check "$OP" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; OP_RC=$?
  if [ "$OP_RC" -ne 0 ] && has_finding "$OP_OUT" 'P3'; then
    PASS "CTLop2: MUST-FIRE — a consumer carrying more of the canonical list than its declared depth requires is caught (P3); the prefix rule is an equality, not a minimum, and an over-provisioned command can no longer ship green with a widened tool grant"
  else
    FAIL "CTLop2: MUST-FIRE — an over-provisioned prefix passed (rc=$OP_RC); the check is a minimum only, so a widened grant and an unexamined divergent copy both ship green"
  fi

  # ── CTL-mx: the SPECIFICITY arm for the marker rule. The detector keys on each entry's
  # own opening token, so its breadth is a property worth grading in BOTH directions: a
  # detector narrowed below the derived set stops counting a line that opens with an
  # entry's marker, and one widened into "any code span" starts counting prose that merely
  # opens with a backtick. Between those sits a narrower widening, the matcher reaching past
  # the delimiter that ends each marker: it still keys on the entry's command word, and it
  # counts prose whose code span only BEGINS with that word. One fixture carries a specimen
  # for each after a complete prefix. The finding's own count says how many of them the
  # detector read, and CTLmx4 says whether the run-on one was among them.
  MX="$WORK/ctl_markerprose"; mk_tree "$MX" markerprose
  mx_marked=0; mx_slash=0; mx_wide=0; mx_clean=0; MX_WIDE_LINE=""
  while IFS= read -r line || [ -n "$line" ]; do
    if is_evid_line "$line"; then mx_marked=$((mx_marked+1)); fi
    case "$line" in '`/'*) mx_slash=$((mx_slash+1)) ;; esac
    case "$line" in "$MX_WIDE1"*) mx_wide=$((mx_wide+1)); MX_WIDE_LINE="$line" ;; esac
  done < "$MX/trip/SKILL.md"
  while IFS= read -r line || [ -n "$line" ]; do
    if is_evid_line "$line"; then mx_clean=$((mx_clean+1)); fi
  done < "$A/trip/SKILL.md"
  # The run-on specimen's own construction, checked before anything reads it: it opens with
  # a command word, and the next byte continues that word rather than being the delimiter,
  # so it is a near miss of the marker and not the marker. Checked against the command word
  # rather than the marker, because the marker is the value a widening mutation changes.
  mx_spec=0
  case "$MX_WORD1" in
    '`'[[:lower:]]*)
      case "$MX_WIDE1" in "$MX_WORD1"[[:alnum:]]*) mx_spec=1 ;; esac ;;
  esac
  if [ -n "$MX_MARK1" ] && [ "$mx_marked" -eq $((CANON_N+1)) ] && [ "$mx_slash" -eq 1 ] \
     && [ "$mx_spec" -eq 1 ] && [ "$mx_wide" -eq 1 ] && [ "$mx_clean" -eq "$CANON_N" ]; then
    PASS "CTLmx1: fixture integrity — the defective consumer carries $mx_marked marker-opened line(s), one more than its $CANON_N-entry prefix, $mx_slash line opening with a code span that is no entry's marker, and $mx_wide opening with \"$MX_WIDE1\", a code span that begins with the command word \"$MX_WORD1\" and runs on past it; the SAME counter reads $mx_clean on the clean tree's trip. The extra marker (\"$MX_MARK1\") and the command word were read from the derived list, not written here"
  else
    FAIL "CTLmx1: the marker-prose fixture is not set up as claimed (marked=$mx_marked slash=$mx_slash runon=$mx_wide runon_built=$mx_spec clean=$mx_clean canonical=$CANON_N) — CTLmx2, CTLmx3 and CTLmx4 would prove nothing"
  fi
  MX_OUT="$(conformance_check "$MX" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; MX_RC=$?
  if [ "$MX_RC" -ne 0 ] && has_finding "$MX_OUT" 'P3'; then
    PASS "CTLmx2: MUST-FIRE — a line opening with an entry's own marker is counted as an evidence block wherever it sits, so the surplus is caught (P3)"
  else
    FAIL "CTLmx2: MUST-FIRE — a line opening with an entry's marker was not counted (rc=$MX_RC); the detector has narrowed below the derived marker set"
  fi
  if grep -q -F -- "but carries $((CANON_N+1))" <<<"$MX_OUT"; then
    PASS "CTLmx3: SPECIFICITY — the finding counts $((CANON_N+1)) block(s), not $((CANON_N+2)) or $((CANON_N+3)): neither the line opening with a code span that is no entry's marker nor the one whose code span only begins with an entry's command word was read as an evidence block, so the detector widened neither into \"any code span\" nor past the first marker's delimiter"
  else
    FAIL "CTLmx3: P3 did not count exactly $((CANON_N+1)) block(s), so the detector read a line it has no marker for: $(head -2 <<<"$MX_OUT" | tr '\n' ' ')"
  fi
  # CTLmx4 grades the run-on specimen on its own, because CTLmx3's count says only THAT the
  # detector read a line it has no marker for, not WHICH line. It reads the specimen back
  # from the fixture and puts it to the one predicate every block count in this file uses,
  # graded on an exact status: 1 is prose, 0 is a matcher widened past the delimiter, and
  # 127 is a predicate that is not there at all.
  if [ "$mx_spec" -ne 1 ]; then
    FAIL "CTLmx4: the run-on specimen was not built as claimed (\"$MX_WIDE1\" from the command word \"$MX_WORD1\"), so there is no near miss of a marker to grade"
  elif [ "$mx_wide" -ne 1 ]; then
    FAIL "CTLmx4: the marker-prose fixture carries $mx_wide line(s) opening with the run-on specimen (\"$MX_WIDE1\"), not 1, so there is no single line to grade"
  else
    expect_rc 1 "CTLmx4" "SPECIFICITY — the line opening with \"$MX_WIDE1\", a code span that begins with the command word \"$MX_WORD1\" but runs on into a longer word, is prose to the detector: the delimiter that ends the first derived marker (\"$MX_MARK1\") is part of that marker, so the match does not widen past it" -- is_evid_line "$MX_WIDE_LINE"
  fi

  # ── CTL-wr: a consumer carrying a complete prefix PLUS a copy in the retired wrapper
  # shape MUST fire P3. Keyed on the entries' own openers alone, the detector would not
  # count that copy at all — the one spelling the harness refuses would sit in a consumer
  # while P1, P2 and P3 all passed, measured on a scratch copy before this arm existed.
  # Counting the retired wrapper openers as markers is what closes it, and this arm is what
  # shows the closure holds.
  WR="$WORK/ctl_wrapsurplus"; mk_tree "$WR" wrapsurplus
  wr_open=0
  while IFS= read -r op || [ -n "$op" ]; do
    [ -n "$op" ] || continue
    case "$RETIRED1" in "$op"*) wr_open=$((wr_open+1)) ;; esac
  done <<EOF
$EVID_RETIRED_OPENERS
EOF
  if [ -n "$RETIRED1" ] && [ "$RETIRED1" != "$CANON1" ] && [ "$wr_open" -eq 1 ] \
     && grep -q -x -F -- "$RETIRED1" "$WR/trip/SKILL.md" \
     && grep -q -x -F -- "$CANON1" "$WR/trip/SKILL.md" \
     && ! grep -q -x -F -- "$RETIRED1" "$A/trip/SKILL.md"; then
    PASS "CTLwr1: fixture integrity — the rebuilt copy differs from the canonical E1 and opens with one of the declared retired wrapper openers; the defective consumer carries it as a whole line beside the canonical E1, and the same probe finds it absent from the clean tree"
  else
    FAIL "CTLwr1: the retired-wrapper fixture is not set up as claimed — CTLwr2 would prove nothing"
  fi
  WR_OUT="$(conformance_check "$WR" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; WR_RC=$?
  if [ "$WR_RC" -ne 0 ] && has_finding "$WR_OUT" 'P3'; then
    PASS "CTLwr2: MUST-FIRE — a surplus copy in the retired wrapper shape is counted and caught (P3); the wrapper openers are markers too, so a stale wrapped copy cannot sit in a consumer unseen"
  else
    FAIL "CTLwr2: MUST-FIRE — a surplus copy in the retired wrapper shape passed (rc=$WR_RC); the detector keys only on the entries' own openers, so the spelling the harness refuses is invisible to P1, P2 and P3"
  fi

  # ── CTL-ws: the subshell partner of CTL-wr. There are two retired openers, a brace group
  # and a subshell, and CTL-wr rebuilds its copy in the brace shape alone. So deleting the
  # subshell opener from the declared set left every arm green, measured on a scratch copy
  # before this arm existed. The brace and subshell openers now each have an arm of their
  # own. The integrity arm also checks that this copy opens with an opener CTL-wr's copy
  # does not, so a later edit cannot quietly make the two arms test the same opener.
  WS="$WORK/ctl_wrapsurplussub"; mk_tree "$WS" wrapsurplussub
  ws_open=0; ws_shared=0
  while IFS= read -r op || [ -n "$op" ]; do
    [ -n "$op" ] || continue
    case "$RETIRED1SUB" in
      "$op"*)
        ws_open=$((ws_open+1))
        case "$RETIRED1" in "$op"*) ws_shared=$((ws_shared+1)) ;; esac ;;
    esac
  done <<EOF
$EVID_RETIRED_OPENERS
EOF
  if [ -n "$RETIRED1SUB" ] && [ "$RETIRED1SUB" != "$CANON1" ] && [ "$ws_open" -eq 1 ] && [ "$ws_shared" -eq 0 ] \
     && grep -q -x -F -- "$RETIRED1SUB" "$WS/trip/SKILL.md" \
     && grep -q -x -F -- "$CANON1" "$WS/trip/SKILL.md" \
     && ! grep -q -x -F -- "$RETIRED1SUB" "$A/trip/SKILL.md"; then
    PASS "CTLws1: fixture integrity — the rebuilt subshell copy differs from the canonical E1 and opens with exactly one of the declared retired wrapper openers, one that CTL-wr's brace copy does not open with; the defective consumer carries it as a whole line beside the canonical E1, and the same probe finds it absent from the clean tree"
  else
    FAIL "CTLws1: the retired-subshell fixture is not set up as claimed (declared openers it opens with=$ws_open, of them shared with CTL-wr's brace copy=$ws_shared) — CTLws2 would prove nothing"
  fi
  WS_OUT="$(conformance_check "$WS" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; WS_RC=$?
  if [ "$WS_RC" -ne 0 ] && has_finding "$WS_OUT" 'P3'; then
    PASS "CTLws2: MUST-FIRE — a surplus copy in the retired subshell shape is counted and caught (P3); with CTL-wr's brace copy, the brace and subshell openers are each shown to be a marker by an arm of their own"
  else
    FAIL "CTLws2: MUST-FIRE — a surplus copy in the retired subshell shape passed (rc=$WS_RC); the subshell opener is not counted as a marker, so a stale subshell-wrapped copy, which the harness refuses with or without grants, is invisible to P1, P2 and P3"
  fi

  # ── CTL-cs: a per-verb requirement table whose depth cells are rendered as CODE SPANS
  # MUST NOT fire. This is the second MUST-NOT-FIRE arm in the group and it exists for a
  # specific reason: the contract file's own consumer table renders every depth value as a code
  # span, so it is the only rendered example a command author can copy — and before the
  # cell was normalised, `rows` fell to 0 and a table that is PRESENT was reported absent
  # as D2. A negative arm cannot catch that; only a positive one can.
  CS="$WORK/ctl_codespan"; mk_tree "$CS" codespan
  cs_span=0; cs_bare_def=0; cs_bare_clean=0
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      *'| `G'*'` |'*)   cs_span=$((cs_span+1)) ;;
      *'| G'[0-8]' |'*) cs_bare_def=$((cs_bare_def+1)) ;;
    esac
  done < "$CS/trip/SKILL.md"
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in *'| G'[0-8]' |'*) cs_bare_clean=$((cs_bare_clean+1)) ;; esac
  done < "$A/trip/SKILL.md"
  if [ "$cs_span" -gt 0 ] && [ "$cs_bare_def" -eq 0 ] && [ "$cs_bare_clean" -gt 0 ] \
     && grep -q -x -F -- 'contract-depth: G8' "$CS/trip/SKILL.md"; then
    PASS "CTLcs1: fixture integrity — the defective consumer's table carries $cs_span code-span depth cell(s) and $cs_bare_def bare ones, while the identical bare-cell counter reads $cs_bare_clean on the clean tree — so the rendering is the only thing that differs, and the zero is a measurement"
  else
    FAIL "CTLcs1: the code-span fixture is not set up as claimed (span=$cs_span bare_here=$cs_bare_def bare_clean=$cs_bare_clean) — CTLcs2 would prove nothing"
  fi
  CS_OUT="$(conformance_check "$CS" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; CS_RC=$?
  if [ "$CS_RC" -eq 0 ] && ! has_finding "$CS_OUT" 'D1|D2'; then
    PASS "CTLcs2: MUST-NOT-FIRE — a table whose depth cells are code spans is read as present and its maximum is read correctly; the cell is normalised before it is matched, so the contract's own typography no longer produces a finding that names the wrong defect"
  else
    FAIL "CTLcs2: MUST-NOT-FIRE — a table rendered the way reference/trip-resolution.md renders its own was flagged (rc=$CS_RC): $(head -3 <<<"$CS_OUT" | tr '\n' ' ')"
  fi

  # ── CTL-cx: the SPECIFICITY arm for that repair. Stripping the backticks must not have
  # widened the match into "a backticked token is a depth" — if it had, a table declaring
  # no depth at all would read as declaring one and D2 would fall silent on a genuinely
  # absent requirement table. CTL-nt covers a table that is not there; this one covers the
  # nastier case of a table that IS there and declares nothing, which is what a widened
  # pattern would swallow.
  CX="$WORK/ctl_codespanx"; mk_tree "$CX" codespanx
  cx_rows=0; cx_depth=0; cx_sib_depth=0
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in '|'*) cx_rows=$((cx_rows+1)) ;; esac
  done < "$CX/trip/SKILL.md"
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      *'| `G'*'` |'*)   cx_depth=$((cx_depth+1)) ;;
      *'| G'[0-8]' |'*) cx_depth=$((cx_depth+1)) ;;
    esac
  done < "$CX/trip/SKILL.md"
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      *'| `G'*'` |'*)   cx_sib_depth=$((cx_sib_depth+1)) ;;
      *'| G'[0-8]' |'*) cx_sib_depth=$((cx_sib_depth+1)) ;;
    esac
  done < "$CS/trip/SKILL.md"
  if [ "$cx_rows" -gt 0 ] && [ "$cx_depth" -eq 0 ] && [ "$cx_sib_depth" -gt 0 ] \
     && grep -q -x -F -- 'population-role: RESOLVE' "$CX/trip/SKILL.md"; then
    PASS "CTLcx1: fixture integrity — the defective consumer carries $cx_rows table line(s) and declares population-role RESOLVE, yet $cx_depth of its cells are a depth in EITHER rendering, while the same two-rendering counter reads $cx_sib_depth on the code-span fixture next door"
  else
    FAIL "CTLcx1: the code-span specificity fixture is not set up as claimed (rows=$cx_rows depths=$cx_depth sibling=$cx_sib_depth) — CTLcx2 would prove nothing"
  fi
  CX_OUT="$(conformance_check "$CX" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; CX_RC=$?
  if [ "$CX_RC" -ne 0 ] && has_finding "$CX_OUT" 'D2'; then
    PASS "CTLcx2: MUST-FIRE — a backticked token that is not a depth is still not a depth, so a table declaring none is still caught (D2); normalising the cell did not widen what counts as a depth"
  else
    FAIL "CTLcx2: MUST-FIRE — a table whose only depth cells are backticked non-depths passed (rc=$CX_RC); the normalisation widened the match and now masks a genuinely absent requirement table"
  fi

  # ── CTL-hs: `contract-depth` rendered as a CODE SPAN in the HEADER LINE MUST fire H2,
  # while the SAME rendering in the verb table's depth CELL passes. That asymmetry was
  # measured rather than designed, so it is now STATED in the contract and asserted here
  # instead of being left to be discovered. Why it is kept rather than widened away: each
  # surface accepts exactly the rendering its own worked example shows — the header block
  # is reproduced from the `trip-contract-header` fence, which renders every one of its
  # fields bare, and a verb table from the consumer table, which renders every depth value
  # as a code span. The header block is also the surface whose lines are byte-exact: its
  # citation line is asserted identical across all five files and `population-role` admits
  # RESOLVE or CREATE and no other rendering, so tolerating a second rendering of one
  # field alone would make that block's discipline field-dependent for no gain.
  HS="$WORK/ctl_spandepth"; mk_tree "$HS" spandepth
  if grep -q -x -F -- 'contract-depth: `G8`' "$HS/trip/SKILL.md" \
     && ! grep -q -x -F -- 'contract-depth: G8' "$HS/trip/SKILL.md" \
     && grep -q -x -F -- 'contract-depth: G8' "$HS/trip-record/SKILL.md"; then
    PASS "CTLhs1: fixture integrity — the defective consumer's contract-depth line is PRESENT and code-span rendered, and the same whole-line probe finds the bare form in its sibling, so the zero here is a rendering difference and not a missing line"
  else
    FAIL "CTLhs1: the code-span header fixture is not set up as claimed — CTLhs2 would prove nothing"
  fi
  HS_OUT="$(conformance_check "$HS" "$CANON_FILE" "$CITATION" "$CANON_N" "$POINTER_LINE")"; HS_RC=$?
  if [ "$HS_RC" -ne 0 ] && has_finding "$HS_OUT" 'H2'; then
    PASS "CTLhs2: MUST-FIRE — a code-span rendering of the HEADER's contract-depth is not a depth declaration and is graded as an absent one (H2)"
  else
    FAIL "CTLhs2: MUST-FIRE — a code-span header depth was accepted (rc=$HS_RC); the header block no longer admits exactly one rendering per field, and the contract says it does"
  fi
  if ! has_finding "$HS_OUT" 'D2'; then
    PASS "CTLhs3: the asymmetry is asserted rather than incidental — the SAME file renders its verb table's depth cells as code spans too, and D2 stayed silent, so the cell accepted precisely the rendering the header rejected"
  else
    FAIL "CTLhs3: D2 fired on a table whose depth cells are code spans, so the two surfaces no longer differ in the direction the contract states: $(head -2 <<<"$HS_OUT" | tr '\n' ' ')"
  fi

  # ── CTL-pz / CTL-ps: the two arms that give RP7 its meaning. RP7 asserts a population
  # equality, and the one thing a population assertion must be shown to do is FIRE on the
  # two shapes a quantified-over-the-population assertion cannot see: an EMPTY consumer
  # root, and a root one consumer short. Without both observed firing, RP7's green does not
  # distinguish "graded and passing" from "graded nothing" — which is the defect it exists
  # to close, reproduced one level up.
  CTL_DECL="$WORK/ctl_declared"
  declared_consumers "$CONTRACT_DOC" > "$CTL_DECL"
  CTL_DECL_N="$(grep -c . "$CTL_DECL" || true)"
  if [ "${CTL_DECL_N:-0}" -ge 1 ]; then
    PASS "CTLpz0: fixture integrity — the declared side is non-empty ($CTL_DECL_N row(s) derived from the contract's consumer table), so the two arms below grade against a real declared set"
  else
    FAIL "CTLpz0: the contract yielded NO declared consumer row, so both arms below would fire for the wrong reason"
  fi

  PZ="$WORK/ctl_pz"
  CTL_FIXTURE_DIRS="$CTL_FIXTURE_DIRS$PZ
"
  mkdir -p "$PZ"
  pz_pop=0; for f in "$PZ"/*/SKILL.md; do [ -e "$f" ] && pz_pop=$((pz_pop+1)); done
  if [ -d "$PZ" ] && [ "$pz_pop" -eq 0 ]; then
    PASS "CTLpz1: fixture integrity — an EMPTY consumer root exists (population $pz_pop), which is exactly the state a directory move leaves behind"
  else
    FAIL "CTLpz1: the empty-root fixture is not set up as claimed (population $pz_pop) — CTLpz2 would prove nothing"
  fi
  PZ_OUT="$(pop_check "$PZ" "$CTL_DECL")"
  pz_q1="$(grep -c '^FINDING Q1 ' <<<"$PZ_OUT" || true)"
  if [ "${pz_q1:-0}" -eq "${CTL_DECL_N:-0}" ] && [ "${CTL_DECL_N:-0}" -ge 1 ]; then
    PASS "CTLpz2: MUST-FIRE — an empty consumer root yields one Q1 finding per declared row ($pz_q1 of $CTL_DECL_N). The quantified arms RP1-RP6 are all vacuously true over this tree; RP7 is not"
  else
    FAIL "CTLpz2: an empty consumer root produced $pz_q1 Q1 finding(s) against $CTL_DECL_N declared row(s) — RP7 does not fire on the shape it exists for"
  fi

  PS="$WORK/ctl_ps"
  CTL_FIXTURE_DIRS="$CTL_FIXTURE_DIRS$PS
"
  mkdir -p "$PS"
  # One consumer short, and the omitted one is named here rather than derived, because the
  # arm asserts WHICH row goes unanswered and not merely that some count disagreed.
  mk_consumer "$PS" "trip-new"      2 CREATE  ok
  mk_consumer "$PS" "trip"          8 RESOLVE ok
  mk_consumer "$PS" "trip-record"   8 RESOLVE ok
  mk_consumer "$PS" "trip-publish"  8 RESOLVE ok
  ps_pop=0; for f in "$PS"/*/SKILL.md; do [ -e "$f" ] && ps_pop=$((ps_pop+1)); done
  if [ "$ps_pop" -eq $((CTL_DECL_N - 1)) ] && [ ! -e "$PS/trip-decommission/SKILL.md" ]; then
    PASS "CTLps1: fixture integrity — a tree ONE consumer short was constructed (population $ps_pop against $CTL_DECL_N declared), with trip-decommission absent and its siblings present"
  else
    FAIL "CTLps1: the one-short fixture is not set up as claimed (population $ps_pop against $CTL_DECL_N declared) — CTLps2 would prove nothing"
  fi
  PS_OUT="$(pop_check "$PS" "$CTL_DECL")"
  if has_finding "$PS_OUT" 'Q1' && grep -qF 'FINDING Q1 trip-decommission ' <<<"$PS_OUT"; then
    PASS "CTLps2: MUST-FIRE — a tree one consumer short is caught, and the finding NAMES the unanswered row (trip-decommission) rather than reporting a count disagreement"
  else
    FAIL "CTLps2: a tree one consumer short was not caught, or the finding did not name the missing consumer: $(head -3 <<<"$PS_OUT" | tr '\n' ' ')"
  fi
  if ! has_finding "$PS_OUT" 'Q2'; then
    PASS "CTLps3: SPECIFICITY — the same run emits NO Q2 on the one-short tree: every consumer file present is a row the contract declares, so Q1 and Q2 are distinguishable rather than one finding under two names"
  else
    FAIL "CTLps3: Q2 fired on a tree whose every file answers a declared row — the two directions of the equality are not separable"
  fi

  # ── CTL-e: where this group built, and what it left behind — stated as things it can
  # measure. A control that writes into the tree it is meant to be measuring is not a
  # control. Graded LAST, after every fixture above.
  #
  # ── WHY THIS ARM WAS REWRITTEN, KEPT HERE SO IT IS NOT REINTRODUCED ──────────────
  # It previously read:
  #     if [ ! -e "$ROOT/skills/trip-decommission/SKILL.md" ] OR [ "$RP_POP" -gt 0 ]
  # RP_POP counts the <verb>/SKILL.md files in the very tree the existence test probes. On any
  # tree whose consumer population is non-empty — which is every tree from Wave 1 onwards
  # — the second disjunct is true, so the arm PASSed whatever the first one said. Truth
  # table, executed rather than read: healthy tree PASS; the commands directory moved
  # aside entirely PASS; and a fixture genuinely written into the commands directory
  # PASS — the exact state its own failure text named. A check indistinguishable from one
  # that CANNOT fire is the defect this file's own banner says it exists to prevent, and
  # the review that found this arm found a second one of the identical shape in the same
  # suite. Two instances of one defect is a missing control, not two bugs. Group FZ at the
  # foot of this file is that control: it makes a third one a red check rather than
  # something a reader has to notice by eye.
  #
  # The message overclaimed in the same way the old EVrepo one did: "the repository tree
  # was never written to" was asserted
  # over the whole tree while nothing was watched at all. Three observable things are
  # asserted instead, and the message says only those:
  #   1. this group actually built fixtures, so the path check below has a population;
  #   2. every directory it built into lies under the temp dir, and the temp dir is not
  #      inside the repository — so "under WORK" really does imply "away from ROOT"; and
  #   3. the repository's own skills/ tree is byte-unchanged across the group,
  #      which is the write half, measured.
  # A READ is not claimed. A read leaves nothing behind for any predicate here to observe,
  # so claiming one did not happen would be the same overclaim in new words.
  #
  # ── WHY AN EMPTY WATCHED SURFACE IS NOT GRADED BROKEN HERE, UNLIKE EVrepo ────────
  # EVrepo fails when the tree it watches held 0 files at snapshot time, because trips/
  # carries a tracked file and a zero there means something is wrong. This surface is
  # different:
  # at Wave 0 the consumer directory is legitimately empty, which is exactly
  # why RP renders VACUOUS rather than FAIL for it. And an empty surface does not blind
  # this comparison — tree_state reports "absent" and a count, so a write that creates the
  # directory, or adds the first file to it, changes the state string either way. The
  # count is carried into the message so a reader sees what was watched.
  CTL_CMD_AFTER="$(tree_state "$CMD_DIR")"
  CTL_CMD_N="${CTL_CMD_BEFORE%% *}"
  CTL_FIXTURE_N=0; CTL_FIXTURE_STRAY=""
  while IFS= read -r ctl_dir || [ -n "$ctl_dir" ]; do
    [ -n "$ctl_dir" ] || continue
    CTL_FIXTURE_N=$((CTL_FIXTURE_N+1))
    case "$ctl_dir" in
      "$WORK"/*) ;;
      *) CTL_FIXTURE_STRAY="$CTL_FIXTURE_STRAY$ctl_dir " ;;
    esac
  done <<<"$CTL_FIXTURE_DIRS"
  CTL_WORK_SANE=1
  case "$WORK" in
    "$ROOT"|"$ROOT"/*) CTL_WORK_SANE=0 ;;
  esac
  if [ "$CTL_FIXTURE_N" -eq 0 ]; then
    FAIL "CTLe: no fixture tree was recorded as built by this group, so the path check below would iterate an empty list and its silence would prove nothing — either the fixtures were not constructed or they were constructed by some route that does not record itself"
  elif [ "$CTL_WORK_SANE" -ne 1 ]; then
    FAIL "CTLe: the temp dir ($WORK) lies inside the repository ($ROOT), so 'this fixture is under the temp dir' would not imply 'this fixture is away from the repository' and the path check below could not say what it claims"
  elif [ -n "$CTL_FIXTURE_STRAY" ]; then
    FAIL "CTLe: a fixture tree this group built does not lie under the temp dir ($WORK) — ${CTL_FIXTURE_STRAY}— so this group cannot say it kept its fixtures out of the repository"
  elif [ "$CTL_CMD_AFTER" != "$CTL_CMD_BEFORE" ]; then
    FAIL "CTLe: the repository's own skills/ tree changed across this group (was '$CTL_CMD_BEFORE', now '$CTL_CMD_AFTER') — a fixture was written into the tree this suite is measuring"
  else
    PASS "CTLe: all $CTL_FIXTURE_N fixture tree(s) this group built lie under the temp dir ($WORK), which is not inside the repository, and the repository's own skills/ tree — $CTL_CMD_N file(s), digested before the first fixture was built and again after the last — is byte-unchanged. No fixture was written into the tree this suite measures; a READ is not claimed, because a read leaves nothing here could observe"
  fi
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group GD — the gate ladder keeps a refused read apart from a failed one.
#
# reference/trip-resolution.md § "Resolving a trip" states the refusal predicate once and applies it at two
# gates: `G0-root`'s pointer read and G1's listing each carry a REFUSED branch whose remedy
# is the allowed-directories step, beside the branches for a read that ran. The defect this
# group exists for is the one that predicate closed: a listing the harness refused, read as
# a missing canary, and a STOP telling the operator to copy `trips/README.md` into place
# when nothing about the directory had been observed. So the group grades the declaration.
# It reads three declarations — the G1 bullet, the G0-root bullet and the refusal
# predicate's paragraph — through the section constants every other read here uses,
# CONTRACT_DOC and SECTION_HEADING, so a relocation of the section re-points this group with
# the rest of the file. Each required branch is found by its label and graded by its clause.
#
# A REFUSED READ'S REMEDY IS GRADED BY CLASS, IN EVERY CLAUSE THAT WRITES IT. It is written
# three times: in G1's refused branch, in G0-root's refused arm, and in the predicate's own
# remedy clause, to which both of those hand their STOP. Each of the three is read for the
# forbidden-remedy class as words (gd_class) and never for one spelling of it, because a
# checker that reads a clause for the literal it was written to find passes a paraphrase of
# the same wrong remedy. The predicate's clause is read between its two bounding phrases,
# not as its whole paragraph: the paragraph's own prohibition sentence names the class in
# order to forbid it, so the paragraph as a whole would read as the defect. WHAT THE CLASS
# DOES NOT SEE, stated so a green is not read as more than it is: it is a family of words,
# not a meaning. A wrong remedy written in none of them — restoring the listing file, say —
# passes unseen here, and a reader of the clause is what grades that.
#
# AND THE STEP IS GIVEN ONLY FOR THE REFUSAL IT FIXES. The allowed-directories step fixes a
# refusal of the directory class — one saying the path lies outside the session's allowed
# working directories — and nothing else: on Claude Code 2.1.280 a read whose path carried
# `${HOME}` unexpanded was refused whatever the directories held, and admitting its
# directory did not lift the refusal. So each of the three clauses is also read for the
# scope GD_SCOPE standing before the step it gives (GS); the predicate's clause for the
# class's definition (GM); and the predicate for its disposition of a refusal of any other
# kind (GN) — relayed as the harness's own with no directory remedy asserted, and carrying
# no word of the directory-remedy class (gd_dirclass) or of the forbidden-remedy class. The
# scope and the relay are read for their words, like the labels below; the two classes are
# read as families of words, like the one above.
#
# THE LABELS ARE ADDRESSES, AND THEY ARE WRITTEN DOWN. Like SECTION_HEADING, a branch label
# locates a declaration; it is not a copy of one. The group holds the leading words of each
# label, the phrases that bound the remedy clause and the predicate's disposition of any
# other refusal, and the tokens it reads a clause for, and nothing else, so a reworded label
# fails here by name rather than passing unseen. The one canonical value it needs — E1's
# sentinel — is DERIVED from the extracted evidence list, never written here, for PIN5's
# reason.
#
# EVERY CODE THE CHECKER EMITS HAS A MUST-FIRE ARM, built from the live contract at runtime:
# each branch removed in turn (GDc1-GDc3, GDc5); the wrong remedy PARAPHRASED into each of
# the three clauses (GDc4, GDc6-GDc8), in words written below rather than assembled from the
# checker's own tokens, so that no control can confirm the checker merely by repeating it;
# the refused branch left naming no step (GDc9); a bullet whose opener no longer reads
# (GDc10); the directory-class scope cut from each of the three clauses (GDc11-GDc13); the
# class's definition cut from the predicate's clause (GDc14); and the predicate's disposition
# of any other refusal removed (GDc15), made to give a directory remedy or the wrong remedy
# in words written below (GDc16, GDc17), and re-worded so it no longer relays the refusal
# with no directory remedy (GDc18). Each fixture is asserted to have changed the contract
# before its verdict is read, and each verdict names the ONE code it expects, so a control
# that fires for the wrong reason is a failure too.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group GD — the gate ladder keeps a refused read apart from a failed one."

if [ "$PIN_OK" -ne 1 ]; then
  FAIL "GD0: the canonical could not be extracted, so E1's sentinel cannot be derived and no disposition can be graded — this group did not run, which is a failure and not a pass"
else
  GD_E1="$(sed -n '1p' "$CANON_FILE")"
  GD_SENT="${GD_E1#*printf \'}"; GD_SENT="${GD_SENT%%\\n*}"
  GD_G1="$(ladder_block "$CONTRACT_DOC" "$SECTION_HEADING" "$GD_G1_OPENER")"
  GD_G0="$(ladder_block "$CONTRACT_DOC" "$SECTION_HEADING" "$GD_G0_OPENER")"
  GD_PR="$(ladder_block "$CONTRACT_DOC" "$SECTION_HEADING" "$GD_PRED_OPENER")"
  GD_REM="$(remedy_clause "$GD_PR")"
  GD_ON="$(other_clause "$GD_PR")"

  # GD1 — extraction, graded first (PV-3): an unreadable declaration is a failure, never a
  # clean read of an absent one.
  if [ -z "$GD_G1" ]; then
    FAIL "GD1: no bullet opening \"$GD_G1_OPENER\" was found under \"$SECTION_HEADING\" in $CONTRACT_DOC — G1's declaration could not be read, so nothing below grades it"
  elif [ -z "$GD_G0" ]; then
    FAIL "GD1: no bullet opening \"$GD_G0_OPENER\" was found under \"$SECTION_HEADING\" in $CONTRACT_DOC — G0-root's declaration could not be read, so nothing below grades it"
  elif [ -z "$GD_PR" ]; then
    FAIL "GD1: no paragraph opening \"$GD_PRED_OPENER\" was found under \"$SECTION_HEADING\" in $CONTRACT_DOC — the refusal predicate could not be read, so the remedy both refused branches hand their STOP to is not graded"
  elif [ -z "$GD_REM" ]; then
    FAIL "GD1: the refusal predicate's paragraph was read, but no clause runs in it from \"$GD_REMEDY_FROM\" to \"$GD_REMEDY_TO\" — its remedy clause could not be read, so it is not graded"
  elif [ -z "$GD_SENT" ] || [ "$GD_SENT" = "$GD_E1" ]; then
    FAIL "GD1: E1's sentinel could not be derived from the extracted entry, so the ran-and-failed branch has no token to be graded against"
  else
    PASS "GD1: extraction — the G1 bullet (${#GD_G1} chars), the G0-root bullet (${#GD_G0} chars) and the refusal predicate's paragraph (${#GD_PR} chars), with its remedy clause (${#GD_REM} chars), were read from \"$SECTION_HEADING\", and E1's sentinel was derived from the extracted list (\"$GD_SENT\"), not written here"
  fi

  # GD2 — the live contract, in the remediated form: an exact status, so an absent checker
  # reports rc=127 as a named failure rather than reaching a PASS. The text says what the
  # checker read and what it read each clause for, with the length of each clause, so a
  # PASS here claims no more than was graded.
  GD_OUT="$(ladder_refusal_check "$CONTRACT_DOC" "$GD_SENT")"; GD_RC=$?
  GD_CR="$(branch_clause "$GD_G1" "$GD_LABEL_REFUSED")"
  GD_C0="$(branch_clause "$GD_G0" "$GD_LABEL_G0_REFUSED")"
  expect_rc 0 "GD2" "G1 carries a refused branch, a ran-and-failed branch keyed on E1's sentinel and a canary-absent branch whose remedy puts the canary $GD_CANARY_REMEDY, and G0-root carries a refused arm; each clause that writes a refused read's remedy — G1's refused branch (${#GD_CR} chars), G0-root's refused arm (${#GD_C0} chars) and the refusal predicate's remedy clause (${#GD_REM} chars) — names the $GD_REMEDY with \"$GD_SCOPE\" before it and carries no word of the forbidden-remedy class (the canary or README.md, copying or putting into place, writing), the predicate's clause naming $GD_REMEDY_SETTING and $GD_REMEDY_FLAG as well and saying that class is a refusal of a path \"$GD_SCOPE_DEF\"; and the predicate's disposition of a refusal of any other kind (${#GD_ON} chars) says it is \"$GD_OTHER_RELAY\" and carries no word of the directory-remedy class (the step, $GD_REMEDY_SETTING, add-dir, step 4) or of the forbidden-remedy class" -- ladder_refusal_check "$CONTRACT_DOC" "$GD_SENT"
  show "$GD_OUT" 'G[BRAXFCPMSN]'

  # The controls plant ONE defect in a copy of a conformant contract. Over a non-conformant
  # one they could not isolate the defect they plant, and GD2 has already shown the checker
  # firing, so they do not run — and that is reported as a failure, never passed over.
  if [ "$GD_RC" -ne 0 ]; then
    FAIL "GDc0: the controls plant one defect in a copy of a conformant contract, and GD2 found the live contract non-conformant (rc=$GD_RC), so no control could isolate the defect it plants — they did not run, which is a failure and not a pass"
  else
    # gd_without writes the live contract, with the first line carrying <old> rewritten so
    # that <old> reads <new>, into its own file under WORK — never into the repository. The
    # rewrite splits the line around <old> by length rather than by a pattern replacement,
    # because bash 3.2 keeps the quotes of a quoted replacement and bash 5.2 reads an
    # unquoted `&` in one as the match: the fixture must be the same bytes under both. An
    # empty or absent <old> leaves the copy unchanged, which gd_arm then reports by name.
    gd_without() {  # <out-file> <old-substring> <new-substring>
      local line hit=0 pre
      while IFS= read -r line || [ -n "$line" ]; do
        if [ "$hit" -eq 0 ] && [ -n "$2" ]; then
          case "$line" in
            *"$2"*)
              pre="${line%%"$2"*}"
              line="$pre$3${line:$(( ${#pre} + ${#2} ))}"
              hit=1 ;;
          esac
        fi
        printf '%s\n' "$line"
      done < "$CONTRACT_DOC" > "$1"
    }
    GD_CF="$(branch_clause "$GD_G1" "$GD_LABEL_FAILED")"
    GD_CC="$(branch_clause "$GD_G1" "$GD_LABEL_CANARY")"
    gd_arm() {  # <id> <fixture> <expected-code> <what the fixture removed or planted>
      local id="$1" fx="$2" code="$3" what="$4" out
      if cmp -s "$fx" "$CONTRACT_DOC"; then
        FAIL "$id: the fixture is byte-identical to the live contract — $what did not change it, so the verdict below would prove nothing"
        return 0
      fi
      out="$(ladder_refusal_check "$fx" "$GD_SENT")"
      expect_rc 1 "$id" "MUST-FIRE — $what" -- ladder_refusal_check "$fx" "$GD_SENT"
      gd_all="$(grep -c -E '^FINDING ' <<<"$out")"; gd_hit="$(grep -c -E "^FINDING $code " <<<"$out")"
      if [ "${gd_hit:-0}" -ge 1 ] && [ "${gd_all:-0}" -eq "${gd_hit:-0}" ]; then
        PASS "$id: SPECIFICITY — $gd_hit of $gd_all finding(s) carry $code, so the checker attributed the defect this fixture planted and no other"
      else
        FAIL "$id: the checker reported $gd_hit $code finding(s) among $gd_all: $(printf '%s' "$out" | tr '\n' ' ')"
      fi
    }
    GD_FX="$WORK/gd"; mkdir -p "$GD_FX"

    # Each branch removed in turn.
    gd_without "$GD_FX/no-refused.md"  "$GD_CR; " ""
    gd_arm "GDc1" "$GD_FX/no-refused.md"  "GR" "G1's refused branch removed"
    gd_without "$GD_FX/no-failed.md"   "$GD_CF; " ""
    gd_arm "GDc2" "$GD_FX/no-failed.md"   "GF" "G1's ran-and-failed branch removed"
    gd_without "$GD_FX/no-canary.md"   "$GD_CC; " ""
    gd_arm "GDc3" "$GD_FX/no-canary.md"   "GC" "G1's canary-absent branch removed"
    gd_without "$GD_FX/no-g0-refused.md" "$GD_C0; " ""
    gd_arm "GDc5" "$GD_FX/no-g0-refused.md" "GP" "G0-root's refused arm removed"

    # The wrong remedy, paraphrased into each clause that writes a refused read's remedy.
    # Every planted phrase is written out here in the words AC-3 forbids — writing the
    # pointer, copying the canary — and none is built from a token the checker reads for.
    gd_without "$GD_FX/refused-copies-canary.md" "$GD_CR" "$GD_CR, and copying the canary as a further fix"
    gd_arm "GDc4" "$GD_FX/refused-copies-canary.md" "GX" "G1's refused branch made to add copying the canary as a further fix"
    gd_without "$GD_FX/refused-writes-pointer.md" "$GD_CR" "$GD_CR, and writing the pointer again as a further fix"
    gd_arm "GDc6" "$GD_FX/refused-writes-pointer.md" "GX" "G1's refused branch made to add writing the pointer again as a further fix"
    gd_without "$GD_FX/g0-refused-copies.md" "$GD_C0" "$GD_C0, and copying the engine's own \`trips/README.md\` into place as a further fix"
    gd_arm "GDc7" "$GD_FX/g0-refused-copies.md" "GP" "G0-root's refused arm made to add copying the engine's own canary into place as a further fix"
    gd_without "$GD_FX/remedy-rewritten.md" "give the allowed-directories step as the fix" "give copying the engine's own \`trips/README.md\` into place and writing the absolute path into the pointer as the fix"
    gd_arm "GDc8" "$GD_FX/remedy-rewritten.md" "GM" "the refusal predicate's remedy clause rewritten to give copying the canary into place and writing the pointer as the fix"

    # The refused branch keeps its label and its shape and loses the step it names, and a
    # bullet's opener is re-spelled so the bullet no longer reads.
    GD_PRE="${GD_CR%%"$GD_REMEDY"*}"
    gd_without "$GD_FX/refused-no-step.md" "$GD_CR" "${GD_PRE}operator${GD_CR:$(( ${#GD_PRE} + ${#GD_REMEDY} ))}"
    gd_arm "GDc9" "$GD_FX/refused-no-step.md" "GA" "G1's refused branch left naming no step, the operator in its place"
    gd_without "$GD_FX/g1-unreadable.md" "$GD_G1_OPENER" "- **G1: "
    gd_arm "GDc10" "$GD_FX/g1-unreadable.md" "GB" "G1's bullet opener re-spelled, so the bullet no longer reads"

    # gd_swap <text> <old> <new> — <text> with its first <old> read as <new>, split by length
    # for gd_without's reason; an empty <new> cuts <old> out. It builds a whole clause, which
    # gd_without then swaps in for the live one, so a fixture changes that clause and nothing
    # else on its line.
    gd_swap() {
      local t="$1" o="$2" pre
      case "$t" in *"$o"*) ;; *) printf '%s' "$t"; return 0 ;; esac
      pre="${t%%"$o"*}"
      printf '%s' "$pre$3${t:$(( ${#pre} + ${#o} ))}"
    }

    # The directory-class scope cut from each clause that gives the step, so that the step
    # stands as the fix for any refusal — the remedy an expansion refusal was given, and the
    # wrong one for it. And the class's definition cut from the predicate's clause, so that
    # the scope names a class the contract no longer says anything about.
    gd_without "$GD_FX/g1-unscoped.md" "$GD_CR" "$(gd_swap "$GD_CR" ", $GD_SCOPE," "")"
    gd_arm "GDc11" "$GD_FX/g1-unscoped.md" "GS" "G1's refused branch left giving the step for any refusal, its directory-class scope cut"
    gd_without "$GD_FX/g0-unscoped.md" "$GD_C0" "$(gd_swap "$GD_C0" ", $GD_SCOPE," "")"
    gd_arm "GDc12" "$GD_FX/g0-unscoped.md" "GS" "G0-root's refused arm left giving the step for any refusal, its directory-class scope cut"
    gd_without "$GD_FX/remedy-unscoped.md" "$GD_REM" "$(gd_swap "$GD_REM" ", $GD_SCOPE," "")"
    gd_arm "GDc13" "$GD_FX/remedy-unscoped.md" "GS" "the refusal predicate's remedy clause left giving the step for any refusal, its directory-class scope cut"
    gd_without "$GD_FX/remedy-undefined.md" "$GD_REM" "$(gd_swap "$GD_REM" "$GD_SCOPE_DEF" "")"
    gd_arm "GDc14" "$GD_FX/remedy-undefined.md" "GM" "the refusal predicate's remedy clause left scoping the step to the directory class without saying what that class is"

    # The predicate's disposition of a refusal of any other kind: removed; made to give a
    # directory remedy, in a word of the directory-remedy class that is not the step's own
    # name; made to give the wrong remedy, in the words AC-3 forbids; and re-worded so that
    # it names no step and no key and yet no longer relays the refusal with no directory
    # remedy — the plain-words case that only the relay's own words can catch.
    gd_without "$GD_FX/no-other.md" "$GD_ON" ""
    gd_arm "GDc15" "$GD_FX/no-other.md" "GN" "the refusal predicate's disposition of a refusal of any other kind removed"
    gd_without "$GD_FX/other-lists-dir.md" "$GD_ON" "${GD_ON%"$GD_OTHER_TO"}has the operator list that directory under \`additionalDirectories\` as the fix, and $GD_OTHER_TO"
    gd_arm "GDc16" "$GD_FX/other-lists-dir.md" "GN" "a refusal of any other kind made to have the operator list its directory under additionalDirectories as the fix"
    gd_without "$GD_FX/other-writes-pointer.md" "$GD_ON" "${GD_ON%"$GD_OTHER_TO"}tells the operator to write the pointer again as a further fix, and $GD_OTHER_TO"
    gd_arm "GDc17" "$GD_FX/other-writes-pointer.md" "GN" "a refusal of any other kind made to tell the operator to write the pointer again as a further fix"
    gd_without "$GD_FX/other-not-relayed.md" "$GD_ON" "$(gd_swap "$GD_ON" "$GD_OTHER_RELAY" "relayed with the directory it names given as the one to admit")"
    gd_arm "GDc18" "$GD_FX/other-not-relayed.md" "GN" "a refusal of any other kind re-worded to give the directory it names as the one to admit, in words of no class"
  fi
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group NX — a stop leaves the person with the next thing to type.
#
# Somebody with an idea for a new trip, and other trips on file, meets G2's question first. It
# listed the trips that are there and asked which, and never said that a new one could be started.
# This group holds the words that do, in the branch that asks, and the rule and table that give
# every other stop its last line. It grades the contract's text. Whether a session ends a stop
# that way is conduct, and only a recorded session can show it.
#
#   NX1  G2's two branches read
#   NX2  the live contract is clean
#   NXc  a must-fire control or more for each code, planted in a copy, each naming its own code alone
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group NX — a stop leaves the person with the next thing to type."

NX_G2="$(ladder_block "$CONTRACT_DOC" "$SECTION_HEADING" '- **G2 ')"
NX_MANY="$(branch_clause "$NX_G2" '`many`')"; NX_MANY="${NX_MANY%%" **Where "*}"
if [ -z "$NX_MANY" ]; then
  FAIL "NX1: G2's \`many\` branch does not read, so nothing below grades it"
else
  PASS "NX1: extraction — G2's \`many\` branch (${#NX_MANY} chars) was read, and ends where the \`--trip\` rule begins"
fi
NX_OUT="$(next_line_check "$CONTRACT_DOC")"; NX_RC=$?
expect_rc 0 "NX2" "where several trips are on file G2 asks which, picks none by itself and names /trip-new for a new one, in the words its empty branch uses; the rule that every stop ends with the next thing to type stands whole; each stop that gives no remedy of its own has a row with the command that fits it; a stop on the only trip there is names it; and at /trip ideas one that is done leaves the person at /trip-new" -- next_line_check "$CONTRACT_DOC"
show "$NX_OUT" 'N[BZOAPMSRHUIT]'

# nx_ctl <id> <code> <old> <new> — one defect in a copy. The copy must differ, the checker must
# refuse it, and every finding must carry the code of the defect planted.
nx_ctl() {
  local fx="$NX_FX/$1.md" out all hit
  gd_without "$fx" "$3" "$4"
  if cmp -s "$fx" "$CONTRACT_DOC"; then FAIL "$1: the copy is the live contract, so the defect was never planted"; return 0; fi
  expect_rc 1 "$1" "MUST-FIRE — $2" -- next_line_check "$fx"
  out="$(next_line_check "$fx")"
  all="$(grep -c '^FINDING ' <<<"$out")"; hit="$(grep -c "^FINDING $2 " <<<"$out")"
  if [ "${hit:-0}" -eq 1 ] && [ "${all:-0}" -eq 1 ]; then
    PASS "$1: SPECIFICITY — one finding, and it is $2"
  else
    FAIL "$1: $hit $2 finding(s) among $all: $(printf '%s' "$out" | tr '\n' ' ')"
  fi
}
if [ "$NX_RC" -ne 0 ]; then
  FAIL "NXc0: the live contract is not clean (rc=$NX_RC), so no control could isolate the defect it plants"
elif ! declare -F gd_without >/dev/null; then
  FAIL "NXc0: gd_without, which plants each defect, is defined where group GD's controls run, and they did not"
else
  NX_FX="$WORK/nx"; mkdir -p "$NX_FX"
  nx_ctl "NXc1" NB '- **G2 ' '- **G2: '
  nx_ctl "NXc2" NZ "$NX_SAME" 'Setup is quick:'
  nx_ctl "NXc3" NA '**ask which**' 'take the first'
  # The words the contract carried before this group: it asked, and named nothing else.
  nx_ctl "NXc4" NM 'naming `/trip-new` for a new one with' 'saying'
  nx_ctl "NXc5" NS 'for a new one with the same sentence' 'for a new one'
  nx_ctl "NXc6" NR "A stop inside a verb's own section ends the same way. " ''
  nx_ctl "NXc7" NR "$NX_RULE_OPENER" '**A STOP is short.**'
  nx_ctl "NXc8" NT '| G7, an archived trip | `/trip-decommission reopen --trip <slug>`' '| G7, an archived trip | nothing'
  nx_ctl "NXc9" NT '| G7, an archived trip |' '| G7, an old trip |'
  nx_ctl "NXc10" NT '| G3 | `/trip-new <slug>`, which' '| G3 | `/trip-decommission erase --trip <slug>`, which'
  nx_ctl "NXc11" NT '| `/trip status --trip <slug>`, which' '| `/trip status`, which'
  nx_ctl "NXc12" NR "Its last line is one command, written out whole with this trip's own values, or the one question it waits on. " ''
  nx_ctl "NXc13" NR 'Where a gate above gives its own remedy, that is the last line. ' ''
  nx_ctl "NXc14" NH "$NX_HEAD" 'Where it stopped, and the last line:'
  nx_ctl "NXc15" NU 'it names that trip, and `/trip-new` for a new one.' 'it names that trip.'
  nx_ctl "NXc17" NP ', never guessing and never picking the most recently modified' ', or taking the most recently modified'
  nx_ctl "NXc18" NI 'the last command is `/trip-new`, and not the table' 'the last command is the table'
  nx_ctl "NXc19" NT 'puts a **blank** `trip-context.md` there' 'puts back a `trip-context.md` that is gone'
  nx_ctl "NXc20" NT 'Say first to look for the old one, because what it held is not put back. ' ''
  nx_ctl "NXc21" NT 'holds none of its lines: say which lines to put back,' 'holds none of its lines: `/trip-new <slug>`,'
  nx_ctl "NXc22" NT '`/trip-record destination <place> --trip <slug>` |' '`/trip status --trip <slug>` |'
  nx_ctl "NXc23" NT 'Where the mode is `IDEATION`, `/trip ideas --trip <slug>` above the last line, for somebody who has not picked a place yet. ' ''
  nx_ctl "NXc16" NO '**`1`** → that trip resolves;' '**`1`** → that trip resolves, without saying which;'
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group PF — no verdict in this suite is decided by a pipeline's exit status.
#
# A verdict site whose writer pipes into an early-exiting `grep -q` is a live defect under
# the `pipefail` set at the top of this file, not a style preference: grep -q exits on
# first match, the writer dies on SIGPIPE, and pipefail reports the pipeline as failed
# although the match succeeded. Measured on an unchanged tree in the taxonomy suite before
# it was fixed: 10 red runs in 30, across two arms sharing nothing but the shape.
#
# Why a standing arm rather than a comment: this suite routed 21 call sites through one
# has_finding() helper, and its callers are the INVERTED form — group RP reads
# `if has_finding …; then FAIL`, CTLcs and CTLhs read `if ! has_finding …; then PASS`. In
# both, a spurious non-zero resolves toward the quiet answer: the finding goes unreported
# and the arm records a pass on a state that carries it. A false RED costs a re-run and
# announces itself; this direction announces nothing. The shape is therefore what is
# asserted absent, not the arms it happened to surface on elsewhere.
#
# This suite deliberately sources nothing (see the note beside `set +o`), so its scan set
# is correctly this file alone — a scope that follows from the same reasoning that keeps
# the publish script out of this suite's shell.
#
# The needle is assembled from two pieces because this scan reads its own source — a
# literal spelling of the shape in the detector would make the detector match itself and
# report a defect it had just introduced.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group PF — no verdict in this file is decided by a pipeline's exit status."
PF_PIPE_SHAPE='| grep -'"q"
PF_PIPE_TIGHT='|grep -'"q"
PF_BAD=0; PF_GOOD=0
if [ ! -r "$SELF" ]; then
  FAIL "PF1: this file is unreadable at $SELF, so the scan below would cover nothing while reporting a zero"
else
  while IFS= read -r pfline || [ -n "$pfline" ]; do
    # An OR-list is not a pipeline. Its two-character operator carries the one-character
    # one as a substring, so a correct OR-list of two file-reading greps would read as the
    # defect shape. Neutralise the operator before the test rather than teaching both
    # patterns about it: this file carries none today, and the scan must not acquire a
    # false positive the first time one is written.
    pfscrub="${pfline//||/  }"
    case "$pfscrub" in
      *"$PF_PIPE_SHAPE"*|*"$PF_PIPE_TIGHT"*) PF_BAD=$((PF_BAD+1)) ;;
    esac
    case "$pfline" in
      *'grep -q'*'<<<'*) PF_GOOD=$((PF_GOOD+1)) ;;
    esac
  done < "$SELF"
  # Graded in the order that makes the zero mean something: a detector that finds no
  # instance of the CORRECT form is broken, and its zero on the incorrect form would be a
  # probe failure wearing a pass. An empty input is broken, not clean.
  if [ "$PF_GOOD" -eq 0 ]; then
    FAIL "PF1: the scan found 0 here-string grep -q sites in this file, so its zero on the pipeline shape proves nothing — the convention or the scan has moved, and neither verdict is trustworthy"
  elif [ "$PF_BAD" -eq 0 ]; then
    PASS "PF1: ${PF_GOOD} grep -q sites in this file, 0 of them pipelines — no verdict here, and none of the 21 call sites routed through has_finding, can be flipped by a SIGPIPE race under pipefail. The sensitivity arm fired (${PF_GOOD} > 0), so the zero is a measurement rather than an empty scan"
  else
    FAIL "PF1: ${PF_BAD} verdict site(s) in this file pipe into an early-exiting grep under pipefail — it exits on first match, the writer takes SIGPIPE, and the pipeline reports failure on a successful match. Use the here-string form instead; it is a simple command, so pipefail has nothing to aggregate"
  fi
fi


# ═════════════════════════════════════════════════════════════════════════════════
# Group MD — the Discriminating-Evidence Rule, asserted against this file.
#
# THE RULE. An assertion is MUTATION-DETECTABLE iff every path to its PASS requires
# evidence the subject could only have produced by RUNNING. PASS may never be reached on
# a branch a DEGENERATE outcome also reaches — an absent subject, an empty haystack, an
# unreadable input, an empty population.
#
# WHY THIS GROUP IS HERE AND NOT ONLY IN THE SUITE WHERE THE DEFECT WAS FOUND. The defect
# was measured in the publish-guard suite: deleting verify_ciphertext left four assertions
# PASSing against a function that no longer existed, and deleting an entire subcommand
# left that suite exiting 0. But the population is not concentrated there — 59 sites carried
# the shape across the five suites that existed when this group was installed, and this suite
# carries 5 of them. A guard installed only where the defect
# was noticed leaves the growth surface unguarded, and the growth is in the other suites:
# two of them gained +499 and +278 lines in a single prior release.
#
# TWO ARMS. The DYNAMIC arm re-runs a REGISTERED assertion with its subject `unset -f`
# and requires exactly one FAIL and no PASS. The STATIC arm scans this file for the
# polarity-negative SHAPE, so an assertion ADDED in that shape is caught even though
# nobody registered it. Registration alone closes today's sites and leaves tomorrow's open.
#
# THE VACUITY GUARD RUNS FIRST, for the same reason PF1's does: a scan that cannot read
# its input, or that finds no instance of the REMEDIATED form, has a zero on the defective
# form that proves nothing. THE CONTROLS ARE STANDING ARMS, not a check performed once at
# authoring time — MD1 proves the scanner discriminates, MD4 that the oracle convicts a
# legacy shape, MD5 that the same oracle certifies a remediated one. Without all three a
# green MD proves only that MD ran.
#
# WHAT THIS GROUP DELIBERATELY DOES NOT DO. It does not grade a Class-2 (zero-population)
# verdict as a defect. `[ "$n" -eq 0 ] && PASS` is CONDITIONAL, not broken: it is sound
# when it states its denominator and carries a sensitivity arm, and many here already do.
# MD3 counts that population with its denominator so the residual rides on every run
# rather than in a comment; it is remediated on touch, not swept in bulk.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group MD — every PASS here must require evidence its subject could only have produced by running."

# ── The three shapes the STATIC arm decides. Written down, because what it matches is an
# ENUMERATION WITH A STATED BOUNDARY and not a closed class.
#
#   Form 1  one line:   if <cond>; then FAIL "<id>: …"; else PASS "<id>: …"; fi
#   Form 2  block:      if|elif <cond>; then / FAIL "<id>: …" / else / PASS "<id>: …"
#   Form 3  trailing:   if|elif <cond>; then FAIL "<id>: …"; <more statements>
#                       else PASS "<id>: …"
#
# in each case ONLY when <cond> is LIVE — a command invocation, a here-string probe or an
# external tool, i.e. something that can exit 127 ("absent") or 2 ("could not read"). A
# condition opening with `[`, `[[`, `test` or `((` is a shell test: it cannot report an
# absent subject, so a PASS on its else limb is not this defect and is NOT flagged.
#
# The condition is read up to the FIRST `;`. What is OUTSIDE this scan, so the next vector
# is a documented exclusion rather than a surprise: a condition carrying an embedded `;`,
# a verdict reached through a `case` arm, a verdict whose id is only known at call time, a
# limb separated from its opener by a non-comment statement, and any verdict inside a
# here-document. It fails open on each.
MD_RE_OPENF='^(if|elif)[[:space:]]+([^;]+);[[:space:]]*then[[:space:]]+FAIL[[:space:]]+"'
MD_RE_OPENB='^(if|elif)[[:space:]]+([^;]+);[[:space:]]*then[[:space:]]*$'
MD_RE_INLE=';[[:space:]]*else[[:space:]]+PASS[[:space:]]+"([^":]*):'
MD_RE_ELSEP='^else[[:space:]]+PASS[[:space:]]+"([^":]*):'
MD_RE_FAILV='^FAIL[[:space:]]+"'
MD_RE_PASSV='^PASS[[:space:]]+"([^":]*):'
MD_RE_ZERO='(-eq|-le|-lt)[[:space:]]+0([[:space:]]|\]|$)|-z[[:space:]]+"'

MD_L=(); MD_N=0; MD_J=-1
MD_C1_IDS=""; MD_C1_N=0; MD_C2_N=0; MD_PASS_N=0; MD_RC_N=0; MD_UNREAD=0
md_reset() { MD_C1_IDS=""; MD_C1_N=0; MD_C2_N=0; MD_PASS_N=0; MD_RC_N=0; MD_UNREAD=0; }

md_live() {   # md_live <condition> -> 0 when the condition can report an ABSENT subject
  local c="$1"
  c="${c#"${c%%[![:space:]]*}"}"
  case "$c" in '!'*) c="${c#!}"; c="${c#"${c%%[![:space:]]*}"}" ;; esac
  case "$c" in ''|'['*|'test '*|'(('*) return 1 ;; esac
  return 0
}

md_next() {   # md_next <index> -> MD_J = next non-blank, non-comment index STRICTLY after it
  local j=$(( $1 + 1 )) t
  while [ "$j" -lt "$MD_N" ]; do
    t="${MD_L[$j]}"; t="${t#"${t%%[![:space:]]*}"}"
    case "$t" in ''|'#'*) j=$((j+1)); continue ;; esac
    MD_J=$j; return 0
  done
  MD_J=-1; return 1
}

md_scan() {   # md_scan <file> -> accumulates MD_C1_IDS MD_C1_N MD_C2_N MD_PASS_N MD_RC_N MD_UNREAD
  local f="$1"
  if [ ! -r "$f" ]; then MD_UNREAD=$((MD_UNREAD+1)); return 0; fi
  MD_L=(); local ln
  while IFS= read -r ln || [ -n "$ln" ]; do MD_L+=("$ln"); done < "$f"
  MD_N=${#MD_L[@]}
  local i s t u c id
  for (( i=0; i<MD_N; i++ )); do
    s="${MD_L[$i]}"; s="${s#"${s%%[![:space:]]*}"}"
    case "$s" in *'PASS "'*)     MD_PASS_N=$((MD_PASS_N+1)) ;; esac
    case "$s" in *'expect_rc '*) MD_RC_N=$((MD_RC_N+1)) ;; esac
    # ── Class 2 — a PASS gated on an empty population. Counted, never failed.
    if [[ "$s" =~ $MD_RE_ZERO ]]; then
      case "$s" in
        *'PASS "'*) MD_C2_N=$((MD_C2_N+1)) ;;
        *) if [[ "$s" =~ $MD_RE_OPENB ]] && md_next "$i"; then
             t="${MD_L[$MD_J]}"; t="${t#"${t%%[![:space:]]*}"}"
             [[ "$t" =~ $MD_RE_PASSV ]] && MD_C2_N=$((MD_C2_N+1))
           fi ;;
      esac
    fi
    # ── Class 1 — the polarity-negative shape over a live condition. BASH_REMATCH is
    # clobbered by every [[ =~ ]], so each capture is taken on the line that produced it.
    c=""; id=""
    if [[ "$s" =~ $MD_RE_OPENF ]]; then
      c="${BASH_REMATCH[2]}"
      if [[ "$s" =~ $MD_RE_INLE ]]; then
        id="${BASH_REMATCH[1]}"
      elif md_next "$i"; then
        t="${MD_L[$MD_J]}"; t="${t#"${t%%[![:space:]]*}"}"
        if [[ "$t" =~ $MD_RE_ELSEP ]]; then
          id="${BASH_REMATCH[1]}"
        elif [ "$t" = "else" ] && md_next "$MD_J"; then
          u="${MD_L[$MD_J]}"; u="${u#"${u%%[![:space:]]*}"}"
          [[ "$u" =~ $MD_RE_PASSV ]] && id="${BASH_REMATCH[1]}"
        fi
      fi
    elif [[ "$s" =~ $MD_RE_OPENB ]]; then
      c="${BASH_REMATCH[2]}"
      if md_next "$i"; then
        t="${MD_L[$MD_J]}"; t="${t#"${t%%[![:space:]]*}"}"
        if [[ "$t" =~ $MD_RE_FAILV ]] && md_next "$MD_J"; then
          t="${MD_L[$MD_J]}"; t="${t#"${t%%[![:space:]]*}"}"
          if [[ "$t" =~ $MD_RE_ELSEP ]]; then
            id="${BASH_REMATCH[1]}"
          elif [ "$t" = "else" ] && md_next "$MD_J"; then
            u="${MD_L[$MD_J]}"; u="${u#"${u%%[![:space:]]*}"}"
            [[ "$u" =~ $MD_RE_PASSV ]] && id="${BASH_REMATCH[1]}"
          fi
        fi
      fi
    fi
    if [ -n "$id" ] && md_live "$c"; then
      MD_C1_N=$((MD_C1_N+1)); MD_C1_IDS="$MD_C1_IDS$id "
    fi
  done
  return 0
}

md_diff() {   # md_diff <a-set> <b-set> -> members of a absent from b, deduped
  local x out=" "
  # shellcheck disable=SC2086
  for x in $1; do
    case " $2 " in *" $x "*) continue ;; esac
    case "$out"  in *" $x "*) continue ;; esac
    out="$out$x "
  done
  printf '%s' "${out# }"
}
md_count() { local x n=0; for x in $1; do n=$((n+1)); done; printf '%s' "$n"; }

# ── The control fixture, built here from PIECES. This scan reads its own source, so a
# literal verdict token in the writer below would be read as a real site and the detector
# would convict the fixture it had just written — the same self-matching problem group PF
# solves with a two-piece needle. The fixture carries one site per defective form (ZMDA,
# ZMDB, ZMDF), one shell-test site that must NOT be flagged (ZMDT), one zero-population
# site (ZMDZ), and one remediated site (ZMDR). Sensitivity and specificity in one input.
MD_FIX="$WORK/md-control-fixture.sh"
MD_VP='PASS'; MD_VF='FAIL'
{
  printf 'if zzq_md_subject a; then %s "ZMDA: rejected"; else %s "ZMDA: accepted"; fi\n' "$MD_VF" "$MD_VP"
  printf 'if zzq_md_subject b; then\n  %s "ZMDB: rejected"\nelse\n  %s "ZMDB: accepted"\nfi\n' "$MD_VF" "$MD_VP"
  printf 'if zzq_md_subject c; then %s "ZMDF: rejected"; show zzq\nelse %s "ZMDF: accepted"; fi\n' "$MD_VF" "$MD_VP"
  printf 'if [ "$zzn" -eq 0 ]; then\n  %s "ZMDT: rejected"\nelse\n  %s "ZMDT: accepted"\nfi\n' "$MD_VF" "$MD_VP"
  printf 'if [ "$zzn" -eq 0 ]; then %s "ZMDZ: the population is empty"; else %s "ZMDZ: not empty"; fi\n' "$MD_VP" "$MD_VF"
  printf 'expect_rc 1 "ZMDR" "the remediated form grades an exact status" -- zzq_md_subject d\n'
} > "$MD_FIX"

md_reset; md_scan "$MD_FIX"
MD_FX_C1="${MD_C1_IDS% }"; MD_FX_C2="$MD_C2_N"; MD_FX_RC="$MD_RC_N"; MD_FX_UNREAD="$MD_UNREAD"
md_reset; md_scan "$SELF"
MD_SELF_C1="${MD_C1_IDS% }"

# ── The DECLARED residual. These sites carry the polarity-negative shape and are NOT
# remediated by this change, whose locked scope is the five named assertions in the
# publish-guard suite plus this oracle in each of the five suites that existed when that
# scope was locked; a 59-site sweep across all of them is exactly the blind bulk edit this
# repository's own discipline forbids. They are declared
# here rather than left silent, and the diff below runs in BOTH directions — an undeclared
# site FAILS, and a declared site that no longer scans FAILS too, so remediating one
# obliges removing its line. The list can only shrink; it cannot quietly absorb a new
# defect.
#   All five are the same shape over the same subject — `if has_finding …; then FAIL …`
#   with the PASS on the else limb, where an absent has_finding exits 127 and lands on
#   the PASS. This suite's own PF1 already names has_finding as the hinge of 21 arms.
MD_LEGACY='RP1 RP2 RP3 RP4 RP5'

if [ "$MD_UNREAD" -ne 0 ]; then
  FAIL "MD0: this file is unreadable at $SELF, so the scan below would cover nothing while reporting a zero — an unreadable scan set is a finding, never a clean file"
elif [ "$MD_PASS_N" -eq 0 ]; then
  FAIL "MD0: the scan found 0 verdict lines in this file, so its count on the polarity-negative shape proves nothing — either the PASS/FAIL grammar moved or the scan did, and no verdict below is trustworthy"
elif [ "$MD_RC_N" -eq 0 ]; then
  FAIL "MD0: the scan found 0 expect_rc sites — no assertion here is written in the REMEDIATED form, so a clean reading of the defective form is an empty scan rather than a clean file"
else
  PASS "MD0: the scan set is readable and non-degenerate — ${MD_PASS_N} verdict line(s) and ${MD_RC_N} expect_rc site(s) read from this file. Every count below is a measurement rather than an empty scan"

  # MD1 — CONTROL on the scanner, both directions, before any count it produces is read.
  if [ "$MD_FX_UNREAD" -ne 0 ]; then
    FAIL "MD1: CONTROL — the fixture at $MD_FIX was unreadable, so the scanner was never exercised and MD2's count is not a measurement"
  elif [ "$MD_FX_C1" != "ZMDA ZMDB ZMDF" ]; then
    FAIL "MD1: CONTROL on the scanner — over a fixture carrying one site per defective form (ZMDA one-line, ZMDB block, ZMDF trailing-statement), one shell-test site (ZMDT) and one remediated site (ZMDR), the scanner reported '$MD_FX_C1' rather than 'ZMDA ZMDB ZMDF'. MD2's verdict proves nothing until this control fires"
  elif [ "$MD_FX_C2" -ne 1 ]; then
    FAIL "MD1: CONTROL on the Class-2 detector — the fixture carries exactly one zero-population site (ZMDZ) and the detector found $MD_FX_C2, so MD3's inventory is not a measurement"
  elif [ "$MD_FX_RC" -eq 0 ]; then
    FAIL "MD1: CONTROL — the fixture carries one expect_rc site (ZMDR) and the scanner found none, so MD0's non-degeneracy arm is reading something other than what it claims"
  else
    PASS "MD1: CONTROL on the scanner — SENSITIVITY and SPECIFICITY over one fixture: all three defective forms are found (ZMDA, ZMDB, ZMDF), and neither the shell-test site (ZMDT, whose condition cannot report an absent subject) nor the remediated site (ZMDR) is flagged. A detector that flagged everything would be as useless as one that flagged nothing; both arms fired"

    MD_NEW="$(md_diff "$MD_SELF_C1" "$MD_LEGACY")"
    MD_STALE="$(md_diff "$MD_LEGACY" "$MD_SELF_C1")"
    MD_NDEC="$(md_count "$MD_LEGACY")"
    if [ -n "$MD_NEW" ]; then
      FAIL "MD2: assertion(s) carry the polarity-negative shape and are not in the declared residual: ${MD_NEW% } — their PASS limb is reached by rc=127 (the subject is absent) exactly as it is by the rejection they mean to assert. Either grade an exact status with expect_rc, or declare the site in MD_LEGACY above with the reason it stays"
    elif [ -n "$MD_STALE" ]; then
      FAIL "MD2: declared residual site(s) no longer carry the shape: ${MD_STALE% } — the remediation landed but its MD_LEGACY line did not come out. A declaration that outlives its defect is a standing exemption for whatever next takes that id"
    else
      PASS "MD2: every polarity-negative site in this file is accounted for — ${MD_C1_N} found, all ${MD_NDEC} declared, none undeclared and none stale, over a denominator of ${MD_PASS_N} verdict line(s). The declared set is this suite's remediation queue and can only shrink; MD1's control is what makes the accounting a measurement"
    fi

    PASS "MD3: INVENTORY — ${MD_C2_N} of ${MD_PASS_N} verdict line(s) gate a PASS on an empty population ('-eq 0' / '-le 0' / '-z'). That shape is CONDITIONAL rather than defective: it is sound when it states its denominator and carries a sensitivity arm, which many here already do, so it is counted on every run and remediated on touch rather than swept in bulk. The count is a measurement — MD1's Class-2 arm found the one planted site in the fixture"
  fi
fi

# ── MD4 / MD5: the controls on the ORACLE. They do not depend on the static scan, so they
# run outside MD0's guard: a broken scanner must not suppress the oracle's own evidence.
#
# zzq_md_subject exists and returns 1, so BOTH probes below pass while it is present. The
# question each control asks is what happens when it is removed. md_legacy_probe is written
# as a single-line function definition on purpose: the static arm scans THIS file, and a
# bare legacy shape here would be a real finding in its own ledger. Its job is to be
# legacy-shaped for the oracle, not to be a site in the corpus, so it is kept out of the
# scanner's reach by form — and the scanner's own sensitivity is proven on the fixture in
# MD1 instead, where a planted site is exactly what is wanted.
zzq_md_subject()  { return 1; }
md_legacy_probe() { if zzq_md_subject; then FAIL "ZMDL: subject accepted"; else PASS "ZMDL: subject rejected"; fi; }
md_sound_probe()  { expect_rc 1 "ZMDS" "the remediated form grades an exact status" -- zzq_md_subject; }

MD_CL="$(md_probe zzq_md_subject md_legacy_probe)"
if [ "$MD_CL" = "1 0" ]; then
  PASS "MD4: CONTROL on the oracle — a deliberately legacy-shaped assertion still reports pass=1 fail=0 with its subject removed, so the oracle CONVICTS the shape this group exists for. Every MD[...] verdict is therefore a measurement rather than a statement that the oracle ran"
else
  FAIL "MD4: CONTROL on the oracle did not fire — the planted legacy-shaped assertion returned '$MD_CL' rather than '1 0' with its subject removed. Until the oracle convicts a known-blind assertion, an MD[...] pass proves only that md_probe executed"
fi

MD_CS="$(md_probe zzq_md_subject md_sound_probe)"
if [ "$MD_CS" = "0 1" ]; then
  PASS "MD5: CONTROL on the oracle — a remediated assertion over the same subject returns pass=0 fail=1 with that subject removed, so the oracle CERTIFIES the sound shape as well as convicting the defective one. Both directions fired on the same subject in the same process"
else
  FAIL "MD5: CONTROL on the oracle did not fire — the planted remediated assertion returned '$MD_CS' rather than '0 1' with its subject removed. An oracle that convicts everything is as useless as one that convicts nothing"
fi

# ── No assertion in this suite is REGISTERED with md_flips yet, and that is a consequence
# rather than an omission: registration requires the assertion to be remediated first,
# because an oracle asked to certify a still-blind assertion turns the suite red for a
# defect it is reporting rather than causing. The declared residual in MD2 is this suite's
# registration queue, and every entry that leaves it gains an MD[...] arm in the same edit.


# ── MD-EXIT-ABORT — a PASS-reporting exit can only come from a run that finished ──
# md_exit_abort_assert <trap-line> — exactly one verdict, a chain with one condition and one message
# per branch. Part 1 asks whether the SHIPPING guard function is sound, through two children written
# into $WORK from the parsed guard_on_exit this shell holds, each with its own sentinel at 0 and its
# own trap installed. The first prints a FAIL-shaped line and then aborts on an unset name in an
# arithmetic context — the 3.2 defect — before its Result line; the complement is the same child
# without the trap line. The second prints a marker line and then takes a deliberate exit 0 without
# the sentinel, the bound the guard's header states: it must print ABORT: and exit non-zero. That
# exit's status is 0 on every shell, so a guard keyed on $? rather than on the sentinel exits 0
# silently there on bash 5 as on 3.2, where the first child's abort exits non-zero on bash 5 and so
# cannot tell the two guards apart. All three run in file mode, as `LC_ALL=C "$BASH" <child>`, so the
# shell message link 2 reads is the C locale's. Part 2 asks whether that function is the guard of THIS
# run: link a reads the shell's actual EXIT trap, captured in the main shell and passed in, because a
# capture inside a subshell reads empty; link b reads the sentinel at arm time; link c reads this
# file's text, outside this arm's own two child fixtures — each opened by a cat <<'MDEXIT…' line, and
# both must be found — for at least one line setting the sentinel, with an exit straight after each.
# Link c does not see one of several sentinels dropped: the exit that lost it prints ABORT: and exits
# non-zero at run time, the path the second child grades. Link d reads the install order — WORK
# cleared, then the trap, then WORK assigned. Registered with md_flips below, so removing
# guard_on_exit must turn it.
md_exit_abort_assert() {
  local ea_trap="$1" ea_g="$WORK/md-exit-abort-guarded.sh" ea_c="$WORK/md-exit-abort-complement.sh"
  local ea_x="$WORK/md-exit-abort-exit.sh" ea_xm='a deliberate exit 0, taken without the sentinel'
  local ea_go ea_ge ea_grc ea_co ea_crc ea_xo ea_xe ea_xrc ea_xmk ea_xab ea_sent ea_lc ea_ln ea_lb ea_ls ea_ld ea_want
  {
    printf '%s\n' 'set -uo pipefail' 'unset WORK' 'pass=0; fail=1'
    declare -f guard_on_exit
    printf '%s\n' 'GUARD_REACHED_END=0' 'trap guard_on_exit EXIT'
    cat <<'MDEXITCHILD'
echo "  a planted failing verdict, before the abort"
P=ten; X=$(( 1 + (2 * ${P:-0} + 99) / 100 ))
echo "Result: the planted run reached its end ($X)"
GUARD_REACHED_END=1
exit 0
MDEXITCHILD
  } > "$ea_g"
  grep -vx 'trap guard_on_exit EXIT' "$ea_g" > "$ea_c"
  {
    printf '%s\n' 'set -uo pipefail' 'unset WORK' 'pass=0; fail=0'
    declare -f guard_on_exit
    printf '%s\n' 'GUARD_REACHED_END=0' 'trap guard_on_exit EXIT'
    cat <<'MDEXITEXIT'
echo "a deliberate exit 0, taken without the sentinel"
exit 0
MDEXITEXIT
  } > "$ea_x"
  ea_go="$(LC_ALL=C "$BASH" "$ea_g" 2>"$WORK/md-exit-abort.err")"; ea_grc=$?
  ea_ge="$(cat "$WORK/md-exit-abort.err")"
  ea_co="$(LC_ALL=C "$BASH" "$ea_c" 2>&1)"; ea_crc=$?
  ea_xo="$(LC_ALL=C "$BASH" "$ea_x" 2>"$WORK/md-exit-abort-exit.err")"; ea_xrc=$?
  ea_xe="$(cat "$WORK/md-exit-abort-exit.err")"
  ea_xmk=absent; grep -qx "$ea_xm" <<<"$ea_xo" && ea_xmk=present
  ea_xab=no; grep -q '^ABORT:' <<<"$ea_xo" && ea_xab=an
  ea_want="trap -- 'guard_on_exit' EXIT"
  ea_sent="${GUARD_REACHED_END:-unset}"
  ea_lc="$(awk -v q="'" '
    sk != "" { if ($0 == sk) sk = ""; next }
    $0 ~ ("^[[:space:]]*cat <<" q "MDEXIT[A-Z]+" q "[[:space:]]*$") { sk = $0; sub("^[^" q "]*" q, "", sk); sub(q ".*$", "", sk); sp++; next }
    /^[[:space:]]*GUARD_REACHED_END=1[[:space:]]*$/ { n++; if ((getline nx) <= 0 || nx !~ /^[[:space:]]*exit([[:space:]]|$)/) bad++ }
    END { print n + 0, bad + 0, sp + 0 }' "$SELF")"
  read -r ea_ln ea_lb ea_ls <<<"$ea_lc"
  ea_ld="$(awk '!w && $0 == "WORK=\"\"" { w = NR } !t && $0 == "trap guard_on_exit EXIT" { t = NR } !m && index($0, "WORK=\"$(mktemp -d)\"") == 1 { m = NR } END { print (w && t && m && w < t && t < m) ? "ok" : "bad " w + 0 " " t + 0 " " m + 0 }' "$SELF")"
  if grep -q '^Result:' <<<"$ea_go"; then
    FAIL "MD-EXIT-ABORT: the guarded child printed its Result line, so the planted abort did not abort and nothing here was measured"
  elif ! grep -q 'unbound variable' <<<"$ea_ge"; then
    FAIL "MD-EXIT-ABORT: the guarded child's stderr carries no 'unbound variable', so the abort was not reached through set -u — the class this guard exists for was not exercised"
  elif [ "$ea_xmk" != present ] || [ -n "$ea_xe" ]; then
    FAIL "MD-EXIT-ABORT: the second child, which takes a deliberate exit 0 without the sentinel, did not run cleanly to that exit — its marker line is $ea_xmk and its stderr opens [$(awk 'NR == 1' <<<"$ea_xe")] — so the exit it exists to take was not measured"
  elif [ "$ea_xrc" -eq 0 ] && [ "$ea_xab" != an ]; then
    FAIL "MD-EXIT-ABORT: the second child took a deliberate exit 0 without the sentinel, then exited $ea_xrc and printed $ea_xab ABORT: line, where an ABORT: line and a non-zero exit are owed — no ABORT: line, and the deliberate exit's status, 0, left as it was, which, among other faults, a guard keyed on the exit status rather than the sentinel produces, as does one whose sentinel branch never runs, is empty, or leaves before it acts; such a guard lets a run that never reached its end exit 0, on any shell"
  elif [ "$ea_xrc" -eq 0 ]; then
    FAIL "MD-EXIT-ABORT: the second child took a deliberate exit 0 without the sentinel, then exited $ea_xrc and printed $ea_xab ABORT: line, where an ABORT: line and a non-zero exit are owed — the guard took its branch on the missing sentinel and printed ABORT:, but exited with the status it read, $ea_xrc, instead of a non-zero one, which lets a run that stopped at status 0 before its end exit 0, on any shell"
  elif [ "$ea_xab" != an ]; then
    FAIL "MD-EXIT-ABORT: the second child took a deliberate exit 0 without the sentinel, then exited $ea_xrc and printed $ea_xab ABORT: line, where an ABORT: line and a non-zero exit are owed — the guard exited non-zero on the missing sentinel but printed no ABORT: line, so a run that never reached its end fails without the line that says it is not a result"
  elif [ "$ea_grc" -eq 0 ]; then
    FAIL "MD-EXIT-ABORT: a run that aborted before its Result line exited 0 on bash ${BASH_VERSION:-unknown} — an aborted run reported success, which is the defect this guard closes"
  elif ! grep -q '^ABORT:' <<<"$ea_go"; then
    FAIL "MD-EXIT-ABORT: the aborted child exited $ea_grc but printed no ABORT: line, so the abort is not named"
  elif grep -q '^ABORT:' <<<"$ea_co"; then
    FAIL "MD-EXIT-ABORT: the complement, the same child with no trap installed, printed ABORT: too, so the line does not come from the guard"
  elif [ "$ea_trap" != "$ea_want" ]; then
    FAIL "MD-EXIT-ABORT: this run's EXIT trap reads [$ea_trap] where [$ea_want] is owed, so the running suite's guard is not guard_on_exit"
  elif [ "$ea_sent" != 0 ]; then
    FAIL "MD-EXIT-ABORT: the completion sentinel reads [$ea_sent] at this arm, before the end of the run, so an abort from here on would read as a completed run"
  elif [ "$ea_ls" != 2 ]; then
    FAIL "MD-EXIT-ABORT: this file's text holds [$ea_ls] heredoc span(s) opened by a cat <<'MDEXIT…' line, where this arm's own two child fixtures are owed, so the count of the suite's own sentinel lines cannot leave those fixtures out"
  elif [ "$ea_ln" -eq 0 ] || [ "$ea_lb" -ne 0 ]; then
    FAIL "MD-EXIT-ABORT: read outside this arm's own two child fixtures, this file's text sets the completion sentinel on a line not followed by an exit, or never [$ea_ln line(s), $ea_lb not followed by an exit] — a sentinel standing without its exit marks a run complete that may still abort, and a file that never sets it has no exit a run can complete through. One of several sentinels dropped is not caught here: the exit that lost it prints ABORT: and exits non-zero at run time"
  elif [ "$ea_ld" != ok ]; then
    FAIL "MD-EXIT-ABORT: the install order in this file's text is [$ea_ld] (WORK cleared, trap, WORK assigned, by line) where WORK=\"\" must precede the trap and the trap precede the assignment, so the cleanup could reach a directory inherited from the caller"
  else
    PASS "MD-EXIT-ABORT: on bash ${BASH_VERSION:-unknown} the guarded child aborted through set -u and exited $ea_grc with an ABORT: line while the complement, with no trap, exited $ea_crc and printed none, and the second child's deliberate exit 0 without the sentinel exited $ea_xrc with an ABORT: line; this run's EXIT trap is guard_on_exit, the sentinel reads 0 at this arm, each of the $ea_ln line(s) setting it outside this arm's two child fixtures is followed by an exit, and WORK is cleared before the trap is installed and assigned after"
  fi
}
md_exit_abort_assert "$(trap -p EXIT)"
md_flips guard_on_exit 'EXIT' md_exit_abort_assert "$(trap -p EXIT)"

# ═════════════════════════════════════════════════════════════════════════════════
# Group FZ — every verdict arm in this file must be able to FAIL.
#
# ── WHY THIS GROUP EXISTS ────────────────────────────────────────────────────────
# This suite's own banner says an unexercised check is indistinguishable from one that
# CANNOT fire, and that leaving one inside the anti-drift guard would be that defect at
# its own root. This suite nevertheless shipped two verdict arms unable to fail — EVrepo,
# corrected on the release branch where that arm lives, and CTLe, corrected in group CTL
# above — and both were found by a human reading predicates at Stage 7, not by a check.
# Two instances of one defect is a missing control, not two bugs. This group is the control.
# In both, the second disjunct was implied by the first's negation:
#   EVrepo  the canary existing implied its parent directory existed;
#   CTLe    the consumer file existing implied the consumer population was non-zero.
# The corrected EVrepo is the same disjunction reaching FAIL, which this rule permits. The
# group has since been installed in every guard suite, each over its own source.
#
# ── THE RULE IT ENFORCES, AND WHY THAT RULE ──────────────────────────────────────
# Reachability is not decidable in general, so this group does not claim to decide it. It
# enforces a SHAPE, and the shape is the one both founding instances had:
#
#     a verdict guard that reaches PASS through a DISJUNCTION.
#
# Written `if A or B; then PASS ... else FAIL`, the failure branch requires `not A and
# not B` — a CONJUNCTION the author never wrote down and therefore never checked. That is
# where unsatisfiability hides. In both founding instances the second disjunct was implied
# by the first's negation, so the conjunction could never hold. The same disjunction
# reaching FAIL is the opposite case and is not flagged: `if A or B; then FAIL` fires
# whenever either holds.
#
# The shape is not merely suspicious, it is never NECESSARY. Every arm written that way can
# be written as a chain — one `elif` per condition, one message per branch — which is
# strictly better for a second reason: a branch that can fire for several reasons proves
# that something was wrong, not WHICH thing. And where a disjunct exists to excuse an empty
# population, the honest verdict for that case is never PASS, unless a live arm already
# carries that red and the message names it: otherwise it is VACUOUS where the suite has
# that verdict, or a FAIL that names the empty population. So the rule costs nothing it
# should keep.
#
# ── COVERAGE BOUNDARY — WHAT THIS GROUP DOES NOT GRADE ───────────────────────────
# Stated plainly, because an overclaiming meta-arm is the same defect one level up.
#   *  It decides a SHAPE, never reachability. A tautological guard — `[ "$n" -ge 0 ]` over
#      a count, `[ -n "$x" ]` over a value assigned a literal just above it, or a comparison
#      between two values the suite itself constructs to be equal — reaches PASS without a
#      disjunction and is INVISIBLE here. This group would not have caught such an arm, and
#      does not claim it would. The class is a DECLARED RESIDUAL, not an oversight, and no
#      detector for it ships, for a stated reason: whether a guard can fail is whether its
#      negation is satisfiable over the values this file can produce, which is not decidable
#      in general, and a detector for a few literal spellings would grade those spellings
#      while reading as coverage of the class — the very failure this group exists to catch.
#      Group MD's static arm leaves every shell-test condition unflagged by design; its
#      dynamic arm convicts a REGISTERED assertion whose PASS survives its subject's removal,
#      which some tautological guards do. An unregistered tautological guard is seen by
#      nothing in this file, and this paragraph is where a reader is told so.
#   *  It grades the guards whose taken branch carries a verdict on the line that branch
#      starts on — the rest of the guard's own line after `then`, or else the next non-blank
#      non-comment line — and it reads the FIRST verdict there, so `then FAIL ...; else
#      PASS ...` is a guard that reaches FAIL. A verdict that first appears deeper inside a
#      branch is counted as a non-verdict guard and is not graded. The counts are printed, so
#      the ungraded remainder is visible rather than implied.
#   *  It locates a guard only where `if` or `elif` opens a line of top-level code, so three
#      verdict forms are never located and never graded: (a) a list-form verdict,
#      `A && PASS "..." or FAIL "..."`, which with a disjunction for A is the most compact
#      spelling of the banned shape; (b) a guard whose `if` is not the first word on its
#      line — a `case` arm, a one-line function body, or one after `;` or `&&`; and (c) a
#      disjunction decided in a helper or an assignment and compared afterwards, where the
#      guard that reaches PASS tests the stored result and never sees the disjunction — the
#      artifact-schema suite's `st_cf_dfired` is one. FZ3 prints FZ_UNLOCATED, the top-level
#      lines that carry a PASS verdict and are no located guard's verdict line. Forms (a) and
#      (b) fall inside it when they stand on a line of their own, and so does a PASS reached
#      through an `else` on a later line or first appearing deeper in a branch, so the count
#      bounds (a) and (b) from above and is no census of them. It never counts form (c),
#      whose comparing guard is located and whose PASS is read as that guard's verdict, nor a
#      list-form verdict or an `else` PASS standing on the line a located guard's branch
#      starts on, which is read as that guard's verdict line and graded against that guard's
#      condition.
#   *  It walks TOP-LEVEL CODE ONLY. A lexer tracks what is open at each point — quotes,
#      $( ), backticks, ${ }, $(( )) and here-documents — and a line that begins inside one
#      of them is an embedded program or a payload, never a shell guard: an awk program's
#      `if`, a script written out through a here-document, a mock defined inside a
#      multi-line command substitution. Inside a guard the operator counts only at the
#      guard's own level, so one inside a substitution, a quoted literal or a here-document
#      is not this guard's disjunction, while one inside [[ ]] or (( )) is. The number of
#      lines not walked is printed with FZ3. A verdict placed inside a multi-line command
#      substitution runs in a subshell whose counters never reach this run, and it is not
#      graded here either. A `<<` whose delimiter is neither a word nor quoted — the
#      shift-assign `<<=` is one — names no line on which a here-document would end, so the
#      lexer records it rather than guess, and FZ3 refuses a file that carries one.
#   *  It recognises the operator as two bars. A disjunction spelled `-o` inside [ ] or
#      test, a `case` alternation, a negated group, and a `then` standing alone on its own
#      line are not recognised; none of them was written into a verdict guard in any guard
#      suite when this group was installed, and the walk does not grade them.
#   *  The walk is line-oriented and does not track nesting, so it attributes a verdict to
#      the guard it most recently completed. Every control below runs on a synthetic source
#      of known shape precisely because the parser's own correctness cannot be assumed.
#   *  Its scan set is THIS FILE — not a script it sources, and not a sibling suite. Each
#      guard suite carries this group over its own source, so a finding is reported by the
#      suite whose arm it is. The walker is the same text in every suite that carries it, by
#      the convention group MD follows, and nothing asserts the copies agree: a correction to
#      one is a correction owed to all of them.
#
# ── THE CONTROLS ARE PERMANENT, NOT A ONE-TIME DEMONSTRATION ─────────────────────
# FZ1 plants an arm carrying the banned shape and requires the detector to flag it. FZ2
# plants the conforming source — the same arm rewritten as a chain, PLUS a conjunctive
# PASS-reaching guard — and requires silence over it; that second guard is the only
# specimen an over-matching detector can be seen on, and FZ2 asserts its presence rather
# than assuming it. Three more plants each stand behind one correction the walker carries,
# and each is a source a walker without that correction reads wrongly. FZ5 is a one-line
# guard that names FAIL first: a walker taking any PASS after `then` reads it as a
# PASS-reaching disjunction. FZ6 is two awk programs carrying the operator, each followed by
# a shell guard: a walker reading awk's `if` as a shell guard flags the awk line and lets it
# swallow the guard after it, so FZ6 requires the second, disjunctive guard flagged at its
# OWN line. FZ7 puts the operator inside a command substitution, a quoted literal and a
# here-document, then a `<<` whose delimiter is no word, which must be refused without
# hiding what follows, then a real one inside [[ ]] that must still be flagged. Every plant is
# built and run on EVERY invocation, so a detector that stops detecting is caught by the
# next run rather than by the next reader. FZ1 is graded FIRST, and FZ3 reads FZ1, FZ6 and
# FZ7 before it reads this file: a zero whose sensitivity arms did not fire is a broken
# probe, not a clean file. FZ3 also refuses a scan whose lexer ended this file inside a
# construct it never saw closed, because every line after the opener was invisible to it,
# and one whose lexer met a `<<` it could not delimit.
#
# The needle is assembled from two pieces, and the comments above spell it `or` rather
# than literally. The plants are the deliberate exception: each spells the operator in full,
# so that no plant is built out of the needle it is meant to test — a control assembled from
# the thing it validates cannot detect that thing drifting. The literal is safe in the plants
# because the walker reads only top-level code, and every plant line is a quoted argument.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group FZ — every verdict arm in this file must be able to FAIL."

FZ_OR='|'"|"
FZ_Q="'"
FZ_GUARDS=0; FZ_ARMS=0; FZ_PASSARMS=0; FZ_FAILARMS=0; FZ_NONVERDICT=0; FZ_UNRESOLVED=0
FZ_BAD=0; FZ_BAD_AT=""; FZ_LINES=0; FZ_EMBEDDED=0; FZ_LEXEND=""
FZ_PASSTOP=0; FZ_PASSREAD=0; FZ_UNLOCATED=0
FZ_PJ=(); FZ_CO=()

# fz_lex — one pass over a shell source, keeping a stack of the constructs open at each point:
# T top-level code; S '…'; A $'…'; D "…"; B a backtick; C $( … ) and c a ( ) inside it; P ${ … };
# R and r $(( … )). A comment is dropped where a word may start; a here-document's body is
# every line after its opener up to its delimiter. A `<<` whose delimiter is neither a word nor
# quoted, as in the shift-assign `<<=`, opens no body: no line can be named on which it would
# end, so its line number is recorded instead. Per line it records the TOP-LEVEL projection —
# the line with the inside of every open construct removed and the quote marks kept — and
# whether the line BEGAN in top-level code. A line that began inside a construct is part of an
# embedded program or a payload, never a shell guard. FZ_LEXEND is the state at end of input:
# "T|" when every construct closed and no here-document is pending, and the lines of any `<<`
# it could not delimit follow a second bar, so the state is then never "T|".
fz_lex() {  # <file> -> FZ_PJ[] FZ_CO[] FZ_EMBEDDED FZ_LEXEND
  local f="$1" line rest pre c c2 c3 st="T" top proj last hdq="" tag dash k qd hbad=""
  FZ_PJ=(); FZ_CO=(); FZ_EMBEDDED=0; FZ_LEXEND=""
  while IFS= read -r line || [ -n "$line" ]; do
    if [ -n "$hdq" ]; then
      tag="${hdq%% *}"; k="$line"
      case "$tag" in -*) tag="${tag#-}"; k="${k#"${k%%[!	]*}"}" ;; esac
      [ "$k" = "$tag" ] && hdq="${hdq#* }"
      FZ_PJ+=(""); FZ_CO+=(0); FZ_EMBEDDED=$((FZ_EMBEDDED+1)); continue
    fi
    if [ "$st" = T ]; then FZ_CO+=(1); else FZ_CO+=(0); FZ_EMBEDDED=$((FZ_EMBEDDED+1)); fi
    proj=""; rest="$line"; last=" "
    while [ -n "$rest" ]; do
      top="${st:$((${#st}-1))}"
      case "$top" in
        T|C|c) pre="${rest%%[\'\"\\\`\$#\<\(\)]*}" ;;
        S)     pre="${rest%%\'*}" ;;
        A)     pre="${rest%%[\\\']*}" ;;
        D)     pre="${rest%%[\\\"\`\$]*}" ;;
        B)     pre="${rest%%[\\\`\'\"]*}" ;;
        P)     pre="${rest%%[\\\}\$]*}" ;;
        R|r)   pre="${rest%%[\(\)\$]*}" ;;
      esac
      if [ -n "$pre" ]; then
        [ "$st" = T ] && proj="$proj$pre"
        last="${pre:$((${#pre}-1))}"
        rest="${rest:${#pre}}"
        [ -n "$rest" ] || break
      fi
      c="${rest:0:1}"; c2="${rest:0:2}"; c3="${rest:0:3}"
      case "$top" in
        T|C|c)
          case "$c" in
            \\) [ "$st" = T ] && proj="$proj$c2"; rest="${rest:2}"; last=x ;;
            \') [ "$st" = T ] && proj="$proj'"; st="${st}S"; rest="${rest:1}" ;;
            \") [ "$st" = T ] && proj="$proj\""; st="${st}D"; rest="${rest:1}" ;;
            \`) st="${st}B"; rest="${rest:1}" ;;
            \$) case "$c3" in
                  '$(('*) st="${st}Rr"; rest="${rest:3}" ;;
                  *) case "$c2" in
                       "\$'") st="${st}A"; rest="${rest:2}" ;;
                       '$(') st="${st}C"; rest="${rest:2}" ;;
                       '${') st="${st}P"; rest="${rest:2}" ;;
                       *) [ "$st" = T ] && proj="$proj\$"; rest="${rest:1}"; last='$' ;;
                     esac ;;
                esac ;;
            \#) case "$last" in
                  ' '|'	'|';'|'&'|'|'|'('|')') rest="" ;;
                  *) [ "$st" = T ] && proj="$proj#"; rest="${rest:1}"; last='#' ;;
                esac ;;
            \<) if [ "$c3" = '<<<' ]; then
                  [ "$st" = T ] && proj="$proj<<<"; rest="${rest:3}"; last='<'
                elif [ "$c2" = '<<' ]; then
                  rest="${rest:2}"; dash=""; qd=""
                  case "$rest" in -*) dash="-"; rest="${rest:1}" ;; esac
                  rest="${rest#"${rest%%[! 	]*}"}"
                  case "$rest" in
                    \'*) rest="${rest:1}"; tag="${rest%%\'*}"; rest="${rest#*\'}"; qd=q ;;
                    \"*) rest="${rest:1}"; tag="${rest%%\"*}"; rest="${rest#*\"}"; qd=q ;;
                    \\*) rest="${rest:1}"; tag="${rest%%[!A-Za-z0-9_]*}"; rest="${rest:${#tag}}" ;;
                    *)   tag="${rest%%[!A-Za-z0-9_]*}"; rest="${rest:${#tag}}" ;;
                  esac
                  if [ -n "$tag$qd" ]; then hdq="$hdq$dash$tag "; else hbad="$hbad${#FZ_CO[@]} "; fi
                  [ "$st" = T ] && proj="$proj<<$tag"; last=x
                else
                  [ "$st" = T ] && proj="$proj<"; rest="${rest:1}"; last='<'
                fi ;;
            \() if [ "$top" = T ]; then proj="$proj("; else st="${st}c"; fi; rest="${rest:1}"; last='(' ;;
            \)) if [ "$top" = T ]; then proj="$proj)"; else st="${st%?}"; fi; rest="${rest:1}"; last=')' ;;
          esac ;;
        S) st="${st%?}"; [ "$st" = T ] && proj="$proj'"; rest="${rest:1}"; last="'" ;;
        A) if [ "$c" = '\' ]; then rest="${rest:2}"; else st="${st%?}"; [ "$st" = T ] && proj="$proj'"; rest="${rest:1}"; last="'"; fi ;;
        D) case "$c" in
             \\) rest="${rest:2}" ;;
             \") st="${st%?}"; [ "$st" = T ] && proj="$proj\""; rest="${rest:1}"; last='"' ;;
             \`) st="${st}B"; rest="${rest:1}" ;;
             \$) case "$c3" in
                   '$(('*) st="${st}Rr"; rest="${rest:3}" ;;
                   *) case "$c2" in
                        '$(') st="${st}C"; rest="${rest:2}" ;;
                        '${') st="${st}P"; rest="${rest:2}" ;;
                        *) rest="${rest:1}" ;;
                      esac ;;
                 esac ;;
           esac ;;
        B) case "$c" in
             \\) rest="${rest:2}" ;;
             \`) st="${st%?}"; rest="${rest:1}" ;;
             \') st="${st}S"; rest="${rest:1}" ;;
             \") st="${st}D"; rest="${rest:1}" ;;
           esac ;;
        P) case "$c" in
             \\) rest="${rest:2}" ;;
             \}) st="${st%?}"; rest="${rest:1}" ;;
             \$) case "$c2" in
                   '$(') st="${st}C"; rest="${rest:2}" ;;
                   '${') st="${st}P"; rest="${rest:2}" ;;
                   *) rest="${rest:1}" ;;
                 esac ;;
           esac ;;
        R|r) case "$c" in
               \() st="${st}r"; rest="${rest:1}" ;;
               \)) st="${st%?}"; rest="${rest:1}" ;;
               \$) case "$c2" in
                     '$(') st="${st}C"; rest="${rest:2}" ;;
                     *) rest="${rest:1}" ;;
                   esac ;;
             esac ;;
      esac
    done
    FZ_PJ+=("$proj")
  done < "$f"
  FZ_LEXEND="$st|$hdq"
  if [ -n "$hbad" ]; then FZ_LEXEND="$FZ_LEXEND|${hbad% }"; fi
  return 0
}

# Resolve one located guard against the FIRST verdict of its taken branch — the earliest PASS or
# FAIL on the line that branch starts on, so `then FAIL …; else PASS …` reaches FAIL.
fz_resolve() {
  local p=-1 q=-1 x
  case "$fz_rest" in *'PASS "'*) x="${fz_rest%%PASS \"*}"; p=${#x} ;; esac
  case "$fz_rest" in *'FAIL "'*) x="${fz_rest%%FAIL \"*}"; q=${#x} ;; esac
  if [ "$p" -lt 0 ] && [ "$q" -lt 0 ]; then
    FZ_NONVERDICT=$((FZ_NONVERDICT+1))
  elif [ "$p" -lt 0 ]; then
    FZ_ARMS=$((FZ_ARMS+1)); FZ_FAILARMS=$((FZ_FAILARMS+1))
  elif [ "$q" -ge 0 ] && [ "$q" -lt "$p" ]; then
    FZ_ARMS=$((FZ_ARMS+1)); FZ_FAILARMS=$((FZ_FAILARMS+1))
  else
    FZ_ARMS=$((FZ_ARMS+1)); FZ_PASSARMS=$((FZ_PASSARMS+1))
    case "$fz_guard" in
      *"$FZ_OR"*) FZ_BAD=$((FZ_BAD+1)); FZ_BAD_AT="$FZ_BAD_AT$fz_gline " ;;
    esac
  fi
}

# Walk the top-level projection of a shell source and grade every verdict guard it can locate.
fz_scan() {  # <file>
  local f="$1" i=0 n t co pend=0 want=0
  FZ_GUARDS=0; FZ_ARMS=0; FZ_PASSARMS=0; FZ_FAILARMS=0; FZ_NONVERDICT=0; FZ_UNRESOLVED=0
  FZ_BAD=0; FZ_BAD_AT=""; FZ_LINES=0; FZ_PASSTOP=0; FZ_PASSREAD=0; FZ_UNLOCATED=0
  fz_guard=""; fz_gline=0; fz_rest=""
  fz_lex "$f"; n=${#FZ_PJ[@]}
  while [ "$i" -lt "$n" ]; do
    t="${FZ_PJ[$i]}"; co="${FZ_CO[$i]}"; i=$((i+1)); FZ_LINES=$i
    t="${t#"${t%%[![:space:]]*}"}"
    [ -n "$t" ] || continue
    case "$t" in *'PASS "'*) FZ_PASSTOP=$((FZ_PASSTOP+1)) ;; esac
    if [ "$pend" -eq 1 ]; then
      fz_guard="$fz_guard $t"
      case "$t" in
        *' then'*|*';then'*) pend=0; FZ_GUARDS=$((FZ_GUARDS+1)); fz_rest="${t#*then}"; want=1 ;;
        *) continue ;;
      esac
    else
      case "$co$t" in
        '1if '*|'1elif '*|'1if	'*|'1elif	'*)
          [ "$want" -eq 1 ] && FZ_UNRESOLVED=$((FZ_UNRESOLVED+1))
          want=0
          fz_guard="$t"; fz_gline="$i"
          case "$t" in
            *' then'*|*';then'*) pend=0; FZ_GUARDS=$((FZ_GUARDS+1)); fz_rest="${t#*then}"; want=1 ;;
            *) pend=1; continue ;;
          esac ;;
        *)
          if [ "$want" -eq 1 ]; then
            fz_rest="$t"; want=0
            case "$t" in 'else'*|'fi'*) FZ_NONVERDICT=$((FZ_NONVERDICT+1)); continue ;; esac
            fz_resolve
            case "$t" in *'PASS "'*) FZ_PASSREAD=$((FZ_PASSREAD+1)) ;; esac
          fi
          continue ;;
      esac
    fi
    fz_rest="${fz_rest#"${fz_rest%%[![:space:]]*}"}"
    if [ -n "$fz_rest" ]; then
      want=0; fz_resolve
      case "$t" in *'PASS "'*) FZ_PASSREAD=$((FZ_PASSREAD+1)) ;; esac
    fi
  done
  [ "$want" -eq 1 ] && FZ_UNRESOLVED=$((FZ_UNRESOLVED+1))
  FZ_UNLOCATED=$((FZ_PASSTOP-FZ_PASSREAD))
  return 0
}

fz_plant() {  # <path> <banned|conforming|oneline|embedded|substitution>
  local p="$1"
  mkdir -p "${p%/*}"
  {
    printf '%s\n' '#!/usr/bin/env bash'
    printf '%s\n' 'p="$1"; n="$2"'
    case "$2" in
      banned)
        printf '%s\n' 'if [ ! -e "$p/canary" ] || [ "$n" -gt 0 ]; then'
        printf '%s\n' '  PASS "PLANT: nothing was written"'
        printf '%s\n' 'else'
        printf '%s\n' '  FAIL "PLANT: something was written"'
        printf '%s\n' 'fi' ;;
      conforming)
        # The same arm as a chain: one condition per branch, one message per branch.
        printf '%s\n' 'if [ ! -e "$p/canary" ]; then'
        printf '%s\n' '  FAIL "PLANT: the canary is absent"'
        printf '%s\n' 'elif [ "$n" -eq 0 ]; then'
        printf '%s\n' '  FAIL "PLANT: the watched surface was empty"'
        printf '%s\n' 'else'
        printf '%s\n' '  PASS "PLANT: measured"'
        printf '%s\n' 'fi'
        # And a plain CONJUNCTIVE guard that reaches PASS — the only specimen an over-match can be
        # seen on, which is why FZ2 asserts its presence.
        printf '%s\n' 'if [ -e "$p/canary" ] && [ "$n" -gt 0 ]; then'
        printf '%s\n' '  PASS "PLANT: the surface was watched and is unchanged"'
        printf '%s\n' 'else'
        printf '%s\n' '  FAIL "PLANT: the surface changed"'
        printf '%s\n' 'fi' ;;
      oneline)
        # One line, FAIL first: a disjunction that REACHES FAIL, which this rule permits.
        printf '%s\n' 'if [ ! -e "$p/canary" ] || [ "$n" -gt 0 ]; then FAIL "PLANT: the canary is absent or something was written"; else PASS "PLANT: the canary is present and nothing was written"; fi' ;;
      embedded)
        # Two awk programs whose OWN control flow carries the operator, each followed by a shell
        # guard: the first conjunctive, the second disjunctive, at line 16 of the plant.
        printf 'x="$(awk %s{\n' "$FZ_Q"
        printf '%s\n' '  if (a || b) next' '  print'
        printf '}%s "$p")"\n' "$FZ_Q"
        printf '%s\n' 'if [ -e "$p/canary" ] && [ "$n" -gt 0 ]; then' '  PASS "PLANT: measured after an embedded program"' 'else' '  FAIL "PLANT: not measured"' 'fi'
        printf 'x="$(awk %s{\n' "$FZ_Q"
        printf '%s\n' '  if (a || b) next' '  print'
        printf '}%s "$p")"\n' "$FZ_Q"
        printf '%s\n' 'if [ ! -e "$p/canary" ] || [ "$n" -gt 0 ]; then' '  PASS "PLANT: nothing was written"' 'else' '  FAIL "PLANT: something was written"' 'fi' ;;
      substitution)
        # The operator inside a command substitution, inside a quoted literal and inside a
        # here-document — none of them the guard's own — then, at line 18, a `<<` whose
        # delimiter is no word, which must be refused and must not hide what follows, then a
        # real one in [[ ]], at line 19.
        printf '%s\n' 'if [ "$(grep -c x "$p" || true)" -gt 0 ]; then' '  PASS "PLANT: the count was taken"' 'else' '  FAIL "PLANT: the count was not taken"' 'fi'
        printf '%s\n' 'if grep -q "a||b" "$p"; then' '  PASS "PLANT: the literal was found"' 'else' '  FAIL "PLANT: the literal was absent"' 'fi'
        printf '%s\n' 'cat > "$p.sh" <<"EOF"' 'if [ -e a ] || [ -e b ]; then' '  PASS "PLANT: written into a here-document, never run here"' 'fi' 'EOF'
        printf '%s\n' '(( m <<= 1 ))'
        printf '%s\n' 'if [[ -e "$p/canary" || "$n" -gt 0 ]]; then' '  PASS "PLANT: either held"' 'else' '  FAIL "PLANT: neither held"' 'fi' ;;
    esac
  } > "$p"
}

FZ_BANNED="$WORK/fz/banned.sh"
FZ_CLEAN="$WORK/fz/conforming.sh"
FZ_ONELINE="$WORK/fz/oneline.sh"
FZ_EMBEDSRC="$WORK/fz/embedded.sh"
FZ_SUBST="$WORK/fz/substitution.sh"
fz_plant "$FZ_BANNED" banned
fz_plant "$FZ_CLEAN" conforming
fz_plant "$FZ_ONELINE" oneline
fz_plant "$FZ_EMBEDSRC" embedded
fz_plant "$FZ_SUBST" substitution

# ── FZ1 — SENSITIVITY, graded FIRST.
fz_scan "$FZ_BANNED"
FZ1_BAD="$FZ_BAD"; FZ1_AT="$FZ_BAD_AT"; FZ1_PASSARMS="$FZ_PASSARMS"
if [ "$FZ1_BAD" -eq 1 ] && [ "$FZ1_PASSARMS" -eq 1 ]; then
  PASS "FZ1: SENSITIVITY — a planted arm whose PASS is guarded by a disjunction is detected (1 finding, at line ${FZ1_AT% } of the plant), so the detector fires on the shape both shipped instances had"
else
  FAIL "FZ1: SENSITIVITY — the planted unfirable arm was NOT detected as expected (findings=$FZ1_BAD, PASS-reaching arms located=$FZ1_PASSARMS, expected 1 and 1). Every verdict below rests on this arm, so none of them is trustworthy"
fi

# ── FZ2 — SPECIFICITY over the conforming source, a PASS-reaching guard included.
fz_scan "$FZ_CLEAN"
FZ2_BAD="$FZ_BAD"; FZ2_ARMS="$FZ_ARMS"; FZ2_FAILARMS="$FZ_FAILARMS"; FZ2_PASSARMS="$FZ_PASSARMS"
if [ "$FZ2_BAD" -eq 0 ] && [ "$FZ2_ARMS" -ge 3 ] && [ "$FZ2_FAILARMS" -ge 2 ] && [ "$FZ2_PASSARMS" -ge 1 ]; then
  PASS "FZ2: SPECIFICITY — the conforming source is NOT flagged, over $FZ2_ARMS located verdict arm(s): $FZ2_FAILARMS reaching FAIL and $FZ2_PASSARMS reaching PASS through a conjunction, which is the specimen a widened detector would over-match. The detector discriminates the shape rather than rejecting every guard"
else
  FAIL "FZ2: SPECIFICITY — the conforming source was flagged, or the walker located too little of it to say (findings=$FZ2_BAD, arms=$FZ2_ARMS, FAIL-reaching=$FZ2_FAILARMS, PASS-reaching=$FZ2_PASSARMS; want 0 findings over >=3 arms with >=2 FAIL-reaching and >=1 PASS-reaching). The detector cannot tell the shapes apart, or there is nothing in the sample for an over-match to show on, and FZ3's verdict means nothing either way"
fi

# ── FZ5 — FIRST VERDICT. A one-line guard reads FAIL first; read by any PASS after `then`, it
# would be a PASS-reaching disjunction and a false finding.
fz_scan "$FZ_ONELINE"
FZ5_BAD="$FZ_BAD"; FZ5_ARMS="$FZ_ARMS"; FZ5_FAILARMS="$FZ_FAILARMS"; FZ5_PASSARMS="$FZ_PASSARMS"
if [ "$FZ5_BAD" -eq 0 ] && [ "$FZ5_ARMS" -eq 1 ] && [ "$FZ5_FAILARMS" -eq 1 ] && [ "$FZ5_PASSARMS" -eq 0 ]; then
  PASS "FZ5: FIRST VERDICT — a one-line guard whose branch names FAIL first and PASS only after its else is read as the FAIL-reaching guard it is, and its disjunction is NOT flagged: a disjunction reaching FAIL fires whenever either side holds, which this rule permits"
else
  FAIL "FZ5: FIRST VERDICT — the one-line FAIL-first specimen read findings=$FZ5_BAD, arms=$FZ5_ARMS, FAIL-reaching=$FZ5_FAILARMS, PASS-reaching=$FZ5_PASSARMS where 0, 1, 1 and 0 are owed. The walker is grading a verdict other than the first one after then"
fi

# ── FZ6 — EMBEDDED PROGRAMS. Control flow inside an awk program is not a shell guard, and
# stepping over it must not blind the walker to the guard after it.
fz_scan "$FZ_EMBEDSRC"
FZ6_BAD="$FZ_BAD"; FZ6_AT="$FZ_BAD_AT"; FZ6_GUARDS="$FZ_GUARDS"; FZ6_PASSARMS="$FZ_PASSARMS"
if [ "$FZ6_BAD" -eq 1 ] && [ "${FZ6_AT% }" = 16 ] && [ "$FZ6_GUARDS" -eq 2 ] && [ "$FZ6_PASSARMS" -eq 2 ]; then
  PASS "FZ6: EMBEDDED PROGRAM — over a plant carrying two awk programs whose own control flow holds the operator, the walker locates exactly the 2 shell guards, leaves the conjunctive one unflagged, and flags the disjunctive one at its own line (line ${FZ6_AT% } of the plant), not at the awk line above it"
else
  FAIL "FZ6: EMBEDDED PROGRAM — the plant read findings=$FZ6_BAD at line(s) ${FZ6_AT% }, guards=$FZ6_GUARDS, PASS-reaching=$FZ6_PASSARMS where 1 finding at line 16 over 2 guards, both PASS-reaching, is owed. Control flow inside an embedded program was read as a shell guard, or stepping over it hid the guard that follows"
fi

# ── FZ7 — THE OPERATOR OUTSIDE THE GUARD'S OWN LIST. Inside a command substitution, a quoted
# literal or a here-document it is not this guard's disjunction; inside [[ ]] it is. And a `<<`
# whose delimiter is no word is refused, at its own line, without hiding the guard after it.
fz_scan "$FZ_SUBST"
FZ7_BAD="$FZ_BAD"; FZ7_AT="$FZ_BAD_AT"; FZ7_GUARDS="$FZ_GUARDS"; FZ7_PASSARMS="$FZ_PASSARMS"; FZ7_LEXEND="$FZ_LEXEND"
if [ "$FZ7_BAD" -eq 1 ] && [ "${FZ7_AT% }" = 19 ] && [ "$FZ7_GUARDS" -eq 3 ] && [ "$FZ7_PASSARMS" -eq 3 ] && [ "$FZ7_LEXEND" = "T||18" ]; then
  PASS "FZ7: SPECIFICITY AND SENSITIVITY IN ONE PLANT — the operator inside a command substitution, inside a quoted literal and inside a here-document is not flagged, the here-document's own guard is not located, a << whose delimiter is no word is refused at its own line (line ${FZ7_LEXEND##*|} of the plant) without hiding what follows, and the disjunction inside [[ ]] is flagged at its own line (line ${FZ7_AT% } of the plant), over the 3 shell guards the plant carries"
else
  FAIL "FZ7: the plant read findings=$FZ7_BAD at line(s) ${FZ7_AT% }, guards=$FZ7_GUARDS, PASS-reaching=$FZ7_PASSARMS and lexer end state '$FZ7_LEXEND', where 1 finding at line 19 over 3 guards, all PASS-reaching, and the end state 'T||18' are owed. The operator was read where it is not the guard's own, the walker stopped seeing guards after a substitution, a literal or a here-document, or a << it cannot delimit was taken for a here-document rather than refused"
fi

# ── FZ3 — THIS FILE. The claim and its denominator, graded only once every control above that
# could make its zero a false one has been read.
fz_scan "$SELF"
FZ_WC="$(wc -l < "$SELF" | tr -d ' ')"
if [ "$FZ1_BAD" -ne 1 ]; then
  FAIL "FZ3: the sensitivity arm did not fire on the plant (FZ1 above), so whatever this scan found or did not find in this file is untrustworthy — a zero from a detector never shown to detect anything is a broken probe, not a clean result"
elif [ "$FZ6_BAD" -ne 1 ]; then
  FAIL "FZ3: the disjunction planted after an embedded program was not seen (FZ6 above), so stepping over this file's embedded programs may have hidden guards — its zero is not a measurement"
elif [ "$FZ7_BAD" -ne 1 ]; then
  FAIL "FZ3: the disjunction planted after a substitution, a literal and a here-document was not seen (FZ7 above), so this file's zero may be a walker gone blind rather than a clean file"
elif [ "$FZ7_LEXEND" != "T||18" ]; then
  FAIL "FZ3: the << planted in FZ7 with a delimiter that is neither a word nor quoted was not refused (FZ7 above, end state '$FZ7_LEXEND'), so a here-document this lexer cannot delimit could close early in this file and hide every line after it — its zero is not a measurement"
elif [ "$FZ_LEXEND" != "T|" ]; then
  FAIL "FZ3: the lexer ended this file in state '$FZ_LEXEND' where 'T|' is owed — the constructs still open, a bar, any here-document still pending and, after a second bar, the line(s) of any << whose delimiter is neither a word nor quoted, which it refuses to guess the end of. Every line past such a point may have been invisible to the walker, so its zero describes at best a prefix"
elif [ "$FZ_ARMS" -eq 0 ]; then
  FAIL "FZ3: the walker located 0 verdict arms in this file, so its zero on the banned shape is an empty scan and not a clean result — the file's shape or this walker has moved"
elif [ "$FZ_BAD" -eq 0 ]; then
  PASS "FZ3: $FZ_GUARDS guard(s) in this file's top-level code — $FZ_ARMS located verdict arm(s) ($FZ_PASSARMS reaching PASS, $FZ_FAILARMS reaching FAIL), $FZ_NONVERDICT non-verdict, $FZ_UNRESOLVED unresolved — and 0 of the $FZ_PASSARMS PASS-reaching guards is a disjunction. $FZ_EMBEDDED line(s) lay inside quoted payloads, substitutions or here-documents and were not walked. $FZ_UNLOCATED of the $FZ_PASSTOP top-level line(s) carrying a PASS verdict are no located guard's verdict line — reached through an else, first appearing deeper in a branch, or written in a form the walker does not locate — and are not graded. The controls fired, so this zero is a measurement. It grades a shape, not reachability: see this group's coverage boundary for what it cannot see"
else
  FAIL "FZ3: $FZ_BAD verdict arm(s) in this file reach PASS through a disjunction, at line(s) ${FZ_BAD_AT% }. The failure branch then needs every disjunct false at once — a conjunction nobody wrote down — which is how both previously shipped arms became unable to fail. Rewrite as a chain: one condition per branch, one message per branch"
fi

# ── FZ4 — the walk covered the file, measured by a differently-shaped counter.
if [ "$FZ_LINES" -ge "$FZ_WC" ] && [ "$FZ_LINES" -le "$((FZ_WC+1))" ] && [ "$FZ_WC" -gt 0 ]; then
  PASS "FZ4: the walker read $FZ_LINES line(s) of this file against $FZ_WC counted independently — the scan covered the whole source, so FZ3's population is the file's and not a prefix of it"
else
  FAIL "FZ4: the walker read $FZ_LINES line(s) of this file while an independent count reads $FZ_WC — the walk did not cover the source, so FZ3 graded a prefix and its verdict does not describe this file"
fi

echo
printf 'Result: \033[1;32m%d passed\033[0m, \033[1;31m%d failed\033[0m, \033[1;33m%d skipped\033[0m, \033[1;36m%d vacuous\033[0m\n' \
  "$pass" "$fail" "$skip" "$vacuous"
if [ "$vacuous" -gt 0 ]; then
  printf 'NOTE: %d assertion group(s) had an EMPTY POPULATION and proved nothing. This run rests on group CTL.\n' "$vacuous"
fi
rc=0
[ "$fail" -eq 0 ] || rc=1
# A VACUOUS GROUP CANNOT REPORT GREEN. Before this rule the exit status read `fail` alone,
# so a group whose population had vanished printed its NOTE and exited 0 — and the strict-
# skip pass below could not see it either, because VACUOUS() does not append to $SKIPPED the
# way SKIP() does. The member escaped BOTH aggregation rules, not one.
#
# The strengthening costs nothing on a healthy tree, and that is measured rather than
# argued: `vacuous` reads 0 on this repository, and VACUOUS has exactly one call site — the
# RP empty-population branch — so the new rule can fire from nowhere else. No escape hatch
# ships with it: a declared-empty-population mechanism would be an unused door, and the one
# legitimate empty population this release has is group RP's, which is precisely the one
# that must not be allowed to pass.
[ "$vacuous" -eq 0 ] || rc=1
# STRICT SKIP MODE — a skipped group is a failure unless it is declared. This suite has
# no dependency-gated group, so its declared set is correctly EMPTY and every skip fails.
if [ "${GUARD_STRICT_SKIPS:-0}" = "1" ]; then
  unexpected=""
  # shellcheck disable=SC2086
  for g in $SKIPPED; do
    case " ${GUARD_EXPECTED_SKIPS:-} " in
      *" $g "*) ;;
      *)        unexpected="$unexpected$g " ;;
    esac
  done
  if [ -n "$unexpected" ]; then
    printf 'STRICT: group(s) skipped but not declared in GUARD_EXPECTED_SKIPS: %s\n' "$unexpected"
    rc=1
  else
    printf 'STRICT: every skip was declared (%s) — no group vanished silently.\n' "${GUARD_EXPECTED_SKIPS:-none}"
  fi
fi
GUARD_REACHED_END=1
exit "$rc"
