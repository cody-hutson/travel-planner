# ADR-075: What was said before a trip exists is shown, and saved on a yes

- **Status:** Accepted (2027-01-02)
- **Deciders:** repo maintainer
- **Driving work:** #1823, in the *A plain-words idea reaches a shortlist for a new trip* milestone.
- **What its words mean.** *The speaker* is the person typing. *Setup* is `/trip-new`. A *need* is what
  somebody's health, body, diet, faith or care requires, or a limit on what one person can spend
  (`ADR-066` § 3); a plan that ignores it harms somebody or shuts them out. A *wish* is what somebody
  would like; a plan that misses it lets them down. A *firm fact* holds for the trip: its days, an
  amount for everyone or for each, a thing chosen or booked, or something about a person that is no
  need and no wish.

## Context

People describe a trip before they start one: *"a cheap, relaxing one-night getaway within driving
distance, two of us, one working remotely and one off."* Setup takes the trip's name, who is going
and the starting mode from that. Everything else has to be said again, to another command.

The shortlist suffers most. `/trip ideas` ranks only what travellers wrote in their own forms or in
their saved records. Setup makes no form for anybody new, so where nobody going has saved wishes, the
first shortlist of a new trip has an empty ranking.

Each part of a trip has one writer. `CLAUDE.md` § *Write ownership* gives setup the title line, the
roster, the head count and the mode, at creation. It gives every other fact a person states to
`/trip-record`. Nothing there covers a traveller's form. `reference/data-model.md` says a person
writes that, by hand.

`ADR-062` left open how dates and stays stated before a trip exists reach it. This record answers that,
and the same question for everything else a person says.

## Decision drivers

- **Nobody says a thing twice.**
- **The first shortlist has something to rank.**
- **Nothing is saved as said that was not said,** and nobody's wish is put in another's mouth.
- **Nobody's health is written down in passing.**
- **One home for each fact, and one writer for each home.**
- **The fewest new permissions** (`ADR-007` § 2).
- **It works with typed commands,** and reads the same once a plain yes can run them (`ADR-064`).

## Options considered

**How what was said reaches the trip**

1. **Setup names the command for each thing said, filled in, and the person types them.** Rejected:
   it is today with better directions. The shortlist stays empty until more commands are typed and
   a form is answered.
2. **Setup saves the speaker's answers in the speaker's own new form, and hands over one line for the
   firm facts.** Chosen.
3. **Setup writes the trip's facts and leaves each person's wishes to `/trip-record profile`.**
   Rejected: it changes who writes the trip's file, and the shortlist is still empty.
4. **Setup writes the speaker's answers and the firm facts.** The case for it is good: the person
   gave the dates and agreed to the list, and the trip's file still does not hold them. Rejected on
   what it costs: setup has to work out the planning days as well, and who writes those facts
   changes, which the operator has held for a decision of their own. It saves one line to send, and
   Decision 5 keeps a plan from missing the facts until then.
5. **`/trip-record profile` takes what was said in its own line.** Rejected: no new writer, but still
   more to send, and the first list stays empty for whoever skips them.
6. **A note beside the trip that other commands read later.** Rejected: each command would have to
   learn to read it, and it would be a second copy of each fact. One line of the trip's log is
   enough.
7. **The assistant runs the owning commands on a yes.** Not rejected. `ADR-064` decides it, and it
   shortens this route without changing it. It does not fill the form by itself: no command puts a
   spoken wish where the ranking counts it.

**How it is confirmed**

8. **Save without showing.** Rejected: the person could not see a mistake.
9. **Ask about each item in turn.** Rejected: it is a questionnaire, and the person has already said
   it all.
10. **One list that stands unless the person strikes something.** Rejected: a reply that only gives
    names would save answers nobody had agreed to save, and silence is no yes (`ADR-064` Decision 5).
11. **One list and one yes, with the connection to a saved record as an item on it.** Rejected:
    `ADR-063` Decision 6 puts that approval after the trip's files.
12. **One list, one yes, and the connection asked apart.** Chosen.

**What to do with a wish for somebody else**

13. **Save it in that person's form, marked as second-hand.** Rejected: the ranking would count it as
    theirs.
14. **Save nothing, and name the command that keeps it.** Chosen.

**What to do with a wish that comes with the speaker's own need**

15. **Keep nothing of it, and say how to give it again.** Rejected: the person would say it twice.
16. **Save it under the same yes, without the reason.** Rejected: the group's page can show it, and
    *somewhere flat* can hint at the need. That is hard to take back.
