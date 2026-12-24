# ADR-065: Who saves a returned person form — a command, once the organizer says its subject filled it in

- **Status:** Accepted (2026-12-23)
- **Deciders:** repo maintainer
- **Driving work:** #2710, under #2617, in the *A remote traveller's lasting answers have one
  decided way into the store* milestone. The operator chose this answer on 2026-12-23.
- **What its words mean.** The *person form* is `templates/person-intake.template.md`: the answers
  about someone that last from one trip to the next. The *trip form* asks about one trip. A
  *returned form* is a person form somebody filled in elsewhere and sent back as text. A *saved
  record* is that person's file in the people store. The *organizer* is whoever runs the engine.

## What this record is, and is not

It decides whether a command may write a returned form into the people store, on what ground, and
with which checks. It builds nothing. Until a change ships it, the organizer saves a returned form
by hand (`ADR-040` D2). How an act is started, typed or on a plain yes, is `ADR-064`'s.

## Context

Somebody who is not at the organizer's machine can fill in both forms with any assistant, and send
both back. The trip half has a command: `/trip-record profile <name>` puts it into the trip, field
by field, and names what does not match. The lasting half has none (`ADR-040` D2).

- **By hand it is three acts, or four.** Get an id nobody holds, which `/trip-record interview`
  names when it is told that the person is not there. Save the block under that id. Run
  `/trip-record link`: until then the trip does not read an allergy in the form. The fourth,
  `/trip-record profile <person-id>`, keeps the interview's count and rating, and nothing of the
  record.
- **Nobody is asked whose form it is, and none of its answers is checked.** The interview compares
  only the name typed to it with the names saved.
- **Being there is the interview's condition, not the store's.** A record comes into the store in
  four ways today. Its subject saves it there themselves. `interview` makes one only with its
  subject there, answering for themselves (standing rule 15). `extract` makes one from a profile
  already on the trip, on the organizer's confirmation, which it says is not consent (rule 11). And
  the organizer saves a returned form by hand.
- **The store holds nobody who did not ask to be in it.** `ADR-012` § 5 refuses a record made "on
  another person's say-so", and `ADR-014` one that rests on the organizer's word that somebody
  agrees. It admits one way in: "the person fills the person-intake template themselves".

No traveller is on record as having met this gap.

## Decision drivers

- **A need somebody wrote down as a need reaches the plan, or somebody is told that it did not.**
- **Nobody is saved who did not put themselves there** (`ADR-012` § 5, `ADR-014`).
- **What the engine cannot know, it does not claim** (`ADR-010` § 2).
- **Every value is the person's own,** and unknown is never none.
- **One way in for one kind of text,** and the fewest acts for the organizer.

## Options considered

**Who saves it**

1. **The organizer, by hand, as today.** Rejected: the most acts, and no answer checked.
2. **The organizer, by hand, in one written step:** *save what they sent as a new file in your
   `people/` folder.* Not chosen. It is the cheapest, and nothing new can write to the store. But an
   allergy on a line the engine does not read is saved, never read, and today nobody is told. It
   stays for whoever the command cannot serve (Decision 8).
3. **By hand, then checked by a command:** `/trip-record profile <person-id>` reads the saved file
   against the form, names what it cannot read, and offers the link. Not chosen. It needs no new
   standing rule, but it asks whose form it is once the record exists.
4. **`/trip-record interview`.** Rejected: its ground is that the person is there.
5. **`/trip-record extract`.** Rejected: it copies from a trip's own file, so the answers would
   first go onto the wrong form (`ADR-022` D4.3).
6. **`/trip-record profile <person-id>`, with the id given out when the form was sent.** Rejected:
   the organizer keeps an id for days, and one mistyped digit would make a file nobody meant.
7. **A command of its own.** Rejected: a second way in, and whoever has both forms back runs two.
8. **`/trip-record profile <name>`, handed the form.** Chosen.

**On what ground**

9. **None: handing it over is enough.** Rejected: the text does not say who wrote it.
10. **The organizer's word that the person agrees to be saved.** Rejected, as `ADR-014` rejected it.
11. **Proof from the person, such as a code.** Rejected: the organizer's machine would check it
    (`ADR-010` § 2).
12. **The organizer's answer to one question of fact: is this their form, and did they fill it in?**
    Chosen.

