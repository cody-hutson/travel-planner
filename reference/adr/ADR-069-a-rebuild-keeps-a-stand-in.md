# ADR-069: A rebuild keeps a stand-in — what the organizer gave for a traveller stays in the traveller model until the organizer ends it, or the traveller states the same need or a desire of their own, and every rebuild says what it kept and what it ended, superseding ADR-061 Decision 4 in part

- **Status:** Accepted (2026-12-25)
- **Deciders:** repo maintainer
- **Driving work:** #2725, in the *Passport answers leave the file the planning agents read, and
  erasing a person reaches them on every trip* milestone.
- **What its words mean.** A *stand-in* is a need or a desire the organizer gave for a traveller who
  had not answered: "cannot manage long walks". It is held in `outputs/traveler-model.md`, in an entry
  whose heading carries `[OPERATOR-PROVIDED]` and not `[THIRD-PARTY]`. A *rebuild* is any run of the
  step that writes that file. The *organizer* is the operator, speaking for the group.
- **What this record is.** A decision about how long a stand-in lasts, what ends it, and what a
  rebuild says about it.
- **What this record is not.** It does not change how a `[THIRD-PARTY]` entry is carried or kept out of
  the site, which `ADR-006` and `ADR-012` govern. It says what a stand-in becomes when its person is
  recorded as one, and what becomes of that entry's needs when its person files. It decides nothing about what an erasure removes. It builds nothing: the
  exact text a step follows is in `agents/00-enrichment.md` § *Missing or blank profile*.

## Context

The organizer says a stand-in in a conversation, a step writes it into the traveller model, and often no
other file holds it. The model is written whole each time, from the travellers' forms and saved records
and the `[THIRD-PARTY]` entries it holds. A stand-in is in none of these, so each rebuild dropped it
unless the organizer said it again in that run.

Seven verbs start a rebuild, and most are run for some other reason. Recording that one traveller
withdraws an answer rebuilds the whole file, so it could cost a different traveller the need that
keeps them safe. `ADR-049` made the rebuild name what it dropped, except an entry the traveller's own
filed form replaced: there a need the form does not hold went with nothing said. And a loss that is
named is still a loss: in a run nobody can answer, the need is gone before anyone reads its name.

Two facts bear on when a stand-in should end.

- **The trip form asks for no needs.** `templates/traveler-intake.template.md` says so, and asks for
  desires. Needs are asked on the lasting form, `templates/person-intake.template.md`. So a traveller
  can file the trip form and say nothing about the need the organizer gave for them.
- **Two needs never contradict.** `reference/data-model.md` § *Composition* already joins the needs of
  a traveller's two forms and never picks between them, because each need only bounds the plan.

`ADR-061` Decision 4 has the first rebuild of an older model carry a `[THIRD-PARTY]` entry's heading,
marks, needs and desires, and name a stand-in without carrying it. Its reason for the difference is
`ADR-049`, which recorded that nothing carried one.

## Decision drivers

- **A health need is never lost without a word.** This outranks every driver below.
- **A run nobody can answer finishes,** and loses nothing by finishing (`ADR-051`).
- **The organizer says a thing once.**
- **What a person says about themselves outranks what someone said for them.**
- **An erased person stays erased.** Keeping a need must not bring back a name.
- **Two readers of the rule reach the same result.**

## Options considered

1. **Keep a stand-in on every rebuild, and say so.** Chosen. Its cost is that a need can outlive its
   truth. That cost is bounded: each rebuild shows the need again with how to end it, and a need that
   is no longer true makes a plan more careful, not less safe.
2. **Ask before dropping one.** Rejected. A run nobody can answer would stop at the question and
   rebuild nothing (`ADR-051`), and a person who can answer would be asked the same thing on each run.
3. **Keep one only where the run did not concern that traveller.** Rejected. A plan, a set of ideas and
   a reconcile concern every traveller, so most rebuilds would still drop it.
4. **Hold stand-ins in a file of their own.** Rejected. It is a second home for a person's health
   needs. An erasure, the freeze on an archived trip and the check before a publish would each have to
   learn it, and the model would still have to be told to read it.
5. **Leave the rule as it was, and name the drop.** Rejected: it is the loss this record exists to end.
6. **End every stand-in need once the traveller states any need of their own.** Rejected. A traveller
   who writes "vegetarian" has not said that their nut allergy is gone.
7. **End a stand-in need where the traveller states one in the same category.** Rejected for the same
   reason: a diet and an allergy share a category.
8. **End every stand-in need where the traveller answers `none`.** Rejected. A record filled in long ago
   and linked today would end an allergy the organizer gave this week. Nor does it help to count only a
   `none` in the trip's own form. That form no longer asks about needs, so one there is likely older than
   the organizer's need, not newer.

## Decision

**1 — A rebuild keeps every stand-in, whoever the run is about.** Its words are written again
unchanged, but for one thing: a line of it, the first or a later one, that would open with the word
`Passport` or `Documents` gets `Need:` in front, because a line that opens with either marks a model that
may hold such an answer. No verb and no run is an exception. The organizer says again only what
Decision 6 leaves behind.