17. **Offer it apart, under its own number.** Chosen. It costs the person two words.

## Decision

**1. What counts as said.** A statement counts when all four of these hold.

- **The speaker typed it, in this conversation, and the words can still be seen there.** What the
  assistant said does not count, even where the speaker agreed to it. Nor does a pasted text, a file,
  or a summary of earlier talk.
- **It is about this trip.** An earlier trip, or another one being planned, is not. An aside about
  one is cut, and the rest stands.
- **It states something.** A question, a joke and another person's words do not.
- **The speaker has not since changed it.** The latest words stand. Taking a wish back is no wish to
  stay away from that place.

Where it is not clear that all four hold, the statement is left off the list, and the speaker can add
it. A guess counts and stays a guess: *maybe May* is saved as *maybe May*.

**What the speaker asks to keep from somebody is not listed or saved,** and neither is the ask.
Setup says that one thing was left out, and that the trip's files can be read by whoever opens them.

**Words are cut and never reworded.** Words may be left out. None is added, changed or moved. **A word
that changes the meaning is never cut:** a *not*, an *if*, an *or*, a *maybe*, a limit. *Japan if it
weren't so far* is kept whole. The one *not* that goes is the one the line already says: *anywhere but
Portugal* becomes `Rather skip: Portugal`, and *no more than three hours' drive* `Rather skip: more
than three hours' drive`. Money is always cut out of a wish for a place and goes on `Comfort range`,
because nothing tells the ranking what to do with a wish that holds some.

**A wish whose own *if* is about money is written twice.** *If flights are cheap, Iceland* becomes
`Would love: Iceland` and `Comfort range: If flights are cheap, Iceland`. Kept whole on
`Would love`, the money could reach the group's page, and `ADR-030` keeps it off. Kept on
`Comfort range` alone, the ranking would miss the place. The list shows both, so the speaker can
strike either.

**2. Setup shows it, and asks for one yes.** Before its first write, the message that asks who is going
also lists what setup will save, numbered, in the words it will save. It says where each goes, in
everyday words, which of it the group's page may show, and what will not be saved. Names and the count
are not on the list: they answer the question itself, and a name already said is not asked for again.

- **Nothing on the list is saved without a yes.** One reply can carry it all: *yes, I'm Ash, with
  Sam, and 2: two nights*. An item struck out is not saved. A wish that came with the speaker's own
  need is offered apart, and a plain yes does not cover it (Decision 3).
- **Where a reply gives names and no yes,** the names stand, and setup puts the same message again,
  once, and asks for the yes. If none comes, setup makes the trip without the
  list and says that nothing on it was saved.
- **One message asks for one yes, and says what it is for.** A yes to the list connects nobody, and a
  yes to a connection saves nothing that was struck from the list. So a speaker who may be somebody
  already saved gives two.
- **The order of the names settles nothing.** Only words that say it do, such as *I'm Ash, with Sam*.
  Where none do, setup makes the trip and then asks *"Which name is yours?"* before it makes the form.
  With no answer it makes none.

With nothing to show, the message is today's.

**3. Each statement has one home,** but for the wish Decision 1 writes twice. One sentence may hold
several statements. Each is taken through these rows in order, and the first that fits decides.

| What was said | Where it goes |
|---|---|
| A need, of anybody: the speaker, a named person or somebody not named | Saved nowhere by setup, the log included, and not listed under anything else. Setup says so and gives the line that takes it for this trip: `/trip-record travelers`, or `/trip-record person` for somebody who may fill in no form |
| A wish or a dislike of somebody else's, named or not, whatever verb it uses | Saved nowhere by setup. It says so and names a command that can take it, such as `/trip-record travelers` |
| Whole days (not hours), money or plans of the speaker alone | The speaker's own trip form |
| A firm fact | One line of its own in the first entry of the trip's log, which opens *Said before the trip was made:*. Setup also gives one filled-in `/trip-record fact` line that puts all of them in the trip's file |
| Any other answer of the speaker's own, with a line setup fills | That line, in the speaker's own trip form |
| Anything else that counts | A line of its own in the same entry, and setup says that no answer holds it yet |

Who is going and how many go on the roster and the count, and a named place that is settled goes in the
trip's name and title, as today. The destination stays `/trip-record destination`'s.

