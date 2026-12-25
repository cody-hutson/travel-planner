#!/usr/bin/env bash
#
# project-traveler-data.sh — the traveller projection: a trip's traveller model, or the
# travellers' placed answers where no model is on file, with the lines a non-publishable
# `field` row labels left out in the shapes THE GUARANTEE below reaches.
#
# THE SAFEGUARD. ADR-030 § 6 safeguard 7: no dispatched agent that writes a file the site
# build reads receives a passport or documents value. `/trip` runs this script and puts its
# stdout inline in the dispatch prompt of each agent the test in CLAUDE.md § *Dispatching
# agents* admits, so that agent is GIVEN its traveller data with those lines taken out, and
# no file is written anywhere. This script writes nothing.
#
# It is a LIBRARY FIRST and a CLI second, the shape scripts/check-round-trip.sh ships:
# sourcing exposes the pj_* functions without running the dispatch, so
# scripts/test-artifact-schema.sh (group PJ) drives THE SAME functions the verb runs.
#
#   ./scripts/project-traveler-data.sh --data-root <dir> --trip <slug>
#
# ── TWO ROOTS, AND WHY ONLY ONE IS A FLAG ────────────────────────────────────────
# The ENGINE root holds the declaration, reference/data-architecture.md § 5.6, and is this
# script's own parent directory, taken from BASH_SOURCE. It is NOT a flag: the omit set is a
# privacy class, and a flag would let the class be read from a declaration that is not the
# engine's own. `--data-root` roots the POPULATION, the tree whose trips/<slug>/ is read, and
# it is required: the script never resolves a data root itself and reads no pointer file.
#
# ── WHAT IS READ, IN ORDER ───────────────────────────────────────────────────────
#   1. the `publish-contract-values` fence of reference/data-architecture.md § 5.6, for the
#      union of its `field` selectors, whatever each row's artifact scope;
#   2. trips/<slug>/outputs/traveler-model.md where it exists; otherwise the answers
#      scripts/place-traveler-answers.sh places out of the trip's forms and the person records
#      they name, with the declarations its header lists. A line it cannot place is not printed:
#      it goes to stderr, by file and line.
# Nothing else is opened.
#
# ── THE OMIT RULE ────────────────────────────────────────────────────────────────
# SCOPE-BLIND, on purpose: every `field` selector is applied to every input file. ADR-030
# § 5 says an OUT value stays out wherever it is carried, and omitting more than the publish
# guard's five literal (limb, scope) pairs is the fail-safe direction for what an agent sees.
#
# THE GUARANTEE is a criterion, not a list. The projection leaves out every line whose label
# begins with a § 5.6 `field` selector, when that label opens one of these: a list item at
# any indent, once its blockquote markers and ONE list marker are taken off, including
# behind `>` quotes, a `[ ]` or `[x]` task box, or a bracketed mark; a
# paragraph line; an ATX or setext heading, which takes its section with it, save one that
# holds a pipe inside a table run; a table cell, as the TABLE and TABLE ROW sentences below
# read one; or the inside of a one-line HTML comment. This
# holds after the ASCII emphasis and markup the strip class removes, and behind a no-break
# space, and each such line goes together with its continuation, as WHAT A HIT TAKES WITH IT
# below defines continuation, save a hit line that holds a pipe inside a table run, which is
# left out without what continues it. ANY OTHER SHAPE IS NOT READ, AND ITS LINE IS KEPT: the
# residuals are named under WHAT THIS DOES NOT DO. The rules that follow are how the
# criterion is met; where they and it disagree, the criterion is the claim and the
# disagreement is a defect.
#
# A LINE IS A HIT, and is omitted, when its STRIPPED text begins with a selector,
# case-insensitively, optionally followed by a plural `s`, and then by a character that is
# not a letter, or by the end of the line. No trailing `:` is required, so `Passport
# number:`, `Passports held:` and `Passport-country note` are all hits. STRIPPED means:
# leading blockquote markers, whitespace, one list marker, then any run of emphasis
# characters, heading marks (`#`), bracketed marks and `<!--` comment openers, taken off the
# front. A bracket is tested before it is taken off: where its content, stripped the same
# way, begins with a selector, that content is the label, so `[Passport] …`, link text and
# `**[Documents]:**` are hits, and so is an all-capitals mark that opens with a selector;
# any other bracket, `[ ]`, `[x]` and `[OPERATOR-PROVIDED]` among them, is a mark. A TABLE is
# defined as this script reads one: a line whose first character is `|`, once its blockquote
# markers and ONE list marker are taken off, together with the run of such lines around it.
# So `- | Passport number | … |` is a row whose key cell is `Passport number`. A TABLE ROW
# is a hit when its first cell, the key cell, stripped the same way, begins with a selector
# by the whole-word rule a list item follows, so `| Passport number | … |` is a hit in every
# row; or when a later cell holds a label: its text, stripped the same way, begins with a
# selector and either carries a `:`, its text before the colon being the label, or is the
# selector alone. A row with a later cell that begins with a selector but holds no label is a
# hit only as a header row, over a `|---|` delimiter row; any other such row is kept, so
# `| Need | Documents for … |` stays. The first cell of a row with no leading pipe is the
# line's own opening, and the line rule reads it. Every test reads the line with
# a trailing carriage return taken off, a byte-order mark taken off the first line, and each
# no-break space read as a space; what is printed is the line as read. The comparison is a
# substring test, never a regex built from a selector: a selector is corpus text, and one
# carrying a regex metacharacter must not silently become a pattern.
#
# WHAT A HIT TAKES WITH IT depends on the markdown shape it sits in:
#   a HEADING — `#` to `######`, or a paragraph a hit line opens, underlined with `===` or
#     `---` however many lines it runs to — takes its whole section, up to the next heading
#     of the same or a higher level that sits outside a fenced block, at an indent of three
#     or less, and in no deeper blockquote than its own;
#   a TABLE ROW takes itself, and where it is the header row above a `|---|` delimiter row
#     it takes the whole table; a row inside a list item takes that and, as the list item
#     it opens, what any other hit takes, inside another hit's payload too; and a list item
#     a table takes as one of its rows, where it is a hit, still takes what that hit takes;
#   any other hit takes every following line until one of these ends it: a list item at the
#     label's own indent or shallower; a heading no deeper than the label; a blank line, but
#     only when the next line that is not blank is no deeper than the label, so a loose
#     sub-item past a blank line goes too; the closer of a fenced block the label sits
#     inside; and, in the frontmatter, its closing `---`, so every key after a selector
#     key goes with it. So a deeper-indented line goes (a wrapped value, a nested sub-list, a
#     heading nested in the payload, a fenced block it opens, which goes whole), and so does a
#     line no deeper that is not a list item (markdown's lazy continuation). A selector line
#     found inside the payload is taken with it and never raises the indent the payload ends
#     at: it can lower it, so a shallower selector line's own sub-items go too.
# A FENCED BLOCK is read by CommonMark's fence grammar, at any indent: it opens on a run of
# three or more backticks or tildes, except a backtick run whose info string carries a
# backtick, which is an inline code span; it closes only on a run of the opener's own
# character, at least as long as the opener's, with nothing after it but whitespace, or at
# the end of the file. Inside one, a `#` line is a label and never a heading.
# This is WIDER than the publish guard's continuation limb, and a slightly over-broad
# omission is the accepted cost, in three named forms: a heading's section goes whole, kept
# lines in it included; a column header naming the field takes its whole table, the kept
# cells of its other columns included; and a row whose key cell opens with a selector word
# goes, so a needs-table row whose need text opens with it, such as
# `| Documents for insulin pens carried through security | … |`, is left out of what the
# hub is given, while the validator still checks needs against the full model.
#
# WHAT IS LEFT OUT IS NAMED, on stderr, by its place and never by its words: the lines of the
# model, or, with no model on file, the form or record and the heading there. A model of today
# holds no passport and no documents line, and neither do the placed answers, so a line named
# may be somebody's need, worded so that a selector opens it.
#
# KEPT, verbatim: everything else — the frontmatter, so the tolerant-read rule still
# applies; every `entry`-limb entry, `[THIRD-PARTY]` included, with its marks, because the
# hub applies a third-party need as a hard bound. An entry mark is non-publishable because
# its subject could not consent, not because it is identification data, and ADR-006 holds
# its non-publication at every writer. A selector line inside such an entry is still omitted.
#
# ── THE EXIT CODES ───────────────────────────────────────────────────────────────
#   0  projected: one header line naming the source, the selectors and how far leaving them out
#      reaches, then the projected text. stderr then carries the place of each line left out, and,
#      with no model on file, before that what the placement tells the organizer.
#   2  UNDETERMINED, and stdout is EMPTY: the output is buffered and printed only at the
#      end, so nothing partial is ever passed on. One `PJ0: <cause>` line goes to stderr.
#      Every cause below is fail-closed:
#        the declaration is unreadable; the fence yields zero rows; a fence row is not four
#        fields; a row's limb is outside field/entry; ZERO `field` rows (an empty omit set is
#        indistinguishable from a field limb that failed to read — data-architecture § 5.4,
#        "an empty read is not an empty class"); the trip directory is missing; a source
#        exists but is not a readable, non-empty file; a source holds a carriage return that
#        no line feed follows, which would read as fewer lines than it holds; the placement
#        stops, with its own cause and `(PA0)`; a flag is missing, unknown or empty. They are tested in
#        the order the script reaches them, and the first that holds is the one named. A
#        failure this list does not name exits 2 as well, with stdout empty.
#   3  NO SOURCE on file — no traveller model and no travelers/*.md. One header line saying
#      so, and nothing else. A legal state the ideation agent already degrades on.
# `/trip` dispatches only on 0 or 3. On anything else, a status of 127 and a refused run
# included, it dispatches nothing and never passes a source file in the projection's place.
#
# ── WHAT THIS DOES NOT DO, STATED PLAINLY ────────────────────────────────────────
# It decides what an agent is GIVEN, never what the agent OPENS. A dispatched agent keeps
# `Read`, and nothing here takes it away: that it opens none of these files itself is a
# rule its prompt, its dispatch line and CLAUDE.md state — FOLLOWED, NOT ENFORCED. A shape
# outside THE GUARANTEE is not read, and its line is kept. These are examples, not the set:
# a label behind an emoji, a homoglyph or any other non-ASCII character but a no-break
# space; a label behind an HTML tag, an entity or a closed comment, or behind a heading's
# ordinal (`### 1. Passport:`); a camel-case key such as `passportNumber:`, which the
# whole-word rule keeps; a table cell after the first holding a label of more than one word
# and no colon, outside a header row (`| Rowan | Passport number Z123 |`); a label behind a
# second list marker or behind a quote opened inside a list item (`- - Passport number:`,
# `- > Passport number:`), since ONE list marker is taken off; a table row whose
# key cell is empty; a row whose leading pipe sits behind a task box, behind a second list
# marker or behind a quote opened inside a list item (`- [ ] | Passport number | … |`,
# `- - | … |`, `- > | … |`), none of which is a TABLE as defined above; what continues a
# label line that holds a pipe inside a table run — a heading (`## Passport | notes` below a
# `| Passport | … |` header row), a paragraph line or a one-line comment — which prints while
# the line itself is left out;
# and a value written as prose under some other label. They are
# residuals of the model's projection: this criterion names them, and milestone 97's content
# check is their backstop. With no model on file the placement holds such a line back, unless it
# stands inside another question's answer. It does not cover trips/<slug>/trip-context.md or
# trip-log.md, which no § 5.6 row scopes.
#
# ── THE LIFTED FENCE READER, AND ITS DEBT ────────────────────────────────────────
# pj_fence_block is the repository's fenced-block reader, lifted from
# scripts/test-trip-resolution-contract.sh by way of scripts/publish-trip-site.sh's own lift,
# with the same explicit `return 0`. This is the THIRD copy. It is lifted rather than sourced
# because `/trip` never reaches scripts/publish-trip-site.sh through any wrapper (its standing
# clause), and a second label matcher beside the guard's is held to agreement by the suite's
# PJ arms rather than by shared code. Both are debt, named here as the guard names its own.
#
# Bash 3.2 and POSIX awk, every awk under LC_ALL=C: the label match lowercases ASCII only,
# and a selector is ASCII.