**The link to the trip**

13. **Never in the same act.** Rejected: the needs stay out of the plan until a second command.
14. **Always.** Rejected: where the trip's file already answers one of these questions, the link can
    change which answer the plan uses, and `link` shows both before it does.
15. **In the same act where the trip's file answers none of them.** Chosen.

**A form about somebody already saved**

16. **Fill the gaps in their record.** Rejected: that is a merge with rules of its own, and
    comparing would read their saved answers into the chat.
17. **Leave their record as it is, and say what was not saved.** Chosen.

## Decision

**1. A command may save a returned person form, and it is `/trip-record profile <name>`.** The
organizer hands it whatever came back: the trip form, the person form or both. It knows a person
form by the marks its `<person-id>` branch already reads: `trip: cross-trip`, and an `intake-form`
block that names the person form and its version. Where both came back, the text is divided where
each form begins, and each count goes with its own form. Where two ratings differ and it is not
plain which form each followed, neither is kept, and the report says so. It saves one form as one
new record, for one traveller of a trip that is not archived.

**2. The ground is that its subject filled it in, and the organizer is asked.** The form's opening
tells whoever fills it in that these answers stay the same from one trip to the next, and that every
trip uses them. Somebody who fills it in and sends it back has done the act `ADR-014` admits. So
before it writes anything of the form, the command says whose name is on it, which traveller it will
be connected to, how many needs it states, or that it says none or leaves it open, without showing
one, and that this trip will then read their passport details, needs and tastes from the saved
record. It asks once whether that traveller is the person named and filled the form in themselves.
Short of a yes to both, nothing of it is saved.

**Where the organizer filled it in for them, the report says where a need goes, by whether that
person will ever answer for themselves.** For somebody who will, it goes on this trip as a hard
constraint, through `/trip-record fact`: what the plan must do, with the traveller on its `Applies
to:` line (`reference/data-model.md` § *A need that applies to one trip only*). A rebuild of the
traveller model leaves it alone. No page may show it or say whose it is (`ADR-030` §§ 2 and 5), but
no check stops a name. For somebody who never will, `ADR-006` keeps a need out of that file. It goes
to `/trip-record person`. Where a trip form of theirs, this paste's included, would end it there,
the report says that nothing holds it until that form is off the trip.

What the answer establishes, and what it does not:

- **The text shows what was answered, on which form.** It does not show who answered, or when.
- **The yes is the organizer's word about what happened.** It can stop a save, and it vouches for
  nothing: it is not the person's consent, is not kept as consent, and cannot be checked. A false
  yes makes the record `ADR-014` refuses, and nothing finds it.

**3. What is checked before the first write.**

| Check | Where it fails |
|---|---|
| The people store is there and can be listed | nothing of the form is saved, because no name or id can be checked |
| There is one person form, and its `intake-form` block names the form and version the engine ships | nothing of it is saved, and the report says which, and what to send instead |
| Its title line holds a name: not the form's placeholder, not one that is empty once normalized, and not one shaped like an erasure token | nothing of it is saved, because records are told apart by name |
| It carries no `[THIRD-PARTY]` mark, which this store admits nowhere | nothing of it is saved |
| No line outside `## Needs` carries `[OPERATOR-PROVIDED]`, which this store admits only there | that line is named and not saved, and the rest is |
| Nobody is saved under that name, by the store's own comparison, a record merged into another left out | the organizer picks: save nothing of the form and connect the saved person with `/trip-record link`, which asks what it always asks; add something to the name that tells the two apart; or save it anyway |
| Each line is one the form has, and a question asked once is answered once | that line, or both answers, is named and not saved, and the rest is |

The command draws the new id itself, until it has one the store does not hold.

**4. What is saved is their answers, on the engine's own form.** Each answer goes in its place as it
was given. A dash stays a dash, and a question nobody asked keeps its bracket, so *unknown* never
turns into *none*. A need with only one of its two parts answered is saved with the other part open,
and named, where the trip form's merge would leave it out. Nothing is worked out or filled in, and
nothing below the form's end is saved. Words outside both forms are named too, all but the guide,
the count and the rating. A line that will not be saved is named before the question is put, by its
label, or by its place where it has none. **Wherever a need is not saved, the report says so and
where it goes.** Where the form is somebody else's, that is to them, by running this again under
their name. Otherwise it is into the saved record, through an interview, or on this trip as Decision
2 says.