- **A need is asked about first, and what follows from it is part of it.** *"I'm pregnant, so no
  flying"* is one need and no wish: what a need itself requires is never offered. *"Somewhere flat,
  I can't do stairs"* is one too, and a plain yes keeps nothing of it. Where the need is the
  speaker's own, setup offers the wish by itself, without the reason, and saves it only where the
  reply names it. Where it is somebody else's, setup offers nothing. What somebody never eats is a
  need. The trip form has no place for a need, on purpose: most are true of a person on every trip. So
  the interview, which keeps one for every trip, is named second: this trip reads it only once the
  two are connected. A passport is not saved either, and only the interview takes one.
- **A wish of *we* is the speaker's alone.** How far to go is part of the place: said as a wish it
  stays on `Would love`, and a limit said with a *no* or a *not* goes on `Rather skip`. No word is
  added to make a wish a skip, and the list says that a skip can take a place off for everybody. A
  mood stays with the place it describes: *somewhere relaxing by the sea* goes on `Would love`, whole.
  A mood with no place in it goes on `Trip vibe`. How long goes on `Trip length`, in the same form.
- **Days are dates on the calendar,** such as *3 to 10 October*. A month with no days is never a firm
  fact.

**The log keeps what was said. The form is what is read.** Where the form cannot be written in the same
go, the speaker's answers wait on a line of their own in the same entry, apart from the firm facts.

**4. Setup may write one traveller's answers: the speaker's, in a form that does not exist yet.** It
writes the blank trip form with the trip's slug, the name in the title, and the lines the speaker said
yes to. Everything else stays as the form ships. A line that only the lasting record asks for is added
under its own heading, as `/trip-record profile` adds it. It answers for this trip only. Setup never
edits a form that exists, and it writes answers in nobody else's.

- **No answer, no form.** A speaker who gave none of their own gets no form, and neither does one who
  gives no name or is not going. Setup says so, and that the first list will have nothing of theirs to
  rank.
- **Where the speaker may be somebody already saved,** the offer to connect them comes first, and
  one write then carries both the link and the answers, with the link last in the frontmatter, as on
  every linked form. The offer says that on this trip, what they said stands in for their saved
  answer to the same question, places to skip included, and that one that still holds has to be said
  now. Setup does not open the record, so it cannot say whether the two differ. On a no, or a reply
  that answers neither way, setup makes the form with the answers and no link, and names
  `/trip-record link`. With no reply it makes none.
- **Once the form is made, setup saves nothing more of what is said.** It names `/trip-record profile`
  for an answer, `/trip-record fact` for a firm fact, and `/trip-record destination` for a place they
  now say is decided.

This supersedes `ADR-063` in part, for the speaker alone: Decision 4's rule that the file setup
writes is the blank form with its slug and link, and Decision 8's that one shell command makes it.
Setup's own message, put again once for want of a yes, joins the repeats that Decision 6 says are no
new question. The rest stands.

**5. The firm facts are shown again before a first plan, and not asked for.** `/trip plan`, `replan`
and `reorder` look first for that one line of the log, on a trip that has no plan yet. They read
nothing else of the log. They then look in the parts of the trip's own file that `/trip-record fact`
and `/trip-record group` write. Where those do not answer all of the same question, they show the
person's own words and the filled-in `/trip-record fact` line, say that a plan made now can miss
them, and start no agent until the person answers: send the line first, or plan without it. In a run
nobody can answer they show the same, start no agent, save nothing, say so and end.

**`/trip-record fact` takes several statements in one line.** Each is routed on its own by the rules
that verb has, and it may still ask about one, or name a second command. An amount for the whole
trip has no labelled line in the trip's file, so it goes in as the last line under
`## Budget Posture`, in the person's words. `CLAUDE.md` § *Write ownership* does not change.

**6. Setup starts nothing else.** It ends by naming `/trip ideas --trip <slug>` for a trip with no
destination, so the command reaches this trip whatever others exist. Making the trip and ranking
places stay two acts. Under `ADR-064` one sentence may name both, and one yes then covers both. No
verb gains the other's steps.

**7. Where nobody can answer, or the trip exists.** A run nobody can answer stops at the message in
Decision 2. It makes no trip, and says that nothing was saved (`ADR-051`). Where the trip exists,
setup saves nothing that was said. It names `/trip-record`.

**Reading the conversation is allowed.** `ADR-007` § 2 bounds which files a command may read. The
conversation is no file, and setup already takes the trip's name and its mode from it.

