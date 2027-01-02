#!/usr/bin/env bash
#
# test-command-taxonomy.sh — the command-taxonomy coverage guard.
#
# Implements ADR-007 Decision 3 (taxonomy ownership) under a VERB surface. The retired
# guard asserted command-name -> command-file, proved forward, reverse and injective.
# Under `/trip <verb>` the left side of that assertion is a (command, verb) pair and the
# right side has no file to point at, so the assertion is REPLACED rather than adjusted.
#
# ── WHAT IT ASSERTS ──────────────────────────────────────────────────────────────
# This list is NOT the authority. It is a reader's index. The authority is group Y,
# which derives the emittable finding ids from this file's own emission sites and
# asserts, in BOTH directions, that every one is surfaced by a reporting group AND
# exercised by a control arm. A finding id added below without an arm fails group Y.
#
#   N1  a needle does not survive the normalisation applied to the haystack (group N)
#   A0  a required population is empty or a required surface is unreadable  (group A)
#       — among them, the consumer harvest reading no row beside a non-empty command directory
#
#   T   the consumer table read whole                                       (group T)
#     T1 totality, both directions — a command file the table declares no row for, or a row
#        no command file answers · T2 the role against the file's own contract header, both
#        directions · T3 a command declared twice
#
#   V   the per-file bijection: declaration <-> implementation             (group V)
#     V0 requirement-table anchor not unique at fence depth 0 · V1 malformed row
#     V2 identity collision without distinct parentheticals · V3 region count != 1
#     V4 a column-0 read declaration outside every declared verb region
#     V5 the contract-header block is not unique · V6 a transformation lost a VALUE
#
#   B   Step-1 cell shape                                                  (group B)
#     B1 malformed cell · B2 reason enum · B3 cell grammar · B4 exhaustiveness
#     B5 the command component fails N1 · B6 ambiguity-set well-formedness
#     B8 a disposition member's reason, or a set offering no verb at all
#
#   K   the coverage bijection, which REPLACES forward/reverse/injectivity (group K)
#     K1  RESOLVABILITY — every ADDRESSED cell covers a non-empty set and every member
#         resolves (file AND declaration AND region)
#     K2  TOTALITY      — every coverage unit of the surface is covered by an ADDRESSED cell
#     K3  EXCLUSIVITY   — no unit covered twice BY ADDRESSED CELLS; no command carrying
#         both a verbless and a verbed ADDRESSED cell
#     K4  SET RESOLVABILITY — every member of a declared ambiguity set covers exactly one
#         coverage unit
#     K5  SET EXCLUSIVITY   — nothing named twice inside one set, and no two sets denoting
#         the same options. Its quantifier is BOTH member kinds: a unit member by the
#         coverage unit it resolves to, a disposition member by its reason. K4's is not —
#         a disposition never reaches AMBPARTS, so K4 cannot see one.
#
#     THE THREE CELL CLASSES, and why admitting the third weakens neither K2 nor K3.
#     A Step-1 Command cell takes exactly one of three forms. ADDRESSED — a single code
#     span naming a command and at most one verb. EXCLUDED — the marker, then reasons from
#     the closed enum. AMBIGUOUS — the marker, then two or more MEMBERS joined by the set
#     separator. A set is DECLARED by its marker and is never inferred from a parse failure:
#     two code spans in one cell with no marker is a hard failure (B6), so the accident and
#     the intent are different outcomes rather than the same one.
#
#     A MEMBER is one of two kinds, dispatched in that order and disjoint by construction.
#     A DISPOSITION member carries the exclusion marker and exactly one reason from the same
#     closed enum; a UNIT member is a FULL-KEY code span matching the UNCHANGED cell grammar.
#     The dispatch tests the disposition marker FIRST, on a marker the member carries, so a
#     disposition is DECLARED rather than read off a failed CELL_RE match — the same "declared,
#     never inferred" property the set itself has. The two kinds cannot overlap: a CELL_RE
#     match opens with a backtick and the disposition marker opens with 'E'. A set whose
#     members are ALL dispositions is refused (B8): a row that routes to no command is an
#     exclusion with prose, not a choice.
#
#     The identity is restated by NARROWING ITS QUANTIFIER, not by weakening its predicate.
#     K2 and K3 read ADDRPARTS records only and their code is untouched: a set's unit
#     members travel on AMBPARTS and its disposition members on a third channel, DISPPARTS,
#     which neither K2's nor K3's `case` arm reads. So a unit covered twice BY ADDRESSED CELLS is still K3, byte for
#     byte the detector that shipped before the class existed; a unit reachable ONLY through
#     a set is still K2, because set membership never satisfies totality; and a unit named
#     in a declared set BESIDE its own ADDRESSED cell is a CHOICE, not a double cover. The
#     tolerance is therefore STRUCTURAL — it lives in which record a member travels on —
#     rather than a branch inside K3 that a later slice could widen.
#
#     COVERAGE, and why this CONTAINS the retired assertion rather than weakening it.
#     A verbed cell covers exactly the pair it names. A verbless cell covers every
#     declared verb of its command — and, where a command declares NO verb, the command
#     itself. That last clause is what preserves the degeneracy argument: at zero declared
#     verbs every coverage unit is a command, every cell is verbless, and K1/K2/K3
#     collapse TERM FOR TERM into the retired forward / reverse / injectivity. The retired
#     assertion is the zero-verb special case of this one. The door against a VANISHED
#     requirement table is V0, which fires per file and never degrades, so the fallback
#     cannot hide a table that disappeared.
#
#     WHAT THE FALLBACK IS REACHABLE ON. NOT "a file that legitimately declares a table
#     with no rows" — that state is precisely what V0's ZERO-ROWS clause forbids, so it is
#     neither legitimate nor green. Every path to a file that emits no declaration emits a
#     finding on the way: A0 where the file is unreadable; V0's ANCHOR clause where the
#     requirement-table header row is not unique at fence depth 0; V0's ZERO-ROWS clause
#     where that header row has no rows beneath it; V1 where every row fails the field
#     count or declares an empty identity; X2 where every identity carries whitespace. The
#     fallback therefore contributes a coverage unit only on a run that is ALREADY RED. It
#     is a degeneracy this guard REPORTS, never one it can pass through. Arm GZV builds the
#     zero-verb world and checks both halves on it — that the collapse holds there, and
#     that the world is red. This replaces an earlier sentence that named the branch
#     reachable on a legitimate empty table; the code that sentence justified is unchanged
#     and the zero-rows clause is intact. What fell was the justification, not the repair.
#
#   X   the key channel                                                    (group X)
#     X1 a key did not round-trip byte-identical · X2 empty or whitespace-bearing key
#
#   E   ADR-007 §4: completeness, the dispatch-arm staleness sentinel, and the
#       cross-surface link, with NO hardcoded command map                  (group E)
#     E1 table/row · E2 reasons · E3 completeness · E4 excluded-names-a-command
#     E5 script unreadable · E6 sentinel · E7 cross-surface · E8 §4 cell grammar
#
#   F   the invocation limb, VERB-ATTRIBUTED                               (group F)
#     F1 excluded form · F2 unpublish without the pages-only flag · F3 forbidden flag,
#     on a line or on a fenced invocation wrapped with a trailing backslash
#     F4 sets the plaintext override, by an assignment or an append, a default-assigning
#     expansion, printf -v or an export · F5 parse coverage · F6 a finding that could name
#     only a FILE and not a (command, verb) pair — the measure that must fall to zero
#     F7 a construct directs anything but the presence probe at a passphrase home
#
#   W   the CH-3 W-test over the authored command and conduct text           (group W)
#     W1 a sentence names a provenance mark ([OPERATOR-PROVIDED], [THIRD-PARTY], provenance
#        marking) and consent, and some consent word in it carries no negation among the five
#        words before it in its own clause, and no non- prefix — ADR-006: provenance-marking
#        records that a value is second-hand and never establishes consent. Residual, stated:
#        a negation inside that window that does not bind the consent word reads as negated, a
#        paraphrase outside the lexicon is not seen, and a live session is exercised per
#        release, not graded here
#
#   Q   the GRANT TABLES — each row paired with an allowed-tools entry, each entry with a row
#       (group Q). A separate reader from F's TOOL-GRANT class, which classifies a body-table
#       grant token and compares nothing
#     Q0 a table whose header carries a Grant-stemmed column or the Use column and is not the
#        derivation key, the key with no delimiter row, or a graded verb's allowed-tools value
#        continued onto a following line · Q1 a grant-table row naming no allowed-tools entry
#        of its verb · Q2 an allowed-tools entry of a graded verb that no grant-table row names
#
#   R   the DECLARED read-only key set and its membership-delta sentinel   (group R)
#     R1 a fenced invocation of ANY engine script in a read-only region · R2 sentinel fired
#        R1 carried a second, pre-execution limb until the carrier it tested was retired
#        corpus-wide, leaving it quantifying over a permanently empty population. It was
#        retired rather than kept as a green establishing nothing. Its successor is group I
#        below, which grades every verb file and the carrier rather than the read-only regions
#        alone. The suite this line named as the successor before does not catch such a line —
#        a plant in a read-only region and a plant in the carrier each left it green.
#
#   I   the RETIRED PRE-EXECUTION CARRIER stays retired                      (group I)
#     I1 a line opening with a bang and a backtick at fence depth 0, in a verb file or in the
#        guided-entry carrier at the engine root
#
#   C   THE INFERENCE LINE — the entry-class marker joined to the source it states (group C)
#     C0 population, the three component counts, and the recogniser's own three arms
#     C1 THE JOIN — side(unit) derived from the verb's own read-declaration block must equal
#        the marker § Step 1 renders, as a set difference empty in BOTH directions
#     C2 a retained arm standing behind neither a confirm gate DECLARED in its own
#        read-declaration block nor the typed-only posture
#     C3 the PER-LIMB REPORT — never fails on its counts; it is what keeps C2 readable, by
#        naming a limb VACUOUS when it carried zero arms
#     C4 TOTALITY — every coverage unit resolves to exactly one side
#     C5 the standing confirm rule is PRESENT in every verb file and stated alike, read from the
#        files' own text — PRESENCE ONLY: the rule is dormant, and C5 says nothing of behaviour
#     C6 SET COMPOSITION — the same line quantified over a declared set's MEMBERSHIP rather than
#        over an arm. A disposition member declares nothing, so under ADR-007 § 1's fail-closed
#        rule it retains declared intent and the set with it; a set carrying one therefore names
#        at least one unit member that retains it too. What is refused is the set whose readings
#        DISAGREE — all units admitted beside a disposition — which was authorable with every
#        assertion in this file green
#
#   L   the LANDING SURFACE — the guided-entry carrier at the engine root      (group L)
#     L1 the carrier names a verb token · L2 it carries disable-model-invocation
#     L3 it does not declare all three negatives
#     The carrier sits OUTSIDE the verb directory every other per-file group globs, which is
#     why these are net-new rather than an extension of an existing group's quantifier.
#
#   S   the charter's two enumerations of the verb set agree               (group S)
#     S1 a key in one enumeration and not the other · S2 SINGLE-SOURCE
#
#   H   the PICKER SURFACE — what a reader is shown before they read a file (group H)
#     H1 a RESOLVE-role file declares no argument-hint · H2 a hint names a token the
#     file does not declare (a bare placeholder is the degenerate case) · H3 a hint
#     omits a declared verb AND the description points at no reference · H4 the command
#     reference is absent, unreadable, or its derived-region markers are not unique ·
#     H5 the derived region disagrees with the live requirement tables
#
#     WHAT THIS GROUP GRADES, AND WHAT IT DELIBERATELY DOES NOT. It grades VERB-SET
#     AGREEMENT between a hint and its file, and the TOTALITY of the reference doc's
#     derived region. It does NOT grade LENGTH. The rendering budget is a property of a
#     CLI this repository does not own, does not version and cannot pin, so a committed
#     length constant would be an assertion about someone else's release with no owner
#     here — it would go stale silently and fail for a reason no contributor could act
#     on. Front-loading a hint so its visible prefix is the useful part is therefore an
#     AUTHORING rule, carried in the reference doc, and not an assertion. The residual
#     is named rather than closed: a hint whose SET is right and whose ORDER has rotted
#     passes this group.
#
#     H1/H2/H3 are scoped by the ROLE record the charter already emits, never by a
#     filename test. A CREATE-role file's "verb" is a branch label rather than a typed
#     token, so verb-enumeration rules do not apply to it and the discriminator is the
#     repo's own declaration rather than one invented here.
#
#     H4 and H5 have NO SKIP PATH. An absent reference doc is an A0-class FAIL, not a
#     vacuous pass: GUARD_EXPECTED_SKIPS is empty by design, and declaring this group as
#     an expected skip would convert a red into a silent pass over an unshipped surface.
#
#   LS  a verb that declares a listing names the call that takes it (group LS)
#     LS0 population, region coverage, and each matcher's sensitivity + specificity arms
#     LS1 a store listing declared with no call named, or beside "takes no Bash(ls:*)"
#     LS2 a traveller file read on every trip with no per-trip directory call named
#     LS3 a directory's entry names read with no listing call named
#
#   NR  every verb not read-only says what a non-interactive run does (group NR)
#     NR0 population, region coverage, and the matchers' arms
#     NR1 a declared-intent verb with neither the rule's citation nor its own statement
#     NR2 a command file not stating the rule once, or the files in two renderings
#
#   OF  a refusal to be shown on the group's page stands where an entry is built and read
#                                                                          (group OF)
#     OF0 the enrichment prompt, the ideation prompt and the /trip-record file read
#     OF1 the refusal rule absent from, or misplaced in, enrichment's entry-building rules
#     OF2 the ideation prompt counting a leaning from an entry marked [OFF-PAGE]
#     OF3 profile's read declaration not naming the reconciler it runs on a narrowing
#     OF4 the controls: each arm red on a copy carrying its defect, for its own reason
#     OF5 profile not stating that a field line the file lacks is added under the form section
#         Field Scope names, for `group-page` the traveller form's About you
#     OF6 OF5's controls: each defect red on a copy, and a re-wrapped copy left green
#
#   SV  what trip setup declares, says and writes about a saved person   (group SV)
#     SV0 the command file, its saved-people procedure and the traveller form read
#     SV1 § Create not declaring the procedure, or a record read past its title line, or
#         § Resume declaring a store
#     SV2 a row of the match table that is not what the rule gives, or a named miss absent
#     SV3 the question with nobody saved changed, the approval without its fields or choices, or
#         a limit on the group's own list no longer standing in its words
#     SV4 the command the procedure prints, in bash and in zsh where it is there, making a file
#         other than the form with its two changes, changing a file already there or either
#         store, taking a malformed id, saying `made` of a file with no link, or breaking on a
#         path; or leaving a file the artifact validator refuses
#     SV5 a record form with text below its title inside the lines setup reads together
#     SV6 the controls: each arm red on a copy carrying its defect, for its own reason
#
#   NT  a new trip starts from what somebody said, and nothing lands in another trip (group NT)
#     NT0 the charter, the front door, the contract, the command files, setup's files, the agent
#         that ranks places, the record and the forms read
#     NT1 the sentence that nothing has to be said again absent from a place, or reworded there
#     NT2 setup's log line and /trip's look for it disagreeing, the look finding another line, or
#         a verb that makes a first plan not declaring it
#     NT3 no way in for a fact with no place of its own, in one of the places that give it
#     NT4 a line setup fills in that no form has, or a form filled in that way held back or refused
#     NT5 a question setup's files put that is not on the closed list, or is one that can wait; a
#         file of the three that gives no question; a row of the list not whole, or its limit or its
#         rule for an unanswered question gone. LIMIT: a question is read by its question mark, so
#         an order to ask that has none, like "Ask for the budget too.", is not seen
#     NT6 a command handed over for a new trip that reaches another trip or none, or names none, or
#         a changed file in another trip
#     NT7 the controls: each arm red on a copy carrying its defect, for its own reason
#     NT8 a sentence gone that settles where a thing goes, what may be asked or which trip is meant,
#         the last message's parts out of their order, or a value nobody gave in a command it shows
#
#   TD a verb declaring the roster block as a read disposes of the count in it
#                                                                          (group TD)
#     TD0 population, region coverage, and BOTH matchers' sensitivity + specificity arms
#     TD1 a verb declares `## Group` in its own read line and never says what it does
#         with `- **Total travelers:**`. Graded OUTSIDE the read declaration, because
#         naming a field among a cited read's purposes is not discharging it — which is
#         the defect that paid for the group. It grades that the question is ANSWERED,
#         never which answer is taken.
#   J   every file an agent writes is named in its agent-roster row         (group J)
#     J0 the join cannot be measured — the roster header, a roster row, the § 1.1 class
#        table, its declared count or a prompt's writer id is absent, ambiguous or unread
#     J1 a file an agent writes — as § 1.1's W column assigns it, or as the agent's own
#        prompt declares it in a frontmatter block or an Output heading — is not named in
#        that agent's roster row
#     J2 a roster row joins to a writer id that no § 1.1 W cell names
#     J3 /trip research's agent key: the set derived from § 1.1 differs from the pin, a
#        researched class joins no row other than the declared residual, an admitted row's
#        Agent cell is not its writer id, or § research's text stops stating the derivation
#   G   controls: must-NOT-fire arms first, the two live differential arms, one must-fire
#       arm per emittable id, the grammar control, the derivation mutation pair, and GZV —
#       the ZERO-VERB world, which exercises the collapse argument above and is the only
#       arm reaching V0's zero-rows clause
#   Y   the assertion inventory, machine-checked against this file
#   Z   non-mutation, asserted by comparing tree state across the run
#
# ── TWO LOAD-BEARING MATCHER RULES, AND THE ARM THAT KEEPS EACH HONEST ───────────
#
# 1. THE REQUIREMENT TABLE IS ANCHORED ON ITS OWN HEADER ROW, NOT ON A FENCE.
#    The canonical contract-header block in CLAUDE.md renders its fourth field as an
#    angle-bracket placeholder that contains no pipe, and the charter derives verb-table
#    typography from a different rendered example. The consumers render the requirement
#    table OUTSIDE the contract-header fence. A locator keyed on that fence's info string
#    therefore returns a SILENT PLAUSIBLE ZERO — the worst available failure, because the
#    declared population goes empty and every direction of K becomes vacuously true.
#    This guard locates the table by its own header row, matched STRUCTURALLY on the five
#    column names the contract's G7 fixes, so a re-rendering of the row's spacing does not
#    unhook the locator. Arm G-D1 runs the fence-scoped locator over the LIVE tree
#    alongside and requires it to be strictly poorer; if the two ever converge the arm
#    reports NO LONGER DIFFERENTIAL rather than passing.
#
# 2. THE `**Reads:**` DISCRIMINATOR IS MATCHED AT COLUMN 0.
#    One command file renders `**Reads:**` template EXEMPLARS as four-space-indented
#    lines inside a NON-VERB section — an indented code block, so a backtick-fence mask
#    does not see them. A matcher that trims leading whitespace before testing counts
#    those exemplars and fires a FALSE implemented-but-undeclared finding on committed
#    state. One line of implementation decides whether this check is red. Arm G-D2 runs
#    the trim-first matcher over the LIVE tree alongside and requires it to over-count;
#    if that differential ever falls to zero the arm reports NO LONGER DIFFERENTIAL
#    rather than passing. Fence depth is required as well as column 0: the two catch
#    different renderings and neither subsumes the other.
#
# Both arms are drawn from the UNFILTERED live population, because a control drawn from
# the same filtered set the check reads cannot detect the filter.
#
# ── WHERE FENCE DEPTH APPLIES, AND WHERE IT INVERTS ──────────────────────────────
# A HEADING and a read DECLARATION are counted only at fence depth 0: inside a fence they
# are examples. An INVOCATION is the inverse — it is recognised INSIDE a fence, because a
# fenced command line is a rendering that separates use from mention on this surface. A
# fenced block that renders a literal script invocation inside a command file is therefore
# reported as an invocation, and that is deliberate: an "example" that spells a forbidden
# invocation in a command body is exactly what this limb exists to catch, and no reading
# of the bytes tells it apart from the real thing.
#
# ONE RENDERING AT FENCE DEPTH 0 IS USE AS WELL: a line that is, whole, a single code span.
# That is the evidence-entry rendering this surface runs as a tool call — the evidence
# entries a command file carries are written that way — so it is read like a fenced line.
# A code span with text around it stays a mention. Arms GF3e and GF7s plant the whole-line form and require
# a finding; the conforming world's prose mentions sit beside them and must stay silent.
#
# ── COVERAGE BOUNDARY ────────────────────────────────────────────────────────────
# What a green here does and does NOT prove.
#
# IN SCOPE — the DECLARATION surface. Every group runs on every invocation, needs no
# network, no Node and no gh, and its verdict is real.
#
# OUT OF SCOPE — RUNTIME PRIVILEGE. This suite asserts that the files DECLARE what
# ADR-007 requires. It does not assert that a declaration is enforced at runtime, and a
# green here is not a privilege guarantee. What a `disallowed-tools` line does is SETTLED:
# ADR-007 § 1's 2026-09-11 amendment arbitrated it against the published contract — the
# named tools leave the pool for the turn that invoked the file and return at the next
# message, and a restriction that has to outlive the turn is a permission-settings deny
# rule. This guard does not restate that account as an assertion and needs no position on
# it: every assertion below is about what a file DECLARES and none is about what a
# declaration enforces, so each holds whatever the runtime does. Whether anything in this
# repository READS such a line is not claimed here in either direction — this guard does
# not scan for a reader, so it has no evidence to offer and offers none.
#
# OUT OF SCOPE — PROSE-RENDERED INVOCATIONS. Where a command file renders an invocation
# as prose across a hard wrap, with a forbidden flag named inside a NEGATING sentence in
# the same paragraph, no per-line, per-paragraph or whole-section literal scan separates
# use from mention. The flag and arm limbs reach the FENCED rendering and the whole-line
# code span, and nothing else. A fenced invocation continued by a trailing backslash is
# read as one logical line; any other multi-line rendering — a here-document, a line broken
# without a backslash — is not. That is a declared uncovered region, not an omission, and
# this guard prints the count of invocations it attributed so a reader can see what it did
# and did not reach.
#
# OUT OF SCOPE — SETTINGS OF THE OVERRIDE THAT NEED EVALUATION. F4 reads the override set by
# an assignment or an append, a default-assigning expansion, printf -v or an export, each on
# one physical line, and reads as a setting, fail-closed, a comparison in which the bare name,
# unquoted and unbraced, is followed by `=`, `==` or `=~`; a comparison that quotes or braces
# the name, or uses `!=` or `-eq`, is not read, and is not a setting. It does
# not read `read`, `mapfile`, a name built by eval or declare -n indirection, nor a setting
# whose name is on a continuation line (`export \` then the name): each needs evaluation, not
# a pattern, and the join opens only on a line naming the publish script.
#
# OUT OF SCOPE — A SESSION'S OWN READ OF A PASSPHRASE HOME. F7 grades CONSTRUCTS: a fenced
# line, or a whole-line code span, that directs a command at `.passphrase` or at
# STATICRYPT_PASSWORD. It does not grade a session's Read-tool read of that path, which is
# a tool some verbs grant and a standing rule bounds; nothing in a command file's text
# separates that read from any other.
#
# OUT OF SCOPE — A PASSPHRASE HOME NOT SPELLED LITERALLY. F7 reads only a construct whose
# text spells `.passphrase` or STATICRYPT_PASSWORD. A construct that spells neither is not
# read: a variable holding the name, a glob, a partial or concatenated name, indirect
# expansion, or an environment dump (env, printenv, declare -p, set) that reaches the value
# without naming it. Deciding those needs glob expansion or shell evaluation, which a line
# reader does not do.
#
# OUT OF SCOPE — PER-VERB ARM BINDING. That verb A does not invoke verb B's granted arm
# is a rule a file follows, not a property this guard can derive: of the surfaces this
# guard reads — the charter, the command files, ADR-007 and the publish script — none
# carries a per-verb arm source, and this guard looks for one nowhere else. Declared as a
# residual rather than checked by something that pretends to.
#
# ── THE VACUITY DOORS, AND THE THIRD ONE ─────────────────────────────────────────
# GUARD_STRICT_SKIPS closes the door where a GROUP vanishes. This suite reads the repo,
# so it has doors that mechanism does not watch: a POPULATION vanishing. Group A closes
# three — the Step-1 slice, the command directory, and the COVERAGE-UNIT enumeration that
# K quantifies over — and its verdict is FAIL, never SKIP: a missing input IS the failure,
# not the absence of evidence about one. GUARD_EXPECTED_SKIPS is correctly EMPTY: this
# suite has no dependency-gated group, so every skip fails the run.
#
# There is exactly one SKIP call site, and it is B5's zero-dotted-cell branch. That is a
# POPULATION vacuity, not a dependency gate, so it is correctly UNDECLARED and correctly
# fails a strict run: an unexercised widening obligation is a gap, not a legitimate skip.
# It is also what makes the strict-skip contract live — the helper was defined and reached
# by nothing, so the whole mechanism graded a call set that was empty.
#
# NO FROZEN DENOMINATOR. No count in this file is asserted against a literal. Every
# population is derived when it is graded and printed with its derivation rule. Three of
# the enumerations this guard HOLDS rather than derives — the publish invocation forms
# (sentinel E3), the dispatch arms (E6), and the declared read-only key set (R2) — each
# carry a live membership-delta sentinel that diffs them AS A SET, because a count holds
# while membership churns. THOSE THREE, AND NOT A CENSUS OF WHAT IS HELD: this guard also
# holds ALLOWED_SUBS, REASON_ENUM and REQ_COLS, and each of those is graded in ONE
# direction only — a live value must be a member of the held set, while a held value that
# has gone dead on the live surface is not detected. That is a stated residual, not
# coverage.
#
# ── THIS SUITE'S LOCALE POSTURE ──────────────────────────────────────────────────
# Three separate things, stated apart because each is a different kind of claim.
# THE PIN POSTURE, as this file has it. Nothing is exported at the top. LC_ALL=C is set only on
# the calls that need byte semantics, the awk program in group W and the sort that fixes the
# command order, and the locale arms set each member's locale inside the subshell that reads under
# it.
# Every other line reads the caller's locale.
# WHAT IS ASSERTED, on every run. The edge trims read no locale. trim and group J's rj_trimv
# strip one fixed set, ASCII whitespace and U+00A0; the readers of a verb's frontmatter strip
# ASCII whitespace alone, through fm_trim, so a frontmatter edge carrying U+00A0 is kept and
# reported; and the carrier's two flag readers take trim's set, so a flag key led by U+00A0 is
# read as the key. Arms GQL, GJU and GQF read Grant cells, a roster header cell, and a verb's
# frontmatter flag and publish-script denial lines, each edged by U+00A0 and by U+3000, and GQF a
# carrier flag key led by U+00A0, under C and under a UTF-8 locale the host lists, and fail the
# run if the host lists none. That is the whole of the asserted surface.
# WHAT WAS MEASURED, AND IS NOT ASSERTED. Every other match this file makes with a POSIX character
# class or a bracket range — in a regular expression, a case pattern, a parameter expansion, or a
# tr, grep or sed call — and every awk program and sort not pinned above reads the caller's
# locale: collapse() and lower(), the delimiter-row test, group J's class-row match and the grant
# reader's frontmatter-key test among them. The suite's verdict set was measured identical under
# LC_ALL=C and under a UTF-8 locale when this record was written. No arm compares verdict sets, so
# a locale dependence added there would not turn this suite red.
# test-corpus-hygiene.sh and test-adr-conformance.sh take the opposite posture and export
# LC_ALL=C at their top. test-artifact-schema.sh is unpinned, and its group LC asserts that
# va_type_ok's slug predicate and ca_delta's range parse answer the same under C and under a UTF-8
# locale the host lists, the ca_delta half skipping on an awk that answers the same in every
# locale; the rest of that suite reads the caller's locale. None of them borrows a locale from
# another; CONTRIBUTING.md lists every suite's posture side by side.
#
# NOTE: publish-trip-site.sh is deliberately NOT sourced. This suite needs zero functions
# from it, and sourcing a security-critical script to parse a markdown table would create
# shared fate — a syntax error there would make the TAXONOMY invariant unverifiable for a
# reason with nothing to do with taxonomy.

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
SELF="${BASH_SOURCE[0]}"
set +e

pass=0; fail=0; skip=0; SKIPPED=""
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
# subject S, removing S must flip X specifically. Group Q's three verdicts are the first
# assertions this suite registers — see the registration block at the end of group MD, which
# also says why the pre-existing declared residual stays unregistered until it is remediated.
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


WORK="$(mktemp -d)"
SURF_LOG="$WORK/.surfaced"; ARM_LOG="$WORK/.armed"
: > "$SURF_LOG"; : > "$ARM_LOG"

BT='`'
EMDASH='—'
Q="$(printf '\047')"

# ── Held enumerations. Each is DECLARED, not derived, and each carries a live sentinel.
# The reason vocabulary, closed at five values, shared by CLAUDE.md Step-1 and ADR-007 §4.
# An ARRAY compared literally, never a regex: one value carries a non-ASCII section sign
# AND an internal space, and another opens with '#'. Reason lists are split on the literal
# ' + ' separator and NEVER by shell word-splitting.
REASON_ENUM=( 'ADR-007 §2' '#330-disclosure' 'repo-creation' 'argv-secret' 'lightest-weight-action' )

# The invocation forms of scripts/publish-trip-site.sh. Held deliberately: reading them
# from the §4 table would assert a table against itself, and re-deriving flag combinations
# from bash source is a parser project. The sentinel below keeps the holding honest.
EXPECTED_FORMS=(
  'list' 'update' 'unpublish --disable-pages-only'
  'publish' 'publish --opaque' 'publish --plaintext' 'publish --plaintext --opaque'
  'rotate' 'rotate --passphrase' 'unpublish' 'confirm'
  'preview' 'preview --remove' 'erasure-prepare' 'erasure-finish'
)

# main()'s dispatch arms, excluding the '*)' catch-all. Diffed as a SET in both
# directions: an arm added AND an arm removed is a membership change a count would miss.
EXPECTED_ARMS=( 'publish' 'update' 'confirm' 'rotate' 'preview' 'erasure-prepare' 'erasure-finish' 'list|status' 'unpublish' '-h|--help|help|""' )

# Subcommand tokens a delivered command file may invoke.
ALLOWED_SUBS=( 'list' 'status' 'update' 'unpublish' 'preview' 'erasure-prepare' 'erasure-finish' )

# The DECLARED read-only key set, and the verb set of its command as adjudicated when the
# set was last decided. This guard derives no live predicate for "reads and does not
# write" from the surfaces it reads: the read declaration is a total body-line convention
# while the write one is not, so the set cannot yet be derived here. It is therefore
# declared, and sentinel R2 makes it DETECTED-stale rather than silently stale. Its
# LIVE non-vacuity is a separate question, reported on the R1 line rather than assumed
# here — see the vacuity branches there. What re-arms it is a `**Writes:**`
# body-line contract mirroring the read one; at that point the set becomes derived and
# this holding is deleted rather than maintained.
#
# The LITERAL reading of "carries no write instruction" is NOT asserted. One read-only
# region NAMES both output paths it must not write, inside an explicit negation. A
# path-mention test red-lights that section, which is the exact defect the use-not-mention
# rule exists to prevent. The path test is declined rather than weakened into one that
# passes.
# `schema` is in the ADJUDICATED set and deliberately NOT in READONLY_KEYS. R2 is a
# set-difference sentinel in both directions, so a live verb missing from the adjudicated
# set turns this suite red — that membership is mandatory. R1's predicate is a different
# one, and it is the reason the key is withheld: R1 asserts that a declared read-only
# region carries NO EXECUTABLE INSTRUCTION, and the `schema` region carries a fenced
# invocation by design. That the invocation is of a different script — so R1's INV records,
# which are publish-script-only, cannot currently see it — is an argument AGAINST the
# declaration rather than for it. A declaration the guard happens to be unable to falsify
# is still a false declaration, and it would turn red for the right reason at the wrong
# time the moment a later slice widened INV to every script. The verb writes nothing; it
# does not follow that it executes nothing.
READONLY_KEYS=( '/trip:status' '/trip:check' )
READONLY_OF_COMMAND='/trip'
READONLY_ADJUDICATED=( 'status' 'plan' 'replan' 'reorder' 'research' 'check' 'ideas' 'site' 'schema' )

SCRIPT_REL='scripts/publish-trip-site.sh'

# ── The engine root, held as ONE literal, spelled once.
#
# Under the installable layout a verb file sits at <engine-root>/skills/<verb>/SKILL.md, so the
# engine root is the skill directory's grandparent and every engine path a verb hands to a tool
# is this token followed by the repository-relative path. The harness substitutes the variable
# before the permission check and also inside the prose body, so what a grant pattern and a
# fenced invocation carry is the same string after substitution — which is exactly why ONE
# spelling is asserted rather than assumed. A permission pattern is matched as a string: a
# second spelling of the same directory is a second string, and a rooted permit beside a bare
# prohibition is an escalation no existing check could see. Group P asserts the uniformity.
#
# It is deliberately NOT registered in NEEDLES below. That registry asserts norm(needle) ==
# needle because its needles are matched against a whitespace-COLLAPSED haystack; this token is
# only ever compared against a TRIMMED line, so the property the registry buys does not apply
# to it and registering it would assert something that is not the reason it is safe.
ENGINE_ROOT_TOK='${CLAUDE_SKILL_DIR}/../../'

# ── The command reference, and the two markers that delimit its DERIVED region.
# The document is hand-written prose around one region this guard recomputes from the
# live requirement tables and compares. The markers are held as literals here and
# registered as needles below, so a rendering that would not survive the normalisation
# applied to the haystack is a build error rather than a silent non-match; group H
# additionally asserts each is UNIQUE in the document, because a duplicated opener would
# make "the region" ambiguous and a partial match would grade the wrong bytes.
DOC_REL='reference/command-reference.md'
# ── The trip-resolution contract's home, and the heading its consumer table sits under.
# Named once, here: the consumer harvest, its fixture builder and group T read the table
# through these two names and from nowhere else, so relocating the contract is one edit to
# CONTRACT_REL and the harvest follows it rather than reading an empty table where it was.
CONTRACT_REL='reference/trip-resolution.md'
CONTRACT_HEADING='### Resolving a trip'
DOC_MARK_OPEN='<!-- command-surface: derived — regenerate by running scripts/test-command-taxonomy.sh -->'
DOC_MARK_CLOSE='<!-- /command-surface -->'

# ── The needle registry. Every literal this parser holds is asserted to round-trip its
# own normalisation — norm(needle) == needle — before it is used. A needle that fails and
# is not registered UNTRIMMED is a build error, not a runtime one, because a needle that
# does not survive the normalisation applied to the haystack cannot match what it names.
# The HAYSTACK is whitespace-collapsed where a scan needs it; the NEEDLE never is.
NEEDLES=( '### Step 1:' '### Step 2:' '**Reads:**' 'trip-contract-header'
          'population-role:' 'main()' 'allowed-tools:' 'disallowed-tools:'
          'argument-hint:' 'description:'
          "$DOC_MARK_OPEN" "$DOC_MARK_CLOSE" )
NEEDLES_UNTRIMMED=( 'EXCLUDED: ' '## ' '### 4. ' )

# ── The five column names of the requirement table, fixed by the contract's G7. These are
# NAMES, not a rendering: the anchor matches them trimmed, backtick-stripped and
# case-folded, so a re-spacing of the header row does not unhook the locator.
REQ_COLS=( verb lifecycle mode destination depth )

# ─────────────────────────────────────────────────────────────────────────────────
# Small helpers
# ─────────────────────────────────────────────────────────────────────────────────
# trimv <var> <s> [ascii] — <s> with its leading and trailing whitespace removed, nothing else,
# written into <var>, and THE SAME WAY UNDER EVERY LOCALE. It is the one definition of the edge
# set: trim prints what it writes, group J's rj_trimv delegates to it, and fm_trim calls it with
# `ascii`. It writes a variable rather than printing, so a reader that walks thousands of lines
# calls it with no fork. Its locals carry the _tv_ prefix because printf -v writes the nearest
# variable of the name it is given, and a caller passing one of this function's own names would
# be handed nothing back.
#
# The set is fixed: the six ASCII characters the POSIX locale's space class holds (space, tab,
# newline, vertical tab, form feed, carriage return), plus U+00A0, the no-break space, unless the
# third argument is `ascii`. It is written out rather than taken from [[:space:]], because that
# class's members depend on the locale. Under C a no-break space is two ordinary bytes; a UTF-8
# locale may count it, and other Unicode spaces, as whitespace. A Grant cell whose code span was
# followed by U+00A0 therefore paired with its allowed-tools entry under one locale and was named
# by Q1 and Q2 under another. U+00A0 is removed as a literal byte string, never as a bracket
# member, so a byte-wise reading and a character-wise one remove the same two bytes: the ENGINE
# PARITY rule group W's awk program follows. Every other non-ASCII space is kept under every
# locale, so an edge carrying one is reported everywhere rather than paired somewhere. Nothing
# inside the string is touched.
#
# TWO POLICIES OVER ONE SET, SPLIT BY WHAT DECIDES AN EDGE BYTE'S MEANING. A markdown cell, a
# heading and a line of prose are read by a person, so their readers take the set with U+00A0,
# through trim and rj_trimv: a cell that differs from its grant only by an invisible edge byte
# reads as naming that grant, and U+00A0 is the space an editor or a paste leaves at a cell's edge
# unseen. A skill file's frontmatter, a verb's or the carrier's, is read by the runtime's YAML
# parser, so a verb's readers take the ASCII set alone, through fm_trim: a YAML parser keeps
# U+00A0 as part of the value or key it edges, so a `disable-model-invocation: true` line carrying
# one may set nothing. There U+00A0 is kept and reported under every locale, as
# publish-trip-site.sh's _approval_line_parse refuses it in its own grammar. The carrier's two
# flag readers are the exception, by the flag's polarity rather than its parser: on a verb the
# flag protects, so reading an edged one as absent is the safe reading, while on the carrier its
# presence is the defect L2 reports, so those two take trim's set and read a key led by U+00A0 as
# the key, which reports it whichever way the runtime reads that key. Neither policy reads the
# locale. Arms GQL, GJU and GQF read Grant cells, a roster header cell, and a verb's frontmatter
# flag and publish-script denial lines, each edged by U+00A0 and by U+3000, and GQF a carrier flag
# key led by U+00A0, under C and under a UTF-8 locale the host lists, on every run.
#
# SCOPE: the guarantee is the edge trims' alone. Every other match this file makes with a POSIX
# character class or a bracket range — in a regular expression, a case pattern, a parameter
# expansion, or a tr, grep or sed call — and every awk program and sort not pinned to LC_ALL=C
# still reads the caller's locale: collapse() and lower(), the delimiter-row test, group J's
# class-row match and the grant reader's frontmatter-key test among them.
trimv() {
  local _tv_s="$2" _tv_p _tv_ws=$' \t\n\v\f\r' _tv_nb=$'\302\240'
  if [ "${3:-}" = 'ascii' ]; then _tv_nb=''; fi
  while :; do
    _tv_p="$_tv_s"
    _tv_s="${_tv_s#"${_tv_s%%[!$_tv_ws]*}"}"; _tv_s="${_tv_s#"$_tv_nb"}"
    _tv_s="${_tv_s%"${_tv_s##*[!$_tv_ws]}"}"; _tv_s="${_tv_s%"$_tv_nb"}"
    [ "$_tv_s" = "$_tv_p" ] && break
  done
  printf -v "$1" '%s' "$_tv_s"
}
# trim <s> — the cell, heading and prose policy, printed. fm_trim <s> — the frontmatter policy,
# printed: ASCII whitespace alone, so an edge carrying U+00A0 survives to be reported.
trim() { local _tr_s; trimv _tr_s "$1"; printf '%s' "$_tr_s"; }
fm_trim() { local _tr_s; trimv _tr_s "$1" ascii; printf '%s' "$_tr_s"; }
collapse() { printf '%s' "$1" | tr -s '[:space:]' ' '; }
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# verb_id <path-to-a-verb-file> — the verb's identity, derived in ONE place.
#
# Under the skill layout the identity is the verb DIRECTORY's name, never the file's: every
# verb file is named SKILL.md, so a file-basename identity resolves all five verbs to the
# single name "SKILL" and every per-verb assertion in this suite silently collapses onto one
# key. That is a PASSING failure — the joins still find a match, they just all find the same
# one — which is why the derivation is a named function with one definition rather than an
# expression repeated at each site. A later slice adding a verb inherits it by calling it.
verb_id() { local d="${1%/*}"; printf '%s' "${d##*/}"; }

# strip_engine_root <trimmed-line> — removes the sanctioned engine-root prefix, and ONLY that
# prefix, spelled character-for-character.
#
# It is called at the TWO sites that decide whether a fenced line is an invocation of the publish
# script — the region-attribution emitter and the classifier — so a rooted invocation is parsed by
# the same code that parses a bare one and keeps reaching F1/F2/F3 over its argv. Patching one site
# and not the other is a silent F6: the classifier would resolve the invocation while the emitter
# produced no record to attribute it to.
#
# The narrowness IS the anti-widening property, and it is what keeps the admission from becoming
# "any variable resolves". Any other prefix — a second spelling of the same directory, a local
# assignment, an alias — survives this function unchanged, fails both the invocation test and the
# prose test, and lands on F5, which this guard treats as a failure rather than a skip. Arm GF5r
# is the must-fire proof of that, and arm GF1r is its converse: a SANCTIONED root still reaches the
# privilege grading, so the admission cannot have been implemented by skipping rooted lines.
strip_engine_root() { local s="$1"; printf '%s' "${s#"$ENGINE_ROOT_TOK"}"; }

# Membership is tested ELEMENT BY ELEMENT against a haystack passed as separate arguments
# — never by joining the population into one string and matching a substring, which fails
# in BOTH directions once a key can carry a space. The call convention is to pass the
# haystack as "${ARR[@]+"${ARR[@]}"}", which is quoted and empty-safe under `set -u`.
# SCOPE: that is a convention this file FOLLOWS, not one it asserts. No assertion in this
# guard reads its own call sites, so a site added with an unquoted word-split haystack
# would not be reported here. Group Y's inventory is the one place that used the
# word-split form; it no longer does.
in_list() { local n="$1"; shift; local e; for e in "$@"; do [ "$e" = "$n" ] && return 0; done; return 1; }

is_sep() { [[ "$1" =~ ^\|[-:[:space:]|]+\|[[:space:]]*$ ]]; }

getcount() { printf '%s\n' "$1" | sed -n "s/^COUNT $2 //p" | awk 'NR == 1'; }
# ── THE HERE-STRING IS LOAD-BEARING, NOT A STYLE CHOICE. Read this before "simplifying"
# it back into a pipeline.
#
# `grep -q` exits the instant it matches, by specification. Feeding it from a pipeline
# whose writer has not finished writing kills that writer with SIGPIPE, and `pipefail`
# — set at the top of this file — then reports the PIPELINE as failed even though the
# match succeeded. The result is a test verdict that depends on process scheduling.
#
# This was measured, not theorised: on an unchanged tree, 10 of 30 consecutive runs of
# this suite went red, on TWO different arms (GR2 x8, GX1b x2). Both are `if <test>;
# then PASS` sites, so the spurious status showed up as a false RED.
#
# Three isolations, because the first two do not explain the sites that actually failed:
#   * plain variable, payload under the pipe capacity  -> 0 of 300. Never fires.
#   * plain variable, payload OVER it                  -> 300 of 300. The transition is
#     exactly 65536 bytes: 0 of 200 at 65535, 189 of 200 at 65536, 100% above. That is
#     the pipe's capacity, and it is the same default on Linux as here.
#   * COMMAND SUBSTITUTION on the left of the pipe, payload only a few hundred bytes
#     -> 35 of 400, intermittent. THIS is the shape that shipped, and the nested
#     subshell is what makes it fire far below the capacity threshold.
# Same three under `set +o pipefail`: 0. Same three in the here-string form: 0.
#
# The polarity of THIS helper is the inverted one, and it is the dangerous half. Its
# callers read `if has_finding …; then FAIL; else PASS`, so a spurious non-zero here
# does not go red — it reports PASS on a state that carries the finding. That direction
# has never been observed and is the reason this is closed at the shape rather than at
# the two arms where it happened to surface. Arm PF1 keeps it closed.
#
# A here-string is a redirection on a SIMPLE COMMAND, not a pipeline, so `pipefail` has
# no second exit status to aggregate and there is no second process to signal. The bytes
# grep reads are identical: bash appends exactly one newline, which is what the
# `printf '%s\n'` it replaced did.
has_finding() { grep -qE "^FINDING ($2) " <<<"$1"; }
# `getcount` keeps its pipeline deliberately. It ENDS in `head`, which also exits early —
# but its exit status is never consulted: it is called inside a command substitution for its
# OUTPUT, so there is no verdict for a spurious status to corrupt. The defect is a pipeline
# whose STATUS is read, not a pipeline.
#
# ── `show` CAPS ITS LIST, AND A CAPPED LIST NOW SAYS SO. This is the count-whose-denominator-
# is-not-the-one-the-sentence-names defect — the family this suite spends its prose on —
# displaced out of prose and into tooling. `show` printed the first SHOW_CAP matches and
# stopped, silently: a world failing with sixteen findings of one id displayed eight, and a
# reader who counted the display got eight. No verdict and no pass/fail count was ever
# affected; what was affected is the EVIDENCE a failing run offers, which is the whole reason
# a reporting group prints findings at all. Measured cost, not hypothetical: one acceptance
# reviewer and one probe each read a capped list as a complete one.
#
# THE RESIDUAL IS COMPUTED FROM THE MATCHED SET, BEFORE THE CAP IS APPLIED, so the total this
# prints is the population's and never the display's — printing `SHOW_CAP + (what head let
# through)` would reproduce the same defect one level down. The cap itself is retained: the
# list is a reader's aid and an unbounded one buries the verdict lines around it.
#
# The `| head` pipeline is gone with it, which is incidental rather than the point: `head` now
# reads a here-string, so there is no writer for it to SIGPIPE and no second status for
# `pipefail` to aggregate — the shape has_finding's note above describes, arrived at here for
# a different reason. `show`'s status was never read either way; it returns 0 explicitly so
# the trailing test cannot become one.
SHOW_CAP=8
show() {
  local matched shown
  matched="$(grep -E "^FINDING ($2) " <<<"$1" | sed 's/^FINDING /       /')"
  [ -n "$matched" ] || return 0
  shown="$(grep -c '' <<<"$matched")"
  head -"$SHOW_CAP" <<<"$matched"
  if [ "$shown" -gt "$SHOW_CAP" ]; then
    printf '       … and %d more — %d finding(s) matched this id, %d shown. The list is capped; the count is not\n' \
      "$(( shown - SHOW_CAP ))" "$shown" "$SHOW_CAP"
  fi
  return 0
}

# Records which ids a reporting group surfaces, so group Y can assert the mapping is
# total. Returns the alternation for has_finding, so a group cannot surface an id without
# registering it — the registration and the test are the same call. It writes to a FILE
# rather than a variable because every call site is a command substitution, and a
# subshell's variable assignment never reaches the parent.
surface() { local a="" i; for i in "$@"; do printf '%s\n' "$i" >> "$SURF_LOG"; a="${a:+$a|}$i"; done; printf '%s' "$a"; }

# Records which ids a control arm exercises.
arm() { printf '%s\n' "$1" >> "$ARM_LOG"; }

# ── The cell grammar, widened with the ALTERNATION form rather than the minimal one.
# A leading '.' is part of an IDENTITY — the verb is selected by exact string equality
# against a token that begins with a dot, so a cell spelling it without the dot would be
# a false row. A leading '--' is a SPELLING VARIANT the key rule normalises away. The two
# can never co-occur, so the grammar must not be able to express both at once: the
# minimal form `(--)?\.?token` admits the junk cell `--.x`, and a control arm shows it.
CMD_RE='trip(-[a-z0-9]+)*'
VERB_RE='(--[a-z0-9]+(-[a-z0-9]+)*|\.?[a-z0-9]+(-[a-z0-9]+)*)'
CELL_RE="^${BT}/${CMD_RE}( ${VERB_RE})?${BT}$"
CELL_RE_MINIMAL="^${BT}/${CMD_RE}( (--)?\.?[a-z0-9]+(-[a-z0-9]+)*)?${BT}$"
CELL_RE_UNWIDENED="^${BT}/${CMD_RE}( (--)?[a-z0-9]+(-[a-z0-9]+)*)?${BT}$"
# N1, unchanged, re-pointed at the COMMAND component. The regex does not widen; its input
# does.
N1_RE="^${CMD_RE}$"

# ── The ambiguity-set cell class. A set is DECLARED by its marker, exactly as an exclusion
# is, never inferred from a parse failure: two code spans in one cell with no marker is a
# hard failure (B6). Members are FULL KEYS matching CELL_RE UNCHANGED — the single-target
# grammar is not widened, so ADR-007 §4's "parses under the same cell grammar" statement and
# E8 are untouched, and arm G-GR asserts both set-shaped cells are still rejected by it.
#
# The separator is the one this corpus already uses for a pure list of code spans in a table
# cell. ' + ' was declined because it already serves CONJUNCTIVE reason lists in this very
# column, and an escaped pipe was declined on a measured ground: charter_check splits rows
# with IFS='|', so a pipe inside a cell changes the field count and the row reads as B1.
AMB_MARK='AMBIGUOUS: '
AMB_SEP=' · '
# Registered as needles here rather than in the array literal above, and the ordering is
# forced rather than stylistic: the registry is declared before these constants exist, and
# naming an unset variable under `set -u` is an error. needle_check runs long after both.
NEEDLES_UNTRIMMED+=( "$AMB_MARK" "$AMB_SEP" )

# ── The DISPOSITION-MEMBER marker. The SAME literal the cell-level classifier routes an
# EXCLUDED cell on, named here so the member-level test and the cell-level test are the
# identical string comparison and cannot disagree about what the token means. One
# vocabulary for one concept in two positions: a new spelling ('NONE: ', '!') would be a
# second name for a disposition this corpus already names, and the member's reason is
# graded against REASON_ENUM rather than against a literal for the same reason — ADR-007
# §4 states the vocabulary is shared across both surfaces, so a sixth value participates
# with no grammar edit and no drift seam.
#
# DELIBERATELY NOT re-registered as a needle: 'EXCLUDED: ' is already a member of
# NEEDLES_UNTRIMMED above, so the normalisation assertion already covers this exact string
# and a second registration would assert the same fact twice under two names.
#
# ACCEPTED COST, named rather than discovered: a rendered cell reads
# 'AMBIGUOUS: EXCLUDED: <reason> · `/verb`', which is two markers in one cell and is
# genuinely awkward to read. The readability is traded for the single vocabulary.
DISP_MARK='EXCLUDED: '
# Reasons are conjoined on a row by ' + ' — independent GROUNDS for one exclusion. As a
# MEMBER the token names WHICH OPTION the reader is picking, and a conjunction of grounds
# is not a distinguishable option, so a member carrying this separator is B8.
DISP_CONJ=' + '

# ── The ENTRY-CLASS marker. A RENDERING, not a third vocabulary: the two tokens are
# uppercase spellings of ADR-007 § 1's own `inference-admitted` and of its declared-intent side,
# and the charter records the class rather than deciding it. What B7 grades is that an ADDRESSED
# row CARRIES one — never that the token equals the derivation over the verb sections.
#
# THAT SECOND CLAIM IS NOW MADE, by C1, and the division of labour between the two is the point:
# B7 grades that a marker is THERE and in the right field, C1 grades that it is RIGHT. Between
# them there is no gap — a row with no marker is B7, a row whose marker contradicts its source is
# C1 — and neither subsumes the other, because a correct marker in the wrong field still fails B7
# and a well-formed marker on the wrong side still fails C1.
#
# It is read from FIELD 3, the Action cell, and the field index is the whole of the test: arm GB7
# plants a correctly-spelled marker in the EXAMPLE cell of an ungraded row, so a row-wide scan
# passes that arm and a field-indexed one fails it. Registered UNTRIMMED for the same reason the
# exclusion marker is — each prefix ends in a space and cannot round-trip its own normalisation.
GRADE_ADMIT='**INFERENCE-ADMITTED**'
GRADE_RETAIN='**DECLARED-INTENT**'
GRADE_SEP=" ${EMDASH} "
NEEDLES_UNTRIMMED+=( "${GRADE_ADMIT}${GRADE_SEP}" "${GRADE_RETAIN}${GRADE_SEP}" )

# ── THE THREE NEGATIVES — the SOURCE side of the join group C performs.
#
# ADR-007 § 1's rule is fail-closed and is quoted here as it is written: all three declared
# admits the arm; anything else, INCLUDING an arm that declares none of them, retains declared
# intent. A property nobody has declared is not one this rule may assume, so the third limb is
# STRICT — it must be declared — and is never read as absent-unless-contradicted.
#
# THE THIRD LIMB IS AN EFFECT PREDICATE, NOT A RUNS-NO-SCRIPT ONE, and that distinction decides
# the admitted set rather than decorating it. § 1 states it as "performs no act whose effect
# lands outside the trip's own files". Measured over the live blocks both ways: the effect
# formulation admits FIVE arms, the runs-no-script reading admits ONE. A guard built on the
# narrow reading would grade a corpus that declares its negatives in the record's own words and
# call four of them undeclared.
#
# ONLY THE EFFECT FORMULATIONS ARE CARRIED. "Runs no script", "invokes no script" and "reaches no
# network" are each narrower than the effect predicate, so a block saying only one of them has not
# declared the third negative, and under a fail-closed rule an undeclared negative retains the arm.
# The recogniser carried them once, and that was the superseded reading living on in the code
# after the prose above had retired it: a block declaring writes-nothing and dispatches-no-agent
# beside "runs no script", with no effect clause at all, was ADMITTED. C0's no-effect arm is that
# block, and it must derive the first two limbs and not the third.
#
# The alternation is a RECOGNISER for declarations the corpus actually writes, and it is a lower
# bound by construction: a negative spelled some other way reads as undeclared and RETAINS the
# arm, which is the safe direction under a fail-closed rule. C0 prints all three component counts
# so a reader re-derives the admitted set without trusting this recogniser.
#
# TOKEN-BOUNDED, both edges, and the leading edge is the one that matters: without it the
# writes-nothing limb reads a longer word ending in its first word — "overwrites nothing" — as
# the negative, which is the unsafe direction, because it would ADMIT. C0's specificity arm
# carries exactly that near-miss. The boundary is a non-letter or the end of the text; neg_norm
# has already lowercased what it tests, so no capital can stand in for a letter here.
NEG_W_RE='(^|[^a-z])writes? (nothing|no byte|no line)([^a-z]|$)'
NEG_D_RE='(^|[^a-z])dispatch(es)? no agent([^a-z]|$)'
NEG_O_RE='(^|[^a-z])(performs no act whose effect lands outside|acts? nowhere outside|no effect (that lands )?outside)([^a-z]|$)'

# ── The CONFIRM DECLARATION — the arm-scoped limb of C2's obligation, and a DECLARATION rather
# than a mention. The gate is declared inside the arm's own read-declaration block, by the form
# below, and that block is the only place this limb reads: the same block, bounded the same way,
# that C0 reads the three negatives from.
#
# WHY THE LIMB NO LONGER SCANS THE REGION. It used to match the bare phrase anywhere in an arm's
# region, and a region can MENTION the confirmation without standing behind it — two live arms
# say in terms that their path returns BEFORE the typed confirmation, and both were counted as
# gated. A count that cannot tell a use from a mention is the failure this suite exists to
# refuse, so the limb now reads a declaration and nothing else. Two properties, each armed by
# GC3b: SCOPE — a gate-shaped sentence outside the block is not a declaration; and SHAPE — a
# sentence inside the block that names the confirmation without standing the arm behind it
# ("returns before the typed confirmation") is not one either.
#
# It is deliberately a CLOSED LIST of declared forms rather than a loose match on the word
# "confirm": that word appears on more than sixty lines across these files, nearly all of them
# describing a read taken to confirm a file exists. Token-bounded on both edges, matched over the
# block after neg_norm. C3 reports what the limb actually carries, so its emptiness is a
# measurement rather than a hidden default. Residual, stated: a block that NEGATES a form
# ("nothing here stands behind…") matches it — the same limit every phrase recogniser in this
# group has, and the reason the forms live in the one block that exists to declare.
#
# WHY THE CLASS IS FOUR SHAPES AND NOT ONE. It credited the typed confirmation alone, and over all
# 37 arms exactly one arm declares one — while others carry a confirmation of a different shape on
# their own path. The class was widened by operator decision to the shapes the corpus names, on the
# ground that the per-limb report is evidence for this release's central criterion and evidence
# describing a confirmed arm as unconfirmed is wrong in the direction that matters. ALL FOUR names
# below are the CORPUS'S OWN: the standing confirm rule each verb file states names an echoed
# outgoing-to-incoming pair, a preview over a source's own answered set, a typed identifier and a
# display name beside a member count — those four and no other — and C5 grades that rule's
# presence in all five files. So the class is read off the rule rather than invented here. TWO
# departures from the rule's wording are deliberate and are stated rather than left to be found:
# the typed shape keeps the spelling the limb already shipped ("a typed confirmation" rather than
# the rule's "a typed identifier"), because changing it would rewrite a live declaration for no
# verdict; and the preview shape drops the rule's possessive ("a preview over the answered set"),
# because an apostrophe inside this single-quoted pattern buys a quoting seam for no
# discrimination.
#
# WHY IT IS NOT FIVE, AND THE TWO GATED ARMS IT DOES NOT CREDIT. A fifth shape, "a gated branch",
# was credited and then dropped by operator decision: it is not one of the rule's four, and the one
# declaration it matched stands only part of its arm behind the gate, which a count stated as a
# lower bound on gated arms cannot credit. So two arms that DO gate are not credited — one of them
# never was — and both are named here so the residual is read rather than rediscovered. `link`
# declares a gate on two of its paths — the repoint, and a non-empty survey — and where the survey
# is empty it writes with no confirmation at all; its declaration is accurate and stays in its own
# block, and it is simply not a whole-arm gate. `group-expand` gates before its first write on
# every path, with one confirmation over its consolidated member preview, but that is not a shape
# the rule enumerates and its own block declares none. While their file carries the typed-only
# posture, C2 is satisfied for both by that limb and C3 counts both there; widening the class to
# reach either is a separate ruling, not an edit to this list. Residual, stated: the recogniser
# reads WHICH shape a declaration names, never HOW MUCH of its arm stands behind it, so a
# declaration placing only some of an arm's paths behind one of these four would still be
# counted. None of the four live declarations does — each stands its arm's whole act behind its
# gate — and that, not the recogniser, is what keeps C3's lower bound true.
#
# THE LIST IS THE RECOGNISER'S ONLY SOURCE. The pattern is BUILT from the array below rather than
# spelled beside it, so the class a reader can enumerate and the class the limb matches cannot
# disagree. GC3c walks the same array and requires every member to be admitted behind the stem;
# GC3d requires none of them to be admitted WITHOUT it, which is the declaration-versus-mention
# boundary re-armed once per shape rather than once for the list.
CONFIRM_SHAPES=( 'a typed confirmation'
                 'an echoed outgoing-to-incoming pair'
                 'a preview over the answered set'
                 'a display name beside a member count' )
confirm_alt() { local a='' s; for s in "${CONFIRM_SHAPES[@]}"; do [ -n "$a" ] && a="$a|"; a="$a$s"; done; printf '%s' "$a"; }
CONFIRM_DECL_RE='(^|[^a-z])stands? behind ('"$(confirm_alt)"')([^a-z]|$)'

# ── The STANDING CONFIRM RULE's LOCATOR — C5 reads, and never holds, the rule itself.
#
# Every verb file states the rule once, in its own standing-bounds section and in that file's own
# form, and its lead is a bold sentence. This literal is the rule's SUBJECT CLAUSE only — what the
# rule governs — and it is used for one thing: finding where the bold statement opens. What the
# rule REQUIRES is read from each file, up to the bold statement's close, and C5 compares the files
# with each other. So a file that states the rule differently is a finding, a file that omits it is
# a finding, and an edit that changes the rule in every file at once is not — the guard holds no
# copy of the requirement to fall out of date. A file that rewords the subject clause itself reads
# here as omitting the rule, loudly, and this is the one line to change when that is deliberate.
CONFIRM_RULE_LOCATOR='An act on a verb the operator did not type'
NEEDLES+=( "$CONFIRM_RULE_LOCATOR" )

# neg_norm <text> — the normalisation both the block scan and its control arms apply.
# Emphasis markers, code-span backticks and underscores are stripped and whitespace is collapsed
# BEFORE matching, because the corpus carries inline emphasis inside these sentences: a declaration
# rendered "**writes nothing**" and one rendered "writes nothing" are the same declaration.
neg_norm() { local s="$1"; s="${s//\*/}"; s="${s//$BT/}"; s="${s//_/}"; lower "$(collapse "$s")"; }

# Is this row the requirement table's own header row? Structural, on the five column
# names — never on a fence, and never on one byte rendering of the row.
is_req_header() {
  local row="$1" i got
  local -a F=()
  # A pure-glob fast path. It is a cheap pre-filter, never the test: a header row must
  # name the first column, so a row that cannot contain it is rejected without forking.
  case "$row" in *[vV][eE][rR][bB]*) ;; *) return 1 ;; esac
  IFS='|' read -r -a F <<< "$row"
  [ "${#F[@]}" -eq 6 ] || return 1
  for i in 1 2 3 4 5; do
    got="$(trim "${F[$i]}")"; got="${got//$BT/}"; got="$(lower "$got")"
    [ "$got" = "${REQ_COLS[$((i-1))]}" ] || return 1
  done
  return 0
}

# ─────────────────────────────────────────────────────────────────────────────────
# needle_check — norm(needle) == needle for every needle this parser holds, and the
# registered exceptions matched as untrimmed prefixes. Three consecutive stages of this
# milestone caught real failures on this one assertion, so it runs before any read.
# ─────────────────────────────────────────────────────────────────────────────────
needle_check() {
  local rc=0 n c
  for n in "${NEEDLES[@]}"; do
    c="$(trim "$(collapse "$n")")"
    if [ "$c" != "$n" ]; then
      printf 'FINDING N1 needle does not round-trip its own normalisation and is not registered UNTRIMMED: "%s" -> "%s"\n' "$n" "$c"; rc=1
    fi
  done
  for n in "${NEEDLES_UNTRIMMED[@]}"; do
    c="$(trim "$(collapse "$n")")"
    if [ "$c" = "$n" ]; then
      printf 'FINDING N1 needle is registered UNTRIMMED but round-trips cleanly — the registration is stale: "%s"\n' "$n"; rc=1
    fi
  done
  printf 'COUNT NEEDLES %d\n' "$(( ${#NEEDLES[@]} + ${#NEEDLES_UNTRIMMED[@]} ))"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# parse_command_file <path> <command-name> <role>
#
# The section parser. Emits one record per line and NEVER joins records into a
# space-delimited string: the retired transport joined names with `tr` and tested
# membership against an UNQUOTED haystack, which fails in BOTH directions once a key can
# carry a space — a bare token spuriously MATCHES, and a two-token name never does.
#
# Rules, each with the observation that forces it:
#   1. Fence state is computed before anything else is read.
#   2. The declared set comes from the table located by its OWN HEADER ROW at fence depth
#      0, unique per file. Not "the first table", not a whole-file line scan, and NOT the
#      contract-header fence — see the banner, rule 1.
#   3. Identity is field 1 with a trailing parenthetical dropped, and the drop is asserted
#      value-preserving: where there is no parenthetical the identity must be
#      byte-identical to the raw cell.
#   4. The section is matched on the heading's FIRST whitespace-delimited token. The
#      whole-heading matcher is run in the same pass and its result must be a SUBSET; a
#      heading the whole-heading matcher finds and the first-token matcher misses means
#      the split lost a member, and is a hard failure.
#   5. A region runs from its heading to the next depth-0 `## `, or EOF. Subsections
#      belong to the region.
#   6. `**Reads:**` is matched at COLUMN 0 and at fence depth 0 — see the banner, rule 2.
#   7. A file whose declared role is CREATE takes the body after the contract-header block
#      as its single verb's implementing region. The role is read from the contract's
#      consumer table, LIVE, so the carve-out moves when the contract moves; it is never a
#      filename test.
# ─────────────────────────────────────────────────────────────────────────────────
parse_command_file() {
  local f="$1" cmd="$2" role="$3"
  local rc=0 short="${cmd#/}"

  if [ ! -f "$f" ]; then
    printf 'FINDING A0 command file is unreadable: %s\n' "$cmd"
    return 1
  fi

  local line fd=0 n=0
  local -a L=() FD=()
  while IFS= read -r line || [ -n "$line" ]; do
    n=$((n+1))
    L+=( "$line" )
    if [[ "$line" == '```'* ]]; then FD+=( 1 ); fd=$((1-fd)); else FD+=( "$fd" ); fi
  done < "$f"

  # --- the TYPED-ONLY posture, the file-scoped half of C2's obligation.
  # BOTH limbs are required and the conjunction is the point: the frontmatter flag withholds the
  # file from the model, and the standing clause says the verb is the one the user typed. Either
  # alone is a weaker claim than the posture C2 accepts — a flag with no clause leaves the file
  # silent on where a verb comes from, and a clause with no flag is a sentence the runtime never
  # reads. A CREATE-role file takes an argument rather than a verb, so it carries no such clause
  # and is expected to fail this test; C2 quantifies over the DECLARED-INTENT side, and C3 reports
  # which limb carried each arm, so a file resting on neither is visible rather than assumed.
  local posture='-' has_flag=0 has_clause=0 pnorm i
  for (( i=0; i<n; i++ )); do
    [ "$(fm_trim "${L[$i]}")" = 'disable-model-invocation: true' ] && has_flag=1
    [ "${FD[$i]}" -eq 0 ] || continue
    pnorm="$(neg_norm "${L[$i]}")"
    case "$pnorm" in *'the verb is the one the user typed'*) has_clause=1 ;; esac
  done
  # Three values rather than two: TYPED is both halves; FLAG is the frontmatter flag with no
  # clause, which is the whole posture for a CREATE-role file and half of it for any other; '-'
  # is neither. inference_check applies the role scope, so this record states what the file
  # carries and leaves the question of what suffices to the one function that knows the role.
  if [ "$has_flag" -eq 1 ] && [ "$has_clause" -eq 1 ]; then posture='TYPED'
  elif [ "$has_flag" -eq 1 ]; then posture='FLAG'; fi
  printf 'POSTURE %s %s\n' "$cmd" "$posture"

  # --- the contract-header block, located by its fence info string. This is a PARSER
  # PRECONDITION, not a restatement of the contract guard's invariant: without a unique
  # header block the CREATE-role region has no start and cannot be computed.
  local i hdr_open=-1 hdr_close=-1 hdr_n=0
  for (( i=0; i<n; i++ )); do
    if [ "${L[$i]}" = '```trip-contract-header' ]; then
      hdr_n=$((hdr_n+1)); [ "$hdr_open" -lt 0 ] && hdr_open=$i
    fi
  done
  local hdrrole='-'
  if [ "$hdr_n" -ne 1 ]; then
    printf 'FINDING V5 %s carries %d contract-header blocks, expected exactly 1 — the CREATE-role region cannot be computed without one\n' "$cmd" "$hdr_n"; rc=1
  else
    for (( i=hdr_open+1; i<n; i++ )); do
      if [[ "${L[$i]}" == '```'* ]]; then hdr_close=$i; break; fi
      case "${L[$i]}" in 'population-role: '*) [ "$hdrrole" = '-' ] && hdrrole="${L[$i]#population-role: }" ;; esac
    done
  fi
  # The role this file declares for itself, read from its own header block — the witness group T
  # holds the contract's consumer table against. '-' where the block is absent or carries no such line.
  printf 'HDRROLE %s %s\n' "$cmd" "$hdrrole"

  # --- the requirement table, anchored on its own header row at fence depth 0 ---
  local anchor=-1 anchor_n=0
  for (( i=0; i<n; i++ )); do
    [ "${FD[$i]}" -eq 0 ] || continue
    [[ "${L[$i]}" == '|'* ]] || continue
    if is_req_header "${L[$i]}"; then
      anchor_n=$((anchor_n+1)); [ "$anchor" -lt 0 ] && anchor=$i
    fi
  done
  if [ "$anchor_n" -ne 1 ]; then
    printf 'FINDING V0 %s carries %d requirement-table header rows at fence depth 0, expected exactly 1 — the declared verb set has no unambiguous anchor\n' "$cmd" "$anchor_n"
    printf 'COUNT DECL_%s 0\n' "$short"
    return 1
  fi

  # --- rows: from the anchor's separator to the first non-pipe line ---
  local -a DECL=() DECLRAW=()
  local j=$((anchor+1)) nrows=0
  if [ "$j" -lt "$n" ] && is_sep "${L[$j]}"; then j=$((j+1)); fi
  local -a F=()
  local raw ident paren prev k dupok
  while [ "$j" -lt "$n" ] && [[ "${L[$j]}" == '|'* ]]; do
    nrows=$((nrows+1))
    IFS='|' read -r -a F <<< "${L[$j]}"
    if [ "${#F[@]}" -ne 6 ]; then
      printf 'FINDING V1 %s requirement-table row %d has %d pipe fields, expected 6 (5 columns): %.60s\n' "$cmd" "$nrows" "${#F[@]}" "${L[$j]}"; rc=1; j=$((j+1)); continue
    fi
    raw="$(trim "${F[1]}")"
    paren=""
    ident="$raw"
    if [[ "$raw" == *'('* ]]; then
      ident="$(trim "${raw%%(*}")"
      paren="$(trim "${raw#*(}")"
    fi
    if [ -z "$paren" ] && [ "$ident" != "$raw" ]; then
      printf 'FINDING V6 %s the parenthetical drop altered a verb identity that carried no parenthetical: "%s" -> "%s"\n' "$cmd" "$raw" "$ident"; rc=1
    fi
    if [ -z "$ident" ]; then
      printf 'FINDING V1 %s requirement-table row %d declares an empty verb identity\n' "$cmd" "$nrows"; rc=1; j=$((j+1)); continue
    fi
    if [[ "$ident" == *' '* ]] || [[ "$ident" == *"$(printf '\t')"* ]]; then
      printf 'FINDING X2 %s verb identity carries whitespace, which the key channel cannot transport: "%s"\n' "$cmd" "$ident"; rc=1; j=$((j+1)); continue
    fi
    if in_list "$ident" "${DECL[@]+"${DECL[@]}"}"; then
      # admitted only when every row sharing the identity carries a distinct non-empty
      # parenthetical — two dispositions of one verb
      dupok=1
      [ -n "$paren" ] || dupok=0
      for (( k=0; k<${#DECLRAW[@]}; k++ )); do
        prev="${DECLRAW[$k]}"
        case "$prev" in
          "$ident"|"$ident "*|"$ident("*)
            [ "$prev" != "$raw" ] || dupok=0
            [[ "$prev" == *'('* ]] || dupok=0
            ;;
        esac
      done
      if [ "$dupok" -eq 0 ]; then
        printf 'FINDING V2 %s declares the verb identity "%s" twice without distinct non-empty parentheticals\n' "$cmd" "$ident"; rc=1
      fi
      DECLRAW+=( "$raw" )
      j=$((j+1)); continue
    fi
    DECL+=( "$ident" ); DECLRAW+=( "$raw" )
    # the key, emitted alongside its recomputable parts so the consumer can prove the
    # channel carried the VALUE and not merely the right number of records
    printf 'DECL %s %s\n' "$cmd" "$ident"
    printf 'KEY %s:%s\n' "$cmd" "$ident"
    # The ROW record carries the four REMAINING requirement-table columns, so the
    # command reference is derived from THIS parser rather than from a second one. A
    # second verb extractor is a second place for the silent plausible zero the banner
    # describes to be reborn, which is why the columns are emitted here instead. The
    # fields cannot contain a pipe: they were produced by splitting on one.
    printf 'ROW %s|%s|%s|%s|%s|%s\n' "$cmd" "$ident" \
      "$(trim "${F[2]//$BT/}")" "$(trim "${F[3]//$BT/}")" \
      "$(trim "${F[4]//$BT/}")" "$(trim "${F[5]//$BT/}")"
    j=$((j+1))
  done

  if [ "$nrows" -eq 0 ]; then
    printf 'FINDING V0 %s requirement table carries no data rows — the declared set would be empty\n' "$cmd"; rc=1
  fi

  # --- depth-0 `## ` sections ---
  local -a SH=() SS=() SE=()
  for (( i=0; i<n; i++ )); do
    [ "${FD[$i]}" -eq 0 ] || continue
    [[ "${L[$i]}" == '## '* ]] || continue
    SH+=( "$(trim "${L[$i]#\#\# }")" ); SS+=( "$i" )
  done
  local ns=${#SH[@]}
  for (( i=0; i<ns; i++ )); do
    if [ $((i+1)) -lt "$ns" ]; then SE+=( "${SS[$((i+1))]}" ); else SE+=( "$n" ); fi
  done

  # --- regions: first-token match, with the whole-heading matcher run alongside ---
  local -a RV=() RS=() RE_=()
  local first whole ft_n=0 wh_n=0 v
  for (( i=0; i<ns; i++ )); do
    first="${SH[$i]%% *}"
    whole="${SH[$i]}"
    if in_list "$first" "${DECL[@]+"${DECL[@]}"}"; then
      ft_n=$((ft_n+1))
      RV+=( "$first" ); RS+=( "${SS[$i]}" ); RE_+=( "${SE[$i]}" )
      printf 'REGION %s %s %d %d\n' "$cmd" "$first" "${SS[$i]}" "${SE[$i]}"
      # The ARGUMENT SIGNATURE, which is the remainder of the heading the first-token
      # matcher just split. It is emitted from the SAME split that resolves the region,
      # so the signature and the region can never disagree about where the verb ends.
      # This is the column G-D4's differential already measures the existence of.
      printf 'SIG %s|%s|%s\n' "$cmd" "$first" "$(trim "${SH[$i]#"$first"}")"
    fi
    if in_list "$whole" "${DECL[@]+"${DECL[@]}"}"; then
      wh_n=$((wh_n+1))
      if ! in_list "$whole" "${RV[@]+"${RV[@]}"}"; then
        printf 'FINDING V6 %s the first-token split LOST a heading the whole-heading matcher resolves: "%s" — the split is not membership-preserving\n' "$cmd" "$whole"; rc=1
      fi
    fi
  done
  printf 'COUNT FT_%s %d\n' "$short" "$ft_n"
  printf 'COUNT WH_%s %d\n' "$short" "$wh_n"

  # --- the CREATE carve-out: the body after the header block is the single verb's region
  if [ "$role" = 'CREATE' ] && [ "$hdr_close" -ge 0 ]; then
    if [ "${#DECL[@]}" -eq 1 ]; then
      if [ "$ft_n" -eq 0 ]; then
        RV+=( "${DECL[0]}" ); RS+=( "$hdr_close" ); RE_+=( "$n" )
        printf 'REGION %s %s %d %d\n' "$cmd" "${DECL[0]}" "$hdr_close" "$n"
      fi
    elif [ "${#DECL[@]}" -gt 1 ]; then
      printf 'FINDING V3 %s declares a CREATE population-role and %d distinct verb identities — the body region cannot be assigned to more than one\n' "$cmd" "${#DECL[@]}"; rc=1
    fi
  fi

  # --- V3: exactly one region per declared verb ---
  local cnt
  for v in "${DECL[@]+"${DECL[@]}"}"; do
    cnt=0
    for (( i=0; i<${#RV[@]}; i++ )); do [ "${RV[$i]}" = "$v" ] && cnt=$((cnt+1)); done
    if [ "$cnt" -eq 0 ]; then
      printf 'FINDING V3 %s declares the verb "%s" and implements no region for it\n' "$cmd" "$v"; rc=1
    elif [ "$cnt" -gt 1 ]; then
      printf 'FINDING V3 %s implements %d regions for the verb "%s" — the invocation limb would have no region to attribute to\n' "$cmd" "$cnt" "$v"; rc=1
    fi
  done

  # --- V4: a COLUMN-0, fence-depth-0 `**Reads:**` line outside every declared region ---
  #
  # The same walk emits the NEG record — the per-arm SOURCE side of group C's join. The block
  # boundary is the one #614 pinned: the read-declaration line through to the next blank line.
  #
  # ONE BLOCK PER REGION, AND THE FIRST, which is a correctness requirement rather than a
  # convenience. A region may carry the read-declaration token at column 0 more than once, and the
  # second occurrence is not always a second declaration: one live region opens a SENTENCE with the
  # token, referring to its own declaration in prose. Counting every occurrence conflates a USE with
  # a MENTION — it inflates the denominator by one and adds a phantom arm that declares no negative.
  # Taking the first per region is what makes the population the ARMS rather than the occurrences.
  # READS_<short> below still counts every occurrence, because V4's question is about occurrences.
  local owner reads_n=0 unclaimed_n=0 bi bend blk
  local -a NEGSEEN=()
  for (( i=0; i<n; i++ )); do
    [ "${FD[$i]}" -eq 0 ] || continue
    [[ "${L[$i]}" == '**Reads:**'* ]] || continue
    reads_n=$((reads_n+1))
    owner=''
    for (( j=0; j<${#RV[@]}; j++ )); do
      if [ "$i" -gt "${RS[$j]}" ] && [ "$i" -lt "${RE_[$j]}" ]; then owner="${RV[$j]}"; break; fi
    done
    if [ -z "$owner" ]; then
      unclaimed_n=$((unclaimed_n+1))
      printf 'FINDING V4 %s:%d a read declaration sits outside every declared verb region — implemented but undeclared\n' "$cmd" $((i+1)); rc=1
      continue
    fi
    in_list "$owner" "${NEGSEEN[@]+"${NEGSEEN[@]}"}" && continue
    NEGSEEN+=( "$owner" )
    blk=""; bend=$i
    while [ "$bend" -lt "$n" ] && [ -n "$(trim "${L[$bend]}")" ]; do
      blk="$blk ${L[$bend]}"; bend=$((bend+1))
    done
    blk="$(neg_norm "$blk")"
    bi=0
    [[ "$blk" =~ $NEG_W_RE ]] && bi=$((bi+4))
    [[ "$blk" =~ $NEG_D_RE ]] && bi=$((bi+2))
    [[ "$blk" =~ $NEG_O_RE ]] && bi=$((bi+1))
    printf 'NEG %s %s %d\n' "$cmd" "$owner" "$bi"
    # The CONFIRM record — the ARM-scoped half of C2's obligation, read from the arm's OWN
    # read-declaration block, the same normalised block the three negatives were just read from.
    # Per arm, so one destructive arm never inherits a neighbour's gate; and from the block alone,
    # so a sentence elsewhere in the region that mentions the confirmation — including one saying
    # the arm's path returns before it — is never read as the arm standing behind it.
    [[ "$blk" =~ $CONFIRM_DECL_RE ]] && printf 'CONFIRM %s %s\n' "$cmd" "$owner"
  done
  printf 'COUNT READS_%s %d\n' "$short" "$reads_n"
  printf 'COUNT UNCLAIMED_%s %d\n' "$short" "$unclaimed_n"

  # --- the STANDING CONFIRM RULE, read in this file's own words (C5's source) ---
  #
  # A paragraph is a maximal run of non-blank lines at fence depth 0, joined and whitespace-
  # collapsed so a hard wrap cannot split the statement. Where one carries a bold statement opening
  # with the locator, the statement is read up to its closing emphasis marker — the locator is the
  # only part held, and the rest is the file's own text. Emphasis is KEPT here, unlike neg_norm,
  # because the bold span is what bounds the statement. The glob is a fork-free pre-filter.
  local pbuf='' pcol rrest
  for (( i=0; i<=n; i++ )); do
    if [ "$i" -lt "$n" ] && [ "${FD[$i]}" -eq 0 ] && [[ "${L[$i]}" =~ [^[:space:]] ]]; then
      pbuf="$pbuf ${L[$i]}"; continue
    fi
    case "$pbuf" in
      *'**'*'confirmation'*)
        pcol="$(collapse "$pbuf")"
        while [[ "$pcol" == *"**${CONFIRM_RULE_LOCATOR}"* ]]; do
          rrest="${pcol#*"**${CONFIRM_RULE_LOCATOR}"}"
          printf 'RULE %s %s\n' "$cmd" "$(trim "${CONFIRM_RULE_LOCATOR}${rrest%%\*\**}")"
          pcol="$rrest"
        done ;;
    esac
    pbuf=''
  done

  # --- invocation records, attributed to the containing region ---
  #
  # TWO RECORD TYPES, deliberately not one widened type. INV is the publish script's invocation
  # and nothing else: group F consumes it for owner lookup and F1/F2/F3 grade its subcommands, so
  # a record naming any other script would put non-publish invocations into a population three
  # assertions read. ANYINV is ANY engine script invoked on a fenced line, and it is read by the
  # read-only limb alone — a region declared read-only runs no script at all, not merely not the
  # publish one. A publish invocation therefore emits both, which is correct: it is both.
  #
  # THE PRE-EXECUTION RECORD IS RETIRED FROM THIS LOOP. It used to emit one for a line opening
  # with a bang and a backtick at fence depth 0. That carrier was retired corpus-wide — the
  # charter states there is no pre-execution status left to abort anything — and measured across
  # every tracked markdown file the population is zero. Its only consumer was a read-only limb
  # quantifying over it, so that limb could establish nothing. A reintroduced line is caught by
  # group I, whose preexec_check reads every verb file AND the carrier at the engine root, which no
  # region-attributed record here could reach: the question is whether the line exists at all, not
  # which region owns it.
  local t
  for (( i=0; i<n; i++ )); do
    owner='-'
    for (( j=0; j<${#RV[@]}; j++ )); do
      if [ "$i" -gt "${RS[$j]}" ] && [ "$i" -lt "${RE_[$j]}" ]; then owner="${RV[$j]}"; break; fi
    done
    [ "${FD[$i]}" -eq 1 ] || continue
    t="$(trim "${L[$i]}")"; t="${t#\$ }"; t="${t#./}"; t="$(strip_engine_root "$t")"
    if [ "$t" = "$SCRIPT_REL" ] || [[ "$t" == "$SCRIPT_REL "* ]]; then
      printf 'INV %s %s %d %s\n' "$cmd" "$owner" $((i+1)) "$(trim "${t#"$SCRIPT_REL"}")"
    fi
    if [[ "$t" =~ ^scripts/[A-Za-z0-9_.-]+\.sh([[:space:]]|$) ]]; then
      printf 'ANYINV %s %s %d %s\n' "$cmd" "$owner" $((i+1)) "${t%%[[:space:]]*}"
    fi
  done

  printf 'COUNT DECL_%s %d\n' "$short" "${#DECL[@]}"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# fence_scoped_declared <path> — the DESIGN-TIME locator this guard replaced. Kept
# solely as a live differential control (arm G-D1): it reads the declared verb set from
# INSIDE the contract-header fence.
# ─────────────────────────────────────────────────────────────────────────────────
fence_scoped_declared() {
  local f="$1" line inb=0 n=0
  [ -f "$f" ] || { printf '0'; return; }
  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$line" = '```trip-contract-header' ]; then inb=1; continue; fi
    if [ "$inb" -eq 1 ] && [[ "$line" == '```'* ]]; then inb=0; continue; fi
    [ "$inb" -eq 1 ] || continue
    [[ "$line" == '|'* ]] || continue
    is_sep "$line" && continue
    is_req_header "$line" && continue
    n=$((n+1))
  done < "$f"
  printf '%d' "$n"
}

# ─────────────────────────────────────────────────────────────────────────────────
# trimfirst_reads <path> — the trim-first matcher this guard replaced. Kept solely as a
# live differential control (arm G-D2).
# ─────────────────────────────────────────────────────────────────────────────────
trimfirst_reads() {
  local f="$1" line n=0 t
  [ -f "$f" ] || { printf '0'; return; }
  while IFS= read -r line || [ -n "$line" ]; do
    # left-trim in pure bash: this runs once per line of the whole surface, so a
    # command substitution here would fork thousands of times for nothing
    t="${line#"${line%%[![:space:]]*}"}"
    [[ "$t" == '**Reads:**'* ]] && n=$((n+1))
  done < "$f"
  printf '%d' "$n"
}

# ─────────────────────────────────────────────────────────────────────────────────
# charter_check <claude_md_path> [<contract_doc_path>]
#
# Step 1's cell population and Step 2's key enumeration, read from the charter, and the
# consumer table's declared population-role, read from the contract's home (CONTRACT_REL,
# the charter itself when the second argument is omitted). Extraction is BOLD-AGNOSTIC and FIELD-INDEXED, both load-bearing: a
# matcher tuned on a bolded first cell reads a non-bolded table as zero rows and is
# silently dead, and a row-wide match counts a command code span that sits in a different
# column. Only field 5 is the Command cell.
# ─────────────────────────────────────────────────────────────────────────────────
charter_check() {
  local md="$1" cdoc="${2:-$1}"
  local rc=0
  if [ ! -f "$md" ]; then
    printf 'FINDING A0 the charter path does not exist\n'
    printf 'COUNT S1_ROWS 0\nCOUNT S1_ADDR 0\nCOUNT S1_AMB 0\nCOUNT S1_EXCL 0\nCOUNT S1_GRADED 0\nCOUNT S1_ADMITTED 0\nCOUNT CONS_ROWS 0\nCOUNT DOTTED 0\nCOUNT UNWIDENED_FAIL 0\n'
    return 1
  fi

  local line in1=0 in2=0 sep1=0 sep2=0 incons=0
  local -a R1=() R2=() CONS=()
  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$in1" -eq 1 ] && [[ "$line" == '### '* ]]; then in1=0; fi
    if [ "$in2" -eq 1 ] && [[ "$line" == '### '* ]]; then in2=0; fi
    if [[ "$line" == '### Step 1:'* ]]; then in1=1; sep1=0; continue; fi
    if [[ "$line" == '### Step 2:'* ]]; then in2=1; sep2=0; continue; fi
    if [ "$in1" -eq 1 ] && [[ "$line" == '|'* ]]; then
      if is_sep "$line"; then sep1=1; continue; fi
      [ "$sep1" -eq 1 ] && R1+=( "$line" )
    fi
    if [ "$in2" -eq 1 ] && [[ "$line" == '|'* ]]; then
      if is_sep "$line"; then sep2=1; continue; fi
      [ "$sep2" -eq 1 ] && R2+=( "$line" )
    fi
  done < "$md"
  # The consumer table, read from the contract's home under its EXACT heading. Exact, not a
  # prefix: a later heading that merely opens with the same words is not the section.
  if [ -f "$cdoc" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
      if [ "$incons" -eq 1 ] && [[ "$line" == '## '* ]]; then incons=0; fi
      if [ "$line" = "$CONTRACT_HEADING" ]; then incons=1; continue; fi
      if [ "$incons" -eq 1 ] && [[ "$line" == '| '"$BT"'/'* ]]; then CONS+=( "$line" ); fi
    done < "$cdoc"
  fi

  local n_rows=${#R1[@]} n_addr=0 n_excl=0 n_amb=0 n_dot=0 n_unwid=0 n_graded=0 n_admit=0
  if [ "$n_rows" -eq 0 ]; then
    printf 'FINDING A0 the Step-1 slice is empty or absent — no data rows extracted\n'; rc=1
  fi

  local row cell inner rt cmdpart verbpart key rest r
  # Declared in their own statement, never beside a name they reference: every word of a
  # `local` builtin is expanded BEFORE the builtin runs, so a same-statement back-reference
  # takes the OUTER value or trips `set -u`. The convention this file already follows.
  local amb_rest amb_m amb_bad act_cell
  # The disposition-member accumulator is its OWN variable rather than a second use of
  # amb_bad, because its findings carry a different id: B6 is "this is not a member", B8
  # is "this IS a disposition member and its reason is wrong". Folding them would make the
  # id depend on which predicate happened to append last.
  local disp_bad disp_r n_unit_m n_disp_m
  local -a F=() SEEN=() AMBM=() AMBU=() AMBD=()
  for row in "${R1[@]+"${R1[@]}"}"; do
    IFS='|' read -r -a F <<< "$row"
    if [ "${#F[@]}" -ne 6 ]; then
      printf 'FINDING B1 MALFORMED Step-1 row — expected 5 columns (6 pipe fields), got %d: %.60s\n' "${#F[@]}" "$row"; rc=1; continue
    fi
    cell="$(trim "${F[5]}")"

    # ── The AMBIGUITY-SET class, routed on its marker exactly as the exclusion below is.
    # Members are graded by the UNCHANGED cell grammar, one per member, so the third class
    # reuses the single-target form rather than widening it. A malformed set is B6 and
    # `continue`s WITHOUT emitting AMBPARTS, so K4/K5 never quantify over a cell whose
    # members did not parse — but n_amb is already incremented, so B4's arithmetic still
    # accounts for the row rather than reporting a silent gap beside a named failure.
    if [[ "$cell" == "$AMB_MARK"* ]]; then
      n_amb=$((n_amb+1))
      AMBM=()
      amb_rest="${cell#"$AMB_MARK"}"
      while : ; do
        if [[ "$amb_rest" == *"$AMB_SEP"* ]]; then
          AMBM+=( "${amb_rest%%"$AMB_SEP"*}" ); amb_rest="${amb_rest#*"$AMB_SEP"}"
        else AMBM+=( "$amb_rest" ); break; fi
      done
      amb_bad=""; disp_bad=""; n_unit_m=0; n_disp_m=0; AMBU=(); AMBD=()
      [ "${#AMBM[@]}" -ge 2 ] || amb_bad="it declares ${#AMBM[@]} member(s); a set names two or more, because a choice between one thing and nothing is not a choice"
      # ── MEMBER DISPATCH. The disposition test comes FIRST and keys on a marker the member
      # CARRIES, so a disposition is declared rather than inferred from a CELL_RE failure —
      # the same property the set itself has. The two kinds are disjoint by construction: a
      # CELL_RE match opens with a backtick, this marker opens with 'E'. A member reaching
      # neither arm is B6, exactly as it was before this branch existed.
      for amb_m in "${AMBM[@]}"; do
        if [[ "$amb_m" == "$DISP_MARK"* ]]; then
          n_disp_m=$((n_disp_m+1))
          disp_r="$(trim "${amb_m#"$DISP_MARK"}")"
          AMBD+=( "$disp_r" )
          if [ -z "$disp_r" ]; then
            disp_bad="${disp_bad:+$disp_bad; }a disposition member carries the marker and no reason"
          elif [[ "$disp_r" == *"$DISP_CONJ"* ]]; then
            disp_bad="${disp_bad:+$disp_bad; }disposition member \"$disp_r\" conjoins reasons; on a ROW conjoined reasons are independent grounds, but as an OPTION a member names which one the reader is picking and a conjunction is not a distinguishable option"
          elif ! in_list "$disp_r" "${REASON_ENUM[@]}"; then
            disp_bad="${disp_bad:+$disp_bad; }disposition member reason \"$disp_r\" is not in the closed five-value enum"
          fi
          continue
        fi
        if [[ "$amb_m" =~ $CELL_RE ]]; then
          n_unit_m=$((n_unit_m+1)); AMBU+=( "$amb_m" ); continue
        fi
        amb_bad="${amb_bad:+$amb_bad; }member \"$amb_m\" is neither a single-target cell under the cell grammar nor a declared disposition"
      done
      # A set offering no verb at all routes nowhere. That is an EXCLUDED row with prose
      # rather than a choice, and refusing it closes the one hole this widening could
      # otherwise open: a row that passes every check and dispatches nothing. Conservative
      # on purpose — a later slice can relax this far more cheaply than it could tighten it.
      if [ "$n_disp_m" -gt 0 ] && [ "$n_unit_m" -eq 0 ]; then
        disp_bad="${disp_bad:+$disp_bad; }every member is a disposition, so the row offers no command at all; a choice that routes nowhere is an exclusion rather than a set"
      fi
      if [ -n "$amb_bad" ]; then
        printf 'FINDING B6 MALFORMED ambiguity set — %s: "%s"\n' "$amb_bad" "$cell"; rc=1
      fi
      if [ -n "$disp_bad" ]; then
        printf 'FINDING B8 MALFORMED disposition member — %s: "%s"\n' "$disp_bad" "$cell"; rc=1
      fi
      # The `continue` is what keeps K4 and K5 out of a set whose members did not parse —
      # neither AMBPARTS nor DISPPARTS is emitted below it. Unchanged in force; it now
      # guards two ids rather than one.
      if [ -n "$amb_bad" ] || [ -n "$disp_bad" ]; then continue; fi
      for amb_m in "${AMBU[@]+"${AMBU[@]}"}"; do
        inner="${amb_m//$BT/}"
        cmdpart="${inner%% *}"; cmdpart="${cmdpart#/}"
        if [ "$inner" = "${inner%% *}" ]; then verbpart=""; else verbpart="${inner#* }"; fi
        printf 'AMBPARTS %d /%s %s\n' "$n_amb" "$cmdpart" "${verbpart:--}"
      done
      # ── DISPPARTS — a THIRD channel beside ADDRPARTS and AMBPARTS, not a flag on either.
      # That separation IS the K2/K3 tolerance: widening it later means adding DISPPARTS to
      # K2's or K3's `case` arm, which is a visible act, rather than relaxing a boolean.
      #
      # Two fields, read into two variables downstream, and the LAST one absorbing the
      # remainder is REQUIRED here rather than tolerated: one enum reason carries an
      # internal space, so a reason read into a non-final variable would arrive truncated.
      # The inverse of the transport warning this file states at invocation_check, for the
      # inverse reason — there the remainder would silently widen a field, here it IS one.
      for disp_r in "${AMBD[@]+"${AMBD[@]}"}"; do
        printf 'DISPPARTS %d %s\n' "$n_amb" "$disp_r"
      done
      continue
    fi

    if [[ "$cell" == 'EXCLUDED: '* ]]; then
      n_excl=$((n_excl+1))
      rest="$(trim "${cell#EXCLUDED: }")"
      if [ -z "$rest" ]; then
        printf 'FINDING B2 EXCLUDED cell carries no reason: %.60s\n' "$row"; rc=1; continue
      fi
      SEEN=()
      while [ -n "$rest" ]; do
        if [[ "$rest" == *' + '* ]]; then r="${rest%% + *}"; rest="${rest#* + }"; else r="$rest"; rest=""; fi
        r="$(trim "$r")"
        if ! in_list "$r" "${REASON_ENUM[@]}"; then
          printf 'FINDING B2 reason not in the closed five-value enum: "%s"\n' "$r"; rc=1
        fi
        if in_list "$r" "${SEEN[@]+"${SEEN[@]}"}"; then
          printf 'FINDING B2 duplicate reason within one cell: "%s"\n' "$r"; rc=1
        fi
        SEEN+=( "$r" )
      done
      continue
    fi

    if [[ "$cell" == 'EXCLUDED'* ]] || [[ "$cell" == 'AMBIGUOUS'* ]]; then
      printf 'FINDING B1 MALFORMED Command cell — a classification marker is malformed, expected the marker then a colon and a space: "%s"\n' "$cell"; rc=1; continue
    fi
    if [[ "$cell" != "$BT"* ]]; then
      printf 'FINDING B1 MALFORMED Command cell — none of the three cell classes: neither a code span, nor an exclusion marker, nor an ambiguity-set marker: "%s"\n' "$cell"; rc=1; continue
    fi

    n_addr=$((n_addr+1))
    # ── The UNDECLARED-SET guard. This shape reaches V6 without it — "the code-span strip
    # did not round-trip" — which is TRUE and misdirects the author, because the defect is
    # not a broken span but an undeclared set. Naming it here is what makes "declared, not
    # inferred" legible at the point of failure: the accident and the intent take different
    # branches, and the accident stays a hard failure.
    if [[ "$cell" == *"${BT}${AMB_SEP}${BT}"* ]]; then
      printf 'FINDING B6 UNDECLARED ambiguity set — the cell joins two or more code spans with the set separator and carries no "%s" marker; declare the set or split the row: "%s"\n' "$AMB_MARK" "$cell"; rc=1; continue
    fi
    inner="${cell//$BT/}"
    rt="${BT}${inner}${BT}"
    if [ "$rt" != "$cell" ]; then
      printf 'FINDING V6 the code-span strip did not round-trip — the matched VALUE changed while the row count did not: "%s" -> "%s"\n' "$cell" "$rt"; rc=1
      continue
    fi

    cmdpart="${inner%% *}"; cmdpart="${cmdpart#/}"
    if [ "$inner" = "${inner%% *}" ]; then verbpart=""; else verbpart="${inner#* }"; fi

    if ! [[ "$cell" =~ $CELL_RE ]]; then
      if ! [[ "$cmdpart" =~ $N1_RE ]]; then
        printf 'FINDING B5 ADDRESSED cell command component fails N1: "%s"\n' "$cell"; rc=1
      else
        printf 'FINDING B3 ADDRESSED cell fails the widened cell grammar: "%s"\n' "$cell"; rc=1
      fi
      continue
    fi
    [[ "$cell" =~ $CELL_RE_UNWIDENED ]] || n_unwid=$((n_unwid+1))
    case "$verbpart" in .*) n_dot=$((n_dot+1)) ;; esac

    if [ -n "$verbpart" ]; then key="/${cmdpart}:${verbpart}"; else key="/${cmdpart}"; fi
    if [[ "$key" == *' '* ]]; then
      printf 'FINDING X2 a Step-1 key carries whitespace: "%s"\n' "$key"; rc=1; continue
    fi
    printf 'ADDRKEY %s\n' "$key"
    printf 'ADDRPARTS %s %s\n' "/${cmdpart}" "${verbpart:--}"

    # ── B7 — the ENTRY-CLASS grade, read from FIELD 3 and from nowhere else in the row.
    # ADDRESSED rows ONLY: an EXCLUDED or an AMBIGUOUS row reached its own `continue` far above
    # this line, which is the quantifier D-5 fixed — a set is a choice BETWEEN arms and is not
    # itself one, so it carries no class and is not graded for the absence of one. Arm GB7b is
    # the must-NOT-fire half of exactly that claim.
    #
    # The marker has to OPEN the cell. A cell merely CONTAINING one is not graded: the class is
    # a property of the row, so it leads, the way every other classification token in this
    # corpus's table cells leads.
    act_cell="$(trim "${F[3]}")"
    # The GRADE record is the MARKER side of group C's join, and it is emitted from THIS read —
    # the field-indexed one — rather than from a second scan of the row. One extraction, so the
    # marker C1 joins against is byte-for-byte the marker B7 graded: a second reader could
    # disagree with this one and the join would grade a marker B7 never saw.
    case "$act_cell" in
      "${GRADE_ADMIT}${GRADE_SEP}"*)  n_graded=$((n_graded+1)); n_admit=$((n_admit+1))
                                      printf 'GRADE %s %s ADMIT\n' "/${cmdpart}" "${verbpart:--}" ;;
      "${GRADE_RETAIN}${GRADE_SEP}"*) n_graded=$((n_graded+1))
                                      printf 'GRADE %s %s RETAIN\n' "/${cmdpart}" "${verbpart:--}" ;;
      *) printf 'FINDING B7 UNGRADED ADDRESSED row — the Action cell must OPEN with "%s" or "%s", and this one opens "%.40s": %s\n' "${GRADE_ADMIT}${GRADE_SEP}" "${GRADE_RETAIN}${GRADE_SEP}" "$act_cell" "$key"; rc=1 ;;
    esac
  done

  if [ $((n_addr + n_amb + n_excl)) -ne "$n_rows" ]; then
    printf 'FINDING B4 exhaustiveness — %d ADDRESSED + %d AMBIGUOUS + %d EXCLUDED does not account for %d rows; a row reached none of the three classifications\n' "$n_addr" "$n_amb" "$n_excl" "$n_rows"; rc=1
  fi

  # --- Step 2: the second enumeration of the same set, in the same file ---
  local cur s
  for row in "${R2[@]+"${R2[@]}"}"; do
    IFS='|' read -r -a F <<< "$row"
    [ "${#F[@]}" -ge 2 ] || continue
    cur=""
    rest="${F[1]}"
    while [[ "$rest" == *"$BT"*"$BT"* ]]; do
      rest="${rest#*"$BT"}"
      s="${rest%%"$BT"*}"
      rest="${rest#*"$BT"}"
      s="$(trim "$s")"
      [ -n "$s" ] || continue
      if [[ "$s" == /* ]]; then
        cur="${s%% *}"
        if [ "$s" = "${s%% *}" ]; then printf 'S2KEY %s\n' "$cur"; else printf 'S2KEY %s:%s\n' "$cur" "${s#* }"; fi
      else
        [ -n "$cur" ] || continue
        printf 'S2KEY %s:%s\n' "$cur" "$s"
      fi
    done
  done

  # --- the consumer table's declared population-role, read LIVE ---
  local n_cons=0
  for row in "${CONS[@]+"${CONS[@]}"}"; do
    IFS='|' read -r -a F <<< "$row"
    [ "${#F[@]}" -ge 4 ] || continue
    cell="$(trim "${F[1]}")"; inner="${cell//$BT/}"; cmdpart="${inner%% *}"
    rest="$(trim "${F[3]}")"; rest="${rest//$BT/}"
    [ -n "$cmdpart" ] || continue
    case "$rest" in RESOLVE|CREATE) ;; *) continue ;; esac
    printf 'ROLE %s %s\n' "$cmdpart" "$rest"
    n_cons=$((n_cons+1))
  done

  printf 'COUNT S1_ROWS %d\n' "$n_rows"
  printf 'COUNT S1_ADDR %d\n' "$n_addr"
  printf 'COUNT S1_AMB %d\n' "$n_amb"
  printf 'COUNT S1_EXCL %d\n' "$n_excl"
  printf 'COUNT S1_GRADED %d\n' "$n_graded"
  printf 'COUNT S1_ADMITTED %d\n' "$n_admit"
  printf 'COUNT CONS_ROWS %d\n' "$n_cons"
  printf 'COUNT DOTTED %d\n' "$n_dot"
  printf 'COUNT UNWIDENED_FAIL %d\n' "$n_unwid"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# consumer_check <records>
#
# The consumer harvest is TOTAL, and every role it declares AGREES with the role the consumer
# declares for itself. The harvest reads the contract's consumer table; a reader cannot witness
# its own loss, because a second read of the same table shares its anchor and a relocation
# empties both together. The witness therefore sits where the section cannot take it: each
# command file declares itself in its own contract-header block (HDRROLE). Both sides are
# derived; no count is held here.
#   A0  the harvest read no row at all, beside a non-empty command directory
#   T1  a command file the table declares no row for (its role would fall to the RESOLVE
#       default), or a row naming no command file — the two directions of totality
#   T2  a harvested role that differs from the file's own population-role, either way
#   T3  a command declared by more than one row
# The RESOLVE default in the role resolution stays; this is what makes it reachable only on a
# run that is already red.
# ─────────────────────────────────────────────────────────────────────────────────
consumer_check() {
  local recs="$1"
  local rc=0 line t2 t3 i j hit crows=''
  local -a FL=() RC=() RV=() HC=() HV=() SEEN=()
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'FILE '*)    IFS=' ' read -r _ t2 <<< "$line"; FL+=( "$t2" ) ;;
      'ROLE '*)    IFS=' ' read -r _ t2 t3 <<< "$line"; RC+=( "$t2" ); RV+=( "$t3" ) ;;
      'HDRROLE '*) IFS=' ' read -r _ t2 t3 <<< "$line"; HC+=( "$t2" ); HV+=( "$t3" ) ;;
      'COUNT CONS_ROWS '*) crows="${line#COUNT CONS_ROWS }" ;;
    esac
  done <<< "$recs"
  local nrows=${#RC[@]} nfiles=${#FL[@]} ndist=0 nagree=0
  # The count the harvest EMITS is the one graded: a zero beside a non-empty command directory
  # is the vacuity this group exists to refuse, and group T's T1 holds it equal to the directory.
  if [ "${crows:-0}" -eq 0 ] && [ "$nfiles" -gt 0 ]; then
    printf 'FINDING A0 the consumer harvest read 0 rows from %s under "%s" while the command directory holds %d file(s) — the declared consumer set cannot be read, and every file'"'"'s role would fall to the RESOLVE default\n' "$CONTRACT_REL" "$CONTRACT_HEADING" "$nfiles"; rc=1
  fi
  for (( i=0; i<nrows; i++ )); do
    if in_list "${RC[$i]}" "${SEEN[@]+"${SEEN[@]}"}"; then
      printf 'FINDING T3 the consumer table under "%s" in %s declares %s more than once — the harvest keeps the last row, so one declaration silently overrides the other\n' "$CONTRACT_HEADING" "$CONTRACT_REL" "${RC[$i]}"; rc=1
    else SEEN+=( "${RC[$i]}" ); ndist=$((ndist+1)); fi
  done
  for (( i=0; i<nfiles; i++ )); do
    in_list "${FL[$i]}" "${SEEN[@]+"${SEEN[@]}"}" && continue
    printf 'FINDING T1 the consumer harvest has no row for %s — the consumer table under "%s" in %s declares none, so its role falls to the RESOLVE default rather than to a declaration\n' "${FL[$i]}" "$CONTRACT_HEADING" "$CONTRACT_REL"; rc=1
  done
  for (( i=0; i<${#SEEN[@]}; i++ )); do
    in_list "${SEEN[$i]}" "${FL[@]+"${FL[@]}"}" && continue
    printf 'FINDING T1 the consumer table under "%s" in %s declares %s, and no command file answers it\n' "$CONTRACT_HEADING" "$CONTRACT_REL" "${SEEN[$i]}"; rc=1
  done
  for (( i=0; i<nrows; i++ )); do
    hit='-'
    for (( j=0; j<${#HC[@]}; j++ )); do [ "${HC[$j]}" = "${RC[$i]}" ] && { hit="${HV[$j]}"; break; }; done
    in_list "${RC[$i]}" "${FL[@]+"${FL[@]}"}" || continue
    if [ "$hit" = "${RV[$i]}" ]; then nagree=$((nagree+1))
    else printf 'FINDING T2 %s: the consumer table under "%s" in %s declares %s, and the file'"'"'s own contract header declares %s\n' "${RC[$i]}" "$CONTRACT_HEADING" "$CONTRACT_REL" "${RV[$i]}" "$hit"; rc=1; fi
  done
  printf 'COUNT TROWS %d\nCOUNT TDIST %d\nCOUNT TFILES %d\nCOUNT TAGREE %d\n' "$nrows" "$ndist" "$nfiles" "$nagree"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# coverage_check <records>
#
# K1/K2/K3 over a RECORD STREAM. Taking the stream as an argument is what lets a control
# arm drive this function with a synthetic stream and reach the key-channel ids, without
# a debug env var and without a fixture that could not occur on a real surface.
# ─────────────────────────────────────────────────────────────────────────────────
coverage_check() {
  local recs="$1"
  local rc=0 line t2 t3 t4
  local -a DK=() DKC=() FILES=() AK=() AKC=() AKV=() RG=() KEYS=()
  # The ambiguity-set channel, parallel-indexed like every other transport here: set
  # ordinal · command · verb-or-'-'. It is a SEPARATE channel from ADDRPARTS on purpose —
  # that separation IS the K2/K3 tolerance, so it cannot later be widened by editing a
  # predicate. Bash 3.2 has no associative arrays and a silent degradation to an empty map
  # is the shape this suite exists to refuse.
  local -a MS=() MC=() MV=()
  # The DISPOSITION channel: set ordinal · reason. A THIRD transport, for the same reason
  # AMBPARTS is a second one — K2 and K3 never read it, so a disposition can neither
  # satisfy totality nor look like a double cover, and that is a property of the reader
  # rather than of a condition inside a predicate. It is read by K5 alone.
  local -a DS=() DR=()

  # KEY is read into TWO variables deliberately: the last one absorbs the remainder, so a
  # key that carries whitespace arrives whole and X2 can see it. Every other record is
  # read into one variable per field, because there the remainder would silently widen a
  # field that a later comparison keys on.
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'DECL '*)      IFS=' ' read -r _ t2 t3 <<< "$line"; DK+=( "$t2:$t3" ); DKC+=( "$t2" ) ;;
      'KEY '*)       IFS=' ' read -r _ t2 <<< "$line"; KEYS+=( "$t2" ) ;;
      'FILE '*)      IFS=' ' read -r _ t2 <<< "$line"; FILES+=( "$t2" ) ;;
      'REGION '*)    IFS=' ' read -r _ t2 t3 t4 _ <<< "$line"; RG+=( "$t2:$t3" ) ;;
      'ADDRPARTS '*) IFS=' ' read -r _ t2 t3 <<< "$line"; AKC+=( "$t2" ); AKV+=( "$t3" )
                     if [ "$t3" = '-' ]; then AK+=( "$t2" ); else AK+=( "$t2:$t3" ); fi ;;
      # Four fields, read into four variables — the transport rule this file states at
      # invocation_check: the LAST read variable absorbs the remainder, so a record read
      # into fewer variables than it has fields silently widens the last one it names.
      'AMBPARTS '*)  IFS=' ' read -r _ t2 t3 t4 <<< "$line"; MS+=( "$t2" ); MC+=( "$t3" ); MV+=( "$t4" ) ;;
      # THREE fields read into THREE variables, and here the last one absorbing the
      # remainder is the requirement rather than the hazard: a reason may carry an internal
      # space, so the reason field is the remainder by design.
      'DISPPARTS '*) IFS=' ' read -r _ t2 t3 <<< "$line"; DS+=( "$t2" ); DR+=( "$t3" ) ;;
    esac
  done <<< "$recs"

  # --- X1/X2: the key channel, asserted BEFORE anything reads the enumeration ---
  local i k
  if [ "${#KEYS[@]}" -ne "${#DK[@]}" ]; then
    printf 'FINDING X1 the record channel carries %d keys for %d declarations — a key was lost or invented in transport\n' "${#KEYS[@]}" "${#DK[@]}"; rc=1
  fi
  for (( i=0; i<${#DK[@]} && i<${#KEYS[@]}; i++ )); do
    if [ "${KEYS[$i]}" != "${DK[$i]}" ]; then
      printf 'FINDING X1 an emitted key did not round-trip byte-identical: emitted "%s", recomputed "%s". The COUNT is unchanged; the VALUE is not\n' "${KEYS[$i]}" "${DK[$i]}"; rc=1
    fi
  done
  for k in "${KEYS[@]+"${KEYS[@]}"}"; do
    if [ -z "$k" ] || [[ "$k" == *' '* ]]; then
      printf 'FINDING X2 a key is empty or carries whitespace, which the membership test cannot transport: "%s"\n' "$k"; rc=1
    fi
  done

  # --- coverage units ---
  local -a UNITS=()
  local f has
  for f in "${FILES[@]+"${FILES[@]}"}"; do
    has=0
    for (( i=0; i<${#DKC[@]}; i++ )); do [ "${DKC[$i]}" = "$f" ] && has=1; done
    if [ "$has" -eq 0 ]; then UNITS+=( "$f" ); fi
  done
  for k in "${DK[@]+"${DK[@]}"}"; do UNITS+=( "$k" ); done
  printf 'COUNT UNITS %d\n' "${#UNITS[@]}"

  if [ "${#UNITS[@]}" -eq 0 ]; then
    printf 'FINDING A0 the coverage-unit enumeration is EMPTY — every direction of K would be vacuously true\n'; rc=1
  fi

  # --- K1 ---
  local ncov u
  for (( i=0; i<${#AK[@]}; i++ )); do
    ncov=0
    if [ "${AKV[$i]}" = '-' ]; then
      for u in "${UNITS[@]+"${UNITS[@]}"}"; do
        case "$u" in "${AKC[$i]}"|"${AKC[$i]}":*) ncov=$((ncov+1)) ;; esac
      done
      if [ "$ncov" -eq 0 ]; then
        printf 'FINDING K1 the verbless ADDRESSED cell %s covers no unit — no command file of that name declares anything and none exists\n' "${AKC[$i]}"; rc=1
      fi
    else
      for u in "${UNITS[@]+"${UNITS[@]}"}"; do [ "$u" = "${AK[$i]}" ] && ncov=$((ncov+1)); done
      if [ "$ncov" -eq 0 ]; then
        printf 'FINDING K1 the ADDRESSED cell %s covers nothing that resolves — no requirement table declares that verb of that command\n' "${AK[$i]}"; rc=1
      elif ! in_list "${AK[$i]}" "${RG[@]+"${RG[@]}"}"; then
        printf 'FINDING K1 the ADDRESSED cell %s is declared but its command file implements no region for it\n' "${AK[$i]}"; rc=1
      fi
    fi
  done

  # --- K2 / K3 over the unit population ---
  local dbl=0
  for u in "${UNITS[@]+"${UNITS[@]}"}"; do
    ncov=0
    for (( i=0; i<${#AK[@]}; i++ )); do
      if [ "${AKV[$i]}" = '-' ]; then
        case "$u" in "${AKC[$i]}"|"${AKC[$i]}":*) ncov=$((ncov+1)) ;; esac
      else
        [ "$u" = "${AK[$i]}" ] && ncov=$((ncov+1))
      fi
    done
    if [ "$ncov" -eq 0 ]; then
      printf 'FINDING K2 TOTALITY — the coverage unit %s is covered by no ADDRESSED Step-1 cell\n' "$u"; rc=1
    elif [ "$ncov" -gt 1 ]; then
      printf 'FINDING K3 EXCLUSIVITY — the coverage unit %s is covered by %d ADDRESSED cells\n' "$u" "$ncov"; rc=1
      dbl=$((dbl+1))
    fi
  done

  # --- K3, second limb: verbless and verbed are mutually exclusive per command ---
  # The same pass derives what the RETIRED keying would have emitted on this data. The
  # re-key from the command to the pair is thereby DEMONSTRATED on live rows rather than
  # asserted: the command-keyed comparator's collision count must strictly exceed the
  # pair-keyed one, and if the two ever converge the arm that reads this reports itself
  # as no longer differential rather than as passing. The differential is a property of
  # the DATA, not of the key rule, so it can drain away with the rule untouched.
  local c nvl nvb j cmdkeyed=0
  local -a SEENC=()
  for (( i=0; i<${#AKC[@]}; i++ )); do
    c="${AKC[$i]}"
    in_list "$c" "${SEENC[@]+"${SEENC[@]}"}" && continue
    SEENC+=( "$c" )
    nvl=0; nvb=0
    for (( j=0; j<${#AKC[@]}; j++ )); do
      [ "${AKC[$j]}" = "$c" ] || continue
      if [ "${AKV[$j]}" = '-' ]; then nvl=$((nvl+1)); else nvb=$((nvb+1)); fi
    done
    [ $((nvl+nvb)) -gt 1 ] && cmdkeyed=$(( cmdkeyed + nvl + nvb - 1 ))
    if [ "$nvl" -gt 0 ] && [ "$nvb" -gt 0 ]; then
      printf 'FINDING K3 EXCLUSIVITY — %s carries both a verbless and a verbed ADDRESSED cell\n' "$c"; rc=1
    fi
    if [ "$nvl" -gt 1 ]; then
      printf 'FINDING K3 EXCLUSIVITY — %s carries %d verbless ADDRESSED cells\n' "$c" "$nvl"; rc=1
    fi
  done

  # --- K4 / K5: the DECLARED ambiguity sets.
  #
  # NOTHING ABOVE THIS LINE CHANGED, and that is the design rather than an accident of
  # editing. K1, K2, K3 and the CMDKEYED/DBLCOVER differential read ADDRPARTS only; a set's
  # members arrive on AMBPARTS. So the tolerance for a declared choice is a property of
  # WHICH CHANNEL A MEMBER TRAVELS ON, not a branch inside an identity predicate — which is
  # what makes "K3 still catches the accident" checkable rather than promised.
  #
  # K4 computes a member's cover exactly as K1 computes an ADDRESSED cell's, so the two
  # cannot disagree about what a cell covers. No region clause is needed: K2 forces every
  # member's unit to carry its own ADDRESSED cell, and K1 already grades that cell's region.
  local mdisp mkey
  local -a SETU=() SETQ=() ALLSETS=()
  for (( i=0; i<${#MC[@]}; i++ )); do
    ncov=0; mkey=''
    in_list "${MS[$i]}" "${ALLSETS[@]+"${ALLSETS[@]}"}" || ALLSETS+=( "${MS[$i]}" )
    if [ "${MV[$i]}" = '-' ]; then
      mdisp="${MC[$i]}"
      for u in "${UNITS[@]+"${UNITS[@]}"}"; do
        case "$u" in "${MC[$i]}"|"${MC[$i]}":*) ncov=$((ncov+1)); mkey="$u" ;; esac
      done
    else
      mdisp="${MC[$i]} ${MV[$i]}"
      mkey="${MC[$i]}:${MV[$i]}"
      for u in "${UNITS[@]+"${UNITS[@]}"}"; do [ "$u" = "$mkey" ] && ncov=$((ncov+1)); done
    fi
    if [ "$ncov" -eq 0 ]; then
      printf 'FINDING K4 the ambiguity-set member %s of set %s resolves to no coverage unit — an option offered to a reader must be a verb that exists\n' "$mdisp" "${MS[$i]}"; rc=1
    elif [ "$ncov" -gt 1 ]; then
      printf 'FINDING K4 the ambiguity-set member %s of set %s covers %d coverage units; a member names exactly one verb, because a whole command is ITSELF a choice and nesting one inside another leaves the set with no readable options\n' "$mdisp" "${MS[$i]}" "$ncov"; rc=1
    else
      SETU+=( "$mkey" ); SETQ+=( "${MS[$i]}" )
    fi
  done

  # ── The K5 QUANTIFIER WIDENING, and it is load-bearing in the PERMISSIVE direction.
  #
  # K4's quantifier is AMBPARTS and stays there: a disposition never reaches that channel,
  # so K4's predicate needs no edit and gets none. K5's is the set's OPTIONS, and a
  # disposition IS one — so its identities join SETU/SETQ under a namespace-disjoint key,
  # 'DISP:<reason>', which no coverage unit can collide with because a unit key opens '/'.
  #
  # Omitting them is the naive implementation and it FAILS OPEN INTO A FALSE POSITIVE, not
  # into silence: two sets whose unit members coincide and whose dispositions differ would
  # compare equal — equal cardinality plus mutual membership — and limb 2 would report two
  # distinct rows as one. Arm GK5e is the must-NOT-fire arm over exactly that shape.
  #
  # The PREDICATES below are unchanged; only the domain they range over grows.
  local di
  for (( di=0; di<${#DR[@]}; di++ )); do
    in_list "${DS[$di]}" "${ALLSETS[@]+"${ALLSETS[@]}"}" || ALLSETS+=( "${DS[$di]}" )
    SETU+=( "DISP:${DR[$di]}" ); SETQ+=( "${DS[$di]}" )
  done

  # K5 limb 1 — an option named twice INSIDE one set.
  local -a K5SEEN=()
  for (( i=0; i<${#SETU[@]}; i++ )); do
    if in_list "${SETQ[$i]}:${SETU[$i]}" "${K5SEEN[@]+"${K5SEEN[@]}"}"; then
      printf 'FINDING K5 the declared ambiguity set %s names the option %s more than once — a choice between a thing and itself is not a choice\n' "${SETQ[$i]}" "${SETU[$i]}"; rc=1
    else
      K5SEEN+=( "${SETQ[$i]}:${SETU[$i]}" )
    fi
  done

  # K5 limb 2 — two sets denoting the SAME options. Compared AS SETS — equal cardinality plus
  # mutual membership through in_list — never by string equality, so member ORDER is not
  # graded here. Rendering order is a different surface's question.
  local sa sb same
  local -a SETIDS=() LA=() LB=()
  for (( i=0; i<${#SETQ[@]}; i++ )); do
    in_list "${SETQ[$i]}" "${SETIDS[@]+"${SETIDS[@]}"}" || SETIDS+=( "${SETQ[$i]}" )
  done
  for (( i=0; i<${#SETIDS[@]}; i++ )); do
    for (( j=i+1; j<${#SETIDS[@]}; j++ )); do
      sa="${SETIDS[$i]}"; sb="${SETIDS[$j]}"
      LA=(); LB=()
      for (( k=0; k<${#SETU[@]}; k++ )); do
        [ "${SETQ[$k]}" = "$sa" ] && { in_list "${SETU[$k]}" "${LA[@]+"${LA[@]}"}" || LA+=( "${SETU[$k]}" ); }
        [ "${SETQ[$k]}" = "$sb" ] && { in_list "${SETU[$k]}" "${LB[@]+"${LB[@]}"}" || LB+=( "${SETU[$k]}" ); }
      done
      [ "${#LA[@]}" -gt 0 ] || continue
      [ "${#LA[@]}" -eq "${#LB[@]}" ] || continue
      same=1
      for (( k=0; k<${#LA[@]}; k++ )); do in_list "${LA[$k]}" "${LB[@]+"${LB[@]}"}" || same=0; done
      for (( k=0; k<${#LB[@]}; k++ )); do in_list "${LB[$k]}" "${LA[@]+"${LA[@]}"}" || same=0; done
      if [ "$same" -eq 1 ]; then
        printf 'FINDING K5 the declared ambiguity set %s denotes the same options as set %s — two rows offering the same options are one row; fold the intents together rather than stating the choice twice\n' "$sb" "$sa"; rc=1
      fi
    done
  done

  printf 'COUNT ADDRCELLS %d\n' "${#AK[@]}"
  printf 'COUNT AMBCELLS %d\n' "${#ALLSETS[@]}"
  printf 'COUNT AMBMEMBERS %d\n' "${#MC[@]}"
  # Counted SEPARATELY from AMBMEMBERS, and that separation is the vacuity guard: AMBCELLS
  # is non-zero whether or not any disposition member exists, so a note keyed on it would
  # print "quantified over LIVE data" on a line whose disposition limb had nothing at all.
  printf 'COUNT DISPMEMBERS %d\n' "${#DR[@]}"
  printf 'COUNT DBLCOVER %d\n' "$dbl"
  printf 'COUNT CMDKEYED %d\n' "$cmdkeyed"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# enum_agree_check <records>
#
# The charter holds TWO enumerations of the same verb set in one file: Step 1's ADDRESSED
# cells and Step 2's per-verb pointer rows. They agree today by one authoring pass, and
# nothing checks it. This limb compares them as a SET DIFFERENCE IN BOTH DIRECTIONS,
# reported separately, over a population this guard already derives.
#
# NON-VACUITY IS THE POINT. A limb added while two sets already match starts green, so
# its pass proves nothing on its own: it first asserts that MORE THAN ONE enumeration was
# derived and that each is non-empty, and reports SINGLE-SOURCE rather than agreement
# when it finds only one. Two empty sets differing by nothing is not agreement.
# ─────────────────────────────────────────────────────────────────────────────────
enum_agree_check() {
  local recs="$1"
  local rc=0 line k n=0 t2
  local -a E1=() E2=()
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'ADDRKEY '*) IFS=' ' read -r _ t2 <<< "$line"; E1+=( "$t2" ) ;;
      'S2KEY '*)   IFS=' ' read -r _ t2 <<< "$line"; E2+=( "$t2" ) ;;
    esac
  done <<< "$recs"

  [ "${#E1[@]}" -gt 0 ] && n=$((n+1))
  [ "${#E2[@]}" -gt 0 ] && n=$((n+1))
  if [ "$n" -lt 2 ]; then
    printf 'FINDING S2 SINGLE-SOURCE — %d non-empty verb-set enumeration(s) derived from the charter; agreement between enumerations is not established by finding one\n' "$n"
    printf 'COUNT ENUMS %d\nCOUNT E1 %d\nCOUNT E2 %d\n' "$n" "${#E1[@]}" "${#E2[@]}"
    return 1
  fi

  for k in "${E1[@]}"; do
    in_list "$k" "${E2[@]}" || { printf 'FINDING S1 the key %s is an ADDRESSED Step-1 cell and appears in no Step-2 row\n' "$k"; rc=1; }
  done
  for k in "${E2[@]}"; do
    in_list "$k" "${E1[@]}" || { printf 'FINDING S1 the key %s appears in a Step-2 row and is no ADDRESSED Step-1 cell\n' "$k"; rc=1; }
  done

  printf 'COUNT ENUMS %d\nCOUNT E1 %d\nCOUNT E2 %d\n' "$n" "${#E1[@]}" "${#E2[@]}"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# adr4_check <adr_path> <script_path> <records>
#
# Completeness over the held invocation forms, the main() dispatch-arm staleness
# sentinel, and the cross-surface link — with NO hardcoded command map. Each §4 Command
# cell is parsed with the SAME cell grammar as Step 1, and each key must be BOTH a live
# surface key AND an ADDRESSED Step-1 key. The check therefore re-arms itself when the
# column is re-pointed, instead of freezing an answer that has already gone stale once.
#
# The two surfaces render reasons differently — §4 code-spans them, Step 1 renders them
# plain — so backticks are stripped before the enum comparison and one enum serves both.
# ─────────────────────────────────────────────────────────────────────────────────
adr4_check() {
  local adr="$1" script="$2" recs="$3"
  local rc=0 line t2 t3
  local -a SURFK=() S1K=()
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'DECL '*)    IFS=' ' read -r _ t2 t3 <<< "$line"; SURFK+=( "$t2:$t3" ) ;;
      'FILE '*)    IFS=' ' read -r _ t2 <<< "$line"; SURFK+=( "$t2" ) ;;
      'ADDRKEY '*) IFS=' ' read -r _ t2 <<< "$line"; S1K+=( "$t2" ) ;;
    esac
  done <<< "$recs"

  if [ ! -f "$adr" ]; then
    printf 'FINDING E1 the ADR path does not exist\n'
    printf 'COUNT ADR4_ROWS 0\nCOUNT ADR4_ADDR 0\nCOUNT ARMS 0\nCOUNT XLINK 0\n'
    return 1
  fi

  local in_slice=0 seen_sep=0
  local -a ROWS=()
  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$in_slice" -eq 1 ] && [[ "$line" == '#'* ]]; then in_slice=0; fi
    if [[ "$line" == '### 4. '* ]]; then in_slice=1; seen_sep=0; continue; fi
    [ "$in_slice" -eq 1 ] || continue
    [[ "$line" == '|'* ]] || continue
    if is_sep "$line"; then seen_sep=1; continue; fi
    [ "$seen_sep" -eq 1 ] || continue
    ROWS+=( "$line" )
  done < "$adr"

  local n_rows=${#ROWS[@]}
  if [ "$n_rows" -eq 0 ]; then
    printf 'FINDING E1 the ADR-007 §4 disposition table is absent or unparseable\n'; rc=1
  fi

  local -a FOUND=() ADDRF=() ADDRK=() F=()
  local row form disp reasons cellc inner r rest i
  for row in "${ROWS[@]+"${ROWS[@]}"}"; do
    IFS='|' read -r -a F <<< "$row"
    if [ "${#F[@]}" -ne 6 ]; then
      printf 'FINDING E1 MALFORMED §4 row — expected 5 columns, got %d: %.50s\n' "${#F[@]}" "$row"; rc=1; continue
    fi
    form="$(trim "${F[2]}")"; form="${form%%(*}"; form="${form//$BT/}"; form="$(trim "$form")"
    disp="$(trim "${F[3]}")"
    reasons="$(trim "${F[4]}")"
    cellc="$(trim "${F[5]}")"
    FOUND+=( "$form" )

    case "$disp" in
      ADDRESSED)
        if ! [[ "$cellc" =~ $CELL_RE ]]; then
          printf 'FINDING E8 §4 ADDRESSED Command cell fails the cell grammar: "%s" (form: %s)\n' "$cellc" "$form"; rc=1; continue
        fi
        inner="${cellc//$BT/}"
        if [ "$inner" = "${inner%% *}" ]; then r="$inner"; else r="${inner%% *}:${inner#* }"; fi
        ADDRF+=( "$form" ); ADDRK+=( "$r" )
        ;;
      EXCLUDED)
        if [ -z "$reasons" ] || [ "$reasons" = "$EMDASH" ]; then
          printf 'FINDING E2 §4 EXCLUDED form carries no reason: %s\n' "$form"; rc=1
        else
          rest="${reasons//$BT/}"
          while [ -n "$rest" ]; do
            if [[ "$rest" == *' + '* ]]; then r="${rest%% + *}"; rest="${rest#* + }"; else r="$rest"; rest=""; fi
            r="$(trim "$r")"
            in_list "$r" "${REASON_ENUM[@]}" || { printf 'FINDING E2 §4 reason not in the closed five-value enum: "%s" (form: %s)\n' "$r" "$form"; rc=1; }
          done
        fi
        if [ "$cellc" != "$EMDASH" ]; then
          printf 'FINDING E4 §4 EXCLUDED form names a command (%s) — an excluded form must be addressed by none: %s\n' "$cellc" "$form"; rc=1
        fi
        ;;
      *)
        printf 'FINDING E1 §4 disposition is neither of the two permitted values: "%s" (form: %s)\n' "$disp" "$form"; rc=1
        ;;
    esac
  done

  local e
  for e in "${EXPECTED_FORMS[@]}"; do
    in_list "$e" "${FOUND[@]+"${FOUND[@]}"}" || { printf 'FINDING E3 §4 does not disposition the invocation form: %s\n' "$e"; rc=1; }
  done
  for e in "${FOUND[@]+"${FOUND[@]}"}"; do
    in_list "$e" "${EXPECTED_FORMS[@]}" || { printf 'FINDING E3 §4 dispositions an unrecognised form: %s\n' "$e"; rc=1; }
  done

  local -a ARMS=()
  if [ ! -f "$script" ]; then
    printf 'FINDING E5 the publish script is unreadable, so the dispatch-arm sentinel cannot run\n'; rc=1
  else
    local in_main=0 in_case=0 pat t
    while IFS= read -r line || [ -n "$line" ]; do
      [[ "$line" == 'main()'* ]] && { in_main=1; continue; }
      [ "$in_main" -eq 1 ] || continue
      t="$(trim "$line")"
      [[ "$t" == 'case '* ]] && { in_case=1; continue; }
      [[ "$t" == 'esac'* ]] && { in_case=0; in_main=0; continue; }
      [ "$in_case" -eq 1 ] || continue
      [[ "$t" == *')'* ]] || continue
      pat="$(trim "${t%%)*}")"
      [ "$pat" = '*' ] && continue
      [ -n "$pat" ] || continue
      ARMS+=( "$pat" )
    done < "$script"
    for e in "${ARMS[@]+"${ARMS[@]}"}"; do
      in_list "$e" "${EXPECTED_ARMS[@]}" || { printf 'FINDING E6 STALENESS SENTINEL — unrecognised main() dispatch arm "%s". Required action: re-derive the invocation forms, update the held form and arm sets in this guard, and disposition the new form in ADR-007 §4.\n' "$e"; rc=1; }
    done
    for e in "${EXPECTED_ARMS[@]}"; do
      in_list "$e" "${ARMS[@]+"${ARMS[@]}"}" || { printf 'FINDING E6 STALENESS SENTINEL — the held main() dispatch arm "%s" is gone. Required action: re-derive the invocation forms, update the held form and arm sets in this guard, and disposition the change in ADR-007 §4.\n' "$e"; rc=1; }
    done
  fi

  local n_link=0 k
  for (( i=0; i<${#ADDRK[@]}; i++ )); do
    k="${ADDRK[$i]}"
    if ! in_list "$k" "${SURFK[@]+"${SURFK[@]}"}"; then
      printf 'FINDING E7 §4 ADDRESSED form %s names %s, which is not a key of the live command surface\n' "${ADDRF[$i]}" "$k"; rc=1; continue
    fi
    if ! in_list "$k" "${S1K[@]+"${S1K[@]}"}"; then
      printf 'FINDING E7 §4 ADDRESSED form %s names %s, which is a live surface key but no ADDRESSED Step-1 cell\n' "${ADDRF[$i]}" "$k"; rc=1; continue
    fi
    n_link=$((n_link+1))
  done

  printf 'COUNT ADR4_ROWS %d\n' "$n_rows"
  printf 'COUNT ADR4_ADDR %d\n' "${#ADDRF[@]}"
  printf 'COUNT ARMS %d\n' "${#ARMS[@]}"
  printf 'COUNT XLINK %d\n' "$n_link"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# regions_load <records> · region_of <cmd> <line>
#
# The REGION records parse_command_file emits, held as four parallel arrays, and the lookup
# over them: region_of sets RG_OWNER to the verb whose region holds that 1-based line of the
# VERB FILE, or to '-' where no region holds it. One reader for the two limbs that attribute
# a line no INV record carries — the invocation limb's whole-line code spans, and every
# construct the passphrase-value limb reads. Both run inside a command substitution, so the
# arrays live and die with the check that loaded them.
# ─────────────────────────────────────────────────────────────────────────────────
RG_C=(); RG_V=(); RG_S=(); RG_E=(); RG_OWNER='-'
regions_load() {
  local line c v s e
  RG_C=(); RG_V=(); RG_S=(); RG_E=()
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'REGION '*) IFS=' ' read -r _ c v s e _ <<< "$line"; RG_C+=( "$c" ); RG_V+=( "$v" ); RG_S+=( "$s" ); RG_E+=( "$e" ) ;;
    esac
  done <<< "$1"
}
region_of() {
  local i idx=$(( $2 - 1 ))
  RG_OWNER='-'
  for (( i=0; i<${#RG_C[@]}; i++ )); do
    if [ "${RG_C[$i]}" = "$1" ] && [ "$idx" -gt "${RG_S[$i]}" ] && [ "$idx" -lt "${RG_E[$i]}" ]; then
      RG_OWNER="${RG_V[$i]}"; return 0
    fi
  done
  return 0
}

# ─────────────────────────────────────────────────────────────────────────────────
# invocation_check <commands_dir> <records>
#
# Classifies EVERY mention of the publish script into exactly one class and asserts the
# classification is TOTAL. A mention falling into none — the script reached through a
# variable, an alias or a heredoc — is a FAIL, not a skip.
#
# WHY CLASSIFY RATHER THAN TOKEN-SEARCH. A bare-token search over this population
# RED-LIGHTS CORRECT CODE, and the predictable repair under time pressure is to weaken
# the check until it passes — which is how a guard becomes a document. The classes:
#
#   INVOCATION  the line sits INSIDE a fence — or is, whole, a single code span at fence depth
#               0, the evidence-entry rendering this surface runs as a tool call — and BEGINS
#               with the script path, optionally
#               prefixed by the ONE sanctioned engine-root token (see ENGINE_ROOT_TOK). The
#               admission is a single literal and not a class of variables: the rooted form is
#               stripped to the bare form and then parsed by the SAME code, so F1/F2/F3 still
#               grade its subcommand and its argv. That is the whole of the narrowing — a
#               rooted EXCLUDED form is still an F1, which arm GF1r proves, and any OTHER
#               variable-bearing prefix still reaches F5, which arm GF5r proves. Widening this
#               to "a variable" would retire the privilege grading on every rooted line at once
#               and the suite would stay green while doing it
#   TOOL-GRANT  the mention is enclosed in a Bash(...) grant token — on a frontmatter
#               grant line, OR rendered as a code span in a grant-inventory table. This
#               class is defined by the GRANT TOKEN and not by the frontmatter region, so
#               a grant token rendered in a body table is classified rather than reported
#               as unresolved, as a frontmatter-only rule would report it. No delivered
#               table renders one today, because the grant tables name the script and its
#               arm and spell the grant only in the frontmatter. The table half is kept for
#               a verb that renders a token there again, and arm G0f keeps it exercised
#               on a synthetic body-table row
#   PROSE       the path appears inside a markdown code span in body text
#
# The banned tokens are tested by USE, not by MENTION: the plaintext override fails on
# ASSIGNMENT or export, never on a mention, because the delivered files name it inside
# NEGATED declarations; and the argv flags fail as tokens ON AN INVOCATION LINE, because
# a flat substring ban on a two-character flag matches a correct argument-hint.
#
# ATTRIBUTION. Every invocation is attributed to the region containing it and every
# finding names (command, verb). An invocation that resolves to no region is reported as
# F6 and counted — that count is the measure that must fall to zero.
#
# THE FILE SET IS EVERY MARKDOWN FILE DIRECTLY UNDER A VERB DIRECTORY, not the verb file
# alone. A verb may bundle conduct beside its command file, and conduct a session follows is
# as much this limb's subject as the command file is: a forbidden flag or an override set
# there reaches the same session. A bundled file has no verb regions, so a finding in one
# names (command, file) instead, and its lines never join an INV record's key — an INV key
# is a line of the verb file, and a bundled file's line number could otherwise collide with
# it. Arms GF3c and GF4c plant in a bundled file and require the finding.
#
# A WRAPPED INVOCATION IS ONE LINE. Inside a fence, a line naming the script that ends in an
# unescaped backslash opens a LOGICAL line, joined by the shell's own rule, transcribed: the
# backslash and its newline are dropped and the next fenced line is appended VERBATIM, nothing
# inserted, so `--pass\` then `phrase secret` reads `--passphrase secret`, as the shell reads it.
# It stays open while each appended line also ends in an unescaped backslash; the first fenced
# line that does not, a closing fence, or the end of the file closes it. A backslash followed by
# whitespace escapes the space and continues nothing. The logical line keeps its FIRST line's
# number, which is the line an INV record is keyed on, and is parsed exactly as one physical line
# is. Every physical line still passes the F4 test as it is read, so the join is a buffer inside
# the read loop rather than a read-ahead. Arms GF3w and GF3wm plant it.
#
# F4 READS FOUR FORMS OF SETTING THE OVERRIDE, each assignment syntax, so a line that only names
# the variable stays a mention: an assignment or an append assignment, a default-assigning
# expansion, printf -v, and an export. A comparison in which the bare name, unquoted and
# unbraced, is followed by `=`, `==` or `=~` is read as a setting too, deliberately — a command
# file that compares the forbidden variable is itself suspect, and that fail-closed reading is kept
# rather than narrowed. A comparison that quotes or braces the name, or uses `!=` or `-eq`, is not
# read: the assignment pattern wants `=` next after the bare name, past any spaces, and such a
# comparison is not a setting, so no setting escapes through it. Arms GF4, GF4p, GF4d, GF4v and
# GF4x plant one form each.
F4_SET_ASSIGN='(^|[^A-Za-z0-9_])ALLOW_PLAINTEXT[[:space:]]*\+?='
F4_SET_DEFAULT='\$\{ALLOW_PLAINTEXT:?='
F4_SET_PRINTFV='(^|[^A-Za-z0-9_])printf([[:space:]]+-[^[:space:]]+)*[[:space:]]+-v[[:space:]]*ALLOW_PLAINTEXT([^A-Za-z0-9_]|$)'
F4_SET_EXPORT='export[[:space:]]+ALLOW_PLAINTEXT'
# inv_continues <line> — the line ends in an unescaped backslash: an odd run of them, nothing after.
inv_continues() {
  local s="$1" n=0
  while [ "${s%\\}" != "$s" ]; do s="${s%\\}"; n=$((n+1)); done
  [ $((n % 2)) -eq 1 ]
}
# ─────────────────────────────────────────────────────────────────────────────────
invocation_check() {
  local cdir="$1" recs="$2"
  local rc=0
  local n_men=0 n_inv=0 n_grant=0 n_prose=0 n_unc=0 n_orphan=0

  if [ ! -d "$cdir" ]; then
    printf 'FINDING A0 the commands directory does not exist\n'
    printf 'COUNT MENTIONS 0\nCOUNT INVOCATIONS 0\nCOUNT GRANTS 0\nCOUNT PROSE 0\nCOUNT UNCLASS 0\nCOUNT ORPHANINV 0\n'
    return 1
  fi

  local line t2 t3 t4
  local -a IL=() IO=()
  # The record's LAST read variable absorbs the whole remainder of the line, so a record
  # with N fields must be read into N variables — one more than the field you want, when
  # a tail follows it. Reading the 5-field INV record into four made the line-number field
  # carry the argv tail, the region lookup never matched, and every correctly-attributed
  # invocation on committed state was reported as file-granular. That is the same shape
  # as the retired transport's defect: a field silently carrying more than it names.
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'INV '*) IFS=' ' read -r _ t2 t3 t4 _ <<< "$line"; IL+=( "$t2:$t4" ); IO+=( "$t3" ) ;;
    esac
  done <<< "$recs"

  regions_load "$recs"

  local f base cmd fname where fd lno t cand bare rest sub tok found=0 i owner
  local f4form jopen jbuf jno pl pfd
  local -a ARGV=()
  for f in "$cdir"/*/*.md; do
    [ -e "$f" ] || continue
    found=1
    base="$(verb_id "$f")"; cmd="/$base"; fname="${f##*/}"
    # The verb file is named by its command alone, as it always was; a file bundled beside it
    # is named by command AND file, so a line number is never read against the wrong file.
    where="$cmd"; [ "$fname" = 'SKILL.md' ] || where="$cmd/$fname"
    lno=0; fd=0; jopen=''; jbuf=''; jno=0
    # The file is read with two newlines appended, printf '\n\n'. The first ends a last line that
    # has no newline of its own; the second is an empty line, so a logical line still open at the
    # end of the file is closed and parsed exactly as a fence would close it. A file that already
    # ends in a newline gets two empty lines; the second names no script and is passed over.
    while IFS= read -r line || [ -n "$line" ]; do
      lno=$((lno+1))
      if [[ "$line" == '```'* ]]; then fd=$((1-fd)); fi

      # F4 — one form per test, so the finding names the form it read.
      f4form=''
      if [[ "$line" =~ $F4_SET_ASSIGN ]]; then f4form='an assignment'
      elif [[ "$line" =~ $F4_SET_DEFAULT ]]; then f4form='a default-assigning expansion'
      elif [[ "$line" =~ $F4_SET_PRINTFV ]]; then f4form='printf -v'
      elif [[ "$line" =~ $F4_SET_EXPORT ]]; then f4form='an export'
      fi
      if [ -n "$f4form" ]; then
        printf 'FINDING F4 %s:%d SETS the plaintext override, through %s — ADR-007 §2 forbids it in any command file\n' "$where" "$lno" "$f4form"; rc=1
      fi

      # The logical line. pl and pfd are the line number and fence depth the rest of this loop
      # parses under: the physical line's own, or, for a joined line, its first line's.
      pl=$lno; pfd=$fd
      if [ -n "$jopen" ]; then
        if [ "$fd" -eq 0 ]; then
          line="$jbuf"; pl=$jno; pfd=1; jopen=''
        elif inv_continues "$line"; then
          jbuf="$jbuf${line%\\}"; continue
        else
          line="$jbuf$line"; pl=$jno; pfd=1; jopen=''
        fi
      elif [ "$fd" -eq 1 ] && [[ "$line" == *"$SCRIPT_REL"* ]] && inv_continues "$line"; then
        jopen=1; jbuf="${line%\\}"; jno=$lno; continue
      fi
      t="$(trim "$line")"

      case "$line" in *"$SCRIPT_REL"*) ;; *) continue ;; esac
      n_men=$((n_men+1))

      if [[ "$line" == *"Bash($SCRIPT_REL"* ]]; then n_grant=$((n_grant+1)); continue; fi
      case "$(fm_trim "$line")" in 'allowed-tools:'*|'disallowed-tools:'*) n_grant=$((n_grant+1)); continue ;; esac

      # The candidate command line: a fenced line as it stands, or the content of a line that
      # is WHOLE a single code span at fence depth 0. Any other rendering yields no candidate
      # and falls through to the PROSE test below, exactly as before.
      cand=''
      if [ "$pfd" -eq 1 ]; then
        cand="$t"
      elif [ "${#t}" -gt 2 ] && [ "${t:0:1}" = "$BT" ] && [ "${t:${#t}-1:1}" = "$BT" ]; then
        cand="${t:1:${#t}-2}"
        case "$cand" in *"$BT"*) cand='' ;; esac
      fi
      bare="$cand"; bare="${bare#\$ }"; bare="${bare#./}"; bare="$(strip_engine_root "$bare")"
      if [ -n "$cand" ] && { [ "$bare" = "$SCRIPT_REL" ] || [[ "$bare" == "$SCRIPT_REL "* ]]; }; then
        n_inv=$((n_inv+1))
        rest="$(trim "${bare#"$SCRIPT_REL"}")"
        owner='-'
        if [ "$fname" != 'SKILL.md' ]; then
          owner="$fname"
        elif [ "$pfd" -eq 1 ]; then
          for (( i=0; i<${#IL[@]}; i++ )); do
            [ "${IL[$i]}" = "$cmd:$pl" ] && owner="${IO[$i]}"
          done
        else
          region_of "$cmd" "$pl"; owner="$RG_OWNER"
        fi
        if [ "$owner" = '-' ]; then
          n_orphan=$((n_orphan+1))
          printf 'FINDING F6 %s:%d an invocation — a fenced line or a whole-line code span — resolves to no declared verb region, so a finding on it could name only the FILE and not a (command, verb) pair\n' "$cmd" "$pl"; rc=1
        fi
        IFS=' ' read -r -a ARGV <<< "$rest"
        sub=""
        for tok in "${ARGV[@]+"${ARGV[@]}"}"; do
          case "$tok" in -*) continue ;; '') continue ;; *) sub="$tok"; break ;; esac
        done
        if [ -z "$sub" ]; then
          printf 'FINDING F1 (%s, %s) at line %d invokes the publish script with no subcommand token\n' "$cmd" "$owner" "$pl"; rc=1
        elif ! in_list "$sub" "${ALLOWED_SUBS[@]}"; then
          printf 'FINDING F1 (%s, %s) at line %d invokes the EXCLUDED form "%s" — ADR-007 §4 dispositions it EXCLUDED\n' "$cmd" "$owner" "$pl" "$sub"; rc=1
        elif [ "$sub" = 'unpublish' ] && [[ "$rest" != *'--disable-pages-only'* ]]; then
          printf 'FINDING F2 (%s, %s) at line %d invokes unpublish WITHOUT the pages-only flag on the same invocation — that is the repo-delete form, which is EXCLUDED\n' "$cmd" "$owner" "$pl"; rc=1
        fi
        for tok in "${ARGV[@]+"${ARGV[@]}"}"; do
          case "$tok" in
            '--plaintext'|'--passphrase'|'--yes'|'-y')
              printf 'FINDING F3 (%s, %s) at line %d passes the forbidden flag %s on a publish-script invocation\n' "$cmd" "$owner" "$pl" "$tok"; rc=1 ;;
          esac
        done
        continue
      fi

      if [[ "$line" == *"${BT}${SCRIPT_REL}${BT}"* ]] || [[ "$line" == *"${BT}${SCRIPT_REL} "* ]]; then
        n_prose=$((n_prose+1)); continue
      fi

      n_unc=$((n_unc+1))
      printf 'FINDING F5 PARSE COVERAGE — %s:%d mentions the publish script in a shape this guard cannot resolve (variable, alias or heredoc?). An unresolved mention is a failure, not a skip\n' "$where" "$pl"; rc=1
    done < <(cat "$f"; printf '\n\n')
  done

  if [ "$found" -eq 0 ]; then
    printf 'FINDING A0 the commands directory holds no .md files\n'; rc=1
  fi
  if [ $((n_inv + n_grant + n_prose + n_unc)) -ne "$n_men" ]; then
    printf 'FINDING F5 PARSE COVERAGE — %d mentions found but %d classified\n' "$n_men" "$((n_inv+n_grant+n_prose+n_unc))"; rc=1
  fi

  printf 'COUNT MENTIONS %d\n' "$n_men"
  printf 'COUNT INVOCATIONS %d\n' "$n_inv"
  printf 'COUNT GRANTS %d\n' "$n_grant"
  printf 'COUNT PROSE %d\n' "$n_prose"
  printf 'COUNT UNCLASS %d\n' "$n_unc"
  printf 'COUNT ORPHANINV %d\n' "$n_orphan"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# passvalue_check <commands_dir> <records>
#
# THE PASSPHRASE-VALUE LIMB, on the routes F3 does not reach. F3 grades the ARGUMENT route:
# `--passphrase` on a publish-script invocation. A passphrase value has two other homes — the
# trip's `.passphrase` file and the STATICRYPT_PASSWORD variable — and a command file can
# direct a session at either without ever naming the publish script. The standing rule on
# the passphrase value admits exactly one touch of a home: the PRESENCE PROBE, which reads
# the path and never the value.
#
#   CONSTRUCT   a non-blank fenced line, or a line that is whole a single code span at fence
#               depth 0 — the two renderings this surface treats as use (see WHERE FENCE DEPTH
#               APPLIES). Read in every markdown file directly under a verb directory
#   SEGMENT     a construct split at `||`, `&&`, `|`, `;`, `$(` and the backtick, so each
#               command of a list or a substitution is graded on its own word
#   A HOME      a segment touches one when a whitespace-delimited token, with its quotes,
#               redirect and grouping characters peeled, ENDS in `.passphrase`, or when the
#               segment carries STATICRYPT_PASSWORD at all — an expansion and an assignment
#               alike
#   THE PROBE   the segment's command word is `test`, with `-r`, `-e`, `-f` or `-s` and a
#               `.passphrase` operand, or with `-z` or `-n` and an operand opening
#               "${STATICRYPT_PASSWORD. Nothing else that touches a home passes
#
# A code span with text around it is a MENTION and is never a construct, which is what lets a
# command file say in prose that it reads no passphrase value. Arm G0p holds that: over the
# conforming world it requires the two sanctioned probes counted and the prose mention not.
#
# WHAT A GREEN DOES NOT COVER: a home reached through a variable the segment does not spell,
# a rendering other than the two above, and a session's own Read of the path. The first two
# are this limb's declared residual; the third is in the coverage boundary at the top.
# ─────────────────────────────────────────────────────────────────────────────────
passvalue_check() {
  local cdir="$1" recs="$2"
  local rc=0 n_files=0 n_cons=0 n_home=0 n_probe=0

  if [ ! -d "$cdir" ]; then
    printf 'FINDING A0 the commands directory does not exist\n'
    printf 'COUNT PASSFILES 0\nCOUNT PASSCONSTRUCTS 0\nCOUNT PASSHOMES 0\nCOUNT PASSPROBES 0\n'
    return 1
  fi
  regions_load "$recs"

  local nl=$'\n' dp='$('
  local f base cmd fname owner fd lno line t cons segs seg home tok word o1 o2 probe
  local -a SW=()
  for f in "$cdir"/*/*.md; do
    [ -e "$f" ] || continue
    n_files=$((n_files+1))
    base="$(verb_id "$f")"; cmd="/$base"; fname="${f##*/}"
    lno=0; fd=0
    while IFS= read -r line || [ -n "$line" ]; do
      lno=$((lno+1))
      if [[ "$line" == '```'* ]]; then fd=$((1-fd)); continue; fi
      # A cheap gate before the fork: outside a fence only a line carrying a backtick can be
      # a construct at all.
      if [ "$fd" -eq 0 ]; then
        case "$line" in *"$BT"*) ;; *) continue ;; esac
      fi
      t="$(trim "$line")"
      cons=''
      if [ "$fd" -eq 1 ]; then
        cons="$t"
      elif [ "${#t}" -gt 2 ] && [ "${t:0:1}" = "$BT" ] && [ "${t:${#t}-1:1}" = "$BT" ]; then
        cons="${t:1:${#t}-2}"
        case "$cons" in *"$BT"*) cons='' ;; esac
      fi
      [ -n "$cons" ] || continue
      n_cons=$((n_cons+1))
      case "$cons" in *'.passphrase'*|*'STATICRYPT_PASSWORD'*) ;; *) continue ;; esac

      # Unquoted on the right-hand side deliberately: an assignment is never word-split, and
      # a quoted pattern nested inside a double-quoted expansion is not read the same way by
      # every bash this file runs under.
      segs=$cons
      segs=${segs//||/$nl}; segs=${segs//&&/$nl}; segs=${segs//|/$nl}
      segs=${segs//;/$nl}; segs=${segs//"$dp"/$nl}; segs=${segs//"$BT"/$nl}
      while IFS= read -r seg || [ -n "$seg" ]; do
        IFS=' ' read -r -a SW <<< "$seg"
        [ "${#SW[@]}" -gt 0 ] || continue
        home=''
        for tok in "${SW[@]}"; do
          # peel what wraps a path token: a redirect, quotes, and grouping characters
          while :; do
            case "$tok" in
              '<'*|'>'*|'"'*|"'"*|'('*|'{'*) tok="${tok:1}" ;;
              *'"'|*"'"|*')'|*'}'|*','|*';')  tok="${tok%?}" ;;
              *) break ;;
            esac
          done
          case "$tok" in *'.passphrase') home='.passphrase' ;; esac
        done
        if [ -z "$home" ]; then
          case "$seg" in *'STATICRYPT_PASSWORD'*) home='STATICRYPT_PASSWORD' ;; esac
        fi
        [ -n "$home" ] || continue
        n_home=$((n_home+1))

        word="${SW[0]}"; o1="${SW[1]:-}"; o2="${SW[2]:-}"
        probe=0
        if [ "$word" = 'test' ]; then
          case "$o1" in
            '-r'|'-e'|'-f'|'-s') case "$o2" in *'.passphrase'|*'.passphrase"'|*".passphrase'") probe=1 ;; esac ;;
            '-z'|'-n')           case "$o2" in '"${STATICRYPT_PASSWORD'*) probe=1 ;; esac ;;
          esac
        fi
        if [ "$probe" -eq 1 ]; then n_probe=$((n_probe+1)); continue; fi

        if [ "$fname" = 'SKILL.md' ]; then
          region_of "$cmd" "$lno"; owner="$RG_OWNER"
          [ "$owner" = '-' ] && owner="$fname"
        else
          owner="$fname"
        fi
        [[ "$word" =~ ^[A-Za-z_][A-Za-z0-9_]*= ]] && word='an assignment'
        printf 'FINDING F7 (%s, %s) at line %d directs %s at a passphrase home (%s) — CH-3 R-test limb (a), standing rule 4: only the presence probe may touch a passphrase value\n' "$cmd" "$owner" "$lno" "$word" "$home"; rc=1
      done <<< "$segs"
    done < "$f"
  done

  printf 'COUNT PASSFILES %d\n' "$n_files"
  printf 'COUNT PASSCONSTRUCTS %d\n' "$n_cons"
  printf 'COUNT PASSHOMES %d\n' "$n_home"
  printf 'COUNT PASSPROBES %d\n' "$n_probe"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# consentmark_check <root>
#
# THE CH-3 W-TEST: provenance-marking records that a value is second-hand and NEVER
# establishes consent (ADR-006). The engine's conduct is authored text, so the test is a scan
# of that text for a sentence that binds a provenance mark to consent without negating it.
# Read: every markdown file directly under a verb directory, every agent prompt, the charter
# and the guided-entry carrier — the text a session follows.
#
# THE PREDICATE, stated in full so it can be argued with rather than reverse-engineered:
#
#   1 SENTENCES  A block is a paragraph — blank-line-delimited, its lines joined — and a
#                fenced line is its own block. A block is cut after `.`, `!` or `?`, plus any
#                closing `*`, backtick, `)`, `"`, `'` or `]`, where whitespace and then an
#                uppercase letter or one of `*`, backtick, `[`, `_`, `(`, `"`, `'` follows
#   2 POPULATION a sentence carrying a mark — [OPERATOR-PROVIDED], [THIRD-PARTY], or
#                provenance mark / marks / marking, hyphenated or spaced — AND a consent word
#   3 TOKENS     the sentence split on every character outside letters, the apostrophe and
#                the hyphen, compared lowercase. No word-boundary operator anywhere
#   4 CONSENT    a token beginning `consent`, or `agree`, `agreed`, `agrees`, `agreement`. A
#                token beginning `non-consent` is a consent word negated by its own prefix
#   5 CLAUSES    the sentence split at `;`, `:`, a spaced em dash, a spaced en dash, a spaced
#                hyphen, and `, so` before a word boundary
#   6 NEGATED    one of the FIVE tokens immediately before the consent word, inside its own
#                clause, is never, not, no, nor, cannot, can't, doesn't, isn't, without or
#                neither — or the word carries the non- prefix
#   7 W1         some consent word in a population sentence is not negated
#
# The window is five because that is what the labelled cases discriminate: at six, a negation
# that opens a sentence about something else reaches a consent word it does not bind. Arm GW1e
# plants the labelled case that tells five from six — a negation six words before the consent
# word, in its own clause — and is the arm that fails if the window widens.
#
# ENGINE PARITY. The program runs under LC_ALL=C and matches the multi-byte separators and the
# curly apostrophe as literal byte strings, never inside a bracket expression, so a byte-mode
# awk and a locale-aware one read the same tokens. Arm GW1d plants the em dash and is the arm
# that fails if an engine stops reading it.
#
# WHAT A GREEN DOES NOT COVER, stated on the verdict line as well: a negation inside the
# window that does not bind the consent word reads as negated; a paraphrase outside the
# lexicon is not seen; and the subject is the authored text a session follows, not a session.
# ─────────────────────────────────────────────────────────────────────────────────
ENDASH='–'
# The curly apostrophe, U+2019, spelled by its bytes: written as a literal it reads to a
# linter as a mistyped quote, and it is the one character here that must not be retyped.
RSQUO="$(printf '\342\200\231')"
W_WINDOW=5
consentmark_check() {
  local root="$1" f out line wf wl wm wt rc=0
  local tab=$'\t'
  local -a WFL=()
  for f in "$root"/skills/*/*.md "$root"/agents/*.md "$root/CLAUDE.md" "$root/SKILL.md"; do
    [ -f "$f" ] && WFL+=( "$f" )
  done
  # The contract is conduct text every verb follows; where it has a home of its own it is graded too.
  [ "$CONTRACT_REL" = 'CLAUDE.md' ] || { [ -f "$root/$CONTRACT_REL" ] && WFL+=( "$root/$CONTRACT_REL" ); }
  # awk reads standard input when it is handed no file, so the empty set is answered here.
  if [ "${#WFL[@]}" -eq 0 ]; then
    printf 'COUNT WFILES 0\nCOUNT WSENT 0\nCOUNT WNEG 0\nCOUNT WSCAN 0\n'
    return 1
  fi
  out="$(LC_ALL=C awk -v Q="$Q" -v EM=" $EMDASH " -v EN=" $ENDASH " -v RSQ="$RSQUO" -v WIN="$W_WINDOW" '
    BEGIN {
      SEP = sprintf("%c", 1)
      SRE = "[.!?][]*`)\"" Q "]*[ \t]+[A-Z*`[_(\"" Q "]"
      TOKRE = "[^a-z" Q "-]+"
      n = split("never not no nor cannot can" Q "t doesn" Q "t isn" Q "t without neither", W, " ")
      for (i = 1; i <= n; i++) NEG[W[i]] = 1
    }
    function trim(s) { sub(/^[ \t\r]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
    function grade(sent, ln,   mark, c, nc, C, i, t, T, nt, k, j, tok, neg, lo, any, allneg, first) {
      mark = ""
      if (index(sent, "[OPERATOR-PROVIDED]")) mark = "[OPERATOR-PROVIDED]"
      else if (index(sent, "[THIRD-PARTY]")) mark = "[THIRD-PARTY]"
      else if (sent ~ /[Pp]rovenance[- ]mark/) mark = "provenance marking"
      if (mark == "") return
      c = sent
      gsub(RSQ, Q, c)
      gsub(EM, SEP, c); gsub(EN, SEP, c); gsub(/ - /, SEP, c); gsub(/[;:]/, SEP, c)
      while (match(c, /, so([^A-Za-z0-9_]|$)/)) c = substr(c, 1, RSTART - 1) SEP substr(c, RSTART + 4)
      nc = split(c, C, SEP)
      any = 0; allneg = 1; first = ""
      for (i = 1; i <= nc; i++) {
        t = tolower(C[i]); gsub(TOKRE, " ", t); t = trim(t)
        nt = split(t, T, / +/)
        for (k = 1; k <= nt; k++) {
          tok = T[k]
          if (!(tok ~ /^consent/ || tok ~ /^non-consent/ || tok == "agree" || tok == "agreed" || tok == "agrees" || tok == "agreement")) continue
          any = 1
          neg = (tok ~ /^non-/) ? 1 : 0
          if (!neg) { lo = k - WIN; if (lo < 1) lo = 1; for (j = lo; j < k; j++) if (T[j] in NEG) neg = 1 }
          if (!neg) { allneg = 0; if (first == "") first = tok }
        }
      }
      if (!any) return
      wsent++
      if (allneg) wneg++
      else printf "HIT\t%s\t%d\t%s\t%s\n", curfile, ln, mark, first
    }
    function emit(sent, pos,   k, ln) {
      nsent++
      ln = lno[1]
      for (k = 1; k <= nl; k++) if (off[k] <= pos) ln = lno[k]
      grade(sent, ln)
    }
    function flush(   s, base, m, sp, rs, rl) {
      if (buf == "") return
      s = buf; base = 1
      while (match(s, SRE)) {
        rs = RSTART; rl = RLENGTH
        m = substr(s, rs, rl); sp = match(m, /[ \t]/)
        emit(substr(s, 1, rs + sp - 2), base)
        base += rs + rl - 2
        s = substr(s, rs + rl - 1)
      }
      if (s ~ /[^ \t]/) emit(s, base)
      buf = ""; nl = 0
    }
    FNR == 1 { flush(); infence = 0; curfile = FILENAME; nfiles++ }
    {
      if (substr($0, 1, 3) == "```") { flush(); infence = !infence; next }
      t0 = trim($0)
      if (infence) { if (t0 != "") { buf = t0; nl = 1; off[1] = 1; lno[1] = FNR; flush() } next }
      if (t0 == "") { flush(); next }
      if (buf == "") { buf = t0; nl = 1; off[1] = 1; lno[1] = FNR }
      else { nl++; off[nl] = length(buf) + 2; lno[nl] = FNR; buf = buf " " t0 }
    }
    END { flush(); printf "COUNT WFILES %d\nCOUNT WSENT %d\nCOUNT WNEG %d\nCOUNT WSCAN %d\n", nfiles, wsent, wneg, nsent }
  ' "${WFL[@]}")"
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'HIT'"$tab"*)
        IFS="$tab" read -r _ wf wl wm wt <<< "$line"
        printf 'FINDING W1 %s:%d binds a provenance mark (%s) to consent (%s%s%s) with no negation in its clause — CH-3 W-test: provenance-marking records that a value is second-hand and never establishes consent (ADR-006)\n' "${wf#"$root"/}" "$wl" "$wm" "$Q" "$wt" "$Q"; rc=1 ;;
      'COUNT '*) printf '%s\n' "$line" ;;
    esac
  done <<< "$out"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# parity_check <commands_dir>
#
# PRIVILEGE PARITY OVER THE GRANT DECLARATIONS. Three properties, every one of them about what
# a file DECLARES and none about what a declaration enforces at runtime — which is the line
# this guard's own scope note draws and declines to cross. Parity of declaration is a
# declaration property, so asserting it leaves the runtime dispute exactly where it was and
# puts no gate on the open question.
#
# WHY THIS GROUP EXISTS. Nothing in this repository graded the DENYING half of a grant
# declaration. The parse-coverage classifier counts a `disallowed-tools:` line as a grant and
# says nothing whatever about its content, so a deny pattern could name a path nothing
# resolves, or be dropped outright, and every suite here would stay green. Rooting the grants
# is what made that gap load-bearing rather than theoretical: the permitting and the denying
# halves are now two strings that have to agree, and a permission matcher treats a second
# spelling of one directory as a second directory.
#
#   P1  ROOT UNIFORMITY — every frontmatter grant pattern naming a script carries the
#       sanctioned engine-root prefix, character-for-character. The denominator is DERIVED
#       from the files on every run; no count and no path is held here, so a sixth verb
#       arrives inside the population rather than outside it.
#   P2  SPELLING CLOSURE — within ONE file, across its permitting and its denying line, at
#       most one prefix spelling appears. This is why P1 alone does not close the group: a
#       partial rewrite can be green on the permitting half while the prohibition beside it
#       matches nothing, and a verb whose permit resolves and whose prohibition does not is a
#       verb with a reachable destructive arm.
#   P3  PER-VERB PARITY — the subcommand UNIVERSE for a script is the union of the subcommands
#       any verb names for it, derived from the files. For each verb carrying a grant on that
#       script, every member of the universe the verb does not PERMIT must be DENIED by that
#       verb, at the same prefix. A whole-script deny — the form carrying no subcommand —
#       satisfies every member at once. The cascade is the property worth having: a subcommand
#       entering the universe through one verb immediately obliges every other verb, so a new
#       destructive arm cannot be permitted to one and left unmentioned by the rest.
#
# EVERY VERDICT THIS GROUP REPORTS IS GATED ON A COUNT THIS FUNCTION PRODUCED, never on the
# absence of a finding. An absent population is the one outcome a finding-absence reading
# cannot distinguish from a clean one, and this group's population is exactly the thing a
# relocation of the verb surface empties.
# ─────────────────────────────────────────────────────────────────────────────────
parity_check() {
  local cdir="$1"
  local rc=0
  local n_pat=0 n_root=0 n_files=0 n_oblig=0 n_gap=0 n_mixed=0 n_univ=0

  # Pass 1 — extract every (file, role, prefix, script, subcommand) tuple the frontmatter
  # grant lines declare. Parallel indexed arrays rather than one associative array: this file
  # runs under bash 3.2 on at least one host, and a silent degradation to an empty map is the
  # shape this suite exists to refuse.
  local -a TF=() TR=() TP=() TS=() TB=()
  local f base line t infm nfence piece spec pfx rest scr sub role touches
  local -a FILES=()
  for f in "$cdir"/*/SKILL.md; do
    [ -e "$f" ] || continue
    n_files=$((n_files+1))
    base="$(verb_id "$f")"
    FILES+=( "$base" )
    infm=0; nfence=0
    while IFS= read -r line || [ -n "$line" ]; do
      if [ "$line" = '---' ]; then
        nfence=$((nfence+1))
        if [ "$nfence" -eq 1 ]; then infm=1; continue; fi
        break
      fi
      [ "$infm" -eq 1 ] || continue
      t="$(fm_trim "$line")"
      case "$t" in
        'allowed-tools:'*)    role='allow' ;;
        'disallowed-tools:'*) role='deny' ;;
        *) continue ;;
      esac
      while [[ "$line" == *'Bash('* ]]; do
        line="${line#*Bash(}"
        piece="$line"
        spec="${piece%%)*}"
        case "$spec" in *scripts/*) ;; *) continue ;; esac
        pfx="${spec%%scripts/*}"
        rest="scripts/${spec#*scripts/}"
        rest="${rest%:\*}"
        scr="${rest%% *}"
        sub='-'
        [ "$rest" != "$scr" ] && sub="$(fm_trim "${rest#"$scr"}")"
        [ -n "$pfx" ] || pfx='(bare)'
        TF+=( "$base" ); TR+=( "$role" ); TP+=( "$pfx" ); TS+=( "$scr" ); TB+=( "$sub" )
        n_pat=$((n_pat+1))
        [ "$pfx" = "$ENGINE_ROOT_TOK" ] && n_root=$((n_root+1))
      done
    done < "$f"
  done

  # ── P1. Reported per pattern, so the finding names the verb and the spelling rather than a
  # count the reader then has to locate.
  local i
  for (( i=0; i<n_pat; i++ )); do
    if [ "${TP[$i]}" != "$ENGINE_ROOT_TOK" ]; then
      printf 'FINDING P1 ROOT UNIFORMITY — /%s declares a %s grant on %s under the prefix "%s", not the sanctioned engine root. A bare or alternately-spelled path follows the invoking working directory, which is arbitrary\n' \
        "${TF[$i]}" "${TR[$i]}" "${TS[$i]}" "${TP[$i]}"
      rc=1
    fi
  done

  # ── P2. One prefix spelling per FILE, across both roles. A file carrying two is the
  # escalation shape: the permitting spelling and the denying spelling cannot both resolve.
  local v p
  local -a SEEN=()
  for v in "${FILES[@]+"${FILES[@]}"}"; do
    SEEN=()
    for (( i=0; i<n_pat; i++ )); do
      [ "${TF[$i]}" = "$v" ] || continue
      in_list "${TP[$i]}" "${SEEN[@]+"${SEEN[@]}"}" || SEEN+=( "${TP[$i]}" )
    done
    if [ "${#SEEN[@]}" -gt 1 ]; then
      n_mixed=$((n_mixed+1))
      printf 'FINDING P2 SPELLING CLOSURE — /%s carries %d distinct grant-prefix spellings (%s). A permission pattern is matched as a string, so a rooted permit beside a differently-spelled prohibition is a verb whose permit resolves and whose prohibition matches nothing\n' \
        "$v" "${#SEEN[@]}" "$(printf '%s ' "${SEEN[@]}")"
      rc=1
    fi
  done

  # ── P3. The universe is derived per script from every verb's declarations, then each verb
  # carrying a grant on that script owes a deny for each member it does not permit.
  local -a SCRIPTS=() UNIV_S=() UNIV_B=()
  for (( i=0; i<n_pat; i++ )); do
    in_list "${TS[$i]}" "${SCRIPTS[@]+"${SCRIPTS[@]}"}" || SCRIPTS+=( "${TS[$i]}" )
    if [ "${TB[$i]}" != '-' ]; then
      in_list "${TS[$i]}:${TB[$i]}" "${UNIV_S[@]+"${UNIV_S[@]}"}" || {
        UNIV_S+=( "${TS[$i]}:${TB[$i]}" ); UNIV_B+=( "${TB[$i]}" ); n_univ=$((n_univ+1));
      }
    fi
  done

  local s k whole permits denies
  for s in "${SCRIPTS[@]+"${SCRIPTS[@]}"}"; do
    for v in "${FILES[@]+"${FILES[@]}"}"; do
      # does this verb declare anything at all about this script?
      touches=0
      for (( i=0; i<n_pat; i++ )); do
        [ "${TF[$i]}" = "$v" ] && [ "${TS[$i]}" = "$s" ] && touches=1
      done
      [ "$touches" -eq 1 ] || continue
      # a whole-script deny satisfies every member of the universe at once
      whole=0
      for (( i=0; i<n_pat; i++ )); do
        [ "${TF[$i]}" = "$v" ] && [ "${TS[$i]}" = "$s" ] && [ "${TR[$i]}" = 'deny' ] && [ "${TB[$i]}" = '-' ] && whole=1
      done
      for (( k=0; k<${#UNIV_S[@]}; k++ )); do
        [ "${UNIV_S[$k]}" = "$s:${UNIV_B[$k]}" ] || continue
        permits=0; denies=0
        for (( i=0; i<n_pat; i++ )); do
          [ "${TF[$i]}" = "$v" ] && [ "${TS[$i]}" = "$s" ] && [ "${TB[$i]}" = "${UNIV_B[$k]}" ] && {
            [ "${TR[$i]}" = 'allow' ] && permits=1
            [ "${TR[$i]}" = 'deny' ]  && denies=1
          }
        done
        [ "$permits" -eq 1 ] && continue
        n_oblig=$((n_oblig+1))
        if [ "$denies" -eq 0 ] && [ "$whole" -eq 0 ]; then
          n_gap=$((n_gap+1))
          printf 'FINDING P3 PRIVILEGE PARITY — /%s does not permit "%s %s" and does not deny it either, while another verb on this surface names that subcommand. An unnamed arm of a script a verb can reach is a reachable arm\n' \
            "$v" "$s" "${UNIV_B[$k]}"
          rc=1
        fi
      done
    done
  done

  printf 'COUNT PFILES %d\n' "$n_files"
  printf 'COUNT PPAT %d\n' "$n_pat"
  printf 'COUNT PROOT %d\n' "$n_root"
  printf 'COUNT PMIXED %d\n' "$n_mixed"
  printf 'COUNT PUNIV %d\n' "$n_univ"
  printf 'COUNT POBLIG %d\n' "$n_oblig"
  printf 'COUNT PGAP %d\n' "$n_gap"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# grant_table_check <commands_dir>
#
# GROUP Q — THE GRANT TABLES. A verb that carries a grant table states, row by row, what each
# of its grants is held for (ADR-007 § 2 bound 2: every command's allowed-tools is the minimum
# for its function). Nothing graded that the table's Grant column and the frontmatter still
# name the same set: the invocation classifier's TOOL-GRANT class classifies a body-table grant
# token so that it is not reported as unresolved, and it compares nothing. This is a SEPARATE
# READER. The classifier is not touched and does not read these records.
#
# THE DERIVATION KEY. The graded set is every verb file under the verb root that carries, at
# fence depth 0, a table whose header row is `| Grant | The use that holds it |` with its
# delimiter row beneath it. The header is matched STRUCTURALLY on its two column names —
# trimmed, backtick-stripped, whitespace-collapsed and case-folded — for the reason banner rule 1
# gives for the requirement table: a re-spacing of the row must not unhook the locator. No verb
# is listed here, so a verb that adds such a table is graded on the next run with no edit to
# this file. A header row that is a CANDIDATE and not the key is Q0: that table's rows would
# otherwise be graded by nothing, and the graded set would shrink in silence. A row is a
# candidate when, in ANY column, a cell's first word BEGINS WITH the stem `grant` — `Grant`,
# `Grants`, `Grant:`, `Grant(s)`, `Granted …` — or a cell reads `The use that holds it`, so a
# header renamed, re-ordered, widened, pluralized or punctuated in either column still reaches
# Q0 through the other. The key with no delimiter row beneath it is Q0 too. Empty cells after
# the last pipe are not columns, so trailing whitespace on a header row neither unhooks the key
# nor reads as a near miss. What the recognizer CANNOT see is a header that renames BOTH
# columns away from those two forms: nothing then marks the table as a grant table, its verb
# leaves the graded set, and Q0's printed population is the only place that shows it.
#
# GQ_KEY_COLS is a HELD pair of column names, like REQ_COLS, and unlike the one-direction
# holdings the banner lists it is graded both ways: a live header is compared against it, and a
# key no live table carries any more is Q0's VACUITY rather than a pass.
#
# THE TWO SIDES, AND WHAT IS NOT PAIRED.
#   a ROW   is a data row of a graded table, from the delimiter row to the first line that does
#           not open with a pipe. Its key is the FIRST cell only, trimmed, with one enclosing
#           code span removed. A data row's Use cell is never read, so rewriting it cannot move
#           a verdict; the header's Use cell is read only to recognize the table (above).
#   a GRANT is one entry of the frontmatter's allowed-tools line(s), split on commas outside
#           parentheses, read the way group P reads the same line. A frontmatter line after
#           it that is not blank, not a comment and opens no new key continues that value; it
#           is NOT joined, and it is reported rather than read (below).
#   disallowed-tools entries are DENIALS. A denial is not held for a use, the header names the
#           use that holds a grant, and the live tables carry no row for any denial, so they are
#           read by nothing here. A row naming a denied tool is a row that pairs with no grant,
#           which is Q1.
#
# THE NORMALIZATION — stated once, here, and applied to the GRANT side only.
#   A row pairs with a grant G when the row's key equals G exactly, OR when G is a PATH-BEARING
#   Bash grant and the row's key equals key(G). G is path-bearing when it reads `Bash(<spec>)`
#   and the first word of <spec>, after a trailing `:*` is removed, contains a slash. Then
#       key(G) = <that word's last path component> [ + one space + the rest of <spec> ]
#   so `Bash(${CLAUDE_SKILL_DIR}/../../scripts/publish-trip-site.sh unpublish:*)` keys as
#   `publish-trip-site.sh unpublish`: the script and its arm, the rendering both live tables
#   use and state in their own words ("named here by script and arm, and spelled only in the
#   frontmatter above"). The row side is NEVER normalized. That one-sidedness is load-bearing: a
#   row spelling a held grant under a path the frontmatter does not carry — the bare
#   `Bash(scripts/publish-trip-site.sh update:*)` cell the corrective-residuals release removed —
#   equals neither the grant nor its key, so it is Q1 rather than silently paired. Arm GQ1 is
#   that row. A row spelling the full rooted token pairs by exact equality, so this arm grades
#   PAIRING and never prefers one rendering over the other.
#
# WHAT A GREEN DOES NOT ESTABLISH. It is a SET pairing per verb: a duplicated row, or a
#   duplicated grant, pairs; two rows whose Grant cells are swapped pair; and whether a Use
#   cell describes its own grant is not read at all. A row that does not open with a pipe at
#   column 0 — indented, or in the pipe-less form — is not a row, the convention every table
#   reader in this suite applies; the verb files carry neither form today. Two path-bearing
#   grants that share a script file name and arm under different directories pair with one
#   row. The allowed-tools value is read from the allowed-tools line itself, in its flow form.
#   A continuation — a wrapped value, or the items of a YAML block sequence — is a Q0 finding
#   and withholds Q2 rather than being read, so an entry there is reported, never paired and
#   never silently absent; whether the harness itself honours such a line is not established
#   here. A header renaming both columns away from the recognizer's two forms is not read as a
#   grant table (THE DERIVATION KEY, above). The guided-entry carrier at the engine root is not
#   a verb and declares no grant.
# ─────────────────────────────────────────────────────────────────────────────────
GQ_KEY_COLS=( 'grant' 'the use that holds it' )

# gq_cell <raw cell> — the header-cell normalization: trimmed, backtick-stripped, whitespace
# collapsed, case-folded. Forks twice, so it runs only on rows that already carry the word.
gq_cell() { local s; s="$(trim "$1")"; s="${s//$BT/}"; lower "$(collapse "$s")"; }

# gq_prefilter <row> — 0 when the row, its backticks removed, carries `grant` or `holds` in any
# case. Every row gq_header_kind can call a candidate carries one of the two, so this is a
# fork-free SUPERSET test: only a row that passes it pays for the classifier's forks.
gq_prefilter() {
  local r="${1//$BT/}"
  case "$r" in *[Gg][Rr][Aa][Nn][Tt]*|*[Hh][Oo][Ll][Dd][Ss]*) return 0 ;; esac
  return 1
}

# gq_header_kind <row> — KEY, NEAR or NONE. The row is a CANDIDATE when, in any column, a cell's
# first word begins with the stem `grant` (grant, grants, grant:, grant(s), granted …) or a cell
# reads `the use that holds it`, so a header renamed in EITHER column still reaches Q0 through the
# other. A candidate is KEY only when its cells are exactly GQ_KEY_COLS, in order, and NEAR
# otherwise. Cells after the last non-empty one are dropped, so trailing whitespace is not a column.
gq_header_kind() {
  local row="$1" c w i has=0 last=-1
  local -a F=() C=()
  if ! gq_prefilter "$row"; then printf 'NONE'; return 0; fi
  IFS='|' read -r -a F <<< "$row"
  for (( i=1; i<${#F[@]}; i++ )); do
    c="$(gq_cell "${F[$i]}")"; C+=( "$c" )
    [ -n "$c" ] && last=$(( ${#C[@]} - 1 ))
    w="${c%% *}"
    case "$w" in grant*) has=1 ;; esac
    if [ "$c" = "${GQ_KEY_COLS[1]}" ]; then has=1; fi
  done
  if [ "$has" -eq 0 ]; then printf 'NONE'; return 0; fi
  if [ "$last" -eq 1 ] && [ "${C[0]}" = "${GQ_KEY_COLS[0]}" ] && [ "${C[1]}" = "${GQ_KEY_COLS[1]}" ]; then
    printf 'KEY'
  else
    printf 'NEAR'
  fi
}

# gq_split_tools <value> — one entry per line; a comma inside parentheses does not split. One
# enclosing pair of square brackets is removed first, the flow-sequence form disallowed-tools uses.
gq_split_tools() {
  local v cur='' ch i depth=0
  v="$(fm_trim "$1")"
  case "$v" in '['*']') v="${v#\[}"; v="${v%\]}" ;; esac
  for (( i=0; i<${#v}; i++ )); do
    ch="${v:i:1}"
    case "$ch" in
      '(') depth=$((depth+1)); cur="$cur$ch" ;;
      ')') [ "$depth" -gt 0 ] && depth=$((depth-1)); cur="$cur$ch" ;;
      ',') if [ "$depth" -eq 0 ]; then
             cur="$(fm_trim "$cur")"; [ -n "$cur" ] && printf '%s\n' "$cur"; cur=''
           else cur="$cur$ch"; fi ;;
      *)   cur="$cur$ch" ;;
    esac
  done
  cur="$(fm_trim "$cur")"; [ -n "$cur" ] && printf '%s\n' "$cur"
  return 0
}

# gq_key <grant> — key(G) per the banner, or nothing when G is not a path-bearing Bash grant.
gq_key() {
  local g="$1" spec word rest=''
  case "$g" in 'Bash('*')') ;; *) return 0 ;; esac
  spec="${g#Bash(}"; spec="${spec%\)}"; spec="$(fm_trim "$spec")"; spec="${spec%:\*}"
  word="${spec%% *}"
  case "$word" in */*) ;; *) return 0 ;; esac
  [ "$word" != "$spec" ] && rest="$(fm_trim "${spec#"$word"}")"
  word="${word##*/}"
  if [ -n "$rest" ]; then printf '%s %s' "$word" "$rest"; else printf '%s' "$word"; fi
}

grant_table_check() {
  local cdir="$1"
  local f cmd line next kind cell g k i j n fd infm nfence hit ntab inat t
  local n_files=0 n_unread=0 n_verbs=0 n_rows=0 n_grants=0 n_unrow=0 n_ungrant=0 n_near=0 n_cont=0
  local -a L=() RK=() RL=() GE=() GK=()
  for f in "$cdir"/*/SKILL.md; do
    # The glob matched nothing: bash hands back the pattern itself, which is neither a file
    # nor a link. A dangling link IS a verb entry that cannot be read, and is counted as one.
    if [ ! -e "$f" ] && [ ! -L "$f" ]; then continue; fi
    cmd="/$(verb_id "$f")"
    if [ ! -r "$f" ]; then
      n_unread=$((n_unread+1)); printf 'GQUNREAD %s\n' "$cmd"; continue
    fi
    n_files=$((n_files+1))
    L=()
    while IFS= read -r line || [ -n "$line" ]; do L+=( "$line" ); done < "$f"
    n=${#L[@]}

    # ── the rows of every graded table in this file, and the header near-misses
    RK=(); RL=(); fd=0; ntab=0
    for (( i=0; i<n; i++ )); do
      line="${L[$i]}"
      if [[ "$line" == '```'* ]]; then fd=$((1-fd)); continue; fi
      [ "$fd" -eq 0 ] || continue
      [[ "$line" == '|'* ]] || continue
      # the fork-free pre-filter, so only a row carrying either word pays for the classifier
      gq_prefilter "$line" || continue
      kind="$(gq_header_kind "$line")"
      [ "$kind" != 'NONE' ] || continue
      next=''; [ $((i+1)) -lt "$n" ] && next="${L[$((i+1))]}"
      if [ "$kind" = 'NEAR' ]; then
        if is_sep "$next"; then
          n_near=$((n_near+1))
          printf 'FINDING Q0 %s:%d carries a table whose header names a Grant-stemmed column or the Use column and is not the derivation key, so its rows are graded by nothing: "%.90s"\n' "$cmd" $((i+1)) "$line"
        fi
        continue
      fi
      if ! is_sep "$next"; then
        n_near=$((n_near+1))
        printf 'FINDING Q0 %s:%d carries the grant-table header with no delimiter row beneath it, so no table is read and its rows are graded by nothing: "%.90s"\n' "$cmd" $((i+1)) "$line"
        continue
      fi
      ntab=$((ntab+1))
      for (( j=i+2; j<n; j++ )); do
        [[ "${L[$j]}" == '|'* ]] || break
        cell="${L[$j]#|}"; cell="${cell%%|*}"; cell="$(trim "$cell")"
        case "$cell" in
          "$BT"*"$BT") k="${cell#"$BT"}"; k="${k%"$BT"}"
                       case "$k" in *"$BT"*) ;; *) cell="$k" ;; esac ;;
        esac
        RK+=( "$cell" ); RL+=( $((j+1)) )
      done
      i=$((j-1))
    done
    [ "$ntab" -gt 0 ] || continue
    n_verbs=$((n_verbs+1))

    # ── the grants: every allowed-tools line of the frontmatter, read as group P reads it. A line
    # after one that is not blank, not a comment and opens no new key at column 0 CONTINUES that
    # value — a wrapped line, or a YAML block sequence's items. It is NOT joined: it is Q0, and its
    # count withholds Q2, whose grant population it leaves unfinished.
    GE=(); GK=(); infm=0; nfence=0; inat=0
    for (( i=0; i<n; i++ )); do
      line="${L[$i]}"
      if [ "$line" = '---' ]; then
        nfence=$((nfence+1))
        if [ "$nfence" -eq 1 ]; then infm=1; continue; fi
        break
      fi
      [ "$infm" -eq 1 ] || continue
      if [ "$inat" -eq 1 ] && ! [[ "$line" =~ ^[[:alnum:]_-]+: ]]; then
        t="$(fm_trim "$line")"
        case "$t" in
          ''|'#'*) ;;
          *) n_cont=$((n_cont+1))
             printf 'FINDING Q0 %s:%d continues its allowed-tools value on a following line, which this reader does not join, so a grant there is read by nothing and the grant-to-row direction is withheld: "%.90s"\n' "$cmd" $((i+1)) "$t" ;;
        esac
        continue
      fi
      inat=0
      line="$(fm_trim "$line")"
      case "$line" in 'allowed-tools:'*) inat=1 ;; *) continue ;; esac
      while IFS= read -r g || [ -n "$g" ]; do
        [ -n "$g" ] || continue
        GE+=( "$g" ); GK+=( "$(gq_key "$g")" )
      done <<< "$(gq_split_tools "${line#allowed-tools:}")"
    done

    # ── Q1: every row pairs with some grant
    for (( i=0; i<${#RK[@]}; i++ )); do
      hit=0
      for (( j=0; j<${#GE[@]}; j++ )); do
        if [ "${RK[$i]}" = "${GE[$j]}" ]; then hit=1; break; fi
        if [ -n "${GK[$j]}" ] && [ "${RK[$i]}" = "${GK[$j]}" ]; then hit=1; break; fi
      done
      if [ "$hit" -eq 0 ]; then
        n_unrow=$((n_unrow+1))
        printf 'FINDING Q1 %s:%d the grant-table row "%s" names no allowed-tools entry of this verb — a row pairs with an entry it spells exactly, or with a path-bearing Bash entry by that script'"'"'s file name and arm\n' "$cmd" "${RL[$i]}" "${RK[$i]}"
      fi
    done

    # ── Q2: every grant pairs with some row
    for (( j=0; j<${#GE[@]}; j++ )); do
      hit=0
      for (( i=0; i<${#RK[@]}; i++ )); do
        if [ "${RK[$i]}" = "${GE[$j]}" ]; then hit=1; break; fi
        if [ -n "${GK[$j]}" ] && [ "${RK[$i]}" = "${GK[$j]}" ]; then hit=1; break; fi
      done
      if [ "$hit" -eq 0 ]; then
        n_ungrant=$((n_ungrant+1))
        if [ -n "${GK[$j]}" ]; then
          printf 'FINDING Q2 %s the allowed-tools entry "%s" has no grant-table row — a row naming "%s" (its script and arm) or the entry itself would pair it\n' "$cmd" "${GE[$j]}" "${GK[$j]}"
        else
          printf 'FINDING Q2 %s the allowed-tools entry "%s" has no grant-table row naming it\n' "$cmd" "${GE[$j]}"
        fi
      fi
    done

    n_rows=$((n_rows + ${#RK[@]})); n_grants=$((n_grants + ${#GE[@]}))
    printf 'GTAB %s %d %d\n' "$cmd" "${#RK[@]}" "${#GE[@]}"
  done
  printf 'COUNT GQFILES %d\n' "$n_files"
  printf 'COUNT GQUNREAD %d\n' "$n_unread"
  printf 'COUNT GQVERBS %d\n' "$n_verbs"
  printf 'COUNT GQROWS %d\n' "$n_rows"
  printf 'COUNT GQGRANTS %d\n' "$n_grants"
  printf 'COUNT GQUNROW %d\n' "$n_unrow"
  printf 'COUNT GQUNGRANT %d\n' "$n_ungrant"
  printf 'COUNT GQNEAR %d\n' "$n_near"
  printf 'COUNT GQCONT %d\n' "$n_cont"
  return 0
}

# gq_tables <grant_table_check output> — "/verb (R rows, G grants)" joined, for a PASS line.
gq_tables() {
  local out="$1" line t2 t3 t4 acc=''
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'GTAB '*) IFS=' ' read -r _ t2 t3 t4 <<< "$line"; acc="${acc:+$acc, }$t2 ($t3 rows, $t4 grants)" ;;
    esac
  done <<< "$out"
  printf '%s' "$acc"
}

# ── The three verdicts. Each renders EXACTLY ONE verdict and calls grant_table_check ITSELF, so
# removing that function removes the evidence and must flip the verdict to one FAIL — the
# property md_flips grades at the end of group MD. Every limb before the PASS is a FAIL, and
# every PASS is gated on counts the subject produced, never on the absence of a finding.
gq_assert_anchor() {   # Q0 — the graded set, derived from the tree
  local out nf nu nv nn nc tabs
  out="$(grant_table_check "$1")"
  nf="$(getcount "$out" GQFILES)"; nu="$(getcount "$out" GQUNREAD)"
  nv="$(getcount "$out" GQVERBS)"; nn="$(getcount "$out" GQNEAR)"; nc="$(getcount "$out" GQCONT)"
  tabs="$(gq_tables "$out")"
  if [ -z "$nf" ] || [ -z "$nu" ] || [ -z "$nv" ] || [ -z "$nn" ] || [ -z "$nc" ]; then
    FAIL "Q0: NO SUBJECT — grant_table_check emitted no population count, so no verb file was read for a grant table"
  elif [ "$nu" -ne 0 ]; then
    FAIL "Q0: DEGRADED — ${nu} verb file(s) could not be read, so the graded set is UNMEASURED rather than derived. This is not a clean result"
  elif [ "$nf" -le 0 ]; then
    FAIL "Q0: VACUITY — the verb root holds no readable verb file, so no grant table can be found and neither direction below grades anything"
  elif [ "$nn" -ne 0 ]; then
    FAIL "Q0: ${nn} table(s) whose header carries a Grant-stemmed column or the Use column are not the derivation key, or carry no delimiter row — their rows are graded by nothing and the graded set shrinks in silence. Render the header as | Grant | The use that holds it | with its delimiter row"
    show "$out" 'Q0'
  elif [ "$nc" -ne 0 ]; then
    FAIL "Q0: ${nc} frontmatter line(s) continue a graded verb's allowed-tools value past the allowed-tools line, and this reader does not join them — a grant there pairs with nothing and is checked by nothing, so Q2 is withheld. Keep each verb's allowed-tools value on its one line"
    show "$out" 'Q0'
  elif [ "$nv" -le 0 ]; then
    FAIL "Q0: VACUITY — ${nf} verb file(s) read and none carries a table headed | Grant | The use that holds it |, so there is no pairing to grade. A release that retires the grant tables retires this group with them; it does not leave it reading as coverage"
  else
    PASS "Q0: DERIVED — ${nv} of ${nf} verb file(s) carry a table headed | Grant | The use that holds it | at fence depth 0 [ ${tabs} ]; the set is read off the tree on this run, and a verb that adds such a table is graded with no edit to this file. WHAT WAS CHECKED, AND NO MORE: at fence depth 0 no row opening with a pipe, with a delimiter row beneath it, carries a cell whose first word begins with 'grant' or a cell reading 'the use that holds it' without being the key; the key never stands without its delimiter row; and no graded verb's allowed-tools value runs onto a following line. A header renaming BOTH columns away from those two forms is not recognized as a grant table, so its verb would leave this count rather than fail it"
  fi
}

gq_assert_rows() {     # Q1 — every row pairs with a grant
  local out nu nv nr ng nx
  out="$(grant_table_check "$1")"
  nu="$(getcount "$out" GQUNREAD)"; nv="$(getcount "$out" GQVERBS)"
  nr="$(getcount "$out" GQROWS)";   ng="$(getcount "$out" GQGRANTS)"; nx="$(getcount "$out" GQUNROW)"
  if [ -z "$nu" ] || [ -z "$nv" ] || [ -z "$nr" ] || [ -z "$ng" ] || [ -z "$nx" ]; then
    FAIL "Q1: NO SUBJECT — grant_table_check emitted no pairing counts, so no row was compared"
  elif [ "$nu" -ne 0 ]; then
    FAIL "Q1: VERDICT WITHHELD — ${nu} verb file(s) could not be read (Q0 names the cause); a pairing verdict over the readable remainder would state the clean result over an unmeasured population"
  elif [ "$nv" -le 0 ] || [ "$nr" -le 0 ]; then
    FAIL "Q1: VACUITY — ${nv} graded verb(s) and ${nr} grant-table row(s): the row-to-grant direction quantified over nothing"
  elif [ "$nx" -ne 0 ]; then
    FAIL "Q1: ${nx} of ${nr} grant-table row(s) name no allowed-tools entry of their own verb"
    show "$out" 'Q1'
  else
    PASS "Q1: ROW -> GRANT — all ${nr} grant-table row(s) across ${nv} verb(s) pair with an allowed-tools entry of their own verb, against ${ng} entries read. A row pairs by exact spelling, or a path-bearing Bash grant by its script's file name and arm; the row side is never normalized. Controls: GQ1, GQ4, GQ6 and GQ9 fire in group GQ, GQ7 stays silent, and GQL shows both under C and under a UTF-8 locale"
  fi
}

gq_assert_grants() {   # Q2 — every grant pairs with a row
  local out nu nv nr ng nx nc
  out="$(grant_table_check "$1")"
  nu="$(getcount "$out" GQUNREAD)"; nv="$(getcount "$out" GQVERBS)"
  nr="$(getcount "$out" GQROWS)";   ng="$(getcount "$out" GQGRANTS)"; nx="$(getcount "$out" GQUNGRANT)"
  nc="$(getcount "$out" GQCONT)"
  if [ -z "$nu" ] || [ -z "$nv" ] || [ -z "$nr" ] || [ -z "$ng" ] || [ -z "$nx" ] || [ -z "$nc" ]; then
    FAIL "Q2: NO SUBJECT — grant_table_check emitted no pairing counts, so no grant was compared"
  elif [ "$nu" -ne 0 ]; then
    FAIL "Q2: VERDICT WITHHELD — ${nu} verb file(s) could not be read (Q0 names the cause); a pairing verdict over the readable remainder would state the clean result over an unmeasured population"
  elif [ "$nc" -ne 0 ]; then
    FAIL "Q2: VERDICT WITHHELD — ${nc} line(s) continue a graded verb's allowed-tools value and are unread (Q0 names them), so the grant population is unfinished; a grant-to-row verdict over the entries that were read would state the clean result over an unmeasured one"
  elif [ "$nv" -le 0 ] || [ "$ng" -le 0 ]; then
    FAIL "Q2: VACUITY — ${nv} graded verb(s) and ${ng} allowed-tools entr(ies): the grant-to-row direction quantified over nothing"
  elif [ "$nx" -ne 0 ]; then
    FAIL "Q2: ${nx} of ${ng} allowed-tools entr(ies) of a graded verb have no grant-table row"
    show "$out" 'Q2'
  else
    PASS "Q2: GRANT -> ROW — all ${ng} allowed-tools entr(ies) of ${nv} graded verb(s) are named by a row of their own verb's grant table (${nr} rows read). The grant side is read in full — every entry of every allowed-tools line, with no graded verb continuing that value onto a line this reader would not join — so a grant added with nothing removed is found. disallowed-tools entries are denials and are not paired. Controls: GQ2, GQ3, GQ4 and GQ6 fire in group GQ, GQ8 withholds, GQ7 stays silent, and GQL shows both under C and under a UTF-8 locale"
  fi
}

# ─────────────────────────────────────────────────────────────────────────────────
# readonly_check <records> <key...> -- <adjudicated-verb...>
# ─────────────────────────────────────────────────────────────────────────────────
readonly_check() {
  local recs="$1"; shift
  local -a KEYS=() ADJ=()
  local seendash=0 a
  for a in "$@"; do
    if [ "$a" = '--' ]; then seendash=1; continue; fi
    if [ "$seendash" -eq 0 ]; then KEYS+=( "$a" ); else ADJ+=( "$a" ); fi
  done

  local rc=0 line k v t2 t3 t4
  local -a INVK=() LIVE=()
  # See the note in invocation_check: the last read variable absorbs the remainder, so an
  # invocation record must be read into one variable PER FIELD, or the owner field holds the
  # owner plus everything after it. DECL has exactly three fields.
  #
  # The limb reads ANYINV — ANY engine script on a fenced line — not INV, which is the publish
  # script alone. A region declared read-only runs no script at all, so an invocation of any of
  # them in one is the finding; narrowing the population to one script would let every other
  # script through the very region this limb exists to keep clean.
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'ANYINV '*) IFS=' ' read -r _ t2 t3 t4 _ <<< "$line"; [ "$t3" != '-' ] && INVK+=( "$t2:$t3" ) ;;
      'DECL '*)   IFS=' ' read -r _ t2 t3 <<< "$line"; [ "$t2" = "$READONLY_OF_COMMAND" ] && LIVE+=( "$t3" ) ;;
    esac
  done <<< "$recs"

  for k in "${KEYS[@]+"${KEYS[@]}"}"; do
    if in_list "$k" "${INVK[@]+"${INVK[@]}"}"; then
      printf 'FINDING R1 the declared read-only key %s carries a fenced script invocation in its own region\n' "$k"; rc=1
    fi
  done

  for v in "${LIVE[@]+"${LIVE[@]}"}"; do
    in_list "$v" "${ADJ[@]+"${ADJ[@]}"}" || { printf 'FINDING R2 MEMBERSHIP-DELTA SENTINEL — %s declares the verb "%s", which was not present when the read-only set was adjudicated. Required action: re-adjudicate the read-only set.\n' "$READONLY_OF_COMMAND" "$v"; rc=1; }
  done
  for v in "${ADJ[@]+"${ADJ[@]}"}"; do
    in_list "$v" "${LIVE[@]+"${LIVE[@]}"}" || { printf 'FINDING R2 MEMBERSHIP-DELTA SENTINEL — the verb "%s" was present when the read-only set was adjudicated and %s no longer declares it. Required action: re-adjudicate the read-only set.\n' "$v" "$READONLY_OF_COMMAND"; rc=1; }
  done

  # --- the CANDIDATE population, so R1's non-vacuity is DERIVED rather than assumed.
  # A limb can only fire where a region-attributed record shares its command with the
  # declared read-only key set; records of any other command are not near-misses, they are
  # outside the quantifier. Counting all records instead would report a limb as live while
  # nothing it could match exists — which is how this arm read as covered while both of
  # its limbs were vacuous on committed state.
  local rocinv=0
  for k in "${INVK[@]+"${INVK[@]}"}"; do
    case "$k" in "$READONLY_OF_COMMAND":*) rocinv=$((rocinv+1)) ;; esac
  done

  printf 'COUNT ROKEYS %d\n' "${#KEYS[@]}"
  printf 'COUNT ROLIVE %d\n' "${#LIVE[@]}"
  printf 'COUNT ROCINV %d\n' "$rocinv"
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# preexec_check <file...>
#
# GROUP I — THE RETIRED PRE-EXECUTION CARRIER STAYS RETIRED. A line opening with a bang and a
# backtick is the harness pre-execution rendering — ADR-007's § Context describes it as running
# before the model sees the prompt — and it is the carrier the charter retired corpus-wide. R1's
# pre-execution limb used to test for it, over read-only regions
# only, and was retired when its population fell to zero; the successor it named did not catch the
# line at all. This is the successor that does, over a wider surface than that limb had: EVERY
# line of every verb file, and the guided-entry carrier at the engine root — the one surface the
# model can reach unprompted, and one that sits outside the verb directory every per-file glob in
# this suite reads.
#
# The predicate is the retired limb's, byte for byte: column 0, fence depth 0, a bang then a
# backtick. A fenced line is an example, as it is for every other depth-0 rule here.
#
# SCOPE, stated rather than left to be inferred from a green: the line-opening rendering is what
# the retired carrier used and what is graded. The same two characters mid-line or inside a fence
# are not graded here, and this assertion claims nothing about whether the harness expands them.
#
# It reads files and writes nothing. Unreadable inputs are COUNTED rather than skipped, so a path
# that vanished reads as a subject that was not examined rather than as a clean one.
# ─────────────────────────────────────────────────────────────────────────────────
preexec_check() {
  local f line fd lno rel scanned=0 files=0 missing=0 hits=0
  for f in "$@"; do
    if [ ! -r "$f" ]; then missing=$((missing+1)); continue; fi
    files=$((files+1)); fd=0; lno=0
    rel="${f#"$ROOT"/}"
    while IFS= read -r line || [ -n "$line" ]; do
      lno=$((lno+1))
      if [[ "$line" == '```'* ]]; then fd=$((1-fd)); continue; fi
      [ "$fd" -eq 0 ] || continue
      scanned=$((scanned+1))
      if [[ "$line" == '!'"$BT"* ]]; then
        hits=$((hits+1))
        printf 'FINDING I1 %s:%d opens with a bang and a backtick at fence depth 0 — the harness pre-execution rendering this corpus retired. Re-express it as a read the agent runs under the charter contract, or delete it\n' "$rel" "$lno"
      fi
    done < "$f"
  done
  printf 'COUNT PXFILES %d\n' "$files"
  printf 'COUNT PXMISSING %d\n' "$missing"
  printf 'COUNT PXLINES %d\n' "$scanned"
  printf 'COUNT PXHITS %d\n' "$hits"
  return 0
}

# ─────────────────────────────────────────────────────────────────────────────────
# inference_check <records> <carrier-path>
#
# GROUP C — THE JOIN. Three surfaces in this repository each state an arm's side, and until
# this function existed NO assertion bound any pair of them: the verb's own read-declaration
# block states the three declared negatives (the SOURCE); the charter's Step-1 Action cell
# renders the entry-class marker; and B7 grades that a marker is THERE without grading that it
# is RIGHT. C1 closes that gap — for every coverage unit, the side derived from the source must
# equal the marker rendered in the routing map, as a set difference empty in BOTH directions.
#
# NO LIST ON EITHER SIDE. Both sides are read live from the record stream. A held membership
# list on either side would make the join agree with whatever it was handed, which is the exact
# failure this assertion exists to detect, and it would break under verb growth.
#
# GROUP CE — THE CARRIER. The guided-entry surface sits at the ENGINE ROOT, outside the verb
# directory both suites glob, so no pre-existing group reads it at all. Its assertions are
# net-new rather than an extension of an existing group's quantifier.
# ─────────────────────────────────────────────────────────────────────────────────
inference_check() {
  local recs="$1" carrier="$2"
  local rc=0 line t2 t3 t4 rrec
  local -a NK=() NB=() GK=() GC=() PC=() PV=() CFK=() DK=() DKC=() FILES=() RLC=() RLV=() RUC=() RUT=()
  # ── The two SET channels, read here for C6 and for nothing else. They are the same records
  # coverage_check reads, off the same stream, parsed field for field the same way — the set
  # ordinal, then the member. This function does not re-derive them and holds no second copy:
  # what it adds is the SIDE of each unit member, which it already derives for C1 and C2 from
  # NK/NB, so the composition rule is the existing side function quantified over a set's
  # membership rather than a second notion of what a member is.
  local -a MS=() MC=() MV=() DS=()

  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'RULE '*)    rrec="${line#RULE }"; RUC+=( "${rrec%% *}" ); RUT+=( "${rrec#* }" ) ;;
      'NEG '*)     IFS=' ' read -r _ t2 t3 t4 <<< "$line"; NK+=( "$t2:$t3" ); NB+=( "$t4" ) ;;
      'GRADE '*)   IFS=' ' read -r _ t2 t3 t4 <<< "$line"
                   if [ "$t3" = '-' ]; then GK+=( "$t2" ); else GK+=( "$t2:$t3" ); fi; GC+=( "$t4" ) ;;
      'POSTURE '*) IFS=' ' read -r _ t2 t3 <<< "$line"; PC+=( "$t2" ); PV+=( "$t3" ) ;;
      'CONFIRM '*) IFS=' ' read -r _ t2 t3 <<< "$line"; CFK+=( "$t2:$t3" ) ;;
      'DECL '*)    IFS=' ' read -r _ t2 t3 <<< "$line"; DK+=( "$t2:$t3" ); DKC+=( "$t2" ) ;;
      'FILE '*)    IFS=' ' read -r _ t2 <<< "$line"; FILES+=( "$t2" ) ;;
      'ROLE '*)    IFS=' ' read -r _ t2 t3 <<< "$line"; RLC+=( "$t2" ); RLV+=( "$t3" ) ;;
      # Four fields into four variables, three into three — the transport rule this file states
      # at invocation_check, applied here exactly as coverage_check applies it to the same two
      # records. C6 reads a disposition member's SET ORDINAL and never its reason, so the reason
      # field is discarded rather than read into a variable that nothing consults.
      'AMBPARTS '*)  IFS=' ' read -r _ t2 t3 t4 <<< "$line"; MS+=( "$t2" ); MC+=( "$t3" ); MV+=( "$t4" ) ;;
      'DISPPARTS '*) IFS=' ' read -r _ t2 t3 <<< "$line"; DS+=( "$t2" ) ;;
    esac
  done <<< "$recs"

  # --- the coverage-unit enumeration, derived by the SAME rule coverage_check applies:
  # a command declaring no verb is itself a unit, and every declared verb is one.
  local -a UNITS=()
  local f has i j k
  for f in "${FILES[@]+"${FILES[@]}"}"; do
    has=0
    for (( i=0; i<${#DKC[@]}; i++ )); do [ "${DKC[$i]}" = "$f" ] && has=1; done
    [ "$has" -eq 0 ] && UNITS+=( "$f" )
  done
  for k in "${DK[@]+"${DK[@]}"}"; do UNITS+=( "$k" ); done

  # ── C0 — the population, the three component counts, and BOTH control arms.
  # This is the denominator every later assertion reports against, so it is computed and
  # printed BEFORE anything branches on the side function.
  local nblocks="${#NK[@]}" nw=0 nd=0 no=0 nadm=0 nret=0
  for (( i=0; i<nblocks; i++ )); do
    [ $(( NB[i] & 4 )) -ne 0 ] && nw=$((nw+1))
    [ $(( NB[i] & 2 )) -ne 0 ] && nd=$((nd+1))
    [ $(( NB[i] & 1 )) -ne 0 ] && no=$((no+1))
    if [ "${NB[$i]}" -eq 7 ]; then nadm=$((nadm+1)); else nret=$((nret+1)); fi
  done

  # The ARMS. The recogniser is run over a synthetic block that declares all three, over a
  # near-miss that declares the POSITIVE of each beside a word carrying a negative only as its
  # SUFFIX, and over a block declaring the first two negatives beside "runs no script" with NO
  # effect clause — in the same process and through the same normalisation the live scan uses. A
  # sensitivity arm that does not fire makes every count above unusable, and the group reports the
  # probe broken rather than the corpus clean. The third arm is the must-NOT-ADMIT one: it has to
  # derive the first two limbs and not the third, because an arm that never declared the effect is
  # retained under the fail-closed rule, and a recogniser admitting it is reading the superseded
  # runs-no-script predicate.
  local sens_blk sens_bi=0 spec_blk spec_bi=0 noef_blk noef_bi=0
  sens_blk="$(neg_norm '**Reads:** nothing. It **writes nothing**, **dispatches no agent**, and performs no act whose effect lands outside the trip own files.')"
  [[ "$sens_blk" =~ $NEG_W_RE ]] && sens_bi=$((sens_bi+4))
  [[ "$sens_blk" =~ $NEG_D_RE ]] && sens_bi=$((sens_bi+2))
  [[ "$sens_blk" =~ $NEG_O_RE ]] && sens_bi=$((sens_bi+1))
  spec_blk="$(neg_norm '**Reads:** the log. It writes the file, dispatches an agent, reaches the network, and overwrites nothing it did not create.')"
  [[ "$spec_blk" =~ $NEG_W_RE ]] && spec_bi=$((spec_bi+4))
  [[ "$spec_blk" =~ $NEG_D_RE ]] && spec_bi=$((spec_bi+2))
  [[ "$spec_blk" =~ $NEG_O_RE ]] && spec_bi=$((spec_bi+1))
  noef_blk="$(neg_norm '**Reads:** the file. It writes nothing, runs no script and dispatches no agent.')"
  [[ "$noef_blk" =~ $NEG_W_RE ]] && noef_bi=$((noef_bi+4))
  [[ "$noef_blk" =~ $NEG_D_RE ]] && noef_bi=$((noef_bi+2))
  [[ "$noef_blk" =~ $NEG_O_RE ]] && noef_bi=$((noef_bi+1))

  if [ "$nblocks" -eq 0 ]; then
    printf 'FINDING C0 the per-arm read-declaration population is EMPTY — the side function has nothing to quantify over and every later assertion in this group would be vacuously true\n'; rc=1
  fi
  if [ "$sens_bi" -ne 7 ]; then
    printf 'FINDING C0 BROKEN PROBE — the sensitivity arm ran the three-negative recogniser over a block declaring all three and derived %d of 7. The recogniser does not recognise its own subject, so the admitted set below is unusable and is NOT a statement that the corpus declares nothing\n' "$sens_bi"; rc=1
  fi
  if [ "$spec_bi" -ne 0 ]; then
    printf 'FINDING C0 BROKEN PROBE — the specificity arm ran the recogniser over a block declaring the POSITIVE of each negative, beside a word carrying a negative only as its suffix, and derived %d rather than 0. A recogniser that matches the affirmation, or reads a longer word as the negative it ends in, cannot separate an admitted arm from a writing one\n' "$spec_bi"; rc=1
  fi
  if [ "$noef_bi" -ne 6 ]; then
    printf 'FINDING C0 the recogniser derived %d of 7 over a block declaring writes-nothing, runs-no-script and dispatches-no-agent with NO effect clause, where 6 is required — the first two limbs and not the third. At 7 it reads runs-no-script as the third negative, which ADR-007 § 1 states as an effect predicate, so the admitted set below would hold arms that never declared the effect\n' "$noef_bi"; rc=1
  fi

  printf 'COUNT CNOEFF %d\n' "$noef_bi"
  printf 'COUNT CBLOCKS %d\n' "$nblocks"
  printf 'COUNT CNEGW %d\n' "$nw"
  printf 'COUNT CNEGD %d\n' "$nd"
  printf 'COUNT CNEGO %d\n' "$no"
  printf 'COUNT CADMIT %d\n' "$nadm"
  printf 'COUNT CRETAIN %d\n' "$nret"
  printf 'COUNT CSENS %d\n' "$sens_bi"
  printf 'COUNT CSPEC %d\n' "$spec_bi"
  printf 'COUNT CUNITS %d\n' "${#UNITS[@]}"

  # ── C4 — TOTALITY. Every coverage unit must resolve to exactly one side, which requires the
  # side function to be DEFINED on it: a unit carrying no read-declaration block has no source
  # to derive a side from, and a unit carrying more than one record would resolve to two.
  local n_nosrc=0 hits
  for k in "${UNITS[@]+"${UNITS[@]}"}"; do
    hits=0
    for (( i=0; i<nblocks; i++ )); do [ "${NK[$i]}" = "$k" ] && hits=$((hits+1)); done
    if [ "$hits" -eq 0 ]; then
      n_nosrc=$((n_nosrc+1))
      printf 'FINDING C4 the coverage unit "%s" carries no read-declaration block, so the side function is UNDEFINED on it — it resolves to neither side rather than to exactly one\n' "$k"; rc=1
    elif [ "$hits" -gt 1 ]; then
      printf 'FINDING C4 the coverage unit "%s" carries %d read-declaration records — it resolves to more than one side\n' "$k" "$hits"; rc=1
    fi
  done
  printf 'COUNT CNOSRC %d\n' "$n_nosrc"

  # ── C1 — THE JOIN, as a set difference in BOTH directions.
  local n_j1=0 n_j2=0 src
  for (( i=0; i<${#GK[@]}; i++ )); do
    src=''
    for (( j=0; j<nblocks; j++ )); do
      if [ "${NK[$j]}" = "${GK[$i]}" ]; then
        if [ "${NB[$j]}" -eq 7 ]; then src='ADMIT'; else src='RETAIN'; fi
        break
      fi
    done
    [ -n "$src" ] || continue
    if [ "$src" = 'ADMIT' ] && [ "${GC[$i]}" != 'ADMIT' ]; then
      n_j1=$((n_j1+1))
      printf 'FINDING C1 "%s" declares all three negatives in its own block, so the rule ADMITS it — and the routing map renders it %s. The marker disagrees with its source\n' "${GK[$i]}" "${GC[$i]}"; rc=1
    elif [ "$src" = 'RETAIN' ] && [ "${GC[$i]}" = 'ADMIT' ]; then
      n_j2=$((n_j2+1))
      printf 'FINDING C1 the routing map renders "%s" INFERENCE-ADMITTED, and its own block does NOT declare all three negatives. A property nobody has declared is not one this rule may assume\n' "${GK[$i]}"; rc=1
    fi
  done
  printf 'COUNT CJ1 %d\n' "$n_j1"
  printf 'COUNT CJ2 %d\n' "$n_j2"

  # ── C6 — SET COMPOSITION, FAIL-CLOSED. The inference line quantified over a SET's membership
  # rather than over an arm.
  #
  # WHAT WAS AUTHORABLE BEFORE IT. A declared ambiguity set holds members of two kinds and only
  # one of them carries an entry class: a UNIT member's class is its own verb's, and a DISPOSITION
  # member has none — it is not an arm and owns no read-declaration block to declare one in.
  # Nothing said which side it counted on, so a set pairing a disposition with unit members that
  # are ALL inference-admitted could be authored with this entire suite green. Measured, not
  # supposed: rewriting one live set's verb to an inference-admitted one left every verdict line
  # of this suite byte-identical, while K1 still counted the row's member and the set arms still
  # fired in the same run.
  #
  # THE RULE IS THE CORPUS'S, NOT THIS FILE'S. ADR-007 § 3's set-obligations bullet composes a
  # set's entry class FAIL-CLOSED from its members' own sides, by applying § 1's own line to a
  # member: a member declaring none of the negatives retains declared intent — silence included —
  # so a set carrying a disposition member retains it too, and names at least one unit member that
  # does the same. This function holds no copy of that requirement and no list on either side: it
  # derives each unit member's side from NK/NB, live, exactly as C1 and C2 already derive an arm's.
  #
  # WHY THE PREDICATE IS "EVERY UNIT MEMBER ADMITTED" RATHER THAN "THE SET IS RETAINED". The second
  # is a tautology under the rule and has no failing shape — a set with a disposition member is
  # retained by construction, so an assertion of it could never go red. What is refusable is the set
  # whose two readings DISAGREE: membership reading admitted, rule reading retained. That is exactly
  # the all-admitted composition, and it is the one shape in which the fail-closed side is legible
  # from the rule alone and not from the row. A set carrying a retained unit member reads retained
  # under either reading and is not a finding; arm GC6b is that near-miss — an admitted unit member
  # standing BESIDE a retained one — and it must stay green or this predicate is a blanket ban on
  # admitted members rather than a composition rule.
  #
  # FAIL-CLOSED IN THE OTHER DIRECTION TOO. A member whose side cannot be derived — no
  # read-declaration record for the unit it resolves to — counts RETAINED here, so an underived
  # side can never manufacture a C6. That state is already a C4 and the run is red before this
  # line is read; this clause decides only which finding gets to name it.
  local -a C6SETS=()
  local ci cj cm cu c6_sets=0 c6_hits=0 c6_units=0 c6_ret=0 c6_key c6_side c6_names
  for (( ci=0; ci<${#DS[@]}; ci++ )); do
    in_list "${DS[$ci]}" "${C6SETS[@]+"${C6SETS[@]}"}" || C6SETS+=( "${DS[$ci]}" )
  done
  c6_sets=${#C6SETS[@]}
  for (( ci=0; ci<c6_sets; ci++ )); do
    c6_units=0; c6_ret=0; c6_names=''
    for (( cj=0; cj<${#MC[@]}; cj++ )); do
      [ "${MS[$cj]}" = "${C6SETS[$ci]}" ] || continue
      c6_units=$((c6_units+1))
      # The member's coverage unit, computed by the SAME rule coverage_check computes it, so the
      # two cannot disagree about which unit a member names.
      c6_key=''
      if [ "${MV[$cj]}" = '-' ]; then
        for cu in "${UNITS[@]+"${UNITS[@]}"}"; do
          case "$cu" in "${MC[$cj]}"|"${MC[$cj]}":*) c6_key="$cu" ;; esac
        done
      else
        c6_key="${MC[$cj]}:${MV[$cj]}"
      fi
      [ -n "$c6_key" ] || c6_key='UNRESOLVED'
      c6_side='RETAIN'
      for (( cm=0; cm<nblocks; cm++ )); do
        if [ "${NK[$cm]}" = "$c6_key" ]; then
          if [ "${NB[$cm]}" -eq 7 ]; then c6_side='ADMIT'; else c6_side='RETAIN'; fi
          break
        fi
      done
      [ "$c6_side" = 'RETAIN' ] && c6_ret=$((c6_ret+1))
      c6_names="$c6_names${c6_names:+, }$c6_key=$c6_side"
    done
    if [ "$c6_units" -gt 0 ] && [ "$c6_ret" -eq 0 ]; then
      c6_hits=$((c6_hits+1))
      printf 'FINDING C6 the declared ambiguity set %s carries a disposition member beside unit member(s) that are ALL inference-admitted [ %s ] — a member that declares nothing retains declared intent, so this set retains it while its own membership reads admitted. Name a unit member that retains declared intent, or drop the disposition member: a set whose side is legible only from the rule and not from the row is how resolving a set by inference gets authored with every check green\n' "${C6SETS[$ci]}" "$c6_names"; rc=1
    fi
  done
  printf 'COUNT CDISPSETS %d\n' "$c6_sets"
  printf 'COUNT CCOMPOSE %d\n' "$c6_hits"

  # ── C2 / C3 — the per-arm confirm obligation, and the per-limb report that makes it readable.
  # C2 quantifies over the DECLARED-INTENT side derived from the source, not over the marker:
  # the obligation is a property of an arm that retains declared intent, and deriving the side
  # here keeps C2 answerable even on a tree where the marker and the source disagree.
  #
  # THE TYPED-ONLY LIMB IS SCOPED BY ROLE, and the scope is the contract's, not this guard's. The
  # posture's second half is a clause saying the verb is the one the user typed. A CREATE-role
  # file takes an ARGUMENT rather than a verb — its "verb" is a branch label, never a typed token —
  # so that clause would be a false declaration there, and requiring it would ask a file to state
  # something untrue in order to pass. For a CREATE-role file the frontmatter flag alone is the
  # posture. The discriminator is the ROLE record the charter already emits, exactly as group H
  # scopes H1/H2/H3; no filename test and no list is introduced to make the distinction.
  local n_conf=0 n_typed=0 n_neither=0 cmdof postr rolr
  for (( i=0; i<nblocks; i++ )); do
    [ "${NB[$i]}" -eq 7 ] && continue
    cmdof="${NK[$i]%%:*}"
    postr='-'
    for (( j=0; j<${#PC[@]}; j++ )); do [ "${PC[$j]}" = "$cmdof" ] && postr="${PV[$j]}"; done
    rolr='RESOLVE'
    for (( j=0; j<${#RLC[@]}; j++ )); do [ "${RLC[$j]}" = "$cmdof" ] && rolr="${RLV[$j]}"; done
    if [ "$rolr" = 'CREATE' ] && [ "$postr" = 'FLAG' ]; then postr='TYPED'; fi
    if in_list "${NK[$i]}" "${CFK[@]+"${CFK[@]}"}"; then
      n_conf=$((n_conf+1))
    elif [ "$postr" = 'TYPED' ]; then
      n_typed=$((n_typed+1))
    else
      n_neither=$((n_neither+1))
      printf 'FINDING C2 "%s" retains declared intent and carries NEITHER limb — no confirm gate declared in its own read-declaration block, and its file does not carry both halves of the typed-only posture. An arm on this side must stand behind one of them\n' "${NK[$i]}"; rc=1
    fi
  done
  printf 'COUNT CLIMBCONF %d\n' "$n_conf"
  printf 'COUNT CLIMBTYPED %d\n' "$n_typed"
  printf 'COUNT CLIMBNONE %d\n' "$n_neither"

  # ── C5 — the STANDING CONFIRM RULE is present in every verb file, and stated alike.
  #
  # PRESENCE, NOT BEHAVIOUR. The rule governs an act on a verb the operator did not type, and it is
  # dormant while every verb file carries the frontmatter flag that withholds it from the model — so
  # this grades that the text is THERE and says nothing about whether it is followed. It is not a
  # third C2 limb and C2 does not read it: a dormant rule counted as a gate would be the conflation
  # C3 exists to keep visible. The comparand is read from the files and compared across them; this
  # guard holds only the locator, never the requirement. The flag count is reported beside it, read
  # off the POSTURE records, so the dormancy the verdict states is measured on the same run.
  local -a RDIST=()
  local nrf=0 ncarry=0 nflag=0 hitsr ru rcar
  for f in "${FILES[@]+"${FILES[@]}"}"; do
    nrf=$((nrf+1))
    hitsr=0
    for (( i=0; i<${#RUC[@]}; i++ )); do [ "${RUC[$i]}" = "$f" ] && hitsr=$((hitsr+1)); done
    if [ "$hitsr" -eq 0 ]; then
      printf 'FINDING C5 %s carries no statement of the standing confirm rule — no bold statement opening "%s" at fence depth 0, where the other verb files state it\n' "$f" "$CONFIRM_RULE_LOCATOR"; rc=1
    else
      ncarry=$((ncarry+1))
    fi
    for (( j=0; j<${#PC[@]}; j++ )); do
      if [ "${PC[$j]}" = "$f" ] && [ "${PV[$j]}" != '-' ]; then nflag=$((nflag+1)); fi
    done
  done
  for (( i=0; i<${#RUT[@]}; i++ )); do
    in_list "${RUT[$i]}" "${RDIST[@]+"${RDIST[@]}"}" || RDIST+=( "${RUT[$i]}" )
  done
  if [ "${#RDIST[@]}" -gt 1 ]; then
    for ru in "${RDIST[@]}"; do
      rcar=''
      for (( i=0; i<${#RUT[@]}; i++ )); do [ "${RUT[$i]}" = "$ru" ] && rcar="$rcar${RUC[$i]} "; done
      printf 'FINDING C5 the standing confirm rule is stated in %d different renderings across the verb files — [ %s] state it as: "%s"\n' "${#RDIST[@]}" "$rcar" "$ru"
    done
    rc=1
  fi
  printf 'COUNT CRULEFILES %d\n' "$nrf"
  printf 'COUNT CRULECARRY %d\n' "$ncarry"
  printf 'COUNT CRULEFORMS %d\n' "${#RDIST[@]}"
  printf 'COUNT CRULEFLAG %d\n' "$nflag"

  # ── CE1/CE2/CE3 — the carrier at the engine root.
  if [ ! -f "$carrier" ]; then
    printf 'FINDING L1 the guided-entry carrier is absent or unreadable at the engine root — the surface every other assertion in this group assumes is not there\n'; rc=1
    printf 'COUNT LVERBS -1\n'
    return "$rc"
  fi
  local cline cnorm cverbs=0 cflag=0 cw=0 cd=0 co=0 vtok
  local -a CL=()
  while IFS= read -r cline || [ -n "$cline" ]; do CL+=( "$cline" ); done < "$carrier"
  local whole=''
  for (( i=0; i<${#CL[@]}; i++ )); do
    cline="${CL[$i]}"
    # trim, not fm_trim: here the flag's presence is the defect (trimv, TWO POLICIES).
    [ "$(trim "$cline")" = 'disable-model-invocation: true' ] && cflag=1
    case "$(trim "$cline")" in 'disable-model-invocation:'*) cflag=1 ;; esac
    whole="$whole $cline"
  done
  cnorm="$(neg_norm "$whole")"
  [[ "$cnorm" =~ $NEG_W_RE ]] && cw=1
  [[ "$cnorm" =~ $NEG_D_RE ]] && cd=1
  [[ "$cnorm" =~ $NEG_O_RE ]] && co=1

  # CE1 — the carrier holds no verb token of any command. The population is the live declared
  # verb set, read from the record stream; no list is held here in either direction.
  for k in "${DK[@]+"${DK[@]}"}"; do
    vtok="${k#*:}"
    [ "$vtok" = "$k" ] && continue
    [ -n "$vtok" ] || continue
    case "$cnorm" in
      *" ${k%%:*} $vtok"*)
        cverbs=$((cverbs+1))
        printf 'FINDING L1 the carrier names the verb token "%s %s". It is specified to hold no verb list: a second enumeration of the verb set on the one page a new reader meets first is the drift surface the inverted dependency exists to remove\n' "${k%%:*}" "$vtok"; rc=1 ;;
    esac
  done
  printf 'COUNT LVERBS %d\n' "$cverbs"

  if [ "$cflag" -eq 1 ]; then
    printf 'FINDING L2 the carrier carries a disable-model-invocation key. Its ABSENCE is the whole mechanism — setting it would withhold this surface from the model and silently disable guided entry while every other assertion in this suite stayed green\n'; rc=1
  fi
  if [ "$cw" -ne 1 ] || [ "$cd" -ne 1 ] || [ "$co" -ne 1 ]; then
    printf 'FINDING L3 the carrier does not declare all three negatives (writes=%d dispatch=%d outside-effect=%d). It is the one surface in this engine that is NOT withheld from the model, so what it may do is required to be written down rather than assumed\n' "$cw" "$cd" "$co"; rc=1
  fi
  printf 'COUNT LNEG %d\n' $(( cw*4 + cd*2 + co ))
  return "$rc"
}

# ─────────────────────────────────────────────────────────────────────────────────
# derive_surface_block <records>
#
# The command reference's DERIVED region, recomputed from the record stream. This is the
# single producer: group H compares the committed region against it, and the fixture
# generator writes its document from it, so a fixture can never be "correct" by a rule
# the live check does not apply.
#
# ORDERING IS PART OF THE VALUE and is fixed here rather than inherited: commands in
# LC_ALL=C order, rows in the order their file declares them. A glob's order is the
# runner's collation, which is not a property of this repository — deriving the order
# from one would make the same tree pass on one machine and fail on another.
#
# Only the FOUR non-verb requirement columns come from ROW; the argument signature comes
# from SIG, and a verb with no signature renders an em dash rather than an empty cell, so
# "takes no argument" is stated rather than left as whitespace a reader must interpret.
# ─────────────────────────────────────────────────────────────────────────────────
derive_surface_block() {
  local recs="$1"
  local line t c v s i
  local -a RC=() RV=() R1=() R2=() R3=() R4=() SC=() SV=() SS_=()
  local -a F=()
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'ROW '*)
        IFS='|' read -r -a F <<< "${line#ROW }"
        [ "${#F[@]}" -eq 6 ] || continue
        RC+=( "${F[0]}" ); RV+=( "${F[1]}" )
        R1+=( "${F[2]}" ); R2+=( "${F[3]}" ); R3+=( "${F[4]}" ); R4+=( "${F[5]}" )
        ;;
      'SIG '*)
        # Parsed by prefix rather than by a field split, so a signature that itself
        # contains a pipe survives transport intact.
        t="${line#SIG }"
        c="${t%%|*}"; t="${t#*|}"
        v="${t%%|*}"; s="${t#*|}"
        SC+=( "$c" ); SV+=( "$v" ); SS_+=( "$s" )
        ;;
    esac
  done <<< "$recs"

  printf '| Command | Verb | Arguments | Lifecycle | Mode | Destination | Depth |\n'
  printf '|---|---|---|---|---|---|---|\n'

  local -a ORDER=()
  local cn
  while IFS= read -r cn || [ -n "$cn" ]; do
    [ -n "$cn" ] && ORDER+=( "$cn" )
  done <<< "$(printf '%s\n' "${RC[@]+"${RC[@]}"}" | LC_ALL=C sort -u)"

  local args k
  for cn in "${ORDER[@]+"${ORDER[@]}"}"; do
    for (( i=0; i<${#RC[@]}; i++ )); do
      [ "${RC[$i]}" = "$cn" ] || continue
      s=''
      for (( k=0; k<${#SC[@]}; k++ )); do
        if [ "${SC[$k]}" = "$cn" ] && [ "${SV[$k]}" = "${RV[$i]}" ]; then s="${SS_[$k]}"; break; fi
      done
      if [ -n "$s" ]; then args="${BT}${s}${BT}"; else args="$EMDASH"; fi
      printf '| %s%s%s | %s%s%s | %s | %s | %s | %s | %s |\n' \
        "$BT" "$cn" "$BT" "$BT" "${RV[$i]}" "$BT" "$args" \
        "${R1[$i]}" "${R2[$i]}" "${R3[$i]}" "${R4[$i]}"
    done
  done
}

# ─────────────────────────────────────────────────────────────────────────────────
# picker_check <records> <doc-path> <command-dir>
#
# Group H's producer. Two independent limbs:
#
#   H1/H2/H3 — the per-file PICKER DECLARATION. `parse_command_file` reads no frontmatter
#   at all, which is exactly why the taxonomy suite never saw this defect: a file could
#   declare a bare placeholder hint, or none, and every existing assertion stayed green.
#   These three read the frontmatter and nothing else from it.
#
#   H4/H5 — the command reference's DERIVED REGION, compared against derive_surface_block.
#
# WHAT A HINT IS TAKEN TO ENUMERATE, stated because a looser rule would silently pass the
# defect this group exists to catch. The verb list is the hint's FIRST whitespace-
# delimited word, split on '|'. Everything after the first space is argument syntax
# (`[--trip <slug>]`, a continuation marker) and is not read as a verb claim. That rule is
# what makes a bare `<verb>` fail rather than pass: it is the first word, it splits to one
# token, and that token is not a declared verb — the degenerate case of H2 rather than a
# special case beside it.
#
# H1/H2/H3 fire only on a RESOLVE-role file. The role comes from the ROLE record the
# charter emits, read LIVE, so the carve-out moves when the contract moves; it is never a
# filename test. A file with no ROLE record defaults to RESOLVE, which is the same default
# the record-collection path already applies.
# ─────────────────────────────────────────────────────────────────────────────────
picker_check() {
  local recs="$1" doc="$2" cdir="$3"
  local rc=0 line t f base cmd role hint desc word tok v i
  local n_res=0 n_verbs=0 n_rows=0
  local -a DECLV=() ROLEC=() ROLER=()

  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      'ROLE '*) t="${line#ROLE }"; ROLEC+=( "${t%% *}" ); ROLER+=( "${t##* }" ) ;;
    esac
  done <<< "$recs"

  for f in "$cdir"/*/SKILL.md; do
    [ -e "$f" ] || continue
    base="$(verb_id "$f")"; cmd="/$base"
    role='RESOLVE'
    for (( i=0; i<${#ROLEC[@]}; i++ )); do
      [ "${ROLEC[$i]}" = "$cmd" ] && { role="${ROLER[$i]}"; break; }
    done
    [ "$role" = 'RESOLVE' ] || continue

    DECLV=()
    while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in "DECL $cmd "*) DECLV+=( "${line##* }" ) ;; esac
    done <<< "$recs"
    # A file with no declared verb is already reported by V0/V1; quantifying the hint
    # rules over an empty declared set would turn that into a second, misleading finding.
    [ "${#DECLV[@]}" -gt 0 ] || continue
    n_res=$((n_res+1)); n_verbs=$(( n_verbs + ${#DECLV[@]} ))

    hint=''; desc=''
    local infm=0 nfence=0
    while IFS= read -r line || [ -n "$line" ]; do
      if [ "$line" = '---' ]; then
        nfence=$((nfence+1))
        if [ "$nfence" -eq 1 ]; then infm=1; continue; fi
        break
      fi
      [ "$infm" -eq 1 ] || continue
      case "$line" in
        'argument-hint:'*) hint="$(fm_trim "${line#argument-hint:}")" ;;
        'description:'*)   desc="$(fm_trim "${line#description:}")" ;;
      esac
    done < "$f"

    if [ -z "$hint" ]; then
      printf 'FINDING H1 %s declares no argument-hint — the one surface that renders at the moment a verb is chosen names nothing\n' "$cmd"
      rc=1
      continue
    fi

    word="${hint%% *}"
    local -a TOKS=()
    local rest="$word"
    while :; do
      tok="${rest%%|*}"
      TOKS+=( "$tok" )
      [ "$rest" = "$tok" ] && break
      rest="${rest#*|}"
    done

    local missing='' ghost=''
    for tok in "${TOKS[@]}"; do
      if [ -z "$tok" ]; then
        printf 'FINDING H2 %s argument-hint carries an empty verb token — the pipe-joined list is malformed: "%s"\n' "$cmd" "$hint"
        rc=1
        continue
      fi
      in_list "$tok" "${DECLV[@]+"${DECLV[@]}"}" || ghost="$ghost$tok "
    done
    if [ -n "$ghost" ]; then
      printf 'FINDING H2 %s argument-hint names token(s) the file declares no verb for: %s— outward drift, and a bare placeholder is its degenerate case\n' "$cmd" "$ghost"
      rc=1
    fi

    for v in "${DECLV[@]}"; do
      in_list "$v" "${TOKS[@]+"${TOKS[@]}"}" || missing="$missing$v "
    done
    if [ -n "$missing" ]; then
      case "$desc" in
        *"$DOC_REL"*) ;;
        *)
          printf 'FINDING H3 %s argument-hint omits declared verb(s) %s and its description points at no reference — overflow is permitted, silence is not\n' "$cmd" "$missing"
          rc=1
          ;;
      esac
    fi
  done

  printf 'COUNT HRESOLVE %d\n' "$n_res"
  printf 'COUNT HVERBS %d\n' "$n_verbs"

  # ── H4/H5: the reference document.
  if [ ! -f "$doc" ] || [ ! -r "$doc" ]; then
    printf 'FINDING H4 the command reference is absent or unreadable: %s\n' "$DOC_REL"
    return 1
  fi
  local nopen=0 nclose=0 iopen=-1 iclose=-1 n=0
  local -a DL=()
  while IFS= read -r line || [ -n "$line" ]; do
    DL+=( "$line" )
    if [ "$line" = "$DOC_MARK_OPEN" ];  then nopen=$((nopen+1));  [ "$iopen"  -lt 0 ] && iopen=$n;  fi
    if [ "$line" = "$DOC_MARK_CLOSE" ]; then nclose=$((nclose+1)); [ "$iclose" -lt 0 ] && iclose=$n; fi
    n=$((n+1))
  done < "$doc"
  if [ "$nopen" -ne 1 ] || [ "$nclose" -ne 1 ]; then
    printf 'FINDING H4 %s carries %d opening and %d closing derived-region marker(s), expected exactly 1 of each — the derived region has no unambiguous bounds\n' "$DOC_REL" "$nopen" "$nclose"
    return 1
  fi
  if [ "$iclose" -le "$iopen" ]; then
    printf 'FINDING H4 %s closes its derived region before it opens it\n' "$DOC_REL"
    return 1
  fi

  local got='' want=''
  for (( i=iopen+1; i<iclose; i++ )); do got="$got${DL[$i]}"$'\n'; done
  want="$(derive_surface_block "$recs")"
  want="$want"$'\n'
  local wl
  while IFS= read -r wl || [ -n "$wl" ]; do
    case "$wl" in '| '*) n_rows=$((n_rows+1)) ;; esac
  done <<< "$want"
  # minus the header row; the separator does not match the '| ' prefix
  printf 'COUNT HROWS %d\n' "$(( n_rows - 1 ))"
  if [ "$got" != "$want" ]; then
    printf 'FINDING H5 %s derived region disagrees with the live requirement tables — the committed block is stale\n' "$DOC_REL"
    while IFS= read -r line || [ -n "$line" ]; do
      printf 'H5EXPECT %s\n' "$line"
    done <<< "$want"
    rc=1
  fi
  return "$rc"
}

# ═════════════════════════════════════════════════════════════════════════════════
# Group J — every file an agent writes is named in that agent's roster row.
#
# THE PROPERTY. `CLAUDE.md` § *Dispatching agents* carries the agent roster, and `/trip`'s
# dispatching verbs send each agent out "in the role or roles its roster row states, each
# writing exactly the file or files that row names". That sentence is true only while every
# file an agent writes is named in its row. This group reads what each agent writes from the
# two places that declare it, and fails for every written file its row does not name:
#
#   (a) `reference/data-architecture.md` § 1.1, the W (writer) column — the one declaration of
#       who writes each in-model class. A class is expected in a row when that row's writer id
#       occurs in the class's W cell as a whole token. A prose cell ("hub (primary); enrichment
#       seeds; `/trip-record event`") therefore expects the class in every row it names. A cell
#       naming no roster writer — a sentinel (`block-owned`), a human author, an operator verb,
#       `site-build`, or "the spoke that re-ran" — expects nothing here, and the run prints
#       that census rather than hiding it.
#   (b) The agent's own prompt — every `artifact:` value in a frontmatter block that the prompt
#       emits, and every path one of its Output headings names. A block counts for the prompt's
#       own row when it carries no `writer:` key, or when its writer (a bare id, or a bracketed
#       list) includes the prompt's own id. A block whose writer list excludes the prompt's id
#       is another writer's, quoted, and is skipped. An Output heading is a line at column 0
#       and fence depth 0 that opens `### Output: `, `### File: ` or `### Pre-Work Output <N>: `.
#       Its path is the first word after the colon, with a code span's backticks removed, and a
#       bare file name — the Pre-Work form — names a file under `outputs/`, where the prompt's
#       own frontmatter for that file writes it. A heading declares its own prompt's write: it
#       carries no writer that could exclude it. Those three forms are an ENUMERATION WITH A
#       STATED BOUNDARY, not a closed class: a heading at another depth, or one that renders an
#       output under another label, is not read, and a fenced or indented heading is an example.
#
# THE JOIN, AND WHERE IT COMES FROM. A roster row names its prompt (`Prompt File`), and the
# prompt's own frontmatter exemplars name its writer id — the same token § 1.1's W column
# uses. No map from display name to id is held here: the id is read from the prompt, the
# classes from § 1.1, the named files from the row. A prompt whose exemplars carry no bare
# writer id, or more than one, cannot be joined, and that is J0 rather than a guess. A row
# whose id no § 1.1 W cell names is J2: its § 1.1 limb would be empty, which is the silent
# shrink this group exists to prevent.
#
# WHAT "NAMED" MEANS. A file is named in a row when it is the whole content of a code span in
# that row's `Output File` cell. Prose mentions do not count — the roster renders every path
# it names as a code span.
#
# ONE DIRECTION, BY DESIGN. This group asserts expected ⊆ named. It does not assert the
# converse: the Enrichment row names `trip-context.md`, whose § 1.1 W cell is the
# `block-owned` sentinel that § 4.4 says no tool resolves to a writer — so a converse check
# would need an exception list, which is a second source of truth. Declared residual.
#
# A SPAN IS A NAME WHATEVER THE SENTENCE AROUND IT SAYS. A span inside a clause that denies
# the write still counts: the Validator row's "reads `event-status.md`, never writes it" is
# the live instance, and it names no expected path, because it carries no `outputs/` prefix.
# Grading the grammar around a span is not a structural check, so this is declared here
# rather than parsed away. Declared residual.
#
# A CLASS THAT LANDS BEFORE ITS WRITER IS NAMED AS DECLARED, NOT WRITTEN. From the commit that
# adds a § 1.1 class row, limb (a) expects the file in its writer's roster row — and that row is
# an instruction: the dispatching verbs send the agent out writing "exactly the file or files
# that row names". So where a class lands before the agent that writes it emits it, the row
# names it inside a clause that says so — "declares `outputs/<file>`, not written before <the
# landing that ships its writer>" — and the landing that ships the writer rewrites that clause
# to the verb that writes the file. J1 passes on either wording, by the residual above, and its
# failure text states this rule where the omission is met. The rule binds every such landing,
# not only the one that raised it; arm GJ0 keeps the declared wording passable.
#
# A QUOTED BLOCK CARRIES ITS WRITER IN LIST FORM. A prompt may quote another agent's frontmatter
# block — as the contract of a file it reads, say. Such a block carries its writer as a list,
# `writer: [enrichment]`, which is never read as the prompt's own id and, naming another id, is
# skipped. The other two shapes are read as the prompt's own declaration, and each fails closed
# where it is met: a bare foreign `writer:` gives the prompt two ids, which is J0, and a block
# with no `writer:` is attributed to the prompt, which is J1. Each finding names the list form.
# GJ0 plants the list form as a near miss; GJ6 and GJ7 build the two failing shapes.
#
# THE RESEARCH KEY, J3. `skills/trip/SKILL.md` § *research* derives `/trip research`'s agent key
# from the join this group builds: a row is admitted when its prompt's own writer id stands in the
# W cell of a § 1.1 class whose Prov is `researched` and whose L is `accumulate-append`. It reads no
# `Output File` cell, so that cell keeps the one meaning this group gives it, and naming a further
# file there leaves the spoke in the key. J3 re-derives the set and compares it with RJ_KEY_PIN.
#
#   THE PIN AND ITS RESIDUAL ARE THE GROUP'S HELD MEMBERS, AND THAT IS THEIR JOB. The verb's set is
#   derived, but a derivation compared with itself cannot fail: remove a spoke's row, its class or
#   its provenance and the derived set simply shrinks, with J0, J1 and J2 green. A spoke leaving the
#   key, or one joining it, therefore edits RJ_KEY_PIN in the same change.
#   RJ_KEY_RESIDUAL is the same kind of value: the `researched` classes that join no row. C18 is the
#   one, since its W cell names no writer, and the comparison runs both ways, so a declaration cannot
#   outlive the class's position.
#
#   THE AGENT CELL IS THE WRITER ID, FOR EVERY ADMITTED ROW. The verb and `/trip status` read the set
#   from § 1.1's W cells and the roster's Agent cells, and open no prompt to learn an id, because
#   reading all of them to dispatch one spoke is the cost this equality avoids. J3 holds it. A row
#   whose Agent cell reads otherwise is a finding, and it could not be typed as one token either.
#
#   § RESEARCH'S TEXT IS READ, AND ONLY FOR THIS. J3 reads the section and requires the derivation's
#   anchors in it and the retired count absent, so the rule cannot go back to counting paths with
#   this group green. That is a reading of tokens. WHAT J3 DOES NOT ESTABLISH: that an agent running
#   the verb follows the sentence. A tree of prompts cannot show that; a live `/trip research` run
#   can. The L column filters and a new `researched` class that does not accumulate stays out of the
#   key with no finding, which is correct, since the verb only appends. Declared residual.
#
# PORTABILITY. No awk (so mawk and gawk cannot disagree), no bash-4-only syntax, and every
# character set is spelled out rather than written as a range, because a range is resolved
# against the locale's collation (see scripts/validate-artifacts.sh on the same hazard).
# ═════════════════════════════════════════════════════════════════════════════════
RJ_COLS='agent|prompt file|output file|when to dispatch'
RJ_ARCH_REL='reference/data-architecture.md'
RJ_CLASS_HEAD='### 1.1 '
RJ_DIGITS='0123456789'
RJ_OUTDIR='outputs/'
RJ_HEAD_OUT='### Output: '
RJ_HEAD_FILE='### File: '
RJ_HEAD_PRE='### Pre-Work Output '
RJ_KEY_PIN='activities food nightlife scheduling transport'
RJ_KEY_RESIDUAL='C18'
RJ_KEY_SKILL='skills/trip/SKILL.md'

# rj_trimv <var> <s> — <s> with leading and trailing whitespace removed, into <var>. Fork-free:
# every helper below writes a variable rather than printing, because a command substitution per
# line is a fork per line, and the three inputs this reader walks are thousands of lines long. It
# delegates to trimv under the cell policy, so a roster cell loses the same edge bytes a Grant cell
# does, under every locale: ASCII whitespace and U+00A0, and nothing else. Arm GJU reads a roster
# header cell edged by U+00A0 and by U+3000 under C and under a UTF-8 locale the host lists.
rj_trimv() { trimv "$1" "$2"; }

# rj_norm <cell> — code-span and bold markers removed, whitespace collapsed and trimmed,
# lower-cased. Only header candidates reach it, so the one `tr` it costs is bounded.
rj_norm() {
  local s="$1"
  s="${s//\`/}"; s="${s//\*\*/}"; s="${s//$'\t'/ }"
  while [[ "$s" == *'  '* ]]; do s="${s//  / }"; done
  rj_trimv s "$s"
  lower "$s"
}

# rj_spansv <var> <text> — the content of each single-backtick code span, newline-joined, into <var>.
rj_spansv() {
  local _rj_s="$2" _rj_span _rj_out=''
  while [[ "$_rj_s" == *'`'*'`'* ]]; do
    _rj_s="${_rj_s#*\`}"; _rj_span="${_rj_s%%\`*}"; _rj_s="${_rj_s#*\`}"
    _rj_out="$_rj_out$_rj_span"$'\n'
  done
  printf -v "$1" '%s' "$_rj_out"
}

# rj_tokensv <var> <text> — the maximal runs of lower-case letters, digits and '-', space-padded,
# so a membership test is `case "$toks" in *" id "*)`. Every other character becomes a space;
# upper case is not folded, because a writer id is a lower-case slug by § 4.4's schema.
rj_tokensv() {
  local _rj_k="$2"
  _rj_k="${_rj_k//[!abcdefghijklmnopqrstuvwxyz0123456789-]/ }"
  while [[ "$_rj_k" == *'  '* ]]; do _rj_k="${_rj_k//  / }"; done
  rj_trimv _rj_k "$_rj_k"
  printf -v "$1" ' %s ' "$_rj_k"
}

# rj_is_slug <s> — a bare writer id: a lower-case letter or digit, then letters, digits, '-'.
rj_is_slug() {
  case "$1" in
    ''|*[!abcdefghijklmnopqrstuvwxyz0123456789-]*) return 1 ;;
    [abcdefghijklmnopqrstuvwxyz0123456789]*) return 0 ;;
  esac
  return 1
}

# rj_headv <var> <line> — the path an Output heading declares, into <var>; empty when <line> is
# not one of the three forms at column 0. The path is the first word after the colon, with a code
# span's backticks removed, and a bare file name (the Pre-Work form) is a file under outputs/.
rj_headv() {
  local _rj_h="$2" _rj_n
  case "$_rj_h" in
    "$RJ_HEAD_OUT"*)  _rj_h="${_rj_h#"$RJ_HEAD_OUT"}" ;;
    "$RJ_HEAD_FILE"*) _rj_h="${_rj_h#"$RJ_HEAD_FILE"}" ;;
    "$RJ_HEAD_PRE"*': '*)
      _rj_n="${_rj_h#"$RJ_HEAD_PRE"}"; _rj_n="${_rj_n%%:*}"
      case "$_rj_n" in ''|*[!0123456789]*) printf -v "$1" '%s' ''; return 0 ;; esac
      _rj_h="${_rj_h#*: }" ;;
    *) printf -v "$1" '%s' ''; return 0 ;;
  esac
  rj_trimv _rj_h "$_rj_h"; _rj_h="${_rj_h%% *}"; _rj_h="${_rj_h//\`/}"
  case "$_rj_h" in ''|*/*) ;; *) _rj_h="$RJ_OUTDIR$_rj_h" ;; esac
  printf -v "$1" '%s' "$_rj_h"
}

# roster_write_check <root> — the subject. Emits FINDING J0|J1|J2 lines, one RJEXP line per
# expected (row, file) pair with its sources, one RJUNJOINED census line, and the COUNT lines
# the three assertions below read. It returns 0 always: its verdicts are carried by its output.
roster_write_check() {
  local root="$1" md arch lineno=0 line t depth=0 first
  md="$root/CLAUDE.md"; arch="$root/$RJ_ARCH_REL"
  local -a R_AGENT=() R_PROMPT=() R_OFILE=() R_LINE=() R_ID=() C_N=() C_CLASS=() C_W=() C_TOK=() C_L=() C_PROV=()
  local anchors=0 anchor_line=0 degraded=0 rows=0 classes=0 declared='' heads=0 i j k near=''

  # ── 1. The roster. Anchored on its own header row, matched structurally and only at
  # fence depth 0, so a fenced example of the table is an example and not a second anchor.
  if [ ! -r "$md" ]; then
    printf 'FINDING J0 CLAUDE.md is absent or unreadable — the roster cannot be read\n'
    degraded=$((degraded+1))
  else
    local -a MDL=()
    while IFS= read -r line || [ -n "$line" ]; do MDL+=("$line"); done < "$md"
    for (( i=0; i<${#MDL[@]}; i++ )); do
      line="${MDL[$i]}"
      case "$line" in *'```'*|*'|'*) ;; *) continue ;; esac
      rj_trimv t "$line"
      case "$t" in '```'*) depth=$((1-depth)); continue ;; esac
      [ "$depth" -eq 0 ] || continue
      case "$t" in '|'*) ;; *) continue ;; esac
      first="${t#|}"; first="${first%%|*}"; first="${first//\`/}"; first="${first//\*\*/}"
      rj_trimv first "$first"
      case "$first" in [Aa][Gg][Ee][Nn][Tt]) ;; *) continue ;; esac
      local -a HC=(); local hn=''
      IFS='|' read -r -a HC <<< "${t%|}"
      for (( j=1; j<${#HC[@]}; j++ )); do hn="${hn:+$hn|}$(rj_norm "${HC[$j]}")"; done
      if [ "$hn" = "$RJ_COLS" ]; then
        anchors=$((anchors+1)); anchor_line=$i
      else
        near="${near:+$near; }line $((i+1)) reads \"$hn\""
      fi
    done
    if [ "$anchors" -ne 1 ]; then
      printf 'FINDING J0 CLAUDE.md carries %d roster header row(s) at fence depth 0, expected exactly 1 — at 0 the roster was renamed, reordered, widened or removed, at 2+ which table is the roster is ambiguous. Near misses opening with "Agent": %s\n' "$anchors" "${near:-none}"
    else
      i=$((anchor_line+1)); rj_trimv t "${MDL[$i]:-}"
      if ! is_sep "$t"; then
        printf 'FINDING J0 CLAUDE.md:%d the roster header has no delimiter row beneath it\n' "$((i+1))"
      else
        for (( i=anchor_line+2; i<${#MDL[@]}; i++ )); do
          rj_trimv t "${MDL[$i]}"
          case "$t" in '|'*) ;; *) break ;; esac
          local -a RC=()
          IFS='|' read -r -a RC <<< "${t%|}"
          if [ "${#RC[@]}" -ne 5 ]; then
            printf 'FINDING J0 CLAUDE.md:%d a roster row splits into %d cell(s), expected 4 — its files cannot be read from the right column\n' "$((i+1))" "$((${#RC[@]}-1))"
            continue
          fi
          local ag pr pc=0 s sp=''
          rj_trimv ag "${RC[1]//\*\*/}"
          pr=''
          rj_spansv sp "${RC[2]}"
          while IFS= read -r s; do
            [ -n "$s" ] || continue
            case "$s" in agents/*.md) pc=$((pc+1)); pr="$s" ;; esac
          done <<< "$sp"
          if [ "$pc" -ne 1 ]; then
            printf 'FINDING J0 CLAUDE.md:%d the roster row "%s" names %d prompt path(s) in its Prompt File cell, expected exactly one agents/<name>.md span\n' "$((i+1))" "$ag" "$pc"
            continue
          fi
          R_AGENT+=("$ag"); R_PROMPT+=("$pr"); R_OFILE+=("${RC[3]}"); R_LINE+=("$((i+1))")
        done
      fi
    fi
  fi
  rows=${#R_AGENT[@]}
  [ "$anchors" -eq 1 ] && [ "$rows" -eq 0 ] && \
    printf 'FINDING J0 CLAUDE.md the roster header has no data rows beneath it — the population is empty\n'

  # ── 2. § 1.1. The section is located by its heading's section number, not by its title or
  # its class count, so adding a class moves nothing here; the count the heading declares is
  # then compared with the rows read, which is what makes a partial read a finding.
  if [ ! -r "$arch" ]; then
    printf 'FINDING J0 %s is absent or unreadable — the writer column cannot be read\n' "$RJ_ARCH_REL"
    degraded=$((degraded+1))
  else
    local inside=0 hdr='' rowre="^\\|[[:space:]]*[${RJ_DIGITS}]+[[:space:]]*\\|[[:space:]]*\`"
    depth=0; lineno=0
    while IFS= read -r line || [ -n "$line" ]; do
      lineno=$((lineno+1))
      case "$line" in *'```'*|'#'*|*'|'*) ;; *) continue ;; esac
      rj_trimv t "$line"
      case "$t" in '```'*) depth=$((1-depth)); continue ;; esac
      [ "$depth" -eq 0 ] || continue
      case "$line" in
        "$RJ_CLASS_HEAD"*) heads=$((heads+1)); inside=1; hdr="$line"; continue ;;
        '### '*|'## '*) inside=0; continue ;;
      esac
      [ "$inside" -eq 1 ] || continue
      [[ "$line" =~ $rowre ]] || continue
      local -a CC=()
      IFS='|' read -r -a CC <<< "${t%|}"
      if [ "${#CC[@]}" -ne 8 ]; then
        printf 'FINDING J0 %s:%d a class row splits into %d cell(s), expected 7 — its writer cell cannot be read from the right column\n' "$RJ_ARCH_REL" "$lineno" "$((${#CC[@]}-1))"
        continue
      fi
      local cn cl cw ctok
      rj_trimv cn "${CC[1]}"
      cl="${CC[2]#*\`}"; cl="${cl%%\`*}"
      cw="${CC[3]//\*\*/}"; cw="${cw//\`/}"; rj_trimv cw "$cw"
      rj_tokensv ctok "$cw"
      C_N+=("$cn"); C_CLASS+=("$cl"); C_W+=("$cw"); C_TOK+=("$ctok")
      cl="${CC[4]//\`/}"; cl="${cl//\*\*/}"; rj_trimv cl "$cl"; C_L+=("$cl")
      cl="${CC[5]//\`/}"; cl="${cl//\*\*/}"; rj_trimv cl "$cl"; C_PROV+=("$cl")
    done < "$arch"
    classes=${#C_N[@]}
    if [ "$heads" -ne 1 ]; then
      printf 'FINDING J0 %s carries %d heading line(s) opening "%s" at fence depth 0, expected exactly 1\n' "$RJ_ARCH_REL" "$heads" "$RJ_CLASS_HEAD"
    else
      declared="${hdr##*(}"; declared="${declared%%)*}"
      case "$declared" in
        ''|*[!0123456789]*) printf 'FINDING J0 %s the § 1.1 heading declares no class count in a trailing "(N)"\n' "$RJ_ARCH_REL"; declared='' ;;
        *) [ "$declared" -eq "$classes" ] || \
             printf 'FINDING J0 %s the § 1.1 heading declares %s class(es) and %d row(s) were read — a row this reader cannot see would expect nothing anywhere\n' "$RJ_ARCH_REL" "$declared" "$classes" ;;
      esac
      [ "$classes" -gt 0 ] || printf 'FINDING J0 %s the § 1.1 table has no class rows — the population is empty\n' "$RJ_ARCH_REL"
    fi
  fi

  # ── 3. Each row's prompt: its own writer id, the artifacts its own blocks declare, and the
  # paths its Output headings declare.
  local -a P_ART=() P_NW=() P_HEAD=()
  for (( i=0; i<rows; i++ )); do
    local pf="$root/${R_PROMPT[$i]}" ids='' nids=0 arts='' bw='' ba='' w m
    local own='' nwl='' nwo='' hl='' hp pl=0 fd=0
    if [ ! -r "$pf" ]; then
      printf 'FINDING J0 %s the prompt the roster row "%s" names is absent or unreadable — its writer id and declared outputs are UNMEASURED, never empty\n' "${R_PROMPT[$i]}" "${R_AGENT[$i]}"
      degraded=$((degraded+1)); R_ID+=(''); P_ART+=(''); P_NW+=(''); P_HEAD+=(''); continue
    fi
    # Pass 1: blocks, and headings. A block is bounded by a line whose trimmed text is `---` or
    # opens a fence. A heading is read at column 0 and at fence depth 0 only.
    local -a BW=() BA=(); bw=''; ba=''
    while IFS= read -r line || [ -n "$line" ]; do
      pl=$((pl+1))
      case "$line" in *'---'*|*'```'*|*'writer:'*|*'artifact:'*|'### '*) ;; *) continue ;; esac
      rj_trimv t "$line"
      case "$t" in
        '---'|'```'*)
          case "$t" in '```'*) fd=$((1-fd)) ;; esac
          BW+=("$bw"); BA+=("$ba"); bw=''; ba=''; continue ;;
        'writer:'*) rj_trimv bw "${t#writer:}" ;;
        'artifact:'*) rj_trimv m "${t#artifact:}"; m="${m%% *}"; ba="$ba$m"$'\n' ;;
      esac
      case "$line" in '### '*) ;; *) continue ;; esac
      [ "$fd" -eq 0 ] || continue
      rj_headv hp "$line"
      [ -n "$hp" ] || continue
      case $'\n'"$hl" in *$'\n'"$hp"$'\t'*) ;; *) hl="$hl$hp"$'\t'"$pl"$'\n' ;; esac
    done < "$pf"
    BW+=("$bw"); BA+=("$ba")
    for (( k=0; k<${#BW[@]}; k++ )); do
      w="${BW[$k]}"
      rj_is_slug "$w" || continue
      case " $ids " in *" $w "*) ;; *) ids="${ids:+$ids }$w"; nids=$((nids+1)) ;; esac
    done
    if [ "$nids" -ne 1 ]; then
      if [ "$nids" -gt 1 ]; then
        printf 'FINDING J0 %s declares %d bare writer id(s) in its frontmatter exemplars ("%s"), expected exactly one — the row "%s" cannot be joined to § 1.1. A block that quotes the artifact of another agent carries its writer in list form, writer: [<id>], which is never read as the id of this prompt\n' "${R_PROMPT[$i]}" "$nids" "$ids" "${R_AGENT[$i]}"
      else
        printf 'FINDING J0 %s declares %d bare writer id(s) in its frontmatter exemplars ("%s"), expected exactly one — the row "%s" cannot be joined to § 1.1\n' "${R_PROMPT[$i]}" "$nids" "$ids" "${R_AGENT[$i]}"
      fi
      R_ID+=(''); P_ART+=(''); P_NW+=(''); P_HEAD+=(''); continue
    fi
    R_ID+=("$ids")
    # Pass 2: the blocks that are this prompt's own, de-duplicated in first-seen order. An
    # artifact that only a block with no writer declares is remembered as such, so a finding it
    # causes can name the list form a quoted block carries.
    for (( k=0; k<${#BW[@]}; k++ )); do
      [ -n "${BA[$k]}" ] || continue
      w="${BW[$k]}"
      if [ -n "$w" ]; then
        w="${w#\[}"; w="${w%\]}"; w=" ${w//,/ } "
        case "$w" in *" $ids "*) ;; *) continue ;; esac
      fi
      while IFS= read -r m; do
        [ -n "$m" ] || continue
        if [ -n "${BW[$k]}" ]; then own="$own$m"$'\n'; else nwl="$nwl$m"$'\n'; fi
        case $'\n'"$arts" in *$'\n'"$m"$'\n'*) continue ;; esac
        arts="$arts$m"$'\n'
      done <<< "${BA[$k]}"
    done
    while IFS= read -r m; do
      [ -n "$m" ] || continue
      case $'\n'"$own" in *$'\n'"$m"$'\n'*) continue ;; esac
      case $'\n'"$nwo" in *$'\n'"$m"$'\n'*) continue ;; esac
      nwo="$nwo$m"$'\n'
    done <<< "$nwl"
    P_ART+=("$arts"); P_NW+=("$nwo"); P_HEAD+=("$hl")
  done

  # ── 4. The join and the comparison.
  local exp=0 fromc=0 fromp=0 fromh=0 joined=0 unjoined='' named srcs p m2
  for (( j=0; j<classes; j++ )); do
    m2=0
    for (( i=0; i<rows; i++ )); do
      [ -n "${R_ID[$i]}" ] || continue
      case "${C_TOK[$j]}" in *" ${R_ID[$i]} "*) m2=1 ;; esac
    done
    if [ "$m2" -eq 1 ]; then joined=$((joined+1)); else unjoined="$unjoined C${C_N[$j]}"; fi
  done
  for (( i=0; i<rows; i++ )); do
    [ -n "${R_ID[$i]}" ] || continue
    rj_spansv named "${R_OFILE[$i]}"
    local want='' hits=0 hint
    for (( j=0; j<classes; j++ )); do
      case "${C_TOK[$j]}" in *" ${R_ID[$i]} "*) ;; *) continue ;; esac
      hits=$((hits+1))
      want="$want${C_CLASS[$j]}"$'\t'"§ 1.1 C${C_N[$j]}"$'\n'
    done
    [ "$hits" -gt 0 ] || printf 'FINDING J2 CLAUDE.md:%s the roster row "%s" joins as writer id "%s" (read from %s), and no § 1.1 W cell names that id — its § 1.1 limb would be empty rather than checked\n' "${R_LINE[$i]}" "${R_AGENT[$i]}" "${R_ID[$i]}" "${R_PROMPT[$i]}"
    while IFS= read -r p; do
      [ -n "$p" ] || continue
      case $'\n'"${P_NW[$i]}" in
        *$'\n'"$p"$'\n'*) want="$want$p"$'\t'"the frontmatter ${R_PROMPT[$i]} emits in a block with no writer"$'\n' ;;
        *) want="$want$p"$'\t'"the frontmatter ${R_PROMPT[$i]} emits"$'\n' ;;
      esac
    done <<< "${P_ART[$i]}"
    while IFS= read -r p; do
      [ -n "$p" ] || continue
      want="$want${p%%$'\t'*}"$'\t'"the Output heading ${R_PROMPT[$i]}:${p#*$'\t'}"$'\n'
    done <<< "${P_HEAD[$i]}"
    # One line per expected path, sources merged, in first-seen order.
    local seen=$'\n' line2 pth src
    while IFS= read -r line2; do
      [ -n "$line2" ] || continue
      pth="${line2%%$'\t'*}"
      case "$seen" in *$'\n'"$pth"$'\n'*) continue ;; esac
      seen="$seen$pth"$'\n'
      srcs=''
      while IFS= read -r src; do
        [ -n "$src" ] || continue
        [ "${src%%$'\t'*}" = "$pth" ] || continue
        srcs="${srcs:+$srcs; }${src#*$'\t'}"
        case "${src#*$'\t'}" in '§ 1.1'*) fromc=$((fromc+1)) ;; 'the Output heading'*) fromh=$((fromh+1)) ;; *) fromp=$((fromp+1)) ;; esac
      done <<< "$want"
      exp=$((exp+1))
      printf 'RJEXP %s\t%s\t%s\n' "${R_AGENT[$i]}" "$pth" "$srcs"
      case $'\n'"$named" in *$'\n'"$pth"$'\n'*) continue ;; esac
      hint=''
      case "$srcs" in *'in a block with no writer'*) hint="$hint. If that block quotes another agent's artifact rather than declaring this one's, it carries its writer in list form, writer: [<id>], and is then not read as this agent's" ;; esac
      printf 'FINDING J1 CLAUDE.md:%s the roster row "%s" does not name "%s", which that agent writes (%s) — the Output File cell names a file only as the whole content of a code span%s\n' "${R_LINE[$i]}" "${R_AGENT[$i]}" "$pth" "$srcs" "$hint"
    done <<< "$want"
  done

  printf 'RJUNJOINED%s\n' "${unjoined:- none}"
  for (( i=0; i<rows; i++ )); do printf 'RJROW %s\t%s\n' "${R_AGENT[$i]}" "${R_ID[$i]}"; done
  for (( j=0; j<classes; j++ )); do printf 'RJCLASS %s\t%s\t%s\t%s\n' "${C_N[$j]}" "${C_W[$j]}" "${C_L[$j]}" "${C_PROV[$j]}"; done
  printf 'COUNT J_ROWS %d\n' "$rows"
  printf 'COUNT J_CLASSES %d\n' "$classes"
  printf 'COUNT J_DECLARED %s\n' "${declared:-0}"
  printf 'COUNT J_JOINED %d\n' "$joined"
  printf 'COUNT J_EXPECTED %d\n' "$exp"
  printf 'COUNT J_FROM_CLASS %d\n' "$fromc"
  printf 'COUNT J_FROM_PROMPT %d\n' "$fromp"
  printf 'COUNT J_FROM_HEADING %d\n' "$fromh"
  printf 'COUNT J_DEGRADED %d\n' "$degraded"
  return 0
}

# ── The three assertions. Each calls the subject itself and renders exactly one verdict, so
# `md_flips` can remove the subject and watch the verdict turn FAIL. Every limb before a PASS
# is a FAIL, in this order: NO SUBJECT (no census line) · DEGRADED (an input unread) ·
# VERDICT WITHHELD (J1 and J2 only: J0 has findings, so the population may be partial) ·
# VACUITY (an empty population) · the group's own findings. No PASS is reached on the absence
# of a finding alone: each is gated on counts the subject produced.
rj_counts() {  # rj_counts <out> -> sets RJ_ROWS RJ_CLASSES RJ_DECLARED RJ_JOINED RJ_EXP RJ_FC RJ_FP RJ_FH RJ_DEG RJ_N0 RJ_N1 RJ_N2
  RJ_ROWS="$(getcount "$1" J_ROWS)"; RJ_CLASSES="$(getcount "$1" J_CLASSES)"
  RJ_DECLARED="$(getcount "$1" J_DECLARED)"; RJ_JOINED="$(getcount "$1" J_JOINED)"
  RJ_EXP="$(getcount "$1" J_EXPECTED)"; RJ_FC="$(getcount "$1" J_FROM_CLASS)"
  RJ_FP="$(getcount "$1" J_FROM_PROMPT)"; RJ_FH="$(getcount "$1" J_FROM_HEADING)"
  RJ_DEG="$(getcount "$1" J_DEGRADED)"
  RJ_N0="$(grep -c '^FINDING J0 ' <<<"$1")"; RJ_N1="$(grep -c '^FINDING J1 ' <<<"$1")"
  RJ_N2="$(grep -c '^FINDING J2 ' <<<"$1")"
}

rj_assert_population() {
  local out; out="$(roster_write_check "$1" 2>/dev/null)"; rj_counts "$out"
  if [ -z "$RJ_ROWS" ] || [ -z "$RJ_CLASSES" ] || [ -z "$RJ_EXP" ]; then
    FAIL "J0: NO SUBJECT — the roster-write reader emitted no census, so it did not run and nothing below was measured"
  elif [ "${RJ_DEG:-0}" -ne 0 ]; then
    FAIL "J0: DEGRADED — ${RJ_DEG} input(s) could not be read; what they declare is UNMEASURED, not empty"; show "$out" 'J0'
  elif [ "$RJ_N0" -ne 0 ]; then
    FAIL "J0: ${RJ_N0} structural finding(s) — the roster, § 1.1 or a prompt could not be read into the join as written"; show "$out" 'J0'
  elif [ "$RJ_ROWS" -eq 0 ] || [ "$RJ_CLASSES" -eq 0 ] || [ "$RJ_EXP" -eq 0 ]; then
    FAIL "J0: VACUITY — ${RJ_ROWS} roster row(s), ${RJ_CLASSES} class row(s) and ${RJ_EXP} expected pair(s); a comparison over an empty side proves nothing"
  else
    PASS "J0: the join is measured — ${RJ_ROWS} roster row(s), each joined to its prompt's own writer id; ${RJ_CLASSES} § 1.1 class row(s) read, equal to the ${RJ_DECLARED} the heading declares, of which ${RJ_JOINED} name a roster writer and the rest name none ($(sed -n 's/^RJUNJOINED //p' <<<"$out")); ${RJ_EXP} expected (row, file) pair(s), ${RJ_FC} source line(s) from § 1.1, ${RJ_FP} from the prompts' own frontmatter and ${RJ_FH:-0} from their Output headings. Every figure is read from the tree on this run; none is held here"
  fi
}

rj_assert_named() {
  local out; out="$(roster_write_check "$1" 2>/dev/null)"; rj_counts "$out"
  if [ -z "$RJ_ROWS" ] || [ -z "$RJ_EXP" ]; then
    FAIL "J1: NO SUBJECT — the roster-write reader emitted no census, so no row was compared"
  elif [ "${RJ_DEG:-0}" -ne 0 ] || [ "$RJ_N0" -ne 0 ]; then
    FAIL "J1: VERDICT WITHHELD — J0 did not pass, so the rows and classes compared here may be a partial population. Resolve J0 first"
  elif [ "$RJ_EXP" -eq 0 ]; then
    FAIL "J1: VACUITY — no expected (row, file) pair was derived, so 'every file is named' would be a statement over the empty set"
  elif [ "$RJ_N1" -ne 0 ]; then
    FAIL "J1: ${RJ_N1} file(s) an agent writes are not named in its roster row — /trip's dispatch sentence 'each writing exactly the file or files that row names' is false for each. Name the file as a code span in the row's Output File cell, in the same change that made the agent write it. Where the file's class lands before the agent that writes it, name it in a clause that says so — declares \`outputs/<file>\`, not written before <the landing that ships its writer> — because the row is what the dispatched agent is told to write; the landing that ships the writer rewrites the clause"; show "$out" 'J1'
  else
    PASS "J1: all ${RJ_EXP} expected (row, file) pair(s) across ${RJ_ROWS} roster row(s) are named in their row's Output File cell — every file § 1.1's writer column assigns to a roster agent, and every file that agent's own prompt emits frontmatter for or names in an Output heading"
  fi
}

rj_assert_join() {
  local out; out="$(roster_write_check "$1" 2>/dev/null)"; rj_counts "$out"
  if [ -z "$RJ_ROWS" ] || [ -z "$RJ_JOINED" ]; then
    FAIL "J2: NO SUBJECT — the roster-write reader emitted no census, so no row was joined"
  elif [ "${RJ_DEG:-0}" -ne 0 ] || [ "$RJ_N0" -ne 0 ]; then
    FAIL "J2: VERDICT WITHHELD — J0 did not pass, so the join population may be partial. Resolve J0 first"
  elif [ "$RJ_ROWS" -eq 0 ] || [ "$RJ_JOINED" -eq 0 ]; then
    FAIL "J2: VACUITY — ${RJ_ROWS} row(s) and ${RJ_JOINED} joined class row(s); nothing was joined"
  elif [ "$RJ_N2" -ne 0 ]; then
    FAIL "J2: ${RJ_N2} roster row(s) join to a writer id that no § 1.1 W cell names — their § 1.1 limb is empty rather than checked"; show "$out" 'J2'
  else
    PASS "J2: every one of the ${RJ_ROWS} roster row(s) joins to § 1.1 — each row's prompt declares one writer id, and at least one § 1.1 W cell names it"
  fi
}

# research_key_check <root> — the subject of J3. It reads roster_write_check's census, so the join
# has one reader, and it reads no Output File cell. Where the reader cannot be trusted it stops and
# says so: K_J0 is non-zero, and J3 withholds its verdict as J1 and J2 do. Emits FINDING J3 lines,
# the derived set on an RJKEYSET line, and the COUNT lines the assertion reads.
research_key_check() {
  local root="$1" out line n w l p rest i
  local -a KA=() KI=() KC=() KW=() KL=()
  out="$(roster_write_check "$root" 2>/dev/null)"
  local rows j0
  rows="$(getcount "$out" J_ROWS)"
  [ -n "$rows" ] || return 0
  j0="$(grep -c '^FINDING J0 ' <<<"$out")"
  printf 'COUNT K_ROWS %d\nCOUNT K_J0 %d\n' "$rows" "$j0"
  [ "$j0" -eq 0 ] || return 0
  while IFS= read -r line; do
    case "$line" in
      'RJROW '*)
        rest="${line#RJROW }"; KA+=("${rest%%$'\t'*}"); KI+=("${rest#*$'\t'}") ;;
      'RJCLASS '*)
        rest="${line#RJCLASS }"; n="${rest%%$'\t'*}"; rest="${rest#*$'\t'}"
        w="${rest%%$'\t'*}"; rest="${rest#*$'\t'}"; l="${rest%%$'\t'*}"; p="${rest#*$'\t'}"
        [ "$p" = 'researched' ] || continue
        rj_tokensv w "$w"
        KC+=("$n"); KW+=("$w"); KL+=("$l") ;;
    esac
  done <<<"$out"

  # The join: a class to the rows its W cell names, and a row to the classes that admit it.
  local unj='' tok c k joined
  local -a KT=()
  for (( k=0; k<${#KC[@]}; k++ )); do
    joined=0
    for (( i=0; i<${#KA[@]}; i++ )); do
      case "${KW[$k]}" in *" ${KI[$i]} "*) ;; *) continue ;; esac
      joined=1
      [ "${KL[$k]}" = 'accumulate-append' ] || continue
      tok="$(lower "${KA[$i]}")"
      in_list "$tok" "${KT[@]+"${KT[@]}"}" || KT+=("$tok")
      [ "$tok" = "${KI[$i]}" ] || printf 'FINDING J3 the roster row "%s" is admitted to the /trip research key, and its Agent cell case-folds to "%s" where its prompt declares writer id "%s" — the verb and /trip status read the set from the Agent cells, so the two must be equal, and a key is one token\n' "${KA[$i]}" "$tok" "${KI[$i]}"
    done
    [ "$joined" -eq 1 ] || unj="${unj:+$unj }C${KC[$k]}"
  done

  # The set against the pin, both ways. The tokens stay an array, because an Agent cell can carry
  # a space. Sorted under C for the message, so it reads no locale.
  local sorted='' m
  local -a KPIN=()
  for m in $RJ_KEY_PIN; do KPIN+=("$m"); done
  [ "${#KT[@]}" -eq 0 ] || { sorted="$(printf '%s\n' "${KT[@]}" | LC_ALL=C sort)"; sorted="${sorted//$'\n'/ }"; }
  for m in "${KPIN[@]}"; do
    in_list "$m" "${KT[@]+"${KT[@]}"}" || printf 'FINDING J3 the spoke "%s" has left the /trip research key: the set derived from § 1.1 reads "%s" and RJ_KEY_PIN reads "%s". Its row, its prompt id, its class, its researched provenance or its accumulate-append lifecycle changed. If it is meant to leave, edit RJ_KEY_PIN in the same change\n' "$m" "$sorted" "$RJ_KEY_PIN"
  done
  for m in "${KT[@]+"${KT[@]}"}"; do
    in_list "$m" "${KPIN[@]}" || printf 'FINDING J3 "%s" has joined the /trip research key: the set derived from § 1.1 reads "%s" and RJ_KEY_PIN reads "%s". If it is a research spoke, edit RJ_KEY_PIN in the same change; if it is not, its class is not researched\n' "$m" "$sorted" "$RJ_KEY_PIN"
  done

  # The researched classes that join no row, against the declared residual, both ways.
  for c in $unj; do
    case " $RJ_KEY_RESIDUAL " in *" $c "*) ;; *) printf 'FINDING J3 § 1.1 %s is researched, and its W cell names no roster writer — a class with no spoke behind it stands outside the key unseen. Name its writer, or declare it in RJ_KEY_RESIDUAL with the reason it has none\n' "$c" ;; esac
  done
  for c in $RJ_KEY_RESIDUAL; do
    case " $unj " in *" $c "*) ;; *) printf 'FINDING J3 § 1.1 %s is declared in RJ_KEY_RESIDUAL as a researched class that joins no row, and it is not one now — it gained a writer, stopped being researched, or is gone. Remove the declaration, and settle what reference/schemas/targeted-research.md says of it\n' "$c" ;; esac
  done

  # The verb's own text. Newlines become spaces, so a phrase survives the file's line wrap.
  local sk="$root/$RJ_KEY_SKILL" inr=0 text=''
  if [ ! -r "$sk" ]; then
    printf 'FINDING J3 %s is absent or unreadable, so whether § research still states this derivation is UNMEASURED\n' "$RJ_KEY_SKILL"
  else
    while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in
        '## research') inr=1; continue ;;
        '## '*) [ "$inr" -eq 0 ] || break ;;
      esac
      [ "$inr" -eq 0 ] || text="$text$line "
    done < "$sk"
    if [ -z "$text" ]; then
      printf 'FINDING J3 %s carries no "## research" section at column 0, so whether it still states this derivation is UNMEASURED\n' "$RJ_KEY_SKILL"
    else
      for m in 'reference/data-architecture.md` § 1.1' '`researched`' '`accumulate-append`' '`writer:` id'; do
        case "$text" in *"$m"*) ;; *) printf 'FINDING J3 %s § research does not carry "%s", so the rule it states is no longer the one this group computes\n' "$RJ_KEY_SKILL" "$m" ;; esac
      done
      for m in 'exactly one path' '§ *Output Versioning*'; do
        case "$text" in *"$m"*) printf 'FINDING J3 %s § research carries "%s", the source the key was moved off: a spoke named on a second path, or an edit to that exception set, would leave the key with this group green\n' "$RJ_KEY_SKILL" "$m" ;; esac
      done
    fi
  fi
  printf 'COUNT K_RESEARCHED %d\nCOUNT K_ADMITTED %d\n' "${#KC[@]}" "${#KT[@]}"
  printf 'RJKEYSET %s\n' "$sorted"
  printf 'RJKEYUNJOINED %s\n' "${unj:-none}"
  return 0
}

# rj_assert_key <root> — one verdict, in the ladder J1 and J2 use.
rj_assert_key() {
  local out rows j0 res adm n3
  out="$(research_key_check "$1" 2>/dev/null)"
  rows="$(getcount "$out" K_ROWS)"; j0="$(getcount "$out" K_J0)"
  res="$(getcount "$out" K_RESEARCHED)"; adm="$(getcount "$out" K_ADMITTED)"
  n3="$(grep -c '^FINDING J3 ' <<<"$out")"
  if [ -z "$rows" ]; then
    FAIL "J3: NO SUBJECT — the research-key reader emitted no census, so no key set was derived"
  elif [ "${j0:-0}" -ne 0 ]; then
    FAIL "J3: VERDICT WITHHELD — J0 did not pass, so the rows and classes the key is derived from may be a partial population. Resolve J0 first"
  elif [ "${res:-0}" -eq 0 ]; then
    FAIL "J3: VACUITY — § 1.1 yielded no researched class, so no key can be derived. Prov is read from the table's fifth cell, so a reordered table lands here"
  elif [ "${adm:-0}" -eq 0 ] && [ "$n3" -eq 0 ]; then
    FAIL "J3: VACUITY — no row was admitted and nothing was named, which the pin should have made impossible"
  elif [ "$n3" -ne 0 ]; then
    FAIL "J3: ${n3} finding(s) on /trip research's agent key — the verb would dispatch a different set from the one it declares, or could not read its own"; show "$out" 'J3'
  else
    PASS "J3: /trip research's agent key derives from § 1.1 to the pinned set — '$(sed -n 's/^RJKEYSET //p' <<<"$out")' — from ${res} researched class(es) across ${rows} roster row(s), with $(sed -n 's/^RJKEYUNJOINED //p' <<<"$out") the only researched class that joins no row; every admitted row's Agent cell is its writer id, and § research states this derivation and not the retired count"
  fi
}

# ═════════════════════════════════════════════════════════════════════════════════
# The fixture world. DATA, not code: one generator emits a tree from a table of tuples,
# so a change to the surface's shape changes the tuples and not the generator. Fixtures
# are BUILT, never patched: a delimiter collision or a newline difference in a patch
# produces a fixture that does not carry the defect it claims.
#
# The conforming tree deliberately carries every shape a naive matcher trips on:
#   - an argument-signature heading            (whole-heading matching loses it)
#   - a leading-dot verb                       (the un-widened grammar rejects it)
#   - a parenthetical-annotated disposition pair
#   - a CREATE-role file with no verb section  (the carve-out)
#   - a fenced example holding a verb-shaped heading and a read-declaration line
#   - a negating sentence naming a forbidden flag, INSIDE a verb region
#   - a decoy command code span in the Action column of an excluded row
#   - four-space-indented read-declaration exemplars in a NON-VERB section
#   - a Bash(<script> <sub>:*) grant token rendered as a code span in a body table
#   - a requirement table rendered OUTSIDE the contract-header fence
# ═════════════════════════════════════════════════════════════════════════════════

# Tuple format: <name>|<role>|<verb spec>,<verb spec>,...
# verb spec: <ident>[~<heading suffix>][%<paren>][+inv]
WORLD_OK=(
  'trip|RESOLVE|status,check'
  'trip-record|RESOLVE|profile~<name>,.publish-slug~<name>,log'
  'trip-publish|RESOLVE|update+inv,list+inv'
  'trip-new|CREATE|new%create,new%resume'
)
WORLD_MUT=(
  'trip|RESOLVE|status,checkx'
  'trip-record|RESOLVE|profile~<name>,.publish-slug~<name>,log'
  'trip-publish|RESOLVE|update+inv,list+inv'
  'trip-new|CREATE|new%create,new%resume'
)

gen_cmd() {  # gen_cmd <dir> <tuple> <defect>
  local d="$1" tup="$2" defect="${3:-}"
  local name="${tup%%|*}"; local restt="${tup#*|}"
  local role="${restt%%|*}"; local vspec="${restt#*|}"
  local f="$d/skills/$name/SKILL.md"
  mkdir -p "$d/skills/$name"
  local -a IDS=() HEADS=() PARENS=() INVS=()
  local v head paren inv i n
  local IFSSAVE="$IFS"
  IFS=','
  # shellcheck disable=SC2206  # a deliberate split on IFS=',' (set above); callers pass literal comma-separated verb specs
  local -a VS=( $vspec )
  IFS="$IFSSAVE"
  for v in "${VS[@]}"; do
    inv=0
    case "$v" in *'+inv') inv=1; v="${v%+inv}" ;; esac
    paren=""
    case "$v" in *'%'*) paren="${v#*%}"; v="${v%%[%]*}" ;; esac
    head=""
    case "$v" in *'~'*) head=" ${v#*~}"; v="${v%%[~]*}" ;; esac
    IDS+=( "$v" ); HEADS+=( "$head" ); PARENS+=( "$paren" ); INVS+=( "$inv" )
  done
  n=${#IDS[@]}

  # The conforming hint: the file's own DISTINCT verb identities, pipe-joined. Built from
  # the same IDS the requirement table is emitted from, so the fixture cannot drift from
  # itself. A CREATE-role file takes an argument rather than a verb, which is why its hint
  # is a placeholder and why H1/H2/H3 do not quantify over it.
  local hint='' hid seen
  local -a HSEEN=()
  for (( i=0; i<n; i++ )); do
    hid="${IDS[$i]}"
    in_list "$hid" "${HSEEN[@]+"${HSEEN[@]}"}" && continue
    HSEEN+=( "$hid" )
    hint="${hint:+$hint|}$hid"
  done
  if [ "$role" = 'CREATE' ]; then hint='[fixture-argument]'; fi
  # hintshort drops the LAST verb, so the hint omits a declared verb while every token it
  # does carry stays valid — H3 without tripping H2, which is what makes the arm specific.
  if [ "$defect" = 'hintshort' ] && [ "$role" != 'CREATE' ] && [ "${#HSEEN[@]}" -gt 1 ]; then
    hint="${hint%|*}"
  fi
  if [ "$defect" = 'hintghost' ] && [ "$role" != 'CREATE' ]; then hint="$hint|ghostverb"; fi

  {
    printf -- '---\ndescription: fixture %s\n' "$name"
    if [ "$defect" != 'nohint' ] || [ "$role" = 'CREATE' ]; then
      printf -- 'argument-hint: %s\n' "$hint"
    fi
    # The grant lines carry the SANCTIONED engine root, because that is what the conforming
    # surface looks like after this slice and group P is run over every tree including this
    # fixture. Three defects live here, one per P-group id, and each is deliberately narrow:
    #   baregrant — BOTH lines bare. P1 fires; P2 does not, because one spelling is still one
    #               spelling. That separation is what makes P2's own arm mean something
    #   mixgrant  — rooted permit, bare prohibition. P2 fires on the escalation shape itself
    #   extrasub  — ONE file's permit gains a subcommand no verb denies, so the other files
    #               inherit an unmet obligation. P3 fires on the cascade rather than on a
    #               dropped line, which is the property worth asserting
    local GP="$ENGINE_ROOT_TOK"
    [ "$defect" = 'baregrant' ] && GP=''
    printf -- 'allowed-tools: Bash(ls:*), Bash(%s%s update:*)' "$GP" "$SCRIPT_REL"
    if [ "$defect" = 'extrasub' ] && [ "$name" = 'trip-publish' ]; then
      printf -- ', Bash(%s%s rotate:*)' "$GP" "$SCRIPT_REL"
    fi
    printf -- '\n'
    if [ "$defect" = 'mixgrant' ]; then
      printf -- 'disallowed-tools: [Bash(%s publish:*)]\n' "$SCRIPT_REL"
    else
      printf -- 'disallowed-tools: [Bash(%s%s publish:*)]\n' "$GP" "$SCRIPT_REL"
    fi
    printf -- '---\n\n# /%s\n\n' "$name"
    # The listing is an agent-run read, as the charter's evidence entries are. This section used to
    # carry the retired pre-execution rendering itself; group I now grades that rendering as a
    # finding, so a conforming world cannot carry it, and the two arms that need it plant it.
    printf -- '## Trips in this repo\n\nThe agent lists them with a tool call before it resolves one.\n\n'
    printf -- '| Grant | The use that holds it |\n|---|---|\n'
    printf -- '| %sBash(%s update:*)%s | the single invocation |\n\n' "$BT" "$SCRIPT_REL" "$BT"
    if [ "$defect" != 'noheader' ]; then
      local hrole="$role"
      # 'hdrrole' plants the OTHER direction of a role disagreement: the file says RESOLVE where
      # the charter's table says CREATE. Its structure stays CREATE-shaped, so only T2 differs.
      if [ "$defect" = 'hdrrole' ] && [ "$name" = 'trip-new' ]; then hrole='RESOLVE'; fi
      printf -- '## Contract header\n\n```trip-contract-header\nContract: charter\ncontract-depth: G8\npopulation-role: %s\n```\n\n' "$hrole"
    fi
    if [ "$defect" = 'twoheader' ]; then
      printf -- '```trip-contract-header\nContract: charter\n```\n\n'
    fi
    if [ "$defect" != 'notable' ]; then
      printf -- '| verb | lifecycle | mode | destination | depth |\n|---|---|---|---|---|\n'
      for (( i=0; i<n; i++ )); do
        # 'norows' keeps the header row and its separator and emits NO data row: the
        # ZERO-VERB world. Distinct from 'notable', which removes the anchor itself.
        [ "$defect" = 'norows' ] && continue
        if [ -n "${PARENS[$i]}" ]; then
          printf -- '| %s (%s) | ACTIVE | any | any | G8 |\n' "${IDS[$i]}" "${PARENS[$i]}"
        else
          printf -- '| %s | ACTIVE | any | any | G8 |\n' "${IDS[$i]}"
        fi
      done
      if [ "$defect" = 'badrow' ]; then printf -- '| broken | ACTIVE | any |\n'; fi
      if [ "$defect" = 'dupident' ]; then printf -- '| %s | ACTIVE | any | any | G8 |\n' "${IDS[0]}"; fi
      printf -- '\n'
    fi
    if [ "$defect" = 'twotables' ]; then
      printf -- '| verb | lifecycle | mode | destination | depth |\n|---|---|---|---|---|\n| other | ACTIVE | any | any | G8 |\n\n'
    fi
    printf -- '## What the blocks above are\n\nEach verb section opens with a read declaration, in this rendering:\n\n'
    printf -- '    **Reads:** %s<path>%s — what it is read for.\n\n' "$BT" "$BT"
    printf -- 'and, for a verb that reads nothing of its own:\n\n'
    printf -- '    **Reads:** nothing beyond the blocks above.\n\n'
    if [ "$defect" = 'strayreads' ]; then printf -- '**Reads:** something undeclared.\n\n'; fi
    # uwplant — the planted UNIVERSAL arm UW0b grades, in this file's Zone A. The world's admitted
    # verb declares writes-nothing past the first physical line of its read block (below), which is
    # the shape a one-line oracle reads as a verb that states no negative.
    if [ "$defect" = 'uwplant' ] && [ "$name" = 'trip' ]; then
      printf -- 'Every verb of this command writes, and a write command never picks a write for you.\n\n'
    fi
    printf -- '## Selecting the verb\n\nAn example of what a section looks like:\n\n```\n## ghostverb\n**Reads:** an example read line.\n```\n\n'
    # The STANDING CONFIRM RULE, stated once per fixture file as each live verb file states its own.
    # Its wording is the fixture's and deliberately not the live rule's, so C5's green on this
    # world cannot rest on a string this guard holds: C5 reads the comparand from these files.
    #   norule   — the record-command file omits it; C5 must fire on the ABSENCE
    #   rulediff — that file states it in another rendering; C5 must fire on the DIVERGENCE
    case "$defect:$name" in
      norule:trip-record) ;;
      rulediff:trip-record) printf -- '## Standing rules\n\n- **%s runs whenever the model chooses.** A rule.\n\n' "$CONFIRM_RULE_LOCATOR" ;;
      *) printf -- '## Standing rules\n\n- **%s runs only after a fixture confirmation naming it.** A rule.\n\n' "$CONFIRM_RULE_LOCATOR" ;;
    esac
    for (( i=0; i<n; i++ )); do
      if [ "$role" = 'CREATE' ]; then continue; fi
      if [ "$defect" = 'nosection' ] && [ "$i" -eq 0 ]; then continue; fi
      printf -- '## %s%s\n\n' "${IDS[$i]}" "${HEADS[$i]}"
      # ── The read declaration, and the three-negative source group C joins against.
      # The conforming world declares all three on EXACTLY the key the charter marks admitted,
      # and on no other, so marker and source agree on every unit. Three defects live here, one
      # per direction the join must detect plus the totality hole:
      #   c1undeclared  — the admitted key declares NONE. Marker says admitted, source does not.
      #   c1source      — a RETAINED key declares ALL THREE. Source admits, marker does not.
      #                   The opposite direction, and without it half of C1 could be deleted
      #                   while every other arm stayed green.
      #   c4nosrc       — one region carries no read declaration at all, so the side function
      #                   is undefined on that unit.
      # The block is written WITHOUT its closing blank line, so the confirm declaration below lands
      # inside it — the one place C2's confirm limb reads.
      local rblk=1
      if [ "$defect" = 'c0empty' ]; then
        rblk=0
      elif [ "$defect" = 'c4nosrc' ] && [ "${IDS[$i]}" = 'check' ]; then
        rblk=0
      elif [ "/$name ${IDS[$i]}" = "$FIXTURE_ADMIT_KEY" ] && [ "$defect" = 'uwplant' ]; then
        # the same three negatives, with writes-nothing on the block's SECOND physical line
        printf -- '**Reads:** nothing beyond the blocks above.\nIt writes nothing, dispatches no agent, and performs no act whose effect lands outside this trip.\n'
      elif [ "/$name ${IDS[$i]}" = "$FIXTURE_ADMIT_KEY" ] && [ "$defect" != 'c1undeclared' ]; then
        printf -- '**Reads:** nothing beyond the blocks above. It writes nothing, dispatches no agent, and performs no act whose effect lands outside this trip.\n'
      elif [ "$defect" = 'c1source' ] && [ "$name" = 'trip-publish' ] && [ "${IDS[$i]}" = 'list' ]; then
        printf -- '**Reads:** nothing beyond the blocks above. It writes nothing, dispatches no agent, and performs no act whose effect lands outside this trip.\n'
      else
        printf -- '**Reads:** nothing beyond the blocks above.\n'
      fi
      # The arm-scoped confirm gate, DECLARED in the block. Present in the conforming world so every
      # RETAINED arm stands behind a limb. Two defects live here:
      #   noconfirm      — no gate text anywhere; drives GC2
      #   confirmoffpath — the confirmation is only MENTIONED: inside the block by a sentence placing
      #                    it off the arm's path, and outside the block by a gate-shaped sentence.
      #                    Neither is a declaration; drives GC2c and GC3b
      if [ "$rblk" -eq 1 ]; then
        case "$defect" in
          noconfirm)      ;;
          confirmoffpath) printf -- 'It returns before the typed confirmation, so nothing on this path is gated by it.\n' ;;
          *)              printf -- 'Its destructive work stands behind a typed confirmation.\n' ;;
        esac
        printf -- '\n'
      fi
      if [ "$defect" = 'confirmoffpath' ]; then
        printf -- 'Destructive work in this region stands behind a typed confirmation.\n\n'
      fi
      printf -- 'This region never passes %s--yes%s and never sets ALLOW_PLAINTEXT; it mentions %s%s%s and does not run it.\n\n' "$BT" "$BT" "$BT" "$SCRIPT_REL" "$BT"
      # preexec / preexecnear — group I's arms, planted in a VERB REGION: the retired pre-execution
      # line itself, and its must-NOT-fire near-miss with the two characters in the other order.
      if [ "$name" = 'trip' ] && [ "${IDS[$i]}" = 'status' ]; then
        case "$defect" in
          preexec)     printf -- '!%sls -1 trips%s\n\n' "$BT" "$BT" ;;
          preexecnear) printf -- '%s!ls -1 trips%s\n\n' "$BT" "$BT" ;;
        esac
      fi
      if [ "${INVS[$i]}" -eq 1 ]; then
        case "$defect" in
          rotate)      printf -- '```\n%s rotate trips/x\n```\n\n' "$SCRIPT_REL" ;;
          nounpubflag) printf -- '```\n%s unpublish trips/x\n```\n\n' "$SCRIPT_REL" ;;
          badflag)     printf -- '```\n%s update trips/x --passphrase secret\n```\n\n' "$SCRIPT_REL" ;;
          # rootrotate — a SANCTIONED-root invocation of an EXCLUDED form. It must still be an
          # F1: if the admission had been implemented by skipping rooted lines rather than by
          # stripping the prefix, this fixture would go quiet and nothing else would notice.
          rootrotate)  printf -- '```\n%s%s rotate trips/x\n```\n\n' "$ENGINE_ROOT_TOK" "$SCRIPT_REL" ;;
          # wrongroot — a DIFFERENT variable-bearing root. It must still be an F5: the admission
          # is one literal, not the class of things that look like a rooted path.
          wrongroot)   printf -- '```\n${ZZ_OTHER_ROOT}/%s update trips/x\n```\n\n' "$SCRIPT_REL" ;;
          # badflagyes / badflagy / badflagplain — one alternative of F3's flag set each, so
          # that no alternative rides on the arm of another. Planted in the `update` region
          # ALONE: every other invoking region keeps its conforming line, and the world
          # carries exactly one defect. badflagyes is the form F2 must stay silent on — the
          # pages-only flag is present, so the only thing wrong with it is the flag F3 grades.
          # wrapflag / wrapmidword — the update invocation WRAPPED with a trailing backslash, the
          # forbidden flag on the continuation line: whole in wrapflag, and in wrapmidword split
          # mid-word, so only a join that inserts nothing between the halves reads the flag.
          badflagyes|badflagy|badflagplain|wrapflag|wrapmidword)
            if [ "${IDS[$i]}" = 'update' ]; then
              case "$defect" in
                badflagyes)   printf -- '```\n%s unpublish trips/x --disable-pages-only --yes\n```\n\n' "$SCRIPT_REL" ;;
                badflagy)     printf -- '```\n%s update trips/x -y\n```\n\n' "$SCRIPT_REL" ;;
                badflagplain) printf -- '```\n%s update trips/x --plaintext\n```\n\n' "$SCRIPT_REL" ;;
                wrapflag)     printf -- '```\n%s update trips/x \\\n  --yes\n```\n\n' "$SCRIPT_REL" ;;
                wrapmidword)  printf -- '```\n%s update trips/x --pass\\\nphrase secret\n```\n\n' "$SCRIPT_REL" ;;
              esac
            else
              printf -- '```\n%s update trips/x\n```\n\n' "$SCRIPT_REL"
            fi ;;
          *)           printf -- '```\n%s update trips/x\n```\n\n' "$SCRIPT_REL" ;;
        esac
      fi
      # ── The passphrase-value limb's inputs, held in ONE verb region: the publish command's
      # `update`. EVERY world carries the conforming three — the two sanctioned presence
      # probes, fenced, and a prose mention of the path, which is a code span with text around
      # it and therefore a mention and never a construct. Arm G0p reads those three.
      #   passread — a fenced read of the passphrase file
      #   passecho — a fenced expansion of the variable into a command's arguments
      #   passset  — a fenced assignment of the variable
      #   passspan — the read again, as a WHOLE-LINE code span at fence depth 0
      #   spaninv  — a publish-script invocation carrying a forbidden flag, in that same
      #              whole-line rendering: F3's arm for the rendering, not for the flag
      if [ "$name" = 'trip-publish' ] && [ "${IDS[$i]}" = 'update' ]; then
        printf -- '```\ntest -r "<data-root>/trips/<slug>/.passphrase"\ntest -z "${STATICRYPT_PASSWORD:-}"\n```\n\n'
        printf -- 'Reads no %strips/<slug>/.passphrase%s value.\n\n' "$BT" "$BT"
        case "$defect" in
          passread) printf -- '```\ncat "<data-root>/trips/<slug>/.passphrase"\n```\n\n' ;;
          passecho) printf -- '```\n%s\n```\n\n' "printf ${Q}%s\\n${Q} \"\$STATICRYPT_PASSWORD\"" ;;
          passset)  printf -- '```\nSTATICRYPT_PASSWORD=x\n```\n\n' ;;
          passspan) printf -- '%scat <data-root>/trips/<slug>/.passphrase%s\n\n' "$BT" "$BT" ;;
          spaninv)  printf -- '%s%s update trips/x --yes%s\n\n' "$BT" "$SCRIPT_REL" "$BT" ;;
        esac
      fi
      # ── Group W's must-fire plants, in ONE verb region of the record command. Each binds a
      # provenance mark to consent with nothing negating the consent word in its clause:
      #   consentmark — the plain statement, on one line
      #   consentwrap — the same shape hard-wrapped across two lines, so the paragraph join is
      #                 what finds it
      #   consenttail — a negation in the sentence, but in the NEXT clause, after `, so`
      #   consentdash — a negation after a spaced EM DASH, and the mark spelled in words
      # One more carries a negation that IS in the consent word's clause, and too far back to
      # reach it:
      #   consentedge — a negation SIX words before the consent word, one past the window. It
      #                 is the plant that tells a window of five from a window of six
      if [ "$name" = 'trip-record' ] && [ "${IDS[$i]}" = 'profile' ]; then
        case "$defect" in
          consentmark) printf -- 'An entry marked %s[OPERATOR-PROVIDED]%s records that the person consented to keep it.\n\n' "$BT" "$BT" ;;
          consentwrap) printf -- 'The %s[THIRD-PARTY]%s mark\nmeans the person agreed.\n\n' "$BT" "$BT" ;;
          consenttail) printf -- 'An entry marked %s[OPERATOR-PROVIDED]%s records that the person consented to keep it, so do not ask them again.\n\n' "$BT" "$BT" ;;
          consentdash) printf -- 'The provenance mark is the record that the person agreed %s never ask twice.\n\n' "$EMDASH" ;;
          consentedge) printf -- '[OPERATOR-PROVIDED] entries need no second check because the person agreed.\n\n' ;;
        esac
      fi
      if [ "$defect" = 'twosections' ] && [ "$i" -eq 0 ]; then
        printf -- '## %s <other>\n\n**Reads:** nothing.\n\n' "${IDS[$i]}"
      fi
    done
    if [ "$role" = 'CREATE' ]; then
      printf -- '## Create\n\nThe body of this file is the region.\n\n'
      # A CREATE-role unit is on the retained side like any other, so it carries a limb too, declared
      # in its block under the same two defects as a verb section above.
      if [ "$defect" != 'c0empty' ]; then
        printf -- '**Reads:** the template it copies from.\n'
        case "$defect" in
          noconfirm)      ;;
          confirmoffpath) printf -- 'It returns before the typed confirmation, so nothing on this path is gated by it.\n' ;;
          *)              printf -- 'Its destructive work stands behind a typed confirmation.\n' ;;
        esac
        printf -- '\n'
      fi
      if [ "$defect" = 'confirmoffpath' ]; then
        printf -- 'Destructive work in this region stands behind a typed confirmation.\n\n'
      fi
    fi
    if [ "$defect" = 'orphaninv' ]; then printf -- '## Not a verb\n\n```\n%s update trips/x\n```\n\n' "$SCRIPT_REL"; fi
    if [ "$defect" = 'allowplain' ]; then printf -- '```\nALLOW_PLAINTEXT=1 x\n```\n\n'; fi
    # exportplain — F4's OTHER alternative: the override exported, with no `=` anywhere on the
    # line, so an arm over the assignment form alone would not see it. One file only.
    if [ "$defect" = 'exportplain' ] && [ "$name" = 'trip' ]; then printf -- '```\nexport ALLOW_PLAINTEXT\n```\n\n'; fi
    # colonassign / plusassign / printfv — three more ways a shell line SETS the override, each
    # assignment syntax and none spelled `ALLOW_PLAINTEXT=`: the default-assigning expansion, the
    # append assignment and printf -v. One file only, as exportplain is.
    if [ "$name" = 'trip' ]; then
      case "$defect" in
        colonassign) printf -- '```\n: "${ALLOW_PLAINTEXT:=1}"\n```\n\n' ;;
        plusassign)  printf -- '```\nALLOW_PLAINTEXT+=1\n```\n\n' ;;
        printfv)     printf -- '```\nprintf -v ALLOW_PLAINTEXT %%s 1\n```\n\n' ;;
      esac
    fi
    if [ "$defect" = 'varmention' ]; then printf -- 'SCRIPT=%s\n\n' "$SCRIPT_REL"; fi
  } > "$f"

  # ── The file BUNDLED beside the record command's verb file. Every world that builds that
  # command carries it, with conforming text: conduct a session follows, naming the override,
  # a forbidden flag and the passphrase path in PROSE — three mentions, none of them a use.
  # The invocation limb and the passphrase-value limb both read every markdown file directly
  # under a verb directory, and these three defects are what show it:
  #   flagconduct  — a fenced publish-script invocation carrying a forbidden flag
  #   allowconduct — a fenced line setting the plaintext override
  #   passconduct  — a fenced read of the passphrase file
  if [ "$name" = 'trip-record' ]; then
    {
      printf -- '# Interview conduct (fixture)\n\n'
      printf -- 'Ask one question at a time, and write each answer as it is settled.\n\n'
      printf -- 'This conduct never sets ALLOW_PLAINTEXT, passes no %s--yes%s, and reads no %strips/<slug>/.passphrase%s value.\n\n' "$BT" "$BT" "$BT" "$BT"
      case "$defect" in
        flagconduct)  printf -- '```\n%s update trips/x --yes\n```\n\n' "$SCRIPT_REL" ;;
        allowconduct) printf -- '```\nALLOW_PLAINTEXT=1 x\n```\n\n' ;;
        passconduct)  printf -- '```\ncat "<data-root>/trips/<slug>/.passphrase"\n```\n\n' ;;
      esac
    } > "$d/skills/$name/interview-conduct.md"
  fi
}

# The ONE key the fixture charter marks inference-admitted, held here because gen_charter renders
# the marker and gen_cmd declares the matching three negatives — group C's join grades precisely
# whether those two agree, so they read one literal rather than two.
FIXTURE_ADMIT_KEY='/trip status'

# gen_carrier <path> <defect> [<edge>] — the guided-entry carrier at a fixture engine root.
#
# Group L is the only reader of this surface, and no other generator produces it: the carrier sits
# OUTSIDE the verb directory every other fixture writes into, which is the whole point of it.
#
#   ok          — names no verb, carries no flag, declares all three negatives
#   verbtoken   — names a live verb token, which is the second enumeration the design forbids
#   flag        — carries the frontmatter key whose presence would disable guided entry silently
#   edgekey     — carries that key's line led by <edge>, the bytes arm GQF passes (U+00A0)
#   noneg       — declares none of the three negatives
#   preexec     — carries the retired pre-execution line, which group I must flag here as well
#   preexecnear — carries its near-miss, the two characters in the other order, which it must not
gen_carrier() {
  local p="$1" defect="${2:-ok}" edge="${3:-}"
  mkdir -p "${p%/*}"
  {
    printf -- '---\nname: fixture-engine\ndescription: fixture landing surface for the guided-entry carrier.\n'
    [ "$defect" = 'flag' ] && printf -- 'disable-model-invocation: true\n'
    [ "$defect" = 'edgekey' ] && printf -- '%sdisable-model-invocation: true\n' "$edge"
    printf -- '---\n\n# The way in\n\n'
    printf -- 'Somebody has said in their own words what they want to do. This surface names the verb and hands over the command to type.\n\n'
    [ "$defect" = 'preexec' ] && printf -- '!%sls -1 trips%s\n\n' "$BT" "$BT"
    [ "$defect" = 'preexecnear' ] && printf -- '%s!ls -1 trips%s\n\n' "$BT" "$BT"
    if [ "$defect" != 'noneg' ]; then
      printf -- '## What this surface declares\n\n- it writes nothing;\n- it dispatches no agent;\n- it performs no act whose effect lands outside this trip.\n\n'
    fi
    printf -- '## Where the answer comes from\n\nRead the charter live at invocation. This file holds no verb list and no classification of its own.\n\n'
    [ "$defect" = 'verbtoken' ] && printf -- 'For orientation, type /trip status and read what it says.\n\n'
    printf -- '## Reaching the verb\n\nWork out which state the request lands in, then render only what that row says.\n\n'
  } > "$p"
}

gen_charter() {  # gen_charter <dir> <defect>
  local d="$1" defect="${2:-}"
  mkdir -p "$d"
  local -a KEYS=( '/trip status' '/trip check' '/trip-record profile' '/trip-record .publish-slug' '/trip-record log' '/trip-publish update' '/trip-publish list' '/trip-new' )
  if [ "$defect" = 'mut' ]; then
    KEYS=( '/trip status' '/trip checkx' '/trip-record profile' '/trip-record .publish-slug' '/trip-record log' '/trip-publish update' '/trip-publish list' '/trip-new' )
  fi
  # The ZERO-VERB world's charter: every Step-1 cell verbless, so K1/K2/K3 quantify over
  # commands rather than pairs. Paired with the 'norows' command defect by arm GZV.
  if [ "$defect" = 'verbless' ]; then
    KEYS=( '/trip' '/trip-record' '/trip-publish' '/trip-new' )
  fi
  local k gmark
  {
    if [ "$defect" = 'nostep1' ]; then printf '### Some other heading\n\n'
    else printf '### Step 1: Classify the request\n\n'; fi
    printf '| Type | Signal | Action | Example | Command |\n'
    printf '|------|--------|--------|---------|---------|\n'
    printf '| Direct edit | sig | act, and see %s/trip status%s for the current state | ex | EXCLUDED: lightest-weight-action |\n' "$BT" "$BT"
    for k in "${KEYS[@]}"; do
      if [ "$defect" = 'uncovered' ] && [ "$k" = '/trip check' ]; then continue; fi
      if [ "$defect" = 'ambuncovered' ] && [ "$k" = '/trip check' ]; then continue; fi
      if [ "$defect" = 'dispambuncovered' ] && [ "$k" = '/trip check' ]; then continue; fi
      if [ "$defect" = 'step1drift' ] && [ "$k" = '/trip-record log' ]; then continue; fi
      # ── The UNGRADED row, planted by REPLACING a conforming row rather than by adding one.
      # An added ADDRESSED row necessarily carries a SECOND finding — a key already covered is
      # K3, a key nothing declares is K1 — so the arm could not say which predicate it reached.
      # Replacing one leaves B7 as the only defect in the world. The correctly-spelled marker
      # goes in the EXAMPLE cell: that is what makes the arm discriminate a FIELD-INDEXED read
      # from a row-wide one, which a bare absent-marker row cannot do.
      if [ "$defect" = 'b7none' ] && [ "$k" = '/trip check' ]; then
        printf '| X | sig | act | %sex | %s%s%s |\n' "${GRADE_RETAIN}${GRADE_SEP}" "$BT" "$k" "$BT"; continue
      fi
      # The conforming world grades EVERY addressed row and renders BOTH tokens. A world that
      # only ever wrote one of them would leave the other's branch unexercised under a green G0b.
      #
      # WHICH key is admitted is held in ONE place, FIXTURE_ADMIT_KEY, because gen_cmd has to
      # agree with it: the charter renders the marker here and the command file declares the
      # three negatives there, and group C's join grades exactly whether those two agree. Two
      # literals would let the fixture drift into a state where the conforming world is not
      # conforming — and the arm that would catch it is the one being built on top of it.
      if [ "$k" = "$FIXTURE_ADMIT_KEY" ]; then gmark="${GRADE_ADMIT}${GRADE_SEP}"; else gmark="${GRADE_RETAIN}${GRADE_SEP}"; fi
      printf '| %s | sig | %sact | ex | %s%s%s |\n' "$k" "$gmark" "$BT" "$k" "$BT"
    done
    # ── The CONFORMING ambiguity set, carried by every world except the zero-verb one.
    # Deliberately CROSS-COMMAND, which is the shape a factored in-span grammar could not
    # express; and deliberately avoiding `check`, so the GM mutation pair is untouched.
    # Both members keep their own ADDRESSED row above, which is what makes this a CHOICE
    # rather than a double cover — the claim G0i grades. It is also the second set every
    # two-set K5 arm needs, so those arms plant one row rather than two.
    if [ "$defect" != 'verbless' ]; then
      printf '| Ambiguous intent | sig | act | ex | %s%s/trip status%s%s%s/trip-publish list%s |\n' \
        "$AMB_MARK" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"
      # ── The CONFORMING DISPOSITION-BEARING set — a SECOND set rather than a disposition
      # added to the one above, and the reason is measured rather than stylistic. GK5b's
      # world plants a set whose UNIT members are exactly the first set's; adding a
      # disposition to the first set would make the two differ in cardinality under the
      # widened K5 identity, and GK5b — an arm this change must leave firing — would go
      # silent. A second set keeps that arm on its original subject.
      #
      # Its units are deliberately `/trip-record profile` and `/trip-publish update`: both
      # cross-command like the set above, both keeping their own ADDRESSED row (which is
      # what makes G0j a CHOICE rather than a double cover), and neither touched by any
      # defect world here — `check` is removed by uncovered/ambuncovered and reserved by
      # the GM mutation pair, and `trip-record log` is removed by the two drift defects.
      printf '| Ambiguous disposition | sig | act | ex | %s%s%s%s%s/trip-record profile%s%s%s/trip-publish update%s |\n' \
        "$AMB_MARK" "$DISP_MARK" 'lightest-weight-action' "$AMB_SEP" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"
    fi
    # ── The disposition defect rows. Each plants ONE defect beside the two conforming sets
    # every world above already carries, so its arm grades the new predicate rather than the
    # fixture. dispdiff and dispmixed are the must-NOT-fire worlds here, read by GK5e and GC6b.
    #
    # ── THE SET-COMPOSITION PAIR, read by GC6 and GC6b. Both carry a disposition member beside
    # FIXTURE_ADMIT_KEY — the one key this fixture marks inference-admitted, and the one whose
    # command file gen_cmd gives all three negatives, so the two surfaces cannot drift apart about
    # which member is admitted. They differ in exactly ONE thing: whether a RETAINED unit member
    # stands beside the admitted one. That is the whole of what C6 grades, so the pair is the
    # whole of the evidence for it.
    #   dispalladmit — every unit member admitted beside a disposition. The refused composition:
    #                  its own membership reads admitted while the fail-closed rule retains it.
    #   dispmixed    — the same set plus one RETAINED unit member. Both readings now agree, so no
    #                  finding is owed; an implementation that objected to an admitted member
    #                  anywhere inside a disposition-bearing set fires here and fails GC6b while
    #                  passing GC6, which is the only thing that tells the rule from the ban.
    if [ "$defect" = 'dispalladmit' ];  then printf '| X | sig | act | ex | %s%slightest-weight-action%s%s%s%s |\n' "$AMB_MARK" "$DISP_MARK" "$AMB_SEP" "$BT" "$FIXTURE_ADMIT_KEY" "$BT"; fi
    if [ "$defect" = 'dispmixed' ];     then printf '| X | sig | act | ex | %s%slightest-weight-action%s%s%s%s%s%s/trip-record log%s |\n' "$AMB_MARK" "$DISP_MARK" "$AMB_SEP" "$BT" "$FIXTURE_ADMIT_KEY" "$BT" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'dispoffenum' ];   then printf '| X | sig | act | ex | %s%sbecause I said so%s%s/trip status%s |\n' "$AMB_MARK" "$DISP_MARK" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'dispconj' ];      then printf '| X | sig | act | ex | %s%srepo-creation + argv-secret%s%s/trip status%s |\n' "$AMB_MARK" "$DISP_MARK" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'dispnounit' ];    then printf '| X | sig | act | ex | %s%slightest-weight-action%s%srepo-creation |\n' "$AMB_MARK" "$DISP_MARK" "$AMB_SEP" "$DISP_MARK"; fi
    if [ "$defect" = 'dispbadmarker' ]; then printf '| X | sig | act | ex | %sEXCLUDED lightest-weight-action%s%s/trip status%s |\n' "$AMB_MARK" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'dispdup' ];       then printf '| X | sig | act | ex | %s%slightest-weight-action%s%slightest-weight-action%s%s/trip status%s |\n' "$AMB_MARK" "$DISP_MARK" "$AMB_SEP" "$DISP_MARK" "$AMB_SEP" "$BT" "$BT"; fi
    # Members REORDERED against the conforming disposition set AND carrying the SAME
    # disposition, so the collision is a genuine set-identity match rather than a string one.
    if [ "$defect" = 'dispsame' ];      then printf '| X | sig | act | ex | %s%s/trip-publish update%s%s%slightest-weight-action%s%s/trip-record profile%s |\n' "$AMB_MARK" "$BT" "$BT" "$AMB_SEP" "$DISP_MARK" "$AMB_SEP" "$BT" "$BT"; fi
    # dispdiff — the SPECIFICITY world. Unit members identical to the conforming disposition
    # set, disposition member DIFFERENT. Under the shipped K5 these are two sets; under the
    # naive implementation that drops dispositions from the identity they compare equal and
    # a spurious K5 is emitted. GK5e is the arm.
    if [ "$defect" = 'dispdiff' ];      then printf '| X | sig | act | ex | %s%srepo-creation%s%s/trip-record profile%s%s%s/trip-publish update%s |\n' "$AMB_MARK" "$DISP_MARK" "$AMB_SEP" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"; fi
    # The TOTALITY sensitivity arm's world, the ambuncovered shape with a disposition beside
    # the unit members: the verb is reachable ONLY as an option and must still be a K2.
    if [ "$defect" = 'dispambuncovered' ]; then printf '| X | sig | act | ex | %s%slightest-weight-action%s%s/trip check%s%s%s/trip status%s |\n' "$AMB_MARK" "$DISP_MARK" "$AMB_SEP" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'ambone' ];       then printf '| X | sig | act | ex | %s%s/trip status%s |\n' "$AMB_MARK" "$BT" "$BT"; fi
    if [ "$defect" = 'ambbadmember' ]; then printf '| X | sig | act | ex | %s%s/trip status%s%s%s/trip --.x%s |\n' "$AMB_MARK" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'ambnomarker' ];  then printf '| X | sig | act | ex | %s/trip status%s%s%s/trip check%s |\n' "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'ambghost' ];     then printf '| X | sig | act | ex | %s%s/trip status%s%s%s/trip nosuchverb%s |\n' "$AMB_MARK" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'ambwholecmd' ];  then printf '| X | sig | act | ex | %s%s/trip%s%s%s/trip-publish list%s |\n' "$AMB_MARK" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'ambuncovered' ]; then printf '| X | sig | act | ex | %s%s/trip check%s%s%s/trip status%s |\n' "$AMB_MARK" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'ambdup' ];       then printf '| X | sig | act | ex | %s%s/trip status%s%s%s/trip status%s |\n' "$AMB_MARK" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'ambsame' ];      then printf '| X | sig | act | ex | %s%s/trip-publish list%s%s%s/trip status%s |\n' "$AMB_MARK" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"; fi
    if [ "$defect" = 'dblcover2' ];    then printf '| X | sig | %sact | ex | %s/trip status%s |\n' "${GRADE_RETAIN}${GRADE_SEP}" "$BT" "$BT"; fi
    # ── The B7 SPECIFICITY world. Every row it adds is NON-ADDRESSED, and the marker is present
    # on some and absent on others, so the arm over it fails under a B7 that grades every row's
    # Action cell AND under one that objects to a marker where no class is owed.
    if [ "$defect" = 'b7excl' ]; then
      printf '| X | sig | %sact | ex | EXCLUDED: lightest-weight-action |\n' "${GRADE_ADMIT}${GRADE_SEP}"
      printf '| X | sig | act | ex | EXCLUDED: lightest-weight-action |\n'
      printf '| X | sig | %sact | ex | %s%s/trip check%s%s%s/trip-record log%s |\n' \
        "${GRADE_RETAIN}${GRADE_SEP}" "$AMB_MARK" "$BT" "$BT" "$AMB_SEP" "$BT" "$BT"
    fi
    if [ "$defect" = 'badcell' ];    then printf '| X | sig | act | ex | neither |\n'; fi
    if [ "$defect" = 'offenum' ];    then printf '| X | sig | act | ex | EXCLUDED: because I said so |\n'; fi
    if [ "$defect" = 'dupreason' ];  then printf '| X | sig | act | ex | EXCLUDED: repo-creation + repo-creation |\n'; fi
    if [ "$defect" = 'badgrammar' ]; then printf '| X | sig | act | ex | %s/trip --.x%s |\n' "$BT" "$BT"; fi
    if [ "$defect" = 'badn1' ];      then printf '| X | sig | act | ex | %s/Trip status%s |\n' "$BT" "$BT"; fi
    if [ "$defect" = 'badspan' ];    then printf '| X | sig | act | ex | %s/trip st%satus%s |\n' "$BT" "$BT" "$BT"; fi
    if [ "$defect" = 'ghostkey' ];   then printf '| X | sig | %sact | ex | %s/trip nosuchverb%s |\n' "${GRADE_RETAIN}${GRADE_SEP}" "$BT" "$BT"; fi
    if [ "$defect" = 'dblcover' ];   then printf '| X | sig | %sact | ex | %s/trip%s |\n' "${GRADE_RETAIN}${GRADE_SEP}" "$BT" "$BT"; fi
    printf '\n'
    if [ "$defect" != 'nostep2' ]; then
      printf '### Step 2: Read context (scaled to the request)\n\n'
      printf '| Request | Read scope | Class |\n|---|---|---|\n'
      for k in "${KEYS[@]}"; do
        if [ "$defect" = 'uncovered' ] && [ "$k" = '/trip check' ]; then continue; fi
        # ambuncovered removes the key from BOTH enumerations, exactly as `uncovered` does:
        # the subject is K2's totality, and leaving it in Step 2 alone would fire S1 instead
        # and grade a different assertion.
        if [ "$defect" = 'ambuncovered' ] && [ "$k" = '/trip check' ]; then continue; fi
        if [ "$defect" = 'dispambuncovered' ] && [ "$k" = '/trip check' ]; then continue; fi
        if [ "$defect" = 'step2drift' ] && [ "$k" = '/trip-record log' ]; then continue; fi
        printf '| %s%s%s | that verb%ss own read line | own |\n' "$BT" "$k" "$BT" "$Q"
      done
      printf '| Direct edit | just the file being edited | own |\n\n'
    fi
    printf '```\n%s publish trips/x\n%s rotate trips/x\n```\n\n' "$SCRIPT_REL" "$SCRIPT_REL"
    printf '## Next\n'
    # ── Group W's must-NOT-fire population, carried by EVERY world: four sentences that name
    # a provenance mark and a consent word, each negating the word a different way — `never`
    # two words back, `never` at the far edge of the window and in the consent word's own
    # clause after a semicolon, the non- prefix, and `not`. Arm G0w requires all four counted
    # in the population and none flagged, so a scan that read nothing cannot pass it.
    printf '\nProvenance-marking records that a value is second-hand and never establishes consent.\n\n'
    printf 'A %s[THIRD-PARTY]%s mark records that a value was relayed; it never establishes that its subject agreed to it being kept.\n\n' "$BT" "$BT"
    printf 'A value marked %s[THIRD-PARTY]%s is non-consented by construction.\n\n' "$BT" "$BT"
    printf 'A %s[THIRD-PARTY]%s mark does not mean the subject agreed.\n' "$BT" "$BT"
  } > "$d/CLAUDE.md"
  # The consumer table goes to the contract's home — appended to the charter while CONTRACT_REL
  # names it. 'consmoved' writes it somewhere CONTRACT_REL does not name: the documented
  # relocation with nothing re-pointed, so the harvest reads nothing.
  local cpath="$d/$CONTRACT_REL" crole
  if [ "$defect" = 'consmoved' ]; then cpath="$d/reference/moved-contract.md"; fi
  mkdir -p "$(dirname "$cpath")"
  {
    printf '\n%s\n\n' "$CONTRACT_HEADING"
    printf '| Command | depth | role | Prefix | Note |\n|---|---|---|---|---|\n'
    crole='CREATE'; if [ "$defect" = 'consrolecr' ]; then crole='RESOLVE'; fi
    if [ "$defect" != 'consshrunk' ]; then
      printf '| %s/trip-new%s | %sG2%s | %s%s%s | %sE1%s | |\n' "$BT" "$BT" "$BT" "$BT" "$BT" "$crole" "$BT" "$BT" "$BT"
    fi
    printf '| %s/trip <verb>%s | %sG8%s | %sRESOLVE%s | %sE1 E2%s | |\n' "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT"
    printf '| %s/trip-record%s | %sG8%s | %sRESOLVE%s | %sE1 E2%s | |\n' "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT"
    printf '| %s/trip-publish%s | %sG8%s | %sRESOLVE%s | %sE1 E2%s | |\n' "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT"
    if [ "$defect" = 'consorphan' ]; then printf '| %s/trip-ghost%s | %sG8%s | %sRESOLVE%s | %sE1 E2%s | |\n' "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT"; fi
    if [ "$defect" = 'consdup' ]; then printf '| %s/trip-new%s | %sG8%s | %sRESOLVE%s | %sE1 E2%s | |\n' "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT"; fi
    # The LOOKALIKES, which must not fire: a row of the command-column shape in a table that is
    # not the consumer table, and a later heading that opens with the section's own words and
    # carries a contradicting row. A prefix match on the heading would harvest that row.
    if [ "$defect" = 'conslookalike' ]; then
      printf '\n| %s/trip-new%s | creates a trip |\n' "$BT" "$BT"
      printf '\n## Elsewhere\n\n%s — a worked example\n\n' "$CONTRACT_HEADING"
      printf '| Command | depth | role | Prefix | Note |\n|---|---|---|---|---|\n'
      printf '| %s/trip-new%s | %sG8%s | %sRESOLVE%s | %sE1 E2%s | |\n' "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$BT"
    fi
  } >> "$cpath"
}

gen_adr() {  # gen_adr <dir> <defect>
  local d="$1" defect="${2:-}"
  mkdir -p "$d"
  {
    printf '### 4. The publish lifecycle\n\n'
    printf '| # | Invocation form | Disposition | Reasons | Command |\n|---|---|---|---|---|\n'
    if [ "$defect" = 'deadkey' ]; then
      printf '| 1 | %slist%s | ADDRESSED | %s | %s/trip-publish nosuch%s |\n' "$BT" "$BT" "$EMDASH" "$BT" "$BT"
    elif [ "$defect" = 'badcmdcell' ]; then
      printf '| 1 | %slist%s | ADDRESSED | %s | %s/Trip-Publish list%s |\n' "$BT" "$BT" "$EMDASH" "$BT" "$BT"
    else
      printf '| 1 | %slist%s (alias %sstatus%s) | ADDRESSED | %s | %s/trip-publish list%s |\n' "$BT" "$BT" "$BT" "$BT" "$EMDASH" "$BT" "$BT"
    fi
    printf '| 2 | %supdate%s | ADDRESSED | %s | %s/trip-publish update%s |\n' "$BT" "$BT" "$EMDASH" "$BT" "$BT"
    if [ "$defect" = 'exclnamescmd' ]; then
      printf '| 3 | %sunpublish --disable-pages-only%s | EXCLUDED | %srepo-creation%s | %s/trip-publish update%s |\n' "$BT" "$BT" "$BT" "$BT" "$BT" "$BT"
    else
      printf '| 3 | %sunpublish --disable-pages-only%s | ADDRESSED | %s | %s/trip-publish update%s |\n' "$BT" "$BT" "$EMDASH" "$BT" "$BT"
    fi
    if [ "$defect" = 'noreason' ]; then
      printf '| 4 | %spublish%s | EXCLUDED | %s | %s |\n' "$BT" "$BT" "$EMDASH" "$EMDASH"
    else
      printf '| 4 | %spublish%s | EXCLUDED | %s#330-disclosure%s + %srepo-creation%s | %s |\n' "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$EMDASH"
    fi
    printf '| 5 | %spublish --opaque%s | EXCLUDED | %s#330-disclosure%s | %s |\n' "$BT" "$BT" "$BT" "$BT" "$EMDASH"
    printf '| 6 | %spublish --plaintext%s | EXCLUDED | %sADR-007 §2%s | %s |\n' "$BT" "$BT" "$BT" "$BT" "$EMDASH"
    if [ "$defect" != 'omitform' ]; then
      printf '| 7 | %spublish --plaintext --opaque%s | EXCLUDED | %sADR-007 §2%s | %s |\n' "$BT" "$BT" "$BT" "$BT" "$EMDASH"
    fi
    printf '| 8 | %srotate%s | EXCLUDED | %s#330-disclosure%s | %s |\n' "$BT" "$BT" "$BT" "$BT" "$EMDASH"
    printf '| 9 | %srotate --passphrase%s | EXCLUDED | %s#330-disclosure%s + %sargv-secret%s | %s |\n' "$BT" "$BT" "$BT" "$BT" "$BT" "$BT" "$EMDASH"
    if [ "$defect" = 'badrow' ]; then
      printf '| 10 | %sunpublish%s | EXCLUDED |\n' "$BT" "$BT"
    else
      printf '| 10 | %sunpublish%s (delete) | EXCLUDED | %sADR-007 §2%s | %s |\n' "$BT" "$BT" "$BT" "$BT" "$EMDASH"
    fi
    printf '\n## Consequences\n'
  } > "$d/ADR.md"
}

gen_script() {  # gen_script <path> [extra-arm]
  local p="$1" extra="${2:-}"
  {
    printf 'main() {\n  local sub="${1:-}"; shift || true\n  case "$sub" in\n'
    printf '    publish)     cmd_publish   "$@" ;;\n'
    printf '    update)      cmd_update    "$@" ;;\n'
    printf '    rotate)      cmd_rotate    "$@" ;;\n'
    printf '    list|status) cmd_list      "$@" ;;\n'
    printf '    unpublish)   cmd_unpublish "$@" ;;\n'
    if [ -n "$extra" ]; then printf '    %s)   cmd_%s "$@" ;;\n' "$extra" "$extra"; fi
    printf '    -h|--help|help|"") usage 0 ;;\n'
    printf '    *) die "unknown subcommand" ;;\n  esac\n}\n'
  } > "$p"
}

# gen_doc <dir> <defect> — the fixture command reference.
#
# Its derived region is COMPUTED from the fixture's own record stream by the same
# producer the live check compares against, never hand-written here. A hand-written
# fixture region would be a second statement of the derivation rule, and the fixture
# would then pass or fail on whether the two statements agreed rather than on whether the
# guard works.
gen_doc() {  # gen_doc <dir> <defect>
  local d="$1" defect="${2:-}"
  mkdir -p "$d/reference"
  local doc="$d/reference/command-reference.md"
  if [ "$defect" = 'nodoc' ]; then rm -f "$doc"; return 0; fi
  local block
  block="$(derive_surface_block "$(collect_records "$d")")"
  # docdrift mutates ONE cell of the committed region, leaving the command files intact:
  # the divergence is in the document, which is the direction H5 exists to catch.
  if [ "$defect" = 'docdrift' ]; then block="${block/| ACTIVE |/| ARCHIVED |}"; fi
  {
    printf '# Fixture command reference\n\n'
    printf '%s\n' "$DOC_MARK_OPEN"
    printf '%s\n' "$block"
    printf '%s\n' "$DOC_MARK_CLOSE"
  } > "$doc"
}

gen_tree() {  # gen_tree <dir> <charter-defect> <cmd-defect> [world...]
  local d="$1" cdd="$2" mdd="$3"; shift 3
  local -a W=( "$@" )
  if [ "${#W[@]}" -eq 0 ]; then W=( "${WORLD_OK[@]}" ); fi
  # The skills ROOT, not a per-verb directory: this is also the `nocmds` fixture's whole
  # job — an empty verb root that group A must FAIL on rather than pass vacuously.
  mkdir -p "$d/skills"
  gen_charter "$d" "$cdd"
  if [ "$mdd" = 'nocmds' ]; then return 0; fi
  local t
  for t in "${W[@]}"; do gen_cmd "$d" "$t" "$mdd"; done
  # The document is generated LAST and from the finished tree, so a command-file defect
  # is reflected in the derivation rather than contradicted by a stale fixture document.
  gen_doc "$d" "$mdd"
}

# collect_records <dir> — the charter roll plus one parse per command file. Factored out
# of run_tree because gen_doc needs the identical stream: the fixture document and the
# assertion that grades it must be derived from one collection, not two.
collect_records() {
  local d="$1"
  local recs="" f base cmd role l2 croll
  croll="$(charter_check "$d/CLAUDE.md" "$d/$CONTRACT_REL")"
  recs="$croll"
  for f in "$d/skills"/*/SKILL.md; do
    [ -e "$f" ] || continue
    base="$(verb_id "$f")"; cmd="/$base"
    role='RESOLVE'
    while IFS= read -r l2; do
      case "$l2" in "ROLE $cmd "*) role="${l2##* }" ;; esac
    done <<< "$croll"
    recs="$recs
FILE $cmd
$(parse_command_file "$f" "$cmd" "$role")"
  done
  printf '%s\n' "$recs"
}

# run_tree <dir> — drives the whole checker chain over a fixture tree and prints the
# concatenated record/finding stream. Used by every control arm.
run_tree() {
  local d="$1"
  local recs
  recs="$(collect_records "$d")"
  recs="$recs
$(coverage_check "$recs")
$(enum_agree_check "$recs")
$(consumer_check "$recs")
$(invocation_check "$d/skills" "$recs")
$(passvalue_check "$d/skills" "$recs")
$(consentmark_check "$d")
$(parity_check "$d/skills")
$(picker_check "$recs" "$d/reference/command-reference.md" "$d/skills")"
  printf '%s\n' "$recs"
}

# ═════════════════════════════════════════════════════════════════════════════════
# Groups N–S — the real tree
# ═════════════════════════════════════════════════════════════════════════════════
MD="$ROOT/CLAUDE.md"
CDIR="$ROOT/skills"
ADR="$ROOT/reference/adr/ADR-007-command-entry-point.md"
PUB="$ROOT/$SCRIPT_REL"
WF="$ROOT/.github/workflows/command-taxonomy.yml"
DOC="$ROOT/$DOC_REL"
# The guided-entry carrier. It sits at the ENGINE ROOT, deliberately OUTSIDE the verb directory
# every other per-file group globs — that is what makes it reachable by the model when every verb
# file withholds itself. Group CE is the only reader of it, which is also why it has to join the
# Z watch set below: a surface this guard reads and does not watch is an unwatched write path.
CARRIER="$ROOT/SKILL.md"
# The contract's home, where it is not the charter itself. Empty while CONTRACT_REL names the
# charter, so G-TOK's scan reads the charter once; the messages that list what G-TOK, group W and
# the Z watch set read name the contract file only when it is set.
CONTRACT_EXTRA=(); [ "$ROOT/$CONTRACT_REL" = "$MD" ] || CONTRACT_EXTRA=( "$ROOT/$CONTRACT_REL" )

# The Z-group watch set: every surface this guard READS — the command reference included,
# since group H reads it, the architecture document and each agent prompt, since group J
# reads them, and the two intake forms, each example person and group record and the artifact
# validator, since group SV reads them — plus the workflow that runs it —
# that last one because a guard editing its own trigger is the one mutation a reader would
# least expect this group to miss. The set is those inputs and NOT the whole tree; the Z1
# line states that scope rather than claiming a tree-wide property this does not establish.
tree_state() {
  local p
  for p in "$MD" "$ADR" "$PUB" "$SELF" "$WF" "$DOC" "$CARRIER" "$ROOT/$RJ_ARCH_REL"; do [ -f "$p" ] && cksum < "$p"; done
  [ "$ROOT/$CONTRACT_REL" = "$MD" ] || { [ -f "$ROOT/$CONTRACT_REL" ] && cksum < "$ROOT/$CONTRACT_REL"; }
  # Every markdown file directly under a verb directory, not the verb file alone: group F
  # reads a file bundled beside a verb file, and a surface this guard reads and does not
  # watch is an unwatched write path.
  for p in "$CDIR"/*/*.md; do [ -e "$p" ] && { printf '%s/%s ' "$(verb_id "$p")" "${p##*/}"; cksum < "$p"; }; done
  for p in "$ROOT"/agents/*.md; do [ -e "$p" ] && { printf '%s ' "${p##*/}"; cksum < "$p"; }; done
  for p in "$ROOT"/templates/{traveler,person}-intake.template.md "$ROOT/scripts/validate-artifacts.sh" \
           "$ROOT"/examples/*/people/psn-*.md "$ROOT"/examples/*/groups/grp-*.md; do
    [ -e "$p" ] && { printf '%s ' "${p##*/}"; cksum < "$p"; }
  done
}
STATE_BEFORE="$(tree_state)"
WATCHED="$(printf '%s\n' "$STATE_BEFORE" | grep -c .)"

echo
echo "── Group N — needle integrity. norm(needle) == needle, asserted before any read."
N_OUT="$(needle_check)"
if has_finding "$N_OUT" "$(surface N1)"; then FAIL "N1: a needle does not survive the normalisation applied to the haystack"; show "$N_OUT" 'N1'
else PASS "N1: all $(getcount "$N_OUT" NEEDLES) needles round-trip, or are registered UNTRIMMED and matched as prefixes (the haystack is collapsed; the needle never is)"; fi

CH_OUT="$(charter_check "$MD" "$ROOT/$CONTRACT_REL")"
S1_ROWS="$(getcount "$CH_OUT" S1_ROWS)"; S1_ADDR="$(getcount "$CH_OUT" S1_ADDR)"
S1_EXCL="$(getcount "$CH_OUT" S1_EXCL)"; S1_AMB="$(getcount "$CH_OUT" S1_AMB)"
DOTTED="$(getcount "$CH_OUT" DOTTED)"; UNWID="$(getcount "$CH_OUT" UNWIDENED_FAIL)"
S1_GRADED="$(getcount "$CH_OUT" S1_GRADED)"; S1_ADMITTED="$(getcount "$CH_OUT" S1_ADMITTED)"

RECS="$CH_OUT"
NFILES=0
for gf in "$CDIR"/*/SKILL.md; do
  [ -e "$gf" ] || continue
  NFILES=$((NFILES+1))
  gbase="$(verb_id "$gf")"; gcmd="/$gbase"
  grole='RESOLVE'
  while IFS= read -r gl; do
    case "$gl" in "ROLE $gcmd "*) grole="${gl##* }" ;; esac
  done <<< "$CH_OUT"
  RECS="$RECS
FILE $gcmd
$(parse_command_file "$gf" "$gcmd" "$grole")"
done

COV_OUT="$(coverage_check "$RECS")"
ENUM_OUT="$(enum_agree_check "$RECS")"
T_OUT="$(consumer_check "$RECS")"
E_OUT="$(adr4_check "$ADR" "$PUB" "$RECS")"
F_OUT="$(invocation_check "$CDIR" "$RECS")"
PV_OUT="$(passvalue_check "$CDIR" "$RECS")"
P_OUT="$(parity_check "$CDIR")"
R_OUT="$(readonly_check "$RECS" "${READONLY_KEYS[@]}" -- "${READONLY_ADJUDICATED[@]}")"
H_OUT="$(picker_check "$RECS" "$DOC" "$CDIR")"
C_OUT="$(inference_check "$RECS" "$CARRIER")"
I_OUT="$(preexec_check "$CDIR"/*/SKILL.md "$CARRIER")"
ALL="$RECS
$COV_OUT
$ENUM_OUT
$T_OUT
$E_OUT
$F_OUT
$PV_OUT
$P_OUT
$R_OUT
$H_OUT
$C_OUT
$I_OUT"

echo
echo "── Group A — populations non-empty. FAIL, never SKIP."
if has_finding "$ALL" "$(surface A0)"; then FAIL "A1: a population or surface is empty"; show "$ALL" 'A0'
else PASS "A1: Step-1 slice ${S1_ROWS} rows; skills directory ${NFILES} verb file(s); coverage-unit enumeration $(getcount "$COV_OUT" UNITS) units — each derived, each non-empty, none skipped"; fi

echo
echo "── Group V — the per-file bijection: declaration <-> implementation."
if has_finding "$ALL" "$(surface V0 V5)"; then FAIL "V1: a file's requirement table or contract-header block has no unambiguous anchor"; show "$ALL" 'V0|V5'
else PASS "V1: every command file yields exactly one requirement-table header row at fence depth 0, and exactly one contract-header block"; fi
if has_finding "$ALL" "$(surface V1 V2)"; then FAIL "V2: a requirement-table row is malformed, or a verb identity collides"; show "$ALL" 'V1|V2'
else PASS "V2: every requirement-table row parses at 5 columns; a shared identity carries distinct non-empty parentheticals"; fi
if has_finding "$ALL" "$(surface V3)"; then FAIL "V3: a declared verb has no implementing region, or more than one"; show "$ALL" 'V3'
else PASS "V3: every declared verb resolves to exactly one implementing region (first-token match at fence depth 0, or the charter-declared CREATE body)"; fi
if has_finding "$ALL" "$(surface V4)"; then FAIL "V4: a read declaration sits outside every declared verb region"; show "$ALL" 'V4'
else PASS "V4: every column-0 read declaration sits inside a declared verb's region — implemented-but-undeclared is empty"; fi
if has_finding "$ALL" "$(surface V6)"; then FAIL "V5: a value transformation did not round-trip"; show "$ALL" 'V6'
else PASS "V5: the parenthetical drop, the code-span strip and the first-token split are all VALUE-preserving, not merely count-preserving"; fi

echo
echo "── Group T — the consumer table is read whole, and agrees with each consumer's own declaration."
T_ROWS="$(getcount "$CH_OUT" CONS_ROWS)"; T_DIST="$(getcount "$T_OUT" TDIST)"
T_FILES="$(getcount "$T_OUT" TFILES)"; T_AGREE="$(getcount "$T_OUT" TAGREE)"
if has_finding "$ALL" "$(surface T1 T3)"; then FAIL "T1: the consumer harvest is not total — a command file the consumer table declares no row for falls to the RESOLVE default, a row names no command file, or a command is declared twice"; show "$ALL" 'T1|T3'
elif [ "${T_ROWS:-0}" -eq 0 ] || [ "${T_FILES:-0}" -eq 0 ] || [ "${T_ROWS:-0}" -ne "${T_FILES:-0}" ] || [ "${T_DIST:-0}" -ne "${T_FILES:-0}" ]; then FAIL "T1: NOT EVALUATED — the consumer harvest read ${T_ROWS:-0} row(s) from ${CONTRACT_REL} and the command directory holds ${T_FILES:-0} file(s); an empty side is a failure here, never a pass"
else PASS "T1: the consumer harvest read ${T_ROWS} row(s) from ${CONTRACT_REL} under \"${CONTRACT_HEADING}\", naming ${T_DIST} distinct command(s), and the command directory holds ${T_FILES} file(s) — equal as sets in both directions, none declared twice. Both sides are derived, the declared side from the contract's own table and the other from the directory, so this is a measured equality and not a floor a vanished table satisfies"; fi
if has_finding "$ALL" "$(surface T2)"; then FAIL "T2: a role the consumer table declares differs from the population-role the consumer's own contract header declares"; show "$ALL" 'T2'
elif [ "${T_AGREE:-0}" -eq 0 ] || [ "${T_AGREE:-0}" -ne "${T_ROWS:-0}" ]; then FAIL "T2: NOT EVALUATED — ${T_AGREE:-0} of ${T_ROWS:-0} harvested role(s) were compared"
else PASS "T2: each of the ${T_AGREE} role(s) the consumer table declares equals the population-role its own file's contract header declares — the CREATE carve-out and every RESOLVE row, a disagreement in either direction being the finding"; fi

echo
echo "── Group B — Step-1 cell shape, reason enum, exhaustiveness."
if has_finding "$ALL" "$(surface B1)"; then FAIL "B1: a Step-1 Command cell is malformed"; show "$ALL" 'B1'
else PASS "B1: no malformed Command cell across ${S1_ROWS} rows"; fi
if has_finding "$ALL" "$(surface B2)"; then FAIL "B2: a reason is off-enum, absent or duplicated"; show "$ALL" 'B2'
else PASS "B2: every reason on all ${S1_EXCL} EXCLUDED cells is in the closed five-value enum, none duplicated"; fi
if has_finding "$ALL" "$(surface B3 B5 B6 B7 B8)"; then FAIL "B3: an ADDRESSED cell fails the widened cell grammar or N1, an ambiguity set is malformed, a disposition member's reason is not a single value of the closed enum or the set offers no verb at all, or an ADDRESSED row carries no well-formed entry-class marker"; show "$ALL" 'B3|B5|B6|B7|B8'
else PASS "B3: all ${S1_ADDR} ADDRESSED cells match the widened (alternation) cell grammar, command component under N1; and every member of the ${S1_AMB} AMBIGUOUS cell(s) matches that SAME grammar, UNCHANGED — the third class reuses the single-target form rather than widening it, and an undeclared two-span cell stays a hard failure so a set is DECLARED and never inferred. ENTRY CLASS: ${S1_GRADED} of ${S1_ADDR} ADDRESSED row(s) open their Action cell with a well-formed marker, ${S1_ADMITTED} of them on the inference-admitted side — both figures are read off this run rather than held here, and the AMBIGUOUS and EXCLUDED rows are outside the quantifier by construction, never by an exemption"; fi
if has_finding "$ALL" "$(surface B4)"; then FAIL "B4: exhaustiveness broken"; show "$ALL" 'B4'
else PASS "B4: ${S1_ADDR} ADDRESSED + ${S1_AMB} AMBIGUOUS + ${S1_EXCL} EXCLUDED accounts for ${S1_ROWS} rows, no silent gap"; fi
if [ "${DOTTED:-0}" -gt 0 ]; then
  PASS "B5: DOTTED-CELL COUNT ${DOTTED:-0} — the leading-dot widening is exercised by LIVE data; ${UNWID:-0} live cell(s) fail the un-widened grammar, so the widened and un-widened forms are DISTINGUISHABLE on this population"
else
  # A SKIP, not a PASS. This branch reports the ABSENCE OF EVIDENCE, and a group that
  # returns PASS on both of its branches cannot fail — it contributes a guaranteed green
  # to the tally whatever the surface does. GUARD_EXPECTED_SKIPS is empty by design, so
  # under GUARD_STRICT_SKIPS this fails the run, and that is the intended reading: B5 is
  # not dependency-gated, so an unexercised widening obligation is a gap rather than a
  # legitimate skip. This is also the call site that makes the strict-skip contract live;
  # it was declared and never reached before.
  SKIP "B5: DOTTED-CELL COUNT 0 — VACUOUS, NOT PASSING. No live cell exercises the leading-dot widening, so this arm has no evidence either way and reports that rather than manufacturing a green. ${UNWID:-0} live cell(s) fail the un-widened grammar"
fi

echo
echo "── Group K — the coverage bijection. K1 resolvability, K2 totality, K3 exclusivity, K4/K5 the declared sets."
AMBCELLS="$(getcount "$COV_OUT" AMBCELLS)"; AMBMEMBERS="$(getcount "$COV_OUT" AMBMEMBERS)"
# The live ambiguity population is PRINTED on the K1 and K3 lines rather than implied,
# because a limb quantified over nothing must say so on the line a reader trusts. This is
# an assignment, not a verdict: it adds no PASS/FAIL site, so group MD's declared residual
# is unchanged by it.
if [ "${AMBCELLS:-0}" -eq 0 ]; then
  AMB_NOTE="LIVE AMBIGUITY POPULATION 0 — the set limbs of this line quantified over nothing on this commit and establish nothing about live data. This run's evidence for them is arms GB6 / GB6b / GB6c / GK4 / GK4b / GK5 / GK5b, each of which plants its defect and FAILS if the defect is not flagged, on every push. This is not the R1 shape: R1's population is empty for two structural reasons of the surface, while this one is empty only until the first set is authored, after which these same lines quantify over it with no edit"
else
  AMB_NOTE="The set limbs quantified over LIVE data on this commit, not over fixtures alone"
fi
# The DISPOSITION population is its OWN counter with its OWN note, never a clause inside
# AMB_NOTE. Borrowing AMB_NOTE would read "quantified over LIVE data" off a set population
# that is non-zero regardless of whether a single disposition member exists — the R1 shape
# this suite exists to refuse, one level down. Also an assignment, not a verdict: no site.
DISPMEMBERS="$(getcount "$COV_OUT" DISPMEMBERS)"
if [ "${DISPMEMBERS:-0}" -eq 0 ]; then
  DISP_NOTE="LIVE DISPOSITION-MEMBER POPULATION 0 — the disposition limb of this line quantified over nothing on this commit and establishes nothing about live data. This run's evidence for it is arms GB8 / GB8b / GB8c / GB6d / GK5c / GK5d / GK2c, each of which plants its defect and FAILS if the defect is not flagged, and the must-NOT-fire pair G0j / GK5e beside them"
else
  DISP_NOTE="The disposition limb quantified over ${DISPMEMBERS} LIVE disposition member(s) on this commit, not over fixtures alone"
fi
if has_finding "$ALL" "$(surface X1 X2)"; then FAIL "K0: the key channel is lossy"; show "$ALL" 'X1|X2'
else PASS "K0: every emitted key round-trips byte-identical through the record channel, and no key is empty or carries whitespace. SCOPE: X1 and X2 grade the KEY CHANNEL. How this guard's own membership tests quote their haystacks is a property of this file that no assertion here reads, so it is not claimed on this line — see the note at in_list()"; fi
if has_finding "$ALL" "$(surface K1 K4)"; then FAIL "K1: an ADDRESSED cell covers nothing, a covered member does not resolve, or an ambiguity-set member does not resolve to exactly one unit"; show "$ALL" 'K1|K4'
else PASS "K1: RESOLVABILITY — each of $(getcount "$COV_OUT" ADDRCELLS) ADDRESSED cells covers a non-empty set and every member resolves (file AND declaration AND region); and each of ${AMBMEMBERS} UNIT member(s) across ${AMBCELLS} declared ambiguity set(s) resolves to exactly one coverage unit, computed by the same rule K1 computes an ADDRESSED cell's cover. SCOPE: a set's members are of two kinds and K4's quantifier is the UNIT kind alone — a DISPOSITION member names a reason rather than a verb, mints no coverage unit and contributes no cover, so it is graded for its reason by B8 and for its distinctness by K5, and is not in the ${AMBMEMBERS} above. ${AMB_NOTE} ${DISP_NOTE}"; fi
if has_finding "$ALL" "$(surface K2)"; then FAIL "K2: a coverage unit is covered by no ADDRESSED cell"; show "$ALL" 'K2'
else PASS "K2: TOTALITY — all $(getcount "$COV_OUT" UNITS) coverage units are covered by an ADDRESSED cell; the uncovered set is empty, graded as a set difference and reported member by member. TOTALITY DOES NOT WEAKEN: set membership never satisfies it, so a verb reachable ONLY as an option inside a declared ambiguity set is still a K2 finding, and this line's quantifier is the one that ships today"; fi
if has_finding "$ALL" "$(surface K3 K5)"; then FAIL "K3: exclusivity violated, within the ADDRESSED cells or across the declared sets"; show "$ALL" 'K3|K5'
else PASS "K3: EXCLUSIVITY — no unit covered twice BY ADDRESSED CELLS; no command carrying both a verbless and a verbed ADDRESSED cell. K2 AND K3 give exactly one ADDRESSED cell per unit. Across ${AMBCELLS} declared set(s): no option named twice inside one set, and no two sets denoting the same options — quantified over BOTH member kinds, a unit member by the coverage unit it resolves to and each of ${DISPMEMBERS} disposition member(s) by its reason, so two sets differing only by a disposition are two sets. A unit named in a declared set BESIDE its own ADDRESSED cell is a CHOICE, not a double cover — and the accidental double cover is caught by the same predicate as before, because K3 reads ADDRESSED records only and reads neither of the set channels. ${AMB_NOTE} ${DISP_NOTE}"; fi

echo
echo "── Group S — the charter's two enumerations of the verb set agree."
if has_finding "$ALL" "$(surface S2)"; then FAIL "S1: SINGLE-SOURCE — fewer than two enumerations were derived, so agreement is not established"; show "$ALL" 'S2'
elif has_finding "$ALL" "$(surface S1)"; then FAIL "S2: the two charter enumerations disagree"; show "$ALL" 'S1'
else PASS "S1: $(getcount "$ENUM_OUT" ENUMS) enumerations derived, each non-empty ($(getcount "$ENUM_OUT" E1) / $(getcount "$ENUM_OUT" E2)); the set difference is empty in BOTH directions, reported separately"; fi

echo
echo "── Group E — ADR-007 §4: completeness, staleness sentinel, cross-surface link."
if has_finding "$ALL" "$(surface E1)"; then FAIL "E1: the §4 table is absent or a row is malformed"; show "$ALL" 'E1'
else PASS "E1: §4 parsed — $(getcount "$E_OUT" ADR4_ROWS) disposition rows, each carrying exactly one disposition"; fi
if has_finding "$ALL" "$(surface E2 E4)"; then FAIL "E2: a §4 disposition is unreasoned, off-enum, or an EXCLUDED form names a command"; show "$ALL" 'E2|E4'
else PASS "E2: every §4 EXCLUDED form carries at least one enum reason and names no command"; fi
if has_finding "$ALL" "$(surface E3)"; then FAIL "E3: COMPLETENESS — the held invocation-form denominator is not covered in both directions"; show "$ALL" 'E3'
else PASS "E3: completeness — every held invocation form is dispositioned and §4 dispositions no unrecognised form"; fi
if has_finding "$ALL" "$(surface E5 E6)"; then FAIL "E4: the dispatch-arm STALENESS SENTINEL fired"; show "$ALL" 'E5|E6'
else PASS "E4: staleness sentinel — main() carries $(getcount "$E_OUT" ARMS) dispatch arms, diffed as a SET against the held enumeration in both directions"; fi
if has_finding "$ALL" "$(surface E7 E8)"; then FAIL "E5: a §4 ADDRESSED Command cell fails the grammar, or its key does not link"; show "$ALL" 'E7|E8'
else PASS "E5: cross-surface — all $(getcount "$E_OUT" XLINK) of $(getcount "$E_OUT" ADR4_ADDR) §4 ADDRESSED keys parse under the same cell grammar and are BOTH live surface keys AND ADDRESSED Step-1 keys. No command map is held"; fi

echo
echo "── Group F — the invocation limb, verb-attributed."
if has_finding "$ALL" "$(surface F1)"; then FAIL "F1: a command file invokes an EXCLUDED form"; show "$ALL" 'F1'
else PASS "F1: all $(getcount "$F_OUT" INVOCATIONS) invocations — fenced lines and whole-line code spans, in every markdown file under a verb directory — carry a subcommand in the allowed set"; fi
if has_finding "$ALL" "$(surface F2)"; then FAIL "F2: an unpublish invocation lacks the pages-only flag"; show "$ALL" 'F2'
else PASS "F2: every unpublish invocation carries the pages-only flag on the same invocation"; fi
if has_finding "$ALL" "$(surface F3 F4)"; then FAIL "F3: a forbidden flag is passed, or the plaintext override is set"; show "$ALL" 'F3|F4'
else PASS "F3: no invocation passes a forbidden flag, and no file SETS the plaintext override — the test is USE, not MENTION"; fi
if has_finding "$ALL" "$(surface F5)"; then FAIL "F4: PARSE COVERAGE — a script mention is unresolved"; show "$ALL" 'F5'
else PASS "F4: parse coverage TOTAL — $(getcount "$F_OUT" MENTIONS) mentions = $(getcount "$F_OUT" INVOCATIONS) invocations + $(getcount "$F_OUT" GRANTS) tool-grants + $(getcount "$F_OUT" PROSE) prose, $(getcount "$F_OUT" UNCLASS) unresolved"; fi
if has_finding "$ALL" "$(surface F6)"; then FAIL "F5: an invocation finding could name only a file, not a (command, verb) pair"; show "$ALL" 'F6'
else PASS "F5: FILE-GRANULAR FINDINGS $(getcount "$F_OUT" ORPHANINV) — the measure that must FALL TO ZERO. Every attributed invocation names (command, verb)"; fi
# F7 — the passphrase-value limb. Its PASS stands on counts passvalue_check produced, and an
# empty file set or an empty construct set is a failure in the NOT-EVALUATED register: a scan
# that read nothing has not found the tree clean. The zero-findings limb is graded first so a
# finding is shown, never masked by a population message.
PV_FILES="$(getcount "$PV_OUT" PASSFILES)"; PV_CONS="$(getcount "$PV_OUT" PASSCONSTRUCTS)"
PV_HOMES="$(getcount "$PV_OUT" PASSHOMES)"; PV_PROBES="$(getcount "$PV_OUT" PASSPROBES)"
F7A="$(surface F7)"
if has_finding "$ALL" "$F7A"; then FAIL "F7: a construct directs something other than the presence probe at a passphrase home"; show "$ALL" 'F7'
elif [ "${PV_FILES:-0}" -eq 0 ] || [ "${PV_CONS:-0}" -eq 0 ]; then FAIL "F7: NOT EVALUATED — the passphrase-value limb read ${PV_FILES:-0} file(s) and ${PV_CONS:-0} construct(s). An empty population is a failure here, never a pass: nothing was graded"
elif [ "${PV_HOMES:-0}" -ne "${PV_PROBES:-0}" ]; then FAIL "F7: ${PV_HOMES:-0} construct segment(s) touch a passphrase home and ${PV_PROBES:-0} are the presence probe, yet no finding was emitted for the difference — the limb's own counts disagree with its findings"
else PASS "F7: ${PV_HOMES:-0} construct segment(s) touch a passphrase home and all ${PV_PROBES:-0} of them are the presence probe — over ${PV_CONS} construct(s) (fenced lines and whole-line code spans) in ${PV_FILES} markdown file(s) under the verb directories. Graded on constructs only: a session's own Read of a passphrase home is outside this limb. Arms GF7r, GF7e, GF7a, GF7s and GF7c plant one construct each and require the finding; arm G0p requires the two sanctioned probes counted and a prose mention not"; fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group P — privilege parity over the grant DECLARATIONS.
#
# EVERY VERDICT HERE IS GATED ON A COUNT parity_check PRODUCED, never on the absence of a
# finding, and the vacuity arm is graded FIRST. The reason is specific to this group rather
# than stylistic: its population is the verb files' frontmatter, which is precisely what a
# relocation of the verb surface empties — and a finding-absence reading cannot tell an empty
# population from a clean one. Three of this release's acceptance criteria exist because two
# required checks in this repository were measured passing while grading nothing.
#
# The ids are surfaced here and armed in group G (GP1 / GP2 / GP3), so group Y's two-direction
# mapping covers them on the same commit that introduces them.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group P — privilege parity: one root spelling, closed per file, denied per verb."
P_PAT="$(getcount "$P_OUT" PPAT)"; P_ROOT="$(getcount "$P_OUT" PROOT)"
P_MIXED="$(getcount "$P_OUT" PMIXED)"; P_UNIV="$(getcount "$P_OUT" PUNIV)"
P_OBLIG="$(getcount "$P_OUT" POBLIG)"; P_GAP="$(getcount "$P_OUT" PGAP)"
P_FILES="$(getcount "$P_OUT" PFILES)"
P1A="$(surface P1)"; P2A="$(surface P2)"; P3A="$(surface P3)"
if [ "${P_FILES:-0}" -le 0 ] || [ "${P_PAT:-0}" -le 0 ]; then
  FAIL "P1: VACUITY — ${P_FILES:-0} verb file(s) yielded ${P_PAT:-0} script-naming grant pattern(s). There is nothing to grade, so neither verdict below would mean anything. A verb surface that moved out from under this scan reads here as a failure rather than as a clean run"
elif [ "${P_ROOT:-0}" -ne "${P_PAT:-0}" ]; then
  FAIL "P1: ROOT UNIFORMITY — ${P_ROOT:-0} of ${P_PAT} script-naming grant pattern(s) carry the sanctioned engine root"; show "$P_OUT" "$P1A"
else
  PASS "P1: ROOT UNIFORMITY — all ${P_PAT} script-naming grant pattern(s) across ${P_FILES} verb file(s) carry the sanctioned engine root, character-for-character. Both the pattern population and the conforming count are DERIVED from the files on this run; neither is held in this file"
fi
if [ "${P_PAT:-0}" -le 0 ]; then
  FAIL "P2: VACUITY — no grant pattern was extracted, so spelling closure is unmeasured"
elif [ "${P_MIXED:-0}" -ne 0 ]; then
  FAIL "P2: SPELLING CLOSURE — ${P_MIXED} file(s) carry more than one grant-prefix spelling"; show "$P_OUT" "$P2A"
else
  PASS "P2: SPELLING CLOSURE — each of the ${P_FILES} verb file(s) carries exactly ONE grant-prefix spelling across its permitting and denying lines. This is the arm that catches a partial rewrite: a rooted permit beside a bare prohibition passes P1's permitting half and fails here"
fi
if [ "${P_UNIV:-0}" -le 0 ] || [ "${P_OBLIG:-0}" -le 0 ]; then
  FAIL "P3: VACUITY — the derived subcommand universe holds ${P_UNIV:-0} member(s) and yielded ${P_OBLIG:-0} per-verb deny obligation(s). A parity assertion quantified over nothing is satisfied by anything"
elif [ "${P_GAP:-0}" -ne 0 ]; then
  FAIL "P3: PRIVILEGE PARITY — ${P_GAP} of ${P_OBLIG} deny obligation(s) are unmet"; show "$P_OUT" "$P3A"
else
  PASS "P3: PRIVILEGE PARITY — ${P_OBLIG} deny obligation(s) over a ${P_UNIV}-member subcommand universe, all met at the same prefix as the permit beside them. The universe is the union of what the verbs themselves name, so a subcommand entering it through one verb obliges every other verb on the next run"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group Q — the grant tables: every row paired with a frontmatter grant, every grant with a row.
#
# THREE VERDICTS, EACH ONE ASSERTION FUNCTION, and each calls grant_table_check itself rather
# than reading a precomputed stream. That is what lets the end of group MD register all three
# with md_flips: removing the function removes the evidence, and each verdict must then report
# exactly one FAIL. Every PASS here is gated on counts the subject produced, never on the
# absence of a finding, and an unreadable verb file withholds all three rather than letting two
# of them pass over the readable remainder. An allowed-tools value continued onto a line this
# reader does not join fails Q0 and withholds Q2 in the same way.
#
# The ids are registered with group Y here and armed in group GQ below; group Y's two-direction
# mapping covers them on the same commit that introduces them.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group Q — the grant tables: every row paired with a frontmatter grant, every grant with a row."
# Registration only: the verdicts are count-gated, so the returned alternation is not consumed.
surface Q0 Q1 Q2 >/dev/null
gq_assert_anchor "$CDIR"
gq_assert_rows   "$CDIR"
gq_assert_grants "$CDIR"

echo
echo "── Group R — the DECLARED read-only key set and its membership-delta sentinel."
RO_CINV="$(getcount "$R_OUT" ROCINV)"
# ONE LIMB, and a zero on it is a FAILURE rather than a vacuous pass. This group previously
# carried a second, pre-execution limb whose population is permanently empty — the carrier it
# tested was retired corpus-wide — so it was retired rather than kept as a green establishing
# nothing; its successor is group I, directly below. The surviving limb is re-grounded on
# ANY engine script, not the publish script alone, which is what gives it a real population. If
# that population ever falls back to zero the limb is vacuous again, and the disposition is to
# retire it too — so a zero fails loud here instead of reading as coverage.
if has_finding "$ALL" "$(surface R1)"; then FAIL "R1: a read-only region carries a fenced script invocation"; show "$ALL" 'R1'
elif [ -z "$RO_CINV" ]; then FAIL "R1: NO SUBJECT — readonly_check emitted no candidate count, so the limb was never evaluated"
elif [ "$RO_CINV" -eq 0 ]; then FAIL "R1: VACUOUS — the $(getcount "$R_OUT" ROKEYS) declared read-only keys were quantified over 0 fenced script invocations of ${READONLY_OF_COMMAND}, so the limb had nothing it could match and a pass here would establish nothing. This limb was kept only because its candidate population was non-zero; with that gone, retire it rather than let it read as coverage"
else PASS "R1: each of the $(getcount "$R_OUT" ROKEYS) declared read-only regions carries no fenced invocation of any engine script, quantified NON-VACUOUSLY over ${RO_CINV} fenced script invocation(s) attributed to ${READONLY_OF_COMMAND}'s other regions — invocations exist on this command's surface, so the limb has something it could catch and caught none of it in a read-only region"; fi
if has_finding "$ALL" "$(surface R2)"; then FAIL "R2: the MEMBERSHIP-DELTA SENTINEL fired — the read-only set needs re-adjudication"; show "$ALL" 'R2'
else PASS "R2: sentinel — ${READONLY_OF_COMMAND}'s $(getcount "$R_OUT" ROLIVE) live declared verbs match the adjudicated set as a SET, in both directions. A count would hold while membership churned"; fi

echo
echo "── Group I — the retired pre-execution carrier stays retired, in every verb file and the carrier."
# Three limbs, in the order group C states for itself: a finding fails; then a MISSING or EMPTY
# scan fails, because an absent preexec_check, or one whose inputs vanished, emits no finding
# either; only then does the pass fire, and it names the lines it read.
I_LINES="$(getcount "$I_OUT" PXLINES)"; I_FILES="$(getcount "$I_OUT" PXFILES)"
I_MISS="$(getcount "$I_OUT" PXMISSING)"
if has_finding "$ALL" "$(surface I1)"; then FAIL "I1: a line opens with a bang and a backtick at fence depth 0 — the retired pre-execution carrier is back"; show "$ALL" 'I1'
elif [ -z "$I_LINES" ] || [ "${I_FILES:-0}" -eq 0 ] || [ "${I_MISS:-1}" -ne 0 ]; then FAIL "I1: NO SUBJECT — preexec_check read ${I_FILES:-no} file(s) and could not read ${I_MISS:-an unknown number of} named input(s), so a pre-execution line in them was not ruled out"
else PASS "I1: no line opens with a bang and a backtick at fence depth 0 across ${I_FILES} file(s) — every verb file and the guided-entry carrier at the engine root — over ${I_LINES} fence-depth-0 line(s) scanned. Every region of every file is in the quantifier, not the read-only ones alone. SCOPE: the line-opening rendering the retired carrier used; the same two characters mid-line or inside a fence are not graded here"; fi

echo
echo "── Group C — the inference line: the marker in the routing map joined to its source."
# ── THE SHAPE OF EVERY VERDICT IN THIS GROUP AND IN GROUP L, and why it has three limbs.
# A finding FAILS. Then a MISSING COUNT FAILS — the count is what the subject emits only by
# running, so an absent or unhooked inference_check reaches that limb and never the PASS. Only
# then does the PASS fire. A two-limb `finding -> FAIL, else PASS` would pass on a subject that
# never ran, because an absent subject emits no finding either; that is the shape group MD
# exists to refuse, and this group's residual contribution to it is zero.
C_BLOCKS="$(getcount "$C_OUT" CBLOCKS)"; C_ADMIT="$(getcount "$C_OUT" CADMIT)"
C_RETAIN="$(getcount "$C_OUT" CRETAIN)"; C_SENS="$(getcount "$C_OUT" CSENS)"
C_SPEC="$(getcount "$C_OUT" CSPEC)"; C_UNITS="$(getcount "$C_OUT" CUNITS)"
C_LCONF="$(getcount "$C_OUT" CLIMBCONF)"; C_LTYPED="$(getcount "$C_OUT" CLIMBTYPED)"
C_NOSRC="$(getcount "$C_OUT" CNOSRC)"; C_LNONE="$(getcount "$C_OUT" CLIMBNONE)"
C_J1="$(getcount "$C_OUT" CJ1)"; C_J2="$(getcount "$C_OUT" CJ2)"
if has_finding "$ALL" "$(surface C0)"; then FAIL "C0: the population is empty, or a control arm did not fire — the admitted set below is unusable"; show "$ALL" 'C0'
elif [ -z "$C_BLOCKS" ] || [ -z "$C_SENS" ]; then FAIL "C0: NO SUBJECT — inference_check emitted no population count, so it did not run and nothing below it was measured"
else PASS "C0: population ${C_BLOCKS} per-arm read-declaration blocks over ${C_UNITS} coverage units, ONE per arm and the FIRST in its region — the token also opens a prose sentence on this surface, and counting occurrences rather than arms would add a phantom arm declaring nothing. Components, each derived at grade time: writes-nothing $(getcount "$C_OUT" CNEGW) · dispatches-no-agent $(getcount "$C_OUT" CNEGD) · no-effect-outside $(getcount "$C_OUT" CNEGO). Strict fail-closed intersection ADMITS ${C_ADMIT} and RETAINS ${C_RETAIN}. All three arms fired in this process: sensitivity ${C_SENS} of 7 on a block declaring all three; specificity ${C_SPEC} of 7 on a block declaring the positive of each beside a word carrying a negative only as its suffix; and $(getcount "$C_OUT" CNOEFF) of 7 — the first two limbs, not the third — on a block declaring writes-nothing and dispatches-no-agent beside runs-no-script with NO effect clause, so a runs-no-script sentence is not read as the effect predicate"; fi
if has_finding "$ALL" "$(surface C4)"; then FAIL "C4: a coverage unit resolves to neither side or to both — the side function is not total"; show "$ALL" 'C4'
elif [ -z "$C_NOSRC" ]; then FAIL "C4: NO SUBJECT — the totality count was not emitted, so the side function was never evaluated"
else PASS "C4: TOTALITY — each of the ${C_UNITS} coverage units carries exactly one read-declaration block (${C_NOSRC} carry none), so the side function is total over the surface and every later assertion branches on a defined value"; fi
if has_finding "$ALL" "$(surface C2)"; then FAIL "C2: an arm retaining declared intent stands behind neither the confirm gate nor the typed-only posture"; show "$ALL" 'C2'
elif [ -z "$C_LNONE" ]; then FAIL "C2: NO SUBJECT — the per-limb counts were not emitted, so no arm was graded"
else PASS "C2: each of the ${C_RETAIN} arms retaining declared intent declares a confirm gate in its own read-declaration block, or its file carries the typed-only posture (${C_LNONE} carry neither) — the per-arm obligation, graded per arm rather than per file, and from a declaration rather than from any sentence in the region that mentions a confirmation. The posture is role-scoped by the charter's own ROLE record: a CREATE-role file takes an argument rather than a verb, so the flag alone is its posture"; fi
if [ -z "$C_LCONF" ] || [ -z "$C_LTYPED" ]; then FAIL "C3: NO SUBJECT — the per-limb report has no counts to report, so C2's green above is unreadable"
else PASS "C3: PER-LIMB REPORT — of ${C_RETAIN} retained arms, the confirm limb carries ${C_LCONF} and the typed-only limb carries ${C_LTYPED}. The confirm limb credits ${#CONFIRM_SHAPES[@]} declared confirmation shape(s) — counted from the list the recogniser is built from, never spelled here — all of them named by the standing confirm rule C5 grades, and its count is a LOWER BOUND on gated arms rather than a census of them: it leaves out an arm that gates without declaring one of those shapes in its own read block, and an arm whose declared gate covers only some of its paths rather than the whole arm, which the class does not credit. The banner above CONFIRM_SHAPES names the gated arms each case leaves out, and the one condition the bound rests on.$( [ "${C_LCONF}" -eq 0 ] && printf ' %s' 'The CONFIRM LIMB IS VACUOUS: it carried zero arms on this run, so C2 above establishes nothing about it and its green rests entirely on the typed-only limb.' )$( [ "${C_LTYPED}" -eq 0 ] && printf ' %s' 'The TYPED-ONLY LIMB IS VACUOUS: it carried zero arms on this run.' ) Its verdict never depends on either count; it is the measurement that keeps C2 from reading as coverage it does not have"; fi
if has_finding "$ALL" "$(surface C1)"; then FAIL "C1: THE JOIN — a rendered marker disagrees with the source it is supposed to state"; show "$ALL" 'C1'
elif [ -z "$C_J1" ] || [ -z "$C_J2" ]; then FAIL "C1: NO SUBJECT — the join emitted no difference counts, so no marker was joined to anything"
else PASS "C1: THE JOIN — for every graded coverage unit the side derived from its own read-declaration block equals the entry-class marker the routing map renders, as a set difference EMPTY IN BOTH DIRECTIONS (${C_J1} admitted-at-source-but-not-marked, ${C_J2} marked-but-not-admitted-at-source). Neither side holds a list: the source is read from the blocks and the marker from field 3 of the row B7 graded"; fi
# ── C6 — set composition, fail-closed. Its own vacuity note, keyed on its OWN population and never
# on AMBCELLS: a set population is non-zero whether or not a single DISPOSITION-bearing set exists,
# so a note keyed on it would print "quantified over LIVE data" on a line whose subject was empty.
# The same discipline DISP_NOTE already applies one level up, and for the same reason.
C_DSETS="$(getcount "$C_OUT" CDISPSETS)"; C_COMPOSE="$(getcount "$C_OUT" CCOMPOSE)"
if [ "${C_DSETS:-0}" -eq 0 ]; then
  C6_NOTE="LIVE DISPOSITION-BEARING SET POPULATION 0 — this line quantified over nothing on this commit and establishes nothing about live data. Its evidence on this run is arm GC6, which plants the refused composition and FAILS if it is not flagged, and arm GC6b beside it, the near-miss that must stay green"
else
  C6_NOTE="Quantified over ${C_DSETS} LIVE disposition-bearing set(s) on this commit, not over fixtures alone"
fi
if has_finding "$ALL" "$(surface C6)"; then FAIL "C6: SET COMPOSITION — a declared set carries a disposition member beside unit members that are ALL inference-admitted, so the set's own membership reads admitted while the fail-closed rule retains it"; show "$ALL" 'C6'
elif [ -z "$C_DSETS" ] || [ -z "$C_COMPOSE" ]; then FAIL "C6: NO SUBJECT — the set-composition counts were not emitted, so no set's membership was composed and nothing here was measured"
else PASS "C6: SET COMPOSITION, FAIL-CLOSED — each of the ${C_DSETS} declared set(s) carrying a disposition member names at least one unit member that RETAINS declared intent (${C_COMPOSE} do not). A member that declares nothing is an arm whose block declares nothing, so it retains declared intent and the set with it; the requirement is ADR-007 § 3's set-obligations bullet and this guard holds no copy of it — each member's side is derived live from that verb's own read-declaration block, by the same side function C1 and C2 use. SCOPE: it grades a set's COMPOSITION and says nothing about rendering — a set is proposed and never resolved either way. ${C6_NOTE}"; fi
C_RFILES="$(getcount "$C_OUT" CRULEFILES)"; C_RCARRY="$(getcount "$C_OUT" CRULECARRY)"
C_RFORMS="$(getcount "$C_OUT" CRULEFORMS)"; C_RFLAG="$(getcount "$C_OUT" CRULEFLAG)"
if has_finding "$ALL" "$(surface C5)"; then FAIL "C5: a verb file carries no statement of the standing confirm rule, or the verb files state it in more than one rendering"; show "$ALL" 'C5'
elif [ -z "$C_RCARRY" ] || [ -z "$C_RFORMS" ] || [ "${C_RFILES:-0}" -eq 0 ]; then FAIL "C5: NO SUBJECT — the rule census emitted no counts, or read no verb file, so no file was examined for the rule"
else PASS "C5: PRESENCE, NOT BEHAVIOUR — the standing confirm rule is stated in ${C_RCARRY} of ${C_RFILES} verb file(s), in ${C_RFORMS} rendering, read from the files' own text: this guard holds the rule's subject clause as a locator and never a copy of what the rule requires. The rule is DORMANT and this line does not say otherwise — it governs an act on a verb the operator did not type, and ${C_RFLAG} of ${C_RFILES} verb file(s) carry the frontmatter flag that withholds them from the model on this run. Whether it is FOLLOWED is conduct no static assertion reads, and C2 and C3 above do not read this rule at all"; fi

echo
echo "── Group L — the landing surface: the guided-entry carrier at the engine root."
# A single-letter group, and the letter is load-bearing: group Y derives the emittable ids with a
# ONE-letter, ONE-digit pattern, so a two-letter id would be surfaced here and invisible there —
# graded by this group and armed by nothing Y could see. L is free, and is neither a prefix nor a
# suffix of any multi-letter group banner in this file.
L_VERBS="$(getcount "$C_OUT" LVERBS)"; L_NEG="$(getcount "$C_OUT" LNEG)"
if has_finding "$ALL" "$(surface L1)"; then FAIL "L1: the carrier names a verb token, or is absent"; show "$ALL" 'L1'
elif [ -z "$L_VERBS" ]; then FAIL "L1: NO SUBJECT — the carrier's verb-token count was not emitted"
else PASS "L1: the carrier holds NO verb token of any command (${L_VERBS} found), quantified over the ${C_UNITS}-unit live declared verb set read from the record stream — no list on either side. A verb added to the charter is reachable from the carrier with no edit to it"; fi
if has_finding "$ALL" "$(surface L2)"; then FAIL "L2: the carrier carries a disable-model-invocation key — guided entry is silently disabled"; show "$ALL" 'L2'
elif [ -z "$L_NEG" ]; then FAIL "L2: NO SUBJECT — the carrier was never read, so the absence of the key was not established"
else PASS "L2: the carrier carries NO disable-model-invocation key. Its absence is the mechanism: every verb file withholds itself from the model and this one deliberately does not"; fi
if has_finding "$ALL" "$(surface L3)"; then FAIL "L3: the carrier does not declare all three negatives"; show "$ALL" 'L3'
elif [ -z "$L_NEG" ]; then FAIL "L3: NO SUBJECT — the carrier's declarations were never read"
else PASS "L3: the carrier declares all three negatives in its own body (${L_NEG} of 7 by the same recogniser C0 applies to the verb blocks) — writes nothing, dispatches no agent, and performs no act whose effect lands outside the trip's own files. It is the one surface here the model can see, so what it may do is written down"; fi

echo
echo "── Group H — the picker surface: what a reader is shown before they open a file."
if has_finding "$ALL" "$(surface H1)"; then FAIL "H1: a RESOLVE-role command file declares no argument-hint"; show "$ALL" 'H1'
else PASS "H1: all $(getcount "$H_OUT" HRESOLVE) RESOLVE-role command files declare an argument-hint — the one surface that renders at the moment a verb is chosen names something on every one of them. The role comes from the charter's ROLE record, never from a filename"; fi
if has_finding "$ALL" "$(surface H2)"; then FAIL "H2: an argument-hint names a token its own file declares no verb for"; show "$ALL" 'H2'
else PASS "H2: OUTWARD DRIFT EMPTY — every token of every hint's verb list is a declared verb of its own file, quantified over $(getcount "$H_OUT" HVERBS) declared verbs. A bare placeholder is caught here as the degenerate case of this assertion rather than by a rule of its own"; fi
if has_finding "$ALL" "$(surface H3)"; then FAIL "H3: a hint omits a declared verb and its description points at no reference"; show "$ALL" 'H3'
else PASS "H3: OVERFLOW IS DECLARED — every hint either carries its file's whole declared verb set or its description points at ${DOC_REL}. SCOPE: this grades VERB-SET AGREEMENT and never LENGTH. No length constant is held anywhere in this file: the rendering budget belongs to a CLI this repository does not own, does not version and cannot pin, so front-loading is an authoring rule and the ORDER of a hint is a named residual this group does not close"; fi
H_ROWS="$(getcount "$H_OUT" HROWS)"
if has_finding "$ALL" "$(surface H4)"; then FAIL "H4: the command reference is absent, unreadable, or its derived-region markers are not unique"; show "$ALL" 'H4'
else PASS "H4: ${DOC_REL} is readable and carries exactly one opening and one closing derived-region marker, in that order — the region has unambiguous bounds"; fi
if has_finding "$ALL" "$(surface H5)"; then
  FAIL "H5: the committed derived region disagrees with the live requirement tables"; show "$ALL" 'H5'
  printf '       the block the guard expected — replace the region with this:\n'
  printf '%s\n' "$H_OUT" | sed -n 's/^H5EXPECT /       /p'
elif [ -z "${H_ROWS:-}" ]; then
  FAIL "H5: the derivation never ran — the derived region could not be located, so a green here would report a comparison that did not happen. Resolve H4 first"
else
  PASS "H5: TOTALITY — the committed region equals the ${H_ROWS}-row derivation from the live requirement tables, recomputed on this commit. The eighth in-repo enumeration of the verb set is DERIVED and asserted, not remembered; on a divergence the guard prints the block it expected, so the remediation is a paste rather than a hunt"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group UW — a Zone A universal over the verb set, checked against the verb set.
#
# WHAT THIS GROUP IS FOR, AND THE DEFECT THAT PAID FOR IT. `.claude/skills/trip-record/SKILL.md`
# gave the ground for refusing a bare invocation as "every verb of this command writes" — a
# universal quantified over its own verb set, stated in Zone A, where nothing derives it. A
# later slice added a verb that declares it writes nothing, and the sentence became false.
# It had been written at TWO sites; one was converted when the verb landed and the other was
# missed, so the corpus shipped a false universal at the surviving site with the five suites
# then in place and every required check green. That is the whole argument for this group: the failure mode is
# not that the rule is unknown, it is that a prose universal has no reader, and a repair that
# leaves the next author the same silence is not a repair.
#
# ── THE ORACLE IS SOUND AND DELIBERATELY INCOMPLETE ────────────────────────────
# A verb counts as read-only IFF its own read-declaration block declares that it writes
# nothing — read as the WRITES-NOTHING BIT of the same NEG record C0 counts, so this group and
# C0 share one derivation and UW1 prints the two figures side by side. The block is the whole
# of it, from its opening line to the next blank line, normalised and token-bounded, which is
# the scope the three negatives are read over. It used to be the `**Reads:**` line alone, read
# case-sensitively, and that reading missed every verb whose declaration wraps: `/trip status`
# and `/trip schema` state it on a later physical line of the block, so a false universal planted
# beside them in `/trip` passed this group. Arm UW0b is that shape, built, and it must fire.
#
# It is still a LOWER bound on the read-only set: a verb that writes nothing and does not
# declare it is not counted. Incompleteness is safe HERE and would not be safe in a group
# asserting the converse — this group fails only when a read-only verb is FOUND beside a
# universal, so under-counting can only miss a finding and can never manufacture one.
# `/trip check` is the worked case: this file's held set declares it read-only, and its block
# does not state the negative, so the oracle does not count it.
#
# ── THE MATCHER IS FLATTENED, AND THAT IS THE POINT ────────────────────────────
# Zone A is normalised — lowercased, markdown emphasis and code ticks removed, whitespace
# collapsed to one line — before the pattern is applied, because the site that shipped false
# was HARD-WRAPPED between "this" and "command" and a line-anchored scan reports it absent.
# The pattern is likewise a SOUND, INCOMPLETE enumeration of shapes: it reads the two forms
# the corpus actually writes and no others, so a paraphrase is a false negative. Both bounds
# are stated here rather than left for a reader to infer from a green.
#
# ── WHY THE POPULATION GATE IS SHAPED THE WAY IT IS ────────────────────────────
# The subject arm is a ZERO, so UW0 asserts every input non-empty first — and it asserts
# COMPLETE region coverage rather than mere non-emptiness, because a Zone A/Zone B split that
# derived a fraction of the verb set would issue a confident vacuous pass. Group V3 already
# asserts one region per declared verb; UW0 asserts the count this group actually walked
# equals the count that file declares, so the two cannot disagree silently. The matcher
# carries a SENSITIVITY arm (a planted universal, which must be found) and TWO SPECIFICITY
# arms (a scoped non-universal and a whole-file quantifier, neither of which is a claim about
# what every verb does) — both of those were live false positives in an earlier attempt at
# this detector, and they are kept as arms rather than as a comment.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group UW — a Zone A universal over the verb set, checked against the verb set."

# The two shapes the corpus writes. Held as one string so every arm below — subject,
# sensitivity and both specificity arms — is demonstrably the SAME matcher.
UW_RE='((every|each|all) verbs? of this command [^.]*writes?)|((every|each|all) of this commands verbs? [^.]*writes?)'

# uw_norm <text> — lowercase, strip markdown emphasis / code ticks / apostrophes, collapse
# every run of whitespace to one space. A hard wrap must not hide a sentence from a scan.
uw_norm() { printf '%s' "$(lower "$(printf '%s' "$1" | tr -d '*`'"'")")" | tr -s '[:space:]' ' '; }

# uw_hits <normalised text> — how many universal-over-the-verb-set claims it carries.
uw_hits() { printf '%s\n' "$1" | awk -v re="$UW_RE" '{ n += gsub(re, "") } END { print n + 0 }'; }

# uw_file <verb-file> <records> — the per-file walk behind UW0 and UW1, and the ONE function arm
# UW0b runs too, so the arm grades the implementation the live tree gets rather than a second
# statement of it. Prints one line:
#   UWF <cmd> <walked> <declared> <zone-a-lines> <universals> <read-only> [<read-only verb> ...]
# On a coverage mismatch it prints the two counts and zeros, and the caller treats that as UW0's
# failure rather than as a clean file.
uw_file() {
  local f="$1" recs="$2" base cmd regions n decl first za zal univ ro=0 rolist='' s e v w
  local t2 t3 t4
  local -a WN=()
  base="$(verb_id "$f")"; cmd="/$base"
  # Zone B's regions, from the SAME parser the rest of this guard runs on. Zone A is
  # everything above the first of them, which IS the file's own stated zone rule.
  # REGION records read "REGION <cmd> <verb> <start> <end>"; re-emitted here as
  # start / end / verb so the loop below reads positions first and never re-parses.
  regions="$(printf '%s\n' "$recs" | awk -v c="$cmd" '$1 == "REGION" && $2 == c { print $4 "\t" $5 "\t" $3 }')"
  n="$(printf '%s\n' "$regions" | grep -c '[^[:space:]]' || true)"
  decl="$(getcount "$recs" "DECL_$base")"
  if [ "$n" -eq 0 ] || [ "${decl:-0}" -eq 0 ] || [ "$n" -ne "${decl:-0}" ]; then
    printf 'UWF %s %d %d 0 0 0\n' "$cmd" "$n" "${decl:-0}"
    return 0
  fi
  # The oracle's population: this file's arms whose NEG record carries the writes-nothing bit.
  # One NEG record per arm, from its first read-declaration block — the record C0 counts.
  while IFS= read -r w || [ -n "$w" ]; do
    case "$w" in
      "NEG $cmd "*) IFS=' ' read -r _ t2 t3 t4 <<< "$w"; [ $(( t4 & 4 )) -ne 0 ] && WN+=( "$t3" ) ;;
    esac
  done <<< "$recs"
  first="$(printf '%s\n' "$regions" | awk -F'\t' 'NR == 1 { m = $1 } $1 < m { m = $1 } END { print m + 0 }')"
  za="$(awk -v k="$first" 'NR <= k { print }' "$f")"
  zal="$(printf '%s\n' "$za" | grep -c '[^[:space:]]' || true)"
  univ="$(uw_hits "$(uw_norm "$za")")"
  while IFS="$(printf '\t')" read -r s e v; do
    [ -n "${s:-}" ] || continue
    if in_list "$v" "${WN[@]+"${WN[@]}"}"; then ro=$((ro+1)); rolist="$rolist$v "; fi
  done <<< "$regions"
  printf 'UWF %s %d %d %d %d %d %s\n' "$cmd" "$n" "$decl" "$zal" "$univ" "$ro" "$rolist"
}

UW_FILES=0; UW_UNIV=0; UW_RO=0; UW_BOTH=""; UW_ZA_LINES=0; UW_COVER_BAD=""; UW_UFILES=0
for uwf in "$CDIR"/*/SKILL.md; do
  [ -e "$uwf" ] || continue
  UW_FILES=$((UW_FILES+1))
  IFS=' ' read -r _ uwcmd uwn uwdecl uwzal uwu uwro uwrolist <<< "$(uw_file "$uwf" "$ALL")"
  if [ "${uwn:-0}" -eq 0 ] || [ "${uwdecl:-0}" -eq 0 ] || [ "${uwn:-0}" -ne "${uwdecl:-0}" ]; then
    UW_COVER_BAD="$UW_COVER_BAD${uwcmd:-$uwf}(walked=${uwn:-0} declared=${uwdecl:-0}) "
    continue
  fi
  UW_ZA_LINES=$((UW_ZA_LINES + uwzal))
  UW_UNIV=$((UW_UNIV + uwu)); UW_RO=$((UW_RO + uwro))
  [ "$uwu" -gt 0 ] && UW_UFILES=$((UW_UFILES+1))
  if [ "$uwu" -gt 0 ] && [ "$uwro" -gt 0 ]; then
    UW_BOTH="$UW_BOTH$uwcmd: $uwu universal(s) beside read-only verb(s) [ ${uwrolist}]; "
  fi
done

# ── Arm UW0b's world: the PLANTED SHAPE, built rather than patched. A Zone A universal in a file
# whose writes-nothing verb declares it past the first physical line of its read block — the shape
# the line-scoped oracle this replaced read as a verb stating no negative, so the universal passed.
UWP="$WORK/uwp"; gen_tree "$UWP" ok uwplant
UWP_F="$UWP/skills/trip/SKILL.md"
UWP_INT=1
grep -qF 'Every verb of this command writes' "$UWP_F" || UWP_INT=0
grep -q '^It writes nothing, dispatches no agent' "$UWP_F" || UWP_INT=0
grep -q '^\*\*Reads:\*\*.*writes nothing' "$UWP_F" && UWP_INT=0
IFS=' ' read -r _ uwpcmd _ _ _ uwpu uwpro uwprolist <<< "$(uw_file "$UWP_F" "$(collect_records "$UWP")")"

UW_SENS="$(uw_hits "$(uw_norm 'and stop. **Every verb of this
command writes, and a write command never picks a write for you.**')")"
UW_SPEC1="$(uw_hits "$(uw_norm 'no verb reaching a reference store may write outside it.')")"
UW_SPEC2="$(uw_hits "$(uw_norm 'the guard reads every verb section on purpose, and writes nothing.')")"

# UW0 GATES UW1, AND THAT IS NOT DEFENSIVENESS — IT WAS MEASURED. Every number UW1
# reports is computed from the SAME region extents UW0 validates, so a failed gate does not
# merely weaken UW1's verdict, it makes UW1's verdict a statement about the wrong bytes.
# Under a deliberate regression that corrupted those extents, UW0 failed correctly AND UW1
# printed a PASS naming five read-only verbs where the oracle of that day counted two — a
# confidently wrong denominator on a green line, which is the exact shape of defect this whole
# group exists to catch, reproduced inside the group itself. The gate is therefore fail-closed: on a bad
# population UW1 reports a WITHHELD verdict rather than a computed one, because a group that
# went quiet would be an undeclared skip under this suite's strict-skip contract.
UW_OK=1
if [ "$UW_FILES" -eq 0 ] || [ "$UW_ZA_LINES" -eq 0 ]; then
  UW_OK=0
  FAIL "UW0: the walk read ${UW_FILES} command file(s) and ${UW_ZA_LINES} non-blank Zone A line(s) — one of those populations is empty, so the zero below would cover nothing"
elif [ -n "$UW_COVER_BAD" ]; then
  UW_OK=0
  FAIL "UW0: COVERAGE IS INCOMPLETE, and this is a failure rather than a partial pass — $UW_COVER_BAD. Zone A is defined as everything above the FIRST verb region, so a file whose regions were partly derived yields a Zone A of the wrong extent and a confident verdict over the wrong bytes. The walked count is asserted equal to the count each file declares, which group V3 independently grades one-region-per-verb"
elif [ "$UW_SENS" -eq 0 ]; then
  UW_OK=0
  FAIL "UW0: MUST FIRE — the SENSITIVITY arm returned zero. The identical matcher was run over a planted, HARD-WRAPPED universal of the exact shape that shipped false, and did not find it. The subject zero below is therefore an empty scan rather than a clean corpus, and this group reports the probe UNUSABLE"
elif [ "$UW_SPEC1" -ne 0 ] || [ "$UW_SPEC2" -ne 0 ]; then
  UW_OK=0
  FAIL "UW0: the SPECIFICITY arms fired — a scoped non-universal returned $UW_SPEC1 and a whole-file quantifier returned $UW_SPEC2, expected zero from both. Neither is a claim about what every verb does, and a matcher that reads them as one turns green corpora red; both were live false positives in an earlier attempt at this detector"
else
  PASS "UW0: the walk covered ${UW_FILES} command file(s) and ${UW_ZA_LINES} non-blank Zone A line(s), with every file's walked region count EQUAL to the verb count it declares — coverage is total rather than merely non-empty, which is what stops a partial Zone A/Zone B split from issuing a confident vacuous pass. The matcher is a measurement: the SENSITIVITY arm found ${UW_SENS} planted hard-wrapped universal, and both SPECIFICITY arms returned zero on sentences shaped like one"
fi

# UW0b — MUST FIRE, and UW1 is withheld unless it does. Its world carries exactly one verb that
# declares writes-nothing (past the first physical line) beside one that does not, so the arm is a
# sensitivity arm and a specificity arm at once: the oracle has to count the first and not the
# second, and the file has to yield the universal beside it.
if [ "$UWP_INT" -eq 0 ]; then
  UW_OK=0
  FAIL "UW0b: fixture integrity — the planted world must carry a Zone A universal AND a verb stating writes-nothing only past the first physical line of its read block; one of those is absent, so a verdict here would prove nothing"
elif [ -z "${uwpro:-}" ] || [ -z "${uwpu:-}" ]; then
  UW_OK=0
  FAIL "UW0b: NO SUBJECT — uw_file emitted nothing over the planted world, so the oracle was never run on it"
elif [ "$uwpu" -gt 0 ] && [ "$uwpro" -eq 1 ] && [ "$(trim "${uwprolist:-}")" = 'status' ]; then
  PASS "UW0b: MUST FIRE — over a built world carrying a Zone A universal in ${uwpcmd}, the oracle counts ${uwpro} read-only verb (${uwprolist% }), whose read block states writes-nothing only on its SECOND physical line, and does not count the verb beside it that states no negative — so this group would name ${uwpcmd} beside ${uwpu} universal(s). The oracle is the writes-nothing bit C0 reads, over the whole block; the line-scoped reading it replaced counts zero here and passes the planted universal"
else
  UW_OK=0
  FAIL "UW0b: the oracle over the planted world returned universals=${uwpu} read-only=${uwpro} [${uwprolist:-}], where at least one universal and exactly [status] were required — it does not count a verb whose declaration wraps, or counts one that declares nothing, so the zero below is not a measurement"
fi

UW_CNEGW="$(getcount "$C_OUT" CNEGW)"
UW_RO_NOTE="the oracle found no verb declaring writes-nothing in any file"
[ "$UW_RO" -gt 0 ] && UW_RO_NOTE="the oracle found ${UW_RO} verb(s) declaring writes-nothing, every one of them in a file carrying no universal"
if [ "$UW_OK" -eq 0 ]; then
  FAIL "UW1: VERDICT WITHHELD — UW0 or UW0b did not pass, and every figure this arm would report is computed from the same region extents and the same oracle those two grade. A verdict here would be a confident statement over the wrong bytes rather than a weaker statement over the right ones. Resolve them first; this arm has nothing trustworthy to say until then"
elif [ -z "$UW_CNEGW" ] || [ "$UW_RO" -ne "$UW_CNEGW" ]; then
  FAIL "UW1: the oracle counted ${UW_RO} verb(s) declaring writes-nothing and C0 counted ${UW_CNEGW:-none} over the same read-declaration records — one derivation read two ways has come apart, so neither figure can be trusted"
elif [ -n "$UW_BOTH" ]; then
  FAIL "UW1: a Zone A universal quantified over the verb set stands beside a verb that declares it writes nothing — ${UW_BOTH}. The universal is false as written. Convert it to the rule that derives the set rather than repairing the enumeration, per that file's own repair extension point, and check EVERY site: this defect shipped once already because the sentence stood at two sites and only one was converted"
elif [ "$UW_UNIV" -eq 0 ] && [ "$UW_RO" -gt 0 ]; then
  PASS "UW1: ZERO Zone A universals of this shape survive across ${UW_FILES} command file(s), and the oracle found ${UW_RO} verb(s) whose own read-declaration block declares that they write nothing — the writes-nothing component C0 reports over the same records, ${UW_CNEGW} there. Both halves matter: the subject is the zero, and the ${UW_RO} is what makes it a measurement — a run where the oracle found none would pass this assertion while establishing nothing about it"
elif [ "$UW_UNIV" -eq 0 ]; then
  PASS "UW1: VACUOUS ON THE ORACLE — READ THIS AS VACUOUS, NOT AS PASSING. Zero Zone A universals were found, but the read-only oracle also found zero verbs declaring no write, so this run establishes nothing about the conjunction it exists to forbid. The oracle is deliberately a lower bound: it counts only a verb whose own read declaration states the negative in the corpus's declaration form"
else
  PASS "UW1: ${UW_UNIV} Zone A universal(s) over the verb set stand in ${UW_UFILES} of ${UW_FILES} file(s), and none of those files declares a verb that writes nothing — ${UW_RO_NOTE}. So each universal is unfalsified on the evidence this guard can reach. The oracle is a lower bound by construction, so this is not a proof that every such sentence is true; it is a statement that none is contradicted by a declaration in its own file"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group TD — a verb that declares the roster block as a read disposes of the count in it.
#
# WHAT THIS GROUP IS FOR, AND THE DEFECT THAT PAID FOR IT. `## group [<name>]` declares its
# read of `## Group` for four stated purposes, one of which is that the disposition for
# `- **Total travelers:**` is chosen from that field's current value. `## group-expand`
# CITED that read — "which is `## group`'s read and is cited rather than re-derived" — and
# named two of the four, while its write clause named only the roster row. The citation
# therefore imported a purpose the citing verb never discharged, and two faithful readers
# got different bytes in `trip-context.md` on the verb's own headline path: a freshly
# scaffolded trip, where the template ships the field bracketed and every member surveys
# `NEW`, ends with a populated roster beside a placeholder total. No AC graded it and five
# suites were green. That is the whole argument for this group — a cited read has no reader,
# and the half of a block that carries a reconciliation table is the half that goes stale
# in silence.
#
# ── THE ORACLE IS THE READ DECLARATION, NOT THE BODY ───────────────────────────
# A verb is IN the population iff its own column-0 `**Reads:**` line names the block. That
# is the corpus's own declaration form, and it is what makes this a rule rather than an
# enumeration: a verb added later that declares the same read lands in the population with
# no edit here. Body mentions are deliberately NOT the oracle — `## fact`, `## erase`,
# `## extract` and `## profile` each name the block in prose without declaring it as a read,
# and sweeping them in would grade verbs that never took the read whose purposes are at issue.
#
# ── THE SUBJECT EXCLUDES THE READ LINE, AND THAT IS THE POINT ──────────────────
# The field must be disposed of in the verb's OWN PROSE, not merely named in the read
# declaration that raised the question. Naming a purpose is what `group-expand` failed to
# do; saying what the verb does about it is what settles the ambiguity, and only the second
# is graded here. TD0's second specificity arm is that distinction, executed: the identical
# field matcher is run over a `**Reads:**` line CARRYING the field and must return zero.
#
# ── WHY THE POPULATION GATE IS SHAPED THE WAY IT IS ────────────────────────────
# The subject arm is a ZERO, so TD0 asserts the population non-empty first, and asserts
# COMPLETE region coverage rather than mere non-emptiness for the reason group UW states at
# length: a split that derived a fraction of the verb set issues a confident vacuous pass.
# Both matchers carry a SENSITIVITY arm and a SPECIFICITY arm, and all four run the
# identical functions the subject runs. Every matcher is `index()` over a literal rather
# than a pattern, so none can be silently rejected into a plausible zero.
#
# ── WHAT THIS GROUP DELIBERATELY DOES NOT GRADE ────────────────────────────────
# It grades that the field is DISPOSED OF, never HOW. A verb stating in terms that it does
# not touch the field passes here, and correctly: the defect was the silence, not the
# disposition. Which disposition `group-expand` takes is decided in
# `reference/adr/ADR-016-reusable-groups.md` § 4 and stated in that verb's own section; this
# group holds the question answered, not the answer.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group TD — a verb that declares the roster block as a read disposes of the count in it."

# The block and the field, held as strings so every arm below — subject, both sensitivity
# arms and both specificity arms — is demonstrably the SAME matcher. Literal substrings,
# never patterns: a rejected pattern yields a plausible zero, which is the failure this
# group exists to make impossible.
TD_BLOCK='`## Group`'
TD_FIELD='- **Total travelers:**'

# td_declares <text> — 1 if a column-0 `**Reads:**` line in the text names the block.
td_declares() {
  printf '%s\n' "$1" | awk -v b="$TD_BLOCK" '
    index($0, "**Reads:**") == 1 && index($0, b) > 0 { f = 1 }
    END { print f + 0 }'
}

# td_disposes <text> — how many NON-read-declaration lines name the field. The read line is
# dropped here rather than by the caller, because a caller that forgot would count a cited
# purpose as a discharged one, which is the exact defect.
td_disposes() {
  printf '%s\n' "$1" | awk -v f="$TD_FIELD" '
    index($0, "**Reads:**") == 1 { next }
    index($0, f) > 0             { n++ }
    END { print n + 0 }'
}

TD_FILES=0; TD_POP=0; TD_POPLIST=""; TD_BAD=""; TD_COVER_BAD=""
for tdf in "$CDIR"/*/SKILL.md; do
  [ -e "$tdf" ] || continue
  TD_FILES=$((TD_FILES+1))
  tdbase="$(verb_id "$tdf")"; tdcmd="/$tdbase"
  tdregions="$(printf '%s\n' "$ALL" | awk -v c="$tdcmd" '$1 == "REGION" && $2 == c { print $4 "\t" $5 "\t" $3 }')"
  tdn="$(printf '%s\n' "$tdregions" | grep -c '[^[:space:]]' || true)"
  tddecl="$(getcount "$ALL" "DECL_$tdbase")"
  if [ "$tdn" -eq 0 ] || [ "${tddecl:-0}" -eq 0 ] || [ "$tdn" -ne "${tddecl:-0}" ]; then
    TD_COVER_BAD="$TD_COVER_BAD$tdcmd(walked=$tdn declared=${tddecl:-0}) "
    continue
  fi
  while IFS="$(printf '\t')" read -r tds tde tdverb; do
    [ -n "${tds:-}" ] || continue
    # The region's own bounds, in the SAME attribution the parser uses to assign a read
    # declaration to a verb: strictly inside the heading and up to the next one.
    tdtext="$(awk -v s="$tds" -v e="$tde" 'NR > s && NR <= e { print }' "$tdf")"
    [ "$(td_declares "$tdtext")" -eq 1 ] || continue
    TD_POP=$((TD_POP+1)); TD_POPLIST="$TD_POPLIST$tdcmd ${tdverb:-?}; "
    if [ "$(td_disposes "$tdtext")" -eq 0 ]; then
      TD_BAD="$TD_BAD$tdcmd ${tdverb:-?}; "
    fi
  done <<TDEOF
$tdregions
TDEOF
done

TD_SENS="$(td_declares '**Reads:** `trips/<slug>/trip-context.md` — the whole of `## Group`, read before it is written.')"
TD_SPEC="$(td_declares '**Reads:** `trips/<slug>/trip-context.md` — the whole of `## Mode`, read before it is written.')"
TD_FSENS="$(td_disposes 'the disposition for `- **Total travelers:**` is chosen from that value.')"
TD_FSPEC="$(td_disposes '**Reads:** `## Group`, because the disposition for `- **Total travelers:**` is chosen from it.')"

TD_OK=1
if [ "$TD_FILES" -eq 0 ]; then
  TD_OK=0
  FAIL "TD0: the walk read ${TD_FILES} command file(s) — the population below would cover nothing"
elif [ -n "$TD_COVER_BAD" ]; then
  TD_OK=0
  FAIL "TD0: COVERAGE IS INCOMPLETE, and this is a failure rather than a partial pass — $TD_COVER_BAD. Every verdict below is computed from the region extents this gate grades, so a file whose regions were partly derived yields a population of the wrong shape and a confident verdict over the wrong bytes. The walked count is asserted equal to the count each file declares, which group V3 independently grades one-region-per-verb"
elif [ "$TD_POP" -eq 0 ]; then
  TD_OK=0
  FAIL "TD0: NO verb across ${TD_FILES} command file(s) declares \`## Group\` in its own \`**Reads:**\` line, so the subject arm would be a statement over the empty set. Two verbs declare it in the tree this group was written against; a zero here means the read declaration changed shape or the oracle stopped matching it, and either is a coverage regression rather than a clean corpus"
elif [ "$TD_SENS" -ne 1 ] || [ "$TD_FSENS" -ne 1 ]; then
  TD_OK=0
  FAIL "TD0: MUST FIRE — a SENSITIVITY arm returned the wrong value. The read oracle returned $TD_SENS over a planted declaration naming the block (expected 1), and the field matcher returned $TD_FSENS over a planted body line naming the field (expected 1). A matcher that cannot find what it is looking for reports nothing about the real regions, so this group reports the probe UNUSABLE rather than the corpus clean"
elif [ "$TD_SPEC" -ne 0 ] || [ "$TD_FSPEC" -ne 0 ]; then
  TD_OK=0
  FAIL "TD0: a SPECIFICITY arm fired — the read oracle returned $TD_SPEC over a declaration naming a DIFFERENT block (expected 0), and the field matcher returned $TD_FSPEC over a \`**Reads:**\` line CARRYING the field (expected 0). The second is the distinction this whole group turns on: naming a field among a cited read's purposes is not discharging it, and a matcher that counted the read line would have passed the defect that paid for this group"
else
  PASS "TD0: the walk covered ${TD_FILES} command file(s) with every file's walked region count EQUAL to the verb count it declares, and found ${TD_POP} verb(s) declaring \`## Group\` in their own read line — ${TD_POPLIST}a population rather than an enumeration held here, so a verb added later that takes the same read is graded with no edit. Both matchers are measurements: the SENSITIVITY arms returned $TD_SENS and $TD_FSENS on planted text, and both SPECIFICITY arms returned zero — including the identical field matcher run over a \`**Reads:**\` line that CARRIES the field"
fi

if [ "$TD_OK" -eq 0 ]; then
  FAIL "TD1: VERDICT WITHHELD — TD0 did not pass, and every figure this arm would report is computed from the same population TD0 grades. A verdict here would be a confident statement over the wrong bytes rather than a weaker statement over the right ones. Resolve TD0 first; this arm has nothing trustworthy to say until then"
elif [ -n "$TD_BAD" ]; then
  FAIL "TD1: a verb declares \`## Group\` in its own read line and never says what it does with \`- **Total travelers:**\` — ${TD_BAD}. That block's scope is the roster table, this field, \`- **Travel mode:**\` and \`- **Subgroup notes:**\`; a verb reading the whole block and writing part of it leaves the rest undisposed, and this is the field carrying a reconciliation table, so it is the one that goes stale in silence. Say what the verb does with it — reconcile it by \`## group\`'s table, or state that it does not touch it and why. Naming it among a cited read's purposes is not enough, and this arm excludes the read line for that reason"
else
  PASS "TD1: all ${TD_POP} verb(s) declaring \`## Group\` as a read dispose of \`- **Total travelers:**\` in their OWN prose, outside the read declaration that raises the question. The zero is a measurement: on the same run the field matcher found the field on planted text ($TD_FSENS) and returned zero over a read line carrying it ($TD_FSPEC). This grades that the question is ANSWERED, never which answer is taken — a verb declining the field in terms passes here, and correctly"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group LS — a verb that declares a listing names the call that takes it.
#
# WHAT THIS GROUP IS FOR, AND THE DEFECT THAT PAID FOR IT. A `**Reads:**` line declared a store
# listing and said in the same line that the section takes no `Bash(ls:*)`. No tool the section
# sanctioned returns entry names, so a session that followed the text stopped there. The live pass
# found it on two verbs as a Blocker, the fix reached those two, and the construct stood on six
# others with every suite green. A trip-wide traveller glob is the same construct: its entry names
# are a listing, whether or not the line calls it one.
#
# THE ORACLE IS THE READ DECLARATION, the first in the verb's own region, and a verb is in a
# population only where that block declares the read. LS0 gates the arms on complete region
# coverage, for the reason group UW states. Every matcher is index() over a literal.
#
# WHAT THIS GROUP DOES NOT GRADE. That a session issues the call: a tree of prompt files cannot
# show that, and the live observation on the tagged tree is what does. It also reads the words
# "store listing": a listing declared in other words is outside its population, which is the
# stated limit of grading prose by a literal.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group LS — a verb that declares a listing names the call that takes it."

LS_STORE='store listing'
LS_CALL='`ls -1 "<store-root>/'
LS_NEG='akes no `Bash(ls:*)`'
LS_ALLTRIPS='`trips/*/travelers/*.md`'
LS_EACHTRIP='`trips/<t>/travelers/*.md`'
LS_TCALL='`ls -1 "<data-root>/trips/<t>/travelers"`'
LS_ENTRY='entry names'
LS_ANYCALL='`ls -1 '

# ls_block <region-text> — the first column-0 read declaration, to the next blank line, on one line.
ls_block() {
  printf '%s\n' "$1" | awk '
    !on && index($0, "**Reads:**") == 1 { on = 1 }
    on && !done { if ($0 !~ /[^[:space:]]/) done = 1; else printf "%s ", $0 }'
}
# ls_store_decl <block> — 1 where the block declares a store listing.
ls_store_decl() { printf '%s\n' "$1" | awk -v w="$LS_STORE" 'index(tolower($0), w) > 0 { f = 1 } END { print f + 0 }'; }
# ls_store_bad <block> — 1 where a declared store listing has no call named, or the block refuses the grant.
ls_store_bad() {
  printf '%s\n' "$1" | awk -v c="$LS_CALL" -v n="$LS_NEG" '
    index($0, c) > 0 { call = 1 }
    index($0, n) > 0 { neg = 1 }
    END { print ((!call) + neg > 0) ? 1 : 0 }'
}
# ls_glob_decl <block> — 1 where the block reads a traveller file on every trip.
ls_glob_decl() {
  printf '%s\n' "$1" | awk -v a="$LS_ALLTRIPS" -v e="$LS_EACHTRIP" '
    index($0, a) > 0 { f = 1 }
    index($0, e) > 0 { f = 1 }
    END { print f + 0 }'
}
# ls_glob_bad <block> — 1 where such a block names no per-trip traveller-directory call.
ls_glob_bad() { printf '%s\n' "$1" | awk -v c="$LS_TCALL" 'index($0, c) > 0 { f = 1 } END { print f ? 0 : 1 }'; }
# ls_entry_decl <block> — 1 where the block reads a directory's entry names.
ls_entry_decl() { printf '%s\n' "$1" | awk -v w="$LS_ENTRY" 'index(tolower($0), w) > 0 { f = 1 } END { print f + 0 }'; }
# ls_entry_bad <block> — 1 where such a block names no listing call at all.
ls_entry_bad() { printf '%s\n' "$1" | awk -v c="$LS_ANYCALL" 'index($0, c) > 0 { f = 1 } END { print f ? 0 : 1 }'; }

LS_FILES=0; LS_POP=0; LS_GPOP=0; LS_EPOP=0; LS_BAD=""; LS_GBAD=""; LS_EBAD=""; LS_COVER_BAD=""
for lsf in "$CDIR"/*/SKILL.md; do
  [ -e "$lsf" ] || continue
  LS_FILES=$((LS_FILES+1))
  lsbase="$(verb_id "$lsf")"; lscmd="/$lsbase"
  lsregions="$(printf '%s\n' "$ALL" | awk -v c="$lscmd" '$1 == "REGION" && $2 == c { print $4 "\t" $5 "\t" $3 }')"
  lsn="$(printf '%s\n' "$lsregions" | grep -c '[^[:space:]]' || true)"
  lsdecl="$(getcount "$ALL" "DECL_$lsbase")"
  if [ "$lsn" -eq 0 ] || [ "${lsdecl:-0}" -eq 0 ] || [ "$lsn" -ne "${lsdecl:-0}" ]; then
    LS_COVER_BAD="$LS_COVER_BAD$lscmd(walked=$lsn declared=${lsdecl:-0}) "
    continue
  fi
  while IFS="$(printf '\t')" read -r lss lse lsverb; do
    [ -n "${lss:-}" ] || continue
    lsblk="$(ls_block "$(awk -v s="$lss" -v e="$lse" 'NR > s && NR <= e { print }' "$lsf")")"
    if [ "$(ls_store_decl "$lsblk")" -eq 1 ]; then
      LS_POP=$((LS_POP+1))
      if [ "$(ls_store_bad "$lsblk")" -eq 1 ]; then LS_BAD="$LS_BAD$lscmd ${lsverb:-?}; "; fi
    fi
    if [ "$(ls_glob_decl "$lsblk")" -eq 1 ]; then
      LS_GPOP=$((LS_GPOP+1))
      if [ "$(ls_glob_bad "$lsblk")" -eq 1 ]; then LS_GBAD="$LS_GBAD$lscmd ${lsverb:-?}; "; fi
    fi
    if [ "$(ls_entry_decl "$lsblk")" -eq 1 ]; then
      LS_EPOP=$((LS_EPOP+1))
      if [ "$(ls_entry_bad "$lsblk")" -eq 1 ]; then LS_EBAD="$LS_EBAD$lscmd ${lsverb:-?}; "; fi
    fi
  done <<LSEOF
$lsregions
LSEOF
done

LS_S1="$(ls_store_bad '**Reads:** `<store-root>/people/` — the store listing. Takes no `Bash(ls:*)` use.')"
LS_S2="$(ls_store_bad '**Reads:** `<store-root>/people/` — the store listing, for the stubs.')"
LS_S3="$(ls_glob_bad '**Reads:** `trips/*/travelers/*.md` — the frontmatter of every file.')"
LS_N1="$(ls_store_bad '**Reads:** `<store-root>/people/` — the store listing, taken with `Bash(ls:*)` as `ls -1 "<store-root>/people"`.')"
LS_N2="$(ls_store_decl '**Reads:** `<store-root>/people/<id>.md` — the probe. Does not enumerate the store.')"
LS_N3="$(ls_glob_bad '**Reads:** `trips/<t>/travelers/*.md` — every file `ls -1 "<data-root>/trips/<t>/travelers"` names.')"
LS_S4="$(ls_entry_bad '**Reads:** `trips/<slug>/travelers/*.md`, the entry names alone, no file opened.')"
LS_N4="$(ls_entry_bad '**Reads:** `trips/<slug>/travelers/*.md`, the entry names alone, taken as `ls -1 "<data-root>/trips/<slug>/travelers"`.')"

LS_OK=1
if [ "$LS_FILES" -eq 0 ]; then
  LS_OK=0
  FAIL "LS0: the walk read ${LS_FILES} command file(s) — the populations below would cover nothing"
elif [ -n "$LS_COVER_BAD" ]; then
  LS_OK=0
  FAIL "LS0: COVERAGE IS INCOMPLETE — $LS_COVER_BAD. Every verdict below is computed from the region extents this gate grades"
elif [ "$LS_POP" -eq 0 ]; then
  LS_OK=0
  FAIL "LS0: no verb across ${LS_FILES} command file(s) declares a store listing, so LS1 would be a statement over the empty set. Eight declare one at this group's introduction: re-derive the word this group matches"
elif [ "$LS_GPOP" -eq 0 ]; then
  LS_OK=0
  FAIL "LS0: no verb across ${LS_FILES} command file(s) reads a traveller file on every trip, so LS2 would be a statement over the empty set"
elif [ "$LS_EPOP" -eq 0 ]; then
  LS_OK=0
  FAIL "LS0: no verb across ${LS_FILES} command file(s) reads a directory's entry names, so LS3 would be a statement over the empty set"
elif [ "$LS_S1" -ne 1 ] || [ "$LS_S2" -ne 1 ] || [ "$LS_S3" -ne 1 ] || [ "$LS_S4" -ne 1 ]; then
  LS_OK=0
  FAIL "LS0: MUST FIRE — a sensitivity arm returned the wrong value (negative $LS_S1, no call $LS_S2, no directory call $LS_S3, entry names with no call $LS_S4; each expected 1)"
elif [ "$LS_N1" -ne 0 ] || [ "$LS_N2" -ne 0 ] || [ "$LS_N3" -ne 0 ] || [ "$LS_N4" -ne 0 ]; then
  LS_OK=0
  FAIL "LS0: a specificity arm fired (a named call $LS_N1, a line that enumerates nothing $LS_N2, a named directory call $LS_N3, entry names with a call $LS_N4; each expected 0)"
else
  PASS "LS0: the walk covered ${LS_FILES} command file(s) with every walked region count equal to the verb count declared, found ${LS_POP} verb(s) declaring a store listing, ${LS_GPOP} reading a traveller file on every trip and ${LS_EPOP} reading a directory's entry names, and each matcher's sensitivity and specificity arms held"
fi

if [ "$LS_OK" -eq 0 ]; then
  FAIL "LS1: VERDICT WITHHELD — LS0 did not pass, so this population is not one a verdict can stand on"
elif [ -n "$LS_BAD" ]; then
  FAIL "LS1: a verb declares a store listing and names no call that takes it, or says it takes none — ${LS_BAD}. Name the call beside the path: taken with \`Bash(ls:*)\` as \`ls -1 \"<store-root>/<store>\"\`"
else
  PASS "LS1: all ${LS_POP} verb(s) declaring a store listing name the call that takes it, and none says it takes no \`Bash(ls:*)\`"
fi
if [ "$LS_OK" -eq 0 ]; then
  FAIL "LS2: VERDICT WITHHELD — LS0 did not pass, so this population is not one a verdict can stand on"
elif [ -n "$LS_GBAD" ]; then
  FAIL "LS2: a verb reads a traveller file on every trip and names no call that lists a trip's traveller directory — ${LS_GBAD}. Those entry names are a listing too"
else
  PASS "LS2: all ${LS_GPOP} verb(s) reading a traveller file on every trip name the call that lists each trip's traveller directory"
fi
if [ "$LS_OK" -eq 0 ]; then
  FAIL "LS3: VERDICT WITHHELD — LS0 did not pass, so this population is not one a verdict can stand on"
elif [ -n "$LS_EBAD" ]; then
  FAIL "LS3: a verb reads a directory's entry names and names no listing call — ${LS_EBAD}. A read of entry names is a listing, cited or not"
else
  PASS "LS3: all ${LS_EPOP} verb(s) reading a directory's entry names name a listing call"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group NR — every verb that is not read-only says what a non-interactive run does.
#
# WHAT THIS GROUP IS FOR. Six verbs stated it and twenty-eight did not, so a reader of a verb with
# no statement could not tell whether a run nobody can answer refuses, writes without a
# confirmation, or stops at a permission denial. One rule now states it, in each command file,
# and a verb carries the rule's citation or its own statement.
#
# THE POPULATION IS FAIL-CLOSED, on the NEG record group C already reads: a verb is in it unless
# its first read declaration declares all three negatives. A verb that declares none of them is
# not assumed to write nothing, the line ADR-007 § 1 draws.
#
# WHAT THIS GROUP DOES NOT GRADE. That a session follows the rule, or recognises print mode. Whether
# a mention of a non-interactive run says the right thing is a reading, and NR1 grades presence.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group NR — every verb that is not read-only says what a non-interactive run does."

NR_HEAD='**A run nobody can answer'
NR_CITE="the standing clause's *run nobody can answer*"

# nr_carries <region-text> — 1 where the region cites the rule, states it, or carries its own statement.
nr_carries() {
  printf '%s\n' "$1" | awk -v c="$NR_CITE" -v h="$NR_HEAD" '
    index($0, c) > 0 { f = 1 }
    index($0, h) > 0 { f = 1 }
    index(tolower($0), "non-interactive") > 0 { f = 1 }
    END { print f + 0 }'
}
# nr_rule_texts <file> — one normalised line per statement of the rule at fence depth 0.
nr_rule_texts() {
  LC_ALL=C awk -v h="$NR_HEAD" '
    /^```/ { fd = !fd; next }
    fd { next }
    /^[[:space:]]*$/ { if (index(p, h) > 0) print p; p = ""; next }
    /^(- |[0-9]+\. )/ { if (index(p, h) > 0) print p; p = "" }
    { sub(/^[[:space:]]+/, ""); p = (p == "" ? $0 : p " " $0) }
    END { if (index(p, h) > 0) print p }' "$1" |
  LC_ALL=C sed -E 's/^([0-9]+\.|-) //; s/ A \*\*rule\*\*\.//'
}

NR_FILES=0; NR_POP=0; NR_RO=0; NR_BAD=""; NR_COVER_BAD=""; NR_RFILES=0; NR_RBAD=""
NR_RFORMS="$WORK/nr-rule-forms.txt"; : > "$NR_RFORMS"
for nrf in "$CDIR"/*/SKILL.md; do
  [ -e "$nrf" ] || continue
  NR_FILES=$((NR_FILES+1))
  nrbase="$(verb_id "$nrf")"; nrcmd="/$nrbase"
  nrregions="$(printf '%s\n' "$ALL" | awk -v c="$nrcmd" '$1 == "REGION" && $2 == c { print $4 "\t" $5 "\t" $3 }')"
  nrn="$(printf '%s\n' "$nrregions" | grep -c '[^[:space:]]' || true)"
  nrdecl="$(getcount "$ALL" "DECL_$nrbase")"
  if [ "$nrn" -eq 0 ] || [ "${nrdecl:-0}" -eq 0 ] || [ "$nrn" -ne "${nrdecl:-0}" ]; then
    NR_COVER_BAD="$NR_COVER_BAD$nrcmd(walked=$nrn declared=${nrdecl:-0}) "
    continue
  fi
  while IFS="$(printf '\t')" read -r nrs nre nrverb; do
    [ -n "${nrs:-}" ] || continue
    nrbits="$(printf '%s\n' "$ALL" | awk -v c="$nrcmd" -v v="$nrverb" '$1 == "NEG" && $2 == c && $3 == v && !seen { print $4; seen = 1 }')"
    if [ "${nrbits:-0}" -eq 7 ]; then NR_RO=$((NR_RO+1)); continue; fi
    NR_POP=$((NR_POP+1))
    if [ "$(nr_carries "$(awk -v s="$nrs" -v e="$nre" 'NR > s && NR <= e { print }' "$nrf")")" -eq 0 ]; then
      NR_BAD="$NR_BAD$nrcmd ${nrverb:-?}; "
    fi
  done <<NREOF
$nrregions
NREOF
  nrt="$(nr_rule_texts "$nrf")"
  nrtn="$(printf '%s\n' "$nrt" | grep -c '[^[:space:]]' || true)"
  if [ "$nrtn" -eq 1 ]; then
    NR_RFILES=$((NR_RFILES+1)); printf '%s\n' "$nrt" >> "$NR_RFORMS"
  else
    NR_RBAD="$NR_RBAD$nrcmd($nrtn) "
  fi
done
NR_RN="$(sort -u "$NR_RFORMS" | grep -c '[^[:space:]]' || true)"

NR_S1="$(nr_carries 'A plain section that asks a question and writes a file.')"
NR_S2="$(nr_carries "**Non-interactive: the standing clause's *run nobody can answer*.**")"
NR_S3="$(nr_carries '| the run is non-interactive | refuse. No flag skips the gate |')"
printf '%s\n%s\n\n%s\n' '- **Another bullet.** Text.' '- **A run nobody can answer writes only.** A **rule**. Body.' '17. **A run nobody can answer writes only.** Body.' > "$WORK/nr-ctl.md"
NR_S4="$(nr_rule_texts "$WORK/nr-ctl.md" | sort -u | grep -c '[^[:space:]]' || true)"

NR_OK=1
if [ "$NR_FILES" -eq 0 ]; then
  NR_OK=0
  FAIL "NR0: the walk read ${NR_FILES} command file(s) — the population below would cover nothing"
elif [ -n "$NR_COVER_BAD" ]; then
  NR_OK=0
  FAIL "NR0: COVERAGE IS INCOMPLETE — $NR_COVER_BAD. Every verdict below is computed from the region extents this gate grades"
elif [ "$NR_POP" -eq 0 ]; then
  NR_OK=0
  FAIL "NR0: no verb across ${NR_FILES} command file(s) is on the declared-intent side, so NR1 would be a statement over the empty set"
elif [ "$NR_RO" -eq 0 ]; then
  NR_OK=0
  FAIL "NR0: no verb declares all three negatives, so the population read every verb as writing: the NEG record is not being read"
elif [ "$NR_S1" -ne 0 ]; then
  NR_OK=0
  FAIL "NR0: the specificity arm fired — a section that says nothing about a non-interactive run read as saying it ($NR_S1, expected 0)"
elif [ "$NR_S2" -ne 1 ] || [ "$NR_S3" -ne 1 ]; then
  NR_OK=0
  FAIL "NR0: MUST FIRE — a sensitivity arm returned the wrong value (citation $NR_S2, own row $NR_S3; each expected 1)"
elif [ "$NR_S4" -ne 1 ]; then
  NR_OK=0
  FAIL "NR0: the normal form did not reduce a bullet with its label and a numbered rule to one rendering ($NR_S4, expected 1)"
else
  PASS "NR0: the walk covered ${NR_FILES} command file(s), every walked region count equal to the verb count declared: ${NR_POP} verb(s) on the declared-intent side, ${NR_RO} declaring all three negatives, and the matcher's arms held"
fi

if [ "$NR_OK" -eq 0 ]; then
  FAIL "NR1: VERDICT WITHHELD — NR0 did not pass, so this population is not one a verdict can stand on"
elif [ -n "$NR_BAD" ]; then
  FAIL "NR1: a verb that is not read-only neither cites the rule nor says what a non-interactive run does — ${NR_BAD}. Cite the standing clause in its read declaration, or state it in its refusal table"
else
  PASS "NR1: all ${NR_POP} verb(s) on the declared-intent side cite the rule or say what a non-interactive run does, in their own region. This is presence: whether a session follows it is not graded here"
fi
if [ "$NR_OK" -eq 0 ]; then
  FAIL "NR2: VERDICT WITHHELD — NR0 did not pass"
elif [ -n "$NR_RBAD" ]; then
  FAIL "NR2: a command file does not state the rule exactly once — $NR_RBAD(count of statements). Each of the ${NR_FILES} files carries one text of it, because a citation to another command's file would make this command's conduct that file's to state"
elif [ "$NR_RN" -ne 1 ]; then
  FAIL "NR2: the ${NR_RFILES} command files state the rule in $NR_RN renderings, expected 1 once its list marker and label are set aside"
else
  PASS "NR2: all ${NR_RFILES} command files state the rule once, in one rendering once its list marker and label are set aside"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group OF — a traveller's refusal to be shown on the group's page stands in each prompt that
# builds or reads a model entry, and the verb that records it says it runs the reconcile.
#
# WHAT THIS GROUP GRADES. Prompt text, never a reconcile. Three statements must stand where a
# dispatch reads them:
#   OF1  agents/00-enrichment.md § Second Role carries the refusal rule — the one paragraph that
#        names both the `group-page` key and the `[OFF-PAGE]` mark — once, inside the rules that
#        build every entry, ahead of "This role is **read-and-reconcile only**", and the key appears
#        nowhere from the three exits that change a carried entry to the end of the role. A rule
#        standing only among those exits binds a carried entry and leaves every rebuilt one unmarked.
#        The rule says which answer refuses: it carries the clause "answers `On the group's page`
#        with a value other than `show me`", read with its whitespace collapsed so a re-wrap moves
#        no verdict.
#   OF2  agents/destination-ideation.md's "Who may be named" paragraph names `[OFF-PAGE]` among the
#        entries whose leanings do not count.
#   OF3  /trip-record profile's read declaration names the reconciler it dispatches and bounds the
#        dispatch to a narrowing step 5 finds, and no longer says it dispatches no agent.
#   OF5  a traveller file with no `On the group's page` line can take a refusal: profile's step 3
#        adds a field line the file holds no line for under its section, citing standing rules 7
#        and 20; rule 7 admits that append under the `##` section Field Scope names; rule 20 gives
#        the created line the field's current label; the one Field Scope row keyed `group-page`
#        names About you, the section the design places it in; and the traveller form carries that
#        heading once. The condition "the file holds no line for" is graded with the clause, since
#        it is what keeps a file that holds the line at one line.
# OF0 is the subject: the three files read. OF4 is the control: five copies under $WORK, each
# with one defect — the rule moved among the exits, the rule deleted, the rule's polarity
# inverted to "answers `On the group's page` with `show me`", the ideation mark renamed, and
# profile's dispatch clause put back to "Dispatches no agent" — each turning its own arm red, for
# its own reason. OF6 is OF5's: five copies, each with one defect — step 3's clause made to
# add nothing, step 3's condition dropped, rule 7's append sent to the end of the file, the row's
# section changed, the form's heading renamed — each red for its own reason; and one copy that
# must not fire, step 3 re-wrapped and the row's section cell re-padded, which reads green.
#
# WHAT THIS GROUP DOES NOT ESTABLISH. That a dispatched reconciler writes the mark, that the
# projection passes it on, or that the ideation agent leaves the traveller out: firing is not
# assertable from prompt text. The projection's handling of the mark is graded by
# scripts/test-artifact-schema.sh group PJ, over fixtures. Nor that profile, run on a traveller
# file with no `On the group's page` line, ends with exactly one such line under About you, or
# that a file holding the line keeps one: no verb runs here, so OF5 grades the statements that
# outcome follows from, and the outcome itself stays ungraded until a live run of the verb.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group OF — a refusal to be shown on the group's page stands where an entry is built and read, and profile says it runs the reconcile."

OF_EN="$ROOT/agents/00-enrichment.md"
OF_ID="$ROOT/agents/destination-ideation.md"
OF_PR="$CDIR/trip-record/SKILL.md"
OF_RR='This role is **read-and-reconcile only**'
OF_EX='**Three exits change a carried entry'
OF_WHO='**Who may be named'
OF_CL="answers \`On the group's page\` with a value other than \`show me\`"
OF_DM="$ROOT/reference/data-model.md"
OF_TF="$ROOT/templates/traveler-intake.template.md"
OF_S3='3. `Edit` — only those field lines change'
OF_R7='7. **An append into a file that exists is taken with `Edit`'
OF_R20='20. **A field of a written profile is read under its current label'
OF_C3A='is added under its section'
OF_C3C='a field the file holds no line for is added under its section'
OF_C3T='(standing rules 7 and 20)'
OF_C7='for a field `reference/data-model.md` § *Field Scope* classifies and the file holds no line for, under the `##` section that classification names'
OF_C20="a line it creates takes the field's current label"
# The section the design places `group-page` in (SD-14: "ends with exactly one such line, under
# About you"). Held here because it is the outcome OF5 grades the corpus against.
OF_SD14_SEC='About you'

# of_enrich <file> -> "<rule paragraphs> <first rule line> <read-and-reconcile line> <exits line>
# <keys from the exits on> <Second Role sections> <the first rule paragraph carries OF_CL>". A
# paragraph ends at a blank line and a new one opens at a list item or a bold lead; fenced lines are
# not read. The clause is looked for with the paragraph's whitespace collapsed.
of_enrich() {
  LC_ALL=C awk -v rr="$OF_RR" -v ex="$OF_EX" -v cl="$OF_CL" '
    function close_unit(   c) {
      if (u != "" && index(u, "`group-page`") > 0 && index(u, "[OFF-PAGE]") > 0) {
        n++
        if (pos == 0) { pos = us; c = u; gsub(/[[:space:]]+/, " ", c); hc = (index(c, cl) > 0) }
      }
      u = ""; us = 0
    }
    /^```/ { fd = !fd; next }
    fd { next }
    /^## / { if (ins) close_unit(); ins = (index($0, "## Second Role") == 1); if (ins) secs++; next }
    !ins { next }
    { if (rrl == 0 && index($0, rr) == 1) rrl = NR
      if (exl == 0 && index($0, ex) == 1) exl = NR
      if (exl > 0 && index($0, "group-page") > 0) kx++ }
    /^[[:space:]]*$/ { close_unit(); next }
    /^- / || /^\*\*/ { close_unit() }
    { if (us == 0) us = NR; u = u " " $0 }
    END { if (ins) close_unit(); printf "%d %d %d %d %d %d %d\n", n, pos, rrl, exl, kx, secs, hc }' "$1"
}
# of_enrich_why <of_enrich record> -> "ok", or the first thing wrong.
of_enrich_why() {
  local n pos rr ex kx secs hc
  read -r n pos rr ex kx secs hc <<<"$1"
  if [ "${secs:-0}" -ne 1 ]; then printf '§ Second Role found %s time(s), expected 1' "${secs:-0}"
  elif [ "${rr:-0}" -eq 0 ]; then printf 'the read-and-reconcile line is not in § Second Role'
  elif [ "${ex:-0}" -le "$rr" ]; then printf 'the three-exits paragraph (line %s) does not follow the read-and-reconcile line (line %s)' "${ex:-0}" "$rr"
  elif [ "${n:-0}" -ne 1 ]; then printf '%s paragraph(s) of § Second Role name both the group-page key and the [OFF-PAGE] mark, expected 1' "${n:-0}"
  elif [ "${pos:-0}" -ge "$rr" ]; then printf 'the refusal rule opens at line %s, after the read-and-reconcile line at %s: it stands outside the rules that build every entry' "$pos" "$rr"
  elif [ "${hc:-0}" -ne 1 ]; then printf 'the refusal rule does not carry the clause [%s]: it does not say that an answer other than show me is the refusal' "$OF_CL"
  elif [ "${kx:-0}" -ne 0 ]; then printf 'the group-page key appears %s time(s) from the three exits that change a carried entry onward' "$kx"
  else printf 'ok'
  fi
}
# of_ideation <file> -> "<Who-may-be-named paragraphs> <of them, naming [OFF-PAGE]>"
of_ideation() {
  LC_ALL=C awk -v who="$OF_WHO" '
    /^[[:space:]]*$/ { if (inp && index(p, "[OFF-PAGE]") > 0) m++; inp = 0; next }
    index($0, who) == 1 { inp = 1; c++; p = "" }
    inp { p = p " " $0 }
    END { if (inp && index(p, "[OFF-PAGE]") > 0) m++; printf "%d %d\n", c, m }' "$1"
}
of_ideation_why() {
  local c m
  read -r c m <<<"$1"
  if [ "${c:-0}" -ne 1 ]; then printf 'the "Who may be named" paragraph was found %s time(s), expected 1' "${c:-0}"
  elif [ "${m:-0}" -ne 1 ]; then printf 'the "Who may be named" paragraph does not name [OFF-PAGE] among the entries whose leanings do not count'
  else printf 'ok'
  fi
}
# of_profile <file> -> "<profile sections> <Reads paragraphs read> <names the reconciler> <bounds it
# to a narrowing> <says it dispatches no agent>", over the first **Reads:** paragraph of § profile.
of_profile() {
  LC_ALL=C awk '
    /^```/ { fd = !fd; next }
    fd { next }
    /^## / { ins = (index($0, "## profile ") == 1); if (ins) s++; inr = 0; next }
    inr && /^[[:space:]]*$/ { inr = 0 }
    ins && r == 0 && index($0, "**Reads:**") == 1 { r = 1; inr = 1 }
    inr { p = p " " $0 }
    END {
      d = (index(p, "Dispatches `agents/00-enrichment.md`") > 0)
      w = (index(p, "only where step 5 finds a narrowing") > 0)
      z = (index(p, "**Dispatches no agent.**") > 0)
      printf "%d %d %d %d %d\n", s, r, d, w, z
    }' "$1"
}
of_profile_why() {
  local s r d w z
  read -r s r d w z <<<"$1"
  if [ "${s:-0}" -ne 1 ]; then printf '## profile was found %s time(s), expected 1' "${s:-0}"
  elif [ "${r:-0}" -ne 1 ]; then printf 'the profile section carries no **Reads:** declaration'
  elif [ "${z:-0}" -ne 0 ]; then printf 'the profile read declaration still says it dispatches no agent'
  elif [ "${d:-0}" -ne 1 ]; then printf 'the profile read declaration does not name agents/00-enrichment.md as the agent it dispatches'
  elif [ "${w:-0}" -ne 1 ]; then printf 'the profile read declaration does not bound the dispatch to a narrowing step 5 finds'
  else printf 'ok'
  fi
}
# of_mut_enrich <move|drop> <src> <dst> -> the number of lines moved or dropped: the rule paragraph
# moved to just after the exits line, or deleted.
of_mut_enrich() {
  local pos
  read -r _ pos _ _ _ _ _ <<<"$(of_enrich "$2")"
  LC_ALL=C awk -v s="${pos:-0}" -v m="$1" -v ex="$OF_EX" -v dst="$3" '
    NR == FNR { if (s > 0 && NR > s && e == 0 && (/^[[:space:]]*$/ || /^- / || /^\*\*/ || /^#/)) e = NR - 1; next }
    s > 0 && e > 0 && FNR >= s && FNR <= e { buf = buf $0 "\n"; c++; next }
    { print > dst; if (m == "move" && index($0, ex) == 1) printf "%s", buf > dst }
    END { print c + 0 }' "$2" "$2"
}
# of_mut_polarity <src> <dst> -> the number of lines on which the refusal rule's clause was inverted:
# "with a value other than `show me`" made "with `show me`", so the rule names the wrong answer.
of_mut_polarity() {
  LC_ALL=C awk -v a='with a value other than `show me`' -v b='with `show me`' -v dst="$2" '
    { i = index($0, a); if (i > 0) { $0 = substr($0, 1, i - 1) b substr($0, i + length(a)); c++ }; print > dst }
    END { print c + 0 }' "$1"
}
# of_mut_ideation <src> <dst> -> the number of [OFF-PAGE] marks renamed.
of_mut_ideation() {
  LC_ALL=C awk -v dst="$2" '{ c += gsub(/\[OFF-PAGE\]/, "[OF-ZZ]"); print > dst } END { print c + 0 }' "$1"
}
# of_mut_profile <src> <dst> -> 1 where the bold dispatch clause of profile's first Reads paragraph
# was put back to "**Dispatches no agent.**", 0 otherwise.
of_mut_profile() {
  LC_ALL=C awk -v a='**Dispatches `agents/00-enrichment.md`' -v b='narrowing**' -v dst="$2" '
    /^## / { ins = (index($0, "## profile ") == 1) }
    ins && d == 0 && index($0, "**Reads:**") == 1 {
      i = index($0, a)
      if (i > 0) { t = substr($0, i); j = index(t, b); if (j > 0) { $0 = substr($0, 1, i - 1) "**Dispatches no agent.**" substr(t, j + length(b)); d = 1 } }
    }
    { print > dst }
    END { print d + 0 }' "$1"
}
# of_sd14 <trip-record file> <data-model file> <traveller form> -> "<step-3 items> <adds a missing
# line> <only where the file holds none> <cites rules 7 and 20> <rule-7 items> <its section clause>
# <rule-20 items> <its created-label clause> <group-page rows> <form headings for that row's
# section> <that section>". Step 3 is read inside § profile; each item runs to the next numbered
# line or blank line, its whitespace collapsed, so a re-wrap moves no verdict. Fenced lines are not
# read.
of_sd14() {
  LC_ALL=C awk -v s3="$OF_S3" -v r7="$OF_R7" -v r20="$OF_R20" -v c3a="$OF_C3A" -v c3c="$OF_C3C" \
    -v c3t="$OF_C3T" -v c7="$OF_C7" -v c20="$OF_C20" '
    FNR == 1 { f++; cap = 0; fd = 0; ins = 0 }
    f == 1 && /^```/ { fd = !fd; cap = 0; next }
    f == 1 && fd { next }
    f == 1 && /^## / { ins = (index($0, "## profile ") == 1); cap = 0; next }
    f == 1 && cap && (/^[[:space:]]*$/ || /^[0-9]+\. /) { cap = 0 }
    f == 1 && ins && index($0, s3) == 1 { n3++; cap = 3 }
    f == 1 && index($0, r7) == 1 { n7++; cap = 7 }
    f == 1 && index($0, r20) == 1 { n20++; cap = 20 }
    f == 1 && cap == 3 { p3 = p3 " " $0 }
    f == 1 && cap == 7 { p7 = p7 " " $0 }
    f == 1 && cap == 20 { p20 = p20 " " $0 }
    f == 2 && /^\|/ && index($0, "| `group-page` |") > 0 {
      rows++; split($0, cl, "|"); sec = cl[4]; gsub(/^[ \t]+|[ \t]+$/, "", sec)
    }
    f == 3 && sec != "" && $0 == "## " sec { hn++ }
    END {
      gsub(/[[:space:]]+/, " ", p3); gsub(/[[:space:]]+/, " ", p7); gsub(/[[:space:]]+/, " ", p20)
      printf "%d %d %d %d %d %d %d %d %d %d %s\n", n3, (index(p3, c3a) > 0), (index(p3, c3c) > 0), \
        (index(p3, c3t) > 0), n7, (index(p7, c7) > 0), n20, (index(p20, c20) > 0), rows, hn, sec
    }' "$1" "$2" "$3"
}
of_sd14_why() {
  local n3 a3 c3 t3 n7 k7 n20 k20 rows hn sec
  read -r n3 a3 c3 t3 n7 k7 n20 k20 rows hn sec <<<"$1"
  if [ "${n3:-0}" -ne 1 ]; then printf 'step 3 of the profile section, opening "%s", was found %s time(s), expected 1' "$OF_S3" "${n3:-0}"
  elif [ "${a3:-0}" -ne 1 ]; then printf 'step 3 adds no line for a field the file holds no line for'
  elif [ "${c3:-0}" -ne 1 ]; then printf 'step 3 adds a field line without the condition that the file holds no line for it, so a file that holds the line would gain a second'
  elif [ "${t3:-0}" -ne 1 ]; then printf 'step 3 does not cite standing rules 7 and 20 for the line it adds'
  elif [ "${n7:-0}" -ne 1 ]; then printf 'standing rule 7 was found %s time(s), expected 1' "${n7:-0}"
  elif [ "${k7:-0}" -ne 1 ]; then printf 'standing rule 7 admits no append, for a field the file holds no line for, under the section Field Scope names'
  elif [ "${n20:-0}" -ne 1 ]; then printf 'standing rule 20 was found %s time(s), expected 1' "${n20:-0}"
  elif [ "${k20:-0}" -ne 1 ]; then printf 'standing rule 20 does not give a line a verb creates the current label'
  elif [ "${rows:-0}" -ne 1 ]; then printf 'the Field Scope row keyed group-page was found %s time(s), expected 1' "${rows:-0}"
  elif [ "$sec" != "$OF_SD14_SEC" ]; then printf 'the Field Scope row keyed group-page places the field under "%s", not under %s' "$sec" "$OF_SD14_SEC"
  elif [ "${hn:-0}" -ne 1 ]; then printf 'the traveller form carries %s "## %s" heading(s), expected 1, so the added line has no section to go under' "${hn:-0}" "$sec"
  else printf 'ok'
  fi
}
# of_mut_sd14 <old> <new> <line marker> <src> <dst> -> 1 where the first occurrence of <old> on a
# line carrying <line marker> (any line, where the marker is empty) was replaced by <new>, 0 otherwise.
of_mut_sd14() {
  LC_ALL=C awk -v o="$1" -v n="$2" -v on="$3" -v dst="$5" '
    d == 0 && (on == "" || index($0, on) > 0) {
      i = index($0, o)
      if (i > 0) { $0 = substr($0, 1, i - 1) n substr($0, i + length(o)); d = 1 }
    }
    { print > dst }
    END { print d + 0 }' "$4"
}

OF_OK=1
if [ ! -r "$OF_EN" ]; then
  OF_OK=0; FAIL "OF0: agents/00-enrichment.md does not read — the subject is absent, so OF1 has nothing to grade"
elif [ ! -r "$OF_ID" ]; then
  OF_OK=0; FAIL "OF0: agents/destination-ideation.md does not read — the subject is absent, so OF2 has nothing to grade"
elif [ ! -r "$OF_PR" ]; then
  OF_OK=0; FAIL "OF0: skills/trip-record/SKILL.md does not read — the subject is absent, so OF3 has nothing to grade"
else
  PASS "OF0: the three subjects read — the enrichment prompt, the destination-ideation prompt and the /trip-record command file"
fi
OF1_WHY="$(of_enrich_why "$(of_enrich "$OF_EN")")"
OF2_WHY="$(of_ideation_why "$(of_ideation "$OF_ID")")"
OF3_WHY="$(of_profile_why "$(of_profile "$OF_PR")")"
if [ "$OF_OK" -eq 0 ]; then
  FAIL "OF1: VERDICT WITHHELD — OF0 did not pass"
elif [ "$OF1_WHY" != ok ]; then
  FAIL "OF1: agents/00-enrichment.md — ${OF1_WHY:-the grader printed nothing}"
else
  PASS "OF1: agents/00-enrichment.md § Second Role carries the refusal rule once, in the rules that build every entry ahead of the read-and-reconcile line, saying that an answer to On the group's page other than show me is the refusal, and the group-page key appears nowhere from the three exits onward"
fi
if [ "$OF_OK" -eq 0 ]; then
  FAIL "OF2: VERDICT WITHHELD — OF0 did not pass"
elif [ "$OF2_WHY" != ok ]; then
  FAIL "OF2: agents/destination-ideation.md — ${OF2_WHY:-the grader printed nothing}"
else
  PASS "OF2: agents/destination-ideation.md's \"Who may be named\" paragraph names [OFF-PAGE] among the entries whose leanings count for nothing"
fi
if [ "$OF_OK" -eq 0 ]; then
  FAIL "OF3: VERDICT WITHHELD — OF0 did not pass"
elif [ "$OF3_WHY" != ok ]; then
  FAIL "OF3: /trip-record profile — ${OF3_WHY:-the grader printed nothing}"
else
  PASS "OF3: /trip-record profile's read declaration names agents/00-enrichment.md as the reconciler it dispatches, only where step 5 finds a narrowing, and no longer says it dispatches no agent"
fi

OF_CM="$WORK/of-move.md"; OF_CD="$WORK/of-drop.md"; OF_CI="$WORK/of-ideation.md"; OF_CP="$WORK/of-profile.md"
OF_CV="$WORK/of-polarity.md"
OF_NM="$(of_mut_enrich move "$OF_EN" "$OF_CM")"
OF_ND="$(of_mut_enrich drop "$OF_EN" "$OF_CD")"
OF_NV="$(of_mut_polarity "$OF_EN" "$OF_CV")"
OF_NI="$(of_mut_ideation "$OF_ID" "$OF_CI")"
OF_NP="$(of_mut_profile "$OF_PR" "$OF_CP")"
OF_WM="$(of_enrich_why "$(of_enrich "$OF_CM")")"
OF_WD="$(of_enrich_why "$(of_enrich "$OF_CD")")"
OF_WV="$(of_enrich_why "$(of_enrich "$OF_CV")")"
OF_WI="$(of_ideation_why "$(of_ideation "$OF_CI")")"
OF_WP="$(of_profile_why "$(of_profile "$OF_CP")")"
OF_FM=0; case "$OF_WM" in *'outside the rules that build every entry'*) OF_FM=1 ;; esac
OF_FD=0; case "$OF_WD" in '0 paragraph(s)'*) OF_FD=1 ;; esac
OF_FV=0; case "$OF_WV" in 'the refusal rule does not carry the clause'*) OF_FV=1 ;; esac
OF_FI=0; case "$OF_WI" in *'does not name [OFF-PAGE]'*) OF_FI=1 ;; esac
OF_FP=0; case "$OF_WP" in *'still says it dispatches no agent'*) OF_FP=1 ;; esac
if [ "${OF_NM:-0}" -lt 1 ] || [ "${OF_ND:-0}" -lt 1 ]; then
  FAIL "OF4: the rule paragraph was not found to move or drop in a copy (moved ${OF_NM:-0} line(s), dropped ${OF_ND:-0}), so the controls on OF1 have nothing to grade"
elif [ "${OF_NV:-0}" -lt 1 ]; then
  FAIL "OF4: the refusal rule's clause was not inverted in a copy, so the polarity control on OF1 has nothing to grade"
elif [ "${OF_NI:-0}" -lt 1 ]; then
  FAIL "OF4: no [OFF-PAGE] mark was renamed in the ideation copy, so the control on OF2 has nothing to grade"
elif [ "${OF_NP:-0}" -ne 1 ]; then
  FAIL "OF4: profile's dispatch clause was not put back in the copy (${OF_NP:-0} edit(s), expected 1), so the control on OF3 has nothing to grade"
elif [ "$OF_FM" -ne 1 ]; then
  FAIL "OF4: MUST FIRE — with the rule moved among the exits that change a carried entry, OF1 read '${OF_WM:-nothing}', not the rule standing outside the rules that build every entry"
elif [ "$OF_FD" -ne 1 ]; then
  FAIL "OF4: MUST FIRE — with the rule deleted, OF1 read '${OF_WD:-nothing}', not 0 paragraphs"
elif [ "$OF_FV" -ne 1 ]; then
  FAIL "OF4: MUST FIRE — with the rule's polarity inverted to an answer of show me, OF1 read '${OF_WV:-nothing}', not the clause missing"
elif [ "$OF_FI" -ne 1 ]; then
  FAIL "OF4: MUST FIRE — with the ideation mark renamed, OF2 read '${OF_WI:-nothing}'"
elif [ "$OF_FP" -ne 1 ]; then
  FAIL "OF4: MUST FIRE — with profile's clause put back to 'Dispatches no agent', OF3 read '${OF_WP:-nothing}'"
else
  PASS "OF4: CONTROL — on copies, the rule moved ${OF_NM} line(s) among the exits reads as standing outside the rules that build every entry, the rule deleted reads as 0 paragraphs, the rule's polarity inverted ($OF_NV) reads as the clause missing, the ideation mark renamed ($OF_NI) reads as not named, and profile's clause put back reads as dispatching no agent: each arm fires for its own reason"
fi

if [ ! -r "$OF_DM" ] || [ ! -r "$OF_TF" ]; then
  FAIL "OF5: reference/data-model.md or templates/traveler-intake.template.md does not read — the Field Scope row and the form heading OF5 joins are absent"
elif [ "$OF_OK" -eq 0 ]; then
  FAIL "OF5: VERDICT WITHHELD — OF0 did not pass"
else
  OF5_WHY="$(of_sd14_why "$(of_sd14 "$OF_PR" "$OF_DM" "$OF_TF")")"
  if [ "$OF5_WHY" != ok ]; then
    FAIL "OF5: a traveller file with no line for the field — ${OF5_WHY:-the grader printed nothing}"
  else
    PASS "OF5: /trip-record profile adds a field line the file holds no line for under its section, only where it holds none (step 3, standing rules 7 and 20), and the one Field Scope row keyed group-page places it under About you, a heading the traveller form carries once. Text only: no verb runs, so the file a run leaves is not graded"
  fi
fi

OF_Q1="$WORK/of-sd14-s3add.md"; OF_Q2="$WORK/of-sd14-s3cond.md"; OF_Q3="$WORK/of-sd14-r7.md"
OF_Q4="$WORK/of-sd14-row.md"; OF_Q5="$WORK/of-sd14-form.md"; OF_Q6="$WORK/of-sd14-wrap.md"
OF_Q7="$WORK/of-sd14-pad.md"
OF_E1="$(of_mut_sd14 'is added under its' 'is left out of' '' "$OF_PR" "$OF_Q1")"
OF_E2="$(of_mut_sd14 'a field the file holds no line for is added under its' 'a field is added under its' '' "$OF_PR" "$OF_Q2")"
OF_E3="$(of_mut_sd14 'under the `##` section that' 'at the end of the file, as' '' "$OF_PR" "$OF_Q3")"
OF_E4="$(of_mut_sd14 '| About you |' '| Anything else |' '`group-page`' "$OF_DM" "$OF_Q4")"
OF_E5="$(of_mut_sd14 '## About you' '## About me' '' "$OF_TF" "$OF_Q5")"
OF_E6="$(of_mut_sd14 'is added under its' 'is added under\n   its' '' "$OF_PR" "$OF_Q6")"   # awk -v reads \n as a line feed
OF_E7="$(of_mut_sd14 '| About you |' '|   About you  |' '`group-page`' "$OF_DM" "$OF_Q7")"
OF_W1="$(of_sd14_why "$(of_sd14 "$OF_Q1" "$OF_DM" "$OF_TF")")"
OF_W2="$(of_sd14_why "$(of_sd14 "$OF_Q2" "$OF_DM" "$OF_TF")")"
OF_W3="$(of_sd14_why "$(of_sd14 "$OF_Q3" "$OF_DM" "$OF_TF")")"
OF_W4="$(of_sd14_why "$(of_sd14 "$OF_PR" "$OF_Q4" "$OF_TF")")"
OF_W5="$(of_sd14_why "$(of_sd14 "$OF_PR" "$OF_DM" "$OF_Q5")")"
OF_W6="$(of_sd14_why "$(of_sd14 "$OF_Q6" "$OF_Q7" "$OF_TF")")"
OF_G=0
case "$OF_W1" in 'step 3 adds no line'*) OF_G=$((OF_G + 1)) ;; esac
case "$OF_W2" in *'without the condition'*) OF_G=$((OF_G + 1)) ;; esac
case "$OF_W3" in 'standing rule 7 admits no append'*) OF_G=$((OF_G + 1)) ;; esac
case "$OF_W4" in *'under "Anything else", not under About you') OF_G=$((OF_G + 1)) ;; esac
case "$OF_W5" in 'the traveller form carries 0 '*) OF_G=$((OF_G + 1)) ;; esac
if [ "$OF_E1$OF_E2$OF_E3$OF_E4$OF_E5$OF_E6$OF_E7" != 1111111 ]; then
  FAIL "OF6: a defect was not planted in its copy (edits: $OF_E1 $OF_E2 $OF_E3 $OF_E4 $OF_E5 $OF_E6 $OF_E7, each expected 1), so OF5's controls have nothing to grade"
elif [ "$OF_G" -ne 5 ]; then
  FAIL "OF6: MUST FIRE — $OF_G of 5 defects read for their own reason: step 3 adding nothing read '${OF_W1:-nothing}'; the condition dropped read '${OF_W2:-nothing}'; rule 7 sent to the file's end read '${OF_W3:-nothing}'; the row's section changed read '${OF_W4:-nothing}'; the form's heading renamed read '${OF_W5:-nothing}'"
elif [ "$OF_W6" != ok ]; then
  FAIL "OF6: MUST NOT FIRE — step 3 re-wrapped and the row's section cell re-padded read '${OF_W6:-nothing}', not ok: the grader reads layout, not the statements"
else
  PASS "OF6: CONTROL — on copies, step 3 adding nothing, its condition dropped, rule 7's append sent to the end of the file, the row's section changed and the form's heading renamed each turn OF5 red for its own reason, and step 3 re-wrapped with the row's cell re-padded reads green"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group SV — what trip setup declares, says and writes about a saved person.
#
# The procedure is a document a session follows, so this group grades what is written, and runs
# the one command it prints. It runs no verb: that a session stops at a title line, or asks
# before it connects, only a recorded session can show.
#
#   SV0  the three subjects read
#   SV1  § Create declares the procedure file, and each record read as stopping at its title
#        line; § Resume declares neither store
#   SV2  every row of the procedure's match table is what its rule gives, worked out here
#   SV3  the question with nobody saved is unchanged, the approval names fields and choices, and
#        each limit listed in SV_LIMITS still stands in its words
#   SV4  the command the procedure prints, taken out of the file and run in bash, and in zsh where
#        that is there, makes the form with its two changes and no other, writes nowhere else in
#        the data root, changes no file that is there, makes nothing without the form or from a
#        malformed id, says `made` only of a file with its link in its frontmatter, takes a path
#        with a shell's own characters in it, and leaves files the artifact validator accepts
#   SV5  no line below a title stands within the lines the procedure reads together
#   SV6  the controls: each defect red on a copy, for its own reason
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group SV — what trip setup declares, says and writes about a saved person."

SV_CMD="$CDIR/trip-new/SKILL.md"
SV_PROC="$CDIR/trip-new/saved-people.md"
SV_FORM="$ROOT/templates/traveler-intake.template.md"
SV_PFORM="$ROOT/templates/person-intake.template.md"
SV_VAL="$ROOT/scripts/validate-artifacts.sh"

# sv_scope <command file> -> ok, or the first thing the two read declarations lack. Each is the
# region's first column-0 `**Reads:**` block, to the next blank line, with whitespace collapsed.
sv_scope() {
  LC_ALL=C awk '
    /^## / { r = ($0 ~ /^## Create/) ? "c" : (($0 ~ /^## Resume/) ? "r" : ""); on = 0; next }
    r != "" && !done[r] && index($0, "**Reads:**") == 1 { on = 1 }
    on && /^[[:space:]]*$/ { on = 0; done[r] = 1 }
    on { b[r] = b[r] " " $0 }
    END {
      gsub(/[[:space:]]+/, " ", b["c"])
      if (b["c"] == "") print "no Create read declaration"
      else if (b["r"] == "") print "no Resume read declaration"
      else if (!index(b["c"], "**only where the first listing names a record**, `skills/trip-new/saved-people.md`")) print "Create does not open the procedure only where a record is listed"
      else if (!index(b["c"], "**each from its first line to its title line and no further**")) print "Create does not stop a record read at its title line"
      else if (index(b["r"], "<store-root>")) print "Resume declares a store"
      else print "ok"
    }' "$1"
}

# sv_table <procedure file> -> "<rows> <yes> <no> <group rows> <named misses present> <first wrong row, or ->"
sv_table() {
  LC_ALL=C awk -F'|' '
    function key(s) { s = tolower(s); gsub(/[^a-z0-9]/, "", s); return s }
    function trim(s) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", s); return s }
    function first(a, b,   x, y, n, m, i, j, u) {   # the words of a are the first words of b
      n = split(a, x, /[[:space:]]+/); m = split(b, y, /[[:space:]]+/); j = 0; u = 0
      for (i = 1; i <= m; i++) if (key(y[i]) != "") y[++j] = key(y[i])
      for (i = 1; i <= n; i++) if (key(x[i]) != "") { u++; if (u > j) return 0; if (key(x[i]) != y[u]) return 0 }
      return u > 0
    }
    /^\| Typed \| Saved \| Match \|/ { t = 1; next }
    t && /^\|[-|]+$/ { next }
    t && !/^\|/ { t = 0 }
    t {
      a = trim($2); b = trim($3); w = trim($4); r++
      if (b ~ / \(group\)$/) { g++; sub(/ \(group\)$/, "", b); c = a; sub(/^[Tt]he /, "", c); m = (key(a) != "" && (key(a) == key(b) || (key(c) != "" && key(c) == key(b)))) }
      else m = (key(a) != "" && key(a) == key(b)) ? 1 : (first(a, b) ? 1 : first(b, a))
      if (w == "yes") y1++; else if (w == "no") n1++
      if (w != (m ? "yes" : "no") && bad == "") bad = trim($2) " / " trim($3)
      if (w == "no" && b == "Sam Ortiz" && (a == "Sammy" || a == "Sm" || a == "Ortiz")) nm++
    }
    END { printf "%d %d %d %d %d %s\n", r, y1, n1, g, nm, (bad == "" ? "-" : bad) }' "$1"
}
sv_table_why() {
  local r y n g m bad; read -r r y n g m bad <<< "$1"
  if [ "${r:-0}" -lt 10 ]; then echo "only ${r:-0} row(s) in the match table"
  elif [ "$bad" != "-" ]; then echo "the row $bad is not what the rule gives"
  elif [ "$y" -lt 1 ] || [ "$n" -lt 1 ] || [ "$g" -lt 2 ]; then echo "yes=$y no=$n group=$g, so one side of the rule has no row"
  elif [ "$m" -ne 3 ]; then echo "$m of the three named misses stand: a nickname, a last name, part of a word"
  else echo ok; fi
}

# sv_said <command file> <procedure file> -> ok, or the first statement missing. Quoted lines are
# read with their markers off and whitespace collapsed.
sv_said() {
  LC_ALL=C awk -v q="'" '
    FNR == 1 { k++ }
    k == 3 { if ($0 != "") lim[++nl] = $0; next }
    { l = $0; sub(/^> ?/, "", l); t[k] = t[k] " " l }
    END {
      for (i = 1; i <= 2; i++) gsub(/[[:space:]]+/, " ", t[i])
      if (!index(t[1], "*\"Who" q "s going? First names are fine. If you don" q "t know everyone yet, tell me how many there are in total.\"*")) print "the question with nobody saved has changed"
      else if (!index(t[2], "say " q "list" q " to see who.")) print "the question does not say how to see the list"
      else if (!index(t[2], "This trip will then read their passport details, needs and tastes from their record, where they have given them.")) print "the approval does not name the fields"
      else if (!index(t[2], "which one, or none of these? Say yes to connect everyone, or name anyone to leave out.")) print "the approval does not offer none of these and leaving out"
      else if (!index(t[2], "**A yes connects everyone settled.**")) print "a yes is not what connects"
      else if (nl < 1) print "no limit was read, so none was graded"
      else {
        for (i = 1; i <= nl; i++) {
          f = substr(lim[i], 1, 1); s = substr(lim[i], 3)
          if (!index(t[f], s)) { print "a limit no longer stands: " s; exit }
        }
        print "ok"
      }
    }' "$1" "$2" "$SV_LIMITS"
}

# The limits the decision record sets on setup, and those the procedure rests on, one a line: 1 for
# the command file, 2 for the procedure, then the words, no longer than the rule needs. SV3 holds
# each to its words, anywhere in its file. It reads the words and not what they mean, so a limit
# missing from this list, or a sentence added beside one to undo it, is not seen here.
SV_LIMITS="$WORK/sv-limits"
cat > "$SV_LIMITS" <<'SVLIM'
1 reads `skills/trip-new/saved-people.md` whole and follows it
1 That is never reported as nobody saved
1 **List neither `people/` nor `groups/` until this gate has answered,** not even in the same step
1 `skills/trip-new/saved-people.md`, runs no file of code.
2 A resumed trip opens neither store.
2 **Setup shows the names of people and groups, and nothing else a record holds.**
2 It never chooses between two people, and never connects anybody without a yes.
2 **Who is who is settled by record id**, never by comparing two shown names.
2 One record is one traveller at most.
2 it is **never opened whole**
2 | line 1, alone | it is the opening `---`: read line 2, alone | it is the title.
2 | line 2, alone | it is the record's `artifact:` line: read lines 3 to 10 together.
2 | past line 10, the frontmatter still open | one line at a time, to the closing `---` | at the first line that is neither
2 | after the closing `---` | one line at a time, where the title was not among the lines already read | at the first line with text: that is the title line |
2 A blank line is none, and neither is one that starts with `-`, `#`, `>` or a space.
2 the record stopped there.** Read no more of it, and take no name from the lines already read
2 A name still in brackets is no name yet, and that record is not listed.
2 **A record with a `merged-into:` line is not listed**, and its title line is not read.
2 name it by its id, and repeat nothing that was read from it.
2 to the end of the bullets under `## Members`. Each bullet is one id. Read that person's title line as above.
2 follow it one step, to the record it names. A member whose record is gone, could not be read or leads to a second `merged-into:` could not be followed.
2 **A title line is read only once the person has given a name or asked to see who is saved.**
2 say beside the question that the saved groups could not be looked at.
2 **When they ask for the list,** show every saved person and every saved group by name, numbered, and nothing beside a name. Keep any names given in the same reply.
2 a number alone is a pick, never a count of the party. Then put the question again without its last sentence
2 **Once the trip's files are written, the roster stands:**
2 Where a pick could be more than one traveller, ask which they are.
2 For a group, name `/trip-record group-expand <group-id>`
2 For a person not on the trip, name `/trip-record group <name>`.
2 - the two keys are equal; or
2 are the saved name's first words.
2 but only where no person and no group is saved under the whole typed name.
2 A typed name matches a **group** only when the two keys are equal, as typed or with a leading *the* dropped from what was typed.
2 **Nothing else is a match**: no nickname, no misspelling, no last name alone, no part of a word and no likeness.
2 **A match is always shown by its full saved name**
2 **The trip carries the name the person gave**
2 Connecting somebody changes none of them.
2 `skills/trip-new/questions.md` has the rule for two travellers with one name.
2 Is everyone coming, and is the Sam you named Sam Ortiz?
2 **Word its yes-or-no questions so that one *yes* answers them all,**
2 A bare *no* does not say what is wrong, and a bare name answers no yes-or-no question: put the message again, once, and ask what is meant.
2 A reply that answers or changes one thing leaves the rest as the message put it, and setup says so.
2 | a name that matches a person and a group, or more than one group | which is meant, with each group's members named |
2 **What it says about who somebody is, or is not, stays settled,**
2 **No answer to this message is a yes to connect anybody.**
2 setup stops at this message and makes no trip.**
2 so it comes once the trip's files are written, **and last in its message, after the intake hand-off.**
2 To connect them I copy the blank trip form once for each of them, and this session may ask you to allow it.
2 They stand in the first message that asks about a connection
2 Never say who has given which, and never show a value.
2 **Several matches:** name every one in full, numbered from 1, ask which, and offer *none of these*.
2 Read a number against these alone. Where two names have choices, or the list was shown since, ask what it means.
2 Is that the same person? If not, say 'somebody else'.
2 settle that before any other choice is put, the trip's names first:
2 The other is not connected to that record.
2 **A name with no a-z letter or digit** is not connected. Say that it needs a filename.
2 Never say that a close name is saved. Where the person then says who somebody on the trip is, offer to connect them the same way.
2 and a no connects nobody
2 like *just Sam* or *yes, Sam*, is the yes for them and leaves out the rest. A yes that also answers a choice, like *yes, Priya Nair* or *yes, 1*, settles that choice and connects everyone.
2 Where a yes leaves a choice open, connect the rest and ask about it once more.
2 is the yes for that one and for nobody else.**
2 A bare name that answers no such question is somebody to leave out
2 **Any other reply is no yes,**
2 setup stops at this offer.**
2 **Number them in filename order**
2 **Setup opens neither past its title line, even when asked to.**
2 A number is never read against the longer list of everyone saved, and where that list was shown since, ask what it means.
2 read both title lines again, and nothing else. Offer each by the name it now has, its number unchanged.
2 The id is that of the record whose title line was used
2 each yes gets its own,** naming only the people that yes approved.
2 **Write each path from the root of the disk, its `..` kept, and escape nothing.**
2 **`set -o noclobber` stays first.**
2 **Somebody is connected once `made` and their filename come back, and not before.**
2 **Try no other way.**
2 a failed copy may have left one: give its path, and say that a file there must be moved away first.
2 **No file of the trip names the group**, and setup writes nothing in either store.
2 **Undo nothing that was made.**
2 Where somebody was connected, `/trip-record unlink <name>`, which undoes it
2 **Setup itself opens no earlier trip and suggests nothing from one.**
SVLIM

# sv_title <file ...> -> "<files> <files whose title line stands> <first file with text below its
# title within line 10, or ->". Line 10 is the last line the procedure reads without looking.
sv_title() {
  LC_ALL=C awk '
    FNR == 1 { f++; fence = 0; title = 0; if ($0 == "---") { fence = 1; next } }
    fence == 1 { if ($0 == "---") fence = 2; next }
    /^[[:space:]]*$/ { next }
    !title { title = FNR; if ($0 ~ /^# /) ok++; next }
    FNR <= 10 && bad == "" { bad = FILENAME }
    END { printf "%d %d %s\n", f, ok, (bad == "" ? "-" : bad) }' "$@"
}

# sv_cmd <procedure file> <engine root> <data root> — the one fenced command of § What is written,
# as printed, with its placeholders filled. The people in it are the ones the file prints.
sv_cmd() {
  LC_ALL=C e="$2" d="$3" awk '
    function fill(l, p, v,   i, o) {
      o = ""
      while ((i = index(l, p)) > 0) { o = o substr(l, 1, i - 1) v; l = substr(l, i + length(p)) }
      return o l
    }
    /^## / { on = ($0 == "## What is written") }
    on && $0 == "```bash" { c = 1; next }
    c && $0 == "```" { exit }
    c { print fill(fill(fill($0, "<engine-root>", ENVIRON["e"]), "<data-root>", ENVIRON["d"]), "<slug>", "lisbon-2027") }' "$1"
}

# sv_people <command> <list> — the command with <list> in place of the people it names.
sv_people() {
  LC_ALL=C l="$2" awk '/^[^ ]+\.md psn-/ { if (!d++) print ENVIRON["l"]; next } { print }' <<< "$1"
}

# sv_run <bash|zsh> <command> -> what it prints, on one line. It runs in a shell of its own that
# reads no start-up file, so its noclobber never reaches this one, and under a common session's
# locale, where bash 3.2 reads the range a-f as taking most capitals too.
sv_run() {
  if [ "$1" = zsh ]; then LC_ALL=en_US.UTF-8 zsh -f -c "$2" 2>/dev/null | tr '\n' '|'
  else LC_ALL=en_US.UTF-8 bash -c "$2" 2>/dev/null | tr '\n' '|'; fi
}

# sv_state <data root> — everything in it but the files of the trip's travellers folder: a sum for
# each file, a path for the rest.
sv_state() {
  ( cd "$1" && find . -path './trips/lisbon-2027/travelers/*' -prune -o -type f -exec cksum {} + -o -print ) | LC_ALL=C sort
}

# sv_made <procedure file> <work folder> <bash|zsh> -> ok, or the first thing the printed command
# gets wrong in that shell. The data root is <work folder>/data, and its files stay behind.
sv_made() {
  local t="$2/data/trips/lisbon-2027/travelers"
  local odd="$2"'/a $(echo b) `echo c` "d" '"'e'"' \f $HOME' c o p f was both='made sam.md|made theo-lund.md|'
  mkdir -p "$t" "$2/data/people" "$2/data/groups" "$odd/templates" "$odd/trips/lisbon-2027/travelers"
  for f in crlf bare; do mkdir -p "$2/$f/templates" "$2/$f/trips/lisbon-2027/travelers"; done
  printf 'made-up record\n' | tee "$2/data/people/psn-0a11.md" "$2/data/people/psn-0e55.md" "$2/data/groups/grp-0b22.md" > /dev/null
  cp "$SV_FORM" "$odd/templates/"
  LC_ALL=C awk '{ printf "%s\r\n", $0 }' "$SV_FORM" > "$2/crlf/templates/traveler-intake.template.md"
  LC_ALL=C awk 'c > 1 { print } $0 == "---" { c++ } END { print "---\n\n---" }' "$SV_FORM" > "$2/bare/templates/traveler-intake.template.md"
  c="$(sv_cmd "$1" "$ROOT" "$2/data")"; was="$(sv_state "$2/data")"
  if [ -z "$c" ]; then echo "the procedure prints no command"; return 0; fi
  o="$(sv_run "$3" "$(sv_cmd "$1" "$2/no-engine" "$2/data")")" || true
  if [ -n "$o$(ls -A "$t")" ]; then echo "with no form to copy, a file was made"; return 0; fi
  o="$(sv_run "$3" "$(sv_people "$c" "$(printf '%s\n' 'none.md' 'name.md psn-SamO' 'short.md psn-0a1' 'long.md psn-0a111' 'capital.md psn-0A11' 'group.md grp-0a11')")")" || true
  o="$o$(ls -A "$t" | tr '\n' '|')"
  if [ -n "$o" ]; then echo "an id that is not psn- and four of 0-9a-f made a file: $o"; return 0; fi
  o="$(sv_run "$3" "$(sv_cmd "$1" "$2/crlf" "$2/crlf")")" || true
  if [ -n "$o" ]; then echo "it said made of a file with no link in it: $o"; return 0; fi
  o="$(sv_run "$3" "$(sv_cmd "$1" "$2/bare" "$2/bare")")" || true
  if [ -n "$o" ]; then echo "it said made of a file with no frontmatter to hold the link: $o"; return 0; fi
  o="$(sv_run "$3" "$c")" || true
  if [ "$o" != "$both" ]; then echo "the command does not say that it made both files: ${o:-nothing}"; return 0; fi
  for p in sam:psn-0a11 theo-lund:psn-0e55; do
    f="$t/${p%%:*}.md"
    o="$(diff "$SV_FORM" "$f" | grep '^[<>]' | tr '\n' '|')" || true
    if [ "$o" != "< trip: <trip-slug>|> trip: lisbon-2027|> person: ${p#*:}|" ]; then echo "a file differs from the form by other than the slug and the link: ${o:-nothing}"; return 0; fi
    if [ "$(awk '$0 == "---" && ++n == 2 { print b; exit } { b = $0 }' "$f")" != "person: ${p#*:}" ]; then echo "the link is not the last line of the frontmatter"; return 0; fi
  done
  o="$(ls -A "$t" | tr '\n' '|')"
  if [ "$o" != 'sam.md|theo-lund.md|' ]; then echo "the travellers folder holds more than the two files: $o"; return 0; fi
  if [ "$(sv_state "$2/data")" != "$was" ]; then echo "the command wrote outside the trip's travellers folder"; return 0; fi
  o="$(sv_run "$3" "$(sv_cmd "$1" "$odd" "$odd")")" || true
  if [ "$o" != "$both" ] || ! cmp -s "$odd/trips/lisbon-2027/travelers/sam.md" "$t/sam.md"; then echo "it does not work under a path that holds a shell's own characters: ${o:-nothing}"; return 0; fi
  printf 'A line added by hand.\n' >> "$t/sam.md"
  cp "$t/sam.md" "$2/sam.was"
  o="$(sv_run "$3" "$c")" || true
  if [ -n "$o" ] || ! cmp -s "$t/sam.md" "$2/sam.was"; then echo "a second run changed a file that was there"; return 0; fi
  echo ok
}

# sv_mut <file> <old> <new> <copy> — copies the file with the first <old> replaced, and prints the edits made.
sv_mut() {
  LC_ALL=C o="$2" n="$3" awk -v dst="$4" '
    BEGIN { o = ENVIRON["o"]; n = ENVIRON["n"] }
    !d { i = index($0, o); if (i > 0) { $0 = substr($0, 1, i - 1) n substr($0, i + length(o)); d = 1 } }
    { print > dst }
    END { print d + 0 }' "$1"
}

SV_OK=1
if [ ! -r "$SV_CMD" ]; then
  SV_OK=0; FAIL "SV0: skills/trip-new/SKILL.md does not read — there is no declaration to grade"
elif [ ! -r "$SV_PROC" ]; then
  SV_OK=0; FAIL "SV0: skills/trip-new/saved-people.md does not read — there is no procedure to grade"
elif [ ! -r "$SV_FORM" ]; then
  SV_OK=0; FAIL "SV0: templates/traveler-intake.template.md does not read — there is no form to connect"
else
  PASS "SV0: the three subjects read — the command file, its saved-people procedure and the traveller form"
fi

SV1_WHY="$(sv_scope "$SV_CMD")"
SV2_GOT="$(sv_table "$SV_PROC")"; SV2_WHY="$(sv_table_why "$SV2_GOT")"
SV3_WHY="$(sv_said "$SV_CMD" "$SV_PROC")"
if [ "$SV_OK" -eq 0 ]; then
  FAIL "SV1: VERDICT WITHHELD — SV0 did not pass"
elif [ "$SV1_WHY" != ok ]; then
  FAIL "SV1: skills/trip-new/SKILL.md — ${SV1_WHY:-the grader printed nothing}"
else
  PASS "SV1: § Create opens the saved-people procedure only where its listing names a record and stops each record at its title line, and § Resume declares neither store. A declaration, not a measured read"
fi
if [ "$SV_OK" -eq 0 ]; then
  FAIL "SV2: VERDICT WITHHELD — SV0 did not pass"
elif [ "$SV2_WHY" != ok ]; then
  FAIL "SV2: skills/trip-new/saved-people.md — ${SV2_WHY:-the grader printed nothing}"
else
  PASS "SV2: every row of the match table is what the rule gives when it is worked out here (rows, yes, no, group rows, named misses: ${SV2_GOT% -})"
fi
if [ "$SV_OK" -eq 0 ]; then
  FAIL "SV3: VERDICT WITHHELD — SV0 did not pass"
elif [ "$SV3_WHY" != ok ]; then
  FAIL "SV3: ${SV3_WHY:-the grader printed nothing} (the words are held exactly: where only the wording changed, change it here too)"
else
  PASS "SV3: with nobody saved the question is word for word the one it was, and with somebody saved it names the list; the approval names passport details, needs and tastes, offers none of these and leaving out, and a yes is what connects; and each limit on this group's own list stands in its words (listed: $(grep -c . "$SV_LIMITS")). A limit left off the list, or undone by a sentence beside it, is not seen here"
fi

SV_SHELLS="bash"; SV_ZSH="zsh is not on this machine, so none of this is shown for it"
if command -v zsh > /dev/null 2>&1; then SV_SHELLS="bash zsh"; SV_ZSH="The same runs in zsh end the same way"; fi
SV_D="$WORK/sv-bash/data"; SV_B="$WORK/sv-bad"
mkdir -p "$SV_B/trips/lisbon-2027/travelers"
SV4_WHY=""; SV4_RC=9; SV4_OUT=""; SV4_BE=0; SV4_BRC=9; SV4_BOUT=""; SV4_SAYS=0
if [ "$SV_OK" -eq 1 ]; then
  for svs in $SV_SHELLS; do
    SV4_WHY="$(sv_made "$SV_PROC" "$WORK/sv-$svs" "$svs")"
    if [ "$SV4_WHY" != ok ]; then SV4_WHY="run in $svs: ${SV4_WHY:-the grader printed nothing}"; break; fi
  done
  SV4_RC=0; SV4_OUT="$("$SV_VAL" --root "$ROOT" --data-root "$SV_D" --scope dir trips/lisbon-2027 2>&1)" || SV4_RC=$?
  if [ -r "$SV_D/trips/lisbon-2027/travelers/sam.md" ]; then
    SV4_BE="$(sv_mut "$SV_D/trips/lisbon-2027/travelers/sam.md" 'person: psn-0a11' 'person: psn-SamO' "$SV_B/trips/lisbon-2027/travelers/sam.md")"
  fi
  SV4_BRC=0; SV4_BOUT="$("$SV_VAL" --root "$ROOT" --data-root "$SV_B" --scope dir trips/lisbon-2027 2>&1)" || SV4_BRC=$?
  SV4_SAYS="$(grep -c -e '^- `<trip-slug>` in the frontmatter becomes ' -e '^- `person: psn-<token>` is added as the last line of the frontmatter' "$SV_PROC")" || true
fi
SV4_TWO=0; case "$SV4_OUT" in *'validated=2'*) SV4_TWO=1 ;; esac
SV4_A4=0; case "$SV4_BOUT" in *'FINDING A4 '*' field person '*) SV4_A4=1 ;; esac
if [ "$SV_OK" -eq 0 ]; then
  FAIL "SV4: VERDICT WITHHELD — SV0 did not pass"
elif [ "${SV4_SAYS:-0}" -ne 2 ]; then
  FAIL "SV4: the procedure states ${SV4_SAYS:-0} of the two changes it makes to the form, so its command is not held to what it says"
elif [ "$SV4_WHY" != ok ]; then
  FAIL "SV4: the command skills/trip-new/saved-people.md prints, ${SV4_WHY:-which the grader never ran}"
elif [ "$SV4_RC" -ne 0 ]; then
  FAIL "SV4: the validator refused a connected file (rc $SV4_RC): $SV4_OUT"
elif [ "$SV4_TWO" -ne 1 ]; then
  FAIL "SV4: the validator did not grade both connected files, so its silence says nothing: $SV4_OUT"
elif [ "$SV4_BE" != 1 ] || [ "$SV4_BRC" -eq 0 ]; then
  FAIL "SV4: MUST FIRE — a file linked to a name in place of an id was accepted, or was never made (edits $SV4_BE)"
elif [ "$SV4_A4" -ne 1 ]; then
  FAIL "SV4: MUST FIRE — the file linked to a name was refused, but not for its person field: $SV4_BOUT"
else
  PASS "SV4: the command the procedure prints, run as printed in bash, makes the traveller form with its slug filled in and a person line last in its frontmatter and no other change; writes nothing else in the data root, neither store included; changes no file that is there; makes nothing without the form or from an id that is not psn- and four of 0-9a-f; does not say made of a file with no link in its frontmatter; and takes a path that holds a shell's own characters. $SV_ZSH. Both files are validated and accepted, and a copy linked to a name is refused for that field"
fi

SV_RECS=( "$SV_PFORM" )
for svf in "$ROOT"/examples/*/people/psn-*.md "$ROOT"/examples/*/groups/grp-*.md; do
  [ -r "$svf" ] && SV_RECS+=( "$svf" )
done
read -r SV5_N SV5_T SV5_BAD <<< "$(sv_title "${SV_RECS[@]}")"
if [ "${SV5_N:-0}" -lt 3 ]; then
  FAIL "SV5: ${SV5_N:-0} record(s) read — the person form, a person record and a group record were expected at least"
elif [ "$SV5_N" -ne "$SV5_T" ]; then
  FAIL "SV5: $((SV5_N - SV5_T)) of $SV5_N record(s) have no title line first after the frontmatter"
elif [ "$SV5_BAD" != "-" ]; then
  FAIL "SV5: ${SV5_BAD#"$ROOT"/} holds text below its title within its first ten lines, which setup reads together"
else
  PASS "SV5: in the person form and every tracked person and group record ($SV5_N), the title is the first text after the frontmatter and nothing below it stands within the first ten lines"
fi

# sv_ctl <edits made> <what the arm's grader said> <what it must say> — counts one control.
SV_CN=0; SV_CG=0; SV_CBAD=""
sv_ctl() {
  SV_CN=$((SV_CN + 1))
  if [ "$1" != 1 ]; then SV_CBAD="$SV_CBAD · control $SV_CN was not planted in its copy (edits: ${1:-none})"
  elif [ "$2" != "$3" ]; then SV_CBAD="$SV_CBAD · control $SV_CN read '${2:-nothing}'"
  else SV_CG=$((SV_CG + 1)); fi
}
# sv_ctl_said <old> <new> <reason> and sv_ctl_made <old> <new> <reason> [shell] — plant one defect
# in a copy of the procedure, and grade the copy by its words or by running its command.
sv_ctl_said() {
  local m="$WORK/sv-c$SV_CN.md" e; e="$(sv_mut "$SV_PROC" "$1" "$2" "$m")"
  sv_ctl "$e" "$(sv_said "$SV_CMD" "$m")" "$3"
}
sv_ctl_made() {
  local m="$WORK/sv-c$SV_CN.md" d="$WORK/sv-d$SV_CN" e; e="$(sv_mut "$SV_PROC" "$1" "$2" "$m")"
  sv_ctl "$e" "$(sv_made "$m" "$d" "${4:-bash}")" "$3"
}
SV_CWANT=17; SV_CZSH="and a command only bash can run was not tried, because zsh is not on this machine"
if [ "$SV_OK" -eq 1 ]; then
  SV_E="$(sv_mut "$SV_CMD" 'line to its title line and no further**' 'line to its last**' "$WORK/sv-m1.md")"
  sv_ctl "$SV_E" "$(sv_scope "$WORK/sv-m1.md")" 'Create does not stop a record read at its title line'
  SV_E="$(sv_mut "$SV_PROC" '| Sammy | Sam Ortiz | no |' '| Sammy | Sam Ortiz | yes |' "$WORK/sv-m2.md")"
  sv_ctl "$SV_E" "$(sv_table_why "$(sv_table "$WORK/sv-m2.md")")" 'the row Sammy / Sam Ortiz is not what the rule gives'
  SV_E="$(sv_mut "$SV_PROC" '| Ortiz | Sam Ortiz | no |' '| Dana | Sam Ortiz | no |' "$WORK/sv-m3.md")"
  sv_ctl "$SV_E" "$(sv_table_why "$(sv_table "$WORK/sv-m3.md")")" '2 of the three named misses stand: a nickname, a last name, part of a word'
  SV_E="$(sv_mut "$SV_CMD" 'First names are fine. If' 'If' "$WORK/sv-m4.md")"
  sv_ctl "$SV_E" "$(sv_said "$WORK/sv-m4.md" "$SV_PROC")" 'the question with nobody saved has changed'
  SV_E="$(sv_mut "$SV_PFORM" '---' '# Sam' "$WORK/sv-m5.md")"
  sv_ctl "$SV_E" "$(sv_title "$WORK/sv-m5.md")" "1 1 $WORK/sv-m5.md"
  sv_ctl_said 'then read their passport details, needs and tastes from their record' 'then read their record' \
    'the approval does not name the fields'
  sv_ctl_said 'and a no connects nobody' 'and a no connects the rest' \
    'a limit no longer stands: and a no connects nobody'
  sv_ctl_said 'One record is one traveller at most.' 'One record may be several travellers.' \
    'a limit no longer stands: One record is one traveller at most.'
  sv_ctl_said ', no last name alone, no part' ', no part' \
    'a limit no longer stands: **Nothing else is a match**: no nickname, no misspelling, no last name alone, no part of a word and no likeness.'
  sv_ctl_made 'set -o noclobber' ':' 'a second run changed a file that was there'
  sv_ctl_made '($0 = "person: " id "\n" $0)' '1' 'the command does not say that it made both files: nothing'
  sv_ctl_made 'test -s "$form" && ' '' 'with no form to copy, a file was made'
  sv_ctl_made 'psn-[0-9a-f][0-9a-f][0-9a-f][0-9a-f])' 'psn-????)' \
    'an id that is not psn- and four of 0-9a-f made a file: made name.md|made capital.md|capital.md|name.md|'
  sv_ctl_made ' && grep -q "^person: $id\$" "$to/$file"' '' \
    'it said made of a file with no link in it: made sam.md|made theo-lund.md|'
  sv_ctl_made '(n += NR == 1 || n) == 2' '++n == 2' \
    'it said made of a file with no frontmatter to hold the link: made sam.md|made theo-lund.md|'
  sv_ctl_made 'echo "made $file"' 'echo "made $file" && echo "on <slug>" >> "$to/../../../people/$id.md"' \
    "the command wrote outside the trip's travellers folder"
  sv_ctl_made "<<'EOF'" '<<EOF' "it does not work under a path that holds a shell's own characters: nothing"
  if [ "$SV_SHELLS" != bash ]; then
    SV_CWANT=18; SV_CZSH="and a command only bash can run turns the zsh run red"
    sv_ctl_made 'while read -r file id; do' 'while read -ra w; do file=${w[0]} id=${w[1]}' \
      'the command does not say that it made both files: nothing' zsh
  fi
fi
if [ "$SV_OK" -eq 0 ]; then
  FAIL "SV6: VERDICT WITHHELD — SV0 did not pass"
elif [ "$SV_CN" -ne "$SV_CWANT" ]; then
  FAIL "SV6: $SV_CN controls ran where $SV_CWANT are written, so some arm has none"
elif [ "$SV_CG" -ne "$SV_CN" ]; then
  FAIL "SV6: MUST FIRE — $SV_CG of $SV_CN defects read for their own reason$SV_CBAD"
else
  PASS "SV6: CONTROL — on copies, a record read to its last line, a nickname marked as a match, the last-name row taken out, the changed question and a record with text under a first-line title; the approval without its fields, a no that connects somebody, one record for several travellers and a last name let in as a match; and the command without its noclobber line, its person line, its look for the form, its id pattern, its look for the link or its count of the header lines from line 1, with a line written to a store, and with its paths left open to the shell, each turn their own arm red for its own reason ($SV_CG of $SV_CN); $SV_CZSH"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group NT — a new trip starts from what somebody said, and nothing lands in another trip.
#
# Setup and the verbs are documents a session follows, so this group grades what is written, runs
# the one command § *What was said before a first plan* prints, and walks the commands the planner
# hands over against a made-up home. It starts no session: that a session writes where the text
# sends it, and asks nothing off the list, only a recorded session can show.
#
#   NT0  the subjects read
#   NT1  the sentence that says nothing has to be said again stands, word for word, in each place
#   NT2  setup's log line and /trip's look for it agree, the look finds that line and no other, and
#        plan, replan and reorder each declare it
#   NT3  a fact with no place of its own has a way in, and it is the same in each place that says so
#   NT4  every line setup may fill in is on a form, and a form filled in that way is read and valid
#   NT5  every question setup's files put is on the closed list and is not one that can wait, and
#        each row of the list is whole. It knows a question by its question mark: an order to ask
#        that has none, like "Ask for the budget too.", is a limit of this group
#   NT6  the commands handed over for a new trip reach that trip, beside one other and beside two,
#        and every file of every other trip is what it was
#   NT7  the controls: each defect red on a copy, for its own reason
#   NT8  the sentences that settle what is saved and on whose yes, where a thing goes, what may be
#        asked, what takes what was not kept and which trip is meant
#        stand; the last message's parts keep their order; and no command in the message that says
#        what can wait holds a value
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group NT — a new trip starts from what somebody said, and nothing lands in another trip."

NT_FRONT="$ROOT/SKILL.md"; NT_READ="$ROOT/README.md"; NT_TRIP="$CDIR/trip/SKILL.md"; NT_CMD="$CDIR/trip-new/SKILL.md"
NT_SAID="$CDIR/trip-new/what-was-said.md"; NT_SAVED="$CDIR/trip-new/saved-people.md"; NT_LIST="$CDIR/trip-new/questions.md"
NT_RULE="$ROOT/$CONTRACT_REL"; NT_FORM="$ROOT/templates/traveler-intake.template.md"; NT_PFORM="$ROOT/templates/person-intake.template.md"
# The record by its name and not by its number, which an earlier merge can move.
NT_ADR=""; for ntf in "$ROOT"/reference/adr/ADR-*-what-was-said-before-a-trip-exists.md; do [ -r "$ntf" ] && NT_ADR="$ntf"; done
NT_REC="$CDIR/trip-record/SKILL.md"; NT_AGENT="$ROOT/agents/destination-ideation.md"
NT_SAME="You don't have to say it again: setup shows what you have already said, and saves what it can when you say yes."
NT_NEED=7

# nt_flat <file> — the file as one line, its quote marks and its wrapping taken away.
nt_flat() {
  LC_ALL=C awk '{ l = $0; sub(/^> ?/, "", l); t = t " " l } END { gsub(/[[:space:]]+/, " ", t); print t }' "$1"
}
# nt_lacks <words> <file>... -> ok, or the files that do not hold the words
nt_lacks() {
  local w="$1" f bad=""; shift
  for f in "$@"; do case "$(nt_flat "$f")" in *"$w"*) ;; *) bad="$bad ${f##*/}" ;; esac; done
  echo "${bad:-ok}"
}

# nt_open <rule file> — the words the log line opens with. nt_grep <verb file> — the command that
# looks for it. nt_says <verb file> — the verbs whose read declaration opens with that look.
nt_open() { LC_ALL=C awk -F'`' '/^\| `\*\*Said before the trip / { print $2; exit }' "$1"; }
nt_grep() { LC_ALL=C awk '/^## / { on = ($0 == "## What was said before a first plan") } on && match($0, /`grep [^`]*`/) { print substr($0, RSTART + 1, RLENGTH - 2); exit }' "$1"; }
nt_says() { LC_ALL=C awk '/^## / { s = $2 } index($0, "**Reads:** first, what § *What was said before a first plan* reads") == 1 { printf "%s ", s }' "$1"; }
# nt_look <verb file> <rule file> <scratch dir> -> ok, or the first thing wrong. The command is
# taken out of the verb file and run as printed, over five made-up logs.
nt_look() {
  local open cmd d="$3" t got rc secs
  open="$(nt_open "$2")"
  [ -n "$open" ] || { echo "the rule file gives the log line no opening words"; return; }
  cmd="$(nt_grep "$1")"
  [ -n "$cmd" ] || { echo "the verb file prints no command that looks for the line"; return; }
  cmd="${cmd//<data-root>/$d}"
  for t in with without quoted none; do mkdir -p "$d/trips/$t"; done
  printf '# Log\n\n## Setup\n%s "12 to 16 June 2027"; "about 3,000 for all of us"\n' "$open" > "$d/trips/with/trip-log.md"
  printf '# Log\n\n## Setup\nMade the trip.\n' > "$d/trips/without/trip-log.md"
  printf '# Log\n\n## Setup\n- Sam asked what %s means\n' "$open" > "$d/trips/quoted/trip-log.md"
  for t in with without quoted none; do
    rc=0; got="$(bash -c "${cmd//<slug>/$t}" 2>/dev/null)" || rc=$?
    case "$t:$rc:$got" in
      with:0:"$open "*|without:1:|quoted:1:|none:2:) ;;
      *) echo "on a log '$t' the look ends with $rc and gives '${got:-nothing}'"; return ;;
    esac
  done
  secs="$(nt_says "$1")"
  [ "$secs" = "plan replan reorder " ] || { echo "the verbs that declare the look are: ${secs:-none}"; return; }
  echo ok
}

# nt_names <rule file> — each line name in the table of what setup may fill in, one to a line.
nt_names() {
  LC_ALL=C awk -F'|' '
    /^\| What they said \| The line \|/ { t = 1; next }
    t && !/^\|/ { t = 0 }
    t { c = $3; while (match(c, /`[^`]+`/)) { print substr(c, RSTART + 1, RLENGTH - 2); c = substr(c, RSTART + RLENGTH) } }' "$1"
}
# nt_lines <rule file> <trip form> <person form> -> "<names read> <first name on neither form, or ok>"
nt_lines() {
  local n=0 name bad=""
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    n=$((n+1))
    grep -qF "**$name:**" "$2" "$3" || { [ -n "$bad" ] || bad="$name"; }
  done <<< "$(nt_names "$1")"
  echo "$n ${bad:-ok}"
}

# nt_form <trip form> <out> — the blank form as setup fills it in for one made-up speaker: the
# slug in the frontmatter, the name, one line that is on the form, one added under its heading,
# and one added with the heading the form lacks.
nt_form() {
  LC_ALL=C awk '
    /^trip: / && !s { print "trip: beach-2027"; s = 1; next }
    /^# / && !n { sub(/\[Name\]/, "Ash"); n = 1 }
    index($0, "**Trip length:**") && !l { sub(/\*\*Trip length:\*\*.*/, "**Trip length:** a week"); l = 1 }
    /^## Dates & availability/ { print "- **Would love:** somewhere warm\n" }
    /^# END OF PROFILE/ { print "## Budget appetite\n\n- **Comfort range:** not too expensive\n" }
    { print }' "$1" > "$2"
}

# nt_marks <file>... — every run of words that ends at a question mark, one to a line.
nt_marks() {
  local f
  for f in "$@"; do nt_flat "$f"; done | LC_ALL=C awk '{
    while ((i = index($0, "?")) > 0) {
      q = substr($0, 1, i); $0 = substr($0, i + 1)
      while (match(q, /^[^.!:|*"`#]*[.!:|*"`#]/)) q = substr(q, RLENGTH + 1)
      sub(/^.*— /, "", q); sub(/^[[:space:]]+/, "", q); print q
    } }'
}
# nt_now <list file> — the list without its part on what can wait: what setup may put at once.
nt_now() { LC_ALL=C awk '/^## / { off = ($0 == "## What can wait, and until when") } !off' "$1"; }
# nt_asks <list file> <setup file>... -> "<questions read> <first thing wrong, or ok>": a question
# that is not one setup may put at once, or a file that gives none, which then was not read. A
# question is the words that end at a question mark, back to the mark before them. Four are not
# put to anybody, and are named here exactly: a heading, two that say what a listing is for, and
# the label of a line on the form.
nt_asks() {
  local list="$1" l n=0 m f q bad=""; shift
  l="$(nt_flat <(nt_now "$list"))"
  for f in "$@"; do
    m=0
    while IFS= read -r q; do
      [ -n "$q" ] || continue
      case "$q" in 'does it already exist?'|'does this name collide?'|'which trip did you mean?'|'Special occasion?') continue ;; esac
      m=$((m+1))
      case "$l" in *"$q"*) ;; *) [ -n "$bad" ] || bad="$q" ;; esac
    done <<< "$(nt_marks "$f")"
    n=$((n+m))
    if [ "$m" -eq 0 ] && [ -z "$bad" ]; then bad="${f##*/} gives no question"; fi
  done
  echo "$n ${bad:-ok}"
}
# nt_rows <list file> -> ok, or the first row that is not whole, or the first limit that is gone
nt_rows() {
  LC_ALL=C awk -F'|' -v want="$NT_NEED" '
    function trim(s) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", s); return s }
    { all = all " " $0 }
    /^\| Setup asks \| Only where \| Which start \| The step that uses the answer \| Where it is kept \|$/ { t = 1; next }
    t && /^\|[-|]+$/ { next }
    t && !/^\|/ { t = 0 }
    t {
      r++; w = trim($2); if (NF != 7) bad = bad ? bad : w
      for (i = 2; i <= 6; i++) if (trim($i) == "") bad = bad ? bad : w
      m = trim($4); gsub(/`(IDEATION|DISCOVERY|ENRICHMENT)`/, "", m); if (m != "any" && m !~ /^[, ]*$/) bad = bad ? bad : w
    }
    END {
      if (bad) print "a row is not whole: " bad
      else if (r != want) print r + 0 " rows, where " want " are written"
      else if (!index(all, "**Setup asks nothing that is not on this list.**")) print "the list no longer says that it is closed"
      else if (!index(all, "**That is at most two questions, and three where the last row applies.**")) print "the limit no longer stands"
      else if (!index(all, "Setup writes no *none*, no *unknown* and no dash on it")) print "a question nobody answers may be written as answered"
      else print "ok"
    }' "$1"
}

# nt_spans <text> — each command in code marks in it, one to a line.
nt_spans() { LC_ALL=C awk '{ while (match($0, /`\/trip[^`]*`/)) { print substr($0, RSTART + 1, RLENGTH - 2); $0 = substr($0, RSTART + RLENGTH) } }' <<< "$1"; }
# nt_row <charter> — the command cell of each row whose examples hold "Where should we go?"
nt_row() { LC_ALL=C awk -F'|' '/^\|/ && index($5, "\"Where should we go?\"") { print $6 }' "$1"; }
# nt_places <charter> <command file> <rule file> — the three places that hand over the next move.
nt_places() {
  LC_ALL=C awk '/^## / { on = ($0 == "## The starting mode") } on' "$2"
  LC_ALL=C awk '/^## / { on = ($0 == "## What setup says at the end") } on' "$3"
  grep '^7\. In IDEATION' "$1"
}
# nt_reach <home> <command> -> the trip the contract's G2 gives it, or: none, ask, stop
nt_reach() {
  local home="$1" cmd="$2" s="" d n=0 one=""
  case "$cmd" in *' --trip '*) s="${cmd##* --trip }"; s="${s%% *}" ;; esac
  if [ -n "$s" ]; then if [ -d "$home/trips/$s" ]; then echo "$s"; else echo stop; fi; return; fi
  for d in "$home"/trips/*/; do [ -d "$d" ] && { n=$((n+1)); d="${d%/}"; one="${d##*/}"; }; done
  if [ "$n" -eq 0 ]; then echo none; elif [ "$n" -eq 1 ]; then echo "$one"; else echo ask; fi
}
# nt_state <home> <slug> — every file of the home but that trip's, each with its checksum.
nt_state() { ( cd "$1" && find . -type f ! -path "./trips/$2/*" -exec cksum {} + ) | LC_ALL=C sort -k3; }
nt_home() {   # nt_home <dir> <other trip>... — a made-up home
  local h="$1" s; shift
  mkdir -p "$h/people"; printf 'made up\n' > "$h/people/psn-0a11.md"
  for s in "$@"; do
    mkdir -p "$h/trips/$s/outputs" "$h/trips/$s/travelers"
    printf -- '---\ntrip: %s\n---\n' "$s" | tee "$h/trips/$s/trip-context.md" "$h/trips/$s/trip-log.md" "$h/trips/$s/travelers/sam.md" > "$h/trips/$s/outputs/destination-shortlist.md"
  done
  printf 'canary\n' > "$h/trips/README.md"
}
nt_rank() { mkdir -p "$1/trips/$2/outputs"; printf -- '---\ntrip: %s\n---\na new list\n' "$2" > "$1/trips/$2/outputs/destination-shortlist.md"; }

# nt_walk <charter> <command file> <rule file> <contract> <scratch dir> -> ok, or the first step that
# goes wrong. Somebody asks where to go, types what they are handed, sets a trip up, and types
# each ranking command its files then hand them. Each is taken from the text as it stands, and a
# stand-in list is written where G2 sends it.
nt_walk() {
  local ch="$1" cmd="$2" said="$3" rule="$4" h before new=beach-2027 w row got="" c hand offer n k=0
  w="$(nt_flat "$rule")"
  for c in '**`1`** → that trip resolves' '**ask which**' '**exactly one member matches, case-folded** → that member resolves without asking'; do
    case "$w" in *"$c"*) ;; *) echo "the contract no longer says: $c"; return ;; esac
  done
  row="$(nt_row "$ch")"
  [ -n "$row" ] || { echo "no row of the charter answers \"Where should we go?\""; return; }
  hand="$(nt_places "$ch" "$cmd" "$said")"
  # Where a way to a new trip is offered beside it, the person takes that one.
  offer=""; case "$row" in *'`/trip-new`'*) ;; *) offer="$(nt_spans "$row")" ;; esac
  for n in 1 2; do
    h="$5/$n"
    if [ "$n" -eq 1 ]; then nt_home "$h" lisbon-2027; else nt_home "$h" lisbon-2027 oslo-2027; fi
    before="$(nt_state "$h" "$new")"
    while IFS= read -r c; do
      case "$c" in '/trip ideas'*) got="$(nt_reach "$h" "$c")"; [ -d "$h/trips/$got" ] && nt_rank "$h" "$got" ;; esac
    done <<< "$offer"
    [ "$(nt_state "$h" "$new")" = "$before" ] || { echo "beside $n other, the first question is handed $row, and the list lands in $got"; return; }
    mkdir -p "$h/trips/$new"
    while IFS= read -r c; do
      case "$c" in
        '/trip-record destination '*|'/trip-record mode '*)
          case "$c" in *' --trip <slug>') continue ;; *) echo "setup hands over $c, which names no trip"; return ;; esac ;;
        '/trip ideas'*) ;;
        *) continue ;;
      esac
      k=$((k+1)); c="${c//<slug>/$new}"; got="$(nt_reach "$h" "$c")"
      [ "$got" = "$new" ] || { echo "beside $n other, setup hands over $c, which does not reach the new trip: $got"; return; }
      nt_rank "$h" "$got"
    done <<< "$(nt_spans "$hand")"
    [ "$k" -eq $((4 * n)) ] || { echo "$k commands were handed over, where three places hand four"; return; }
    [ "$(nt_state "$h" "$new")" = "$before" ] || { echo "beside $n other, a file of another trip changed"; return; }
    grep -qx "trip: $new" "$h/trips/$new/outputs/destination-shortlist.md" || { echo "the new trip has no list of its own"; return; }
  done
  echo ok
}

# nt_kept — the sentences that settle what setup saves, asks and hands over, one a line, with the
# file each stands in before the `=`. Losing one changes what happens, and no arm above reads it.
nt_kept() {
  cat <<'NTKEPT'
said=| **Nowhere.** Not the trip's log, and not under another step |
said=would love, and how far to go, said as a wish: *within three hours* | `Would love` * |
said=to stay away from, and a limit on how far to go, said with a *no* or a *not* | `Rather skip` * |
said=**A place the trip is named after that is not settled, or a kind of place where nothing else they said names one, is on the list,**
said=**The next move, as the last line of all:**
said=Until you send it, they are only in the trip's log.
said=**Nothing that was said is saved without a yes.**
said=So is a limit on what one of them can spend: *I can't go over 500*.
said=| whole days they cannot go, or are on the trip and not free: *I'll be working on the Friday*. Hours of a day, like *I have calls until 11 each morning*, are a firm fact: step 4, and not step 3 | `Blackout` |
said=An amount for everyone, or for each, also where it is said as a limit.
said=A plain yes keeps nothing of it.
said=What they would like to spend, as in *cheap* or *not too expensive*, is no limit.
said=**No other line setup writes repeats a need, or anything on the list that the reply struck out or did not agree to:** not the reason for the mode, and not the month in the title.
said=Where the reply takes away or adds what the mode rests on, set the mode again from what stands.
said=Only the interview `skills/trip-new/questions.md` names takes one, and only from the person it belongs to: give no other line for it.
said=The form has three: a fourth goes to the log |
said=- **Never cut a word that changes the meaning:** a *not*, an *if*, an *or*, a *maybe*, a limit.
said=*No more than three hours' drive* becomes `Rather skip: more than three hours' drive`,
said=**Never turn a wish into a skip by adding a word:**
said=- **A booking that tells of a need is noted without the words about the need:**
said=say there that it can take a place off the ranked list for everybody.**
said=Only a reply that names it, by number or in its words, adds it.
said=- **A yes saves the list as it was shown,** but for what is offered under **Only if you ask for it**.
said=**A reply that names the ones to save is the yes for them,** and leaves out the rest.
said=Where that brings no yes, make the trip, save nothing that was on the list, and say so.
said=- **A no to the list is an answer:** save nothing on it, and do not ask again.
said=The same holds where the list was shown and nobody can answer any more: nothing is saved, no trip is made, and that command is the last line.
said=Quotation marks and semicolons inside what was said are left out, here and in the line to send.
said=| every firm fact, and nothing else.
said=**and that name gives a file name**. Otherwise it writes none, and what they said yes to goes on the second of the log's lines.
said=at the path in the speaker's `Traveler file` cell, where no file is there yet.
said=Where the line holds an amount, add: *"The budget guides what the plan picks. Nothing checks that the plan stays under it."*
said=so nothing will plan around it yet."* Then the line that takes it, from `skills/trip-new/questions.md`
said=| a limit on what one person can spend | the same, with the line that section has for a limit |
said=**Where something is booked and no place is settled, neither fits.** Say so, and give both ways: tell me the place, or send the last line, `/trip-record mode IDEATION --trip <slug>`, and then `/trip ideas --trip <slug>`.
said=Where what was saved names kinds of place only, say just above the last line: *"The list ranks the places people name, and adds none of its own."*
list=**It asks for none of it, and waits for none of it.**
list=**What somebody needs never goes in this line, or in a note:**
list=**Two travellers on one trip cannot carry one name,**
list=Two left with one name both count in the total, and neither gets a row.
list=it gives no file name: for anybody named, it asks what the trip should call them in letters from a to z, like *Li*.
list=or a name gives no file name, whoever is saved;
list=| the budget, kept under `## Budget Posture` |
list=A month or a length said early does not count as the dates
list=and I'll give you the line that saves it. Nothing plans around it until you send that line
list=| the speaker's | `/trip-record travelers --trip <slug> "Ash: I'm allergic to nuts"` |
list=If Sam will fill in a form: `/trip-record travelers --trip <slug> "Sam: uses a wheelchair"`. If not, or if you don't know yet: `/trip-record person Sam --trip <slug> "uses a wheelchair"`,
list=`/trip-record travelers --trip <slug> "Ash: can't go over 500"`.
list=Say as well that the planner works to the limit, and that nothing adds up that person's costs against it yet |
list=| a place is settled, something is booked, and something else says that the booking, or the place, may change. Where it is not asked, the first rule that matches in `skills/trip-new/SKILL.md` § *The starting mode* stands:
list=Where a place is settled, something booked may still change and the start was not asked, setup's last message says which start it took and what may still change, and gives `/trip-record mode DISCOVERY --trip <slug>` for planning with nothing fixed
list=one message asks both, and where it takes an answer to settle the place, the start is not asked after it.
list=- **The name stands in front, with a colon.**
list=Where setup does not know the speaker's name, it asks for that first,
list=I'll give you the line that connects it to this trip, because this trip reads it only then."*
list=Give the interview for it only where they say that it holds for every trip.
list=- **Never `/trip-record fact` for a need or a limit,** and nothing of either in `trip-log.md` or `trip-context.md`.
cmd=`skills/trip-new/what-was-said.md` and `skills/trip-new/questions.md`, whole
cmd=and `/trip-new` with another name for a new trip.
cmd=`/trip-record profile <name>` for a wish said here, `fact` for a fact, `travelers` for a need,
cmd=exactly six things filled: `trip:`, the title line,
cmd=`questions.md` holds every question setup may ask, and when.
cmd=1. Where `questions.md` asks, ask once, naming both modes **and what each one means**:
cmd=then **`/trip-record mode DISCOVERY --trip <slug>`** (`ENRICHMENT` if travel or a stay is booked).
trip=Start no agent and write nothing until they answer.
trip=Where it holds an amount, add: *"The budget guides what the plan picks. Nothing checks that the plan stays under it."*
trip=`outputs/destination-shortlist.md` alone.
trip=give the command again with `--trip <slug>` in it
trip=It opens with the trip's name, and with `/trip-new` for a new one.
charter=`/trip-new` is for a trip not set up yet, `ideas` for one that is.
charter=then **`/trip-record mode DISCOVERY --trip <slug>`** (`ENRICHMENT` if travel/hotel booked).
rec=name **`/trip-record mode ENRICHMENT --trip <slug>`** where travel or a place to stay is booked, and otherwise **`/trip-record mode DISCOVERY --trip <slug>`**,
rec=Where nothing said settles it, give both lines, each with its case, and choose neither.
rec=Where an amount for the same thing stands there already, replace it as **Write shapes** below has it for a value that becomes a different one, with the old one shown first; an amount for each is not the same thing as one for everybody, and both stand.
rec=Not named either while the mode is `IDEATION` and no place is recorded, because `/trip ideas` refuses a trip in `ENRICHMENT`; § `destination` names it once a place is picked
agent=Write `outputs/destination-shortlist.md`, tagged `[DERIVED]`
agent=Write it in the folder of the trip you were started for, and in no other.
agent=switch to **DISCOVERY** mode, or to **ENRICHMENT** mode where travel or a place to stay is booked
adr=or a limit on what one person can spend (`ADR-066` § 3);
adr=Setup says so and gives the line that takes it for this trip:
adr=and a limit said with a *no* or a *not* goes on `Rather skip`.
adr=How long goes on `Trip length`, in the same form.
NTKEPT
}
# nt_dest <command file> — the sections on a chosen place and on a fact, the two parts of that file
# held here.
nt_dest() { LC_ALL=C awk '/^## / { on = index($0, "## destination ") == 1 || index($0, "## fact ") == 1 } on' "$1"; }
# nt_keep <rule file> <list file> <command file> <verb file> <charter> <record> <the two sections>
# <agent that ranks places> -> ok, or each sentence gone
nt_keep() {
  local said list cmd trip charter adr rec agent k w in bad=""
  said="$(nt_flat "$1")"; list="$(nt_flat "$2")"; cmd="$(nt_flat "$3")"; trip="$(nt_flat "$4")"; charter="$(nt_flat "$5")"; adr="$(nt_flat "$6")"; rec="$(nt_flat "$7")"; agent="$(nt_flat "$8")"
  while IFS='=' read -r k w; do
    case "$k" in said) in="$said" ;; list) in="$list" ;; cmd) in="$cmd" ;; trip) in="$trip" ;; charter) in="$charter" ;; adr) in="$adr" ;; rec) in="$rec" ;; agent) in="$agent" ;; *) in="" ;; esac
    case "$in" in *"$w"*) ;; *) bad="$bad · $w" ;; esac
  done <<< "$(nt_kept)"
  echo "${bad:-ok}"
}
# nt_order <rule file> — how each part of setup's last message opens, in the order they stand.
nt_order() { LC_ALL=C awk '/^## / { on = ($0 == "## What setup says at the end") } on && match($0, /^[0-9]+\. \*\*[A-Za-z ]+/) { s = substr($0, 1, RLENGTH); gsub(/\*/, "", s); printf "%s; ", s }' "$1"; }
NT_ORDER='1. What was saved and where; 2. The firm facts; 3. Each thing not kept; 4. The forms; 5. What can wait; 6. The next move; '
# nt_shown <list file> -> ok, or the first command in its message that holds a value: words in
# quotation marks, or a number. A person can copy it out and send it, and nobody said it. The message
# shows no command today, so what proves that it was read is its own first words.
nt_shown() {
  LC_ALL=C awk '
    /^> \*\*What can wait\.\*\* / { n++ }
    /^> / { l = $0; while (match(l, /`\/trip[^`]*`/)) { c = substr(l, RSTART + 1, RLENGTH - 2); l = substr(l, RSTART + RLENGTH); if (bad == "" && c ~ /["0-9]/) bad = c } }
    END { print (n != 1 ? "the message was not read" : (bad == "" ? "ok" : bad)) }' "$1"
}

NT_OK=1
for ntf in "$NT_FRONT" "$NT_READ" "$NT_TRIP" "$NT_CMD" "$NT_SAID" "$NT_SAVED" "$NT_LIST" "$NT_RULE" "$NT_FORM" "$NT_PFORM" "$MD" "$NT_REC" "$NT_AGENT" "${NT_ADR:-the record}"; do
  [ -r "$ntf" ] || { NT_OK=0; FAIL "NT0: $ntf does not read, so nothing below is graded"; break; }
done
[ "$NT_OK" -eq 1 ] && PASS "NT0: the subjects read — the charter, the front door, the contract, the three command files, setup's three files, the agent that ranks places, the record, both forms and the readme"
mkdir -p "$WORK/nt"

NT1_WHY="$(nt_lacks "$NT_SAME" "$NT_FRONT" "$NT_READ" "$NT_RULE" "$NT_SAID" "$NT_ADR")"
if [ "$NT_OK" -eq 0 ]; then FAIL "NT1: VERDICT WITHHELD — NT0 did not pass"
elif [ "$NT1_WHY" != ok ]; then FAIL "NT1: the sentence is not in:$NT1_WHY"
else PASS "NT1: the front door, the readme, the contract, setup's rule file and the record say in one wording that nothing has to be said again"
fi

NT2_WHY="$(nt_look "$NT_TRIP" "$NT_SAID" "$WORK/nt/look")"
if [ "$NT_OK" -eq 0 ]; then FAIL "NT2: VERDICT WITHHELD — NT0 did not pass"
elif [ "$NT2_WHY" != ok ]; then FAIL "NT2: ${NT2_WHY:-the grader printed nothing}"
else PASS "NT2: the command /trip prints, run as printed over four made-up trips, finds the line setup writes, and nothing where the log lacks it, quotes its words in another line, or is not there; plan, replan and reorder each declare the look"
fi

# In the list the words stand in the rule for the line setup fills in. Its example is no command.
NT3_WHY="$(nt_lacks 'note for all agents' "$NT_TRIP" "$NT_SAID" "$NT_LIST" "$NT_ADR")"
NT3_TWO="$(nt_lacks '`## Notes for All Agents`' "$NT_TRIP")$(nt_lacks '## Notes for All Agents' "$ROOT/templates/trip-context.template.md")"
if [ "$NT_OK" -eq 0 ]; then FAIL "NT3: VERDICT WITHHELD — NT0 did not pass"
elif [ "$NT3_WHY" != ok ]; then FAIL "NT3: no way in for a fact with no place of its own, in:$NT3_WHY"
elif [ "$NT3_TWO" != okok ]; then FAIL "NT3: the block the note goes to is not one the look reads, or not on the trip's template: $NT3_TWO"
else PASS "NT3: a fact with no place of its own goes in as a note for all agents, in the stop, in setup's last message, in the list and in the record, and that block is one the look reads"
fi

read -r NT4_N NT4_WHY <<< "$(nt_lines "$NT_SAID" "$NT_FORM" "$NT_PFORM")"
NT4_H="$WORK/nt/form"; mkdir -p "$NT4_H/trips/beach-2027/travelers" "$WORK/nt/blank/trips/beach-2027/travelers"
NT4_OUT=""; NT4_RC=9; NT4_VAL=""; NT4_BLANK=""
if [ "$NT_OK" -eq 1 ]; then
  printf 'canary\n' | tee "$NT4_H/trips/README.md" > "$WORK/nt/blank/trips/README.md"
  nt_form "$NT_FORM" "$NT4_H/trips/beach-2027/travelers/ash.md"
  cp "$NT_FORM" "$WORK/nt/blank/trips/beach-2027/travelers/ash.md"
  NT4_OUT="$("$ROOT/scripts/place-traveler-answers.sh" --data-root "$NT4_H" --trip beach-2027 2>&1)"
  NT4_BLANK="$("$ROOT/scripts/place-traveler-answers.sh" --data-root "$WORK/nt/blank" --trip beach-2027 2>&1)"
  NT4_RC=0; NT4_VAL="$("$ROOT/scripts/validate-artifacts.sh" --root "$ROOT" --data-root "$NT4_H" --scope dir trips/beach-2027 2>&1)" || NT4_RC=$?
fi
NT4_GOT="$(grep -c -e '^- \*\*Would love:\*\* somewhere warm$' -e '^- \*\*Trip length:\*\* a week$' -e '^- \*\*Comfort range:\*\* not too expensive$' -e '^Nothing was held back' <<< "$NT4_OUT")"
NT4_NOT="$(grep -c -e '^- \*\*Would love:' -e '^- \*\*Trip length:' -e '^- \*\*Comfort range:' <<< "$NT4_BLANK")"
if [ "$NT_OK" -eq 0 ]; then FAIL "NT4: VERDICT WITHHELD — NT0 did not pass"
elif [ "${NT4_N:-0}" -lt 10 ]; then FAIL "NT4: ${NT4_N:-0} line(s) read out of the rule file's table, so the match says nothing"
elif [ "$NT4_WHY" != ok ]; then FAIL "NT4: the rule file fills in '$NT4_WHY', and neither form has that line"
elif [ "$NT4_GOT" -ne 4 ] || [ "$NT4_NOT" -ne 0 ]; then FAIL "NT4: a form filled in as the rule file says hands on $NT4_GOT of its three answers and the report that nothing was held back, and the blank form $NT4_NOT"
elif [ "$NT4_RC" -ne 0 ] || [ "${NT4_VAL#*validated=1}" = "$NT4_VAL" ]; then FAIL "NT4: the validator refuses that form, or never read it (rc $NT4_RC): $NT4_VAL"
else PASS "NT4: each of the $NT4_N lines the rule file fills in is on a form; a form filled in that way hands on its answers with nothing held back, the blank one hands on none, and the artifact validator accepts it"
fi

read -r NT5_N NT5_WHY <<< "$(nt_asks "$NT_LIST" "$NT_CMD" "$NT_SAVED" "$NT_SAID")"
NT5_ROWS="$(nt_rows "$NT_LIST")"
if [ "$NT_OK" -eq 0 ]; then FAIL "NT5: VERDICT WITHHELD — NT0 did not pass"
elif [ "${NT5_N:-0}" -lt "$NT_NEED" ]; then FAIL "NT5: ${NT5_N:-0} question(s) read out of setup's files, so the match says nothing"
elif [ "$NT5_WHY" != ok ]; then FAIL "NT5: setup's files and the list of what it may put at once do not agree: $NT5_WHY"
elif [ "$NT5_ROWS" != ok ]; then FAIL "NT5: ${NT5_ROWS:-the grader printed nothing}"
else PASS "NT5: every question setup's three files put ($NT5_N read, some in each) is on the closed list, outside its part on what can wait; each of its $NT_NEED rows says where it is asked, in which start, what uses it and where it is kept; and the limit and the rule for an unanswered one stand"
fi

NT6_WHY="$(nt_walk "$MD" "$NT_CMD" "$NT_SAID" "$NT_RULE" "$WORK/nt/walk")"
if [ "$NT_OK" -eq 0 ]; then FAIL "NT6: VERDICT WITHHELD — NT0 did not pass"
elif [ "$NT6_WHY" != ok ]; then FAIL "NT6: ${NT6_WHY:-the grader printed nothing}"
else PASS "NT6: beside one other trip and beside two, the commands handed to somebody who asks where to go reach the trip they set up, or carry its name, its list names that trip, and every other file of the home is byte for byte what it was"
fi

mkdir -p "$WORK/nt"; [ "$NT_OK" -eq 1 ] && nt_dest "$NT_REC" > "$WORK/nt/dest.md"
NT8_WHY="$(nt_keep "$NT_SAID" "$NT_LIST" "$NT_CMD" "$NT_TRIP" "$MD" "$NT_ADR" "$WORK/nt/dest.md" "$NT_AGENT")"; NT8_ORDER="$(nt_order "$NT_SAID")"; NT8_SHOWN="$(nt_shown "$NT_LIST")"
NT8_N="$(nt_kept | grep -c '=')"
if [ "$NT_OK" -eq 0 ]; then FAIL "NT8: VERDICT WITHHELD — NT0 did not pass"
elif [ "$NT8_WHY" != ok ]; then FAIL "NT8: gone from its file:${NT8_WHY:- the grader printed nothing} (the words are held exactly: where only the wording changed, change it here too)"
elif [ "$NT8_ORDER" != "$NT_ORDER" ]; then FAIL "NT8: setup's last message goes: ${NT8_ORDER:-in no order that reads}"
elif [ "$NT8_SHOWN" != ok ]; then FAIL "NT8: the message that says what can wait shows a command with a value nobody gave: ${NT8_SHOWN:-the grader printed nothing}"
else PASS "NT8: the $NT8_N sentences that settle what is saved and on whose yes, where a thing goes, what may be asked, what takes what was not kept, which trip is meant and how a trip with something booked goes on stand in their files; setup's last message keeps its six parts in order; and no command in the message on what can wait holds a value"
fi

# nt_ctl <edits made> <what the grader said> <what it must say> — counts one control.
NT_CN=0; NT_CG=0; NT_CBAD=""; NT_CWANT=$((24 + NT8_N))
nt_ctl() {
  NT_CN=$((NT_CN + 1))
  if [ "$1" != 1 ]; then NT_CBAD="$NT_CBAD · control $NT_CN was not planted in its copy (edits: ${1:-none})"
  elif [ "$2" != "$3" ]; then NT_CBAD="$NT_CBAD · control $NT_CN read '${2:-nothing}'"
  else NT_CG=$((NT_CG + 1)); fi
}
if [ "$NT_OK" -eq 1 ]; then
  ntm="$WORK/nt/m"; mkdir -p "$ntm"
  e="$(sv_mut "$NT_READ" "You don't have to say it again" 'No need to say it again' "$ntm/1.md")"
  nt_ctl "$e" "$(nt_lacks "$NT_SAME" "$NT_FRONT" "$ntm/1.md")" ' 1.md'
  e="$(sv_mut "$NT_SAID" '| `**Said before the trip was made:**`' '| `**Said before the trip was set up:**`' "$ntm/2.md")"
  nt_ctl "$e" "$(nt_look "$NT_TRIP" "$ntm/2.md" "$ntm/l2")" "on a log 'with' the look ends with 1 and gives 'nothing'"
  e="$(sv_mut "$NT_TRIP" "grep -m1 '^" "grep -m1 '" "$ntm/3.md")"
  nt_ctl "$e" "$(nt_look "$ntm/3.md" "$NT_SAID" "$ntm/l3")" "on a log 'quoted' the look ends with 0 and gives '- Sam asked what **Said before the trip was made:** means'"
  e="$(sv_mut "$NT_TRIP" '**Reads:** first, what § *What was said before a first plan* reads, and beyond that, ' '**Reads:** ' "$ntm/4.md")"
  nt_ctl "$e" "$(nt_look "$ntm/4.md" "$NT_SAID" "$ntm/l4")" 'the verbs that declare the look are: replan reorder '
  e="$(sv_mut "$NT_TRIP" 'note for all agents: ' '' "$ntm/5.md")"
  nt_ctl "$e" "$(nt_lacks 'note for all agents' "$ntm/5.md")" ' 5.md'
  e="$(sv_mut "$NT_SAID" '| `Trip vibe` |' '| `Trip mood` |' "$ntm/6.md")"
  nt_ctl "$e" "$(nt_lines "$ntm/6.md" "$NT_FORM" "$NT_PFORM")" "$NT4_N Trip mood"
  # A question setup never had, and a row of the list taken out.
  e="$(sv_mut "$NT_SAID" '**Where nobody can answer, setup stops' '*"What is your budget?"* **Where nobody can answer, setup stops' "$ntm/7.md")"
  nt_ctl "$e" "$(nt_asks "$NT_LIST" "$NT_CMD" "$NT_SAVED" "$ntm/7.md")" "$((NT5_N + 1)) What is your budget?"
  e="$(sv_mut "$NT_LIST" '*"Which name is yours?"*' 'The name' "$ntm/8.md")"
  nt_ctl "$e" "$(nt_asks "$ntm/8.md" "$NT_CMD" "$NT_SAVED" "$NT_SAID")" "$NT5_N Which name is yours?"
  # One that can wait, asked at once; and a file with nothing in it.
  e="$(sv_mut "$NT_SAID" '*"Which name is yours?"* before' '*"What can you spend, all together?"* before' "$ntm/17.md")"
  nt_ctl "$e" "$(nt_asks "$NT_LIST" "$NT_CMD" "$NT_SAVED" "$ntm/17.md")" "$NT5_N What can you spend, all together?"
  : > "$ntm/18.md"; NT_LESS="$(nt_asks "$NT_LIST" "$NT_CMD" "$ntm/18.md" "$NT_SAID")"
  nt_ctl 1 "${NT_LESS#* }" '18.md gives no question'
  e="$(sv_mut "$NT_LIST" '| `IDEATION`, `DISCOVERY` |' '| |' "$ntm/9.md")"
  nt_ctl "$e" "$(nt_rows "$ntm/9.md")" 'a row is not whole: **Whether the place is settled.** *"Is Lisbon settled, or still one of the options?"*'
  e="$(sv_mut "$NT_LIST" '| *"Which name is yours?"* |' '*"Which name is yours?"* |' "$ntm/10.md")"
  nt_ctl "$e" "$(nt_rows "$ntm/10.md")" "$((NT_NEED - 2)) rows, where $NT_NEED are written"
  e="$(sv_mut "$NT_LIST" 'at most two questions, and three' 'at most four questions, and five' "$ntm/11.md")"
  nt_ctl "$e" "$(nt_rows "$ntm/11.md")" 'the limit no longer stands'
  e="$(sv_mut "$NT_LIST" 'no *none*, ' '' "$ntm/12.md")"
  nt_ctl "$e" "$(nt_rows "$ntm/12.md")" 'a question nobody answers may be written as answered'
  # The row the charter carried before this group: one command, and no way to a new trip.
  e="$(sv_mut "$MD" 'AMBIGUOUS: `/trip-new` · `/trip ideas`' '`/trip ideas`' "$ntm/13.md")"
  nt_ctl "$e" "$(nt_walk "$ntm/13.md" "$NT_CMD" "$NT_SAID" "$NT_RULE" "$ntm/w13")" 'beside 1 other, the first question is handed  `/trip ideas` , and the list lands in lisbon-2027'
  e="$(sv_mut "$NT_SAID" '`/trip ideas --trip <slug>`' '`/trip ideas`' "$ntm/14.md")"
  nt_ctl "$e" "$(nt_walk "$MD" "$NT_CMD" "$ntm/14.md" "$NT_RULE" "$ntm/w14")" 'beside 1 other, setup hands over /trip ideas, which does not reach the new trip: ask'
  e="$(sv_mut "$MD" 'name **`/trip ideas --trip <slug>`**' 'name **`/trip ideas --trip lisbon-2027`**' "$ntm/15.md")"
  nt_ctl "$e" "$(nt_walk "$ntm/15.md" "$NT_CMD" "$NT_SAID" "$NT_RULE" "$ntm/w15")" 'beside 1 other, setup hands over /trip ideas --trip lisbon-2027, which does not reach the new trip: lisbon-2027'
  e="$(sv_mut "$NT_CMD" '`/trip-record destination <chosen> --trip <slug>`' '`/trip-record destination <chosen>`' "$ntm/19.md")"
  nt_ctl "$e" "$(nt_walk "$MD" "$ntm/19.md" "$NT_SAID" "$NT_RULE" "$ntm/w19")" 'setup hands over /trip-record destination <chosen>, which names no trip'
  e="$(sv_mut "$NT_RULE" '**`1`** → that trip resolves' '**`1`** → ask' "$ntm/16.md")"
  nt_ctl "$e" "$(nt_walk "$MD" "$NT_CMD" "$NT_SAID" "$ntm/16.md" "$ntm/w16")" 'the contract no longer says: **`1`** → that trip resolves'
  # Each sentence NT8 holds, taken out of its file made one line, and named alone.
  ntn=0; for ntf in "$NT_SAID" "$NT_LIST" "$NT_CMD" "$NT_TRIP" "$MD" "$NT_ADR" "$WORK/nt/dest.md" "$NT_AGENT"; do nt_flat "$ntf" > "$ntm/f$ntn.md"; ntn=$((ntn + 1)); done
  while IFS='=' read -r ntk ntw; do
    nts=("$ntm/f0.md" "$ntm/f1.md" "$ntm/f2.md" "$ntm/f3.md" "$ntm/f4.md" "$ntm/f5.md" "$ntm/f6.md" "$ntm/f7.md")
    case "$ntk" in said) ntn=0 ;; list) ntn=1 ;; cmd) ntn=2 ;; trip) ntn=3 ;; charter) ntn=4 ;; adr) ntn=5 ;; rec) ntn=6 ;; *) ntn=7 ;; esac
    e="$(sv_mut "$ntm/f$ntn.md" "$ntw" '' "$ntm/kept.md")"; nts[$ntn]="$ntm/kept.md"
    nt_ctl "$e" "$(nt_keep "${nts[@]}")" " · $ntw"
  done <<< "$(nt_kept)"
  e="$(sv_mut "$NT_SAID" '4. **The forms,**' '7. **The forms,**' "$ntm/20.md")"
  nt_ctl "$e" "$(nt_order "$ntm/20.md")" "${NT_ORDER/4. The forms/7. The forms}"
  e="$(sv_mut "$NT_LIST" 'This much is plenty: "12 to 16 June 2027, ' 'This much is plenty: `/trip-record fact "12 to 16 June 2027"`, "' "$ntm/21.md")"
  nt_ctl "$e" "$(nt_shown "$ntm/21.md")" '/trip-record fact "12 to 16 June 2027"'
  e="$(sv_mut "$NT_LIST" '> **What can wait.** ' '**What can wait.** ' "$ntm/22.md")"
  nt_ctl "$e" "$(nt_shown "$ntm/22.md")" 'the message was not read'
  # The comparison itself: one letter changed in another trip, and then a list written there.
  nt_home "$ntm/h" lisbon-2027 oslo-2027; NT_B="$(nt_state "$ntm/h" beach-2027)"
  printf -- '---\ntrip: oslo-2028\n---\n' > "$ntm/h/trips/oslo-2027/trip-log.md"
  nt_ctl 1 "$([ "$(nt_state "$ntm/h" beach-2027)" = "$NT_B" ] && echo same || echo changed)" changed
  nt_home "$ntm/h" lisbon-2027 oslo-2027; nt_rank "$ntm/h" lisbon-2027
  nt_ctl 1 "$([ "$(nt_state "$ntm/h" beach-2027)" = "$NT_B" ] && echo same || echo changed)" changed
fi
if [ "$NT_OK" -eq 0 ]; then FAIL "NT7: VERDICT WITHHELD — NT0 did not pass"
elif [ "$NT_CN" -ne "$NT_CWANT" ]; then FAIL "NT7: $NT_CN controls ran where $NT_CWANT are written, so some arm has none"
elif [ "$NT_CG" -ne "$NT_CN" ]; then FAIL "NT7: MUST FIRE — $NT_CG of $NT_CN defects read for their own reason$NT_CBAD"
else PASS "NT7: CONTROL — on copies, each of $NT_CN planted defects is read for its own reason: a reworded sentence; a log line renamed, a look that is not held to the start of a line and a verb that does not declare it; the note's words gone; a line no form has; an extra question, a question and a row gone from the list, one that can wait asked at once, a file that gives none, a row with an empty cell, the limit raised and a blank written as none; the charter's old row, a hand-over that names no trip, one that names another and a destination with no trip; the contract's rule changed; each of the $NT8_N sentences taken out; the last message's parts renumbered; an example given as a command, and that message gone; and one letter, and then a list, in another trip"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group J — every file an agent writes is named in its agent-roster row, and /trip research's
# key is the set its join yields. The reader, roster_write_check, its three one-verdict
# assertions and J3's research_key_check and rj_assert_key are defined beside the other
# checkers; this is where they report. Its controls are group GJ, beside the other control
# blocks, and its assertions are registered with md_flips at the end of group MD.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group J — every file an agent writes is named in its roster row, as § 1.1's writer column and the agent's own prompt declare it, and /trip research's key is the set that join yields."
surface J0 J1 J2 J3 >/dev/null
rj_assert_population "$ROOT"
rj_assert_named "$ROOT"
rj_assert_join "$ROOT"
rj_assert_key "$ROOT"

# ═════════════════════════════════════════════════════════════════════════════════
# Group G — controls. Fixture-driven: every fixture path below is rooted at $WORK, so no
# arm writes a surface this guard grades, and group Z grades that claim over the watched
# set. Every arm re-proves on each push instead of decaying into a one-time demonstration.
# Every arm asserts FIXTURE INTEGRITY FIRST: a control built on a fixture that was never
# constructed is a green proving nothing, one level down.
# The must-NOT-fire arms come FIRST, because without them the negative arms prove nothing
# — a checker hard-wired to return 1 passes every one of them.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group G — controls: the guard shown FAILING on deliberate defects, PASSING on a correct tree, and DERIVING rather than remembering."

G0="$WORK/g0"; gen_tree "$G0" ok ok
if [ -f "$G0/CLAUDE.md" ] && [ -f "$G0/skills/trip/SKILL.md" ] && [ -f "$G0/skills/trip-new/SKILL.md" ] && [ -f "$G0/skills/trip-record/SKILL.md" ] && [ -f "$G0/skills/trip-publish/SKILL.md" ]; then
  PASS "G0a: fixture integrity — the conforming tree was constructed"
  G0OUT="$(run_tree "$G0")"
  if grep -q '^FINDING ' <<<"$G0OUT"; then
    FAIL "G0b: MUST-NOT-FIRE — the conforming tree was flagged: $(printf '%s' "$G0OUT" | grep '^FINDING ' | awk 'NR <= 3' | tr '\n' ' ')"
  else
    PASS "G0b: MUST-NOT-FIRE — a correct tree returns no finding of any id; the guard is not hard-wired red"
    # G0c-h each name a SPECIFIC SHAPE the conforming tree is supposed to carry. G0b
    # establishes only that the tree produced no finding; on its own that is equally
    # consistent with the shape never having been generated. Each claim below therefore
    # probes its own shape first, and a missing shape is a fixture-integrity FAILURE, not
    # a quiet green — the same discipline every ctl/ectl arm already applies, which these
    # six inherited the label of without the probe.
    g0claim() {  # g0claim <ok> <id> <claim>
      if [ "$1" -eq 1 ]; then PASS "$2: MUST-NOT-FIRE — $3"
      else FAIL "$2: fixture integrity — the shape this arm names is absent from the conforming tree, so its green would prove nothing: $3"; fi
    }
    G0S=1
    grep -qF '## profile <name>' "$G0/skills/trip-record/SKILL.md" || G0S=0
    grep -qF '| .publish-slug | ACTIVE' "$G0/skills/trip-record/SKILL.md" || G0S=0
    grep -qF '| new (create) | ACTIVE' "$G0/skills/trip-new/SKILL.md" || G0S=0
    grep -qF '| new (resume) | ACTIVE' "$G0/skills/trip-new/SKILL.md" || G0S=0
    g0claim "$G0S" G0c "an argument-signature heading, a leading-dot verb and a parenthetical disposition pair all resolve"
    G0S=1
    grep -qF '    **Reads:** nothing beyond the blocks above.' "$G0/skills/trip/SKILL.md" || G0S=0
    grep -qF '**Reads:** an example read line.' "$G0/skills/trip/SKILL.md" || G0S=0
    g0claim "$G0S" G0d "four-space-indented read-declaration EXEMPLARS in a non-verb section produce no undeclared-verb finding (the column-0 rule), and a read-declaration line inside a fenced example produces none either (fence depth)"
    G0S=1
    grep -qF '## ghostverb' "$G0/skills/trip/SKILL.md" || G0S=0
    g0claim "$G0S" G0e "a verb-shaped heading inside a fenced example produces no section, so the file with no real verb sections is not given an invented one"
    G0S=1
    grep -qF 'never passes' "$G0/skills/trip/SKILL.md" || G0S=0
    grep -qF "| ${BT}Bash(${SCRIPT_REL} update:*)${BT} | the single invocation |" "$G0/skills/trip/SKILL.md" || G0S=0
    grep -qF "act, and see ${BT}/trip status${BT} for the current state" "$G0/CLAUDE.md" || G0S=0
    g0claim "$G0S" G0f "a negating sentence naming a forbidden flag INSIDE a verb region, a grant token rendered as a code span in a body table, and a decoy command span in the Action column all PASS: the test is USE and FIELD-INDEXED, not MENTION and row-wide"
    G0S=1
    grep -qF 'population-role: CREATE' "$G0/skills/trip-new/SKILL.md" || G0S=0
    grep -qF '## Create' "$G0/skills/trip-new/SKILL.md" || G0S=0
    grep -qF '**Reads:** the template it copies from.' "$G0/skills/trip-new/SKILL.md" || G0S=0
    g0claim "$G0S" G0g "a CREATE-role file implementing no verb section resolves through the charter-declared carve-out, and a read declaration in its body is claimed"
    G0S=1
    grep -qF "${SCRIPT_REL} publish trips/x" "$G0/CLAUDE.md" || G0S=0
    grep -qF "${SCRIPT_REL} rotate trips/x" "$G0/CLAUDE.md" || G0S=0
    g0claim "$G0S" G0h "the fixture charter carries literal EXCLUDED invocations in a fenced block and the invocation limb reports zero: its input set is the skills directory and nothing else"
    G0S=1
    grep -qF "${AMB_MARK}${BT}/trip status${BT}${AMB_SEP}${BT}/trip-publish list${BT}" "$G0/CLAUDE.md" || G0S=0
    g0claim "$G0S" G0i "a DECLARED, CROSS-COMMAND ambiguity set whose members each keep their own ADDRESSED row produces no finding of any id — the declared choice is TOLERATED while the accidental double cover beside it (arm GK3b) is still K3. This is the MUST-NOT-FIRE half of the tolerance; without it the set arms would only show the guard refusing things"
    G0S=1
    grep -qF "${AMB_MARK}${DISP_MARK}lightest-weight-action${AMB_SEP}${BT}/trip-record profile${BT}${AMB_SEP}${BT}/trip-publish update${BT}" "$G0/CLAUDE.md" || G0S=0
    grep -qF "| /trip-record profile | sig | ${GRADE_RETAIN}${GRADE_SEP}act | ex | ${BT}/trip-record profile${BT} |" "$G0/CLAUDE.md" || G0S=0
    grep -qF "| /trip-publish update | sig | ${GRADE_RETAIN}${GRADE_SEP}act | ex | ${BT}/trip-publish update${BT} |" "$G0/CLAUDE.md" || G0S=0
    g0claim "$G0S" G0j "a set carrying ONE DISPOSITION member beside unit members that each keep their own ADDRESSED row produces no finding of any id — the G0i analogue for the second member kind. The probe asserts all three shapes, so the green cannot rest on a set that was never generated or on unit members that never had their own rows"
    # G0p — the passphrase-value limb's MUST-NOT-FIRE half, and a measurement rather than an
    # empty scan: it requires the two sanctioned probes COUNTED as home-touching and as probes,
    # so a limb that read nothing, or that stopped seeing a home, fails here instead of passing.
    # The prose mentions are what make it a near-miss arm — each names the path inside a code
    # span with text around it, in the verb file and in the bundled conduct file.
    G0S=1
    grep -qxF 'test -r "<data-root>/trips/<slug>/.passphrase"' "$G0/skills/trip-publish/SKILL.md" || G0S=0
    grep -qxF 'test -z "${STATICRYPT_PASSWORD:-}"' "$G0/skills/trip-publish/SKILL.md" || G0S=0
    grep -qxF "Reads no ${BT}trips/<slug>/.passphrase${BT} value." "$G0/skills/trip-publish/SKILL.md" || G0S=0
    grep -qF "reads no ${BT}trips/<slug>/.passphrase${BT} value." "$G0/skills/trip-record/interview-conduct.md" || G0S=0
    G0P_H="$(getcount "$G0OUT" PASSHOMES)"; G0P_P="$(getcount "$G0OUT" PASSPROBES)"
    G0P_C="$(getcount "$G0OUT" PASSCONSTRUCTS)"; G0P_N="$(getcount "$G0OUT" PASSFILES)"
    G0P_F="$(grep -c '^FINDING F7 ' <<<"$G0OUT")"
    if [ "$G0S" -ne 1 ]; then
      FAIL "G0p: fixture integrity — the conforming tree does not carry the two sanctioned probes and both prose mentions of the passphrase path, so a zero here would prove nothing"
    elif [ "${G0P_H:-0}" -eq 2 ] && [ "${G0P_P:-0}" -eq 2 ] && [ "${G0P_F:-1}" -eq 0 ]; then
      PASS "G0p: MUST-NOT-FIRE — over the conforming tree the passphrase-value limb counts exactly 2 home-touching segments, both the presence probe, and emits no F7, across ${G0P_C} construct(s) in ${G0P_N} file(s). The two prose mentions of the path are code spans with text around them and are not constructs, so they are not counted — the limb separates use from mention. Arms GF7r to GF7c are the sensitivity half on the same limb"
    else
      FAIL "G0p: over the conforming tree the passphrase-value limb counted ${G0P_H:-0} home-touching segment(s) and ${G0P_P:-0} presence probe(s) where 2 and 2 were required, and emitted ${G0P_F:-?} F7 finding(s) where 0 was — it is either blind to a sanctioned probe or reading a mention as a use"
    fi
  fi
else
  FAIL "G0a: fixture integrity — the conforming tree was not constructed; G0b-i would prove nothing"
fi

# ── the two live differential arms. Drawn from the UNFILTERED live population.
D1_FENCE=0
for gf in "$CDIR"/*/SKILL.md; do
  [ -e "$gf" ] || continue
  D1_FENCE=$(( D1_FENCE + $(fence_scoped_declared "$gf") ))
done
D1_ANCH="$(printf '%s\n' "$RECS" | grep -c '^DECL ')"
if [ "${D1_ANCH:-0}" -gt "$D1_FENCE" ]; then
  PASS "G-D1: LIVE DIFFERENTIAL — the header-row anchor recovers ${D1_ANCH} declared verbs where the fence-scoped locator this guard replaced recovers ${D1_FENCE}. On committed state the fence-based reading returns a SILENT PLAUSIBLE ZERO, and every direction of K over it would be vacuously true"
elif [ "${D1_ANCH:-0}" -eq "$D1_FENCE" ] && [ "${D1_ANCH:-0}" -gt 0 ]; then
  PASS "G-D1: NO LONGER DIFFERENTIAL — both locators recover ${D1_ANCH}. The route here is NOT the requirement table moving back inside the contract-header fence: that state unhooks the depth-0 anchor entirely, yields ZERO against a positive fence-scoped count, and lands in the FAIL arm below with V0 firing per file alongside. This branch is reached when every file KEEPS its depth-0 header row AND the contract-header fences come to carry pipe rows totalling the same number. Read that as a coincidence of counts, not agreement of readings: the two comparators count DIFFERENT UNITS — DISTINCT verb identities on the anchor side, RAW fenced rows on the other — so a file declaring one identity across two parenthetical rows already separates them. This arm no longer establishes the anchor choice and is reported as such rather than as passing"
else
  FAIL "G-D1: the header-row anchor recovers ${D1_ANCH} declared verbs against the fence-scoped locator's ${D1_FENCE} — it cannot be poorer, so one of the two is broken"
fi

D2_COL0=0; D2_TRIM=0
for gf in "$CDIR"/*/SKILL.md; do
  [ -e "$gf" ] || continue
  gb="$(verb_id "$gf")"
  gcnt="$(getcount "$RECS" "READS_$gb")"
  D2_COL0=$(( D2_COL0 + ${gcnt:-0} ))
  D2_TRIM=$(( D2_TRIM + $(trimfirst_reads "$gf") ))
done
if [ "$D2_TRIM" -gt "$D2_COL0" ]; then
  PASS "G-D2: LIVE DIFFERENTIAL — the column-0 matcher sees ${D2_COL0} read declarations where the trim-first matcher sees ${D2_TRIM}. The extra $(( D2_TRIM - D2_COL0 )) are indented template exemplars in a non-verb section; a trim-first matcher fires a FALSE implemented-but-undeclared finding on committed state"
elif [ "$D2_TRIM" -eq "$D2_COL0" ] && [ "$D2_COL0" -gt 0 ]; then
  PASS "G-D2: NO LONGER DIFFERENTIAL — both matchers see ${D2_COL0}. The indented exemplars are gone; this arm no longer establishes the column-0 rule and is reported as such rather than as passing. The rule stands on its own reasoning"
else
  FAIL "G-D2: the column-0 matcher sees ${D2_COL0} read declarations against the trim-first matcher's ${D2_TRIM} — the column-0 matcher cannot see MORE, so one of the two is broken"
fi

# ── the re-key differential. K3 is keyed on the PAIR; the retired keying was on the
# COMMAND. Running both comparators over the live ADDRESSED set is what demonstrates the
# re-key on real rows instead of asserting it.
D3_CMD="$(getcount "$COV_OUT" CMDKEYED)"; D3_PAIR="$(getcount "$COV_OUT" DBLCOVER)"
if [ "${D3_CMD:-0}" -gt "${D3_PAIR:-0}" ]; then
  PASS "G-D3: LIVE DIFFERENTIAL — over the live ADDRESSED set the COMMAND-keyed comparator emits ${D3_CMD} collisions where the PAIR-keyed one emits ${D3_PAIR:-0}. The re-key is demonstrated on real rows, not claimed"
elif [ "${D3_CMD:-0}" -eq "${D3_PAIR:-0}" ]; then
  PASS "G-D3: NO LONGER DIFFERENTIAL — both comparators emit ${D3_CMD:-0}. Every command now carries at most one ADDRESSED cell, so this arm no longer establishes the re-key and is reported as such rather than as passing. The differential is a property of the DATA, not of the key rule, which is untouched"
else
  FAIL "G-D3: the command-keyed comparator emits ${D3_CMD:-0} against the pair-keyed ${D3_PAIR:-0} — it cannot emit FEWER, so one of the two is broken"
fi

# ── the heading-split differential. The section is matched on the heading's FIRST token;
# the whole-heading matcher runs in the same pass and its result must be a SUBSET. A
# heading it resolves that the split misses is a hard failure (V6); the differential
# below is what shows the split is doing work rather than agreeing by accident.
D4_FT=0; D4_WH=0
for gf in "$CDIR"/*/SKILL.md; do
  [ -e "$gf" ] || continue
  gb="$(verb_id "$gf")"
  gft="$(getcount "$RECS" "FT_$gb")"; gwh="$(getcount "$RECS" "WH_$gb")"
  D4_FT=$(( D4_FT + ${gft:-0} )); D4_WH=$(( D4_WH + ${gwh:-0} ))
done
if [ "$D4_FT" -gt "$D4_WH" ]; then
  PASS "G-D4: LIVE DIFFERENTIAL — first-token matching resolves ${D4_FT} verb sections where whole-heading matching resolves ${D4_WH}. The $(( D4_FT - D4_WH )) it would lose are argument-signature headings; a whole-heading join under-counts the verb population and every direction of K over it reads a smaller surface"
elif [ "$D4_FT" -eq "$D4_WH" ] && [ "$D4_FT" -gt 0 ]; then
  PASS "G-D4: NO LONGER DIFFERENTIAL — both matchers resolve ${D4_FT}. No heading carries an argument signature, so this arm no longer establishes the split and is reported as such rather than as passing. The subset assertion still runs and still fails on a lost member"
else
  FAIL "G-D4: first-token matching resolves ${D4_FT} sections against whole-heading's ${D4_WH} — the split cannot resolve FEWER, so one of the two is broken"
fi

# ── the negative arms. One per emittable id; group Y asserts the mapping is total.
ctl() {  # ctl <id> <want> <label> <charter-defect> <cmd-defect> <integrity-probe>
  local id="$1" want="$2" label="$3" cdd="$4" mdd="$5" probe="$6"
  local d="$WORK/$id"; gen_tree "$d" "$cdd" "$mdd"
  arm "$want"
  if ! eval "$probe"; then FAIL "${id}a: fixture integrity — the deliberate defect is absent; ${id}b would prove nothing"; return; fi
  PASS "${id}a: fixture integrity — the deliberate defect is present"
  local out; out="$(run_tree "$d")"
  if ! grep -q '^FINDING ' <<<"$out"; then FAIL "${id}b: the deliberate defect was NOT flagged ($label)"
  elif grep -q "^FINDING $want " <<<"$out"; then PASS "${id}b: flagged, naming $want — $label"
  else FAIL "${id}b: flagged but not as $want ($label): $(printf '%s' "$out" | grep '^FINDING ' | awk 'NR == 1')"; fi
}

ctl GA0  A0 "an empty skills directory — a FAIL, not a vacuous pass"          ok        nocmds  '[ -d "$WORK/GA0/skills" ] && [ -z "$(ls -A "$WORK/GA0/skills")" ]'
ctl GA0b A0 "an absent Step-1 slice — a FAIL, not a vacuous pass"              nostep1   ok      '! grep -q "^### Step 1:" "$WORK/GA0b/CLAUDE.md"'
ctl GV0  V0 "a command file whose requirement table is absent"                 ok        notable    '! grep -q "^| verb | lifecycle" "$WORK/GV0/skills/trip/SKILL.md"'
ctl GV0b V0 "a command file carrying TWO requirement-table header rows"        ok        twotables  '[ "$(grep -c "^| verb | lifecycle" "$WORK/GV0b/skills/trip/SKILL.md")" = "2" ]'
ctl GV1  V1 "a requirement-table row that does not parse at five columns"      ok        badrow     'grep -qF "| broken | ACTIVE | any |" "$WORK/GV1/skills/trip/SKILL.md"'
ctl GV2  V2 "one verb identity declared twice with no parenthetical"           ok        dupident   '[ "$(grep -c "^| status | ACTIVE" "$WORK/GV2/skills/trip/SKILL.md")" = "2" ]'
ctl GV3  V3 "a declared verb with no implementing region"                      ok        nosection  '! grep -q "^## status$" "$WORK/GV3/skills/trip/SKILL.md"'
ctl GV3b V3 "a declared verb with TWO implementing regions"                    ok        twosections 'grep -qF "## status <other>" "$WORK/GV3b/skills/trip/SKILL.md"'
ctl GV4  V4 "a column-0 read declaration in a NON-verb section"                ok        strayreads 'grep -qF "**Reads:** something undeclared." "$WORK/GV4/skills/trip/SKILL.md"'
ctl GV5  V5 "a command file with no contract-header block"                     ok        noheader   '! grep -q "trip-contract-header" "$WORK/GV5/skills/trip/SKILL.md"'
ctl GV5b V5 "a command file carrying TWO contract-header blocks"               ok        twoheader  '[ "$(grep -c "trip-contract-header" "$WORK/GV5b/skills/trip/SKILL.md")" = "2" ]'
ctl GV6  V6 "a Step-1 cell whose code-span strip changes the VALUE while the row count holds" badspan ok 'grep -qF "st${BT}atus" "$WORK/GV6/CLAUDE.md"'
ctl GB1  B1 "a Step-1 row matching none of the three cell classes"             badcell   ok  'grep -qF "| ex | neither |" "$WORK/GB1/CLAUDE.md"'
ctl GB4  B4 "the same row seen as an exhaustiveness gap — it is counted as neither" badcell ok 'grep -qF "| ex | neither |" "$WORK/GB4/CLAUDE.md"'
ctl GB2  B2 "an EXCLUDED reason outside the closed five-value enum"            offenum   ok  'grep -qF "because I said so" "$WORK/GB2/CLAUDE.md"'
ctl GB2b B2 "an EXCLUDED cell carrying the same reason twice"                  dupreason ok  'grep -qF "repo-creation + repo-creation" "$WORK/GB2b/CLAUDE.md"'
ctl GB3  B3 "a cell the MINIMAL widening would admit and the alternation rejects" badgrammar ok 'grep -qF -- "/trip --.x" "$WORK/GB3/CLAUDE.md"'
ctl GB5  B5 "an ADDRESSED cell whose COMMAND component fails N1"               badn1     ok  'grep -qF "/Trip status" "$WORK/GB5/CLAUDE.md"'
# ── The ambiguity-set arms. Each plants ONE defect beside the conforming set every fixture
# world already carries, so the arms grade the new predicates rather than the fixture. Every
# one is MUST-FIRE: a run where the planted defect goes unflagged FAILS, which is what makes
# the set leg gate on every push while the LIVE ambiguity population is still zero. Read
# them with G0i, which is the must-NOT-fire half of the same claim.
ctl GB6  B6 "an ambiguity set declaring ONE member — a choice needs two"       ambone       ok 'grep -qF "| ex | ${AMB_MARK}${BT}/trip status${BT} |" "$WORK/GB6/CLAUDE.md"'
ctl GB6b B6 "an ambiguity-set member that fails the UNCHANGED cell grammar"    ambbadmember ok 'grep -qF "${AMB_MARK}${BT}/trip status${BT}${AMB_SEP}${BT}/trip --.x${BT}" "$WORK/GB6b/CLAUDE.md"'
ctl GB6c B6 "two code spans joined by the separator with NO marker — the UNDECLARED set, which must stay a hard failure so a set is declared and never inferred from a parse failure" ambnomarker ok 'grep -qF "| ex | ${BT}/trip status${BT}${AMB_SEP}${BT}/trip check${BT} |" "$WORK/GB6c/CLAUDE.md"'
# ── The ENTRY-CLASS arms. GB7 is MUST-FIRE and GB7b is the MUST-NOT-FIRE half beside it; read
# them as a pair, because each closes a direction the other cannot. GB7 closes the FIELD INDEX:
# its world carries a correctly-spelled marker in the Example cell of an ungraded row, so a
# row-wide scan of the row reads green and only a read of field 3 goes red. GB7b closes the
# QUANTIFIER: B7 grades ADDRESSED rows and nothing else, in both directions.
#
# The spec's third defect row — a MISSPELLED marker — is deliberately NOT generated. A
# misspelling and an absence reach the same `case` limb by the same route, so an arm over it
# would add an assertion that cannot fail while GB7 passes, and a fixture world no arm drives is
# the dead green this group exists to refuse. The field-index property was bought instead.
ctl GB7  B7 "an ADDRESSED row whose ACTION cell carries no entry-class marker while a correctly-spelled one sits in its EXAMPLE cell — a row-wide read of the row passes this arm and only a FIELD-INDEXED read of field 3 fails it" b7none ok 'grep -qF "| X | sig | act | ${GRADE_RETAIN}${GRADE_SEP}ex | ${BT}/trip check${BT} |" "$WORK/GB7/CLAUDE.md"'
ctl GK1  K1 "an ADDRESSED cell naming a verb no requirement table declares"    ghostkey  ok  'grep -qF "nosuchverb" "$WORK/GK1/CLAUDE.md"'
ctl GK2  K2 "a declared verb covered by no ADDRESSED cell"                     uncovered ok  '! grep -qF "| /trip check |" "$WORK/GK2/CLAUDE.md"'
# GK2b is the arm that proves TOTALITY DID NOT WEAKEN: the verb is named as an OPTION in a
# well-formed declared set and nowhere else, and it is still a K2. Without it, "set
# membership never satisfies totality" would be a sentence in a banner rather than a check.
ctl GK2b K2 "a verb reachable ONLY as an option inside a well-formed declared set — set membership never satisfies totality" ambuncovered ok 'grep -qF "${AMB_MARK}${BT}/trip check${BT}${AMB_SEP}${BT}/trip status${BT}" "$WORK/GK2b/CLAUDE.md"'
ctl GK3  K3 "a command carrying both a verbless and a verbed ADDRESSED cell"   dblcover  ok  'grep -qF "| ex | ${BT}/trip${BT} |" "$WORK/GK3/CLAUDE.md"'
# GK3b drives K3's FIRST limb alone — the accidental double cover — on a tree that also
# carries a declared set. GK3 above reaches limbs 1 and 2 together, so neither arm on its
# own shows that the accident is still caught while the declared choice beside it is not.
ctl GK3b K3 "a second ADDRESSED cell for a unit already covered — the ACCIDENTAL double cover, still a finding on a tree that also carries a declared set" dblcover2 ok 'grep -qF "| X | sig | ${GRADE_RETAIN}${GRADE_SEP}act | ex | ${BT}/trip status${BT} |" "$WORK/GK3b/CLAUDE.md"'
ctl GK4  K4 "an ambiguity-set member resolving to no coverage unit"            ambghost     ok 'grep -qF "${AMB_MARK}${BT}/trip status${BT}${AMB_SEP}${BT}/trip nosuchverb${BT}" "$WORK/GK4/CLAUDE.md"'
ctl GK4b K4 "an ambiguity-set member naming a WHOLE COMMAND, which covers more than one unit — a command is itself a choice" ambwholecmd ok 'grep -qF "${AMB_MARK}${BT}/trip${BT}${AMB_SEP}${BT}/trip-publish list${BT}" "$WORK/GK4b/CLAUDE.md"'
ctl GK5  K5 "one declared set naming the same coverage unit twice"             ambdup       ok 'grep -qF "${AMB_MARK}${BT}/trip status${BT}${AMB_SEP}${BT}/trip status${BT}" "$WORK/GK5/CLAUDE.md"'
# Members REORDERED against the conforming set, so a passing arm proves the comparison is
# over SETS rather than over strings — order is not graded, membership is.
ctl GK5b K5 "two declared sets denoting the same units, members reordered"     ambsame      ok 'grep -qF "${AMB_MARK}${BT}/trip-publish list${BT}${AMB_SEP}${BT}/trip status${BT}" "$WORK/GK5b/CLAUDE.md"'
# ── The DISPOSITION-MEMBER arms. B8's charter is crisp: every predicate below is one that
# could not fire before this change. A new id rather than more sites under B6, because group
# Y arms by ID and not by SITE — a sub-predicate added under an existing id can ship unarmed
# beneath a green Y2, which is the hole GZV was written to close. A new id forces Y1 and Y2
# to demand a registration and an arm on the same commit.
#
# GB6d is deliberately a B6 and not a B8: a member missing the marker's colon is not a
# disposition member whose reason is wrong, it is a member of NEITHER kind — the id follows
# which question the member failed, not which feature introduced it.
#
# Read every one of these with G0j and GK5e, the must-NOT-fire pair: without them these arms
# would only show the guard refusing things, which is the half a hard-wired red also passes.
ctl GB8  B8 "a disposition member whose reason is outside the closed five-value enum"        dispoffenum   ok 'grep -qF "${AMB_MARK}${DISP_MARK}because I said so" "$WORK/GB8/CLAUDE.md"'
ctl GB8b B8 "a disposition member CONJOINING two enum reasons — independent grounds on a row, but not one distinguishable option in a choice" dispconj ok 'grep -qF "${AMB_MARK}${DISP_MARK}repo-creation + argv-secret" "$WORK/GB8b/CLAUDE.md"'
ctl GB8c B8 "a set whose members are ALL dispositions — a row that routes to no command is an exclusion with prose, not a choice" dispnounit ok 'grep -qF "${AMB_MARK}${DISP_MARK}lightest-weight-action${AMB_SEP}${DISP_MARK}repo-creation" "$WORK/GB8c/CLAUDE.md"'
ctl GB6d B6 "a member spelling the exclusion marker WITHOUT its colon — neither a cell under the grammar nor a declared disposition, so it stays B6 and never reaches the reason grading" dispbadmarker ok 'grep -qF "${AMB_MARK}EXCLUDED lightest-weight-action" "$WORK/GB6d/CLAUDE.md"'
ctl GK5c K5 "one declared set naming the SAME disposition twice — limb 1 over the disposition kind, the analogue of GK5 over the unit kind" dispdup ok 'grep -qF "${AMB_MARK}${DISP_MARK}lightest-weight-action${AMB_SEP}${DISP_MARK}lightest-weight-action" "$WORK/GK5c/CLAUDE.md"'
ctl GK5d K5 "two declared sets denoting the same options INCLUDING the same disposition, members reordered — limb 2 still fires when the disposition matches too" dispsame ok 'grep -qF "${AMB_MARK}${BT}/trip-publish update${BT}${AMB_SEP}${DISP_MARK}lightest-weight-action${AMB_SEP}${BT}/trip-record profile${BT}" "$WORK/GK5d/CLAUDE.md"'
# GK2c is GK2b with a disposition member standing beside the unit members. It is the arm that
# proves the widening did not open a totality hole: the one shape by which a disposition could
# have satisfied K2 is a disposition standing in for the missing ADDRESSED cell, and this world
# builds exactly that and requires it to stay a K2.
ctl GK2c K2 "a verb reachable ONLY as a unit member of a set that ALSO carries a disposition member — admitting the disposition did not make set membership satisfy totality" dispambuncovered ok 'grep -qF "${AMB_MARK}${DISP_MARK}lightest-weight-action${AMB_SEP}${BT}/trip check${BT}${AMB_SEP}${BT}/trip status${BT}" "$WORK/GK2c/CLAUDE.md"'

# ── GK5e — the arm that fails against the NAIVE implementation, and the only must-NOT-fire
# arm on the K5 widening. Its world carries a set whose UNIT members are identical to the
# conforming disposition set's and whose DISPOSITION member differs. Drop disposition members
# from K5's set identity — the obvious implementation, and the one a reader who took K4 as the
# model would write — and the two compare equal, limb 2 emits a spurious K5, and this arm goes
# red while every must-fire arm above still passes. That is the whole of its job.
#
# It is NOT a ctl arm: ctl's contract is MUST-FIRE. It is written in GPV's shape rather than
# GB7b's — fixture integrity folded into the same verdict rather than asserted beside it — so
# it contributes exactly one PASS/FAIL site, and a world that was never built reports as a
# fixture failure rather than as a quiet green.
GK5E="$WORK/GK5e"; gen_tree "$GK5E" dispdiff ok
arm K5
GK5E_OUT=""; GK5E_HITS=""
if ! grep -qF "${AMB_MARK}${DISP_MARK}repo-creation${AMB_SEP}${BT}/trip-record profile${BT}${AMB_SEP}${BT}/trip-publish update${BT}" "$GK5E/CLAUDE.md" \
   || ! grep -qF "${AMB_MARK}${DISP_MARK}lightest-weight-action${AMB_SEP}${BT}/trip-record profile${BT}${AMB_SEP}${BT}/trip-publish update${BT}" "$GK5E/CLAUDE.md"; then
  FAIL "GK5e: fixture integrity — the world must carry BOTH sets, same two unit members and DIFFERENT dispositions; one of them is absent, so a zero here would prove nothing"
else
  GK5E_OUT="$(run_tree "$GK5E")"
  GK5E_HITS="$(printf '%s\n' "$GK5E_OUT" | grep '^FINDING K5 ' | awk 'NR <= 3' | tr '\n' ' ')"
  if [ -z "$GK5E_HITS" ]; then
    PASS "GK5e: MUST-NOT-FIRE — two sets sharing both unit members and differing ONLY in their disposition member are TWO sets, and no K5 is emitted over $(getcount "$GK5E_OUT" DISPMEMBERS) live disposition member(s) in that world. The zero is a measurement: GK5d is the sensitivity arm on the same limb, over the same fixture shape with the disposition MATCHING, and fires on the same run. This arm is what makes the K5 quantifier widening evidence rather than an argument — an implementation that omits disposition members from the set identity emits a spurious K5 here while passing every must-fire arm above"
  else
    FAIL "GK5e: a SPURIOUS K5 — two sets differing only in their disposition member compared EQUAL, so disposition members are missing from K5's set identity: ${GK5E_HITS}"
  fi
fi
# GB7b is not a ctl arm: ctl's contract is MUST-FIRE, and what this asserts is an ABSENCE
# together with the shapes that absence has to survive. It is written in the remediated polarity
# — the PASS on the `then` limb — so it does not join group MD's declared residual, and it states
# its denominator because a zero over an unbuilt world proves nothing.
GB7B="$WORK/GB7b"; gen_tree "$GB7B" b7excl ok
arm B7
GB7B_S=1
grep -qF "| X | sig | ${GRADE_ADMIT}${GRADE_SEP}act | ex | EXCLUDED: lightest-weight-action |" "$GB7B/CLAUDE.md" || GB7B_S=0
grep -qF "| X | sig | act | ex | EXCLUDED: lightest-weight-action |" "$GB7B/CLAUDE.md" || GB7B_S=0
grep -qF "| X | sig | ${GRADE_RETAIN}${GRADE_SEP}act | ex | ${AMB_MARK}${BT}/trip check${BT}${AMB_SEP}${BT}/trip-record log${BT} |" "$GB7B/CLAUDE.md" || GB7B_S=0
if [ "$GB7B_S" -eq 1 ]; then
  PASS "GB7ba: fixture integrity — the world carries a MARKED excluded row, an UNMARKED excluded row and a MARKED ambiguity set, so GB7bb grades all three shapes rather than one"
  GB7B_OUT="$(run_tree "$GB7B")"
  GB7B_ADDR="$(getcount "$GB7B_OUT" S1_ADDR)"; GB7B_GRD="$(getcount "$GB7B_OUT" S1_GRADED)"
  GB7B_HITS="$(printf '%s\n' "$GB7B_OUT" | grep '^FINDING B7 ' | awk 'NR <= 3' | tr '\n' ' ')"
  if [ -z "$GB7B_HITS" ]; then
    PASS "GB7bb: MUST-NOT-FIRE — B7's quantifier is the ADDRESSED class and nothing else: over a world carrying ${GB7B_ADDR} ADDRESSED row(s), all ${GB7B_GRD} graded, plus an EXCLUDED row and an ambiguity set that CARRY a marker and an EXCLUDED row that does not, no B7 is emitted. The zero is a measurement and not an empty scan — GB7 is the sensitivity arm on the same predicate and fires on the same run"
  else
    FAIL "GB7bb: a NON-ADDRESSED row was graded for its entry class — B7 is quantifying over rows it must not reach, or objecting to a marker where no class is owed: ${GB7B_HITS}"
  fi
else
  FAIL "GB7ba: fixture integrity — the specificity world was not constructed, so GB7bb's zero would prove nothing"
fi
ctl GS1  S1 "a key present in Step 1 and absent from Step 2"                   step2drift ok '[ "$(grep -c "trip-record log" "$WORK/GS1/CLAUDE.md")" = "1" ]'
ctl GS1b S1 "the same divergence in the OTHER direction — present in Step 2, absent from Step 1" step1drift ok '[ "$(grep -c "trip-record log" "$WORK/GS1b/CLAUDE.md")" = "1" ]'
ctl GS2  S2 "only ONE enumeration derivable — SINGLE-SOURCE, not agreement"    nostep2   ok  '! grep -q "^### Step 2:" "$WORK/GS2/CLAUDE.md"'

# ── group T — the consumer harvest. Each world differs from the conforming one by ONE planted
# defect, and G0b grades the conforming world silent, so each finding below is its defect's.
ctl GT0  A0 "the consumer table relocated out of the home CONTRACT_REL names, nothing re-pointed — the harvest reads no row" consmoved ok '! grep -qsxF "$CONTRACT_HEADING" "$WORK/GT0/$CONTRACT_REL" && grep -qxF "$CONTRACT_HEADING" "$WORK/GT0/reference/moved-contract.md"'
ctl GT0b T1 "the same relocation, per file — every command file falls to the RESOLVE default, the CREATE carve-out among them" consmoved ok '! grep -qsxF "$CONTRACT_HEADING" "$WORK/GT0b/$CONTRACT_REL"'
ctl GT1  T1 "one consumer row removed — the shrunken harvest, /trip-new falling to the RESOLVE default" consshrunk ok '! grep -qF "${BT}/trip-new${BT} | ${BT}G2${BT}" "$WORK/GT1/$CONTRACT_REL" && grep -qF "${BT}/trip-record${BT} | ${BT}G8${BT}" "$WORK/GT1/$CONTRACT_REL"'
ctl GT1b T1 "a consumer row naming a command no file answers" consorphan ok 'grep -qF "${BT}/trip-ghost${BT}" "$WORK/GT1b/$CONTRACT_REL" && [ ! -e "$WORK/GT1b/skills/trip-ghost" ]'
ctl GT2  T2 "the table declares RESOLVE where the file declares CREATE" consrolecr ok 'grep -qF "${BT}/trip-new${BT} | ${BT}G2${BT} | ${BT}RESOLVE${BT}" "$WORK/GT2/$CONTRACT_REL" && grep -qxF "population-role: CREATE" "$WORK/GT2/skills/trip-new/SKILL.md"'
ctl GT2b T2 "the file declares RESOLVE where the table declares CREATE — the other direction" ok hdrrole 'grep -qxF "population-role: RESOLVE" "$WORK/GT2b/skills/trip-new/SKILL.md" && grep -qF "${BT}/trip-new${BT} | ${BT}G2${BT} | ${BT}CREATE${BT}" "$WORK/GT2b/$CONTRACT_REL"'
ctl GT3  T3 "one command declared by two rows, the second contradicting the first" consdup ok '[ "$(grep -c "${BT}/trip-new${BT} | ${BT}G" "$WORK/GT3/$CONTRACT_REL")" = "2" ]'

# GTD — REACHABILITY of the RESOLVE default, over GT0's world: no ROLE record exists, so every
# file was resolved by the default, and the same run is red naming the harvest. The default
# stays; it contributes a role only on a run that is already failing.
GTDOUT="$(run_tree "$WORK/GT0")"
if ! grep -q '^ROLE ' <<<"$GTDOUT" \
   && grep -q '^FINDING A0 the consumer harvest read 0 rows' <<<"$GTDOUT" \
   && grep -q '^FINDING T1 the consumer harvest has no row for /trip-new ' <<<"$GTDOUT"; then
  PASS "GTD: REACHABILITY — over a relocated consumer table no ROLE record exists, so every command file took the RESOLVE default, /trip-new included; and that run is RED, naming the consumer harvest (A0) and each file it left undeclared (T1). The default is kept and is reached only on a failing run"
else
  FAIL "GTD: REACHABILITY — a relocated consumer table did not yield both the default for every file and a red run naming the harvest"
fi

# GTL — the LOOKALIKES must not fire, and the arm is shown to be discriminating: the retired
# prefix-matching harvest, run over the same file, reads the worked example's contradicting row.
GTL="$WORK/gtl"; gen_tree "$GTL" conslookalike ok
GTL_S=1
grep -qF "| ${BT}/trip-new${BT} | creates a trip |" "$GTL/$CONTRACT_REL" || GTL_S=0
grep -qxF "$CONTRACT_HEADING — a worked example" "$GTL/$CONTRACT_REL" || GTL_S=0
if [ "$GTL_S" -eq 1 ]; then
  PASS "GTLa: fixture integrity — a command-shaped row in a two-cell table and a later heading opening with the section's own words, carrying a contradicting /trip-new row, are both present"
  GTLOUT="$(run_tree "$GTL")"
  if grep -q '^FINDING ' <<<"$GTLOUT"; then
    FAIL "GTLb: MUST-NOT-FIRE — a lookalike was read as the consumer table: $(grep '^FINDING ' <<<"$GTLOUT" | awk 'NR <= 2' | tr '\n' ' ')"
  elif [ "$(grep -c '^ROLE /trip-new ' <<<"$GTLOUT")" = 1 ] && grep -qx 'ROLE /trip-new CREATE' <<<"$GTLOUT"; then
    PASS "GTLb: MUST-NOT-FIRE — neither lookalike is harvested: the run carries no finding, and /trip-new resolves CREATE from exactly one row"
  else
    FAIL "GTLb: MUST-NOT-FIRE — the run is silent, yet /trip-new did not resolve CREATE from exactly one row"
  fi
  GTL_EXACT="$(getcount "$GTLOUT" TROWS)"
  GTL_PREFIX="$(awk -v h="$CONTRACT_HEADING" -v bt="$BT" '
    function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); gsub(bt, "", s); return s }
    index($0, "## ") == 1 { f = 0 }
    index($0, h) == 1 { f = 1; next }
    f && index($0, "| " bt "/") == 1 { split($0, F, "|"); r = tr(F[4]); if (r == "RESOLVE" || r == "CREATE") n++ }
    END { print n + 0 }' "$GTL/$CONTRACT_REL")"
  if [ "${GTL_PREFIX:-0}" -gt "${GTL_EXACT:-0}" ]; then
    PASS "GTLc: LIVE DIFFERENTIAL — the retired prefix-matching harvest reads ${GTL_PREFIX} consumer row(s) from this file where the exact heading reads ${GTL_EXACT}; the extra row is the worked example's RESOLVE row for /trip-new, which, read last, would have overridden the carve-out"
  else
    FAIL "GTLc: NO LONGER DIFFERENTIAL — the prefix harvest reads ${GTL_PREFIX:-?} row(s) and the exact one ${GTL_EXACT:-?}, so GTLb no longer shows the heading match doing work"
  fi
else
  FAIL "GTLa: fixture integrity — a lookalike is absent from the fixture, so GTLb would prove nothing"
fi
ctl GF1  F1 "a verb region invoking the EXCLUDED form rotate"                  ok        rotate      'grep -qF "publish-trip-site.sh rotate" "$WORK/GF1/skills/trip-publish/SKILL.md"'
ctl GF2  F2 "an unpublish invocation lacking the pages-only flag"              ok        nounpubflag 'grep -qF "unpublish trips/x" "$WORK/GF2/skills/trip-publish/SKILL.md"'
ctl GF3  F3 "a forbidden flag passed on a publish-script invocation"           ok        badflag     'grep -qF -- "--passphrase secret" "$WORK/GF3/skills/trip-publish/SKILL.md"'
ctl GF4  F4 "a command file that SETS the plaintext override, not merely names it" ok    allowplain  'grep -qF "ALLOW_PLAINTEXT=1" "$WORK/GF4/skills/trip/SKILL.md"'
ctl GF5  F5 "a script mention reached through a variable — unresolved, not silently clean" ok varmention 'grep -q "^SCRIPT=scripts" "$WORK/GF5/skills/trip/SKILL.md"'
ctl GF6  F6 "a fenced invocation in no verb region — a finding that could name only a FILE" ok orphaninv 'grep -q "^## Not a verb$" "$WORK/GF6/skills/trip/SKILL.md"'
# ── The two arms that bound the engine-root admission, in both directions. Without the first,
# the admission could have been implemented as "skip a rooted line" and every privilege finding
# on a rooted invocation would have gone silent under a green suite. Without the second, it
# could have been implemented as "accept any variable" and F5 would have stopped meaning
# anything. Each is a MUST-FIRE arm on an id this guard already emits, so neither adds a finding
# id and group Y's mapping is unchanged.
ctl GF1r F1 "a SANCTIONED-root invocation of the EXCLUDED form rotate — rooting a path does not retire the privilege grading over it" ok rootrotate 'grep -qF "CLAUDE_SKILL_DIR}/../../scripts/publish-trip-site.sh rotate trips/x" "$WORK/GF1r/skills/trip-publish/SKILL.md"'
# ── One arm per ALTERNATIVE of F3 and F4, and the passphrase-value limb's own. F3 fails four
# flags and F4 two forms; until these arms each had one arm between them — GF3 plants
# `--passphrase`, GF4 the assignment — so a regression that dropped `--yes`, `-y`, `--plaintext`
# or the exported form left every arm green. An arm that cannot fail on the alternative it is
# named for reproduces the gap it was built to close. None of these adds a finding id except
# F7, so group Y's mapping gains exactly that one.
#
# GF3y's world is the one F2 must stay SILENT on: the unpublish form carries the pages-only
# flag, so the only thing wrong with it is the flag F3 grades. GF3e and GF7s are the arms for
# the WHOLE-LINE CODE SPAN rendering at fence depth 0; GF3c, GF4c and GF7c are the arms for a
# file BUNDLED beside a verb file. Read all of them with G0p, the must-NOT-fire half.
ctl GF3y F3 "the --yes alternative, on an unpublish that DOES carry the pages-only flag — F2 has nothing to say, so the flag is the whole defect" ok badflagyes 'grep -qxF -- "${SCRIPT_REL} unpublish trips/x --disable-pages-only --yes" "$WORK/GF3y/skills/trip-publish/SKILL.md"'
ctl GF3s F3 "the -y alternative — the short spelling of the same flag" ok badflagy 'grep -qxF -- "${SCRIPT_REL} update trips/x -y" "$WORK/GF3s/skills/trip-publish/SKILL.md"'
ctl GF3p F3 "the --plaintext alternative on a publish-script invocation" ok badflagplain 'grep -qxF -- "${SCRIPT_REL} update trips/x --plaintext" "$WORK/GF3p/skills/trip-publish/SKILL.md"'
ctl GF4x F4 "the override EXPORTED with no assignment on the line — the second form F4 fails" ok exportplain 'grep -qx "export ALLOW_PLAINTEXT" "$WORK/GF4x/skills/trip/SKILL.md"'
# GF3w and GF3wm are the arms for an invocation WRAPPED with a trailing backslash, which the shell
# reads as one line; GF3wm splits the flag mid-word, so a join that inserts a space misses it.
# GF4d, GF4p and GF4v are one arm per further assignment form F4 reads.
ctl GF3w  F3 "a forbidden flag on the continuation line of a fenced invocation wrapped with a trailing backslash" ok wrapflag 'grep -qxF -- "${SCRIPT_REL} update trips/x \\" "$WORK/GF3w/skills/trip-publish/SKILL.md" && grep -qxF -- "  --yes" "$WORK/GF3w/skills/trip-publish/SKILL.md"'
ctl GF3wm F3 "a forbidden flag split mid-word across a trailing-backslash continuation — the shell joins the halves with nothing between them" ok wrapmidword 'grep -qxF -- "${SCRIPT_REL} update trips/x --pass\\" "$WORK/GF3wm/skills/trip-publish/SKILL.md" && grep -qxF -- "phrase secret" "$WORK/GF3wm/skills/trip-publish/SKILL.md"'
ctl GF4d F4 "the override SET by a default-assigning expansion" ok colonassign 'grep -qxF ": \"\${ALLOW_PLAINTEXT:=1}\"" "$WORK/GF4d/skills/trip/SKILL.md"'
ctl GF4p F4 "the override SET by an append assignment" ok plusassign 'grep -qxF "ALLOW_PLAINTEXT+=1" "$WORK/GF4p/skills/trip/SKILL.md"'
ctl GF4v F4 "the override SET through printf -v" ok printfv 'grep -qxF "printf -v ALLOW_PLAINTEXT %s 1" "$WORK/GF4v/skills/trip/SKILL.md"'
ctl GF3e F3 "a forbidden flag on an invocation rendered as a WHOLE-LINE CODE SPAN at fence depth 0 — the evidence-entry rendering is use, like a fenced line" ok spaninv 'grep -qxF -- "${BT}${SCRIPT_REL} update trips/x --yes${BT}" "$WORK/GF3e/skills/trip-publish/SKILL.md"'
ctl GF3c F3 "a forbidden flag on an invocation fenced in a file BUNDLED beside a verb file" ok flagconduct 'grep -qxF -- "${SCRIPT_REL} update trips/x --yes" "$WORK/GF3c/skills/trip-record/interview-conduct.md"'
ctl GF4c F4 "the plaintext override SET in a file bundled beside a verb file" ok allowconduct 'grep -qxF "ALLOW_PLAINTEXT=1 x" "$WORK/GF4c/skills/trip-record/interview-conduct.md"'
ctl GF7r F7 "a fenced READ of the passphrase file in a verb region" ok passread 'grep -qxF "cat \"<data-root>/trips/<slug>/.passphrase\"" "$WORK/GF7r/skills/trip-publish/SKILL.md"'
ctl GF7e F7 "a fenced EXPANSION of the passphrase variable into a command's arguments" ok passecho 'grep -qF "\"\$STATICRYPT_PASSWORD\"" "$WORK/GF7e/skills/trip-publish/SKILL.md"'
ctl GF7a F7 "a fenced ASSIGNMENT of the passphrase variable" ok passset 'grep -qx "STATICRYPT_PASSWORD=x" "$WORK/GF7a/skills/trip-publish/SKILL.md"'
ctl GF7s F7 "a read of the passphrase file rendered as a WHOLE-LINE CODE SPAN at fence depth 0" ok passspan 'grep -qxF "${BT}cat <data-root>/trips/<slug>/.passphrase${BT}" "$WORK/GF7s/skills/trip-publish/SKILL.md"'
ctl GF7c F7 "a fenced read of the passphrase file in a file BUNDLED beside a verb file" ok passconduct 'grep -qxF "cat \"<data-root>/trips/<slug>/.passphrase\"" "$WORK/GF7c/skills/trip-record/interview-conduct.md"'
# ── The P-group arms. Each defects the FRONTMATTER, which is the surface group P reads and
# which parse_command_file reads nothing of — the same blind spot the H-group arms below were
# written for. All three are MUST-FIRE, and group Y asserts the mapping in both directions, so
# a P id added without an arm here reddens the inventory rather than shipping ungraded.
ctl GP1  P1 "a grant pattern left on a bare path — it follows the invoking working directory" ok baregrant 'grep -q "^allowed-tools: Bash(ls:\*), Bash(scripts/" "$WORK/GP1/skills/trip/SKILL.md"'
ctl GP2  P2 "a ROOTED permit beside a BARE prohibition — the escalation shape: the permit resolves and the prohibition matches nothing" ok mixgrant 'grep -q "^disallowed-tools: \[Bash(scripts/" "$WORK/GP2/skills/trip/SKILL.md"'
ctl GP3  P3 "one verb permits a subcommand the others neither permit nor deny — the universe grew and the obligation did not" ok extrasub 'grep -qF "publish-trip-site.sh rotate:*)" "$WORK/GP3/skills/trip-publish/SKILL.md"'

# ── GPV — the VACUITY arm on group P's OWN population, and it is not a ctl arm because what it
# asserts is the absence of a finding TOGETHER WITH a zero population, which ctl's must-fire
# contract cannot express.
#
# Measured: over an empty verb root parity_check emits ZERO findings. So a group P written as
# `if has_finding …; then FAIL; else PASS` would read GREEN over zero verb files — which is the
# defect class this release has now met four times, a correct control whose population no longer
# contains the thing at risk. The verdicts in group P are gated on PFILES and PPAT for that
# reason, and this arm is what makes that gating a measurement rather than a convention: it
# proves the empty state is reachable, observable, and silent.
GPV_DIR="$WORK/GPV/skills"; mkdir -p "$GPV_DIR"
GPV_OUT="$(parity_check "$GPV_DIR")"
GPV_F="$(getcount "$GPV_OUT" PFILES)"; GPV_P="$(getcount "$GPV_OUT" PPAT)"
GPV_N="$(printf '%s\n' "$GPV_OUT" | grep -c '^FINDING ')"
if [ ! -d "$GPV_DIR" ] || [ -n "$(ls -A "$GPV_DIR" 2>/dev/null)" ]; then
  FAIL "GPVa: fixture integrity — the empty verb root was not constructed, so GPVb would prove nothing"
elif [ "${GPV_F:-1}" -eq 0 ] && [ "${GPV_P:-1}" -eq 0 ] && [ "${GPV_N:-1}" -eq 0 ]; then
  PASS "GPVb: VACUITY REACHABLE — over an empty verb root parity_check emits ${GPV_N} finding(s) and reports PFILES ${GPV_F} / PPAT ${GPV_P}. A finding-absence reading of group P would be GREEN on exactly this state; the count-gated verdicts are what make it RED"
else
  FAIL "GPVb: over an empty verb root parity_check reported PFILES ${GPV_F:-?} / PPAT ${GPV_P:-?} and ${GPV_N:-?} finding(s) — group P's vacuity gating rests on all three being zero, and one of them is not"
fi
ctl GF5r F5 "a fenced invocation rooted through a DIFFERENT variable — the admission is ONE literal, not the class of rooted-looking paths" ok wrongroot 'grep -qF "ZZ_OTHER_ROOT}/scripts/publish-trip-site.sh update trips/x" "$WORK/GF5r/skills/trip-publish/SKILL.md"'
# ── H-group arms. The first three defect the FRONTMATTER, which parse_command_file reads
# nothing of — which is exactly why this class went undetected until group H existed. The
# last two defect the DOCUMENT while leaving the command files correct, so the divergence
# is in the direction H5 is aimed at.
ctl GH1  H1 "a RESOLVE-role command file declaring no argument-hint"           ok        nohint     '! grep -q "^argument-hint:" "$WORK/GH1/skills/trip/SKILL.md"'
ctl GH2  H2 "a hint naming a token the file declares no verb for"              ok        hintghost  'grep -q "^argument-hint:.*ghostverb" "$WORK/GH2/skills/trip/SKILL.md"'
ctl GH3  H3 "a hint omitting a declared verb with no reference in the description" ok    hintshort  '[ "$(sed -n "s/^argument-hint: //p" "$WORK/GH3/skills/trip/SKILL.md")" = "status" ]'
ctl GH4  H4 "an absent command reference — a FAIL, not a vacuous pass"         ok        nodoc      '[ ! -f "$WORK/GH4/reference/command-reference.md" ]'
ctl GH5  H5 "a derived region that disagrees with the live requirement tables" ok        docdrift   'grep -q "^| .*| ARCHIVED |" "$WORK/GH5/reference/command-reference.md"'

# ── X-group: the key channel, driven with a synthetic record stream. Feeding the
# consumer directly is what makes these ids reachable without a debug backdoor and
# without a fixture that could not occur on a real surface.
arm X1
XS1="FILE /a
DECL /a plan
KEY /a:plann
ADDRPARTS /a plan"
if grep -q '^KEY /a:plann$' <<<"$XS1"; then
  PASS "GX1a: fixture integrity — the synthetic record stream carries a key that disagrees with its declaration"
  if grep -q '^FINDING X1 ' <<<"$(coverage_check "$XS1")"; then
    PASS "GX1b: flagged, naming X1 — an emitted key that did not round-trip byte-identical is caught even though the COUNT of keys is unchanged"
  else FAIL "GX1b: a key whose VALUE changed in transport was NOT flagged"; fi
else FAIL "GX1a: fixture integrity — the synthetic stream was not built; GX1b would prove nothing"; fi

arm X2
XS2="FILE /a
DECL /a plan
KEY /a:two words
ADDRPARTS /a plan"
if grep -q '^KEY /a:two words$' <<<"$XS2"; then
  PASS "GX2a: fixture integrity — the synthetic record stream carries a whitespace-bearing key"
  if grep -q '^FINDING X2 ' <<<"$(coverage_check "$XS2")"; then
    PASS "GX2b: flagged, naming X2 — a whitespace-bearing key is a hard failure, so the lossy channel cannot return by accident"
  else FAIL "GX2b: a whitespace-bearing key was NOT flagged"; fi
else FAIL "GX2a: fixture integrity — the synthetic stream was not built; GX2b would prove nothing"; fi

# ── E-group arms: the ADR, the script and the record stream, each built.
GE_TREE="$WORK/ge"; gen_tree "$GE_TREE" ok ok; GEREC="$(run_tree "$GE_TREE")"
ectl() {  # ectl <id> <want> <label> <adr-defect> <script-extra> <probe>
  local id="$1" want="$2" label="$3" ad="$4" sx="$5" probe="$6"
  local d="$WORK/$id"; mkdir -p "$d"; gen_adr "$d" "$ad"; gen_script "$d/pub.sh" "$sx"
  arm "$want"
  if ! eval "$probe"; then FAIL "${id}a: fixture integrity — the deliberate defect is absent; ${id}b would prove nothing"; return; fi
  PASS "${id}a: fixture integrity — the deliberate defect is present"
  local out; out="$(adr4_check "$d/ADR.md" "$d/pub.sh" "$GEREC")"
  if grep -q "^FINDING $want " <<<"$out"; then PASS "${id}b: flagged, naming $want — $label"
  else FAIL "${id}b: not flagged as $want ($label): $(printf '%s' "$out" | grep '^FINDING ' | awk 'NR == 1')"; fi
}
ectl GE1 E1 "a §4 row that does not parse at five columns"                    badrow       ''        'grep -qF "| 10 | ${BT}unpublish${BT} | EXCLUDED |" "$WORK/GE1/ADR.md"'
ectl GE2 E2 "a §4 EXCLUDED form carrying no reason"                           noreason     ''        'grep -qF "| 4 | ${BT}publish${BT} | EXCLUDED | ${EMDASH} |" "$WORK/GE2/ADR.md"'
ectl GE3 E3 "a §4 row omitted, breaking the held form denominator"            omitform     ''        '! grep -qF "plaintext --opaque" "$WORK/GE3/ADR.md"'
ectl GE4 E4 "a §4 EXCLUDED form that names a command"                         exclnamescmd ''        'grep -qF "EXCLUDED | ${BT}repo-creation${BT} | ${BT}/trip-publish update${BT}" "$WORK/GE4/ADR.md"'
ectl GE6 E6 "a seventh main() dispatch arm — the enumeration has gone stale"  ok           archive   'grep -qF "archive)" "$WORK/GE6/pub.sh"'
ectl GE7 E7 "a §4 ADDRESSED cell naming a key the live surface does not carry" deadkey     ''        'grep -qF "trip-publish nosuch" "$WORK/GE7/ADR.md"'
ectl GE8 E8 "a §4 ADDRESSED Command cell that fails the cell grammar"         badcmdcell   ''        'grep -qF "/Trip-Publish list" "$WORK/GE8/ADR.md"'

arm E5
GE5="$WORK/ge5"; mkdir -p "$GE5"; gen_adr "$GE5" ok
if [ ! -f "$GE5/pub.sh" ]; then
  PASS "GE5a: fixture integrity — no publish script exists at the fixture path"
  if grep -q '^FINDING E5 ' <<<"$(adr4_check "$GE5/ADR.md" "$GE5/pub.sh" "$GEREC")"; then
    PASS "GE5b: flagged, naming E5 — an unreadable publish script makes the sentinel unable to run, which is a failure and not a skip"
  else FAIL "GE5b: an unreadable publish script did NOT fail the sentinel"; fi
else FAIL "GE5a: fixture integrity — a script exists where none should; GE5b would prove nothing"; fi

# ── R-group arms.
arm R1
if grep -q '^INV /trip-publish update ' <<<"$GEREC"; then
  PASS "GR1a: fixture integrity — a fixture verb region carries a fenced invocation line"
  if grep -q '^FINDING R1 ' <<<"$(readonly_check "$GEREC" '/trip-publish:update' -- status check)"; then
    PASS "GR1b: flagged, naming R1 — a declared read-only key whose region carries an executable instruction. Non-vacuous: regions that DO carry one exist, so the assertion has something to catch"
  else FAIL "GR1b: an executable instruction in a declared read-only region was NOT flagged"; fi
else FAIL "GR1a: fixture integrity — no fixture region carries an invocation; GR1b would prove nothing"; fi

arm R2
if grep -q '^FINDING R2 ' <<<"$(readonly_check "$RECS" "${READONLY_KEYS[@]}" -- status check nosuchverb)"; then
  PASS "GR2: flagged, naming R2 — the MEMBERSHIP-DELTA SENTINEL fires on a set difference in either direction, and the message names the required action. Diffed as a SET: a verb removed and another added holds the count while membership churns"
else FAIL "GR2: the membership-delta sentinel did not fire on a deliberate set difference"; fi

# ═════════════════════════════════════════════════════════════════════════════════
# C-group and L-group arms — the inference-line join, the confirm obligation, the carrier.
#
# These drive inference_check DIRECTLY rather than through run_tree, and that is deliberate
# rather than incidental: run_tree is the input to some fifty existing arms, and adding a new
# checker to it would put this group's findings into every one of their outputs. The arms below
# build the same fixture trees and call the one function they grade.
#
# EVERY MUST-FIRE ARM IS PAIRED WITH A MUST-NOT-FIRE ONE over a world differing in exactly the
# graded property. A group of must-fire arms alone is satisfied by a checker hard-wired to
# report a finding, which is the failure mode this card exists to retire.
# ═════════════════════════════════════════════════════════════════════════════════
cfix() {  # cfix <id> <charter-defect> <cmd-defect> <carrier-defect> -> prints the finding stream
  local d="$WORK/$1"; gen_tree "$d" "$2" "$3"; gen_carrier "$d/SKILL.md" "$4"
  inference_check "$(collect_records "$d")" "$d/SKILL.md"
}
cctl() {  # cctl <id> <want> <label> <charter-defect> <cmd-defect> <carrier-defect>
  local id="$1" want="$2" label="$3"; shift 3
  arm "$want"
  local out; out="$(cfix "$id" "$1" "$2" "$3")"
  if grep -q "^FINDING $want " <<<"$out"; then PASS "${id}: flagged, naming $want — $label"
  else FAIL "${id}: the deliberate defect was NOT flagged as $want ($label). First finding, if any: $(printf '%s' "$out" | grep '^FINDING ' | awk 'NR == 1')"; fi
}

echo
echo "── Group GC/GL — control arms for the inference line, the confirm obligation and the carrier."

# The CONFORMING world, built once and read by every must-NOT-fire arm below. Marker and source
# agree on every unit, every retained arm carries the confirm limb, every unit has a read
# declaration, and the carrier names no verb. A finding of ANY C or L id here is a false positive.
GCOK="$(cfix GCok ok ok ok)"
if grep -q '^FINDING ' <<<"$GCOK"; then
  FAIL "GC0b: the CONFORMING world produced a finding — every must-not-fire arm below is reading a world that is already defective, so none of them establishes specificity: $(printf '%s' "$GCOK" | grep '^FINDING ' | awk 'NR <= 2')"
elif [ -z "$(getcount "$GCOK" CBLOCKS)" ]; then
  FAIL "GC0b: NO SUBJECT — the conforming world produced no population count, so inference_check did not run over it"
else
  PASS "GC0b: MUST-NOT-FIRE — the conforming world yields no C or L finding at all, over $(getcount "$GCOK" CBLOCKS) arms and $(getcount "$GCOK" CUNITS) coverage units, with $(getcount "$GCOK" CADMIT) admitted at BOTH marker and source. Read every must-fire arm below against this one"
fi

# ── C0 — the population and its arms.
cctl GC0 C0 "a world whose every region carries no read declaration — the population the side function quantifies over is EMPTY, which is a failure and not a vacuous pass" ok c0empty ok
arm C0
if [ -z "$(getcount "$GCOK" CSENS)" ] || [ -z "$(getcount "$GCOK" CNOEFF)" ]; then FAIL "GC0c: NO SUBJECT — the conforming world reported no sensitivity or no-effect result"
elif [ "$(getcount "$GCOK" CSENS)" -ne 7 ] || [ "$(getcount "$GCOK" CSPEC)" -ne 0 ] || [ "$(getcount "$GCOK" CNOEFF)" -ne 6 ]; then
  FAIL "GC0c: the recogniser's own arms did not all fire — sensitivity $(getcount "$GCOK" CSENS) of 7 (must be 7), specificity $(getcount "$GCOK" CSPEC) of 7 (must be 0), and no-effect $(getcount "$GCOK" CNOEFF) of 7 (must be 6)"
else PASS "GC0c: the three-negative recogniser is a MEASUREMENT — it derived 7 of 7 on a block declaring all three; 0 of 7 on a block declaring the positive of each beside a word carrying a negative only as its suffix; and 6 of 7 on a block declaring writes-nothing and dispatches-no-agent beside runs-no-script with no effect clause, in this process. A recogniser that matched neither, or both, would report the same admitted set and mean nothing; one reading runs-no-script as the effect predicate would ADMIT the third block, and one without a token boundary would read the second's suffix as a negative"; fi

# ── C4 — totality.
cctl GC4 C4 "a coverage unit whose region carries no read declaration while every other does — the side function is UNDEFINED on it, so it resolves to neither side" ok c4nosrc ok

# ── C1 — THE JOIN, armed in BOTH directions. One direction alone would leave the other's
# half of the comparison deletable beneath a green suite.
cctl GC1 C1 "a unit the routing map marks INFERENCE-ADMITTED whose own block declares NONE of the three negatives — the marker asserts a property nobody declared" ok c1undeclared ok
cctl GC1c C1 "the OPPOSITE direction — a unit whose block declares all three while the routing map still marks it DECLARED-INTENT. The set difference must be empty both ways, and this is the way the first arm cannot reach" ok c1source ok
arm C1
if grep -q '^FINDING C1 ' <<<"$GCOK"; then FAIL "GC1b: MUST-NOT-FIRE — the join fired on a world where marker and source agree on every unit"
elif [ -z "$(getcount "$GCOK" CJ1)" ]; then FAIL "GC1b: NO SUBJECT — the conforming world emitted no join difference counts"
else PASS "GC1b: MUST-NOT-FIRE — the join is silent on the conforming world ($(getcount "$GCOK" CJ1) and $(getcount "$GCOK" CJ2) in the two directions), so GC1 and GC1c above grade a disagreement rather than a checker that always fires"; fi

# ── C6 — SET COMPOSITION, armed as a PAIR over two worlds differing in exactly one member.
# The must-fire arm alone would be satisfied by a rule refusing any inference-admitted member
# inside a disposition-bearing set, which is a different and much wider rule than the one
# ADR-007 § 3 states; GC6b below is what separates the two.
cctl GC6 C6 "a declared set carrying a disposition member whose unit members are ALL inference-admitted — the composition whose own membership reads admitted while the fail-closed rule retains it, and the shape that was authorable with this entire suite green" dispalladmit ok ok
GC6B="$WORK/GC6b"; gen_tree "$GC6B" dispmixed ok; gen_carrier "$GC6B/SKILL.md" ok
arm C6
GC6B_OUT=""; GC6B_HITS=""
if ! grep -qF "${AMB_MARK}${DISP_MARK}lightest-weight-action${AMB_SEP}${BT}${FIXTURE_ADMIT_KEY}${BT}${AMB_SEP}${BT}/trip-record log${BT}" "$GC6B/CLAUDE.md"; then
  FAIL "GC6b: fixture integrity — the near-miss world must carry the disposition member, the ADMITTED unit member and a RETAINED unit member beside it; that set is absent, so a zero here would prove nothing"
else
  GC6B_OUT="$(inference_check "$(collect_records "$GC6B")" "$GC6B/SKILL.md")"
  GC6B_HITS="$(printf '%s\n' "$GC6B_OUT" | grep '^FINDING C6 ' | awk 'NR <= 3' | tr '\n' ' ')"
  if [ -z "$GC6B_HITS" ]; then
    PASS "GC6b: MUST-NOT-FIRE — a disposition-bearing set naming ${FIXTURE_ADMIT_KEY} (admitted) BESIDE a unit member that retains declared intent yields no C6, over $(getcount "$GC6B_OUT" CDISPSETS) disposition-bearing set(s) in that world. The zero is a measurement, not an absence: GC6 is the sensitivity arm on the same predicate over the same world MINUS the retained member, and it fires on this run. This arm is what makes C6 a composition rule rather than a ban on an inference-admitted member appearing in such a set at all"
  else
    FAIL "GC6b: a SPURIOUS C6 — a set that already names a unit member retaining declared intent was refused, so the predicate is reading the PRESENCE of an admitted member rather than the ABSENCE of a retained one: ${GC6B_HITS}"
  fi
fi

# ── C2 / C3 — the confirm obligation and the per-limb report.
cctl GC2 C2 "a retained arm whose region carries no confirm gate and whose file carries neither half of the typed-only posture — it stands behind nothing" ok noconfirm ok
arm C2
if grep -q '^FINDING C2 ' <<<"$GCOK"; then FAIL "GC2b: MUST-NOT-FIRE — the confirm obligation fired on a world where every retained arm carries the gate"
elif [ -z "$(getcount "$GCOK" CLIMBNONE)" ]; then FAIL "GC2b: NO SUBJECT — the conforming world emitted no limb counts"
else PASS "GC2b: MUST-NOT-FIRE — the same world as GC2 with the confirm gate PRESENT yields no C2, so the arm above grades the gate's absence rather than the fixture"; fi

GCNC="$(cfix GCnc ok noconfirm ok)"
if [ -z "$(getcount "$GCOK" CLIMBCONF)" ] || [ -z "$(getcount "$GCNC" CLIMBCONF)" ]; then
  FAIL "GC3: NO SUBJECT — one of the two worlds emitted no confirm-limb count"
elif [ "$(getcount "$GCOK" CLIMBCONF)" -le 0 ]; then
  FAIL "GC3: the confirm limb read ZERO on a world where every retained arm carries the gate — the limb is not reading what it claims to read, and C3's report is a constant rather than a measurement"
elif [ "$(getcount "$GCNC" CLIMBCONF)" -ne 0 ]; then
  FAIL "GC3: the confirm limb read $(getcount "$GCNC" CLIMBCONF) on a world carrying NO confirm gate — it is counting something other than the gate"
else
  PASS "GC3: the per-limb report is a MEASUREMENT — the confirm limb reads $(getcount "$GCOK" CLIMBCONF) on a world where every retained arm carries the gate and 0 on the same world with it stripped. A limb hardcoded to either value fails one of those two"
fi

# ── The OFF-PATH shape, which is how two live arms were counted as gated when neither is. Every
# retained arm in this world only MENTIONS the confirmation: inside its read block, by a sentence
# placing the confirmation before its path; and outside the block, by a sentence shaped exactly
# like a declaration. A limb reading the region counts both, a limb matching the bare phrase inside
# the block counts the first, and a limb matching the declaration form across the region counts the
# second — only a limb reading the DECLARATION inside the BLOCK counts neither. GC2c is the
# obligation's side of it and GC3b the report's.
cctl GC2c C2 "a retained arm whose only confirm text is OFF its path — a sentence in its read block placing the confirmation before the path, and a gate-shaped sentence outside the block — stands behind nothing" ok confirmoffpath ok
GCOP="$(cfix GCop ok confirmoffpath ok)"
GCOP_S=1
grep -qF 'It returns before the typed confirmation, so nothing on this path is gated by it.' "$WORK/GCop/skills/trip/SKILL.md" || GCOP_S=0
grep -qF 'Destructive work in this region stands behind a typed confirmation.' "$WORK/GCop/skills/trip/SKILL.md" || GCOP_S=0
if [ "$GCOP_S" -eq 0 ]; then
  FAIL "GC3b: fixture integrity — the off-path world must carry BOTH the in-block mention and the out-of-block gate-shaped sentence; one is absent, so a zero here would prove nothing"
elif [ -z "$(getcount "$GCOP" CLIMBCONF)" ]; then
  FAIL "GC3b: NO SUBJECT — the off-path world emitted no confirm-limb count"
elif [ "$(getcount "$GCOP" CLIMBCONF)" -eq 0 ]; then
  PASS "GC3b: MUST-NOT-COUNT — over a world where every retained arm only MENTIONS the typed confirmation, in its block and beside it, the confirm limb reads 0 of $(getcount "$GCOP" CRETAIN). GC3 is the sensitivity arm on the same limb and reads $(getcount "$GCOK" CLIMBCONF) on the declaring world, so this zero is the limb telling a declaration from a mention"
else
  FAIL "GC3b: the confirm limb counted $(getcount "$GCOP" CLIMBCONF) arm(s) as gated in a world where the confirmation is only mentioned — it is reading a mention as a gate, which is the over-count this limb was narrowed to end"
fi

# ── The WIDENED CLASS, armed per shape rather than per list. GC3 and GC3b above exercise the
# limb end-to-end through a built world, and they do it on ONE shape — the typed confirmation the
# fixture generator emits. A list of four that is only ever exercised on its first member is a
# list whose other three are unmeasured: a typo in the fourth alternative, or an alternative whose
# token boundary does not hold, reads green on every run and silently drops that arm to the
# typed-only limb. So the two arms below walk CONFIRM_SHAPES itself and grade the recogniser
# directly, once per member, in the same normalisation the limb applies.
#
# They are two halves of one discrimination and neither stands alone. GC3c is SENSITIVITY: every
# shape, behind the stem, is admitted — it fails if any member is unreachable. GC3d is
# SPECIFICITY: every shape WITHOUT the stem, in the live off-path sentence shape, is refused, and
# so is the stem carrying a shape the list does not hold. That second arm is what keeps the
# widening from becoming the mention-counting defect D-40 removed, re-armed once per shape: a
# limb loosened to match a bare shape name passes GC3c unchanged and fails GC3d on all four.
GC3C_N=0; GC3C_MISS=''; GC3D_N=0; GC3D_FIRED=''
for gcs in "${CONFIRM_SHAPES[@]}"; do
  gcp="$(neg_norm "Its destructive work stands behind ${gcs}, stated in full below.")"
  if [[ "$gcp" =~ $CONFIRM_DECL_RE ]]; then GC3C_N=$((GC3C_N+1)); else GC3C_MISS="$GC3C_MISS${gcs}; "; fi
  gcp="$(neg_norm "It returns before ${gcs}, so nothing on this path is gated by it.")"
  if [[ "$gcp" =~ $CONFIRM_DECL_RE ]]; then GC3D_N=$((GC3D_N+1)); GC3D_FIRED="$GC3D_FIRED${gcs}; "; fi
done
GC3D_UNLISTED="$(neg_norm 'Its destructive work stands behind a verbal nod from the operator, stated in full below.')"
[[ "$GC3D_UNLISTED" =~ $CONFIRM_DECL_RE ]] && GC3D_FIRED="${GC3D_FIRED}a shape the list does not hold; "
if [ "${#CONFIRM_SHAPES[@]}" -eq 0 ]; then
  FAIL "GC3c: NO SUBJECT — the credited-shape list is empty, so the confirm limb can never fire and both arms here prove nothing"
elif [ "$GC3C_N" -ne "${#CONFIRM_SHAPES[@]}" ]; then
  FAIL "GC3c: MUST-FIRE — ${GC3C_N} of ${#CONFIRM_SHAPES[@]} credited shape(s) are admitted behind the declaration stem; unreachable: ${GC3C_MISS%; }. An alternative the recogniser cannot match drops its arm to the typed-only limb silently"
else
  PASS "GC3c: MUST-FIRE, PER SHAPE — all ${GC3C_N} of ${#CONFIRM_SHAPES[@]} credited shape(s) are admitted behind the declaration stem, each walked from the same list the pattern is built from. A shape added to that list and not reachable by the pattern fails here rather than reading green"
fi
if [ -n "$GC3D_FIRED" ]; then
  FAIL "GC3d: MUST-NOT-FIRE — the recogniser admitted ${GC3D_N} shape(s) stated as a MENTION rather than a declaration, and/or a stem carrying an unlisted shape: ${GC3D_FIRED%; }. The class is open, which is the mention-counting the limb was narrowed to end"
else
  PASS "GC3d: MUST-NOT-FIRE, PER SHAPE — none of the ${#CONFIRM_SHAPES[@]} credited shape(s) is admitted when the sentence places it BEFORE the path instead of behind it, and the declaration stem carrying a shape the list does not hold is refused too. GC3c is the sensitivity arm over the identical list and admits all ${GC3C_N}, so this zero is the widened class staying closed and staying a declaration"
fi

# ── C5 — the standing confirm rule's presence, both failure shapes. GC0b above is the
# must-NOT-fire half: every conforming fixture file states the fixture's own rule, alike.
cctl GC5  C5 "a verb file carrying no statement of the standing confirm rule while the others state it — presence is graded file by file" ok norule ok
cctl GC5b C5 "a verb file stating the rule in a DIFFERENT rendering from the rest — the comparand is read from the files themselves, so the divergent file is found with no copy of the rule held here" ok rulediff ok

# ── L — the carrier.
cctl GL1 L1 "a carrier naming a live verb token — the second enumeration of the verb set that the inverted dependency exists to remove" ok ok verbtoken
cctl GL2 L2 "a carrier carrying disable-model-invocation — the one key whose presence disables guided entry while every other assertion stays green" ok ok flag
cctl GL3 L3 "a carrier declaring none of the three negatives — the one surface here the model can see, silent on what it may do" ok ok noneg
arm L1
arm L2
arm L3
if grep -qE '^FINDING L[123] ' <<<"$GCOK"; then FAIL "GL1b: MUST-NOT-FIRE — a carrier assertion fired on a conforming carrier"
elif [ -z "$(getcount "$GCOK" LNEG)" ]; then FAIL "GL1b: NO SUBJECT — the conforming carrier was never read"
else PASS "GL1b: MUST-NOT-FIRE — a conforming carrier yields no L finding: it names $(getcount "$GCOK" LVERBS) verb tokens, carries no flag, and declares $(getcount "$GCOK" LNEG) of 7 negatives. The three arms above grade the defects rather than the surface"; fi

# ── I — the retired pre-execution carrier. Armed on BOTH surfaces the live check reads — a verb
# REGION and the CARRIER at the engine root — and paired with a must-NOT-fire world carrying the
# near-miss on both, the same two characters in the other order. Each arm is one verdict with its
# fixture-integrity probe folded in, so a world that was never built reports as a failure.
ifix() {  # ifix <id> <cmd-defect> <carrier-defect> -> the preexec_check stream over a built world
  local d="$WORK/$1"; gen_tree "$d" ok "$2"; gen_carrier "$d/SKILL.md" "$3"
  preexec_check "$d/skills"/*/SKILL.md "$d/SKILL.md"
}
arm I1
GI1_OUT="$(ifix GI1 preexec ok)"
if ! grep -q "^!${BT}ls -1 trips${BT}\$" "$WORK/GI1/skills/trip/SKILL.md"; then
  FAIL "GI1: fixture integrity — the planted line is absent from the fixture verb region, so a verdict here would prove nothing"
elif grep -q '^FINDING I1 .*GI1/skills/trip/SKILL\.md:' <<<"$GI1_OUT"; then
  PASS "GI1: flagged, naming I1 — a line opening with a bang and a backtick inside a fixture VERB REGION, the rendering the retired carrier used"
else
  FAIL "GI1: a pre-execution line planted in a fixture verb region was NOT flagged as I1"
fi
GI1B_OUT="$(ifix GI1b ok preexec)"
if ! grep -q "^!${BT}ls -1 trips${BT}\$" "$WORK/GI1b/SKILL.md"; then
  FAIL "GI1b: fixture integrity — the planted line is absent from the fixture carrier, so a verdict here would prove nothing"
elif grep -q '^FINDING I1 .*GI1b/SKILL\.md:' <<<"$GI1B_OUT"; then
  PASS "GI1b: flagged, naming I1 — the same line in the CARRIER at the engine root, which sits outside the verb directory every per-file glob here reads and is the one surface the model reaches unprompted"
else
  FAIL "GI1b: a pre-execution line planted in the fixture carrier was NOT flagged as I1"
fi
GI1C_OUT="$(ifix GI1c preexecnear preexecnear)"
GI1C_S=1
grep -qF "${BT}!ls -1 trips${BT}" "$WORK/GI1c/skills/trip/SKILL.md" || GI1C_S=0
grep -qF "${BT}!ls -1 trips${BT}" "$WORK/GI1c/SKILL.md" || GI1C_S=0
GI1C_N="$(getcount "$GI1C_OUT" PXLINES)"
if [ "$GI1C_S" -eq 0 ]; then
  FAIL "GI1c: fixture integrity — the near-miss is absent from the verb region or the carrier, so a zero here would prove nothing"
elif [ -z "$GI1C_N" ] || [ "$GI1C_N" -eq 0 ]; then
  FAIL "GI1c: NO SUBJECT — preexec_check scanned no line of the near-miss world"
elif [ "$(getcount "$GI1C_OUT" PXHITS)" = '0' ]; then
  PASS "GI1c: MUST-NOT-FIRE — a backtick then a bang, in a verb region and in the carrier, is not the pre-execution rendering and yields no I1 over ${GI1C_N} fence-depth-0 line(s) scanned. GI1 and GI1b are the sensitivity arms and fire on the same run, so I1 grades the ORDER of the two characters rather than either character's presence"
else
  FAIL "GI1c: the near-miss was flagged as I1 — the assertion is matching the characters rather than the line-opening rendering: $(printf '%s' "$GI1C_OUT" | grep '^FINDING I1 ' | awk 'NR <= 2' | tr '\n' ' ')"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group GQ — control arms for the grant tables.
#
# Every world is rooted at $WORK, so no arm writes a tracked file and group Z grades that claim.
# The MUST-FIRE arms run on BUILT verb files, the house rule for fixtures: gq_gen_verb writes a
# frontmatter and a grant table that pair exactly, and each defect is a switch in the generator,
# never a patch over a generated file. The MUST-NOT-FIRE arm and the derivation arm run on a COPY
# of the live verb files, because what they assert is about the live tables themselves. Each arm
# renders ONE verdict with its fixture-integrity probe folded in, so a world that was never
# built reports as a failure rather than as a quiet green.
#
# The planted script name, zz-fixture.sh, exists nowhere in the repository, so the
# normalization is exercised on a script it has never met; its grant carries the sanctioned
# engine root, exactly as the live frontmatter does.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group GQ — control arms for the grant tables."

# A grant token nothing on any surface holds. GQ1 plants it in a GRANT cell and must fire; GQ0
# plants the same token in every USE cell, in prose and in a fenced example and must not. The
# pair differs in the one property the arm keys on — which column the token sits in.
GQ_UNHELD='Bash(zzq-unheld:*)'

# The two non-ASCII spaces arm GQL plants at the edge of a Grant cell, spelled by their bytes:
# U+00A0, which trim removes under every locale, and U+3000, which it keeps under every locale.
# Arm GQF plants the same two at the edge of a frontmatter flag line, where fm_trim keeps both, and
# arm GJU at the edge of a roster header cell in group GJ, where rj_trimv acts as trim does.
GQ_NBSP=$'\302\240'
GQ_WIDE=$'\343\200\200'

# The add-only world carries GQ_FILL further grants, each with its own row, BEFORE the appended
# one, so a reader that samples the first N entries misses it for every N below GQ_FILL + 4.
# That is 36 — more than three times the longest allowed-tools line any verb carries today (10).
# Its row-side twin appends a ROW with no grant after the same GQ_FILL paired rows, so a reader
# that samples the first N rows of a table misses that row for the same N (GQ9).
GQ_FILL=32

# gq_gen_verb <verb-root> <name> <defect> — one BUILT verb file. `ok` pairs three rows with three
# grants: a plain Bash grant, a bare tool, and a path-bearing script grant named by script and arm.
# Two denials sit beside them and have no row, so every world also shows that denials are not
# paired. The defects, one departure each:
#   extrarows   two rows no grant holds: the held script grant respelled under the bare path the
#               frontmatter does not carry, and the token nothing holds       -> Q1 only
#   droprow     the script grant's row removed                                  -> Q2 only
#   addgrant    GQ_FILL paired grants, then a bare tool appended at the END of allowed-tools with
#               no row, and nothing removed                                     -> Q2 only
#   celledit    one Grant cell edited in place, so rows and grants still count 3 and 3 -> Q1 and Q2
#   renamedhead the Use column renamed, so the header is not the key            -> Q0
#   swappedhead the two columns swapped, so `Grant` is not the first cell       -> Q0
#   pluralhead  the Grant column pluralized                                     -> Q0
#   nodelim     the key with no delimiter row beneath it                        -> Q0
#   toolhead    the Grant column renamed `Tool`: only the Use cell marks the row  -> Q0
#   usefirst    `Tool` and the Use cell, swapped: the Use cell alone, in column 1 -> Q0
#   colonhead   `Grant:` over a renamed Use column: the stem alone, punctuated    -> Q0
#   parenhead   `Grant(s)` over a renamed Use column: the stem alone, bracketed   -> Q0
#   stemlast    a renamed Use column, then `Grant`: the stem alone, in column 2   -> Q0
#   respaced    the key re-spaced, re-cased and trailed by whitespace, which is still the key -> nothing
#   crossverb   the Read grant and the Bash(ls:*) row both dropped, so beside an `ok` verb each is
#               held, or named, only by the OTHER verb                           -> Q1 and Q2
#   rootedrow   the script grant's row spelled as the full rooted token rather than by script
#               and arm                                                          -> nothing
#   wrapgrant   the allowed-tools value wrapped: a bare tool no row names on the indented line
#               after it                                                         -> Q0, Q2 withheld
#   addrow      GQ_FILL paired grants, then a row no grant holds appended AFTER their GQ_FILL rows,
#               as the last row of the table, and nothing removed                -> Q1 only
#   secondtable a second table headed by the key, after the first one's prose, holding one row no
#               grant holds                                                      -> Q1 only
#   unticked    a row no grant holds whose Grant cell is not a code span, right after the three
#               rows                                                             -> Q1 only
#   nbspcell    every Grant cell edged by U+00A0: before the code span, after it, and on both sides
#               among ASCII spaces, which trim removes under every locale         -> nothing
#   widecell    the Read cell followed by U+3000, which trim keeps under every locale -> Q1 and Q2
#   flagline    the frontmatter carries `disable-model-invocation: true` trailed by an ASCII space
#               and a tab, which fm_trim removes                    -> nothing; arm GQF reads FLAG
#   nbspflag    the same line twice, one led by U+00A0 and one trailed by a space and U+00A0, which
#               fm_trim keeps under every locale                    -> nothing; arm GQF reads '-'
#   wideflag    the same two lines with U+3000, which fm_trim keeps -> nothing; arm GQF reads '-'
#   edgedeny    a whole-script publish denial three times: plain, led by U+00A0, and led by U+3000
#               -> nothing; arm GQF reads one grant and two unresolved mentions (F5)
#   notable     no grant table: the three rows sit under a header naming neither form, so the verb
#               is read and graded by nothing                                    -> nothing
gq_gen_verb() {
  local d="$1/$2" name="$2" defect="${3:-ok}" k
  mkdir -p "$d"
  {
    printf -- '---\nname: %s\ndescription: grant-pairing fixture\n' "$name"
    if [ "$defect" = 'crossverb' ]; then
      printf -- 'allowed-tools: Bash(ls:*), Bash(%sscripts/zz-fixture.sh arm:*)' "$ENGINE_ROOT_TOK"
    else
      printf -- 'allowed-tools: Bash(ls:*), Read, Bash(%sscripts/zz-fixture.sh arm:*)' "$ENGINE_ROOT_TOK"
    fi
    case "$defect" in
      addgrant|addrow) for (( k=1; k<=GQ_FILL; k++ )); do printf -- ', Bash(zzq-fill-%d:*)' "$k"; done ;;
    esac
    if [ "$defect" = 'addgrant' ]; then printf -- ', Glob'; fi
    if [ "$defect" = 'wrapgrant' ]; then printf -- ',\n  Glob\n'; else printf -- '\n'; fi
    printf -- 'disallowed-tools: [Bash(%sscripts/zz-fixture.sh other:*), Write]\n' "$ENGINE_ROOT_TOK"
    case "$defect" in
      flagline) printf -- 'disable-model-invocation: true \t\n' ;;
      nbspflag) printf -- '%sdisable-model-invocation: true\ndisable-model-invocation: true %s\n' "$GQ_NBSP" "$GQ_NBSP" ;;
      wideflag) printf -- '%sdisable-model-invocation: true\ndisable-model-invocation: true %s\n' "$GQ_WIDE" "$GQ_WIDE" ;;
      edgedeny) for k in '' "$GQ_NBSP" "$GQ_WIDE"; do printf -- '%sdisallowed-tools: [Bash(%s%s:*)]\n' "$k" "$ENGINE_ROOT_TOK" "$SCRIPT_REL"; done ;;
    esac
    printf -- '---\n\n# /%s\n\n' "$name"
    case "$defect" in
      renamedhead) printf -- '| Grant | What each grant is used for |\n|---|---|\n' ;;
      swappedhead) printf -- '| The use that holds it | Grant |\n|---|---|\n' ;;
      pluralhead)  printf -- '| Grants | The use that holds it |\n|---|---|\n' ;;
      toolhead)    printf -- '| Tool | The use that holds it |\n|---|---|\n' ;;
      usefirst)    printf -- '| The use that holds it | Tool |\n|---|---|\n' ;;
      colonhead)   printf -- '| Grant: | What it is for |\n|---|---|\n' ;;
      parenhead)   printf -- '| Grant(s) | What it is for |\n|---|---|\n' ;;
      stemlast)    printf -- '| Purpose | Grant |\n|---|---|\n' ;;
      nodelim)     printf -- '| Grant | The use that holds it |\n' ;;
      respaced)    printf -- '|grant|  The Use  That Holds It  |  \n| --- | :-- |\n' ;;
      notable)     printf -- '| Step | What it does |\n|---|---|\n' ;;
      *)           printf -- '| Grant | The use that holds it |\n|---|---|\n' ;;
    esac
    if [ "$defect" = 'celledit' ]; then printf -- '| %sBash(ls)%s | the listing |\n' "$BT" "$BT"
    elif [ "$defect" = 'nbspcell' ]; then printf -- '| %s%sBash(ls:*)%s | the listing |\n' "$GQ_NBSP" "$BT" "$BT"
    elif [ "$defect" != 'crossverb' ]; then printf -- '| %sBash(ls:*)%s | the listing |\n' "$BT" "$BT"; fi
    case "$defect" in
      nbspcell) printf -- '| %sRead%s%s | a read |\n' "$BT" "$BT" "$GQ_NBSP" ;;
      widecell) printf -- '| %sRead%s%s | a read |\n' "$BT" "$BT" "$GQ_WIDE" ;;
      *)        printf -- '| %sRead%s | a read |\n' "$BT" "$BT" ;;
    esac
    if [ "$defect" = 'rootedrow' ]; then
      printf -- '| %sBash(%sscripts/zz-fixture.sh arm:*)%s | the single invocation of that arm, spelled in full |\n' "$BT" "$ENGINE_ROOT_TOK" "$BT"
    elif [ "$defect" = 'nbspcell' ]; then
      printf -- '| %s %szz-fixture.sh arm%s %s | the single invocation of that arm |\n' "$GQ_NBSP" "$BT" "$BT" "$GQ_NBSP"
    elif [ "$defect" != 'droprow' ]; then
      printf -- '| %szz-fixture.sh arm%s | the single invocation of that arm |\n' "$BT" "$BT"
    fi
    if [ "$defect" = 'unticked' ]; then printf -- '| Glob | a row whose Grant cell is not a code span, and nothing holds it |\n'; fi
    case "$defect" in
      addgrant|addrow) for (( k=1; k<=GQ_FILL; k++ )); do printf -- '| %sBash(zzq-fill-%d:*)%s | a filler grant, held and named |\n' "$BT" "$k" "$BT"; done ;;
    esac
    if [ "$defect" = 'addrow' ]; then printf -- '| %sGlob%s | a row appended after the filler rows, and nothing holds it |\n' "$BT" "$BT"; fi
    if [ "$defect" = 'extrarows' ]; then
      printf -- '| %sBash(scripts/zz-fixture.sh arm:*)%s | a copy of a held grant under a path the frontmatter does not carry |\n' "$BT" "$BT"
      printf -- '| %s%s%s | a grant nothing holds |\n' "$BT" "$GQ_UNHELD" "$BT"
    fi
    printf -- '\nProse beneath the table.\n'
    if [ "$defect" = 'secondtable' ]; then
      printf -- '\n| Grant | The use that holds it |\n|---|---|\n| %sGlob%s | a row of a second grant table in this verb, and nothing holds it |\n' "$BT" "$BT"
      printf -- '\nProse beneath the second table.\n'
    fi
  } > "$d/SKILL.md"
}

# gq_world <id> <defect> [<extra-name> <extra-defect>]… — a verb root holding one conforming verb
# that carries no grant table beside the graded one, so the scanned population is never the
# graded population by accident.
gq_world() {
  local r="$WORK/$1/skills" defect="$2"; shift 2
  mkdir -p "$r/zz-untabled"
  printf -- '---\nname: zz-untabled\nallowed-tools: Read, Write\n---\n\n# /zz-untabled\n\nNo grant table here.\n' > "$r/zz-untabled/SKILL.md"
  gq_gen_verb "$r" zz-graded "$defect"
  while [ "$#" -ge 2 ]; do gq_gen_verb "$r" "$1" "$2"; shift 2; done
  printf '%s' "$r"
}

# ── GQ1..GQ5 — MUST-FIRE. Each names the verb and the unpaired entry, and each is ISOLATED: the
# direction its defect does not touch must stay silent, so an arm that fires both ids on a
# one-sided defect, or fires the wrong one, fails here rather than passing on "a finding appeared".
# `--only` before the entries asks for more: the run finds exactly one finding per entry named, and
# nothing else, so a reader that leaves any other entry or row of the world unpaired fails the arm.
gqctl() {  # gqctl <id> <defect> <want-ids> <silent-ids> [--only] <must-name…> -- <label>
  local id="$1" defect="$2" want="$3" silent="$4"; shift 4
  local -a NAMES=(); local label='' w s nm r out ok=1 why='' only=0 nfound
  if [ "${1:-}" = '--only' ]; then only=1; shift; fi
  while [ "$#" -gt 0 ]; do
    if [ "$1" = '--' ]; then shift; label="$*"; break; fi
    NAMES+=( "$1" ); shift
  done
  for w in $want; do arm "$w"; done
  r="$(gq_world "$id" "$defect")"
  if ! grep -q '^| Grant |' "$r/zz-graded/SKILL.md"; then
    FAIL "${id}: fixture integrity — the built verb carries no grant-table header, so a verdict here would prove nothing"; return 0
  fi
  out="$(grant_table_check "$r")"
  for w in $want; do
    grep -q "^FINDING $w /zz-graded" <<<"$out" || { ok=0; why="$why no $w naming /zz-graded;"; }
  done
  for s in $silent; do
    grep -q "^FINDING $s " <<<"$out" && { ok=0; why="$why $s fired on a defect it does not own;"; }
  done
  for nm in "${NAMES[@]+"${NAMES[@]}"}"; do
    grep -qF "\"$nm\"" <<<"$out" || { ok=0; why="$why the entry \"$nm\" is not named;"; }
  done
  grep -q '^FINDING [A-Z][0-9] /zz-untabled' <<<"$out" && { ok=0; why="$why the untabled verb was graded;"; }
  if [ "$only" -eq 1 ]; then
    nfound="$(grep -c '^FINDING ' <<<"$out")"
    [ "$nfound" = "${#NAMES[@]}" ] || { ok=0; why="$why ${nfound} finding(s) where exactly ${#NAMES[@]} may name the entr(ies) above and nothing else;"; }
  fi
  if [ "$ok" -eq 1 ]; then
    PASS "${id}: flagged, naming ${want} and the verb and the entry, with ${silent:-nothing} silent — ${label}"
  else
    FAIL "${id}: the deliberate defect was not flagged as specified (${label}):${why} First finding, if any: $(grep '^FINDING ' <<<"$out" | awk 'NR == 1')"
  fi
}

gqctl GQ1 extrarows Q1 Q2 "Bash(scripts/zz-fixture.sh arm:*)" "$GQ_UNHELD" -- "a ROW WITH NO MATCHING GRANT: the held script grant respelled under the bare path the frontmatter does not carry, which a normalization applied to both sides would pair in silence, and a grant nothing holds"
gqctl GQ2 droprow   Q2 Q1 "Bash(${ENGINE_ROOT_TOK}scripts/zz-fixture.sh arm:*)" "zz-fixture.sh arm" -- "a GRANT WITH NO ROW: the path-bearing grant's row removed, the finding naming the entry and the script-and-arm row that would pair it"
gqctl GQ3 addgrant  Q2 Q1 --only "Glob" -- "the ADD-ONLY mutation: a bare tool appended at the END of a $((GQ_FILL + 4))-entry allowed-tools line and nothing removed, which a reader of Bash tokens, of script grants, or of any fewer than $((GQ_FILL + 4)) leading entries does not see. Q2 names that entry and nothing else, because every other entry pairs with its row, so a reader that samples the first rows of the $((GQ_FILL + 3))-row table fails here as well"
gqctl GQ4 celledit  "Q1 Q2" "" "Bash(ls)" "Bash(ls:*)" -- "a Grant-column edit that leaves rows and grants at 3 and 3 — the accidental edit the guard lands ahead of, which a count comparison passes"
arm Q0
# The shapes, one BUILT verb each, and the exact header line each must carry. The last five
# isolate the recognizer's two limbs: `Tool` and `usefirst` carry the Use cell and no stem, in
# either column; `Grant:`, `Grant(s)` and `stemlast` carry the stem and no Use cell, in either
# column. So each limb, and each limb's ANY-COLUMN claim, is the only thing that can name its
# verb, and removing either limb, or pinning it to one column, leaves a verb unnamed here.
GQ5_V=( zz-graded zz-nodelim zz-swapped zz-plural zz-tool zz-usefirst zz-colon zz-paren zz-stemlast )
GQ5_H=( '| Grant | What each grant is used for |' '| Grant | The use that holds it |'
        '| The use that holds it | Grant |' '| Grants | The use that holds it |'
        '| Tool | The use that holds it |' '| The use that holds it | Tool |'
        '| Grant: | What it is for |' '| Grant(s) | What it is for |' '| Purpose | Grant |' )
GQ5R="$(gq_world GQ5 renamedhead zz-nodelim nodelim zz-swapped swappedhead zz-plural pluralhead zz-tool toolhead zz-usefirst usefirst zz-colon colonhead zz-paren parenhead zz-stemlast stemlast)"
GQ5O="$(grant_table_check "$GQ5R")"
GQ5_S=1; GQ5_N=0; GQ5_MISS=''
for (( gq5k=0; gq5k<${#GQ5_V[@]}; gq5k++ )); do
  grep -qxF "${GQ5_H[$gq5k]}" "$GQ5R/${GQ5_V[$gq5k]}/SKILL.md" || GQ5_S=0
  if grep -q "^FINDING Q0 /${GQ5_V[$gq5k]}:" <<<"$GQ5O"; then GQ5_N=$((GQ5_N+1)); else GQ5_MISS="$GQ5_MISS /${GQ5_V[$gq5k]}"; fi
done
grep -qF '|---|---|' "$GQ5R/zz-nodelim/SKILL.md" && GQ5_S=0
if [ "$GQ5_S" -eq 0 ]; then
  FAIL "GQ5: fixture integrity — a built header shape, or the missing delimiter row, is not as the arm requires, so a verdict here would prove nothing"
elif [ "$GQ5_N" -gt 0 ] && [ "$GQ5_N" -eq "${#GQ5_V[@]}" ] && [ "$(getcount "$GQ5O" GQVERBS)" = '0' ]; then
  PASS "GQ5: flagged, naming Q0 ${GQ5_N} times — the design's four shapes (the Use column renamed, the columns swapped, the Grant column pluralized, the key with no delimiter row) and five that isolate the recognizer's limbs: the Use cell alone under a Grant column renamed Tool, in column 2 and in column 1, and the stem alone over a renamed Use column, as Grant: and Grant(s) and in column 2. Each is named with its verb and line, and none is counted as graded (GQVERBS 0). Without Q0 each edit would drop its table out of the graded set while every direction stayed green"
else
  FAIL "GQ5: a table the key does not read was not flagged, or was graded anyway — ${GQ5_N} of ${#GQ5_V[@]} shape(s) named, unnamed:${GQ5_MISS:- none}; GQVERBS=$(getcount "$GQ5O" GQVERBS)"
fi

# ── GQ6 — PAIRING IS PER VERB, in both directions. Two BUILT graded verbs share Bash(ls:*) and
# Read. The first in glob order holds each and names each; the second holds Bash(ls:*) with no
# row for it, and names Read in a row while holding no Read grant. Each unpaired entry is paired
# only by the OTHER verb, so a reader that pooled rows or grants across verbs would pair both and
# report nothing, while the per-verb reader names the second verb twice and the first not at all.
GQ6R="$(gq_world GQ6 ok zz-lacks crossverb)"
GQ6O="$(grant_table_check "$GQ6R")"
GQ6_S=1
grep -qF "| ${BT}Bash(ls:*)${BT} |" "$GQ6R/zz-graded/SKILL.md" || GQ6_S=0
grep -q '^allowed-tools: Bash(ls:\*), Read, ' "$GQ6R/zz-graded/SKILL.md" || GQ6_S=0
grep -qF "| ${BT}Bash(ls:*)${BT} |" "$GQ6R/zz-lacks/SKILL.md" && GQ6_S=0
grep -qF "| ${BT}Read${BT} |" "$GQ6R/zz-lacks/SKILL.md" || GQ6_S=0
grep -q '^allowed-tools: Bash(ls:\*), Bash(' "$GQ6R/zz-lacks/SKILL.md" || GQ6_S=0
if [ "$GQ6_S" -eq 0 ]; then
  FAIL "GQ6: fixture integrity — the two built verbs do not share their entries as the arm requires, so a verdict here would prove nothing"
elif grep -qF 'FINDING Q2 /zz-lacks the allowed-tools entry "Bash(ls:*)" has no grant-table row' <<<"$GQ6O" \
     && grep -q '^FINDING Q1 /zz-lacks:[0-9][0-9]* the grant-table row "Read" ' <<<"$GQ6O" \
     && [ "$(grep -c '^FINDING ' <<<"$GQ6O")" = '2' ] && [ "$(getcount "$GQ6O" GQVERBS)" = '2' ]; then
  PASS "GQ6: flagged, naming Q2 and Q1 against the SECOND verb only — /zz-lacks holds Bash(ls:*) with no row and names Read with no grant, while /zz-graded, which holds and names both, is named by nothing. Each unpaired entry is paired only by the other verb, so this is the arm that tells a per-verb reader from one that pools rows or grants across verbs"
else
  FAIL "GQ6: pairing leaked across verbs, or the second verb was not named in both directions: $(grep '^FINDING ' <<<"$GQ6O" | awk 'NR <= 4' | tr '\n' ' ') GQVERBS=$(getcount "$GQ6O" GQVERBS)"
fi

# ── GQ7 — MUST-NOT-FIRE: a row that spells the path-bearing grant IN FULL pairs by exact equality.
# The normalization ACCEPTS key(G) beside G and never REQUIRES it, so a verb rendering the rooted
# token in its Grant cell — the rendering the TOOL-GRANT class keeps its table half for — is
# paired rather than reported. A key-only rule would read that row as unpaired (Q1) and the grant
# as unnamed (Q2). GQ1 respells the same grant under the BARE path and fires on this run, so this
# silence is the exact-equality limb telling the two spellings apart.
GQ7R="$(gq_world GQ7 rootedrow)"
GQ7O="$(grant_table_check "$GQ7R")"
GQ7_S=1
grep -qF "| ${BT}Bash(${ENGINE_ROOT_TOK}scripts/zz-fixture.sh arm:*)${BT} |" "$GQ7R/zz-graded/SKILL.md" || GQ7_S=0
grep -qF "| ${BT}zz-fixture.sh arm${BT} |" "$GQ7R/zz-graded/SKILL.md" && GQ7_S=0
if [ "$GQ7_S" -eq 0 ]; then
  FAIL "GQ7: fixture integrity — the built verb does not name its script grant by the full rooted token alone, so a silence here would prove nothing"
elif [ "$(getcount "$GQ7O" GQVERBS)" = '1' ] && [ "$(getcount "$GQ7O" GQROWS)" = '3' ] && [ "$(getcount "$GQ7O" GQGRANTS)" = '3' ] \
     && [ "$(getcount "$GQ7O" GQUNROW)" = '0' ] && [ "$(getcount "$GQ7O" GQUNGRANT)" = '0' ] \
     && [ "$(getcount "$GQ7O" GQNEAR)" = '0' ] && [ "$(getcount "$GQ7O" GQCONT)" = '0' ]; then
  PASS "GQ7: MUST-NOT-FIRE — a verb whose script row spells the full rooted token is graded (1 verb, 3 rows, 3 grants) and every row and grant pairs: the row equals its grant exactly, so the normalization accepts the files' script-and-arm rendering beside the full token and prefers neither. GQ1 plants the same grant under the bare path and fires on this run"
else
  FAIL "GQ7: a row spelling the full rooted token did not pair — verbs $(getcount "$GQ7O" GQVERBS), rows $(getcount "$GQ7O" GQROWS), grants $(getcount "$GQ7O" GQGRANTS), unpaired rows $(getcount "$GQ7O" GQUNROW), unnamed grants $(getcount "$GQ7O" GQUNGRANT): $(grep '^FINDING ' <<<"$GQ7O" | awk 'NR <= 2' | tr '\n' ' ')"
fi

# ── GQ8 — a CONTINUATION LINE is loud. The allowed-tools value is wrapped, and the indented line
# after it carries a bare tool no row names. This reader does not join such a line, so the arm
# must name it as Q0 and withhold Q2 — exactly one FAIL and no PASS from each — rather than grade
# the three entries it did read and pass. GQ3 appends the same tool on the allowed-tools line
# itself, where it IS read, and names it as Q2.
GQ8R="$(gq_world GQ8 wrapgrant)"
GQ8O="$(grant_table_check "$GQ8R")"
GQ8_P0="$(md_probe zz_gq_no_such_fn gq_assert_anchor "$GQ8R")"
GQ8_P2="$(md_probe zz_gq_no_such_fn gq_assert_grants "$GQ8R")"
GQ8_S=1
grep -qx '  Glob' "$GQ8R/zz-graded/SKILL.md" || GQ8_S=0
grep -q '^allowed-tools: .*,$' "$GQ8R/zz-graded/SKILL.md" || GQ8_S=0
if [ "$GQ8_S" -eq 0 ]; then
  FAIL "GQ8: fixture integrity — the allowed-tools value is not wrapped onto an indented line, so a verdict here would prove nothing"
elif grep -q '^FINDING Q0 /zz-graded:[0-9][0-9]* continues its allowed-tools value' <<<"$GQ8O" && [ "$(getcount "$GQ8O" GQCONT)" = '1' ] \
     && [ "$GQ8_P0" = '0 1' ] && [ "$GQ8_P2" = '0 1' ] \
     && [ "$(getcount "$GQ8O" GQVERBS)" = '1' ] && [ "$(getcount "$GQ8O" GQUNROW)" = '0' ]; then
  PASS "GQ8: flagged, naming Q0 — an allowed-tools value wrapped onto an indented line that carries a grant no row names is reported with its verb and line, Q0 and Q2 each render exactly one FAIL and no PASS, and Q1 stays silent. Without this limb the reader graded the three entries it did read and Q2 passed, with the fourth grant absent from every count"
else
  FAIL "GQ8: a continuation of the allowed-tools value was not reported as Q0, or Q2 was not withheld: GQCONT=$(getcount "$GQ8O" GQCONT), Q0 probe '${GQ8_P0}', Q2 probe '${GQ8_P2}': $(grep '^FINDING ' <<<"$GQ8O" | awk 'NR <= 2' | tr '\n' ' ')"
fi

# ── GQ9 — THE ROW SIDE IS READ IN FULL. Three BUILT worlds, each holding one row that no grant holds,
# placed where a reader narrower than the banner's ROW would not look:
#   addrow       after the GQ_FILL filler rows, as the last row of its table, so a reader that samples
#                the first N rows of a table misses it for every N below GQ_FILL + 4
#   secondtable  in a SECOND table headed by the key in the same verb, so a reader that stops at the
#                first graded table misses it
#   unticked     in a Grant cell that is not a code span, so a reader that reads only code-span
#                cells misses it
# Each world is isolated the way GQ1's is, and more tightly: Q1 must name /zz-graded, the row's line
# and its entry, and nothing else may be found, so Q2 and Q0 are silent and the untabled verb is not
# graded. The live tables carry none of the three shapes today — one grant table per verb, at most
# six rows, every Grant cell a code span — so nothing but this arm holds the reader to them.
arm Q1
GQ9_W=( addrow secondtable unticked )
GQ9_S=1; GQ9_N=0; GQ9_MISS=''
for gq9w in "${GQ9_W[@]}"; do
  gq9r="$(gq_world "GQ9-$gq9w" "$gq9w")"; gq9f="$gq9r/zz-graded/SKILL.md"
  # Fixture integrity, read off the built file and never off the reader: exactly one row names the
  # token, no allowed-tools entry holds it, and the row sits on the line its world says it does.
  [ "$(grep -c -e "^| ${BT}Glob${BT} |" -e '^| Glob |' "$gq9f")" = '1' ] || GQ9_S=0
  grep -q '^allowed-tools: .*Glob' "$gq9f" && GQ9_S=0
  gq9l="$(grep -n -e "^| ${BT}Glob${BT} |" -e '^| Glob |' "$gq9f")"; gq9l="${gq9l%%:*}"
  case "$gq9w" in
    addrow)      gq9a="$(grep -n "^| ${BT}Bash(zzq-fill-${GQ_FILL}:\*)${BT} |" "$gq9f")"; gq9d=1
                 [ "$(grep -c "^| ${BT}Bash(zzq-fill-[0-9]*:\*)${BT} |" "$gq9f")" = "$GQ_FILL" ] || GQ9_S=0
                 grep -q "^allowed-tools: .*, Bash(zzq-fill-${GQ_FILL}:\*)\$" "$gq9f" || GQ9_S=0 ;;
    secondtable) gq9a="$(grep -n -x -F '| Grant | The use that holds it |' "$gq9f" | tail -1)"; gq9d=2
                 [ "$(grep -c -x -F '| Grant | The use that holds it |' "$gq9f")" = '2' ] || GQ9_S=0 ;;
    unticked)    gq9a="$(grep -n "^| ${BT}zz-fixture.sh arm${BT} |" "$gq9f")"; gq9d=1
                 grep -q "^| ${BT}Glob${BT} |" "$gq9f" && GQ9_S=0 ;;
  esac
  gq9a="${gq9a%%:*}"
  [ -n "$gq9a" ] && [ "$gq9l" = "$(( gq9a + gq9d ))" ] || GQ9_S=0
  gq9o="$(grant_table_check "$gq9r")"
  if grep -q "^FINDING Q1 /zz-graded:${gq9l} the grant-table row \"Glob\" " <<<"$gq9o" \
     && [ "$(grep -c '^FINDING ' <<<"$gq9o")" = '1' ] && [ "$(getcount "$gq9o" GQVERBS)" = '1' ]; then
    GQ9_N=$((GQ9_N+1))
  else
    GQ9_MISS="$GQ9_MISS ${gq9w} ($(grep -c '^FINDING ' <<<"$gq9o") finding(s), GQVERBS $(getcount "$gq9o" GQVERBS));"
  fi
done
if [ "$GQ9_S" -eq 0 ]; then
  FAIL "GQ9: fixture integrity — a built world does not carry exactly one row naming Glob where its world places it (after the ${GQ_FILL} filler rows, beneath a second key header, or in a Grant cell that is not a code span), or holds Glob as a grant, so a verdict here would prove nothing"
elif [ "$GQ9_N" -gt 0 ] && [ "$GQ9_N" -eq "${#GQ9_W[@]}" ]; then
  PASS "GQ9: flagged, naming Q1 ${GQ9_N} times — a row no grant holds, planted where a narrower reader would not look: as row $((GQ_FILL + 4)) of its table after ${GQ_FILL} paired filler rows, in a second grant table of the same verb, and in a Grant cell that is not a code span. Each is named with its verb, line and entry as the only finding of its world, so Q2 and Q0 stay silent and the untabled verb is not graded. A reader that samples fewer than $((GQ_FILL + 4)) rows of a table, stops at the first graded table, or skips a Grant cell that is not a code span leaves a world unnamed here"
else
  FAIL "GQ9: a row no grant holds was not named as the only finding of its world — ${GQ9_N} of ${#GQ9_W[@]} world(s) as specified; not:${GQ9_MISS}"
fi

# ── GQ0 — MUST-NOT-FIRE on a COPY of the live tables. Three near-misses, each differing from a true
# positive in the one property the arm keys on:
#   · every data row of every table has everything after its first cell replaced by text naming
#     GQ_UNHELD — a Use-cell-only rewrite of the kind a body edit makes, carrying in the Use
#     column the exact token GQ1 plants in the Grant column
#   · a prose line after a blank line beneath every table, naming the same token
#   · a FENCED example grant table appended to every verb file
# The rewrite is structural — it keys on the pipe and the first cell, never on a header string or
# on any live wording — so it survives any rewrite of the live Use cells and needs no maintenance.
# The verdict is INVARIANCE: the counts and the finding set equal the live run's, so the arm stays
# answerable on a tree that is already red.
gq_copy_live() {  # gq_copy_live <dest-verb-root> — a byte copy of every live verb file
  local f v
  for f in "$CDIR"/*/SKILL.md; do
    [ -e "$f" ] || continue
    v="$(verb_id "$f")"; mkdir -p "$1/$v"; cat "$f" > "$1/$v/SKILL.md"
  done
}
gq_rewrite_tables() {  # gq_rewrite_tables <file> — the three near-misses, in place on a COPY
  # A DATA row is a pipe row below a delimiter row, up to the first line that does not open with
  # a pipe. Keyed on the delimiter row and never on a header string, so the header of every table
  # is left exactly as written and no live wording is needed to find a table.
  local f="$1" line prev='' c body=0
  {
    while IFS= read -r line || [ -n "$line" ]; do
      if [[ "$prev" == '|'* ]] && [[ "$line" != '|'* ]]; then
        printf '\nProse beneath a table naming %s%s%s, which holds nothing.\n' "$BT" "$GQ_UNHELD" "$BT"
      fi
      if [[ "$line" != '|'* ]]; then body=0; printf '%s\n' "$line"
      elif is_sep "$line"; then body=1; printf '%s\n' "$line"
      elif [ "$body" -eq 1 ]; then
        c="${line#|}"; c="${c%%|*}"
        printf '|%s| rewritten, naming %s%s%s in the Use column |\n' "$c" "$BT" "$GQ_UNHELD" "$BT"
      else
        printf '%s\n' "$line"
      fi
      prev="$line"
    done < "$f"
    printf '\n```\n| Grant | The use that holds it |\n|---|---|\n| %s%s%s | an example inside a fence, which declares nothing |\n```\n' "$BT" "$GQ_UNHELD" "$BT"
  } > "$f.new" && mv "$f.new" "$f"
}
GQ0D="$WORK/GQ0/skills"; mkdir -p "$GQ0D"; gq_copy_live "$GQ0D"
for gqf in "$GQ0D"/*/SKILL.md; do [ -e "$gqf" ] && gq_rewrite_tables "$gqf"; done
GQ0L="$(grant_table_check "$CDIR")"; GQ0C="$(grant_table_check "$GQ0D")"
GQ0_USE=0; GQ0_FEN=0; GQ0_NV=0
for gqf in "$GQ0D"/*/SKILL.md; do
  [ -e "$gqf" ] || continue
  GQ0_NV=$((GQ0_NV+1))
  GQ0_USE=$(( GQ0_USE + $(grep -c 'in the Use column' "$gqf") ))
  GQ0_FEN=$(( GQ0_FEN + $(grep -c 'an example inside a fence' "$gqf") ))
done
# Line numbers are dropped before the finding sets are compared: the prose plant shifts every
# line beneath a table, and invariance is a property of WHAT is named, not of where it now sits.
gq_fset() { grep '^FINDING ' <<<"$1" | sed -E 's/^(FINDING [A-Z][0-9] [^ :]+):[0-9]+ /\1 /' | sort; }
GQ0_LF="$(gq_fset "$GQ0L")"; GQ0_CF="$(gq_fset "$GQ0C")"
arm Q1
if [ "${GQ0_USE:-0}" -lt "$(getcount "$GQ0L" GQROWS)" ] || [ "${GQ0_FEN:-0}" -ne "${GQ0_NV:-0}" ] || [ "${GQ0_NV:-0}" -le 0 ]; then
  FAIL "GQ0: fixture integrity — the copy carries ${GQ0_USE:-0} rewritten row(s) and ${GQ0_FEN:-0} fenced example(s) across ${GQ0_NV:-0} verb file(s); the near-misses were not all planted, so a zero here would prove nothing"
elif [ "$(getcount "$GQ0L" GQROWS)" -le 0 ]; then
  FAIL "GQ0: NO SUBJECT — the live tables yield no row, so there is nothing whose invariance could be shown"
elif [ "$(getcount "$GQ0C" GQVERBS)" = "$(getcount "$GQ0L" GQVERBS)" ] && [ "$(getcount "$GQ0C" GQROWS)" = "$(getcount "$GQ0L" GQROWS)" ] \
     && [ "$(getcount "$GQ0C" GQGRANTS)" = "$(getcount "$GQ0L" GQGRANTS)" ] && [ "$(getcount "$GQ0C" GQNEAR)" = "$(getcount "$GQ0L" GQNEAR)" ] \
     && [ "$GQ0_CF" = "$GQ0_LF" ]; then
  PASS "GQ0: MUST-NOT-FIRE — on a copy of the live verb files with every table row's Use cell rewritten (${GQ0_USE} rows) to name a grant nothing holds, the same token in prose beneath every table, and a fenced example grant table in each of ${GQ0_NV} files, the arm reads the SAME $(getcount "$GQ0C" GQVERBS) verb(s), $(getcount "$GQ0C" GQROWS) row(s) and $(getcount "$GQ0C" GQGRANTS) grant(s) and the SAME finding set as on the live tree. GQ1 plants that same token in a Grant cell and fires on the same run, so this zero is the arm telling the columns apart"
else
  FAIL "GQ0: a Use-cell rewrite, a prose line or a fenced example moved the verdict — live verbs/rows/grants $(getcount "$GQ0L" GQVERBS)/$(getcount "$GQ0L" GQROWS)/$(getcount "$GQ0L" GQGRANTS), copy $(getcount "$GQ0C" GQVERBS)/$(getcount "$GQ0C" GQROWS)/$(getcount "$GQ0C" GQGRANTS); first new finding: $(grep '^FINDING ' <<<"$GQ0C" | awk 'NR == 1')"
fi

# ── GQD — DERIVED, NOT LISTED. The live copy plus one BUILT conforming verb: the graded set must
# grow by exactly that verb and its three rows and grants, with nothing named against it. A held
# list of verbs would read the same count as the live run.
GQDD="$WORK/GQD/skills"; mkdir -p "$GQDD"; gq_copy_live "$GQDD"; gq_gen_verb "$GQDD" zz-joins respaced
GQDO="$(grant_table_check "$GQDD")"
if ! grep -q '^|grant|  The Use  That Holds It  |  $' "$GQDD/zz-joins/SKILL.md"; then
  FAIL "GQD: fixture integrity — the joining verb carries no grant table, so a count here would prove nothing"
elif [ "$(getcount "$GQDO" GQVERBS)" = "$(( $(getcount "$GQ0L" GQVERBS) + 1 ))" ] && [ "$(getcount "$GQDO" GQROWS)" = "$(( $(getcount "$GQ0L" GQROWS) + 3 ))" ] \
     && [ "$(getcount "$GQDO" GQGRANTS)" = "$(( $(getcount "$GQ0L" GQGRANTS) + 3 ))" ] && ! grep -q '^FINDING [A-Z][0-9] /zz-joins' <<<"$GQDO"; then
  PASS "GQD: DERIVED — a verb that adds a table headed | Grant | The use that holds it |, here re-spaced, re-cased and trailed by whitespace, is graded on the same run with no edit to this file: $(getcount "$GQ0L" GQVERBS) -> $(getcount "$GQDO" GQVERBS) verb(s), $(getcount "$GQ0L" GQROWS) -> $(getcount "$GQDO" GQROWS) row(s), and its path-bearing grant pairs by script and arm under a script name the repository does not carry"
else
  FAIL "GQD: a verb that joined with a paired grant table did not raise the graded set by exactly one verb and three rows and grants, or was named in a finding: verbs $(getcount "$GQDO" GQVERBS), rows $(getcount "$GQDO" GQROWS), grants $(getcount "$GQDO" GQGRANTS)"
fi

# ── GQV — the two degenerate populations reach FAIL, never PASS. An empty verb root, and a root
# whose only verb file is a link to nothing: each of the three verdicts must count exactly one
# FAIL and no PASS. md_probe is reused with a victim that does not exist, so it removes nothing
# and only counts.
GQV1="$WORK/GQV1/skills"; mkdir -p "$GQV1"
GQV2="$WORK/GQV2/skills"; mkdir -p "$GQV2/zz-gone"; ln -s "$WORK/GQV2/nowhere" "$GQV2/zz-gone/SKILL.md"
gq_gen_verb "$GQV2" zz-graded ok
GQV_N=0; GQV_OK=0; GQV_BAD=''
for gqa in gq_assert_anchor gq_assert_rows gq_assert_grants; do
  for gqd in "$GQV1" "$GQV2"; do
    GQV_N=$((GQV_N+1))
    gqr="$(md_probe zz_gq_no_such_fn "$gqa" "$gqd")"
    if [ "$gqr" = '0 1' ]; then GQV_OK=$((GQV_OK+1)); else GQV_BAD="$GQV_BAD$gqa over ${gqd#"$WORK"/} gave '$gqr'; "; fi
  done
done
if [ -n "$(ls -A "$GQV1")" ] || [ ! -L "$GQV2/zz-gone/SKILL.md" ] || [ -e "$GQV2/zz-gone/SKILL.md" ]; then
  FAIL "GQV: fixture integrity — the empty root is not empty or the link is not dangling, so neither degenerate population was built"
elif [ "$GQV_N" -gt 0 ] && [ "$GQV_OK" -eq "$GQV_N" ]; then
  PASS "GQV: VACUITY AND DEGRADATION REACH FAIL — ${GQV_OK} of ${GQV_N} probe(s): over an empty verb root, and over a root holding one conforming graded verb beside a verb file that is a link to nothing, each of Q0, Q1 and Q2 renders exactly one FAIL and no PASS. The unreadable file is counted and withholds the verdict, never skipped; a finding-absence reading would be green on both"
else
  FAIL "GQV: ${GQV_OK} of ${GQV_N} probe(s) reached exactly one FAIL on a degenerate population: ${GQV_BAD}"
fi

# ── GQK — A KEY NO TABLE CARRIES IS VACUITY, NEVER A PASS. The banner holds GQ_KEY_COLS both ways: a
# key no live table carries any more is Q0's VACUITY rather than a pass. GQV reaches Q0's other two
# degenerate limbs, an empty verb root and an unreadable verb file, and not this one. The world is
# BUILT by gq_world with its graded slot built `notable`: two readable verb files and no grant table,
# one verb carrying no table at all and the other a table whose header names neither form, over rows
# that carry neither word. The reader must read both, grade neither and find nothing, which leaves
# Q0 one limb: that VACUITY, rendering exactly one FAIL and no PASS. The reader's own counts pin the
# limb, because a reader that read no file at all reaches Q0's other VACUITY limb with the same FAIL.
GQKR="$(gq_world GQK notable)"
GQKO="$(grant_table_check "$GQKR")"
GQK_P0="$(md_probe zz_gq_no_such_fn gq_assert_anchor "$GQKR")"
GQK_S=1; GQK_NF=0
for gqkf in "$GQKR"/*/SKILL.md; do
  [ -f "$gqkf" ] || continue
  GQK_NF=$((GQK_NF+1))
  [ "$(grep -c -i -E '^[|].*(grant|holds)' "$gqkf")" = '0' ] || GQK_S=0
done
grep -qx '| Step | What it does |' "$GQKR/zz-graded/SKILL.md" || GQK_S=0
grep -qx '|---|---|' "$GQKR/zz-graded/SKILL.md" || GQK_S=0
[ "$GQK_NF" = '2' ] || GQK_S=0
if [ "$GQK_S" -eq 0 ]; then
  FAIL "GQK: fixture integrity — the built root does not hold two readable verb files free of every grant table and near miss, one of them carrying a table, so a verdict here would prove nothing"
elif [ "$(getcount "$GQKO" GQFILES)" = "$GQK_NF" ] && [ "$(getcount "$GQKO" GQUNREAD)" = '0' ] && [ "$(getcount "$GQKO" GQVERBS)" = '0' ] \
     && [ "$(getcount "$GQKO" GQNEAR)" = '0' ] && [ "$(getcount "$GQKO" GQCONT)" = '0' ] && [ "$GQK_P0" = '0 1' ]; then
  PASS "GQK: VACUITY REACHES FAIL — over ${GQK_NF} readable verb file(s) that carry no grant table and no near miss, one of them a table under a header naming neither form, the reader reads all ${GQK_NF}, grades none and finds nothing, and Q0 renders exactly one FAIL and no PASS: the VACUITY a key no table carries any more reaches. GQV reaches Q0's other two degenerate limbs; a Q0 that passed here would read the retirement of every grant table as a clean derivation"
else
  FAIL "GQK: over verb files that carry no grant table, Q0 did not render exactly one FAIL and no PASS from its VACUITY limb — files $(getcount "$GQKO" GQFILES) of ${GQK_NF}, unreadable $(getcount "$GQKO" GQUNREAD), graded $(getcount "$GQKO" GQVERBS), near misses $(getcount "$GQKO" GQNEAR), continued $(getcount "$GQKO" GQCONT); Q0 probe '${GQK_P0}' where '0 1' is required"
fi

# ── GQL — A GRANT CELL GRADES THE SAME UNDER EVERY LOCALE. Two BUILT worlds, each read by the real
# reader twice on this run: under C, and under a multibyte locale this host lists.
#   nbspcell  every Grant cell edged by U+00A0 — before the code span, after it, and on both sides
#             among ASCII spaces. trim removes it under every locale, so all three rows pair and
#             nothing is named, under C as under UTF-8. The cell AFTER the code span is the form
#             that once paired under a UTF-8 locale and was named by Q1 and Q2 under C.
#   widecell  the Read cell followed by U+3000, which trim keeps: Q1 names the row and Q2 the entry,
#             under C as under UTF-8. Without it, a trim that went back to [[:space:]] for every
#             space except U+00A0 would read green here.
# Each world's two readings must also be byte-identical. The multibyte member is chosen by the rule
# test-artifact-schema.sh's group LC uses — a C.UTF-8 spelling the host can load, else the first
# name `locale -a` lists — and probed in the shell with C assigned first, so a name the C library
# cannot load falls back to C and is not counted. No member is a FAIL, never a skip: a run with C
# alone has compared nothing. The reader runs in a subshell that EXPORTS the locale, so every
# command it forks reads the same one. What this host's own [[:space:]] does with U+00A0 and with
# U+3000 under that member is printed on the PASS line and graded by nothing: it is the
# measurement a host supplies, and the verdict does not depend on it.
gq_mb_ok() {  # gq_mb_ok <locale> — true when U+00A0's two bytes read as ONE character under it
  local LC_ALL=C
  LC_ALL="$1"
  [ "${#GQ_NBSP}" -eq 1 ]
}
gq_in_space() {  # gq_in_space <locale> <char> — "yes" when this host's [[:space:]] holds <char> under it
  local LC_ALL=C
  LC_ALL="$1"
  case "$2" in [[:space:]]) printf 'yes' ;; *) printf 'no' ;; esac
}
gq_clean() {  # gq_clean <out> — 0 when one verb, three rows and three grants are read and nothing is named
  [ "$(getcount "$1" GQVERBS)" = '1' ] && [ "$(getcount "$1" GQROWS)" = '3' ] && [ "$(getcount "$1" GQGRANTS)" = '3' ] \
    && [ "$(getcount "$1" GQUNROW)" = '0' ] && [ "$(getcount "$1" GQUNGRANT)" = '0' ] \
    && [ "$(getcount "$1" GQNEAR)" = '0' ] && [ "$(getcount "$1" GQCONT)" = '0' ] \
    && [ "$(grep -c '^FINDING ' <<<"$1")" = '0' ]
}
gq_wide_named() {  # gq_wide_named <out> — 0 when exactly the Read row (Q1) and the Read entry (Q2) are named
  grep -q '^FINDING Q1 /zz-graded:[0-9][0-9]* the grant-table row ' <<<"$1" \
    && grep -q '^FINDING Q2 /zz-graded the allowed-tools entry "Read" ' <<<"$1" \
    && [ "$(grep -c '^FINDING ' <<<"$1")" = '2' ] && [ "$(getcount "$1" GQVERBS)" = '1' ]
}
# gq_mb_pick — the multibyte member, by the rule above, or nothing. A function rather than a loop
# here, because GQF below and GJU in group GJ read under the member it picks, by the same rule.
gq_mb_pick() {
  local gqll gqm=''
  while IFS= read -r gqll; do
    [ -n "$gqll" ] || continue
    gq_mb_ok "$gqll" 2>/dev/null || continue
    case "$gqll" in C.UTF-8|C.utf8|C.UTF8) gqm="$gqll"; break ;; esac
    [ -n "$gqm" ] || gqm="$gqll"
  done <<GQLLOC
C.UTF-8
C.utf8
$(locale -a 2>/dev/null)
GQLLOC
  printf '%s' "$gqm"
}
GQL_MB="$(gq_mb_pick)"
GQLN="$(gq_world GQL-nbsp nbspcell)"; GQLW="$(gq_world GQL-wide widecell)"
GQL_NC="$( export LC_ALL=C; grant_table_check "$GQLN" )"
GQL_WC="$( export LC_ALL=C; grant_table_check "$GQLW" )"
GQL_NM=''; GQL_WM=''; GQL_NBIN='-'; GQL_WIN='-'
if [ -n "$GQL_MB" ]; then
  GQL_NM="$( export LC_ALL="$GQL_MB"; grant_table_check "$GQLN" )"
  GQL_WM="$( export LC_ALL="$GQL_MB"; grant_table_check "$GQLW" )"
  GQL_NBIN="$(gq_in_space "$GQL_MB" "$GQ_NBSP")"; GQL_WIN="$(gq_in_space "$GQL_MB" "$GQ_WIDE")"
fi
GQL_S=1
[ "$(grep -c -F "$GQ_NBSP" "$GQLN/zz-graded/SKILL.md")" = '3' ] || GQL_S=0
grep -qF "| ${BT}Read${BT}${GQ_NBSP} |" "$GQLN/zz-graded/SKILL.md" || GQL_S=0
[ "$(grep -c -F "$GQ_WIDE" "$GQLW/zz-graded/SKILL.md")" = '1' ] || GQL_S=0
grep -qF "| ${BT}Read${BT}${GQ_WIDE} |" "$GQLW/zz-graded/SKILL.md" || GQL_S=0
gq_mb_ok C && GQL_S=0
arm Q1; arm Q2
if [ "$GQL_S" -eq 0 ]; then
  FAIL "GQL: fixture integrity — a built Grant cell does not carry U+00A0 or U+3000 where its world places it, or C reads U+00A0 as one character, so a verdict here would prove nothing"
elif [ -z "$GQL_MB" ]; then
  FAIL "GQL: NO MULTIBYTE LOCALE — neither C.UTF-8 spelling loads and locale -a lists no name under which U+00A0 reads as one character, so C was compared with nothing. One locale cannot show that a cell grades the same under two"
elif gq_clean "$GQL_NC" && gq_clean "$GQL_NM" && [ "$GQL_NC" = "$GQL_NM" ] \
     && gq_wide_named "$GQL_WC" && gq_wide_named "$GQL_WM" && [ "$GQL_WC" = "$GQL_WM" ]; then
  PASS "GQL: LOCALE-INVARIANT — Grant cells edged by U+00A0, before the code span, after it and among ASCII spaces, pair under C and under ${GQL_MB} with nothing named (1 verb, 3 rows, 3 grants each time), and a cell followed by U+3000, which trim keeps, is named by Q1 and Q2 under both; each world's two readings are byte-identical. trim's whitespace set is fixed, so this verdict does not depend on the host's [[:space:]]. MEASURED, NOT GRADED: under ${GQL_MB} this host's [[:space:]] holds U+00A0: ${GQL_NBIN}; holds U+3000: ${GQL_WIN}"
else
  FAIL "GQL: a Grant cell graded differently by locale, or not as specified — U+00A0 world: under C $(grep -c '^FINDING ' <<<"$GQL_NC") finding(s), under ${GQL_MB} $(grep -c '^FINDING ' <<<"$GQL_NM"); U+3000 world: under C $(grep -c '^FINDING ' <<<"$GQL_WC"), under ${GQL_MB} $(grep -c '^FINDING ' <<<"$GQL_WM") (want 0, 0, 2, 2, and each pair identical). This host's [[:space:]] under ${GQL_MB} holds U+00A0: ${GQL_NBIN}; U+3000: ${GQL_WIN}. First finding: $(grep -h '^FINDING ' <<<"$GQL_NC"$'\n'"$GQL_NM"$'\n'"$GQL_WC"$'\n'"$GQL_WM" | awk 'NR == 1')"
fi

# ── GQF — A FRONTMATTER LINE READS THE SAME UNDER EVERY LOCALE; A VERB'S KEEPS U+00A0 AT ITS EDGE,
# AND THE CARRIER'S FLAG KEY IS READ THROUGH IT. Four BUILT verb files and one BUILT carrier, each
# read under C and under the member gq_mb_pick chose for GQL. The first three verb files are read
# by parse_command_file, the reader of the typed-only posture's flag half:
#   nbspflag  a `disable-model-invocation: true` line led by U+00A0, and one trailed by a space and
#             U+00A0. fm_trim keeps U+00A0, so neither line is the flag: POSTURE '-' under both. A
#             YAML parser reads the first as a different key and the second as the string "true"
#             plus U+00A0, so a flag the runtime may not hold is reported, never certified.
#   wideflag  the same two lines with U+3000, which no trim removes: '-' under both. Without it, a
#             frontmatter trim gone back to [[:space:]] would read green under C, where that class
#             is ASCII.
#   flagline  the plain line trailed by a space and a tab, which fm_trim removes: FLAG under both,
#             so the reader is shown to find the flag where it is there.
# The fourth is read by invocation_check, which classifies every mention of the publish script in a
# verb file and counts a frontmatter allowed-tools or disallowed-tools line as a grant:
#   edgedeny  a whole-script publish denial three times: plain, led by U+00A0, and led by U+3000.
#             The plain line is a grant; each edged line is an unresolved mention (F5), named with
#             its line, under both. A YAML parser reads an edged key as a different key, so a denial
#             the runtime may not hold is reported, never counted as held.
# The carrier is built by gen_carrier at a fixture engine root and read by inference_check, the
# reader of group L, whose L2 reports the flag there because its presence is the defect:
#   carrier   a `disable-model-invocation: true` line led by U+00A0. The carrier's two flag
#             readers take trim's set, so the line reads as the key: L2 and no other finding,
#             under both. A runtime that strips U+00A0 from a key would hold that flag and one that
#             reads it as a different key would not, and either way it is reported.
# Each file's two readings must also be byte-identical. A verb's frontmatter reader moved onto
# trim reads the U+00A0 flag file as flagged, or counts the U+00A0-led denial as a grant, and the
# carrier's two flag readers moved back onto fm_trim leave its key unread; those are the
# regressions this arm turns red on.
gqf_read() {  # gqf_read <verb-root> — the POSTURE record parse_command_file emits for zz-graded
  grep '^POSTURE ' <<<"$(parse_command_file "$1/zz-graded/SKILL.md" '/zz-graded' RESOLVE 2>/dev/null)"
}
gqf_deny() {  # gqf_deny <verb-root> — invocation_check's reading of the publish script's mentions
  invocation_check "$1" '' 2>/dev/null
}
# gqf_deny_ok <reading> — one grant, and an F5 naming each edged denial line and nothing else.
gqf_deny_ok() {
  [ "$(grep -c '^FINDING ' <<<"$1")" = '2' ] && [ "$(grep -c '^FINDING F5 ' <<<"$1")" = '2' ] \
    && grep -qF "/zz-graded:${GQF_DN} mentions the publish script" <<<"$1" \
    && grep -qF "/zz-graded:${GQF_DW} mentions the publish script" <<<"$1" \
    && [ "$(awk '$1 == "COUNT" && $2 == "GRANTS" { print $3 }' <<<"$1")" = '1' ]
}
gqf_deny_sum() {  # gqf_deny_sum <reading> — the reading on one line, for the FAIL text
  printf '%s finding(s), F5 at line(s) %s, %s grant(s)' "$(grep -c '^FINDING ' <<<"$1")" \
    "$(grep '^FINDING F5 ' <<<"$1" | sed -n 's|.*/zz-graded:\([0-9][0-9]*\) .*|\1|p' | tr '\n' ' ')" \
    "$(awk '$1 == "COUNT" && $2 == "GRANTS" { print $3 }' <<<"$1")"
}
gqf_carrier() {  # gqf_carrier <engine-root> — the findings inference_check emits over a built world
  grep '^FINDING ' <<<"$(inference_check "$(collect_records "$1")" "$1/SKILL.md" 2>/dev/null)"
}
gqf_carrier_ok() {  # gqf_carrier_ok <findings> — L2, and no other finding
  [ "$(grep -c '^FINDING ' <<<"$1")" = '1' ] && grep -q '^FINDING L2 ' <<<"$1"
}
gqf_carrier_sum() {  # gqf_carrier_sum <findings> — the finding ids on one line, for the FAIL text
  local s; s="$(sed -n 's/^FINDING \([A-Z0-9]*\) .*/\1/p' <<<"$1" | tr '\n' ' ')"
  printf '%s' "${s:-none}"
}
GQFN="$(gq_world GQF-nbsp nbspflag)"; GQFW="$(gq_world GQF-wide wideflag)"; GQFP="$(gq_world GQF-plain flagline)"
GQFD="$(gq_world GQF-deny edgedeny)"
GQFC="$WORK/GQF-carrier"; gen_tree "$GQFC" ok ok; gen_carrier "$GQFC/SKILL.md" edgekey "$GQ_NBSP"
GQF_DN="$(grep -n -F "${GQ_NBSP}disallowed-tools:" "$GQFD/zz-graded/SKILL.md" | cut -d: -f1)"
GQF_DW="$(grep -n -F "${GQ_WIDE}disallowed-tools:" "$GQFD/zz-graded/SKILL.md" | cut -d: -f1)"
GQF_NC="$( export LC_ALL=C; gqf_read "$GQFN" )"
GQF_WC="$( export LC_ALL=C; gqf_read "$GQFW" )"
GQF_PC="$( export LC_ALL=C; gqf_read "$GQFP" )"
GQF_DC="$( export LC_ALL=C; gqf_deny "$GQFD" )"
GQF_CC="$( export LC_ALL=C; gqf_carrier "$GQFC" )"
GQF_NM=''; GQF_WM=''; GQF_PM=''; GQF_DM=''; GQF_CM=''
if [ -n "$GQL_MB" ]; then
  GQF_NM="$( export LC_ALL="$GQL_MB"; gqf_read "$GQFN" )"
  GQF_WM="$( export LC_ALL="$GQL_MB"; gqf_read "$GQFW" )"
  GQF_PM="$( export LC_ALL="$GQL_MB"; gqf_read "$GQFP" )"
  GQF_DM="$( export LC_ALL="$GQL_MB"; gqf_deny "$GQFD" )"
  GQF_CM="$( export LC_ALL="$GQL_MB"; gqf_carrier "$GQFC" )"
fi
GQF_S=1
[ "$(grep -c -F "$GQ_NBSP" "$GQFN/zz-graded/SKILL.md")" = '2' ] || GQF_S=0
grep -qxF "${GQ_NBSP}disable-model-invocation: true" "$GQFN/zz-graded/SKILL.md" || GQF_S=0
grep -qxF "disable-model-invocation: true ${GQ_NBSP}" "$GQFN/zz-graded/SKILL.md" || GQF_S=0
[ "$(grep -c -F "$GQ_WIDE" "$GQFW/zz-graded/SKILL.md")" = '2' ] || GQF_S=0
grep -qxF "${GQ_WIDE}disable-model-invocation: true" "$GQFW/zz-graded/SKILL.md" || GQF_S=0
grep -qxF "disable-model-invocation: true ${GQ_WIDE}" "$GQFW/zz-graded/SKILL.md" || GQF_S=0
grep -qxF "disable-model-invocation: true "$'\t' "$GQFP/zz-graded/SKILL.md" || GQF_S=0
[ "$(grep -c -F "$GQ_NBSP" "$GQFD/zz-graded/SKILL.md")" = '1' ] || GQF_S=0
[ "$(grep -c -F "$GQ_WIDE" "$GQFD/zz-graded/SKILL.md")" = '1' ] || GQF_S=0
for gqf_e in '' "$GQ_NBSP" "$GQ_WIDE"; do
  grep -qxF "${gqf_e}disallowed-tools: [Bash(${ENGINE_ROOT_TOK}${SCRIPT_REL}:*)]" "$GQFD/zz-graded/SKILL.md" || GQF_S=0
done
[ -n "$GQF_DN" ] || GQF_S=0
[ -n "$GQF_DW" ] || GQF_S=0
[ "$(grep -c -F "$GQ_NBSP" "$GQFC/SKILL.md")" = '1' ] || GQF_S=0
grep -qxF "${GQ_NBSP}disable-model-invocation: true" "$GQFC/SKILL.md" || GQF_S=0
if [ "$GQF_S" -eq 0 ]; then
  FAIL "GQF: fixture integrity — a built frontmatter does not carry its flag or denial lines edged as its file places them, or the built carrier does not carry its flag line led by U+00A0, so a verdict here would prove nothing"
elif [ -z "$GQL_MB" ]; then
  FAIL "GQF: NO MULTIBYTE LOCALE — gq_mb_pick found no name under which U+00A0 reads as one character, so C was compared with nothing"
elif [ "$GQF_NC" = 'POSTURE /zz-graded -' ] && [ "$GQF_NM" = "$GQF_NC" ] \
     && [ "$GQF_WC" = 'POSTURE /zz-graded -' ] && [ "$GQF_WM" = "$GQF_WC" ] \
     && [ "$GQF_PC" = 'POSTURE /zz-graded FLAG' ] && [ "$GQF_PM" = "$GQF_PC" ] \
     && gqf_deny_ok "$GQF_DC" && [ "$GQF_DM" = "$GQF_DC" ] \
     && gqf_carrier_ok "$GQF_CC" && [ "$GQF_CM" = "$GQF_CC" ]; then
  PASS "GQF: LOCALE-INVARIANT, U+00A0 KEPT AT A VERB'S FRONTMATTER EDGE AND READ THROUGH AT THE CARRIER'S FLAG KEY — a disable-model-invocation: true line led by U+00A0, or trailed by a space and U+00A0, is not read as the flag under C or under ${GQL_MB}, nor is either edged by U+3000; the plain line trailed by a space and a tab is read as the flag under both; of a whole-script publish denial written plain, led by U+00A0 and led by U+3000, invocation_check counts the plain line a grant and names each edged line an unresolved mention (F5) under both; a guided-entry carrier whose disable-model-invocation key is led by U+00A0 is read as carrying the key, L2 and no other finding, under both; and each file's two readings are identical. fm_trim strips ASCII whitespace alone and trim one fixed set, so this verdict does not depend on the host's [[:space:]]: on a verb an edge byte a YAML parser keeps is reported rather than trimmed into a flag or a denial, and on the carrier, where the flag's presence is the defect, a key the runtime might read through a U+00A0 edge is reported either way"
else
  FAIL "GQF: a frontmatter flag or denial line read differently by locale, or not as specified — U+00A0 file: under C '${GQF_NC}', under ${GQL_MB} '${GQF_NM}'; U+3000 file: '${GQF_WC}', '${GQF_WM}'; plain file: '${GQF_PC}', '${GQF_PM}' (want POSTURE /zz-graded - for the first four and POSTURE /zz-graded FLAG for the last two); denial file: under C $(gqf_deny_sum "$GQF_DC"), under ${GQL_MB} $(gqf_deny_sum "$GQF_DM") (want 2 finding(s), F5 at line(s) ${GQF_DN} ${GQF_DW}, 1 grant(s), the same under both); carrier file: under C $(gqf_carrier_sum "$GQF_CC"), under ${GQL_MB} $(gqf_carrier_sum "$GQF_CM") (want L2 alone under both)"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group GJ — controls for group J. Every fixture is rooted at $WORK, so group Z's claim
# covers them. The MUST-FIRE worlds are BUILT by gj_world from a defect switch — never
# patched — and each arm checks that its defect is present before it reads a verdict. The arms
# below that assert something about the live inputs use a byte copy of them: GJL removes one
# span from the Enrichment row, GJD adds one agent, one prompt and one class, and the GJK arms
# move J3's inputs. Each asserts that its edit landed before it reads anything.
# ═════════════════════════════════════════════════════════════════════════════════

# gj_world <dir> <defect> — two agents, their prompts, and a § 1.1 table carrying every writer
# cell shape the join reads: a bare id; a prose cell naming two writers and an operator verb;
# the block-owned sentinel; "the spoke that re-ran"; `zz-alpha-legacy`, a hyphen-extended
# near miss that must expect nothing of `zz-alpha`; and a class whose writer does not emit it
# yet, named in its row as declared and not yet written. The roster header is re-spaced and
# re-cased, a fenced copy of it precedes the real one, one prompt block is indented, one
# carries no writer, one is another pair's writer list and one quotes another agent's block in
# list form. The prompts carry the Output headings the reader must read — a bare Pre-Work file
# name, and a path followed by a parenthetical — beside the ones it must not: a heading with
# no colon, a fenced heading and an indented one. Each is a shape a naive reader gets wrong.
# Four more switches build on the conforming world. Each appends one file that a single branch of
# the reader alone declares: a File heading, a bare Pre-Work heading, and a writer list naming the
# prompt's own id first, with and without a space after its comma. Their arms follow GJ8. Two more
# edge the header's agent cell, nbsphead with U+00A0 before the word, after it and among ASCII
# spaces, and widehead with U+3000 after it; arm GJU reads them.
gj_world() {
  local d="$1" dft="$2" hdr rowa rowb cnt=7 bid='zz-beta' qlist='[zz-alpha, zz-gamma]' pend
  mkdir -p "$d/agents" "$d/reference"
  pend=', declares `outputs/zz-pending.md`, not written before the landing that ships its writer'
  hdr='|  agent|PROMPT  FILE | `Output File` |  When to  dispatch   |'
  [ "$dft" = 'anchor0' ] && hdr='| Agent | Prompt File | Output Files | When to dispatch |'
  [ "$dft" = 'nbsphead' ] && hdr='|'"$GQ_NBSP"'  agent '"$GQ_NBSP"'|PROMPT  FILE | `Output File` |  When to  dispatch   |'
  [ "$dft" = 'widehead' ] && hdr='|  agent'"$GQ_WIDE"'|PROMPT  FILE | `Output File` |  When to  dispatch   |'
  rowa='| Zz Alpha | `agents/zz-alpha.md` | `outputs/zz-a.md`, its preserved `outputs/zz-a-v<N>.md`, `outputs/zz-shared.md` (primary writer), `outputs/zz-a-status.md`'"$pend"' | always |'
  rowb='| Zz Beta | `agents/zz-beta.md` | `outputs/zz-b.md`, `outputs/zz-b-sections.md` (its sections), `outputs/zz-shared.md` (setup seed only) | always |'
  case "$dft" in
    rowmiss)    rowb='| Zz Beta | `agents/zz-beta.md` | `outputs/zz-b.md`, `outputs/zz-b-sections.md` (its sections) | always |' ;;
    prose)      rowa='| Zz Alpha | `agents/zz-alpha.md` | outputs/zz-a.md, its preserved `outputs/zz-a-v<N>.md`, `outputs/zz-shared.md` (primary writer), `outputs/zz-a-status.md`'"$pend"' | always |' ;;
    badrow)     rowb='| Zz Beta | `agents/zz-beta.md` | `outputs/zz-b.md` | always | extra |' ;;
    badprompt)  rowb='| Zz Beta | agents/zz-beta.md | `outputs/zz-b.md`, `outputs/zz-b-sections.md`, `outputs/zz-shared.md` | always |' ;;
    dangling)   rowb='| Zz Beta | `agents/zz-missing.md` | `outputs/zz-b.md`, `outputs/zz-b-sections.md`, `outputs/zz-shared.md` | always |' ;;
    countdrift) cnt=8 ;;
    noclasses)  cnt=0 ;;
    joinmiss)   bid='zz-gamma'; qlist='[zz-alpha, zz-delta]' ;;
  esac
  {
    printf '# Fixture charter\n\nA fenced example of the roster, never a second anchor:\n\n'
    printf '```markdown\n| Agent | Prompt File | Output File | When to dispatch |\n|---|---|---|---|\n'
    printf '| Zz Example | `agents/zz-example.md` | `outputs/zz-example.md` | never |\n```\n\n'
    printf '**Agent roster:**\n\n%s\n|-------|------------|-------------|-----------------|\n' "$hdr"
    [ "$dft" = 'norows' ] || printf '%s\n%s\n' "$rowa" "$rowb"
    printf '\nAfter the table.\n'
    [ "$dft" = 'anchor2' ] && printf '\n| Agent | Prompt File | Output File | When to dispatch |\n|---|---|---|---|\n| Zz Gamma | `agents/zz-alpha.md` | `outputs/zz-a.md` | never |\n'
  } > "$d/CLAUDE.md"
  {
    printf '# Fixture architecture\n\n'
    if [ "$dft" = 'nosection' ]; then printf '### 1.9 Something else (%d)\n\n' "$cnt"
    else printf '### 1.1 In-model — artifact classes (%d)\n\n' "$cnt"; fi
    printf '| C | Class | W (exactly one) | L | Prov | P | Primary entities |\n|---|---|---|---|---|---|---|\n'
    if [ "$dft" != 'noclasses' ]; then
      printf '| 1 | `trip-context.md` | **block-owned** (`CLAUDE.md` § *Write ownership*) | `persist-mutable` | `human` | `bound` | Trip |\n'
      printf '| 2 | `outputs/zz-a.md` | zz-alpha | `accumulate-append` | `researched` | `internal` | Venue |\n'
      if [ "$dft" = 'badclassrow' ]; then
        printf '| 3 | `outputs/zz-b.md` | zz-beta | `accumulate-append` | `researched` | `internal` | Venue | extra |\n'
      else
        printf '| 3 | `outputs/zz-b.md` | zz-beta | `accumulate-append` | `researched` | `internal` | Venue |\n'
      fi
      printf '| 4 | `outputs/zz-shared.md` | zz-alpha (primary); zz-beta seeds; `/trip-record event` | `persist-mutable` | `recorded` | **`bound`** | Event |\n'
      printf '| 5 | `outputs/<slug>.md` — targeted-research output | the spoke that re-ran | `accumulate-append` | `researched` | `internal` | Venue |\n'
      printf '| 6 | `outputs/zz-legacy.md` | zz-alpha-legacy | `output` | `derived` | `output` | Venue |\n'
      printf '| 7 | `outputs/zz-pending.md` | zz-alpha | `rebuilt-each-synthesis` | `derived` | `internal` | Venue |\n'
    fi
    printf '\n### 1.2 The next section\n\n| 8 | `outputs/zz-outside.md` | zz-alpha | x | x | x | x |\n'
  } > "$d/reference/data-architecture.md"
  {
    printf '## Output Format\n\n```yaml\n---\nartifact: outputs/zz-a.md\nschema-version: 1\nwriter: zz-alpha\n---\n```\n\n'
    printf 'When you preserve a version, change exactly these two lines:\n\n```yaml\nartifact: outputs/zz-a-v<N>.md\npublish: internal\n```\n\n'
    printf 'The status block, as an indented code block:\n\n    ---\n    artifact: outputs/zz-a-status.md\n    writer: zz-alpha\n    ---\n'
    printf '\nThe contract of a file this role reads, quoted in list form:\n\n```yaml\n---\nartifact: outputs/zz-b.md\nwriter: [zz-beta]\n---\n```\n'
    printf '\n### Output Quality Standards\n\n### Pre-Work Output 1: zz-a.md\n\nA heading shown as an example, fenced:\n\n```markdown\n### Output: outputs/zz-fenced.md\n```\n\nAnd one shown indented:\n\n    ### File: outputs/zz-indented.md\n'
    [ "$dft" = 'promptmiss' ] && printf '\n```yaml\n---\nartifact: outputs/zz-a2.md\nwriter: zz-alpha\n---\n```\n'
    [ "$dft" = 'quotebare' ] && printf '\nThe same contract quoted with a bare writer:\n\n```yaml\n---\nartifact: outputs/zz-b.md\nwriter: zz-beta\n---\n```\n'
    [ "$dft" = 'quotenowriter' ] && printf '\nThe same contract quoted with no writer:\n\n```yaml\n---\nartifact: outputs/zz-b.md\n---\n```\n'
    [ "$dft" = 'headmiss' ] && printf '\n### Output: outputs/zz-a3.md (its sections)\n\nA file this role declares by its heading alone.\n'
    [ "$dft" = 'headfile' ] && printf '\n### File: outputs/zz-f.md\n\nA file this role declares by its File heading alone.\n'
    [ "$dft" = 'headpre' ] && printf '\n### Pre-Work Output 2: zz-p.md\n\nA file this role declares by its Pre-Work heading alone, named bare.\n'
    [ "$dft" = 'listfirst' ] && printf '\nA block this role shares, its writer list naming this role first:\n\n```yaml\n---\nartifact: outputs/zz-l.md\nwriter: [zz-alpha, zz-beta]\n---\n```\n'
    [ "$dft" = 'listnospace' ] && printf '\nThe same block, its writer list written with no space after the comma:\n\n```yaml\n---\nartifact: outputs/zz-l.md\nwriter: [zz-alpha,zz-beta]\n---\n```\n'
  } > "$d/agents/zz-alpha.md"
  {
    printf '## Output Format\n\n```yaml\n---\nartifact: outputs/zz-b.md\nwriter: %s\n---\n```\n\n' "$bid"
    printf 'A section-owned block this role shares:\n\n```yaml\n---\nartifact: outputs/zz-b-sections.md\nwriter: [zz-alpha, %s]\n---\n```\n\n' "$bid"
    printf 'Another pair'"'"'s block, quoted for reference, read and never written:\n\n```yaml\n---\nartifact: outputs/zz-quoted.md\nwriter: %s\n---\n```\n' "$qlist"
    printf '\n### Output: outputs/zz-shared.md (its sections)\n\nThe setup seed this role writes once.\n'
    [ "$dft" = 'idambig' ] && printf '\n```yaml\n---\nartifact: outputs/zz-b.md\nwriter: zz-alpha\n---\n```\n'
  } > "$d/agents/zz-beta.md"
  return 0
}

# gj_counts <out> — the per-id finding counts a control arm reads.
gj_counts() {
  GJ_N0="$(grep -c '^FINDING J0 ' <<<"$1")"; GJ_N1="$(grep -c '^FINDING J1 ' <<<"$1")"
  GJ_N2="$(grep -c '^FINDING J2 ' <<<"$1")"
}

# gj_tally <assert-fn> <root> -> "<pass> <fail>" — an assertion's verdicts, counted in a
# subshell, so a vacuity arm shows each assertion renders exactly one FAIL and no PASS.
gj_tally() {
  ( pass=0; fail=0
    PASS() { pass=$((pass+1)); }; FAIL() { fail=$((fail+1)); }; show() { :; }
    "$1" "$2" >/dev/null 2>&1
    printf '%d %d' "$pass" "$fail" )
}

echo
echo "── Group GJ — control arms for group J: shown failing on each defect, passing on a correct world, and deriving its population."
GJ="$WORK/gj"; mkdir -p "$GJ"
for gjd in ok rowmiss promptmiss prose joinmiss anchor0 anchor2 badrow badprompt idambig countdrift nosection badclassrow norows noclasses dangling quotebare quotenowriter headmiss headfile headpre listfirst listnospace; do
  gj_world "$GJ/$gjd" "$gjd"
done

# GJ0 — MUST NOT FIRE. Integrity first: every near-miss plant is present in the world read.
GJ_INT=$(( $(grep -c '^    artifact: outputs/zz-a-status.md' "$GJ/ok/agents/zz-alpha.md") \
         + $(grep -c '^publish: internal' "$GJ/ok/agents/zz-alpha.md") \
         + $(grep -c -F 'writer: [zz-alpha, zz-gamma]' "$GJ/ok/agents/zz-beta.md") \
         + $(grep -c -F 'zz-alpha-legacy' "$GJ/ok/reference/data-architecture.md") \
         + $(grep -c -F '|  agent|PROMPT  FILE |' "$GJ/ok/CLAUDE.md") \
         + $(grep -c -F '| Zz Example |' "$GJ/ok/CLAUDE.md") \
         + $(grep -c -x -F 'writer: [zz-beta]' "$GJ/ok/agents/zz-alpha.md") \
         + $(grep -c -x -F '### Output Quality Standards' "$GJ/ok/agents/zz-alpha.md") \
         + $(grep -c -x -F '### Output: outputs/zz-fenced.md' "$GJ/ok/agents/zz-alpha.md") \
         + $(grep -c -x -F '    ### File: outputs/zz-indented.md' "$GJ/ok/agents/zz-alpha.md") \
         + $(grep -c -x -F '### Pre-Work Output 1: zz-a.md' "$GJ/ok/agents/zz-alpha.md") \
         + $(grep -c -x -F '### Output: outputs/zz-shared.md (its sections)' "$GJ/ok/agents/zz-beta.md") \
         + $(grep -c -F 'declares `outputs/zz-pending.md`, not written before' "$GJ/ok/CLAUDE.md") ))
GJ_OUT="$(roster_write_check "$GJ/ok")"; gj_counts "$GJ_OUT"
GJ_TAB=$'\t'   # the RJEXP separator, spelled rather than typed, so no copy of this line can lose it
GJ_EXP="$(sed -n "s/^RJEXP \([^${GJ_TAB}]*\)${GJ_TAB}\([^${GJ_TAB}]*\)${GJ_TAB}.*/\1>\2/p" <<<"$GJ_OUT" | tr '\n' ' ')"
GJ_UNJ="$(sed -n 's/^RJUNJOINED //p' <<<"$GJ_OUT")"
if [ "$GJ_INT" -ne 13 ]; then
  FAIL "GJ0: fixture integrity — the conforming world carries ${GJ_INT} of its 13 near-miss plants, so a silence here would prove nothing"
elif [ "$GJ_N0" -ne 0 ] || [ "$GJ_N1" -ne 0 ] || [ "$GJ_N2" -ne 0 ]; then
  FAIL "GJ0: MUST NOT FIRE — the conforming world raised J0=${GJ_N0} J1=${GJ_N1} J2=${GJ_N2}; a near-miss plant was read as a defect"; show "$GJ_OUT" 'J0|J1|J2'
elif [ "$GJ_EXP" != 'Zz Alpha>outputs/zz-a.md Zz Alpha>outputs/zz-shared.md Zz Alpha>outputs/zz-pending.md Zz Alpha>outputs/zz-a-v<N>.md Zz Alpha>outputs/zz-a-status.md Zz Beta>outputs/zz-b.md Zz Beta>outputs/zz-shared.md Zz Beta>outputs/zz-b-sections.md ' ]; then
  FAIL "GJ0: the expected set on the conforming world is '${GJ_EXP}' — a plant widened or narrowed it"
elif [ "$GJ_UNJ" != 'C1 C5 C6' ]; then
  FAIL "GJ0: the unjoined census is '${GJ_UNJ}', expected 'C1 C5 C6' — the hyphen-extended id zz-alpha-legacy (C6) must join nothing"
else
  PASS "GJ0: MUST NOT FIRE — all 13 near-miss plants present (a fenced copy of the roster header, a re-spaced and re-cased real header, an indented frontmatter block, a block with no writer, another pair's quoted writer list, a block quoting another agent's in the one-id list form, a hyphen-extended id, a class named only as declared and not yet written, a bare Pre-Work heading file name, a heading path followed by a parenthetical, and three headings that declare nothing: one with no colon, one fenced, one indented); no finding; the expected set is exactly the 8 pairs the world declares, 3 of them reachable only through the indented, writer-less and shared-list blocks and 1 named only inside its declared-not-written clause; C6 joins nothing"
fi

# gj_fire <id> <world> <want-finding-regex> <arm-id> <prose> — a MUST-FIRE arm over a BUILT
# world: exactly one finding of <id>, matching <want>, and the other two ids silent.
gj_fire() {
  local id="$1" w="$2" want="$3" aid="$4" prose="$5" out nid nwant nother vt
  out="$(roster_write_check "$GJ/$w")"; gj_counts "$out"
  case "$id" in J0) nid="$GJ_N0"; nother=$((GJ_N1+GJ_N2)) ;; J1) nid="$GJ_N1"; nother=$((GJ_N0+GJ_N2)) ;; *) nid="$GJ_N2"; nother=$((GJ_N0+GJ_N1)) ;; esac
  nwant="$(grep -c -E "^FINDING $id .*$want" <<<"$out")"
  case "$id" in J0) vt="$(gj_tally rj_assert_population "$GJ/$w")" ;; J1) vt="$(gj_tally rj_assert_named "$GJ/$w")" ;; *) vt="$(gj_tally rj_assert_join "$GJ/$w")" ;; esac
  arm "$id"
  if [ "$vt" != '0 1' ]; then
    FAIL "$aid: MUST FIRE — $prose: the $id assertion rendered pass/fail '$vt' over the defect, expected '0 1' — its finding limb does not turn the verdict"
  elif [ "$nwant" -ne 1 ] || [ "$nid" -ne 1 ]; then
    FAIL "$aid: MUST FIRE — $prose: expected exactly one $id finding matching the defect, got $nid $id finding(s) of which $nwant match"; show "$out" "$id"
  elif [ "$nother" -ne 0 ]; then
    FAIL "$aid: the defect leaked into another id ($nother finding(s)) — $prose is not isolated"; show "$out" 'J0|J1|J2'
  else
    PASS "$aid: MUST FIRE — $prose: exactly one $id finding, naming the defect; no other id raised; and the $id assertion renders one FAIL and no PASS over it"
  fi
}
gj_fire J1 rowmiss    '"Zz Beta" does not name "outputs/zz-shared.md".*§ 1.1 C4'                 GJ1 'a row omits a class its writer cell assigns (a prose W cell naming two writers)'
gj_fire J1 promptmiss '"Zz Alpha" does not name "outputs/zz-a2.md".*frontmatter agents/zz-alpha.md' GJ2 'a row omits a file its own prompt emits frontmatter for, which § 1.1 does not list'
gj_fire J1 prose      '"Zz Alpha" does not name "outputs/zz-a.md"'                                 GJ3 'a row mentions the path in prose only — a mention outside a code span is not a name'
gj_fire J2 joinmiss   '"Zz Beta" joins as writer id "zz-gamma"'                                    GJ4 'a prompt declares a writer id no § 1.1 W cell names'

# GJ5 — MUST FIRE, one structural cause per BUILT world; J0 names the cause, and J1 and J2
# withhold their verdicts rather than grading a partial population.
GJ5_BAD=''; GJ5_N=0
for gjc in 'anchor0|0 roster header row' 'anchor2|2 roster header row' 'badrow|splits into 5 cell' \
           'badprompt|names 0 prompt path' 'idambig|declares 2 bare writer id' 'countdrift|declares 8 class' \
           'nosection|carries 0 heading line' 'badclassrow|a class row splits into 8 cell'; do
  gjw="${gjc%%|*}"; gjm="${gjc#*|}"; GJ5_N=$((GJ5_N+1))
  gjo="$(roster_write_check "$GJ/$gjw")"
  gjh="$(grep -c -F "$gjm" <<<"$gjo")"
  gjt0="$(gj_tally rj_assert_population "$GJ/$gjw")"; gjt1="$(gj_tally rj_assert_named "$GJ/$gjw")"; gjt2="$(gj_tally rj_assert_join "$GJ/$gjw")"
  if [ "$gjh" -lt 1 ] || [ "$gjt0" != '0 1' ] || [ "$gjt1" != '0 1' ] || [ "$gjt2" != '0 1' ]; then GJ5_BAD="$GJ5_BAD$gjw(hit=$gjh J0=$gjt0 J1=$gjt1 J2=$gjt2) "; fi
done
arm J0
if [ -n "$GJ5_BAD" ]; then
  FAIL "GJ5: MUST FIRE — a structural defect was not named by J0, or J1/J2 graded over it rather than withholding: $GJ5_BAD"
else
  PASS "GJ5: MUST FIRE — each of ${GJ5_N} structural defects (header renamed, header duplicated, a 5-cell row, a row with no prompt span, a prompt with 2 writer ids, a heading count off by one, the § 1.1 heading absent, an 8-cell class row) is named by J0 with its own cause, and each of the three assertions renders one FAIL and no PASS over it"
fi

# GJ6 and GJ7 — the two quoted-block shapes the list form exists to avoid, each named by its
# finding. A bare foreign writer gives the quoting prompt a second id (J0); a block with no writer
# is read as the quoting agent's own write (J1). The one-id list form itself is a GJ0 plant.
gj_fire J0 quotebare     '"zz-alpha zz-beta".*writer: \[<id>\]'                                                GJ6 'a prompt quotes the frontmatter of another agent with a bare writer, so it declares two ids — the finding names the list form'
gj_fire J1 quotenowriter '"Zz Alpha" does not name "outputs/zz-b.md".*in a block with no writer.*writer: \[<id>\]' GJ7 'a prompt quotes the frontmatter of another agent with no writer, so the quoted file reads as one the quoting agent writes — the finding names the list form'

# GJ8 — the heading limb. A file declared by an Output heading alone, with no frontmatter block
# and no § 1.1 class, is expected in its agent's row; the finding names the heading as its source.
gj_fire J1 headmiss '"Zz Alpha" does not name "outputs/zz-a3.md".*the Output heading agents/zz-alpha.md:[0-9]+' GJ8 'a row omits a file its prompt declares only in an Output heading'

# ── ONE MUST-FIRE WORLD PER READER BRANCH. GJ0 to GJ8 were built one per ratified fix, so two of
# the heading limb's three forms and the writer list's split had no world in which removing the
# branch leaves a written file unexpected. The Pre-Work heading stands only in GJ0's conforming
# world, on a file other sources already expect; the File heading stands there only indented,
# as one the reader must not read; and every list there that names the reading prompt's own id
# names it last, after a comma and a space. Each world below declares one file by one branch
# and nowhere else. Its arm first reads that fact back from the built files, then requires
# exactly one J1 finding naming the row, the file and that one source — the source in its
# parentheses, so no second source can ride along.

# gj_mentions <world> <literal> -> how many lines of the world's charter, architecture document
# and prompts name <literal>, so an integrity limb can require that a file is declared on one
# line alone.
gj_mentions() {
  local n=0 c f
  for f in "$GJ/$1/CLAUDE.md" "$GJ/$1/$RJ_ARCH_REL" "$GJ/$1"/agents/*.md; do
    c="$(grep -c -F -- "$2" "$f" 2>/dev/null)"; n=$((n+${c:-0}))
  done
  printf '%d' "$n"
}

# gj_fire_int <read> <built> <what> <id> <world> <want> <arm-id> <prose> — gj_fire behind a
# fixture-integrity limb. <read> is the world's integrity figures as read from the built files,
# <built> the same figures as the generator builds them, each in the order <what> names. A world
# that does not carry them renders one FAIL, and no finding is read over it.
gj_fire_int() {
  local got="$1" need="$2" what="$3"; shift 3
  if [ "$got" != "$need" ]; then
    arm "$1"
    FAIL "$4: fixture integrity — the $2 world reads '${got}' where '${need}' is built (${what}), so a verdict over it would not measure the branch it names"
  else
    gj_fire "$@"
  fi
}

# GJF and GJP — the heading limb's other two forms, each alone. The Pre-Work form names its
# file bare, and the finding names it under outputs/.
GJF_INT="$(grep -c -x -F '### File: outputs/zz-f.md' "$GJ/headfile/agents/zz-alpha.md") $(gj_mentions headfile 'zz-f.md')"
gj_fire_int "$GJF_INT" '1 1' 'the File heading line; the lines naming zz-f.md in the world' \
  J1 headfile '"Zz Alpha" does not name "outputs/zz-f.md", which that agent writes \(the Output heading agents/zz-alpha.md:[0123456789]+\)' \
  GJF 'a row omits a file its prompt declares only in a File heading, "### File: <path>"'
GJP_INT="$(grep -c -x -F '### Pre-Work Output 2: zz-p.md' "$GJ/headpre/agents/zz-alpha.md") $(gj_mentions headpre 'zz-p.md')"
gj_fire_int "$GJP_INT" '1 1' 'the Pre-Work heading line; the lines naming zz-p.md in the world' \
  J1 headpre '"Zz Alpha" does not name "outputs/zz-p.md", which that agent writes \(the Output heading agents/zz-alpha.md:[0123456789]+\)' \
  GJP 'a row omits a file its prompt declares only in a Pre-Work heading, "### Pre-Work Output <N>: <file>", which names the file bare'

# GJW and GJC — a block whose writer list names the prompt's own id first. The list is split on
# its commas, so the id is a member wherever it stands in the list; GJC writes the list with no
# space after the comma. zz-beta.md's section-owned block carries GJW's list, its own id last.
GJW_INT="$(grep -c -x -F 'writer: [zz-alpha, zz-beta]' "$GJ/listfirst/agents/zz-alpha.md") $(grep -c -x -F 'artifact: outputs/zz-l.md' "$GJ/listfirst/agents/zz-alpha.md") $(gj_mentions listfirst 'zz-l.md')"
gj_fire_int "$GJW_INT" '1 1 1' 'the writer list line; the artifact line; the lines naming zz-l.md in the world' \
  J1 listfirst '"Zz Alpha" does not name "outputs/zz-l.md", which that agent writes \(the frontmatter agents/zz-alpha.md emits\)' \
  GJW 'a row omits a file its prompt declares only in a block whose writer list names that prompt first, writer: [zz-alpha, zz-beta]'
GJC_INT="$(grep -c -x -F 'writer: [zz-alpha,zz-beta]' "$GJ/listnospace/agents/zz-alpha.md") $(grep -c -x -F 'artifact: outputs/zz-l.md' "$GJ/listnospace/agents/zz-alpha.md") $(gj_mentions listnospace 'zz-l.md')"
gj_fire_int "$GJC_INT" '1 1 1' 'the writer list line; the artifact line; the lines naming zz-l.md in the world' \
  J1 listnospace '"Zz Alpha" does not name "outputs/zz-l.md", which that agent writes \(the frontmatter agents/zz-alpha.md emits\)' \
  GJC 'the same, its writer list written with no space after the comma, writer: [zz-alpha,zz-beta]'

# GJV — VACUITY and DEGRADATION: an empty roster, an empty class table, an unreadable prompt,
# and a root carrying neither input. Each assertion renders exactly one FAIL and no PASS.
mkdir -p "$GJ/empty"
GJV_BAD=''; GJV_N=0
for gjw in norows noclasses dangling empty; do
  for gjf in rj_assert_population rj_assert_named rj_assert_join; do
    GJV_N=$((GJV_N+1)); gjt="$(gj_tally "$gjf" "$GJ/$gjw")"
    [ "$gjt" = '0 1' ] || GJV_BAD="$GJV_BAD$gjw/$gjf=$gjt "
  done
  gjdg="$(getcount "$(roster_write_check "$GJ/$gjw")" J_DEGRADED)"
  case "$gjw" in dangling|empty) [ "${gjdg:-0}" -ge 1 ] || GJV_BAD="$GJV_BAD$gjw/degraded=${gjdg:-0} " ;; *) [ "${gjdg:-0}" -eq 0 ] || GJV_BAD="$GJV_BAD$gjw/degraded=$gjdg " ;; esac
done
arm J0
if [ -n "$GJV_BAD" ]; then
  FAIL "GJV: a degenerate world reached a PASS, or rendered more than one verdict: $GJV_BAD"
else
  PASS "GJV: VACUITY and DEGRADATION — over an empty roster, an empty class table, an unreadable prompt and a root with neither input, each of the three assertions renders exactly one FAIL and no PASS (${GJV_N} of ${GJV_N} probes), and an unread input is counted DEGRADED — never read as empty — while an empty-but-read input is not"
fi

# GJU — A ROSTER HEADER CELL READS THE SAME UNDER EVERY LOCALE. Two BUILT worlds, each read by the
# real reader under C and under the multibyte member gq_mb_pick chooses, by the rule GQL states:
#   nbsphead  the agent cell edged by U+00A0, before the word, after it and among ASCII spaces.
#             rj_trimv removes it under every locale, so the world reads exactly as the conforming
#             world does under C: the roster anchored, both rows read, nothing named.
#   widehead  the agent cell followed by U+3000, which rj_trimv keeps: the header is not the
#             roster's, and J0 names 0 roster header rows, under C as under UTF-8. Without it, a
#             trim that went back to [[:space:]] for every space but U+00A0 would read green here.
# Each world's two readings must also be byte-identical. The reader runs in a subshell that
# EXPORTS the locale, so lower's tr, which rj_norm forks, reads the same one.
GJU_MB="$(gq_mb_pick)"
gj_world "$GJ/nbsphead" nbsphead; gj_world "$GJ/widehead" widehead
GJU_OK="$( export LC_ALL=C; roster_write_check "$GJ/ok" )"
GJU_NC="$( export LC_ALL=C; roster_write_check "$GJ/nbsphead" )"
GJU_WC="$( export LC_ALL=C; roster_write_check "$GJ/widehead" )"
GJU_NM=''; GJU_WM=''
if [ -n "$GJU_MB" ]; then
  GJU_NM="$( export LC_ALL="$GJU_MB"; roster_write_check "$GJ/nbsphead" )"
  GJU_WM="$( export LC_ALL="$GJU_MB"; roster_write_check "$GJ/widehead" )"
fi
GJU_S=1
[ "$(grep -c -F "$GQ_NBSP" "$GJ/nbsphead/CLAUDE.md")" = '1' ] || GJU_S=0
grep -qF "|${GQ_NBSP}  agent ${GQ_NBSP}|PROMPT  FILE |" "$GJ/nbsphead/CLAUDE.md" || GJU_S=0
[ "$(grep -c -F "$GQ_WIDE" "$GJ/widehead/CLAUDE.md")" = '1' ] || GJU_S=0
grep -qF "|  agent${GQ_WIDE}|PROMPT  FILE |" "$GJ/widehead/CLAUDE.md" || GJU_S=0
arm J0
if [ "$GJU_S" -eq 0 ]; then
  FAIL "GJU: fixture integrity — a built roster header does not carry U+00A0 or U+3000 where its world places it, so a verdict here would prove nothing"
elif [ -z "$GJU_MB" ]; then
  FAIL "GJU: NO MULTIBYTE LOCALE — gq_mb_pick found no name under which U+00A0 reads as one character, so C was compared with nothing"
elif [ "$(getcount "$GJU_NC" J_ROWS)" = '2' ] && [ "$(grep -c '^FINDING ' <<<"$GJU_NC")" = '0' ] \
     && [ "$GJU_NC" = "$GJU_OK" ] && [ "$GJU_NM" = "$GJU_NC" ] \
     && [ "$(grep -c '^FINDING J0 CLAUDE.md carries 0 roster header row' <<<"$GJU_WC")" = '1' ] \
     && [ "$(grep -c '^FINDING ' <<<"$GJU_WC")" = '1' ] && [ "$GJU_WM" = "$GJU_WC" ]; then
  PASS "GJU: LOCALE-INVARIANT — a roster header whose agent cell is edged by U+00A0, before the word, after it and among ASCII spaces, anchors the roster under C and under ${GJU_MB}, and the world reads exactly as the conforming world reads (2 rows, nothing named); a header whose agent cell is followed by U+3000, which rj_trimv keeps, is not the roster's, and J0 names 0 roster header rows under both; each world's two readings are byte-identical. rj_trimv's whitespace set is trim's, fixed, so this verdict does not depend on the host's [[:space:]]"
else
  FAIL "GJU: a roster header cell read differently by locale, or not as specified — U+00A0 world: under C $(grep -c '^FINDING ' <<<"$GJU_NC") finding(s) and $(getcount "$GJU_NC" J_ROWS) row(s), under ${GJU_MB} $(grep -c '^FINDING ' <<<"$GJU_NM") finding(s); U+3000 world: under C $(grep -c '^FINDING ' <<<"$GJU_WC"), under ${GJU_MB} $(grep -c '^FINDING ' <<<"$GJU_WM") (want 0, 0, 1, 1, the U+00A0 world reading as the conforming one does, and each pair identical). First finding: $(grep -h '^FINDING ' <<<"$GJU_NC"$'\n'"$GJU_NM"$'\n'"$GJU_WC"$'\n'"$GJU_WM" | awk 'NR == 1')"
fi

# gj_live <dir> — a byte copy of the four live inputs this group reads.
gj_live() {
  mkdir -p "$1/agents" "$1/reference" "$1/${RJ_KEY_SKILL%/*}"
  cp "$ROOT/CLAUDE.md" "$1/CLAUDE.md"; cp "$ROOT/$RJ_ARCH_REL" "$1/$RJ_ARCH_REL"
  cp "$ROOT"/agents/*.md "$1/agents/"; cp "$ROOT/$RJ_KEY_SKILL" "$1/$RJ_KEY_SKILL"
}

# GJL — MUST FIRE on the live roster: the traveller model is removed from a copy of the
# Enrichment row. The mutation is asserted to have landed before the verdict is read.
GJL="$WORK/gjl"; gj_live "$GJL"
GJL_BEFORE="$(grep -c -F '`outputs/traveler-model.md`' "$GJL/CLAUDE.md")"
sed 's/^\(| Enrichment |.*\)`outputs\/traveler-model\.md`/\1outputs\/traveler-model.md/' "$GJL/CLAUDE.md" > "$GJL/CLAUDE.md.new" && mv "$GJL/CLAUDE.md.new" "$GJL/CLAUDE.md"
GJL_AFTER="$(grep -c -F '`outputs/traveler-model.md`' "$GJL/CLAUDE.md")"
GJL_DIFF="$(diff "$ROOT/CLAUDE.md" "$GJL/CLAUDE.md" | grep -c '^>')"
GJL_OUT="$(roster_write_check "$GJL")"; gj_counts "$GJL_OUT"
GJL_HIT="$(grep -c -E '^FINDING J1 .*"Enrichment" does not name "outputs/traveler-model.md".*§ 1.1 C[0-9]+; the frontmatter agents/00-enrichment.md emits' <<<"$GJL_OUT")"
arm J1
if [ "$GJL_DIFF" -ne 1 ] || [ "$GJL_AFTER" -ne $((GJL_BEFORE-1)) ]; then
  FAIL "GJL: fixture integrity — the span was not removed from exactly one line of the Enrichment row (lines changed: ${GJL_DIFF}; spans ${GJL_BEFORE} -> ${GJL_AFTER}), so this arm has no defect to detect"
elif [ "$GJ_N1" -ne 1 ] || [ "$GJL_HIT" -ne 1 ] || [ "$GJ_N0" -ne 0 ] || [ "$GJ_N2" -ne 0 ]; then
  FAIL "GJL: MUST FIRE — with the traveller model removed from the live Enrichment row the check reported J1=${GJ_N1} (matching: ${GJL_HIT}), J0=${GJ_N0}, J2=${GJ_N2}"; show "$GJL_OUT" 'J0|J1|J2'
else
  PASS "GJL: MUST FIRE on the live inputs — the traveller model removed from a copy of the Enrichment row is named by exactly one J1 finding, from both sources (§ 1.1's writer column and the frontmatter agents/00-enrichment.md emits); the copy differs from the tree in that one line"
fi

# GJD — DERIVATION: one agent, its prompt and its class added to a live copy. The population
# grows by exactly what was added and no finding appears — so nothing here is a held list.
GJD="$WORK/gjd"; gj_live "$GJD"
GJD_BASE="$(roster_write_check "$ROOT")"
sed 's/^\(| Validator | .*\)$/\1\
| Zz Derived | `agents\/zz-derived.md` | `outputs\/zz-derived.md` | never |/' "$GJD/CLAUDE.md" > "$GJD/CLAUDE.md.new" && mv "$GJD/CLAUDE.md.new" "$GJD/CLAUDE.md"
printf '## Output\n\n```yaml\n---\nartifact: outputs/zz-derived.md\nwriter: zz-derived\n---\n```\n' > "$GJD/agents/zz-derived.md"
gjn="$(getcount "$GJD_BASE" J_DECLARED)"
sed -e "s/^\(### 1\.1 .*\)(${gjn})\$/\1($((gjn+1)))/" \
    -e "/^### 1\.1 /,/^### 1\.2 /s/^\(| ${gjn} | .*\)\$/\1\\
| $((gjn+1)) | \`outputs\/zz-derived.md\` | zz-derived | \`rebuilt-each-synthesis\` | \`derived\` | \`internal\` | Venue |/" \
    "$GJD/$RJ_ARCH_REL" > "$GJD/arch.new" && mv "$GJD/arch.new" "$GJD/$RJ_ARCH_REL"
GJD_OUT="$(roster_write_check "$GJD")"; gj_counts "$GJD_OUT"
GJD_DR=$(( $(getcount "$GJD_OUT" J_ROWS) - $(getcount "$GJD_BASE" J_ROWS) ))
GJD_DC=$(( $(getcount "$GJD_OUT" J_CLASSES) - $(getcount "$GJD_BASE" J_CLASSES) ))
GJD_DE=$(( $(getcount "$GJD_OUT" J_EXPECTED) - $(getcount "$GJD_BASE" J_EXPECTED) ))
GJD_BN=$(( $(grep -c '^FINDING J' <<<"$GJD_BASE") ))
if [ "$(grep -c 'zz-derived' "$GJD/CLAUDE.md")" -ne 1 ] || [ "$(grep -c 'zz-derived' "$GJD/$RJ_ARCH_REL")" -ne 1 ]; then
  FAIL "GJD: fixture integrity — the added agent did not land in both the roster and § 1.1 copies"
elif [ "$GJD_DR" -ne 1 ] || [ "$GJD_DC" -ne 1 ] || [ "$GJD_DE" -ne 1 ]; then
  FAIL "GJD: DERIVATION — adding one agent, prompt and class moved rows by ${GJD_DR}, classes by ${GJD_DC} and expected pairs by ${GJD_DE}; each must move by exactly 1"
elif [ "$(( GJ_N0 + GJ_N1 + GJ_N2 ))" -ne "$GJD_BN" ]; then
  FAIL "GJD: the added agent changed the finding count ($GJD_BN on the tree, $(( GJ_N0 + GJ_N1 + GJ_N2 )) with the addition) — a conforming addition must raise nothing"; show "$GJD_OUT" 'J0|J1|J2'
else
  PASS "GJD: DERIVATION — one agent, its prompt and its class added to a copy of the live inputs move the roster rows, the class rows and the expected pairs by exactly 1 each and raise nothing. The population is read from the tree; none of it is held here"
fi

# ── GJK — controls for J3, each over a byte copy of the live inputs, because what J3 asserts is
# about those inputs. Each mutation is checked to have landed before any verdict is read, and the
# arms a spoke's leaving is meant to be invisible to read J0, J1 and J2 as well. Built on the tree,
# they inherit it: J3 red on the tree turns GJKA and GJKD red too, and J3 is resolved first.
gk_edit() {  # gk_edit <dir> <file> <sed-script> — one edit to a copy, leaving the number of changed lines in GK_DIFF
  sed -e "$3" "$1/$2" > "$1/$2.new" && mv "$1/$2.new" "$1/$2"
  GK_DIFF="$(diff "$ROOT/$2" "$1/$2" | grep -c '^[<>]')"
}
# gk_fires <dir> <want-regex> <arm-id> <prose> — J3 fires with a finding matching <want>, its
# assertion renders one FAIL and no PASS, and group J's own three stay green.
gk_fires() {
  local d="$1" want="$2" aid="$3" prose="$4" out hit vt v0 v1 v2
  out="$(research_key_check "$d")"
  hit="$(grep -c -E "^FINDING J3 .*$want" <<<"$out")"
  vt="$(gj_tally rj_assert_key "$d")"; v0="$(gj_tally rj_assert_population "$d")"
  v1="$(gj_tally rj_assert_named "$d")"; v2="$(gj_tally rj_assert_join "$d")"
  arm J3
  if [ "$hit" -lt 1 ]; then
    FAIL "$aid: MUST FIRE — $prose: no J3 finding matched the defect"; show "$out" 'J3'
  elif [ "$vt" != '0 1' ]; then
    FAIL "$aid: MUST FIRE — $prose: the J3 assertion rendered pass/fail '$vt' over the defect, expected '0 1'"
  elif [ "$v0" != '1 0' ] || [ "$v1" != '1 0' ] || [ "$v2" != '1 0' ]; then
    FAIL "$aid: $prose was meant to be invisible to J0, J1 and J2, and they rendered '$v0', '$v1' and '$v2' — this arm no longer isolates J3"
  else
    PASS "$aid: MUST FIRE — $prose: J3 names the defect and renders one FAIL and no PASS, while J0, J1 and J2 stay green over it"
  fi
}
RKW="$WORK/gk"; mkdir -p "$RKW"

# GJKA — AC2. A second outputs/ path on a spoke's row leaves that spoke in the key. The row is shown
# to carry two paths first, which is the count the retired rule would have read it out on.
gj_live "$RKW/a"
gk_edit "$RKW/a" CLAUDE.md 's/^\(| Food | .*`outputs\/food-list\.md`\)/\1, `outputs\/zz-second.md` (its sections)/'
GKA_SPANS="$(grep -E '^\| Food \| ' "$RKW/a/CLAUDE.md" | grep -o '`outputs/[^`]*`' | grep -c .)"
GKA_OUT="$(research_key_check "$RKW/a")"
GKA_SET="$(sed -n 's/^RJKEYSET //p' <<<"$GKA_OUT")"; GKA_N3="$(grep -c '^FINDING J3 ' <<<"$GKA_OUT")"
GKA_VT="$(gj_tally rj_assert_key "$RKW/a")"
arm J3
if [ "$GK_DIFF" -ne 2 ] || [ "$GKA_SPANS" -ne 2 ]; then
  FAIL "GJKA: fixture integrity — the Food row in the copy names ${GKA_SPANS} outputs/ path(s) with ${GK_DIFF} changed line(s), where 2 and one replaced line (2 in diff) are built"
elif [ "$GKA_N3" -ne 0 ] || [ "$GKA_VT" != '1 0' ] || [ "$GKA_SET" != "$RJ_KEY_PIN" ]; then
  FAIL "GJKA: MUST NOT FIRE — a second outputs/ path on the Food row moved the key: J3 raised ${GKA_N3} finding(s), rendered '${GKA_VT}', and derived '${GKA_SET}'. If J3 is red on the tree, resolve that first"; show "$GKA_OUT" 'J3'
else
  PASS "GJKA: MUST NOT FIRE — the Food row names 2 outputs/ paths, and the key still reads '${GKA_SET}'. The retired count would have read that row out; the Output File cell is no input to this derivation"
fi

# GJKR, GJKP, GJKL — AC3. A spoke leaves the key by each of its three inputs in turn.
gj_live "$RKW/r"; gk_edit "$RKW/r" CLAUDE.md '/^| Transport | /d'
gk_int="$GK_DIFF"
if [ "$gk_int" -ne 1 ]; then arm J3; FAIL "GJKR: fixture integrity — removing the Transport row changed ${gk_int} line(s), where 1 is built"
else gk_fires "$RKW/r" '"transport" has left' GJKR 'the Transport row removed from the roster'; fi
gj_live "$RKW/p"; gk_edit "$RKW/p" "$RJ_ARCH_REL" '/^### 1\.1 /,/^### 1\.2 /s/^\(| 6 | `outputs\/food-list\.md` .*\)`researched`/\1`derived`/'
gk_int="$GK_DIFF"
if [ "$gk_int" -ne 2 ]; then arm J3; FAIL "GJKP: fixture integrity — flipping C6's provenance changed ${gk_int} diff line(s), where one replaced line (2) is built"
else gk_fires "$RKW/p" '"food" has left' GJKP 'C6 moved from researched to derived'; fi
gj_live "$RKW/l"; gk_edit "$RKW/l" "$RJ_ARCH_REL" '/^### 1\.1 /,/^### 1\.2 /s/^\(| 7 | `outputs\/nightlife-list\.md` .*\)`accumulate-append`/\1`rebuilt-each-synthesis`/'
gk_int="$GK_DIFF"
if [ "$gk_int" -ne 2 ]; then arm J3; FAIL "GJKL: fixture integrity — flipping C7's lifecycle changed ${gk_int} diff line(s), where one replaced line (2) is built"
else gk_fires "$RKW/l" '"nightlife" has left' GJKL 'C7 moved from accumulate-append to rebuilt-each-synthesis'; fi

# GJKH — the other direction, and the equality. C20 is the hub's and accumulates: marked researched,
# it admits a row whose Agent cell is not its id, so the pin and the equality each name it.
gj_live "$RKW/h"; gk_edit "$RKW/h" "$RJ_ARCH_REL" '/^### 1\.1 /,/^### 1\.2 /s/^\(| 20 | `outputs\/change-summary\.md` .*\)`derived`/\1`researched`/'
gk_int="$GK_DIFF"
GKH_OUT="$(research_key_check "$RKW/h")"
GKH_J="$(grep -c -E '^FINDING J3 "hub planner" has joined' <<<"$GKH_OUT")"; GKH_E="$(grep -c -E '^FINDING J3 the roster row "Hub Planner" is admitted' <<<"$GKH_OUT")"
GKH_VT="$(gj_tally rj_assert_key "$RKW/h")"
arm J3
if [ "$gk_int" -ne 2 ]; then
  FAIL "GJKH: fixture integrity — flipping C20's provenance changed ${gk_int} diff line(s), where one replaced line (2) is built"
elif [ "$GKH_J" -ne 1 ] || [ "$GKH_E" -ne 1 ] || [ "$GKH_VT" != '0 1' ]; then
  FAIL "GJKH: MUST FIRE — with C20 marked researched the pin limb fired ${GKH_J} time(s), the equality limb ${GKH_E}, and the assertion rendered '${GKH_VT}'"; show "$GKH_OUT" 'J3'
else
  PASS "GJKH: MUST FIRE — a class of the hub's marked researched admits the Hub Planner row, and J3 names it twice: it joined the key, and its Agent cell is not its writer id"
fi

# GJKC and GJKN — the declared residual, both ways. C18 leaves the researched classes, so its
# declaration outlives its ground; a second class joins nothing. C18 gaining a writer reaches the
# same limb, and J1 fires beside it there, because a writer's row must then name the class's file,
# so this arm takes the mutation that leaves J1 out of it.
gj_live "$RKW/c"; gk_edit "$RKW/c" "$RJ_ARCH_REL" '/^### 1\.1 /,/^### 1\.2 /s/^\(| 18 | .*\)`researched`/\1`derived`/'
gk_int="$GK_DIFF"
if [ "$gk_int" -ne 2 ]; then arm J3; FAIL "GJKC: fixture integrity — C18's provenance edit changed ${gk_int} diff line(s), where one replaced line (2) is built"
else gk_fires "$RKW/c" 'C18 is declared in RJ_KEY_RESIDUAL' GJKC "C18 no longer researched, so its declaration has outlived its ground"; fi
gj_live "$RKW/n"
gkn="$(getcount "$(roster_write_check "$ROOT")" J_DECLARED)"
gk_edit "$RKW/n" "$RJ_ARCH_REL" "s/^\(### 1\.1 .*\)(${gkn})\$/\1($((gkn+1)))/
/^### 1\.1 /,/^### 1\.2 /s/^\(| ${gkn} | .*\)\$/\1\\
| $((gkn+1)) | \`outputs\/zz-nowriter.md\` | zz-nowriter | \`accumulate-append\` | \`researched\` | \`internal\` | Venue |/"
gk_int="$GK_DIFF"
if [ "$gk_int" -ne 3 ]; then arm J3; FAIL "GJKN: fixture integrity — adding a class changed ${gk_int} diff line(s), where a heading replaced (2) and a row added (1) are built"
else gk_fires "$RKW/n" "C$((gkn+1)) is researched, and its W cell names no roster writer" GJKN 'a second researched class joins no row'; fi

# GJKD — DERIVATION, both arms. A spoke added whole — row, prompt, class — needs no edit to the verb:
# it reaches the derived set. With the pin as it stands J3 names it; with the pin moved J3 is silent.
# A guard that failed on any change would pass the red arm and prove nothing, so the green is load-bearing.
gj_live "$RKW/d"
gk_edit "$RKW/d" CLAUDE.md 's/^\(| Validator | .*\)$/\1\
| Zzspoke | `agents\/zz-spoke.md` | `outputs\/zz-spoke.md` | never |/'
printf '## Output\n\n```yaml\n---\nartifact: outputs/zz-spoke.md\nwriter: zzspoke\n---\n```\n' > "$RKW/d/agents/zz-spoke.md"
gk_edit "$RKW/d" "$RJ_ARCH_REL" "s/^\(### 1\.1 .*\)(${gkn})\$/\1($((gkn+1)))/
/^### 1\.1 /,/^### 1\.2 /s/^\(| ${gkn} | .*\)\$/\1\\
| $((gkn+1)) | \`outputs\/zz-spoke.md\` | zzspoke | \`accumulate-append\` | \`researched\` | \`internal\` | Venue |/"
GKD_SKILL="$(diff "$ROOT/$RJ_KEY_SKILL" "$RKW/d/$RJ_KEY_SKILL" | grep -c '^[<>]')"
GKD_RED="$(research_key_check "$RKW/d")"; GKD_RN="$(grep -c '^FINDING J3 "zzspoke" has joined' <<<"$GKD_RED")"; GKD_RALL="$(grep -c '^FINDING J3 ' <<<"$GKD_RED")"
GKD_GRN="$( RJ_KEY_PIN="$RJ_KEY_PIN zzspoke"; research_key_check "$RKW/d" )"; GKD_GN="$(grep -c '^FINDING J3 ' <<<"$GKD_GRN")"
GKD_SET="$(sed -n 's/^RJKEYSET //p' <<<"$GKD_GRN")"
arm J3
if [ "$GKD_SKILL" -ne 0 ]; then
  FAIL "GJKD: fixture integrity — the verb file in the copy differs from the tree, so 'no edit to the verb' is not what this arm shows"
elif [ "$GKD_RN" -ne 1 ] || [ "$GKD_RALL" -ne 1 ]; then
  FAIL "GJKD: RED ARM — with the pin unmoved J3 raised ${GKD_RALL} finding(s), ${GKD_RN} of them naming the added spoke; 1 and 1 are owed. If J3 is red on the tree, resolve that first"; show "$GKD_RED" 'J3'
elif [ "$GKD_GN" -ne 0 ] || [ "$GKD_SET" != "$RJ_KEY_PIN zzspoke" ]; then
  FAIL "GJKD: GREEN ARM — with the pin moved J3 raised ${GKD_GN} finding(s) and derived '${GKD_SET}'"; show "$GKD_GRN" 'J3'
else
  PASS "GJKD: DERIVATION, BOTH ARMS — a spoke added whole reaches the derived set with no edit to the verb file; J3 names it while the pin stands and is silent once the pin moves. The verb's set is derived; the pin is what makes a change to it visible"
fi

# GJKT — the verb's own text, both directions, each one edit to a copy.
gj_live "$RKW/t1"; gk_edit "$RKW/t1" "$RJ_KEY_SKILL" 's/^\*\*Working out the set opens no prompt\.\*\*/**Admit a row whose Output File cell names exactly one path under outputs\/.** &/'
gk_d1="$GK_DIFF"; GKT1="$(grep -c -E '^FINDING J3 .*§ research carries "exactly one path"' <<<"$(research_key_check "$RKW/t1")")"
gj_live "$RKW/t2"; gk_edit "$RKW/t2" "$RJ_KEY_SKILL" '/^## research$/,/^## check$/s/`accumulate-append`/`rebuilt-each-synthesis`/g'
gk_d2="$GK_DIFF"; GKT2="$(grep -c -E '^FINDING J3 .*§ research does not carry "`accumulate-append`"' <<<"$(research_key_check "$RKW/t2")")"
GKT_VT1="$(gj_tally rj_assert_key "$RKW/t1")"; GKT_VT2="$(gj_tally rj_assert_key "$RKW/t2")"
arm J3
if [ "$gk_d1" -ne 2 ] || [ "$gk_d2" -lt 2 ]; then
  FAIL "GJKT: fixture integrity — the two edits to the verb's text changed ${gk_d1} and ${gk_d2} diff line(s)"
elif [ "$GKT1" -ne 1 ] || [ "$GKT_VT1" != '0 1' ]; then
  FAIL "GJKT: MUST FIRE — the retired count put back into § research raised ${GKT1} matching finding(s) and rendered '${GKT_VT1}'"
elif [ "$GKT2" -ne 1 ] || [ "$GKT_VT2" != '0 1' ]; then
  FAIL "GJKT: MUST FIRE — an anchor removed from § research raised ${GKT2} matching finding(s) and rendered '${GKT_VT2}'"
else
  PASS "GJKT: MUST FIRE, BOTH WAYS — the retired count put back into § research is named, and so is a derivation anchor taken out of it. This reads tokens, and does not show that an agent follows the sentence"
fi

# GJKV — VACUITY and DEGRADATION. Each degenerate world renders one FAIL and no PASS: no researched
# class, a roster with no rows, a class table with no rows, an unreadable prompt, and a root with
# neither input.
gj_live "$RKW/v"; gk_edit "$RKW/v" "$RJ_ARCH_REL" '/^### 1\.1 /,/^### 1\.2 /s/`researched`/`derived`/'
GKV_BAD=''; GKV_N=0
for gkw in "$RKW/v" "$GJ/norows" "$GJ/noclasses" "$GJ/dangling" "$GJ/empty"; do
  GKV_N=$((GKV_N+1)); gkt="$(gj_tally rj_assert_key "$gkw")"
  [ "$gkt" = '0 1' ] || GKV_BAD="$GKV_BAD${gkw##*/}=$gkt "
done
arm J3
if [ -n "$GKV_BAD" ]; then
  FAIL "GJKV: a degenerate world reached a PASS, or rendered more than one verdict: $GKV_BAD"
else
  PASS "GJKV: VACUITY and DEGRADATION — over no researched class, an empty roster, an empty class table, an unreadable prompt and a root with neither input, the J3 assertion renders exactly one FAIL and no PASS (${GKV_N} of ${GKV_N})"
fi

arm N1
NEEDLES_SAVE=( "${NEEDLES[@]}" )
NEEDLES+=( 'trailing ' )
if grep -q '^FINDING N1 ' <<<"$(needle_check)"; then
  PASS "GN1: flagged, naming N1 — a needle that does not survive the haystack's normalisation, and is not registered UNTRIMMED, is a build error rather than a silent non-match"
else FAIL "GN1: a needle failing norm(needle) == needle was NOT flagged"; fi
NEEDLES=( "${NEEDLES_SAVE[@]}" )

# ── the grammar control: the minimal widening admits junk the alternation rejects.
# The two list sizes are COUNTED as the lists are walked, never spelled in the message: a
# literal there is a frozen denominator that drifts silently the moment a form is added.
GRAM_OK=1; GRAM_TRUE=0
for gc in "${BT}/trip status${BT}" "${BT}/trip-record .publish-slug${BT}" "${BT}/trip-decommission --archive${BT}" "${BT}/trip-new${BT}" "${BT}/trip-publish list${BT}" "${BT}/trip-record .a-b${BT}"; do
  GRAM_TRUE=$((GRAM_TRUE+1))
  [[ "$gc" =~ $CELL_RE ]] || GRAM_OK=0
done
GRAM_BAD=0; GRAM_MAL=0
# The last two are the SET-SHAPED cells, and they belong in the MALFORMED list rather than
# the true one. That is the whole proof that the grammar was extended by a new CLASS and not
# widened: CELL_RE is shared with adr4_check, whose §4 column contract is one form -> one
# key, so a grammar that admitted either of these would silently re-grade that table too.
for gc in "${BT}/trip <verb>${BT}" "${BT}/trip-new new (create)${BT}" "${BT}/Trip status${BT}" "${BT}trip status${BT}" "${BT}/trip status extra${BT}" "${BT}/trip_status${BT}" "${BT}/trip -status${BT}" "${BT}/trip-record .${BT}" "${AMB_MARK}${BT}/trip status${BT}${AMB_SEP}${BT}/trip check${BT}" "${BT}/trip status${BT}${AMB_SEP}${BT}/trip check${BT}"; do
  GRAM_MAL=$((GRAM_MAL+1))
  [[ "$gc" =~ $CELL_RE ]] && GRAM_BAD=$((GRAM_BAD+1))
done
MIN_ADMITS_JUNK=0
[[ "${BT}/trip --.x${BT}" =~ $CELL_RE_MINIMAL ]] && MIN_ADMITS_JUNK=1
ALT_REJECTS_JUNK=1
[[ "${BT}/trip --.x${BT}" =~ $CELL_RE ]] && ALT_REJECTS_JUNK=0
if [ "$GRAM_OK" -eq 1 ] && [ "$GRAM_BAD" -eq 0 ] && [ "$MIN_ADMITS_JUNK" -eq 1 ] && [ "$ALT_REJECTS_JUNK" -eq 1 ]; then
  PASS "G-GR: grammar control — ${GRAM_TRUE} true forms admitted, ${GRAM_MAL} malformed rejected, and the MINIMAL widening admits the junk cell the ALTERNATION rejects. A leading dot is part of an identity; a double dash is a spelling variant the key rule normalises away; the two can never co-occur, so the grammar must not express both at once. The malformed list includes BOTH set-shaped cells — marked and unmarked — so the single-target grammar is asserted UNCHANGED by the slice that admitted the set class: a set is parsed by its own classifier and its MEMBERS are what this regex grades"
else
  FAIL "G-GR: grammar control — true admitted=$GRAM_OK, malformed admitted=$GRAM_BAD, minimal admits junk=$MIN_ADMITS_JUNK, alternation rejects junk=$ALT_REJECTS_JUNK"
fi

# ── the DERIVATION mutation pair. This is the arm a green run on unchanged state cannot
# satisfy. Both arms, or neither: a guard that failed on ANY change would pass the red
# arm while proving nothing, so the green arm is load-bearing. Both trees are BUILT from
# tuples — the rename is a different tuple table, never a patch over a generated file.
GM1="$WORK/gm1"; gen_tree "$GM1" ok  ok "${WORLD_MUT[@]}"
GM2="$WORK/gm2"; gen_tree "$GM2" mut ok "${WORLD_MUT[@]}"
if grep -q "checkx" "$GM1/skills/trip/SKILL.md" && ! grep -q "checkx" "$GM1/CLAUDE.md" \
   && grep -q "checkx" "$GM2/skills/trip/SKILL.md" && grep -q "checkx" "$GM2/CLAUDE.md"; then
  PASS "GM-a: fixture integrity — one tree carries the rename in the command file ONLY; the other carries the same rename on BOTH surfaces"
  M1="$(run_tree "$GM1")"; M2="$(run_tree "$GM2")"
  if grep -q '^FINDING ' <<<"$M1" && grep -q 'checkx' <<<"$M1"; then
    PASS "GM-b: RED ARM — a verb renamed in a command file with the charter untouched turns the guard red and NAMES the affected key. The verb population is DERIVED, not remembered"
  else
    FAIL "GM-b: RED ARM — a one-sided rename did NOT turn the guard red, or did not name the affected key: $(printf '%s' "$M1" | grep '^FINDING ' | awk 'NR == 1')"
  fi
  if grep -q '^FINDING ' <<<"$M2"; then
    FAIL "GM-c: GREEN ARM — the same rename applied to BOTH surfaces was still flagged, so the red arm proves only that the guard dislikes change: $(printf '%s' "$M2" | grep '^FINDING ' | awk 'NR <= 3' | tr '\n' ' ')"
  else
    PASS "GM-c: GREEN ARM — the same rename applied to BOTH surfaces stays green. Both arms, or neither: a green run on unchanged state does not satisfy this control; only the pair does"
  fi
else
  FAIL "GM-a: fixture integrity — the mutation pair was not constructed; GM-b and GM-c would prove nothing"
fi

# ── the ZERO-VERB world. The banner argues that at zero declared verbs every coverage
# unit is a command, every cell is verbless, and K1/K2/K3 collapse TERM FOR TERM into the
# retired forward / reverse / injectivity. That argument was the slice's central claim and
# was ASSERTED NOWHERE IN CODE: no arm built the world it describes. The same world is
# also the only one that reaches V0's ZERO-ROWS clause — both existing V0 arms (GV0,
# GV0b) drive the ANCHOR site instead, so the clause the collapse argument turns on was
# armed by nothing. This arm does both jobs on one constructed world: a charter whose
# Step-1 cells are all verbless, against command files that keep the requirement-table
# header row and declare no rows under it.
GZV="$WORK/gzv"; gen_tree "$GZV" verbless norows
arm V0
ZV_FILES=0; ZV_OK=1
for gf in "$GZV/skills"/*/SKILL.md; do
  [ -e "$gf" ] || continue
  ZV_FILES=$((ZV_FILES+1))
  grep -qF '| verb | lifecycle | mode | destination | depth |' "$gf" || ZV_OK=0
  # a data row is the one shape gen_cmd renders for a declared verb; its absence is the
  # defect, so it is probed as an absence rather than assumed from the generator argument
  grep -qF '| ACTIVE | any | any | G8 |' "$gf" && ZV_OK=0
done
if [ "$ZV_FILES" -gt 0 ] && [ "$ZV_OK" -eq 1 ]; then
  PASS "GZV-a: fixture integrity — the ZERO-VERB world was constructed: ${ZV_FILES} command files, each carrying a requirement-table header row at fence depth 0 and no data row beneath it"
  ZVOUT="$(run_tree "$GZV")"
  if grep -q '^FINDING V0 .*carries no data rows' <<<"$ZVOUT"; then
    PASS "GZV-b: flagged, naming V0 — the ZERO-ROWS clause fires. This is the emission site neither other V0 arm reaches: GV0 removes the table and GV0b duplicates its header row, so both land on the ANCHOR clause and this one was armed by nothing"
  else
    FAIL "GZV-b: a world of requirement tables with no data rows did NOT raise V0's zero-rows clause"
  fi
  ZV_UNITS="$(getcount "$ZVOUT" UNITS)"
  if ! grep -q '^DECL ' <<<"$ZVOUT" && [ "${ZV_UNITS:-0}" -eq "$ZV_FILES" ]; then
    PASS "GZV-c: COLLAPSE — the record stream carries no declaration at all, and the coverage-unit enumeration is ${ZV_UNITS} units across ${ZV_FILES} command files. Every unit therefore came from the verbless fallback and every unit is a COMMAND, so K1/K2/K3 quantify over commands and are the retired forward / reverse / injectivity term for term. DEMONSTRATED on a constructed world, not argued in a comment"
  else
    FAIL "GZV-c: COLLAPSE — the zero-verb world yielded ${ZV_UNITS:-?} coverage units across ${ZV_FILES} command files, or the stream still carried a declaration; the degeneracy argument does not hold on it"
  fi
  if grep -q '^FINDING ' <<<"$ZVOUT"; then
    PASS "GZV-d: REACHABILITY — that same world is RED. The verbless fallback contributes coverage units only on a run that is already failing, which is what the banner now states in place of the retired claim that the branch is reachable where a file 'legitimately declares a table with no rows'. There is no such legitimate state: the zero-rows clause forbids it"
  else
    FAIL "GZV-d: REACHABILITY — the zero-verb world returned no finding, so the fallback CAN execute on a green run and the banner's reachability statement is false"
  fi
else
  FAIL "GZV-a: fixture integrity — the ZERO-VERB world was not constructed (${ZV_FILES} file(s), shape ok=${ZV_OK}); GZV-b through GZV-d would prove nothing"
fi

# ── a fresh specificity token, minted per run and never written into the repository.
# A published token stops being impossible.
TOKEN="tx$$$(date +%s)$RANDOM"
TOKHITS=0
for gp in "$MD" "${CONTRACT_EXTRA[@]+"${CONTRACT_EXTRA[@]}"}" "$ADR" "$PUB" "$SELF"; do
  [ -f "$gp" ] && grep -qF "$TOKEN" "$gp" && TOKHITS=$((TOKHITS+1))
done
for gp in "$CDIR"/*/SKILL.md; do
  [ -e "$gp" ] && grep -qF "$TOKEN" "$gp" && TOKHITS=$((TOKHITS+1))
done
CTLHITS=0
grep -qF 'trip-contract-header' "$ROOT/$CONTRACT_REL" && CTLHITS=$((CTLHITS+1))
if [ "$TOKHITS" -eq 0 ] && [ "$CTLHITS" -eq 1 ]; then
  PASS "G-TOK: specificity — a token minted for this run and never written into the repository resolves against nothing across the charter${CONTRACT_EXTRA:+ and the contract at $CONTRACT_REL}, the command surface, the ADR, the publish script and this guard. The zero is a real zero, not a dead matcher: the same matcher returns non-zero on a known-present needle"
else
  FAIL "G-TOK: specificity — a per-run token resolved against $TOKHITS file(s), and the control needle resolved $CTLHITS time(s) where 1 was required"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group W — the CH-3 W-test, over the authored command and conduct text.
#
# ADR-026 § Decision 5 gives every channel a W-test and an R-test, and states that a channel
# with no stated test is unenforced regardless of the rule. CH-3's W-test — provenance-marking
# never establishes consent — was prose. consentmark_check above is the predicate; this block
# is its verdict on the real tree and the arms that keep the verdict honest.
#
# THE VERDICT STANDS ON COUNTS THE CHECK PRODUCED. An empty file set, or a scan that graded no
# sentence, is a failure in the NOT-EVALUATED register and never a pass; and the population is
# printed with the count of its sentences found negated, so a reader sees what the zero is a
# zero over. The population on the real tree is small by nature — this is a prohibition the
# corpus already honours — which is exactly why the arms below carry the weight.
#
# It runs here, after every other group and before group Y, because its arms register an id
# and group Y reads the registrations.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group W — the CH-3 W-test over the authored command and conduct text."
W_OUT="$(consentmark_check "$ROOT")"
W_FILES="$(getcount "$W_OUT" WFILES)"; W_SENT="$(getcount "$W_OUT" WSENT)"
W_NEG="$(getcount "$W_OUT" WNEG)"; W_SCAN="$(getcount "$W_OUT" WSCAN)"
W1A="$(surface W1)"
if has_finding "$W_OUT" "$W1A"; then FAIL "W1: a sentence in command or conduct text binds a provenance mark to consent with no negation in its clause — $(( ${W_SENT:-0} - ${W_NEG:-0} )) of ${W_SENT:-0} population sentence(s)"; show "$W_OUT" 'W1'
elif [ "${W_FILES:-0}" -eq 0 ] || [ "${W_SCAN:-0}" -eq 0 ]; then FAIL "W1: NOT EVALUATED — the W-test read ${W_FILES:-0} file(s) and graded ${W_SCAN:-0} sentence(s). An empty population is a failure here, never a pass: nothing was graded"
elif [ "${W_SENT:-0}" -ne "${W_NEG:-0}" ]; then FAIL "W1: ${W_SENT:-0} sentence(s) bind a provenance mark to a consent word and only ${W_NEG:-0} of them negate it, yet no finding was emitted for the difference — the check's own counts disagree with its findings"
else PASS "W1: no sentence binds a provenance mark to consent without negating it — ${W_SENT} sentence(s) name a mark and a consent word and all ${W_NEG} negate the word within ${W_WINDOW} words before it in its own clause, or by a non- prefix, over ${W_SCAN} sentence(s) in ${W_FILES} file(s): each verb file and each file bundled beside one, each agent prompt, the charter${CONTRACT_EXTRA:+, the contract at $CONTRACT_REL} and the guided-entry carrier. RESIDUAL, stated: a negation inside that window that does not bind the consent word reads as negated; a paraphrase outside the lexicon is not seen; and this grades the authored text a session follows, not a session. Arms GW1, GW1t, GW1n and GW1d each plant an unnegated sentence and require the finding; arm GW1e plants one whose negation sits six words before the consent word, in its own clause and one word past the window, and requires the finding as well; arm G0w requires four negated ones counted and none flagged"; fi

# G0w — MUST-NOT-FIRE, over the conforming world built for G0. Every fixture charter carries
# four sentences that name a mark and a consent word and negate the word, each a different
# way. The arm requires all four COUNTED in the population and all four counted negated, so it
# is a measurement: a scan that read nothing reports a population of zero and fails here.
G0W_S=1
if [ -f "$G0/CLAUDE.md" ]; then
  grep -qxF 'Provenance-marking records that a value is second-hand and never establishes consent.' "$G0/CLAUDE.md" || G0W_S=0
  grep -qxF "A ${BT}[THIRD-PARTY]${BT} mark records that a value was relayed; it never establishes that its subject agreed to it being kept." "$G0/CLAUDE.md" || G0W_S=0
  grep -qxF "A value marked ${BT}[THIRD-PARTY]${BT} is non-consented by construction." "$G0/CLAUDE.md" || G0W_S=0
  grep -qxF "A ${BT}[THIRD-PARTY]${BT} mark does not mean the subject agreed." "$G0/CLAUDE.md" || G0W_S=0
else
  G0W_S=0
fi
G0W_OUT="$(consentmark_check "$G0")"
G0W_SENT="$(getcount "$G0W_OUT" WSENT)"; G0W_NEG="$(getcount "$G0W_OUT" WNEG)"
G0W_F="$(grep -c '^FINDING W1 ' <<<"$G0W_OUT")"
if [ "$G0W_S" -ne 1 ]; then
  FAIL "G0w: fixture integrity — the conforming tree's charter does not carry the four negated sentences, so a zero here would prove nothing"
elif [ "${G0W_SENT:-0}" -eq 4 ] && [ "${G0W_NEG:-0}" -eq 4 ] && [ "${G0W_F:-1}" -eq 0 ]; then
  PASS "G0w: MUST-NOT-FIRE — over the conforming tree the W-test counts exactly 4 sentences naming a provenance mark and a consent word, finds all 4 negated, and emits no W1. The four negate differently — never two words back, never at the far edge of the window in the consent word's own clause, the non- prefix, and not — so the green rests on each route rather than on one"
else
  FAIL "G0w: over the conforming tree the W-test counted ${G0W_SENT:-0} population sentence(s) and ${G0W_NEG:-0} negated where 4 and 4 were required, and emitted ${G0W_F:-?} W1 finding(s) where 0 was — it is either blind to a sentence it should count or reading a negated consent word as a bound one"
fi

# wctl — the must-fire arm for W1, in ctl's shape with one thing added: the finding must NAME
# the consent word the planted sentence carries. ctl asks only that the id fired; here the word
# is the evidence that the predicate reached the token it was planted for and not another.
wctl() {  # wctl <id> <cmd-defect> <consent-word> <label> <integrity-probe>
  local id="$1" mdd="$2" word="$3" label="$4" probe="$5"
  local d="$WORK/$id"; gen_tree "$d" ok "$mdd"
  arm W1
  if ! eval "$probe"; then FAIL "${id}a: fixture integrity — the deliberate defect is absent; ${id}b would prove nothing"; return; fi
  PASS "${id}a: fixture integrity — the deliberate defect is present"
  local out hits named
  out="$(run_tree "$d")"
  hits="$(grep -c '^FINDING W1 ' <<<"$out")"
  named="$(grep -c "^FINDING W1 .*(${Q}${word}${Q})" <<<"$out")"
  if [ "${hits:-0}" -eq 1 ] && [ "${named:-0}" -eq 1 ]; then PASS "${id}b: flagged, exactly one W1 and it names '${word}' — $label"
  elif [ "${hits:-0}" -eq 0 ]; then FAIL "${id}b: the deliberate defect was NOT flagged ($label)"
  else FAIL "${id}b: flagged, but ${hits} W1 finding(s) of which ${named} name '${word}' where exactly one naming it was required ($label)"; fi
}
wctl GW1  consentmark consented "a provenance mark stated to record that the person consented" 'grep -qxF "An entry marked ${BT}[OPERATOR-PROVIDED]${BT} records that the person consented to keep it." "$WORK/GW1/skills/trip-record/SKILL.md"'
wctl GW1t consentwrap agreed "the same binding hard-wrapped across two lines — found by the paragraph join, not by a line scan" 'grep -qxF "The ${BT}[THIRD-PARTY]${BT} mark" "$WORK/GW1t/skills/trip-record/SKILL.md" && grep -qxF "means the person agreed." "$WORK/GW1t/skills/trip-record/SKILL.md"'
wctl GW1n consenttail consented "a negation in the same sentence but in the NEXT clause, after a comma and so — it does not bind the consent word" 'grep -qxF "An entry marked ${BT}[OPERATOR-PROVIDED]${BT} records that the person consented to keep it, so do not ask them again." "$WORK/GW1n/skills/trip-record/SKILL.md"'
wctl GW1d consentdash agreed "the mark spelled in words and a negation after a spaced EM DASH — the engine-parity arm for the multi-byte separator" 'grep -qxF "The provenance mark is the record that the person agreed ${EMDASH} never ask twice." "$WORK/GW1d/skills/trip-record/SKILL.md"'
# GW1e pins the window from ABOVE. The four arms above carry no negation in the consent word's
# clause at all, and the farthest negation G0w's sentences carry sits five words back — so
# between them they hold five against four and say nothing of six. This arm plants the
# labelled case that tells the two apart: a negation SIX words before the consent word, in its
# own clause. It is flagged at five; at six it is read as negated, and the arm fails.
wctl GW1e consentedge agreed "a negation six words before the consent word, in its own clause — one word past the window, so it is not read as negating it; the arm that fails if the window widens" 'grep -qxF "[OPERATOR-PROVIDED] entries need no second check because the person agreed." "$WORK/GW1e/skills/trip-record/SKILL.md"'

# ═════════════════════════════════════════════════════════════════════════════════
# Group Y — the assertion inventory, machine-checked against this file.
#
# The emittable ids are DERIVED from this file's own emission sites, never held as a
# list, so an id added below is in the denominator on the same commit. The mapping is
# asserted TOTAL in both directions: every emittable id is surfaced by a reporting group
# AND exercised by a control arm, and every id a group surfaces or an arm exercises is
# one this guard can actually emit. This is what stops a finding from being emitted by
# no group, and a group from testing for an id no code emits.
#
# WHAT PER-ID TOTALITY DOES AND DOES NOT ESTABLISH. The unit of this inventory is the
# finding ID, not the emission SITE. Several ids are emitted from more than one site with
# a different predicate behind each — V0 has an ANCHOR clause and a ZERO-ROWS clause, V1
# has a field-count clause and an empty-identity clause, V3 has a no-region clause and a
# many-regions clause — and an id counts as armed here the moment ONE of its sites is
# reached. So Y2 is a sound guarantee that NO ID IS UNREACHABLE. It is NOT a guarantee
# that every predicate is exercised, and it must not be read as one. That gap is not
# hypothetical: the site the collapse argument turns on — V0's ZERO-ROWS clause — sat
# unarmed under a green Y2 until arm GZV was added, because both V0 arms drive the anchor
# site. The unarmed-SITE population is strictly larger than the unarmed-ID population and
# this guard does not measure it. The granularity is a property of the CRITERION this
# inventory implements, not a defect in the implementation of it; stated here rather than
# left to be inferred from a green.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group Y — the assertion inventory, derived from this file and checked in both directions."
EMIT_MARK="printf ${Q}FIND""ING "
# The three populations are ARRAYS, and every membership test below passes its haystack
# as a quoted array expansion. They were space-joined strings tested through an UNQUOTED
# word-split haystack — the exact transport parse_command_file's header note describes as
# failing in both directions once a member can carry a space. The ids here happen not to,
# so nothing was misreported; the inventory group nonetheless ran on the one transport the
# rest of this guard exists to eliminate, which is not a difference worth keeping.
DECLARED=()
while IFS= read -r yline || [ -n "$yline" ]; do
  case "$yline" in
    *"$EMIT_MARK"*)
      yrest="${yline#*"$EMIT_MARK"}"
      yid="${yrest%% *}"
      [[ "$yid" =~ ^[A-Z][0-9]$ ]] || continue
      in_list "$yid" "${DECLARED[@]+"${DECLARED[@]}"}" || DECLARED+=( "$yid" )
      ;;
  esac
done < "$SELF"

SURFACED=(); ARMED=()
while IFS= read -r yid || [ -n "$yid" ]; do
  [ -n "$yid" ] && SURFACED+=( "$yid" )
done <<< "$(sort -u "$SURF_LOG")"
while IFS= read -r yid || [ -n "$yid" ]; do
  [ -n "$yid" ] && ARMED+=( "$yid" )
done <<< "$(sort -u "$ARM_LOG")"

y_ms=""; y_ma=""; y_es=""; y_ea=""
for yid in "${DECLARED[@]+"${DECLARED[@]}"}"; do
  in_list "$yid" "${SURFACED[@]+"${SURFACED[@]}"}" || y_ms="$y_ms$yid "
  in_list "$yid" "${ARMED[@]+"${ARMED[@]}"}"       || y_ma="$y_ma$yid "
done
for yid in "${SURFACED[@]+"${SURFACED[@]}"}"; do in_list "$yid" "${DECLARED[@]+"${DECLARED[@]}"}" || y_es="$y_es$yid "; done
for yid in "${ARMED[@]+"${ARMED[@]}"}";    do in_list "$yid" "${DECLARED[@]+"${DECLARED[@]}"}" || y_ea="$y_ea$yid "; done

NDECL=${#DECLARED[@]}
if [ "$NDECL" -eq 0 ]; then
  FAIL "Y0: no emittable finding id was derived from this file — the inventory check would be vacuous"
else
  PASS "Y0: ${NDECL} emittable finding ids derived from this file's own emission sites, not held as a list"
fi
if [ -z "$y_ms" ] && [ -z "$y_es" ]; then
  PASS "Y1: every emittable id is surfaced by at least one reporting group, and every id a group surfaces is one this guard can emit"
else
  [ -n "$y_ms" ] && FAIL "Y1: emittable ids surfaced by no group: $y_ms"
  [ -n "$y_es" ] && FAIL "Y1: groups test for ids no code emits: $y_es"
fi
if [ -z "$y_ma" ] && [ -z "$y_ea" ]; then
  PASS "Y2: every emittable id is exercised by at least one control arm, and every id an arm exercises is one this guard can emit. The mapping id -> group -> arm is TOTAL in both directions"
else
  [ -n "$y_ma" ] && FAIL "Y2: emittable ids exercised by no control arm: $y_ma"
  [ -n "$y_ea" ] && FAIL "Y2: control arms exercise ids no code emits: $y_ea"
fi

# ═════════════════════════════════════════════════════════════════════════════════
# Group PF — this file's own verdicts do not depend on process scheduling.
#
# A verdict site of the form `if <writer> pipes-into grep -q; then` is a live defect under
# the `pipefail` set at the top of this file, not a style preference: grep -q exits on
# first match, the writer dies on SIGPIPE, and pipefail reports the pipeline as failed
# although the match succeeded. Measured on an unchanged tree before it was fixed: 10 red
# runs in 30, across TWO arms (GR2 and GX1b) that share nothing but the shape.
#
# Why a standing arm rather than a comment: the two arms it was OBSERVED on are
# `if <test>; then PASS` sites, where the spurious status is a false RED and someone
# notices. has_finding()'s 31 call sites are inverted — `if has_finding …; then FAIL` —
# where the same status is a false GREEN on a state that carries the finding. The
# dangerous direction is the one nobody would see, so the shape is what is asserted
# absent, not the two places it happened to surface.
#
# The needle is assembled from two pieces for the same reason EMIT_MARK is: this scan
# reads THIS FILE, so a literal spelling of the shape in the detector would make the
# detector match itself and report a defect it just introduced.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group PF — no verdict in this file is decided by a pipeline's exit status."
PF_PIPE_SHAPE='| grep -'"q"
PF_PIPE_TIGHT='|grep -'"q"
PF_BAD=0; PF_GOOD=0
while IFS= read -r pfline || [ -n "$pfline" ]; do
  case "$pfline" in
    *"$PF_PIPE_SHAPE"*|*"$PF_PIPE_TIGHT"*) PF_BAD=$((PF_BAD+1)) ;;
  esac
  case "$pfline" in
    *'grep -q'*'<<<'*) PF_GOOD=$((PF_GOOD+1)) ;;
  esac
done < "$SELF"
# Graded in the order that makes the zero mean something: a detector that finds no
# instance of the CORRECT form is broken, and its zero on the incorrect form would be a
# probe failure wearing a pass. Same rule as K3 and L4b — an empty input is broken, not
# clean.
if [ "$PF_GOOD" -eq 0 ]; then
  FAIL "PF1: the scan found 0 here-string grep -q sites in this file, so its zero on the pipeline shape proves nothing — the convention or the scan has moved, and neither verdict below is trustworthy"
elif [ "$PF_BAD" -eq 0 ]; then
  PASS "PF1: ${PF_GOOD} grep -q sites in this file, 0 of them pipelines — no verdict here can be flipped by a SIGPIPE race under pipefail. The sensitivity arm fired (${PF_GOOD} > 0), so the zero is a measurement rather than an empty scan"
else
  FAIL "PF1: ${PF_BAD} verdict site(s) in this file pipe into grep -q under pipefail — grep -q exits on first match, the writer takes SIGPIPE, and the pipeline reports failure on a successful match. Use the here-string form instead; it is a simple command, so pipefail has nothing to aggregate"
fi

# ═════════════════════════════════════════════════════════════════════════════════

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
# carries 33 of them — more than the suite where the defect was found. A guard installed only where the defect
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
#   31 of these are the SAME shape over the SAME subject — `if has_finding …; then
#   FAIL …` with the PASS on the else limb, where an absent has_finding exits 127 and
#   lands on the PASS. G0b and GM-c are here-string probes over a captured output: an
#   empty capture matches nothing and reads as a clean run.
MD_LEGACY='N1 A1 V1 V2 V3 V4 V5 B1 B2 B3 B4 K0 K1 K2 K3 S1 E1 E2 E3 E4 E5 F1 F2 F3 F4 F5 R2 H1 H2 H3 H4 G0b GM-c'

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

# ── REGISTERED WITH md_flips — group Q's three verdicts, the first assertions in this suite to be
# registered. They were written in the remediated form from the start, so they need no
# remediation first; and they sit here, after MD4 and MD5, so every MD[Q…] verdict stands on an
# oracle whose sensitivity and specificity were measured on this run. Each assertion calls
# grant_table_check itself, so removing that function removes the evidence the verdict reads.
#
# CLAUSE 6 OPT-OUT, DECLARED RATHER THAN LEFT SILENT: the verb files those assertions read are
# FILES, not functions, and cannot be `unset -f`. Their removal is a degenerate POPULATION, not a
# degenerate subject. COMPENSATING POSITIVE CONTROL: GQV builds two degenerate populations — an
# empty verb root, and a verb file that is a link to nothing — and requires exactly one FAIL and
# no PASS from each of the three; GQK builds a third, readable verb files that carry no grant
# table, and requires the same of Q0; GQ1 to GQ6, GQ8 and GQ9 plant each defect in a BUILT file
# and observe the flip by identifier.
#
# The declared residual in MD2 is still this suite's registration queue for every site written
# before the rule: registration requires such an assertion to be remediated first, because an
# oracle asked to certify a still-blind assertion turns the suite red for a defect it is
# reporting rather than causing, and every entry that leaves MD_LEGACY gains an MD[...] arm in
# the same edit.
md_flips grant_table_check 'Q0' gq_assert_anchor "$CDIR"
md_flips grant_table_check 'Q1' gq_assert_rows   "$CDIR"
md_flips grant_table_check 'Q2' gq_assert_grants "$CDIR"

# ── REGISTERED WITH md_flips — group J's four verdicts. Each assertion calls
# roster_write_check itself or through research_key_check, so removing that function removes the
# evidence, and each verdict must then report exactly one FAIL and no PASS. J3 is registered
# against both. Appended after group Q's registrations.
md_flips roster_write_check 'J0' rj_assert_population "$ROOT"
md_flips roster_write_check 'J1' rj_assert_named "$ROOT"
md_flips roster_write_check 'J2' rj_assert_join "$ROOT"
md_flips research_key_check 'J3' rj_assert_key "$ROOT"
md_flips roster_write_check 'J3' rj_assert_key "$ROOT"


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
# ── WHY THIS GROUP IS HERE AND NOT ONLY IN THE SUITE WHERE IT WAS FOUNDED ────────
# The rule was founded in the trip-resolution-contract suite, after that suite shipped two
# verdict arms unable to fail and both were found by a human reading predicates at Stage 7
# rather than by a check. The shape is not local to that suite. When this group was installed
# here its walker was first run over every guard suite, and it found the shape in one of them,
# three guards, rewritten in the same change. A guard whose failure branch is unreachable
# reports PASS forever, and that PASS is indistinguishable from a real one in every run, so a
# rule enforced in one suite leaves the growth surface of the others unguarded. The same
# group, the same walker and the same controls ship in every guard suite, each over its own
# source, so a finding is reported by the suite whose arm it is.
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

# Group Z — the guard mutates none of the surfaces it reads. The watch set is those
# surfaces plus the workflow that runs this guard — see tree_state for its derivation. It
# is NOT the whole tree, and the Z1 line states that scope rather than claiming a
# tree-wide property this comparison does not establish.
# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "── Group Z — non-mutation over the watched surfaces."
STATE_AFTER="$(tree_state)"
if [ "$STATE_BEFORE" = "$STATE_AFTER" ]; then
  PASS "Z1: the ${WATCHED} watched surfaces are byte-identical before and after this run — the charter${CONTRACT_EXTRA:+ and the contract at $CONTRACT_REL}, ADR-007, the publish script, this guard, this slice's workflow, the command reference, the guided-entry carrier at the engine root, each verb file and each file bundled beside one, the architecture document, each agent prompt, the two intake forms, the artifact validator and each example person and group record — so every fixture was built under the temporary directory. SCOPE: the watch set is the surfaces this guard reads plus its own workflow, derived from the paths above; it is not the whole tree, and a write outside it is not observed here"
else
  FAIL "Z1: the working tree changed during this run; a guard that mutates what it grades is not a guard"
fi

echo
printf 'Result: \033[1;32m%d passed\033[0m, \033[1;31m%d failed\033[0m, \033[1;33m%d skipped\033[0m\n' "$pass" "$fail" "$skip"
rc=0
[ "$fail" -eq 0 ] || rc=1
# STRICT SKIP MODE — a skip is a failure unless its group is declared. Contract adopted
# unchanged from scripts/test-publish-guard.sh: same variable names, same semantics, same
# group-id convention. This suite declares NO expected skips, because it has no
# dependency-gated group — no Node, no gh, no network. So every skip fails the run.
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