set -uo pipefail

PJ_DECL_REL='reference/data-architecture.md'
PJ_DECL_HEADING='### 5.6 The declaration'
PJ_DECL_FENCE='publish-contract-values'
PJ_MODEL_REL='outputs/traveler-model.md'
PJ_PLACER_REL='scripts/place-traveler-answers.sh'

# Lines of the first fenced block carrying <info> inside the section headed <heading>,
# emitted verbatim. The lift named above; the algorithm is unchanged.
pj_fence_block() {  # pj_fence_block <file> <info> <heading>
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
  return 0
}

# The union of the declaration's `field` selectors, one per line, de-duplicated in first-seen
# order. Any degenerate read returns 2, prints nothing on stdout and names its cause on
# stderr; the zero-`field`-rows cause has its own token, `PJ0: zero field rows`, so a control
# can tell "refused for the reason under test" from "broke".
pj_selectors() {   # pj_selectors <declaration-file>
  local decl="${1:-}" rows out rc
  if [ -z "$decl" ] || [ ! -f "$decl" ] || [ ! -r "$decl" ]; then
    printf 'PJ0: the declaration is unreadable\n' >&2
    return 2
  fi
  rows="$(pj_fence_block "$decl" "$PJ_DECL_FENCE" "$PJ_DECL_HEADING")"
  out="$(LC_ALL=C awk '
    { sub(/^[ \t]+/, ""); sub(/[ \t]+$/, "") }
    $0 == "" || substr($0, 1, 1) == "#" { next }
    { rows++ }
    NF != 4 { bad = 1; next }
    $1 != "field" && $1 != "entry" { limb = 1; next }
    $1 == "field" { fields++; if (!seen[$2]++) sel[++n] = $2 }
    END {
      if (rows == 0) exit 3
      if (bad) exit 4
      if (limb) exit 5
      if (fields == 0) exit 6
      for (i = 1; i <= n; i++) print sel[i]
    }' <<<"$rows")"
  rc=$?
  case "$rc" in
    0) ;;
    3) printf 'PJ0: the fence yields zero rows\n' >&2; return 2 ;;
    4) printf 'PJ0: a fence row is not four fields\n' >&2; return 2 ;;
    5) printf 'PJ0: a fence row names a limb outside field and entry\n' >&2; return 2 ;;
    6) printf 'PJ0: zero field rows\n' >&2; return 2 ;;
    *) printf 'PJ0: the fence could not be read (awk exit %s)\n' "$rc" >&2; return 2 ;;
  esac
  if [ -z "$out" ]; then
    printf 'PJ0: zero field rows\n' >&2
    return 2
  fi
  printf '%s\n' "$out"
  return 0
}

