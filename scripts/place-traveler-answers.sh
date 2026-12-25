#!/usr/bin/env bash
#
# place-traveler-answers.sh — reads a trip's traveller forms, and the person record each one
# names, and hands on each answer under the question it answers. What is not plainly an answer
# is held back, and the organizer is told its file and line, never what it says
# (reference/adr/ADR-061-what-a-page-writer-can-come-to-hold.md, Decision 3).
#
# Usage (from the engine root, or by full path):
#   ./scripts/place-traveler-answers.sh --data-root <dir> --trip <slug>
#   ./scripts/place-traveler-answers.sh --data-root <dir> --count
#
# ── WHAT IS AN ANSWER ────────────────────────────────────────────────────────────
# Every line of a form has one of four fates, and the first that fits it decides.
#
# 1. THE FORM'S OWN. A line that scripts/intake-form-lines.txt holds: every line either form
#    ever shipped. Between the two `---` lines at the top, a line whose key a schema of
#    reference/schemas/ declares for that file.
# 2. AN ANSWER. It opens at a bullet that reads `<label>:`, where the label is one the section
#    asks: the field's present label, or a former one, in reference/data-model.md § Field
#    Scope, under a `## ` heading that begins with the section's name. It goes on over each
#    line indented deeper than its bullet, and ends at the first line that is not, or that is
#    itself a labelled bullet. The title line answers `Name`. Under the needs heading, a line
#    that says only `none` is an answer too, with or without the section's own name before it:
#    the form asks for the word and does not say on which line.
# 3. NOTHING SAID. No letter, no digit and no character outside ASCII is left once dashes and
#    an ellipsis are taken away; or a question of the form with no value after it.
# 4. HELD BACK, and named. Every other line. So is an answer that is wholly inside square
#    brackets, which is how a form marks a question nobody has answered.
#
# A label is compared with its emphasis, a star before it and a note in round brackets after it
# set aside, without regard to ASCII case or to how many spaces stand in it. Nothing else is
# folded: a colon or a letter that only looks like the right one makes no label. A bullet is
# `-`, `*` or `+`; a number, a quote mark, a task box or a table cell opens no answer. A
# labelled bullet, for the end of an answer, is one whose label is emphasised or is any label
# the forms have. What stands inside a comment or a code fence is never an answer.
#
# THE FIELDS KEPT OUT OF THE MODEL are the rows of the `field-kept-out-of-model` fence in
# reference/data-model.md. Their answers are found like any other and are not handed on, and a
# line whose first word is the label of one, whatever marks stand before it, is never part of
# another answer. A field joins them by a row there; nothing here names one.
#
# A NEED BESIDE A KEPT ANSWER reaches nobody who plans, so a line of such an answer that may say
# more than a country and a date is named as held back, although the step that keeps the passport
# answers still reads it: a line under the answer, where any word on it is not a date, a number or
# a word about how long the passport is valid; and the answer's own line, where such a word follows
# a full stop or a semicolon, or where more than five are left. A need in fewer words on that line
# ("<country> 2032-04, nut allergy") cannot be told from a country's name here.
#
# WHAT THIS DOES NOT REACH. A value written inside another field's answer, in words of
# which its label is not the first, goes on with that answer (ADR-061, What stays open: Prose).
# A line somebody typed that is, character for character, a line of the form is taken
# for the form's.
#
# ── WHAT IS PRINTED ──────────────────────────────────────────────────────────────
# On stdout, the answers: per file a comment naming it, what became of the person record a form
# names (the bearer states of reference/data-model.md § Composition) and the lines held back;
# then `## <section> (trip form)` or `## <section> (saved record)`, and `- **<present label>:**
# <value>`, a continuing line as it was written. Both sides of a person are handed on, `none`
# among them, and are never composed here: which of two answers a field is, and what a `none`
# on either side ends, is for the reader, who is told whose each one is. A side that could not
# be read is said to be undetermined, and never reads as `none`.
# Every line somebody wrote opens with `- **` or with a space or a tab, so none can pass for a
# comment or a heading of this script. The last line says how many forms and records there
# were: without it, the output was cut.
#
# On stderr, what the organizer is told: each line held back, and each person record not read.
#
# Nothing is written to any file, and no answer passes through a here-document, which this
# bash keeps in a temporary file.
#
# Exit 0  handed on, whether or not a line was held back
#      2  stopped, with the cause and `(PA0)` on stderr and nothing on stdout: a declaration, the
#         record of the forms' lines, the trip or a traveller form could not be read. Which
#         lines are answers is then unknown, and part of a group is never handed on as all of
#         it. A person record that cannot be read is no stop: its answers are undetermined.
#      3  no traveller form on file
#
# ── WHEN A FORM'S TEXT CHANGES ───────────────────────────────────────────────────
# scripts/intake-form-lines.txt only grows: a form sent out before the change stays readable.
# scripts/test-artifact-schema.sh group PA is red until the new lines are in it, and prints
# them. Append what it prints.
#
# Bash 3.2 and POSIX awk, every awk under LC_ALL=C.

