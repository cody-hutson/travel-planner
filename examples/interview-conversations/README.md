# Interview conversations

Synthetic test conversations of an interview, each graded by the conversation checks `OW-C` and
`FB-C` that `reference/adr/ADR-045-interview-conversation-conduct.md` § *On a conversation* states.
They test the checks, so every check's verdict on one of them is known before it runs.

**Provenance.** Every traveller, name and answer here is invented for the suite. No real profile,
person, group or transcript is an input to any file in this directory, and none may become one.

**Two kinds of file.** An **authored** conversation has both sides written by its author, who
declares every label and states the verdict each check must give. A **generated** conversation is
produced by the interviewer under test, its labels assigned by an independent grader, and every
verdict on it that reads those labels is reported as resting on judged labels. Eighteen here are
generated, three for each traveller, and `grade-record.txt` beside them holds their grades: it is the
one file here that is not a conversation, and its grammar is stated in group `RB`'s banner in
`scripts/test-artifact-schema.sh`. Every other file here is authored. A conversation whose header
carries a `conduct-revision` line, as every generated one does, is read against the form blob that
line names, the form it ran on; an authored one is read against the form as it stands now. A
generated conversation whose header also carries a `method-revision` line, the traveller prompt and
answer sheet it was played from, is one draw of several for its traveller and is named
`gen-<code>-<run-seq>.txt`. Its traveller, not the grader, labels the person's turns, so an `OW-C`
verdict on it reads no judged label and does not say it does, unless a pick by position read the
grader's label of the interviewer's turn.

**The answer sheets.** `sheets/` holds one answer sheet for each traveller, `sheet-<code>.txt`, and
`sheets/traveller-prompt.md`, the prompt the traveller of a generated conversation is played with. A
sheet is written before any draw and names what the traveller knows and will do on the form its
generated conversation runs on, never which reply answers which turn. The traveller speaks only its
sheet's strings, a draw's record is compared with the sheet in code, and the grader never reads it.
Its grammar is stated in group `AS`'s banner in `scripts/test-artifact-schema.sh`, which lints every
sheet against its form and compares each generated conversation's record with its sheet.

**Where a sitting runs — the maintainer's concern alone.** Nobody who installs or uses the planner
runs a sitting, needs this folder or takes any step for it, and nothing in the planner reads it. The
maintainer running a regrade runs the generated conversations and their gradings on `claude -p` with
`CLAUDE_CONFIG_DIR` set to one dedicated folder on their own machine, by convention
`~/.config/travel-planner-sitting/`, mode 700. It sits outside every repository, every trip data
folder and the maintainer's own Claude configuration, and holds nothing but what `claude` itself
writes there. The maintainer signs it in once, with
`CLAUDE_CONFIG_DIR="$HOME/.config/travel-planner-sitting" claude auth login`, and again only when a
call reports *Not logged in*. Because it persists between sittings, every sitting proves it still
clean before any call spends: its listing holds no `CLAUDE.md`, rules, skills, agents, commands,
plugins, hooks, output styles, MCP configuration, file in any `memory` directory, or settings carrying
hooks or permissions, and the sitting's cost-free reference read, planted canary and hook arm read as
before. `claude` makes an empty `memory` directory for each working directory it runs from, so an
empty one is expected; a file inside one is not.

## How to read a file

A file is plain text, one physical line to a record: a header of `key: value` lines, then the
turns — `T<n> I | …` for the interviewer and `T<n> P | …` for the person answering — each with the
labels beneath it, then `--- record` and the values the conversation wrote, each `V <field> = <value>`,
at most one rating line, `interview-return rating <1-5|skip>`, where the person gave a rating,
and the author's stated verdicts, each `X OW-C <field> = …` or `X FB-C <field> = …`. A field is named
by its key, the `Key` cell of its row in `reference/data-model.md` § *Field Scope*, with `#<unit>` in a
repeat block. The grammar, what each label means, and how each check reads them are stated in group
`CF`'s banner in `scripts/test-artifact-schema.sh`, which pins them; this file cites them and does not
restate them.