# One file, projected: every line the omit rule above takes is left out, every other line is
# printed verbatim. <selectors> is pj_selectors' output, one per line. An empty selector set
# is refused, never read as "omit nothing". `-` is standard input: the placed answers, whose
# files the placement has already tested. With `numbers` after them, what is printed of each line
# kept is its number.
pj_project_file() {   # pj_project_file <selectors> <file|-> [numbers]
  local sel="${1:-}" f="${2:-}"
  if [ -z "$sel" ]; then
    printf 'PJ0: no selector was given, so nothing would be omitted\n' >&2
    return 2
  fi
  if [ "$f" != - ] && { [ -z "$f" ] || [ ! -f "$f" ] || [ ! -r "$f" ]; }; then
    printf 'PJ0: a source is not a readable file\n' >&2
    return 2
  fi
  # A carriage return that no line feed follows: the reader below would take the file as
  # fewer lines than it holds, and could not find a label in it. Refused, never read.
  if [ "$f" != - ] && LC_ALL=C awk 'index(substr($0, 1, length($0) - 1), "\r") { f = 1; exit } END { exit !f }' "$f"; then
    printf 'PJ0: a source holds a carriage return with no line feed after it\n' >&2
    return 2
  fi
  if [ "$f" != - ] && [ "$(LC_ALL=C tail -c 1 "$f")" = "$(printf '\r')" ]; then
    printf 'PJ0: a source holds a carriage return with no line feed after it\n' >&2
    return 2
  fi
  PJ_SEL="$sel" PJ_NUMBERS="${3:-}" LC_ALL=C awk '
    BEGIN {
      k = split(ENVIRON["PJ_SEL"], raw, "\n")
      for (i = 1; i <= k; i++) if (raw[i] != "") sel[++m] = tolower(raw[i])
      if (m == 0) exit 2
      NB = "\302\240"; BOM = "\357\273\277"
    }
    # The line every test reads: a trailing carriage return off, a byte-order mark off the
    # first line, and each no-break space read as a space. What is printed is $0, as read.
    function norm(s,   i) {
      sub(/\r$/, "", s)
      if (NR == 1 && substr(s, 1, 3) == BOM) s = substr(s, 4)
      while ((i = index(s, NB)) > 0) s = substr(s, 1, i - 1) " " substr(s, i + 2)
      return s
    }
    # The line with any blockquote markers taken off its front; qd is left holding how many.
    function unquote(s) {
      qd = 0
      while (match(s, /^[ \t]*>/)) { s = substr(s, RLENGTH + 1); sub(/^ /, "", s); qd++ }
      return s
    }
    # Indent width of an unquoted line; a tab advances to the next multiple of four.
    function width(s,   i, c, w) {
      w = 0
      for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c == " ") w++
        else if (c == "\t") w = w + 4 - (w % 4)
        else break
      }
      return w
    }
    function blank(s) { return s ~ /^[ \t]*$/ }
    function item(s) { return s ~ /^[ \t]*([-*+]|[0-9]+[.)])([ \t]|$)/ }
    # A list item holding a table row: one list marker, then a pipe. RLENGTH is left at that
    # pipe, so the row is what follows the marker.
    function lrow(s) { return match(s, /^[ \t]*([-*+]|[0-9]+[.)])[ \t]+\|/) }
    # The level of a `#` heading, 0 for any other line.
    function hlevel(s) {
      if (!match(s, /^[ \t]*#+([ \t]|$)/)) return 0
      s = substr(s, 1, RLENGTH); gsub(/[^#]/, "", s)
      return length(s)
    }
    # A setext underline: a run of `=` or of `-` alone on its line.
    function setext(s) { return s ~ /^[ \t]*(=+|-+)[ \t]*$/ }
    # A fence opener: after the indent, a run of three or more backticks or tildes, where a
    # backtick run carries no backtick in its info string (that line opens an inline code
    # span). Returns the length of the run, or 0, and leaves its character in fc.
    function fenceopen(s,   n) {
      sub(/^[ \t]+/, "", s); fc = substr(s, 1, 1)
      if (fc != "`" && fc != "~") return 0
      n = 1; while (substr(s, n + 1, 1) == fc) n++
      if (n < 3) return 0
      if (fc == "`" && index(substr(s, n + 1), "`")) return 0
      return n
    }
    # The closer of the open fence: a run of the character that opened it, at least as long
    # as the opening run, with nothing after it but whitespace.
    function fenceclose(s,   n) {
      sub(/^[ \t]+/, "", s)
      n = 0; while (substr(s, n + 1, 1) == fch) n++
      return n >= flen && substr(s, n + 1) ~ /^[ \t]*$/
    }
    # A table delimiter row, such as |---|:--:|.
    function delimrow(s) { return s ~ /^[ \t]*[|: \t-]+$/ && index(s, "|") && index(s, "-") }
    function cut(s,   r, b) {
      sub(/^[ \t]+/, "", s)
      if (match(s, /^([-*+]|[0-9]+[.)])([ \t]+|$)/)) s = substr(s, RLENGTH + 1)
      while (1) {
        if (match(s, /^[*_`~# \t]+/)) { s = substr(s, RLENGTH + 1); continue }
        # A bracket is tested as a label before it is taken off as a mark: one whose content
        # opens with a selector is that label.
        if (match(s, /^\[[^]]*\]/)) {
          r = RLENGTH; b = cut(substr(s, 2, r - 2))
          if (opens(b)) return b
          s = substr(s, r + 1); continue
        }
        if (substr(s, 1, 4) == "<!--") { s = substr(s, 5); continue }
        break
      }
      return s
    }
    function opens(t,   i, n, c) {
      t = tolower(t)
      for (i = 1; i <= m; i++) {
        n = length(sel[i])
        if (substr(t, 1, n) != sel[i]) continue
        c = substr(t, n + 1, 1)
        if (c == "s") c = substr(t, n + 2, 1)
        if (c == "" || c !~ /[a-z]/) return 1
      }
      return 0
    }
    # A table cell after the first holds a label when it opens with a selector and either
    # carries a `:`, so that its text before the colon is the label, or holds the selector
    # alone.
    function cellhit(t,   i, r) {
      if (!opens(t)) return 0
      if (index(t, ":")) return 1
      r = tolower(t); gsub(/[*_`~ \t]/, "", r)
      for (i = 1; i <= m; i++) if (r == sel[i] || r == sel[i] "s") return 1
      return 0
    }
    # A hit: the stripped line opens with a selector, or, where it holds a `|`, the first cell
    # opens with one, as a list item does, or a later cell holds a label. Past a leading pipe,
    # which may follow one list marker, the first cell is the second field of the split; with
    # none, the line rule has read it.
    function label(u,   s, k, i, j, cell) {
      if (opens(cut(u))) return 1
      if (!index(u, "|")) return 0
      s = u; gsub(/\\\|/, "", s)
      if (lrow(s)) s = substr(s, RLENGTH)
      k = split(s, cell, "|")
      j = (cell[1] ~ /^[ \t]*$/) ? 2 : 1
      if (j <= k && opens(cut(cell[j]))) return 1
      for (i = j + 1; i <= k; i++) if (cellhit(cut(cell[i]))) return 1
      return 0
    }
    # A row with a cell that opens with a selector, a label or not: the header row of a
    # table when the line after it is a delimiter row.
    function hrow(u,   s, k, i, cell) {
      if (!index(u, "|")) return 0
      s = u; gsub(/\\\|/, "", s)
      k = split(s, cell, "|")
      for (i = 1; i <= k; i++) if (opens(cut(cell[i]))) return 1
      return 0
    }
    {
      t = norm($0); u = unquote(t); line = ENVIRON["PJ_NUMBERS"] == "" ? $0 : NR
      infm = fm; inf = fence; opened = 0; closed = 0
      if (NR == 1 && t == "---") fm = 1
      else if (fm) { if (t == "---") fm = 0 }
      else if (!fence && (fl = fenceopen(u)) > 0) { fence = 1; fch = fc; flen = fl; opened = 1 }
      else if (fence && fenceclose(u)) { fence = 0; closed = 1 }
      # A fenced block opened inside a payload is literal text: it goes whole, closer included.
      if (payf) { if (closed) payf = 0; next }
      # Blank lines inside a payload wait for the next line that is not blank: deeper, and
      # the payload goes on past them; no deeper, and they ended it.
      if (pend) {
        if (blank(u)) { pbuf = pbuf line "\n"; next }
        pend = 0
        if (width(u) > at) pbuf = ""
        else { printf "%s", pbuf; pbuf = ""; taking = 0 }
      }
      # A table: after a header-row hit its delimiter row and every row below it go.
      # A list item a table takes as a row, when it is a hit, still opens its own payload.
      if (tbl && !blank(u) && index(u, "|") && !inf && !infm && item(u) && label(u)) {
        w = width(u); if (taking != 1 || w < at) at = w; taking = 1; hitf = 0; para = 0; hq = qd
      }
      if (tbl) { if (!blank(u) && index(u, "|")) next; tbl = 0 }
      if (thd) { thd = 0; if (delimrow(u)) { tbl = 1; next } }
      # A row held for the line after it: over a delimiter row it is a header row, and its
      # table goes; over anything else it is printed.
      if (thc) { thc = 0; if (delimrow(u)) { tbl = 1; next }; print hold }
      # A heading hit: its section, up to a heading of the same or a higher level, at no
      # deeper blockquote than its own.
      if (taking == 2) {
        lv = hlevel(u)
        if (inf || infm || lv == 0 || lv > lvl || width(u) > 3 || qd > sq) next
        taking = 0
      }
      # para: the payload is still the paragraph a paragraph-line hit opened, so a setext
      # underline makes it a heading. A blank line or a list item ends that paragraph. A row
      # inside a list item that the payload reaches arms the delimiter check, so its table goes.
      if (taking == 1) {
        if (para && item(u)) para = 0
        if (infm && t == "---") taking = 0
        else if (hitf && closed) taking = 0
        else if (blank(u)) { pend = 1; pbuf = line "\n"; para = 0; next }
        else if (para && setext(u)) { taking = 2; lvl = index(u, "=") ? 1 : 2; sq = hq; next }
        else if (!inf && !infm && hlevel(u) > 0 && width(u) <= at) taking = 0
        else if (!inf && !infm && lrow(u) && label(u)) { w = width(u); if (w < at) at = w; thd = 1; next }
        else if (label(u)) { w = width(u); if (w < at) at = w; if (opened) payf = 1; next }
        else if (infm || width(u) > at || !item(u)) { if (opened) payf = 1; next }
        else taking = 0
      }
      if (label(u)) {
        if (!inf && !infm && hlevel(u) > 0) { taking = 2; lvl = hlevel(u); sq = qd; next }
        if (!inf && !infm && u ~ /^[ \t]*\|/) { thd = 1; next }
        # A row inside a list item: over a delimiter row its table goes, and otherwise the
        # payload of its list item, as below.
        if (!inf && !infm && lrow(u)) thd = 1
        taking = 1; at = width(u); hitf = inf; para = !inf && !infm && !item(u); hq = qd
        if (opened) payf = 1
        next
      }
      # A row with a cell that opens with a selector but holds no label waits for the line
      # after it, which decides whether it is a header row.
      if (!inf && !infm && hrow(u)) { hold = line; thc = 1; next }
      print line
    }
    END { if (pend) printf "%s", pbuf; if (thc) print hold }' "$f"
}

# What the operator is told of the lines left out: their places, as WHAT IS LEFT OUT IS NAMED above
# has them. The text is on standard input; <name> is the file it was read from, or `-` for the placed
# answers, whose own comments and headings say where each stands. Nothing is printed for none.
pj_left_out() {   # pj_left_out <selectors> <name|-> <labels, comma-separated>
  local text kept
  text="$(cat)"
  kept="$(printf '%s\n' "$text" | pj_project_file "$1" - numbers)" || return 2
  printf '%s\n' "$text" | PJ_KEPT="$kept" PJ_NAME="$2" PJ_LABELS="$3" LC_ALL=C awk '
    BEGIN {
      n = split(ENVIRON["PJ_KEPT"], raw, "\n"); for (i = 1; i <= n; i++) kept[raw[i]] = 1
      name = ENVIRON["PJ_NAME"]; labels = ENVIRON["PJ_LABELS"]; gsub(/,/, ", ", labels)
    }
    function told(place, i) {
      if (!(place in said)) { order[++places] = place; said[place] = i; last[place] = i; return }
      if (i == last[place] + 1) sub(/(-[0-9]+)?$/, "-" i, said[place]); else said[place] = said[place] ", " i
      last[place] = i
    }
    name == "-" && /^<!-- answers of / { form = $4; sub(/,$/, "", form); next }
    name == "-" && /^<!-- person record: / { record = match($0, /people\/[^ ]*, below/) ? substr($0, RSTART, RLENGTH - 7) : ""; next }
    name == "-" && /^## .* \((trip form|saved record)\)$/ {
      file = /\(saved record\)$/ ? record : form; head = substr($0, 4); sub(/ \([^()]*\)$/, "", head)
    }
    !(NR in kept) && /[^ \t\r]/ { if (name == "-") count[file "\n  under " head]++; else told(name, NR) }
    END {
      for (p in count) { order[++places] = p; said[p] = "" }
      if (!places) exit
      print "Left out of what the planning agent is given, because a line, a cell or a column there opens with one of the words " labels ". What it says is not shown here."
      for (i = 1; i <= places; i++) {
        p = order[i]
        print (name == "-" ? p : p "\n  line " said[p]) ": if planning should know any of it, say it again so that it opens with none of those words, " (name == "-" ? "in the same place." : "in the form or saved record it comes from, or to /trip-record travelers where you gave it. Then rebuild.")
      }
    }'
}

pj_header() {   # pj_header <source> <selectors, comma-separated>
  printf '<!-- projection: source=%s; left out: each line whose label begins with %s, in the shapes the criterion in the header of scripts/project-traveler-data.sh reaches, and what continues it. A value written any other way can still be here; generated by scripts/project-traveler-data.sh -->\n' "$1" "$2"
}

# A trip's projection: the source choice, the header, and the buffered output. Prints
# nothing on stdout unless it returns 0 or 3. <data-root> holds people/; left off, it is the
# directory whose trips/ holds <trip-dir>.
pj_project_trip() {   # pj_project_trip <declaration-file> <trip-dir> [<data-root>]
  local decl="${1:-}" trip="${2:-}" sel rc part told f names root
  sel="$(pj_selectors "$decl")"
  rc=$?
  if [ "$rc" -ne 0 ]; then
    return 2
  fi
  if [ -z "$sel" ]; then
    printf 'PJ0: zero field rows\n' >&2
    return 2
  fi
  names="$(LC_ALL=C awk 'NF { printf "%s%s", (n++ ? "," : ""), $0 }' <<<"$sel")"
  if [ -z "$trip" ] || [ ! -d "$trip" ]; then
    printf 'PJ0: the trip directory does not exist\n' >&2
    return 2
  fi
  f="$trip/$PJ_MODEL_REL"
  if [ -e "$f" ] || [ -L "$f" ]; then
    if [ ! -f "$f" ] || [ ! -r "$f" ] || [ ! -s "$f" ]; then
      printf 'PJ0: the traveller model exists but is not a readable, non-empty file\n' >&2
      return 2
    fi
    part="$(pj_project_file "$sel" "$f")"
    rc=$?
    if [ "$rc" -ne 0 ] || ! pj_left_out "$sel" "$PJ_MODEL_REL" "$names" < "$f" >&2; then
      return 2
    fi
    pj_header "$PJ_MODEL_REL" "$names"
    printf '%s\n' "$part"
    return 0
  fi
  # No model on file: the placed answers stand in for it, and no form is printed (ADR-061,
  # Decision 8). They pass through the omit rule too, so nothing it left out before comes back.
  root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  # shellcheck source=place-traveler-answers.sh
  if ! . "$root/$PJ_PLACER_REL"; then
    printf 'PJ0: %s could not be read\n' "$PJ_PLACER_REL" >&2
    return 2
  fi
  pa_place_trip "$root" "$trip" "${3:-${trip%/trips/*}}"
  rc=$?
  if [ "$rc" -eq 0 ]; then
    if ! part="$(printf '%s\n' "$PA_OUT" | pj_project_file "$sel" -)" ||
      ! told="$(printf '%s\n' "$PA_OUT" | pj_left_out "$sel" - "$names")"; then
      rc=2
    elif [ -n "$told" ]; then
      # The placement speaks of what it held back itself. Where this script leaves something out, a
      # report that nothing was held back, or passport answers alone, is not true of the whole.
      case "$PA_REPORT" in 'Nothing was held back, '*|'Only passport answers were held back, '*) PA_REPORT="${PA_REPORT#*person record(s).}" ;; esac
      PA_REPORT="${PA_REPORT#$'\n'}"
      PA_REPORT="$PA_REPORT${PA_REPORT:+$'\n'}$told"
    fi
  fi
  printf '%s\n' "$PA_REPORT" >&2
  case "$rc" in
    0) ;;
    3)
      printf '<!-- projection: source=none; no traveller model and no traveller file is on file; generated by scripts/project-traveler-data.sh -->\n'
      return 3
      ;;
    *) return 2 ;;
  esac
  pj_header 'travelers/*.md and the person records they name, as answers (no traveller model on file)' "$names"
  printf '%s\n' "$part"
  return 0
}