**5. The trip half, and the link.**

- A trip form in the same text goes into the trip as it does today, whoever filled in the person
  form. **But where a person form came back and either form's title line does not match the
  traveller's name, as setup matches names (`ADR-063` § 2), the command asks who it is before it
  writes anything.** On *somebody else* it writes nothing of either form. A trip form on its own
  goes in as today.
- On the yes, a traveller with no file on the trip gets the blank trip form, as `profile` makes it
  today. A blank trip form connected to a record that answers something is not a blank profile: the
  rebuild of the traveller model reads the record.
- **Where the trip's file answers none of the person form's questions, the `person:` line is written
  in the same act, under the same yes.** Today's trip form asks none of them, so this is the usual
  case. `/trip-record link` would stop here to show each answer the trip gains. This act says what
  the trip will read, as setup does (`ADR-063` § 4), because it replaces no answer of the trip's
  own.
- **Where it answers one,** as a file from the older single form does, the record is saved and the
  link waits. The report names `/trip-record link` with the name and the id, which shows both
  answers first.

**6. A form from somebody already connected changes nothing in their record.** The command says
whose name is on the form and whose record the traveller is connected to, and asks whether the form
is theirs. On a no it keeps nothing. On a yes the count and rating are kept beside the record. The
report says that the record stands as it was, how many needs the form states, and that none was
saved or compared. It names `/trip-record interview` with the record's id, where the person can
answer, or the organizer can pass on a need, marked as such.

**7. One way in, one new standing rule, and one rule widened.** `profile` has one branch for a
person form, and two things to type. A traveller's name saves the form, then keeps the count and
rating. A person's id keeps the count and rating alone, for a record saved by hand, and still writes
nothing of the record. Rule 22 governs that write in both, and its target gains the id on a
connected traveller's `person:` line, which setup too writes, untyped, and the id this act drew.

No standing rule admits the save itself. Rule 9 bars every write outside the trip that no rule of
its own admits. Rule 11 admits a creation only from values a file on the trip already holds, and
rule 15 only with its subject there. So the save takes a new numbered rule. It meets the Extension
rule, because half of it binds every verb: no other verb may save a returned form's answers into the
store, or make a record on this ground. An answer passed on in an interview stays rule 15's.

**8. By hand stays, for whoever the command does not serve:** somebody on no trip, or on an archived
one. It is written as one step, in `people/README.md`: only where they filled it in themselves, save
the block as a new file in the `people/` folder, named `psn-` and four characters from 0-9 and a-f
that no file there has, and run `/trip-record link` once they are on a trip.

**9. The order, and a run that stops.** The trip's file, then the record, then the link, then the
count and rating. A write that fails undoes nothing, and the report names the command that finishes
it. A run nobody can answer puts the trip form in, unless a name does not match, and stops at the
question (`ADR-051`). The report gives the new record's id and none of its answers. It says that the
plan does not hold what they sent until they are connected and the traveller model is rebuilt, and
names `/trip-record travelers`, which rebuilds it. The save asks for no rebuild. Where the trip form
in the same text sets one off, as today, it runs after the last write, and the report says that
instead, unless the link waits.

**10. What this supersedes, in part.**

- `ADR-040` D2, as far as it has the operator save every returned record because "no rule of that
  command admits a verb" to. It stands for a record saved by hand. The rest stands.
- `ADR-046` D3 item 11, as far as it has the operator save that record by hand and says that the
  save "writes nothing of the record". It stands for the id. And D3 item 9, as far as it reads the
  returns of two forms handed over together as parts that differ. It stands for two returns from one
  form. The rest stands.

## Consequences

**What changes for the organizer.** They paste what came back and answer one question, or up to
three where a name does not match or is saved already. Three acts, or four with the count, become
one.

**What changes for the traveller.** What they need is connected to the trip in that act, and is in
the plan from the next rebuild. Their answers are kept for later trips, as the form told them, and
only the organizer can take them out (`/trip-record erase`).

**For people already saved, and trips already made: nothing changes.**

**What it costs, and is accepted.**