**What people are told, in one sentence,** wherever setup is named to them: *"You don't have to say it
again: setup shows what you have already said, and saves what it can when you say yes."*

## Consequences

**What it gives.** Somebody with only an idea sends no more messages than before, where one reply
gives the names, which of them is theirs, and the yes. The first shortlist then ranks the kind of
place they described. Somebody with dates, people and a budget is asked for none of them again: the
line that saves the dates and the budget is ready to send.

**What it costs, and is accepted.**

- **The first shortlist is mostly the speaker's own sentence.** It ranks a kind of place, as one
  voice, and says how many of the group it heard. It names no town the speaker did not. A speaker
  who named only facts, or only a mood, gets a list with nothing ranked. Money is not ranked either:
  from *if flights are cheap, Iceland* it counts Iceland and never sees the *if*.
- **Firm facts take one more line to reach the trip's file,** and that line may bring one question
  or name a second command. Until then they are in the log. Nobody is asked for them again (Decision
  5). `ADR-062` § 4's stop, when it is built, shows them too. All this goes when a plain yes can run
  `fact`.
- **That stop comes back** each time, until the line is sent or the trip has a plan. A fact that
  `/trip-record fact` has no place for ends it once sent as a *note for all agents*. An overview in
  `IDEATION` can leave no plan on file, so there only the line or the note ends it.
- **A need said early is not kept.** Until the person sends the line for it, nothing plans around it.
- **Setup's message is longer,** and a reply with no yes costs one more message.
- **One more file to write in full,** about 21 KB. That it writes over no
  file rests on a rule here, and not on the shell command of `ADR-063` Decision 8. The folder is new,
  so the risk is small.
- **A wish, or a place to skip, can hide a saved one,** for this trip.
- **A wish given for one trip can become a lasting one.** `/trip-record extract` can carry it into
  the person's record. It asks first.
- **A group added later may leave the speaker unlinked.** `group-expand` leaves out a member whose
  form differs from their record, and says so. `/trip-record link` joins them.
- **Nothing enforces Decisions 1 and 3.** A session judges what was said. The list is the safeguard.
- **Trips that exist gain nothing.** `/trip-record profile` adds a `Would love` line to one today.

**What is hard to undo.** Nothing in the rule. Forms already made stay, and read like any other.

**What it makes false elsewhere, once setup does this.**

- `skills/trip-new/SKILL.md`: that setup answers nothing in a profile; that it makes a file for a
  connected traveller alone, and a fresh copy over one would drop a link and nothing else; and that
  dates, desires and budget wait for the form.
- `skills/trip-new/saved-people.md`: that the copy for a connected speaker is the blank form, made
  by the one command; and that a no leaves the trip as it stands, or is asked about once more, where
  the speaker has answers to write.
- `skills/trip/SKILL.md`: that no verb reads `trip-log.md`.
- `skills/trip-record/SKILL.md`: in § `fact`, that one statement is taken at a time; in § `profile`,
  that a form made from the shipped one never holds a lasting answer until it is linked; and in
  § `group-expand`, that a trip whose setup connected nobody holds no traveller's file. `ADR-016` § 4
  says that last one too, and is amended then.
- `reference/data-model.md`: that the traveller's form is filled by hand alone; and in the **Set.**
  rule, that no command creates an override as a side effect.
- `reference/data-architecture.md` § 1.1: the writer of `travelers/<traveler>.md`.
- `CLAUDE.md` § *Starting a new trip*, step 6: who may fill in a form.

## References

- #1823 — how what was said reaches the trip; #2714 — budget and distance in the ranking; #2909 —
  the front door acting on a yes.
- [ADR-006](ADR-006-third-party-data-capture.md); [ADR-007](ADR-007-command-entry-point.md) § 2;
  [ADR-016](ADR-016-reusable-groups.md) § 4;
  [ADR-030](ADR-030-what-the-private-site-may-show.md) § 2; [ADR-051](ADR-051-a-verb-runs-until-it-asks.md);
  [ADR-062](ADR-062-where-a-trips-shape-is-chosen.md) § 4 and its Consequences;
  [ADR-063](ADR-063-what-trip-setup-reads.md) Decisions 4, 6 and 8;
  [ADR-064](ADR-064-one-trip-skill.md) Decisions 1 and 5;
  [ADR-069](ADR-069-a-rebuild-keeps-a-stand-in.md).