set -uo pipefail

PA_MODEL_REL='reference/data-model.md'
PA_LINES_REL='scripts/intake-form-lines.txt'
PA_FORM_SCHEMA_REL='reference/schemas/traveler-profile.md'
PA_RECORD_SCHEMA_REL='reference/schemas/person-record.md'

# What both awk programs below read a label with.
PA_AWK='
  function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
  function plain(s) { gsub(/[*_`]/, "", s); gsub(/\342\200\231/, "\047", s); gsub(/[ \t]+/, " ", s); return trim(s) }
  function fold(s) { return tolower(plain(s)) }
'

# pa_fields <engine-root> — the forms' questions, one a line: section, folded label, present
# label, 1 where a record keeps the field out of the model, 1 where the section holds needs.
# Any degenerate read returns 2.
pa_fields() {
  local f="$1/$PA_MODEL_REL"
  [ -f "$f" ] && [ -r "$f" ] || return 2
  LC_ALL=C awk "$PA_AWK"'
    function row(key, label,   id) {
      if (!(sec[key] in holds)) return
      id = sec[key] "\t" fold(label)
      if (label == "" || (id in had)) bad = 1
      had[id] = 1; rows++
      print id "\t" lab[key] "\t" (key in kept) "\t" (holds[sec[key]] == "needs")
    }
    /^```/ { if (fence != "") fence = ""; else { fence = substr($0, 4); if (fence == "") fence = "-"; seen[fence]++ }; next }
    fence == "" && /^\|[ \t]*[0-9]+[ \t]*\|/ {
      if (split($0, c, "|") < 11 || !match(c[3], /`[^`]+`/)) next
      label = substr(c[3], RSTART + 1, RLENGTH - 2)
      key = c[10]; gsub(/[` \t]/, "", key)
      if (key == "" || (key in lab)) { bad = 1; next }
      order[++n] = key; lab[key] = label; sec[key] = trim(c[4]); next
    }
    /^[ \t]*(#|$)/ { next }
    fence == "signal-route-declaration" { if (split($0, c, "|") != 2) bad = 1; holds[trim(c[1])] = trim(c[2]); if (trim(c[2]) == "needs") ns++ }
    fence == "field-former-label-declaration" { if (split($0, c, "|") != 2) bad = 1; fk[++nf] = trim(c[1]); fl[nf] = trim(c[2]) }
    fence == "field-kept-out-of-model" { if (split($0, c, "|") != 2) bad = 1; kept[trim(c[1])] = 1; nk++ }
    END {
      if (seen["signal-route-declaration"] != 1 || seen["field-former-label-declaration"] != 1 || seen["field-kept-out-of-model"] != 1) exit 2
      for (key in kept) if (!(key in lab)) bad = 1
      for (i = 1; i <= nf; i++) if (!(fk[i] in lab)) bad = 1
      if (ns == 0 || nk == 0) exit 2
      for (i = 1; i <= n; i++) row(order[i], lab[order[i]])
      for (i = 1; i <= nf; i++) row(fk[i], fl[i])
      if (bad || rows == 0) exit 2
    }' "$f"
}

# pa_keys <schema-file> — the keys a file of that class may hold between its `---` lines.
pa_keys() {
  LC_ALL=C awk '
    /^```/ { on = ($0 == "```artifact-schema"); next }
    on && $1 == "field" && sub(/:$/, "", $2) { print $2; n++ }
    END { exit n ? 0 : 2 }' "$1" 2>/dev/null
}

# pa_text <file> — 0 when the file's lines can be read as text: the test the publish guard
# puts to every file it reads (_guard_source_bytes).
pa_text() {
  [ -f "$1" ] && [ -r "$1" ] && [ -s "$1" ] || return 1
  LC_ALL=C perl -e 'open(my $f, "<:raw", $ARGV[0]) or exit 1; local $/; my $t = <$f>;
    exit(($t =~ /\A(?:\xFF\xFE|\xFE\xFF|\x00\x00\xFE\xFF)/ or index($t, "\0") >= 0 or $t =~ /\r(?!\n)/) ? 1 : 0)' "$1"
}

# pa_place_file <fields> <keys> <reference-key> <side> <forms-lines> <file> — one file, read
# once. It prints:
#   r <value>        a value of the reference key; `r !` for one written where only a reader of
#                    the block at the top would miss it
#   a <text>         a line of what is handed on
#   f <n> <fate>     for every line n: own, nothing, answer, kept, or the reason it is held
#                    back: stray, moved, bracketed, hidden, header, beside
# and exits 0 only when every line has exactly one fate.
pa_place_file() {
  PA_FIELDS="$1" PA_KEYS="$2" PA_REF="$3" PA_SIDE="$4" LC_ALL=C awk "$PA_AWK"'
    BEGIN {
      FS = "\n"; DASH = "\342\200\224"; REF = ENVIRON["PA_REF"]
      k = split(ENVIRON["PA_FIELDS"], raw, "\n")
      for (i = 1; i <= k; i++) {
        split(raw[i], c, "\t")
        present[c[1] "\t" c[2]] = c[3]; out[c[1] "\t" c[2]] = c[4]; asked[c[2]] = 1
        if (!(c[1] in needs)) secname[++ms] = c[1]
        needs[c[1]] = c[5]
        if (c[4]) keptlab[++mk] = c[2]
      }
      k = split(ENVIRON["PA_KEYS"], raw, "\n")
      for (i = 1; i <= k; i++) keys[raw[i]] = 1
      k = split("a after an and as at before beyond by date dates day days end ending ends exp expiration expire expired expires expiring expiry for from good in is issue issued it its least month months not of on or past renew renewal renewed renewing still the through thru till to until up valid validity year years passport passports january february march april may june july august september october november december jan feb mar apr jun jul aug sep sept oct nov dec st nd rd th one two three four five six seven eight nine ten eleven twelve", raw, " ")
      for (i = 1; i <= k; i++) dated[raw[i]] = 1
    }
    function indent(s,   i, w, ch) {
      for (i = 1; i <= length(s); i++) {
        ch = substr(s, i, 1)
        if (ch == " ") w++; else if (ch == "\t") w += 4 - w % 4; else break
      }
      return w + 0
    }
    # What a line says once its marks and dashes are off it: words only, in lower case.
    function words(s) {
      gsub(/\342\200[\223\224\246]/, " ", s); gsub(/[ -\/:-@\[-`{-~\t]+/, " ", s)
      return tolower(trim(s))
    }
    function unsaid(v) { return v == "" || v == DASH }
    function bracketed(v) { return v ~ /^\[/ && v ~ /\]$/ }
    function fate(i, w) { if (i in F) wrong = 1; F[i] = w }
    function left(i, s, w) { fate(i, ours ? "own" : words(s) != "" ? w : "nothing") }
    # Is the label of a field kept out of the model the first word of the line? Whatever stands
    # before the first ASCII letter is no word, and neither is an HTML tag or a character entity.
    function opens_kept(s,   i) {
      s = fold(s)
      do {
        sub(/^[^a-z]+/, "", s)
        for (i = 1; i <= mk; i++) if (index(s, keptlab[i]) == 1) return 1
      } while (sub(/^[a-z][a-z0-9]*[>;]/, "", s))
      return 0
    }
    function opens_comment(s,   p) {
      while ((p = index(s, "<!--")) > 0) {
        s = substr(s, p + 4)
        if ((p = index(s, "-->")) == 0) return 1
        s = substr(s, p + 3)
      }
      return 0
    }
    # How many words of a kept answer are neither a date nor a number nor about its validity?
    function besides(s,   w, n, i, c) {
      s = tolower(s); gsub(/\342\200\231|\047/, "", s)
      gsub(/\342\200[\223\224\246]/, " ", s); gsub(/[ -@\[-`{-~\t]+/, " ", s)
      n = split(s, w, " ")
      for (i = 1; i <= n; i++) if (!(w[i] in dated)) c++
      return c + 0
    }
    # Does the line of a kept answer say more than a country and a date? A full stop after one
    # letter or a short form (U.S., St.) ends no sentence.
    function says_more(s,   b) {
      if (besides(s) > 5) return 1
      while (match(s, /;|[.!?][ \t]/)) {
        b = tolower(substr(s, 1, RSTART - 1)); w1 = substr(s, RSTART, 1); s = substr(s, RSTART + 1)
        if ((w1 != "." || b !~ /(^|[^a-z])([a-z]|st|rep|dem|fed)$/) && besides(s)) return 1
      }
      return 0
    }
    # A bullet that reads `<label>:` — head, the label as folded; note, what stood in round
    # brackets after it; val, what follows the colon; marked, whether it was emphasised.
    function labelled(s,   p, q, h) {
      s = trim(s)
      if (s !~ /^[-*+][ \t]/) return 0
      s = trim(substr(s, 2))
      if (sub(/^\342\255\220/, "", s)) { sub(/^\357\270\217/, "", s); s = trim(s) }
      if ((p = index(s, ":")) == 0) return 0
      h = plain(substr(s, 1, p - 1)); val = substr(s, p + 1); marked = (s ~ /^[*_]/)
      sub(/^(\*\*|__|\*|_)/, "", val); val = trim(val); head = tolower(h); note = ""
      if (!(head in asked) && h ~ /\)$/)
        for (q in asked)
          if (index(head, q) == 1 && substr(head, length(q) + 1) ~ /^ ?\(/) {
            note = trim(substr(h, length(q) + 1)); head = q; break
          }
      return 1
    }
    # The section a heading opens, or "" — rest, what the heading says besides its name.
    function section(s,   i, r) {
      for (i = 1; i <= ms; i++)
        if (index(fold(s), fold(secname[i])) == 1) {
          r = substr(fold(s), length(fold(secname[i])) + 1)
          if (r == "" || trim(r) ~ /^[^a-z0-9]/) { rest = r; return secname[i] }
        }
      rest = s; return ""
    }
    # Under the needs heading: does the line say only `none`?
    function only_none(s,   n) {
      if (!needs[sec]) return 0
      s = words(s); n = words(sec) " "
      return s == "none" || s == n "none"
    }
    function hand(first,   j) {
      if (!said || sec != shown) { print "a\t"; print "a\t## " sec " (" ENVIRON["PA_SIDE"] ")"; shown = sec; said = 1 }
      else if (gap) print "a\t"
      gap = 0
      print "a\t- " first
      for (j = 2; j <= na; j++) print "a\t" R[al[j]]
    }
    function none(i) { na = 0; hand("none"); fate(i, "answer") }
    # The open answer ends. Its value is read whole, as a placeholder is.
    function shut(   j, v, w) {
      if (!open) return
      open = 0; v = aval
      for (j = 2; j <= na; j++) v = v " " trim(T[al[j]])
      v = trim(v)
      if (unsaid(v)) w = "nothing"
      else if (bracketed(v)) w = "bracketed"
      else if (akept) w = "kept"
      else { w = "answer"; hand("**" alabel ":**" (anote == "" ? "" : " " anote) (aval == "" ? "" : " " aval)) }
      if (w == "kept" && says_more(anote " " aval) && !(al[1] in F)) fate(al[1], "beside")
      for (j = 2; j <= na && w == "kept"; j++) if (besides(T[al[j]])) fate(al[j], "beside")
      for (j = 1; j <= na; j++) if (!(al[j] in F)) fate(al[j], w)
    }
    function title(i, s,   p, best) {
      best = "# "
      for (p in names) {
        if (index(s, p) == 1 && length(p) > length(best)) best = p
        if (s == trim(p)) { fate(i, "nothing"); return }
      }
      s = trim(substr(s, length(best) + 1))
      if (unsaid(s)) fate(i, "nothing")
      else if (bracketed(s)) fate(i, "bracketed")
      else if (opens_kept(s)) fate(i, "stray")
      else { print "a\t- **Name:** " s; fate(i, "answer") }
    }
    NR == FNR {
      own[$0] = 1
      if (/^# .*\[Name\]$/) names[substr($0, 1, length($0) - 6)] = 1
      next
    }
    {
      sub(/\r$/, ""); if (FNR == 1) sub(/^\357\273\277/, "")
      R[FNR] = $0; gsub(/\302\240/, " "); sub(/[ \t]+$/, ""); T[FNR] = $0; N = FNR
    }
    END {
      keyed = "^[ \t]*[\"\047]?" REF "[\"\047]?[ \t]*:"
      if (T[1] == "---") for (i = 2; i <= N && !top; i++) if (T[i] == "---") top = i
      for (i = 1; i <= N; i++) {
        t = T[i]; s = trim(t); ours = (t in own); w = indent(t); deeper = (open && w > aind)
        if (i <= top) {
          key = match(t, /^[a-z][a-z-]*:/) ? substr(t, 1, RLENGTH - 1) : ""
          v = (key == REF) ? trim(substr(t, RLENGTH + 1)) : ""
          if (v != "") print "r\t" v; else if (t ~ keyed) print "r\t!"
          if (i == 1 || i == top || (key in keys)) fate(i, "own"); else left(i, t, "header")
          continue
        }
        if (!ours && t ~ (keyed "[ \t]*[\"\047]?psn-")) print "r\t!"
        if (hide != "") {
          shut(); left(i, t, "hidden")
          if (hide == "-->") { if (index(t, "-->")) hide = "" }
          else if (index(s, hide) == 1 && words(s) == "") hide = ""
          continue
        }
        if (s ~ /^(```[^`]*$|~~~|<!--)/) {
          shut(); left(i, t, "hidden")
          hide = (s !~ /^<!--/) ? substr(s, 1, 3) : opens_comment(s) ? "-->" : ""
          continue
        }
        if (opens_comment(t)) hide = "-->"
        if (!deeper && w < 4 && s ~ /^##?([ \t]|$)/) {
          shut()
          if (s ~ /^##/) {
            headed = 1; sec = section(trim(substr(s, 3)))
            if (!ours && only_none(rest)) none(i); else left(i, rest, "stray")
          } else if (!titled && !headed) {
            titled = 1
            if (ours) fate(i, "own"); else title(i, s)
          } else { sec = ""; left(i, s, "stray") }
          continue
        }
        if (!ours && !deeper && only_none(t)) { shut(); none(i); continue }
        if (labelled(t)) {
          id = sec "\t" head
          if (id in present) {
            shut()
            open = 1; aind = w; na = 1; al[1] = i; alabel = present[id]; akept = out[id]
            anote = note; aval = ours ? "" : val
            if (ours) fate(i, "own")
            continue
          }
          if (!ours && ((head in asked) || (deeper && marked))) {
            shut()
            fate(i, !(head in asked) ? "stray" : unsaid(val) ? "nothing" : "moved")
            continue
          }
        }
        if (ours) { if (!deeper) shut(); fate(i, "own"); continue }
        if (deeper && !opens_kept(t)) { al[++na] = i; continue }
        shut()
        if (t == "") gap = 1
        left(i, t, "stray")
      }
      shut()
      for (i = 1; i <= N; i++) { if (!(i in F)) wrong = 1; print "f\t" i "\t" F[i] }
      if (wrong || N == 0) exit 2
    }' "$5" "$6"
}

# pa_stop <cause> <text> — the cause is one of a fixed set, which pa_count tallies.
pa_stop() { PA_CAUSE="$1"; PA_OUT=""; PA_REPORT="$2. (PA0)"; }

# pa_ranges <reason-or-empty> — of "n fate" rows on stdin, the line numbers held back.
pa_ranges() {
  LC_ALL=C awk -v W="$1" '
    function flush() { if (n) s = s (s == "" ? "" : ", ") a (b > a ? "-" b : "") }
    $2 !~ /^(stray|moved|bracketed|hidden|header|beside)$/ || (W != "" && $2 != W) { next }
    { if (n && $1 == b + 1) b = $1; else { flush(); a = b = $1 }; n++ }
    END { flush(); print s }'
}

# pa_remedy <reason> <file> — what the organizer can do about it. A trip form asks for no
# needs and a saved record for no desires, so where a line belongs depends on the file.
pa_remedy() {
  case "$1" in
    stray|beside)
      if [ "$1" = stray ]; then
        printf '%s' "free text, or not on the line of any question. If planning should know it, write it after the colon of the question it fits, and never with the passport answer, which planning is not given. "
      else
        printf '%s' "with the passport answer, and it may hold more than a country and a date. Planning is given none of it. If it says anything else, move that. "
      fi
      case "$2" in
        people/*) printf '%s' "A must-have goes under Needs. A wish goes under Desires on the form of the trip it is for." ;;
        *) printf '%s' "A wish goes under Desires. A must-have goes under Needs in that person's saved record or, for this trip alone, in trip-context.md through /trip-record fact." ;;
      esac
      printf '%s' " If there is nothing in it that planning should know, you can leave it: it is named here again each time." ;;
    moved)     printf '%s' "a question of the form that is not under its own heading. Put it back there, with the heading worded as the form has it." ;;
    bracketed) printf '%s' "an answer still inside square brackets, which mean not answered. Take the brackets off." ;;
    hidden)    printf '%s' "inside a comment or a code block. Take it out and put it on the line of the question it answers, or delete it." ;;
    header)    printf '%s' "inside the block between the two --- lines at the top, which holds no answers. Move it to the question it answers, or delete it." ;;
  esac
}

# pa_take <engine-root> <file> <its-name> <schema> <reference-key> <side> — reads one file:
# PA_PART, its part of the output; PA_REFS, its reference; PA_HELD and PA_FATES grow by it.
# Returns 1 when the file cannot be read, and 2 with the run stopped.
pa_take() {
  local keys got fates text held why
  pa_text "$2" || return 1
  if ! keys="$(pa_keys "$1/$4")"; then
    pa_stop declaration "$4 declares no key, so the block at the top of a form cannot be read"
    return 2
  fi
  if ! got="$(pa_place_file "$PA_TABLE" "$keys" "$5" "$6" "$1/$PA_LINES_REL" "$2")"; then
    pa_stop uncounted "a line of $3 was left without a fate, which is a fault of this script"
    return 2
  fi
  PA_REFS="$(printf '%s\n' "$got" | LC_ALL=C sed -n 's/^r	//p')"
  fates="$(printf '%s\n' "$got" | LC_ALL=C sed -n 's/^f	//p')"
  text="$(printf '%s\n' "$got" | LC_ALL=C sed -n 's/^a	//p')"
  held="$(pa_ranges '' <<<"$fates")"
  PA_PART="<!-- held back, and not shown here: ${held:+line }${held:-nothing} -->
$text
"
  PA_FATES="$PA_FATES$fates
"
  [ -n "$held" ] || return 0
  PA_HELD="$PA_HELD
$3"
  for why in beside stray moved bracketed hidden header; do
    held="$(pa_ranges "$why" <<<"$fates")"
    [ -z "$held" ] || PA_HELD="$PA_HELD
  line $held: $(pa_remedy "$why" "$3")"
  done
  case "$text" in
    *'## '*) ;;
    *) PA_HELD="$PA_HELD
  No answer in this file could be placed. An answer can be in any language, but the form's headings and labels have to stay as the form words them." ;;
  esac
  return 0
}

# pa_record <engine-root> <trip-dir> <data-root> <form-name> — what became of the person record
# the form names, in PA_BECAME: the bearer states of reference/data-model.md § Composition,
# which owns them. A record that is there and cannot be read as text takes the state of a store
# that cannot be read. Returns 0, or 2 with the run stopped.
pa_record() {
  local store ref="$PA_REFS" first state="" cause="" part="$PA_PART" held="$PA_HELD" fates="$PA_FATES"
  PA_RECORD_PART=""
  if [ -z "$ref" ]; then PA_BECAME='NOT-REFERENCING'; return 0; fi
  if [ -d "$2/people" ]; then store="$2/people"; else store="$3/people"; fi
  first="$ref"
  while :; do
    case "$ref" in
      psn-[0-9abcdef][0-9abcdef][0-9abcdef][0-9abcdef]) ;;
      *) state=MALFORMED cause="the line that names it is not one plain id, alone, in the block at the top"; break ;;
    esac
    if [ ! -d "$store" ] || [ ! -r "$store" ] || [ ! -x "$store" ]; then
      state=STORE-UNREADABLE cause="the people/ folder is not there or cannot be read"; break
    fi
    if [ ! -e "$store/$ref.md" ]; then state=DANGLING cause="there is no people/$ref.md"; break; fi
    pa_take "$1" "$store/$ref.md" "people/$ref.md" "$PA_RECORD_SCHEMA_REL" merged-into 'saved record'
    case "$?" in
      0) ;;
      1) state=STORE-UNREADABLE cause="people/$ref.md cannot be read as text"; break ;;
      *) return 2 ;;
    esac
    if [ -z "$PA_REFS" ]; then
      PA_RECORD_PART="$PA_PART" PA_PART="$part" PA_RECORDS=$((PA_RECORDS + 1))
      if [ "$ref" = "$first" ]; then PA_BECAME="RESOLVED, people/$ref.md, below"
      else PA_BECAME="REDIRECTED, $first to people/$ref.md, below"; fi
      return 0
    fi
    # A record merged into another keeps its old answers as the receipt of the merge and no longer
    # asserts them (ADR-012), so none is handed on and none is held back.
    PA_HELD="$held" PA_FATES="$fates"
    if [ "$ref" != "$first" ]; then state=MALFORMED cause="the record it was merged into was itself merged into another"; break; fi
    ref="$PA_REFS"
  done
  PA_PART="$part" PA_UNREAD=$((PA_UNREAD + 1))
  PA_BECAME="$state: every answer asked on that record is undetermined, never empty and never none"
  PA_LOST="$PA_LOST
$4
  The person record it names was not read, because $cause. That person's lasting answers, needs among them, are unknown to planning, not absent. Put that right and run this again."
  return 0
}

# pa_place_trip <engine-root> <trip-dir> <data-root> — sets PA_OUT, what is handed on, and
# PA_REPORT, what the organizer is told. Prints nothing. Returns 0, 2 or 3, as above.
pa_place_trip() {
  local root="$1" trip="$2" data="$3" f name rc
  PA_OUT="" PA_REPORT="" PA_CAUSE="" PA_HELD="" PA_LOST="" PA_FATES="" PA_FORMS=0 PA_RECORDS=0 PA_UNREAD=0
  if ! PA_TABLE="$(pa_fields "$root")"; then
    pa_stop declaration "$PA_MODEL_REL does not say which questions the forms ask, or which of them are kept out of the model"
    return 2
  fi
  if [ ! -r "$root/$PA_LINES_REL" ] || [ ! -s "$root/$PA_LINES_REL" ]; then
    pa_stop declaration "$PA_LINES_REL is missing or empty, so the forms' own text cannot be told from an answer"
    return 2
  fi
  if [ ! -d "$trip" ]; then pa_stop trip "the trip directory does not exist"; return 2; fi
  if [ -e "$trip/travelers" ] && { [ ! -d "$trip/travelers" ] || [ ! -r "$trip/travelers" ] || [ ! -x "$trip/travelers" ]; }; then
    pa_stop trip "travelers/ cannot be read"
    return 2
  fi
  for f in "$trip"/travelers/*.md; do
    if [ ! -e "$f" ] && [ ! -L "$f" ]; then continue; fi
    name="travelers/${f##*/}"
    pa_take "$root" "$f" "$name" "$PA_FORM_SCHEMA_REL" person 'trip form'
    rc=$?
    if [ "$rc" -eq 1 ]; then
      pa_stop unreadable "$name is empty or cannot be read as text, so nothing was handed on for anyone. Save it as plain UTF-8 text, or take it out of travelers/, and run this again"
      return 2
    fi
    [ "$rc" -eq 0 ] || return 2
    pa_record "$root" "$trip" "$data" "$name" || return 2
    PA_OUT="$PA_OUT
<!-- answers of $name, the trip form -->
<!-- person record: $PA_BECAME -->
$PA_PART"
    if [ -n "$PA_RECORD_PART" ]; then
      PA_OUT="$PA_OUT
<!-- answers of the saved record $name names -->
$PA_RECORD_PART"
    fi
    PA_FORMS=$((PA_FORMS + 1))
  done
  if [ "$PA_FORMS" -eq 0 ]; then
    PA_OUT="<!-- placed answers: no traveller form is on file -->"
    PA_REPORT="No traveller form is on file."
    return 3
  fi
  PA_OUT="<!-- placed answers: each line below answers a question of the traveller forms, or continues that answer; made by scripts/place-traveler-answers.sh -->
$PA_OUT
<!-- end of the placed answers: $PA_FORMS traveller form(s), $PA_RECORDS person record(s) -->"
  if [ -n "$PA_HELD" ]; then
    PA_REPORT="Held back from planning. What a line says is not shown here.$PA_HELD"
  else
    PA_REPORT="Nothing was held back, in $PA_FORMS traveller form(s) and $PA_RECORDS person record(s)."
  fi
  PA_REPORT="$PA_REPORT$PA_LOST"
  return 0
}

# pa_count <engine-root> <data-root> — every trip of a data root, as whole numbers against a
# fixed word each. It prints no line, name or path, whatever the forms hold: every byte that
# reaches stdout is a word written here or a %d, and both streams of the reading are dropped.
pa_count() {
  local d w trips=0 none=0 forms=0 records=0 unread=0 sd=0 st=0 su=0 sx=0 all=""
  for d in "$2"/trips/*/; do
    [ -d "$d" ] || continue
    trips=$((trips + 1))
    pa_place_trip "$1" "${d%/}" "$2" >/dev/null 2>&1
    case "$?" in
      0) forms=$((forms + PA_FORMS)) records=$((records + PA_RECORDS)) unread=$((unread + PA_UNREAD)) all="$all$PA_FATES" ;;
      3) none=$((none + 1)) ;;
      *) case "$PA_CAUSE" in
           declaration) sd=$((sd + 1)) ;;
           trip) st=$((st + 1)) ;;
           unreadable) su=$((su + 1)) ;;
           *) sx=$((sx + 1)) ;;
         esac ;;
    esac
  done
  printf '%s: %d\n' trips "$trips" trips-with-no-form "$none" forms "$forms" \
    person-records-read "$records" person-records-not-read "$unread"
  for w in answer kept own nothing stray moved bracketed hidden header beside; do
    printf 'lines-%s: %d\n' "$w" "$(LC_ALL=C awk -v W="$w" '$2 == W { n++ } END { print n + 0 }' <<<"$all")"
  done
  printf 'stops-%s: %d\n' declaration "$sd" trip "$st" unreadable-form "$su" other "$sx"
}

pa_usage() {
  cat <<'USAGE'
place-traveler-answers.sh — each traveller's answers, under the questions they answer

  place-traveler-answers.sh --data-root <dir> --trip <slug>
  place-traveler-answers.sh --data-root <dir> --count

  --data-root  the directory whose trips/<slug>/ and people/ are read (required)
  --trip       the resolved trip slug
  --count      every trip under --data-root, as numbers only: for whoever maintains the engine,
               to see how the rule falls over filled forms without reading one. No verb runs it.

Exit 0 handed on, 2 stopped (stdout empty), 3 no traveller form on file.
USAGE
}

pa_main() {
  local data="" slug="" count=0 root rc
  while [ $# -gt 0 ]; do
    case "$1" in
      --data-root|--trip)
        if [ $# -lt 2 ] || [ -z "$2" ]; then
          printf 'PA0: the flag %s takes a value and none was given\n' "$1" >&2
          pa_usage >&2
          return 2
        fi
        if [ "$1" = "--trip" ]; then slug="$2"; else data="$2"; fi
        shift 2
        ;;
      --count) count=1; shift ;;
      *) printf 'PA0: unknown argument\n' >&2; pa_usage >&2; return 2 ;;
    esac
  done
  if [ -z "$data" ] || { [ -z "$slug" ] && [ "$count" -eq 0 ]; } || { [ -n "$slug" ] && [ "$count" -eq 1 ]; }; then
    printf 'PA0: --data-root is required, with either --trip or --count\n' >&2
    pa_usage >&2
    return 2
  fi
  root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  if [ "$count" -eq 1 ]; then pa_count "$root" "$data"; return 0; fi
  case "$slug" in
    .|..|*/*|-*) printf 'PA0: the trip slug is not a single path segment\n' >&2; return 2 ;;
  esac
  pa_place_trip "$root" "$data/trips/$slug" "$data"
  rc=$?
  printf '%s\n' "$PA_REPORT" >&2
  [ "$rc" -eq 2 ] || printf '%s\n' "$PA_OUT"
  return "$rc"
}

# Run only when executed directly; sourcing exposes the functions without dispatch. Same shape
# as scripts/project-traveler-data.sh.
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
  pa_main "$@"
fi