- **A careless yes saves somebody who never asked.** By hand that can happen today, unasked.
- **An allergy written under a question about tastes is saved as a taste,** which the trip's private
  site may show. Saying how the needs question was answered is the only warning.
- **The answers stand in that session's transcript,** health needs and passport details among them,
  where an erasure cannot reach.
- **A need the organizer gives is less safe:** no check keeps a hard constraint's name off a page,
  and a trip form can end one given through `person`.
- **A second form from one person is not merged.** A new need in it is counted, and waits for that
  person or the organizer.

**A need the organizer gave: the save and the link leave it alone, and a rebuild decides.** One
written in `trip-context.md` stays there. One given only to a rebuild of the traveller model, for
somebody expected to answer, is kept by the next rebuild only if it is given again, and once that
person's own answers are on the trip the rebuild is not asked to name the one they replaced. A
filled trip form or a link made by hand does this today, so the save only makes it sooner. So for as
long as a rebuild does not keep such a need, the report of a save that connects somebody says to
give it again, or to write it on the trip as a hard constraint.

**What the passport answer does: nothing new.** The record is its home. Which of a trip's files a
rebuild copies it into is `ADR-061` Decision 2's, so this holds before and after the planning agents
stop reading it.

**What the decision makes necessary elsewhere.**

- `skills/trip-record/SKILL.md`: the new rule, and rule 22's added sources; § `profile`'s branch,
  what it reads, its refusal of two `intake-form` blocks, and its sentence that the branch runs
  before every check; in § `interview`, *When the person is not here*, the sentence that no rule
  admits a verb to write a returned block, and the hand save it describes; and in § `fact`, the
  example that calls a dietary need `profile`'s, and the bar on copying a need's text. **The rule
  and the branch land together,** because without the rule the branch breaks rule 9.
- `agents/00-enrichment.md`, and § *Roster standing* in `skills/trip-record/SKILL.md`: that a blank
  trip form connected to a record is not a blank profile. **This lands with the branch,** because
  Decision 5 makes that state.
- The marks Decision 10 names, in that same change, and one on the bullet in `ADR-040`'s
  *Consequences* that says a durable record's return has no merge.
- `CLAUDE.md`: the *Traveler profile* row, and the third route under *Starting a new trip*, which
  the root `README.md` and `skills/trip-new/SKILL.md` give too.
- `people/README.md`: who writes a record, *Someone who is not here*, and Decision 8's one step.
  `reference/command-reference.md`: the paragraph on `profile` and a person's id.
- `reference/schemas/person-record.md`: the creation scaffold, which this save also is.
- `templates/person-intake.template.md`, whose line on where the record lives is written for
  somebody saving it themselves, and the text sent with the forms: what to do when they come back,
  and, to the person, that whoever sent the form keeps the answers for later trips and can take them
  out.
- `scripts/test-artifact-schema.sh`: the arms that hold every verb writing into the people store to
  a guard against a third-party value. `scripts/test-command-taxonomy.sh`: the arms that read
  `profile`'s `**Reads:**` paragraph.

**What stays open:** merging a second form, and a command for somebody on no trip.

**Reversibility: CHEAP for this record, MODERATE once a command ships,** because what it saved stays
until it is erased. **Confidence: MEDIUM:** no organizer has used either way yet.

## References

- #2710; #2617. #2709 — the hand-off that sends both forms.
- [ADR-006](ADR-006-third-party-data-capture.md);
  [ADR-010](ADR-010-per-traveler-approval-collection.md) § 2; [ADR-012](ADR-012-people-library.md) §
  5; [ADR-014](ADR-014-cross-trip-consent-refusal.md); [ADR-022](ADR-022-interview-session-model.md)
  D4.3; [ADR-030](ADR-030-what-the-private-site-may-show.md) §§ 2, 5;
  [ADR-040](ADR-040-transcript-only-return-and-save.md) D2;
  [ADR-046](ADR-046-interview-rating-and-engagement-record.md) D3 items 9 and 11;
  [ADR-051](ADR-051-a-verb-runs-until-it-asks.md);
  [ADR-061](ADR-061-what-a-page-writer-can-come-to-hold.md) Decision 2;
  [ADR-063](ADR-063-what-trip-setup-reads.md) §§ 2, 4; [ADR-064](ADR-064-one-trip-skill.md).