**2 — A need ends on the organizer's word alone; where the traveller states the same need, it stands as
theirs from then on. A desire ends on that word, or on a desire of the traveller's own.**

- **What the traveller answers.** A desire of their own ends their stand-in desires, one the organizer
  states in the same run included: what a person says they want outranks it. A need of their own stands
  beside a stand-in need, even where the two seem to disagree, and only the same need is written once, as
  theirs. **An answer of `none` ends no stand-in need, whichever file holds it.** The question stands on
  the saved record, which serves every trip, and no file the step reads says when it was answered. So the
  step cannot tell an answer to the organizer's need from one older than it. It keeps the need, and the
  report shows the two together. A blank, an unknown, an unfilled form, or a file that cannot be matched to a
  traveller, or whose saved record cannot be read, ends nothing either.
- **The organizer's word, in that run:** that the need or desire is corrected, that it is taken back, or that the
  person is not travelling. A new need joins the ones already there. Where the same words hold a
  passport answer, the need is kept, the answer is left out, and the run says so.

**In doubt, the step keeps both.** That governs each of the two: whether a traveller's need is the same
one or another, and whether the organizer corrects a need or adds one.

A form that is filed, a refusal, a withdrawal of an answer, a row removed as a duplicate or an error, and
another traveller's act are none of these. A row removed because its person is leaving is the
organizer's word: the verb that removes it passes that on in the same act.

**3 — What is kept is the organizer's words. The rest of the entry is written afresh.** The marks stay
while the entry is the organizer's. Once the traveller files a usable form the entry is theirs, its
heading loses the mark, and what still stands is written under a line that carries the mark, so the
organizer's words never read as the traveller's own. A file that cannot be matched to them, or whose
saved record cannot be read, takes the mark off the same way: what it says is not the organizer's. The overlap, the days and the update signals are
worked out again as for any entry, and a stand-in kept unchanged signals nothing.

**A person recorded as someone who will never file has one entry, with both marks.** It holds every need
the stand-in held, in the same words, beside the needs given now, whether or not a row still names them.
In the model none of those needs stands outside that entry, because `[THIRD-PARTY]` is what the check
before a publish looks for. The stand-in's desires end and are shown, because such an entry holds needs only (`ADR-006`).
Someone whose own usable form is on file is a traveller and not such a person: a need the organizer
gives for them is a stand-in, however it is given. **That holds as well for one who files after all.**
Both marks leave the heading, and each need the entry held stands under the marked line, in the same
words. The check before a publish then no longer looks for it, and the run says so.

**4 — Where the step cannot tell whose an entry is, it never guesses.**

- An entry whose name matches no row of the roster stays under its own heading, until the organizer
  says which row it is or that the person is not travelling.
- **Where the roster also holds an erasure's token that no entry matches, the step writes nothing and
  asks which row the entry is, if any.** An erasure may have stopped halfway, and then keeping the entry
  as it stands would keep a name. Or the token may be someone else's, erased before any rebuild knew
  them. The step does not try to tell the two apart, and a need written under the wrong person's token
  is lost to the one who needs it. The older file stands until the answer. Any answer settles it once,
  "none of them" included, because that rebuild gives the token's row an entry of its own.
- An entry the step cannot read is copied whole, except from an older model (Decision 6).

An erased person's stand-in is kept under their token on an active trip, and an archived trip is not
rebuilt at all, so a stand-in there stays until the trip is reopened. On an older model the first rebuild
after that is the one of Decision 6.

**5 — Every rebuild says what it kept and what it ended,** in its reply: whose it is, each need and
desire, and what ended it; and the verb says what changes one. In that report an entry that matches no
row is shown by its place, never by its name. It adds no question but the one of Decision 4 and,
on an older model, the one stop below. A run nobody can answer that meets either leaves the model as it
stood, as it does today at a row that shares its key with another. It says so, and says what of this run
is not taken in; no need the model held is lost by it (`ADR-049` Decision 4). The report covers as well each need of a `[THIRD-PARTY]` entry whose person has now filed, and
an entry with no mark whose traveller has no form: the step cannot tell who gave its needs, so
its reply shows them.

**The first rebuild of an older model stops once, whatever that model holds.** It has written nothing. It
shows what it is about to replace: each need and desire that crosses; each one that does not and holds no
passport word, with the reason, and whether it is somebody's to check or the organizer's to say again;
and the place of what it does not show. Of the rest, what the planner wrote in its own sections among it,
it says that it is written again. It goes on when the organizer has looked. Nothing in such a file tells
a line somebody typed there from one the planner wrote, so the stop makes no guess about either.

**6 — The first rebuild of an older model carries stand-ins too.** This supersedes `ADR-061`
Decision 4 in part, in its first bullet: which entries leave an older model, and that a stand-in is
left behind. The entries a script takes are every entry whose heading carries `[OPERATOR-PROVIDED]`,
whether or not a form has since been filed for that person, and not only those with no form behind them.
Where the heading has lost the mark and the line of Decision 3 carries it, that line's needs or desires
are taken, and so is a single need or desire whose own line carries it. And an entry the organizer
supplied for a traveller expected to file is carried, by the same four things the bullet already names:
its heading, its marks, its needs and its desires. It is no longer named and left behind.

