#!/usr/bin/env bash
#
# place-traveler-answers.sh — reads a trip's traveller forms, and the person record each one
# names, and hands on each answer under the question it answers. What is not plainly an answer
# is held back, and the organizer is told its file and line, never what it says
# (reference/adr/ADR-061-what-a-page-writer-can-come-to-hold.md, Decision 3).
#
# Usage (from the engine root, or by full path):
#   ./scripts/place-traveler-answers.sh --data-root <dir> --trip <slug> [--looked]
#   ./scripts/place-traveler-answers.sh --data-root <dir> --trip <slug> --model
#   ./scripts/place-traveler-answers.sh --data-root <dir> --count
#
# With --trip alone it also says what the traveller model on file is, and takes out of an older
# one what the organizer gave for somebody (§ THE MODEL ON FILE). --model says only what the model
# is.
#
# ── WHAT IS AN ANSWER ────────────────────────────────────────────────────────────
# Every line of a form has one of four fates, and the first that fits it decides.
#
# 1. THE FORM'S OWN. A line that scripts/intake-form-lines.txt holds: every line either form
#    ever shipped. Between the two `---` lines at the top, a line whose key a schema of
#    reference/schemas/ declares for that file, with a value of the kind it declares there or with
#    none. A line of the answers a question lists for a
#    choice is the form's only while the whole list stands, or the question has an answer: one
#    left standing alone is how somebody chose it, so it is held back.
# 2. AN ANSWER. It opens at a bullet that reads `<label>:`, where the label is one the section
#    asks: the field's present label, or a former one, in reference/data-model.md § Field
#    Scope, under a `## ` heading that begins with the section's name. It goes on over each
#    line indented deeper than its bullet, and ends at the first line that is not, or that is
#    itself a labelled bullet. The title line answers `Name`. Under the needs heading, a line
#    that says only `none` is an answer too, with or without the section's own name before it:
#    the form asks for the word and does not say on which line. Beside the word there may stand
#    a bullet, emphasis around it and one full stop. With anything else (`none?`, the word struck
#    out or in brackets) the line does not say it, and is held back.
# 3. NOTHING SAID. No letter, no digit and no character outside ASCII is left once dashes and
#    an ellipsis are taken away; or a question of the form with no value after it and no words
#    beside its label.
# 4. HELD BACK, and named. Every other line. So is an answer that is wholly inside square
#    brackets, which is how a form marks a question nobody has answered, and so are words in the
#    round brackets of a label that has no value after its colon.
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
# another answer. An HTML tag is a mark, its attributes with it, and a character that nobody sees
# is none at all, before the word or inside it. A field joins them by a row there; nothing here
# names one.
#
# A NEED BESIDE A KEPT ANSWER reaches nobody who plans, so a line of such an answer that may say
# more than a country and a date is named as held back, although the step that keeps the passport
# answers still reads it. A plain answer is one run of at most five words, which may be a country's
# name, with dates, numbers and words about how long the passport is valid before it and after it.
# So the answer's own line is named where a word stands in the brackets beside its label, or where
# a second run of words follows a date, a number, a word about validity, or a sign that parts one
# thing from another, a comma or a dash as much as a full stop. A line under the answer is named
# where it has any word that is not of those. One run of words cannot be told from a country's name
# here: of a form with a plain answer the organizer is told that, and never that nothing was held back.
#
# THE PERSON RECORD a form names is read from one line, `person: psn-<token>`, alone in the block
# at the top. A line that names one in any other way, by a key in capitals, in a list, in bold,
# with another sign than the colon, or below the block, is a reference that cannot be read, never
# the lack of one: the answers of that record are then undetermined, and the organizer is told by
# line what to write. Any line of the block that holds a record's id counts as such a line; below
# it, one with nothing but the key before the id does, and any other that is held back with an id in
# it is said to name a record that was not read. A record says in the same way, by
# `merged-into:`, that it was merged into another, and that is followed one step and no further.
#
# WHOSE AN ANSWER IS follows the file it stands in. So the organizer is told where that may be wrong,
# and the answers go on all the same: a form and the record it names whose names have not the one
# all the words of the other; two forms that name one record; and a heading, or a line under Needs,
# that says more than the form does. They are told as well of a need that has other answers and none
# to the question that says what it is, and of a need on a merged record that the one it was merged
# into does not have.
#
# WHAT THIS DOES NOT REACH. A value written inside another field's answer, in words of
# which its label is not the first, goes on with that answer (ADR-061, What stays open: Prose).
# A line somebody typed that is, character for character, a line of the form is taken
# for the form's.
#
# ── THE MODEL ON FILE ────────────────────────────────────────────────────────────
# `outputs/traveler-model.md` is one of three things (ADR-061, Decision 4):
#   none     no such file
#   current  it carries the mark `written-from: placed-answers` once, in the block at its top,
#            and no line of it opens with a word that a `field` row of
#            reference/data-architecture.md § 5.6 names for it
#   older    anything else: no mark, a mark twice or with another value, or such a line
# A file whose `schema-version` is above the one reference/schemas/traveler-model.md declares was
# written by a newer engine: it is none of the three, and the run stops before anything replaces it.
# An older model may hold a passport answer anywhere in its text, and nothing can show that it
# does not. So no step is given it, and the first rebuild that finds one stops once (exit 2) and
# tells the organizer all of it that is about to go; --looked says that they have seen it. This
# script judges no line of it. Each line gets one fate, by where it stands and by one list of
# words, scripts/passport-words.txt (ADR-069, Decisions 5 and 6):
#   cross  in what the organizer gave, under needs or desires, whatever its shape. That is an entry
#          whose heading carries [OPERATOR-PROVIDED], or a block whose own line does. Handed on as
#          it stands, and shown. A list item that opens with Needs, Desires or Wishes, or with
#          Stand-in and one of them, is such a block too, with all that is indented under it
#   show   the same in an entry with no mark and no form: shown whole, and not handed on
#   loose  the same in no entry of a person, as in a block typed above them all or at the end of the
#          file: as `show`. In the engine's own sections, by the reserved heading keys, such a block
#          begins only at a line that opens with one of those words, and never at a list item or a
#          row, for those are how the planner writes there
#   other  the same in the entry of a person with a form, where no form of theirs has it word for
#          word: shown whole, and not handed on, for the form is what counts
#   word   any of these where it has a word of the list or opens with a label kept out of the model,
#          and what belongs to such a line: told by its number, never shown, never handed on
#   place  the rest of an entry the organizer gave or of somebody with no form: told by its number
#   rest   the rest of the entry of a person with a form, of what stands in no entry, and of the
#          engine's own sections: one sentence says that it is written again from the forms
#   none   a block's own name, a label with a dash, or what a form has word for word
# A false hit of the list ("senior citizen", "pays by Visa") costs one line to say again. A
# passport answer in words that are not on it ("travels on a Dutch document") crosses, or is shown.
# An entry is told by its name, unless its heading says more than a name or is an erased person's.
#
# ── WHAT IS PRINTED ──────────────────────────────────────────────────────────────
# On stdout, first a comment that says what the model on file is, with the entries taken out of an
# older one, each line indented. Then the answers: per file a comment naming it, what became of the
# person record a form names (the bearer states of reference/data-model.md § Composition) and the
# lines held back; then `## <section> (trip form)` or `## <section> (saved record)`, and `- **<present label>:**
# <value>`, a continuing line as it was written. Both sides of a person are handed on, `none`
# among them, and are never composed here: which of two answers a field is, and what a `none`
# on either side ends, is for the reader, who is told whose each one is. A side that could not
# be read is said to be undetermined, and never reads as `none`.
# Every line somebody wrote opens with `- **` or with a space or a tab, so none can pass for a
# comment or a heading of this script. The last line says how many forms and records there
# were: without it, the output was cut.
#
# Below the model, one line gives the times at which the two files of a rebuild were last written:
# `<!-- step 4 asks with: --since <n>:<n> -->`. With --model --since <n>:<n>, a model is `current` only
# where both were written after that. It is the file system that dates them, not the step that writes.
#
# On stderr, what the organizer is told: what becomes of an older model, each line held back, what
# this script cannot tell, and each person record not read. With --model, stdout is the one word above, and stderr says why
# where it is not `current`.
#
# Nothing is written to any file, and no answer passes through a here-document, which this
# bash keeps in a temporary file.
#
# Exit 0  handed on, whether or not a line was held back
#      2  stopped, with the cause and `(PA0)` on stderr and nothing on stdout: a declaration, the
#         record of the forms' lines, the trip, a traveller form or the model on file could not
#         be read: which lines are answers is then unknown, and part of a group is never handed
#         on as all of it. Or the model on file is an older one, and the organizer has not looked.
#         A person record that cannot be read is no stop: its answers are undetermined.
#      3  no traveller form on file; what an older model held is handed on all the same
#   With --model: 0 current, 3 none, 4 older, 5 unwritten (with --since), 2 stopped.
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
PA_CONTRACT_REL='reference/data-architecture.md'
PA_TRIP_MODEL_REL='outputs/traveler-model.md'
PA_PRESENCE_REL='outputs/traveler-presence.md'
PA_MODEL_SCHEMA_REL='reference/schemas/traveler-model.md'
PA_WORDS_REL='scripts/passport-words.txt'
PA_MARK_KEY='written-from'
PA_MARK_VALUE='placed-answers'

