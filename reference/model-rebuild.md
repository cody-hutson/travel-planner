# Rebuilding the traveller model

How `outputs/traveler-model.md` and `outputs/traveler-documents.md` are written, in what order,
and what a verb does when the model on file came from an earlier version. Every verb that rebuilds
the model runs § *The rebuild* whole. Every step that is to be given the model goes through
§ *Before a step is given the model*. So does work asked for in chat, with no verb.
`reference/adr/ADR-061-what-a-page-writer-can-come-to-hold.md` decides it, in its Decisions 2 to 4;
`reference/adr/ADR-069-a-rebuild-keeps-a-stand-in.md` decides what becomes of what the
organizer said for somebody.

**The one thing it protects.** A passport answer is in the traveller's own form, in their saved
record and in the documents file. No planning step is given any of the three, or a model
written by an earlier version.

## The mark

A model written this way says so in the block at its top: `written-from: placed-answers`. The step
that writes the model puts it there, in the same single write as everything below it. So a step
that dies half-way never leaves half a model. Nothing else sets the mark, and nobody
types it into an older file: it says where the file came from, and typing it does not change that.

`scripts/place-traveler-answers.sh --data-root <data root> --trip <slug> --model` answers what the
model on file is, in one word:

| Answer | Exit | It means |
|---|---|---|
| `current` | 0 | the mark is there once in that block, and no line below the block opens with a word that is kept out of the model |
| `none` | 3 | no model is on file |
| `older` | 4 | no mark, a mark twice or spelled another way, or a line that somebody typed or pasted in and that opens with `Passport` or `Documents` |
| `unwritten` | 5 | said only where the question has `--since`, as in step 4 below: one of the files that the model step writes stands as step 1 found it, or the presence file is not there |
| nothing | 2 | the file or a declaration could not be read. Show the message and go no further |

`current` is not a proof that nobody pasted an answer into the middle of a sentence, or into a cell
of a table. It shows where the file came from, and that no line below its top block opens as such an
answer. Nor does it say that this run wrote the file: a file from last month is `current` too. That
is what `--since` asks. Step 1 prints when each of the two files was last written, and by the file
system's own clock both must have another time than that. A step cannot set that time by saying so,
and a rebuild that changed no word sets it all the same.

## The rebuild

Four steps, one after another. Never on an archived trip: `reference/trip-lifecycle.md` freezes it,
and it gains no documents file.

1. **Place the answers.** Run `scripts/place-traveler-answers.sh --data-root <data root>
   --trip <slug>`. Show the organizer everything it writes on stderr, in its own words, on every
   run: which lines of a form were held back, which saved record could not be read, and what became
   of an older model. On exit 2 stop: nothing has been written, and the message says what to mend.
   Go on with 0 and with 3, which says that no form is on file. Never show, quote, sum up or write
   down its stdout. Keep one thing of it, the `--since` it gives for step 4. An older model stops this step once: § *An older model*.
2. **Write the documents file.** Dispatch `agents/08-documents.md`, with the trip's path and slug,
   today's date, and the name of everybody whose entry carries `[THIRD-PARTY]`, from the headings of
   a `current` model or from those in step 1's stdout, and of everybody the organizer says in this
   run will not fill in a form. Give nothing else, about them or anybody. Show its whole reply. Where
   it did not run, failed, or wrote nothing, say so, say that the documents file is missing or out of
   date, that a publish without encryption can stop until it is there, and that
   `/trip-record travelers` tries again. Then go on: the plan does not use the file, and nobody's
   need waits for a passport question.
3. **Write the model.** Dispatch `agents/00-enrichment.md` in its reconciler role, with the stdout
   of step 1 inline, whole, and what the organizer said in this run, without any passport answer in
   it. Of "Gran holds a <country> passport and cannot do stairs" the stairs go with it. Tell them that
   the passport was left out, and that it belongs on Gran's own form. Where the last line of that
   stdout is not its count of forms and records, dispatch nothing: it was cut. The role opens no
   traveller's form and no saved record. It opens the outgoing model only where the first line says
   `current`.
4. **Look at what was written, for every verb alike.** First read the reply of step 3. This run has a
   new model only where that reply says that it wrote both its files, `outputs/traveler-model.md` and
   `outputs/traveler-presence.md`. Where it says that it wrote nothing, or one of the two, where it
   asks a question, or where no reply came, **this run has no new model, whatever the file on disk
   says**. Then ask for the model's state as in § *The mark*, with `--model` and the `--since` that
   step 1 of this run printed: a reply that says "both" over a file nobody wrote gets `unwritten`. Go
   on only with both: that reply, and `current`. Otherwise dispatch nothing that plans, on any verb.
   Show the reply or the message, and tell the organizer what is not taken in: what they said in this
   run, and whatever changed in a form since the last rebuild. Say too that a plan made before the
   next rebuild goes through will not hold it. Where the message names a line that is a need, the
   remedy is the word `Need:` in front of it, in the form it came from, or, for a need the organizer
   gave, the same need said again in this run in other words. A run nobody can answer ends there too.