pj_usage() {
  cat <<'USAGE'
project-traveler-data.sh — the traveller projection (ADR-030 § 6 safeguard 7)

  project-traveler-data.sh --data-root <dir> --trip <slug>

  --data-root  the TRIP root: the tree whose trips/<slug>/ and people/ are read (required)
  --trip       the resolved trip slug (required)

The declaration is read from this script's own engine root, never from a flag.
Exit 0 projected, 2 undetermined (stdout empty), 3 no traveller source on file.
USAGE
}

pj_main() {
  local data_root="" slug="" root out rc
  while [ $# -gt 0 ]; do
    case "$1" in
      --data-root|--trip)
        if [ $# -lt 2 ] || [ -z "$2" ]; then
          printf 'PJ0: the flag %s takes a value and none was given\n' "$1" >&2
          pj_usage >&2
          return 2
        fi
        if [ "$1" = "--trip" ]; then slug="$2"; else data_root="$2"; fi
        shift 2
        ;;
      -h|--help) pj_usage >&2; return 2 ;;   # 2, not 0: exit 0 means a projection was printed
      *) printf 'PJ0: unknown argument: %s\n' "$1" >&2; pj_usage >&2; return 2 ;;
    esac
  done
  if [ -z "$data_root" ] || [ -z "$slug" ]; then
    printf 'PJ0: --data-root and --trip are both required\n' >&2
    pj_usage >&2
    return 2
  fi
  case "$slug" in
    .|..|*/*|-*) printf 'PJ0: the trip slug is not a single path segment\n' >&2; return 2 ;;
  esac
  root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  out="$(pj_project_trip "$root/$PJ_DECL_REL" "$data_root/trips/$slug" "$data_root")"
  rc=$?
  case "$rc" in
    0|3) printf '%s\n' "$out"; return "$rc" ;;
    *) return 2 ;;
  esac
}

# Run only when executed directly; sourcing (the suite) exposes the functions without
# dispatch. Same shape as scripts/check-round-trip.sh and scripts/validate-artifacts.sh.
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
  pj_main "$@"
fi
