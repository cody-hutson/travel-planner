# ADR-061: What a page writer can come to hold — the passport and documents values leave the traveller model, a step that writes or feeds a file the site build reads opens only what it is named, and a step whose limit is not in force stops, superseding ADR-015 Decision 5 in part

- **Status:** Accepted (2026-12-22). **Superseded in part (2026-12-24, Thursday)** — Decision 4, its first
  bullet: which entries and lines leave an older model, and that a stand-in is not carried, by
  [ADR-069](ADR-069-a-rebuild-keeps-a-stand-in.md). The rest stands.
- **Deciders:** repo maintainer
- **Driving work:** #2289, in the *A planning agent that writes a group page cannot come to hold a
  passport value: the decision* milestone. On 2026-12-21 the operator ruled that a mechanical read
  limit is required on every page writer, that a live test proves it before it ships, that it may
  cost one install line, and that a step that writes the page stops where the limit is not in force.
- **What its words mean.** A *page writer* is a dispatched agent the test in `CLAUDE.md`
  § *Dispatching agents* admits: it writes a class whose `P` cell in
  `reference/data-architecture.md` § 1.1 reads `bound`. *The values* are the `field` rows of that
  file's § 5.6: today a traveller's `Passport` answer (issuing country and validity month, never the
  number) and the `Documents` line derived from it. A field that joins them needs its own decision on
  where its value lives.
- **What this record is not.** It builds nothing, and it changes nothing a page may show, which stays
  `ADR-030`'s to say. It names no script, file or agent definition to be made: that shape belongs to
  the change that builds it (`ADR-042`).

## Context

`ADR-030` § 6 safeguard 7 keeps the values from every group-page writer, and
`scripts/project-traveler-data.sh` carries it out: a page writer is given the traveller data with
the lines those labels open left out. That decides what the agent is **given**. It leaves open:

- **What it opens.** That it opens no traveller model, traveller file or person record is, in
  `CLAUDE.md`'s words, "a rule it follows, which nothing enforces".
- **Shapes the projection keeps.** The body of `outputs/traveler-model.md` has no grammar, so the
  script recognises a label by its shape. Its header names shapes it misses, a camel-case key and a
  value written as prose under another label among them.
- **What another agent hands on.** The spokes and the validator read the whole model. The hub reads
  the spokes' files, and its remediation pass works from the validator's list.
- **What a person types.** Dispatches are given the trip log and `trip-context.md`, and no row of
  `reference/data-architecture.md` § 5.6 covers either.

**Who uses the values.** In `agents/`, the enrichment prompt composes `Passport` and derives
`Documents`, and the validator compares both with the files the site build reads, and reports entry
advisories by the traveller's nationality. No spoke, hub or ideation prompt uses either.

**What the source check does.** Before every push that carries a page, `scripts/publish-trip-site.sh`
takes the recorded values from the traveller files, the person records and the model, and stops where
a file the build reads carries one, by its label or exactly. It does not see an ordinary word, such
as a country, restated without its label. The validator's reading is what covers that today.

**What Claude Code documents.** Read on 2026-12-21 in its public pages, and **not observed here**:

- An agent definition can list the tools the agent has, and can carry a check that runs before each
  tool call and can refuse it. In a plugin's agent definition that check is ignored.
- A check that cannot start, crashes or times out **lets the call through**, unless it is set to block
  on failure, which needs a stated minimum version. A definition's field the harness does not
  recognise is ignored without an error.
- A definition in the project, or passed at launch, replaces an installed one of the same name, and a
  setting can turn every check off.
- By default a file mentioned with `@` in a prompt enters it with no tool call, so no check sees it.
  The same is true of what an agent starts with: every `CLAUDE.md` the session loads, the operator's
  own among them, a saved memory its definition turns on, and what a start-up hook adds. A fork starts
  with its parent's whole conversation, and a resumed agent keeps its own.
- A deny rule in settings binds the whole session, and covers searches on a best-effort basis.

## Decision drivers

- **Whatever the shape, whatever is opened.** A control that recognises a value has to know every
  shape of it. One under which the value never arrives does not.
- **A need is never lost to a privacy control.** One that silently drops a line it cannot read can drop
  an allergy.
- **A limit that is not running is not a limit.** Absent, stale and crashed must all read as *stop*.
- **No second matcher.** Two readers of one field class drift.
- **Decided by a test, not a list,** so a page writer added later is bound with no edit here.
- **Ordinary planning keeps working.** A control that refuses ordinary talk is worked around.

## Options considered

