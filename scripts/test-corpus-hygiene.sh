#!/usr/bin/env bash
#
# test-corpus-hygiene.sh — the corpus-hygiene guard suite.
#
#   ./scripts/test-corpus-hygiene.sh
#
# Grades the tracked markdown corpus — and, in class F alone, every tracked shell file and every
# workflow run: value — for the defect classes that survive a reorganisation
# because nothing mechanical looks for them. Each was repaired by hand at least once, and
# most came back — inside the very work that removed them. Their number is not written here,
# per the rule below: a tally in this banner is a copy with no assertion behind it, and this
# one had already gone stale by the time the class after it was added.
#
# ── WHAT IT ASSERTS ──────────────────────────────────────────────────────────────
#   A    CITATION FORM. A `.md` basename written bare, where that basename resolves to
#        exactly one tracked file whose home is a durable repo-qualified path. This is a
#        citation-form rule and NOT a basename tally: a bare basename is correct usage when
#        the thing named is a per-trip artifact CLASS living at a templated path, so
#        `examples/` and `trips/` are excluded by construction, as are table rows that put
#        the directory in an adjacent cell. The home map is DERIVED from the tracked tree
#        on every run; this file holds no list of citable documents.
#   B    LINE-NUMBER LOCATORS. A `path.ext:NNN` reference in tracked markdown, IN THE BARE
#        SPELLING ONLY. A line number is the least durable reference form there is — it rots
#        on the next insertion above it, silently, and points at whatever moved into its
#        place. The in-scope population is empty, so this group renders VACUOUS rather than a
#        bare PASS, and group CTL is the only thing that ever exercises it. Its surface arm B0
#        comes first and fails a walk that could not open a listed file or read no line, so
#        that verdict is reached only over a walk that read the tree.
#
#        THE SCOPE IS NARROWER THAN THE NAME, DELIBERATELY, AND THE GAP IS REPORTED ON EVERY
#        RUN. B1's pattern requires the extension to sit immediately against the colon, so a
#        locator whose path is code-spanned — the form this corpus actually writes, where the
#        closing backtick falls between the extension and the colon — is outside it, as is
#        one whose digits carry emphasis. The gate is narrow by the width of one markdown
#        delimiter. That is now a DECLARATION rather than a blind spot: b.awk measures the
#        wider population too, the group prints both figures and their difference beside its
#        verdict, and the VACUOUS line says in terms that it is the predicate's verdict and
#        not the corpus's. No numeral appears here, per the rule below; both are derived.
#
#        WHY NARROWED RATHER THAN WIDENED, which was the live alternative. Widening the
#        pattern to the spelling the corpus uses was measured first, over the whole tracked
#        tree rather than over one change's files: it finds a population that is entirely
#        content one in-flight change authored, with NOTHING pre-existing — so widening would
#        not turn this gate red on another author's work. It would turn it red on that
#        change's own two records, whose locators are paired with verbatim quotations of the
#        text they address. Converting them is a content change to reasoned records, on a
#        scale no scope decision inside this file is entitled to force, and B1's own
#        remediation line already prescribes the quotation those sites carry. So the boundary
#        is written down and reported instead. Widening stays available to a change whose
#        scope is those records, and it is a one-delimiter edit to the pattern below plus the
#        conversions it then requires.
#   C    BASIS-FREE COUNT ASSERTIONS. A count asserted about a countable corpus population
#        while carrying no re-derivable basis. The unit is the SENTENCE — see the note on
#        the unit below, which records why. A count is NOT a defect for being a count; it is
#        a defect for being unreproducible. Four basis forms are admitted, each already
#        demonstrated in this corpus, and a sentence carrying one is not a site:
#
#          F1  ANCHORED MEASUREMENT — the sentence names the commit it was probed at, or
#              says "as of", or calls itself a baseline. Frozen to a point in history, so
#              it cannot go stale. Exemplar: reference/adr/ADR-010-per-traveler-approval-
#              collection.md, which asserts a tracked-file count against a live tree that
#              has since grown, and is CORRECT because the same sentence pins the probe.
#          F1' HISTORICAL — the sentence is in the past tense, or says the state no longer
#              holds. It describes a state that was, which is not a claim about now.
#          F2  DERIVED REGION — the assertion sits inside a `<!-- …: derived -->` region
#              regenerated from its source on every run, or carries an inline
#              `<!-- count: … -->` marker. Exemplar: the command-surface region in
#              reference/command-reference.md, graded by scripts/test-command-taxonomy.sh.
#          F3  RECONCILED RULE — the sentence writes out the arithmetic, so a change moves
#              a countable that can be re-derived. Exemplar: reference/data-model.md, which
#              also STATES this convention: "The denominator is stated as a rule, not as a
#              number."
#          F4  AGREEMENT-PINNED POPULATION — several homes assert equal and a marked
#              population is the reference. Exemplars: groups ST and CA in
#              scripts/test-artifact-schema.sh. F4 is not recognised by a token in the
#              sentence; it is recognised by the count-assertion-digest fence, which is
#              what group C compares against.
#
#        Three further shapes are not counts at all and are excluded: a LOCATOR (`§ 4`,
#        `row 10`, `step 3` — an address, not a census), a THRESHOLD (`minimum`, `at least`,
#        `per` — a requirement, not a measurement), and a YEAR, PRICE or VERSION.
#
#        The residual — every count assertion that carries none of those — is DECLARED per
#        path in the `count-assertion-digest` fence in reference/data-architecture.md and
#        asserted in BOTH DIRECTIONS. That is what makes this a pin and not an allowlist.
#        An allowlist entry blinds a file permanently; a pinned population still fails when
#        an already-listed file gains one more, which is where this defect class actually
#        recurred. A removed assertion whose row was not updated fails too, on group ST's
#        warrant: a floor cannot see the deletion of one of two sites.
#
#   D    ADR RECORD NUMBERING. A record number carried by two record files or by two index
#        rows; a number inside the sequence carried by no record and DECLARED by no row; and
#        a disagreement between the index and the directory in either direction. Two
#        concurrent branches each shipped a DIFFERENT record at one number and every required
#        check stayed green. The reason nothing objected is structural: the two records have
#        different FILENAMES, so each change is an add of a distinct path and the merge has
#        nothing to conflict on; the only file the two changes share is the index, and a
#        resolution that keeps both rows leaves the collision on the default branch. It was
#        caught by hand, and by hand is not a gate.
#
#        THE DELIBERATE GAP IS DECLARED, NOT SPECIAL-CASED. The convention forbids reuse and
#        renumbering, so a withdrawn record leaves a permanent hole — and a hole is not a
#        defect for being a hole, it is a defect for being unaccounted for. Gaps are therefore
#        DECLARED per number in the `adr-number-declaration` fence in reference/adr/README.md
#        and asserted in BOTH DIRECTIONS, on the same device and for the same reason as class
#        C's digest: an undeclared gap fails, and a declared number that is occupied, that
#        sits outside the span, or that is not readable as a number fails too. That second
#        direction is what keeps a declaration from outliving the gap it excepts. A row
#        carrying only a number is not a declaration — the reader requires both columns — and
#        its number still reads undeclared, which arm CTL-D4-BAD-GAP asserts rather than
#        leaves to be discovered.
#
#        THE SCOPE IS NARROWER THAN THE NAME, DELIBERATELY, AND THE BOUNDARY IS DECLARED.
#        Three things this group reads past rather than grades, so a green is not read as
#        more than it is. A row's record is the FIRST record-file link in it — the table's
#        key cell — so a citation in a later cell is a reference and not a second row. The
#        row's LINK TEXT is not compared against its target: a row whose label names one
#        record over a link to another's file names a file that exists, and is graded by the
#        target alone. And the number's SPELLING is ungraded: the recogniser takes the digit
#        run from the basename rather than a fixed width, so a mis-padded `ADR-27-…` is
#        numbered 27 and participates in every assertion here — but nothing fails it for the
#        padding the convention asks for. Each is a live remediation rather than a hole
#        nobody noticed, and reaching any of them is an edit to the recogniser below.
#
#        THE SPAN'S FLOOR IS THE FIRST NUMBER, NOT THE LOWEST ONE OBSERVED. Anchoring the
#        floor at the observed minimum would make a missing lowest number the one hole
#        nothing can see, because removing it moves the floor down with it.
#
#        A NUMBER THE REGISTER NAMES IS ACCOUNTED FOR. Class I's register, in that same index,
#        carries one row per number taken, and a number is taken before its record lands — so a
#        record can land above a number another branch still holds. That number is carried by no
#        record and declared by no gap row, and it is not lost: D2 reads the register as a
#        second account of the sequence and stays silent on a number a register row names. Arm
#        CTL-D2-REG holds that silence, and arm CTL-D2-REG-OTHER holds its bound — a register
#        row accounts for its own number and for no other.
#
#        WHAT THAT READ GIVES UP, DECLARED. Class I requires a row for every record above its
#        floor and requires the rows to be consecutive, so on any tree class I passes every
#        number between that floor and the highest record has a row, and D2 cannot fire above
#        the floor there. A number nothing carries reads, above the floor, as a hold class I
#        reports on every run and never fails. D2 keeps its whole reach at and below the floor.
#        And the two classes share that fence from here on: a change that takes this read out
#        declares, in the `adr-number-declaration` fence and in the same commit, every number
#        the register names that no record carries and a record stands above, or D2 fails on
#        each. .github/workflows/corpus-hygiene.yml states that under its partial rollback.
#   E    AN OWNED RULE IS STATED ONCE AND CITED. A [THIRD-PARTY] party member's standing — no
#        `## Group` roster row, and counted in `- **Total travelers:**` as an unnamed member — is
#        stated once, under the heading CH_E_OWNER_HEAD in CH_E_OWNER_DOC. Three surfaces once
#        gave three different answers to it, each restating the rule rather than citing it, and
#        every required check stayed green. The unit is group C's sentence, read by the SAME
#        segmenter (seg.awk), over every tracked markdown file but three declared exclusions:
#        reference/adr/ (records state and weigh answers, and a hypothetical there fires both
#        codes), examples/ (fixtures and witnesses) and CHANGELOG.md (history).
#
#        A STANDING sentence carries `third-party` (T) and one of `roster row`, `total
#        travelers`, `group roster` or `roster member` (S), as literal substrings of its
#        normalised text, never regex. E0 — the owner heading is not present exactly once, or
#        its region (the heading to the next heading) holds no standing sentence; an empty
#        surface lands here too. E1 — a standing sentence outside the owner region that does
#        not carry the heading's text. E2 — a standing sentence anywhere, the owner's own
#        included, that states a contrary standing in the lexicon below.
#
#        NORMALISATION: lowercase; remove backticks, `*`, `_` and every `>`; map a typographic
#        apostrophe to `'`; collapse whitespace. A token is a run of [a-z0-9'].
#        QUOTE RUNS: group E's reader joins each run of consecutive `>`-led lines into one unit,
#        the leading marker of each line after the first stripped, before calling the shared
#        sentences(). The shared isblockstart() starts a new unit at every `>`-led line, so
#        without this join a sentence hard-wrapped inside a blockquote reaches E as two
#        fragments and is never a standing sentence. The join is E-local: group C's units and
#        counts do not move. Every `>` left inside a unit is then removed by the normalization,
#        where it carries no token.
#
#        THE CONTRARY LEXICON is token-based and portable — no \b and no interval expression,
#        so it runs the same under an operator's awk and CI's. NEG is a token in {no not never
#        nor without cannot}, or one ending in n't.
#          CA      a verb in {has have holds hold keeps keep gets get takes take occupies occupy
#                  carries carry retains retain}, then a determiner in {a an their its one his
#                  her}, then `roster` followed by `row`/`rows`, starting within the next 4
#                  tokens. Void when a NEG lies among the 3 tokens before the verb.
#          CB'-i   a count verb {counted count counts counting included include includes
#                  including} WITH a NEG among its 3 preceding tokens, then {in toward towards
#                  into}, then `total travelers` starting within the next 4 tokens. The negation
#                  is required here, not voiding. The required negation is void when a `row`
#                  or `rows` token lies between it and the count verb: that negation belongs to
#                  a row clause ("has no roster row, counted in …"), not to the count.
#          CB'-ii  {excluded exclude excludes omitted omit omits}, then `from`, then `total
#                  travelers` within 4 tokens. Void when negated.
#          CB'-iii `no place in`, then `total travelers` within 4 tokens.
#          CB'-iv  `left out of`, then `total travelers` within 4 tokens. Void when negated.
#          CB'-v   `total travelers`, then within the next 4 tokens a negation followed by one
#                  of {count counts counted include includes included}; or, within the next 2
#                  tokens, one of {excludes omits}. No void rule: the pattern carries its own
#                  negation.
#          CC      {is are becomes become} [also] {a an} `roster` {member entry}. Void when
#                  negated.
#
#        THE DECLARED BOUNDARY, named here so it is read as a boundary rather than found as a
#        hole. Each FAILS OPEN: a negation more than 3 tokens back, the universal "No
#        [THIRD-PARTY] party member is counted in …" among them; a contrary answer split across
#        sentences; paraphrase outside the lexicon — CB'-v reaches a total-as-subject form only
#        where it carries a count or exclusion verb, so "counts the named roster only, never a
#        …" (its negation lies past the window), "is not part of", "stays outside" and "is not
#        added to" stay outside it. It FAILS CLOSED on a double negation and on a hypothetical
#        ("whether or not … counted in"), both of which fire; hypotheticals live in the decision
#        records, which are outside the scan.
#   F    SHORT-CIRCUIT READERS. A pipe, in any tracked shell file or any workflow run: value,
#        into a reader that can stop before end of input: head, unless its count is negative;
#        a grep, egrep, fgrep, rg, ugrep or ag carrying -q, --quiet, --silent, -m or
#        --max-count; a sed whose script carries a q or Q command; an awk, gawk, mawk or nawk
#        whose program carries exit or nextfile outside every END block. The reader is the
#        first simple command after the pipe, read past NAME=value words, redirections, and
#        the wrappers command, env, exec, nice, stdbuf and timeout with their options and
#        operands. The reader leaves first, the writer's next write meets a closed pipe, and
#        under pipefail the writer's failure becomes the pipeline's status — so a SUCCESSFUL
#        match can report failure and an `if !` predicate silently inverts — while the race
#        prints a broken-pipe line into whatever captures stderr. Diagnose it by
#        a non-zero status on such a pipeline, never by hunting for 141: a GitHub-hosted runner
#        hands a step SIGPIPE already ignored, so there the writer returns 1, which reads
#        exactly like the reader finding nothing.
#
#        THE SCAN SET IS DERIVED AND PRINTED ON EVERY RUN: every tracked file whose name ends
#        .sh or whose first line is a #! naming sh, bash, dash, ksh or zsh, and every run:
#        value of every tracked .github/workflows file, each on its own SCAN line with the
#        lines it read. A literal block runs to the first NON-EMPTY line indented at or less
#        than its key, so an empty line inside one is content and not its end. A run: form the
#        line reader cannot place is REFUSED as F2 with its form named, never skipped. F0 is
#        the vacuity guard: a surface with nothing to lex, or a unit that ends inside a quote,
#        a substitution or a heredoc, is a broken probe and never a clean tree.
#
#        THE REMEDIES, both already used in this repository: a here-string where one variable
#        feeds the reader, which leaves no writer process to signal; and a DRAINING
#        awk 'NR <= N' everywhere else, which reads to end of input, so the writer never meets
#        a closed pipe. A draining reader on an unbounded producer never terminates, so the
#        remedy presumes a finite producer, which every producer converted to it is.
#
#        WHAT IT DOES NOT REACH IS AN ENUMERATION WITH A STATED BOUNDARY, NOT A CLOSED CLASS.
#        It fails OPEN on: a reader reached through a variable, eval or an alias; a function,
#        a { } group, a ( ) subshell, a conditional or a loop as the reader, a while-read loop
#        that breaks included; sed -f and awk -f; the variable-spliced part of a program or
#        script, of which only the literal text is read; read, cmp -s, dd, grep -l, xargs and
#        every other early-closing program not named above; a wrapper outside the list above,
#        or a grep-like program outside it; a shell file with neither a .sh name nor a shell
#        #!; a run: value outside .github/workflows, such as a composite action's; a run key
#        the line reader cannot see, behind a complex key or a merged anchor; the text a
#        GitHub expression substitutes before the shell runs; and the YAML escapes of a quoted
#        scalar, which is read as the raw text between its quotes. A step's shell: key is not
#        read either: every run: value is lexed as POSIX shell, so a step naming another
#        interpreter is graded as shell all the same. It fails CLOSED, as F0 or F2, on
#        everything the paragraph above names. There is NO allow-marker and NO residual
#        list: the shape is asserted absent, adjudicated or not — PF2's banner in
#        scripts/test-artifact-schema.sh states the same rule for its own class — because a
#        tolerated site becomes a load-bearing one with an edit nobody re-reviews.
#
#        This class's findings are coded F0, F1 and F2. They are not class C's basis forms F1
#        to F4 above, which name an exemption and are never emitted.
#   G    RELEASE TAGS CARRY THEIR OWN CHANGELOG ENTRY AND A NO-REPLY TAGGER. Every `v*` tag's own
#        tree carries its `## [X.Y.Z]` heading, outside a fenced block, as the NEWEST version
#        heading there, and every `v*` tag is annotated with its tagger in the no-reply form —
#        what CONTRIBUTING.md's release procedure exists to produce, and what its step 6 checks
#        at tag time by running scripts/check-release-tag.sh on the new tag. This group runs
#        THAT SAME SCRIPT over every tag and grades nothing about a tag itself: the predicate
#        lives in the script, so the release and this gate cannot disagree about what a tag
#        must carry. What the group asserts is the comparison. The tags that are known to fail
#        are DECLARED in the `release-tag-declaration` fence in CONTRIBUTING.md and asserted in
#        BOTH DIRECTIONS, on the device classes C and D use: a failing tag no row declares
#        fails (G1), and a row naming no failing tag fails too (G2) — the host's ruleset refuses
#        deleting or force-pushing a `v*` tag, but a clone's own tags can be moved or deleted,
#        and a declaration must not outlive the failure it excepts. A census that reads no tag,
#        cannot read one, or disagrees with its
#        own exit status, and a declaration that is empty while tags fail, are G0: a broken
#        probe or a shallow checkout, never a clean history, and G0 withholds G1 and G2. So is
#        a SHALLOW repository whose census lacks a declared tag: a depth-limited clone carries
#        only the tags its truncated history reaches, so that census is a sample of the release
#        history and not the whole of it. Shallowness alone is not G0 — a shallow clone can
#        carry every tag — and in a repository that is not shallow an absent declared tag stays
#        G2. Under G0 no line this group prints carries a counter of the comparison: each says
#        NOT-EVALUATED and names the one cause, because a counter beside a withheld comparison
#        reads as a measured zero.
#   H    ONE ENUMERATION OF A DIRECTORY, BOUND TO THE TREE. The top-level entries of CH_H_DIR/
#        are enumerated once in this repository — under the CH_H_DIR/ node of the fenced tree
#        that follows the heading CH_H_HEAD in CH_H_DOC — and that enumeration is asserted
#        against the tracked tree in BOTH DIRECTIONS: an entry in the tree that the fence does
#        not name is H1, and an entry the fence names that the tree does not hold is H2. It
#        drifted because NOTHING COMPARED IT WITH THE DIRECTORY, and that is the whole cause:
#        the row for the same directory in CH_H_MAP is a table row outside every fenced block,
#        every content detector above read it, and it went stale on the same revisions, with
#        every required check green. The fence accounts for something narrower — why no content
#        detector read this list at all: each toggles on a fence line and skips what is inside.
#
#        THE MAP ROW CITES AND DOES NOT ENUMERATE, and H4 and H5 hold it to that. H4 is the row
#        without its citation — a link whose target is CH_H_DOC, and the heading's words in the
#        row's text. H5 is H4's complement, owed because a citation that is present says nothing
#        about what stands beside it: the row's description names a top-level entry of the
#        directory by a path-shaped token — a file's basename, or a directory's name with its
#        slash. A list restored next to an intact citation therefore fails. A second list beside
#        the first is what went stale, more than once; a citation cannot.
#
#        THE READER IS STRUCTURAL, NEVER LINE-ANCHORED. The heading is the line equal to
#        CH_H_HEAD outside every fenced block; the fence is the first one under it, before any
#        later heading; the node is the root-level tree line naming the directory; an entry is
#        a tree line one level below the node, and its name is the first token after the
#        branch. Everything after the name is annotation and is not read, so rewording an
#        annotation moves nothing. A line below a child is read past: it is not a top-level
#        entry, and neither is a file inside a child directory on disk.
#
#        IT FAILS CLOSED, AND A FAILURE NAMES WHAT THE READER MET. H3 — a line inside the
#        subtree that is not a tree line, a direct child that is not one path segment, or an
#        entry named twice — is refused rather than skipped, because a line the reader passes
#        over is an entry nothing compares. H0 — the charter or the map absent, the heading
#        absent or doubled, no fence under it, the node absent or doubled, no entry read, no
#        file under the directory, or the map row absent or doubled — is a broken read and never
#        an enumeration that agrees: it emits one finding naming the cause, withholds the rest,
#        and prints no counter beside a comparison that did not happen. Where the reader MET the
#        thing a finding reports missing, the finding says so. An H1 entry is printed with every
#        tree line of the fence that names it and was not taken as a direct child of the node —
#        at the root level, below a child, or outside the subtree — because the remedy for a
#        line that exists is to correct it, not to add a second. And an H0 that reports the
#        heading or the row absent names the line where the heading stands inside a fenced
#        block, or the row whose key cell holds the directory inside a link.
#
#        THE DECLARED BOUNDARY, named here so it is read as a boundary rather than found as a
#        hole. Only the top level of the one directory is bound: the other nodes of the same
#        tree, and everything below a child, are read past. An entry's trailing slash, the
#        order of the entries and the annotation beside each are ungraded, as is any fragment on
#        the row's link. Of the row's descriptive words H5 reads the path-shaped tokens and
#        nothing else: an entry named with its slash or its suffix dropped, and a list written
#        out in words, are left to review, as is whether the description is TRUE of the
#        directory. An untracked file is not an entry, and neither is a directory that holds no
#        tracked file. THE DIRECTORY'S NAMES ARE READ NUL-DELIMITED, never in the quoted form
#        git prints for display, so an entry whose name git would quote is still an entry. The
#        fence cannot name such an entry — a direct child is one segment of letters, digits,
#        dot, underscore and hyphen — so it reads H1 until it is renamed, which is the closed
#        direction. The one name not carried whole is a name holding a newline, read as its lines.
#   I    THE NUMBER REGISTER. A record number is taken on the default branch BEFORE the record
#        that carries it is written: one row in the `adr-number-register` fence in
#        reference/adr/README.md, naming the number and the record's file. Class D grades the
#        numbering of the tree it is handed, and it cannot see a number that two unmerged
#        branches each chose — the register is where a number exists before its record does.
#        This group grades the register against the directory: a number carried by two rows
#        (I1); a record above the register's floor that its number's row does not name — no row
#        at all, a row naming another file, or a row marking the number spent with no record
#        (I2); and a row that is not the next number, or whose second column is not a record
#        file name carrying that number or a reason token (I3). I0 is a surface with no path
#        list or no record file on it: a broken probe or a relocated corpus, never an empty
#        register.
#
#        I2 IS THE ARM THAT ACTS ON A BRANCH THAT NEVER LOOKED. The workflow runs this suite on
#        a branch as it was pushed and, where the branch has a pull request open, on that
#        branch merged into the default branch as it then stood; what follows from there being
#        two runs is stated in .github/workflows/corpus-hygiene.yml and not here. On the branch
#        as pushed, a branch cut before the claim carries no row for its record and fails, and
#        a branch cut after it carries a row naming another record's file and fails — neither
#        needs the branch to have merged the default branch since another one took its number.
#        Rows stand in number order at the foot of one fence, so the rows written for one
#        number on separate branches are a textual conflict the host does not merge until
#        somebody resolves it. A resolution that keeps both rows is I1, and one that keeps the
#        default branch's row over a record still filed under that number is I2.
#
#        WHAT THIS GROUP READS PAST: WHICH ROW CAME FIRST. A hold is a row whose record has
#        not landed, and in one tree the holder's row and a row put in its place are the same
#        shape. A branch that rewrites such a row to name its own record — directly, or by
#        resolving the conflict above in its own favour — passes I1, I2 and I3, and afterwards
#        the record the row used to name is the one I2 reports. The last row of the fence can
#        be taken out the same way while its record has not landed. reference/adr/README.md
#        states the rule that forbids both: the row already on the default branch stands, and
#        a row naming another record's file is changed only by a change that carries nothing
#        else. No arm here holds that rule, because no tree records the order of its own
#        history. Once a record has landed class D's D1 refuses a second record at its number,
#        so the rows this group protects from replacement are the rows that have stopped being
#        holds.
#
#        A ROW IS NEVER REMOVED, AND THE FLOOR IS A POINT IN HISTORY. Records numbered at or
#        below CH_ADR_REG_FLOOR predate the register and carry no row. Every number above it
#        has a row from the moment it is taken and keeps it after its record lands, so a row
#        deleted under a landed record is I2, and a row deleted from the head of the fence is
#        I3 on the row that follows it — neither is a quiet lowering of what is graded. A row
#        whose record has not landed is a HOLD and is reported on every run, never failed:
#        whether a hold is still wanted is a question about intent, and this arm decides a
#        shape.
#
#        AN EMPTY REGISTER OVER NO RECORD ABOVE THE FLOOR RENDERS VACUOUS, not PASS and not
#        FAIL — the state of a tree in which no number has been taken since the floor. Arm
#        CTL-I-VACUOUS drives the verdict stage itself over that state and requires exactly
#        that rendering; arm CTL-I-VACUOUS-NOT requires a populated register to render PASS.
#   J    A REGISTERED ENUMERATION AGREES WITH ITS OWNER, AND AN UNREGISTERED REPEAT OF IT FAILS.
#        A rule over an enumeration has one owner, and a file that must repeat its members
#        names that owner. The repeats worth holding are rows of the CH_J_TAG fence in
#        CH_FENCE_DOC. For each id the members are read off the owner and off every site — code
#        spans, and nothing else — and compared as sets. J1 — a site lacks a member its owner
#        names. J2 — a site names a member its owner does not. J3 — a file that carries no
#        row for an id writes more than one of its members, as code spans, in one paragraph.
#        J0 — the instrument is broken for that id; it withholds J1, J2 and J3 for that
#        id and for no other, and is a failure itself.
#
#        THIS FILE SPELLS NO MEMBER, AND THIS CLASS ADDS NO PATH. Every member is read from the
#        surfaces on every run, and the arms' fixture uses invented words. The files the J3
#        reading passes over are the ones class E declares out of its own scan: both run with
#        scope.awk and take inscope() from it, so the two cannot differ.
#
#        WHAT BREAKS THE INSTRUMENT, AND THE DECLARED BOUNDARY, ARE STATED ONCE AND NOT HERE.
#        The section "The enumeration register" of CH_FENCE_DOC owns both: the test for a broken
#        reading, with its examples, and everything this class cannot see. This entry cites that
#        section. A copy here would be a second list, and a second list is what goes stale.
#        There is no -RETRO arm: no shipped defect was written as a registered reading, so arm
#        CTL-J2-REPLAY reproduces the shape of one on the fixture and says so.
#   K    THE SIZE FENCE. Every tracked markdown file that owes a row under
#        reference/load-class-model.md — its class by the rule of its § 4, its instrument and
#        floor from the load-class-parameters fence after the growth-property step of its § 5 —
#        carries a byte ceiling in the size-ceiling fence in reference/size-fence.md, and is held
#        to it: a file over its ceiling is K1, a file that owes a row and has none is K2, and a
#        row the fence cannot hold a file to — a path the tree does not hold, a ceiling that is not
#        a whole number, a path written twice — is K3. The classification is this file's own
#        reading of that rule, written from its text: a tracked markdown file no clause reaches is
#        K4, and a class whose instrument is row or constant and which holds no file is K5. The
#        rule counts a path anywhere, fenced lines included, so every row cites the file it names;
#        the rule therefore runs a second time with the size-ceiling fence's own lines taken out
#        of reference/size-fence.md, and a file classified the first time and unclassified the
#        second is classified only by its own row, which is K8. Arm CTL-SIZE-RETRO replays the
#        per-file classification recorded at the declaration's own commit, which this file
#        carries as a table and never regenerates.
#
#        NOTHING OF THE DECLARATION IS COPIED HERE. Floors, headroom and instruments are read from
#        the load-class-parameters fence on every run; a value outside its grammar or a missing key
#        is K0, as an absent or rowless size fence is, and K0 withholds the rest. A row is a
#        ceiling — the file's size plus its class headroom when the row was written — and
#        CH_EMIT=growth prints each row's re-pin value beside the file's size.
#
#        CEILING-ONLY: NO CODE COMPARES A SIZE WITH A LOWER BOUND. A size is compared only with a
#        ceiling, so a file getting smaller reaches a code only through what the removed text
#        said — a citation, a frontmatter key or a digest row the classification reads, a heading
#        or a fence line, or a row of the fence itself — and never through its size. A row for a
#        file that has fallen below its floor, or that the declaration no longer holds to a row,
#        is reported as UNOWED on every run and never failed, because failing it would make a
#        reduction red.
#
#        THE LETTER IS WRITTEN IN FOUR PLACES: the CH_SIZE_LETTER line, the emission sites in
#        load-class.awk and size.awk, this entry, and the group's entry in
#        .github/workflows/corpus-hygiene.yml. Everything else composes the code from the
#        constant. Group Y reads the first two: a site missed in either leaves a code with no arm
#        or an arm naming a code nothing emits, and Y1 fails. It reads neither of the last two,
#        and nothing else holds them to the letter. The letter is kept as it is and is never
#        re-lettered.
#
#        THE FIRST-VERB READ IS HELD TWICE. A file the rule classes first-read is bounded by its
#        row and by CH_FIRST_READ_CEILING, and fails above the lower of the two: over the constant
#        is K6. Its row is held equal to the constant, and a row that differs from it, above or
#        below, is K7, so the two cannot silently disagree, and only an edit to the constant
#        raises that file's ceiling.
#   CTL  a synthetic fixture tree, built in a temp dir ON EVERY RUN, plus the arms whose ids
#        end -RETRO, each replaying this repository's own history — a defect it actually
#        shipped or, for CTL-SIZE-RETRO, the per-file classification it recorded. One MUST-FIRE
#        arm per finding code this file can emit, alongside the specificity arms that tell a
#        correct implementation from a lookalike. A code with no arm is a check
#        indistinguishable from one that CANNOT fire.
#   Y    the assertion inventory, derived from this file's own emission sites and checked
#        in BOTH DIRECTIONS: every code this file can emit has a must-fire arm behind it,
#        and every arm names a code that some site can emit. The code set is READ FROM this
#        file on every run and is not held here as a list.
#
# ── THE UNIT IS THE SENTENCE, AND THAT IS A MEASURED CHOICE ──────────────────────
# Three units were measured over the same corpus before this one was written.
#
#   LINE       over-fires. A basis usually sits one line away from the count it grounds, so
#              a line-anchored reading splits the two and reports the count as unfounded.
#   PARAGRAPH  under-fires, and it fails the way that matters: one exemption token blinds
#              every sentence in the paragraph. Flattened to paragraphs, the probe returned
#              ZERO hits on a historical revision that provably contains this card's own
#              motivating defect. That is a broken probe, not a clean document.
#   SENTENCE   the only unit measured both wrap-insensitive and tight enough to keep an
#              exemption scoped to the claim it grounds.
#
# WRAP-INSENSITIVITY IS THE POINT, not a nicety — and no single arm asserts it, because a
# line break falls on either side of the cardinal-noun pair it separates and only one of
# those positions is load-bearing.
#
#   BREAK BEFORE THE CARDINAL. The motivating instance — "…names that file one way in all /
#   twelve places" — breaks between `all` and `twelve`, so the cardinal and its noun land
#   TOGETHER on the second line. Arm CTL-C-WRAP is that exact sentence and arm CTL-RETRO is
#   the real historical blob that carried it. Both are worth keeping: they hold the shape
#   the defect actually took, and CTL-RETRO is the only class-C arm graded against a document
#   this repository shipped. Neither DISCRIMINATES on the unit, and this comment previously
#   claimed both did — a line-anchored reader finds `twelve places` intact on one line and
#   passes them, so a green from these two says nothing about whether the unit is wrapped.
#   BREAK BETWEEN THE CARDINAL AND ITS NOUN. Arm CTL-C-WRAP-PAIR breaks between `twelve` and
#   `places`. The pair now spans the break, so a line-anchored reader sees a cardinal with
#   nothing after it and a noun with nothing before it, and reports the document clean. This
#   is the arm a line-anchored implementation FAILS, and it is why the unit is not the line.
#
# Both shapes together are the assertion; either alone is a hole. The discrimination is
# measured rather than asserted — replacing the accumulation below with a per-line flush
# drops CTL-C-WRAP-PAIR to zero sites while leaving CTL-C-WRAP firing.
#
# ── WHY THIS FILE ASSERTS NO COUNT OF ITS OWN ────────────────────────────────────
# Every population this suite reports is EMITTED at run time from the tree it just read.
# No numeral in this banner names a corpus population, a group tally, an arm inventory or a
# code set, because a numeral written here would be a copy with no assertion behind it —
# which is the defect this file exists to catch, in the file that forbids it. That is not a
# hypothetical: the workflow comment describing an earlier gate's coverage boundary acquired
# a stale count in a block that twice forbids exactly this. Where a population belongs in
# prose, it is DECLARED in the digest fence and asserted, or it is derived and printed.
#
# ── STRICT SKIP MODE (set by CI — .github/workflows/corpus-hygiene.yml) ──────────
#   GUARD_STRICT_SKIPS=1   a SKIP fails the run unless its group is declared below.
#   GUARD_EXPECTED_SKIPS   space-separated group ids whose skip is expected and stated.
# This suite is pure bash and awk with no Node, no gh and no network, so it has NO
# legitimate skip and its expected-skip set is correctly EMPTY. VACUOUS is a distinct
# verdict from SKIP, for the reason the sibling suites already state: a skipped GROUP is a
# hole in the suite, an empty POPULATION is a real measurement of the tree, and collapsing
# the two would hide one behind the other. Group B is the empty population; it renders
# VACUOUS and says so. Read that precisely: what is empty is group B's IN-SCOPE population,
# not the corpus's locators — the class-B entry above states the boundary and the group prints
# the out-of-scope figure beside its own verdict on every run.
#
# ── A VACUOUS ARM FAILS THE RUN UNLESS IT IS DECLARED, ON EVERY HOST ─────────────
# An empty population proves nothing about the tree, so a VACUOUS verdict cannot leave a run
# green by itself. The exit rule fails the run on any arm that rendered VACUOUS and is not in
# CH_VACUOUS_DECL, the expected-vacuous set held beside VACUOUS() below, one line per arm with
# the reason its population is expected to be empty; group B's arm is declared there. That set
# lives in this file and not in the workflow's env, and the rule does not wait for
# GUARD_STRICT_SKIPS: a skip turns on what a host provides, but an empty population is the same
# on every host, so what excuses one is read on every run, in CI and out of it.
#
# ── ONE DEPENDENCY ON REPOSITORY HISTORY, STATED ─────────────────────────────────
# The suite reads this repository's history as blobs and as tags, and both arrive through the
# same checkout. Every arm whose id ends -RETRO reads a blob from a commit in that history: it
# holds its class's detector to something the repository actually produced rather than to a
# fixture this file wrote — a defect it shipped or, for one arm, a classification it recorded —
# and it is therefore the arm worth keeping honest. Arm CTL-RETRO replays class C's shipped
# defect, CTL-E-RETRO class E's, CTL-F-RETRO class F's, and CTL-H-RETRO and CTL-H5-RETRO class
# H's — the fence that left entries unnamed, and the map row that named them. Each of those two
# reads its revision's tree listing as well as its blobs. Arm CTL-SIZE-RETRO is the size group's,
# and the one that replays a record: the per-file classification recorded at the commit that
# declared the load classes, which it reproduces from that revision's tree listing and blobs.
# Group G reads the release tags, and its arm CTL-G-RETRO grades the release check against a tag
# the repository actually shipped without its entry. Both need history deeper than a single
# commit, which is why .github/workflows/corpus-hygiene.yml sets fetch-depth: 0 and says why —
# that depth's fetch carries the tags as well as the commits. If a blob is unreachable its arm
# FAILS rather than skipping, and if no tag is present group G FAILS on G0: an unreachable
# regression witness is a hole, and a hole that reports green is the exact failure mode this
# suite exists to close.
#
set -uo pipefail
# Deterministic collation and byte semantics. Bracket ranges and character classes below
# resolve against the collating sequence, and a UTF-8 default makes a range match glyphs a
# C-locale run would not — CI would then enforce a rule an operator's own run did not.
export LC_ALL=C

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
# Resolved absolutely and BEFORE anything reads it: group Y reads this file.
SELF="$HERE/$(basename "${BASH_SOURCE[0]}")"

# The document that carries the declaring fence, and the fence's own tag. Named once.
CH_FENCE_DOC='reference/data-architecture.md'
CH_FENCE_TAG='count-assertion-digest'
# The commit whose ADR-008 revision carries the motivating defect, and the path inside it.
CH_RETRO_REV='b582bbb0038a4f8a007fa431c9241fe96fffd01d'
CH_RETRO_PATH='reference/adr/ADR-008-publish-content-guard.md'
# The ADR corpus: the record directory, the index that enumerates it, and the tag of the
# declaring fence that index carries. Named once, and read from nowhere else.
CH_ADR_DIR='reference/adr'
CH_ADR_INDEX='reference/adr/README.md'
CH_ADR_TAG='adr-number-declaration'
# The number register: the tag of the fence, in that same index, that carries one row per number
# taken — and the last number taken before the register existed. Records at or below that number
# predate the register and carry no row. It is a point in this corpus's history, not a
# population, and it is never re-pinned. Named once.
CH_ADR_REG_TAG='adr-number-register'
CH_ADR_REG_FLOOR='43'
# Group E's owner: the document that states a [THIRD-PARTY] party member's roster standing, and
# the heading line its statement sits under. And the revision whose blobs arm CTL-E-RETRO replays
# — the tree on which three surfaces gave the standing three different answers. Named once.
CH_E_OWNER_DOC='skills/trip-record/SKILL.md'
CH_E_OWNER_HEAD='### Roster standing of a third-party member'
CH_E_RETRO_REV='2a3e528760639840f41846ab556f712e3589e4ff'
# The commit whose validator still piped into early-exiting awk readers, before they were
# converted to drain, and the path inside it: arm CTL-F-RETRO's regression witness. Named once.
CH_F_RETRO_REV='df3b8e2be9dad9c0a1d954af251c5f945674793a'
CH_F_RETRO_PATH='scripts/validate-artifacts.sh'
# The pipe and the tab that class F's control fixtures splice in at run time. No planted shape
# is spelled out in this file, which this file's own PF1 reads without regard to quoting.
F_P='|'; F_T="$(printf '\t')"
# The release check group G drives, the document carrying its declaring fence, that fence's tag,
# and the two real tags its controls read: one this repository shipped without its own entry,
# and one that carries it. Named once.
CH_G_SCRIPT='scripts/check-release-tag.sh'
CH_G_FORM='scripts/check-identity-form.sh'
CH_G_PUSH='scripts/push-release-tag.sh'
CH_G_DOC='CONTRIBUTING.md'
CH_G_TAG='release-tag-declaration'
CH_G_RETRO_FAIL='v0.34.0'
CH_G_RETRO_PASS='v0.48.0'
CH_G_RETRO_TAGGER='v0.16.0'
# The remedy G1 prints, once, beside a failing tag whose reason is ref:pre-release: a case the
# remedy in G1's main text, written for a tag that came to fail, does not fit. Named once.
CH_G1_PRERELEASE='A tag failing ref:pre-release carries a pre-release name, vX.Y.Z-<suffix>, which the release check does not grade: whether such a tag is a release is undecided, so it fails closed rather than being graded as one. Step 6 refuses that name before it grades anything, so the tag reached the host outside the release procedure. Declare it as <tag>  ref:pre-release, beside a sentence naming how it was pushed; grading pre-release tags is a change to the release check, never a row.'
# Group H's bound surface: the document that carries the one enumeration of a directory this
# suite holds against the tree, the heading line its fence sits under, the directory it
# enumerates, and the document whose map row cites that enumeration instead of repeating it.
# And the two revisions its regression arms replay: the one whose tree held entries the
# enumeration did not name (arm CTL-H-RETRO), and the one whose map row named every entry and
# cited nothing (arm CTL-H5-RETRO). Named once, and read from nowhere else.
CH_H_DOC='CLAUDE.md'
CH_H_HEAD='## File Structure'
CH_H_DIR='reference'
CH_H_MAP='README.md'
CH_H_RETRO_REV='54df1bfe8c7ce91cac002cb6b3c4619935c00fc1'
CH_H_MAP_RETRO_REV='a49a66639bba0ffd60ad47d6c17aad5369ee2b52'
# Group J's register: the tag of the fence, in CH_FENCE_DOC, whose rows name an enumeration's
# owner and the sites that repeat its members. The rows hold no member. Named once.
CH_J_TAG='enumeration-register'
# The size group's surfaces: the document that carries the size-ceiling fence and that fence's tag;
# the declaration whose load-class-parameters fence every floor, headroom and instrument is read
# from, and that fence's tag; the revision whose per-file classification arm CTL-SIZE-RETRO replays
# — the commit that added the declaration; and the letter the group's codes carry. Named once, and
# read from nowhere else.
CH_SIZE_DOC='reference/size-fence.md'
CH_SIZE_TAG='size-ceiling'
CH_SIZE_PARAM_DOC='reference/load-class-model.md'
CH_SIZE_PARAM_TAG='load-class-parameters'
CH_SIZE_RETRO_REV='cb33116bbb5fee4be88fe73708ebcadfe94ec708'
CH_SIZE_LETTER='K'
# The first-verb read's ceiling. Every file reference/load-class-model.md § 4 classes first-read —
# the trip-resolution contract, reference/trip-resolution.md, which every verb reads once per
# invocation before it acts — is bounded by this byte count as well as by its row in the
# size-ceiling fence, and fails above the lower of the two. It is a ceiling on that read, not an
# always-loaded budget and not the whole of what a verb reads: a verb that opens the charter on a
# step pays for that read beside it (reference/adr/ADR-056-what-a-verb-reads-before-it-acts.md). It is a CONSTANT of
# the detector, deliberately not an environment knob: a gate whose strictness can be set by the
# caller is not a gate. It is changed by editing the line below, in a diff someone reviews, and
# that is the point — the file's row is held equal to it, so a row moved on its own fails, and
# re-pinning that row writes this line to the same value in the same change. It was seeded at the
# file's size plus the headroom the load-class-parameters fence declares for its class, and is
# re-derived the same way when it is moved on purpose.
CH_FIRST_READ_CEILING='41723'

pass=0; fail=0; skip=0; vacuous=0; SKIPPED=""; VACUOUS_IDS=""
PASS()    { printf '  \033[1;32mPASS\033[0m %s\n' "$*"; pass=$((pass+1)); }
FAIL()    { printf '  \033[1;31mFAIL\033[0m %s\n' "$*"; fail=$((fail+1)); }
SKIP()    { printf '  \033[1;33mSKIP\033[0m %s\n' "$*"; skip=$((skip+1)); SKIPPED="$SKIPPED${*%%:*} "; }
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
    FAIL "$id: $prose -- rc=127: '$subject', or a command it runs, is NOT DEFINED. The subject is ABSENT, not rejecting, so this assertion has no subject to grade"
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
# subject S, removing S must flip X specifically. What this suite registers with it, and what
# it opts out and why, is stated at the end of group MD, and nowhere else.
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

# VACUOUS records the ID of every arm that rendered it, so the closing NOTE can NAME them
# rather than assert a compensating group. The footer used to hardcode one group as the basis
# whenever any vacuous verdict existed; the group that compensates is a property of the arm,
# not of the suite, so a literal there is a claim about a run it never read.
VACUOUS() { printf '  \033[1;36mVACUOUS\033[0m %s\n' "$*"; vacuous=$((vacuous+1)); VACUOUS_IDS="$VACUOUS_IDS${*%%:*} "; }

# ── CH_VACUOUS_DECL — THE EXPECTED-VACUOUS SET, read by the exit rule at the end of this file.
# One line per arm: the arm's id exactly as its VACUOUS line opens (the text before the first
# colon, which is what VACUOUS() records), a space, and the reason its population is expected to
# be empty and what carries the arm while it is. The exit rule fails the run on each of these:
#   an arm that rendered VACUOUS and has no line here;
#   a line here whose arm did not render VACUOUS on the run. Its population is no longer empty,
#     or the arm was renamed or removed, and a declaration that outlived its vacuity would excuse
#     the next empty population that arm reads. Groups C, D and G hold their own declarations in
#     both directions, and MD2 its residual, for the same reason;
#   a line that names an arm and gives no reason;
#   a VACUOUS verdict whose arm id cannot be read, because then the run cannot say which arm it was.
# To declare an arm, add its line in the change that makes it render VACUOUS. That line is the
# whole edit: arm CTL-VACUITY-DECLARED renders every arm declared here, and the other CTL-VACUITY
# arms read CTL_VAC_DECL, a fixture of their own, so no arm is edited. To retire one, delete its
# line in the change that gives the arm a population. The trip-resolution-contract suite fails on
# any vacuous count and ships no declaration; this suite needs one, because the population of one
# of its arms is meant to stay empty.
CH_VACUOUS_DECL='
B1 its in-scope population is a bare path:line locator in tracked markdown, which this corpus means to keep empty, so on a clean tree B1 renders VACUOUS by design and a locator turns it red; what carries the denominator is surface arm B0, which must PASS before B1 can render VACUOUS and which fails a walk that could not open a listed file or read no line, and what carries detection is arm CTL-B1, which plants locators in a fixture and requires them found, with CTL-B1-SPEC and CTL-B1-WIDE beside it
'

# ch_vacuity_rc <declaration> — the vacuity half of the exit rule. It is a function so that the
# CTL-VACUITY arms drive the code the exit rule runs, over the recorder that rule reads: $vacuous
# and $VACUOUS_IDS, which VACUOUS() above is the only writer of. It prints one VACUITY line per
# finding, or one line naming what was declared, with the counts it compared, and returns 1 on
# any finding and 0 otherwise. Given `ids` as its second argument it prints the ids the
# declaration gives a reason for, read by the same parse, and grades nothing: arm
# CTL-VACUITY-DECLARED renders those, so that arm reads every arm the shipped set declares.
# Membership is tested with the case idiom the strict-skip pass at the end of this file uses, so
# no verdict here rests on a pipeline.
ch_vacuity_rc() {
  local decl="$1" line id rest ids="" nids=0 noreason="" undeclared="" stale="" n=0 v rc=0
  while IFS= read -r line; do
    line="${line#"${line%%[![:space:]]*}"}"
    [ -n "$line" ] || continue
    id="${line%%[[:space:]]*}"; rest="${line#"$id"}"
    if [ -z "${rest//[[:space:]]/}" ]; then noreason="$noreason$id "; continue; fi
    ids="$ids$id "; nids=$((nids+1))
  done <<<"$decl"
  if [ "${2:-}" = 'ids' ]; then printf '%s' "${ids% }"; return 0; fi
  # shellcheck disable=SC2086  # the recorder is a space-separated word list, split on purpose
  for v in $VACUOUS_IDS; do
    n=$((n+1))
    case " $ids " in *" $v "*) ;; *) undeclared="$undeclared$v " ;; esac
  done
  # shellcheck disable=SC2086  # the declared ids are the same kind of word list
  for v in $ids; do
    case " $VACUOUS_IDS " in *" $v "*) ;; *) stale="$stale$v " ;; esac
  done
  if [ "$n" -ne "$vacuous" ]; then
    printf 'VACUITY: %d VACUOUS verdict(s) were counted and %d arm id(s) recorded. A VACUOUS line opens with its arm id and a colon; one that does not cannot be named, so this run cannot say which arm was vacuous.\n' "$vacuous" "$n"
    rc=1
  fi
  if [ -n "$undeclared" ]; then
    printf 'VACUITY: arm(s) rendered VACUOUS and are not declared in CH_VACUOUS_DECL: %s— an empty population proved nothing about this tree, so it fails the run. Give the arm a population or, where empty is its expected state, add its line to CH_VACUOUS_DECL, beside VACUOUS() where the verdict helpers are defined, with the reason and the arm that carries it.\n' "$undeclared"
    rc=1
  fi
  if [ -n "$stale" ]; then
    printf 'VACUITY: declared in CH_VACUOUS_DECL and did not render VACUOUS on this run: %s— if one of these FAILED above, its own verdict is the finding and this line follows from it. Otherwise its population is no longer empty, or the arm was renamed or removed: delete its line in the same change, because a declaration that outlives its vacuity would excuse the next empty population that arm reads.\n' "$stale"
    rc=1
  fi
  if [ -n "$noreason" ]; then
    printf 'VACUITY: line(s) in CH_VACUOUS_DECL name an arm and give no reason: %s— each line states why the population of its arm is expected to be empty and what carries the arm, or it is an exemption nobody can re-check.\n' "$noreason"
    rc=1
  fi
  if [ "$rc" -eq 0 ]; then
    printf 'VACUITY: %d VACUOUS verdict(s) and %d declared arm(s) (%s); every vacuous arm is declared and every declared arm rendered VACUOUS, so no empty population passed this run unannounced.\n' "$vacuous" "$nids" "${ids% }"
  fi
  return "$rc"
}

WORK="$(mktemp -d)"
ARM_LOG="$WORK/arms";  : > "$ARM_LOG"
SURF_LOG="$WORK/surf"; : > "$SURF_LOG"

# has_code <output> <code> — the code appears as a FINDING token and not as a substring of
# a longer one. A substring test would let C1 match C10 and read as a pass. The here-string
# is load-bearing: `grep -q` exits on its first match, and feeding it from a PIPELINE kills
# the writer with SIGPIPE, which under `pipefail` reports the pipeline as failed even though
# the match succeeded. A here-string is a redirection on a simple command, so there is no
# second status to aggregate and no second process to signal.
has_code() { grep -q "^FINDING $2 " <<<"$1"; }
n_code()   { awk -v c="$2" '$1 == "FINDING" && $2 == c { n++ } END { print n + 0 }' <<<"$1"; }

# summary_line <label> <state> <cause> <format> [<value>...] — the one renderer of every class
# summary line printed after the Result line, and of class D's and group G's SURFACE lines. The
# state is the class's own measurement state, decided once by the class:
#   measured    <label>: <format filled from the values>
#   unmeasured  <label>: NOT-EVALUATED — <cause> — this is not a clean result
#               The format and every value are ignored, so no counter can reach the line.
#   vacuous     <label>: VACUOUS — <cause>.
# Any other state prints <label>: NOT-EVALUATED — the summary renderer was given the state
# '<state>' — this is not a clean result, and fails the run through SUMMARY_BAD, which the exit
# reads. That flag is set in the shell that calls the renderer, so every real line is printed by a
# direct call and never from inside a command substitution. <format> carries no trailing newline;
# the renderer adds it. Arms CTL-SUMMARY-D0 and CTL-SUMMARY-G0, their measured twins and
# CTL-SUMMARY-STATE drive it.
SUMMARY_BAD=0
summary_line() {
  local label="$1" state="$2" cause="$3" fmt="$4"
  shift 4
  case "$state" in
    measured)   printf "%s: ${fmt}\n" "$label" "$@" ;;
    unmeasured) printf '%s: NOT-EVALUATED — %s — this is not a clean result\n' "$label" "$cause" ;;
    vacuous)    printf '%s: VACUOUS — %s.\n' "$label" "$cause" ;;
    *)          printf "%s: NOT-EVALUATED — the summary renderer was given the state '%s' — this is not a clean result\n" "$label" "$state"
                SUMMARY_BAD=1 ;;
  esac
}

# ═════════════════════════════════════════════════════════════════════════════════
# THE EXTRACTORS. Each is written once, into $WORK, and is driven by BOTH the real-tree
# arm and every control arm. A control that ran different code from the assertion would
# prove nothing about the assertion.
# ═════════════════════════════════════════════════════════════════════════════════

# ── homes.awk — the class-A home map, DERIVED from the tracked list ──────────────
cat > "$WORK/homes.awk" <<'AWK'
# stdin: one repo-relative path per line. stdout: TSV "<basename>\t<path>" for every
# basename that resolves to EXACTLY ONE tracked file whose path is directory-qualified and
# is not a per-trip artifact class. Those two exclusions are the whole of the card's
# "only some bare basenames were ever the defect": a name that resolves two ways cannot be
# repaired by qualification without choosing, and a name whose home is a templated per-trip
# path is correct usage bare.
{
  p = $0
  if (p == "") next
  b = p; sub(/^.*\//, "", b)
  seen[b]++
  home[b] = p
}
END {
  for (b in seen) {
    if (seen[b] != 1) continue          # ambiguous — qualification is not mechanical
    p = home[b]
    if (index(p, "/") == 0) continue    # already at the root; there is nothing to qualify
    if (p ~ /^examples\//) continue     # a worked fixture, cited as a class
    if (p ~ /^trips\//) continue        # a per-trip artifact class at a templated path
    printf "%s\t%s\n", b, p
  }
}
AWK

# ── a.awk — class A, the citation-form scan ──────────────────────────────────────
cat > "$WORK/a.awk" <<'AWK'
# ARGV[1] homes TSV, ARGV[2] newline-separated relative path list. -v ROOT=<dir>
# -v HOMEFILE=<path of ARGV[1]>
# Emits "FINDING A1 <path> <line> <basename> <home>" per bare citation, and reports its
# own denominator on a DENOM line so a zero can be told from an empty scan.
#
# The two inputs are split BY FILENAME, for the reason d.awk records: an empty home map is a
# case this program must report — it is A0's own premise, and CTL-A0's fixture builds it on
# purpose — and `FNR == NR` would read the whole path list as home rows.
FILENAME == HOMEFILE { split($0, h, "\t"); if (h[1] != "") { HOME[h[1]] = h[2]; nhome++ }; next }
{ if ($0 != "") FILES[++nf] = $0 }
END {
  total = 0; bare = 0
  for (i = 1; i <= nf; i++) {
    rel = FILES[i]; f = ROOT "/" rel
    infence = 0; ln = 0
    while ((getline line < f) > 0) {
      ln++
      t = line; sub(/^[ \t]+/, "", t)
      if (substr(t, 1, 3) == "```") { infence = !infence; continue }
      if (infence) continue
      # A table row that carries a directory in another cell is citing by parts, not by a
      # bare name. That shape is correct and is excluded by construction.
      if (substr(t, 1, 1) == "|" && rowhasdir(t)) continue
      rest = line; off = 0
      while (match(rest, /[A-Za-z0-9_.-]+\.md/)) {
        tok = substr(rest, RSTART, RLENGTH)
        before = (RSTART > 1) ? substr(rest, RSTART - 1, 1) : (off > 0 ? "x" : "")
        total++
        # A SIBLING reference is not a bare citation. Where the cited file lives in the
        # citing file's own directory, the basename IS the correct relative path: it
        # resolves, it renders as a working link, and "qualifying" it would break it —
        # `[ADR-004](ADR-004-contact-emergency-privacy.md)` from inside reference/adr/ is
        # right, and rewriting it to the repo-qualified form points it at a path that does
        # not exist. The defect this group names is a citation that does not say where the
        # file lives; a sibling says so by position. The motivating instance was
        # cross-directory — a reference/ document cited from reference/adr/ — and that is
        # the shape this keeps.
        if (before != "/" && (tok in HOME) && dirof(HOME[tok]) != dirof(rel)) {
          bare++
          printf "FINDING A1 %s %d %s %s\n", rel, ln, tok, HOME[tok]
        }
        off = off + RSTART + RLENGTH - 1
        rest = substr(rest, RSTART + RLENGTH)
      }
    }
    close(f)
  }
  # A0 is emitted BY THE EXTRACTOR rather than decided by the group, so it enters the
  # inventory in group Y on the same terms as every other code. A surface that came back
  # empty is a broken probe or a relocated corpus; reporting it as a clean tree is the one
  # answer that must not be reachable.
  if (nf == 0 || total == 0 || nhome == 0)
    printf "FINDING A0 files=%d citations=%d homes=%d\n", nf + 0, total + 0, nhome + 0
  printf "DENOM %d %d %d\n", nf, total, bare
}
function dirof(p,   d) { d = p; if (sub(/\/[^\/]*$/, "", d)) return d; return "." }
# rowhasdir — some cell of this table row is a bare directory. Backticks and spaces are
# stripped before the test, because the corpus writes the cell as `templates/`.
function rowhasdir(s,   n, c, i, x) {
  n = split(s, c, "|")
  for (i = 1; i <= n; i++) {
    x = c[i]; gsub(/[` \t]/, "", x)
    if (x != "" && substr(x, length(x), 1) == "/") return 1
  }
  return 0
}
AWK

# ── b.awk — class B, the line-number locator scan ────────────────────────────────
cat > "$WORK/b.awk" <<'AWK'
# ARGV[1] newline-separated relative path list. -v ROOT=<dir>
# A locator is <path-ish><.ext>:<digits>. A section address (`§ 4`), a version (`v0.17.0`)
# and a URL with a port are not locators and must not match.
#
# THE SCOPE IS THE BARE SPELLING, AND THE BOUNDARY IS MEASURED RATHER THAN ASSUMED.
# B1's pattern requires the extension to sit IMMEDIATELY against the colon, so a locator
# whose path is code-spanned — the form this corpus actually writes, where the closing
# backtick falls between the extension and the colon — does not match it, and neither does
# one whose digits carry emphasis. The gate is therefore narrower than its name reads by
# exactly the width of a markdown delimiter. That narrowness is DECLARED rather than
# repaired: see the class-B entry in this file's banner for why widening it is not this
# gate's call to make.
#
# So the second loop below measures the WIDER population and reports it as a DENOM field —
# never as a FINDING. It asserts nothing and fails nothing; its whole job is to keep B1's
# empty in-scope population from reading as an empty corpus. It emits no finding code, so
# the group-Y inventory is untouched and it needs no must-fire arm of its own. Its honesty
# does not rest on an arm either: unlike B1's zero, a non-zero is self-evidencing, and arm
# CTL-B1-WIDE nonetheless plants the code-spanned form B1 cannot see and requires this loop
# to find it — otherwise a wide count that merely echoed `hits` would look identical here.
#
# The walk's own denominator is two more DENOM fields, on the same terms: the listed files it
# could not open, and the lines it read. The list counts a file before the walk opens it, so a
# file that cannot be opened makes its first getline return -1 and ends the loop as quietly as a
# file read to its end; without these fields a walk that read nothing reports the same empty
# population as a tree that has no locator. Group B's surface arm B0 reads them, so they are
# counted here and asserted there, and they emit no finding code: group Y's inventory is
# untouched, and B0's must-fire arm is CTL-B0, which lists a file that does not exist.
{ if ($0 != "") FILES[++nf] = $0 }
END {
  hits = 0; whits = 0; unread = 0; nline = 0
  for (i = 1; i <= nf; i++) {
    rel = FILES[i]; f = ROOT "/" rel
    infence = 0; ln = 0
    while ((r = (getline line < f)) > 0) {
      ln++
      t = line; sub(/^[ \t]+/, "", t)
      if (substr(t, 1, 3) == "```") { infence = !infence; continue }
      if (infence) continue
      # A URL is blanked WHOLE, before the scan. Testing the text preceding each match
      # instead cannot work: after the first match inside a URL is consumed, the remaining
      # text no longer carries the scheme, so a `host:port/path.md:1` reports its port as a
      # locator and then its line number as a second one. Arm CTL-B1-SPEC is that case.
      rest = line
      gsub(/(https?|ftp|file):\/\/[^ )>]*/, " url ", rest)
      wide = rest
      while (match(rest, /[A-Za-z0-9_.\/-]+\.[A-Za-z0-9]+:[0-9]+/)) {
        tok = substr(rest, RSTART, RLENGTH)
        rest = substr(rest, RSTART + RLENGTH)
        hits++
        printf "FINDING B1 %s %d %s\n", rel, ln, tok
      }
      # The out-of-scope measurement, over the SAME line after the SAME URL blanking, so the
      # two populations differ by the predicate alone. `wide` is a separate cursor because the
      # loop above consumes `rest`. The delimiter class admits the code span and the emphasis
      # runs either side of the colon, which is the whole of the difference; it can match empty,
      # so this population CONTAINS B1's rather than sitting beside it.
      while (match(wide, /[A-Za-z0-9_.\/-]+\.[A-Za-z0-9]+[`*_]*:[`*_]*[0-9]+/)) {
        wide = substr(wide, RSTART + RLENGTH)
        whits++
      }
    }
    if (r < 0 && ln == 0) unread++
    nline += ln
    close(f)
  }
  printf "DENOM %d %d %d %d %d\n", nf, hits, whits, unread, nline
}
AWK

# ── seg.awk — the sentence unit, shared by class C and class E ────────────────────
# Two functions and nothing else, so it can be loaded beside either program. It holds the
# unit the banner's measured-unit note describes; group C's arms CTL-C-WRAP, CTL-C-WRAP-PAIR
# and CTL-RETRO are what grade it, and group E reads it rather than re-implementing it.
cat > "$WORK/seg.awk" <<'AWK'
# A block-level construct starts its own unit; anything else is a wrapped continuation of
# the one above it. This is what makes the unit wrap-insensitive while keeping a table row
# and a list item from merging into one another.
function isblockstart(s) {
  if (s ~ /^#+ /)          return 1
  if (substr(s, 1, 1) == "|") return 1
  if (s ~ /^[-*+] /)       return 1
  if (s ~ /^[0-9]+[.)] /)  return 1
  if (substr(s, 1, 1) == ">") return 1
  if (s ~ /^(---|===|\*\*\*)/) return 1
  if (substr(s, 1, 4) == "<!--") return 1
  return 0
}
# sentences — cut after a terminator plus any trailing emphasis or closing markup, when
# what follows is whitespace and a sentence-start glyph. `slots.**  Every` therefore splits,
# and `v0.17.0` and `e.g. the` do not.
function sentences(s, out,   n, m, sp, cut) {
  n = 0
  while (match(s, /[.!?][]*_`")]* +[A-Z`*_"(]/)) {
    m = substr(s, RSTART, RLENGTH)
    sp = index(m, " ")
    cut = RSTART + sp - 2
    n++; out[n] = substr(s, 1, cut)
    s = substr(s, RSTART + RLENGTH - 1)
  }
  if (s ~ /[^ \t]/) { n++; out[n] = s }
  return n
}
AWK

# ── c.awk — class C, the basis-aware count-assertion scan ────────────────────────
cat > "$WORK/c.awk" <<'AWK'
# ARGV[1] newline-separated relative path list. -v ROOT=<dir> [-v SHOW=1]
# stdout: "SITE <path> <unit-ordinal> <excerpt>" per detected site when SHOW=1, and always
# a "COUNT <path> <n>" line per file with at least one site, plus a DENOM line carrying the
# files walked and the sentences graded — the denominator that makes a zero a measurement.
BEGIN {
  if (LOOK == 0) LOOK = 2
  n = split("two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty thirty forty fifty", w, " ")
  for (i = 1; i <= n; i++) CARD[w[i]] = 1
  # The countable-corpus nouns, singular and plural, enumerated. A closed list can be read,
  # argued with and extended in a diff; an open predicate ("any word ending in s") cannot be
  # reviewed and measured about one site in ten as a real defect.
  n = split("file row occurrence place site agent command script workflow section entry artifact group arm check gate suite template document adr field line path reference citation home surface", w, " ")
  for (i = 1; i <= n; i++) { NOUN[w[i]] = 1; NOUN[plural(w[i])] = 1 }
}
function plural(s) {
  if (s == "entry") return "entries"
  if (s == "occurrence") return "occurrences"
  return s "s"
}
{ if ($0 != "") FILES[++nf] = $0 }
END {
  nsent = 0
  for (i = 1; i <= nf; i++) {
    rel = FILES[i]; f = ROOT "/" rel
    infence = 0; inderived = 0; buf = ""; ord = 0; sites = 0
    while ((getline line < f) > 0) {
      t = line; sub(/^[ \t]+/, "", t); sub(/[ \t]+$/, "", t)
      if (substr(t, 1, 3) == "```") { ord = flush(rel, buf, ord); buf = ""; infence = !infence; continue }
      if (infence) continue
      # F2 — a derived region is regenerated from its source, so nothing inside it is an
      # assertion anybody has to maintain.
      if (t ~ /<!--[^>]*: *derived/) { ord = flush(rel, buf, ord); buf = ""; inderived = 1; continue }
      if (inderived) { if (t ~ /<!--[ \t]*\//) inderived = 0; continue }
      if (t == "") { ord = flush(rel, buf, ord); buf = ""; continue }
      if (isblockstart(t)) { ord = flush(rel, buf, ord); buf = "" }
      buf = (buf == "" ? line : buf " " line)
    }
    close(f)
    ord = flush(rel, buf, ord); buf = ""
    nsent += ord
    if (sites > 0) printf "COUNT %s %d\n", rel, sites
  }
  printf "DENOM %d %d\n", nf, nsent
}
# The unit — isblockstart() and sentences() — lives in seg.awk, which this program is run
# with, and group E reads the same two functions. One segmenter, so the two groups cannot
# disagree about what a sentence is.
# flush — split the accumulated unit into sentences and grade each. Returns the running
# ordinal so a site can be named by the sentence it was found in rather than by a line.
function flush(rel, b, o,   k, m, cur, nn, arr) {
  if (b == "") return o
  nn = sentences(b, arr)
  for (k = 1; k <= nn; k++) { o++; grade(rel, arr[k], o) }
  return o
}
function has_word(pad, w) { return index(pad, " " w " ") > 0 }
# F1 — anchored measurement. The hex arm requires at least one DIGIT: without it, ordinary
# words built from the letters a-f ("defaced", "deadbeef"-shaped prose) would read as commit
# shas and exempt a sentence that carries no anchor at all.
function exempt_f1(pad,   i, nt, tk, x) {
  if (index(pad, " probed at ") > 0) return 1
  if (index(pad, " as of ") > 0)     return 1
  if (has_word(pad, "baseline"))     return 1
  nt = split(pad, tk, / +/)
  for (i = 1; i <= nt; i++) {
    x = tk[i]
    if (length(x) >= 7 && length(x) <= 40 && x ~ /^[0-9a-f]+$/ && x ~ /[0-9]/) return 1
  }
  return 0
}
function exempt_past(pad) {
  if (has_word(pad, "was") || has_word(pad, "were")) return 1
  if (index(pad, " used to ") > 0)   return 1
  if (has_word(pad, "previously"))   return 1
  if (index(pad, " no longer ") > 0) return 1
  if (index(pad, " an earlier revision ") > 0) return 1
  if (index(pad, " as the spike measured ") > 0) return 1
  return 0
}
function exempt_thresh(pad) {
  if (has_word(pad, "min") || has_word(pad, "minimum")) return 1
  if (has_word(pad, "max") || has_word(pad, "maximum")) return 1
  if (index(pad, " at least ") > 0 || index(pad, " at most ") > 0) return 1
  if (has_word(pad, "per")) return 1
  return 0
}
# F3 — the sentence writes out its own arithmetic, so the countable can be re-derived.
function exempt_arith(s) { return (s ~ /[0-9`*)] *\+ / && s ~ /= *\**[0-9]/) }
# A locator is an address. The cardinal after it names a position, never a population.
function exempt_locator(pad) { return (pad ~ / (sect|section|row|rule|step|wave|group|adr|item|phase) +[0-9]/) }
# F1, DATE half. ADR-013 admits "the commit, revision or DATE the count was probed at".
# Until this arm, an ISO date was exempted ACCIDENTALLY by exempt_f1's hex arm above: the
# normalisation strips hyphens, so `2026-09-20` arrives as `20260920` — eight characters, all
# [0-9a-f], carrying a digit — and is read as a commit sha. That coverage was real, undeclared,
# and evaporates on any tightening of the hex window. Reads the RAW sentence, because the
# normalisation strips the hyphens a date is written with; exempt_arith reads s for the same
# reason. ISO is the form this corpus writes a date in — measured 179 ISO occurrences across 52
# of 130 files against 15 long-form and zero US-format, with zero live instances of a
# long-form-anchored count. A long-form recogniser would therefore be an assertion with no
# population able to falsify it, so the long forms are a DECLARED EXCLUSION rather than an
# oversight: a date written any other way does not anchor, and an author wanting the exemption
# writes ISO. The optional day group is load-bearing rather than stylistic — see
# CTL-C-SPEC-YEAR-ANCHOR, whose fixture is month-granular for exactly that reason.
function exempt_f1date(s) { return (s ~ /(19|20)[0-9][0-9]-[0-1][0-9](-[0-3][0-9])?/) }
# A year, price or version is "a value that happens to be a numeral" — ADR-013's own words, and
# a claim about the TOKEN. Each is therefore skipped WHERE IT STANDS, at the subject test in
# grade(), so the sentence around it is still graded. The sentence-scoped exempt_yv these
# replace returned on the whole sentence, so a year, price or version ANYWHERE in a sentence
# admitted a basis-free count beside it: a year in a path (`examples/tokyo-2026/`), in unrelated
# prose, or inside a larger numeral (`198,329` collapses to `198329`, which carries `1983`).
# All three classes carry the IDENTICAL scoping; none of them is sentence-scoped any more.
function is_year(t) { return (t ~ /^(19|20)[0-9][0-9]$/) }
# The HEAD of a price or version value. `$12.50` normalises to `money12 50` and `v1.2` to
# `v1 2`, so the head is never a bare numeral and was already no subject; the MINOR parts ARE
# bare numerals and were reachable only through the sentence-scoped arm. The value run in
# grade() is what marks them.
function is_value_head(t) { return (t ~ /^money[0-9]*$/ || t ~ /^v[0-9]+$/) }
# GOVERNANCE DISTANCE. "Immediately governing" admits ONE adjective between the cardinal and
# the noun — "121 tracked files" and "Four validator checks" are each one cardinal governing
# one noun — and admits nothing more. The width was measured over this corpus at one, two
# and three, and hand-classified at each:
#
#   ONE   strict adjacency. Highest precision, and it silently misses the whole
#         adjective-separated shape — "Nine specialized agents", "two dated sections",
#         "42 priced entries" — which is common enough here to be a recall hole, not a tail.
#   TWO   the shipped width. The sites it adds over one were hand-classified at roughly
#         three in four genuine, and they include the architecture document's own class
#         enumeration, which is exactly the kind of live count this gate exists for.
#   THREE too wide to mean anything. A window that big finds a corpus noun near almost any
#         numeral, manufacturing matches out of unrelated neighbours ("four different
#         branches: line absent", "~1 hour — timed entry"). That is the low-precision gate
#         this design rejected, reached by a different route.
#
# Widening it is not free recall, and narrowing it is not free precision. Both directions
# were measured before this one was chosen.
function grade(rel, s, o,   pad, low, i, j, nt, tk, hit, val, run) {
  low = tolower(s)
  if (index(low, "<!-- count:") > 0) return       # F2, inline form
  gsub(/\302\247/, " sect ", low)                 # the section glyph, byte-wise under LC_ALL=C
  gsub(/\302\245|\342\202\254|\302\243/, " money", low)
  gsub(/\$/, " money", low)
  # An issue or pull-request reference is an identifier, not a cardinal. Left in, `(#66)`
  # reads as the number 66 governing whatever noun follows the parenthesis.
  gsub(/#[0-9]+/, " issueref ", low)
  # A clock time is not a cardinal either: `12:00 PM entry slot` is an hour, not two entries.
  gsub(/[0-9]+:[0-9][0-9]/, " clocktime ", low)
  # A numeral opening a heading is that heading's section address — the same locator class
  # the exemption table already names, reached by position rather than by a keyword.
  sub(/^[ \t]*#+[ \t]*[0-9][0-9.]*/, " heading ", low)
  # CLAUSE BARRIERS. A cardinal governs a noun inside one clause; it does not reach across a
  # dash, a colon, a semicolon or a table-cell wall. Without this the lookahead pairs a row
  # label with the first cell of the next column — `| 5 | Group` — and a phrase with the
  # start of the one after it — `the two: no line`. Both read as counts and neither is one.
  gsub(/\342\200\224|\342\200\223|[:;|]/, " brk ", low)
  gsub(/[*_`~]/, "", low)
  # A hyphenated compound is ONE word. Split on the hyphen, `a two-value section-owned list`
  # puts `section` one token after `two` and manufactures a count out of an adjective.
  gsub(/-/, "", low)
  while (match(low, /[0-9],[0-9]/)) low = substr(low, 1, RSTART) substr(low, RSTART + 2)
  pad = low
  gsub(/[^0-9a-z]+/, " ", pad)
  pad = " " pad " "
  # Every arm below RETURNS with no side effect, so the exempt set is their UNION and the order
  # here is semantically inert — it is chosen for readability. Measured: moving the former year
  # arm from the head of this ladder to its foot produced byte-identical output over 130 files
  # and 29,134 sentences, against a sensitivity arm of 332 sites. The year arm sat at the head
  # and read as a precedence it never had; that apparent precedence is NOT what widened this
  # gate, and a reordering on its own would have been a no-op.
  if (exempt_f1(pad))      return
  if (exempt_f1date(s))    return
  if (exempt_past(pad))    return
  if (exempt_thresh(pad))  return
  if (exempt_locator(pad)) return
  if (exempt_arith(s))     return
  nt = split(pad, tk, / +/)
  # VALUE TOKENS, marked before the subject test reads them. `run` carries across the dotted
  # parts of one value, so `v1.2.3` marks both `2` and `3`, and the first token that is not a
  # bare numeral clears it. val[] and run are extra parameters and so are local to this call —
  # a file-scope array would leak marks from one sentence into the next.
  run = 0
  for (i = 1; i <= nt; i++) {
    if (is_value_head(tk[i])) { run = 1; val[i] = 1; continue }
    if (run && tk[i] ~ /^[0-9]+$/) { val[i] = 1; continue }
    run = 0
  }
  for (i = 1; i <= nt; i++) {
    if (!(tk[i] ~ /^[0-9]+$/) && !CARD[tk[i]]) continue
    # THE TOKEN-SCOPE TEST. A year, or the minor part of a price or version, is a VALUE and
    # never a cardinal governing the noun beside it. It is skipped here rather than exempting
    # its whole sentence, so every other numeral in that sentence is still graded.
    if (is_year(tk[i]) || val[i]) continue
    hit = 0
    # The cardinal must GOVERN the noun: ONE adjective may intervene, another cardinal may
    # not. LOOK is the governance distance; see the note above for why it is not wider.
    for (j = i + 1; j <= i + LOOK && j <= nt; j++) {
      if (tk[j] in NOUN) { hit = 1; break }
      if (tk[j] == "brk") break
      if (tk[j] ~ /^[0-9]+$/ || CARD[tk[j]]) break
    }
    if (!hit) continue
    sites++
    if (SHOW == 1) printf "SITE %s %d %s\n", rel, o, squeeze(s)
  }
}
function squeeze(s) { gsub(/[ \t]+/, " ", s); sub(/^ +/, "", s); return substr(s, 1, 140) }
AWK

# ── fence.awk — the declaring fence, read from the document and nowhere else ─────
cat > "$WORK/fence.awk" <<'AWK'
# -v TAG=<fence-tag>. stdout: TSV "<declared-count>\t<path>". Two columns, both required,
# whitespace-separated; a line whose first non-blank character is # is a comment, and a
# blank line is ignored — byte-for-byte the shape the frozen-witness fence already uses.
$0 == "```" TAG { infence = 1; next }
infence && $0 == "```" { infence = 0; next }
infence {
  line = $0
  sub(/^[ \t]+/, "", line); sub(/[ \t]+$/, "", line)
  if (line == "" || substr(line, 1, 1) == "#") next
  n = split(line, f, /[ \t]+/)
  if (n >= 2) printf "%s\t%s\n", f[1], f[2]
}
AWK

# ── cmp.awk — class C, the fence compared with the observations, in both directions ──
# Written once here, beside the extractors it compares, for the rule this file states for them:
# the real-tree arm and every control arm drive the SAME program, and CTL-C0-SPLIT drives it
# directly.
cat > "$WORK/cmp.awk" <<'AWK'
# ARGV[1] the declaration TSV fence.awk extracts, ARGV[2] the COUNT lines c.awk writes.
# -v root=<dir> -v tag=<fence-tag> -v DECFILE=<path of ARGV[1]>
#
# The two inputs are split BY FILENAME. The declaration is written EMPTY whenever the fence
# document is unreadable or carries no rows, and `FNR == NR` would then read every observation
# as a declaration row. The comparison answered correctly under that idiom only because c.awk
# writes its COUNT rows with no tab and END exits on an empty declaration before it reads an
# observation — two properties no arm protected. CTL-C0-SPLIT drives this program with a
# tab-bearing row, so the split is what is graded.
    FILENAME == DECFILE { split($0, d, "\t"); if (d[2] != "") { DEC[d[2]] = d[1] + 0; nrow++ }; next }
    $1 == "COUNT" { OBS[$2] = $3 + 0 }
    END {
      if (nrow == 0) { print "FINDING C0 the " tag " fence yielded zero rows"; exit }
      for (p in OBS) {
        if (!(p in DEC))          { printf "FINDING C3 %s observed %d declared none\n", p, OBS[p]; continue }
        if (OBS[p] > DEC[p])      printf "FINDING C1 %s observed %d declared %d\n", p, OBS[p], DEC[p]
        else if (OBS[p] < DEC[p]) printf "FINDING C2 %s observed %d declared %d\n", p, OBS[p], DEC[p]
      }
      for (p in DEC) {
        cmd = "test -r \"" root "/" p "\""
        if (system(cmd) != 0) { printf "FINDING C4 %s declared %d but the path is absent\n", p, DEC[p]; continue }
        if (!(p in OBS) && DEC[p] > 0) printf "FINDING C2 %s observed 0 declared %d\n", p, DEC[p]
      }
    }
AWK

# ── d.awk — class D, the ADR record-number scan ──────────────────────────────────
cat > "$WORK/d.awk" <<'AWK'
# ARGV[1] the declared-gap TSV, already extracted from the index by fence.awk — the SAME
# reader class C drives, so the corpus's declaring device has one parser and not two.
# ARGV[2] the register TSV, extracted by that reader under class I's tag. ARGV[3] a
# newline-separated relative path list. -v ROOT=<dir> -v ADRDIR=<dir> -v INDEX=<relpath>
# -v DECFILE=<path of ARGV[1]> -v REGFILE=<path of ARGV[2]>
#
# THE INPUTS ARE SPLIT BY FILENAME, NOT BY `FNR == NR`, AND THE DIFFERENCE IS LOAD-
# BEARING. That idiom is sound only while the first file is non-empty: an empty declaration
# leaves NR and FNR equal for every record of the NEXT file too, so the entire path list is
# consumed as declaration rows and the walk reports an empty corpus — a zero that reads like
# a clean tree. A fixture carrying no declaring fence is the ORDINARY case here, not an edge
# one, so this was measured rather than reasoned about: with the idiom in place, four control
# arms below went red and a fifth passed for the wrong reason.
#
# Emits one FINDING per defect, and ALWAYS a DENOM carrying the records walked, the index
# rows read, the gaps declared, the gaps a declaration actually holds open, the span's upper
# bound, and the unoccupied numbers inside the span that a register row names — the
# denominators that make a zero a measurement rather than an empty walk.
FILENAME == DECFILE {
  split($0, d, "\t")
  if (d[1] == "") next
  if (d[1] ~ /^[0-9]+$/) { DECL[d[1] + 0] = d[2]; ndecl++ }
  else                     BADROW[++nbad] = d[1] " " d[2]
  next
}
# The register, read for ONE thing: which numbers it names. A number a register row names is
# taken, so it is not a hole in the sequence. What the row says about that number — which
# file, or none — is class I's to grade and is not read here.
FILENAME == REGFILE {
  split($0, r, "\t")
  if (r[1] ~ /^[0-9]+$/) REG[r[1] + 0] = 1
  next
}
{ if ($0 != "") FILES[++nf] = $0 }
END {
  # ── The records on disk. The recogniser is the BASENAME SHAPE and the number is the digit
  # run inside it, NOT a fixed width: a width-anchored recogniser would make a mis-padded
  # record invisible to every assertion below, which is the one answer a numbering gate must
  # not give. What it costs is that the padding itself is ungraded, which the banner declares.
  for (i = 1; i <= nf; i++) {
    rel = FILES[i]
    if (index(rel, ADRDIR "/") != 1) continue
    b = rel; sub(/^.*\//, "", b)
    if (b !~ /^ADR-[0-9]+-.+\.md$/) continue
    nrec++
    n = numof(b)
    if (n > maxn) maxn = n
    if (n in FBYNUM) printf "FINDING D1 record %s %s %s\n", pad(n), FBYNUM[n], b
    else             FBYNUM[n] = b
    HASFILE[b] = 1
  }

  # ── The index rows. A row's record is the FIRST record-file link in it — the key cell of
  # the table — so a citation in a later cell is a reference and not a second row. Fenced
  # blocks are skipped, which is also what keeps the declaring fence in that same document
  # from being read as a table of rows.
  idx = ROOT "/" INDEX
  while ((getline line < idx) > 0) {
    t = line; sub(/^[ \t]+/, "", t)
    if (substr(t, 1, 3) == "```") { infence = !infence; continue }
    if (infence) continue
    if (substr(t, 1, 1) != "|") continue
    if (!match(t, /\([^()]*ADR-[0-9]+-[^()]*\.md[^()]*\)/)) continue
    tgt = substr(t, RSTART + 1, RLENGTH - 2)
    sub(/[ \t].*$/, "", tgt)      # a link title
    sub(/#.*$/, "", tgt)          # an anchor
    sub(/^.*\//, "", tgt)         # any qualification; the index writes the sibling name
    nrow++
    n = numof(tgt)
    if (n in RBYNUM) printf "FINDING D1 index %s %s %s\n", pad(n), RBYNUM[n], tgt
    else             RBYNUM[n] = tgt
    HASROW[tgt] = 1
  }
  close(idx)

  # ── Index against directory, in BOTH directions. A number collision routes to D1 and an
  # existence mismatch to D3, so one event is never counted under two codes.
  for (b in HASFILE) if (!(b in HASROW))  printf "FINDING D3 orphan-record %s\n", b
  for (b in HASROW)  if (!(b in HASFILE)) printf "FINDING D3 orphan-row %s\n", b

  # ── The sequence.
  for (n = 1; n <= maxn; n++) {
    if (n in FBYNUM) continue
    if (n in DECL)   { nheld++; continue }
    if (n in REG)    { nreg++; continue }
    printf "FINDING D2 %s\n", pad(n)
  }

  # ── The declaration, in the other direction, on class C's warrant: a declaration that
  # outlives the gap it excepts is a standing exemption for whatever next takes that number.
  for (k in DECL) {
    kn = k + 0
    if (k in FBYNUM)           { printf "FINDING D4 %s %s occupied-by-%s\n", pad(kn), DECL[k], FBYNUM[k]; continue }
    if (kn < 1 || kn > maxn)     printf "FINDING D4 %s %s outside-the-span\n", pad(kn), DECL[k]
  }
  for (i = 1; i <= nbad; i++) printf "FINDING D4 %s not-a-number\n", BADROW[i]

  # D0 is emitted BY THE EXTRACTOR rather than decided by the group, so it enters the group-Y
  # inventory on the same terms as every other code. A surface that came back empty is a
  # broken probe or a relocated corpus; reporting it as clean numbering is the one answer
  # that must not be reachable.
  if (nf == 0 || nrec == 0 || nrow == 0)
    printf "FINDING D0 files=%d records=%d rows=%d\n", nf + 0, nrec + 0, nrow + 0
  printf "DENOM %d %d %d %d %d %d\n", nrec + 0, nrow + 0, ndecl + 0, nheld + 0, maxn + 0, nreg + 0
}
function numof(b,   k) { k = b; sub(/^ADR-/, "", k); sub(/-.*$/, "", k); return k + 0 }
function pad(n) { return sprintf("%03d", n + 0) }
AWK

# ── scope.awk — which tracked markdown a reading of engine prose passes over. ONE function,
# run with every program that reads engine prose; neither holds a path of its own ───────────
cat > "$WORK/scope.awk" <<'AWK'
# The scanned surface: every tracked markdown file but three declared exclusions.
function inscope(p) {
  if (index(p, "reference/adr/") == 1) return 0
  if (index(p, "examples/") == 1) return 0
  if (p == "CHANGELOG.md") return 0
  return 1
}
AWK

# ── e.awk — class E, the owned-rule scan ─────────────────────────────────────────
cat > "$WORK/e.awk" <<'AWK'
# ARGV[1] newline-separated relative path list. -v ROOT=<dir> -v ODOC=<owner doc> -v OHEAD=<owner
# heading line> [-v SHARED=1]. Run with seg.awk, whose isblockstart() and sentences() are the unit.
# Emits one FINDING per defect and ALWAYS a DENOM carrying the files in scope, the sentences
# graded, the standing sentences, those inside the owner region, the owner headings found and the
# files carrying a standing sentence — the denominators that make a zero a measurement.
# SHARED=1 turns the quote-run join off and reads units exactly as group C does. Only the
# specificity half of CTL-E1-QUOTE-WRAP passes it; the real-tree scan passes no knob.
BEGIN {
  n = split("has have holds hold keeps keep gets get takes take occupies occupy carries carry retains retain", w, " ")
  for (i = 1; i <= n; i++) CAV[w[i]] = 1
  n = split("a an their its one his her", w, " ")
  for (i = 1; i <= n; i++) DET[w[i]] = 1
  n = split("counted count counts counting included include includes including", w, " ")
  for (i = 1; i <= n; i++) CBV[w[i]] = 1
  n = split("in toward towards into", w, " ")
  for (i = 1; i <= n; i++) PREP[w[i]] = 1
  n = split("excluded exclude excludes omitted omit omits", w, " ")
  for (i = 1; i <= n; i++) EXV[w[i]] = 1
  n = split("count counts counted include includes included", w, " ")
  for (i = 1; i <= n; i++) SUBV[w[i]] = 1
  n = split("excludes omits", w, " ")
  for (i = 1; i <= n; i++) SUBX[w[i]] = 1
  n = split("is are becomes become", w, " ")
  for (i = 1; i <= n; i++) CCV[w[i]] = 1
  n = split("no not never nor without cannot", w, " ")
  for (i = 1; i <= n; i++) NEGW[w[i]] = 1
  ANCHOR = tolower(OHEAD); sub(/^#+ +/, "", ANCHOR)
}
{ if ($0 != "") FILES[++nf] = $0 }
END {
  nscan = 0; nsent = 0; nstand = 0; nown = 0; nhead = 0; nsfile = 0
  for (i = 1; i <= nf; i++) {
    rel = FILES[i]
    if (!inscope(rel)) continue
    nscan++; f = ROOT "/" rel; isodoc = (rel == ODOC)
    infence = 0; inderived = 0; buf = ""; ord = 0; prevq = 0; inowner = 0; uown = 0; fstand = 0
    while ((getline line < f) > 0) {
      t = line; sub(/^[ \t]+/, "", t); sub(/[ \t]+$/, "", t)
      if (substr(t, 1, 3) == "```") { ord = eflush(rel, buf, ord, uown); buf = ""; prevq = 0; infence = !infence; continue }
      if (infence) continue
      if (t ~ /<!--[^>]*: *derived/) { ord = eflush(rel, buf, ord, uown); buf = ""; prevq = 0; inderived = 1; continue }
      if (inderived) { if (t ~ /<!--[ \t]*\//) inderived = 0; continue }
      if (t == "") { ord = eflush(rel, buf, ord, uown); buf = ""; prevq = 0; continue }
      q = (substr(t, 1, 1) == ">")
      # THE QUOTE-RUN JOIN. A `>`-led line that follows another is the same unit, its own
      # leading marker stripped; everything else is group C's unit loop, unchanged.
      if (q && prevq && !SHARED) { c = line; sub(/^[ \t]*>/, "", c); buf = buf " " c; continue }
      if (isblockstart(t)) {
        ord = eflush(rel, buf, ord, uown); buf = ""
        # THE OWNER REGION: the owner document, from its owner heading to the next heading.
        if (isodoc && t ~ /^#+ /) { if (t == OHEAD) { nhead++; inowner = 1 } else inowner = 0 }
      }
      if (buf == "") uown = inowner
      buf = (buf == "" ? line : buf " " line)
      prevq = q
    }
    close(f)
    ord = eflush(rel, buf, ord, uown); buf = ""
    nsent += ord
    if (fstand > 0) nsfile++
  }
  # E0 is emitted BY THE EXTRACTOR, like A0 and D0: an empty surface, an owner heading that is
  # absent or doubled, and an owner region holding no standing sentence are one answer — the
  # owned statement has no single home to cite — and none of them may read as a clean corpus.
  if (nscan == 0 || nsent == 0 || nhead != 1 || nown == 0)
    printf "FINDING E0 files=%d sentences=%d heading=%d owner-standing=%d\n", nscan, nsent, nhead, nown
  printf "DENOM %d %d %d %d %d %d\n", nscan, nsent, nstand, nown, nhead, nsfile
}
function eflush(rel, b, o, own,   k, nn, arr) {
  if (b == "") return o
  nn = sentences(b, arr)
  for (k = 1; k <= nn; k++) { o++; egrade(rel, arr[k], o, own) }
  return o
}
# The normalisation: lowercase; remove backticks, `*`, `_` and every `>`; a typographic
# apostrophe becomes `'`; whitespace collapses. T and S are literal substrings of what is left.
function enorm(s,   x) {
  x = tolower(s)
  gsub(/\342\200\231/, "'", x)
  gsub(/[`*_>]/, "", x)
  gsub(/[ \t]+/, " ", x)
  return x
}
function egrade(rel, s, o, own,   x, raw, nr, tk, nt, k, form) {
  x = enorm(s)
  if (index(x, "third-party") == 0) return
  if (index(x, "roster row") == 0 && index(x, "total travelers") == 0 && index(x, "group roster") == 0 && index(x, "roster member") == 0) return
  nstand++; fstand++
  if (own) nown++
  if (!own && index(x, ANCHOR) == 0) printf "FINDING E1 %s %d %s\n", rel, o, esq(s)
  nr = split(x, raw, /[^a-z0-9']+/); nt = 0
  for (k = 1; k <= nr; k++) if (raw[k] != "") tk[++nt] = raw[k]
  form = contrary(tk, nt)
  if (form != "") printf "FINDING E2 %s %d %s %s\n", rel, o, form, esq(s)
}
function isneg(w) { return (w in NEGW) || (length(w) >= 3 && substr(w, length(w) - 2) == "n't") }
function negbefore(tk, i,   m) { for (m = i - 3; m < i; m++) if (m >= 1 && isneg(tk[m])) return 1; return 0 }
function tt(tk, nt, a, b,   k) { for (k = a; k <= b && k < nt; k++) if (tk[k] == "total" && tk[k + 1] == "travelers") return 1; return 0 }
# THE CONTRARY LEXICON. The banner's class-E entry states each form and its boundary.
function contrary(tk, nt,   i, j, m, r, ok) {
  for (i = 1; i <= nt; i++) {
    if ((tk[i] in CAV) && (tk[i + 1] in DET))
      for (j = i + 2; j <= i + 5 && j < nt; j++)
        if (tk[j] == "roster" && (tk[j + 1] == "row" || tk[j + 1] == "rows")) { if (!negbefore(tk, i)) return "CA"; break }
    if ((tk[i] in CBV) && (tk[i + 1] in PREP) && tt(tk, nt, i + 2, i + 5))
      for (m = i - 3; m < i; m++) {
        if (m < 1 || !isneg(tk[m])) continue
        ok = 1
        for (r = m + 1; r < i; r++) if (tk[r] == "row" || tk[r] == "rows") ok = 0
        if (ok) return "CB-i"
      }
    if ((tk[i] in EXV) && tk[i + 1] == "from" && tt(tk, nt, i + 2, i + 5) && !negbefore(tk, i)) return "CB-ii"
    if (tk[i] == "no" && tk[i + 1] == "place" && tk[i + 2] == "in" && tt(tk, nt, i + 3, i + 6)) return "CB-iii"
    if (tk[i] == "left" && tk[i + 1] == "out" && tk[i + 2] == "of" && tt(tk, nt, i + 3, i + 6) && !negbefore(tk, i)) return "CB-iv"
    if (tk[i] == "total" && tk[i + 1] == "travelers") {
      for (m = i + 2; m <= i + 5 && m < nt; m++) if (isneg(tk[m]) && (tk[m + 1] in SUBV)) return "CB-v"
      for (m = i + 2; m <= i + 3 && m <= nt; m++) if (tk[m] in SUBX) return "CB-v"
    }
    if (tk[i] in CCV) {
      j = i + 1; if (tk[j] == "also") j++
      if ((tk[j] == "a" || tk[j] == "an") && tk[j + 1] == "roster" && (tk[j + 2] == "member" || tk[j + 2] == "entry") && !negbefore(tk, i)) return "CC"
    }
  }
  return ""
}
function esq(s) { gsub(/[ \t]+/, " ", s); sub(/^ +/, "", s); return substr(s, 1, 140) }
AWK

# ── f.awk — class F, the short-circuit reader scan ─────────────────────────────
cat > "$WORK/f.awk" <<'AWK'
# ARGV[1] a newline-separated list of relative paths: every tracked file. Which of them are
# read is decided here, not by the caller. -v ROOT=<dir>. Emits, in the order found:
#   SCAN <path> shell                         a shell file it lexed
#   SCAN <path> run=<key> lines=<a>-<b>       a run: value it lexed, and the lines it read: <a>
#                                             is the first line after the key — the key line
#                                             itself for a one-line value — and <b> the last
#                                             NON-EMPTY line of the value
#   FINDING F1 <path> <line> <class> <reader> a pipe into a reader that can stop early, at the
#                                             line of the reader's command word
#   FINDING F2 <path> <line> <form>           a run: value this line reader cannot place
#   FINDING F0 <path> <line> <reason>         a unit that ended inside a construct, opened at
#                                             <line>; or, as `- 0 empty-surface`, nothing to lex
#   DENOM <shell-files> <workflow-files> <run-values> <pipes>
# The DENOM line is what makes a zero a measurement rather than an empty walk.
#
# THE RUN: READER IS A LINE READER WITH A DECLARED BOUNDARY, NOT A YAML PARSER. A plain scalar
# is one line of shell. A literal block (| |- |+) is every line after its key up to the first
# NON-EMPTY line indented at or less than the key: an empty or whitespace-only line inside it
# is content and keeps its number, as a parser keeps it. The block's indentation — that of its
# first non-empty line — is removed before lexing, so a heredoc delimiter inside it matches. A
# quoted scalar that closes on its own line is lexed as the raw text between its quotes. Every
# other form is REFUSED as F2 with its form named: a folded block, an explicit indentation
# indicator, a block header carrying a comment, a quoted scalar that does not close on its
# line, a plain scalar continued on the next line, an empty value, an alias, an anchor or a
# tag, a flow collection as the value, a quoted run key, and a run key inside a flow mapping.
# The content of every other block scalar is passed over, so text inside it is never a key.
#
# THE LEXER keeps one frame per open construct: quoting ('', "", $'', a backslash, a
# backslash-newline), comments, heredocs (the body starts when the line ends, at any depth; a
# quoted delimiter's body is skipped, an unquoted one is read for substitutions only), the code
# contexts — $( ), backticks, <( ), >( ), ( ), a case body — and the contexts that are not code
# — arithmetic, ${ }, [[ ]], a case pattern — each read only for the substitutions inside it.
# A double bar is a list operator; a bar and a bar-ampersand are pipes, and a pipe continues
# across a newline and across comment lines.
#
# THE READER is the first simple command after a pipe, read past NAME=value words,
# redirections and the wrappers command, env, exec, nice, stdbuf and timeout — their options,
# option arguments, env's NAME=value words and timeout's duration. A compound command as the
# reader — { }, ( ), if, case, a loop — is not graded. The command word's basename decides:
#   head                          always, unless its count is negative
#   grep egrep fgrep rg ugrep ag  q, --quiet or --silent in its options is grep-q; m or
#                                 --max-count is grep-m
#   sed                           a q or Q command in its script is sed-q
#   awk gawk mawk nawk            exit or nextfile in its program, once strings, regular
#                                 expressions, comments and every END block are removed, is
#                                 awk-exit
{ if ($0 != "") FILES[++nf] = $0 }
END {
  f_init()
  for (fi = 1; fi <= nf; fi++) {
    urel = FILES[fi]; upath = ROOT "/" urel
    if (urel ~ /^\.github\/workflows\/[^\/]+\.ya?ml$/) { nwf++; f_workflow(urel, upath); continue }
    if (f_isshell(urel, upath)) { nsh++; printf "SCAN %s shell\n", urel; f_shellfile(urel, upath) }
  }
  # F0 is emitted BY THE EXTRACTOR, as A0 and D0 are, so it enters the group-Y inventory on the
  # same terms as every other code. A surface with no unit to lex is a broken probe or a relocated
  # corpus, never a clean one.
  if (nsh + nrun == 0) printf "FINDING F0 - 0 empty-surface\n"
  printf "DENOM %d %d %d %d\n", nsh, nwf, nrun, npipe
}

function f_init(   n, a, i) {
  n = split("{ while until if for case select function [[", a, " ")
  for (i = 1; i <= n; i++) COMPOUND[a[i]] = 1
  n = split("if then else elif do while until ! time { } fi done esac", a, " ")
  for (i = 1; i <= n; i++) TRANSP[a[i]] = 1
  n = split("command env exec nice stdbuf timeout", a, " ")
  for (i = 1; i <= n; i++) WRAP[a[i]] = 1
  n = split("grep egrep fgrep rg ugrep ag", a, " ")
  for (i = 1; i <= n; i++) GREPS[a[i]] = 1
  n = split("awk gawk mawk nawk", a, " ")
  for (i = 1; i <= n; i++) AWKS[a[i]] = 1
  n = split("TOP CS BT SUB CASE", a, " ")
  for (i = 1; i <= n; i++) CODE[a[i]] = 1
  NAME["SQ"] = "single-quote"; NAME["DQ"] = "double-quote"; NAME["AQ"] = "dollar-quote"
  NAME["CS"] = "command-substitution"; NAME["BT"] = "backtick"; NAME["SUB"] = "subshell"
  NAME["CASE"] = "case"; NAME["PE"] = "parameter-expansion"; NAME["AR"] = "arithmetic"
  NAME["CB"] = "conditional"; NAME["HD"] = "heredoc"
}

# ── the scan set ──────────────────────────────────────────────────────────────────
function f_isshell(rel, path,   l, n, w, b, i) {
  if (rel ~ /\.sh$/) return 1
  l = ""
  if ((getline l < path) <= 0) { close(path); return 0 }
  close(path)
  if (substr(l, 1, 2) != "#!") return 0
  l = substr(l, 3); sub(/^[ \t]+/, "", l)
  n = split(l, w, " ")
  if (n == 0) return 0
  b = w[1]; sub(/^.*\//, "", b)
  if (b == "env") {
    for (i = 2; i <= n; i++) {
      if (substr(w[i], 1, 1) == "-" || index(w[i], "=") > 0) continue
      b = w[i]; sub(/^.*\//, "", b); break
    }
  }
  return (b == "sh" || b == "bash" || b == "dash" || b == "ksh" || b == "zsh")
}

function f_shellfile(rel, path,   line, ln) {
  lex_begin(rel); ln = 0
  while ((getline line < path) > 0) { ln++; lex_line(line, ln) }
  close(path)
  lex_end()
}

function f2(rel, ln, form) { printf "FINDING F2 %s %d %s\n", rel, ln, form }

# ── the run: reader ───────────────────────────────────────────────────────────────
function f_workflow(rel, path,   n, line, i, t, col, v, c1, endi, j, l, t2, cind, last, k, m, inner) {
  n = 0
  while ((getline line < path) > 0) WL[++n] = line
  close(path)
  i = 1
  while (i <= n) {
    line = WL[i]; t = line; sub(/^[ \t]+/, "", t)
    if (t == "" || substr(t, 1, 1) == "#") { i++; continue }
    while (t ~ /^-[ ]/) sub(/^-[ ]+/, "", t)
    col = length(line) - length(t)
    if (t ~ /^("run"|'run')[ ]*:/) { nrun++; f2(rel, i, "quoted-key"); i = wf_skip(i, col, n, t); continue }
    if (t !~ /^run[ ]*:([ ]|$)/) {
      if (t ~ /[{]([^}]*,)?[ ]*("run"|'run'|run)[ ]*:/) { nrun++; f2(rel, i, "flow-mapping"); i++; continue }
      i = wf_skip(i, col, n, t); continue
    }
    nrun++
    v = t; sub(/^run[ ]*:[ ]*/, "", v); sub(/[ \t]+$/, "", v)
    c1 = substr(v, 1, 1)
    if (v == "" || c1 == "#") { f2(rel, i, "empty-value"); i++; continue }
    if (c1 == ">") { f2(rel, i, "folded-block"); i = wf_block_end(i, col, n); continue }
    if (c1 == "|") {
      if (v !~ /^[|][+-]?$/) {
        if (v ~ /^[|][+-]?[ \t]+#/) f2(rel, i, "block-header-comment")
        else if (v ~ /[0-9]/)        f2(rel, i, "indentation-indicator")
        else                         f2(rel, i, "block-header")
        i = wf_block_end(i, col, n); continue
      }
      endi = wf_block_end(i, col, n)
      cind = -1; last = 0
      for (j = i + 1; j < endi; j++) {
        l = WL[j]; t2 = l; sub(/^[ \t]+/, "", t2)
        if (t2 == "") continue
        if (cind < 0) cind = length(l) - length(t2)
        last = j
      }
      if (last == 0) { f2(rel, i, "empty-value"); i = endi; continue }
      printf "SCAN %s run=%d lines=%d-%d\n", rel, i, i + 1, last
      lex_begin(rel)
      for (j = i + 1; j <= last; j++) {
        l = WL[j]; m = l; sub(/^[ ]+/, "", m); k = length(l) - length(m)
        if (k > cind) k = cind
        lex_line(substr(l, k + 1), j)
      }
      lex_end()
      i = endi; continue
    }
    if (c1 == "*") { f2(rel, i, "alias"); i++; continue }
    if (c1 == "&" || c1 == "!") { f2(rel, i, "anchor-or-tag"); i = wf_block_end(i, col, n); continue }
    if (c1 == "{" || c1 == "[") { f2(rel, i, "flow-value"); i++; continue }
    if (c1 == "\"" || c1 == "'") {
      inner = wf_unquote(v, c1)
      if (!WQ_OK) { f2(rel, i, "quoted-continues"); i = wf_block_end(i, col, n); continue }
      printf "SCAN %s run=%d lines=%d-%d\n", rel, i, i, i
      lex_begin(rel); lex_line(inner, i); lex_end()
      i++; continue
    }
    # A plain scalar is one line of shell: a non-comment line indented deeper than the key on the
    # line after it continues the scalar, which this reader does not join.
    j = i + 1
    while (j <= n) { t2 = WL[j]; sub(/^[ \t]+/, "", t2); if (t2 != "") break; j++ }
    if (j <= n && substr(t2, 1, 1) != "#" && length(WL[j]) - length(t2) > col) {
      f2(rel, i, "plain-continues"); i = wf_block_end(i, col, n); continue
    }
    printf "SCAN %s run=%d lines=%d-%d\n", rel, i, i, i
    lex_begin(rel); lex_line(v, i); lex_end()
    i++
  }
}
# wf_block_end — the first line index after the block whose header is line i: the first NON-EMPTY
# line indented at or less than column col.
function wf_block_end(i, col, n,   j, l, t2) {
  for (j = i + 1; j <= n; j++) {
    l = WL[j]; t2 = l; sub(/^[ \t]+/, "", t2)
    if (t2 == "") continue
    if (length(l) - length(t2) <= col) return j
  }
  return n + 1
}
# wf_skip — a line that is not a run key: pass over the content of any block scalar it opens.
function wf_skip(i, col, n, t) {
  if (t ~ /(^|:[ ]+)[|>][0-9+-]*[ ]*(#.*)?$/) return wf_block_end(i, col, n)
  return i + 1
}
# wf_unquote — the raw text between a quoted scalar's quotes. WQ_OK is 1 only when the scalar
# closes on this line and nothing but a comment follows it.
function wf_unquote(v, q,   i, n, c, out) {
  WQ_OK = 0; n = length(v); i = 2; out = ""
  while (i <= n) {
    c = substr(v, i, 1)
    if (q == "'" && c == "'") {
      if (substr(v, i + 1, 1) == "'") { out = out "''"; i += 2; continue }
      break
    }
    if (q == "\"" && c == "\\") { out = out substr(v, i, 2); i += 2; continue }
    if (q == "\"" && c == "\"") break
    out = out c; i++
  }
  if (i > n) return ""
  if (substr(v, i + 1) ~ /^[ \t]*(#.*)?$/) WQ_OK = 1
  return out
}

# ── the lexer: one frame per open construct ───────────────────────────────────────
# T[d] is the frame type. Code frames (TOP CS BT SUB CASE) carry the command state: the word
# being read, how many words the command has, and — after a pipe — the reader's words. Every
# other frame belongs to the word of the nearest code frame below it (OWN), or to none (0) when
# it sits inside arithmetic, a [[ ]] or a heredoc body, whose text is not a command.
function lex_begin(rel) {
  UNIT = rel; D = 0; LN = 0; cont = 0; hq_n = 0; hq_h = 1; hd_on = 0; f0done = 0
  push("TOP")
}
function push(t,   p) {
  p = D; D++
  T[D] = t; OPEN[D] = LN
  if (t in CODE) {
    OWN[D] = D; inw[D] = 0; wb[D] = ""; wq[D] = 0; wl[D] = 0
    cmdw[D] = 0; coll[D] = 0; ccw[D] = 0; casehdr[D] = 0; forkw[D] = 0; cstate[D] = ""; psub[D] = 0
  } else if (t == "AR" || t == "CB" || t == "HD") OWN[D] = 0
  else OWN[D] = OWN[p]
  if (t == "AR") { ardepth[D] = 0; ardollar[D] = 0 }
  if (t == "CB") cbw[D] = 1
  if (t == "PE") pedq[D] = (T[p] == "DQ" || T[p] == "HD" || (T[p] == "PE" && pedq[p])) ? 1 : 0
}
function pop(   t, d) {
  t = T[D]; d = D; D--
  if (t == "CS" || t == "BT") addw("$()", 1)
  else if (t == "SUB") { if (psub[d]) addw("<()", 1) }
  else if (t == "AR") { if (ardollar[d]) addw("$(())", 1) }
  else if (t == "PE") addw("}", 1)
  else if (t == "CB" && OWN[D] == D) { inw[D] = 0; wb[D] = ""; cmdw[D] = 1 }
}
# addw — append text to the word of the code frame that owns the current frame. The text is kept
# only where it can matter: the reader's words, a command's first word, and case syntax.
function addw(x, q,   o) {
  o = OWN[D]
  if (o == 0) return
  if (!inw[o]) { inw[o] = 1; wq[o] = q; wl[o] = LN; wb[o] = "" }
  if (coll[o] || cmdw[o] == 0 || casehdr[o] || cstate[o] == "pat") wb[o] = wb[o] x
}
function endword(   d, w, q, l) {
  d = D
  if (OWN[d] != d || !inw[d]) return
  w = wb[d]; q = wq[d]; l = wl[d]
  inw[d] = 0; wb[d] = ""; wq[d] = 0
  if (T[d] == "CASE" && cstate[d] == "pat") { if (!q && w == "esac") pop(); return }
  if (casehdr[d]) { if (!q && w == "in") { casehdr[d] = 0; push("CASE"); cstate[D] = "pat" } return }
  if (coll[d]) {
    if (ccw[d] == 0 && !q && (w in COMPOUND)) coll[d] = 0
    else if (!(ccw[d] == 0 && !q && (w == "!" || w == "time"))) {
      ccw[d]++; RW[d, ccw[d]] = w; RQ[d, ccw[d]] = q; RL[d, ccw[d]] = l
    }
  }
  if (cmdw[d] == 0 && !q) {
    if (T[d] == "CASE" && w == "esac") { pop(); return }
    if (w == "case") { casehdr[d] = 1; cmdw[d] = 1; return }
    if (w == "[[") { cmdw[d] = 1; push("CB"); return }
    if (w in TRANSP) return
    if (w == "for" || w == "select") forkw[d] = 1
  }
  cmdw[d]++
}
function endcmd(   d) {
  endword(); d = D
  if (OWN[d] != d) return
  if (coll[d]) { classify(d); coll[d] = 0 }
  ccw[d] = 0; cmdw[d] = 0; forkw[d] = 0
}
function dopipe(   d) {
  endword(); d = D
  if (OWN[d] != d) return
  if (coll[d]) classify(d)
  npipe++
  coll[d] = 1; ccw[d] = 0; cmdw[d] = 0; forkw[d] = 0
}
function f0(ln, why) {
  if (f0done) return
  f0done = 1
  printf "FINDING F0 %s %d %s\n", UNIT, ln, why
}

function lex_line(s, ln,   t) {
  LN = ln
  if (hd_on) {
    t = s
    if (hq_t[hq_h]) sub(/^\t+/, "", t)
    if (t == hq_d[hq_h]) {
      if (!hq_q[hq_h]) {
        while (D > 1 && T[D] != "HD") { f0(OPEN[D], "unterminated-" NAME[T[D]] "-inside-heredoc"); D-- }
        if (T[D] == "HD") D--
      }
      hq_h++
      if (hq_h > hq_n) { hd_on = 0; hq_n = 0; hq_h = 1 }
      else if (!hq_q[hq_h]) push("HD")
      return
    }
    if (hq_q[hq_h]) return
    lex_text(s); lex_newline()
    return
  }
  lex_text(s); lex_newline()
}
function lex_end() {
  if (hd_on || hq_n >= hq_h) { f0(hq_l[hq_h], "unterminated-heredoc"); return }
  if (D > 1) { f0(OPEN[2], "unterminated-" NAME[T[2]]); return }
  endcmd()
}
function lex_newline(   t, d) {
  if (cont) { cont = 0; return }
  t = T[D]
  if (t == "SQ" || t == "DQ" || t == "AQ" || t == "PE") { addw("\n", 1); return }
  if (t == "AR" || t == "HD") return
  if (t == "CB") { cbw[D] = 1; return }
  if ((t == "CASE" && cstate[D] == "pat") || casehdr[D]) endword()
  else {
    endword(); d = D
    if (OWN[d] == d && !(coll[d] && ccw[d] == 0)) endcmd()
  }
  if (hq_n >= hq_h && !hd_on && (T[D] in CODE)) { hd_on = 1; if (!hq_q[hq_h]) push("HD") }
}
function lex_text(s,   t) {
  REST = s
  while (REST != "") {
    t = T[D]
    if (t == "SQ") lex_sq()
    else if (t == "DQ") lex_dq()
    else if (t == "PE") lex_pe()
    else if (t == "AR") lex_ar()
    else if (t == "CB") lex_cb()
    else if (t == "HD") lex_hd()
    else if (t == "AQ") lex_aq()
    else if (t == "CASE" && cstate[D] == "pat") lex_pat()
    else lex_code()
  }
}
# nextsp — the position of the first character in REST matching re, or of the first backslash,
# whichever comes first; 0 when there is neither. Kept out of the bracket expressions, the
# backslash needs no escaping that the awks could read differently.
function nextsp(re,   p, b) {
  p = match(REST, re) ? RSTART : 0
  b = index(REST, "\\")
  if (b > 0 && (p == 0 || b < p)) return b
  return p
}
# sqword — a single-quoted string starting at REST's first character, closed on this line or not.
function sqword(q,   i) {
  i = index(substr(REST, 2), "'")
  if (i > 0) { addw(substr(REST, 2, i - 1), q); REST = substr(REST, i + 2); return }
  addw(substr(REST, 2), q); REST = ""; push("SQ")
}
function lex_dollar(   c3, c2) {
  c3 = substr(REST, 1, 3); c2 = substr(REST, 1, 2)
  if (c3 == "$((") { addw("", 1); push("AR"); ardollar[D] = 1; REST = substr(REST, 4); return }
  if (c2 == "$(")  { addw("", 1); push("CS"); REST = substr(REST, 3); return }
  if (c2 == "${")  { addw("${", 1); push("PE"); REST = substr(REST, 3); return }
  addw("$", 0); REST = substr(REST, 2)
}
function lex_code(   c, c2, c3) {
  if (match(REST, /^[ \t]+/)) { REST = substr(REST, RLENGTH + 1); endword(); return }
  if (match(REST, /^[A-Za-z0-9_.\/:,%+@^~=!*?{}-]+/)) {
    addw(substr(REST, 1, RLENGTH), 0); REST = substr(REST, RLENGTH + 1); return
  }
  c = substr(REST, 1, 1); c2 = substr(REST, 1, 2); c3 = substr(REST, 1, 3)
  if (c == "#") {
    if (!inw[D]) { REST = ""; return }
    addw("#", 0); REST = substr(REST, 2); return
  }
  if (c == "\\") {
    if (length(REST) == 1) { cont = 1; REST = ""; return }
    addw(substr(REST, 2, 1), 1); REST = substr(REST, 3); return
  }
  if (c == "'") { sqword(1); return }
  if (c == "\"") { addw("", 1); push("DQ"); REST = substr(REST, 2); return }
  if (c == "`") {
    REST = substr(REST, 2)
    if (T[D] == "BT") { endcmd(); pop(); return }
    addw("", 1); push("BT"); return
  }
  if (c == "$") {
    if (c2 == "$'") { addw("", 1); push("AQ"); REST = substr(REST, 3); return }
    if (c2 == "$\"") { addw("", 1); push("DQ"); REST = substr(REST, 3); return }
    lex_dollar(); return
  }
  if (c == "|") {
    if (c2 == "||") { REST = substr(REST, 3); endcmd(); return }
    if (c2 == "|&") { REST = substr(REST, 3); dopipe(); return }
    REST = substr(REST, 2); dopipe(); return
  }
  if (c == "&") {
    if (c2 == "&&") { REST = substr(REST, 3); endcmd(); return }
    if (c2 == "&>") { addw("&>", 0); REST = substr(REST, 3); return }
    REST = substr(REST, 2); endcmd(); return
  }
  if (c == ";") {
    if (c3 == ";;&") { REST = substr(REST, 4); endcmd(); if (T[D] == "CASE") cstate[D] = "pat"; return }
    if (c2 == ";;" || c2 == ";&") { REST = substr(REST, 3); endcmd(); if (T[D] == "CASE") cstate[D] = "pat"; return }
    REST = substr(REST, 2); endcmd(); return
  }
  if (c == "(") {
    if (c2 == "((" && !inw[D] && (cmdw[D] == 0 || forkw[D])) {
      if (coll[D] && ccw[D] == 0) coll[D] = 0
      REST = substr(REST, 3); cmdw[D] = 1; forkw[D] = 0; push("AR"); return
    }
    if (c2 == "()") { REST = substr(REST, 3); return }
    REST = substr(REST, 2)
    if (!inw[D]) { if (coll[D] && ccw[D] == 0) coll[D] = 0; cmdw[D] = 1 }
    push("SUB"); return
  }
  if (c == ")") {
    REST = substr(REST, 2)
    endword()
    if (T[D] == "CS" || T[D] == "SUB") { endcmd(); pop() }
    return
  }
  if (c == "<") {
    if (c3 == "<<<") { addw("<<<", 0); REST = substr(REST, 4); return }
    if (c2 == "<<") { lex_heredoc(); return }
    if (c2 == "<(") { addw("", 1); push("SUB"); psub[D] = 1; REST = substr(REST, 3); return }
    if (c2 == "<&" || c2 == "<>") { addw(c2, 0); REST = substr(REST, 3); return }
    addw("<", 0); REST = substr(REST, 2); return
  }
  if (c == ">") {
    if (c2 == ">(") { addw("", 1); push("SUB"); psub[D] = 1; REST = substr(REST, 3); return }
    if (c2 == ">&" || c2 == ">|" || c2 == ">>") { addw(c2, 0); REST = substr(REST, 3); return }
    addw(">", 0); REST = substr(REST, 2); return
  }
  addw(c, 0); REST = substr(REST, 2)
}
# lex_heredoc — <<WORD and <<-WORD: the delimiter is read off this line, and the body starts
# after the line ends. Any quoting in the delimiter makes the body literal.
function lex_heredoc(   tabs, delim, q, c, i) {
  REST = substr(REST, 3); tabs = 0; q = 0; delim = ""
  if (substr(REST, 1, 1) == "-") { tabs = 1; REST = substr(REST, 2) }
  sub(/^[ \t]+/, "", REST)
  while (REST != "") {
    c = substr(REST, 1, 1)
    if (c == "'" || c == "\"") {
      i = index(substr(REST, 2), c); q = 1
      if (i == 0) { delim = delim substr(REST, 2); REST = ""; break }
      delim = delim substr(REST, 2, i - 1); REST = substr(REST, i + 2); continue
    }
    if (c == "\\") { delim = delim substr(REST, 2, 1); REST = substr(REST, 3); q = 1; continue }
    if (c == " " || c == "\t" || c == ";" || c == "&" || c == "|" || c == "(" || c == ")" || c == "<" || c == ">") break
    delim = delim c; REST = substr(REST, 2)
  }
  if (delim == "") return
  hq_n++; hq_d[hq_n] = delim; hq_t[hq_n] = tabs; hq_q[hq_n] = q; hq_l[hq_n] = LN
}
function lex_pat(   d, c, c2) {
  d = D
  if (match(REST, /^[ \t]+/)) { REST = substr(REST, RLENGTH + 1); endword(); return }
  if (match(REST, /^[A-Za-z0-9_.\/:,%+@^~=!*?{}-]+/)) {
    addw(substr(REST, 1, RLENGTH), 0); REST = substr(REST, RLENGTH + 1); return
  }
  c = substr(REST, 1, 1); c2 = substr(REST, 1, 2)
  if (c == "#" && !inw[D]) { REST = ""; return }
  if (c == ")") {
    endword(); if (D != d) return
    REST = substr(REST, 2); cstate[D] = "body"; cmdw[D] = 0; coll[D] = 0; ccw[D] = 0; return
  }
  if (c == "|" || c == "(" || c == ";" || c == "&") { endword(); if (D != d) return; REST = substr(REST, 2); return }
  if (c == "\\") {
    if (length(REST) == 1) { cont = 1; REST = ""; return }
    addw(substr(REST, 2, 1), 1); REST = substr(REST, 3); return
  }
  if (c == "'") { sqword(1); return }
  if (c == "\"") { addw("", 1); push("DQ"); REST = substr(REST, 2); return }
  if (c == "`") { addw("", 1); push("BT"); REST = substr(REST, 2); return }
  if (c == "$") {
    if (c2 == "$'") { addw("", 1); push("AQ"); REST = substr(REST, 3); return }
    lex_dollar(); return
  }
  addw(c, 0); REST = substr(REST, 2)
}
function lex_sq(   i) {
  i = index(REST, "'")
  if (i == 0) { addw(REST, 1); REST = ""; return }
  addw(substr(REST, 1, i - 1), 1); REST = substr(REST, i + 1); D--
}
function lex_aq(   p, c) {
  p = nextsp("'")
  if (p == 0) { addw(REST, 1); REST = ""; return }
  addw(substr(REST, 1, p - 1), 1); c = substr(REST, p, 1)
  if (c == "\\") { addw(substr(REST, p, 2), 1); REST = substr(REST, p + 2); return }
  REST = substr(REST, p + 1); D--
}
function lex_dq(   p, c, x) {
  p = nextsp("[\"$`]")
  if (p == 0) { addw(REST, 1); REST = ""; return }
  if (p > 1) { addw(substr(REST, 1, p - 1), 1); REST = substr(REST, p); return }
  c = substr(REST, 1, 1)
  if (c == "\"") { REST = substr(REST, 2); D--; return }
  if (c == "\\") {
    if (length(REST) == 1) { cont = 1; REST = ""; return }
    x = substr(REST, 2, 1)
    if (x == "$" || x == "`" || x == "\"" || x == "\\") addw(x, 1); else addw("\\" x, 1)
    REST = substr(REST, 3); return
  }
  if (c == "`") { REST = substr(REST, 2); push("BT"); return }
  lex_dollar()
}
function lex_pe(   p, c) {
  p = nextsp("[}\"'$`]")
  if (p == 0) { addw(REST, 1); REST = ""; return }
  if (p > 1) { addw(substr(REST, 1, p - 1), 1); REST = substr(REST, p); return }
  c = substr(REST, 1, 1)
  if (c == "}") { REST = substr(REST, 2); pop(); return }
  if (c == "\\") {
    if (length(REST) == 1) { cont = 1; REST = ""; return }
    addw(substr(REST, 1, 2), 1); REST = substr(REST, 3); return
  }
  if (c == "\"") { REST = substr(REST, 2); push("DQ"); return }
  if (c == "'") {
    if (pedq[D]) { addw("'", 1); REST = substr(REST, 2); return }
    sqword(1); return
  }
  if (c == "`") { REST = substr(REST, 2); push("BT"); return }
  lex_dollar()
}
function lex_ar(   p, c) {
  p = nextsp("[()\"'$`]")
  if (p == 0) { REST = ""; return }
  if (p > 1) { REST = substr(REST, p); return }
  c = substr(REST, 1, 1)
  if (c == "(") { ardepth[D]++; REST = substr(REST, 2); return }
  if (c == ")") {
    if (ardepth[D] > 0) { ardepth[D]--; REST = substr(REST, 2); return }
    if (substr(REST, 2, 1) == ")") { REST = substr(REST, 3); pop(); return }
    # One closing parenthesis at depth zero: this was never arithmetic but a command
    # substitution or a subshell whose first command is itself a subshell. Read on as code.
    REST = substr(REST, 2)
    T[D] = (ardollar[D] ? "CS" : "SUB"); OWN[D] = D; inw[D] = 0; wb[D] = ""; wq[D] = 0
    cmdw[D] = 1; coll[D] = 0; ccw[D] = 0; casehdr[D] = 0; forkw[D] = 0; cstate[D] = ""; psub[D] = 0
    return
  }
  if (c == "\\") { REST = substr(REST, 3); return }
  if (c == "\"") { REST = substr(REST, 2); push("DQ"); return }
  if (c == "'") { sqword(1); return }
  if (c == "`") { REST = substr(REST, 2); push("BT"); return }
  lex_dollar()
}
function lex_cb(   p, c, a) {
  if (match(REST, /^[ \t]+/)) { REST = substr(REST, RLENGTH + 1); cbw[D] = 1; return }
  if (cbw[D] && substr(REST, 1, 2) == "]]") {
    a = substr(REST, 3, 1)
    if (a == "" || a == " " || a == "\t" || a == ";" || a == "&" || a == "|" || a == ")") {
      REST = substr(REST, 3); pop(); return
    }
  }
  cbw[D] = 0
  p = nextsp("[ \t\"'$`]")
  if (p == 0) { REST = ""; return }
  if (p > 1) { REST = substr(REST, p); return }
  c = substr(REST, 1, 1)
  if (c == "\\") { REST = substr(REST, 3); return }
  if (c == "\"") { REST = substr(REST, 2); push("DQ"); return }
  if (c == "'") { sqword(1); return }
  if (c == "`") { REST = substr(REST, 2); push("BT"); return }
  lex_dollar()
}
function lex_hd(   p, c) {
  p = nextsp("[$`]")
  if (p == 0) { REST = ""; return }
  if (p > 1) { REST = substr(REST, p); return }
  c = substr(REST, 1, 1)
  if (c == "\\") { REST = substr(REST, 3); return }
  if (c == "`") { REST = substr(REST, 2); push("BT"); return }
  lex_dollar()
}

# ── the reader ────────────────────────────────────────────────────────────────────
function isredir(w) { return (w ~ /^[0-9]*[<>]/ || substr(w, 1, 2) == "&>") }
function classify(d,   n, i, w, b, guard, k, na, cls) {
  n = ccw[d]; i = 1; guard = 0; b = ""
  while (i <= n && guard < 16) {
    guard++
    w = RW[d, i]
    if (!RQ[d, i]) {
      if (w ~ /^[A-Za-z_][A-Za-z0-9_]*[+]?=/) { i++; continue }
      if (isredir(w)) { i += (w ~ /^[0-9]*[<>&|]+$/) ? 2 : 1; continue }
    }
    b = w; sub(/^.*\//, "", b)
    if (b in WRAP) { i = skipwrap(d, b, i + 1, n); continue }
    break
  }
  if (i > n) return
  na = 0
  for (k = i + 1; k <= n; k++) {
    w = RW[d, k]
    if (!RQ[d, k] && isredir(w)) { if (w ~ /^[0-9]*[<>&|]+$/) k++; continue }
    A[++na] = w
  }
  cls = ""
  if (b == "head") { if (!headneg(na)) cls = "head" }
  else if (b in GREPS) cls = grepcls(na)
  else if (b == "sed") { if (sedhasq(na)) cls = "sed-q" }
  else if (b in AWKS) { if (awkhasexit(na)) cls = "awk-exit" }
  if (cls != "") printf "FINDING F1 %s %d %s %s\n", UNIT, RL[d, i], cls, b
}
function skipwrap(d, b, i, n,   w) {
  while (i <= n) {
    w = RW[d, i]
    if (substr(w, 1, 1) != "-") break
    i++
    if (w == "--") break
    if (b == "nice" && (w == "-n" || w == "--adjustment")) i++
    else if (b == "timeout" && (w == "-s" || w == "--signal" || w == "-k" || w == "--kill-after")) i++
    else if (b == "stdbuf" && (w == "-i" || w == "-o" || w == "-e" || w == "--input" || w == "--output" || w == "--error")) i++
    else if (b == "env" && (w == "-u" || w == "--unset" || w == "-C" || w == "--chdir" || w == "-S" || w == "--split-string")) i++
    else if (b == "exec" && w == "-a") i++
  }
  if (b == "timeout") i++
  return i
}
function headneg(na,   k, w) {
  for (k = 1; k <= na; k++) {
    w = A[k]
    if (w ~ /^-[nc]-[0-9]/ || w ~ /^--(lines|bytes)=-[0-9]/) return 1
    if (k < na && (w == "-n" || w == "-c" || w == "--lines" || w == "--bytes") && A[k + 1] ~ /^-[0-9]/) return 1
  }
  return 0
}
function grepcls(na,   k, w, j, c, quiet, maxc) {
  quiet = 0; maxc = 0
  for (k = 1; k <= na; k++) {
    w = A[k]
    if (w == "--") break
    if (substr(w, 1, 2) == "--") {
      if (w == "--quiet" || w == "--silent") quiet = 1
      else if (w == "--max-count") { maxc = 1; k++ }
      else if (w ~ /^--max-count=/) maxc = 1
      else if (w == "--regexp" || w == "--file" || w == "--after-context" || w == "--before-context" || w == "--context") k++
      continue
    }
    if (substr(w, 1, 1) != "-" || w == "-") continue
    for (j = 2; j <= length(w); j++) {
      c = substr(w, j, 1)
      if (c == "q") quiet = 1
      else if (c == "m") { maxc = 1; if (j == length(w)) k++; break }
      else if (index("efABCdD", c) > 0) { if (j == length(w)) k++; break }
    }
  }
  if (quiet) return "grep-q"
  if (maxc) return "grep-m"
  return ""
}
# sedhasq — the script is each -e/--expression argument, or else the first operand.
function sedhasq(na,   k, w, j, c, ns) {
  ns = 0
  for (k = 1; k <= na; k++) {
    w = A[k]
    if (w == "--") { k++; break }
    if (w == "--expression") { ns++; if (k < na && sedq(A[k + 1])) return 1; k++; continue }
    if (w ~ /^--expression=/) { ns++; if (sedq(substr(w, 14))) return 1; continue }
    if (w == "--file") { ns++; k++; continue }
    if (substr(w, 1, 2) == "--") { if (w ~ /^--file=/) ns++; continue }
    if (substr(w, 1, 1) == "-" && length(w) > 1) {
      for (j = 2; j <= length(w); j++) {
        c = substr(w, j, 1)
        if (c == "e") {
          ns++
          if (j < length(w)) { if (sedq(substr(w, j + 1))) return 1 }
          else { if (k < na && sedq(A[k + 1])) return 1; k++ }
          break
        }
        if (c == "f" || c == "l") { if (c == "f") ns++; if (j == length(w)) k++; break }
        if (c == "i") break
      }
      continue
    }
    if (ns == 0) return sedq(w)
    return 0
  }
  if (ns == 0 && k <= na) return sedq(A[k])
  return 0
}
# sedq — a q or Q command in one sed script. Addresses, s/// and y/// operands, and the text,
# label and file-name arguments of the other commands are not commands.
function sedq(s,   i, n, c, d) {
  n = length(s); i = 1
  while (i <= n) {
    c = substr(s, i, 1)
    if (c == " " || c == "\t" || c == "\n" || c == ";" || c == "{" || c == "}" || c == "!") { i++; continue }
    if (c ~ /[0-9$,~+]/) { i++; continue }
    if (c == "/") { i = sedskip(s, i + 1, "/"); while (substr(s, i, 1) == "I" || substr(s, i, 1) == "M") i++; continue }
    if (c == "\\") { d = substr(s, i + 1, 1); i = sedskip(s, i + 2, d); continue }
    if (c == "q" || c == "Q") return 1
    if (c == "s" || c == "y") {
      d = substr(s, i + 1, 1); i = sedskip(s, i + 2, d); i = sedskip(s, i, d)
      while (i <= n) {
        c = substr(s, i, 1)
        if (c == ";" || c == "\n" || c == "}") break
        if (c == "w") { i = sedtext(s, i); break }
        i++
      }
      continue
    }
    if (c == "a" || c == "i" || c == "c") { i = sedtext(s, i); continue }
    if (c == "r" || c == "R" || c == "w" || c == "W" || c == "#") { i = sedeol(s, i); continue }
    if (c == "b" || c == "t" || c == "T" || c == ":") {
      i++
      while (i <= n) { c = substr(s, i, 1); if (c == ";" || c == "\n" || c == "}") break; i++ }
      continue
    }
    i++
  }
  return 0
}
# sedskip — the index just past the next unescaped delimiter d; a bracket expression may hold d.
function sedskip(s, i, d,   n, c, j) {
  n = length(s)
  while (i <= n) {
    c = substr(s, i, 1)
    if (c == "\\") { i += 2; continue }
    if (c == d) return i + 1
    if (c == "[") {
      j = i + 1
      if (substr(s, j, 1) == "^") j++
      if (substr(s, j, 1) == "]") j++
      while (j <= n && substr(s, j, 1) != "]") j++
      i = j + 1; continue
    }
    i++
  }
  return n + 1
}
function sedeol(s, i,   j) { j = index(substr(s, i), "\n"); return (j == 0) ? length(s) + 1 : i + j }
# sedtext — a/i/c text runs to the end of a line that does not end in a backslash.
function sedtext(s, i,   j) {
  while (1) {
    j = index(substr(s, i), "\n")
    if (j == 0) return length(s) + 1
    if (substr(s, i + j - 2, 1) != "\\") return i + j
    i = i + j
  }
}
function awkhasexit(na,   k, w) {
  for (k = 1; k <= na; k++) {
    w = A[k]
    if (w == "--") { k++; break }
    if (w == "-f" || w == "--file" || w ~ /^-f./ || w ~ /^--file=/) return 0
    if (w == "-F" || w == "-v" || w == "--field-separator" || w == "--assign" || w == "-W") { k++; continue }
    if (substr(w, 1, 1) == "-" && length(w) > 1) continue
    return awkexit(w)
  }
  if (k <= na) return awkexit(A[k])
  return 0
}
# awkexit — exit or nextfile in an awk program, once string literals, regular-expression
# literals, comments and every END block are removed. A slash opens a regular expression where
# an operand is expected, and is a division elsewhere.
function awkexit(p,   rest, out, prev, chunk, t, c, j, depth, res) {
  rest = p; out = " "; prev = ""
  while (rest != "") {
    if (!match(rest, /[#"\/]/)) { out = out rest; break }
    chunk = substr(rest, 1, RSTART - 1); c = substr(rest, RSTART, 1); rest = substr(rest, RSTART + 1)
    out = out chunk
    t = chunk; sub(/[ \t]+$/, "", t)
    if (t != "") prev = substr(t, length(t), 1)
    if (c == "#") { j = index(rest, "\n"); rest = (j == 0) ? "" : substr(rest, j); continue }
    if (c == "\"") { rest = awkskip(rest, "\""); out = out " S "; prev = "S"; continue }
    if (prev == "" || index("(,{};!~&|?:=+-*%<>[\n", prev) > 0) { rest = awkskip(rest, "/"); out = out " R "; prev = "R"; continue }
    out = out "/"; prev = "/"
  }
  res = ""
  while (match(out, /[^A-Za-z0-9_]END[ \t\n]*[{]/)) {
    res = res substr(out, 1, RSTART)
    out = substr(out, RSTART + RLENGTH)
    depth = 1
    while (depth > 0 && match(out, /[{}]/)) {
      if (substr(out, RSTART, 1) == "{") depth++; else depth--
      out = substr(out, RSTART + 1)
    }
    if (depth > 0) out = ""
  }
  res = res out " "
  return (res ~ /[^A-Za-z0-9_](exit|nextfile)[^A-Za-z0-9_]/)
}
# awkskip — the text after the next unescaped d; a bracket expression inside a regular
# expression may hold d.
function awkskip(r, d,   n, i, c, j) {
  n = length(r); i = 1
  while (i <= n) {
    c = substr(r, i, 1)
    if (c == "\\") { i += 2; continue }
    if (c == d) return substr(r, i + 1)
    if (d == "/" && c == "[") {
      j = i + 1
      if (substr(r, j, 1) == "^") j++
      if (substr(r, j, 1) == "]") j++
      while (j <= n && substr(r, j, 1) != "]") j++
      i = j + 1; continue
    }
    i++
  }
  return ""
}
AWK

# ── g.awk — class G, the release check's census against the declaration ─────────────
cat > "$WORK/g.awk" <<'AWK'
# ARGV[1] the declaration TSV "<tag>\t<limb>:<reason>", already extracted by fence.awk — the
# SAME reader classes C and D drive. ARGV[2] the census scripts/check-release-tag.sh printed.
# -v RC=<that census's exit status> -v DECFILE=<path of ARGV[1]>
# -v SHALLOW=<what `git rev-parse --is-shallow-repository` printed in that repository>
#
# The two inputs are split BY FILENAME, for the reason d.awk records: an empty declaration is a
# case this group must report, and `FNR == NR` would read the whole census as declaration rows.
#
# Grades nothing about a tag. The verdict on each tag is the release check's own TAG line; this
# program compares the failing ones with the declaration, in both directions, and always emits a
# DENOM line carrying the tags the check read, the tags failing a limb and the rows declared.
FILENAME == DECFILE {
  split($0, d, "\t")
  if (d[1] != "" && d[2] != "") { DECL[d[1] " " d[2]] = 1; DTAG[d[1]] = 1; ndecl++ }
  next
}
$1 == "TAG" { nline++; SEEN[$2] = 1; if ($4 == "FAIL") { OBS[$2 " " $3 ":" $5] = 1; if (!($2 in FAILED)) { FAILED[$2] = 1; nfail++ } } }
$1 == "READ" { nread = $2 + 0; sawread = 1 }
$1 == "NOT-EVALUATED:" { notev = 1 }
END {
  # G0 first, and alone: a census that did not run, a declaration that is empty while tags fail,
  # or a census that is only a sample of the tags, makes every comparison below it a statement
  # about nothing, so only the cause is named.
  #
  # THE SHALLOW LIMB NEEDS BOTH CONDITIONS. SEEN holds every tag the census printed a line for,
  # passing or failing, and nabsent counts the DECLARED tags that are not among them. In a
  # shallow repository a declared tag that is absent was never fetched, so the census is a
  # sample and the tag is not stale: reporting it as G2 would send the reader to remove a row
  # the full history still needs. Shallowness alone is not the finding, because a shallow clone
  # can carry every tag; and where the repository is NOT shallow an absent declared tag is G2,
  # as it always was — there the tag really is gone.
  nabsent = 0
  for (t in DTAG) if (!(t in SEEN)) nabsent++
  why = ""
  if (RC != 0 && RC != 1)                 why = "the release check exited " RC (notev ? " NOT-EVALUATED" : "")
  else if (!sawread || nread == 0 || nline == 0) why = "the release check printed no verdict for any tag"
  else if ((RC == 1) != (nfail > 0))      why = "the release check exited " RC " against " nfail " failing tag(s)"
  else if (ndecl == 0 && nfail > 0)       why = "the declaration fence yielded zero rows while " nfail " tag(s) fail"
  else if (SHALLOW == "true" && nabsent > 0) why = "this repository is shallow and " nabsent " declared tag(s) are absent from the census: fetch the tags, or re-clone without --depth"
  if (why != "") printf "FINDING G0 %s\n", why
  else {
    for (k in OBS)  if (!(k in DECL)) printf "FINDING G1 %s\n", k
    for (k in DECL) if (!(k in OBS))  printf "FINDING G2 %s\n", k
  }
  printf "DENOM %d %d %d\n", nread + 0, nfail + 0, ndecl + 0
}
AWK

# ── h.awk — class H, one enumeration of a directory against the tree and the map row ────
cat > "$WORK/h.awk" <<'AWK'
# ARGV[1] a newline-separated relative path list naming EVERY file of the tree being graded.
# -v ROOT=<dir> -v DOC=<relpath> -v HEAD=<heading line> -v DIR=<directory> -v MAP=<relpath>
#
# THREE READS, ONE COMPARISON. The DIRECTORY side is the list on ARGV: every path under DIR/
# contributes its first segment below DIR, so a directory holding many files is one entry and a
# file two levels down is none. The ENUMERATION side is read from DOC: the line HEAD, outside
# every fenced block, exactly once; the first fence under it, before any later heading; in that
# fence the root-level tree line naming DIR, exactly once; and the tree lines one level below it.
# The MAP side is the one table row of MAP whose key cell names DIR.
#
# THE ONE INPUT ON ARGV IS THE LIST. DOC and MAP are read with getline in END, so an empty list
# cannot be mistaken for either of them — the trap d.awk records for a two-file ARGV.
#
# Emits one FINDING per defect and ALWAYS a DENOM carrying the entries enumerated, the entries in
# the listing, the map rows found and the lines read inside the subtree:
#   FINDING H1 <met> <name>     an entry in the listing the enumeration does not name. <met> is
#                               every tree line of the fence that names it and was not taken as a
#                               direct child of the node, as <line>:<where>[,<line>:<where>...],
#                               or - when the reader met no such line. The name comes LAST,
#                               because it is read byte-exact and may hold a space
#   FINDING H2 <name> <line>    an enumerated entry the listing does not hold
#   FINDING H3 <line> <why>     a line inside the subtree that is refused
#   FINDING H4 <map> <linked|no-link> <named|not-named>   the row without its citation
#   FINDING H5 <map> <token>    the row naming a top-level entry by a path-shaped token
# On a surface that is not a measurement it emits EXACTLY ONE H0 naming the first cause it met
# and no other finding, so no per-entry verdict is ever printed over a comparison that did not
# happen.
BEGIN {
  # The tree-drawing bytes, written as octal because this suite runs under LC_ALL=C, where each
  # glyph is three bytes and a bracket expression would match one of them.
  BAR = "\342\224\202   "                             # the vertical rule and its three spaces
  GAP = "    "                                        # the same four columns under a last branch
  TEE = "\342\224\234\342\224\200\342\224\200 "       # a branch with a sibling below it
  ELL = "\342\224\224\342\224\200\342\224\200 "       # the last branch of its parent
  ARROW = "\342\206\220"                              # what opens an annotation
  # Each width is the LENGTH OF THE CONSTANT IT MEASURES, never a literal beside it: an awk that
  # counts characters where this one counts bytes then still steps by what it compared.
  NBAR = length(BAR); NGAP = length(GAP); NTEE = length(TEE); NELL = length(ELL)
  HTEXT = HEAD; sub(/^#+[ \t]+/, "", HTEXT)           # the heading's words, as a citation writes them
}
{
  p = $0
  if (index(p, DIR "/") != 1) next
  rest = substr(p, length(DIR) + 2)
  seg = rest; below = sub(/\/.*$/, "", seg)
  if (seg == "") next
  if (!(seg in ONDISK)) { ONDISK[seg] = 1; ndisk++ }
  if (below) ISDIR[seg] = 1                           # something sits under it, so it is a directory
}
END {
  # ── The enumeration. state: 0 before the heading, 1 under it and before its fence, 2 inside
  # that fence, 3 after it, 4 a later heading arrived before any fence.
  doc = ROOT "/" DOC
  infence = 0; state = 0; ln = 0
  while ((getline line < doc) > 0) {
    ln++
    t = line; sub(/^[ \t]+/, "", t)
    isfence = (substr(t, 1, 3) == "```")
    if (state == 2) {
      if (isfence) { state = 3; continue }
      treeline(line)
      if (!T_OK) { if (insub) { nline++; bad(ln, "not-a-tree-line") }; continue }
      nm = T_NAME; sub(/\/$/, "", nm)
      if (T_LVL == 0) {                     # a root-level entry opens the subtree, or closes it
        insub = 0
        if (T_NAME == DIR || T_NAME == (DIR "/")) { nnode++; insub = (nnode == 1) }
        else met(nm, ln, "at-the-root-level")
        continue
      }
      if (!insub) { met(nm, ln, "outside-the-subtree"); continue }
      nline++
      if (T_LVL > 1) { met(nm, ln, "below-a-child"); continue }   # read past, never an entry
      if (nm !~ /^[A-Za-z0-9._-]+$/) { bad(ln, "not-one-path-segment"); continue }
      if (nm in ENUM) { bad(ln, "named-twice"); continue }
      ENUM[nm] = ln; nenum++
      continue
    }
    if (isfence) {
      if (state == 1) { state = 2; continue }
      infence = !infence; continue
    }
    u = line; sub(/[ \t]+$/, "", u)
    # The heading's text inside a fenced block is not the heading. It is REMEMBERED, though: when
    # no heading stands outside a fence, this is what the reader met where it looked for one.
    if (infence) { if (u == HEAD && hfln == 0) hfln = ln; continue }
    if (u == HEAD) { nhead++; if (state == 0) state = 1; continue }
    if (state == 1 && t ~ /^#+ /) state = 4
  }
  close(doc)

  # ── The map row: the table row whose key cell, read without its code span, is DIR/. It
  # carries its citation when one link in it targets DOC — a fragment on that link is not read
  # — and its text carries the heading's words. A row whose key cell holds DIR/ INSIDE A LINK is
  # not that row, and is remembered for the same reason the fenced heading is.
  map = ROOT "/" MAP
  infence = 0; mln = 0
  while ((getline line < map) > 0) {
    mln++
    t = line; sub(/^[ \t]+/, "", t)
    if (substr(t, 1, 3) == "```") { infence = !infence; continue }
    if (infence || substr(t, 1, 1) != "|") continue
    n = split(t, c, "|")
    key = c[2]; gsub(/[` \t]/, "", key)
    if (key != (DIR "/")) {
      if (rlln == 0 && index(key, "](") > 0 && index(key, DIR "/") > 0) rlln = mln
      continue
    }
    nrow++
    body = ""
    for (i = 3; i <= n; i++) body = body "|" c[i]
    desc = body
    named = (index(body, HTEXT) > 0)
    linked = 0
    while (match(body, /\]\([^)]*\)/)) {
      tgt = substr(body, RSTART + 2, RLENGTH - 3)
      body = substr(body, RSTART + RLENGTH)
      sub(/^[ \t]+/, "", tgt); sub(/[ \t].*$/, "", tgt); sub(/#.*$/, "", tgt)
      if (tgt == DOC) linked = 1
    }
  }
  close(map)

  cause = ""
  if (ln == 0)                         cause = DOC " is absent or empty"
  else if (nhead != 1) {
    cause = "the heading line stands " (nhead + 0) " time(s) in " DOC " outside a fenced block, not once"
    if (nhead == 0 && hfln > 0)
      cause = cause "; a line equal to it stands INSIDE a fenced block at line " hfln ", so a fence above it is never closed or the heading was moved into one"
  }
  else if (state == 1 || state == 4)   cause = "no fenced block follows the heading in " DOC " before the next heading"
  else if (state == 2)                 cause = "the fenced block under the heading in " DOC " is never closed"
  else if (nnode != 1)                 cause = "the fenced tree names " DIR "/ at its root level " (nnode + 0) " time(s), not once"
  else if (nenum == 0)                 cause = "the " DIR "/ node of the fenced tree yields no entry (" (nline + 0) " line(s) read under it)"
  else if (ndisk == 0)                 cause = "the listing holds no file under " DIR "/"
  else if (mln == 0)                   cause = MAP " is absent or empty"
  else if (nrow != 1) {
    cause = MAP " holds " (nrow + 0) " table row(s) keyed " DIR "/, not one"
    if (nrow == 0 && rlln > 0)
      cause = cause "; the row at line " rlln " holds " DIR "/ in its key cell inside a link, and the key cell this group reads is the directory alone"
  }

  if (cause != "") {
    printf "FINDING H0 %s\n", cause
  } else {
    for (nm in ONDISK) if (!(nm in ENUM))   printf "FINDING H1 %s %s\n", ((nm in MET) ? MET[nm] : "-"), nm
    for (nm in ENUM)   if (!(nm in ONDISK)) printf "FINDING H2 %s %d\n", nm, ENUM[nm]
    for (i = 1; i <= nbad; i++)             printf "FINDING H3 %s\n", BAD[i]
    if (!(linked && named))
      printf "FINDING H4 %s %s %s\n", MAP, (linked ? "linked" : "no-link"), (named ? "named" : "not-named")
    # H5 — H4's complement. The description's path-shaped runs are cut into segments; a FILE
    # entry is named by a segment equal to its basename, and a DIRECTORY entry by a segment equal
    # to its name with a slash after it. A category word — the directory's name with no slash,
    # the file's with no suffix — is not a path token, and a sentence's full stop is not part of
    # a name. One finding per entry named, however often the row names it.
    while (match(desc, /[A-Za-z0-9._\/-]+/)) {
      run = substr(desc, RSTART, RLENGTH)
      desc = substr(desc, RSTART + RLENGTH)
      sub(/\.+$/, "", run)
      ns = split(run, sg, "/")
      for (i = 1; i <= ns; i++) {
        if (!(sg[i] in ONDISK)) continue
        if (sg[i] in ISDIR) { if (i < ns) NAMED[sg[i] "/"] = 1 }
        else NAMED[sg[i]] = 1
      }
    }
    for (tok in NAMED) printf "FINDING H5 %s %s\n", MAP, tok
  }
  printf "DENOM %d %d %d %d\n", nenum + 0, ndisk + 0, nrow + 0, nline + 0
}
function bad(n, why) { BAD[++nbad] = n " " why }
# met — a tree line the reader read and did not take as a direct child of the node. Every such
# line is kept under the name it carries, so an entry reported unnamed can be printed with the
# line that names it rather than with an instruction to add one.
function met(nm, n, where) { MET[nm] = ((nm in MET) ? MET[nm] "," : "") n ":" where }
# treeline — is this a tree line, and if so how deep is it and what does it name. Sets T_OK,
# T_LVL and T_NAME. The depth is the count of four-column prefix groups before the branch. The
# name is the first whitespace-delimited token after the branch, cut where an annotation mark
# abuts it; everything after the name is annotation and is never read, whatever introduces it.
function treeline(s,   k, a, w) {
  T_OK = 0; T_LVL = 0; T_NAME = ""
  k = 1
  while (1) {
    if (substr(s, k, NBAR) == BAR)      { T_LVL++; k += NBAR }
    else if (substr(s, k, NGAP) == GAP) { T_LVL++; k += NGAP }
    else break
  }
  if (substr(s, k, NTEE) == TEE)      w = NTEE
  else if (substr(s, k, NELL) == ELL) w = NELL
  else return
  s = substr(s, k + w)
  sub(/[ \t].*$/, "", s)
  a = index(s, ARROW); if (a > 0) s = substr(s, 1, a - 1)
  if (s == "") return
  T_OK = 1; T_NAME = s
}
AWK

# ── i.awk — class I, the number register against the record directory ────────────────
cat > "$WORK/i.awk" <<'AWK'
# ARGV[1] the register TSV "<number>\t<second column>", already extracted from the index by
# fence.awk — the SAME reader classes C, D and G drive. ARGV[2] a newline-separated relative
# path list. -v ADRDIR=<dir> -v FLOOR=<the last number taken before the register existed>
# -v REGFILE=<path of ARGV[1]>
#
# The two inputs are split BY FILENAME, for the reason d.awk records: an empty register is the
# ordinary case in a fixture, and `FNR == NR` would read the whole path list as register rows.
#
# A ROW'S SECOND COLUMN IS ONE OF TWO THINGS. A record FILE NAME — `ADR-<number>-<title>.md` —
# says which record the number was taken for, and must carry the row's own number. Anything
# else is a REASON TOKEN: the number is spent and no record carries it, so a record written
# under it is named by no file and is a finding like any other mismatch. A column that is not a
# whole file name and still LOOKS like one is refused rather than read as a reason, because
# read as a reason it marks the number spent — the opposite of what its author meant, and
# silent until the record lands red. Three marks are taken for a file name written wrongly: a
# path separator, which is the directory-qualified spelling class A of this suite teaches an
# author to write; a closing `.md`; and the record prefix, anywhere in the column and in any
# letter case. A reason token therefore carries none of the three.
#
# ROWS ARE CONSECUTIVE FROM THE FLOOR. The first row is the number after FLOOR and every row is
# the number after the row above it. That is one rule with three jobs: it puts every claim at
# the foot of the fence, where two of them collide; it makes a skipped number a finding on the
# claim that skipped it; and it makes a row deleted from the head of the fence a finding on the
# row left first.
#
# Emits one FINDING per defect, one HELD line per row whose record has not landed, and ALWAYS a
# DENOM carrying the record files walked, the rows read, the records above the floor, the rows
# holding a number no record carries yet, the rows marking a number spent, and the floor.
BEGIN { want = FLOOR + 1 }
FILENAME == REGFILE {
  split($0, r, "\t")
  if (r[1] == "") next
  nrow++
  if (r[1] !~ /^[0-9]+$/) { printf "FINDING I3 %s %s not-a-number\n", r[1], r[2]; next }
  n = r[1] + 0
  if (n in ROW)           { printf "FINDING I1 %s %s %s\n", pad(n), ROW[n], r[2]; next }
  if (n != want)            printf "FINDING I3 %s %s expected-%s\n", pad(n), r[2], pad(want)
  if (r[2] ~ /^ADR-[0-9]+-.+\.md$/) {
    if (numof(r[2]) != n)   printf "FINDING I3 %s %s names-another-number\n", pad(n), r[2]
  } else if (index(r[2], "/") > 0 || r[2] ~ /\.md$/ || tolower(r[2]) ~ /adr-/) {
    printf "FINDING I3 %s %s not-a-record-file-name\n", pad(n), r[2]
  } else SPENT[n] = 1
  ROW[n] = r[2]
  if (n >= want) want = n + 1
  next
}
{ if ($0 != "") FILES[++nf] = $0 }
END {
  # ── The records on disk, by d.awk's recogniser: the basename shape, and the digit run inside
  # it. A record at or below the floor predates the register and is read past.
  for (i = 1; i <= nf; i++) {
    rel = FILES[i]
    if (index(rel, ADRDIR "/") != 1) continue
    b = rel; sub(/^.*\//, "", b)
    if (b !~ /^ADR-[0-9]+-.+\.md$/) continue
    nrec++
    n = numof(b)
    if (n <= FLOOR + 0) continue
    nabove++
    if (!(n in ROW))   { printf "FINDING I2 %s %s unregistered\n", pad(n), b; continue }
    if (ROW[n] != b)   { printf "FINDING I2 %s %s registered-to-%s\n", pad(n), b, ROW[n]; continue }
    LANDED[n] = 1
  }

  # ── What the register holds beyond the records: a row with no record yet, and a row that
  # marks its number spent. Both are reported; neither is a finding.
  for (k in ROW) {
    if (k in SPENT)       { nspent++; continue }
    if (!(k in LANDED))   { nheld++; printf "HELD %s %s\n", pad(k), ROW[k] }
  }

  # I0 is emitted BY THE EXTRACTOR, as D0 is, so it enters the group-Y inventory on the same
  # terms as every other code. An ADR surface carrying no record file is a broken probe or a
  # relocated corpus, and an empty register over it would otherwise read as nothing taken.
  if (nf == 0 || nrec == 0)
    printf "FINDING I0 files=%d records=%d\n", nf + 0, nrec + 0
  printf "DENOM %d %d %d %d %d %d\n", nrec + 0, nrow + 0, nabove + 0, nheld + 0, nspent + 0, FLOOR + 0
}
function numof(b,   k) { k = b; sub(/^ADR-/, "", k); sub(/-.*$/, "", k); return k + 0 }
function pad(n) { return sprintf("%03d", n + 0) }
AWK

# ── j.awk — class J, the enumeration register: each id's members read off its owner and off its
# sites and compared, then every engine file read for a repeat of an id it carries no row for ──
cat > "$WORK/j.awk" <<'AWK'
# ARGV[1] newline-separated relative path list of the tracked markdown.
# -v ROOT=<dir> -v DOC=<declaring document> -v TAG=<register fence tag>
# Run with the shared scope program, whose inscope() is the one statement of which files a
# reading of engine prose passes over; this program holds no path of its own.
# Reads the register fence, then for each id reads the members off the owner and off each site
# and compares the two sets in both directions; then reads every listed file that carries no row
# for an id and is in scope, paragraph by paragraph, for an unregistered repeat of that id.
# Members are code spans, read from the surfaces on every run; this program spells none.
#   FINDING J0 <id> <where> <why>             the instrument is broken for <id>: J1, J2 and J3 are
#                                             withheld for <id> and for no other. <id> is "-" where the
#                                             failure belongs to no id, and then no verdict is reported
#                                             for any enumeration
#   FINDING J1 <id> <site> <member>           the site lacks a member the owner names
#   FINDING J2 <id> <site> <member>           the site names a member the owner does not
#   FINDING J3 <id> <path> <line> <n> <members>
#                                             a file with no row for <id> writes <n> of its members, as
#                                             code spans, in the paragraph that opens at <line>; the
#                                             members it read follow, joined by ", "
#   DENOM <ids> <rows> <owners> <sites> <files> <member-readings-at-owners> <files-read-for-repeats>
#         <paragraphs-read> <files-passed-over> <ids-withheld>
function trim(s) { sub(/^[ \t\r]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
function norm(s) { gsub(/[ \t\r]+/, " ", s); return trim(s) }
function broken(id, where, why) { printf "FINDING J0 %s %s %s\n", id, where, why; if (!(id in BAD)) { BAD[id] = 1; if (id != "-") nbad++ } }
function load(path,   f, line, t) {
  f = ROOT "/" path; NL = 0; NT = ""
  while ((getline line < f) > 0) {
    NL++; LN[NL] = line; t = norm(line)
    if (t != "") NT = (NT == "" ? t : NT " " t)
    EOFF[NL] = length(NT)
  }
  close(f)
}
function occurrences(hay, needle,   c, i, off) {
  c = 0; off = 1
  while ((i = index(substr(hay, off), needle)) > 0) { c++; off += i }
  return c
}
function indent(s,   n) { n = 0; while (substr(s, n + 1, 1) == " ") n++; return n }
function ismarker(s) { return (s ~ /^[0-9]+\.[ \t]/ || s ~ /^[-*+][ \t]/) }
function markerclass(s) { return (s ~ /^[0-9]/) ? "n" : substr(s, 1, 1) }
# kind=list — the code spans inside the bracketed group that opens directly after the anchor
function read_list(id, path, anchor,   p, i, j, ch, op, cl, depth, n) {
  p = index(NT, anchor) + length(anchor)
  while (substr(NT, p, 1) == " ") p++
  op = substr(NT, p, 1)
  if (op == "(") cl = ")"; else if (op == "[") cl = "]"
  else { broken(id, path, "no-bracketed-group-opens-after-the-anchor"); return 0 }
  depth = 1; n = 0; i = p + 1
  while (i <= length(NT) && depth > 0) {
    ch = substr(NT, i, 1)
    if (ch == "`") {
      j = index(substr(NT, i + 1), "`")
      if (j == 0) break
      MEM[++n] = substr(NT, i + 1, j - 1); i = i + j + 1; continue
    }
    if (ch == op) depth++; else if (ch == cl) depth--
    i++
  }
  if (depth > 0) { broken(id, path, "bracketed-group-is-not-closed"); return 0 }
  return n
}
# kind=lead — the first code span in the bold lead-in of each item of the first list that follows
# the anchor BEFORE THE NEXT HEADING. Lines that are not list items are passed over until the list
# opens, so a paragraph may stand between an anchor and its list; a heading may not — a list under
# a later heading is another section's list, and reading it would be a reading of the wrong text.
# A line inside a fenced block is neither a heading nor an item. The list ends at the first line,
# not indented under an item, that is not an item of the same marker type.
function read_lead(id, path, anchor,   e, l, i, t, lvl, mc, started, b, bold, s, k, n, fenced) {
  e = index(NT, anchor) + length(anchor) - 1
  for (l = 1; l <= NL; l++) if (EOFF[l] >= e) break
  n = 0; started = 0; fenced = 0
  for (i = 1; i <= NL; i++) {
    t = LN[i]; sub(/^[ ]+/, "", t)
    if (substr(t, 1, 3) == "```") {
      if (i > l && started && indent(LN[i]) <= lvl) break
      fenced = !fenced; continue
    }
    if (i <= l || fenced) continue
    if (LN[i] ~ /^[ \t\r]*$/) continue
    if (!started) {
      if (t ~ /^#+[ \t]/) { broken(id, path, "no-list-follows-the-anchor-before-the-next-heading"); return 0 }
      if (!ismarker(t)) continue
      started = 1; lvl = indent(LN[i]); mc = markerclass(t)
    } else {
      if (indent(LN[i]) > lvl) continue
      if (!ismarker(t) || markerclass(t) != mc) break
    }
    sub(/^([0-9]+\.|[-*+])[ \t]+/, "", t)
    if (substr(t, 1, 2) != "**") { broken(id, path, "a-list-item-has-no-bold-lead-in"); return 0 }
    s = substr(t, 3); b = index(s, "**")
    if (b == 0) { broken(id, path, "a-bold-lead-in-is-not-closed-on-its-line"); return 0 }
    bold = substr(s, 1, b - 1); k = index(bold, "`")
    if (k == 0) { broken(id, path, "a-bold-lead-in-carries-no-code-span"); return 0 }
    bold = substr(bold, k + 1); k = index(bold, "`")
    if (k == 0) { broken(id, path, "a-code-span-is-not-closed"); return 0 }
    MEM[++n] = substr(bold, 1, k - 1)
  }
  return n
}
function readrow(r,   n, a, m, i) {
  if (!(RPATH[r] in TRACKED)) { broken(RID[r], RPATH[r], "the-path-is-not-a-tracked-markdown-file"); return }
  load(RPATH[r])
  a = norm(RANCH[r]); n = occurrences(NT, a)
  if (a == "" || n != 1) { broken(RID[r], RPATH[r], "the-anchor-is-found-" n "-times-not-once"); return }
  m = (RKIND[r] == "lead") ? read_lead(RID[r], RPATH[r], a) : read_list(RID[r], RPATH[r], a)
  if (RID[r] in BAD) return
  if (m == 0) { broken(RID[r], RPATH[r], "the-reading-yields-no-member"); return }
  RN[r] = m
  for (i = 1; i <= m; i++) HAS[r, MEM[i]] = 1
  for (i = 1; i <= m; i++) RM[r, i] = MEM[i]
  FILESEEN[RPATH[r]] = 1
}
# One paragraph — a run of non-blank lines outside a fenced block — held in PAR, opening at PLN.
# For each id the file carries no row for, count the distinct owner members it writes as code spans.
function endpar(path,   s, a, b, i, id, o, k, c, span, ms) {
  if (PAR == "") return
  NPAR++
  for (span in SPAN) delete SPAN[span]
  s = PAR
  while ((a = index(s, "`")) > 0) {
    s = substr(s, a + 1); b = index(s, "`")
    if (b == 0) break
    SPAN[substr(s, 1, b - 1)] = 1; s = substr(s, b + 1)
  }
  for (i = 1; i <= nid; i++) {
    id = IDS[i]
    if ((id in BAD) || ((id, path) in ROWPATH)) continue
    o = OWNROW[id]; c = 0; ms = ""
    for (k = 1; k <= RN[o]; k++) if ((RM[o, k] in SPAN) && !((id, RM[o, k]) in CNTD)) { c++; CNTD[id, RM[o, k]] = 1; ms = ms (ms == "" ? "" : ", ") RM[o, k] }
    for (k = 1; k <= RN[o]; k++) delete CNTD[id, RM[o, k]]
    if (c >= 2) printf "FINDING J3 %s %s %d %d %s\n", id, path, PLN, c, ms
  }
  PAR = ""
}
function scanfile(path,   f, line, t, n, infence) {
  f = ROOT "/" path; n = 0; infence = 0; PAR = ""
  while ((getline line < f) > 0) {
    n++; t = norm(line)
    if (substr(t, 1, 3) == "```") { endpar(path); infence = !infence; continue }
    if (infence) continue
    if (t == "") { endpar(path); continue }
    if (PAR == "") PLN = n
    PAR = (PAR == "" ? t : PAR " " t)
  }
  close(f); endpar(path)
}
{ if ($0 != "") { TRACKED[$0] = 1; ORDER[++NTRK] = $0 } }
END {
  f = ROOT "/" DOC; infence = 0; nrow = 0; seenfence = 0; nbad = 0
  while ((getline line < f) > 0) {
    if (line == "```" TAG) { infence = 1; seenfence = 1; continue }
    if (infence && line == "```") { infence = 0; continue }
    if (!infence) continue
    t = trim(line)
    if (t == "" || substr(t, 1, 1) == "#") continue
    # The fields are cleared before each row is split, so a line that fails before its first field
    # is read is charged to no id — it is not the row above it.
    rest = line; ok = 1
    for (k = 1; k <= 4; k++) FLD[k] = ""
    for (k = 1; k <= 4; k++) {
      p = index(rest, "|")
      if (p == 0) { ok = 0; break }
      FLD[k] = trim(substr(rest, 1, p - 1)); rest = substr(rest, p + 1)
    }
    if (!ok || FLD[1] == "" || trim(rest) == "") {
      if (FLD[1] != "" && !(FLD[1] in IDSEEN)) { IDSEEN[FLD[1]] = 1; IDS[++nid] = FLD[1] }
      broken((FLD[1] == "" ? "-" : FLD[1]), DOC, "a-row-does-not-carry-its-five-fields"); continue
    }
    nrow++; RID[nrow] = FLD[1]; RROLE[nrow] = FLD[2]; RPATH[nrow] = FLD[3]; RKIND[nrow] = FLD[4]; RANCH[nrow] = trim(rest)
    ROWPATH[FLD[1], FLD[3]] = 1
    if (!(FLD[1] in IDSEEN)) { IDSEEN[FLD[1]] = 1; IDS[++nid] = FLD[1] }
    if (FLD[2] == "owner") { NOWN[FLD[1]]++; OWNROW[FLD[1]] = nrow; nown++ }
    else if (FLD[2] == "site") { NSITE[FLD[1]]++; nsite++ }
    else broken(FLD[1], DOC, "a-row-names-a-role-that-is-neither-owner-nor-site")
    if (FLD[4] != "lead" && FLD[4] != "list") broken(FLD[1], DOC, "a-row-names-a-kind-that-is-neither-lead-nor-list")
  }
  close(f)
  if (!seenfence || nrow == 0) broken("-", DOC, "the-register-fence-is-absent-or-holds-no-row")
  for (i = 1; i <= nid; i++) {
    id = IDS[i]
    if (NOWN[id] != 1) broken(id, DOC, "the-id-has-" (NOWN[id] + 0) "-owner-rows-not-one")
    if (NSITE[id] + 0 == 0) broken(id, DOC, "the-id-has-no-site-row")
  }
  # A site row whose path, kind and anchor are its owner row's reads the owner a second time and
  # compares it with itself, so it is no site: the id it registers is broken, as one with no site is.
  for (r = 1; r <= nrow; r++) {
    id = RID[r]
    if (RROLE[r] != "site" || NOWN[id] != 1) continue
    o = OWNROW[id]
    if (RPATH[r] == RPATH[o] && RKIND[r] == RKIND[o] && norm(RANCH[r]) == norm(RANCH[o])) broken(id, DOC, "a-site-row-copies-its-owner-row")
  }
  for (r = 1; r <= nrow; r++) if (!(RID[r] in BAD)) readrow(r)
  nmem = 0
  for (i = 1; i <= nid; i++) {
    id = IDS[i]
    if (id in BAD) continue
    o = OWNROW[id]; nmem += RN[o]
    for (r = 1; r <= nrow; r++) {
      if (RID[r] != id || RROLE[r] != "site") continue
      for (k = 1; k <= RN[o]; k++) if (!((r, RM[o, k]) in HAS)) printf "FINDING J1 %s %s %s\n", id, RPATH[r], RM[o, k]
      for (k = 1; k <= RN[r]; k++) if (!((o, RM[r, k]) in HAS)) printf "FINDING J2 %s %s %s\n", id, RPATH[r], RM[r, k]
    }
  }
  nscan = 0; npast = 0; NPAR = 0
  if (!("-" in BAD)) for (j = 1; j <= NTRK; j++) {
    p = ORDER[j]
    if (!inscope(p)) { npast++; continue }
    nscan++; scanfile(p)
  }
  nfile = 0; for (p in FILESEEN) nfile++
  printf "DENOM %d %d %d %d %d %d %d %d %d %d\n", nid, nrow, nown, nsite, nfile, nmem, nscan, NPAR, npast, nbad
}
AWK

# ── load-class.awk — the classification rule of reference/load-class-model.md § 4, and § 5's instrument step ──
cat > "$WORK/load-class.awk" <<'AWK'
# THREE INPUTS, split BY FILENAME for the reason d.awk records — an empty one is an ordinary case in a
# fixture, and `FNR == NR` would read the next file as the first:
#   PFILE  the load-class-parameters rows as "<class.parameter>\t<value>", extracted by fence.awk
#   AFILE  every tracked path of the graded tree, one to a line; the directories are derived from it
#   MFILE  "<bytes>\t<path>" for every tracked markdown file; each text is read from ROOT in END
# -v ROOT=<dir> -v PDOC=<1 when the declaration is readable> -v STRIP=<a path, or empty>
# -v STRIPTAG=<a fence tag>. With STRIP set, that file's text is read with the fence tagged STRIPTAG
# taken out, its opening and closing lines included: the second pass the size group runs to find a
# file that nothing but its own row classifies.
#
# WRITTEN FROM THE RULE'S TEXT, term by term and clause by clause, and held to the per-file
# classification recorded at the declaration's own commit by arm CTL-SIZE-RETRO. Each term is read as:
#   path token   each maximal run of [A-Za-z0-9_./-] that does not open with a slash, cut at its first
#                empty segment, one trailing full stop dropped; the character after the cut is kept
#                for the wildcard rule. The text after each ${CLAUDE_SKILL_DIR}/ and each
#                <engine-root>/ is read the same way, as a skill-directory and an engine-root token
#   resolves     . and .. normalised, and a result above the root is nothing. A plain token against
#                the root when a tracked file or a derived directory stands there, and otherwise
#                against the holder's directory; an engine-root token against the root alone; a
#                skill-directory token against the directory of each skill surface the holder is
#                bundled with, a skill surface being bundled with itself. A token ending in a slash
#                is a directory, any other a file
#   cites        a file token anywhere, fenced lines included, resolving to a tracked markdown file
#                other than the holder
#   names        cites, and a directory token on a prose line whose next character is not *, ? or [,
#                naming every tracked markdown file directly in that directory but the holder
#   fenced       a line whose first non-blank characters are three backticks toggles the mask, and is
#                itself fenced; prose is every other line outside a fence
#   frontmatter  a first line that is exactly ---, to the next line opening ---. A key is a run of
#                letters, digits, underscore and hyphen, then optional blanks and a colon, and its
#                value is trimmed. A skill surface carries name and description; its flag is set when
#                disable-model-invocation reads exactly true
#   bundled      from each skill surface, skill-directory file tokens followed through the surface and
#                every file already bundled with it, adding each tracked markdown file reached that is
#                not itself a skill surface, until nothing is added
#   pinned       a line inside a fence opening on exactly three backticks and frozen-witness-digest and
#                closing on exactly three backticks, carrying a run of forty hexadecimal digits bounded
#                by non-hex characters, one of whose file tokens resolves to the file
#   release      at least one unfenced line opening "## ", and every such line opening "## [" with a
#   entries      version of three dot-separated numbers and then "]", or "## [Unreleased]"
# The clauses are § 4's, in its order, the first that holds deciding: listed; first-read — named on
# a line of a skill surface whose first non-blank text is Contract:; typed; dispatched — named in the
# Prompt File cell of a table that a file of the three classes above carries, or that a file one of
# them names carries — one hop, and never a chain — read as a prose line,
# from the row after the header naming that column through each consecutive row that is not a
# separator; on-demand — named by an instruction surface, a file of the four classes above or one
# bundled with a skill surface; fixture — an artifact key, or pinned; release-log; browsed — a
# reserved basename, or cited by another tracked markdown file. The instrument is none for a file
# that is pinned or carries release entries, whatever its class, and its class's otherwise. A row is
# owed when the instrument is row or constant and the size is at or above the class floor.
#
# NO VALUE OF THE DECLARATION IS WRITTEN HERE. Each class's four parameters are required, each in its
# grammar — instrument row, constant or none; floor a whole number; headroom a whole number then a
# percent sign; band the word headroom; and any of the last three a hyphen where the instrument is
# none. A key that is missing, written twice or outside its grammar is K0, naming the key. The class
# names are the rule's own terms and are written here; nothing else of the declaration is.
#
# Emits one CLASS line per tracked markdown file, in input order:
#   CLASS <class> <instrument> <owed> <bytes> <floor> <headroom-percent> <path>
# where <owed> is row or -, and <floor> and <headroom-percent> are - unless the class's instrument
# applies; one TALLY line per class in § 3's order, then the unclassified; and
#   FINDING K4 <bytes> <path>          a tracked markdown file no clause reaches
#   FINDING K5 <class> <instrument>    a class whose instrument is row or constant, holding no file
# On a surface that is not a measurement it emits EXACTLY ONE K0 naming the first cause it met, and
# nothing else but the DENOM, so no class is ever printed over a reading that did not happen:
#   FINDING K0 <cause>
# ALWAYS one DENOM CLASS <files> <parameter rows> <unclassified> <owing a row> <measured: 1 or 0>.
BEGIN {
  NC = split("listed first-read typed dispatched on-demand fixture release-log browsed", CL, " ")
  split("instrument floor headroom band", PA, " ")
  split("README.md CONTRIBUTING.md SECURITY.md PULL_REQUEST_TEMPLATE.md", RV, " ")
  for (k in RV) RESERVED[RV[k]] = 1
  SKM = "${CLAUDE_SKILL_DIR}/"; ERM = "<engine-root>/"
}
FILENAME == PFILE {
  split($0, f, "\t")
  if (f[1] == "") next
  npar++
  if (f[1] in P) TWICE[f[1]] = 1
  P[f[1]] = f[2]
  next
}
FILENAME == AFILE {
  if ($0 == "") next
  FILES[$0] = 1
  d = $0
  while (sub("/[^/]*$", "", d)) DIRS[d] = 1
  next
}
FILENAME == MFILE {
  split($0, f, "\t")
  if (f[2] == "") next
  nmd++; MP[nmd] = f[2]; MB[f[2]] = f[1] + 0; MD[f[2]] = nmd
  d = f[2]; if (!sub("/[^/]*$", "", d)) d = ""
  DN[d]++; DM[d, DN[d]] = f[2]
  next
}
END {
  cause = ""
  if (nmd + 0 == 0)          cause = "no-tracked-markdown-read"
  else if (PDOC + 0 != 1)    cause = "parameter-document-absent"
  else if (npar + 0 == 0)    cause = "parameter-fence-rowless"
  else for (c = 1; c <= NC && cause == ""; c++) cause = badclass(CL[c])
  if (cause != "") {
    printf "FINDING K0 %s\n", cause
    printf "DENOM CLASS %d %d 0 0 0\n", nmd + 0, npar + 0
    exit
  }

  for (i = 1; i <= nmd; i++) readfile(MP[i])

  # The skill surfaces, then each one's bundle.
  for (i = 1; i <= nmd; i++) {
    H = MP[i]
    if (!(((H, "name") in FM) && ((H, "description") in FM))) continue
    SK[H] = 1; SKL[++nsk] = H
    FLAG[H] = (((H, "disable-model-invocation") in FM) && FM[H, "disable-model-invocation"] == "true")
  }
  for (s = 1; s <= nsk; s++) {
    S = SKL[s]; SD = dirof(S)
    nq = 1; Q[1] = S
    for (qi = 1; qi <= nq; qi++) {
      F = Q[qi]
      for (k = 1; k <= SHN[F] + 0; k++) {
        n = SHI[F, k]
        if (SR[n] == "P" || SR[n] == "D" || substr(ST[n], length(ST[n]), 1) == "/") continue
        r = norm(SD == "" ? ST[n] : SD "/" ST[n])
        if (r == "" || !(r in MD) || (r in SK) || ((r, S) in BUND)) continue
        BUND[r, S] = 1; BUNDLED[r] = 1; Q[++nq] = r
      }
    }
  }
  # A skill-directory token resolves against the directory of each surface its holder is bundled
  # with, so it is resolved here, once the bundles are known.
  for (n = 1; n <= ns; n++) {
    H = SH[n]
    for (s = 1; s <= nsk; s++) {
      S = SKL[s]
      if (S != H && !((H, S) in BUND)) continue
      SD = dirof(S)
      r = norm(SD == "" ? ST[n] : SD "/" ST[n])
      if (r != "") note(H, r, substr(ST[n], length(ST[n]), 1) == "/", SP[n], SX[n], SR[n])
    }
  }
  for (i = 1; i <= nmd; i++) { H = MP[i]; for (k = 1; k <= KN[H, "f"] + 0; k++) CITED[KL[H, "f", k]] = 1 }

  # The clauses, in order. A clause only ever classes a file no earlier clause has.
  for (i = 1; i <= nmd; i++) { H = MP[i]; if ((H in SK) && !FLAG[H]) CLS[H] = "listed" }
  for (s = 1; s <= nsk; s++) mark(SKL[s], "C", "first-read")
  for (i = 1; i <= nmd; i++) { H = MP[i]; if (!(H in CLS) && (H in SK) && FLAG[H]) CLS[H] = "typed" }
  for (i = 1; i <= nmd; i++) {
    H = MP[i]; c = (H in CLS) ? CLS[H] : ""
    if (c == "listed" || c == "first-read" || c == "typed") mark(H, "P", "dispatched")
  }
  # Clause 4's one hop: a roster also counts in a file one of those three classes names — a file it
  # cites, or a file directly in a directory it names in prose — and in no file named only from there.
  for (i = 1; i <= nmd; i++) {
    H = MP[i]; c = (H in CLS) ? CLS[H] : ""
    if (c != "listed" && c != "first-read" && c != "typed") continue
    for (k = 1; k <= KN[H, "f"] + 0; k++) HOP[KL[H, "f", k]] = 1
    for (k = 1; k <= KN[H, "d"] + 0; k++) {
      r = KL[H, "d", k]
      for (j = 1; j <= DN[r] + 0; j++) if (DM[r, j] != H) HOP[DM[r, j]] = 1
    }
  }
  for (i = 1; i <= nmd; i++) if (MP[i] in HOP) mark(MP[i], "P", "dispatched")
  for (i = 1; i <= nmd; i++) {
    H = MP[i]; c = (H in CLS) ? CLS[H] : ""
    if (c == "listed" || c == "first-read" || c == "typed" || c == "dispatched" || (H in BUNDLED)) ISURF[H] = 1
  }
  for (i = 1; i <= nmd; i++) { H = MP[i]; if (H in ISURF) mark(H, "", "on-demand") }
  for (i = 1; i <= nmd; i++) {
    H = MP[i]
    if (H in CLS) continue
    b = H; sub(/^.*\//, "", b)
    if (((H, "artifact") in FM) || (H in PIN))  CLS[H] = "fixture"
    else if (H in RELENT)                        CLS[H] = "release-log"
    else if ((b in RESERVED) || (H in CITED))    CLS[H] = "browsed"
  }

  for (i = 1; i <= nmd; i++) {
    H = MP[i]
    if (!(H in CLS)) {
      nun++
      printf "CLASS unclassified - - %d - - %s\n", MB[H], H
      printf "FINDING K4 %d %s\n", MB[H], H
      continue
    }
    c = CLS[H]; NIN[c]++
    ins = ((H in PIN) || (H in RELENT)) ? "none" : P[c ".instrument"]
    fl = "-"; pc = "-"; ow = "-"
    if (ins == "row" || ins == "constant") {
      fl = P[c ".floor"]; pc = P[c ".headroom"]; sub(/%$/, "", pc)
      if (MB[H] >= fl + 0) { ow = "row"; nowed++ }
    }
    printf "CLASS %s %s %s %d %s %s %s\n", c, ins, ow, MB[H], fl, pc, H
  }
  for (c = 1; c <= NC; c++) {
    printf "TALLY %s %d\n", CL[c], NIN[CL[c]] + 0
    ins = P[CL[c] ".instrument"]
    if ((ins == "row" || ins == "constant") && NIN[CL[c]] + 0 == 0) printf "FINDING K5 %s %s\n", CL[c], ins
  }
  printf "TALLY unclassified %d\n", nun + 0
  printf "DENOM CLASS %d %d %d %d 1\n", nmd, npar, nun + 0, nowed + 0
}
# badclass — the first parameter of one class that is missing, written twice or outside its
# grammar, as a K0 cause; empty when all four read.
function badclass(c,   q, k, v, ins, ok) {
  if (!((c ".instrument") in P)) return "parameter-unreadable:" c ".instrument"
  ins = P[c ".instrument"]
  for (q = 1; q <= 4; q++) {
    k = c "." PA[q]
    if (!(k in P) || (k in TWICE)) return "parameter-unreadable:" k
    v = P[k]
    if (q == 1)        ok = (v == "row" || v == "constant" || v == "none")
    else if (v == "-") ok = (ins == "none")
    else if (q == 2)   ok = (v ~ /^[0-9]+$/)
    else if (q == 3)   ok = (v ~ /^[0-9]+%$/)
    else               ok = (v == "headroom")
    if (!ok) return "parameter-unreadable:" k
  }
  return ""
}
# readfile — one tracked markdown file, line by line: its frontmatter, its fence mask, its pin lines,
# its second-level headings, its Contract: lines and its Prompt File cells, and every path token in it.
function readfile(H,   HD, fn, line, ln, fz, t, infm, pin, strip, col, n, cells, q, c, prose, ispin, k, v, nh, okh) {
  HD = dirof(H); fn = ROOT "/" H
  ln = 0; fz = 0; infm = 0; pin = 0; strip = 0; col = 0; nh = 0; okh = 1
  while ((getline line < fn) > 0) {
    if (STRIP != "" && H == STRIP) {
      if (!strip && line == "```" STRIPTAG) { strip = 1; continue }
      if (strip) { if (line == "```") strip = 0; continue }
    }
    ln++
    if (ln == 1) infm = (line == "---")
    else if (infm) {
      if (substr(line, 1, 3) == "---") infm = 0
      else if (match(line, /^[A-Za-z0-9_-]+[ \t]*:/)) {
        k = substr(line, 1, RLENGTH - 1); sub(/[ \t]+$/, "", k)
        v = substr(line, RLENGTH + 1); sub(/^[ \t]+/, "", v); sub(/[ \t]+$/, "", v)
        if (!((H, k) in FM)) FM[H, k] = v
      }
    }
    t = line; sub(/^[ \t]+/, "", t)
    if (substr(t, 1, 3) == "```") { fz = !fz; prose = 0 } else prose = !fz
    ispin = 0
    if (!pin) { if (line == "```frozen-witness-digest") pin = 1 }
    else if (line == "```") pin = 0
    else ispin = hex40(line)
    if (prose && substr(line, 1, 3) == "## ") {
      nh++
      if (line !~ /^## \[[0-9]+\.[0-9]+\.[0-9]+\]/ && line !~ /^## \[Unreleased\]/) okh = 0
    }
    scan(line, prose, (substr(t, 1, 9) == "Contract:") ? "C" : "", H, HD)
    if (ispin) scan(line, 0, "D", H, HD)
    if (!(prose && substr(t, 1, 1) == "|")) { col = 0; continue }
    n = split(line, cells, "|")
    if (col == 0) {
      for (q = 1; q <= n; q++) {
        c = cells[q]; sub(/^[ \t]+/, "", c); sub(/[ \t]+$/, "", c)
        if (c == "Prompt File") { col = q; break }
      }
    } else if (col <= n && cells[col] !~ /^[ \t]*:?-+:?[ \t]*$/) scan(cells[col], 1, "P", H, HD)
  }
  close(fn)
  if (nh > 0 && okh) RELENT[H] = 1
}
# scan — every path token of one line or cell. The role says what else the line is: C a Contract:
# line, P a Prompt File cell, D a pin line, and empty an ordinary line.
function scan(s, prose, role, H, HD,   rest, run, after, j, m, mk) {
  rest = s
  while (match(rest, /[A-Za-z0-9_.\/-]+/)) {
    run = substr(rest, RSTART, RLENGTH); after = substr(rest, RSTART + RLENGTH, 1)
    rest = substr(rest, RSTART + RLENGTH)
    if (substr(run, 1, 1) != "/" && tokof(run, after)) take("p", TK, TN, prose, role, H, HD)
  }
  for (m = 1; m <= 2; m++) {
    mk = (m == 1) ? SKM : ERM
    rest = s
    while ((j = index(rest, mk)) > 0) {
      rest = substr(rest, j + length(mk))
      if (!match(rest, /^[A-Za-z0-9_.\/-]+/)) continue
      run = substr(rest, 1, RLENGTH); after = substr(rest, RLENGTH + 1, 1)
      if (substr(run, 1, 1) != "/" && tokof(run, after)) take((m == 1) ? "s" : "e", TK, TN, prose, role, H, HD)
    }
  }
}
# tokof — the token a run carries: cut at its first empty segment, one trailing full stop dropped.
# Sets TK and TN, the character after the cut; false when nothing is left.
function tokof(run, after,   k) {
  k = index(run, "//")
  if (k > 0) { TK = substr(run, 1, k); TN = "/" } else { TK = run; TN = after }
  if (substr(TK, length(TK), 1) == ".") TK = substr(TK, 1, length(TK) - 1)
  return (TK != "")
}
# take — resolve a plain or engine-root token now; keep a skill-directory token until the bundles
# are known.
function take(kind, tok, nxt, prose, role, H, HD,   r) {
  if (kind == "s") {
    ns++; SH[ns] = H; ST[ns] = tok; SX[ns] = nxt; SP[ns] = prose; SR[ns] = role
    SHN[H]++; SHI[H, SHN[H]] = ns
    return
  }
  r = norm(tok)
  if (kind == "p" && !(r != "" && ((r in FILES) || (r in DIRS))) && HD != "") r = norm(HD "/" tok)
  if (r != "") note(H, r, substr(tok, length(tok), 1) == "/", prose, nxt, role)
}
# note — what one resolved token says. A file token names a tracked markdown file other than its
# holder; a directory token names, on a prose line and with no wildcard after it, the directory.
function note(H, r, isdir, prose, nxt, role,   kind) {
  if (role == "D") { if (!isdir && (r in MD)) PIN[r] = 1; return }
  if (!isdir) { if (!(r in MD) || r == H) return; kind = "f" }
  else { if (!prose || nxt == "*" || nxt == "?" || nxt == "[") return; kind = "d" }
  if (role != "P") keep(H, kind, r)
  if (role != "")  keep(H, role kind, r)
}
function keep(H, k, r) {
  if ((H, k, r) in KEPT) return
  KEPT[H, k, r] = 1; KN[H, k]++; KL[H, k, KN[H, k]] = r
}
# mark — give every file a holder names, through the records of one role, a class, where no earlier
# clause has given it one. A named directory names each tracked markdown file directly in it.
function mark(H, role, cls,   k, r, j) {
  for (k = 1; k <= KN[H, role "f"] + 0; k++) { r = KL[H, role "f", k]; if (!(r in CLS)) CLS[r] = cls }
  for (k = 1; k <= KN[H, role "d"] + 0; k++) {
    r = KL[H, role "d", k]
    for (j = 1; j <= DN[r] + 0; j++) if (DM[r, j] != H && !(DM[r, j] in CLS)) CLS[DM[r, j]] = cls
  }
}
function hex40(s) {
  while (match(s, /[0-9A-Fa-f]+/)) { if (RLENGTH == 40) return 1; s = substr(s, RSTART + RLENGTH) }
  return 0
}
function dirof(p) { if (!sub("/[^/]*$", "", p)) p = ""; return p }
function norm(p,   n, a, i, k, out, st) {
  n = split(p, a, "/"); k = 0
  for (i = 1; i <= n; i++) {
    if (a[i] == "" || a[i] == ".") continue
    if (a[i] == "..") { if (k == 0) return ""; k--; continue }
    st[++k] = a[i]
  }
  out = ""
  for (i = 1; i <= k; i++) out = out (i > 1 ? "/" : "") st[i]
  return out
}
AWK

# ── size.awk — the size-ceiling fence held against the classification ────────────────
cat > "$WORK/size.awk" <<'AWK'
# THREE INPUTS, split BY FILENAME: CFILE, load-class.awk's output over the graded tree; C2FILE, its
# output over the same tree with the size-ceiling fence's own lines taken out of the document that
# carries it; RFILE, that fence's rows as "<ceiling>\t<path>", extracted by fence.awk — the SAME
# reader every declaring fence in this suite goes through. -v DOCREAD=<1 when the document that
# carries the fence is readable> -v FRCEIL=<CH_FIRST_READ_CEILING, the first-verb read's constant>.
#
# A row is held against the classification, and it is the classification's word, not the row's,
# that says whether a file owes one. A row the fence cannot hold its file to still stands for that
# file, so its one defect is reported once and not again as a missing row. A file that is classified
# when the fence is read and unclassified when the fence's lines are taken out is classified by
# nothing but its own row: § 4 counts a path anywhere, fenced lines included, so every row cites the
# file it names, and a row added for a file nothing else names would otherwise turn an unclassified
# file green. A row for a file that owes none is REPORTED as UNOWED and never failed. NOTHING HERE
# COMPARES A SIZE WITH A LOWER BOUND. A file the classification puts in the class first-read is held
# by the constant as well — found by its class, never by its name — and its row is held EQUAL to
# the constant, so a row that differs from it in either direction fails.
#
# Emits, after load-class.awk's own findings, tallies and DENOM, which it passes through:
#   FINDING K1 <bytes> <ceiling> <path>        a file over its row
#   FINDING K2 <class> <bytes> <floor> <path>  a file that owes a row and has none
#   FINDING K3 <reason> <ceiling> <path>       absent-path · not-a-whole-number · repeated-path
#   FINDING K6 <bytes> <constant> <path>       a first-read file over the constant
#   FINDING K7 <ceiling> <constant> <path>     a first-read file's row that differs from the constant
#   FINDING K8 <bytes> <path>                  a file classified only by its own row
#   UNOWED <reason> <ceiling> <path>           below-floor · instrument-none · unclassified
# On a surface that is not a measurement — the document absent, a fence with no row, or a constant
# that is not a whole number — it emits EXACTLY ONE K0 and withholds every other finding,
# load-class.awk's included:
#   FINDING K0 <cause>
# ALWAYS one DENOM SIZE <rows> <owing a row> <owing a row and holding one> <unowed rows> <first-read
# files>.
FILENAME == CFILE {
  if ($1 == "CLASS") {
    p = $0; for (k = 1; k <= 7; k++) sub(/^[^ ]+ /, "", p)
    nf++; CP[nf] = p; C[p] = $2; I[p] = $3; O[p] = $4; B[p] = $5 + 0; FL[p] = $6
  } else BUF[++nb] = $0
  next
}
FILENAME == C2FILE {
  if ($1 == "CLASS") { p = $0; for (k = 1; k <= 7; k++) sub(/^[^ ]+ /, "", p); C2[p] = $2 }
  next
}
FILENAME == RFILE { split($0, f, "\t"); if (f[2] == "") next; nr++; RC[nr] = f[1]; RP[nr] = f[2]; next }
END {
  cause = ""
  if (DOCREAD + 0 != 1)               cause = "size-fence-document-absent"
  else if (nr + 0 == 0)               cause = "size-fence-rowless"
  else if (FRCEIL !~ /^[0-9]+$/)      cause = "constant-not-a-whole-number:" FRCEIL
  if (cause != "") {
    printf "FINDING K0 %s\n", cause
    for (k = 1; k <= nb; k++) if (BUF[k] !~ /^FINDING /) print BUF[k]
    printf "DENOM SIZE %d 0 0 0 0\n", nr + 0
    exit
  }
  for (k = 1; k <= nb; k++) print BUF[k]
  for (k = 1; k <= nr; k++) {
    p = RP[k]; c = RC[k]
    if (p in HAS)           { printf "FINDING K3 repeated-path %s %s\n", c, p; continue }
    HAS[p] = 1
    if (!(p in C))          { printf "FINDING K3 absent-path %s %s\n", c, p; continue }
    if (c !~ /^[0-9]+$/)    { printf "FINDING K3 not-a-whole-number %s %s\n", c, p; continue }
    if (B[p] > c + 0)       printf "FINDING K1 %d %s %s\n", B[p], c, p
    if (C[p] == "first-read" && c + 0 != FRCEIL + 0) printf "FINDING K7 %s %s %s\n", c, FRCEIL, p
    if (O[p] != "row") {
      nun++
      printf "UNOWED %s %s %s\n", (C[p] == "unclassified") ? "unclassified" : ((I[p] == "none") ? "instrument-none" : "below-floor"), c, p
    }
  }
  for (k = 1; k <= nf; k++) {
    p = CP[k]
    if (O[p] == "row") {
      nowed++
      if (p in HAS) nheld++
      else printf "FINDING K2 %s %d %s %s\n", C[p], B[p], FL[p], p
    }
    if (C[p] == "first-read") { nfr++; if (B[p] > FRCEIL + 0) printf "FINDING K6 %d %s %s\n", B[p], FRCEIL, p }
    if (C[p] != "unclassified" && (p in C2) && C2[p] == "unclassified") printf "FINDING K8 %d %s\n", B[p], p
  }
  printf "DENOM SIZE %d %d %d %d %d\n", nr, nowed + 0, nheld + 0, nun + 0, nfr + 0
}
AWK

# ── growth.awk — the growth summary: the size-ceiling rows at HEAD against the previous release's ──
cat > "$WORK/growth.awk" <<'AWK'
# FOUR INPUTS, split BY FILENAME: CFILE, load-class.awk's output over the tree at HEAD; RFILE, the
# size-ceiling rows at HEAD; BFILE, the rows the base's tree carried; SFILE, "<bytes>\t<path>" for
# every blob of the base. -v HEADSHA -v BASE=<the base tag, empty when none was found> -v BASESHA
# -v BREAD=<1 when the base was read> -v BFENCE=<1 when the base's tree carries the fence>.
#
# THREE BASE STATES, and the header names which. A base whose tree carries the fence is compared
# against. A base whose tree carries none is the seeding case, where every row is new. No base — no
# release tag reachable from HEAD, or a base that could not be read — is NOT-EVALUATED, and it is
# never the seeding case: in that state no row is compared, and only what HEAD alone decides is
# printed, the files that owe a row and have none and the rows for files that owe none.
#
# Prints table lines only, never a finding: a header, a column header, one line per path and a
# summary. A state is new, raised, lowered, kept, dropped, owed or unowed; grew and moved are the
# differences from the base; re-pin is the file's size plus its class headroom, rounded up to a whole
# byte, where the file owes a row; and a cell with no value is -. Every path is relative to the
# repository root, and nothing here prints the root itself.
FILENAME == CFILE {
  if ($1 == "CLASS") {
    p = $0; for (k = 1; k <= 7; k++) sub(/^[^ ]+ /, "", p)
    np++; PP[np] = p; INC[p] = 1; C[p] = $2; I[p] = $3; O[p] = $4; B[p] = $5; PC[p] = $7
  } else if ($1 == "DENOM" && $2 == "CLASS") { seen = 1; meas = $7 + 0 }
  next
}
FILENAME == RFILE { split($0, f, "\t"); if (f[2] != "" && !(f[2] in R)) { R[f[2]] = f[1]; RL[++nrh] = f[2] }; next }
FILENAME == BFILE { split($0, f, "\t"); if (f[2] != "" && !(f[2] in BR)) { BR[f[2]] = f[1]; BL[++nrb] = f[2] }; next }
FILENAME == SFILE { split($0, f, "\t"); if (f[2] != "") BS[f[2]] = f[1]; next }
END {
  if (BASE == "" || BREAD + 0 != 1) st = "c"
  else if (BFENCE + 0 == 1)         st = "a"
  else                              st = "b"
  if (!seen || !meas) {
    printf "# growth — size-ceiling rows at HEAD %s: NOT-EVALUATED — the classification is not a measurement on this tree; run the suite for its cause\n", HEADSHA
    exit
  }
  if (st == "a")      printf "# growth — size-ceiling rows at HEAD %s against %s (%s)\n", HEADSHA, BASE, BASESHA
  else if (st == "b") printf "# growth — size-ceiling rows at HEAD %s against %s (%s), which carries no size fence: every row is new\n", HEADSHA, BASE, BASESHA
  else                printf "# growth — size-ceiling rows at HEAD %s: NOT-EVALUATED — no release tag reachable from HEAD; fetch tags%s\n", HEADSHA, (BASE == "" ? "" : " (a base, " BASE ", was found and could not be read)")
  printf "# %-8s %-8s %-8s %-8s %-8s %-8s %-8s %-8s %s\n", "state", "size", "at-base", "grew", "ceiling", "at-base", "moved", "re-pin", "path"
  for (k = 1; k <= np; k++) line(PP[k])
  for (k = 1; k <= nrh; k++) if (!(RL[k] in INC)) line(RL[k])
  for (k = 1; k <= nrb; k++) if (!(BL[k] in INC) && !(BL[k] in R)) line(BL[k])
  if (st == "c")
    printf "# rows at HEAD %d, at the base NOT-EVALUATED; owed without a row %d; unowed rows %d\n", nrh + 0, N["owed"] + 0, N["unowed"] + 0
  else
    printf "# rows at HEAD %d, at the base %d — new %d, raised %d, lowered %d, kept %d, dropped %d; owed without a row %d; unowed rows %d\n", nrh + 0, (st == "a") ? nrb + 0 : 0, N["new"] + 0, N["raised"] + 0, N["lowered"] + 0, N["kept"] + 0, N["dropped"] + 0, N["owed"] + 0, N["unowed"] + 0
}
function line(p,   s, sz, bsz, grew, ce, bce, mv, rp, why) {
  sz   = (p in INC) ? B[p] : "-"
  bsz  = (st != "c" && (p in BS)) ? BS[p] : "-"
  grew = (sz != "-" && bsz != "-") ? sz - bsz : "-"
  ce   = (p in R) ? R[p] : "-"
  bce  = (st == "a" && (p in BR)) ? BR[p] : "-"
  mv   = (ce ~ /^[0-9]+$/ && bce ~ /^[0-9]+$/) ? ce - bce : "-"
  rp   = ((p in INC) && O[p] == "row") ? B[p] + int((B[p] * PC[p] + 99) / 100) : "-"
  why  = ""
  if (p in R) {
    if ((p in INC) && O[p] != "row") {
      s = "unowed"
      why = (C[p] == "unclassified") ? "unclassified" : ((I[p] == "none") ? "instrument-none" : "below-floor")
    }
    else if (st == "c")             return
    else if (bce == "-")            s = "new"
    else if (ce + 0 > bce + 0)      s = "raised"
    else if (ce + 0 < bce + 0)      s = "lowered"
    else                            s = "kept"
  }
  else if ((p in INC) && O[p] == "row") s = "owed"
  else if (st == "a" && (p in BR))      s = "dropped"
  else                                  return
  N[s]++
  printf "%-10s %-8s %-8s %-8s %-8s %-8s %-8s %-8s %s%s\n", s, sz, bsz, grew, ce, bce, mv, rp, p, (why == "" ? "" : " (" why ")")
}
AWK

# ── size-retro.tsv — the classification arm CTL-SIZE-RETRO replays, vendored and never regenerated ──
# Data, not markdown: a markdown copy would enter the population it grades. It is written into $WORK
# from this file on every run, as every program above is, so this suite still sources nothing.
cat > "$WORK/size-retro.tsv" <<'TSV'
# The per-file classification that #1172's Stage 6 recorded at its first commit, vendored and
# never regenerated: issue #1678, comment 5965780012 (created 2026-10-03T05:03:18Z; its
# updated_at is the same instant, so it was never edited), the <details> block "The run at C1",
# for commit cb33116bbb5fee4be88fe73708ebcadfe94ec708. Four columns, that comment's own: class,
# instrument, row owed, path. The same record gives the three planted arms CTL-SIZE-RETRO
# replays: an orphan reads 154 files and 2 unclassified, the orphan cited from CONTRIBUTING.md
# reads browsed, and the orphan's body at reference/README.md reads browsed.
browsed       row      -     .github/PULL_REQUEST_TEMPLATE.md
release-log   none     -     CHANGELOG.md
first-read    constant row   CLAUDE.md
browsed       row      -     CONTRIBUTING.md
on-demand     row      -     README.md
browsed       row      -     SECURITY.md
listed        row      -     SKILL.md
dispatched    row      row   agents/00-enrichment.md
dispatched    row      row   agents/01-activities.md
dispatched    row      row   agents/02-food.md
dispatched    row      row   agents/03-scheduling.md
dispatched    row      row   agents/04-transport.md
dispatched    row      row   agents/05-hub-planner.md
dispatched    row      row   agents/06-validator.md
dispatched    row      row   agents/07-nightlife.md
dispatched    row      -     agents/destination-ideation.md
browsed       row      -     analysis/README.md
on-demand     row      -     examples/archived-trip-demo/README.md
fixture       none     -     examples/archived-trip-demo/outputs/traveler-model.md
fixture       none     -     examples/archived-trip-demo/travelers/dana.md
fixture       none     -     examples/archived-trip-demo/travelers/per-4f1c.md
on-demand     row      -     examples/archived-trip-demo/trip-context.md
on-demand     row      -     examples/archived-trip-demo/trip-log.md
browsed       row      row   examples/data-architecture-demo/README.md
fixture       none     -     examples/data-architecture-demo/outputs/activities-list.md
fixture       none     -     examples/data-architecture-demo/outputs/change-summary.md
fixture       none     -     examples/data-architecture-demo/outputs/cost-estimate.md
fixture       none     -     examples/data-architecture-demo/outputs/event-status.md
fixture       none     -     examples/data-architecture-demo/outputs/final-itinerary-v1.md
fixture       none     -     examples/data-architecture-demo/outputs/final-itinerary.md
fixture       none     -     examples/data-architecture-demo/outputs/links-reference.md
fixture       none     -     examples/data-architecture-demo/outputs/nightlife-list.md
fixture       none     -     examples/data-architecture-demo/outputs/rooftop-sunset-bars.md
fixture       none     -     examples/data-architecture-demo/outputs/satisfaction-metrics.md
fixture       none     -     examples/data-architecture-demo/outputs/scheduling-framework.md
fixture       none     -     examples/data-architecture-demo/outputs/transport-brief.md
fixture       none     -     examples/data-architecture-demo/outputs/traveler-model.md
fixture       none     -     examples/data-architecture-demo/outputs/validation-report.md
fixture       none     -     examples/data-architecture-demo/outputs/venue-matrix.md
fixture       none     -     examples/data-architecture-demo/travelers/alex.md
fixture       none     -     examples/data-architecture-demo/travelers/robin.md
fixture       none     -     examples/data-architecture-demo/trip-context.md
fixture       none     -     examples/data-architecture-demo/trip-log.md
browsed       row      -     examples/evening-boundary-demo/README.md
fixture       none     -     examples/evening-boundary-demo/outputs/activities-list.md
fixture       none     -     examples/evening-boundary-demo/outputs/food-list.md
fixture       none     -     examples/evening-boundary-demo/outputs/nightlife-list.md
browsed       row      -     examples/ideation-demo/README.md
fixture       none     -     examples/ideation-demo/outputs/destination-shortlist.md
browsed       row      -     examples/ideation-demo/traveler-leanings.md
browsed       row      -     examples/people-library-demo/README.md
fixture       none     -     examples/people-library-demo/groups/grp-4a81.md
on-demand     row      -     examples/people-library-demo/people/psn-3c7e.md
fixture       none     -     examples/people-library-demo/people/psn-9d42.md
on-demand     row      -     examples/people-library-demo/travelers/noor.md
browsed       row      -     examples/single-origin-demo/README.md
fixture       none     -     examples/single-origin-demo/trip-context.md
fixture       none     -     examples/tokyo-2026/README.md
fixture       none     -     examples/tokyo-2026/outputs/activities-list.md
fixture       none     -     examples/tokyo-2026/outputs/casual-dining-family.md
on-demand     none     -     examples/tokyo-2026/outputs/final-itinerary.md
fixture       none     -     examples/tokyo-2026/outputs/food-list.md
on-demand     none     -     examples/tokyo-2026/outputs/links-reference.md
fixture       none     -     examples/tokyo-2026/outputs/scheduling-framework.md
fixture       none     -     examples/tokyo-2026/outputs/transport-brief.md
fixture       none     -     examples/tokyo-2026/trip-context.md
fixture       none     -     examples/tokyo-2026/trip-log.md
browsed       row      -     examples/two-origin-demo/README.md
fixture       none     -     examples/two-origin-demo/trip-context.md
on-demand     row      -     groups/README.md
on-demand     row      -     people/README.md
browsed       row      -     reference/adr/ADR-001-nightlife-agent.md
browsed       row      -     reference/adr/ADR-002-living-site-refresh.md
browsed       row      -     reference/adr/ADR-003-group-coordination.md
browsed       row      -     reference/adr/ADR-004-contact-emergency-privacy.md
on-demand     row      -     reference/adr/ADR-005-location-invariant.md
on-demand     row      -     reference/adr/ADR-006-third-party-data-capture.md
on-demand     row      row   reference/adr/ADR-007-command-entry-point.md
on-demand     row      row   reference/adr/ADR-008-publish-content-guard.md
browsed       row      row   reference/adr/ADR-009-data-architecture.md
browsed       row      row   reference/adr/ADR-010-per-traveler-approval-collection.md
browsed       row      row   reference/adr/ADR-011-per-traveler-cost-estimation.md
on-demand     row      row   reference/adr/ADR-012-people-library.md
browsed       row      -     reference/adr/ADR-013-count-assertion-basis.md
on-demand     row      -     reference/adr/ADR-014-cross-trip-consent-refusal.md
browsed       row      row   reference/adr/ADR-015-durable-field-validity-horizon.md
on-demand     row      row   reference/adr/ADR-016-reusable-groups.md
on-demand     row      row   reference/adr/ADR-017-derived-trip-history.md
on-demand     row      row   reference/adr/ADR-018-cost-estimation-method.md
browsed       row      row   reference/adr/ADR-019-discriminating-evidence-rule.md
browsed       row      row   reference/adr/ADR-021-installable-capability.md
on-demand     row      row   reference/adr/ADR-022-interview-session-model.md
on-demand     row      row   reference/adr/ADR-023-interviewer-authored-home-and-form-contract.md
browsed       row      row   reference/adr/ADR-024-form-contract-writer-boundary.md
browsed       row      row   reference/adr/ADR-025-engagement-model-over-time.md
browsed       row      row   reference/adr/ADR-026-channel-architecture.md
browsed       row      row   reference/adr/ADR-027-post-trip-preference-memory.md
browsed       row      row   reference/adr/ADR-028-derived-planning-day-block-owners.md
on-demand     row      row   reference/adr/ADR-029-group-approval-return-and-threshold.md
browsed       row      row   reference/adr/ADR-030-what-the-private-site-may-show.md
browsed       row      row   reference/adr/ADR-031-site-phase-model.md
browsed       row      -     reference/adr/ADR-032-site-round-trip-contract.md
browsed       row      -     reference/adr/ADR-033-site-section-ceiling.md
browsed       row      -     reference/adr/ADR-034-site-build-admission.md
browsed       row      -     reference/adr/ADR-035-site-transitions-and-refresh.md
browsed       row      -     reference/adr/ADR-036-published-artifact-model-row.md
browsed       row      row   reference/adr/ADR-037-group-snapshot.md
browsed       row      row   reference/adr/ADR-038-contact-emergency-group-visibility.md
browsed       row      -     reference/adr/ADR-039-interview-conduct-bundled-with-the-verb.md
browsed       row      -     reference/adr/ADR-040-transcript-only-return-and-save.md
browsed       row      -     reference/adr/README.md
on-demand     row      -     reference/command-reference.md
on-demand     row      row   reference/data-architecture.md
on-demand     row      row   reference/data-model.md
unclassified  -        -     reference/load-class-model.md
on-demand     row      -     reference/region-reference.md
on-demand     row      -     reference/replan-protocol.md
on-demand     row      -     reference/schemas/README.md
on-demand     row      -     reference/schemas/activities-list.md
on-demand     row      -     reference/schemas/change-summary.md
on-demand     row      -     reference/schemas/cost-estimate.md
on-demand     row      -     reference/schemas/destination-shortlist.md
on-demand     row      -     reference/schemas/event-status.md
on-demand     row      -     reference/schemas/final-itinerary-frozen.md
on-demand     row      -     reference/schemas/final-itinerary.md
on-demand     row      -     reference/schemas/food-list.md
on-demand     row      -     reference/schemas/group-record.md
on-demand     row      -     reference/schemas/links-reference.md
on-demand     row      -     reference/schemas/nightlife-list.md
on-demand     row      -     reference/schemas/person-record.md
on-demand     row      -     reference/schemas/satisfaction-metrics.md
on-demand     row      -     reference/schemas/scheduling-framework.md
on-demand     row      -     reference/schemas/targeted-research.md
on-demand     row      -     reference/schemas/transport-brief.md
on-demand     row      -     reference/schemas/travel-site.md
on-demand     row      -     reference/schemas/traveler-model.md
on-demand     row      -     reference/schemas/traveler-profile.md
on-demand     row      -     reference/schemas/trip-context.md
on-demand     row      -     reference/schemas/trip-log.md
on-demand     row      -     reference/schemas/validation-report.md
on-demand     row      -     reference/schemas/venue-matrix.md
on-demand     row      row   reference/site-layout-spec.md
typed         row      row   skills/trip-decommission/SKILL.md
typed         row      row   skills/trip-new/SKILL.md
typed         row      row   skills/trip-publish/SKILL.md
typed         row      row   skills/trip-record/SKILL.md
on-demand     row      -     skills/trip-record/interview-conduct.md
typed         row      row   skills/trip/SKILL.md
on-demand     row      -     templates/interview-card.md
on-demand     row      -     templates/person-intake.template.md
on-demand     row      row   templates/traveler-intake.template.md
on-demand     row      -     templates/trip-context.template.md
on-demand     row      -     trips/README.md
TSV

# ═════════════════════════════════════════════════════════════════════════════════
# THE COMPARATOR. ONE function, driven by the real-tree arm and by every group-C control
# arm below.
# ═════════════════════════════════════════════════════════════════════════════════
ch_list_real() { ( cd "$1" && git ls-files '*.md' ); }
ch_list_dir()  { ( cd "$1" && find . -name '*.md' -type f | sed 's|^\./||' | sort ); }

ch_scan_a() {  # ch_scan_a <root> <listfile>
  awk -v ROOT="$1" -f "$WORK/homes.awk" < "$2" > "$WORK/homes.tsv"
  awk -v ROOT="$1" -v HOMEFILE="$WORK/homes.tsv" -f "$WORK/a.awk" "$WORK/homes.tsv" "$2"
}
ch_scan_b() { awk -v ROOT="$1" -f "$WORK/b.awk" "$2"; }
# The governance distance is a CONSTANT of the detector, deliberately not an environment
# knob: a gate whose strictness can be set by the caller is not a gate. It is changed by
# editing the line below, in a diff, alongside the fence rows that change with it.
ch_scan_c() { awk -v ROOT="$1" -v SHOW="${3:-0}" -v LOOK=2 -f "$WORK/seg.awk" -f "$WORK/c.awk" "$2"; }
# The tag defaults to class C's, so every existing caller is unchanged; classes D, G and I pass
# their own. ONE fence reader serves every declaring fence — a second parser for the same on-disk
# shape would be a second place for that shape to drift.
ch_fence()  { awk -v TAG="${2:-$CH_FENCE_TAG}" -f "$WORK/fence.awk" "$1"; }

# ch_scan_d <root> <listfile> — the class-D scan, shaped like ch_scan_a: the declaration is
# extracted first, then handed to the walker as a file, so the control arms drive exactly the
# code the real tree does. The register is extracted the same way, by the same reader under
# class I's tag, and handed over beside it: D2 reads which numbers it names and nothing else.
ch_scan_d() {
  if [ -r "$1/$CH_ADR_INDEX" ]; then
    ch_fence "$1/$CH_ADR_INDEX" "$CH_ADR_TAG" > "$WORK/adrdec.tsv"
    ch_fence "$1/$CH_ADR_INDEX" "$CH_ADR_REG_TAG" > "$WORK/adrreg.tsv"
  else : > "$WORK/adrdec.tsv"; : > "$WORK/adrreg.tsv"; fi
  awk -v ROOT="$1" -v ADRDIR="$CH_ADR_DIR" -v INDEX="$CH_ADR_INDEX" \
    -v DECFILE="$WORK/adrdec.tsv" -v REGFILE="$WORK/adrreg.tsv" -f "$WORK/d.awk" \
    "$WORK/adrdec.tsv" "$WORK/adrreg.tsv" "$2"
}

# ch_scan_i <root> <listfile> — the class-I scan. The floor is the pinned one for the real tree
# and for every control arm alike, for the reason ch_scan_c gives about a caller-set strictness:
# the fixtures are numbered FROM the floor rather than handed a floor of their own.
ch_scan_i() {
  if [ -r "$1/$CH_ADR_INDEX" ]; then ch_fence "$1/$CH_ADR_INDEX" "$CH_ADR_REG_TAG" > "$WORK/adrreg.tsv"
  else : > "$WORK/adrreg.tsv"; fi
  awk -v ADRDIR="$CH_ADR_DIR" -v FLOOR="$CH_ADR_REG_FLOOR" -v REGFILE="$WORK/adrreg.tsv" \
    -f "$WORK/i.awk" "$WORK/adrreg.tsv" "$2"
}

# ch_scan_e <root> <listfile> [shared] — the class-E scan. The third argument turns the quote-run
# join off; only the specificity half of CTL-E1-QUOTE-WRAP passes it, and the real-tree call
# below passes nothing, for the reason ch_scan_c gives about a caller-set strictness.
ch_scan_e() {
  awk -v ROOT="$1" -v ODOC="$CH_E_OWNER_DOC" -v OHEAD="$CH_E_OWNER_HEAD" -v SHARED="${3:-0}" \
    -f "$WORK/seg.awk" -f "$WORK/scope.awk" -f "$WORK/e.awk" "$2"
}

# Class F's listers name EVERY file, not only markdown: f.awk decides what is shell from the
# name and the first line, so a shell script without the suffix is not left out by the caller.
ch_list_f_real() { ( cd "$1" && git ls-files ); }
ch_list_f_dir()  { ( cd "$1" && find . -type f | sed 's|^\./||' | sort ); }
# ch_scan_f <root> <listfile> — class F over one tree, shaped like ch_scan_b: the real tree and
# every control arm drive this one function, so an arm grades the code the tree is graded by.
ch_scan_f() { awk -v ROOT="$1" -f "$WORK/f.awk" "$2"; }

# g_run <repo> <arg> — the release check, run in <repo> exactly as the release procedure runs
# it. A FIXTURE repository is read with every configuration outside it switched off, so nothing
# on the machine running the suite can change what a fixture says.
g_run() {
  local repo="$1"; shift
  ( cd "$repo" || exit 2
    case "$repo" in "$WORK"/*) export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 ;; esac
    "$ROOT/$CH_G_SCRIPT" "$@" )
}
# g_ro_snap <repo> — what arm CTL-G-READONLY compares in <repo>: this worktree's HEAD, its symbolic
# target and the commit it resolves to, then every ref under refs/tags/. Where HEAD resolves to no
# commit — the directory is no repository, or its branch has no commit yet — it prints nothing, so
# the arm's something-was-read limb can fire, which arm CTL-G-READONLY-EMPTY holds. Every other ref
# is not snapshotted, by choice: another worktree's branch, a remote-tracking ref, a pull ref, the
# stash, a note and a replace ref are moved by other sessions sharing a clone, and a difference
# there could not be told from a write. A write the check made to one of them is not seen by this
# snapshot; arm CTL-G-READONLY-PRIVATE reads every ref around a run of the check in a private clone.
g_ro_snap() {
  local head commit
  commit="$(git -C "$1" rev-parse --verify -q HEAD 2>/dev/null)" || return 0
  head="$(git -C "$1" symbolic-ref -q HEAD 2>/dev/null)" || head='DETACHED'
  printf 'HEAD %s %s\n' "$head" "$commit"
  git -C "$1" for-each-ref --format='%(refname) %(objectname)' refs/tags/
}
# g_ro_all <repo> — every ref in <repo>, then each pseudo-ref a write leaves in its worktree
# (FETCH_HEAD, ORIG_HEAD, MERGE_HEAD) by the hash of its content, or `none`. It is read only on a
# private fixture no other process shares, where any difference is the run's own.
g_ro_all() {
  local p f
  git -C "$1" for-each-ref --format='%(refname) %(objectname)' 2>/dev/null || return 0
  for p in FETCH_HEAD ORIG_HEAD MERGE_HEAD; do
    f="$(git -C "$1" rev-parse --git-path "$p" 2>/dev/null)"
    case "$f" in /*) ;; *) f="$1/$f" ;; esac
    if [ -f "$f" ]; then printf '%s %s\n' "$p" "$(git -C "$1" hash-object --no-filters -- "$f")"; else printf '%s none\n' "$p"; fi
  done
}
# g_shallow <repo> — what `git rev-parse --is-shallow-repository` prints in <repo>: `true` in a
# depth-limited clone and `false` otherwise. Asked in the repository being scanned and under the
# same isolation as the census, so a fixture answers for itself. Where git cannot answer — the
# directory is no repository — it prints nothing, and g.awk's shallow limb stays silent: the
# census has already said NOT-EVALUATED there, which is G0 by its exit status.
g_shallow() {
  ( cd "$1" 2>/dev/null || exit 0
    case "$1" in "$WORK"/*) export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 ;; esac
    git rev-parse --is-shallow-repository 2>/dev/null )
}
# ch_scan_g <root> — class G over one repository: the census by the release check itself, the
# declaration from that repository's own CONTRIBUTING.md, whether that repository is shallow,
# and the comparison. The real tree and every fixture arm go through this one function.
ch_scan_g() {
  local rc=0
  ( cd "$1" || exit 2
    case "$1" in "$WORK"/*) export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 ;; esac
    "$ROOT/$CH_G_SCRIPT" --all ) > "$WORK/g.scan" 2>&1 || rc=$?
  if [ -r "$1/$CH_G_DOC" ]; then ch_fence "$1/$CH_G_DOC" "$CH_G_TAG" > "$WORK/g.decl"
  else : > "$WORK/g.decl"; fi
  awk -v RC="$rc" -v SHALLOW="$(g_shallow "$1")" -v DECFILE="$WORK/g.decl" -f "$WORK/g.awk" "$WORK/g.decl" "$WORK/g.scan"
}

# The measurement state of class D and of group G, and the two lines each prints, read from one
# scan's output alone, so that the real tree and every fixture arm drive the same code. Each line is
# rendered by summary_line in the state its class decided.
# d_state <D_OUT> — measured when the scan read at least one record file and at least one index row,
# and unmeasured otherwise, an unrun scan included: D0's predicate, written once.
d_state() {
  local rec row
  rec="$(awk '$1 == "DENOM" { print $2 }' <<<"$1")"
  row="$(awk '$1 == "DENOM" { print $3 }' <<<"$1")"
  if [ "${rec:-0}" -gt 0 ] && [ "${row:-0}" -gt 0 ]; then printf 'measured'; else printf 'unmeasured'; fi
}
# d_lines <D_OUT> <surface|summary> — class D's SURFACE line, or its ADR-NUMBERING summary line.
d_lines() {
  local nrec nrow ndecl nheld maxn nreg
  local cause="the class-D surface came back empty: no record file was read from $CH_ADR_DIR/, or no index row from $CH_ADR_INDEX"
  read -r nrec nrow ndecl nheld maxn nreg <<<"$(awk '$1 == "DENOM" { print $2, $3, $4, $5, $6, $7 }' <<<"$1")"
  if [ "$2" = surface ]; then
    summary_line '  SURFACE' "$(d_state "$1")" "$cause" '%s record file(s) under %s/ and %s index row(s) in %s, over a span reaching %s; %s declared number(s), %s of them holding a gap open; %s unoccupied number(s) inside the span named by a register row.' \
      "$nrec" "$CH_ADR_DIR" "$nrow" "$CH_ADR_INDEX" "$maxn" "$ndecl" "$nheld" "${nreg:-0}"
  else
    summary_line 'ADR-NUMBERING' "$(d_state "$1")" "$cause" '%s record file(s) and %s index row(s) over a span reaching %s; %s collision(s), %s undeclared gap(s), %s index/directory disagreement(s), %s stale declaration(s); %s gap(s) held open by declaration, %s unoccupied number(s) named by the register.' \
      "$nrec" "$nrow" "$maxn" "$(n_code "$1" D1)" "$(n_code "$1" D2)" "$(n_code "$1" D3)" "$(n_code "$1" D4)" "$nheld" "${nreg:-0}"
  fi
}
# g_state <G_OUT> — measured when the release check read at least one tag and the comparator
# reported no G0, and unmeasured otherwise, an unrun census included.
g_state() {
  local nread n0
  nread="$(awk '$1 == "DENOM" { print $2 }' <<<"$1")"
  n0="$(n_code "$1" G0)"
  if [ "${nread:-0}" -gt 0 ] && [ "${n0:-1}" -eq 0 ]; then printf 'measured'; else printf 'unmeasured'; fi
}
# g_why <G_OUT> — the one cause g.awk named, or, where it named none, that it printed no result.
g_why() {
  local why
  why="$(awk '$1 == "FINDING" && $2 == "G0" { $1 = ""; $2 = ""; sub(/^ +/, ""); print }' <<<"$1")"
  printf '%s' "${why:-the comparator printed no result}"
}
# g_lines <G_OUT> <surface|summary> — group G's SURFACE line, or its RELEASE-TAGS summary line.
g_lines() {
  local nread nfail ndecl
  read -r nread nfail ndecl <<<"$(awk '$1 == "DENOM" { print $2, $3, $4 }' <<<"$1")"
  if [ "$2" = surface ]; then
    summary_line '  SURFACE' "$(g_state "$1")" "$(g_why "$1")" '%s release tag(s) read by %s, %s of them failing a limb, against %s row(s) declared in the `%s` fence in %s.' \
      "$nread" "$CH_G_SCRIPT" "$nfail" "$ndecl" "$CH_G_TAG" "$CH_G_DOC"
  else
    summary_line 'RELEASE-TAGS' "$(g_state "$1")" "$(g_why "$1")" '%s tag(s) read by the release check, %s failing a limb; %s row(s) declared, %s undeclared failing tag(s), %s stale row(s).' \
      "$nread" "$nfail" "$ndecl" "$(n_code "$1" G1)" "$(n_code "$1" G2)"
  fi
}
# g1_findings <G_OUT> — G1's listing: each undeclared failing tag with its limb and reason, then,
# once, the remedy written for a pre-release name, CH_G1_PRERELEASE, when any finding's reason is
# ref:pre-release.
g1_findings() {
  awk -v pre="$CH_G1_PRERELEASE" '$1 == "FINDING" && $2 == "G1" { printf "      %s  %s\n", $3, $4; if ($4 == "ref:pre-release") p = 1 } END { if (p) printf "      %s\n", pre }' <<<"$1"
}

# Group H's listers read the tracked paths NUL-DELIMITED and write one to a line. git's default
# listing is a DISPLAY form: a path holding a double quote, a backslash, a control byte or a byte
# outside ASCII is printed inside quotes with escapes, so it no longer opens with its directory and
# would be counted on NEITHER side of group H's comparison. -z never quotes. Class F's lister
# keeps the display form because class F needs no name byte-exact; group H's unit IS the name.
# ch_list_h_real reads the index of one tree, and ch_list_h_rev the tree of one revision, which
# is what arms CTL-H-RETRO and CTL-H5-RETRO grade. A fixture directory is listed by
# ch_list_f_dir, whose find prints names as they are; a fixture REPOSITORY — arm CTL-H1-QUOTED's
# — is read by ch_list_h_real with every configuration outside it switched off, as g_run reads one.
ch_list_h_real() {
  ( cd "$1" || exit 2
    case "$1" in "$WORK"/*) export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 ;; esac
    git ls-files -z | tr '\000' '\n' )
}
ch_list_h_rev()  { git -C "$1" ls-tree -r --name-only -z "$2" | tr '\000' '\n'; }
# ch_scan_h <root> <listfile> — class H over one tree, shaped like ch_scan_f: the real tree and
# every control arm drive this one function, so an arm grades the code the tree is graded by. The
# list names EVERY file, not only markdown: an entry under the directory is an entry whatever
# its suffix.
ch_scan_h() {
  awk -v ROOT="$1" -v DOC="$CH_H_DOC" -v HEAD="$CH_H_HEAD" -v DIR="$CH_H_DIR" -v MAP="$CH_H_MAP" \
    -f "$WORK/h.awk" "$2"
}

# ch_scan_j <root> <listfile> — class J over one tree, shaped like ch_scan_h: the real tree and every
# control arm drive this one function. The shared scope program runs first, so the files the
# unregistered-repeat reading passes over are the ones class E declares out of its own scan.
ch_scan_j() {  # ch_scan_j <root> <listfile>
  awk -v ROOT="$1" -v DOC="$CH_FENCE_DOC" -v TAG="$CH_J_TAG" -f "$WORK/scope.awk" -f "$WORK/j.awk" "$2"
}

# The size group's drivers. Sizes are byte counts of the graded root's own files — the blob sizes in
# a checkout, and in a revision materialized into $WORK — read with wc -c, never with a stat whose
# spelling differs between the systems this suite runs on.
# ch_size_list <root> <md-list> — "<bytes>\t<path>" for each listed file the root holds.
ch_size_list() {
  local p n
  while IFS= read -r p || [ -n "$p" ]; do
    if [ -z "$p" ] || [ ! -f "$1/$p" ]; then continue; fi
    n=$(( $(wc -c < "$1/$p") ))
    printf '%s\t%s\n' "$n" "$p"
  done < "$2"
}
# ch_classify <root> <sized-md-list> <all-list> [<strip-path>] — the classification of one tree:
# the declaration's own parameter fence through the one fence reader, then load-class.awk. With a
# fourth argument, that file is read with the size-ceiling fence's own lines taken out.
ch_classify() {
  local pdoc=0
  if [ -r "$1/$CH_SIZE_PARAM_DOC" ]; then
    pdoc=1; ch_fence "$1/$CH_SIZE_PARAM_DOC" "$CH_SIZE_PARAM_TAG" > "$WORK/size.params"
  else : > "$WORK/size.params"; fi
  awk -v ROOT="$1" -v PDOC="$pdoc" -v STRIP="${4:-}" -v STRIPTAG="$CH_SIZE_TAG" \
    -v PFILE="$WORK/size.params" -v AFILE="$3" -v MFILE="$2" \
    -f "$WORK/load-class.awk" "$WORK/size.params" "$3" "$2"
}
# ch_scan_size <root> <md-list> <all-list> — the size group over one tree, shaped like ch_scan_h: the
# real tree and every control arm drive this one function. The classification runs twice, the second
# time with the size-ceiling fence's lines taken out of the document that carries it, and size.awk
# holds the fence against both; a classification that is not a measurement is printed as it stands,
# and nothing is compared against it.
ch_scan_size() {
  local sdoc=0 meas
  ch_size_list "$1" "$2" > "$WORK/size.md"
  ch_classify "$1" "$WORK/size.md" "$3" > "$WORK/size.cls"
  meas="$(awk '$1 == "DENOM" && $2 == "CLASS" { print $7 }' "$WORK/size.cls")"
  if [ "${meas:-0}" != "1" ]; then cat "$WORK/size.cls"; return 0; fi
  ch_classify "$1" "$WORK/size.md" "$3" "$CH_SIZE_DOC" > "$WORK/size.cls2"
  if [ -r "$1/$CH_SIZE_DOC" ]; then
    sdoc=1; ch_fence "$1/$CH_SIZE_DOC" "$CH_SIZE_TAG" > "$WORK/size.rows"
  else : > "$WORK/size.rows"; fi
  awk -v CFILE="$WORK/size.cls" -v C2FILE="$WORK/size.cls2" -v RFILE="$WORK/size.rows" -v DOCREAD="$sdoc" \
    -v FRCEIL="$CH_FIRST_READ_CEILING" \
    -f "$WORK/size.awk" "$WORK/size.cls" "$WORK/size.cls2" "$WORK/size.rows"
}
# size_base_tag <root> — the release the growth summary compares against: the highest tag merged into
# HEAD whose name is a release tag, by integer tuple, less any tag that peels to HEAD's own commit, so
# the summary run on a tagged merge commit compares against the release before it. The name grammar
# is RELEASE_TAG_RE's in scripts/check-release-tag.sh. Prints nothing when no tag qualifies.
size_base_tag() {
  local hc
  hc="$(git -C "$1" rev-parse -q --verify 'HEAD^{commit}' 2>/dev/null)" || return 0
  git -C "$1" for-each-ref --merged "$hc" --format='%(refname) %(objectname) %(*objectname)' refs/tags 2>/dev/null \
    | awk -v hc="$hc" '
        { t = $1; sub(/^refs\/tags\//, "", t) }
        t ~ /^v[0-9]+\.[0-9]+\.[0-9]+$/ {
          c = ($3 != "") ? $3 : $2
          if (c == hc) next
          split(substr(t, 2), v, ".")
          a = v[1] + 0; b = v[2] + 0; d = v[3] + 0
          if (best == "" || a > b1 || (a == b1 && (b > b2 || (b == b2 && d > b3)))) { best = t; b1 = a; b2 = b; b3 = d }
        }
        END { if (best != "") print best }'
}
# size_growth <root> — the growth summary, on stdout. The base's rows come from its own tree, through
# the same fence reader, and its sizes from its tree listing; a base that cannot be read is said to be
# unread, never taken for one that carries no fence.
size_growth() {
  local root="$1" head base bsha="" bread=1 bfence=0
  ch_list_real "$root" > "$WORK/list.g.md"
  ch_list_h_real "$root" > "$WORK/list.g.all"
  ch_size_list "$root" "$WORK/list.g.md" > "$WORK/g.md"
  ch_classify "$root" "$WORK/g.md" "$WORK/list.g.all" > "$WORK/g.cls"
  if [ -r "$root/$CH_SIZE_DOC" ]; then ch_fence "$root/$CH_SIZE_DOC" "$CH_SIZE_TAG" > "$WORK/g.rows"; else : > "$WORK/g.rows"; fi
  head="$(git -C "$root" rev-parse --short HEAD 2>/dev/null)"
  base="$(size_base_tag "$root")"
  : > "$WORK/g.brows"; : > "$WORK/g.bsizes"; : > "$WORK/g.ls"
  if [ -n "$base" ]; then
    bsha="$(git -C "$root" rev-parse --short "${base}^{commit}" 2>/dev/null)" || bread=0
    git -C "$root" ls-tree -r -l "$base" > "$WORK/g.ls" 2>/dev/null || bread=0
    awk -F'\t' '{ split($1, a, " "); if ($2 != "") print a[4] "\t" $2 }' "$WORK/g.ls" > "$WORK/g.bsizes"
    bfence="$(awk -F'\t' -v p="$CH_SIZE_DOC" '$2 == p { n++ } END { print (n > 0) ? 1 : 0 }' "$WORK/g.ls")"
    if [ "$bread" -eq 1 ] && [ "$bfence" -eq 1 ]; then
      git -C "$root" show "${base}:$CH_SIZE_DOC" > "$WORK/g.bdoc" 2>/dev/null || bread=0
      ch_fence "$WORK/g.bdoc" "$CH_SIZE_TAG" > "$WORK/g.brows"
    fi
  fi
  awk -v HEADSHA="$head" -v BASE="$base" -v BASESHA="$bsha" -v BREAD="$bread" -v BFENCE="$bfence" \
    -v CFILE="$WORK/g.cls" -v RFILE="$WORK/g.rows" -v BFILE="$WORK/g.brows" -v SFILE="$WORK/g.bsizes" \
    -f "$WORK/growth.awk" "$WORK/g.cls" "$WORK/g.rows" "$WORK/g.brows" "$WORK/g.bsizes"
}

# ch_compare_c <root> <fence-doc-abs> <listfile> — the both-direction assertion.
#   C0 the fence yields zero rows: an empty declaration asserts nothing.
#   C1 observed ABOVE the declared row — a new assertion was introduced.
#   C2 observed BELOW it — an assertion was removed and the fence was not updated.
#   C3 a path absent from the fence carrying a non-zero observation — a clean file went dirty.
#   C4 a fence row naming a path that no longer exists — the fence rotted.
ch_compare_c() {
  local root="$1" doc="$2" listfile="$3"
  ch_scan_c "$root" "$listfile" | grep '^COUNT ' > "$WORK/obs.txt" || true
  if [ -r "$doc" ]; then ch_fence "$doc" > "$WORK/dec.tsv"; else : > "$WORK/dec.tsv"; fi
  awk -v root="$root" -v tag="$CH_FENCE_TAG" -v DECFILE="$WORK/dec.tsv" \
      -f "$WORK/cmp.awk" "$WORK/dec.tsv" "$WORK/obs.txt" | sort
}

# ── THE EMITTERS ─────────────────────────────────────────────────────────────────
# CH_EMIT=census prints the declaring fence's rows for the tracked tree, and CH_EMIT=sites
# prints the individual sentences behind them. The census emitter is how the declaration is
# SEEDED, and how a legitimate re-pin is computed when an assertion is deliberately added or
# removed. It is NOT a way to make a red go away: regenerating the whole fence turns the
# assertion into a rubber stamp, which is the same warning § 10's freeze declaration already
# carries for the frozen-witness fence. Re-pin only the rows you meant to change.
#
# CH_EMIT=growth prints the size-ceiling fence's rows at HEAD against the fence the previous release
# tag carried, with each file's size, its growth since that tag and its re-pin value — the file's
# size plus its class headroom. It is how that fence is SEEDED, as census is for the digest fence,
# and where a re-pin value is read; the same warning holds. Writing every row at once is a seed and
# nothing else.
if [ "${CH_EMIT:-}" = "census" ] || [ "${CH_EMIT:-}" = "sites" ] || [ "${CH_EMIT:-}" = "growth" ]; then
  ch_list_real "$ROOT" > "$WORK/list.real"
  if [ "$CH_EMIT" = "sites" ]; then
    ch_scan_c "$ROOT" "$WORK/list.real" 1 | grep '^SITE ' | sort
  elif [ "$CH_EMIT" = "growth" ]; then
    size_growth "$ROOT"
  else
    printf '# sites  path\n'
    ch_scan_c "$ROOT" "$WORK/list.real" | awk '$1 == "COUNT" { print $2 "\t" $3 }' \
      | sort | awk -F'\t' '{ printf "%-7s %s\n", $2, $1 }'
  fi
  # A diagnostic run EXITS NON-ZERO, deliberately. It asserts nothing — no group ran, no
  # control arm fired — so an exit status of 0 would be indistinguishable from a passing
  # gate, and an environment variable that turns a required check green without running it
  # is a bypass however well-intentioned. The status below cannot be mistaken for a pass.
  printf 'NOTE: this was a %s emission, not a test run. Nothing was asserted.\n' "$CH_EMIT" >&2
  GUARD_REACHED_END=1
  exit 2
fi

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "A — citation form: a bare basename where a unique durable home exists"
# ═════════════════════════════════════════════════════════════════════════════════
ch_list_real "$ROOT" > "$WORK/list.real"
A_OUT="$(ch_scan_a "$ROOT" "$WORK/list.real")"
A_NFILE="$(awk '$1 == "DENOM" { print $2 }' <<<"$A_OUT")"
A_NCITE="$(awk '$1 == "DENOM" { print $3 }' <<<"$A_OUT")"
A_NBARE="$(awk '$1 == "DENOM" { print $4 }' <<<"$A_OUT")"
A_NHOME="$(grep -c '[^[:space:]]' "$WORK/homes.tsv" || true)"
printf '  SURFACE: %s tracked markdown file(s) walked, %s markdown citation(s) read, %s unique durable home(s) derived from the tracked tree.\n' \
  "$A_NFILE" "$A_NCITE" "$A_NHOME"
echo "A0" >> "$SURF_LOG"; echo "A1" >> "$SURF_LOG"

if has_code "$A_OUT" A0; then
  FAIL "A0: the class-A surface came back EMPTY (files=$A_NFILE citations=$A_NCITE homes=$A_NHOME) — a zero here is a broken probe or a relocated corpus, never a clean tree, and A1 below would be a verdict over nothing"
else
  PASS "A0: the scan surface is non-empty and its home map was DERIVED from the tracked tree rather than held here — $A_NCITE citation(s) read across $A_NFILE file(s), against $A_NHOME resolvable home(s)"
fi

if [ "${A_NBARE:-0}" -eq 0 ]; then
  PASS "A1: no bare basename citation carries a unique durable home. The zero is a measurement — the same extractor finds and reports $A_NCITE citation(s) on this tree, and arm CTL-A1 below shows it still firing on a planted one"
else
  FAIL "A1: $A_NBARE bare citation(s) name a document that has exactly one directory-qualified home. Write the qualified path, so the reference survives the file moving:"
  grep '^FINDING A1 ' <<<"$A_OUT" | awk '{ printf "      %s:%s  %s -> %s\n", $3, $4, $5, $6 }'
fi

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "B — line-number locators"
# ═════════════════════════════════════════════════════════════════════════════════
B_OUT="$(ch_scan_b "$ROOT" "$WORK/list.real")"
B_NFILE="$(awk '$1 == "DENOM" { print $2 }' <<<"$B_OUT")"
B_NHIT="$(awk '$1 == "DENOM" { print $3 }' <<<"$B_OUT")"
B_NWIDE="$(awk '$1 == "DENOM" { print $4 }' <<<"$B_OUT")"
B_NUNREAD="$(awk '$1 == "DENOM" { print $5 }' <<<"$B_OUT")"
B_NLINE="$(awk '$1 == "DENOM" { print $6 }' <<<"$B_OUT")"
B_NOOS=$(( ${B_NWIDE:-0} - ${B_NHIT:-0} ))
# The measurement state B0 grades below, also decided here so that over a walk B0 refuses no line
# this group prints carries a counter of the comparison, on group G's rule.
B_SURFACE=0
if [ "${B_NUNREAD:-1}" -eq 0 ] && [ "${B_NLINE:-0}" -gt 0 ]; then B_SURFACE=1; fi
if [ "$B_SURFACE" -eq 1 ]; then
  printf '  SURFACE: %s tracked markdown file(s) walked for path:line locators, %s of them unreadable and %s line(s) read — %s in this group'"'"'s IN-SCOPE bare spelling, %s in either spelling, so %s sit OUTSIDE this predicate and are reported rather than counted as clean.\n' \
    "$B_NFILE" "$B_NUNREAD" "$B_NLINE" "$B_NHIT" "$B_NWIDE" "$B_NOOS"
else
  printf '  SURFACE: NOT-EVALUATED — the class-B walk could not open %s of %s listed file(s) and read %s line(s) — this is not a clean result\n' \
    "${B_NUNREAD:-unread}" "${B_NFILE:-unread}" "${B_NLINE:-unread}"
fi
echo "B1" >> "$SURF_LOG"

# B0 — the surface, in the idiom of every other lettered group's surface arm, and FIRST because
# B1's empty population is a measurement only over a walk that read the tree. It tests the same
# two DENOM fields the printed state above is decided from, spelled out so group FZ reads the
# conjunction itself and not a stored copy of it, and it is written so an unrun extractor resolves
# to the loud answer: an unset unreadable count reads 1 and an unset line count reads 0, and both
# land on the FAIL limb. It reads the walk's own DENOM fields and not the wider locator figure,
# which is a property of the corpus and may legitimately reach zero.
if [ "${B_NUNREAD:-1}" -eq 0 ] && [ "${B_NLINE:-0}" -gt 0 ]; then
  PASS "B0: the class-B surface was read — each of the $B_NFILE listed file(s) opened, $B_NLINE line(s) read and none unreadable, so an empty in-scope population below is a measurement of this tree and not an empty walk. Arm CTL-B0 lists a file that does not exist and requires it counted unreadable"
else
  FAIL "B0: the class-B surface was NOT read — ${B_NUNREAD:-unread} of ${B_NFILE:-unread} listed file(s) could not be opened and ${B_NLINE:-unread} line(s) were read. A zero here is a broken probe or a relocated corpus, never a tree with no locator, and B1's empty population is withheld rather than rendered VACUOUS"
fi

if [ "${B_NHIT:-0}" -gt 0 ]; then
  FAIL "B1: $B_NHIT line-number locator(s) in tracked markdown. A line number rots on the next insertion above it and then points at whatever moved into its place — cite the section or the quoted text instead:"
  grep '^FINDING B1 ' <<<"$B_OUT" | awk '{ printf "      %s:%s  %s\n", $3, $4, $5 }'
elif [ "$B_SURFACE" -eq 1 ]; then
  VACUOUS "B1: the IN-SCOPE population is EMPTY — $B_NFILE file(s) walked and read, per B0 above, no BARE path:line locator found. This group proves nothing about this tree by itself and says so rather than reporting a bare PASS; what it rests on is arm CTL-B1, which plants two locators in a fixture and requires both to be found. READ THIS AS THE PREDICATE'S VERDICT AND NOT THE CORPUS'S: $B_NWIDE locator(s) are present in either spelling and $B_NOOS of them are out of scope here by declaration — a code-spanned path or emphasised digits put a markdown delimiter between the extension and the colon, which B1's pattern does not cross. The banner's class-B entry carries the boundary and why widening it is not this gate's call; arm CTL-B1-WIDE is what makes the out-of-scope figure a measurement"
else
  FAIL "B1: withheld — B0 above names the cause. An empty in-scope population over a walk that did not read the tree is not a measurement, so it is not rendered VACUOUS, which is the verdict CH_VACUOUS_DECL excuses"
fi

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "C — count assertions carry a re-derivable basis"
# ═════════════════════════════════════════════════════════════════════════════════
C_DOC="$ROOT/$CH_FENCE_DOC"
C_SCAN="$(ch_scan_c "$ROOT" "$WORK/list.real")"
C_NFILE="$(awk '$1 == "DENOM" { print $2 }' <<<"$C_SCAN")"
C_NSENT="$(awk '$1 == "DENOM" { print $3 }' <<<"$C_SCAN")"
C_NSITE="$(awk '$1 == "COUNT" { n += $3 } END { print n + 0 }' <<<"$C_SCAN")"
C_NDIRTY="$(awk '$1 == "COUNT" { n++ } END { print n + 0 }' <<<"$C_SCAN")"
C_ROWS="$(ch_fence "$C_DOC")"
C_NROW="$(grep -c '[^[:space:]]' <<<"$C_ROWS" || true)"
printf '  SURFACE: %s tracked markdown file(s) walked, %s sentence(s) graded, %s residual site(s) observed in %s file(s), against %s declared row(s).\n' \
  "$C_NFILE" "$C_NSENT" "$C_NSITE" "$C_NDIRTY" "$C_NROW"
for c in C0 C1 C2 C3 C4; do echo "$c" >> "$SURF_LOG"; done

if [ "${C_NSENT:-0}" -eq 0 ]; then
  FAIL "C0: ZERO sentences were graded across $C_NFILE file(s) — the segmenter returned nothing, so every verdict below is over the empty set. This is a broken probe, not a clean corpus"
elif [ "${C_NROW:-0}" -eq 0 ]; then
  FAIL "C0: the \`$CH_FENCE_TAG\` fence in $CH_FENCE_DOC yielded ZERO rows. An empty declaration asserts nothing and every comparison below would be vacuous — this fails rather than passing quietly"
else
  PASS "C0: the declaration in $CH_FENCE_DOC pins $C_NROW path(s), and the segmenter graded $C_NSENT sentence(s) over $C_NFILE file(s). Neither population is empty, so the comparison below is a measurement"
fi

C_FIND="$(ch_compare_c "$ROOT" "$C_DOC" "$WORK/list.real")"
C_NFIND="$(grep -c '^FINDING ' <<<"$C_FIND" || true)"
if [ "${C_NFIND:-0}" -eq 0 ]; then
  PASS "C1/C2/C3/C4: the observed residual population agrees with the declaration in BOTH DIRECTIONS — no path exceeds its row, none falls below it, no undeclared path carries a site, and no row names an absent path"
else
  FAIL "C1/C2/C3/C4: $C_NFIND disagreement(s) between the observed count assertions and the \`$CH_FENCE_TAG\` declaration. For each one: remove the assertion, give it a basis (F1 anchor it to a commit, F2 move it inside a derived region, F3 write out the arithmetic), or update the row in the SAME commit so the diff carries the decision. Do not regenerate the whole fence to make this green — re-pin only the rows you meant to change:"
  printf '%s\n' "$C_FIND" | awk '$1 == "FINDING" { $1 = ""; printf "     %s\n", $0 }'
fi

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "D — ADR record numbering: used once, no undeclared gap, index agrees with the directory"
# ═════════════════════════════════════════════════════════════════════════════════
D_OUT="$(ch_scan_d "$ROOT" "$WORK/list.real")"
D_NREC="$(awk '$1 == "DENOM" { print $2 }' <<<"$D_OUT")"
D_NROW="$(awk '$1 == "DENOM" { print $3 }' <<<"$D_OUT")"
D_NDECL="$(awk '$1 == "DENOM" { print $4 }' <<<"$D_OUT")"
D_NHELD="$(awk '$1 == "DENOM" { print $5 }' <<<"$D_OUT")"
D_MAXN="$(awk '$1 == "DENOM" { print $6 }' <<<"$D_OUT")"
D_NREG="$(awk '$1 == "DENOM" { print $7 }' <<<"$D_OUT")"
D_NDUP="$(n_code "$D_OUT" D1)"
D_NGAP="$(n_code "$D_OUT" D2)"
D_NMIS="$(n_code "$D_OUT" D3)"
D_NROT="$(n_code "$D_OUT" D4)"
# The SURFACE line and the ADR-NUMBERING summary line are printed by d_lines, from the state d_state
# decides; under no measurement each carries the cause and no counter.
d_lines "$D_OUT" surface
for c in D0 D1 D2 D3 D4; do echo "$c" >> "$SURF_LOG"; done

# The vacuity guard is d_state, written so an unrun extractor resolves to the LOUD answer: an
# unset denominator reads 0 and lands on the FAIL limb, where a code-presence test would have read
# an absent finding as a clean tree.
if [ "$(d_state "$D_OUT")" = measured ]; then
  PASS "D0: the class-D surface is non-empty — $D_NREC record file(s) read from $CH_ADR_DIR/ and $D_NROW index row(s) from $CH_ADR_INDEX, so every verdict below is a measurement rather than a walk over nothing"
else
  FAIL "D0: the class-D surface came back EMPTY (records=$D_NREC rows=$D_NROW) — a zero here is a broken probe or a relocated corpus, never clean numbering, and D1/D2/D3 below would be verdicts over the empty set"
fi

if [ "${D_NDUP:-0}" -eq 0 ]; then
  PASS "D1: no ADR number is carried by two record files or by two index rows — $D_NREC record(s) and $D_NROW row(s) resolve to distinct numbers on each surface separately. The zero is a measurement: arms CTL-D1, CTL-D1-FILE and CTL-D1-ROW plant a collision on both surfaces and on each alone, and require every one to be found"
else
  FAIL "D1: $D_NDUP ADR number collision(s). A number is spent when it is published — the convention in $CH_ADR_INDEX forbids reuse and renumbering, so a collision that reaches the default branch cannot be repaired by renaming and has to be resolved before the merge:"
  grep '^FINDING D1 ' <<<"$D_OUT" | awk '{ printf "      %s surface, ADR-%s: %s and %s\n", $3, $4, $5, $6 }'
fi

if [ "${D_NGAP:-0}" -eq 0 ]; then
  PASS "D2: every number up to $D_MAXN is carried by a record, DECLARED a deliberate gap or named by a register row — $D_NHELD held open by a row in the \`$CH_ADR_TAG\` fence in $CH_ADR_INDEX, and ${D_NREG:-0} taken by a row in the \`$CH_ADR_REG_TAG\` fence there for a record that has not landed. A declared gap PASSING is the whole point of declaring it, and it is also what makes this zero a measurement in the other direction: a fence this scan failed to read would leave that gap undeclared and turn this verdict red rather than quietly green. Arm CTL-D2 plants an undeclared gap and requires it to fail; arm CTL-D2-DECL declares the same gap and requires silence; arm CTL-D2-REG names it in the register and requires silence; and arm CTL-D2-REG-OTHER requires the hole beside a registered one to fail"
else
  FAIL "D2: $D_NGAP number(s) up to $D_MAXN are carried by no record, declared by no row and named by no register row. Either the record is missing, or the gap is deliberate and belongs in the \`$CH_ADR_TAG\` fence in $CH_ADR_INDEX — a row there needs BOTH columns, the number and a reason token, and a row carrying only a number declares nothing:"
  grep '^FINDING D2 ' <<<"$D_OUT" | awk '{ printf "      ADR-%s\n", $3 }'
fi

if [ "${D_NMIS:-0}" -eq 0 ]; then
  PASS "D3: the index and the directory agree in BOTH directions — each of $D_NREC record file(s) is named by a row, and each of $D_NROW row(s) names a record file that exists. This is the comparison nothing in this repository made before; arms CTL-D3-FILE and CTL-D3-ROW plant a mismatch in each direction, because a one-way walk is blind to whichever side it starts from"
else
  FAIL "D3: $D_NMIS disagreement(s) between $CH_ADR_INDEX and $CH_ADR_DIR/. A record with no row is invisible to every reader of the index; a row with no record is a link that does not resolve:"
  grep '^FINDING D3 ' <<<"$D_OUT" | awk '{ printf "      %s: %s\n", $3, $4 }'
fi

if [ "${D_NROT:-0}" -eq 0 ]; then
  PASS "D4: every row in the \`$CH_ADR_TAG\` fence still excepts a real gap — $D_NDECL declared number(s), none occupied by a record, none outside the span, none unreadable as a number. A declaration that outlives its gap is a standing exemption for whatever next takes that number, which is why this direction is asserted at all; arms CTL-D4, CTL-D4-SPAN and CTL-D4-BAD plant one of each"
else
  FAIL "D4: $D_NROT row(s) in the \`$CH_ADR_TAG\` fence in $CH_ADR_INDEX no longer except a gap. Remove the row in the same change that filled or corrected it — do not leave it standing:"
  grep '^FINDING D4 ' <<<"$D_OUT" | awk '{ printf "      %s (%s): %s\n", $3, $4, $5 }'
fi

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "E — an owned rule is stated once and cited: a [THIRD-PARTY] party member's roster standing"
# ═════════════════════════════════════════════════════════════════════════════════
E_OUT="$(ch_scan_e "$ROOT" "$WORK/list.real")"
E_NFILE="$(awk '$1 == "DENOM" { print $2 }' <<<"$E_OUT")"
E_NSENT="$(awk '$1 == "DENOM" { print $3 }' <<<"$E_OUT")"
E_NSTAND="$(awk '$1 == "DENOM" { print $4 }' <<<"$E_OUT")"
E_NOWN="$(awk '$1 == "DENOM" { print $5 }' <<<"$E_OUT")"
E_NHEAD="$(awk '$1 == "DENOM" { print $6 }' <<<"$E_OUT")"
E_NSFILE="$(awk '$1 == "DENOM" { print $7 }' <<<"$E_OUT")"
E_N0="$(n_code "$E_OUT" E0)"
E_N1="$(n_code "$E_OUT" E1)"
E_N2="$(n_code "$E_OUT" E2)"
printf '  SURFACE: %s markdown file(s) in scope (reference/adr/, examples/ and CHANGELOG.md declared out), %s sentence(s) graded, %s standing sentence(s) in %s file(s), %s of them in the owner region; owner heading found %s time(s) in %s.\n' \
  "$E_NFILE" "$E_NSENT" "$E_NSTAND" "$E_NSFILE" "$E_NOWN" "$E_NHEAD" "$CH_E_OWNER_DOC"
for c in E0 E1 E2; do echo "$c" >> "$SURF_LOG"; done

# The vacuity guard resolves an unrun extractor to the LOUD answer, as D0's does: an unset
# denominator reads 0 and lands on the FAIL limb.
if [ "${E_N0:-0}" -eq 0 ] && [ "${E_NSENT:-0}" -gt 0 ] && [ "${E_NHEAD:-0}" -eq 1 ]; then
  PASS "E0: the owned statement has one home — the heading \`$CH_E_OWNER_HEAD\` stands exactly once in $CH_E_OWNER_DOC, and its region holds $E_NOWN standing sentence(s), over $E_NSENT sentence(s) graded in $E_NFILE file(s). Arms CTL-E0 and CTL-E0-EMPTY remove the heading and empty the region, and require each to fail"
else
  FAIL "E0: the owned statement has no single home to cite (files=$E_NFILE sentences=$E_NSENT heading=$E_NHEAD owner-standing=$E_NOWN) — the heading is absent or doubled, the statement under it was deleted, or the surface came back empty. Every verdict below would be graded against an owner that is not there"
fi

if [ "${E_N1:-0}" -eq 0 ]; then
  PASS "E1: every standing sentence outside the owner region carries the owner's name — $E_NSTAND standing sentence(s) over $E_NSENT graded, $E_NOWN of them the owner's own. The zero is a measurement: arms CTL-E1, CTL-E1-WRAP and CTL-E1-QUOTE-WRAP each plant an uncited one and require it to be found"
else
  FAIL "E1: $E_N1 sentence(s) state a [THIRD-PARTY] party member's roster standing outside the owner region without citing it. Cite \`$CH_E_OWNER_DOC\` § *${CH_E_OWNER_HEAD#"### "}* in the sentence, or remove the restatement:"
  grep '^FINDING E1 ' <<<"$E_OUT" | awk '{ $1 = ""; $2 = ""; sub(/^  /, ""); printf "      %s\n", $0 }'
fi

if [ "${E_N2:-0}" -eq 0 ]; then
  PASS "E2: no standing sentence, the owner's own included, states the contrary standing in the lexicon the banner's class-E entry declares — $E_NSTAND standing sentence(s) read. The zero is a measurement: arms CTL-E2, CTL-E2-COUNT, CTL-E2-NOPLACE and CTL-E2-TOTALSUBJ each plant a contrary form and require it to be found, and CTL-E-RETRO finds the contrary answers this repository actually shipped"
else
  FAIL "E2: $E_N2 standing sentence(s) state a standing contrary to the owner's — a roster row, or a place outside \`- **Total travelers:**\`. The owner sub-section is the one statement; reconcile the sentence to it:"
  grep '^FINDING E2 ' <<<"$E_OUT" | awk '{ $1 = ""; $2 = ""; sub(/^  /, ""); printf "      %s\n", $0 }'
fi

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "F — short-circuit readers: no shell file or workflow run: value pipes into a reader that can stop before end of input"
# ═════════════════════════════════════════════════════════════════════════════════
ch_list_f_real "$ROOT" > "$WORK/list.f"
F_OUT="$(ch_scan_f "$ROOT" "$WORK/list.f")"
F_NSH="$(awk '$1 == "DENOM" { print $2 }' <<<"$F_OUT")"
F_NWF="$(awk '$1 == "DENOM" { print $3 }' <<<"$F_OUT")"
F_NRUN="$(awk '$1 == "DENOM" { print $4 }' <<<"$F_OUT")"
F_NPIPE="$(awk '$1 == "DENOM" { print $5 }' <<<"$F_OUT")"
F_N0="$(n_code "$F_OUT" F0)"
F_NHIT="$(n_code "$F_OUT" F1)"
F_N2="$(n_code "$F_OUT" F2)"
# THE MEASUREMENT STATE, decided ONCE and read by every line this group prints, on group G's rule.
# The scan is a measurement only when each of its four denominators is non-zero AND the extractor
# reported no F0. An unrun extractor resolves to the LOUD answer — an unset denominator reads 0 and
# lands on the unmeasured side — and there nothing below prints a counter: a count of short-circuit
# readers over a scan that did not finish is a lower bound, and a lower bound printed as a count
# reads as a measured zero. F_WHY is the one cause, as g_why is group G's.
F_WHY="$(awk '$1 == "FINDING" && $2 == "F0" && n++ == 0 { print $3 ":" $4 " " $5 }' <<<"$F_OUT")"
[ -n "$F_WHY" ] || F_WHY="a denominator is zero: shell files ${F_NSH:-unread}, workflow files ${F_NWF:-unread}, run values ${F_NRUN:-unread}, pipes ${F_NPIPE:-unread}"
if [ "${F_NSH:-0}" -gt 0 ] && [ "${F_NWF:-0}" -gt 0 ] && [ "${F_NRUN:-0}" -gt 0 ] && [ "${F_NPIPE:-0}" -gt 0 ] && [ "${F_N0:-1}" -eq 0 ]; then F_MEASURED=1; else F_MEASURED=0; fi
if [ "$F_MEASURED" -eq 1 ]; then
  printf '  SURFACE: %s tracked shell file(s) and %s run value(s) in %s workflow file(s) lexed, %s pipe(s) read. The scan set, derived from the tracked tree on this run:\n' \
    "$F_NSH" "$F_NRUN" "$F_NWF" "$F_NPIPE"
else
  printf '  SURFACE: NOT-EVALUATED — %s — this is not a clean result. What was read:\n' "$F_WHY"
fi
awk '$1 == "SCAN" { $1 = ""; printf "    %s\n", substr($0, 2) }' <<<"$F_OUT"
for c in F0 F1 F2; do echo "$c" >> "$SURF_LOG"; done

if [ "$F_MEASURED" -eq 1 ]; then
  PASS "F0: the class-F surface is non-empty and every unit was lexed to its end — $F_NSH shell file(s) and $F_NRUN run value(s), $F_NPIPE pipe(s) read — so every verdict below is a measurement. Arms CTL-F0, CTL-F0-QUOTE and CTL-F0-HEREDOC require an empty surface, and a unit ending inside a construct, to fail here"
else
  FAIL "F0: class F is NOT a measurement on this run — a zero here is a broken probe, a relocated corpus or a unit the lexer could not finish, never a clean tree, and F1 and F2 are withheld:"
  grep '^FINDING F0 ' <<<"$F_OUT" | awk '{ printf "      %s:%s  %s\n", $3, $4, $5 }'
fi

if [ "$F_MEASURED" -ne 1 ]; then
  FAIL "F1/F2: withheld — F0 above names the cause, and a count of short-circuit readers over a scan that did not finish is a lower bound, never a measurement"
else
  if [ "${F_NHIT:-0}" -eq 0 ]; then
    PASS "F1: none of the $F_NPIPE pipe(s) feeds a reader that can stop before end of input. The zero is a measurement: the CTL-F arms below plant one per reader class, carrier and pipe shape and require each at its line, and arm CTL-F-RETRO requires the defect this repository shipped"
  else
    FAIL "F1: $F_NHIT pipe(s) feed a reader that can stop before end of input. The writer's broken-pipe failure becomes the pipeline's status under pipefail, so a successful match can read as a failure — 1, not 141, on a runner that ignores SIGPIPE. Replace the reader: a here-string where one variable feeds it, a draining awk 'NR <= N' everywhere else:"
    grep '^FINDING F1 ' <<<"$F_OUT" | awk '{ printf "      %s:%s  %s  %s\n", $3, $4, $5, $6 }'
  fi
  if [ "${F_N2:-0}" -eq 0 ]; then
    PASS "F2: all $F_NRUN run value(s) were placed by the line reader and lexed, none refused. The CTL-F2 arms plant every form it refuses and require the refusal, so a form it cannot read fails here instead of going unread"
  else
    FAIL "F2: $F_N2 run value(s) in a form this suite's line reader cannot place. Write each as a one-line value or a literal block (|), or the shell inside it goes ungraded:"
    grep '^FINDING F2 ' <<<"$F_OUT" | awk '{ printf "      %s:%s  %s\n", $3, $4, $5 }'
  fi
fi

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "G — release tags carry their own CHANGELOG entry and a no-reply tagger, graded by the check the release runs"
# ═════════════════════════════════════════════════════════════════════════════════
# This worktree's HEAD and every tag, by g_ro_snap, and the working tree, read BEFORE the release
# check first runs on this repository. Arm CTL-G-READONLY compares against this after every run of
# it here, so a change ANY run makes to what it compares is seen — a snapshot taken around one
# later run would miss a write an earlier run already made, because the same write repeated
# changes nothing. The refs other sessions move in a shared clone are not snapshotted, by choice,
# so their moves cannot be taken for a write; CTL-G-READONLY-PRIVATE reads every ref instead,
# around a run of the check in a private clone.
G_REF0="$(g_ro_snap "$ROOT")"
G_ST0="$(git -C "$ROOT" status --porcelain=v1 --untracked-files=all)"
G_OUT="$(ch_scan_g "$ROOT")"
G_NREAD="$(awk '$1 == "DENOM" { print $2 }' <<<"$G_OUT")"
G_NFAIL="$(awk '$1 == "DENOM" { print $3 }' <<<"$G_OUT")"
G_NDECL="$(awk '$1 == "DENOM" { print $4 }' <<<"$G_OUT")"
G_N1="$(n_code "$G_OUT" G1)"
G_N2="$(n_code "$G_OUT" G2)"
# THE MEASUREMENT STATE, decided ONCE, by g_state, and read by every line this group prints. The
# census is a measurement only when the release check read at least one tag AND the comparator
# reported no G0. The guard resolves an unrun census to the LOUD answer, as D0's does: an unset
# denominator reads 0 and lands on the unmeasured side. On that side nothing below prints a count —
# g_why is the one cause g.awk named, the SURFACE line and the RELEASE-TAGS summary line, both
# printed by g_lines, say NOT-EVALUATED with that cause, and G1 and G2 are withheld. A counter
# printed beside a withheld comparison reads as a measured zero, which is the one thing an
# unmeasured census must never be taken for.
if [ "$(g_state "$G_OUT")" = measured ]; then G_MEASURED=1; else G_MEASURED=0; fi
g_lines "$G_OUT" surface
for c in G0 G1 G2; do echo "$c" >> "$SURF_LOG"; done

if [ "$G_MEASURED" -eq 1 ]; then
  PASS "G0: the release check read $G_NREAD tag(s) and printed a verdict for each, so every comparison below is a measurement — a census over no tag is what a checkout below fetch-depth: 0 produces, and arm CTL-G0 requires that state to fail"
else
  FAIL "G0: group G is NOT a measurement on this run — a zero here is a shallow checkout, an unreadable tag or an empty declaration, never a clean release history, and G1 and G2 are withheld. CI must check out with fetch-depth: 0, which is what fetches the tags:"
  grep '^FINDING G0 ' <<<"$G_OUT" | awk '{ $1 = ""; $2 = ""; sub(/^ +/, ""); printf "      %s\n", $0 }'
fi

if [ "$G_MEASURED" -ne 1 ]; then
  FAIL "G1/G2: withheld — G0 above names the cause, and a comparison over a census that did not run would report every declared tag as stale"
else
  if [ "${G_N1:-0}" -eq 0 ]; then
    PASS "G1: every tag that fails the release check is declared — $G_NFAIL failing tag(s), each named in the \`$CH_G_TAG\` fence with the reason the check gives. The zero is a measurement: arm CTL-G1 ships a tag without its entry and requires it to be found"
  else
    FAIL "G1: $G_N1 tag(s) fail the release check and are not declared. If \`git ls-remote --tags origin <tag>\` prints nothing, the tag exists only in this clone — delete it locally and do not declare it. A declaration row is the remedy for a pushed tag only: a pushed tag is not rewritten, so the remedy is a row in the \`$CH_G_TAG\` fence in $CH_G_DOC, beside a sentence saying how the tag came to fail — and the release procedure's step 6 is the check that should have refused it:"
    g1_findings "$G_OUT"
  fi
  if [ "${G_N2:-0}" -eq 0 ]; then
    PASS "G2: every declared row still names a failing tag with the reason the check gives — $G_NDECL row(s), none stale. Arms CTL-G2, CTL-G2-ABSENT and CTL-G2-REASON plant a row that passes, one naming no tag and one naming the wrong reason"
  else
    FAIL "G2: $G_N2 declared row(s) no longer match a failing tag — the tag passes now, no longer exists, or fails for a different reason. The host's ruleset refuses deleting or force-pushing a v* tag, but a clone's own tags have no such guard; find what moved the tag or changed its verdict, and correct or remove the row in the same change:"
    grep '^FINDING G2 ' <<<"$G_OUT" | awk '{ printf "      %s  %s\n", $3, $4 }'
  fi
fi

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "H — one enumeration of the reference directory, bound to the tree in both directions, and cited from the map"
# ═════════════════════════════════════════════════════════════════════════════════
# h_assert <root> <listfile> — group H's verdicts over one tree. It is ONE function, and it runs
# the extractor itself, so that group MD can register it: with ch_scan_h removed it reports
# exactly one FAIL and no PASS. THE MEASUREMENT STATE is decided once and read by every line it
# prints, on group G's rule: the scan is a measurement only when both sides of the comparison are
# non-empty, the map row was found once and the extractor reported no H0. An unrun extractor
# resolves to the LOUD answer — an unset denominator reads 0 and lands on the unmeasured side —
# and there nothing below prints a counter. The H_* values it leaves are the summary line's; it
# is called in this shell once, for the tracked tree, and everywhere else inside a probe subshell.
h_assert() {
  local out
  out="$(ch_scan_h "$1" "$2")"
  H_NENUM="$(awk '$1 == "DENOM" { print $2 }' <<<"$out")"
  H_NDISK="$(awk '$1 == "DENOM" { print $3 }' <<<"$out")"
  H_NROW="$(awk '$1 == "DENOM" { print $4 }' <<<"$out")"
  H_NLINE="$(awk '$1 == "DENOM" { print $5 }' <<<"$out")"
  H_N0="$(n_code "$out" H0)"; H_N1="$(n_code "$out" H1)"; H_N2="$(n_code "$out" H2)"
  H_N3="$(n_code "$out" H3)"; H_N4="$(n_code "$out" H4)"; H_N5="$(n_code "$out" H5)"
  H_WHY="$(awk '$1 == "FINDING" && $2 == "H0" { $1 = ""; $2 = ""; sub(/^ +/, ""); print }' <<<"$out")"
  [ -n "$H_WHY" ] || H_WHY='the extractor printed no result'
  if [ "${H_NENUM:-0}" -gt 0 ] && [ "${H_NDISK:-0}" -gt 0 ] && [ "${H_NROW:-0}" -eq 1 ] && [ "${H_N0:-1}" -eq 0 ]; then H_MEASURED=1; else H_MEASURED=0; fi

  if [ "$H_MEASURED" -ne 1 ]; then
    printf '  SURFACE: NOT-EVALUATED — %s — this is not a clean result\n' "$H_WHY"
    FAIL "H0: group H is NOT a measurement on this run — $H_WHY. A zero here is a moved heading, a rewritten fence, a relocated directory or a map with no row for it, never an enumeration that agrees with the tree, so H1, H2, H3, H4 and H5 are withheld: a comparison with one side unread would report every entry as drift, or none"
    return 0
  fi

  printf '  SURFACE: %s entr(ies) named under the %s/ node of the fence under "%s" in %s, against %s top-level entr(ies) of %s/ in the listing; %s line(s) read inside the subtree, and the %s/ row of %s found once.\n' \
    "$H_NENUM" "$CH_H_DIR" "$CH_H_HEAD" "$CH_H_DOC" "$H_NDISK" "$CH_H_DIR" "$H_NLINE" "$CH_H_DIR" "$CH_H_MAP"
  PASS "H0: both sides of the comparison were read and neither is empty — $H_NENUM entr(ies) from the fence under \"$CH_H_HEAD\" in $CH_H_DOC and $H_NDISK from the listing of $CH_H_DIR/ — so every verdict below is a measurement. The CTL-H0 arms remove the charter, the map, the heading, the fence, the node, every entry, the directory's files and the map row in turn, and require each to fail here"

  if [ "${H_N1:-0}" -eq 0 ]; then
    PASS "H1: every one of the $H_NDISK top-level entr(ies) of $CH_H_DIR/ is named in the enumeration. The zero is a measurement: arms CTL-H1 and CTL-H1-DIR plant a file and a directory the enumeration does not name, CTL-H1-QUOTED an entry whose name git quotes in its display listing, and CTL-H-RETRO requires the entries this repository shipped unnamed"
  else
    FAIL "H1: $H_N1 entr(ies) of $CH_H_DIR/ are in the tree and not in the enumeration. Add one line for each under the $CH_H_DIR/ node of the fence under \"$CH_H_HEAD\" in $CH_H_DOC, in the change that adds the entry — UNLESS the entry is printed below with a line the reader met. That line names the entry and was not read as a direct child of the node, so the line EXISTS: correct its indentation, or move it under the node, and do not add a second. Where H3 below refuses a line, repair that line first, because it may be the one naming an entry listed here:"
    grep '^FINDING H1 ' <<<"$out" | awk -v doc="$CH_H_DOC" '{
      m = $3; $1 = ""; $2 = ""; $3 = ""; sub(/^ +/, "")
      if (m == "-") { printf "      %s\n", $0; next }
      n = split(m, a, ","); s = ""
      for (j = 1; j <= n; j++) { split(a[j], b, ":"); s = s (j > 1 ? ", " : "") "line " b[1] " (" b[2] ")" }
      printf "      %s — the reader met it in %s and did not take it as an entry: %s\n", $0, doc, s
    }' | sort
  fi

  if [ "${H_N2:-0}" -eq 0 ]; then
    PASS "H2: every one of the $H_NENUM entr(ies) the enumeration names is in the tree. The zero is a measurement: arm CTL-H2 names an entry no file stands behind and requires it to be found — the direction a walk starting from the directory cannot see"
  else
    FAIL "H2: $H_N2 entr(ies) are named in the enumeration and absent from $CH_H_DIR/. Remove or correct the line in the change that moved or removed the entry:"
    grep '^FINDING H2 ' <<<"$out" | awk -v doc="$CH_H_DOC" '{ printf "      %s line %s  %s\n", doc, $4, $3 }'
  fi

  if [ "${H_N3:-0}" -eq 0 ]; then
    PASS "H3: every one of the $H_NLINE line(s) inside the subtree was read as a tree line — a direct child naming one path segment once, or a line below a child — so no line a reader takes for an entry went ungraded. Arms CTL-H3, CTL-H3-PATH and CTL-H3-DUP plant one of each refused form"
  else
    FAIL "H3: $H_N3 line(s) inside the $CH_H_DIR/ subtree could not be read as an entry. A line there is a branch naming one path segment, or a deeper branch under one; anything else is refused, not skipped, because a line the reader passes over is an entry nothing compares:"
    grep '^FINDING H3 ' <<<"$out" | awk -v doc="$CH_H_DOC" '{ printf "      %s line %s  %s\n", doc, $3, $4 }'
  fi

  if [ "${H_N4:-0}" -eq 0 ]; then
    PASS "H4: the $CH_H_DIR/ row of $CH_H_MAP carries its citation — a link to $CH_H_DOC and the words \"${CH_H_HEAD#"## "}\" — so the map points at the one enumeration this group binds. Arms CTL-H4, CTL-H4-UNNAMED, CTL-H4-UNLINKED and CTL-H4-ELSEWHERE each remove a part of it"
  else
    FAIL "H4: the $CH_H_DIR/ row of $CH_H_MAP does not carry its citation. The row describes the directory and cites where its entries are listed: it needs a link whose target is $CH_H_DOC and the words \"${CH_H_HEAD#"## "}\" in its text. Do not restore a list of entries to the row instead — H5 fails on one:"
    grep '^FINDING H4 ' <<<"$out" | awk '{ printf "      %s: %s, %s\n", $3, $4, $5 }'
  fi

  if [ "${H_N5:-0}" -eq 0 ]; then
    PASS "H5: the $CH_H_DIR/ row of $CH_H_MAP names none of the $H_NDISK top-level entr(ies) of $CH_H_DIR/ by a path-shaped token — a file's basename, or a directory's name with its slash — so no list stands beside the citation. The zero is a measurement: arms CTL-H5 and CTL-H5-BESIDE plant a named entry without and with the citation, and CTL-H5-RETRO requires the entries this repository's own row once named"
  else
    FAIL "H5: the $CH_H_DIR/ row of $CH_H_MAP names $H_N5 top-level entr(ies) of $CH_H_DIR/ by a path-shaped token. The row describes the directory by category and cites where its entries are listed; an entry named in the row is a second list, bound to nothing, and a second list is what went stale. Take each name below out of the row, and keep the citation — the entries are listed once, in the fence under \"$CH_H_HEAD\" in $CH_H_DOC:"
    grep '^FINDING H5 ' <<<"$out" | awk '{ printf "      %s: %s\n", $3, $4 }' | sort
  fi
  return 0
}

ch_list_h_real "$ROOT" > "$WORK/list.h"
h_assert "$ROOT" "$WORK/list.h"
for c in H0 H1 H2 H3 H4 H5; do echo "$c" >> "$SURF_LOG"; done

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "I — the number register: every number taken has one row, and a record lands only under its own"
# ═════════════════════════════════════════════════════════════════════════════════
# THE VERDICT STAGE IS A FUNCTION, unlike groups A to G above, for one reason: its empty-population
# limb is a claim — an empty register over no record above the floor renders VACUOUS, never red —
# and arm CTL-I-VACUOUS holds that claim by driving this same stage over a fixture. Inline, it
# could only be read.
ch_assert_i() {  # ch_assert_i <extractor-output>
  local out="$1" nrec nrow nabove nheld nspent floor n0 n1 n2 n3
  nrec="$(awk '$1 == "DENOM" { print $2 }' <<<"$out")"
  nrow="$(awk '$1 == "DENOM" { print $3 }' <<<"$out")"
  nabove="$(awk '$1 == "DENOM" { print $4 }' <<<"$out")"
  nheld="$(awk '$1 == "DENOM" { print $5 }' <<<"$out")"
  nspent="$(awk '$1 == "DENOM" { print $6 }' <<<"$out")"
  floor="$(awk '$1 == "DENOM" { printf "%03d", $7 }' <<<"$out")"
  n0="$(n_code "$out" I0)"; n1="$(n_code "$out" I1)"; n2="$(n_code "$out" I2)"; n3="$(n_code "$out" I3)"
  printf '  SURFACE: %s record file(s) under %s/, %s of them numbered above the floor at %s; %s row(s) in the `%s` fence in %s, %s holding a number no record carries yet and %s marking a number spent.\n' \
    "${nrec:-unread}" "$CH_ADR_DIR" "${nabove:-unread}" "${floor:-unread}" "${nrow:-unread}" "$CH_ADR_REG_TAG" "$CH_ADR_INDEX" "${nheld:-unread}" "${nspent:-unread}"
  awk '$1 == "HELD" { printf "    HELD: ADR-%s, for %s\n", $2, $3 }' <<<"$out" | sort

  # The vacuity guard is written so an unrun extractor resolves to the LOUD answer, as D0's is: an
  # unset denominator reads 0 and an unset code count reads 1, and both land on the FAIL limb.
  if [ "${nrec:-0}" -gt 0 ] && [ "${n0:-1}" -eq 0 ]; then
    PASS "I0: the class-I surface is non-empty — $nrec record file(s) read from $CH_ADR_DIR/, so a register with nothing to grade below is an empty population and not an empty walk"
  else
    FAIL "I0: the class-I surface came back EMPTY or the scan did not run (records=${nrec:-unread}) — a zero here is a broken probe or a relocated corpus, never a register with nothing taken, and I1, I2 and I3 are withheld"
    FAIL "I1/I2/I3: withheld — I0 above names the cause, and a register graded against a directory that was not read would report every row as a hold"
    return 0
  fi

  if [ "${nrow:-0}" -eq 0 ] && [ "${nabove:-0}" -eq 0 ]; then
    VACUOUS "I1/I2/I3: the population is EMPTY — the \`$CH_ADR_REG_TAG\` fence in $CH_ADR_INDEX carries no row and no record is numbered above the floor at $floor, so no number has been taken since the register's floor and this group proves nothing about this tree by itself. It says so rather than reporting a bare PASS; what it rests on is the CTL-I arms, which plant each defect in a fixture and require it to be found"
    return 0
  fi

  if [ "${n1:-0}" -eq 0 ]; then
    PASS "I1: no number is carried by two rows — $nrow row(s), each its own number. The zero is a measurement: arm CTL-I1 keeps both rows of a claim that was made twice, which is what a conflict resolved by keeping both sides leaves, and requires it to be found"
  else
    FAIL "I1: $n1 number(s) are carried by two rows in the \`$CH_ADR_REG_TAG\` fence in $CH_ADR_INDEX. A number is taken once: the row that reached the default branch first holds it, and the other claim takes the next number instead:"
    grep '^FINDING I1 ' <<<"$out" | awk '{ printf "      ADR-%s: %s and %s\n", $3, $4, $5 }'
  fi

  if [ "${n2:-0}" -eq 0 ]; then
    PASS "I2: every record numbered above the floor at $floor lands under its own row — $nabove record(s), each named by the row for its number. The zero is a measurement: arm CTL-I2 plants a record with no row, arm CTL-I2-OTHER one whose number's row names another file, and arm CTL-I2-SPENT one at a number marked spent, and each must be found"
  else
    FAIL "I2: $n2 record(s) numbered above the floor at $floor are not named by the row for their number in the \`$CH_ADR_REG_TAG\` fence in $CH_ADR_INDEX. A number is taken on the default branch before a record is written under it; a number another row names is taken, and this record takes the next one:"
    grep '^FINDING I2 ' <<<"$out" | awk '{ printf "      ADR-%s: %s (%s)\n", $3, $4, $5 }'
  fi

  if [ "${n3:-0}" -eq 0 ]; then
    PASS "I3: every row is the next number and names it — $nrow row(s), consecutive from the number after $floor, each carrying a record file name with its own number or a reason token. Arms CTL-I3-NEXT, CTL-I3-ORDER, CTL-I3-FLOOR, CTL-I3-BAD, CTL-I3-NAME, CTL-I3-SLIP and CTL-I3-PATH plant one of each"
  else
    FAIL "I3: $n3 row(s) in the \`$CH_ADR_REG_TAG\` fence in $CH_ADR_INDEX are out of sequence or malformed. A row is the number after the row above it, at the foot of the fence; its left column is the number alone, and its right column the record's file name alone, carrying that number, or one reason token — which carries no path separator, no closing .md and no record prefix, because a column that does is taken for a file name written wrongly:"
    grep '^FINDING I3 ' <<<"$out" | awk '{ printf "      %s (%s): %s\n", $3, $4, $5 }'
  fi
}

I_OUT="$(ch_scan_i "$ROOT" "$WORK/list.real")"
I_NROW="$(awk '$1 == "DENOM" { print $3 }' <<<"$I_OUT")"
I_NABOVE="$(awk '$1 == "DENOM" { print $4 }' <<<"$I_OUT")"
I_NHELD="$(awk '$1 == "DENOM" { print $5 }' <<<"$I_OUT")"
I_NSPENT="$(awk '$1 == "DENOM" { print $6 }' <<<"$I_OUT")"
I_FLOOR="$(awk '$1 == "DENOM" { printf "%03d", $7 }' <<<"$I_OUT")"
for c in I0 I1 I2 I3; do echo "$c" >> "$SURF_LOG"; done
ch_assert_i "$I_OUT"

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "J — a registered enumeration agrees with its owner in both directions, and an unregistered repeat of it fails"
# ═════════════════════════════════════════════════════════════════════════════════
# j_assert <root> <listfile> — group J's verdicts over one tree. It is ONE function and runs the
# extractor itself, so group MD can register it: with ch_scan_j removed it reports exactly one
# FAIL and no PASS. The measurement state is decided in two steps — whether the register could be
# read at all, where a failure that belongs to no id withholds every verdict, and then, for each id,
# whether its own reading could be made. A broken id withholds its own comparisons and no other's,
# and the run fails all the same. The J_* values it leaves are the summary line's; it is called in
# this shell once, for the tracked tree, and everywhere else inside a probe subshell.
j_assert() {   # j_assert <root> <listfile>
  local out
  out="$(ch_scan_j "$1" "$2")"
  J_NID="$(awk '$1 == "DENOM" { print $2 }' <<<"$out")";    J_NROW="$(awk '$1 == "DENOM" { print $3 }' <<<"$out")"
  J_NOWN="$(awk '$1 == "DENOM" { print $4 }' <<<"$out")";   J_NSITE="$(awk '$1 == "DENOM" { print $5 }' <<<"$out")"
  J_NFILE="$(awk '$1 == "DENOM" { print $6 }' <<<"$out")";  J_NMEM="$(awk '$1 == "DENOM" { print $7 }' <<<"$out")"
  J_NSCAN="$(awk '$1 == "DENOM" { print $8 }' <<<"$out")";  J_NPAR="$(awk '$1 == "DENOM" { print $9 }' <<<"$out")"
  J_NPAST="$(awk '$1 == "DENOM" { print $10 }' <<<"$out")"; J_NBAD="$(awk '$1 == "DENOM" { print $11 }' <<<"$out")"
  J_N1="$(n_code "$out" J1)"; J_N2="$(n_code "$out" J2)"; J_N3="$(n_code "$out" J3)"
  # A failure that belongs to no id — the fence absent or empty, a row whose id cannot be read —
  # withholds every verdict. One that names an id withholds that id's comparisons and no other's.
  J_NCLASS="$(awk '$1 == "FINDING" && $2 == "J0" && $3 == "-" { n++ } END { print n + 0 }' <<<"$out")"
  J_WHY="$(awk '$1 == "FINDING" && $2 == "J0" { $1 = ""; $2 = ""; sub(/^ +/, ""); printf "%s%s", s, $0; s = "; " }' <<<"$out")"
  [ -n "$J_WHY" ] || J_WHY='the extractor printed no result'
  if [ "${J_NCLASS:-1}" -eq 0 ] && [ "${J_NID:-0}" -gt 0 ] && [ "${J_NSCAN:-0}" -gt 0 ] && [ -n "${J_NBAD:-}" ]; then J_MEASURED=1; else J_MEASURED=0; fi

  if [ "$J_MEASURED" -ne 1 ]; then
    J_NREAD=0
    printf '  SURFACE: NOT-EVALUATED — %s — this is not a clean result\n' "$J_WHY"
    FAIL "J0: the register is NOT a measurement on this run — $J_WHY. No verdict is reported for any enumeration: J1, J2 and J3 are withheld. Restore the fence or the row; never delete a row to make this pass"
    grep '^FINDING J[123] ' <<<"$out" | awk '{ $1 = ""; sub(/^ /, ""); printf "      read where a reading was possible, and not a verdict: %s\n", $0 }'
    return 0
  fi

  J_NREAD=$(( J_NID - J_NBAD ))
  printf '  SURFACE: %s of %s enumeration(s) read, in %s row(s) — %s owner, %s site; %s member reading(s) at the owners of those read, over %s file(s); %s engine file(s) and %s paragraph(s) read for an unregistered repeat, %s file(s) passed over.\n' \
    "$J_NREAD" "$J_NID" "$J_NROW" "$J_NOWN" "$J_NSITE" "$J_NMEM" "$J_NFILE" "$J_NSCAN" "$J_NPAR" "$J_NPAST"
  if [ "$J_NBAD" -eq 0 ]; then
    PASS "J0: the register reads — $J_NID enumeration(s), each with one owner and at least one site, every anchor found once, $J_NMEM member reading(s) at the owners, and $J_NSCAN engine file(s) read for a repeat"
  elif [ "$J_NREAD" -gt 0 ]; then
    FAIL "J0: $J_NBAD of $J_NID enumeration(s) could NOT be read — $J_WHY. A reading that could not be made withholds every comparison for its own enumeration and for no other: the $J_NREAD read are graded below, and this run fails all the same. Restore the anchor, the list or the row; never delete a row to make this pass"
  else
    FAIL "J0: none of the $J_NID enumeration(s) could be read — $J_WHY. A reading that could not be made withholds every comparison for its own enumeration, and none was made, so nothing below is a verdict. Restore the anchor, the list or the row; never delete a row to make this pass"
  fi
  if [ "$J_NREAD" -le 0 ] || [ "${J_NMEM:-0}" -le 0 ]; then
    printf '  J1, J2, J3: NOT-EVALUATED — no enumeration could be read, so there is no comparison to report\n'
    return 0
  fi

  if [ "${J_N1:-0}" -eq 0 ]; then
    PASS "J1: every site names every member its owner names — over the $J_NREAD of $J_NID enumeration(s) read. The zero is a measurement: the arms below fire on a planted omission"
  else
    FAIL "J1: $J_N1 member(s) an owner names are missing at a registered site. Add the member at the site in the commit that added it at the owner:"
    grep '^FINDING J1 ' <<<"$out" | awk '{ $1 = ""; $2 = ""; sub(/^  /, ""); printf "      %s\n", $0 }'
  fi
  if [ "${J_N2:-0}" -eq 0 ]; then
    PASS "J2: no site names a member its owner does not — over the $J_NREAD of $J_NID enumeration(s) read. The zero is a measurement: the arms below fire on a planted addition"
  else
    FAIL "J2: $J_N2 member(s) are named at a registered site and not by the owner. A member is added at the owner, which is the one place it is admitted:"
    grep '^FINDING J2 ' <<<"$out" | awk '{ $1 = ""; $2 = ""; sub(/^  /, ""); printf "      %s\n", $0 }'
  fi
  if [ "${J_N3:-0}" -eq 0 ]; then
    PASS "J3: no engine file writes more than one member of a registered enumeration in one paragraph without a row — $J_NSCAN file(s), $J_NPAR paragraph(s) read, for the $J_NREAD of $J_NID enumeration(s) read. The zero is a measurement: the arms below fire on a planted repeat and on a row removed while its repeat stands"
  else
    FAIL "J3: $J_N3 paragraph(s) write more than one member of a registered enumeration, as code spans, in a file that carries no row for it. This is a reading of tokens. Where the paragraph repeats the enumeration, add a site row in this commit or word it so it does not repeat the members — taking the code spans off is not a remedy. Where it belongs to another enumeration that shares the tokens, reconsider those tokens or the registration. A row is never removed to clear a red:"
    grep '^FINDING J3 ' <<<"$out" | awk '{ m = $0; sub(/^FINDING J3 [^ ]+ [^ ]+ [^ ]+ [^ ]+ /, "", m); printf "      %s  %s line %s  %s member(s) in one paragraph: %s\n", $3, $4, $5, $6, m }'
  fi
  return 0
}

j_assert "$ROOT" "$WORK/list.real"
for c in J0 J1 J2 J3; do echo "$c" >> "$SURF_LOG"; done

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "$CH_SIZE_LETTER — the size fence: every tracked markdown file that owes a row is held to its byte ceiling"
# ═════════════════════════════════════════════════════════════════════════════════
# size_assert <root> <md-list> <all-list> — the size group's verdicts over one tree, on h_assert's
# shape: ONE function that runs the extractor itself, so group MD can register it — with
# ch_scan_size removed it reports exactly one FAIL and no PASS. Every code is composed from
# CH_SIZE_LETTER and never written here. THE MEASUREMENT STATE is decided once, on group G's rule:
# the scan is a measurement only when the classification read a file and declared itself measured,
# the fence was read and compared, and no not-a-measurement finding came back. An unrun extractor
# resolves to the LOUD answer, and there nothing below prints a counter. The SZ_* values it leaves
# are the summary line's; it is called in this shell once, for the tracked tree, and everywhere
# else inside a probe subshell.
size_assert() {
  local out L="$CH_SIZE_LETTER"
  out="$(ch_scan_size "$1" "$2" "$3")"
  SZ_NFILE="$(awk '$1 == "DENOM" && $2 == "CLASS" { print $3 }' <<<"$out")"
  SZ_NPAR="$(awk '$1 == "DENOM" && $2 == "CLASS" { print $4 }' <<<"$out")"
  SZ_NUNCL="$(awk '$1 == "DENOM" && $2 == "CLASS" { print $5 }' <<<"$out")"
  SZ_MEAS="$(awk '$1 == "DENOM" && $2 == "CLASS" { print $7 }' <<<"$out")"
  SZ_NROW="$(awk '$1 == "DENOM" && $2 == "SIZE" { print $3 }' <<<"$out")"
  SZ_NOWED="$(awk '$1 == "DENOM" && $2 == "SIZE" { print $4 }' <<<"$out")"
  SZ_NHELD="$(awk '$1 == "DENOM" && $2 == "SIZE" { print $5 }' <<<"$out")"
  SZ_NUNOWED="$(awk '$1 == "DENOM" && $2 == "SIZE" { print $6 }' <<<"$out")"
  SZ_NFR="$(awk '$1 == "DENOM" && $2 == "SIZE" { print $7 }' <<<"$out")"
  SZ_N0="$(n_code "$out" "${L}0")"; SZ_N1="$(n_code "$out" "${L}1")"; SZ_N2="$(n_code "$out" "${L}2")"
  SZ_N3="$(n_code "$out" "${L}3")"; SZ_N4="$(n_code "$out" "${L}4")"; SZ_N5="$(n_code "$out" "${L}5")"
  SZ_N6="$(n_code "$out" "${L}6")"; SZ_N7="$(n_code "$out" "${L}7")"; SZ_N8="$(n_code "$out" "${L}8")"
  SZ_WHY="$(awk -v c="${L}0" '$1 == "FINDING" && $2 == c { $1 = ""; $2 = ""; sub(/^ +/, ""); print }' <<<"$out")"
  [ -n "$SZ_WHY" ] || SZ_WHY='the extractor printed no result'
  if [ "${SZ_NFILE:-0}" -gt 0 ] && [ "${SZ_MEAS:-0}" = "1" ] && [ -n "$SZ_NROW" ] && [ "${SZ_N0:-1}" -eq 0 ]; then SZ_MEASURED=1; else SZ_MEASURED=0; fi

  if [ "$SZ_MEASURED" -ne 1 ]; then
    printf '  SURFACE: NOT-EVALUATED — %s — this is not a clean result\n' "$SZ_WHY"
    FAIL "${L}0: the size group is NOT a measurement on this run — $SZ_WHY. A zero here is an unreadable declaration, an absent or rowless size fence or a listing that read no markdown, never a tree inside its ceilings, so every other verdict of this group is withheld: a comparison with one side unread would report every file as over its ceiling, or none"
    return 0
  fi

  printf '  SURFACE: %s tracked markdown file(s) classified by the rule of %s § 4 over %s parameter row(s) from its `%s` fence — %s; %s file(s) owing a row against %s row(s) in the `%s` fence in %s.\n' \
    "$SZ_NFILE" "$CH_SIZE_PARAM_DOC" "$SZ_NPAR" "$CH_SIZE_PARAM_TAG" \
    "$(awk '$1 == "TALLY" { printf "%s%s %s", s, $2, $3; s = ", " }' <<<"$out")" \
    "$SZ_NOWED" "$SZ_NROW" "$CH_SIZE_TAG" "$CH_SIZE_DOC"
  awk '$1 == "UNOWED" { printf "    UNOWED: %s %s %s\n", $2, $3, $4 }' <<<"$out"
  PASS "${L}0: the classification read $SZ_NFILE tracked markdown file(s) against $SZ_NPAR parameter row(s) from the \`$CH_SIZE_PARAM_TAG\` fence in $CH_SIZE_PARAM_DOC, and the \`$CH_SIZE_TAG\` fence in $CH_SIZE_DOC carries $SZ_NROW row(s), so every verdict below is a measurement. Arms CTL-SIZE-NO-PARAMETERS and CTL-SIZE-NO-FENCE remove each side and require this to fail"

  if [ "${SZ_N1:-0}" -eq 0 ]; then
    PASS "${L}1: no file exceeds its row — $SZ_NHELD of the $SZ_NOWED file(s) owing a row held to one of $SZ_NROW row(s). The zero is a measurement: arm CTL-SIZE-OVER sets a row one byte under its file's size and requires it to be found, and arm CTL-SIZE-AT-CEILING requires a file at exactly its row to pass"
  else
    FAIL "${L}1: $SZ_N1 file(s) exceed their row in the \`$CH_SIZE_TAG\` fence in $CH_SIZE_DOC. A row is raised only on purpose, in a change that says why, to the value CH_EMIT=growth prints beside the file — or the file is cut back under its row:"
    grep "^FINDING ${L}1 " <<<"$out" | awk '{ printf "      %s: %s byte(s) against a row of %s\n", $5, $3, $4 }'
  fi

  if [ "${SZ_N2:-0}" -eq 0 ]; then
    PASS "${L}2: every one of the $SZ_NOWED file(s) that owe a row has one. The zero is a measurement: arm CTL-SIZE-OWED-NO-ROW removes a row and requires it to be found, and the lookalike arms plant a file below its floor, a pinned one and a release log, none of which owes a row"
  else
    FAIL "${L}2: $SZ_N2 file(s) owe a row and have none — each is classed by the rule of $CH_SIZE_PARAM_DOC § 4 into a class whose instrument is row or constant, and is at or above that class's floor. Add the row CH_EMIT=growth prints for it, in the change that made it owe one:"
    grep "^FINDING ${L}2 " <<<"$out" | awk '{ printf "      %s: %s, %s byte(s) against a floor of %s\n", $6, $3, $4, $5 }'
  fi

  if [ "${SZ_N3:-0}" -eq 0 ]; then
    PASS "${L}3: every one of the $SZ_NROW row(s) names a tracked markdown file once, with a whole number for its ceiling. Arms CTL-SIZE-ABSENT-ROW, CTL-SIZE-NOT-A-NUMBER and CTL-SIZE-REPEATED-ROW plant one of each, and arm CTL-SIZE-UNOWED-ROW requires a row for a file that owes none to be reported and not failed"
  else
    FAIL "${L}3: $SZ_N3 row(s) in the \`$CH_SIZE_TAG\` fence in $CH_SIZE_DOC cannot hold a file to a ceiling — a path the tree does not hold, a ceiling that is not a whole number, or a path written twice. Correct or remove the row in the change that moved the file:"
    grep "^FINDING ${L}3 " <<<"$out" | awk '{ printf "      %s: %s (ceiling %s)\n", $5, $3, $4 }'
  fi

  if [ "${SZ_N4:-0}" -eq 0 ]; then
    PASS "${L}4: every one of the $SZ_NFILE tracked markdown file(s) is reached by a clause of the rule. The zero is a measurement: arm CTL-SIZE-ORPHAN plants a file nothing names and requires it to be found, and arm CTL-SIZE-RETRO holds this reading of the rule to the classification recorded at the commit that declared it"
  else
    FAIL "${L}4: $SZ_N4 tracked markdown file(s) are reached by no clause of the rule in $CH_SIZE_PARAM_DOC § 4 — nothing loads them, nothing cites them, and no reader is named for them. Name each where it is read, or remove it:"
    grep "^FINDING ${L}4 " <<<"$out" | awk '{ printf "      %s (%s byte(s))\n", $4, $3 }'
  fi

  if [ "${SZ_N5:-0}" -eq 0 ]; then
    PASS "${L}5: every class whose instrument is row or constant holds at least one tracked markdown file. The zero is a measurement: arm CTL-SIZE-EMPTY-CLASS empties one and requires it to be found"
  else
    FAIL "${L}5: $SZ_N5 class(es) whose instrument is row or constant hold no tracked markdown file — an instrument with nothing to hold is a declaration the tree no longer meets, or a rule that no longer reaches its files:"
    grep "^FINDING ${L}5 " <<<"$out" | awk '{ printf "      %s (%s)\n", $3, $4 }'
  fi

  if [ "${SZ_N6:-0}" -eq 0 ]; then
    PASS "${L}6: no file the rule classes first-read exceeds CH_FIRST_READ_CEILING — $SZ_NFR such file(s) against the constant $CH_FIRST_READ_CEILING. The zero is a measurement: arm CTL-SIZE-OVER-CONSTANT writes the first-verb file one byte over the constant and requires it to be found, and arm CTL-SIZE-AT-CONSTANT requires a file at exactly the constant to pass"
  else
    FAIL "${L}6: $SZ_N6 file(s) the rule classes first-read exceed CH_FIRST_READ_CEILING ($CH_FIRST_READ_CEILING bytes). The first-verb read is raised only by an edit to that constant, in a reviewed diff, with the file's row moved to the same value in the same change — or the file is cut back under it:"
    grep "^FINDING ${L}6 " <<<"$out" | awk '{ printf "      %s: %s byte(s) against the constant %s\n", $5, $3, $4 }'
  fi

  if [ "${SZ_N7:-0}" -eq 0 ]; then
    PASS "${L}7: the row of every file the rule classes first-read equals CH_FIRST_READ_CEILING — $SZ_NFR such file(s) against the constant $CH_FIRST_READ_CEILING, so the row and the constant name one ceiling. The zero is a measurement: arms CTL-SIZE-ROW-ABOVE-CONSTANT and CTL-SIZE-ROW-BELOW-CONSTANT move the row off the constant in each direction and require it to be found"
  else
    FAIL "${L}7: $SZ_N7 row(s) for a file the rule classes first-read differ from CH_FIRST_READ_CEILING ($CH_FIRST_READ_CEILING bytes). That row is held equal to the constant: a re-pin of it writes the constant to the same value in the same change, re-derived as the file's size plus its class headroom, and a row moved alone is this finding:"
    grep "^FINDING ${L}7 " <<<"$out" | awk '{ printf "      %s: a row of %s against the constant %s\n", $5, $3, $4 }'
  fi

  if [ "${SZ_N8:-0}" -eq 0 ]; then
    PASS "${L}8: no file is classified only by its own row — the rule run again over the same $SZ_NFILE file(s) with the \`$CH_SIZE_TAG\` fence's lines taken out of $CH_SIZE_DOC leaves none of them unclassified that the first run classified. The zero is a measurement: arm CTL-SIZE-ORPHAN-WITH-ROW gives a file nothing names a row and requires it to be found"
  else
    FAIL "${L}8: $SZ_N8 file(s) are classified only because their own row in the \`$CH_SIZE_TAG\` fence cites them — take the row out and nothing names them. A row is not a citation: name each where it is read, or remove the file and its row:"
    grep "^FINDING ${L}8 " <<<"$out" | awk '{ printf "      %s (%s byte(s))\n", $4, $3 }'
  fi
  return 0
}

SZ_MEASURED=0; SZ_WHY='the group did not run'
ch_list_real "$ROOT" > "$WORK/list.size.md"
ch_list_h_real "$ROOT" > "$WORK/list.size.all"
size_assert "$ROOT" "$WORK/list.size.md" "$WORK/list.size.all"
for c in 0 1 2 3 4 5 6 7 8; do echo "${CH_SIZE_LETTER}$c" >> "$SURF_LOG"; done

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "CTL — the control arms: a fixture tree built on every run, plus the real regressions whose ids end -RETRO"
# ═════════════════════════════════════════════════════════════════════════════════
# Each arm plants ONE defect and requires the SAME extractor that graded the tree above to
# report it. The specificity arms plant a lookalike and require silence. Without both
# polarities a green above is indistinguishable from a probe that cannot fire.

ctl_mk() {  # ctl_mk <name> — a fixture root, returns its path on stdout
  local d="$WORK/fx/$1"
  mkdir -p "$d/reference/adr" "$d/examples/demo" "$d/docs"
  printf '%s\n' "$d"
}
ctl_fence() {  # ctl_fence <root> <row...> — write the declaring document
  local d="$1"; shift
  { printf '# Fixture architecture document\n\n## 10. Migration Sequence\n\n'
    printf '```%s\n' "$CH_FENCE_TAG"
    printf '# sites  path\n'
    local r; for r in "$@"; do printf '%s\n' "$r"; done
    printf '```\n'
  } > "$d/$CH_FENCE_DOC"
}
ctl_list() { ch_list_dir "$1" > "$WORK/list.fx"; printf '%s\n' "$WORK/list.fx"; }
ctl_arm()  { echo "$1" >> "$ARM_LOG"; }

ctl_mustfire() {  # ctl_mustfire <label> <code> <output> <what-was-planted> [<expected-n>]
  local label="$1" code="$2" out="$3" what="$4" want="${5:-}"
  ctl_arm "$code"
  local n; n="$(n_code "$out" "$code")"
  if [ "$n" -eq 0 ]; then
    FAIL "$label: MUST FIRE — $what, and the extractor reported no $code. A code with no arm behind it is a check indistinguishable from one that cannot fire"
  elif [ -n "$want" ] && [ "$n" -ne "$want" ]; then
    FAIL "$label: MUST FIRE $want time(s) — $what, and the extractor reported $code $n time(s). The arity is the assertion here, not merely the firing"
  else
    PASS "$label: $code fired ($n) — $what"
  fi
}
ctl_mustnot() {  # ctl_mustnot <label> <code> <output> <what-was-planted>
  local label="$1" code="$2" out="$3" what="$4"
  if has_code "$out" "$code"; then
    FAIL "$label: MUST NOT FIRE — $what, and the extractor reported $code anyway. The gate cannot tell a sound construct from a defect"
  else
    PASS "$label: $code stayed silent — $what"
  fi
}

# ── A ────────────────────────────────────────────────────────────────────────────
D="$(ctl_mk a1)"
printf 'one\n' > "$D/docs/decisions-index.md"
printf 'See decisions-index.md for the list.\n' > "$D/reference/adr/ADR-900-fixture.md"
ctl_fence "$D" '1  reference/adr/ADR-900-fixture.md'
O="$(ch_scan_a "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-A1" A1 "$O" "a bare \`decisions-index.md\` is cited from an ADR while the file's only home is \`docs/decisions-index.md\`" 1

D="$(ctl_mk a1spec)"
printf 'one\n' > "$D/docs/decisions-index.md"
printf 'one\n' > "$D/docs/twin.md"
printf 'one\n' > "$D/reference/twin.md"
printf 'See docs/decisions-index.md and twin.md for the list.\n' > "$D/reference/adr/ADR-900-fixture.md"
ctl_fence "$D" '1  reference/adr/ADR-900-fixture.md'
O="$(ch_scan_a "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-A1-SPEC" A1 "$O" "the same basename is written QUALIFIED, and a second bare basename resolves TWO ways so no qualification is mechanical"

D="$(ctl_mk a1tbl)"
printf 'one\n' > "$D/docs/decisions-index.md"
printf '| `docs/` | `decisions-index.md` — the index |\n' > "$D/reference/adr/ADR-900-fixture.md"
ctl_fence "$D" '1  reference/adr/ADR-900-fixture.md'
O="$(ch_scan_a "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-A1-TBL" A1 "$O" "the citation is a table row whose adjacent cell carries the directory — the row cites by parts, which is correct usage"

D="$(ctl_mk a1fence)"
printf 'one\n' > "$D/docs/decisions-index.md"
printf 'Example:\n\n```\nSee decisions-index.md here.\n```\n' > "$D/reference/adr/ADR-900-fixture.md"
ctl_fence "$D" '1  reference/adr/ADR-900-fixture.md'
O="$(ch_scan_a "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-A1-FENCE" A1 "$O" "the bare basename sits inside a fenced code block, where it is sample text rather than a citation"

# No ctl_fence here, deliberately: this arm asserts an EMPTY home map, and the fence document
# lives at reference/data-architecture.md — writing it would itself be a directory-qualified
# markdown file and would populate the very map this arm requires to be empty. Group A reads
# no fence, so the fixture correctly carries none.
#
# The fixture CITES a basename, and one with no home, so the extractor reads one file and one
# citation over an empty home map: of A0's three conditions only the empty home map holds, and a
# fire isolates it. So the arm reads A0's own operands before its verdict, and a fire through any
# other path FAILs naming that path — the path list read as home rows reads files=0, and a fixture
# that lost its citation reads citations=0. A missing operand reads as unparsed, never as zero.
a0_pos() { [[ "$1" =~ ^[1-9][0-9]*$ ]]; }
D="$(ctl_mk a0)"
printf 'See notes.md for the list.\n' > "$D/README.md"
O="$(ch_scan_a "$D" "$(ctl_list "$D")")"
ctl_arm A0
A0_N="$(n_code "$O" A0)"
A0_OPS="$(awk '$1 == "FINDING" && $2 == "A0" {
  f = "unparsed"; c = "unparsed"; h = "unparsed"
  for (i = 3; i <= NF; i++) {
    split($i, kv, "=")
    if (kv[1] == "files") f = kv[2]; else if (kv[1] == "citations") c = kv[2]; else if (kv[1] == "homes") h = kv[2]
  }
  print f, c, h; exit }' <<<"$O")"
A0_F="unparsed"; A0_C="unparsed"; A0_H="unparsed"
[ -n "$A0_OPS" ] && read -r A0_F A0_C A0_H <<<"$A0_OPS"
if [ "$A0_N" -ne 1 ]; then
  FAIL "CTL-A0: MUST FIRE once — a fixture whose only markdown file sits at the ROOT and cites a basename with no home, and the extractor reported A0 $A0_N time(s). It did not fire, or fired more than once"
elif ! a0_pos "$A0_F"; then
  FAIL "CTL-A0: A0 fired with files=$A0_F — the path list was read as home rows rather than as files, so the fire came through an empty walk and not through the empty home map this arm names"
elif ! a0_pos "$A0_C"; then
  FAIL "CTL-A0: A0 fired with citations=$A0_C — the fixture no longer carries its citation, so a fire is over-determined and no longer isolates the home-map limb"
elif [ "$A0_H" != 0 ]; then
  FAIL "CTL-A0: A0 fired with homes=$A0_H — the home map is not empty, so the fixture no longer builds the state this arm names"
else
  PASS "CTL-A0: A0 fired once with files=$A0_F citations=$A0_C homes=0 — an empty home map over a non-empty, citing file list is the sole cause, the state A0 refuses to report as clean, which is what makes the real tree's green a measurement"
fi
ch_scan_a "$ROOT" "$WORK/list.real" > /dev/null   # restore homes.tsv for any later reader

# ── B ────────────────────────────────────────────────────────────────────────────
D="$(ctl_mk b1)"
printf 'See foo/bar.md:42 and scripts/publish-trip-site.sh:1180 for the detail.\n' > "$D/docs/notes.md"
ctl_fence "$D" '1  docs/notes.md'
O="$(ch_scan_b "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-B1" B1 "$O" "two path:line locators are planted on ONE line — the arity is asserted, so a scanner that stops at the first match on a line is caught" 2

D="$(ctl_mk b1spec)"
printf 'See ADR-007 4 row 10, released in v0.17.0, at https://example.com:8080/x.md:1 in a URL.\n' > "$D/docs/notes.md"
ctl_fence "$D" '1  docs/notes.md'
O="$(ch_scan_b "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-B1-SPEC" B1 "$O" "a section address, a version string and a URL carrying a port are each shaped like a locator and are none"

# CTL-B1-WIDE — the arm that measures the DECLARED SCOPE BOUNDARY itself, in both directions
# at once. The fixture carries only code-spanned locators, which is the form this corpus
# actually writes. B1 must not see them (that is the declared narrowness) and the DENOM's wide
# field must (that is what makes the out-of-scope figure a measurement). One comparison asserts
# both: a wide count that merely echoed `hits`, or a second copy of B1's own pattern, cannot be
# greater than it on this input. It registers NO arm code — it emits no finding and asserts no
# code — so the group-Y inventory is unchanged by it.
D="$(ctl_mk b1wide)"
printf 'Declared at `scripts/publish-trip-site.sh`:2232, contract `reference/x.md`:**1924**.\n' > "$D/docs/notes.md"
ctl_fence "$D" '1  docs/notes.md'
O="$(ch_scan_b "$D" "$(ctl_list "$D")")"
BW_NARROW="$(n_code "$O" B1)"
BW_WIDE="$(awk '$1 == "DENOM" { print $4 }' <<<"$O")"
if [ "${BW_WIDE:-0}" -gt "${BW_NARROW:-0}" ]; then
  PASS "CTL-B1-WIDE: the scope boundary is a measurement in both directions — two code-spanned locators are planted, B1's in-scope pattern reports $BW_NARROW of them and the out-of-scope measurement reports $BW_WIDE. The strict inequality is the assertion: it convicts B1's declared blindness to the delimiter AND proves the wider loop is not an echo of the narrower one"
else
  FAIL "CTL-B1-WIDE: the out-of-scope measurement reported $BW_WIDE against B1's $BW_NARROW on a fixture carrying ONLY code-spanned locators. Without a strict inequality here the figure reported beside B1's verdict cannot be told from a copy of B1's own pattern, and the scope note it supports would be unfounded"
fi

# CTL-B0 — the must-fire arm for B0's surface fields. The list is written by hand, because the
# lister reads the directory and so can never name a file that is not there: it carries one real
# two-line file and one path that does not exist. The walk must count exactly that one path
# unreadable and exactly the real file's two lines read, so a count that ignored a failed open, or
# that counted every listed file as read, cannot look like this. Like CTL-B1-WIDE it asserts no
# finding code and is written without ctl_mustfire, so group Y's inventory is unchanged by it.
# GROUP MD OPT-OUT for B0 and CTL-B0, declared per clause 6 rather than left silent. The subject
# of both is the walk inside the GENERATED b.awk, not a shell function, and both arms are written
# inline, so md_flips, which removes a function and re-runs one, has nothing to remove and nothing
# to re-run. The compensating positive control is the mutation each was observed red under at its
# real call site: B0 FAILs, and B1 is withheld, when group B's real walk is pointed at a root that
# does not exist and when one path that does not exist is added to its list; CTL-B0 FAILs when the
# walk stops counting a failed open, when it stops adding the lines it read, and when DENOM stops
# carrying those two fields.
D="$(ctl_mk b0)"
printf 'A line with nothing to find.\nAnother.\n' > "$D/docs/notes.md"
printf 'docs/notes.md\ndocs/listed-and-absent.md\n' > "$WORK/list.b0"
O="$(ch_scan_b "$D" "$WORK/list.b0")"
B0_UNREAD="$(awk '$1 == "DENOM" { print $5 }' <<<"$O")"
B0_LINE="$(awk '$1 == "DENOM" { print $6 }' <<<"$O")"
if [ "${B0_UNREAD:-0}" -eq 1 ] && [ "${B0_LINE:-0}" -eq 2 ]; then
  PASS "CTL-B0: over a list naming one readable two-line file and one path that does not exist, the walk counts exactly $B0_UNREAD file unreadable and exactly $B0_LINE line(s) read, so the fields B0 grades measure a failed open rather than echoing the list"
else
  FAIL "CTL-B0: over a list naming one readable two-line file and one path that does not exist, the walk counted ${B0_UNREAD:-no} file(s) unreadable and ${B0_LINE:-no} line(s) read rather than 1 and 2 — B0 cannot tell a walk that read the tree from one that read nothing"
fi

# ── C ────────────────────────────────────────────────────────────────────────────
ctl_c_doc() {  # ctl_c_doc <root> <relpath> <body...>
  local d="$1" rel="$2"; shift 2
  mkdir -p "$(dirname "$d/$rel")"
  printf '# Fixture\n\n' > "$d/$rel"
  local l; for l in "$@"; do printf '%s\n\n' "$l" >> "$d/$rel"; done
}

D="$(ctl_mk c1)"
ctl_c_doc "$D" docs/notes.md \
  'The guard walks 12 files.' 'It grades 9 rows.' 'Three templates carry the marker.'
ctl_fence "$D" '2  docs/notes.md'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustfire "CTL-C1" C1 "$O" "a declared path carries THREE basis-free assertions against a row of two — the second-instance case an allowlist cannot see, and the case four of this defect's recurrences actually took" 1

D="$(ctl_mk c2)"
ctl_c_doc "$D" docs/notes.md 'The guard walks 12 files.'
ctl_fence "$D" '2  docs/notes.md'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustfire "CTL-C2" C2 "$O" "a declared path carries ONE assertion against a row of two — a deletion whose row was not updated, which a floor could not see" 1

D="$(ctl_mk c3)"
ctl_c_doc "$D" docs/notes.md 'The guard walks 12 files.'
ctl_c_doc "$D" docs/clean.md 'The guard walks the corpus.'
ctl_fence "$D" '1  docs/clean-other.md'
printf 'placeholder\n' > "$D/docs/clean-other.md"
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustfire "CTL-C3" C3 "$O" "a path absent from the fence carries an assertion — a clean file went dirty" 1

D="$(ctl_mk c4)"
ctl_c_doc "$D" docs/notes.md 'The guard walks the corpus.'
ctl_fence "$D" '3  docs/deleted.md'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustfire "CTL-C4" C4 "$O" "a fence row names a path that no longer exists — the fence rotted, and nothing else in the suite would say so" 1

D="$(ctl_mk c0)"
ctl_c_doc "$D" docs/notes.md 'The guard walks the corpus.'
ctl_fence "$D"
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustfire "CTL-C0" C0 "$O" "the fence is present and carries ZERO rows — an empty declaration asserts nothing, and every comparison behind it would be vacuously green" 1

# CTL-C0-SPLIT — the comparator's own input split, driven directly through cmp.awk with an EMPTY
# declaration and ONE observation row whose fields are tab-separated. The comparator must report
# the empty fence and nothing else. The row is tab-bearing on purpose: c.awk writes its COUNT rows
# space-separated, and that spelling hides a split that reads the observations as declaration rows
# — CTL-C0 above stays green under either split, so this arm is the one that can tell them apart.
ctl_arm C0
: > "$WORK/c0split-dec.tsv"
printf 'COUNT\tdocs/x.md\t2\n' > "$WORK/c0split-obs.txt"
O="$(awk -v root="$WORK/fx/c0split" -v tag="$CH_FENCE_TAG" -v DECFILE="$WORK/c0split-dec.tsv" \
         -f "$WORK/cmp.awk" "$WORK/c0split-dec.tsv" "$WORK/c0split-obs.txt")"
C0S_N="$(n_code "$O" C0)"
C0S_ALL="$(awk '$1 == "FINDING" { n++ } END { print n + 0 }' <<<"$O")"
if [ "$C0S_N" -ne 1 ]; then
  FAIL "CTL-C0-SPLIT: MUST FIRE once — an empty declaration beside one tab-bearing observation row, and the comparator reported C0 $C0S_N time(s) [$(awk '$1 == "FINDING" { printf "%s ", $2 }' <<<"$O")]. That is the answer of a split reading the observations as declaration rows, under which an unreadable or empty fence is not reported as one"
elif [ "$C0S_ALL" -ne 1 ]; then
  FAIL "CTL-C0-SPLIT: the comparator reported C0 beside $((C0S_ALL - 1)) other finding(s) [$(awk '$1 == "FINDING" { printf "%s ", $2 }' <<<"$O")] over an empty declaration — it compared observations against a fence that yielded nothing"
else
  PASS "CTL-C0-SPLIT: an empty declaration beside one tab-bearing observation row reports the empty fence and nothing else — the comparator splits its two inputs by file, so no observation is read as a declaration row"
fi

# CTL-C-WRAP — the motivating defect, wrapped across a line break exactly as it shipped.
# The break falls BEFORE the cardinal, between `all` and `twelve`, so `twelve places` lands
# intact on the second line. That is the shape the defect took, which is why the fixture is
# kept verbatim — but it does NOT discriminate on the unit: a line-anchored reader grades
# the second line on its own, finds the pair adjacent there, and fires too. The arm that
# discriminates is CTL-C-WRAP-PAIR below; this one holds the historical shape.
D="$(ctl_mk cwrap)"
mkdir -p "$D/docs"
{ printf '# Fixture\n\n'
  printf '  All three now carry the prefix, so this document names that file one way in all\n'
  printf '  twelve places. No decision is changed.\n'
} > "$D/docs/notes.md"
ctl_fence "$D" '0  docs/notes.md'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustfire "CTL-C-WRAP" C1 "$O" "the sentence is WRAPPED, with the break before the cardinal exactly as the motivating defect shipped it — the historical shape, graded whole; the pair lands together on the second line, so the unit-discrimination is CTL-C-WRAP-PAIR's assertion and not this one's" 1

# CTL-C-WRAP-PAIR — the same defect with the break moved BETWEEN the cardinal and its noun,
# which is the position that makes the unit observable. `twelve` ends one line and `places`
# begins the next, so a line-anchored reader grades a cardinal governing nothing and a noun
# governed by nothing, and returns clean. The shipped reader joins the continuation before
# grading and fires. Nothing else about the two implementations differs, so this arm's
# verdict is a measurement OF THE UNIT rather than of the exemption ladder around it.
D="$(ctl_mk cwrappair)"
mkdir -p "$D/docs"
{ printf '# Fixture\n\n'
  printf '  This document now names that same file one way in all twelve\n'
  printf '  places. No decision is changed.\n'
} > "$D/docs/notes.md"
ctl_fence "$D" '0  docs/notes.md'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustfire "CTL-C-WRAP-PAIR" C1 "$O" "the cardinal and its noun sit on OPPOSITE SIDES of a line break — a line-anchored reading of this identical rule reports this fixture clean, so this is the arm that tells the sentence unit from the line" 1

D="$(ctl_mk cf1)"
ctl_c_doc "$D" docs/notes.md 'Probed at `326a2a1`, the commit this record sits on: across all 121 tracked files, 0 occurrences.'
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-F1" C3 "$O" "the assertion names the commit it was probed at — an F1 anchored measurement is frozen to a point in history and cannot go stale, and flagging it would turn the gate red on content that is right"

D="$(ctl_mk cf2)"
mkdir -p "$D/docs"
{ printf '# Fixture\n\n'
  printf '<!-- surface: derived — regenerate by running the suite -->\n'
  printf 'The guard walks 12 files.\n'
  printf '<!-- /surface -->\n'
} > "$D/docs/notes.md"
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-F2" C3 "$O" "the assertion sits inside an F2 derived region, regenerated from its source on every run, so there is nothing for anyone to maintain"

D="$(ctl_mk cf3)"
ctl_c_doc "$D" docs/notes.md 'The forms carry 36 bullets + `Name` + `Applies to` = 38 labelled fields.'
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-F3" C3 "$O" "the sentence writes out its own arithmetic — an F3 reconciled rule moves a countable that can be re-derived rather than invalidating one that cannot"

D="$(ctl_mk cdet)"
ctl_c_doc "$D" docs/notes.md 'It dispatches no agent.' 'One row per key.' 'Both files are read.'
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-DET" C3 "$O" "\`no\`, \`one\` and \`both\` are DETERMINERS here and not counts — they carry most of a naive cardinal probe's hits, and admitting them is what drops such a probe to roughly one true positive in ten"

D="$(ctl_mk cthr)"
ctl_c_doc "$D" docs/notes.md 'Minimum 30 entries per traveler.' 'At least 4 rows are required.'
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-THR" C3 "$O" "a threshold is a requirement, not a census — nothing about the tree makes it true or false, so it cannot go stale"

D="$(ctl_mk cloc)"
ctl_c_doc "$D" docs/notes.md 'See section 4 row 10 and step 3 for the detail.'
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-LOC" C3 "$O" "a locator is an address — the cardinal names a position and not a population"

D="$(ctl_mk cpast)"
ctl_c_doc "$D" docs/notes.md 'The suite was 12 files before the split.' 'Three groups were removed.'
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-PAST" C3 "$O" "an F1' past-tense claim describes a state that WAS, which is not an assertion about the tree as it stands"

# ── the VALUE-TOKEN arms: year, price and version ────────────────────────────────
# Before these, the year/price/version exemption was the ONE class of the ladder's eight with
# no control arm at all — F1, F2, F3, determiners, threshold, locator and past-tense each
# carry a CTL-C-SPEC-* arm and this one carried none, which is how it stayed sentence-scoped
# against its own justification without any arm going red.
#
# GROUP MD OPT-OUT, declared per clause 6 rather than left silent. The subject of all six arms
# below is an awk function inside the GENERATED c.awk, not a shell function, so `unset -f` is
# inapplicable and md_flips has nothing to remove; registering them would grade the oracle
# rather than the assertion. The compensating positive control is the executed mutation matrix
# recorded in the card — each arm below was observed red under a named mutation of its own
# subject at its real call site, including an ADDITION-only mutation that leaves every existing
# rule in place. An unregistered arm with no stated opt-out is what clause 6 forbids; this is
# the statement.

# CTL-C-SPEC-YEAR-ANCHOR — the F1 DATE half.
D="$(ctl_mk cyanch)"
ctl_c_doc "$D" docs/notes.md 'Measured in 2026-09, the guard walks 12 files.'
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-YEAR-ANCHOR" C3 "$O" "the sentence names the DATE the count was probed at — the F1 date half. The fixture is MONTH-granular ON PURPOSE and simplifying it to a full date silently re-opens the hole: a YYYY-MM-DD date survives the normalisation as an eight-character all-hex token exempt_f1's sha arm cannot tell from a commit, so a day-granular fixture would pass with exempt_f1date deleted. Stripped, YYYY-MM is six characters and falls below that arm's seven-character floor, so only exempt_f1date can carry this silence"

# CTL-C-SPEC-YEAR-TOKEN — the discriminating arm for is_year itself.
D="$(ctl_mk cytok)"
ctl_c_doc "$D" docs/notes.md 'The 2026 workflows run on every push.'
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-YEAR-TOKEN" C3 "$O" "a year sits immediately before a corpus noun — it is a value that happens to be a numeral, never a cardinal governing that noun, and this is the arm that says so"

# CTL-C-YEAR-UNRELATED — the COMPLEMENT arm for the year narrowing, and the one an
# addition-blind rule-presence check could not supply: re-adding a sentence-scoped year clause
# leaves every existing rule present and still turns this arm red.
D="$(ctl_mk cyunrel)"
ctl_c_doc "$D" docs/notes.md \
  'The 2026 season is busy and the guard walks 12 files.' \
  'Each of the ten files in `examples/tokyo-2026/` is pinned by hash.' \
  'The tree holds 198,329 bytes across the 2 bearer files.'
ctl_fence "$D" '0  docs/notes.md'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustfire "CTL-C-YEAR-UNRELATED" C1 "$O" "three basis-free counts each sit beside a year that anchors nothing — one in ordinary prose, one inside a PATH, and one inside a larger numeral (198,329 collapses to 198329, which carries 1983) — and a sentence-scoped year exemption admits all three" 1

# CTL-C-SPEC-PRICE-TOKEN — price carries the IDENTICAL token-scoping as the year, so it carries
# its own arm. The fixture uses a price with a MINOR part, because that is the only part of a
# price that is a bare numeral: `$12.50` normalises to `money12 50`, and the `money12` head was
# never a subject, so a whole-currency fixture would pass with the scoping deleted.
D="$(ctl_mk cprtok)"
ctl_c_doc "$D" docs/notes.md 'Each row carries a $12.50 line.'
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-PRICE-TOKEN" C3 "$O" "a price's minor part sits immediately before a corpus noun — a price is a value that happens to be a numeral, exactly as a year is, and the cents are not a count of lines"

# CTL-C-SPEC-VERSION-TOKEN — version's own arm, on the same reasoning and the same shape:
# `v1.2` normalises to `v1 2`, and only the `2` is a bare numeral a subject test can reach.
D="$(ctl_mk cvrtok)"
ctl_c_doc "$D" docs/notes.md 'The v1.2 schema files are pinned by hash.'
ctl_fence "$D" '1  docs/other.md'
ctl_c_doc "$D" docs/other.md 'The guard walks 12 files.'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustnot "CTL-C-SPEC-VERSION-TOKEN" C3 "$O" "a version's minor part sits immediately before a corpus noun — the 2 of v1.2 is part of a version string and never a count of schema files"

# CTL-C-PRICE-VERSION-UNRELATED — the COMPLEMENT arm for both, arity-asserted at 2 so it
# discriminates the two classes separately: if either token-scoping regresses to sentence
# scope, that class's file goes silent, the arity drops to 1, and this arm goes red.
D="$(ctl_mk cpvunrel)"
ctl_c_doc "$D" docs/price.md 'The suite costs $40 to run and the guard walks 12 files.'
ctl_c_doc "$D" docs/version.md 'The v2.1 release ships 12 files.'
ctl_fence "$D" '0  docs/price.md' '0  docs/version.md'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustfire "CTL-C-PRICE-VERSION-UNRELATED" C1 "$O" "a basis-free count sits beside a price in one file and beside a version in the other, and neither value anchors the count — the same widening the year arm carried, in the two classes that kept it. The arity is the assertion: one finding per class, so a regression in either is visible on its own" 2

# CTL-C-SEG — the sentence unit is the assertion, so it is arm-tested directly. A paragraph
# reading merges these two sentences and lets the first one's anchor blind the second.
D="$(ctl_mk cseg)"
mkdir -p "$D/docs"
{ printf '# Fixture\n\n'
  printf 'Probed at `326a2a1`, the tree carried 121 files. The suite now grades 14 rows.\n'
} > "$D/docs/notes.md"
ctl_fence "$D" '0  docs/notes.md'
O="$(ch_compare_c "$D" "$D/$CH_FENCE_DOC" "$(ctl_list "$D")")"
ctl_mustfire "CTL-C-SEG" C1 "$O" "an anchored sentence and a basis-free one sit in the SAME paragraph — the exemption must scope to the sentence that carries it, and a paragraph-flattened reading returns clean here" 1

# CTL-RETRO — the real historical blob. Every other class-C arm tests a fixture this file wrote;
# this one tests the defect the repository actually shipped, at the commit that carried it.
ctl_arm C1
D="$(ctl_mk retro)"
mkdir -p "$D/$(dirname "$CH_RETRO_PATH")"
RETRO_OK=1
git -C "$ROOT" show "$CH_RETRO_REV:$CH_RETRO_PATH" > "$D/$CH_RETRO_PATH" 2>/dev/null || RETRO_OK=0
if [ "$RETRO_OK" -eq 0 ] || [ ! -s "$D/$CH_RETRO_PATH" ]; then
  FAIL "CTL-RETRO: the historical blob at $CH_RETRO_REV is unreachable, so the one arm that tests this detector against a defect this repository actually shipped did not run. This is a hole, not a skip — CI must check out with fetch-depth: 0, and .github/workflows/corpus-hygiene.yml says so"
else
  RETRO_N="$(ch_scan_c "$D" "$(ctl_list "$D")" | awk '$1 == "COUNT" { n += $3 } END { print n + 0 }')"
  RETRO_WRAP="$(ch_scan_c "$D" "$WORK/list.fx" 1 | grep -c 'twelve places' || true)"
  if [ "$RETRO_N" -eq 0 ]; then
    FAIL "CTL-RETRO: MUST FIRE — the extractor found NO basis-free assertion in the revision of $CH_RETRO_PATH that provably contains one. A probe that returns zero on a document known to carry the defect is broken, and this is the exact signature a paragraph-flattened reading produced"
  elif [ "$RETRO_WRAP" -eq 0 ]; then
    FAIL "CTL-RETRO: the extractor found $RETRO_N site(s) in the historical revision but NONE of them is the wrapped \"twelve places\" instance this arm exists for — it is firing on something else, so the regression is not the one being witnessed"
  else
    PASS "CTL-RETRO: C1 fired on the real historical revision of $CH_RETRO_PATH — $RETRO_N site(s), including the wrapped \"…one way in all / twelve places\" claim that passed every required check green on the day it shipped. This is the only class-C arm that tests a defect the repository actually carried"
  fi
fi

# ── D ────────────────────────────────────────────────────────────────────────────
# Each fixture is a whole small ADR corpus — a record directory, an index, and where the arm
# needs one a declaring fence — graded by the SAME ch_scan_d that graded the tree above. A
# control running different code would prove nothing about the gate.
ctl_adr_rec() {  # ctl_adr_rec <root> <basename...> — the record files on disk
  local d="$1"; shift
  local b; for b in "$@"; do printf 'A fixture record.\n' > "$d/$CH_ADR_DIR/$b"; done
}
ctl_adr_idx() {  # ctl_adr_idx <root> <basename...> — the index, one row per basename
  local d="$1"; shift
  { printf '# Architecture Decision Records\n\n## Index\n\n'
    printf '| ADR | Title | Status |\n|-----|-------|--------|\n'
    local b n
    for b in "$@"; do
      n="${b#ADR-}"; n="${n%%-*}"
      printf '| [ADR-%s](%s) | Fixture | Accepted |\n' "$n" "$b"
    done
  } > "$d/$CH_ADR_INDEX"
}
ctl_adr_decl() {  # ctl_adr_decl <root> <row...> — append the declaring fence to that index
  local d="$1"; shift
  { printf '\n## Number declarations\n\n'
    printf '```%s\n' "$CH_ADR_TAG"
    printf '# number  reason\n'
    local r; for r in "$@"; do printf '%s\n' "$r"; done
    printf '```\n'
  } >> "$d/$CH_ADR_INDEX"
}
ctl_adr_reg() {  # ctl_adr_reg <root> <row...> — append the register fence to that index
  local d="$1"; shift
  { printf '\n'
    printf '```%s\n' "$CH_ADR_REG_TAG"
    printf '# number  record\n'
    local r; for r in "$@"; do printf '%s\n' "$r"; done
    printf '```\n'
  } >> "$d/$CH_ADR_INDEX"
}

D="$(ctl_mk d1)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-002-beta.md ADR-002-gamma.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-002-beta.md ADR-002-gamma.md
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D1" D1 "$O" "two records carry ONE number and the index keeps a row for each — the exact state two concurrent branches shipped, where the differing filenames leave the merge nothing to conflict on. The arity is the assertion: the collision is graded on the directory AND on the index, so an implementation reading only one surface is caught here rather than after a merge" 2

D="$(ctl_mk d1file)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-002-beta.md ADR-002-gamma.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-002-beta.md
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D1-FILE" D1 "$O" "the DIRECTORY carries two records at one number while the index keeps a single row — the merge resolution that drops a row instead of keeping both, which leaves the collision on disk and the index reading clean" 1

D="$(ctl_mk d1row)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-002-beta.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-002-beta.md ADR-002-gamma.md
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D1-ROW" D1 "$O" "the INDEX carries two rows at one number while the directory carries a single record — the collision graded on the index alone, so neither surface's verdict rests on the other's" 1

D="$(ctl_mk d2)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-003-gamma.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-003-gamma.md
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D2" D2 "$O" "a number inside the span is carried by no record and declared by no row — the lost-number case, which on inspection is indistinguishable from a gap somebody decided to carry" 1

D="$(ctl_mk d2decl)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-003-gamma.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-003-gamma.md
ctl_adr_decl "$D" '002  deliberate-withdrawal'
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-D2-DECL" D2 "$O" "the SAME gap is declared by a row in the fence — the arm that tells a correct gate from a merely strict one, because a gate failing here fails on the live corpus too, where a withdrawn record's number is a permanent and deliberate hole"

D="$(ctl_mk d2reg)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-003-gamma.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-003-gamma.md
ctl_adr_reg "$D" '002  ADR-002-beta.md'
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-D2-REG" D2 "$O" "the SAME hole is named by a row in the register — a number taken on the default branch for a record that has not landed, with a later record landed above it. It is held, not lost, and what that row says about the number is class I's to grade"

D="$(ctl_mk d2regother)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-004-delta.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-004-delta.md
ctl_adr_reg "$D" '002  ADR-002-beta.md'
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D2-REG-OTHER" D2 "$O" "the span has a hole at each of two numbers and the register names only the first — a register row accounts for its own number and for no other, so the hole beside it is still reported. A reader that took any register row as cover for the whole span would be silent here" 1

D="$(ctl_mk d3file)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-002-beta.md
ctl_adr_idx "$D" ADR-001-alpha.md
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D3-FILE" D3 "$O" "a record file exists that no index row names — the direction nothing in this repository compared, and the one that catches a collision whose merge resolution kept a single row" 1

D="$(ctl_mk d3row)"
ctl_adr_rec "$D" ADR-001-alpha.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-002-beta.md
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D3-ROW" D3 "$O" "an index row names a record file that does not exist — the other direction, which a walk starting from the directory cannot see at all" 1

D="$(ctl_mk d4)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-002-beta.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-002-beta.md
ctl_adr_decl "$D" '002  stale-row'
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D4" D4 "$O" "a declared number is OCCUPIED by a record — the gap was filled and the row did not come out, which is how a declaration turns into a standing exemption for whatever next takes that number" 1

D="$(ctl_mk d4span)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-002-beta.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-002-beta.md
ctl_adr_decl "$D" '009  never-reached'
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D4-SPAN" D4 "$O" "a declared number sits OUTSIDE the span — it excepts a gap the sequence does not have, so it asserts nothing today and would silently except a real one the day the sequence reaches it" 1

D="$(ctl_mk d4bad)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-003-gamma.md
ctl_adr_idx "$D" ADR-001-alpha.md ADR-003-gamma.md
ctl_adr_decl "$D" 'ADR-002  written-as-an-identifier'
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D4-BAD" D4 "$O" "a declaring row writes the full identifier where the number belongs — the likeliest authoring slip on this fence, and one that declares nothing while LOOKING like a declaration" 1
ctl_mustfire "CTL-D4-BAD-GAP" D2 "$O" "and the same malformed row does NOT hold its gap open — the number it meant to except is still reported undeclared, so a row that reads like a declaration and is not cannot silently except anything. This is the pair that makes the fence fail-closed rather than fail-quiet" 1

D="$(ctl_mk d0)"
ctl_adr_idx "$D"
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-D0" D0 "$O" "the index carries no row and the directory no record — an empty ADR surface, which is a broken probe or a relocated corpus and must never read as clean numbering" 1
# CTL-SUMMARY-D0 — the same empty surface drives the two lines class D prints, through d_lines, the
# function the real tree's lines go through. The wanted text is written out here, the cause
# included, so a counter that reached either line changes the string: equality is the counter test,
# because a cause may itself hold a numeral.
CTL_SUM_DC="the class-D surface came back empty: no record file was read from $CH_ADR_DIR/, or no index row from $CH_ADR_INDEX"
CTL_SUM_WANT="$(printf '  SURFACE: NOT-EVALUATED — %s — this is not a clean result\nADR-NUMBERING: NOT-EVALUATED — %s — this is not a clean result' "$CTL_SUM_DC" "$CTL_SUM_DC")"
CTL_SUM_L="$(d_lines "$O" surface; d_lines "$O" summary)"
if [ "$CTL_SUM_L" = "$CTL_SUM_WANT" ]; then
  PASS "CTL-SUMMARY-D0: over an empty ADR surface class D's SURFACE line and its ADR-NUMBERING summary line each carry the cause and no counter, so an unmeasured run cannot read as a row of zeros"
else
  FAIL "CTL-SUMMARY-D0: over an empty ADR surface class D's two lines must each read NOT-EVALUATED with the cause and no counter; they printed: $CTL_SUM_L"
fi
# CTL-SUMMARY-STATE — the renderer's two other states. A state outside its set prints NOT-EVALUATED
# and marks the run failed, so it never renders as measured; VACUOUS prints its cause and no counter.
CTL_SUM_X="$(summary_line X bogus c '%s' 1)"
CTL_SUM_B="$(summary_line X bogus c '%s' 1 > /dev/null; printf '%s' "$SUMMARY_BAD")"
CTL_SUM_V="$(summary_line X vacuous c '%s' 1)"
if [ "$CTL_SUM_X" = "X: NOT-EVALUATED — the summary renderer was given the state 'bogus' — this is not a clean result" ] && [ "$CTL_SUM_B" = 1 ] && [ "$CTL_SUM_V" = 'X: VACUOUS — c.' ]; then
  PASS "CTL-SUMMARY-STATE: the summary renderer prints NOT-EVALUATED for a state outside its set and marks the run failed, and prints VACUOUS with its cause and no counter"
else
  FAIL "CTL-SUMMARY-STATE: an unknown state must print NOT-EVALUATED and set SUMMARY_BAD, and vacuous must print its cause alone; read '$CTL_SUM_X', flag '$CTL_SUM_B', vacuous '$CTL_SUM_V'"
fi

D="$(ctl_mk dspec)"
ctl_adr_rec "$D" ADR-001-alpha.md ADR-002-beta.md
printf 'notes, not a record\n' > "$D/$CH_ADR_DIR/notes.md"
printf 'a draft carrying no number\n' > "$D/$CH_ADR_DIR/ADR-draft-thoughts.md"
ctl_adr_idx "$D" ADR-001-alpha.md ADR-002-beta.md
O="$(ch_scan_d "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-D-SPEC" D3 "$O" "the record directory also holds its own index, a notes file and a draft carrying no number — none of the three is a record, so none may be reported as a record the index forgot"
ctl_mustnot "CTL-D-SPEC-DUP" D1 "$O" "none of those three resolves to a number either, so none can collide with a record or with another of them"
ctl_mustnot "CTL-D-SPEC-GAP" D2 "$O" "and none shifts the span, so none manufactures a gap under the highest number a real record carries"
# CTL-SUMMARY-D-SPEC — the measured twin of CTL-SUMMARY-D0. Over a surface that was read, each line
# opens with its label and a counter and says nothing of NOT-EVALUATED, so a renderer that always
# printed the cause fails here.
CTL_SUM_S="$(d_lines "$O" surface)"; CTL_SUM_M="$(d_lines "$O" summary)"
if [[ "$CTL_SUM_S" == '  SURFACE: '[0-9]* ]] && [[ "$CTL_SUM_M" == 'ADR-NUMBERING: '[0-9]* ]] && [[ "$CTL_SUM_S$CTL_SUM_M" != *NOT-EVALUATED* ]]; then
  PASS "CTL-SUMMARY-D-SPEC: over an ADR surface that was read class D's two lines each open with their counters — '$CTL_SUM_M'"
else
  FAIL "CTL-SUMMARY-D-SPEC: over an ADR surface that was read class D's two lines must each open with a counter and carry no NOT-EVALUATED; read '$CTL_SUM_S' and '$CTL_SUM_M'"
fi

# ── E ────────────────────────────────────────────────────────────────────────────
# Each fixture carries an owner document at the owner's own path and the arm's planted sentence
# in a second document, graded by the SAME ch_scan_e that graded the tree above. The citation a
# cited sentence carries is built from the two constants, so it cannot drift from the owner.
CTL_E_CITE="(\`$CH_E_OWNER_DOC\` § *${CH_E_OWNER_HEAD#"### "}*)"
CTL_E_OWN='A `[THIRD-PARTY]` party member holds no `## Group` roster row, and is counted in `- **Total travelers:**` as an unnamed member.'
ctl_e_owner() {  # ctl_e_owner <root> [<sentence>...] — the owner doc: its heading, then each sentence
  local d="$1"; shift
  mkdir -p "$(dirname "$d/$CH_E_OWNER_DOC")"
  { printf '%s\n\n' '# Fixture command' '## group' "$CH_E_OWNER_HEAD"
    local l; for l in "$@"; do printf '%s\n\n' "$l"; done
    printf '%s\n\n%s\n' '## fact' 'Nothing in this section states a standing.'
  } > "$d/$CH_E_OWNER_DOC"
}

D="$(ctl_mk e0)"
ctl_c_doc "$D" "$CH_E_OWNER_DOC" "$CTL_E_OWN"
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-E0" E0 "$O" "the owner document carries the owning sentence but not the owner heading — an absent home, which leaves every citation of it pointing at nothing" 1

D="$(ctl_mk e0empty)"
ctl_e_owner "$D" 'Such a member is recorded once, in the derived model.'
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-E0-EMPTY" E0 "$O" "the owner heading stands with no standing sentence under it — the statement deleted from under its heading, the second shape E0 exists for" 1

D="$(ctl_mk e1)"
ctl_e_owner "$D" "$CTL_E_OWN"
ctl_c_doc "$D" docs/notes.md 'A `[THIRD-PARTY]` party member holds no `## Group` roster row.'
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-E1" E1 "$O" "a standing sentence outside the owner region carries no citation — a restatement, which is how three surfaces came to give three answers" 1
ctl_mustnot "CTL-E1-NOT-E2" E2 "$O" "the same uncited sentence states the owner's own standing, so it is E1's alone and never contrary"

D="$(ctl_mk e1wrap)"
ctl_e_owner "$D" "$CTL_E_OWN"
{ printf '%s\n\n' '# Fixture'
  printf '%s\n' 'A `[THIRD-PARTY]` party member holds no `## Group` roster' 'row.'
} > "$D/docs/notes.md"
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-E1-WRAP" E1 "$O" "the same uncited sentence hard-wrapped between \`roster\` and \`row\` — the unit is the sentence and not the line, so the break must not hide it" 1

D="$(ctl_mk e1spec)"
ctl_e_owner "$D" "$CTL_E_OWN" 'A `[THIRD-PARTY]` party member is counted in `- **Total travelers:**`.'
ctl_c_doc "$D" docs/notes.md \
  "A \`[THIRD-PARTY]\` party member holds no \`## Group\` roster row $CTL_E_CITE." \
  'A `[THIRD-PARTY]` entry carries needs only.'
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-E1-SPEC" E1 "$O" "the same sentence carrying the owner's name, an uncited standing sentence INSIDE the owner region, and a [THIRD-PARTY] sentence with no standing token — none of the three is a restatement"

# CTL-E1-QUOTE-WRAP — a standing sentence hard-wrapped across two `>`-led lines, with the break
# between the T token and EVERY S token, after "holds no". That wrap point is the property this
# arm isolates: broken there, neither fragment is standing by itself, so the arm fires only when
# the quote-run join rebuilt the sentence. The same fixture is then graded under group C's
# shared units, where it must be silent, and must yield more units than the join does. A wrap
# point that left a standing fragment on either line would fire both ways and tell the join
# from its absence not at all.
D="$(ctl_mk e1quote)"
ctl_e_owner "$D" "$CTL_E_OWN"
{ printf '%s\n\n' '# Fixture'
  printf '%s\n' '> A `[THIRD-PARTY]` party member holds no' '> `## Group` roster row and is counted in `- **Total travelers:**`.'
} > "$D/docs/notes.md"
EQ_LIST="$(ctl_list "$D")"
O="$(ch_scan_e "$D" "$EQ_LIST")"
ctl_mustfire "CTL-E1-QUOTE-WRAP" E1 "$O" "the uncited sentence is hard-wrapped across two blockquote lines after \`holds no\`, and the quote-run join is what makes it one standing sentence" 1
EQ_JOIN="$(awk '$1 == "DENOM" { print $3 }' <<<"$O")"
O="$(ch_scan_e "$D" "$EQ_LIST" 1)"
EQ_SHARED="$(awk '$1 == "DENOM" { print $3 }' <<<"$O")"
EQ_SHARED_E1="$(n_code "$O" E1)"
if [ "${EQ_SHARED_E1:-1}" -eq 0 ] && [ "${EQ_SHARED:-0}" -gt "${EQ_JOIN:-0}" ]; then
  PASS "CTL-E1-QUOTE-WRAP-SHARED: the same fixture under group C's shared units reads $EQ_SHARED unit sentence(s) against the join's $EQ_JOIN and finds no E1 — neither fragment is standing by itself. Both halves together are the discrimination: the join fires, its absence does not"
else
  FAIL "CTL-E1-QUOTE-WRAP-SHARED: under shared units the fixture read $EQ_SHARED sentence(s) against the join's $EQ_JOIN and E1 fired $EQ_SHARED_E1 time(s). Unless the shared read is silent AND yields more units, the arm above cannot tell the join from its absence"
fi

D="$(ctl_mk e2)"
ctl_e_owner "$D" "$CTL_E_OWN"
ctl_c_doc "$D" docs/notes.md "A \`[THIRD-PARTY]\` party member holds a \`## Group\` roster row $CTL_E_CITE."
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-E2" E2 "$O" "a CITED sentence gives such a member a roster row — form CA, the contrary standing stated under the owner's own name" 1
ctl_mustnot "CTL-E2-CITED" E1 "$O" "that sentence cites the owner, so it is E2's alone"

D="$(ctl_mk e2count)"
ctl_e_owner "$D" "$CTL_E_OWN"
ctl_c_doc "$D" docs/notes.md "A \`[THIRD-PARTY]\` party member is not counted in \`- **Total travelers:**\` $CTL_E_CITE."
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-E2-COUNT" E2 "$O" "a cited sentence says such a member is not counted in the total — form CB'-i, the answer the owner sub-section gave before this group existed" 1
ctl_mustnot "CTL-E2-COUNT-CITED" E1 "$O" "that sentence cites the owner, so it is E2's alone"

D="$(ctl_mk e2noplace)"
ctl_e_owner "$D" "$CTL_E_OWN"
ctl_c_doc "$D" docs/notes.md "A \`[THIRD-PARTY]\` value never escalates (it triggers no new constraint, its subject is never added to a constraint's \`Applies to:\` line, and its subject holds no \`## Group\` roster row and no place in \`Total travelers\` — \`$CH_E_OWNER_DOC\` § *${CH_E_OWNER_HEAD#"### "}*)."
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-E2-NOPLACE" E2 "$O" "a cited sentence gives such a member no place in the total — form CB'-iii, in the wording an earlier design proposed for the charter" 1

D="$(ctl_mk e2totalsubj)"
ctl_e_owner "$D" "$CTL_E_OWN"
ctl_c_doc "$D" docs/notes.md "\`- **Total travelers:**\` does not count a \`[THIRD-PARTY]\` party member $CTL_E_CITE."
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-E2-TOTALSUBJ" E2 "$O" "a cited sentence makes the total its subject and denies the count — form CB'-v, which the verb-first forms cannot see" 1
ctl_mustnot "CTL-E2-TOTALSUBJ-CITED" E1 "$O" "that sentence cites the owner, so it is E2's alone"

D="$(ctl_mk e2spec)"
ctl_e_owner "$D" "$CTL_E_OWN"
ctl_c_doc "$D" docs/notes.md \
  "A \`[THIRD-PARTY]\` party member holds no \`## Group\` roster row $CTL_E_CITE." \
  "A \`[THIRD-PARTY]\` party member never holds a \`## Group\` roster row $CTL_E_CITE." \
  "A \`[THIRD-PARTY]\` party member does not hold a \`## Group\` roster row $CTL_E_CITE." \
  "A \`[THIRD-PARTY]\` party member is counted in \`- **Total travelers:**\` $CTL_E_CITE." \
  "A \`[THIRD-PARTY]\` party member is also counted in \`- **Total travelers:**\` $CTL_E_CITE." \
  "A \`[THIRD-PARTY]\` party member is never excluded from \`- **Total travelers:**\` $CTL_E_CITE." \
  "A \`[THIRD-PARTY]\` party member sits in \`- **Total travelers:**\`, and the named-traveler count never includes them $CTL_E_CITE."
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-E2-SPEC" E2 "$O" "seven cited sentences each state the owner's standing, several of them with a negation or an exclusion verb beside the lexicon's tokens — a lexicon firing on any of them could not tell the answer from its contrary"

D="$(ctl_mk e2rowclause)"
ctl_e_owner "$D" "$CTL_E_OWN"
ctl_c_doc "$D" docs/notes.md "A \`[THIRD-PARTY]\` party member has no roster row, counted in \`- **Total travelers:**\` as an unnamed member $CTL_E_CITE."
O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-E2-ROWCLAUSE" E2 "$O" "the negation within three tokens of the count verb belongs to a ROW clause, with \`row\` lying between them — CB'-i's row-clause void, without which the owner's own answer, written this way, reads as its contrary"

# CTL-E-RETRO — the real blobs of the three surfaces that disagreed, at the revision where they
# did. Every other E arm grades a fixture this file wrote; this one grades the contrary answers the
# repository actually shipped. The command document's blob is placed at a NON-owner path, so its
# sentence is graded as a restatement rather than exempted as the owner's. It needs history deeper
# than one commit, as CTL-RETRO does, and an unreachable blob FAILS rather than skipping.
ctl_arm E1; ctl_arm E2
D="$(ctl_mk eretro)"
mkdir -p "$D/agents" "$D/skills/retro"
ER_OK=1
git -C "$ROOT" show "$CH_E_RETRO_REV:reference/data-model.md" > "$D/reference/data-model.md" 2>/dev/null || ER_OK=0
git -C "$ROOT" show "$CH_E_RETRO_REV:agents/04-transport.md" > "$D/agents/04-transport.md" 2>/dev/null || ER_OK=0
git -C "$ROOT" show "$CH_E_RETRO_REV:$CH_E_OWNER_DOC" > "$D/skills/retro/SKILL.md" 2>/dev/null || ER_OK=0
ctl_e_owner "$D" "$CTL_E_OWN"
if [ "$ER_OK" -eq 0 ] || [ ! -s "$D/reference/data-model.md" ] || [ ! -s "$D/agents/04-transport.md" ] || [ ! -s "$D/skills/retro/SKILL.md" ]; then
  FAIL "CTL-E-RETRO: a blob at $CH_E_RETRO_REV is unreachable, so the one E arm that grades the contrary answers this repository actually shipped did not run. This is a hole, not a skip — CI must check out with fetch-depth: 0"
else
  O="$(ch_scan_e "$D" "$(ctl_list "$D")")"
  ER_DM1="$(awk '$1 == "FINDING" && $2 == "E1" && $3 == "reference/data-model.md" { n++ } END { print n + 0 }' <<<"$O")"
  ER_DM2="$(awk '$1 == "FINDING" && $2 == "E2" && $3 == "reference/data-model.md" { n++ } END { print n + 0 }' <<<"$O")"
  ER_TR1="$(awk '$1 == "FINDING" && $2 == "E1" && $3 == "agents/04-transport.md" { n++ } END { print n + 0 }' <<<"$O")"
  ER_SK1="$(awk '$1 == "FINDING" && $2 == "E1" && $3 == "skills/retro/SKILL.md" { n++ } END { print n + 0 }' <<<"$O")"
  ER_SK2="$(awk '$1 == "FINDING" && $2 == "E2" && $3 == "skills/retro/SKILL.md" { n++ } END { print n + 0 }' <<<"$O")"
  if [ "$ER_DM1" -ge 1 ] && [ "$ER_DM2" -ge 1 ] && [ "$ER_TR1" -ge 1 ] && [ "$ER_SK1" -ge 1 ] && [ "$ER_SK2" -ge 1 ]; then
    PASS "CTL-E-RETRO: on the real revisions at ${CH_E_RETRO_REV:0:7}, E1 fired on the data model ($ER_DM1), the transport agent ($ER_TR1) and the command document at a non-owner path ($ER_SK1), and E2 on the data model ($ER_DM2) and the command document ($ER_SK2) — the three answers this group exists to keep from diverging again"
  else
    FAIL "CTL-E-RETRO: MUST FIRE on the shipped disagreement — E1 on the data model $ER_DM1, the transport agent $ER_TR1 and the command document $ER_SK1, and E2 on the data model $ER_DM2 and the command document $ER_SK2; each must be at least 1. A zero on a revision known to carry the defect is a broken probe, not a clean one"
  fi
fi

# ── F ────────────────────────────────────────────────────────────────────────────
# Each fixture is a small tree — one shell file, or one workflow — graded by the SAME ch_scan_f
# that graded the tracked tree above. Every pipe a fixture plants is written @P@ and every tab
# @T@, spliced in as the fixture is written, so no planted shape is spelled out in this file.
# A must-fire arm requires its findings at the PREDICTED lines and nowhere else. A must-not-fire
# arm plants its near-miss and then a sentinel site after it, and requires the sentinel alone and
# the exact number of pipes the fixture holds: a lexer that went quiet because the near-miss
# derailed it, or that read a pipe out of the near-miss's text, reads red here and not green.
ctl_f_mk() {  # ctl_f_mk <name> — an empty fixture root; its path on stdout
  local d="$WORK/fx/$1"
  mkdir -p "$d/scripts" "$d/.github/workflows"
  printf '%s\n' "$d"
}
ctl_f_fx() {  # ctl_f_fx <file> — write stdin to <file>, a pipe for each @P@ and a tab for each @T@
  sed -e "s/@P@/$F_P/g" -e "s/@T@/$F_T/g" > "$1"
}
ctl_f_scan() { ch_list_f_dir "$1" > "$WORK/list.ffx"; ch_scan_f "$1" "$WORK/list.ffx"; }
# f_seen <output> — the F1 findings, in the order found, as "<line>:<class>:<reader>".
f_seen() { awk '$1 == "FINDING" && $2 == "F1" { printf "%s%s:%s:%s", s, $4, $5, $6; s = " " } END { print "" }' <<<"$1"; }
ctl_f_fire() {  # ctl_f_fire <label> <output> <want> <what-was-planted>
  local label="$1" out="$2" want="$3" what="$4" got z
  ctl_arm F1
  got="$(f_seen "$out")"; z="$(n_code "$out" F0)"
  if [ "$got" = "$want" ] && [ "$z" -eq 0 ]; then
    PASS "$label: F1 fired at $want and nowhere else — $what"
  else
    FAIL "$label: MUST FIRE at exactly $want — $what; the scanner reported F1 at '${got:-nothing}' and F0 $z time(s)"
  fi
}
ctl_f_spec() {  # ctl_f_spec <label> <output> <sentinel-line> <pipes> <near-miss>
  local label="$1" out="$2" line="$3" np="$4" what="$5" got z p
  got="$(f_seen "$out")"; z="$(n_code "$out" F0)"
  p="$(awk '$1 == "DENOM" { print $5 }' <<<"$out")"
  if [ "$got" = "$line:head:head" ] && [ "$z" -eq 0 ] && [ "${p:-none}" = "$np" ]; then
    PASS "$label: F1 stayed silent on $what — and still found the sentinel planted after it, at line $line, having read exactly $np pipe(s): the silence is the lexer's verdict, and no pipe was read out of the near-miss's text"
  else
    FAIL "$label: MUST NOT FIRE on $what, must still find the sentinel at line $line, and must read exactly $np pipe(s); the scanner reported F1 at '${got:-nothing}', F0 $z time(s) and ${p:-no} pipe(s)"
  fi
}
ctl_f_refuse() {  # ctl_f_refuse <label> <output> <line> <form> <what-was-planted>
  local label="$1" out="$2" line="$3" form="$4" what="$5" got
  ctl_arm F2
  got="$(awk '$1 == "FINDING" && $2 == "F2" { printf "%s%s:%s", s, $4, $5; s = " " } END { print "" }' <<<"$out")"
  if [ "$got" = "$line:$form" ]; then
    PASS "$label: F2 refused line $line as $form — $what"
  else
    FAIL "$label: MUST REFUSE line $line as $form, and nothing else — $what; the scanner reported F2 at '${got:-nothing}'"
  fi
}

# The reader classes, one plant each.
D="$(ctl_f_mk f1head)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ head -1
FX
ctl_f_fire "CTL-F1-HEAD" "$(ctl_f_scan "$D")" "2:head:head" "a pipe into head, which stops reading once it has its lines"

D="$(ctl_f_mk f1grepq)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
set -uo pipefail
printf x @P@ grep -q x
FX
ctl_f_fire "CTL-F1-GREP-Q" "$(ctl_f_scan "$D")" "3:grep-q:grep" "a pipe into a quiet grep, which exits on its first match"

D="$(ctl_f_mk f1grepm)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ grep -m1 x
FX
ctl_f_fire "CTL-F1-GREP-M" "$(ctl_f_scan "$D")" "2:grep-m:grep" "a pipe into grep -m1, which stops after its first matching line"

D="$(ctl_f_mk f1grepmax)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ grep --max-count=1 x
FX
ctl_f_fire "CTL-F1-GREP-MAXCOUNT" "$(ctl_f_scan "$D")" "2:grep-m:grep" "the long spelling, --max-count=1"

D="$(ctl_f_mk f1sedq)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ sed -n '/x/{p;q;}'
FX
ctl_f_fire "CTL-F1-SED-Q" "$(ctl_f_scan "$D")" "2:sed-q:sed" "a sed whose script quits at its first match"

D="$(ctl_f_mk f1sedexpr)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ sed -e 's/a/b/' -e '/x/Q'
FX
ctl_f_fire "CTL-F1-SED-EXPR" "$(ctl_f_scan "$D")" "2:sed-q:sed" "a Q in the second -e expression, behind one that only substitutes"

D="$(ctl_f_mk f1awkexit)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ awk '{ print; exit }'
FX
ctl_f_fire "CTL-F1-AWK-EXIT" "$(ctl_f_scan "$D")" "2:awk-exit:awk" "an awk that exits after its first record"

D="$(ctl_f_mk f1awkbegin)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ awk 'BEGIN { exit }'
FX
ctl_f_fire "CTL-F1-AWK-BEGIN" "$(ctl_f_scan "$D")" "2:awk-exit:awk" "an awk that exits in BEGIN, before it reads a byte"

D="$(ctl_f_mk f1awkfam)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ gawk '{ exit }'
printf x @P@ mawk '{ exit }'
printf x @P@ nawk 'FNR == 2 { nextfile }'
FX
ctl_f_fire "CTL-F1-AWK-FAMILY" "$(ctl_f_scan "$D")" "2:awk-exit:gawk 3:awk-exit:mawk 4:awk-exit:nawk" "every other awk the reader rule names, and nextfile as well as exit"

D="$(ctl_f_mk f1grepfam)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ egrep -q x
printf x @P@ fgrep -q x
printf x @P@ rg -q x
printf x @P@ ugrep --quiet x
printf x @P@ ag -m1 x
FX
ctl_f_fire "CTL-F1-GREP-FAMILY" "$(ctl_f_scan "$D")" "2:grep-q:egrep 3:grep-q:fgrep 4:grep-q:rg 5:grep-q:ugrep 6:grep-m:ag" "every other grep-like program the reader rule names, each in a quiet or a max-count form"

# The carriers — the reader inside each construct that carries a command.
D="$(ctl_f_mk f1fail)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
FAIL "X: $(printf '%s' "$O" @P@ head -3 @P@ tr '\n' ' ')"
FX
ctl_f_fire "CTL-F1-IN-FAIL" "$(ctl_f_scan "$D")" "2:head:head" "the reader inside a command substitution inside a FAIL message"

D="$(ctl_f_mk f1backtick)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
x=`printf a @P@ head -1`
FX
ctl_f_fire "CTL-F1-IN-BACKTICK" "$(ctl_f_scan "$D")" "2:head:head" "the reader inside backticks"

D="$(ctl_f_mk f1cond)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
if [[ "$(printf a @P@ head -1)" = a ]]; then :; fi
if [[ $(printf a @P@ head -1) = a ]]; then :; fi
FX
ctl_f_fire "CTL-F1-IN-CONDITIONAL" "$(ctl_f_scan "$D")" "2:head:head 3:head:head" "the reader inside a substitution inside [[ ]], quoted and bare"

D="$(ctl_f_mk f1default)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
y="${x:-$(printf a @P@ head -1)}"
FX
ctl_f_fire "CTL-F1-IN-DEFAULT" "$(ctl_f_scan "$D")" "2:head:head" "the reader inside a substitution inside a parameter expansion's default"

D="$(ctl_f_mk f1heredoc)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
cat <<EOF
value: $(printf a @P@ head -1)
EOF
FX
ctl_f_fire "CTL-F1-IN-HEREDOC" "$(ctl_f_scan "$D")" "3:head:head" "the reader inside a substitution in an UNQUOTED heredoc body, which the shell expands"

D="$(ctl_f_mk f1case)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
case "$x" in
  a) printf a @P@ head -1 ;;
esac
FX
ctl_f_fire "CTL-F1-IN-CASE" "$(ctl_f_scan "$D")" "3:head:head" "the reader in a case body"

# The pipe itself, split or prefixed.
D="$(ctl_f_mk f1awkmulti)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ awk '
  NR == 1 { print; exit }
'
FX
ctl_f_fire "CTL-F1-AWK-MULTILINE" "$(ctl_f_scan "$D")" "2:awk-exit:awk" "an awk program spanning lines, its exit on a later line than its reader"

D="$(ctl_f_mk f1cont)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x \
  @P@ head -1
FX
ctl_f_fire "CTL-F1-CONTINUED" "$(ctl_f_scan "$D")" "3:head:head" "a backslash-continued line opening with the pipe"

D="$(ctl_f_mk f1lineend)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@
  head -1
FX
ctl_f_fire "CTL-F1-LINE-END" "$(ctl_f_scan "$D")" "3:head:head" "a pipe at the end of its line, its reader on the next"

D="$(ctl_f_mk f1commentline)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@
  # a comment line between the pipe and its reader
  head -1
FX
ctl_f_fire "CTL-F1-COMMENT-LINE" "$(ctl_f_scan "$D")" "4:head:head" "a comment line between a pipe and its reader, which the pipe continues across"

D="$(ctl_f_mk f1pipeamp)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@& head -1
FX
ctl_f_fire "CTL-F1-PIPE-STDERR" "$(ctl_f_scan "$D")" "2:head:head" "the pipe that carries stderr too"

D="$(ctl_f_mk f1assign)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ LC_ALL=C head -1
FX
ctl_f_fire "CTL-F1-ASSIGN" "$(ctl_f_scan "$D")" "2:head:head" "a NAME=value word ahead of the reader"

D="$(ctl_f_mk f1redir)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ 2>/dev/null head -1
FX
ctl_f_fire "CTL-F1-REDIRECT" "$(ctl_f_scan "$D")" "2:head:head" "a redirection ahead of the reader"

D="$(ctl_f_mk f1wrappers)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ command head -1
printf x @P@ env LC_ALL=C head -1
printf x @P@ exec head -1
printf x @P@ nice -n 5 head -1
printf x @P@ stdbuf -oL head -1
printf x @P@ timeout 5 head -1
FX
ctl_f_fire "CTL-F1-WRAPPERS" "$(ctl_f_scan "$D")" "2:head:head 3:head:head 4:head:head 5:head:head 6:head:head 7:head:head" "each wrapper the reader rule names, with its options and operands — nice's -n 5 and timeout's duration among them"

D="$(ctl_f_mk f1aftercond)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
[[ "$t" =~ ^x([[:space:]]|$) ]] && printf y @P@ head -1
FX
ctl_f_fire "CTL-F1-AFTER-CONDITIONAL" "$(ctl_f_scan "$D")" "2:head:head" "a reader on the same line after a [[ ]] whose bracket expression holds its own ]] — code resumes at the true close"

# The scan set. A shell file is one by its name or by its first line; nothing else is lexed.
D="$(ctl_f_mk f1shebang)"
mkdir -p "$D/bin"
ctl_f_fx "$D/bin/tool" <<'FX'
#!/usr/bin/env bash
printf x @P@ head -1
FX
ctl_f_fx "$D/bin/tool2" <<'FX'
#!/bin/sh

printf x @P@ head -1
FX
ctl_f_fire "CTL-F1-SHEBANG" "$(ctl_f_scan "$D")" "2:head:head 3:head:head" "two files with no .sh suffix, each a shell file by its first line — one through env, one directly"

D="$(ctl_f_mk fsnotshell)"
mkdir -p "$D/bin" "$D/docs"
ctl_f_fx "$D/bin/tool.py" <<'FX'
#!/usr/bin/env python3
printf x @P@ head -1
FX
ctl_f_fx "$D/docs/notes.md" <<'FX'
printf x @P@ head -1
FX
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-NOT-SHELL" "$(ctl_f_scan "$D")" 2 1 "the shape in a Python script and in a markdown file, neither of which is shell"

# run: values. Each workflow's steps start at line 7.
D="$(ctl_f_mk f1runliteral)"
ctl_f_fx "$D/.github/workflows/fx.yml" <<'FX'
name: fx
on: push
jobs:
  j:
    runs-on: ubuntu-latest
    steps:
      - run: |
          set -euo pipefail
          printf x @P@ head -1
FX
ctl_f_fire "CTL-F1-RUN-LITERAL" "$(ctl_f_scan "$D")" "9:head:head" "the reader in a literal-block run: value, at its line in the workflow"

D="$(ctl_f_mk f1runforms)"
ctl_f_fx "$D/.github/workflows/fx.yml" <<'FX'
name: fx
on: push
jobs:
  j:
    runs-on: ubuntu-latest
    steps:
      - run: printf x @P@ head -1
      - run: 'printf x @P@ head -1'
      - run: |-
          printf x @P@ head -1
FX
ctl_f_fx "$D/.github/workflows/fy.yaml" <<'FX'
jobs:
  j:
    steps:
      - run: printf x @P@ head -1
FX
O="$(ctl_f_scan "$D")"
ctl_f_fire "CTL-F1-RUN-FORMS" "$O" "7:head:head 8:head:head 10:head:head 4:head:head" "the reader in a one-line plain value, a one-line quoted value and a stripped literal block, and in a second workflow named .yaml"
ctl_mustnot "CTL-F2-SPEC" F2 "$O" "the same three forms — each one the line reader places and lexes, so none is refused"

# THE LITERAL-BLOCK EXTENT. An empty line is content: a reader that ended the block at its first
# empty line read one line of the two largest blocks this repository ships and nothing after it.
D="$(ctl_f_mk f1runblank)"
ctl_f_fx "$D/.github/workflows/fx.yml" <<'FX'
name: fx
on: push
jobs:
  j:
    runs-on: ubuntu-latest
    steps:
      - run: |
          echo one

          printf x @P@ head -1

      - name: after
FX
O="$(ctl_f_scan "$D")"
ctl_f_fire "CTL-F1-RUN-BLANK" "$O" "10:head:head" "a site after an empty line inside a literal block"
F_EXT="$(awk '$1 == "SCAN" && $3 == "run=7" { print $4 }' <<<"$O")"
if [ "$F_EXT" = "lines=8-10" ]; then
  PASS "CTL-F-EXTENT: the SCAN line prints the block's extent as lines=8-10 — from the line after its key to its last non-empty line, across the empty one — so a truncated block shows in the printed scan set"
else
  FAIL "CTL-F-EXTENT: the SCAN line for the block at line 7 printed '${F_EXT:-no extent}' rather than lines=8-10 — the printed scan set no longer shows how much of a block was read"
fi

D="$(ctl_f_mk f1runheredoc)"
ctl_f_fx "$D/.github/workflows/fx.yml" <<'FX'
name: fx
on: push
jobs:
  j:
    runs-on: ubuntu-latest
    steps:
      - run: |
          cat <<EOF
          first

          $(printf x @P@ head -1)
          EOF
FX
ctl_f_fire "CTL-F1-RUN-HEREDOC" "$(ctl_f_scan "$D")" "11:head:head" "a site inside an unquoted heredoc that spans an empty line of a literal block"

D="$(ctl_f_mk fsotherblock)"
ctl_f_fx "$D/.github/workflows/fx.yml" <<'FX'
name: fx
on: push
jobs:
  j:
    runs-on: ubuntu-latest
    steps:
      - uses: some/action@v1
        with:
          script: |
            run: printf x @P@ head -1
      - run: printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-OTHER-BLOCK" "$(ctl_f_scan "$D")" 11 1 "a line reading like a run key inside ANOTHER key's block scalar, which is that key's text"

# The near-misses. Each fixture plants one, then the sentinel site on the line after it.
D="$(ctl_f_mk fsherestring)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
head -1 <<<"$x"
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-HERESTRING" "$(ctl_f_scan "$D")" 3 1 "a here-string into head — the first remedy form, with no writer process to signal"

D="$(ctl_f_mk fsdrain)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ awk 'NR <= 3'
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-DRAIN" "$(ctl_f_scan "$D")" 3 2 "a draining awk 'NR <= N' — the second remedy form, which reads to end of input"

D="$(ctl_f_mk fscount)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ grep -c x
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-COUNT" "$(ctl_f_scan "$D")" 3 2 "grep -c, which counts to end of input"

D="$(ctl_f_mk fsor)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
false || head -1 /dev/null
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-OR-LIST" "$(ctl_f_scan "$D")" 3 1 "an OR-list, whose double bar is not a pipe"

D="$(ctl_f_mk fscomment)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
# printf x @P@ head -1
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-COMMENT" "$(ctl_f_scan "$D")" 3 1 "the shape inside a comment"

D="$(ctl_f_mk fsawkend)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ awk '{ n++ } END { print n; exit }'
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-AWK-END" "$(ctl_f_scan "$D")" 3 2 "an exit inside END, which runs only after the input is read"

D="$(ctl_f_mk fsawktext)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ awk '/exit/ { print "exit" }'
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-AWK-TEXT" "$(ctl_f_scan "$D")" 3 2 "the word exit inside an awk regular expression and an awk string"

D="$(ctl_f_mk fsawkv)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ awk -v e=exit '{ print e }'
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-AWK-ASSIGN" "$(ctl_f_scan "$D")" 3 2 "an awk -v assignment whose value is the word exit — data handed to the program, not the program"

D="$(ctl_f_mk fsseds)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ sed 's/q/Q/'
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-SED-SUBST" "$(ctl_f_scan "$D")" 3 2 "a q inside the operands of s///, which is text and not a command"

D="$(ctl_f_mk fssedp)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ sed -n 1p
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-SED-PRINT" "$(ctl_f_scan "$D")" 3 2 "sed -n 1p, which prints the first line and reads on"

D="$(ctl_f_mk fstail)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ tail -1
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-TAIL" "$(ctl_f_scan "$D")" 3 2 "tail, which reads to end of input"

D="$(ctl_f_mk fsheadneg)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ head -n -2
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-HEAD-NEGATIVE" "$(ctl_f_scan "$D")" 3 2 "head -n -2, a negative count, which reads to end of input"

D="$(ctl_f_mk fscontargs)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ head \
  -n -2
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-CONTINUED-ARGS" "$(ctl_f_scan "$D")" 4 2 "head with its negative count on a backslash-continued line, which reads to end of input"

D="$(ctl_f_mk fsgrepe)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ grep -e q x
printf x @P@ grep -eq x
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-GREP-PATTERN" "$(ctl_f_scan "$D")" 4 3 "grep -e q and grep -eq, where q is the pattern -e takes and not a flag"

D="$(ctl_f_mk fsgreps)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
printf x @P@ grep -s x
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-GREP-SILENT-ERRORS" "$(ctl_f_scan "$D")" 3 2 "grep -s, which silences errors and reads on"

D="$(ctl_f_mk fsnopipe)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
awk '{ print; exit }' file
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-NO-PIPE" "$(ctl_f_scan "$D")" 3 1 "an early-exiting awk that reads a file, with no pipe to close"

D="$(ctl_f_mk fsquoted)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
echo "printf x @P@ head -1" 'printf x @P@ head -1'
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-QUOTED" "$(ctl_f_scan "$D")" 3 1 "the shape as text inside double and single quotes"

D="$(ctl_f_mk fsqheredoc)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
cat <<'EOF'
printf x @P@ head -1
EOF
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-QUOTED-HEREDOC" "$(ctl_f_scan "$D")" 5 1 "the shape inside a QUOTED heredoc body, which the shell never expands"

D="$(ctl_f_mk fstabheredoc)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
cat <<-EOF
@T@printf x @P@ head -1
@T@EOF
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-TAB-HEREDOC" "$(ctl_f_scan "$D")" 5 1 "the shape as text in a <<- body, whose tab-indented delimiter still closes it"

D="$(ctl_f_mk fsregex)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
[[ $x =~ a|head ]] && :
[[ $x =~ ^[[:space:]]|head ]] && :
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-REGEX-BAR" "$(ctl_f_scan "$D")" 4 1 "an alternation bar in a [[ =~ ]] regular expression, one of them right after a bracket expression holding its own ]]"

D="$(ctl_f_mk fscond)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
[[ "$t" =~ ^x([[:space:]]|$) ]] && :
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-CONDITIONAL" "$(ctl_f_scan "$D")" 3 1 "a [[ ]] whose bracket expression holds its own ]], alone on its line"

D="$(ctl_f_mk fspgform)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
[[ "$ln" =~ [^[:space:]]+\.(html|md):[0-9]+ ]] && return 0
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-CONDITIONAL-RETURN" "$(ctl_f_scan "$D")" 3 1 "the publish-guard suite's own [[ ]] shape, an alternation inside it and a return after it"

D="$(ctl_f_mk fsforarith)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
for (( i = 0; i < 2; i++ )); do
  [[ "$x" =~ (a|b) ]] && :
done
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-FOR-ARITHMETIC" "$(ctl_f_scan "$D")" 5 1 "an arithmetic for header followed by a [[ =~ ]] alternation"

D="$(ctl_f_mk fscasepat)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
case "$x" in
  tail|head) : ;;
esac
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-CASE-PATTERN" "$(ctl_f_scan "$D")" 5 1 "a bar between case patterns, which separates patterns and pipes nothing"

D="$(ctl_f_mk fsarith)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
y=$(( x | head ))
(( x | head ))
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-ARITHMETIC" "$(ctl_f_scan "$D")" 4 1 "a bitwise bar in arithmetic, ahead of a variable named head"

D="$(ctl_f_mk fspe)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
y="${v//a|head/b}"
y=${v//x/a|head }
printf %s sentinel @P@ head -1
FX
ctl_f_spec "CTL-F1-SPEC-PARAMETER" "$(ctl_f_scan "$D")" 4 1 "a bar inside a parameter expansion, quoted and unquoted"

# F0 — the vacuity guard and the unfinished unit.
D="$(ctl_f_mk f0empty)"
printf 'nothing to lex here\n' > "$D/README.md"
O="$(ctl_f_scan "$D")"
ctl_mustfire "CTL-F0" F0 "$O" "a tree with no shell file and no workflow — nothing to lex, which is a broken probe or a relocated corpus and never a clean tree" 1

D="$(ctl_f_mk f0quote)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
echo "a quote that never closes
printf x @P@ head -1
FX
O="$(ctl_f_scan "$D")"
ctl_mustfire "CTL-F0-QUOTE" F0 "$O" "a shell file ending inside a double quote — every line after the quote was text to the lexer, so its silence there is no measurement" 1

D="$(ctl_f_mk f0heredoc)"
ctl_f_fx "$D/scripts/fx.sh" <<'FX'
#!/usr/bin/env bash
cat <<EOF
a body whose delimiter never comes
FX
O="$(ctl_f_scan "$D")"
ctl_mustfire "CTL-F0-HEREDOC" F0 "$O" "a shell file ending inside a heredoc body — the state a literal block cut short in mid-heredoc would leave" 1

# F2 — every run: form the line reader refuses, each with its key at line 7.
ctl_f_wfx() {  # ctl_f_wfx <root> — .github/workflows/fx.yml: a header whose steps open at line 7, then stdin
  { printf 'name: fx\non: push\njobs:\n  j:\n    runs-on: ubuntu-latest\n    steps:\n'; cat; } | ctl_f_fx "$1/.github/workflows/fx.yml"
}
D="$(ctl_f_mk f2folded)"
ctl_f_wfx "$D" <<'FX'
      - run: >
          echo x
FX
ctl_f_refuse "CTL-F2-FOLDED" "$(ctl_f_scan "$D")" 7 folded-block "a folded block, whose lines a parser joins with spaces"

D="$(ctl_f_mk f2indent)"
ctl_f_wfx "$D" <<'FX'
      - run: |2
          echo x
FX
ctl_f_refuse "CTL-F2-INDENT" "$(ctl_f_scan "$D")" 7 indentation-indicator "an explicit indentation indicator, which moves where the block's content starts"

D="$(ctl_f_mk f2comment)"
ctl_f_wfx "$D" <<'FX'
      - run: | # a note
          echo x
FX
ctl_f_refuse "CTL-F2-HEADER-COMMENT" "$(ctl_f_scan "$D")" 7 block-header-comment "a block header carrying a trailing comment"

D="$(ctl_f_mk f2qcont)"
ctl_f_wfx "$D" <<'FX'
      - run: "echo x
          y"
FX
ctl_f_refuse "CTL-F2-QUOTED-CONTINUES" "$(ctl_f_scan "$D")" 7 quoted-continues "a quoted value that does not close on its own line"

D="$(ctl_f_mk f2pcont)"
ctl_f_wfx "$D" <<'FX'
      - run: echo x
          y
FX
ctl_f_refuse "CTL-F2-PLAIN-CONTINUES" "$(ctl_f_scan "$D")" 7 plain-continues "a plain value continued on a deeper-indented next line, which a parser joins to it"

D="$(ctl_f_mk f2empty)"
ctl_f_wfx "$D" <<'FX'
      - run:
      - name: y
FX
ctl_f_refuse "CTL-F2-EMPTY" "$(ctl_f_scan "$D")" 7 empty-value "a run key with nothing on its line"

D="$(ctl_f_mk f2alias)"
ctl_f_wfx "$D" <<'FX'
      - run: *step
FX
ctl_f_refuse "CTL-F2-ALIAS" "$(ctl_f_scan "$D")" 7 alias "an alias, whose text lives at its anchor"

D="$(ctl_f_mk f2anchor)"
ctl_f_wfx "$D" <<'FX'
      - run: &step echo x
FX
ctl_f_refuse "CTL-F2-ANCHOR" "$(ctl_f_scan "$D")" 7 anchor-or-tag "an anchor ahead of the value"

D="$(ctl_f_mk f2flowvalue)"
ctl_f_wfx "$D" <<'FX'
      - run: [echo, x]
FX
ctl_f_refuse "CTL-F2-FLOW-VALUE" "$(ctl_f_scan "$D")" 7 flow-value "a flow collection as the value"

D="$(ctl_f_mk f2qkey)"
ctl_f_wfx "$D" <<'FX'
      - "run": echo x
FX
ctl_f_refuse "CTL-F2-QUOTED-KEY" "$(ctl_f_scan "$D")" 7 quoted-key "a quoted run key"

D="$(ctl_f_mk f2flowmap)"
ctl_f_wfx "$D" <<'FX'
      - { name: x, run: echo x }
FX
ctl_f_refuse "CTL-F2-FLOW-MAPPING" "$(ctl_f_scan "$D")" 7 flow-mapping "a run key inside a flow mapping"

# CTL-F-RETRO — the real defect. Before the validator's readers were converted to drain, its
# revision at CH_F_RETRO_REV piped into early-exiting awk readers. This arm reads that blob from
# history, so it needs the full-history checkout, and an unreachable blob FAILS it.
ctl_arm F1
D="$(ctl_f_mk fretro)"
F_RETRO_OK=1
git -C "$ROOT" show "$CH_F_RETRO_REV:$CH_F_RETRO_PATH" > "$D/$CH_F_RETRO_PATH" 2>/dev/null || F_RETRO_OK=0
if [ "$F_RETRO_OK" -eq 0 ] || [ ! -s "$D/$CH_F_RETRO_PATH" ]; then
  FAIL "CTL-F-RETRO: the historical blob at $CH_F_RETRO_REV is unreachable, so the one class-F arm that tests the detector against a defect this repository actually shipped did not run. This is a hole, not a skip — CI must check out with fetch-depth: 0"
else
  O="$(ctl_f_scan "$D")"
  F_RETRO_N="$(n_code "$O" F1)"
  F_RETRO_AWK="$(awk '$1 == "FINDING" && $2 == "F1" && $5 == "awk-exit" { n++ } END { print n + 0 }' <<<"$O")"
  F_RETRO_Z="$(n_code "$O" F0)"
  if [ "$F_RETRO_N" -eq 8 ] && [ "$F_RETRO_AWK" -eq 8 ] && [ "$F_RETRO_Z" -eq 0 ]; then
    PASS "CTL-F-RETRO: F1 fired on the real historical revision of $CH_F_RETRO_PATH — its 8 pipes into an early-exiting awk, and nothing else. This is the one class-F arm graded against a defect this repository shipped"
  else
    FAIL "CTL-F-RETRO: MUST FIRE exactly 8 times, all awk-exit, on the revision of $CH_F_RETRO_PATH at $CH_F_RETRO_REV — it reported F1 $F_RETRO_N time(s), $F_RETRO_AWK of them awk-exit, and F0 $F_RETRO_Z time(s)"
  fi
fi

# ── G ────────────────────────────────────────────────────────────────────────────
# Each fixture is a small repository with its own tags and, where the arm needs one, its own
# declaring fence — graded by the SAME ch_scan_g, and so by the same release check, that graded
# the real tags above. Every git call that BUILDS a fixture runs with all outside configuration
# switched off and a synthetic identity, so no signing key, hook, default branch or address on
# the machine running the suite can reach a fixture. That identity is in the no-reply form, because
# the tagger limb grades it, and no account can hold it: GitHub issues no account the id 0 and no
# login a doubled hyphen, so this public file names nobody. Git takes a tag's tagger from the
# committer's name and address, so these two lines set both.
CTL_G_ID='0+fixture--selftest@users.noreply.github.com'
ctl_g_git() {
  GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 \
  GIT_AUTHOR_NAME=fixture GIT_AUTHOR_EMAIL="$CTL_G_ID" \
  GIT_COMMITTER_NAME=fixture GIT_COMMITTER_EMAIL="$CTL_G_ID" \
    git -c init.defaultBranch=main -c commit.gpgSign=false -c tag.gpgSign=false "$@"
}
ctl_g_repo() {  # ctl_g_repo <name> — an empty repository; its path on stdout
  local d="$WORK/fx/$1"
  mkdir -p "$d" && ctl_g_git -C "$d" init -q && printf '%s\n' "$d"
}
ctl_g_release() {  # ctl_g_release <repo> <tag> <CHANGELOG text, or - for none> — commit, then an annotated tag
  local d="$1" tag="$2" text="$3"
  if [ "$text" = "-" ]; then rm -f "$d/CHANGELOG.md"; else printf '%s\n' "$text" > "$d/CHANGELOG.md"; fi
  ctl_g_git -C "$d" add -A . && ctl_g_git -C "$d" commit -q --allow-empty -m "$tag" && ctl_g_git -C "$d" tag -a -m "$tag" "$tag"
}
ctl_g_decl() {  # ctl_g_decl <repo> <row...> — that repository's CONTRIBUTING.md, carrying the fence
  local d="$1"; shift
  { printf '# Contributing\n\n### Why earlier tags look different\n\n'
    printf '```%s\n' "$CH_G_TAG"
    printf '# tag  limb:reason\n'
    local r; for r in "$@"; do printf '%s\n' "$r"; done
    printf '```\n'
  } > "$d/$CH_G_DOC"
}

D="$(ctl_g_repo g0)"
O="$(ch_scan_g "$D")"
ctl_mustfire "CTL-G0" G0 "$O" "a repository carrying no v* tag — what a checkout below fetch-depth: 0 looks like to the release check, which says NOT-EVALUATED; group G must report that as no measurement, never as a clean history" 1
# CTL-SUMMARY-G0 — the same census drives the two lines group G prints, through g_lines, on the rule
# CTL-SUMMARY-D0 states. The cause is the one g.awk names for a release check that said NOT-EVALUATED.
CTL_SUM_GC='the release check exited 2 NOT-EVALUATED'
CTL_SUM_WANT="$(printf '  SURFACE: NOT-EVALUATED — %s — this is not a clean result\nRELEASE-TAGS: NOT-EVALUATED — %s — this is not a clean result' "$CTL_SUM_GC" "$CTL_SUM_GC")"
CTL_SUM_L="$(g_lines "$O" surface; g_lines "$O" summary)"
if [ "$CTL_SUM_L" = "$CTL_SUM_WANT" ]; then
  PASS "CTL-SUMMARY-G0: over a census that read no tag group G's SURFACE line and its RELEASE-TAGS summary line each carry the cause and no counter"
else
  FAIL "CTL-SUMMARY-G0: over a census that read no tag group G's two lines must each read NOT-EVALUATED with the cause and no counter; they printed: $CTL_SUM_L"
fi

D="$(ctl_g_repo g0decl)"
ctl_g_release "$D" v1.0.0 '-'
ctl_g_decl "$D"
O="$(ch_scan_g "$D")"
ctl_mustfire "CTL-G0-DECL" G0 "$O" "a tag fails and the declaring fence is present with ZERO rows — a declaration gone missing is reported as one cause, not as every failing tag read as a new one" 1

# CTL-G0-SHALLOW and CTL-G-SPEC-SHALLOW — ONE shallow fixture, graded twice, because the limb
# needs both of its conditions and each grading holds one of them fixed. The source repository
# carries three tagged releases; the fixture is a depth-limited clone of it, which holds the tip
# commit alone and so cannot carry the two older tags. The clone is made over file:// because
# git ignores --depth for a plain local path, and with --no-tags so that the one tag it carries
# is the one created on the next line, whatever tag-following would have brought.
#   First grading: a declared tag is ABSENT from the census. It must be G0 and not G2 — the tag
#   was never fetched, so the row is not stale, and removing it would turn the full-history run
#   red.
#   Second grading: every declared tag is PRESENT. G0 must stay silent — shallowness alone is
#   not the finding, because a shallow clone can carry every tag.
# The other half of the rule has its arm already: CTL-G2-ABSENT, below, is a repository that is
# NOT shallow, and there an absent declared tag stays G2. A fixture that failed to build cannot
# pass both gradings: no clone, no tag, or a clone that is not shallow each turns one of them red.
S="$(ctl_g_repo gshallowsrc)"
ctl_g_release "$S" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_release "$S" v1.1.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_release "$S" v1.2.0 '-'
D="$WORK/fx/gshallow"
ctl_g_git clone -q --depth 1 --no-tags "file://$S" "$D"
ctl_g_git -C "$D" tag -a -m v1.2.0 v1.2.0
ctl_g_decl "$D" 'v1.1.0  changelog:no-entry' 'v1.2.0  changelog:no-changelog'
O="$(ch_scan_g "$D")"
ctl_mustfire "CTL-G0-SHALLOW" G0 "$O" "a shallow clone whose census lacks a declared tag — a depth-limited clone carries only the tags its truncated history reaches, so that census is a sample of the release history; it is reported as no measurement, never as a stale row whose remedy would break the full-history run" 1
ctl_g_decl "$D" 'v1.2.0  changelog:no-changelog'
O="$(ch_scan_g "$D")"
ctl_mustnot "CTL-G-SPEC-SHALLOW" G0 "$O" "the same shallow clone with every declared tag present — shallowness alone is not the finding, because a shallow clone can carry every tag, and a gate firing here would fire in every such clone"
# CTL-G-SHALLOW-SAMPLE — the release check's own word on that clone. Run by hand there, --all reads
# the one tag the clone carries and says on one line that the repository is shallow, so a clean
# run there is not taken for the whole release history. Its twin, beside CTL-G1 below, requires no
# such line from a repository that is not shallow.
G_SH="$(g_run "$D" --all 2>&1)"
G_SHN="$(awk 'index($0, "SHALLOW: this repository is shallow, so the 1 tag(s) read") == 1 { n++ } END { print n + 0 }' <<<"$G_SH")"
G_SHA="$(awk '$1 == "SHALLOW:" { n++ } END { print n + 0 }' <<<"$G_SH")"
if [ "$G_SHN" -eq 1 ] && [ "$G_SHA" -eq 1 ]; then
  PASS "CTL-G-SHALLOW-SAMPLE: in a shallow clone the release check's census prints one SHALLOW line, naming the one tag it read as the ones that clone's history reaches"
else
  FAIL "CTL-G-SHALLOW-SAMPLE: in a shallow clone the census must print exactly one SHALLOW line naming the 1 tag it read; it printed $G_SHA SHALLOW line(s), $G_SHN of them that one: $G_SH"
fi

D="$(ctl_g_repo g1)"
ctl_g_release "$D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_release "$D" v1.1.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_release "$D" v1.2.0 '-'
ctl_g_decl "$D" 'v1.2.0  changelog:no-changelog'
O="$(ch_scan_g "$D")"
ctl_mustfire "CTL-G1" G1 "$O" "a tag was cut on a tree whose newest entry is the release before it, and nothing declares it — the shape v0.34.0 shipped in, which this group exists to catch the next time a release bypasses the check" 1
# CTL-G-SPEC-SHALLOW-SAMPLE — the twin of CTL-G-SHALLOW-SAMPLE. This repository is not shallow: the
# census reads its tags and prints its READ line, and no SHALLOW line.
G_SH="$(g_run "$D" --all 2>&1)"
G_SHR="$(awk '$1 == "READ" { n++ } END { print n + 0 }' <<<"$G_SH")"
G_SHA="$(awk '$1 == "SHALLOW:" { n++ } END { print n + 0 }' <<<"$G_SH")"
if [ "$G_SHR" -eq 1 ] && [ "$G_SHA" -eq 0 ]; then
  PASS "CTL-G-SPEC-SHALLOW-SAMPLE: in a repository that is not shallow the census prints its READ line and no SHALLOW line"
else
  FAIL "CTL-G-SPEC-SHALLOW-SAMPLE: in a repository that is not shallow the census must print one READ line and no SHALLOW line; it printed $G_SHR and $G_SHA: $G_SH"
fi
G1_O="$O"
# CTL-SUMMARY-G-SPEC — the measured twin of CTL-SUMMARY-G0, over a census that read three tags.
CTL_SUM_S="$(g_lines "$O" surface)"; CTL_SUM_M="$(g_lines "$O" summary)"
if [[ "$CTL_SUM_S" == '  SURFACE: '[0-9]* ]] && [[ "$CTL_SUM_M" == 'RELEASE-TAGS: '[0-9]* ]] && [[ "$CTL_SUM_S$CTL_SUM_M" != *NOT-EVALUATED* ]]; then
  PASS "CTL-SUMMARY-G-SPEC: over a census that read its tags group G's two lines each open with their counters — '$CTL_SUM_M'"
else
  FAIL "CTL-SUMMARY-G-SPEC: over a census that read its tags group G's two lines must each open with a counter and carry no NOT-EVALUATED; read '$CTL_SUM_S' and '$CTL_SUM_M'"
fi

D="$(ctl_g_repo g2)"
ctl_g_release "$D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_release "$D" v1.1.0 '-'
ctl_g_decl "$D" 'v1.1.0  changelog:no-changelog' 'v1.0.0  changelog:no-entry'
O="$(ch_scan_g "$D")"
ctl_mustfire "CTL-G2" G2 "$O" "a row declares a tag that carries its entry — a declaration that outlived its failure is a standing exemption for that tag, which is why this direction is asserted" 1
ctl_g_decl "$D" 'v1.1.0  changelog:no-changelog' 'v9.9.9  changelog:no-entry'
O="$(ch_scan_g "$D")"
ctl_mustfire "CTL-G2-ABSENT" G2 "$O" "a row names a tag the repository does not carry — moved, deleted or mistyped; the host's ruleset refuses deleting or force-pushing a v* tag, and nothing prevents the first two in a clone" 1
ctl_g_decl "$D" 'v1.1.0  changelog:no-entry'
O="$(ch_scan_g "$D")"
ctl_mustfire "CTL-G2-REASON" G2 "$O" "a row names a failing tag with a reason the check does not give — the row and the tag disagree, so the row is stale" 1
ctl_mustfire "CTL-G1-REASON" G1 "$O" "and the same tag's real reason is undeclared — one disagreement is reported in BOTH directions, because a row matches a tag only with its reason" 1

D="$(ctl_g_repo gspec)"
ctl_g_release "$D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_release "$D" v1.1.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_release "$D" v1.2.0 '-'
ctl_g_decl "$D" 'v1.1.0  changelog:no-entry' 'v1.2.0  changelog:no-changelog'
O="$(ch_scan_g "$D")"
ctl_mustnot "CTL-G-SPEC" G1 "$O" "every failing tag is declared with the reason the check gives — the state the real history is in, so a gate firing here fires on every pull request"
ctl_mustnot "CTL-G-SPEC-STALE" G2 "$O" "and every row still names a failing tag — a passing tag beside them is not a stale declaration"
ctl_mustnot "CTL-G-SPEC-G0" G0 "$O" "and the census is a measurement — tags read, a verdict for each, a declaration present"

# CTL-G1-PRERELEASE and its twins — a pushed pre-release tag. The release check reports such a name
# under a reason of its own, ref:pre-release, and G1 prints the remedy written for that case beside
# it, where the remedy G1's main text names is written for a tag that came to fail.
D="$(ctl_g_repo gpre)"
ctl_g_release "$D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_release "$D" v1.1.0 '-'
ctl_g_git -C "$D" tag -a -m v1.2.0-rc.1 v1.2.0-rc.1
ctl_g_decl "$D" 'v1.1.0  changelog:no-changelog'
O="$(ch_scan_g "$D")"
ctl_mustfire "CTL-G1-PRERELEASE" G1 "$O" "a pre-release tag, pushed and undeclared — the release check does not grade the name, so it fails ref, and nothing declares it" 1
G_PF="$(awk '$1 == "FINDING" && $2 == "G1" { print $3, $4 }' <<<"$O")"
G_PT="$(g1_findings "$O")"
if [ "$G_PF" = 'v1.2.0-rc.1 ref:pre-release' ] && [[ "$G_PT" == *"$CH_G1_PRERELEASE"* ]]; then
  PASS "CTL-G1-PRERELEASE-REMEDY: the one finding names the pre-release reason, and G1's listing prints the remedy written for that case beside it"
else
  FAIL "CTL-G1-PRERELEASE-REMEDY: wanted the one finding 'v1.2.0-rc.1 ref:pre-release' with the pre-release remedy beside it; read '${G_PF:-none}', and the listing: ${G_PT:-none}"
fi
ctl_g_decl "$D" 'v1.1.0  changelog:no-changelog' 'v1.2.0-rc.1  ref:pre-release'
O="$(ch_scan_g "$D")"
ctl_mustnot "CTL-G-SPEC-PRERELEASE" G1 "$O" "the same pre-release tag declared under the reason the check gives — the row the pre-release remedy names clears the finding"
ctl_mustnot "CTL-G-SPEC-PRERELEASE-STALE" G2 "$O" "and that row is not stale, because the check still gives that reason"
G_PD3="$(awk '$1 == "DENOM" { print $2, $3, $4 }' <<<"$O")"
if [ "$G_PD3" = '3 2 2' ]; then
  PASS "CTL-G-SPEC-PRERELEASE-READ: the census read the three tags, two of them failing, against two rows, so the silence of the two arms above is a measurement and not a census that read nothing"
else
  FAIL "CTL-G-SPEC-PRERELEASE-READ: wanted the denominators 3 2 2 from three tags, two failing, under two rows; got '${G_PD3:-none}'"
fi
G_PT="$(g1_findings "$G1_O")"
if [[ "$G_PT" == *'v1.1.0  changelog:no-entry'* ]] && [[ "$G_PT" != *"$CH_G1_PRERELEASE"* ]]; then
  PASS "CTL-G-SPEC-PRERELEASE-REMEDY: G1's listing for CTL-G1's tag, which came to fail and is no pre-release, names that tag and does not print the pre-release remedy"
else
  FAIL "CTL-G-SPEC-PRERELEASE-REMEDY: G1's listing for CTL-G1's tag must name v1.1.0 and carry no pre-release remedy; it read: ${G_PT:-none}"
fi
# CTL-G-MALFORMED — a name that is neither vX.Y.Z nor a pre-release name keeps its own reason, so
# the pre-release reason does not swallow it.
ctl_g_git -C "$D" tag -a -m vnext vnext
G_PM="$(g_run "$D" --all 2>&1)"
G_PMA="$(awk '$1 == "TAG" && $2 == "vnext" && $3 == "ref" && $4 == "FAIL" { print $5 }' <<<"$G_PM")"
G_PMB="$(awk '$1 == "TAG" && $2 == "v1.2.0-rc.1" && $3 == "ref" && $4 == "FAIL" { print $5 }' <<<"$G_PM")"
if [ "$G_PMA" = malformed-name ] && [ "$G_PMB" = pre-release ]; then
  PASS "CTL-G-MALFORMED: in one census a tag named vnext fails ref:malformed-name and the pre-release tag beside it fails ref:pre-release — each name keeps its own reason"
else
  FAIL "CTL-G-MALFORMED: wanted vnext under ref:malformed-name and v1.2.0-rc.1 under ref:pre-release; read '${G_PMA:-none}' and '${G_PMB:-none}'"
fi

# The predicate itself — the release check's own verdicts, graded by EXACT exit status. These arms
# emit no finding code: they grade the script group G drives, not the comparison, so the group-Y
# inventory is unchanged by them.
D="$(ctl_g_repo gpred)"
ctl_g_release "$D" v1.0.0 '## [1.0.0] — 2020-01-01 — dated long before its tag'
ctl_g_release "$D" v1.1.0 "$(printf '## [Unreleased]\n\n- drafted\n\n## [1.1.0] — 2026-01-02 — second\n\n## [1.0.0] — 2020-01-01 — first')"
ctl_g_release "$D" v1.2.0 "$(printf '## [1.3.0] — 2026-01-04 — a newer entry\n\n## [1.2.0] — 2026-01-03 — third')"
ctl_g_release "$D" v1.3.0 "$(printf '```\n## [1.3.0] — sample text inside a fence\n```\n\n## [1.2.0] — 2026-01-03 — third')"
ctl_g_release "$D" v0.4.0 '## [0.40.0] — 2026-01-05 — a longer version sharing the prefix'
ctl_g_release "$D" v1.4.0 '-'
ctl_g_git -C "$D" tag v1.5.0 "$(ctl_g_git -C "$D" rev-parse 'HEAD^{tree}')"
expect_rc 0 "CTL-G-SPEC-DATE" "an entry dated long before its tag passes — its date is the day it was written, and the check reads the version alone" -- g_run "$D" v1.0.0
expect_rc 0 "CTL-G-SPEC-UNRELEASED" "an Unreleased heading above the version's own entry is passed over" -- g_run "$D" v1.1.0
expect_rc 1 "CTL-G-NEWEST" "a newer version's heading above the tag's own entry is refused — the version moved and the heading did not" -- g_run "$D" v1.2.0
expect_rc 1 "CTL-G-FENCE" "a heading inside a fenced block is sample text, not an entry" -- g_run "$D" v1.3.0
expect_rc 1 "CTL-G-PREFIX" "an entry for 0.40.0 does not stand in for 0.4.0" -- g_run "$D" v0.4.0
expect_rc 1 "CTL-G-NOFILE" "a tagged tree with no CHANGELOG at all is refused" -- g_run "$D" v1.4.0
expect_rc 1 "CTL-G-NOCOMMIT" "a tag that peels to a tree rather than a commit is refused" -- g_run "$D" v1.5.0
expect_rc 2 "CTL-G-ABSENT" "a tag that does not exist is NOT-EVALUATED — never a finding and never a pass" -- g_run "$D" v9.9.9
expect_rc 2 "CTL-G-NAME" "an argument that is not vX.Y.Z is NOT-EVALUATED" -- g_run "$D" next

# The tagger limb. Each arm holds the exit status and the reason together: either alone passes a
# check that refuses the right tag for the wrong reason, or the wrong tag for the right one. No
# address here is anyone's: they are on reserved domains, or are the form's own near-misses. Two of
# those are built from CTL_G_ID and not written out, because the personal-data gate refuses a whole
# address of their shape in any line a commit adds.
ctl_g_verdict() {  # ctl_g_verdict <id> <prose> <repo> <tag> <wanted status> <wanted reasons>
  local id="$1" prose="$2" repo="$3" tag="$4" want_rc="$5" want="$6" out rc got
  out="$(g_run "$repo" "$tag" 2>&1)"; rc=$?
  got="$(awk -v t="$tag" '$1 == "TAG" && $2 == t && $4 == "FAIL" { printf "%s%s:%s", sep, $3, $5; sep = " " }' <<<"$out")"
  if [ "$rc" -eq "$want_rc" ] && [ "$got" = "$want" ]; then
    PASS "$id: $prose [rc=$rc, reasons '${got:-none}']"
  else
    FAIL "$id: $prose -- expected rc=$want_rc and reasons '${want:-none}', got rc=$rc and '${got:-none}'"
  fi
}
ctl_g_tag_as() {  # ctl_g_tag_as <repo> <tag> <address> — a commit carrying the tag's entry, tagged annotated under <address>
  local d="$1" tag="$2" address="$3"
  printf '## [%s] — 2026-01-01 — entry\n' "${tag#v}" > "$d/CHANGELOG.md"
  ctl_g_git -C "$d" add -A . && ctl_g_git -C "$d" commit -q --allow-empty -m "$tag" \
    && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_COMMITTER_NAME=fixture GIT_COMMITTER_EMAIL="$address" \
       git -c tag.gpgSign=false -C "$d" tag -a -m "$tag" "$tag"
}
ctl_g_tag_object() {  # ctl_g_tag_object <repo> <tag> <tagger line, or - for none> — a tag object git's porcelain would not write
  local d="$1" tag="$2" who="$3" oid text
  printf '## [%s] — 2026-01-01 — entry\n' "${tag#v}" > "$d/CHANGELOG.md"
  ctl_g_git -C "$d" add -A . && ctl_g_git -C "$d" commit -q --allow-empty -m "$tag"
  text="object $(ctl_g_git -C "$d" rev-parse HEAD)"$'\n'"type commit"$'\n'"tag $tag"$'\n'
  [ "$who" = "-" ] || text="$text$who"$'\n'
  oid="$(ctl_g_git -C "$d" hash-object -t tag -w --stdin --literally <<<"$text"$'\n'"$tag")"
  ctl_g_git -C "$d" update-ref "refs/tags/$tag" "$oid"
}
D="$(ctl_g_repo gtagger)"
ctl_g_tag_as "$D" v2.0.0 'outside@example.org'
ctl_g_verdict "CTL-G-TAGGER" "an annotated tag carrying its entry, under a tagger outside the form, is refused" "$D" v2.0.0 1 'tagger:out-of-form'
ctl_g_tag_as "$D" v2.1.0 'noreply@github.com'
ctl_g_verdict "CTL-G-TAGGER-HOST" "the host's committer address as a tagger is refused — the gate's exception binds commits alone" "$D" v2.1.0 1 'tagger:out-of-form'
ctl_g_tag_as "$D" v2.2.0 '0+fixture--selftest@users.noreply.github.com.example.org'
ctl_g_verdict "CTL-G-TAGGER-LONGER" "the form's domain with more after it is refused" "$D" v2.2.0 1 'tagger:out-of-form'
ctl_g_tag_as "$D" v2.3.0 "${CTL_G_ID/users./}"
ctl_g_verdict "CTL-G-TAGGER-LABEL" "the form's domain without its users label is refused" "$D" v2.3.0 1 'tagger:out-of-form'
ctl_g_tag_as "$D" v2.4.0 "${CTL_G_ID%%@*}@USERS.NOREPLY.GITHUB.COM"
ctl_g_verdict "CTL-G-TAGGER-CASE" "the form's domain in upper case is refused — the comparison is exact, and GitHub writes it in lower case" "$D" v2.4.0 1 'tagger:out-of-form'
printf '## [2.5.0] — 2026-01-01 — entry\n' > "$D/CHANGELOG.md"
ctl_g_git -C "$D" add -A . && ctl_g_git -C "$D" commit -q -m v2.5.0 && ctl_g_git -C "$D" tag v2.5.0
ctl_g_verdict "CTL-G-TAGGER-LIGHT" "a lightweight tag carrying its entry is refused under a reason of its own — it has no tagger to read" "$D" v2.5.0 1 'tagger:no-tagger'
ctl_g_tag_object "$D" v2.6.0 -
ctl_g_verdict "CTL-G-TAGGER-NONE" "a tag object with no tagger line is refused, under the reason a lightweight tag takes" "$D" v2.6.0 1 'tagger:no-tagger'
ctl_g_tag_object "$D" v2.7.0 'tagger fixture <> 1767225600 +0000'
ctl_g_verdict "CTL-G-TAGGER-EMPTY" "a tagger line with an empty address is refused, under the same reason" "$D" v2.7.0 1 'tagger:no-tagger'
ctl_g_release "$D" v2.8.0 '## [2.8.0] — 2026-01-01 — entry'
ctl_g_verdict "CTL-G-SPEC-TAGGER" "an annotated tag carrying its entry, under the id-prefixed form, passes every limb" "$D" v2.8.0 0 ''
ctl_g_tag_as "$D" v2.9.0 'fixture--selftest@users.noreply.github.com'
ctl_g_verdict "CTL-G-SPEC-TAGGER-OLD" "the older form with no id passes" "$D" v2.9.0 0 ''
ctl_g_tag_as "$D" v2.10.0 '0+fixture--selftest[bot]@users.noreply.github.com'
ctl_g_verdict "CTL-G-SPEC-TAGGER-BOT" "a bot's form passes" "$D" v2.10.0 0 ''

# Two limbs, one tag. g.awk keys every observation and every row by the tag and the limb:reason
# pair, so a tag failing both limbs takes two rows with no change to it or to fence.awk, and counts
# once among the failing tags. The first grading proves that from the running reader rather than
# from a reading of it, and the second that one limb's row excuses nothing of the other's.
D="$(ctl_g_repo gtwo)"
ctl_g_git -C "$D" commit -q --allow-empty -m v1.0.0 && ctl_g_git -C "$D" tag v1.0.0
ctl_g_decl "$D" 'v1.0.0  changelog:no-changelog' 'v1.0.0  tagger:no-tagger'
O="$(ch_scan_g "$D")"
ctl_mustnot "CTL-G-SPEC-TWO-LIMBS" G1 "$O" "one tag failing both limbs, with a row for each — the state v0.1.0 is in"
ctl_mustnot "CTL-G-SPEC-TWO-LIMBS-STALE" G2 "$O" "and neither of its two rows is stale"
G_TD="$(awk '$1 == "DENOM" { print $2, $3, $4 }' <<<"$O")"
if [ "$G_TD" = "1 1 2" ]; then
  PASS "CTL-G-TWO-LIMBS-DENOM: one tag read, one failing and two rows — a tag failing two limbs counts once among the failing tags and twice among the rows"
else
  FAIL "CTL-G-TWO-LIMBS-DENOM: wanted the denominators 1 1 2 from one tag failing two limbs under two rows; got '${G_TD:-none}'"
fi
ctl_g_decl "$D" 'v1.0.0  changelog:no-changelog'
O="$(ch_scan_g "$D")"
ctl_mustfire "CTL-G1-OTHER-LIMB" G1 "$O" "the same tag with a row for its changelog failure alone — a row excepts its own limb's reason and nothing else" 1

# The form's definition, as a command, and held to one definition. The gate's control grades the
# rule through check 4 and the arms above grade it through the limb. CTL-G-ONE-FORM holds them to
# the same rule: the pattern stands in the definition, each consumer names that file and runs it as
# a command through a function of its own named identity_in_form, and neither carries the pattern
# itself. A consumer's copy spelled some other way is not seen here, and CONTRIBUTING.md's prose is
# no part of this.
expect_rc 0 "CTL-G-SPEC-FORM" "the definition, run as a command, takes an address in the form" -- "$ROOT/$CH_G_FORM" "$CTL_G_ID"
expect_rc 1 "CTL-G-FORM" "and refuses the host's committer address, which is an exception of the gate's and no part of the form" -- "$ROOT/$CH_G_FORM" 'noreply@github.com'
expect_rc 2 "CTL-G-FORM-ARGS" "and judges nothing without exactly one argument" -- "$ROOT/$CH_G_FORM"
# The login half of the rule: one refusal per login shape it must not take, each on the form's own
# domain, so that the domain, the anchors and the id are right and only the login is wrong. Check 4
# and the limb both reach the definition, so these hold both, and the control's records are left as
# they are. A login widened to anything before the `@` passes every one of these; a login class
# holding a comma, the form a misread of the rule's bracket pair produces, passes those it admits.
G_FD="${CTL_G_ID#*@}"
expect_rc 1 "CTL-G-FORM-LOGIN-DOT" "and refuses a login holding a dot" -- "$ROOT/$CH_G_FORM" "a.b@$G_FD"
expect_rc 1 "CTL-G-FORM-LOGIN-UNDERSCORE" "and a login holding an underscore" -- "$ROOT/$CH_G_FORM" "a_b@$G_FD"
expect_rc 1 "CTL-G-FORM-LOGIN-NONE" "and an empty login with no id" -- "$ROOT/$CH_G_FORM" "@$G_FD"
expect_rc 1 "CTL-G-FORM-LOGIN-ID-ONLY" "and an id with an empty login after it" -- "$ROOT/$CH_G_FORM" "0+@$G_FD"
expect_rc 1 "CTL-G-FORM-LOGIN-HYPHEN" "and a login opening with a hyphen" -- "$ROOT/$CH_G_FORM" "-a@$G_FD"
expect_rc 1 "CTL-G-FORM-LOGIN-COMMA" "and a login holding a comma" -- "$ROOT/$CH_G_FORM" "a,b@$G_FD"
expect_rc 1 "CTL-G-FORM-LOGIN-PLUS" "and a login opening with a plus and no id before it" -- "$ROOT/$CH_G_FORM" "+a@$G_FD"
expect_rc 1 "CTL-G-FORM-LOGIN-TWO-PLUS" "and a login holding a second plus after the id" -- "$ROOT/$CH_G_FORM" "0+a+b@$G_FD"
# The check with no rule beside it says NOT-EVALUATED: a limb with nothing to apply must never read
# as a limb that passed. A copy of the check alone, then beside an empty file, on a tag that passes.
D="$(ctl_g_repo gnoform)"
ctl_g_release "$D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
G_LONE="$WORK/fx/gnoform.lone"
mkdir -p "$G_LONE" && cp "$ROOT/$CH_G_SCRIPT" "$G_LONE/"
g_lone() { ( cd "$D" || exit 9; export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1; "$G_LONE/${CH_G_SCRIPT##*/}" v1.0.0 ); }
expect_rc 2 "CTL-G-FORM-ABSENT" "the release check with no definition beside it says NOT-EVALUATED" -- g_lone
: > "$G_LONE/${CH_G_FORM##*/}"
expect_rc 2 "CTL-G-FORM-EMPTY" "and so does one beside a file that defines no rule" -- g_lone
# A definition that answers 0 to every address, as one carrying an `exit 0` above its rule does. Run
# as a command it would pass every tagger, so the check asks it about one address outside the form
# and one in it before grading, and says NOT-EVALUATED unless it answers 1 and 0. The tag is a
# lightweight one the check refuses beside a sound definition, so a check that took this
# definition's word, or ended with it, exits 0 here rather than 2.
g_plant_form() {  # g_plant_form <dir> — that directory's copy of the definition, with `exit 0` as its second line
  { sed -n 1p "$ROOT/$CH_G_FORM"; printf 'exit 0\n'; sed 1d "$ROOT/$CH_G_FORM"; } > "$1/${CH_G_FORM##*/}"
}
G_PD="$(ctl_g_repo gplant)"
printf '## [1.0.0] — 2026-01-01 — first\n' > "$G_PD/CHANGELOG.md"
ctl_g_git -C "$G_PD" add -A . && ctl_g_git -C "$G_PD" commit -q -m v1.0.0 && ctl_g_git -C "$G_PD" tag v1.0.0
G_PLANT="$WORK/fx/gplant.scripts"
mkdir -p "$G_PLANT" && cp "$ROOT/$CH_G_SCRIPT" "$ROOT/$CH_G_FORM" "$G_PLANT/" && g_plant_form "$G_PLANT"
g_plant() { ( cd "$G_PD" || exit 9; export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1; "$G_PLANT/${CH_G_SCRIPT##*/}" v1.0.0 ); }
expect_rc 2 "CTL-G-FORM-PLANTED" "and so does one beside a definition that answers 0 to every address, on a lightweight tag it refuses beside a sound one" -- g_plant
G_FDEF="$(grep -c -F 'noreply\.github' "$ROOT/$CH_G_FORM")"
G_FCA="$(grep -c -F 'noreply\.github' "$ROOT/.github/workflows/depersonalization.yml")"
G_FCB="$(grep -c -F 'noreply\.github' "$ROOT/$CH_G_SCRIPT")"
G_FNA="$(grep -c -F 'identity_in_form' "$ROOT/.github/workflows/depersonalization.yml")"
G_FNB="$(grep -c -F 'identity_in_form' "$ROOT/$CH_G_SCRIPT")"
if [ "${G_FDEF:-0}" -eq 1 ] && [ "${G_FCA:-1}" -eq 0 ] && [ "${G_FCB:-1}" -eq 0 ] && [ "${G_FNA:-0}" -ge 1 ] && [ "${G_FNB:-0}" -ge 1 ]; then
  PASS "CTL-G-ONE-FORM: the form's pattern stands once, in $CH_G_FORM, and the gate and the release check each run that file as a command through identity_in_form and hold no copy of it"
else
  FAIL "CTL-G-ONE-FORM: wanted the pattern once in $CH_G_FORM and in neither consumer, with both running that file through identity_in_form; read definition=$G_FDEF gate=$G_FCA check=$G_FCB, calls gate=$G_FNA check=$G_FNB"
fi

# The pusher, against a bare remote. Each fixture is a repository whose tree carries the release
# scripts, as a real checkout's does, with a bare repository as its origin, so nothing here leaves
# the suite's own temporary directory and no network is touched. Each arm reads the remote itself,
# after the run, as well as the status: a pusher that pushed and then said it refused passes on the
# status alone. CTL-G-READONLY is untouched by these, because none of them runs in this repository.
ctl_g_push_repo() {  # ctl_g_push_repo <name> — sets P_D, the repository, and P_R, its bare origin
  P_D="$(ctl_g_repo "$1")"; P_R="$WORK/fx/$1.remote.git"
  ctl_g_git init -q --bare "$P_R" && ctl_g_git -C "$P_D" remote add origin "$P_R"
  mkdir -p "$P_D/scripts"
  cp "$ROOT/$CH_G_SCRIPT" "$ROOT/$CH_G_FORM" "$ROOT/$CH_G_PUSH" "$P_D/scripts/"
}
g_push() {  # g_push <repo> <pusher> <arg…> — the pusher, run in <repo> under the fixture's isolation
  local repo="$1" pusher="$2"; shift 2
  ( cd "$repo" || exit 2
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
    "$pusher" "$@" )
}
ctl_g_push_arm() {  # ctl_g_push_arm <id> <prose> <wanted status> <wanted tags on the remote> -- <pusher> <arg…>
  local id="$1" prose="$2" want_rc="$3" want="$4" rc got; shift 5
  g_push "$P_D" "$@" > "$WORK/g.push.out" 2>&1; rc=$?
  got="$(ctl_g_git -C "$P_R" for-each-ref --format='%(refname:strip=2)' | tr '\n' ' ')"
  if [ "$rc" -eq "$want_rc" ] && [ "$got" = "$want" ]; then
    PASS "$id: $prose [rc=$rc, remote holds '${got:-nothing}']"
  else
    FAIL "$id: $prose -- expected rc=$want_rc and the remote holding '${want:-nothing}', got rc=$rc and '${got:-nothing}': $(tail -n 1 "$WORK/g.push.out")"
  fi
}

ctl_g_push_repo gpush
ctl_g_release "$P_D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_push_arm "CTL-G-SPEC-PUSH" "bare remote: a tag that passes the check reaches the remote" 0 'v1.0.0 ' -- "$ROOT/$CH_G_PUSH" v1.0.0
G_PL="$(ctl_g_git -C "$P_D" rev-parse refs/tags/v1.0.0)"; G_PR="$(ctl_g_git -C "$P_R" rev-parse refs/tags/v1.0.0)"
if [ -n "$G_PL" ] && [ "$G_PL" = "$G_PR" ]; then
  PASS "CTL-G-SPEC-PUSH-SAME: the remote holds the tag object this clone made, not a tag of the same name"
else
  FAIL "CTL-G-SPEC-PUSH-SAME: the remote's v1.0.0 reads '$G_PR' where this clone holds '$G_PL'"
fi
ctl_g_push_arm "CTL-G-PUSH-EXISTS" "bare remote: a tag the remote already has is refused, whatever this clone holds" 3 'v1.0.0 ' -- "$ROOT/$CH_G_PUSH" v1.0.0
ctl_g_git -C "$P_D" tag -d v1.0.0 > /dev/null
ctl_g_git -C "$P_D" commit -q --allow-empty -m moved && ctl_g_git -C "$P_D" tag -a -m moved v1.0.0
ctl_g_push_arm "CTL-G-PUSH-MOVED" "bare remote: a tag moved here is refused rather than moved on the remote" 3 'v1.0.0 ' -- "$ROOT/$CH_G_PUSH" v1.0.0
G_PR2="$(ctl_g_git -C "$P_R" rev-parse refs/tags/v1.0.0)"
if [ -n "$G_PR2" ] && [ "$G_PR2" = "$G_PR" ]; then
  PASS "CTL-G-PUSH-MOVED-KEPT: the remote's tag still names the object it was first given"
else
  FAIL "CTL-G-PUSH-MOVED-KEPT: the remote's v1.0.0 moved from '$G_PR' to '$G_PR2'"
fi

ctl_g_push_repo gpushno
ctl_g_release "$P_D" v1.1.0 '-'
ctl_g_push_arm "CTL-G-PUSH-REFUSED" "bare remote: a tag the check refuses stays off the remote — the changelog limb" 1 '' -- "$ROOT/$CH_G_PUSH" v1.1.0
ctl_g_tag_as "$P_D" v1.2.0 'outside@example.org'
ctl_g_push_arm "CTL-G-PUSH-TAGGER" "bare remote: and the tagger limb, which reaches the push with no wiring of its own" 1 '' -- "$ROOT/$CH_G_PUSH" v1.2.0
printf '## [1.3.0] — 2026-01-01 — entry\n' > "$P_D/CHANGELOG.md"
ctl_g_git -C "$P_D" add -A . && ctl_g_git -C "$P_D" commit -q -m v1.3.0 && ctl_g_git -C "$P_D" tag v1.3.0
ctl_g_push_arm "CTL-G-PUSH-LIGHT" "bare remote: a lightweight tag stays off the remote" 1 '' -- "$ROOT/$CH_G_PUSH" v1.3.0
ctl_g_push_arm "CTL-G-PUSH-ABSENT" "bare remote: a tag this clone does not hold names no commit to compare, and stops the push at exit 2" 2 '' -- "$ROOT/$CH_G_PUSH" v9.9.9
ctl_g_push_arm "CTL-G-PUSH-NAME" "bare remote: an argument that is not vX.Y.Z names no tag here, and stops the push at exit 2" 2 '' -- "$ROOT/$CH_G_PUSH" next
ctl_g_push_arm "CTL-G-PUSH-ARGS" "bare remote: no argument judges nothing and pushes nothing" 2 '' -- "$ROOT/$CH_G_PUSH"
ctl_g_push_arm "CTL-G-PUSH-OPTION" "bare remote: an option is no tag name, so the check's census mode is never what clears a push" 2 '' -- "$ROOT/$CH_G_PUSH" --all

# Any status but 0. The pusher here is the fixture's own copy, so that the check beside it is the
# stub, and the stub is committed so that the comparison, which runs before the check, passes: the
# tag is a real, annotated one the remote lacks, so nothing but the check's status can stop this
# push. CTL-G-PUSH-TWO is what holds exit 2. CTL-G-PUSH-ABSENT and -NAME above also exit 2, but the
# comparison stops them before the check runs, so a pusher that tolerated exit 2 still passes both.
ctl_g_push_repo gpushtwo
printf '#!/usr/bin/env bash\nexit 2\n' > "$P_D/scripts/check-release-tag.sh"
ctl_g_release "$P_D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_push_arm "CTL-G-PUSH-TWO" "bare remote: a check exiting 2 on a tag nothing else would stop stops the push — NOT-EVALUATED is never a clean result" 2 '' -- "$P_D/$CH_G_PUSH" v1.0.0
ctl_g_push_repo gpushany
printf '#!/usr/bin/env bash\nexit 7\n' > "$P_D/scripts/check-release-tag.sh"
ctl_g_release "$P_D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_push_arm "CTL-G-PUSH-ANY" "bare remote: a check exiting 7 stops the push — anything but 0 does" 2 '' -- "$P_D/$CH_G_PUSH" v1.0.0
# The definition CTL-G-FORM-PLANTED plants, committed with the tag so that the comparison passes, as
# it does once such an edit has merged: the fixture's own pusher runs the check beside it, and that
# check runs the planted definition. The tag is lightweight, so a check that took the definition's
# word would exit 0 and the tag would reach the remote.
ctl_g_push_repo gpushplant
g_plant_form "$P_D/scripts"
printf '## [1.0.0] — 2026-01-01 — first\n' > "$P_D/CHANGELOG.md"
ctl_g_git -C "$P_D" add -A . && ctl_g_git -C "$P_D" commit -q -m v1.0.0 && ctl_g_git -C "$P_D" tag v1.0.0
ctl_g_push_arm "CTL-G-PUSH-FORM-PLANTED" "bare remote: a definition answering 0 to every address, committed with the tag, makes the check say NOT-EVALUATED and stops the push" 2 '' -- "$P_D/$CH_G_PUSH" v1.0.0

# The older checkout, once for each release script the comparison holds. The tagged commit's copy
# differs from the one beside the pusher, as it does when a checkout predates a change to it — the
# limb the tagged commit added, say. Each member is a claim of its own, so each has its own arm: a
# comparison that left one out would push past it, and the other two arms would not notice.
for G_SA in "CTL-G-PUSH-STALE gpushold $CH_G_SCRIPT" "CTL-G-PUSH-STALE-FORM gpushold-form $CH_G_FORM" "CTL-G-PUSH-STALE-PUSHER gpushold-pusher $CH_G_PUSH"; do
  read -r G_SID G_SREPO G_SF <<<"$G_SA"
  ctl_g_push_repo "$G_SREPO"
  printf '# a line this checkout does not have\n' >> "$P_D/$G_SF"
  ctl_g_release "$P_D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
  ctl_g_push_arm "$G_SID" "bare remote: a checkout whose $G_SF differs from the tagged commit's pushes nothing, whatever its own check would say" 2 '' -- "$ROOT/$CH_G_PUSH" v1.0.0
done

# A tagged commit with no release scripts at all, as a tag on an older commit is.
D="$(ctl_g_repo gpushbare)"; P_R="$WORK/fx/gpushbare.remote.git"
ctl_g_git init -q --bare "$P_R" && ctl_g_git -C "$D" remote add origin "$P_R"
ctl_g_release "$D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
P_D="$D"
ctl_g_push_arm "CTL-G-PUSH-PREDATES" "bare remote: a tagged commit that carries no release scripts pushes nothing" 2 '' -- "$ROOT/$CH_G_PUSH" v1.0.0

# The one tag. A clone configured to follow tags would carry every annotated tag its push reaches,
# and this one has a second annotated tag on the same commit.
ctl_g_push_repo gpushone
ctl_g_release "$P_D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_git -C "$P_D" tag -a -m other v1.0.1
ctl_g_git -C "$P_D" config push.followTags true
ctl_g_push_arm "CTL-G-SPEC-PUSH-ONE" "bare remote: under push.followTags the one tag named reaches the remote, and no other tag and no branch" 0 'v1.0.0 ' -- "$ROOT/$CH_G_PUSH" v1.0.0

# The remote's own word: one that refuses the push, and one that takes it and does not hold the tag
# afterwards. PUSHED states what origin reads back, so the second is not reported as pushed.
ctl_g_push_repo gpushhook
ctl_g_release "$P_D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
mkdir -p "$P_R/hooks"
printf '#!/bin/sh\nexit 1\n' > "$P_R/hooks/pre-receive"; chmod +x "$P_R/hooks/pre-receive"
ctl_g_push_arm "CTL-G-PUSH-REMOTE-REFUSES" "bare remote: a remote that refuses the push is reported as refused" 3 '' -- "$ROOT/$CH_G_PUSH" v1.0.0
rm -f "$P_R/hooks/pre-receive"
printf '#!/bin/sh\ngit update-ref -d refs/tags/v1.0.0\n' > "$P_R/hooks/post-receive"; chmod +x "$P_R/hooks/post-receive"
ctl_g_push_arm "CTL-G-PUSH-NO-READBACK" "bare remote: a remote that accepts the push and does not hold the tag afterwards is not reported as pushed" 3 '' -- "$ROOT/$CH_G_PUSH" v1.0.0

# No origin to read: the check passed, and the push cannot be attempted.
ctl_g_push_repo gpushnone
ctl_g_release "$P_D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_git -C "$P_D" remote remove origin
ctl_g_push_arm "CTL-G-PUSH-NOORIGIN" "bare remote: a clone with no origin says it could not read one" 3 '' -- "$ROOT/$CH_G_PUSH" v1.0.0

# CTL-G-RETRO — the real defect. v0.34.0 was the first release cut after the release procedure was
# rewritten, and it was tagged on its release merge before its entry landed. This arm reads the
# real tags, so it needs the full-history checkout, and a missing tag FAILS it rather than skipping.
G_RO="$(g_run "$ROOT" "$CH_G_RETRO_FAIL" 2>&1)"; G_RRC=$?
G_RWHY="$(awk -v t="$CH_G_RETRO_FAIL" '$1 == "TAG" && $2 == t && $4 == "FAIL" { print $3 ":" $5 }' <<<"$G_RO")"
if [ "$G_RRC" -eq 1 ] && [ "$G_RWHY" = "changelog:no-entry" ]; then
  PASS "CTL-G-RETRO: the release check refuses $CH_G_RETRO_FAIL, a tag this repository actually shipped without its own entry — exit 1, changelog:no-entry. It is the one arm that grades the check against a tag the repository published without its entry"
else
  FAIL "CTL-G-RETRO: MUST REFUSE $CH_G_RETRO_FAIL with exit 1 and changelog:no-entry; got exit $G_RRC and '${G_RWHY:-no verdict}'. Exit 2 means the tag is absent from this checkout — CI must check out with fetch-depth: 0"
fi
G_SO="$(g_run "$ROOT" "$CH_G_RETRO_PASS" 2>&1)"; G_SRC=$?
G_SCL="$(awk -v t="$CH_G_RETRO_PASS" '$1 == "TAG" && $2 == t && $3 == "changelog" { print $4 }' <<<"$G_SO")"
G_STG="$(awk -v t="$CH_G_RETRO_PASS" '$1 == "TAG" && $2 == t && $3 == "tagger" { print $4 }' <<<"$G_SO")"
if [ "$G_SRC" -eq 0 ] && [ "$G_SCL" = "PASS" ] && [ "$G_STG" = "PASS" ]; then
  PASS "CTL-G-SPEC-RETRO: the release check passes $CH_G_RETRO_PASS, a tag this repository shipped carrying its own entry as the newest and a tagger in the form — exit 0, each limb read for itself. Without this arm, a check that refused every tag would pass CTL-G-RETRO"
else
  FAIL "CTL-G-SPEC-RETRO: MUST PASS $CH_G_RETRO_PASS with exit 0 on each limb; got exit $G_SRC, changelog '${G_SCL:-no verdict}' and tagger '${G_STG:-no verdict}'"
fi
ctl_g_verdict "CTL-G-TAGGER-RETRO" "$CH_G_RETRO_TAGGER, a lightweight tag this repository actually shipped carrying its own entry, fails the tagger limb and no other" "$ROOT" "$CH_G_RETRO_TAGGER" 1 'tagger:no-tagger'

# CTL-G-READONLY — the check rewrites nothing it can be compared on here. This worktree's HEAD,
# every tag and the working tree, read before the check first ran on this repository (group G,
# above), must be identical after every run of it here — the group's census, the two -RETRO arms
# and one more census — and the snapshot must not be empty. The refs other sessions move are not
# snapshotted, by choice; the controls below hold what is compared, and CTL-G-READONLY-PRIVATE
# reads the rest in a private clone.
g_run "$ROOT" --all > /dev/null 2>&1
G_REF1="$(g_ro_snap "$ROOT")"
G_ST1="$(git -C "$ROOT" status --porcelain=v1 --untracked-files=all)"
G_RONT="$(awk 'index($0, "refs/tags/") == 1 { n++ } END { print n + 0 }' <<<"$G_REF0")"
if [ -n "$G_REF0" ] && [ "$G_REF0" = "$G_REF1" ] && [ "$G_ST0" = "$G_ST1" ]; then
  PASS "CTL-G-READONLY: every run of the release check on this repository left this worktree's HEAD, every tag ($G_RONT read) and the working tree exactly as they were before its first run. The other refs are not snapshotted, by choice, because other sessions sharing a clone move them; CTL-G-READONLY-PRIVATE reads every ref around a run of the check in a private clone"
else
  FAIL "CTL-G-READONLY: this worktree's HEAD, a tag or the working tree differs from its state before the release check first ran here, or nothing was read — the release check must never write. In a clone other sessions share, two other causes are possible: a tag fetched by another process during this run, or a commit made on this worktree's branch by another session during it. Run the suite again; a difference that repeats is the check's"
fi

# The controls of CTL-G-READONLY, on fixture repositories no other process shares, each comparing
# a snapshot before and after through the same test the real arm uses. A stand-in for the release
# check runs it and then makes one git write, so a positive control has a write to see; it is
# assembled with printf, so this file carries no writer of its own.
ctl_g_ro_writer() {  # ctl_g_ro_writer <file> <git argument...> — the release check, then that one git write
  local f="$1"; shift
  { printf '#!/usr/bin/env bash\n'
    printf '%q "$@"; rc=$?\n' "$ROOT/$CH_G_SCRIPT"
    printf 'git'; printf ' %q' "$@"; printf '\n'
    printf 'exit "$rc"\n'
  } > "$f" && chmod +x "$f"
}
g_ro_run() {  # g_ro_run <repo> <script> <arg…> — <script> run in <repo> under the fixture's isolation, as g_run runs the check
  local repo="$1" script="$2"; shift 2
  ( cd "$repo" || exit 2
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
    "$script" "$@" ) > /dev/null 2>&1
}
D="$(ctl_g_repo gro)"
ctl_g_release "$D" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
ctl_g_git -C "$D" commit -q --allow-empty -m later
ctl_g_ro_writer "$WORK/g-writer-tag.sh" tag ctl-written-by-check HEAD
ctl_g_ro_writer "$WORK/g-writer-head.sh" checkout -q --detach
G_RA="$(g_ro_snap "$D")"; g_ro_run "$D" "$WORK/g-writer-tag.sh" --all; G_RB="$(g_ro_snap "$D")"
if [ -n "$G_RA" ] && [ "$G_RA" != "$G_RB" ]; then
  PASS "CTL-G-READONLY-WRITE: a stand-in for the release check that tags its commit after running it is seen — the snapshot the real arm compares differs"
else
  FAIL "CTL-G-READONLY-WRITE: a stand-in that writes a tag after running the release check must change the snapshot the real arm compares, which read '${G_RA:-nothing}' before and '${G_RB:-nothing}' after"
fi
G_RA="$(g_ro_snap "$D")"; g_ro_run "$D" "$WORK/g-writer-head.sh" --all; G_RB="$(g_ro_snap "$D")"
if [ -n "$G_RA" ] && [ "$G_RA" != "$G_RB" ]; then
  PASS "CTL-G-READONLY-HEAD: a stand-in that detaches this worktree's HEAD after running the release check is seen — the snapshot differs"
else
  FAIL "CTL-G-READONLY-HEAD: a stand-in that detaches HEAD after running the release check must change the snapshot the real arm compares, which read '${G_RA:-nothing}' before and '${G_RB:-nothing}' after"
fi
# CTL-G-READONLY-OTHER — the negative control. The refs other sessions move in a shared clone, each
# moved between the two snapshots around a run of the real check. The snapshot the real arm compares
# stays equal, while every ref, read the private arm's way, shows that the moves landed.
G_RA="$(g_ro_snap "$D")"; G_RFA="$(g_ro_all "$D")"
G_RC="$(ctl_g_git -C "$D" rev-parse 'HEAD~1')"
for G_RR in refs/remotes/origin/main refs/heads/other refs/pull/1/head refs/stash; do ctl_g_git -C "$D" update-ref "$G_RR" "$G_RC"; done
g_run "$D" --all > /dev/null 2>&1
G_RB="$(g_ro_snap "$D")"; G_RFB="$(g_ro_all "$D")"
if [ -n "$G_RA" ] && [ "$G_RA" = "$G_RB" ] && [ "$G_RFA" != "$G_RFB" ]; then
  PASS "CTL-G-READONLY-OTHER: a remote-tracking ref, another branch, a pull ref and the stash, moved during a run of the release check, leave the snapshot the real arm compares equal — another session's move is not taken for a write"
else
  FAIL "CTL-G-READONLY-OTHER: refs other sessions move must leave the compared snapshot equal while every ref shows the moves; the compared snapshot read '${G_RA:-nothing}' before and '${G_RB:-nothing}' after"
fi
# CTL-G-READONLY-EMPTY — the real arm's something-was-read limb can fire: in a directory that is no
# repository the snapshot is empty, where in the fixture repository it opens with this worktree's HEAD.
mkdir -p "$WORK/fx/gro-none"
G_RE="$(export GIT_CEILING_DIRECTORIES="$WORK/fx"; g_ro_snap "$WORK/fx/gro-none")"
G_RR="$(g_ro_snap "$D")"
if [ -z "$G_RE" ] && [[ "$G_RR" == 'HEAD '* ]]; then
  PASS "CTL-G-READONLY-EMPTY: the compared snapshot is empty in a directory that is no repository and opens with HEAD in one that is, so the real arm's something-was-read limb can fail"
else
  FAIL "CTL-G-READONLY-EMPTY: the compared snapshot must be empty in a directory that is no repository and open with HEAD in one that is; read '${G_RE:-nothing}' and '${G_RR:-nothing}'"
fi
# CTL-G-READONLY-PRIVATE — the refs the real arm does not compare. A private clone with an origin,
# which has moved on since the clone, so a fetch would move a ref: every ref and each pseudo-ref a
# write leaves, read around runs of the real check, census and argument both, must be unchanged.
# Nothing else moves refs here, so this reads every write, a fetch included, that the snapshot on
# this repository is blind to. CTL-G-READONLY-FETCH is its positive control.
S="$(ctl_g_repo groprivsrc)"
ctl_g_release "$S" v1.0.0 '## [1.0.0] — 2026-01-01 — first'
D="$WORK/fx/gropriv"
ctl_g_git clone -q "file://$S" "$D"
ctl_g_git -C "$S" commit -q --allow-empty -m later
ctl_g_ro_writer "$WORK/g-writer-fetch.sh" fetch -q origin
G_RA="$(g_ro_all "$D")"
g_run "$D" --all > /dev/null 2>&1; g_run "$D" v1.0.0 > /dev/null 2>&1
G_RB="$(g_ro_all "$D")"
if [ -n "$G_RA" ] && [ "$G_RA" = "$G_RB" ]; then
  PASS "CTL-G-READONLY-PRIVATE: in a private clone with an origin, the release check's census and its run on one tag left every ref and every pseudo-ref a write leaves exactly as they were"
else
  FAIL "CTL-G-READONLY-PRIVATE: in a private clone the release check must leave every ref and pseudo-ref as it was, or nothing was read; read '${G_RA:-nothing}' before and '${G_RB:-nothing}' after"
fi
g_ro_run "$D" "$WORK/g-writer-fetch.sh" --all
G_RC="$(g_ro_all "$D")"
if [ -n "$G_RB" ] && [ "$G_RB" != "$G_RC" ]; then
  PASS "CTL-G-READONLY-FETCH: a stand-in for the release check that fetches from origin after running it is seen in that private clone — the snapshot of every ref differs"
else
  FAIL "CTL-G-READONLY-FETCH: a stand-in that fetches after running the release check must change the private clone's snapshot of every ref, which read '${G_RB:-nothing}' before and '${G_RC:-nothing}' after"
fi

# ── H ────────────────────────────────────────────────────────────────────────────
# Each fixture is a small tree — a charter carrying the heading and its fenced tree, a map
# carrying the row, and the files the directory holds — graded by the SAME ch_scan_h that graded
# the tracked tree above. The heading, the directory and the two document names come from the
# constants, and the citation a conforming row carries is built from them, so no fixture can
# drift from the surface the group binds. A must-not-fire arm does not rest on silence alone: it
# requires the exact number of entries the fixture enumerates and holds, so an extractor that
# went quiet because it read nothing reads red here and not green. And no H arm goes through the
# must-not wrapper above, which passes on an empty output: where a code must stand ALONE, the
# arm requires the exact number of findings and that every one of them is that code.
H_T='├── '; H_L='└── '; H_B='│   '; H_A='←'
CTL_H_CITE="the *${CH_H_HEAD#"## "}* section of [\`$CH_H_DOC\`]($CH_H_DOC) lists the folder's top-level entries"
CTL_H_ROW="| \`$CH_H_DIR/\` | Reference documents, from decision records to notes. Browse them in [\`$CH_H_DIR/\`]($CH_H_DIR/); $CTL_H_CITE |"
H_C1="${H_B}${H_T}adr/          ${H_A} decision records"
H_C2="${H_B}${H_T}alpha.md      ${H_A} the first document"
H_C3="${H_B}${H_L}beta.md       ${H_A} the second document"

ctl_h_mk() {  # ctl_h_mk <name> — a fixture root holding the directory and nothing in it; its path on stdout
  local d="$WORK/fx/$1"
  mkdir -p "$d/$CH_H_DIR"
  printf '%s\n' "$d"
}
ctl_h_files() {  # ctl_h_files <root> <relpath...> — one file at each path
  local d="$1" f; shift
  for f in "$@"; do mkdir -p "$(dirname "$d/$f")"; printf 'A fixture file.\n' > "$d/$f"; done
}
ctl_h_tree() {  # ctl_h_tree <node-line> <line...> — the fenced tree's lines: a root, two entries, the node, the arguments, a last entry
  local node="$1" l; shift
  printf 'fixture/\n%sCLAUDE.md     %s the charter\n%sagents/\n%s%s00-fixture.md\n' "$H_T" "$H_A" "$H_T" "$H_B" "$H_L"
  printf '%s\n' "$node"
  for l in "$@"; do printf '%s\n' "$l"; done
  printf '%sscripts/      %s the suites\n    %sfx.sh\n' "$H_L" "$H_A" "$H_L"
}
ctl_h_doc() {  # ctl_h_doc <root> <line...> — the charter: the heading, then one fence whose node carries the arguments
  local d="$1"; shift
  { printf '# Fixture charter\n\n%s\n\n```\n' "$CH_H_HEAD"
    ctl_h_tree "${H_T}${CH_H_DIR}/    ${H_A} reference documents" "$@"
    printf '```\n\n### After the tree\n\nNothing below the fence is read.\n'
  } > "$d/$CH_H_DOC"
}
ctl_h_map() {  # ctl_h_map <root> <row...> — the map: a table holding each argument as a row
  local d="$1" r; shift
  { printf '# Fixture\n\n## Repository map\n\n| Path | What is there |\n|---|---|\n| `%s` | The charter |\n' "$CH_H_DOC"
    for r in "$@"; do printf '%s\n' "$r"; done
    printf '| `scripts/` | The suites |\n'
  } > "$d/$CH_H_MAP"
}
ctl_h_scan() { ch_list_f_dir "$1" > "$WORK/list.hfx"; ch_scan_h "$1" "$WORK/list.hfx"; }
ctl_h_quiet() {  # ctl_h_quiet <label> <output> <enumerated> <listed> <what-was-planted>
  local label="$1" out="$2" we="$3" wd="$4" what="$5" n e d
  n="$(grep -c '^FINDING ' <<<"$out" || true)"
  e="$(awk '$1 == "DENOM" { print $2 }' <<<"$out")"; d="$(awk '$1 == "DENOM" { print $3 }' <<<"$out")"
  if [ "${n:-1}" -eq 0 ] && [ "${e:-none}" = "$we" ] && [ "${d:-none}" = "$wd" ]; then
    PASS "$label: no code fired — $what — and the extractor read exactly $we enumerated and $wd listed entr(ies), so the silence is its verdict over what was planted"
  else
    FAIL "$label: MUST NOT FIRE — $what — and must read exactly $we enumerated and $wd listed entr(ies); the extractor reported ${n:-no} finding(s), ${e:-no} enumerated and ${d:-no} listed"
  fi
}
# ctl_h_solely <label> <output> <code> <n> <what> [<needle> [<absent>]] — the output carries EXACTLY
# <n> findings and every one of them is <code>. This is the predicate a WITHHELD verdict needs: a
# must-not-fire test passes when the extractor printed nothing at all, and this one cannot. With
# a sixth argument that code's record must carry <needle>, and with a seventh it must not carry
# <absent> — how an arm requires a failure to name what the reader met, and only when it met it.
ctl_h_solely() {
  local label="$1" out="$2" code="$3" want="$4" what="$5" needle="${6:-}" absent="${7:-}" n c rec
  ctl_arm "$code"
  n="$(grep -c '^FINDING ' <<<"$out" || true)"
  c="$(n_code "$out" "$code")"
  rec="$(awk -v c="$code" '$1 == "FINDING" && $2 == c' <<<"$out")"
  if [ "${n:-0}" -ne "$want" ] || [ "${c:-0}" -ne "$want" ]; then
    FAIL "$label: MUST BE THE ONLY CODE — $what — and $code must be reported exactly $want time(s) with no other finding beside it; the extractor reported ${n:-no} finding(s), ${c:-0} of them $code. An extractor that printed nothing reads red here, where a must-not-fire test would have passed"
  elif [ -n "$needle" ] && [ "${rec#*"$needle"}" = "$rec" ]; then
    FAIL "$label: $code stood alone, and its record does not name what the reader met — $what — it must carry '$needle' and reads: $rec"
  elif [ -n "$absent" ] && [ "${rec#*"$absent"}" != "$rec" ]; then
    FAIL "$label: $code stood alone, and its record names something this fixture does not hold — $what — it must not carry '$absent' and reads: $rec"
  else
    PASS "$label: $code fired ($c) and no other code did — $what"
  fi
}
# ctl_h_rec <label> <output> <record> <what> — the output carries that exact record, once. The
# record is handed to awk through the environment, so a name holding a quote is compared as it is.
ctl_h_rec() {
  local label="$1" out="$2" want="$3" what="$4" n
  ctl_arm "${want%% *}"
  n="$(CTL_H_WANT="FINDING $want" awk '$0 == ENVIRON["CTL_H_WANT"] { n++ } END { print n + 0 }' <<<"$out")"
  if [ "$n" -eq 1 ]; then
    PASS "$label: the extractor printed the record '$want' — $what"
  else
    FAIL "$label: MUST PRINT the record '$want' exactly once — $what; the extractor printed: $(grep '^FINDING ' <<<"$out" | tr '\n' ';')"
  fi
}

# The conformant fixture. It is also what group MD probes: the registered assertion PASSes over
# it, so removing the extractor flips a pass and not a verdict that was already red.
H_CLEAN="$(ctl_h_mk hclean)"
ctl_h_doc "$H_CLEAN" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$H_CLEAN" "$CTL_H_ROW"
ctl_h_files "$H_CLEAN" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
ch_list_f_dir "$H_CLEAN" > "$WORK/list.hclean"
O="$(ch_scan_h "$H_CLEAN" "$WORK/list.hclean")"
ctl_h_quiet "CTL-H-CLEAN" "$O" 3 3 "a charter naming a directory and two files under the node, a tree holding exactly those, and a map row that describes by category, links the directory and cites the charter by link and by section name"

D="$(ctl_h_mk h1)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md" "$CH_H_DIR/gamma.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H1" H1 "$O" "a file lands under the directory and the enumeration gains no line — the drift this repository shipped, where every required check stayed green because nothing compared the list with the directory" 1
ctl_h_rec "CTL-H1-UNMET" "$O" "H1 - gamma.md" "no line of the fence names that file, so the record carries no line and the remedy printed for it is to add one: the reader claims to have met a line only where it did"

D="$(ctl_h_mk h1dir)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md" "$CH_H_DIR/extra/one.md" "$CH_H_DIR/extra/two.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H1-DIR" H1 "$O" "a DIRECTORY holding two files lands under the directory — the arity is the assertion: one unnamed entry, not one per file inside it" 1

# CTL-H1-MET-* — the line EXISTS and the reader did not take it as an entry. One child line loses
# its prefix group: it reads as a root-level line, which closes the subtree, so the entry below it
# is passed over too. Reported bare, both read as lines somebody has to add; each record must
# carry the line that names its entry and where the reader met it.
D="$(ctl_h_mk h1metroot)"
ctl_h_doc "$D" "$H_C1" "${H_T}alpha.md      ${H_A} this line lost its prefix group" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_rec "CTL-H1-MET-ROOT" "$O" "H1 12:at-the-root-level alpha.md" "a child line written with no prefix group stands at the tree's root level, at the fixture charter's line 12 — the entry is named, on a line that is not a direct child of the node"
ctl_h_rec "CTL-H1-MET-OUTSIDE" "$O" "H1 13:outside-the-subtree beta.md" "and that root-level line closed the subtree, so the intact child line below it, line 13, was read outside it — the second entry is reported with ITS line, where a bare report asks for two lines that both exist"

D="$(ctl_h_mk h1metbelow)"
ctl_h_doc "$D" "$H_C1" "${H_B}${H_B}${H_T}alpha.md      ${H_A} this line gained a prefix group" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_rec "CTL-H1-MET-BELOW" "$O" "H1 12:below-a-child alpha.md" "a child line written one prefix group too deep is a line BELOW a child, read past by rule — its entry is reported with that line, and not as a line to add"

# CTL-H1-QUOTED — the directory's names are read NUL-delimited. The fixture is a repository,
# because the display form is git's and a plain directory listing cannot show it: one tracked
# top-level entry carries a double quote in its name, which git prints quoted and escaped. Read
# NUL-delimited the entry is counted and, being unnamed, is H1; read in the display form the same
# tree holds one entry fewer and prints no finding for it. Both halves are the assertion.
#
# CTL-H1-SUFFIX — the same lister names EVERY file under the directory, not only markdown. A
# second tracked top-level entry of that repository carries another suffix, and the enumeration
# does not name it either. Both reads hold it and each reports it as H1; a lister narrowed to
# markdown holds no such entry, and prints no record for it.
D="$(ctl_g_repo hquoted)"
HQ_NAME='ga"mma.md'
HQ_OTHER='delta.txt'
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md" "$CH_H_DIR/$HQ_NAME" "$CH_H_DIR/$HQ_OTHER"
ctl_g_git -C "$D" add -- "$CH_H_DOC" "$CH_H_MAP" "$CH_H_DIR"
ch_list_h_real "$D" > "$WORK/list.hq"
O="$(ch_scan_h "$D" "$WORK/list.hq")"
ctl_h_rec "CTL-H1-QUOTED" "$O" "H1 - $HQ_NAME" "a tracked top-level entry whose name git quotes in its display listing is still an entry, and the enumeration does not name it"
ctl_h_rec "CTL-H1-SUFFIX" "$O" "H1 - $HQ_OTHER" "a tracked top-level entry that is not markdown is still an entry, and the enumeration does not name it — the listing names every file under the directory whatever its suffix, and a lister narrowed to markdown would hold no such entry to report"
HQ_NUL="$(awk '$1 == "DENOM" { print $3 }' <<<"$O")"
ch_list_f_real "$D" > "$WORK/list.hqd"
O="$(ch_scan_h "$D" "$WORK/list.hqd")"
HQ_DISP="$(awk '$1 == "DENOM" { print $3 }' <<<"$O")"
HQ_DISP_N="$(grep -c '^FINDING ' <<<"$O" || true)"
HQ_DISP_OTHER="$(CTL_H_WANT="FINDING H1 - $HQ_OTHER" awk '$0 == ENVIRON["CTL_H_WANT"] { n++ } END { print n + 0 }' <<<"$O")"
if [ "${HQ_NUL:-0}" -eq 5 ] && [ "${HQ_DISP:-0}" -eq 4 ] && [ "${HQ_DISP_N:-0}" -eq 1 ] && [ "${HQ_DISP_OTHER:-0}" -eq 1 ]; then
  PASS "CTL-H1-QUOTED-DISPLAY: the same repository listed in git's display form holds $HQ_DISP entr(ies) to the NUL-delimited read's $HQ_NUL, and its one finding is H1 on $HQ_OTHER, the unnamed entry git does not quote — the quoted line opens with a quote and not with the directory, so that entry falls out of the comparison without a finding. That is the read the group does not use, and the difference is what arm CTL-H1-QUOTED measures"
else
  FAIL "CTL-H1-QUOTED-DISPLAY: the NUL-delimited read must hold 5 entr(ies) and the display-form read 4, with one finding, H1 on $HQ_OTHER; they held ${HQ_NUL:-none} and ${HQ_DISP:-none}, and the display-form read reported ${HQ_DISP_N:-no} finding(s), ${HQ_DISP_OTHER:-0} of them that record. Unless the two reads differ on this fixture by the quoted entry and nothing else, arm CTL-H1-QUOTED cannot tell the read the group uses from the one it replaced"
fi

D="$(ctl_h_mk h2)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H2" H2 "$O" "the enumeration names a file the directory does not hold — the other direction, which a walk starting from the directory cannot see at all" 1
ctl_h_solely "CTL-H2-NOT-H1" "$O" H2 1 "every file the directory holds is named, so the missing one is H2's alone"

D="$(ctl_h_mk hrename)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta-two.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H-RENAME" H1 "$O" "a file is renamed and its line is not — the new name is in the tree and unnamed" 1
ctl_mustfire "CTL-H-RENAME-LINE" H2 "$O" "and the old name is still enumerated with nothing behind it: one event, graded once in each direction" 1

D="$(ctl_h_mk hannot)"
ctl_h_doc "$D" "${H_B}${H_T}adr/   ${H_A} every decision, one file each — REWORDED, with 12 files named in passing" "${H_B}${H_T}alpha.md" "${H_B}${H_L}beta.md ${H_A} beta.md gamma.md delta/ — names inside an annotation are not entries"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_quiet "CTL-H-SPEC-ANNOT" "$O" 3 3 "only the text after the annotation mark changes: one annotation is rewritten, one removed, and one names other files"

D="$(ctl_h_mk hnested)"
ctl_h_doc "$D" "$H_C1" "${H_B}${H_B}${H_T}README.md   ${H_A} the index" "${H_B}${H_B}${H_L}ADR-001-fixture.md" "$H_C2" "$H_C3"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/README.md" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_quiet "CTL-H-SPEC-NESTED" "$O" 3 3 "two lines sit BELOW a child node and two files sit inside that child on disk: a nested line is not a direct child and a nested file is not a top-level entry, so neither side's count moves"

D="$(ctl_h_mk helsewhere)"
{ printf '# Fixture charter\n\n```\n%s\n```\n\n%s\n\n```\n' "$CH_H_HEAD" "$CH_H_HEAD"
  printf 'fixture/\n%sexamples/\n%s%s%s/\n%s    %szeta.md\n' "$H_T" "$H_B" "$H_L" "$CH_H_DIR" "$H_B" "$H_L"
  printf '%s%s/\n%s\n%s\n%s\n%sscripts/\n```\n' "$H_T" "$CH_H_DIR" "$H_C1" "$H_C2" "$H_C3" "$H_L"
} > "$D/$CH_H_DOC"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "examples/$CH_H_DIR/zeta.md" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_quiet "CTL-H-SPEC-ELSEWHERE" "$O" 3 3 "the heading's text also stands inside an earlier fenced block, and a node of the same name sits one level down under another entry: neither is the heading nor the node, so the entries are the root-level node's alone"

D="$(ctl_h_mk h3)"
ctl_h_doc "$D" "$H_C1" "# gamma.md was added here as a note" "$H_C2" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H3" H3 "$O" "a line inside the subtree is not a tree line — a note somebody added between two entries. It is refused rather than skipped: a skipped line that names an absent file would be an entry nothing compares" 1

D="$(ctl_h_mk h3path)"
ctl_h_doc "$D" "${H_B}${H_T}adr/README.md   ${H_A} the index" "$H_C2" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/README.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H3-PATH" H3 "$O" "a direct child is written as a path of two segments — it names something below the top level where a top-level entry belongs, and reading its first segment would be a guess" 1

D="$(ctl_h_mk h3dup)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "${H_B}${H_T}beta.md" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H3-DUP" H3 "$O" "one entry is named on two lines — a set comparison alone would pass it, since the set of names still equals the directory" 1

D="$(ctl_h_mk h0)"
ctl_h_doc "$D"; ctl_h_map "$D" "$CTL_H_ROW"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H0" H0 "$O" "the node carries no entry and the directory holds no file — an empty surface, where two empty sets agree and a comparison would read clean" 1

D="$(ctl_h_mk h0enum)"
ctl_h_doc "$D"; ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H0-ENUM" H0 "$O" "the extraction is EMPTY while the directory holds files — the state a rewritten fence produces. It is a broken read and is reported as one" 1
ctl_h_solely "CTL-H0-ENUM-WITHHELD" "$O" H0 1 "under H0 no per-entry finding is printed: reporting every file as unnamed would be a verdict over a list that was never read"

D="$(ctl_h_mk h0dir)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"; ctl_h_map "$D" "$CTL_H_ROW"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H0-DIR" H0 "$O" "the enumeration names entries and the listing holds none under the directory — a relocated directory or an empty listing, never a tree every entry left" 1
ctl_h_solely "CTL-H0-DIR-WITHHELD" "$O" H0 1 "under H0 no per-entry finding is printed in this direction either"

# CTL-H0-WHOLE — the whole of the withholding, on one fixture. It plants the defect behind EVERY
# other code this group emits, and is graded twice. Before the surface is broken, each of those
# codes must fire once, which is what shows the fixture carries them. Then the heading is doubled,
# and the one finding printed must be H0: an unmeasured surface reports its cause and nothing
# else, whichever verdicts it would otherwise have reached.
#
# CTL-H-MD-EACH and CTL-H-MD-WITHHELD — the same fixture, in both states, read by h_assert. The
# other H arms grade the records the extractor prints, or run h_assert where nothing is wrong
# (CTL-H-MD-PRESENT), and group MD's registration removes the extractor; these two grade what the
# verdict function does with records that ARE there. Before the heading is doubled it must report
# one PASS, for H0, and a FAIL for each of the other codes: a verdict that cannot fail reads here
# as a second PASS. After, it must report no PASS and one FAIL. Both entry counts are still
# non-zero then and the row is still found once, which the arm requires of the extractor's own
# denominators, so the H0 the extractor reported is all that makes the surface unmeasured — and a
# measurement state that ignored it would print a PASS for every code. Each call runs inside a
# probe subshell, with no subject removed.
ctl_arm H0
D="$(ctl_h_mk h0whole)"
ctl_h_doc "$D" "$H_C1" "# a note between two entries" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | Decision records, in \`adr/\` |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/gamma.md"
ch_list_f_dir "$D" > "$WORK/list.hwhole"
O="$(ctl_h_scan "$D")"
HW_EACH="$(n_code "$O" H1) $(n_code "$O" H2) $(n_code "$O" H3) $(n_code "$O" H4) $(n_code "$O" H5)"
HW_ALL="$(grep -c '^FINDING ' <<<"$O" || true)"
HW_V_EACH="$(md_probe zzq_h_no_such_subject h_assert "$D" "$WORK/list.hwhole")"
printf '\n%s\n\nA second section of the same name.\n' "$CH_H_HEAD" >> "$D/$CH_H_DOC"
O="$(ctl_h_scan "$D")"
HW_N="$(grep -c '^FINDING ' <<<"$O" || true)"
HW_0="$(n_code "$O" H0)"
HW_DEN="$(awk '$1 == "DENOM" { print $2, $3, $4 }' <<<"$O")"
HW_V_HELD="$(md_probe zzq_h_no_such_subject h_assert "$D" "$WORK/list.hwhole")"
if [ "$HW_EACH" = "1 1 1 1 1" ] && [ "${HW_ALL:-0}" -eq 5 ] && [ "${HW_N:-0}" -eq 1 ] && [ "${HW_0:-0}" -eq 1 ]; then
  PASS "CTL-H0-WHOLE: a fixture carrying an unnamed entry, a line with nothing behind it, a refused line, a row without its citation and a row naming an entry fires H1, H2, H3, H4 and H5 once each — and with its heading doubled it prints one finding, H0, and none of the five. The empty-surface contract is asserted whole, over a fixture shown to carry every verdict it withholds"
else
  FAIL "CTL-H0-WHOLE: the fixture must fire H1, H2, H3, H4 and H5 once each before its heading is doubled (it fired '$HW_EACH', ${HW_ALL:-no} finding(s) in all), and exactly one finding, H0, after (it reported ${HW_N:-no} finding(s), ${HW_0:-0} of them H0). A per-entry or per-row verdict printed beside H0 is a verdict over a comparison that did not happen"
fi
if [ "$HW_V_EACH" = "1 5" ]; then
  PASS "CTL-H-MD-EACH: over that fixture before its heading is doubled, the registered assertion reports pass=${HW_V_EACH%% *} fail=${HW_V_EACH##* } — H0 passes, because both sides were read, and H1, H2, H3, H4 and H5 each fail on the record the extractor printed for it. This is the verdict function graded over a tree that is not conformant: a verdict that could not fail would be a second PASS here, and green everywhere else"
else
  FAIL "CTL-H-MD-EACH: over that fixture before its heading is doubled, the registered assertion must report pass=1 fail=5 — H0 passing, and H1, H2, H3, H4 and H5 each failing on the record the extractor printed for it — and returned '${HW_V_EACH:-nothing}'. A PASS beyond the first is a verdict that did not fail on a record that was there"
fi
if [ "$HW_V_HELD" = "0 1" ] && [ "$HW_DEN" = "3 3 1" ]; then
  PASS "CTL-H-MD-WITHHELD: over the same fixture with its heading doubled, the registered assertion reports pass=${HW_V_HELD%% *} fail=${HW_V_HELD##* } — one FAIL, H0, and no verdict beside it — while the extractor's denominators read '$HW_DEN': entries enumerated, entries listed and map rows found. Neither count is empty and the row stands once, so the H0 the extractor reported is all that withholds the rest, and a measurement state that ignored it would have printed a PASS for every code"
else
  FAIL "CTL-H-MD-WITHHELD: over the same fixture with its heading doubled, the registered assertion must report pass=0 fail=1 — H0 failing and every other verdict withheld — over denominators reading '3 3 1' (entries enumerated, entries listed, map rows found); it returned '${HW_V_HELD:-nothing}' over '${HW_DEN:-none}'. A PASS here is a verdict over a comparison the extractor refused, and denominators other than those mean the fixture no longer isolates the extractor's H0 as the one reason"
fi

D="$(ctl_h_mk h0nodoc)"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_solely "CTL-H0-NODOC" "$O" H0 1 "the charter is not there at all — the file that carries the enumeration is an input, and its absence is a broken read named as one" "$CH_H_DOC is absent or empty"

D="$(ctl_h_mk h0nomap)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_solely "CTL-H0-NOMAP" "$O" H0 1 "the map is not there at all — with no document to hold the row, the citation has no subject" "$CH_H_MAP is absent or empty"

D="$(ctl_h_mk h0head)"
{ printf '# Fixture charter\n\n## Layout\n\n```\n'; ctl_h_tree "${H_T}${CH_H_DIR}/" "$H_C1" "$H_C2" "$H_C3"; printf '```\n'; } > "$D/$CH_H_DOC"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_solely "CTL-H0-HEAD" "$O" H0 1 "the tree is intact under a RENAMED heading — the anchor is gone, and a group that could not find its fence must fail rather than skip. The heading's text stands nowhere in this charter, so the cause must not claim the reader met it" "" "INSIDE a fenced block"

# CTL-H0-HEAD-FENCED — the heading is THERE, and the reader could not take it. A fence opened
# above it is never closed, so the heading line is read as fenced text and the count of headings
# outside a fence is zero. Reported bare, that sends the reader hunting for a heading in plain
# sight; the cause must name the line where the heading stands and say it is inside a fence.
D="$(ctl_h_mk h0headfenced)"
{ printf '# Fixture charter\n\n```\nA sample block whose fence is never closed.\n\n%s\n\n```\n' "$CH_H_HEAD"; ctl_h_tree "${H_T}${CH_H_DIR}/" "$H_C1" "$H_C2" "$H_C3"; printf '```\n'; } > "$D/$CH_H_DOC"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_solely "CTL-H0-HEAD-FENCED" "$O" H0 1 "the heading stands once, at the fixture charter's line 6, under a fence that was opened above it and never closed — the cause names that line and says the heading is inside a fenced block, and does not only report it absent" "INSIDE a fenced block at line 6"

D="$(ctl_h_mk h0head2)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
printf '\n%s\n\nA second section of the same name.\n' "$CH_H_HEAD" >> "$D/$CH_H_DOC"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H0-HEAD2" H0 "$O" "the heading stands twice — which fence is the enumeration is no longer decidable, and taking the first would be a guess" 1

D="$(ctl_h_mk h0fence)"
{ printf '# Fixture charter\n\n%s\n\nThe tree was moved out of this section.\n\n### After\n\n```\n' "$CH_H_HEAD"; ctl_h_tree "${H_T}${CH_H_DIR}/" "$H_C1" "$H_C2" "$H_C3"; printf '```\n'; } > "$D/$CH_H_DOC"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H0-FENCE" H0 "$O" "the heading stands with no fenced block before the next heading — a fence under a LATER heading is not this section's, however much it looks like the tree" 1

D="$(ctl_h_mk h0node)"
{ printf '# Fixture charter\n\n%s\n\n```\n' "$CH_H_HEAD"; ctl_h_tree "${H_T}${CH_H_DIR}s/" "$H_C1" "$H_C2" "$H_C3"; printf '```\n'; } > "$D/$CH_H_DOC"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H0-NODE" H0 "$O" "the fenced tree names a node one character away from the directory and none that is the directory" 1

D="$(ctl_h_mk h0node2)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3" "${H_T}${CH_H_DIR}/    ${H_A} a second node of the same name" "$H_C2"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H0-NODE2" H0 "$O" "the fenced tree names the directory at its root level TWICE, and the first node alone agrees with the tree — which node is the enumeration is no longer decidable, and reading the first would pass a tree whose second node says otherwise" 1

# CTL-H0-FENCE-OPEN — the fence that holds the tree is opened and never closed, so the reader never
# finds where the enumeration ends. The node and its entries are intact and agree with the
# directory, and the map row cites: a reader that compared what it had read so far would print
# nothing at all. The one finding must be H0, and its cause must say the fence is not closed.
D="$(ctl_h_mk h0fenceopen)"
{ printf '# Fixture charter\n\n%s\n\n```\n' "$CH_H_HEAD"; ctl_h_tree "${H_T}${CH_H_DIR}/    ${H_A} reference documents" "$H_C1" "$H_C2" "$H_C3"; printf '\n### After the tree\n\nThe line that closed the fence above is gone.\n'; } > "$D/$CH_H_DOC"
ctl_h_map "$D" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_solely "CTL-H0-FENCE-OPEN" "$O" H0 1 "the fence that holds the tree is never closed, over a node whose entries agree with the directory and a row that cites — a list whose end the reader never found is a broken read, and comparing what was read so far would report this tree clean" "the fenced block under the heading in $CH_H_DOC is never closed"

# CTL-H0-ROW2 — the map holds TWO rows keyed on the directory. The first restores a list in words
# and cites nothing; the second is the conforming row. Which of them is the map's row is not
# decidable, and a reader that took the last would print nothing at all over a map whose other
# row is the defect H4 exists for. The one finding must be H0, and its cause must give the count.
D="$(ctl_h_mk h0row2)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | Reference documents: decision records, the first document and the second |" "$CTL_H_ROW"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_solely "CTL-H0-ROW2" "$O" H0 1 "the map holds TWO rows keyed on the directory, and the second alone carries the citation — which row is the map's is no longer decidable, and reading the last would pass a map whose first row cites nothing" "$CH_H_MAP holds 2 table row(s) keyed $CH_H_DIR/, not one"

D="$(ctl_h_mk h0row)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"; ctl_h_map "$D"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_solely "CTL-H0-ROW" "$O" H0 1 "the map holds no row for the directory — the citation assertion has no subject, and an absent subject must not read as a row that cites. No row here holds the directory in any form, so the cause must not claim the reader met one" "" "inside a link"

# CTL-H0-ROW-LINKED — the row is THERE, and the reader could not take it: its key cell holds the
# directory as a link, where the key this group reads is the directory alone. The cause must name
# that row rather than report the map as having none.
D="$(ctl_h_mk h0rowlinked)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| [\`$CH_H_DIR/\`]($CH_H_DIR/) | Reference documents, from decision records to notes; $CTL_H_CITE |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_solely "CTL-H0-ROW-LINKED" "$O" H0 1 "the row for the directory stands at the fixture map's line 8 with its key cell written as a link — the cause names that row and says the directory is inside a link, and does not only report the row absent" "the row at line 8 holds $CH_H_DIR/ in its key cell inside a link"

D="$(ctl_h_mk h4)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | Reference documents: decision records, the first document and the second |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H4" H4 "$O" "the row's citation is removed and a list of what the directory holds, written out in words, stands in its place" 1

D="$(ctl_h_mk h4unnamed)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | Reference documents. [\`$CH_H_DOC\`]($CH_H_DOC) lists the folder's top-level entries |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H4-UNNAMED" H4 "$O" "the row links the charter and does not say where in it — a link to a whole document is not a citation of the enumeration" 1

D="$(ctl_h_mk h4unlinked)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | Reference documents. The *${CH_H_HEAD#"## "}* section of \`$CH_H_DOC\` lists the folder's top-level entries |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H4-UNLINKED" H4 "$O" "the row names the section and the charter in a code span, with no link — nothing a reader can follow and nothing the link gate resolves" 1

D="$(ctl_h_mk h4elsewhere)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | Reference documents |" "| \`templates/\` | Blank forms; $CTL_H_CITE |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H4-ELSEWHERE" H4 "$O" "the whole citation stands in ANOTHER row of the same table — the row is the unit, so a citation beside it does not count as its own" 1

D="$(ctl_h_mk hwords)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | Everything the 12 agents are built against, in other words entirely — see [the tree]($CH_H_DOC#file-structure \"where the top level is listed\"), under *${CH_H_HEAD#"## "}* |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_quiet "CTL-H-SPEC-WORDS" "$O" 3 3 "only the row's descriptive text changes: other words, another link text, a fragment and a title on the link — the citation is still a link to the charter beside the section's name"

# ── H5, the complement of H4. A citation that is present says nothing about what stands beside
# it, so each arm below varies what the row NAMES and leaves the citation to H4.
D="$(ctl_h_mk h5)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | Architecture, schemas, the site design spec, the command reference, the region reference the interviewer reads, and decision records (\`adr/\`) |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_mustfire "CTL-H5" H5 "$O" "the row's words are the ones this repository's own row carried when the group was added: a description by category that still names one entry, a directory with its slash, in a code span" 1

D="$(ctl_h_mk h5beside)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | Decision records in \`adr/\`, each a file under \`adr/\`, and [the first document]($CH_H_DIR/alpha.md); the *${CH_H_HEAD#"## "}* section of [\`$CH_H_DOC\`]($CH_H_DOC) lists them, and beta.md. |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_solely "CTL-H5-BESIDE" "$O" H5 3 "a list of the entries is restored BESIDE an intact citation — a directory with its slash, written twice; a file reached only through a link's target path; and a file named only at a sentence's end, against its full stop. H4 is satisfied and stays silent, which is the state a citation check alone passes, and each entry is reported once however often the row names it"

D="$(ctl_h_mk h5words)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | The adr records, the alpha and beta documents, and what an adr decides. The *${CH_H_HEAD#"## "}* section of [\`$CH_H_DOC\`]($CH_H_DOC) lists the folder's top-level entries |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_quiet "CTL-H5-SPEC-WORDS" "$O" 3 3 "the row describes by category in words that sit one character from an entry's name — the directory's name with no slash, each file's with no suffix. A category word is not a path token"

D="$(ctl_h_mk h5dirlink)"
ctl_h_doc "$D" "$H_C1" "$H_C2" "$H_C3"
ctl_h_map "$D" "| \`$CH_H_DIR/\` | The adr records, the alpha and beta documents, and what an adr decides. Browse them in [\`$CH_H_DIR/\`]($CH_H_DIR/). The *${CH_H_HEAD#"## "}* section of [\`$CH_H_DOC\`]($CH_H_DOC) lists the folder's top-level entries |"
ctl_h_files "$D" "$CH_H_DIR/adr/ADR-001-fixture.md" "$CH_H_DIR/alpha.md" "$CH_H_DIR/beta.md"
O="$(ctl_h_scan "$D")"
ctl_h_quiet "CTL-H5-SPEC-DIRLINK" "$O" 3 3 "the same row with a link to the directory itself — the directory is the row's subject and not an entry under it, so linking it names none"

# CTL-H-RETRO — the real charter and the real tree at the revision where the directory held two
# entries the enumeration did not name, and every required check was green. Every other H arm
# grades a fixture this file wrote; this one grades the drift the repository actually shipped.
# The map is the fixture's, so the only findings are the enumeration's. It needs history deeper
# than one commit, as the other -RETRO arms do, and an unreachable revision FAILS rather than skipping.
ctl_arm H1
D="$(ctl_h_mk hretro)"
HR_OK=1
git -C "$ROOT" show "$CH_H_RETRO_REV:$CH_H_DOC" > "$D/$CH_H_DOC" 2>/dev/null || HR_OK=0
ch_list_h_rev "$ROOT" "$CH_H_RETRO_REV" > "$WORK/list.hretro" 2>/dev/null || HR_OK=0
ctl_h_map "$D" "$CTL_H_ROW"
if [ "$HR_OK" -eq 0 ] || [ ! -s "$D/$CH_H_DOC" ] || [ ! -s "$WORK/list.hretro" ]; then
  FAIL "CTL-H-RETRO: the charter or the tree at ${CH_H_RETRO_REV:0:7} is unreachable, so the one H arm that grades the drift this repository actually shipped did not run. This is a hole, not a skip — CI must check out with fetch-depth: 0"
else
  O="$(ch_scan_h "$D" "$WORK/list.hretro")"
  HR_SEEN="$(awk '$1 == "FINDING" && $2 == "H1" { print $4 }' <<<"$O" | sort | tr '\n' ' ')"
  HR_OTHER="$(awk '$1 == "FINDING" && $2 != "H1" { n++ } END { print n + 0 }' <<<"$O")"
  if [ "$HR_SEEN" = "command-reference.md replan-protocol.md " ] && [ "$HR_OTHER" -eq 0 ]; then
    PASS "CTL-H-RETRO: on the real charter and tree at ${CH_H_RETRO_REV:0:7}, H1 fired on exactly the two entries the directory held and the enumeration did not name (${HR_SEEN% }), and no other code fired — the drift this group exists to turn red, read from the fence as it was then written"
  else
    FAIL "CTL-H-RETRO: MUST FIRE on the shipped drift — H1 on command-reference.md and replan-protocol.md and nothing else; the extractor reported H1 on '${HR_SEEN% }' and $HR_OTHER other finding(s). A different answer on a revision known to carry the defect is a broken reader, not a clean one"
  fi
fi

# CTL-H5-RETRO — the real map, the real charter and the real tree at the revision whose row named
# every top-level entry of the directory, each by its basename or its name and slash, and cited
# nothing. The fence agreed with the tree there, so the findings are the row's alone: H5 on each
# entry it named, and H4 once. It is the row this repository shipped as a second list, and what
# went stale afterwards.
ctl_arm H5
D="$(ctl_h_mk h5retro)"
HM_OK=1
git -C "$ROOT" show "$CH_H_MAP_RETRO_REV:$CH_H_DOC" > "$D/$CH_H_DOC" 2>/dev/null || HM_OK=0
git -C "$ROOT" show "$CH_H_MAP_RETRO_REV:$CH_H_MAP" > "$D/$CH_H_MAP" 2>/dev/null || HM_OK=0
ch_list_h_rev "$ROOT" "$CH_H_MAP_RETRO_REV" > "$WORK/list.h5retro" 2>/dev/null || HM_OK=0
if [ "$HM_OK" -eq 0 ] || [ ! -s "$D/$CH_H_DOC" ] || [ ! -s "$D/$CH_H_MAP" ] || [ ! -s "$WORK/list.h5retro" ]; then
  FAIL "CTL-H5-RETRO: the charter, the map or the tree at ${CH_H_MAP_RETRO_REV:0:7} is unreachable, so the one H arm that grades the row this repository actually shipped as a second list did not run. This is a hole, not a skip — CI must check out with fetch-depth: 0"
else
  O="$(ch_scan_h "$D" "$WORK/list.h5retro")"
  HM_SEEN="$(awk '$1 == "FINDING" && $2 == "H5" { print $4 }' <<<"$O" | sort | tr '\n' ' ')"
  HM_H4="$(n_code "$O" H4)"
  HM_OTHER="$(awk '$1 == "FINDING" && $2 != "H5" && $2 != "H4" { n++ } END { print n + 0 }' <<<"$O")"
  if [ "$HM_SEEN" = "adr/ command-reference.md data-architecture.md data-model.md replan-protocol.md schemas/ site-layout-spec.md " ] && [ "$HM_H4" -eq 1 ] && [ "$HM_OTHER" -eq 0 ]; then
    PASS "CTL-H5-RETRO: on the real map, charter and tree at ${CH_H_MAP_RETRO_REV:0:7}, H5 fired on exactly the entries that revision's row named (${HM_SEEN% }), H4 fired once on the citation it did not carry, and no other code fired — the second list this repository shipped, read from the row as it was then written"
  else
    FAIL "CTL-H5-RETRO: MUST FIRE on the shipped row — H5 on adr/, command-reference.md, data-architecture.md, data-model.md, replan-protocol.md, schemas/ and site-layout-spec.md, H4 once, and nothing else; the extractor reported H5 on '${HM_SEEN% }', H4 $HM_H4 time(s) and $HM_OTHER other finding(s). A different answer on a revision known to carry the row is a broken reader, not a clean one"
  fi
fi

# The registered assertion, run over the conformant fixture with its subject PRESENT. md_flips
# below shows the same call reporting one FAIL once ch_scan_h is removed; this arm is the other
# half, without which that FAIL could be a verdict the fixture already carried.
H_PRESENT="$(md_probe zzq_h_no_such_subject h_assert "$H_CLEAN" "$WORK/list.hclean")"
if [ -n "$H_PRESENT" ] && [ "${H_PRESENT##* }" = "0" ] && [ "${H_PRESENT%% *}" != "0" ]; then
  PASS "CTL-H-MD-PRESENT: with its subject present the registered assertion reports pass=${H_PRESENT%% *} fail=${H_PRESENT##* } over the conformant fixture — so the single FAIL that MD[H] requires below is a flip, and not a verdict that fixture already carried"
else
  FAIL "CTL-H-MD-PRESENT: over the conformant fixture the registered assertion returned '${H_PRESENT:-nothing}' rather than passes and no FAIL — MD[H] below would then certify a flip from a state that was never green"
fi

# ── I ────────────────────────────────────────────────────────────────────────────
# Each fixture is a small ADR corpus numbered FROM THE PINNED FLOOR, so the same ch_scan_i that
# graded the tree above grades it with the same floor: I_0 is the floor itself — a record that
# predates the register — and I_1 to I_5 are the first numbers a register can carry. No
# record number is written out here; each is derived, so the arms follow the floor rather than
# restating it.
i_num() { printf '%03d' "$(( CH_ADR_REG_FLOOR + $1 ))"; }
I_0="$(i_num 0)"; I_1="$(i_num 1)"; I_2="$(i_num 2)"; I_3="$(i_num 3)"
I_4="$(i_num 4)"; I_5="$(i_num 5)"

D="$(ctl_mk i0)"
ctl_adr_idx "$D"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I0" I0 "$O" "the directory carries no record file — an empty ADR surface, which is a broken probe or a relocated corpus and must never read as a register with nothing taken" 1

D="$(ctl_mk i1)"
ctl_adr_rec "$D" "ADR-$I_0-old.md" "ADR-$I_1-alpha.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md" "ADR-$I_1-alpha.md"
ctl_adr_reg "$D" "$I_1  ADR-$I_1-alpha.md" "$I_1  ADR-$I_1-beta.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I1" I1 "$O" "ONE number is carried by two rows, each naming its own record — the state a conflict between two claims is left in when it is resolved by keeping both sides. The rows differ, which is what made them conflict; that they are both still here is the finding" 1

D="$(ctl_mk i2)"
ctl_adr_rec "$D" "ADR-$I_0-old.md" "ADR-$I_1-alpha.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md" "ADR-$I_1-alpha.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I2" I2 "$O" "a record numbered above the floor and NO row for its number — the branch cut before anybody claimed that number, which wrote its record and never looked. Its own tree is the whole input, so the finding does not wait for it to merge the default branch" 1

D="$(ctl_mk i2other)"
ctl_adr_rec "$D" "ADR-$I_0-old.md" "ADR-$I_1-beta.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md" "ADR-$I_1-beta.md"
ctl_adr_reg "$D" "$I_1  ADR-$I_1-alpha.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I2-OTHER" I2 "$O" "a record whose number's row names ANOTHER record's file — the branch that did merge the default branch after the claim landed, and kept its own record at the number somebody else holds. The holder's row is what makes the intruder red rather than the holder" 1

D="$(ctl_mk i2spent)"
ctl_adr_rec "$D" "ADR-$I_0-old.md" "ADR-$I_1-alpha.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md" "ADR-$I_1-alpha.md"
ctl_adr_reg "$D" "$I_1  withdrawn-before-landing"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I2-SPENT" I2 "$O" "a record written under a number whose row marks it SPENT — a number given up is not given back, so a later record cannot take it however its file is named" 1

D="$(ctl_mk i2held)"
ctl_adr_rec "$D" "ADR-$I_0-old.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md"
ctl_adr_reg "$D" "$I_1  ADR-$I_1-alpha.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-I2-HELD" I2 "$O" "a row whose record has NOT landed — a hold, which is the register doing the one thing it is for. A gate that failed here would fail on every claim the moment it reached the default branch"
I_NH="$(awk '$1 == "HELD" { n++ } END { print n + 0 }' <<<"$O")"
if [ "$I_NH" -eq 1 ]; then
  PASS "CTL-I-HELD: that hold is REPORTED — the extractor printed exactly one HELD line for it, so a number taken and not yet landed stays visible on every run instead of passing in silence"
else
  FAIL "CTL-I-HELD: the extractor printed $I_NH HELD line(s) for a register carrying exactly one row with no record — a hold that is not reported is a number nobody can see is taken"
fi

D="$(ctl_mk i2floor)"
ctl_adr_rec "$D" ADR-001-first.md "ADR-$I_0-old.md"
ctl_adr_idx "$D" ADR-001-first.md "ADR-$I_0-old.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-I2-FLOOR" I2 "$O" "records numbered at and below the floor carry no row and owe none — they predate the register, and a gate that demanded rows for them would fail on the corpus this suite grades"

D="$(ctl_mk i3next)"
ctl_adr_rec "$D" "ADR-$I_0-old.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md"
ctl_adr_reg "$D" "$I_2  ADR-$I_2-beta.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I3-NEXT" I3 "$O" "the first row is NOT the number after the floor — a claim that skipped a number, and equally a register whose first row was deleted: both leave a number above the floor that nothing accounts for" 1

D="$(ctl_mk i3order)"
ctl_adr_rec "$D" "ADR-$I_0-old.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md"
ctl_adr_reg "$D" "$I_2  ADR-$I_2-beta.md" "$I_1  ADR-$I_1-alpha.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I3-ORDER" I3 "$O" "the rows stand OUT OF ORDER — every number is present and neither row is the next one where it stands. The arity is the assertion: the row that ran ahead and the row that came late are each named, because a claim placed anywhere but the foot of the fence is a claim that does not collide with the one beside it" 2

D="$(ctl_mk i3floor)"
ctl_adr_rec "$D" "ADR-$I_0-old.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md"
ctl_adr_reg "$D" "$I_0  ADR-$I_0-old.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I3-FLOOR" I3 "$O" "a row for a number AT the floor — a record that predates the register does not enter it, and a row down there would move the place the next claim is written" 1

D="$(ctl_mk i3bad)"
ctl_adr_rec "$D" "ADR-$I_0-old.md" "ADR-$I_1-alpha.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md" "ADR-$I_1-alpha.md"
ctl_adr_reg "$D" "ADR-$I_1  ADR-$I_1-alpha.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I3-BAD" I3 "$O" "a row writes the full identifier where the number belongs — the same authoring slip arm CTL-D4-BAD plants on the fence above, and one that takes nothing while LOOKING like a claim" 1
ctl_mustfire "CTL-I3-BAD-HOLD" I2 "$O" "and the same malformed row does NOT register its record — the record it meant to name is still reported as carrying no row, so a row that reads like a claim and is not cannot let a record land. This is the pair that makes the register fail-closed rather than fail-quiet" 1

D="$(ctl_mk i3name)"
ctl_adr_rec "$D" "ADR-$I_0-old.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md"
ctl_adr_reg "$D" "$I_1  ADR-$I_2-alpha.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I3-NAME" I3 "$O" "a row whose file name carries ANOTHER number than its left column — the number is written twice on this fence, and a row that disagrees with itself holds neither" 1

D="$(ctl_mk i3slip)"
ctl_adr_rec "$D" "ADR-$I_0-old.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md"
ctl_adr_reg "$D" "$I_1  ADR-$I_1-alpha"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I3-SLIP" I3 "$O" "a right column that opens like a record file name and is not one — the extension left off. Read as a reason token it would mark the number spent, which is the opposite of what its author meant, so it is refused instead" 1

D="$(ctl_mk i3path)"
ctl_adr_rec "$D" "ADR-$I_0-old.md"
ctl_adr_idx "$D" "ADR-$I_0-old.md"
ctl_adr_reg "$D" "$I_1  $CH_ADR_DIR/alpha-decision" "$I_2  beta-decision.md" "$I_3  adr-$I_3-gamma-decision" "$I_4  [ADR-$I_4](ADR-$I_4-delta-decision.md)" "$I_5  $CH_ADR_DIR/ADR-$I_5-epsilon-decision.md"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustfire "CTL-I3-PATH" I3 "$O" "five right columns that are not a whole record file name and each LOOK like one, where the arm above plants one. Four carry exactly one of the marks the refusal reads: a directory with no record name behind it carries the path separator, a title with its extension and no prefix carries the closing .md, the name in lower case with no extension carries the prefix in another letter case, and the index row's own link pasted whole carries the prefix away from the start. The fifth is the directory-qualified path class A teaches an author to write, and carries them all. The arity is the assertion: read as a reason token, any one of them would mark its number spent, in silence, until its record landed red" 5

D="$(ctl_mk ispec)"
ctl_adr_rec "$D" ADR-001-first.md "ADR-$I_0-old.md" "ADR-$I_1-alpha.md"
printf 'notes, not a record\n' > "$D/$CH_ADR_DIR/notes.md"
printf 'a draft carrying no number\n' > "$D/$CH_ADR_DIR/ADR-draft-thoughts.md"
ctl_adr_idx "$D" ADR-001-first.md "ADR-$I_0-old.md" "ADR-$I_1-alpha.md"
ctl_adr_reg "$D" "$I_1  ADR-$I_1-alpha.md" "$I_2  ADR-$I_2-beta.md" "$I_3  withdrawn-before-landing"
O="$(ch_scan_i "$D" "$(ctl_list "$D")")"
ctl_mustnot "CTL-I-SPEC" I2 "$O" "a register in every state a sound one takes at once — a row whose record has landed, a row holding a number for a record not yet written, and a row marking a number spent — over records below the floor, the index, a notes file and a draft carrying no number. None of it is a record written under somebody else's number"
ctl_mustnot "CTL-I-SPEC-DUP" I1 "$O" "and no number in it is carried twice"
ctl_mustnot "CTL-I-SPEC-ROW" I3 "$O" "and every row in it is the next number, carrying a file name with its own number or a reason token"
I_NH="$(awk '$1 == "HELD" { n++ } END { print n + 0 }' <<<"$O")"
I_NS="$(awk '$1 == "DENOM" { print $6 }' <<<"$O")"
if [ "$I_NH" -eq 1 ] && [ "${I_NS:-0}" -eq 1 ]; then
  PASS "CTL-I-SPENT: in that register the row marking a number spent is counted as spent and is NOT reported as a hold — one HELD line, for the row whose record is still to come, and one spent — so a number given up stops being listed as something still on its way"
else
  FAIL "CTL-I-SPENT: over a register carrying one hold and one spent number the extractor reported $I_NH HELD line(s) and ${I_NS:-no} spent — a spent number reported as a hold never leaves the list of what is still coming"
fi

# CTL-I-VACUOUS and CTL-I-VACUOUS-NOT — the RENDERING, asserted. Every arm above grades the
# extractor. These two grade the verdict stage, by running that same ch_assert_i in a subshell
# whose three verdict functions are rebound to silent counters, on md_probe's pattern, so nothing
# they emit reaches this run's own counters or its output. What comes back is "<pass> <fail>
# <vacuous>". An empty register over no record above the floor must be one VACUOUS and no FAIL;
# the populated register from CTL-I-SPEC must be PASS throughout and VACUOUS nowhere. Without the
# second, a stage that rendered everything VACUOUS would satisfy the first.
i_render() {  # i_render <extractor-output> -> "<pass> <fail> <vacuous>" on stdout
  ( pass=0; fail=0; vacuous=0
    PASS()    { pass=$((pass+1)); }
    FAIL()    { fail=$((fail+1)); }
    VACUOUS() { vacuous=$((vacuous+1)); }
    ch_assert_i "$1" >/dev/null 2>&1
    printf '%d %d %d' "$pass" "$fail" "$vacuous" )
}
I_RV="$(i_render "$(ch_scan_i "$WORK/fx/i2floor" "$(ctl_list "$WORK/fx/i2floor")")")"
if [ "$I_RV" = "1 0 1" ]; then
  PASS "CTL-I-VACUOUS: over a register with no row and a corpus with no record above the floor, the verdict stage renders one PASS for a readable surface, one VACUOUS for the empty population and NO FAIL — an empty population reads vacuous rather than red, and rather than as a bare PASS"
else
  FAIL "CTL-I-VACUOUS: over a register with no row and a corpus with no record above the floor, the verdict stage rendered '<pass> <fail> <vacuous>' = '$I_RV' rather than '1 0 1' — an empty population must read as vacuous, never as a failure and never as a pass"
fi
I_RN="$(i_render "$O")"
if [ "$I_RN" = "4 0 0" ]; then
  PASS "CTL-I-VACUOUS-NOT: over the populated register arm CTL-I-SPEC grades, the same stage renders four PASS verdicts and neither a VACUOUS nor a FAIL — it does not render a population vacuous, so the arm above is not satisfied by a stage that renders everything that way"
else
  FAIL "CTL-I-VACUOUS-NOT: over a populated, sound register the verdict stage rendered '<pass> <fail> <vacuous>' = '$I_RN' rather than '4 0 0' — it must grade a population that is there"
fi

# CTL-VACUITY-* — the vacuity half of the exit rule, driven through the recorder it reads and the
# function it calls. Each case runs in a subshell that empties the recorder and then calls the
# REAL VACUOUS(), never a rebound copy such as the one i_render above uses, so the status read
# back is the one the exit rule takes. One line is out of these arms' reach: the one at the end
# of this file that joins that status to the run's. It was shown by planting an undeclared VACUOUS
# arm in the run and reading a non-zero exit while every verdict stayed green, recorded with the
# change that added these arms. UNDECLARED and EMPTIED must fire on the undeclared-arm rule alone,
# STALE on the stale-line rule and UNNAMED on the unreadable-id rule, whatever the set this file
# ships holds: EMPTIED reads no declaration, and every other arm but DECLARED reads CTL_VAC_DECL
# below, a fixture holding one B1 line. Over the shipped set, a member an arm does not plant would
# read stale inside it and supply its status, so once a second member joined, an arm planting B1
# alone would pass on two causes. That each rule still turns an arm red with a second member
# joined, when a line that writes it is deleted, was shown and recorded with the change that gave
# these arms their fixture. DECLARED reads the shipped set, renders every arm it declares, by the
# parse the rule itself runs, and must fire on none of the rules, so a join is one line in
# CH_VACUOUS_DECL and no arm is edited. The no-reason rule is held by two arms, because it is
# written on two lines and each arm's input trips a second rule once one of those lines is gone:
# NOREASON names a reason-less arm that did not render VACUOUS, so without the line that sets such
# a line aside the stale-line rule still returns 1; NOREASON-RENDERED names one that did, so
# without the line that reports it the undeclared-arm rule still returns 1. Either alone leaves
# one of the two lines deletable with every arm green. DECLARED is a function, for one reason:
# group MD registers it, and md_flips re-runs a function.
CTL_VAC_DECL='
B1 a fixture line for the CTL-VACUITY arms, held apart from CH_VACUOUS_DECL so the members that set ships never reach these arms
'
ctl_vac() {  # ctl_vac <declaration> [<arm-id>...] -> ch_vacuity_rc's status once those arms rendered VACUOUS
  local decl="$1" a; shift
  ( vacuous=0; VACUOUS_IDS=""
    for a in "$@"; do VACUOUS "$a: planted by a vacuity control arm"; done
    ch_vacuity_rc "$decl" )
}
ctl_vac_declared() {
  local ids
  ids="$(ch_vacuity_rc "$CH_VACUOUS_DECL" ids)"
  # shellcheck disable=SC2086  # the declared ids are a word list, split on purpose
  expect_rc 0 "CTL-VACUITY-DECLARED" "every arm the shipped declaration declares (${ids:-none}) rendering VACUOUS, and nothing else, leaves it silent, so the rule does not fire on a declared arm" -- ctl_vac "$CH_VACUOUS_DECL" $ids
}
expect_rc 1 "CTL-VACUITY-UNDECLARED" "an arm that renders VACUOUS and is not declared fails the run, over CTL_VAC_DECL, the arms' fixture declaration" -- ctl_vac "$CTL_VAC_DECL" B1 ZVAC
ctl_vac_declared
expect_rc 1 "CTL-VACUITY-EMPTIED" "with the declaration emptied the same B1 vacuity fails the run, so the B1 line is what keeps this suite green and not a rule that cannot fire" -- ctl_vac "" B1
expect_rc 1 "CTL-VACUITY-STALE" "a declared arm that did not render VACUOUS fails the run, so a declaration cannot outlive its vacuity" -- ctl_vac "$CTL_VAC_DECL"
expect_rc 1 "CTL-VACUITY-NOREASON" "a declaration line that names an arm and gives no reason fails the run" -- ctl_vac "$CTL_VAC_DECL"$'\n'"ZVAC" B1
expect_rc 1 "CTL-VACUITY-NOREASON-RENDERED" "a declaration line that gives no reason fails the run when its arm did render VACUOUS, so the stale-line rule is not what supplies the status" -- ctl_vac "$CTL_VAC_DECL"$'\n'"ZVAC" B1 ZVAC
expect_rc 1 "CTL-VACUITY-UNNAMED" "a VACUOUS verdict whose arm id cannot be read fails the run rather than escaping the set" -- ctl_vac "$CTL_VAC_DECL" B1 ""

# ── J ────────────────────────────────────────────────────────────────────────────
# One fixture, built by ctl_j_mk, over invented words, so this file spells no member of a real
# enumeration. fx-lead is a ladder at its owner, read by kind lead, and a tally at its site.
# fx-list is a bracketed group at its owner and at two sites, and a bold-lead list at a third, so
# one id carries a list row and a lead row in one file. docs/other.md carries no row. A record, a
# worked example and the release log each write two members in one paragraph, and inscope()
# passes over all three. The lookalikes are part of the fixture: a bulleted item after the
# owner's ordered list, a site group inside an enclosing square bracket, one member alone in a
# paragraph, and two members in separate paragraphs. Each arm builds it, plants one change with
# ctl_j_sub, and reads it with the same ch_scan_j that graded the tree above.
J_R1='fx-lead | owner | docs/owner.md | lead | **The ladder.**'
J_R2='fx-lead | site  | docs/site.md  | list | - **Tally:**'
J_R3='fx-list | owner | docs/owner.md | list | A member holds'
J_R4='fx-list | site  | docs/site.md  | list | a member does'
J_R5='fx-list | site  | docs/site.md  | lead | Each member has a source'
J_R6='fx-list | site  | docs/second.md | list | So does this file'
# The clean fixture's denominators. Every arm that must stay silent requires its own exactly, so a
# reader that went quiet because it read nothing reads red there and not clean.
J_DEN='2 6 2 4 3 4 5 11 3 0'
ctl_j_doc() {  # ctl_j_doc <root> [row...] — the declaring document: one heading line, then the fence
  local d="$1" r; shift
  { printf '# Fixture architecture document\n\n```%s\n# id | role | path | kind | anchor\n' "$CH_J_TAG"
    for r in "$@"; do printf '%s\n' "$r"; done
    printf '```\n'
  } > "$d/$CH_FENCE_DOC"
}
ctl_j_mk() {  # ctl_j_mk <name> — the conformant fixture with all six rows; prints its root
  local d; d="$(ctl_mk "j-$1")"
  printf '%s\n' '**The ladder.**' '' '1. **`alpha`** — the first rung.' '2. **`beta`, a Warning** — the second.' '' \
    '- **Members.** A member holds (`one`, `two`) on the night.' > "$d/docs/owner.md"
  printf '%s\n' '- **Tally:** [N `alpha` · N `beta`]' '' '[It applies when a member does (`one`, `two`), as the owner says.]' '' \
    '**Each member has a source.**' '' '- **`one`** — read from the first place.' '- **`two`** — read from the second.' > "$d/docs/site.md"
  printf '%s\n' '[So does this file (`one`, `two`).]' > "$d/docs/second.md"
  printf '%s\n' 'A night may read `one`.' '' 'And, a paragraph later, `two`.' > "$d/docs/other.md"
  printf '%s\n' 'It was `one` or `two` then.' > "$d/reference/adr/ADR-900-fixture.md"
  printf '%s\n' 'It was `one` or `two` then.' > "$d/examples/demo/README.md"
  printf '%s\n' 'It was `one` or `two` then.' > "$d/CHANGELOG.md"
  ctl_j_doc "$d" "$J_R1" "$J_R2" "$J_R3" "$J_R4" "$J_R5" "$J_R6"
  printf '%s\n' "$d"
}
# ctl_j_sub <file> <old> <new> — the first <old>, read literally, becomes <new>; a \n in either is a
# line break. A planted edit that does not land is a FAIL here, so no arm reads the unplanted
# fixture as the state it names.
ctl_j_sub() {
  if awk -v o="$2" -v n="$3" '{ t = (NR == 1 ? $0 : t "\n" $0) } END { i = index(t, o); if (i == 0) exit 3; printf "%s%s%s\n", substr(t, 1, i - 1), n, substr(t, i + length(o)) }' "$1" > "$1.planted"; then
    mv "$1.planted" "$1"
  else
    FAIL "CTL-J: a planted edit did not land in ${1#"$WORK"/} — the text it replaces is not there, so the arm after it would read the unplanted fixture"
  fi
}
ctl_j_scan() { ch_scan_j "$1" "$(ctl_list "$1")"; }
ctl_j_fire() {  # ctl_j_fire <label> <code> <id> <output> <what> [<expected-n>] — <code> fired for <id>
  local label="$1" code="$2" id="$3" out="$4" what="$5" want="${6:-}" n
  ctl_arm "$code"
  n="$(awk -v c="$code" -v i="$id" '$1 == "FINDING" && $2 == c && $3 == i { n++ } END { print n + 0 }' <<<"$out")"
  if [ "$n" -eq 0 ]; then
    FAIL "$label: MUST FIRE — $what, and the extractor reported no $code for $id. A code with no arm behind it is a check indistinguishable from one that cannot fire"
  elif [ -n "$want" ] && [ "$n" -ne "$want" ]; then
    FAIL "$label: MUST FIRE $want time(s) — $what, and the extractor reported $code for $id $n time(s). The arity is the assertion here, not merely the firing"
  else
    PASS "$label: $code fired for $id ($n) — $what"
  fi
}
ctl_j_why() {  # ctl_j_why <label> <id> <reason> <output> <what> — J0, for <id>, with that reason
  local label="$1" id="$2" why="$3" out="$4" what="$5" n
  ctl_arm J0
  n="$(awk -v i="$id" -v w="$why" '$1 == "FINDING" && $2 == "J0" && $3 == i && $5 == w { n++ } END { print n + 0 }' <<<"$out")"
  if [ "$n" -eq 1 ]; then
    PASS "$label: J0 fired for $id, once, as $why — $what"
  else
    FAIL "$label: MUST FIRE J0 for $id as $why, once — $what; the extractor reported it $n time(s)"
  fi
}
ctl_j_rec() {  # ctl_j_rec <label> <output> <record> <what> — the exact finding line is printed
  local label="$1" out="$2" rec="$3" what="$4" n
  n="$(awk -v r="$rec" '$0 == r { n++ } END { print n + 0 }' <<<"$out")"
  if [ "$n" -eq 1 ]; then
    PASS "$label: the extractor printed '$rec' — $what"
  else
    FAIL "$label: the extractor must print '$rec' once — $what; it printed it $n time(s)"
  fi
}
ctl_j_quiet() {  # ctl_j_quiet <label> <output> <denominators> <what> — no finding, the denominators exact
  local label="$1" out="$2" want="$3" what="$4" nf den
  nf="$(awk '$1 == "FINDING" { n++ } END { print n + 0 }' <<<"$out")"
  den="$(awk '$1 == "DENOM" { $1 = ""; sub(/^ /, ""); print }' <<<"$out")"
  if [ "$nf" -eq 0 ] && [ "$den" = "$want" ]; then
    PASS "$label: no finding, over denominators '$den' as planted — $what"
  else
    FAIL "$label: MUST STAY SILENT over denominators '$want' — $what; the extractor reported $nf finding(s) over '${den:-no DENOM line}'"
  fi
}
ctl_j_solely() {  # ctl_j_solely <label> <id> <output> <what> — J0 for <id>, and nothing else for <id>
  local label="$1" id="$2" out="$3" what="$4" n0 nx
  ctl_arm J0
  n0="$(awk -v i="$id" '$1 == "FINDING" && $2 == "J0" && $3 == i { n++ } END { print n + 0 }' <<<"$out")"
  nx="$(awk -v i="$id" '$1 == "FINDING" && $2 != "J0" && $3 == i { n++ } END { print n + 0 }' <<<"$out")"
  if [ "$n0" -ge 1 ] && [ "$nx" -eq 0 ]; then
    PASS "$label: J0 fired for $id and no other code did — $what"
  else
    FAIL "$label: MUST FIRE J0 for $id and nothing else for it — $what; the extractor reported J0 $n0 time(s) and $nx other finding(s) for it"
  fi
}
ctl_j_bad() {  # ctl_j_bad <label> <output> <n> <record> <what> — the denominator's count of ids withheld,
  # and the exact finding a defect planted on ANOTHER id prints, once. The count alone is met by a reader
  # that reads nothing more once an id breaks at the fence, so the other id's finding is what grades
  # containment: such a reader reports the count and never the finding
  local label="$1" out="$2" want="$3" rec="$4" what="$5" got nrec
  got="$(awk '$1 == "DENOM" { print $11 }' <<<"$out")"
  nrec="$(awk -v r="$rec" '$0 == r { n++ } END { print n + 0 }' <<<"$out")"
  if [ "${got:-none}" = "$want" ] && [ "$nrec" -eq 1 ]; then
    PASS "$label: $got id(s) withheld, and the defect planted on another id is still found, as '$rec' — $what"
  else
    FAIL "$label: the denominator must withhold $want id(s), and the defect planted on another id must still be found, once, as '$rec' — $what; it withheld '${got:-no DENOM line}' and printed that finding $nrec time(s)"
  fi
}

# The conformant fixture. It is also what group MD probes: the registered assertion passes over it,
# so removing the extractor flips a pass and not a verdict that was already red.
J_CLEAN="$(ctl_j_mk clean)"
ch_list_dir "$J_CLEAN" > "$WORK/list.jclean"
O="$(ch_scan_j "$J_CLEAN" "$WORK/list.jclean")"
ctl_j_quiet "CTL-J-CLEAN" "$O" "$J_DEN" "the conformant fixture, which carries the lookalikes: a bulleted item after the owner's ordered list, a site group inside an enclosing square bracket, a list row and a lead row for one id in one file, one member alone in a paragraph, two members in separate paragraphs, and two members in one paragraph of a record, a worked example and the release log"

# Both directions, at the owner and at a site, for each kind.
D="$(ctl_j_mk j1ownlead)"
ctl_j_sub "$D/docs/owner.md" '2. **`beta`, a Warning** — the second.' '2. **`beta`, a Warning** — the second.\n3. **`gamma`** — the third rung.'
ctl_j_fire "CTL-J1-OWNER-ADD-LEAD" J1 fx-lead "$(ctl_j_scan "$D")" "a third rung is added at the owner and not at its site" 1

D="$(ctl_j_mk j2ownlead)"
ctl_j_sub "$D/docs/owner.md" '1. **`alpha`** — the first rung.\n2. **`beta`, a Warning** — the second.' '1. **`alpha`** — the first rung.'
ctl_j_fire "CTL-J2-OWNER-DROP-LEAD" J2 fx-lead "$(ctl_j_scan "$D")" "the second rung is removed whole at the owner and stays at its site" 1

D="$(ctl_j_mk j2siteadd)"
ctl_j_sub "$D/docs/site.md" '[N `alpha` · N `beta`]' '[N `alpha` · N `beta` · N `gamma`]'
ctl_j_fire "CTL-J2-SITE-ADD" J2 fx-lead "$(ctl_j_scan "$D")" "the site's tally names a third member the owner does not" 1

D="$(ctl_j_mk j1sitedrop)"
ctl_j_sub "$D/docs/site.md" 'a member does (`one`, `two`)' 'a member does (`one`)'
ctl_j_fire "CTL-J1-SITE-DROP" J1 fx-list "$(ctl_j_scan "$D")" "one span is removed from a site's group" 1

D="$(ctl_j_mk j1ownlist)"
ctl_j_sub "$D/docs/owner.md" 'A member holds (`one`, `two`)' 'A member holds (`one`, `two`, `three`)'
ctl_j_fire "CTL-J1-OWNER-ADD-LIST" J1 fx-list "$(ctl_j_scan "$D")" "a third span is added to the owner's group — once at each of its three sites" 3

D="$(ctl_j_mk j2ownlist)"
ctl_j_sub "$D/docs/owner.md" 'A member holds (`one`, `two`)' 'A member holds (`one`)'
ctl_j_fire "CTL-J2-OWNER-DROP-LIST" J2 fx-list "$(ctl_j_scan "$D")" "one span is removed from the owner's group — once at each of its three sites" 3

# CTL-J2-REPLAY reproduces, on the fixture, the shape of the defect this class exists for: a site
# still carrying a member its owner withdrew. No shipped defect was written as a registered
# reading, so there is no -RETRO arm to replay one from history.
D="$(ctl_j_mk j2replay)"
ctl_j_sub "$D/docs/site.md" 'a member does (`one`, `two`)' 'a member does (`one`, `two`, `gone`)'
ctl_j_fire "CTL-J2-REPLAY" J2 fx-list "$(ctl_j_scan "$D")" "a site's group still carries a member its owner no longer names" 1

D="$(ctl_j_mk j1sources)"
ctl_j_sub "$D/docs/owner.md" 'A member holds (`one`, `two`)' 'A member holds (`one`, `two`, `three`)'
ctl_j_sub "$D/docs/site.md" 'a member does (`one`, `two`)' 'a member does (`one`, `two`, `three`)'
ctl_j_sub "$D/docs/second.md" '(`one`, `two`)' '(`one`, `two`, `three`)'
O="$(ctl_j_scan "$D")"
ctl_j_fire "CTL-J1-SOURCES-STALE" J1 fx-list "$O" "a member is added at the owner and at both bracketed sites, and the list that sources each member is left as it was" 1
ctl_j_rec "CTL-J1-SOURCES-STALE-FILE" "$O" "FINDING J1 fx-list docs/site.md three" "the finding names the file that carries the sourcing list, and the member it does not source"

# An unregistered repeat, and the row that holds one.
D="$(ctl_j_mk j3file)"
ctl_j_sub "$D/docs/other.md" 'A night may read `one`.\n\nAnd, a paragraph later, `two`.' 'A night may read `one`.\nAnd, a paragraph later, `two`.'
O="$(ctl_j_scan "$D")"
ctl_j_fire "CTL-J3-FILE" J3 fx-list "$O" "add-only: the file that carries no row joins its two one-member paragraphs into one" 1
ctl_j_rec "CTL-J3-MEMBERS" "$O" "FINDING J3 fx-list docs/other.md 1 2 one, two" "the finding names the paragraph's opening line and the members it read there, as the other two comparison codes name theirs"

D="$(ctl_j_mk j3table)"
ctl_j_sub "$D/docs/other.md" 'A night may read `one`.\n\nAnd, a paragraph later, `two`.' '| night | `one` |\n| later | `two` |'
ctl_j_fire "CTL-J3-TABLE" J3 fx-list "$(ctl_j_scan "$D")" "the two members stand in two rows of one table there — a whole table is one paragraph" 1

D="$(ctl_j_mk j3rowgone)"
ctl_j_doc "$D" "$J_R1" "$J_R2" "$J_R3" "$J_R4" "$J_R5"
O="$(ctl_j_scan "$D")"
ctl_j_fire "CTL-J3-ROW-REMOVED" J3 fx-list "$O" "remove-only: the second site's row is removed while its repeat stands" 1
ctl_j_rec "CTL-J3-ROW-REMOVED-FILE" "$O" "FINDING J3 fx-list docs/second.md 1 2 one, two" "the finding names the file whose row was removed — which is what gives 'a row is never removed to make a red go away' a runner"

D="$(ctl_j_mk j3partition)"
printf '%s\n' 'It was `one` or `two` then.' > "$D/docs/record-copy.md"
O="$(ctl_j_scan "$D")"
ctl_j_fire "CTL-J3-OUT-OF-PARTITION" J3 fx-list "$O" "the record's paragraph is written in a file under docs/" 1
ctl_j_rec "CTL-J3-OUT-OF-PARTITION-FILE" "$O" "FINDING J3 fx-list docs/record-copy.md 1 2 one, two" "the same sentence the record carries silently is found there — the path is what passes over the record, and not its words"

# A broken instrument: what the register cannot read is a failure, withheld for its own id alone.
D="$(ctl_j_mk j0nofence)"
printf '# Fixture architecture document\n' > "$D/$CH_FENCE_DOC"
ctl_j_fire "CTL-J0-NO-FENCE" J0 - "$(ctl_j_scan "$D")" "the declaring document carries no register fence — a failure that belongs to no id" 1

D="$(ctl_j_mk j0short)"
ctl_j_doc "$D" "$J_R1" 'fx-lead | site  | docs/site.md  | list' "$J_R3" "$J_R4" "$J_R5" "$J_R6"
ctl_j_fire "CTL-J0-SHORT-ROW" J0 fx-lead "$(ctl_j_scan "$D")" "a row has lost its anchor"

D="$(ctl_j_mk j0role)"
ctl_j_doc "$D" "$J_R1" 'fx-lead | sight | docs/site.md  | list | - **Tally:**' "$J_R3" "$J_R4" "$J_R5" "$J_R6"
ctl_j_fire "CTL-J0-ROLE" J0 fx-lead "$(ctl_j_scan "$D")" "a row names a role that is neither owner nor site"

D="$(ctl_j_mk j0kind)"
ctl_j_doc "$D" "$J_R1" 'fx-lead | site  | docs/site.md  | lest | - **Tally:**' "$J_R3" "$J_R4" "$J_R5" "$J_R6"
ctl_j_fire "CTL-J0-KIND" J0 fx-lead "$(ctl_j_scan "$D")" "a row names a kind that is neither lead nor list"

D="$(ctl_j_mk j0owners)"
ctl_j_doc "$D" "$J_R1" "$J_R2" 'fx-lead | owner | docs/site.md  | list | - **Tally:**' "$J_R3" "$J_R4" "$J_R5" "$J_R6"
ctl_j_fire "CTL-J0-TWO-OWNERS" J0 fx-lead "$(ctl_j_scan "$D")" "an id carries a second owner row"

D="$(ctl_j_mk j0path)"
ctl_j_doc "$D" "$J_R1" 'fx-lead | site  | docs/absent.md | list | - **Tally:**' "$J_R3" "$J_R4" "$J_R5" "$J_R6"
ctl_j_fire "CTL-J0-PATH" J0 fx-lead "$(ctl_j_scan "$D")" "a row names a file that is not in the tracked list"

D="$(ctl_j_mk j0nosite)"
ctl_j_doc "$D" "$J_R1" "$J_R3" "$J_R4" "$J_R5" "$J_R6"
ctl_j_sub "$D/docs/second.md" '(`one`, `two`)' '(`one`)'
O="$(ctl_j_scan "$D")"
ctl_j_fire "CTL-J0-NO-SITE" J0 fx-lead "$O" "an id's only site row is removed: an owner row alone is not a registration"
ctl_j_bad "CTL-J0-NO-SITE-CONTAINED" "$O" 1 "FINDING J1 fx-list docs/second.md two" "the broken id is withheld and the other id is still read on the same run"

D="$(ctl_j_mk j0absent)"
ctl_j_sub "$D/docs/owner.md" '**The ladder.**' '**The stair.**'
ctl_j_solely "CTL-J0-ANCHOR-ABSENT" fx-lead "$(ctl_j_scan "$D")" "the owner's anchor is renamed, so it is found no times"

D="$(ctl_j_mk j0twice)"
ctl_j_sub "$D/docs/owner.md" 'on the night.' 'on the night.\n\nSee **The ladder.** above.'
ctl_j_solely "CTL-J0-ANCHOR-TWICE" fx-lead "$(ctl_j_scan "$D")" "the owner's anchor is written a second time in its file"

D="$(ctl_j_mk j0nogroup)"
ctl_j_sub "$D/docs/owner.md" 'A member holds (`one`, `two`) on the night.' 'A member holds: `one`, `two` on the night.'
ctl_j_fire "CTL-J0-NO-GROUP" J0 fx-list "$(ctl_j_scan "$D")" "the owner's brackets are replaced by a colon, so no group opens after the anchor"

D="$(ctl_j_mk j0empty)"
ctl_j_sub "$D/docs/owner.md" 'A member holds (`one`, `two`)' 'A member holds (one, two)'
ctl_j_fire "CTL-J0-EMPTY" J0 fx-list "$(ctl_j_scan "$D")" "the owner's members are written as plain words, so the reading yields none"

D="$(ctl_j_mk j0leadspan)"
ctl_j_sub "$D/docs/owner.md" '2. **`beta`, a Warning**' '2. **beta, a Warning**'
ctl_j_fire "CTL-J0-LEAD-SPAN" J0 fx-lead "$(ctl_j_scan "$D")" "a rung's bold lead-in has lost its code span — a rung that cannot be read is not a rung removed"

D="$(ctl_j_mk j0heading)"
ctl_j_sub "$D/docs/owner.md" '**The ladder.**\n\n1.' '**The ladder.**\n\n## A later section\n\n1.'
ctl_j_why "CTL-J0-LEAD-HEADING" fx-lead no-list-follows-the-anchor-before-the-next-heading "$(ctl_j_scan "$D")" "a heading stands between the owner's anchor and its list, so the list is another section's"

D="$(ctl_j_mk j0otherid)"
ctl_j_sub "$D/docs/owner.md" '**The ladder.**' '**The stair.**'
ctl_j_sub "$D/docs/second.md" '(`one`, `two`)' '(`one`)'
O="$(ctl_j_scan "$D")"
ctl_j_fire "CTL-J0-OTHER-ID-GRADED" J0 fx-lead "$O" "one id's anchor is renamed"
ctl_j_fire "CTL-J0-OTHER-ID-GRADED-READ" J1 fx-list "$O" "and on the same run the other id's site, which lost a span, is still read and graded" 1

D="$(ctl_j_mk j0nosep)"
ctl_j_doc "$D" "$J_R1" 'this line carries no separator at all' "$J_R2" "$J_R3" "$J_R4" "$J_R5" "$J_R6"
ctl_j_why "CTL-J0-NO-SEPARATOR" - a-row-does-not-carry-its-five-fields "$(ctl_j_scan "$D")" "a line with no separator follows a valid row: its id cannot be read, so it is charged to no id and withholds every verdict, and not to the row above it"

D="$(ctl_j_mk j0copy)"
printf '%s\n' '**The solo list.**' '' '- **`left`** — one.' '- **`right`** — the other.' > "$D/docs/solo.md"
ctl_j_doc "$D" "$J_R1" "$J_R2" "$J_R3" "$J_R4" "$J_R5" "$J_R6" 'fx-self | owner | docs/solo.md | lead | **The solo list.**' 'fx-self | site  | docs/solo.md | lead | **The solo list.**'
ctl_j_sub "$D/docs/site.md" '[N `alpha` · N `beta`]' '[N `alpha`]'
O="$(ctl_j_scan "$D")"
ctl_j_why "CTL-J0-SITE-COPY" fx-self a-site-row-copies-its-owner-row "$O" "an id's only site row repeats its owner row — the owner compared with itself, which would pass both comparisons on nothing"
ctl_j_bad "CTL-J0-SITE-COPY-CONTAINED" "$O" 1 "FINDING J1 fx-lead docs/site.md beta" "that id is withheld, and another id is still read on the same run"

# What must stay silent, each over the denominators it plants.
D="$(ctl_j_mk jorder)"
ctl_j_sub "$D/docs/site.md" '[N `alpha` · N `beta`]' '[N `beta` · N `alpha`]'
ctl_j_quiet "CTL-J-ORDER" "$(ctl_j_scan "$D")" "$J_DEN" "the site's members stand in another order — membership is graded, not rank"

D="$(ctl_j_mk jwrapanchor)"
ctl_j_sub "$D/docs/site.md" '[It applies when a member does (' '[It applies when a member\ndoes ('
ctl_j_quiet "CTL-J-WRAP-ANCHOR" "$(ctl_j_scan "$D")" "$J_DEN" "a line break falls inside a site's anchor"

D="$(ctl_j_mk jwrapgroup)"
ctl_j_sub "$D/docs/site.md" 'a member does (`one`, `two`)' 'a member does (`one`,\n`two`)'
ctl_j_quiet "CTL-J-WRAP-GROUP" "$(ctl_j_scan "$D")" "$J_DEN" "a line break falls inside a site's group"

D="$(ctl_j_mk jplainwords)"
ctl_j_sub "$D/docs/site.md" 'a member does (`one`, `two`)' 'a member does (`one`, `two`, and no others)'
ctl_j_quiet "CTL-J-PLAIN-WORDS" "$(ctl_j_scan "$D")" "$J_DEN" "plain words stand inside a site's group beside its code spans"

D="$(ctl_j_mk jspanoutside)"
ctl_j_sub "$D/docs/site.md" 'a member does (`one`, `two`)' 'a member does (`one`, `two`) `three`'
ctl_j_quiet "CTL-J-SPAN-OUTSIDE" "$(ctl_j_scan "$D")" "$J_DEN" "a code span stands directly after a site's closing bracket, outside its group"

D="$(ctl_j_mk jleadpara)"
ctl_j_sub "$D/docs/owner.md" '**The ladder.**\n\n1.' '**The ladder.**\n\nA paragraph stands between the anchor and its list.\n\n1.'
ctl_j_quiet "CTL-J-LEAD-PARA" "$(ctl_j_scan "$D")" '2 6 2 4 3 4 5 12 3 0' "a paragraph stands between the owner's anchor and its list, which a lead reading passes over — the paragraph count moves by the one planted"

D="$(ctl_j_mk jfencedhash)"
ctl_j_sub "$D/docs/owner.md" '**The ladder.**\n\n1.' '**The ladder.**\n\n```\n# a hash line, inside a fence\n```\n\n1.'
ctl_j_quiet "CTL-J-LEAD-FENCED-HASH" "$(ctl_j_scan "$D")" "$J_DEN" "a fenced block between the owner's anchor and its list carries a line that opens with a hash mark, which is neither a heading nor a paragraph"

D="$(ctl_j_mk j3twoids)"
ctl_j_sub "$D/docs/other.md" 'A night may read `one`.' 'A night may read `one` and `alpha`.'
ctl_j_quiet "CTL-J3-TWO-IDS" "$(ctl_j_scan "$D")" "$J_DEN" "one paragraph carries one member of each id — members are counted per id"

D="$(ctl_j_mk j3fenced)"
ctl_j_sub "$D/docs/other.md" 'And, a paragraph later, `two`.' 'And, a paragraph later, `two`.\n\n```\n`one` and `two`\n```'
ctl_j_quiet "CTL-J3-FENCED" "$(ctl_j_scan "$D")" "$J_DEN" "two members stand inside a fenced block of the file that carries no row"

D="$(ctl_j_mk j3plain)"
ctl_j_sub "$D/docs/other.md" 'A night may read `one`.' 'A night may read one, or two.'
ctl_j_quiet "CTL-J3-PLAIN" "$(ctl_j_scan "$D")" "$J_DEN" "two members are written as plain words in one paragraph there"

# The registered assertion, run over the conformant fixture with its subject PRESENT. md_flips
# below shows the same call reporting one FAIL once ch_scan_j is removed; this arm is the other
# half, without which that FAIL could be a verdict the fixture already carried.
J_PRESENT="$(md_probe zzq_j_no_such_subject j_assert "$J_CLEAN" "$WORK/list.jclean")"
if [ -n "$J_PRESENT" ] && [ "${J_PRESENT##* }" = "0" ] && [ "${J_PRESENT%% *}" != "0" ]; then
  PASS "CTL-J-MD-PRESENT: with its subject present the registered assertion reports pass=${J_PRESENT%% *} fail=${J_PRESENT##* } over the conformant fixture — so the single FAIL that MD[J] requires below is a flip, and not a verdict that fixture already carried"
else
  FAIL "CTL-J-MD-PRESENT: over the conformant fixture the registered assertion returned '${J_PRESENT:-nothing}' rather than passes and no FAIL — MD[J] below would then certify a flip from a state that was never green"
fi

# ── the size fence ───────────────────────────────────────────────────────────────
# Every arm here but CTL-SIZE-RETRO drives the SAME ch_scan_size the tracked tree was graded by,
# over one base fixture, ctl_size_mk, with one plant. The fixture's declaration carries the tracked
# tree's own parameter rows, re-emitted through the fence reader, so no fixture is handed a
# strictness of its own, on the rule ch_scan_i states; every size below is a floor read from those
# rows plus or minus a margin, never a figure written here. Its first-verb file is CHARTER.md, never
# the charter's own name, so the rule is shown to find that file by classification. The base holds a
# file of each class whose instrument is row or constant and a row for the one file that owes one,
# and yields no finding at all — arm CTL-SIZE-WHOLE requires that, so every arm's finding is its own
# plant's. A must-not-fire arm here does not rest on silence alone: ctl_size_quiet requires the scan
# to have classified the fixture, so an extractor that went quiet because it read nothing reads red.
#
# The two rows the sizes below are computed from — the on-demand floor and headroom — are read off
# the tracked tree, so they are exactly as well-formed as that tree's declaration, and the arithmetic
# that builds a fixture cannot take a value that is not a whole number: under set -u it aborts the
# whole suite before the size arms, group Y, PF and MD run, with no Result line, and on a shell that
# exits 0 from that abort the run reads green. So arm CTL-SIZE-PARAMS checks both before any
# arithmetic sees them, and when either is not a whole number it says so, fails, and builds every
# fixture on zero instead. Each fixture still carries the tracked tree's rows as they stand, so every
# size arm below then fails against them, the run completes, and it exits non-zero. It checks only
# what the builder computes with; the rows' own grammar is the size group's not-a-measurement code.
# That grammar admits a leading zero, and the readers of a value written with one disagree unless
# bash reads it in base ten: awk and the integration-note checker read 09000 as 9000, while bash's
# arithmetic and its printf read a leading zero as octal — they reject 08 and 09000, and read
# 020000 as 8192. So the arm reads each value it admits in base ten before any arithmetic sees it,
# and every reader of the declaration then reads the same number.
ch_fence "$ROOT/$CH_SIZE_PARAM_DOC" "$CH_SIZE_PARAM_TAG" > "$WORK/size.realparams" 2>/dev/null || : > "$WORK/size.realparams"
SZ_FLOOR="$(awk -F'\t' '$1 == "on-demand.floor" { print $2 }' "$WORK/size.realparams")"
SZ_PCT="$(awk -F'\t' '$1 == "on-demand.headroom" { v = $2; sub(/%$/, "", v); print v }' "$WORK/size.realparams")"
SZ_PBAD=""
case "$SZ_FLOOR" in ''|*[!0-9]*) SZ_PBAD="${SZ_PBAD}on-demand.floor " ;; esac
case "$SZ_PCT" in ''|*[!0-9]*) SZ_PBAD="${SZ_PBAD}on-demand.headroom " ;; esac
if [ -n "$SZ_PBAD" ]; then
  FAIL "CTL-SIZE-PARAMS: ${SZ_PBAD% } in the \`$CH_SIZE_PARAM_TAG\` fence in $CH_SIZE_PARAM_DOC did not read as a whole number (floor '$SZ_FLOOR', headroom '$SZ_PCT' with its % taken off) — every size arm below is built from these two, so each is built on zero instead and fails against the rows its fixture carries"
  SZ_FLOOR=0; SZ_PCT=0
else
  SZ_FLOOR_TXT="$SZ_FLOOR"; SZ_PCT_TXT="$SZ_PCT"
  SZ_FLOOR=$(( 10#$SZ_FLOOR )); SZ_PCT=$(( 10#$SZ_PCT ))
  PASS "CTL-SIZE-PARAMS: the two rows every size fixture is built from read as whole numbers, in base ten as awk and the integration-note checker read them — on-demand.floor '$SZ_FLOOR_TXT' as $SZ_FLOOR, and on-demand.headroom '$SZ_PCT_TXT' as $SZ_PCT once its % is taken off, in the \`$CH_SIZE_PARAM_TAG\` fence in $CH_SIZE_PARAM_DOC — so the arithmetic below cannot abort the run, and builds each fixture on the number every other reader of the declaration reads"
fi
SZ_BIG=$(( ${SZ_FLOOR:-0} + 1000 ))
SZ_BIGROW=$(( SZ_BIG + (SZ_BIG * ${SZ_PCT:-0} + 99) / 100 ))
SZ_DIGEST="$(printf '%040d' 0)"

ctl_size_pad() {  # ctl_size_pad <file> <bytes> — blank lines appended until the file holds exactly <bytes>
  local need
  need=$(( $2 - $(wc -c < "$1") ))
  if [ "$need" -le 0 ]; then return 0; fi
  awk -v n="$need" 'BEGIN { while (n >= 100) { printf "%99s\n", ""; n -= 100 } if (n > 0) printf "%" n "s", "" }' >> "$1"
}
ctl_size_row() { printf '%-10d %s' "$1" "$2"; }   # ctl_size_row <ceiling> <path> — one row, as the fence writes it
ctl_size_rows() {  # ctl_size_rows <root> <row...> — the size fence document, carrying exactly those rows
  local d="$1" r; shift
  { printf '# Fixture size fence\n\n```%s\n# ceiling  path\n' "$CH_SIZE_TAG"
    for r in "$@"; do printf '%s\n' "$r"; done
    printf '```\n'
  } > "$d/$CH_SIZE_DOC"
}
ctl_size_mk() {  # ctl_size_mk <name> — the base fixture; its path on stdout
  local d="$WORK/fx/$1"
  mkdir -p "$d/skills/v" "$d/agents" "$d/reference"
  printf -- '---\nname: fixture\ndescription: The guided entry of the fixture.\n---\n\nIt names a verb and runs none.\n' > "$d/SKILL.md"
  printf -- '---\nname: v\ndescription: The fixture verb.\ndisable-model-invocation: true\n---\n\nContract: CHARTER.md\n\n| Agent | Prompt File |\n|---|---|\n| Agent A | `agents/a.md` |\n\nRead reference/big.md when a step asks for it.\n' > "$d/skills/v/SKILL.md"
  printf '# Fixture charter\n\nThe classes are declared in %s, and the ceilings in %s.\n' "$CH_SIZE_PARAM_DOC" "$CH_SIZE_DOC" > "$d/CHARTER.md"
  printf '# Agent A\n\nA dispatched prompt.\n' > "$d/agents/a.md"
  printf '# Fixture\n\nThe repository the fixture stands for.\n' > "$d/README.md"
  printf '# Big\n\nA document a verb reads on demand.\n' > "$d/reference/big.md"
  ctl_size_pad "$d/reference/big.md" "$SZ_BIG"
  { printf '# Fixture declaration\n\n```%s\n# class.parameter  value\n' "$CH_SIZE_PARAM_TAG"
    awk -F'\t' '{ printf "%s %s\n", $1, $2 }' "$WORK/size.realparams"
    printf '```\n'
  } > "$d/$CH_SIZE_PARAM_DOC"
  ctl_size_rows "$d" "$(ctl_size_row "$SZ_BIGROW" reference/big.md)"
  printf '%s\n' "$d"
}
ctl_size_scan() {  # ctl_size_scan <root> — ch_scan_size over a fixture, its two lists built by find
  ch_list_dir "$1" > "$WORK/list.szfx.md"; ch_list_f_dir "$1" > "$WORK/list.szfx.all"
  ch_scan_size "$1" "$WORK/list.szfx.md" "$WORK/list.szfx.all"
}
ctl_size_class() {  # ctl_size_class <root> <path> — the class the rule gives one file of a fixture
  ch_list_dir "$1" > "$WORK/list.szc.md"; ch_list_f_dir "$1" > "$WORK/list.szc.all"
  ch_size_list "$1" "$WORK/list.szc.md" > "$WORK/szc.md"
  ch_classify "$1" "$WORK/szc.md" "$WORK/list.szc.all" \
    | awk -v p="$2" '$1 == "CLASS" { q = $0; for (k = 1; k <= 7; k++) sub(/^[^ ]+ /, "", q); if (q == p) print $2 }'
}
ctl_size_quiet() {  # ctl_size_quiet <label> <output> <what-was-planted> <code...> — none of the codes, over a measured scan
  local label="$1" out="$2" what="$3" c hit="" n
  shift 3
  n="$(awk '$1 == "DENOM" && $2 == "CLASS" && $7 == 1 { print $3 }' <<<"$out")"
  for c in "$@"; do [ "$(n_code "$out" "$c")" -eq 0 ] || hit="$hit$c "; done
  if [ "${n:-0}" -gt 0 ] && [ -z "$hit" ]; then
    PASS "$label: $* stayed silent over $n classified file(s) — $what"
  else
    FAIL "$label: MUST NOT FIRE — $what — over a fixture the scan classified; the extractor reported '${hit% }' over ${n:-no} classified file(s)"
  fi
}

# CTL-SIZE-WHOLE — the base, with nothing planted. The positive control every arm below rests on.
SZ_CLEAN="$(ctl_size_mk szclean)"
ch_list_dir "$SZ_CLEAN" > "$WORK/list.szclean.md"; ch_list_f_dir "$SZ_CLEAN" > "$WORK/list.szclean.all"
O="$(ch_scan_size "$SZ_CLEAN" "$WORK/list.szclean.md" "$WORK/list.szclean.all")"
SZW_F="$(grep -c '^FINDING ' <<<"$O" || true)"
SZW_D="$(awk '$1 == "DENOM" && $2 == "CLASS" && $3 > 0 && $4 > 0 && $6 > 0 && $7 == 1 { n++ }
              $1 == "DENOM" && $2 == "SIZE" && $3 > 0 && $4 > 0 && $5 > 0 { n++ } END { print n + 0 }' <<<"$O")"
if [ "${SZW_F:-1}" -eq 0 ] && [ "$SZW_D" -eq 2 ]; then
  PASS "CTL-SIZE-WHOLE: the base fixture — a file of each class whose instrument is row or constant, and a row for the one file that owes one — yields no finding at all, and the classification and the fence each read a non-empty population, so every finding an arm below reports is its own plant's"
else
  FAIL "CTL-SIZE-WHOLE: over the base fixture the extractor reported ${SZW_F:-no} finding(s), and $SZW_D of the two non-empty readings it must make — an arm below could be reporting the base rather than its plant: $(grep '^FINDING ' <<<"$O" | tr '\n' ';')"
fi
SZW_T="$(awk '$1 == "TALLY" && ($2 == "fixture" || $2 == "release-log") && $3 == 0 { n++ } END { print n + 0 }' <<<"$O")"
SZW_5="$(n_code "$O" "${CH_SIZE_LETTER}5")"
if [ "$SZW_T" -eq 2 ] && [ "${SZW_5:-1}" -eq 0 ]; then
  PASS "CTL-SIZE-EMPTY-NONE-CLASS: the base holds no fixture and no release-log file, both classes whose instrument is none, and no empty class is reported — a class that takes no instrument has nothing to hold"
else
  FAIL "CTL-SIZE-EMPTY-NONE-CLASS: over the base, which holds no file of the two classes whose instrument is none, the extractor reported an empty class ${SZW_5:-?} time(s) with $SZW_T of those two classes read empty — a class that takes no instrument is not owed a file"
fi

D="$(ctl_size_mk szover)"
ctl_size_rows "$D" "$(ctl_size_row "$(( SZ_BIG - 1 ))" reference/big.md)"
O="$(ctl_size_scan "$D")"
ctl_mustfire "CTL-SIZE-OVER" "${CH_SIZE_LETTER}1" "$O" "a row set one byte under its file's size" 1

D="$(ctl_size_mk szatceiling)"
ctl_size_rows "$D" "$(ctl_size_row "$SZ_BIG" reference/big.md)"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-AT-CEILING" "$O" "a row equal to its file's size — a file at exactly its ceiling is inside it" "${CH_SIZE_LETTER}1"

D="$(ctl_size_mk szowed)"
ctl_size_rows "$D" "$(ctl_size_row "$(( $(wc -c < "$D/README.md") ))" README.md)"
O="$(ctl_size_scan "$D")"
ctl_mustfire "CTL-SIZE-OWED-NO-ROW" "${CH_SIZE_LETTER}2" "$O" "the row of the one file that owes a row taken out — the fence keeps a row for a file that owes none, so it is not rowless" 1

D="$(ctl_size_mk szbelow)"
printf 'Read reference/small.md as well.\n' >> "$D/skills/v/SKILL.md"
printf '# Small\n\nA document a verb reads on demand.\n' > "$D/reference/small.md"
ctl_size_pad "$D/reference/small.md" "$(( SZ_FLOOR - 1 ))"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-BELOW-FLOOR" "$O" "a second on-demand file one byte under its class floor, carrying no row" "${CH_SIZE_LETTER}2" "${CH_SIZE_LETTER}4"

# The floor itself. reference/load-class-model.md § 5 owes a row at or above the floor, so a file of
# exactly the floor owes one. CTL-SIZE-OWED-NO-ROW stands its file a thousand bytes over the floor and
# CTL-SIZE-BELOW-FLOOR one byte under it, so neither tells at-or-above from strictly above; this does.
D="$(ctl_size_mk szatfloor)"
printf 'Read reference/floor.md as well.\n' >> "$D/skills/v/SKILL.md"
printf '# Floor\n\nA document a verb reads on demand.\n' > "$D/reference/floor.md"
ctl_size_pad "$D/reference/floor.md" "$SZ_FLOOR"
O="$(ctl_size_scan "$D")"
ctl_mustfire "CTL-SIZE-AT-FLOOR" "${CH_SIZE_LETTER}2" "$O" "a second on-demand file of exactly its class floor, carrying no row — a file at the floor owes a row, as one above it does" 1

D="$(ctl_size_mk szpinned)"
printf 'See reference/pinned.md for the worked instance.\n' >> "$D/CHARTER.md"
printf '# Pinned\n\nA worked instance whose bytes a digest fixes.\n' > "$D/reference/pinned.md"
ctl_size_pad "$D/reference/pinned.md" "$SZ_BIG"
printf '\n```frozen-witness-digest\n# blob-sha1  path\n%s  reference/pinned.md\n```\n' "$SZ_DIGEST" >> "$D/README.md"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-PINNED-NO-ROW" "$O" "a file over its floor, named by the first-verb file and pinned by a frozen-witness-digest row, carrying no row — its class is on-demand, and only § 5's growth-property step exempts it" "${CH_SIZE_LETTER}2" "${CH_SIZE_LETTER}4"

# The release-entry lookalike is planted where the class CANNOT decide it: the first-verb file names
# it, so its class is on-demand, whose instrument is row, and only § 5's release-entries step
# exempts it — the construction CTL-SIZE-PINNED-NO-ROW uses for the pin. Cited only from README.md
# instead, the file is release-log by class and the class alone decides none, so that second arm
# passes against a reading that lacks the step; it is kept as a lookalike of its own.
D="$(ctl_size_mk szrelease)"
printf 'See reference/log.md for what each release changed.\n' >> "$D/CHARTER.md"
printf '# Log\n\n## [Unreleased]\n\n## [1.2.3]\n\nA release entry.\n' > "$D/reference/log.md"
ctl_size_pad "$D/reference/log.md" "$SZ_BIG"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-RELEASE-LOG-NO-ROW" "$O" "a file over its floor whose every second-level heading is a release entry, named by the first-verb file so its class is on-demand, carrying no row — only § 5's release-entries step exempts it" "${CH_SIZE_LETTER}2" "${CH_SIZE_LETTER}4"

D="$(ctl_size_mk szreleasecited)"
printf 'See reference/log.md for what each release changed.\n' >> "$D/README.md"
printf '# Log\n\n## [Unreleased]\n\n## [1.2.3]\n\nA release entry.\n' > "$D/reference/log.md"
ctl_size_pad "$D/reference/log.md" "$SZ_BIG"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-RELEASE-LOG-CITED-NO-ROW" "$O" "the same file cited only from README.md, so its class is release-log and the class decides none" "${CH_SIZE_LETTER}2" "${CH_SIZE_LETTER}4"

D="$(ctl_size_mk szabsent)"
ctl_size_rows "$D" "$(ctl_size_row "$SZ_BIGROW" reference/big.md)" "$(ctl_size_row "$SZ_BIGROW" reference/gone.md)"
O="$(ctl_size_scan "$D")"
ctl_mustfire "CTL-SIZE-ABSENT-ROW" "${CH_SIZE_LETTER}3" "$O" "a row for a path the tree does not hold" 1
ctl_h_rec "CTL-SIZE-ABSENT-ROW-REASON" "$O" "${CH_SIZE_LETTER}3 absent-path $SZ_BIGROW reference/gone.md" "the row is refused because no tracked markdown file stands at its path"

D="$(ctl_size_mk sznotanumber)"
ctl_size_rows "$D" "20k        reference/big.md"
O="$(ctl_size_scan "$D")"
ctl_mustfire "CTL-SIZE-NOT-A-NUMBER" "${CH_SIZE_LETTER}3" "$O" "a row whose ceiling is not a whole number" 1
ctl_h_rec "CTL-SIZE-NOT-A-NUMBER-REASON" "$O" "${CH_SIZE_LETTER}3 not-a-whole-number 20k reference/big.md" "the row is refused for its ceiling, and its file is not reported again as owing a row it does not have"

D="$(ctl_size_mk szrepeated)"
ctl_size_rows "$D" "$(ctl_size_row "$SZ_BIGROW" reference/big.md)" "$(ctl_size_row "$SZ_BIGROW" reference/big.md)"
O="$(ctl_size_scan "$D")"
ctl_mustfire "CTL-SIZE-REPEATED-ROW" "${CH_SIZE_LETTER}3" "$O" "a second row for one path" 1
ctl_h_rec "CTL-SIZE-REPEATED-ROW-REASON" "$O" "${CH_SIZE_LETTER}3 repeated-path $SZ_BIGROW reference/big.md" "the second row is refused as a repeat of the first"

D="$(ctl_size_mk szunowed)"
ctl_size_rows "$D" "$(ctl_size_row "$(( $(wc -c < "$D/agents/a.md") ))" agents/a.md)" "$(ctl_size_row "$SZ_BIGROW" reference/big.md)"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-UNOWED-ROW" "$O" "a row for a present file under its class floor" "${CH_SIZE_LETTER}3"
SZU_N="$(awk '$1 == "UNOWED" && $2 == "below-floor" && $4 == "agents/a.md" { n++ } END { print n + 0 }' <<<"$O")"
SZU_ALL="$(awk '$1 == "UNOWED" { n++ } END { print n + 0 }' <<<"$O")"
if [ "$SZU_N" -eq 1 ] && [ "$SZU_ALL" -eq 1 ]; then
  PASS "CTL-SIZE-UNOWED-REPORT: that row is reported once, as UNOWED below-floor, and failed nowhere — a row for a file that owes none is a report, never a finding"
else
  FAIL "CTL-SIZE-UNOWED-REPORT: a row for a file under its floor must be reported exactly once as UNOWED below-floor; the extractor printed $SZU_ALL UNOWED line(s), $SZU_N of them that one"
fi

ctl_size_orphan() { printf '# Planted surface\n\nNothing names this file.\n' > "$1"; }   # the body every orphan plant carries
D="$(ctl_size_mk szorphan)"
ctl_size_orphan "$D/reference/orphan.md"
O="$(ctl_size_scan "$D")"
ctl_mustfire "CTL-SIZE-ORPHAN" "${CH_SIZE_LETTER}4" "$O" "a file nothing names, cites or reserves" 1

D="$(ctl_size_mk szorphancited)"
ctl_size_orphan "$D/reference/orphan.md"
printf 'See reference/orphan.md.\n' >> "$D/README.md"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-ORPHAN-CITED" "$O" "the same file cited by its path from README.md" "${CH_SIZE_LETTER}4"
SZO_C="$(ctl_size_class "$D" reference/orphan.md)"
if [ "$SZO_C" = "browsed" ]; then
  PASS "CTL-SIZE-ORPHAN-CITED-CLASS: the cited file reads browsed — a file another tracked markdown file cites"
else
  FAIL "CTL-SIZE-ORPHAN-CITED-CLASS: a file README.md cites must read browsed, and reads '${SZO_C:-nothing}'"
fi

D="$(ctl_size_mk szorphanreserved)"
ctl_size_orphan "$D/reference/README.md"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-ORPHAN-RESERVED" "$O" "the same body under a name the repository host reserves, named by nothing" "${CH_SIZE_LETTER}4"
SZO_R="$(ctl_size_class "$D" reference/README.md)"
if [ "$SZO_R" = "browsed" ]; then
  PASS "CTL-SIZE-ORPHAN-RESERVED-CLASS: the file reads browsed by its reserved name, cited by nothing"
else
  FAIL "CTL-SIZE-ORPHAN-RESERVED-CLASS: a file under a reserved name must read browsed, and reads '${SZO_R:-nothing}'"
fi

D="$(ctl_size_mk szemptyclass)"
printf -- '---\nname: v\ndescription: The fixture verb.\ndisable-model-invocation: true\n---\n\nContract: CHARTER.md\n\nRead reference/big.md when a step asks for it, and agents/a.md when it dispatches.\n' > "$D/skills/v/SKILL.md"
O="$(ctl_size_scan "$D")"
ctl_h_solely "CTL-SIZE-EMPTY-CLASS" "$O" "${CH_SIZE_LETTER}5" 1 "the dispatch roster taken out, so the class of a file named in one holds nothing — the prompt it named is still named in prose, so nothing else moves" "dispatched"

# The roster's one hop (clause 4). Each fixture moves the base's roster out of the verb into
# reference/roster.md and changes only who names that file, and each first proves its own plant: the
# verb, the guided entry and the first-verb file carry no Prompt File column, the moved file carries
# it, and the naming is what the arm says. A plant that did not land is a broken arm, not a verdict.
ctl_size_roster_mk() {  # ctl_size_roster_mk <name> <verb-tail> — the base, its roster moved to reference/roster.md
  local d; d="$(ctl_size_mk "$1")"
  printf -- '---\nname: v\ndescription: The fixture verb.\ndisable-model-invocation: true\n---\n\nContract: CHARTER.md\n\nRead reference/big.md when a step asks for it.%s\n' "$2" > "$d/skills/v/SKILL.md"
  printf '# Roster\n\n| Agent | Prompt File |\n|---|---|\n| Agent A | `agents/a.md` |\n' > "$d/reference/roster.md"
  printf '%s\n' "$d"
}
ctl_size_roster_plant() {  # ctl_size_roster_plant <root> <0|1: the verb names the roster> — the plant, or why it did not land
  local d="$1" why=""
  grep -qF 'Prompt File' "$d/skills/v/SKILL.md" "$d/SKILL.md" "$d/CHARTER.md" && why="${why}a skill surface or the first-verb file still carries a roster; "
  grep -qF 'Prompt File' "$d/reference/roster.md" || why="${why}the moved roster is not in reference/roster.md; "
  if [ "$2" = 1 ]; then grep -qF 'reference/roster.md' "$d/skills/v/SKILL.md" || why="${why}the verb does not name the roster's file; "
  else grep -qF 'reference/roster.md' "$d/skills/v/SKILL.md" "$d/SKILL.md" "$d/CHARTER.md" && why="${why}a skill surface or the first-verb file names the roster's file; "; fi
  printf '%s' "$why"
}

# CTL-SIZE-ROSTER-HOP — the roster in a file the verb names. The pre-hop rule read no roster here and
# reported dispatched empty; the hop reads it, so dispatched holds the prompt and nothing fires.
D="$(ctl_size_roster_mk szrosterhop ' Dispatch from the roster in reference/roster.md.')"
SZR_WHY="$(ctl_size_roster_plant "$D" 1)"
O="$(ctl_size_scan "$D")"
SZR_C="$(ctl_size_class "$D" agents/a.md)"
if [ -n "$SZR_WHY" ]; then
  FAIL "CTL-SIZE-ROSTER-HOP: fixture integrity — the plant did not land: ${SZR_WHY%; }"
else
  PASS "CTL-SIZE-ROSTER-HOP-PLANT: fixture integrity — no skill surface and no first-verb file carries a roster, the verb names reference/roster.md, and that file carries the only one"
  ctl_size_quiet "CTL-SIZE-ROSTER-HOP" "$O" "the roster in a file the verb names and in no file of the first three classes — clause 4's one hop reads it" "${CH_SIZE_LETTER}5" "${CH_SIZE_LETTER}4"
  if [ "$SZR_C" = "dispatched" ]; then
    PASS "CTL-SIZE-ROSTER-HOP-CLASS: the prompt that roster names reads dispatched — counted through the hop"
  else
    FAIL "CTL-SIZE-ROSTER-HOP-CLASS: the prompt a roster in a verb-named file names must read dispatched, and reads '${SZR_C:-nothing}'"
  fi
fi

# CTL-SIZE-ROSTER-HOP-DIR — the roster's file reached by its directory, named in the verb's prose.
# The hop follows the rule's names term, so a directory a verb names reaches the roster in it.
D="$(ctl_size_roster_mk szrosterhopdir ' Dispatch from the roster in the reference/ directory.')"
SZR_WHY="$(ctl_size_roster_plant "$D" 0)"
grep -qF 'the reference/ directory' "$D/skills/v/SKILL.md" || SZR_WHY="${SZR_WHY}the verb does not name the roster's directory; "
O="$(ctl_size_scan "$D")"
SZR_C="$(ctl_size_class "$D" agents/a.md)"
if [ -n "$SZR_WHY" ]; then
  FAIL "CTL-SIZE-ROSTER-HOP-DIR: fixture integrity — the plant did not land: ${SZR_WHY%; }"
else
  PASS "CTL-SIZE-ROSTER-HOP-DIR-PLANT: fixture integrity — the only roster stands in reference/roster.md, which no skill surface or first-verb file cites, and the verb names its directory in prose"
  ctl_size_quiet "CTL-SIZE-ROSTER-HOP-DIR" "$O" "the roster in a file the verb reaches by naming its directory — clause 4's hop follows names, not only cites" "${CH_SIZE_LETTER}5" "${CH_SIZE_LETTER}4"
  if [ "$SZR_C" = "dispatched" ]; then
    PASS "CTL-SIZE-ROSTER-HOP-DIR-CLASS: the prompt that roster names reads dispatched — reached through the named directory"
  else
    FAIL "CTL-SIZE-ROSTER-HOP-DIR-CLASS: the prompt a roster in a verb-named directory names must read dispatched, and reads '${SZR_C:-nothing}'"
  fi
fi

# CTL-SIZE-ROSTER-UNNAMED — the same roster in a file no skill surface and no first-verb file names,
# cited only from README.md. Nothing that dispatches reaches it, so it counts for nothing.
D="$(ctl_size_roster_mk szrosterunnamed '')"
printf 'The roster is reference/roster.md.\n' >> "$D/README.md"
SZR_WHY="$(ctl_size_roster_plant "$D" 0)"
O="$(ctl_size_scan "$D")"
if [ -n "$SZR_WHY" ]; then
  ctl_arm "${CH_SIZE_LETTER}5"
  FAIL "CTL-SIZE-ROSTER-UNNAMED: fixture integrity — the plant did not land: ${SZR_WHY%; }"
else
  PASS "CTL-SIZE-ROSTER-UNNAMED-PLANT: fixture integrity — the only roster stands in reference/roster.md, which README.md cites and no skill surface or first-verb file names"
  ctl_h_solely "CTL-SIZE-ROSTER-UNNAMED" "$O" "${CH_SIZE_LETTER}5" 1 "a roster in a file nothing that dispatches names — it counts for nothing, so the class it would fill holds no file" "dispatched"
fi

# CTL-SIZE-ROSTER-TWO-HOPS — the roster in a file only an on-demand document names. The hop is one,
# never a chain, so this roster counts for nothing either.
D="$(ctl_size_roster_mk szrostertwohops '')"
printf 'See reference/roster.md.\n' >> "$D/reference/big.md"
SZR_WHY="$(ctl_size_roster_plant "$D" 0)"
grep -qF 'reference/roster.md' "$D/reference/big.md" || SZR_WHY="${SZR_WHY}the on-demand document does not name the roster's file; "
O="$(ctl_size_scan "$D")"
if [ -n "$SZR_WHY" ]; then
  ctl_arm "${CH_SIZE_LETTER}5"
  FAIL "CTL-SIZE-ROSTER-TWO-HOPS: fixture integrity — the plant did not land: ${SZR_WHY%; }"
else
  PASS "CTL-SIZE-ROSTER-TWO-HOPS-PLANT: fixture integrity — the only roster stands in reference/roster.md, which only the on-demand reference/big.md names"
  ctl_h_solely "CTL-SIZE-ROSTER-TWO-HOPS" "$O" "${CH_SIZE_LETTER}5" 1 "a roster two hops out, in a file only an on-demand document names — clause 4 reads one hop and no chain" "dispatched"
fi

D="$(ctl_size_mk sznoparams)"
printf '# Fixture declaration\n\nThe parameter fence has been taken out.\n' > "$D/$CH_SIZE_PARAM_DOC"
O="$(ctl_size_scan "$D")"
ctl_h_solely "CTL-SIZE-NO-PARAMETERS" "$O" "${CH_SIZE_LETTER}0" 1 "the declaration carries no parameter fence — a reading with no parameters is not a measurement, and nothing else is reported over it" "parameter-fence-rowless"

D="$(ctl_size_mk sznofence)"
rm -f "$D/$CH_SIZE_DOC"
O="$(ctl_size_scan "$D")"
ctl_h_solely "CTL-SIZE-NO-FENCE" "$O" "${CH_SIZE_LETTER}0" 1 "the document that carries the size fence is not there — a fence that was not read holds nothing to a ceiling, and nothing else is reported over it" "size-fence-document-absent"

# The row-as-citation arms. § 4 counts a path anywhere, fenced lines included, so a row cites the
# file it names, and a file nothing else names reads browsed once it has a row.
D="$(ctl_size_mk szorphanrow)"
ctl_size_orphan "$D/reference/orphan.md"
ctl_size_rows "$D" "$(ctl_size_row "$SZ_BIGROW" reference/big.md)" "$(ctl_size_row "$(( $(wc -c < "$D/reference/orphan.md") ))" reference/orphan.md)"
O="$(ctl_size_scan "$D")"
ctl_mustfire "CTL-SIZE-ORPHAN-WITH-ROW" "${CH_SIZE_LETTER}8" "$O" "a file nothing names, given a row — its own row is the only thing that classifies it" 1

D="$(ctl_size_mk szcitedrow)"
ctl_size_orphan "$D/reference/orphan.md"
printf 'See reference/orphan.md.\n' >> "$D/README.md"
ctl_size_rows "$D" "$(ctl_size_row "$SZ_BIGROW" reference/big.md)" "$(ctl_size_row "$(( $(wc -c < "$D/reference/orphan.md") ))" reference/orphan.md)"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-CITED-WITH-ROW" "$O" "the same file and row, the file also cited from README.md — taking the row out leaves it browsed" "${CH_SIZE_LETTER}8" "${CH_SIZE_LETTER}4"

# CTL-SIZE-RETRO — this reading of the rule held to a RECORD rather than to a defect: the per-file
# classification recorded at the commit that declared the load classes, carried above as size-retro.tsv
# and never regenerated. The tree is that revision's own listing and blobs, materialized into $WORK —
# nothing touches the working tree, the index or any worktree — and its parameters are that
# revision's own declaration. On that tree the rule reaches one file by no clause, by design: nothing
# cited the declaration yet. It needs history deeper than one commit, as the other -RETRO arms do, and
# an unreachable revision FAILS rather than skipping. Its three planted arms are the same record's,
# their expectations derived from the table, never written here as figures.
ctl_arm "${CH_SIZE_LETTER}4"
SR_D="$WORK/fx/size-retro"; SR_OK=1
mkdir -p "$SR_D"
ch_list_h_rev "$ROOT" "$CH_SIZE_RETRO_REV" > "$WORK/list.sretro.all" 2>/dev/null || SR_OK=0
awk '/\.md$/' "$WORK/list.sretro.all" > "$WORK/list.sretro.md"
while IFS= read -r srp || [ -n "$srp" ]; do
  mkdir -p "$(dirname "$SR_D/$srp")"
  git -C "$ROOT" cat-file blob "${CH_SIZE_RETRO_REV}:$srp" > "$SR_D/$srp" 2>/dev/null || SR_OK=0
done < "$WORK/list.sretro.md"
sr_classify() {  # sr_classify <root> <md-list> <all-list> — the classification of a materialized tree
  ch_size_list "$1" "$2" > "$WORK/sretro.sized"
  ch_classify "$1" "$WORK/sretro.sized" "$3"
}
sr_rows() { awk '$1 == "CLASS" { q = $0; for (k = 1; k <= 7; k++) sub(/^[^ ]+ /, "", q); print $2, $3, $4, q }' <<<"$1"; }
sr_uncl() { awk '$1 == "CLASS" && $2 == "unclassified" { q = $0; for (k = 1; k <= 7; k++) sub(/^[^ ]+ /, "", q); print q }' <<<"$1" | sort | tr '\n' ' '; }
sr_classof() { awk -v p="$2" '$1 == "CLASS" { q = $0; for (k = 1; k <= 7; k++) sub(/^[^ ]+ /, "", q); if (q == p) print $2 }' <<<"$1"; }
sr_plant() {  # sr_plant <name> <path> — a copy of the materialized tree with the planted file at <path>
  local d="$WORK/fx/$1"
  cp -R "$SR_D" "$d"
  ctl_size_orphan "$d/$2"
  { cat "$WORK/list.sretro.all"; printf '%s\n' "$2"; } > "$WORK/list.$1.all"
  { cat "$WORK/list.sretro.md"; printf '%s\n' "$2"; } > "$WORK/list.$1.md"
}
awk '!/^#/ && NF == 4 { print $1, $2, $3, $4 }' "$WORK/size-retro.tsv" | sort > "$WORK/sretro.want"
SR_NWANT="$(grep -c '[^[:space:]]' "$WORK/sretro.want" || true)"
SR_UWANT="$(awk '$1 == "unclassified" { print $4 }' "$WORK/sretro.want" | sort | tr '\n' ' ')"
SR_NUWANT="$(awk '$1 == "unclassified" { n++ } END { print n + 0 }' "$WORK/sretro.want")"
if [ "$SR_OK" -eq 0 ] || [ ! -s "$WORK/list.sretro.md" ] || [ "${SR_NWANT:-0}" -eq 0 ]; then
  FAIL "CTL-SIZE-RETRO: the tree at ${CH_SIZE_RETRO_REV:0:7} is unreachable or the vendored table read empty, so the one size arm that holds the rule's reading to a record did not run. This is a hole, not a skip — CI must check out with fetch-depth: 0"
else
  SR_OUT="$(sr_classify "$SR_D" "$WORK/list.sretro.md" "$WORK/list.sretro.all")"
  sr_rows "$SR_OUT" | sort > "$WORK/sretro.got"
  SR_NGOT="$(grep -c '[^[:space:]]' "$WORK/sretro.got" || true)"
  SR_NDIFF="$(comm -3 "$WORK/sretro.want" "$WORK/sretro.got" | grep -c '[^[:space:]]' || true)"
  SR_N4="$(n_code "$SR_OUT" "${CH_SIZE_LETTER}4")"
  SR_UGOT="$(sr_uncl "$SR_OUT")"
  if [ "$SR_NGOT" -eq "$SR_NWANT" ] && [ "$SR_NDIFF" -eq 0 ] && [ "$SR_N4" -eq "$SR_NUWANT" ] && [ "$SR_UGOT" = "$SR_UWANT" ]; then
    PASS "CTL-SIZE-RETRO: on the real tree at ${CH_SIZE_RETRO_REV:0:7}, all $SR_NGOT of $SR_NWANT files read the class, instrument and row owed the record gives them, none differs, and the file the rule reached by no clause (${SR_UWANT% }) was reported once as unclassified — this reading of the rule reproduces the record it is held to"
  else
    FAIL "CTL-SIZE-RETRO: MUST REPRODUCE the record — $SR_NWANT row(s) and the unclassified set '${SR_UWANT% }'; the reading gave $SR_NGOT row(s), $SR_NDIFF row(s) differing between the two, $SR_N4 unclassified report(s) and the set '${SR_UGOT% }'. A different answer on a revision with a record is a different rule, not a clean one:"
    comm -3 "$WORK/sretro.want" "$WORK/sretro.got" | awk '{ sub(/^\t/, "reading: "); if ($0 !~ /^reading: /) $0 = "record:  " $0; printf "      %s\n", $0 }'
  fi

  SR_PLANT='reference/planted-surface.md'
  sr_plant size-retro-orphan "$SR_PLANT"
  SR_O="$(sr_classify "$WORK/fx/size-retro-orphan" "$WORK/list.size-retro-orphan.md" "$WORK/list.size-retro-orphan.all")"
  SR_ON="$(awk '$1 == "CLASS" { n++ } END { print n + 0 }' <<<"$SR_O")"
  SR_OU="$(sr_uncl "$SR_O")"
  SR_OWANT="$( { awk '$1 == "unclassified" { print $4 }' "$WORK/sretro.want"; printf '%s\n' "$SR_PLANT"; } | sort | tr '\n' ' ')"
  if [ "$SR_ON" -eq $(( SR_NWANT + 1 )) ] && [ "$SR_OU" = "$SR_OWANT" ]; then
    PASS "CTL-SIZE-RETRO-ORPHAN: the same tree with a file nothing names reads the table's rows plus one, and its unclassified set is the record's plus that file (${SR_OU% })"
  else
    FAIL "CTL-SIZE-RETRO-ORPHAN: with a file nothing names the tree must read the table's rows plus one and the unclassified set '${SR_OWANT% }'; it read $SR_ON file(s) and '${SR_OU% }'"
  fi

  sr_plant size-retro-cited "$SR_PLANT"
  printf 'See %s.\n' "$SR_PLANT" >> "$WORK/fx/size-retro-cited/CONTRIBUTING.md"
  SR_C="$(sr_classify "$WORK/fx/size-retro-cited" "$WORK/list.size-retro-cited.md" "$WORK/list.size-retro-cited.all")"
  SR_CU="$(sr_uncl "$SR_C")"; SR_CC="$(sr_classof "$SR_C" "$SR_PLANT")"
  if [ "$SR_CC" = "browsed" ] && [ "$SR_CU" = "$SR_UWANT" ]; then
    PASS "CTL-SIZE-RETRO-CITED: the planted file cited from CONTRIBUTING.md reads browsed, and the unclassified set is the record's own (${SR_CU% })"
  else
    FAIL "CTL-SIZE-RETRO-CITED: cited from CONTRIBUTING.md the planted file must read browsed with the unclassified set '${SR_UWANT% }'; it read '${SR_CC:-nothing}' with '${SR_CU% }'"
  fi

  sr_plant size-retro-reserved reference/README.md
  SR_R="$(sr_classify "$WORK/fx/size-retro-reserved" "$WORK/list.size-retro-reserved.md" "$WORK/list.size-retro-reserved.all")"
  SR_RU="$(sr_uncl "$SR_R")"; SR_RC="$(sr_classof "$SR_R" reference/README.md)"
  if [ "$SR_RC" = "browsed" ] && [ "$SR_RU" = "$SR_UWANT" ]; then
    PASS "CTL-SIZE-RETRO-RESERVED: the same body at a reserved name, named by nothing, reads browsed, and the unclassified set is the record's own (${SR_RU% })"
  else
    FAIL "CTL-SIZE-RETRO-RESERVED: at a reserved name the planted file must read browsed with the unclassified set '${SR_UWANT% }'; it read '${SR_RC:-nothing}' with '${SR_RU% }'"
  fi
fi

# CTL-SIZE-GROWTH and CTL-SIZE-GROWTH-NO-BASE — the emitter's comparison, driven as a program over a
# fixture with no git history: the classification and rows of a tree at HEAD, against a planted
# base. Neither registers a code; like CTL-B1-WIDE, each grades an output the gate prints. The base
# is planted so that every state the summary can print is printed once — a row raised, a row lowered,
# a row kept, a row new, a row dropped, a file owing a row it does not have, and a row for a file
# under its floor — because a state no arm prints is a state whose label nothing holds.
D="$(ctl_size_mk szgrowth)"
printf 'Read reference/big2.md, reference/big3.md, reference/big4.md and reference/big5.md as well.\n' >> "$D/skills/v/SKILL.md"
printf '# Big two\n\nA document a verb reads on demand.\n' > "$D/reference/big2.md"; ctl_size_pad "$D/reference/big2.md" "$SZ_BIG"
printf '# Big three\n\nA document a verb reads on demand.\n' > "$D/reference/big3.md"; ctl_size_pad "$D/reference/big3.md" "$SZ_BIG"
printf '# Big four\n\nA document a verb reads on demand.\n' > "$D/reference/big4.md"; ctl_size_pad "$D/reference/big4.md" "$SZ_BIG"
printf '# Big five\n\nA document a verb reads on demand.\n' > "$D/reference/big5.md"; ctl_size_pad "$D/reference/big5.md" "$SZ_BIG"
SZG_A="$(( $(wc -c < "$D/agents/a.md") ))"
ctl_size_rows "$D" "$(ctl_size_row "$SZG_A" agents/a.md)" "$(ctl_size_row "$SZ_BIGROW" reference/big.md)" \
  "$(ctl_size_row "$SZ_BIGROW" reference/big2.md)" "$(ctl_size_row "$SZ_BIGROW" reference/big4.md)" "$(ctl_size_row "$SZ_BIGROW" reference/big5.md)"
printf '%s\t%s\n' "$(( SZ_BIGROW - 50 ))" reference/big.md "$(( SZ_BIGROW + 50 ))" reference/big4.md \
  "$SZ_BIGROW" reference/big5.md "$SZ_BIGROW" reference/gone.md > "$WORK/szg.brows"
printf '%s\t%s\n' "$(( SZ_BIG - 10 ))" reference/big.md "$(( SZ_BIG + 10 ))" reference/big4.md "$SZ_BIG" reference/big5.md > "$WORK/szg.bsizes"
ch_list_dir "$D" > "$WORK/list.szg.md"; ch_list_f_dir "$D" > "$WORK/list.szg.all"
ch_size_list "$D" "$WORK/list.szg.md" > "$WORK/szg.md"
ch_classify "$D" "$WORK/szg.md" "$WORK/list.szg.all" > "$WORK/szg.cls"
ch_fence "$D/$CH_SIZE_DOC" "$CH_SIZE_TAG" > "$WORK/szg.rows"
szg_run() {  # szg_run <base> <read> <fence> — growth.awk over that fixture, as the emitter drives it
  awk -v HEADSHA=fixture -v BASE="$1" -v BASESHA=fixture -v BREAD="$2" -v BFENCE="$3" \
    -v CFILE="$WORK/szg.cls" -v RFILE="$WORK/szg.rows" -v BFILE="$WORK/szg.brows" -v SFILE="$WORK/szg.bsizes" \
    -f "$WORK/growth.awk" "$WORK/szg.cls" "$WORK/szg.rows" "$WORK/szg.brows" "$WORK/szg.bsizes"
}
szg_has() { CTL_SZG_WANT="$2" awk '{ $1 = $1 } $0 == ENVIRON["CTL_SZG_WANT"] { n++ } END { print n + 0 }' <<<"$1"; }
O="$(szg_run v0.0.1 1 1)"
SZG_R="$(szg_has "$O" "raised $SZ_BIG $(( SZ_BIG - 10 )) 10 $SZ_BIGROW $(( SZ_BIGROW - 50 )) 50 $SZ_BIGROW reference/big.md")"
SZG_N="$(szg_has "$O" "new $SZ_BIG - - $SZ_BIGROW - - $SZ_BIGROW reference/big2.md")"
SZG_O="$(szg_has "$O" "owed $SZ_BIG - - - - - $SZ_BIGROW reference/big3.md")"
SZG_D="$(szg_has "$O" "dropped - - - - $SZ_BIGROW - - reference/gone.md")"
SZG_W="$(szg_has "$O" "lowered $SZ_BIG $(( SZ_BIG + 10 )) -10 $SZ_BIGROW $(( SZ_BIGROW + 50 )) -50 $SZ_BIGROW reference/big4.md")"
SZG_K="$(szg_has "$O" "kept $SZ_BIG $SZ_BIG 0 $SZ_BIGROW $SZ_BIGROW 0 $SZ_BIGROW reference/big5.md")"
SZG_U1="$(szg_has "$O" "unowed $SZG_A - - $SZG_A - - - agents/a.md (below-floor)")"
SZG_S="$(szg_has "$O" "# rows at HEAD 5, at the base 4 — new 1, raised 1, lowered 1, kept 1, dropped 1; owed without a row 1; unowed rows 1")"
SZG_L="$(awk '$1 !~ /^#/ { n++ } END { print n + 0 }' <<<"$O")"
if [ "$SZG_R" -eq 1 ] && [ "$SZG_W" -eq 1 ] && [ "$SZG_K" -eq 1 ] && [ "$SZG_N" -eq 1 ] && [ "$SZG_D" -eq 1 ] && [ "$SZG_O" -eq 1 ] && [ "$SZG_U1" -eq 1 ] && [ "$SZG_S" -eq 1 ] && [ "$SZG_L" -eq 7 ]; then
  PASS "CTL-SIZE-GROWTH: against a base whose fence held one row lower, one higher, one equal and one for a file since removed, the summary prints a raised, a lowered and a kept row each with its growth, its move and its re-pin value, a new row, a dropped row, a file owing a row with the row to write, and a row for a file under its floor with that reason — each once, with nothing else, and a summary line that counts all seven"
else
  FAIL "CTL-SIZE-GROWTH: the summary must print one raised, one lowered, one kept, one new, one dropped, one owed and one unowed (below-floor) line with their values and a summary counting them, and nothing else; it printed raised $SZG_R, lowered $SZG_W, kept $SZG_K, new $SZG_N, dropped $SZG_D, owed $SZG_O, unowed $SZG_U1, summary $SZG_S, over $SZG_L table line(s): $(tr '\n' ';' <<<"$O")"
fi
SZG_C="$(szg_run '' 1 1)"
SZG_B="$(szg_run v0.0.1 1 0)"
SZG_CC="$(awk 'index($0, "NOT-EVALUATED — no release tag reachable from HEAD; fetch tags") { n++ } END { print n + 0 }' <<<"$SZG_C")"
SZG_CB="$(awk 'index($0, "carries no size fence") || index($0, "every row is new") || $1 == "new" { n++ } END { print n + 0 }' <<<"$SZG_C")"
SZG_BB="$(awk 'index($0, "carries no size fence: every row is new") { n++ } END { print n + 0 }' <<<"$SZG_B")"
SZG_U="$(szg_run v0.0.1 0 1 | awk 'index($0, "NOT-EVALUATED — no release tag reachable from HEAD; fetch tags") { n++ } END { print n + 0 }')"
if [ "$SZG_CC" -eq 1 ] && [ "$SZG_CB" -eq 0 ] && [ "$SZG_BB" -eq 1 ] && [ "$SZG_U" -eq 1 ]; then
  PASS "CTL-SIZE-GROWTH-NO-BASE: with no base the header says NOT-EVALUATED and asks for the tags, and neither the seeding wording nor a new row is printed; a base that could not be read reads the same; and a base read and carrying no fence is the only state that prints the seeding wording — the three states are three, and the third never reads as the second"
else
  FAIL "CTL-SIZE-GROWTH-NO-BASE: no base must print the NOT-EVALUATED header ($SZG_CC) and no seeding wording or new row ($SZG_CB), an unread base the same header ($SZG_U), and only a read base with no fence the seeding wording ($SZG_BB)"
fi

# The first-verb read. Each arm sets the fixture's first-verb file, CHARTER.md, to a size around the
# real CH_FIRST_READ_CEILING — not a constant of the fixture's own — and gives it a row beside the
# base's. The rule finds that file by its class, so its name is never the charter's. The row is held
# EQUAL to the constant, so a row that differs from it fails in either direction, and a row equal to
# it is the lookalike. The constant is read in base ten here for the reason arm CTL-SIZE-PARAMS
# gives: size.awk reads a leading zero as decimal, and bash's arithmetic, left to itself, as octal.
# A constant that is not a whole number is left as written, for the size group's K0 to report.
ctl_size_charter() {  # ctl_size_charter <name> <bytes> <ceiling> — the base, the first-verb file at <bytes>, its row at <ceiling>
  local d
  d="$(ctl_size_mk "$1")"
  ctl_size_pad "$d/CHARTER.md" "$2"
  ctl_size_rows "$d" "$(ctl_size_row "$3" CHARTER.md)" "$(ctl_size_row "$SZ_BIGROW" reference/big.md)"
  printf '%s\n' "$d"
}
case "$CH_FIRST_READ_CEILING" in
  ''|*[!0-9]*) SZ_FR="$CH_FIRST_READ_CEILING" ;;
  *)           SZ_FR=$(( 10#$CH_FIRST_READ_CEILING )) ;;
esac
D="$(ctl_size_charter szoverconst "$(( SZ_FR + 1 ))" "$SZ_FR")"
O="$(ctl_size_scan "$D")"
ctl_mustfire "CTL-SIZE-OVER-CONSTANT" "${CH_SIZE_LETTER}6" "$O" "the first-verb file one byte over the constant, its row equal to the constant — the over-its-row code fires beside it, and this arm counts the constant's" 1

D="$(ctl_size_charter szatconst "$SZ_FR" "$SZ_FR")"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-AT-CONSTANT" "$O" "the first-verb file at exactly the constant, its row equal to it" "${CH_SIZE_LETTER}6" "${CH_SIZE_LETTER}1" "${CH_SIZE_LETTER}7"

D="$(ctl_size_charter szrowabove "$SZ_FR" "$(( SZ_FR + 1 ))")"
O="$(ctl_size_scan "$D")"
ctl_h_solely "CTL-SIZE-ROW-ABOVE-CONSTANT" "$O" "${CH_SIZE_LETTER}7" 1 "the first-verb file at the constant, its row one byte above it — a row raised on its own, which neither the file's size nor its row can see"

D="$(ctl_size_charter szrowbelow "$(( SZ_FR - 2000 ))" "$(( SZ_FR - 1000 ))")"
O="$(ctl_size_scan "$D")"
ctl_h_solely "CTL-SIZE-ROW-BELOW-CONSTANT" "$O" "${CH_SIZE_LETTER}7" 1 "the first-verb file under the constant, its row under the constant and above the file — a row re-pinned down while the constant stays, after which the row alone would bind"

D="$(ctl_size_charter szrowatconst "$(( SZ_FR - 1000 ))" "$SZ_FR")"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-ROW-AT-CONSTANT" "$O" "the first-verb file under the constant, its row equal to the constant" "${CH_SIZE_LETTER}7" "${CH_SIZE_LETTER}1" "${CH_SIZE_LETTER}6"

D="$(ctl_size_mk szotherrow)"
ctl_size_rows "$D" "$(ctl_size_row "$(( SZ_FR + 1 ))" reference/big.md)"
O="$(ctl_size_scan "$D")"
ctl_size_quiet "CTL-SIZE-OTHER-ROW-ABOVE-CONSTANT" "$O" "an on-demand file's row above the constant — the constant binds the first-read class and no other" "${CH_SIZE_LETTER}7"

# The registered assertion, run over the base fixture with its subject PRESENT. md_flips below shows
# the same call reporting one FAIL once ch_scan_size is removed; this arm is the other half.
SZ_PRESENT="$(md_probe zzq_size_no_such_subject size_assert "$SZ_CLEAN" "$WORK/list.szclean.md" "$WORK/list.szclean.all")"
if [ -n "$SZ_PRESENT" ] && [ "${SZ_PRESENT##* }" = "0" ] && [ "${SZ_PRESENT%% *}" != "0" ]; then
  PASS "CTL-SIZE-MD-PRESENT: with its subject present the registered assertion reports pass=${SZ_PRESENT%% *} fail=${SZ_PRESENT##* } over the base fixture — so the single FAIL that MD[SIZE] requires below is a flip, and not a verdict that fixture already carried"
else
  FAIL "CTL-SIZE-MD-PRESENT: over the base fixture the registered assertion returned '${SZ_PRESENT:-nothing}' rather than passes and no FAIL — MD[SIZE] below would then certify a flip from a state that was never green"
fi

# ═════════════════════════════════════════════════════════════════════════════════
echo
echo "Y — the assertion inventory, derived from this file and checked in both directions"
# ═════════════════════════════════════════════════════════════════════════════════
# The needle is assembled from two pieces so that this scan does not match itself. Without
# that, the search term is its own first hit and the inventory is one member wrong.
Y_MARK="FIND""ING "
Y_DECL="$(awk -v m="$Y_MARK" '
  { s = $0
    while ((i = index(s, m)) > 0) {
      s = substr(s, i + length(m))
      c = s; sub(/[^A-Za-z0-9].*$/, "", c)
      if (c ~ /^[A-Z][0-9]$/) print c
    }
  }' "$SELF" | sort -u)"
Y_SURF="$(sort -u "$SURF_LOG")"
Y_ARM="$(sort -u "$ARM_LOG")"
Y_NDECL="$(grep -c '[^[:space:]]' <<<"$Y_DECL" || true)"
printf '  INVENTORY: %s emittable code(s) derived from this file, %s reported by a group, %s exercised by a must-fire arm.\n' \
  "$Y_NDECL" "$(grep -c '[^[:space:]]' <<<"$Y_SURF" || true)" "$(grep -c '[^[:space:]]' <<<"$Y_ARM" || true)"

if [ "${Y_NDECL:-0}" -eq 0 ]; then
  FAIL "Y0: no emittable finding code was derived from this file's own emission sites — the inventory below would be vacuous, and a green would mean only that nothing was compared"
else
  PASS "Y0: $Y_NDECL emittable code(s) derived from this file's own emission sites rather than held here as a list, so a code added by a later slice enters this inventory automatically"
fi

Y_UNARMED="$(comm -23 <(printf '%s\n' "$Y_DECL") <(printf '%s\n' "$Y_ARM") | grep -c '[^[:space:]]' || true)"
Y_ORPHAN="$(comm -13 <(printf '%s\n' "$Y_DECL") <(printf '%s\n' "$Y_ARM") | grep -c '[^[:space:]]' || true)"
if [ "$Y_UNARMED" -eq 0 ] && [ "$Y_ORPHAN" -eq 0 ]; then
  PASS "Y1: every emittable code has a MUST-FIRE arm behind it and every arm names a code some site can emit — checked in both directions, so neither a code with no arm nor an arm for a code nothing emits can hide"
else
  [ "$Y_UNARMED" -eq 0 ] || FAIL "Y1: code(s) with NO must-fire arm — a check indistinguishable from one that cannot fire: $(comm -23 <(printf '%s\n' "$Y_DECL") <(printf '%s\n' "$Y_ARM") | tr '\n' ' ')"
  [ "$Y_ORPHAN" -eq 0 ] || FAIL "Y1: arm(s) naming a code NO site emits, so the arm is testing for something this file cannot report: $(comm -13 <(printf '%s\n' "$Y_DECL") <(printf '%s\n' "$Y_ARM") | tr '\n' ' ')"
fi

Y_UNREP="$(comm -23 <(printf '%s\n' "$Y_DECL") <(printf '%s\n' "$Y_SURF") | grep -c '[^[:space:]]' || true)"
if [ "$Y_UNREP" -eq 0 ]; then
  PASS "Y2: every emittable code is reported by a group above, so no code can fire into silence"
else
  FAIL "Y2: code(s) emitted by some site but reported by NO group — they would fire and nothing would say so: $(comm -23 <(printf '%s\n' "$Y_DECL") <(printf '%s\n' "$Y_SURF") | tr '\n' ' ')"
fi


# ═════════════════════════════════════════════════════════════════════════════════
# Group PF — no verdict in this file is decided by a pipeline's exit status.
#
# A verdict site whose writer pipes into an early-exiting `grep -q` is a live defect under
# the `pipefail` set at the top of this file, not a style preference: grep -q exits on
# first match, the writer dies on SIGPIPE, and pipefail reports the pipeline as failed
# although the match succeeded. Measured on an unchanged tree in the taxonomy suite before
# it was fixed: 10 red runs in 30, across two arms sharing nothing but the shape.
#
# THIS SUITE ALREADY STATED THE RULE AND DID NOT ASSERT IT. The comment above has_code
# spells the mechanism out in full — the here-string is load-bearing, a pipeline would kill
# the writer with SIGPIPE, pipefail would report the successful match as a failure. It was
# the only one of the five suites then in place carrying that reasoning as prose with no
# standing arm behind it, and prose does not fail a run. This group is that paragraph made executable;
# nothing about the convention changes, only whether it is checked.
#
# The direction matters here for the same reason it does elsewhere. This suite routes its
# code checks through one has_code() helper, and its callers include the INVERTED form —
# `if has_code …; then FAIL` — where a spurious non-zero resolves toward the quiet answer:
# the finding goes unreported and the arm records a pass on a state that carries it. A
# false RED costs a re-run and announces itself; this direction announces nothing.
#
# This suite sources nothing, so its scan set is correctly this file alone.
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
    PASS "PF1: ${PF_GOOD} here-string grep -q site(s) in this file, 0 of them pipelines — no verdict here, and none of the arms routed through has_code, can be flipped by a SIGPIPE race under pipefail. The sensitivity arm fired (${PF_GOOD} > 0), so the zero is a measurement rather than an empty scan"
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
# carries 2 of them. A guard installed only where the defect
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
#   A0 and the ctl_mustnot wrapper (whose id is the runtime $label) both call has_code
#   as their condition: an absent has_code exits 127 and lands on the PASS limb
MD_LEGACY='A0 $label'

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

# ── REGISTERED ASSERTIONS, AND WHAT IS NOT REGISTERED. md_flips re-runs a registered assertion
# with its subject removed and requires exactly one FAIL and no PASS. What is registered: group
# H's h_assert, over ch_scan_h, and group J's j_assert, over ch_scan_j — in each, the function that
# drives its extractor. Each is probed over the conformant fixture its own control arms built,
# where it passes — arms CTL-H-MD-PRESENT and CTL-J-MD-PRESENT are that half — so what is
# certified is a flip, and not a verdict that was already red. The size group's
# size_assert is registered the same way, over ch_scan_size and that group's base fixture, where arm
# CTL-SIZE-MD-PRESENT is the other half. The declared
# residual in MD2 is still this suite's registration queue: every entry that leaves it gains an
# MD[...] arm here in the same edit, and an entry cannot leave it until its assertion is
# remediated, because an oracle asked to certify a still-blind assertion turns the suite red for
# a defect it is reporting rather than causing.
# The vacuity half of the exit rule is registered as well: ch_vacuity_rc is the subject whose
# removal must flip ctl_vac_declared, the function arm CTL-VACUITY-DECLARED runs above, over the
# declaration this file ships, where it passes. With ch_vacuity_rc removed the arm reads status 127
# and reports its subject absent, so what is certified is again a flip. The exit rule's own call
# to it is outside md_flips, which re-runs an assertion and not the run's status; an absent
# ch_vacuity_rc there exits 127 and sets the status to 1.
#
# ── CLAUSE 6 OPT-OUT, DECLARED RATHER THAN LEFT SILENT ───────────────────────────
# WHAT IS OPTED OUT. The subjects group H reads that are FILES AND LISTINGS, not shell functions,
# and so cannot be `unset -f`: the charter that carries the enumeration, the map that carries the
# row, the listing of the tree, and — for arms CTL-H-RETRO and CTL-H5-RETRO — the blobs and the
# tree listing of a revision. REASON: each is the INPUT UNDER TEST, so its removal is a
# degenerate POPULATION rather than a degenerate SUBJECT, and md_flips has nothing to remove.
# COMPENSATING POSITIVE CONTROLS: H0 FAILs when any of them is absent or empty. Arms CTL-H0-NODOC
# and CTL-H0-NOMAP remove the charter and the map; CTL-H0-HEAD, CTL-H0-FENCE, CTL-H0-NODE and
# CTL-H0-ROW remove the heading, the fence, the node and the row from inside them; CTL-H0-ENUM
# and CTL-H0-DIR empty the enumeration and the listing; and CTL-H0-WHOLE requires that red to be
# the only finding printed. Both -RETRO arms FAIL loudly rather than skipping when their revision
# is unreachable. And every must-not-fire H arm requires the exact entry counts its fixture
# plants, so an input that vanished reads red there and not quiet. The H control arms themselves
# stand on the ground the class-C value-token arms record above: their subject is an awk program
# inside the GENERATED h.awk, which `unset -f` cannot remove, or — for the arms that drive
# h_assert or a lister — a shell function that an arm written inline cannot hand to md_flips,
# which re-runs a function. What compensates is the mutation of its own subject each arm was
# observed red under, recorded with the change that added the arm.
# Group J's subjects that are files are opted out on the same ground — the declaring document, its
# fence and every surface a row names are the INPUT UNDER TEST. Its CTL-J0 arms remove the fence, a
# row's field, a site row, an anchor, a group and a list in turn and require each to fail; and every
# must-not-fire J arm requires the exact denominators its fixture plants.
md_flips ch_scan_h 'H' h_assert "$H_CLEAN" "$WORK/list.hclean"
md_flips ch_vacuity_rc 'VACUITY' ctl_vac_declared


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
md_flips ch_scan_j 'J' j_assert "$J_CLEAN" "$WORK/list.jclean"
md_flips ch_scan_size 'SIZE' size_assert "$SZ_CLEAN" "$WORK/list.szclean.md" "$WORK/list.szclean.all"

echo
printf 'Result: \033[1;32m%d passed\033[0m, \033[1;31m%d failed\033[0m, \033[1;33m%d skipped\033[0m, \033[1;36m%d vacuous\033[0m\n' \
  "$pass" "$fail" "$skip" "$vacuous"
# THE CLASS SUMMARY LINES. Every one is printed by summary_line, in the measurement state its own
# class decided above, so that under no measurement a line carries the cause and no counter, and a
# counter printed beside a comparison that was not made never reads as a measured zero. Class D's
# and group G's lines go through d_lines and g_lines, which arms CTL-SUMMARY-D0 and CTL-SUMMARY-G0
# drive from their empty fixtures.
# Class A's state: its extractor reported no A0 and its DENOM line read at least one file, so an
# extractor that printed nothing reads as unmeasured rather than as a row of zeros.
if has_code "$A_OUT" A0; then A_STATE=unmeasured
elif [ "${A_NFILE:-0}" -gt 0 ]; then A_STATE=measured
else A_STATE=unmeasured; fi
summary_line 'CITATION' "$A_STATE" 'the class-A surface came back empty, so no citation was graded' \
  '%s markdown citation(s) read over %s tracked file(s); %s bare where a unique durable home exists.' \
  "$A_NCITE" "$A_NFILE" "$A_NBARE"
# The measurement state B0 decided above.
if [ "$B_SURFACE" -eq 1 ]; then B_STATE=measured; else B_STATE=unmeasured; fi
summary_line 'LOCATOR' "$B_STATE" "the class-B walk could not open ${B_NUNREAD:-unread} of ${B_NFILE:-unread} listed file(s) and read ${B_NLINE:-unread} line(s)" \
  '%s in-scope (bare) path:line locator(s) over %s tracked file(s), %s unreadable and %s line(s) read; %s in either spelling, %s out of scope by declaration.' \
  "$B_NHIT" "$B_NFILE" "$B_NUNREAD" "$B_NLINE" "$B_NWIDE" "$B_NOOS"
# Class C's state, C0's two conditions: a sentence was graded and the fence yielded a row.
if [ "${C_NSENT:-0}" -eq 0 ]; then C_STATE=unmeasured; C_WHY='no sentence was graded'
elif [ "${C_NROW:-0}" -eq 0 ]; then C_STATE=unmeasured; C_WHY="the \`$CH_FENCE_TAG\` fence yielded no row"
else C_STATE=measured; C_WHY=''; fi
summary_line 'COUNT-ASSERTION' "$C_STATE" "$C_WHY" \
  '%s residual site(s) in %s file(s) over %s sentence(s) graded; %s declared row(s).' \
  "$C_NSITE" "$C_NDIRTY" "$C_NSENT" "$C_NROW"
d_lines "$D_OUT" summary
# Class E's state, E0's predicate.
if [ "${E_N0:-0}" -eq 0 ] && [ "${E_NSENT:-0}" -gt 0 ] && [ "${E_NHEAD:-0}" -eq 1 ]; then E_STATE=measured; else E_STATE=unmeasured; fi
summary_line 'OWNED-RULE' "$E_STATE" 'the owned statement has no single home to cite, or the surface came back empty' \
  '%s standing sentence(s) in %s file(s); %s uncited; %s contrary; owner heading %s.' \
  "$E_NSTAND" "$E_NSFILE" "$E_N1" "$E_N2" "$E_NHEAD"
# The measurement state class F decided above.
if [ "$F_MEASURED" -eq 1 ]; then F_STATE=measured; else F_STATE=unmeasured; fi
summary_line 'SHORT-CIRCUIT' "$F_STATE" "$F_WHY" \
  '%s pipe(s) lexed over %s shell file(s) and %s run value(s) in %s workflow file(s); %s into a reader that can stop before EOF.' \
  "$F_NPIPE" "$F_NSH" "$F_NRUN" "$F_NWF" "$F_NHIT"
g_lines "$G_OUT" summary
# The measurement state group H decided above.
if [ "$H_MEASURED" -eq 1 ]; then H_STATE=measured; else H_STATE=unmeasured; fi
summary_line 'REFERENCE-MAP' "$H_STATE" "$H_WHY" \
  '%s entr(ies) enumerated for %s/ in %s against %s in the tree; %s in the tree and not enumerated, %s enumerated and not in the tree, %s unread line(s), %s map row(s) without the citation, %s entr(ies) named in the map row.' \
  "$H_NENUM" "$CH_H_DIR" "$CH_H_DOC" "$H_NDISK" "$H_N1" "$H_N2" "$H_N3" "$H_N4" "$H_N5"
# Class I's three states: unmeasured, empty, and counted.
if [ "$(awk '$1 == "DENOM" { n++ } END { print n + 0 }' <<<"$I_OUT")" -ne 1 ]; then I_STATE=unmeasured; I_WHY='the register scan read no record file or did not run'
elif [ "$(n_code "$I_OUT" I0)" -ne 0 ]; then I_STATE=unmeasured; I_WHY='the register scan read no record file or did not run'
elif [ "${I_NROW:-0}" -eq 0 ] && [ "${I_NABOVE:-0}" -eq 0 ]; then I_STATE=vacuous; I_WHY="no row in the register and no record above the floor at $I_FLOOR"
else I_STATE=measured; I_WHY=''; fi
summary_line 'NUMBER-REGISTER' "$I_STATE" "$I_WHY" \
  '%s row(s) and %s record(s) above the floor at %s; %s number(s) taken twice, %s record(s) not named by their row, %s row(s) out of sequence or malformed; %s held, %s spent.' \
  "$I_NROW" "$I_NABOVE" "$I_FLOOR" "$(n_code "$I_OUT" I1)" "$(n_code "$I_OUT" I2)" "$(n_code "$I_OUT" I3)" "$I_NHELD" "$I_NSPENT"
# Class J's line, in the measurement state its verdict function decided: every id read, some
# withheld, none read, or unmeasured. A reading that withheld some ids is measured over the ids it
# read and names the withheld ones on its line; one that read none carries the cause and no counter.
if [ "$J_MEASURED" -eq 1 ] && [ "$J_NBAD" -eq 0 ]; then
  summary_line 'ENUMERATION-REGISTER' measured '' \
    '%s enumeration(s) in %s row(s) over %s file(s), %s member reading(s) at the owners; %s missing at a site, %s unowned at a site; %s engine file(s) read for an unregistered repeat and %s passed over, %s unregistered repeat(s).' \
    "$J_NID" "$J_NROW" "$J_NFILE" "$J_NMEM" "$J_N1" "$J_N2" "$J_NSCAN" "$J_NPAST" "$J_N3"
elif [ "$J_MEASURED" -eq 1 ] && [ "$J_NREAD" -gt 0 ]; then
  summary_line 'ENUMERATION-REGISTER' measured '' \
    '%s of %s enumeration(s) read, %s NOT-EVALUATED — %s — this is not a clean result. Of those read: %s missing at a site, %s unowned at a site, %s unregistered repeat(s).' \
    "$J_NREAD" "$J_NID" "$J_NBAD" "$J_WHY" "$J_N1" "$J_N2" "$J_N3"
elif [ "$J_MEASURED" -eq 1 ]; then
  summary_line 'ENUMERATION-REGISTER' unmeasured "none of the registered enumerations could be read — $J_WHY" ''
else
  summary_line 'ENUMERATION-REGISTER' unmeasured "$J_WHY" ''
fi
# The measurement state the size group decided above.
if [ "$SZ_MEASURED" -eq 1 ]; then SZ_STATE=measured; else SZ_STATE=unmeasured; fi
summary_line 'SIZE-FENCE' "$SZ_STATE" "$SZ_WHY" \
  '%s tracked markdown file(s) classified, %s unclassified; %s owing a row against %s row(s) declared; %s over a ceiling, %s owed without a row, %s defective row(s), %s row(s) for a file that owes none, %s file(s) classified only by their own row; %s first-read file(s) against the constant %s, %s over it, %s row(s) unequal to it.' \
  "$SZ_NFILE" "$SZ_NUNCL" "$SZ_NOWED" "$SZ_NROW" "$SZ_N1" "$SZ_N2" "$SZ_N3" "$SZ_NUNOWED" "$SZ_N8" "$SZ_NFR" "$CH_FIRST_READ_CEILING" "$SZ_N6" "$SZ_N7"
if [ "$vacuous" -gt 0 ]; then
  printf 'NOTE: %d assertion(s) had an EMPTY POPULATION and proved nothing about this tree: %s. Read each named arm and its own verdict above for what carries it. This line names the vacuous ARMS rather than a compensating group, because the arms that compensate are not always in the group the vacuous arm belongs to, and a hardcoded group here was a claim about a run it had not read.\n' "$vacuous" "${VACUOUS_IDS% }"
fi
rc=0
[ "$fail" -eq 0 ] || rc=1
# A VACUOUS ARM FAILS THE RUN UNLESS IT IS DECLARED. Before this rule the status read fail alone,
# so a run whose populations were all empty exited 0, and the strict-skip pass below could not
# see it either, because VACUOUS() does not append to SKIPPED. The rule is unconditional: it does
# not wait for GUARD_STRICT_SKIPS, and what it excuses is CH_VACUOUS_DECL, beside VACUOUS().
ch_vacuity_rc "$CH_VACUOUS_DECL" || rc=1
# A summary line rendered in a state outside the renderer's set fails the run, so a class that
# handed it a state it does not know cannot print as measured.
[ "$SUMMARY_BAD" -eq 0 ] || rc=1
# STRICT SKIP MODE — a skipped group is a failure unless it is declared. This suite has no
# dependency-gated group, so its declared set is correctly EMPTY and every skip fails.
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