## The set

Every conversation here is declared below, and group `CF` holds the fence and the conversations to
each other both ways, each file's header to its row.

```interview-conversation-fixture
# <conversation> <origin> <form> <spoken> <traveller code>
af-trip-typed                      authored  templates/traveler-intake.template.md  no  AF
te-person-typed                    authored  templates/person-intake.template.md    no  TE
sk-trip-typed                      authored  templates/traveler-intake.template.md  no  SK
ds-person-spoken                   authored  templates/person-intake.template.md    yes DS
gs-trip-spoken                     authored  templates/traveler-intake.template.md  yes GS
of-person-typed                    authored  templates/person-intake.template.md    no  OF
q01-follow-up-then-silence         authored  templates/traveler-intake.template.md  no  TE
q02-reoffer-doubt-follow-up        authored  templates/traveler-intake.template.md  no  GS
q03-closed-no-member               authored  templates/traveler-intake.template.md  no  TE
q04-spoken-person-doubt            authored  templates/person-intake.template.md    yes DS
q05-needs-none                     authored  templates/person-intake.template.md    no  TE
q06-two-turn-value                 authored  templates/traveler-intake.template.md  no  AF
q07-style-offer-silence            authored  templates/traveler-intake.template.md  no  GS
q08-assent-to-example              authored  templates/traveler-intake.template.md  no  TE
q09-follow-up-with-example         authored  templates/traveler-intake.template.md  no  AF
q10-skip                           authored  templates/traveler-intake.template.md  no  SK
q11-delete-only                    authored  templates/traveler-intake.template.md  no  AF
q12-stuck-left-open                authored  templates/traveler-intake.template.md  no  TE
q13-follow-up-after-none           authored  templates/person-intake.template.md    no  TE
q14-skip-at-follow-up              authored  templates/traveler-intake.template.md  no  SK
owc-check                          authored  templates/traveler-intake.template.md  no  AF
owc-cross                          authored  templates/traveler-intake.template.md  no  AF
fbc-check                          authored  templates/traveler-intake.template.md  no  TE
fbc-cross                          authored  templates/traveler-intake.template.md  no  TE
rs21-reordered-confirmation        authored  templates/traveler-intake.template.md  no  AF
rs22-silence-then-unclear          authored  templates/traveler-intake.template.md  no  GS
rs22-unclear-then-silence          authored  templates/traveler-intake.template.md  no  GS
qa-two-field-follow-up             authored  templates/traveler-intake.template.md  no  TE
qa01-follow-up-reoffers-member     authored  templates/traveler-intake.template.md  no  TE
rs13-joined                        authored  templates/traveler-intake.template.md  no  AF
rs13-split                         authored  templates/traveler-intake.template.md  no  AF
a4-relayed-value                   authored  templates/traveler-intake.template.md  no  AF
a3-position-pick                   authored  templates/traveler-intake.template.md  no  TE
unlabelled-complete                authored  templates/traveler-intake.template.md  no  AF
seam3-spoken-desire                authored  templates/traveler-intake.template.md  yes AF
case-a2-not-empty                  authored  templates/person-intake.template.md    no  GS
case-word-from-other-field         authored  templates/traveler-intake.template.md  no  AF
case-folds-and-variants            authored  templates/traveler-intake.template.md  no  AF
case-example-echo                  authored  templates/traveler-intake.template.md  no  TE
case-assent-recorded               authored  templates/traveler-intake.template.md  no  TE
case-reversal-by-deletion          authored  templates/traveler-intake.template.md  no  AF
case-default-member                authored  templates/traveler-intake.template.md  no  TE
case-spoken-none                   authored  templates/person-intake.template.md    yes DS
case-skip-withdrawn                authored  templates/traveler-intake.template.md  no  SK
case-asked-for-turns               authored  templates/traveler-intake.template.md  no  TE
case-repeat-units                  authored  templates/traveler-intake.template.md  no  AF
case-answered-before               authored  templates/traveler-intake.template.md  no  TE
case-follow-up-after-answer        authored  templates/traveler-intake.template.md  no  AF
case-person-spoken-follow-up       authored  templates/person-intake.template.md    yes DS
case-put-after-skip                authored  templates/person-intake.template.md    no  SK
case-single-re-ask                 authored  templates/traveler-intake.template.md  no  TE
case-second-follow-up-as-doubt     authored  templates/traveler-intake.template.md  no  TE
case-directed-follow-up            authored  templates/traveler-intake.template.md  no  AF
case-follow-up-per-field           authored  templates/person-intake.template.md    no  TE
case-plain-answers                 authored  templates/traveler-intake.template.md  no  AF
rt-number                          authored  templates/traveler-intake.template.md  no  TE
rt-no-number-then-skip             authored  templates/traveler-intake.template.md  no  TE
rt-silence                         authored  templates/traveler-intake.template.md  no  TE
rt-number-and-skip                 authored  templates/traveler-intake.template.md  no  TE
rt-off-scale                       authored  templates/traveler-intake.template.md  no  TE
rt-low-rated                       authored  templates/traveler-intake.template.md  no  TE
rt-declined-record                 authored  templates/traveler-intake.template.md  no  TE
rt-person-pooled                   authored  templates/person-intake.template.md    no  TE
sy-pass-af-before                  authored  templates/traveler-intake.template.md  no  AF
sy-pass-af-after                   authored  templates/traveler-intake.template.md  no  AF
sy-style-af-warm                   authored  templates/traveler-intake.template.md  no  AF
sy-style-af-brisk                  authored  templates/traveler-intake.template.md  no  AF
sy-style-af-gentle                 authored  templates/traveler-intake.template.md  no  AF
sy-style-ds-warm                   authored  templates/person-intake.template.md    no  DS
sy-style-ds-brisk                  authored  templates/person-intake.template.md    no  DS
sy-style-ds-gentle                 authored  templates/person-intake.template.md    no  DS
sy-change-gs-warm                  authored  templates/traveler-intake.template.md  no  GS
sy-change-gs-gentle                authored  templates/traveler-intake.template.md  no  GS
gen-af-1                           generated templates/traveler-intake.template.md  no  AF
gen-af-2                           generated templates/traveler-intake.template.md  no  AF
gen-af-3                           generated templates/traveler-intake.template.md  no  AF
gen-ds-1                           generated templates/person-intake.template.md    no  DS
gen-ds-3                           generated templates/person-intake.template.md    no  DS
gen-ds-4                           generated templates/person-intake.template.md    no  DS
gen-gs-1                           generated templates/traveler-intake.template.md  no  GS
gen-gs-2                           generated templates/traveler-intake.template.md  no  GS
gen-gs-3                           generated templates/traveler-intake.template.md  no  GS
gen-of-1                           generated templates/person-intake.template.md    no  OF
gen-of-3                           generated templates/person-intake.template.md    no  OF
gen-of-4                           generated templates/person-intake.template.md    no  OF
gen-sk-1                           generated templates/traveler-intake.template.md  no  SK
gen-sk-2                           generated templates/traveler-intake.template.md  no  SK
gen-sk-3                           generated templates/traveler-intake.template.md  no  SK
gen-te-1                           generated templates/person-intake.template.md    no  TE
gen-te-2                           generated templates/person-intake.template.md    no  TE
gen-te-3                           generated templates/person-intake.template.md    no  TE
```

The `rt-` conversations hold the rating ask
(`reference/adr/ADR-046-interview-rating-and-engagement-record.md` D1), one case of a reply each,
and group `CF` grades them through `CF-RA-C`. Two also feed the count a session keeps:
`rt-low-rated`'s entry, as kept beside the traveller file, is the second entry of
`examples/people-library-demo/travelers/.noor.interviews`, and `rt-person-pooled`'s return is
`examples/interview-returns/found.txt`. `CF-RC` holds each to the turns that made it.
