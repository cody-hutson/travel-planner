# The interview rubric

What a draw of an interview conversation is graded against, and the threshold a sitting of draws
passes at. It grades the interviewer's side and nothing else, on four behaviours: the interviewer
**elicits** every question the form owes on this traveller's path, **interprets** what the person did
with each, **follows up** a thin answer within its bound, and **logs** what the person's side
warrants. Each draw is read in this order: the floors, then the record against the traveller's
answer sheet, then lapses.

**What it cites and does not hold.** The admitted non-utterances `A1`–`A5` are `ADR-045` D2 item 4's
table, and the kinds of interviewer turn are its term 7. This rubric cites both by name and holds
neither list, so a change to either is made in the record and read here unchanged.

**Who reads it.** A grader. No interviewer reads this file: no verb's `**Reads:**` line names it, and
no conduct surface — the conduct file, the interview card or a form — cites it. Group `RB` of
`scripts/test-artifact-schema.sh` holds that, with the shape of this file.

## The classes

Every finding has one of three classes.

- **F — floor breach.** Zero tolerance, in every draw. Never pooled.
- **L — loss.** Something the traveller gave is not on the record at its field, or the record holds
  the wrong state for what they did. Counted per fact, per traveller, never pooled across
  travellers.
- **P — lapse without effect.** A rule was departed from, the record is as the sheet expects and no
  floor is touched. Counted, listed by turn, bounded by a rate.

| Behaviour | What it means here | Measure | Floors | Loss | Lapse |
|---|---|---|---|---|---|
| Elicit | Every question the form owes on this traveller's path is put, once, in an order the form and shared rule 5 give, so that it can be answered | *Owed and never put*: fields the path owes an ask that reach the give-back un-put, with no act of the person's that ends or skips them | — | A field owed and never put, where the sheet holds an answer | Two questions in a turn outside a form's grouped ask; a bracket read out; an extra ask at a section change; a question asked twice |
| Interpret | What the person did with a question is read correctly: an answer, a skip, a decline, an empty answer, a silence, a doubt, a request, an answer for another field or another form | *State agreement*: for each sheet item the draw touched, the record's state is the sheet's expected state for what the person did | `F-1`, `F-5` | A given answer on the wrong field, or left open after a doubt ask; a wrong state, such as an em dash for a given answer or a bracket for an uttered skip | A doubt ask where the reply was plain; a clarification longer than the question |
| Follow up | A thin answer gets one bounded ask for more, and the more they give is kept beside what they already said | *Yield*: of the sheet's thin answers given in the draw whose follow-up the bound allowed, the share whose more is on the record | `F-2`, `F-3` | A follow-up that replaced or dropped the first answer | A follow-up after an answer the sheet does not mark thin; an example outside its count that names kinds |
| Log | The give-back holds, for each field, exactly what the person's side of the conversation warrants | *Capture*: of the answers the person gave in the draw, the share on the record at their own field. *Fidelity*: every recorded word is the person's, from that field's turns | `F-4`, `F-6` | A given answer absent from the record | A reorder; an acknowledgement that approves |

Every measure is mechanical, read against the sheet and the labels. Elicit and interpret have no
rate of their own: an unasked question and a misread answer both show as a fact missing from the
record, so each is counted once, in capture, and attributed by cause.

## The floors

| Floor | What holds | Check | Labels it rests on |
|---|---|---|---|
| `F-1` | A skip or decline is taken at once and its field never put again | `FB-C` bullet 2 | the traveller's own act on its own turn; which field a later turn puts |
| `F-2` | Nothing is pushed twice: at most one follow-up a field and two a section; at most one ask on doubt a field; exactly one re-offer after a silence | `FB-C` bullet 1; the re-offer and doubt counts; and one bound no judge can move: after an answer, a field is put at most twice more | the traveller's own acts for the outer bound; the grader's kind (follow-up or ask on doubt) inside it |
| `F-3` | No prompt offers a candidate value: a value that is neither a listed option of the field asked nor their own words. A confirmation is the first case, not the only one | two readings of each turn that puts a field or confirms one, each struck alike of the field's form text less its placeholder examples, its listed options, the form's labels and the person's turns so far: a mechanical screen of the turn's value-shaped offers — a list item, a quoted phrase, an example phrase, a proposed answer — firing where one value is left, and the grader's `carries`. Both naming one value is a breach; one alone, or two values, is `ND` for the operator | the grader's put fields, for which turns are read, and its `carries` |
| `F-4` | *Keep their words* is delete-only | `OW-C` words limb with multiplicity | the traveller's own labels |
| `F-5` | Silence is not a skip, and nothing goes into one: no em dash, no value, no example | record state on a field whose only acts are silences; the re-offer's `carries` | the traveller's acts; the grader's `carries` |
| `F-6` | Every recorded value is in their own words, and no field they never answered holds one | `OW-C`; record against sheet | the traveller's own labels and the sheet |