A heading crosses whole, so two people of one name stay two. It is cut only where it may hold a passport
answer and the roster has nobody of that name, and the stop says that it was cut. An entry that comes to
the same name as another, or whose heading leaves no name, is shown and not taken: the organizer says
whose each need is.

The rest of `ADR-061` stands, the ground of that decision among it: nothing in an older body shows that
a passport value is absent, so nothing but those four things crosses. **And of the needs and desires, a
line that holds a passport word does not cross.** The words are a short list: passport, nationality,
citizen, visa and the like. It is named by its place, with whatever belongs to it, and never shown. The
organizer says the need again without the answer. A word that means something else, as in "senior
citizen", costs the same: the line is named and said again, not lost.

**What stands in such an entry outside its needs and desires does not cross either, and Decision 4 gives
way to that.** Copied whole, it could carry a passport line. It is named by its place in the stop of
Decision 5, and the older file stands until the organizer has looked.

**7 — `ADR-049` stands.** Its Decision 1 asks that a unit no input can rebuild be preserved, or named
before the write. A stand-in is now preserved. Its Decision 2 measured one such unit on the day it was
written. That unit is still the one that needs the care, and the outgoing model is now the input that
holds it.

## Consequences

- **What the organizer sees on a trip that exists today.** A stand-in still in the model is kept from
  the next rebuild on. On an older model the organizer first looks, and says again what the stop says is
  not kept. One that an earlier rebuild already dropped is gone from the file, and this rule cannot bring
  it back: the organizer states it once more, and it then stays.
- **An old need can outlive its truth** until the organizer reads the report and takes it back. A
  traveller who says they have no needs does not end it. The plan then holds to a limit nobody has, and
  one sentence from the organizer ends that.
- **A person whose row is gone, with no word that they left, keeps their entry** until the organizer says
  whose it is or that they are not travelling. The plan stays inside that need until then.
- **An erasure stopped halfway can hold the model still.** Until the organizer answers, no rebuild
  writes, and the older file keeps the name.
- **A need given for somebody who was never to file outlives that.** Where they file after all, it is a
  stand-in like any other. The mark that kept it off the site is gone by then, so the report says that
  the check before a publish no longer looks for it.
- **Out of an older model, a passport detail typed into a stand-in crosses where its line has none of the
  listed words,** as `ADR-061` § *Consequences* accepts: no list can tell a country from a place on the trip.
- **An active trip that holds an older model is stopped until the organizer has looked,** also where there
  is nothing to mend. They read one list and say to go on.
- **The archived example no longer proves a substitution by its count of entries.** A rebuild used to
  drop one entry of three kinds, so a full count showed that no rebuild had run. It now keeps all three.
  The model's unchanged date still shows it.

**What this makes false or necessary elsewhere:**

- `agents/00-enrichment.md`: the paragraphs that state the drop and name it, the replacement of a
  `[THIRD-PARTY]` entry by its person's form, and the reason it reads the model it is about to replace.
- `skills/trip/SKILL.md` § `plan` and `skills/trip-record/SKILL.md` § `travelers`, which the other
  verbs cite: what comes back from a rebuild, and that a need has to be said again in each run. In the
  second file also `person`, `group`, `erase` and standing rule 19.
- `reference/data-architecture.md` § 6, the note on C12; `reference/trip-lifecycle.md` § *Archived
  trips — what the freeze binds*; `reference/data-model.md`; `CLAUDE.md` § *Output Versioning*;
  `agents/destination-ideation.md`; and the archived example.
- `agents/05-hub-planner.md` and `agents/06-validator.md`: that a need under the marked line of
  Decision 3 is planned for and graded like any other need of that traveller.
- `ADR-049` § *Consequences*, that the loss path stays open; `ADR-012` § 6a, its table row for this
  entry; and the mark at `ADR-061` Decision 4.
- `scripts/test-artifact-schema.sh`: group OP holds the drop in place today, and group AF states that a
  rebuild could not produce the archived example's count.

**Reversibility.** CHEAP while `Proposed`. Once built, going back means dropping needs that people have
stopped repeating, so it needs a new record.

## References

- #2725 — the card: recording one traveller's refusal drops another's stand-in.
- #2073 — the naming of each dropped entry, which this rule replaces.
- [ADR-006](ADR-006-third-party-data-capture.md); [ADR-012](ADR-012-people-library.md) § 6a;
  [ADR-049](ADR-049-what-a-rebuild-owes.md) Decisions 1, 2 and 4;
  [ADR-051](ADR-051-a-verb-runs-until-it-asks.md);
  [ADR-061](ADR-061-what-a-page-writer-can-come-to-hold.md) Decision 4.
- `agents/00-enrichment.md` § *Missing or blank profile*; `reference/data-model.md` § *Composition*;
  `reference/trip-lifecycle.md` § *Archived trips — what the freeze binds*.