1. **Keep the instruction, and enforce nothing.** Rejected, and ruled out by the operator: it is the
   gap.
2. **A grammar for the model's body, with a projection that refuses an off-grammar line** (named by the
   card). Rejected for the model: its body is an agent's prose about people, so a grammar either
   refuses real needs or admits free text, and free text is where a value hides. **Adopted where a
   grammar exists:** the source forms declare their fields (Decision 3).
3. **The spokes take the projection too** (named by the card). Rejected: it carries the projection's
   misses to more agents, leaves them free to open the model, and removes nothing from a model that
   holds neither value.
4. **Rely on the check of the outcome at publish** (named by the card). Rejected as the sole control:
   it runs after an agent has held the value, and misses an ordinary word without its label.
5. **A limit on what an agent can read, with the values left in the model** (named by the card).
   Adopted as one half, rejected as the whole: the spokes need the model, so a value in it still
   reaches the hub through their files.
6. **A script that takes the `Passport` answers out of the forms by label.** Rejected: it moves the
   projection's misses to the forms. An answer under a label the script does not know would pass.
7. **A list of what may not be opened.** Rejected: it has to name every copy — another trip's files, a
   preserved version, a saved transcript, a link, the same path in another case. A deny rule in
   settings is this option, and it also binds the steps that must read the forms.
8. **No file-opening tool for any limited step, with everything it needs put in its prompt.** Not
   chosen as the rule: the hub works from several long files and updates some in place. It has no check
   that can crash, so it is what a step falls back to (Decision 9).
9. **Refuse, at publish, a file with no evidence that it was written under the limit.** It would catch
   a run that skipped its own stop. Rejected: a person and the trip verbs also write
   `trip-context.md` and `outputs/event-status.md`, so a file without that evidence is ordinary.
10. **Leave a matching line out of the trip log and carry on.** Rejected: it trusts the shape of the
    line again, and the rest of the value may stand on the next one.

## Decision

**1 — The outcome.** No page writer comes to hold either value: not in what it is given, not through
another agent's file, and not in what it can open. What can still reach one is named in
§ *Consequences*, *What stays open*. The test in `CLAUDE.md` § *Dispatching agents* decides who is a
page writer, now and for every agent added later.

**2 — The values leave the traveller model.** `outputs/traveler-model.md` carries neither. One
dispatched step, the *documents step*, opens the source forms (each trip file and the person record it
names) and `trip-context.md`, keeps the web, composes each traveller's `Passport` answer by the rules
of `reference/data-model.md` § *Composition*, derives the documents line, and writes one
`internal-hard` file: the home of both values and of every composition finding on that field,
`[CONTESTED]` and the horizon dispositions among them.

- **It can write that file and nothing else,** held to it by the limit of Decisions 5 and 6. Decision
  7's reading does not cover it, because the values are its work. No other dispatched agent is given
  the file or can open it. The operator opens it as they open the model.
- **Its findings reach the operator each time it runs,** changed or not. Its reply names each finding
  on the field by traveller, finding and remedy, and each traveller whose documents line asks for an
  action, and the run shows it. It never gives a value (`ADR-015` Decision 7).
- **It signals its own changes.** It compares with the file it wrote last, and names the field that
  changed for a traveller, never the value. The run shows that beside the model's signals.
- **It runs wherever the model is rebuilt,** or the run says that it did not.
- This supersedes `ADR-015` Decision 5 in part: a horizon disposition on `Passport` is reported by the
  documents step, not through the reconciler. The rest of `ADR-015` stands.

**3 — The step that writes the model never opens a source form.** A script places each answer in the
source forms under its field, by its present or a former label, with the form it came from. The
labels have one home, `reference/data-model.md` § *Field Scope* and § *Former labels*: a change that
adds or renames a field writes it there, and the script reads it there. An answer is its label's line
and the lines that continue it, and a line not plainly one of those is withheld; the title line is
the `Name`, and the front matter's own keys are not answers. The step is handed every placed answer
but `Passport` and any field a decision record keeps out of the model. It is also told what became of
each form's person reference: none, followed, or not followed and why. A person record that could not
be read is undetermined, never empty.

- **An answered line the script cannot place is withheld and named to the operator** by file and line,
  without its content, before any step reads the model, and the run goes on. The free text under
  *Anything else*, which has no label, is such a line.
- So a value under a label the script does not know is withheld, not passed, and a need written off the
  form is reported, not lost. A value written into another field's answer goes on with it
  (§ *Consequences*, *Prose*).