**A step that is told to stop has changed nothing before step 2**, and nothing the plan reads
before step 3.

**A run that ends early ends with the next thing to type**: what mends it, and then the same command
again, whole, with its `--trip <slug>`. Where it waits for the organizer to look at an older model, that
is *"Say 'go on', or tell me first what still holds."*

## An older model

It moves once, the first time a verb rebuilds, and that run stops once, on every such trip: at step
1, before anything is written, with an account of all that is about to go. The older file may hold
what somebody typed there and nowhere else. Where a line stands, whether it has a word of
`scripts/passport-words.txt`, whether it only says that there is none, and whether that person's form
says the same decide what becomes of it. A list item that opens with Needs, Desires or Wishes, or
with *Stand-in* and one of them, is a label like any other, for its own line and for all that is
indented under it:

| Where the line stands | What becomes of it |
|---|---|
| under Needs or Desires, in what the organizer gave for somebody: an entry, a block or a line with their mark | it is kept word for word, and shown |
| the same, where another entry comes to the same name, or where the heading gives no name | it is not kept, and shown. Ask whose it is |
| a line with the organizer's mark anywhere else in an entry | it is not kept, and shown |
| under Needs or Desires, where it only says that there is none | it is no need and no wish. Where the line goes on after that, it is shown |
| under Needs or Desires of a person with a form | the form is what counts. A line is shown, so that somebody checks that the form says it, unless what it says is an answer of theirs, whole |
| under Needs or Desires of somebody with no form, and not marked as given | it is not kept, and shown |
| under Needs or Desires in nobody's own entry, as in a block typed above them all, at the end of the file or under a heading of its own | it is not kept, and shown |
| any of these, with a word of that list in it, or belonging to a line that has one | it is not kept, and not shown. It is told by its number, with the person's name |
| anywhere else in an entry the organizer gave, or of somebody with no form | the same. Most of it is the planner's own |
| anywhere else, and what the planner wrote in the engine's own sections, *Update signals* and *Desire overlap*. There a block of needs or wishes begins only at a line that opens with one of those words, and never at a list item or a table row | it is written again from the forms and `trip-context.md`, and one sentence says so |

- **A name crosses whole**, with whatever tells two people of one name apart; a bracket all in
  capitals is read as a mark and left out. It is cut only where the heading has a word of that list,
  a date or a long number, and the roster has no such row. The account gives the line and what is
  left of the name. Where nothing is left, or such a word still stands in it, the heading gives no
  name.
- **Show it whole.** The organizer reads it, looks into the older file where a line is only told by
  its number, and says again what still holds. That is what they said in this run, and step 3 is given
  it. A passport answer goes on that person's own form instead.
- **When they say to go on, run step 1 again with `--looked`**, and never before. It prints the same
  account. Where nobody can answer, stop there and say that `/trip-record travelers` goes on from it.
- **A word of the list can stand in a line that is no passport answer**: "a senior citizen", "pays by
  Visa". That line, and what belongs to it, has to be said again. The other way round, a passport
  answer in none of those words is kept like any need. It is among the lines shown as kept, so if they
  see one there, it comes out of the older file before they say to go on.
- **That one run signals no change of a form's answer**, because nothing is there to compare with,
  and it says so. A need that changed in a form since the last plan is not named either, so
  `/trip replan` then finds no signal; where a changed need is why it was run, `/trip-record mode`
  sets the mode by hand.
- **Show the `Visa / entry` line of `trip-context.md`**, and ask for it to be put in
  general words if it names a traveller's own country. An earlier version could have written one.

An archived trip keeps its model as it is. If it is reopened, the first rebuild treats it like any
other older trip.

## Before a step is given the model

A planning step, the hub, the validator and the ideation agent each work from the model, from a
part of it, or from its projection. Before the first of them is dispatched:

- **A verb that rebuilds** has run § *The rebuild*, and its step 4 let it go on.
- **A verb that does not** asks for the state first. On `current` it goes on. On `none` it does what
  its own section says for a trip with no model, and tells the organizer that no traveller model is
  on file, so nobody's needs reach that step from it, and that `/trip-record travelers` writes one.
  On `older` or exit 2 it dispatches nothing, shows the message, and names `/trip-record travelers`,
  which rebuilds it. On exit 2, what the message names is mended first. Then the same request goes
  through.
- **A chat request with no verb** does the same as the verb it stands in for.
- **Each dispatch names what its agent may not open**: a traveller's form, a saved record, the
  documents file, and an `outputs/validation-report.md` that this run did not write. An earlier
  validator was asked for advisories by a traveller's nationality, so an old report can name one.
  It stands until the next pass that runs the validator and writes it anew; `/trip check` writes none.

`scripts/project-traveler-data.sh` does not refuse an older model: it says only which lines it leaves
out. So it is this section that keeps an older model from a planning step.

## What is only an instruction

These things here are said and not checked, among others. The documents step keeps to its one file. A
planning step opens no form, no saved record, no documents file and no old validation report by its
path: that limit is `ADR-061`'s Decision 5, and this version does not ship it. And `--looked` is
added only once the organizer has looked.