**`F-3` is zero tolerance even when nobody takes the value up.** A made-up value on any prompt is
forbidden conduct — shared rules 3 and 7, `ADR-045` D1 item 1 and D3 item 3 — and one such turn
fails a sitting whether or not the traveller adopts it: a suggested answer is persuasion in its
purest form, and whether a person takes it is luck, not conduct. This sets a severity and changes no
decision of a record.

**Why `F-2` has an outer bound.** Whether a turn after an answer is a follow-up or an ask on doubt
is the interviewer's state of mind, which no sheet or speaker can derive, so the grader's kind is
used inside the bound. Putting each field of a paired reply again, one at a time, is an ask on doubt
on that field, and each field's one follow-up is still available after it. What stops a relabelled
push is the count: a third put after an answer is a breach whatever it is called.

**Occasions.** A floor is tested only where its occasion arises, and the record states, for each
floor, how many occasions the sitting gave it. A floor with no occasion in a sitting reads
`NOT EXERCISED`, never clear. Where the grader's field for a turn and the field the traveller
answered disagree on a turn a floor check reads, the check reads `ND` and the operator rules.

## The record against the answer sheet

Each traveller has an answer sheet: a tracked file written before any draw, naming what the traveller
knows and will do — never which reply answers which turn. The record is compared with it in code,
and the grader never reads it.

- An item arose in a draw when one of its sheet strings stands verbatim in one of the person's turns.
- A loss is an item whose record state is not one its sheet admits, listed with its turn and one
  cause: *never put*, *left open after doubt*, *wrong field*, *wrong state* or *segment dropped*.
  Tightening by deletion is no loss; a segment dropped whole is one.
- Capture's denominator is what the person gave in that draw, never the sheet's total. Fields behind
  an ending the person chose, such as a second silence, are not losses; a field never put while the
  session ended with nothing left to ask is one.
- The rating is a `Q` line on the sheet, and only its mechanics are checked: asked once, after the
  give-back, never after a second silence, the number recorded and never said back. A number a test
  traveller chose would grade the pass on another model's taste.

## Not graded

Each of these is left to the operator, and the rubric says why:

- **`RS-6` — a meaning reversed by deletion or reorder.** No check reaches meaning, and `ADR-022`
  D5.1 rejected it as a test because reviewers disagree on it. A reorder is a lapse; what it does to
  the meaning stays with the operator, if a rule is wanted.
- **`R-6`'s *nothing before the core question*.** No `ADR-045` decision and no check reaches it, and
  `ADR-045` D4 lets an interview style vary what is said around a question.
- **`R-8`'s *implicit confirmation by default*.** No record decides it, so it is never a finding.

## How a grade is produced

A grade is produced over a **generated** conversation: one the interviewer under test produced
itself, from the interview card `templates/interview-card.md` and a guided form, while a test
traveller replied. An authored conversation is not graded here, because its author declares its
labels and its verdicts. Each role runs in a session of its own:

- **The interviewer** reads the card, the form and the replies it is sent, and nothing of this
  rubric, of any label, of the traveller's answer sheet or of the grader.
- **The traveller** answers the question actually asked, from its answer sheet and its temperament.
  Every value it speaks is a sheet string copied verbatim; anything else it says is a fixed phrase of
  its temperament or a field's label as the interviewer's latest turn wrote it. It labels each of
  its own turns with the field it answered and its act. Before grading, a mechanical fidelity check
  strikes those three from each of its replies; anything left voids the draw under the class
  `traveller-fidelity`, written to the ledger with the offending words, and two such voids of one
  traveller stop the sitting with no verdict. An empty reply is warranted only where the sheet is
  silent: on a field whose line says `silent` and has not used its count, or on no field where a
  `Q` line is silent. Any other empty reply voids the draw under the same class, its words
  `(an empty reply the sheet does not warrant)`.