# What both awk programs below read a label with.
PA_AWK='
  function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
  function plain(s) { gsub(/[*_`]/, "", s); gsub(/\342\200\231/, "\047", s); gsub(/[ \t]+/, " ", s); return trim(s) }
  function fold(s) { return tolower(plain(s)) }
  # Without the characters nobody sees: the soft hyphen, the joiners, the marks of direction, a selector.
  function visible(s) { gsub(/\302\255|\315\217|\330\234|\341\240\216|\342\200[\213-\217\252-\256]|\342\201[\240-\251]|\357\270[\200-\217]|\357\273\277/, "", s); return s }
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

# pa_keys <schema-file> — the keys a file of that class may hold between its `---` lines, one a
# line: key, the type of its value, and the values themselves where the schema lists them.
pa_keys() {
  LC_ALL=C awk '
    /^```/ { on = ($0 == "```artifact-schema"); next }
    on && $1 == "field" && sub(/:$/, "", $2) { v = $5; gsub(/[][]/, "", v); print $2 "\t" $4 "\t" v; n++ }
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
#   r <n> <value>    line n names a person record: the value of the reference key, or `!` where
#                    it is named in another way than by that key
#   a <text>         a line of what is handed on
#   k <n>            a plain answer that is kept out of the model stands on line n
#   p <n>            a need is begun on line n, and nothing says what it is
#   f <n> <fate>     for every line n: own, nothing, answer, kept, or the reason it is held
#                    back: stray, heading, detail, record, moved, bracketed, hidden, header, beside
# and exits 0 only when every line has exactly one fate.
pa_place_file() {
  PA_FIELDS="$1" PA_KEYS="$2" PA_REF="$3" PA_SIDE="$4" LC_ALL=C awk "$PA_AWK"'
    BEGIN {
      FS = "\n"; DASH = "\342\200\224"; REF = REFW = ENVIRON["PA_REF"]; gsub(/[^a-z]/, "", REFW)
      k = split(ENVIRON["PA_FIELDS"], raw, "\n")
      for (i = 1; i <= k; i++) {
        split(raw[i], c, "\t")
        present[c[1] "\t" c[2]] = c[3]; out[c[1] "\t" c[2]] = c[4]; asked[c[2]] = 1
        if (!(c[1] in needs)) secname[++ms] = c[1]
        needs[c[1]] = c[5]
        if (c[4]) keptlab[++mk] = c[2]
      }
      k = split(ENVIRON["PA_KEYS"], raw, "\n")
      for (i = 1; i <= k; i++) { split(raw[i], c, "\t"); keys[c[1]] = c[2]; vals[c[1]] = "|" c[3] "|" }
      k = split("a after an and as at before beyond by date dates day days end ending ends exp expiration expire expired expires expiring expiry for from good in is issue issued it its least month months not of on or past renew renewal renewed renewing still the through thru till to until up valid validity year years passport passports january february march april may june july august september october november december jan feb mar apr jun jul aug sep sept oct nov dec st nd rd th one two three four five six seven eight nine ten eleven twelve", raw, " ")
      for (i = 1; i <= k; i++) dated[raw[i]] = 1
      k = split("a an and of the", raw, " "); for (i = 1; i <= k; i++) joins[raw[i]] = 1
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
    # Is it a value that the key may hold, by the schema? No value at all says nothing.
    function may(key, v,   q) {
      q = substr(v, 1, 1); if (q ~ /["\047]/ && length(v) > 1 && substr(v, length(v)) == q) v = substr(v, 2, length(v) - 2)
      if (v == "") return 1
      if (keys[key] == "enum") return index(v, "|") == 0 && index(vals[key], "|" v "|") > 0
      if (keys[key] == "integer") return v ~ /^[0-9]+$/
      if (keys[key] == "date") return v ~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/
      if (keys[key] == "slug") return v ~ /^[a-z0-9][a-z0-9-]*$/
      return v !~ /[ \t,;]/
    }
    # Is the label of a field kept out of the model the first word of the line? Whatever stands
    # before the first ASCII letter is no word, and neither is an HTML tag, whole, or a character entity.
    function opens_kept(s,   i, w) {
      s = fold(visible(s))
      do {
        sub(/^[^a-z<]+/, "", s); w = s; sub(/^[^a-z]+/, "", w)
        for (i = 1; i <= mk; i++) if (index(w, keptlab[i]) == 1) return 1
      } while (sub(/^<([^<>"\047]|"[^"]*"|\047[^\047]*\047)*>/, "", s) || sub(/^<[^<>]*>/, "", s) || sub(/^</, "", s) || sub(/^[a-z][a-z0-9]*[>;]/, "", s))
      return 0
    }
    # Does the line name a person record in some way? Between the two --- lines at the top any line
    # that holds an id does, but for the id a record has itself; below them, one that has the
    # reference key before the id and nothing else.
    function refers(s, high,   p, h) {
      s = tolower(visible(s))
      while ((p = index(s, "psn-")) > 0) {
        h = h substr(s, 1, p - 1); s = substr(s, p)
        if (high && h !~ /[a-z0-9]$/ && substr(s, 1, 8) != SELF) return 1
        gsub(/[^a-z0-9]/, "", h); if (h == REFW) return 1
        h = h "psn"; s = substr(s, 4)
      }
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
    # Does the line of a kept answer say more than a country and a date? It does with a second run of
    # words, or more than five in one. A run ends at a number, at a word about validity, and at a sign
    # that parts one thing from another. A full stop after one letter or a short form (U.S., St.) is
    # none, nor is the hyphen inside a word.
    function says_more(s,   w, n, i, b, run, runs) {
      s = tolower(s); gsub(/\342\200\231|\047/, "", s)
      while (match(s, /[.][ \t]/)) {
        b = substr(s, 1, RSTART - 1)
        s = b (b ~ /(^|[^a-z])([a-z]|st|rep|dem|fed)$/ ? " " : " 0 ") substr(s, RSTART + 1)
      }
      gsub(/\342\200[\223\224\242\246]|[ \t]-+[ \t]|--+|[,;:!?(){}<>\/|+=]|\[|\]/, " 0 ", s)
      gsub(/[ -\/:-@\[-`{-~\t]+/, " ", s); gsub(/[0-9]+/, " 0 ", s)
      n = split(trim(s), w, /[ ]+/)
      for (i = 1; i <= n; i++) {
        if (w[i] in joins) continue
        if (w[i] == "0" || (w[i] in dated)) run = 0
        else if (!run++) { if (runs++) return 1 }
        else if (run > 5) return 1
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
    # The text without the emphasis around all of it and without one full stop at its end.
    function bare(s,   stop, m) {
      while (1) {
        if (!stop && s ~ /[^.]\.$/) { stop = 1; s = substr(s, 1, length(s) - 1) }
        else if (match(s, /^(\*+|_+|`+)/) && length(s) > 2 * (m = RLENGTH) && substr(s, length(s) - m + 1) == substr(s, 1, m)) s = substr(s, m + 1, length(s) - 2 * m)
        else return tolower(trim(s))
      }
    }
    # Under the needs heading: does the line say only `none`?
    function only_none(s,   n) {
      if (!needs[sec]) return 0
      s = visible(s); sub(/^([-*+]|\342\200[\223\224])[ \t]+/, "", s); s = bare(trim(s)); n = tolower(sec)
      if (match(s, /^(\*\*|__|\*|_)/) && substr(s, RLENGTH + 1, length(n)) == n) s = substr(s, RLENGTH + 1)
      if (index(s, n) == 1) {
        s = substr(s, length(n) + 1); sub(/^(\*\*|__|\*|_)/, "", s)
        sub(/^[ \t]*(:|-|\342\200[\223\224])?(\*\*|__|\*|_)?[ \t]*/, "", s)
      }
      return bare(s) == "none"
    }
    function hand(first,   j) {
      if (!said || sec != shown) { print "a\t"; print "a\t## " sec " (" ENVIRON["PA_SIDE"] ")"; shown = sec; said = 1 }
      else if (gap) print "a\t"
      gap = 0
      print "a\t- " first
      for (j = 2; j <= na; j++) print "a\t" R[al[j]]
    }
    function none(i) { na = 0; hand("none"); fate(i, "answer") }
    # A need is the questions of its section up to the first that stands there again. One with an answer,
    # and none to the question that says what it is, is told.
    function needed(q, w, i) {
      if (q == "" || (q in has)) {
        if (begun && has["specific"] !~ /^(answer|bracketed)$/) print "p\t" begun
        split("", has); begun = 0
      }
      if (q != "") { has[q] = w; if (w == "answer" && !begun) begun = i }
    }
    # The open answer ends. Its value is read whole, as a placeholder is.
    function shut(   j, v, w) {
      if (!open) return
      open = 0; v = aval
      for (j = 2; j <= na; j++) v = v " " trim(T[al[j]])
      v = trim(v)
      if (unsaid(v)) w = noted ? (akept ? "kept" : "bracketed") : "nothing"
      else if (bracketed(v)) w = "bracketed"
      else if (akept) w = "kept"
      else { w = "answer"; hand("**" alabel ":**" (anote == "" ? "" : " " anote) (aval == "" ? "" : " " aval)) }
      if (w ~ /^(answer|kept)$/) valued[al[1]] = 1
      if (w == "kept" && (besides(anote) || says_more(aval)) && !(al[1] in F)) fate(al[1], "beside")
      else if (w == "kept") print "k\t" al[1]
      if (needs[asec]) needed(quest[al[1]], w, al[1])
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
      # The answers a question lists: from a bracket its line leaves open to the line that shuts it.
      # The record holds each line once, so a later wording of the question stands there without them.
      if (list && /^[ \t]+[^ \t]/) { choice[$0] = list; many[list]++; if (/\]$/) list = 0; next }
      list = (labelled($0) && val ~ /^\[/ && val !~ /\]$/) ? NR : 0; if (list) asks[head] = 1
      next
    }
    {
      sub(/\r$/, ""); if (FNR == 1) sub(/^\357\273\277/, "")
      R[FNR] = $0; gsub(/\302\240/, " "); sub(/[ \t]+$/, ""); T[FNR] = $0; N = FNR
    }
    END {
      SELF = FILENAME; sub(/^.*\//, "", SELF); sub(/\.md$/, "", SELF)
      keyed = "^[ \t]*[\"\047]?" REF "[\"\047]?[ \t]*:"
      if (T[1] == "---") for (i = 2; i <= N && !top; i++) if (T[i] == "---") top = i
      for (i = 1; i <= N; i++) {
        t = T[i]; s = trim(t); ours = (t in own); w = indent(t); deeper = (open && w > aind)
        if (i <= top) {
          key = match(t, /^[a-z][a-z-]*:/) ? substr(t, 1, RLENGTH - 1) : ""; kv = trim(substr(t, RLENGTH + 1))
          v = (key == REF) ? kv : ""
          if (v == "" && !ours && (t ~ keyed || refers(t, 1))) v = "!"
          if (v != "") print "r\t" i "\t" v
          if (i == 1 || i == top || v != "" || ((key in keys) && may(key, kv))) fate(i, "own"); else left(i, t, "header")
          continue
        }
        if (!ours && refers(t, 0)) { print "r\t" i "\t!"; named[i] = 1 }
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
            if (!ours && only_none(trim(substr(s, 3)))) none(i); else left(i, rest, sec == "" ? "stray" : "heading")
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
            open = 1; asec = sec; aind = w; na = 1; al[1] = i; alabel = present[id]; akept = out[id]
            anote = note; aval = ours ? "" : val; noted = !ours && words(note) != ""; quest[i] = head
            if (ours) fate(i, "own")
            continue
          }
          if (!ours && ((head in asked) || (deeper && marked))) {
            shut()
            fate(i, !(head in asked) ? (needs[sec] ? "detail" : "stray") : unsaid(val) ? "nothing" : "moved")
            continue
          }
        }
        if (ours) {
          if (t in choice) { of[i] = deeper ? al[1] : 0; if (!((of[i], t) in had)) stand[of[i], choice[t]]++; had[of[i], t] = 1 }
          if (!deeper) shut()
          fate(i, "own"); continue
        }
        if (deeper && !opens_kept(t)) { al[++na] = i; continue }
        shut()
        if (t == "") gap = 1
        left(i, t, opens_kept(t) ? "stray" : needs[sec] ? "detail" : (sec != "" && s ~ /^###/) ? "heading" : "stray")
      }
      shut(); needed("")
      for (i = 1; i <= N; i++) {
        # What names a record is told of by itself, and a sentence with an id in it as that. An answer
        # the form lists, without its fellows, was chosen.
        if (F[i] ~ /^(stray|heading|detail)$/) {
          s = tolower(visible(T[i])); while ((p = index(s, SELF)) > 0) s = substr(s, 1, p - 1) substr(s, p + length(SELF))
          if (i in named) F[i] = "own"; else if (index(s, "psn-")) F[i] = "record"
        }
        if (i in of) { g = choice[T[i]]; if (stand[of[i], g] < many[g] && !(valued[of[i]] && (quest[of[i]] in asks))) F[i] = "bracketed" }
        if (!(i in F)) wrong = 1
        print "f\t" i "\t" F[i]
      }
      if (wrong || N == 0) exit 2
    }' "$5" "$6"
}

# pa_stop <cause> <text> — the cause is one of a fixed set, which pa_count tallies.
pa_stop() { PA_CAUSE="$1"; PA_OUT=""; PA_REPORT="$2. (PA0)"; }

# pa_ranges <reason-or-empty> — of "n fate" rows on stdin, the line numbers held back.
pa_ranges() {
  LC_ALL=C awk -v W="$1" '
    function flush() { if (n) s = s (s == "" ? "" : ", ") a (b > a ? "-" b : "") }
    $2 !~ /^(stray|heading|detail|record|moved|bracketed|hidden|header|beside)$/ || (W != "" && $2 != W) { next }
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
        *) printf '%s' "A wish goes under Desires. A must-have goes under Needs in that person's saved record. Where they have none, or for this trip alone, tell it to /trip-record travelers, which keeps it as given by you." ;;
      esac
      printf '%s' " If there is nothing in it that planning should know, you can leave it: it is named here again each time." ;;
    heading)   printf '%s' "a heading that says more than the form's own. What stands under it was handed on as this person's own. If the heading says that it is somebody else's, move it to that person's file. If not, you can leave it: it is named here again each time." ;;
    detail)    printf '%s' "under the heading for needs, and not on the line of a question there. If it is part of a need, write it after Specific in that need. If it is a need, give it a Category and a Specific of its own; for having none the form's word is \`none\`, alone. The needs beside it were handed on as this person's own: if the line says that they are somebody else's, move them to that person's file." ;;
    record)
      case "$2" in
        people/*) printf '%s' "words that name another saved record. No record is read for words like these, and nothing here joins the two." ;;
        *) printf '%s' "words that name a saved record. No record is read for words like these. A form names its record by one line, \`person: psn-\` and the four characters its file name has there, between the two --- lines at the top, and /trip-record link writes it." ;;
      esac
      printf '%s' " Whatever else the line says is held back too: write it after the colon of the question it fits." ;;
    moved)     printf '%s' "a question of the form that is not under its own heading. Put it back there, with the heading worded as the form has it." ;;
    bracketed) printf '%s' "still in brackets: in square ones, which mean not answered, or in the round ones of a label with nothing after its colon. If the words are that person's answer, write them after the colon of the question they answer, without the brackets. If they are the form's own example, delete them." ;;
    hidden)    printf '%s' "inside a comment or a code block. Take it out and put it on the line of the question it answers, or delete it." ;;
    header)    printf '%s' "inside the block between the two --- lines at the top, which holds no answers. Move it to the question it answers, or delete it." ;;
  esac
}

# pa_take <engine-root> <file> <its-name> <schema> <reference-key> <side> — reads one file:
# PA_PART, its part of the output; PA_REFS, each line that names a record, as `<n> <value>`;
# PA_HELD, PA_FATES, PA_NOTE and PA_KEPT grow by it.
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
  case "$got" in 'k	'*|*'
k	'*) PA_KEPT="$PA_KEPT${PA_KEPT:+, }$3" ;; esac
  why="$(printf '%s\n' "$got" | LC_ALL=C sed -n 's/^p	//p' | LC_ALL=C awk '{ s = s (NR > 1 ? ", " : "") $1 } END { print s }')"
  [ -z "$why" ] || PA_NOTE="$PA_NOTE
$3
  line $why: a need is begun there, and nothing after Specific says what it is. It was handed on as it stands. Write there what the need is, or delete that need."
  [ -n "$held" ] || return 0
  PA_HELD="$PA_HELD
$3"
  for why in beside record heading detail stray moved bracketed hidden header; do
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

# pa_lacks <part> <part> — does the first hold an answer under a needs heading that the second has
# not, in the same words? Both as pa_take leaves them in PA_PART.
pa_lacks() {
  printf '%s\n<!-- the other -->\n%s\n' "$2" "$1" | PA_FIELDS="$PA_TABLE" LC_ALL=C awk "$PA_AWK"'
    BEGIN { n = split(ENVIRON["PA_FIELDS"], raw, "\n"); for (i = 1; i <= n; i++) { split(raw[i], c, "\t"); if (c[5]) needs[c[1]] = 1 } }
    /^<!-- the other -->$/ { other = 1; on = 0; next }
    /^## / { s = substr($0, 4); sub(/ \([^()]*\)$/, "", s); on = (s in needs); next }
    !on { next }
    { s = fold($0); gsub(/[ -\/:-@\[-`{-~\t]+/, " ", s); s = trim(s) }
    s == "" || s == "none" { next }
    !other { has[s] = 1; next }
    !(s in has) { more = 1 }
    END { exit !more }'
}

# pa_same_name <part> <part> <name-of-the-first> — may the two files be one person's? They may where
# all the words of one name stand in the other, or where one of the two has none.
pa_same_name() {
  printf 'file %s\n%s\n<!-- the other -->\n%s\n' "$3" "$1" "$2" | LC_ALL=C awk '
    function words(s, w,   n, i, c, k) {
      s = tolower(s); gsub(/\342\200\231|\047/, "", s); gsub(/[ -\/:-@\[-`{-~\t]+/, " ", s)
      n = split(s, c, " "); for (i = 1; i <= n; i++) if (c[i] != "" && !(c[i] in w)) { w[c[i]] = 1; k++ }
      return k + 0
    }
    function within(a, b,   x) { for (x in a) if (!(x in b)) return 0; return 1 }
    NR == 1 { file = substr($0, 6) }
    /^<!-- the other -->$/ { other = 1 }
    sub(/^- [*][*]Name:[*][*] /, "") { if (other) nb = words($0, b); else na = words($0, a) }
    END {
      if (!na) na = words(file, a)
      exit !(!na || !nb || within(a, b) || within(b, a))
    }'
}

# pa_record <engine-root> <trip-dir> <data-root> <form-name> — what became of the person record
# the form names, in PA_BECAME: the bearer states of reference/data-model.md § Composition,
# which owns them. A record that is there and cannot be read as text takes the state of a store
# that cannot be read. Returns 0, or 2 with the run stopped.
pa_record() {
  local store ref first name state="" cause="" part="$PA_PART" held="$PA_HELD" fates="$PA_FATES" note="$PA_NOTE" kept="$PA_KEPT" stub="" where="$4" key=person hops=0
  PA_RECORD_PART=""
  if [ -z "$PA_REFS" ]; then PA_BECAME='NOT-REFERENCING'; return 0; fi
  if [ -d "$2/people" ]; then store="$2/people"; else store="$3/people"; fi
  first="${PA_REFS#*	}"
  while :; do
    # Two lines that name one leave a second line in the value, which is then no plain id.
    ref="${PA_REFS#*	}"
    case "$ref" in
      psn-[0-9abcdef][0-9abcdef][0-9abcdef][0-9abcdef]) ;;
      *)
        state=MALFORMED cause="what names it, on line $(printf '%s\n' "$PA_REFS" | LC_ALL=C awk -F '\t' '{ s = s (NR > 1 ? ", " : "") $1 } END { print s }') of $where, is not the one line that is read: \`$key: psn-\` and the four characters its file name has there, in small letters, once, alone on a line between the two --- lines at the top"
        break ;;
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
      PA_NAMED="$PA_NAMED$ref	$4
"
      if [ "$ref" = "$first" ]; then PA_BECAME="RESOLVED, people/$ref.md, below"
      else
        PA_BECAME="REDIRECTED, $first to people/$ref.md, below"
        ! pa_lacks "$stub" "$PA_RECORD_PART" || PA_NOTE="$PA_NOTE
people/$first.md
  This record was merged into people/$ref.md, and only that one is handed on. Under Needs this one still has something that people/$ref.md does not say in the same words. If it still holds, write it there too."
      fi
      name="${4#travelers/}"
      pa_same_name "$PA_PART" "$PA_RECORD_PART" "${name%.md}" || PA_NOTE="$PA_NOTE
$4 and people/$ref.md
  The form names that saved record, and the names on the two are not the same. The answers of the record, needs among them, were handed on as those of the person the form is for. If the record is somebody else's, so are they, and the saved answers of the person the form is for were not read: /trip-record link shows whose it is and puts it right. If it is one person under two names, you can leave it: it is said here again each time."
      return 0
    fi
    # A record merged into another keeps its old answers as the receipt of the merge and no longer
    # asserts them (ADR-012), so none is handed on and none is held back.
    PA_HELD="$held" PA_FATES="$fates" PA_NOTE="$note" PA_KEPT="$kept" stub="$PA_PART"
    if [ "${PA_REFS#*	}" = "$ref" ]; then state=MALFORMED cause="line ${PA_REFS%%	*} of people/$ref.md says that it was merged into itself. Take that line out, or write there which record it was merged into"; break; fi
    if [ "$hops" -eq 1 ]; then state=MALFORMED cause="the record it was merged into was itself merged into another"; break; fi
    hops=1 where="people/$ref.md" key=merged-into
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
  PA_OUT="" PA_REPORT="" PA_CAUSE="" PA_HELD="" PA_LOST="" PA_NOTE="" PA_KEPT="" PA_NAMED="" PA_FATES="" PA_FORMS=0 PA_RECORDS=0 PA_UNREAD=0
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
  elif [ -n "$PA_KEPT" ]; then
    PA_REPORT="Only passport answers were held back, in $PA_FORMS traveller form(s) and $PA_RECORDS person record(s)."
  else
    PA_REPORT="Nothing was held back, in $PA_FORMS traveller form(s) and $PA_RECORDS person record(s)."
  fi
  [ -z "$PA_KEPT" ] || PA_REPORT="$PA_REPORT
$PA_KEPT
  The passport answer there reads as a country and a date, and planning is given none of it. A country's name cannot be told here from a few other words, so a need among them would not be seen. The documents step of a rebuild reads the whole answer, and says where there is more in it than a passport."
  PA_NOTE="$PA_NOTE$(printf '%s' "$PA_NAMED" | LC_ALL=C awk -F '\t' '
    NF { if (!($1 in n)) o[++m] = $1; who[$1] = who[$1] (n[$1]++ ? ", " : "") $2 }
    END { for (i = 1; i <= m; i++) if (n[o[i]] > 1) printf "\n%s\n  These forms name one saved record, people/%s.md, and its answers, needs among them, were handed on for each of them. A record is one person'"'"'s: /trip-record link shows whose it is and puts the others right.", who[o[i]], o[i] }')"
  PA_REPORT="$PA_REPORT$PA_NOTE$PA_LOST"
  return 0
}

# pa_model_words <engine-root> — what the model on file is read by: `l <label>` for each `field`
# row of the declaration that names the model, `r <key>` for each reserved heading key, `f <label>`
# for each question of the forms, and `w <word>` for each word of scripts/passport-words.txt. Any degenerate read returns 2.
pa_model_words() {
  local a b c d
  [ -f "$1/$PA_CONTRACT_REL" ] && [ -r "$1/$PA_CONTRACT_REL" ] || return 2
  a="$(M="$PA_TRIP_MODEL_REL" LC_ALL=C awk '
    /^```/ { on = ($0 == "```publish-contract-values"); if (on) seen++; next }
    on && $1 == "field" && $3 == ENVIRON["M"] { print "l\t" tolower($2); n++ }
    END { exit (seen == 1 && n) ? 0 : 2 }' "$1/$PA_CONTRACT_REL")" || return 2
  b="$(LC_ALL=C awk '
    /^### / { on = ($0 == "### Reserved keys") }
    on && /^> \| `[a-z]+` \|/ { split($0, c, "`"); print "r\t" c[2]; n++ }
    END { exit n ? 0 : 2 }' "$1/$PA_MODEL_REL")" || return 2
  c="$(pa_fields "$1")" || return 2
  d="$(LC_ALL=C awk '/^#/ || $0 == "" { next } /^[a-z][a-z ]*$/ { print "w\t" $0; n++; next } { bad = 1 } END { exit (n && !bad) ? 0 : 2 }' "$1/$PA_WORDS_REL" 2>/dev/null)" || return 2
  printf '%s\n%s\n%s\n' "$a" "$b" "$d"
  printf '%s\n' "$c" | LC_ALL=C awk -F '\t' '{ print "f\t" $2 }'
}

# pa_said — PA_OUT as one line an answer: the key of the form's file name, a tab, the answer in
# plain words, and one line with no answer for each form there is. What a saved record says is
# said by the form that names it.
pa_said() {
  printf '%s\n' "$PA_OUT" | LC_ALL=C awk "$PA_AWK"'
    function words(s) {
      gsub(/\342\200[\223\224\246]/, " ", s); gsub(/[ -\/:-@\[-`{-~\t]+/, " ", s)
      return tolower(trim(s))
    }
    function flush() { if (key != "" && a != "") print key "\t" words(a); a = "" }
    /^<!-- answers of / {
      flush(); key = $0; sub(/^.*travelers\//, "", key); sub(/\.md[, ].*$/, "", key)
      key = tolower(key); gsub(/[^a-z0-9]/, "", key); print key "\t"; next
    }
    /^<!-- end of / { flush(); key = "" }
    /^(<!--|## |$)/ { flush(); next }
    /^- / { flush(); a = $0; sub(/^- (\*\*[^*]*:\*\*)?/, "", a); next }
    { a = a " " $0 }
    END { flush() }'
}

# pa_model_read <words> <file> — the model on file, read once, with what pa_said prints on stdin.
# It judges nothing: each line of an older one that is not blank gets one fate, by where it stands
# and by whether it holds a word of scripts/passport-words.txt or opens with a label kept out.
#   s <state> <line>         current, or older; line, the first that opens with a label kept out
#   e <name>                 an entry begins: its name, or nothing where that is not to be told
#   h <text>                 a heading for the lines handed on after it
#   f <line> <fate> <text>   cross, show, loose, other, word, place, rest or none, as the head has them
#   z <lines>                the end, and how many lines were to get a fate
pa_model_read() {
  PA_WORDS="$1" PA_MK="$PA_MARK_KEY" PA_MV="$PA_MARK_VALUE" LC_ALL=C awk "$PA_AWK"'
    BEGIN {
      FS = "\n"; MARKS = "`?\\[(OPERATOR-PROVIDED|THIRD-PARTY|ERASED|ROSTERED|OFF-PAGE)\\]`?"
      k = split(ENVIRON["PA_WORDS"], raw, "\n")
      for (i = 1; i <= k; i++) { split(raw[i], c, "\t"); if (c[1] == "l") lab[++nl] = c[2]; else if (c[1] == "w") { sub(/y$/, "(y|ie)", c[2]); list = list (list == "" ? "" : "|") c[2] } else if (c[1] == "r") res[c[2]] = 1; else asked[c[2]] = 1 }
    }
    function words(s) { gsub(/\342\200[\223\224\246]/, " ", s); gsub(/[ -\/:-@\[-`{-~\t]+/, " ", s); return tolower(trim(s)) }
    function letters(s) { gsub(/[^a-z]+/, " ", s); return trim(s) }
    function id(s) { s = tolower(s); gsub(/[^a-z0-9]/, "", s); return s }
    function dash(s) { return s ~ /:[*_` ]*(\342\200[\223\224]|-)$/ }
    # Which label kept out of the model is the first word, whatever stands before it?
    function kept(s,   i) {
      s = fold(s)
      do {
        sub(/^[^a-z]+/, "", s)
        for (i = 1; i <= nl; i++) if (index(s, lab[i]) == 1) return lab[i]
      } while (sub(/^[a-z][a-z0-9]*[>;]/, "", s))
      return ""
    }
    # Does the text hold a word of the list, or does it or a cell of it open with such a label?
    # lone, whether it is a label with nothing after it, so that what follows is its answer.
    function hot(s,   c, k, j, w, t, row) {
      row = s ~ /^\|/; w = kept(s); if (row) { k = split(s, c, "|"); for (j = 2; j <= k; j++) if (kept(c[j]) != "") w = 1 }
      t = letters(tolower(s)); lone = !row && !dash(s) && (s ~ /:[*_` ]*$/ || (t == w && s !~ /[0-9]/)); t = " " t " . " letters(fold(s)) " "
      if (match(t, " (" list ")s? ")) {
        w = 1; if (RSTART == 1 && !row && !dash(s) && s !~ /[0-9]/ && substr(t, RLENGTH + 1) ~ /^((and|or|number|no|country|expiry|details|status|visas?|passports?) )*\./) lone = 1
      }
      return w != ""
    }
    # Which block does the line open: need, desire or other? lead, by which words; more, whether it says anything else.
    function opens(s,   big, j) {
      big = s ~ /^(#|\*\*|__)/; gsub(/`?\[[A-Z-]+\]`?/, "", s); j = match(s, /^(\*\*|__)[^*_]+(\*\*|__)/) ? RLENGTH : index(s, ":")
      lead = words(j ? substr(s, 1, j) : s); more = j && words(substr(s, j + 1)) != ""
      if (lead ~ /^(stand in )?(needs?|desires?|wishes)$/ && (big || lead ~ /s$/)) return lead ~ /need/ ? "need" : "desire"
      if (big && lead ~ /^(source|derived|party|facets|(trip level|lifecycle) facets)$/) return more = "other"
      if (!big || (blk ~ /^[nd]/ && s !~ /^#/) || lead !~ /^(needs?|desires?|wish(es)?) | (needs?|desires?|wish(es)?)$/) return ""
      more = 1; return lead ~ /(^| )needs?( |$)/ ? "need" : "desire"
    }
    # The heading of an entry: a name, which ends at a bracket, a stop, a dash or a long number, and
    # marks. more, whether it says anything else. A deeper one opens an entry where it has the mark.
    # One that names needs or wishes and nobody known ends the entry above, and opens a block in none.
    function headed(s,   l, op, h, r, o) {
      match(s, /^#+/); l = RLENGTH; op = index(s, "[OPERATOR-PROVIDED]"); o = opens(s)
      if (l > 2 && ((!op && l > level) || o != "")) return 0
      level = l > 2 ? l : 2; blk = name = marks = told = ""; whole = give = 0; kind = "loose"
      h = r = trim(substr(s, l + 1)); gsub(MARKS, "", r); sub(/`?\[.*$/, "", h); h = trim(h); key = id(h)
      if (match(h, /[(),:;\/|"<>=]|\342\200[\223\224\246]| - /)) h = trim(substr(h, 1, RSTART - 1))
      if (hot(h)) h = ""; else if (h !~ /^per-[0-9a-f]+$/ && match(h, /[0-9][0-9][0-9]/)) h = trim(substr(h, 1, RSTART - 1))
      if (!(key in form) && !(key in res)) key = id(h)
      if (key in res) kind = "out"
      else if (o ~ /^[nd]/ && key != "desire") { if (!(key in form) && (!op || key ~ /^(needs?|desires|wishes)$/)) return 0; blk = o }
      more = 1; if (kind == "out" || (l == 1 && !op)) return 1
      more = (h != trim(r))
      while (match(s, MARKS)) { marks = marks " " substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH) }
      name = h; whole = give = (op && h != ""); kind = (marks ~ /ERASED/ && !give) ? "gone" : (key in form) ? "filed" : "bare"
      if (!more && marks !~ /ERASED/) told = h
      return 1
    }
    # Is it word for word in a form of that person, or does it only say that there is none?
    function held(s, key,   w, a, b, i) {
      w = words(s); if (w ~ /^(none|unknown|unanswered|not stated)( (recorded|stated|given|supplied|on file))?$/) return 1
      if (i = index(s, ":")) { b = substr(s, 1, i - 1); sub(/^[^A-Za-z]+/, "", b); if ((trim(fold(b)) in asked) || fold(b) ~ /^(needs?|desires?)$/) a = words(substr(s, i + 1)) }
      for (i = 1; i <= ns; i++) if (sk[i] == key && (index(sw[i], " " w " ") || (a != "" && index(sw[i], " " a " ")))) return 1
      return 0
    }
    NR == FNR { if ($0 != "") { split($0, c, "\t"); form[c[1]] = 1; sk[++ns] = c[1]; sw[ns] = " " c[2] " " }; next }
    { sub(/\r$/, ""); if (FNR == 1) sub(/^\357\273\277/, ""); R[FNR] = $0; gsub(/\302\240/, " "); sub(/[ \t]+$/, ""); L[FNR] = $0; N = FNR }
    END {
      if (L[1] == "---") for (i = 2; i <= N && !top; i++) if (L[i] == "---") top = i
      for (i = 2; i < top; i++) if (L[i] ~ ("^" ENVIRON["PA_MK"] "[ \t]*:")) { v = L[i]; sub(/^[^:]*:/, "", v); seen++; good += trim(v) == ENVIRON["PA_MV"] }
      for (i = top + 1; i <= N && !at; i++) if (kept(L[i]) != "") at = i
      if (seen == 1 && good == 1 && !at) { print "s\tcurrent\t0\nz\t0"; exit }
      print "s\tolder\t" (seen == 1 && good == 1 ? at : 0); kind = "loose"; level = 2; gap = 1
      # Each line joins an item: a heading, a list item, a row, or a paragraph and what runs on.
      for (i = top + 1; i <= N; i++) {
        s = trim(L[i]); if (s == "") { gap = 1; continue }
        T = L[i]; gsub(/\t/, "    ", T); match(T, /^ */); d = RLENGTH; o = ""
        is = s ~ /^([-*+]|[0-9]+[.)])[ \t]/ ? "list" : s ~ /^\|/ ? "row" : "text"
        if (d < 4 && s ~ /^#+([ \t]|$)/ && headed(s)) is = "name"
        else if (is == "text" && (o = opens(s)) != "") {
          # In a section of the engine only a line that opens with the word begins one, and it is of nobody.
          if (kind == "out" && lead ~ /^(stand in )?(needs?|desires?|wish(es)?)( |$)/ && !(id(lead) in res)) kind = "loose"
          is = "block"; blk = kind == "out" ? "" : o; give = whole || (name != "" && index(s, "[OPERATOR-PROVIDED]"))
        }
        if (is != "text" || gap || (was != "text" && was != "list") || s ~ /^#/) {
          ty[++n] = is; dep[n] = d; bl[n] = blk; gi[n] = give; kd[n] = kind; ky[n] = key; mo[n] = more; far[n] = gap || was != is
          nm[n] = "## " name (whole ? marks : ""); st[n] = !whole; say[n] = told; v = letters(fold(s))
          # Outside a block a list item that opens with the word is a label: for its line, and for all indented under it.
          if (is ~ /^(name|block)$/ || d <= under) tag = ""
          if (is == "list" && tag == "" && blk !~ /^[nd]/ && v ~ /^(stand in )?(needs?|desires?|wish(es)?)( |$)/) {
            tag = v ~ /^(stand in )?need/ ? "need" : "desire"; under = d; hand = kind != "gone" && (give || (name != "" && index(s, "[OPERATOR-PROVIDED]"))) }
          if (tag != "") { bl[n] = tag; gi[n] = hand }
          ti[n] = s ~ /^#/ || (match(s, /^(\*\*|__)[^*_]+(\*\*|__)/) && hot(substr(s, 1, RLENGTH)))
        }
        it[i] = n; tx[n] = tx[n] " " s; if (hot(s)) ho[n] = 1; was = is; gap = 0
      }
      # An item with such a word owns what is indented under it, the rest of its table where it is the
      # top row, and what follows where it is a label alone: the next item, or all up to the next block.
      for (k = 1; k <= n; k++) {
        t = trim(tx[k]); if (ty[k] ~ /^(name|block)$/) veil = nxt = 0; if (far[k]) tab = 0
        if (ty[k] == "name") continue
        if (hot(t) || ho[k]) {
          own[k] = 1; if (far[k] && ty[k] == "row") tab = 1
          if (veil != 2) { veil = (ty[k] !~ /^(list|row)$/ && (lone || (ti[k] && !dash(t)))) ? 2 : 1; from = dep[k]; nxt = lone }
        } else if (veil == 2 || tab || (veil && dep[k] > from)) { own[k] = 1; nxt = 0 }
        else if (nxt) { own[k] = 1; nxt = 0; tab = (ty[k] == "row") }
        else veil = 0
      }
      was = 0
      for (i = top + 1; i <= N; i++) if (k = it[i]) {
        s = trim(L[i]); b = bl[k] ~ /^[nd]/; z++
        if (k != was) { if (ty[k] == "name" || (kd[k] == "loose" && kd[was] != "loose")) { print "e\t" say[k]; put = ""; if (gi[k]) print "h\t" (put = nm[k]) }; was = k }
        none = (ty[k] ~ /^(name|block)$/ && !mo[k] && (ty[k] != "name" || kd[k] != "bare" || gi[k])) || words(s) == "" || (dash(s) && (own[k] || !b))
        if (kd[k] == "out" || ty[k] == "name") f = none ? "none" : kd[k] ~ /^[ofl]/ ? "rest" : "place"
        else if (b && own[k]) f = none ? "none" : "word"
        else if (b && gi[k] && !(ty[k] == "block" && !mo[k])) f = "cross"
        else if (none || (b && kd[k] == "filed" && !gi[k] && held(trim(tx[k]), ky[k]))) f = "none"
        else if (b && kd[k] ~ /^[fbl]/ && !gi[k]) f = kd[k] == "filed" ? "other" : kd[k] == "bare" ? "show" : "loose"
        else f = (kd[k] ~ /^[fl]/ && !gi[k]) ? "rest" : "place"
        if (f == "rest" && index(s, "[OPERATOR-PROVIDED]")) f = "place"
        if (f == "cross") {
          if (put == "") print "h\t" (put = nm[k])
          v = st[k] ? "**Stand-in " bl[k] "s** `[OPERATOR-PROVIDED]`" : bl[k] == "need" ? "**Needs**" : "**Desires**"; if (v != put) print "h\t" (put = v)
        }
        print "f\t" i "\t" f "\t" (f ~ /^(cross|show|other|loose)$/ ? R[i] : "")
      }
      print "z\t" z + 0
    }' - "$2"
}

# pa_told <fate> <heading> <with-text> — the lines of one fate, under a heading, by the name of
# their entry and their numbers, with what they say where that is to be told. Nothing where there are none.
pa_told() {
  pa_got | K="$1" H="$2" W="${3:-}" LC_ALL=C awk -F '\t' '
    function flush() { if (a) s = s (s == "" ? "" : ", ") a (b > a ? "-" b : ""); a = 0 }
    function out() { flush(); if (s != "") { if (!n++) print ENVIRON["H"]; printf "  %sline %s\n%s", who, s, t }; s = t = "" }
    $1 == "e" { out(); who = $2 (($2 == "") ? "" : ", ") }
    $1 != "f" || ($3 == "none" && ENVIRON["W"] == "") { next }
    $3 != ENVIRON["K"] { flush(); next }
    { if (!a) a = $2; b = $2; if (ENVIRON["W"] != "") t = t "      " substr($0, length($1 $2 $3) + 4) "\n" }
    END { out() }'
}

# What pa_model_read printed. Never a here-document: it holds what people wrote.
pa_got() { printf '%s\n' "$PA_GOT"; }

# pa_version <file> — the first `schema-version: <n>` of a file, or nothing.
pa_version() { LC_ALL=C awk '{ sub(/\r$/, "") } v == "" && /^schema-version:[ \t]*[0-9]+[ \t]*$/ { v = $0; gsub(/[^0-9]/, "", v) } END { if (v != "") print v }' "$1" 2>/dev/null; }

# pa_model <engine-root> <trip-dir> <how> — sets PA_MSTATE (none, current, older), PA_MOUT, what is
# handed on of the model, and PA_MREPORT, what the organizer is told. how: `model`, only the state;
# `looked`, the organizer has seen the account of an older one; anything else, an older one stops
# the run. It uses PA_OUT as pa_place_trip left it. Returns 0, or 2 with the run stopped.
pa_model() {
  local f="$2/$PA_TRIP_MODEL_REL" words n old told PA_GOT
  PA_MSTATE=none PA_MREPORT="" PA_MOUT="<!-- the traveller model this run replaces: none is on file -->"
  if [ ! -e "$f" ] && [ ! -L "$f" ]; then return 0; fi
  if ! pa_text "$f"; then
    pa_stop model "$PA_TRIP_MODEL_REL is empty or cannot be read as text. Save it as plain UTF-8 text, or delete it if nobody typed anything into it, and run this again"
    return 2
  fi
  if ! words="$(pa_model_words "$1")"; then
    pa_stop declaration "$PA_CONTRACT_REL, $PA_MODEL_REL or $PA_WORDS_REL does not say what stays out of the traveller model"
    return 2
  fi
  n="$(pa_version "$1/$PA_MODEL_SCHEMA_REL")" old="$(pa_version "$f")"
  if [ -z "$n" ]; then pa_stop declaration "$PA_MODEL_SCHEMA_REL does not say its version"; return 2; fi
  if [ "${#old}" -gt 9 ] || [ "${old:-0}" -gt "$n" ]; then
    pa_stop model "$PA_TRIP_MODEL_REL was written by a newer version of the engine than this one. Nothing is written over it. Update the engine, then run this again"
    return 2
  fi
  PA_GOT="$({ pa_said; echo; } | pa_model_read "$words" "$f")"
  # Every line that is not blank has its fate, or the reading is not used.
  n="$(pa_got | LC_ALL=C awk -F '\t' '$1 == "s" { s = $2 " " $3 } $1 == "f" { c++ } $1 == "z" { ok = ($2 == c + 0) } END { if (ok) print s }')"
  PA_MSTATE="${n% *}" n="${n#* }"
  case "$PA_MSTATE" in
    current) PA_MOUT="<!-- the traveller model this run replaces: current. Read it before you write -->"; return 0 ;;
    older) ;;
    *) pa_stop uncounted "$PA_TRIP_MODEL_REL could not be read through, which is a fault of this script"; return 2 ;;
  esac
  if [ "$n" -gt 0 ]; then
    PA_MREPORT="Line $n of $PA_TRIP_MODEL_REL opens with a word that is kept out of that file, so no planning step is given it."
  else
    PA_MREPORT="$PA_TRIP_MODEL_REL was written by an earlier version of the engine, which kept passport answers in it, so no planning step is given it."
  fi
  if [ "$3" = model ]; then return 0; fi
  told="$(pa_told cross "Kept, word for word, because you gave it:" 1
    pa_told other "Not kept, because that person's form has it in other words or not at all. Check that the form says each of these:" 1
    pa_told show "Not kept: of somebody with no form, and without the mark of what you gave. Say again now what still holds:" 1
    pa_told loose "Not kept: under Needs or Desires, and in nobody's own entry. Say again now what still holds, and for whom:" 1
    pa_told word "Not kept, and not shown here: the line has a word such as passport, visa or documents, or belongs to one that has. A passport answer goes in that person's own form. If it is a need or a wish, say it again now:"
    pa_told place "Not kept, and not shown here: what is neither a need nor a wish, in an entry you gave or of somebody with no form. Most of it is the planner's own. If you typed something there that still holds, say it again now:")"
  told="$told${told:+
}All the rest is written again from the forms and from trip-context.md. If somebody typed anything else into that file, look at it now: it is not kept"
  if [ "$3" != looked ]; then
    PA_MOUT=""
    pa_stop entry "$PA_MREPORT It is about to be written again, and nothing is written yet. Read this, say again what has to be kept, and then say to go on.