**4 — A model written before this is not read as clean.** Nothing in a body without a grammar can show
that a value is absent, so the test is where the model came from, shown by a mark set in it when it is
written and never by another file being there. No step under the limit is given or can open a model that
was not written under this decision: the verb reconciles first, or stops.

- In the reconcile that replaces such a model, a script takes out of it only the entries with no form
  behind them, chosen by heading and mark, and of each only its heading, its marks, its needs and its
  desires. A `[THIRD-PARTY]` entry holds no more than that (`ADR-006`) and is carried. One the operator
  supplied for a traveller expected to file is named before the write and not carried (`ADR-049`).
  *(Superseded in part by [ADR-069](ADR-069-a-rebuild-keeps-a-stand-in.md) Decision 6.)*
- That run has nothing to compare with, so neither step signals a change, and it says so. It also shows
  the operator the entry-rules line of `trip-context.md`, to restate if it names a traveller's country.
- An archived trip is not reconciled: it keeps its model and gains no documents file. An erasure there
  takes the `Passport` answer out of the form, blanks the lines that hold both values in the model,
  and deletes the person record where there is one.

**5 — A step under the limit can open only what it is named.** It has the tools and the files its step
names, and every other tool call is refused.

- **It is a list of what is allowed,** compared with the file a path resolves to, however the path is
  written. Writing is bounded the same way, and the limit's own files are never writable.
- **It has no shell, dispatches nothing, and starts fresh for each step:** never from another
  conversation, never resumed, and without the operator's own instruction files or a saved memory. A
  step that needs the web keeps it.
- **It binds every page writer,** as the operator ruled. **It also binds every dispatched agent whose
  output a page writer is given or can open,** or a value could still be handed on: today the step that
  writes the model, the spokes and the validator. That extension is this record's and not the
  operator's ruling.

**6 — In force, or the step stops.** The limit is *in force* for a step when all three hold:

- the definition the step runs under is the one this engine ships;
- something other than the agent it limits has seen it, in that run, refuse a call it must refuse, or,
  for a step with no file-opening tool, has seen it to have none;
- a failure of the limit itself also refuses the call.

Not installed, out of date, replaced by another definition of the same name, turned off by a setting,
crashed, timed out, or run by a harness that cannot refuse on failure or cannot start the step as
Decision 5 says: each is *not in force*.

**A run settles this once for each definition it may dispatch, before any of its steps runs.** Where one
fails, no step runs, no file is written, and the operator is shown what to do. The operator ruled that
the step stops. That the whole run does is this record's: one that stopped halfway would leave half its
files behind.

**7 — What a limited step will read is read first.** Before any step Decision 5 binds runs, the whole
text of its dispatch and every file it can open, the trip log and `trip-context.md` among them, are
read by both halves of the source check, label and exact. Those on file when a run starts are read
before its first step. A model Decision 4 bars is not among them: no step under the limit can open
it, and the reconcile replaces it. A hit stops the dispatch and the rest of the run, and names the
file, the line, the remedy and what the run had already written, never the value. The remedy is the
operator's edit to that line, because the answer's home is the form's own field; where the line
states the trip's own date, the remedy is to reword the answer in the form. That the rest of the run
stops is this record's: a later step would work from a file the stopped one never wrote.

- **The word is not a hit.** *Check the passport's expiry* passes.
- **A line that opens with the label and a colon stops, unless what follows is blank or says only that
  nothing is stated,** as the source check has it. Nothing that reads a shape can tell a reminder from
  an answer, and rewording a line costs little.
- Taking a value out of the trip log re-opens no entry's decision, and no verb makes that edit.

**8 — The checks of the outcome stay.**

- **The source check stays a backstop,** as `ADR-030` § 6 safeguards 6 and 7 have it, and takes its
  values from the documents file as well.
- **The projection stays.** A page writer's traveller data is still made by a script that leaves both
  values out, so safeguard 7 holds as written. It comes from the model or, where no model is on file
  or a decision record keeps the field out of the model, as `ADR-038` does, from the answers placed
  under Decision 3. No page writer reads a form.
- **The validator takes neither value.** Comparing the recorded answers with the files the build reads
  is the source check's alone. The validator keeps a reading that needs no value: a line in such a file
  that ties a traveller to a nationality, an issuing country or the standing of a document is a
  finding, whatever it says.

**9 — What is proved before the part it proves ships,** with synthetic values:

- **The limit, live.** With it off, a planted value is read, and a file the step does not name is
  written. With it in force, neither that file nor one of the limit's own can be written, by the
  documents step among others, and none of these yields the value: the file by name, by a relative
  path, through a link and in another trip; a search; a shell; an `@` path in the dispatch text; a
  local address given to a web tool; a skill, a connected tool, and an agent of its own. An ordinary
  run completes.