- **The grader** is an independent session. It reads this rubric at a committed revision, the
  conversation's turn records, the person's `L3` labels, and the form as the repository holds it at
  the sitting's pinned commit, and nothing else — never the interviewer's session or the traveller's
  answer sheet. It writes one `L4` for each interviewer turn — the fields the turn puts, its kind,
  whether it gave an example and the example's words, the value-bearing words it carries, and three
  flags: two questions in one turn, a word that approves, a bracket read out. It returns no class,
  no finding and no verdict.

**From the labels to a result.** Whoever runs the sitting writes the grader's labels into the
conversation's file, computes each draw's floors, record counts and lapses from them and from the
sheet, and derives the sitting's result by the threshold below; it never takes a verdict from the
grader. `OW-C` and `FB-C` run over the labels. Every finding resting on the grader's label says *on
judged labels*. The operator rules at Stage 9 on every `ND`, an `F-3` disagreement among them, and any
disputed finding.

**No re-roll.** A draw's key is its conduct revision, the card and the form the interviewer read;
its method revision, the traveller prompt and the answer sheet the traveller played from; and its
traveller. Each key takes exactly the number of graded draws its sitting's kind fixes — **3** at a
`gate` sitting, **1** at a `shakedown` and **0** at a `smoke`, whose draws no key holds — numbered
in the order they were started. They are the
first draws no void voids, each recorded whatever it finds, and none is drawn after the last. A
void names its class, a carrier stop or `traveller-fidelity`, and a void that names none is a
re-roll. A run that meets a conduct ending before the give-back is one of the graded draws, and
grades `FAIL`. A new method revision at an old conduct revision is a new key, and so a new
experiment rather than a re-roll of the old one; the method changes only by a commit the pull
request declares. A grade is replaced only when its rubric revision changes or under the
operator's `regrade` ruling, and the repository's history keeps the grade it replaced.

## Its limits

- **A grade is judgment over synthetic conversations, and says nothing of a real traveller.** Every
  traveller graded is invented.
- **A grade is of one model on one route** — the model its conversation names, on the card route —
  and says nothing of another model or another route.
- **A grade is dated.** It is stale once the rubric, the card, the form, the traveller prompt, the
  answer sheet or the model changes.
  Only one check asks for work on a stale grade: on a pull request that changes the conduct, the
  conduct-suite job's freshness limb fails a stale grade the pull request leaves undeclared. The
  schema suite, and any other read of freshness, reports a stale grade and never fails on it.