$told"
    return 2
  fi
  PA_MREPORT="$PA_MREPORT
$told."
  PA_MOUT="<!-- the traveller model this run replaces: older. Do not open it. What the organizer gave in it for a need or a wish follows, word for word, every line indented -->
$(pa_got | LC_ALL=C awk -F '\t' '
    $1 == "h" { print "    " substr($0, 3); n += ($2 ~ /^## /) }
    $1 == "f" && $3 == "cross" { print "    " substr($0, length($1 $2 $3) + 4) }
    END { print "<!-- end of the older model: " n + 0 " entries kept -->" }')"
  return 0
}

# pa_times <trip-dir> — when each of the two files of a rebuild was last written, in milliseconds where
# the file system keeps them: `<model>:<presence>`, 0 for one that is not there. GNU's form comes
# first: its `stat -f` is another option, which answers with something else.
pa_times() {
  local f t out=""
  for f in "$PA_TRIP_MODEL_REL" "$PA_PRESENCE_REL"; do
    t="$(stat -L -c %.3Y "$1/$f" 2>/dev/null || stat -L -f %.3Fm "$1/$f" 2>/dev/null)"
    t="${t//[!0-9]/}" out="$out:${t:-0}"
  done
  printf '%s\n' "${out#:}"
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
  for w in answer kept own nothing stray heading detail record moved bracketed hidden header beside; do
    printf 'lines-%s: %d\n' "$w" "$(LC_ALL=C awk -v W="$w" '$2 == W { n++ } END { print n + 0 }' <<<"$all")"
  done
  printf 'stops-%s: %d\n' declaration "$sd" trip "$st" unreadable-form "$su" other "$sx"
}

pa_usage() {
  cat <<'USAGE'
place-traveler-answers.sh — each traveller's answers, under the questions they answer

  place-traveler-answers.sh --data-root <dir> --trip <slug> [--looked]
  place-traveler-answers.sh --data-root <dir> --trip <slug> --model [--since <n>:<n>]
  place-traveler-answers.sh --data-root <dir> --count

  --data-root  the directory whose trips/<slug>/ and people/ are read (required)
  --trip       the resolved trip slug
  --looked     the organizer has seen what an older traveller model holds, and says to go on
  --model      only what the traveller model on file is: current, older or none
  --since      what step 1 of this rebuild printed for step 4: a model is then current only where it
               and the presence file were both written after that step
  --count      every trip under --data-root, as numbers only: for whoever maintains the engine,
               to see how the rule falls over filled forms without reading one. No verb runs it.

Exit 0 handed on, 2 stopped (stdout empty), 3 no traveller form on file.
With --model: 0 current, 3 none, 4 older, 5 unwritten (with --since), 2 stopped.
USAGE
}

pa_main() {
  local data="" slug="" count=0 how="" since="" now left="" root rc
  while [ $# -gt 0 ]; do
    case "$1" in
      --data-root|--trip|--since)
        if [ $# -lt 2 ] || [ -z "$2" ]; then
          printf 'PA0: the flag %s takes a value and none was given\n' "$1" >&2
          pa_usage >&2
          return 2
        fi
        case "$1" in --trip) slug="$2" ;; --since) since="$2" ;; *) data="$2" ;; esac
        shift 2
        ;;
      --count) count=1; shift ;;
      --looked|--model) how="$how${1#--}"; shift ;;
      *) printf 'PA0: unknown argument\n' >&2; pa_usage >&2; return 2 ;;
    esac
  done
  if [ -z "$data" ] || { [ -z "$slug" ] && [ "$count" -eq 0 ]; } || { [ -n "$slug$how" ] && [ "$count" -eq 1 ]; } || [ "${#how}" -gt 6 ] ||
    { [ -n "$since" ] && { [ "$how" != model ] || ! [[ "$since" =~ ^[0-9]+:[0-9]+$ ]]; }; }; then
    printf 'PA0: --data-root is required, with either --trip or --count; --looked or --model goes with --trip, and --since <n>:<n> with --model\n' >&2
    pa_usage >&2
    return 2
  fi
  root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  if [ "$count" -eq 1 ]; then pa_count "$root" "$data"; return 0; fi
  case "$slug" in
    .|..|*/*|-*) printf 'PA0: the trip slug is not a single path segment\n' >&2; return 2 ;;
  esac
  if [ "$how" = model ]; then
    PA_OUT=""
    if [ ! -d "$data/trips/$slug" ]; then printf 'the trip directory does not exist. (PA0)\n' >&2; return 2; fi
    pa_model "$root" "$data/trips/$slug" model || { printf '%s\n' "$PA_REPORT" >&2; return 2; }
    if [ "$PA_MSTATE" = current ] && [ -n "$since" ]; then
      now="$(pa_times "$data/trips/$slug")"
      case "${now%:*}" in 0|"${since%:*}") left="$PA_TRIP_MODEL_REL" ;; esac
      case "${now#*:}" in 0|"${since#*:}") left="$left${left:+ and }$PA_PRESENCE_REL" ;; esac
      if [ -n "$left" ]; then
        printf 'Not written since this rebuild began, whatever the step that writes it says: %s. This run has no new model.\n' "$left" >&2
        printf 'unwritten\n'; return 5
      fi
    fi
    printf '%s\n' "$PA_MSTATE"
    case "$PA_MSTATE" in
      current) return 0 ;;
      none) printf 'No traveller model is on file.\n' >&2; return 3 ;;
      *) printf '%s\n' "$PA_MREPORT" >&2; return 4 ;;
    esac
  fi
  pa_place_trip "$root" "$data/trips/$slug" "$data"
  rc=$?
  if [ "$rc" -ne 2 ]; then pa_model "$root" "$data/trips/$slug" "$how" || { rc=2; PA_MREPORT=""; }; fi
  printf '%s\n' "${PA_MREPORT:+$PA_MREPORT

}$PA_REPORT" >&2
  [ "$rc" -eq 2 ] || printf '%s\n<!-- step 4 asks with: --since %s -->\n\n%s\n' "$PA_MOUT" "$(pa_times "$data/trips/$slug")" "$PA_OUT"
  return "$rc"
}

# Run only when executed directly; sourcing exposes the functions without dispatch. Same shape
# as scripts/project-traveler-data.sh.
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
  pa_main "$@"
fi