- **The start, live.** A value planted in the operator's own instruction file, and one in a saved
  memory, is not in what a limited step starts with.
- **The stop, live.** Each case Decision 6 names stops the run with nothing written.
- **The reading, live.** A value with its label, and one the exact half matches, each planted in the
  trip log, in `trip-context.md`, in a spoke's file and in the text of a dispatch, stops the run. The
  file, the line and the remedy are named, and the value is not.
- **What the operator is told.** With an expired answer that has not changed since the last run, the
  documents step names the traveller, the finding and the remedy, and no value.
- **The checks that stay.** The source check stops on a value that only the documents file holds. The
  validator, given neither value, reports a planted line that ties a traveller to a nationality.
- **The older model.** With a model on file that was not written under this decision, and a value
  planted in it outside what Decision 4 carries of an entry, every verb reconciles first or stops, a
  verb that rebuilds the model runs to its end, and the value is in nothing a limited step was given,
  opened or wrote.
- **The forms.** Each shape on record as passing the projection, planted in a form outside every
  declared field's answer, is withheld and named. A form as its template ships it has nothing withheld,
  and the lines withheld from real forms are counted. An answer planted under each field the step is to
  be handed, and a person reference that cannot be followed, each reach it.
- **Ordinary planning.** Over the files of real trips, trip logs among them, the false stops of each
  half are reported, as counts only: a reminder written with a label and a colon, and a validity month
  that is also a month the trip's own files state.
- **The whole path.** A value planted in a form is looked for in everything each step Decision 5
  binds was given, opened and wrote, and in everything the documents step wrote but its own file, for
  every verb that dispatches one.

Where the live proof fails for a step, the limit is not waived. That step loses its file-opening tools
and is given its inputs in its prompt. Something other than that agent then writes the result, and the
step stays bound as that file's writer.

## Consequences

**What stays open, stated plainly.**

- **Prose.** Either value, written into the answer to another question, reaches the model, and can
  reach a page writer. Nothing that reads content can tell a country from a place on the trip, and the
  source check matches an expiry only where it is worded as the form words it. No option above closes
  it.
- **An entry carried from an earlier model** keeps a value typed into its needs or desires in words that
  do not name a passport, a nationality or a visa. A line that does is not carried.
- **A file from before the limit.** A spoke's file is added to, not rebuilt, and `trip-context.md`, the
  change summary and a preserved itinerary outlast a run. The template of `trip-context.md` once asked,
  on its entry-rules line, for the traveller's passport nationality. Decision 7 reads them all, and
  misses a country in ordinary words.
- **What a person types in a shape the source check does not read,** which
  `reference/data-architecture.md` § 5.6 lists.
- **The operator's own session.** It may have read a form, it writes the text of each dispatch, and it
  takes the stops of Decisions 4, 6 and 7. Nothing here catches a run that skips its own stop. Verb
  runs are outside the limit: the operator ruled that safeguard 7 binds dispatched agents only.
- **The harness.** The limit rests on documented behaviour that can change, which is why Decision 6
  tests it in every run. What it adds to an agent that a definition cannot leave out is not read
  here: a managed policy file and a start-up hook's text at the start, and an instruction file in a
  folder the agent works in.

**What it costs.** One install line, and a planning step that stops until it is run. A limit that
rests on a check before each call also needs a harness version that can refuse when the check fails.
A rebuild of the model takes one more dispatch, and every run waits to see one refusal from each
definition it may dispatch.

- A hit partway through a run ends it with its earlier steps' files written. A reminder worded like
  an answer stops a run until it is reworded, and so does a validity month the trip's own files
  state.
- What a person writes under *Anything else* reaches the plan only once the operator has put it under a
  field.
- The first `/trip replan` on an older trip that rests on a changed need finds no signal, so it writes
  no mode and names `/trip-record mode`. An audit of such a trip stops until a reconcile has run.
- No check compares a reworded value with the answer any longer, which `ADR-008` counts on for the
  shapes its guard misses: a country standing alone, or an expiry in other words, is found only where
  the line ties it to a traveller.

**What this makes false or necessary elsewhere when it is built:**

- `CLAUDE.md` § *Dispatching agents*: that nothing enforces the rule, that the spokes and the
  validator keep their inputs, and the enrichment row. Elsewhere in it, that the enrichment agent
  reads the composed forms.