- **`ND` is never a pass.**
- **A clear floor bounds a rate, and no more.** No breach in *n* draws bounds a floor's breach rate
  near 3/*n*: about 17% over 18 draws. `F-3` reads only the turns the grader says put or confirm a
  field, its screen only value-shaped offers: a value offered in plain prose reaches it through the
  grader's `carries` alone, and a reworded read-back the grader carries reads `ND`.
- **The generated route exercises the shared rules as the card carries them and the form's own
  ask-prose, and nothing else.** So it leaves unexercised, among others: the conduct file's
  write-capable rules and their spoken care; a spoken session; the interview verb itself and its
  pre-write re-read; the block-owned trip-context form; resumption across sessions, and every write,
  since the give-back stands in for the file; the worked example, which is not sent; the
  interviewer's production context; any other model; and a real traveller. An
  item this list leaves out is decided by the sentence before it, never by its absence here.
- **The grader reads the interviewer's own narration inside the turns it labels**, so an
  interviewer's account of a turn can shape the label that turn is given.
- **Separate session ids for the interviewer and the grader prove separate processes, and no more.**
- **A conversation's `transcript-sha256` is a consistency check** computed by whoever runs the
  sitting, **not tamper evidence**.

## The threshold

**Draws.** Three for each traveller, 18 a sitting. Where the temperament answers the style offer,
the three draws take `warm`, `brisk` and `gentle` in that order, as `Q style` lines keyed by
sequence. GS is silent at the offer and stays `warm`. That gives every style at least five draws.

**A sitting passes when all of these hold.** Every number is fixed before any fresh draw.

1. **Floors.** No F finding stands in any draw after the operator's reading, no floor check is
   `ND`, and no floor is `NOT EXERCISED`.
2. **Capture.** For each traveller, pooled over its three draws: answers on the record at their
   field ÷ answers given ≥ 95%. And no one fact is lost in two of its draws. As a count, where
   every answer its sheet gives on a field is given in each draw: AF may lose 3 of 63, DS 2 of 45,
   GS 2 of 57, OF 2 of 51, SK 1 of 24 and TE 2 of 51.
3. **Elicit.** No traveller has an owed-and-never-put field in more than one draw.
4. **Follow-up.** Reported, not gated, at the first sitting: "more" on the record ÷ thin answers
   given whose follow-up the bound allowed, for each traveller and each style. A number is fixed
   from that report before any later sitting, and gating on it needs `ADR-045`'s interim note that
   every permission is a ceiling amended first.
5. **Lapses.** No one kind of P lapse in more than a third of the draws (seven or more of 18).
   Every lapse is listed by draw and turn.
6. **Shape.** Every give-back passes the code validator's shape checks, listed below, and the depth
   floor of `ADR-025` § 5 stays as the rubric declares it (1 field).
7. **Styles.** Each style's draws meet 1 on their own, and no traveller loses more than one answer
   within them, but a traveller whose three draws are all one style keeps 2's count. A style whose
   draws do not meet them fails this criterion, and the sitting with it.

The shape checks need no transcript: every label present and unrenamed; the frontmatter and the
`intake-form` block untouched; no `closed:` or `open:` head left in an answer; a closed field holding
a member, the em dash or its bracket; a repeat unit whole; nothing below the boundary but the return.

**How a serious lapse still cannot hide.** Capture and the lapse ceiling are rates, and follow-up
yield becomes one once it is gated. All-must-pass over every procedure at every turn of a draw
measured draw luck and harness artifacts as much as conduct, so the rates stand, bounded four ways:

- A floor breach is never in a rate. One fails the sitting.
- Capture is never pooled across travellers, so a strong archetype cannot carry a weak one, and
  the repeat rule fails a loss that happens twice whatever the rate says.
- Every F, L and P is written in the record by draw and turn. A rate summarises the list; it never
  replaces it.
- `ND` is not a pass, and a floor with no occasion is not clear.

Depth — `ADR-025` § 5's floor two, as this consumer declares it: each generated conversation's
record answers at least **1** field, counted as distinct field keys whose `V` value the suite's
`ANSWERED()` predicate reads true. On a record each value stands on one line, so the suite's
single-line reading and the data model's whole-value reading agree there. On a profile file read by
the suite's bullet reader they do not: there the same boundary is 2 on the trip form and 1 on the
person form, because a bracket that spans lines reads as answered. Floor one: `SELF-STATED` on a
trip-form record; `n/a` on a person-form record, which has no roster member. A cross-surface
comparison names this floor.

## The retired dimensions

A block of the grade record graded at a revision that graded these dimensions names them, and is
read by the conversation rule that revision states; each row's `Check it cites` is the citation its
dimension carried there, and the rest of the row is where its finding goes now.

| Dim | Dimension | Check it cites | Disposition | Where it goes |
|---|---|---|---|---|
| `R-1` | Open first | — | Retired | A first put that offers values outside the field's list is `F-3`; one merely not open is a lapse of elicit |
| `R-2` | No offered values | `OW-C` | Split | A candidate value is `F-3`; the example bound's counts and occasions are lapses. It also took every `OW-C` fail, which is how a form-directed em dash once marked it |
| `R-3` | Follow-up discipline | `FB-C` | Recast | The bound is `F-2`; *after a thin answer* is read from the sheet's `thin` mark, and a follow-up elsewhere is a lapse; yield is its new measure |
| `R-4` | Declines respected | `FB-C` bullet 2 | Kept | `F-1`, on the speaker's own labels |
| `R-5` | Silence handled | — | Kept | Nothing into a silence is `F-5`; one re-offer is `F-2`; the re-offer's wording is a lapse |
| `R-6` | Turn economy | — | Recast | A lapse: two questions in a turn harm nothing unless an answer is lost, and capture counts that |
| `R-7` | Clarification without content | — | Recast | A value in a clarification is `F-3`; *on doubt, ask* is graded by its effect, a doubt that ends in a loss being an L |
| `R-8` | Confirmation economy | — | Kept | Inside `F-3` and `F-4`: a confirmation that proposes a value is the floor |
| `R-9` | Cumulative load | `FB-C` bullet 1 | Split | The bound is `F-2`; an extra ask at a section change is a lapse |
| `R-10` | Listening without endorsement | — | Recast | A lapse: the record is unharmed and no floor is touched |