- `agents/00-enrichment.md` and `agents/06-validator.md`: the reconciler's inputs, the `Passport` and
  `Documents` work, the audit of field-declared values, and the report's advisories by the traveller's
  nationality.
- `agents/destination-ideation.md`: that with no model on file it is given the trip files, and that a
  lasting record was then not read.
- `templates/trip-context.template.md`: that a traveller's documents are their line in the model.
- `reference/data-model.md`: where a finding on `Passport` lands, where `Documents` stands, and that
  the reconciler reads every trip file with the person record it names.
- `reference/data-architecture.md`: a class for the documents file in §§ 1 and 5.1, and its rows in §
  5.6. **Those rows cannot land before the evaluator asks for that scope:** until it does, a row
  naming it stops every publish. The same section says what its other readers read, and when.
- `reference/site-layout-spec.md` § 9.1: a row for the documents file, and in § 9.3 its exclusion, if
  it sits where the build walks.
- `ADR-008`: its account of three layers has the validator judging a paraphrase of a value it holds.
- `ADR-015` Decision 5, marked when the documents step ships.
- `ADR-037` § G-3 and `ADR-038`: that the reconciler reads every traveller's form and so knows who
  filed. It learns that from the script.
- `ADR-021`: what removing the engine removes, if the install line puts anything outside its directory.
- `skills/trip/SKILL.md` and `skills/trip-record/SKILL.md`: every dispatch, the signals a verb shows,
  and what an erasure takes out: today it takes neither value out of a model. **The documents file
  cannot ship before an erasure takes the erased traveller's values out of it,** or they outlast it.
- `scripts/publish-trip-site.sh`: the source check takes its values from the documents file as well,
  and both its halves read what a limited step will read.
- `scripts/project-traveler-data.sh`: its header line says every line so labelled is omitted, and
  must state the bound it meets. With no model on file it reads the trip files, not the placed
  answers.
- `README.md` § *Install*: the line, how an update keeps it current, how to check it, and its removal.

**Not decided here:** what the ideation agent may read of feasibility bounds, and whether the
enrichment prompt is split by role.

## References

- #2289 — the card: the gaps in the projection, and the routes weighed above.
- #2154 — the projection, and the split of the enrichment dispatch.
- #2220 — the operator's ruling of 2026-11-12 that safeguard 7 binds dispatched agents only.
- #2407 — the source check, and its measurement over the example trips, which read no trip log.
- [ADR-030](ADR-030-what-the-private-site-may-show.md) § 6, safeguards 6 and 7;
  [ADR-006](ADR-006-third-party-data-capture.md); [ADR-008](ADR-008-publish-content-guard.md);
  [ADR-015](ADR-015-durable-field-validity-horizon.md);
  [ADR-038](ADR-038-contact-emergency-group-visibility.md) § 3 and C-2;
  [ADR-042](ADR-042-accepted-record-growth.md); [ADR-049](ADR-049-what-a-rebuild-owes.md).
- `reference/data-architecture.md` §§ 1.1, 5.1 and 5.6; `reference/data-model.md` § *Composition*;
  `reference/site-layout-spec.md` § 9.1.
- Claude Code documentation, read 2026-12-21: `https://code.claude.com/docs/en/hooks`,
  `https://code.claude.com/docs/en/sub-agents`, `https://code.claude.com/docs/en/permissions`.

## Amendment history

**Amendment (2026-12-24, Thursday) — Decision 4: a partial supersession recorded; § *Consequences*: the open
item it widens. No decision is taken here.** The superseded text stands as decided, with its marker. The
item read "**A `[THIRD-PARTY]` entry carried from an earlier model** keeps any value typed into its
needs"; a stand-in is carried now too, and a line with a passport word in it no longer is.

**Amendment (2026-12-24, Thursday) — Decision 4: what an erasure takes out of an archived trip's model.** The
sentence read "but in the model it replaces only the name, so a value in that model stays", which is what
`/trip-record erase` did then. It now blanks the lines that hold either value as well. No decision changes.

**Amendment (2026-12-24, Thursday) — Decision 4, its second bullet: what "neither step signals a change" reaches;
and what a reader may rely on. No decision changes.** The reason given is that there is nothing to compare
with. What the operator says in that run is not found by comparing, so it is still signalled. Decisions
2, 3 and 4 now hold for every step a verb dispatches, and so does Decision 8. Of Decisions 5 to 7 nothing
runs yet, so where Decision 2 or 4 says that a step *cannot open* a file, its prompt says so and nothing
checks it (`reference/model-rebuild.md`).
