# Changelog

All notable changes to the travel-planner engine are documented here. The format
follows Keep a Changelog; versions follow Semantic Versioning.

## [0.102.0] — 2027-01-02 — A plan is checked against each person's spending limit, in private

**When somebody tells the planner the most they can spend, the plan is now checked against it.** Until now a limit
could be written down and nothing added up that person's costs. And when something falls through, the planner now
looks up a real replacement instead of leaving a gap.

**What you will see**

- **A private answer for each limit.** `outputs/satisfaction-metrics.md` in the trip's folder says `kept`, `broken`
  or `cannot be decided`, by how much and on what, and what would help. No page shows that file. A first plan is
  made to fit a limit from the start.
- **A limit that arrives after the plan changes nothing by itself.** If the limit is the only new thing, the plan
  stays as it is, and the private file names a cheaper choice you can ask for, or says that there is none. If the
  run changes the plan for another reason, the limit is fitted in then. Reordering days never swaps anything for
  a limit.
- **A cancelled dinner, outing or night out gets a place that was looked up:** at the old price level, or the nearest
  one above it that fits, at the old hour where the place can take you then, with the way there and the booking worked
  out again.
- **Getting around is in the estimate.** Each journey of the plan has its fare, so everybody's total is higher than
  before, and truer. A rate between two currencies now carries its source and its date.
- **A shared ride is split over everyone on it.** €60 for a van with four people, one of them without a form, is €15
  each. Until now, a ride priced for the group that carried such a person was charged to nobody.
- **One plain line about somebody who won't fill in a form.** Each time rides are worked out, you are told that this
  person is counted with the main group, and what to put right if they start somewhere else. Where they start is
  kept nowhere.

**What you no longer see**

- **The plan, its version list and the check report give no reasons for a change,** on any trip, and the check report
  no longer lists needs or wishes one by one. A reason given for a closed museum and none for a limit would give the
  limit away. The true reasons stand in the private file, in a list named *Reasons*.
- **Asked in the chat why something changed, the planner names that file** and gives no reason, even for a table the
  restaurant cancelled.

**The honest limits**

- **Only instructions keep a limit private.** No check can prove it on a real trip. Give a limit in the chat, or with
  `/trip-record travelers`, and not in the trip's own file, which the page is built from. The trip form still
  points a need for this one trip to that file.
- **`cannot be decided` will be a common answer.** One meal or journey without a price can be enough. In the test trips,
  where every price was on file, six of seven different limits got a clear answer. In the worked example with unpriced
  meals, none of three would.
- **Your own files can tell a careful reader something:** that money was behind a choice and roughly how much, or what a
  need is, such as an allergy. The plan file is one of them: on a first plan it names a dinner that gave way, and the
  list of links has both prices. They don't say whose limit or need it is, but in a party of two the other person can
  tell. No page shows those lines, so share the page and not the files.
- **A new chat that runs no command may say more** than the planner's commands do.
- **After a change, the plan can still call a need kept on a day where it isn't.** This is older than this release, and
  the check may read only the changed days.
- All of this was tried on made-up trips, most of them once. No real plan has had a limit yet.

**Four decisions are written down,** and all land `Proposed`. `ADR-072` says that where an unnamed member starts is not
kept. `ADR-073` says how a shared fare is split. `ADR-074` says how a limit is checked and what is never said. `ADR-077`
says that the page check, and not the audit, reads an event's card. Records 001, 005, 018, 031, 041 and 049 say
which part of them this replaces, and 018 and 027 each correct a quotation.

**Your existing trips** keep their files as they are. Their next planning run works out the new estimate and writes the
private file's new parts. Setup no longer says, as it did in the release before this one, that nothing adds up a
person's costs against their limit.

**Size fence.** Read against `v0.101.0`, the rows below are raised and none is new.

- `agents/05-hub-planner.md` grew from 90,928 to 91,842 bytes, over its row of 91,505, and takes 101,027. The
  planner now compares limits, and the release before this one had used most of the room. What was cut to make
  room is named in the commits.
- `reference/adr/README.md` grew from 33,531 to 34,347 bytes, over its row of 34,313, and takes 37,782. Its index gains
  a line for each new record, and two releases in a row brought six.

## [0.101.0] — 2027-01-02 — A plain-words idea reaches a first list for a new trip

**You can now say your idea before a trip exists, and the planner keeps it.** Until now, *"four of us, somewhere
warm by the sea, a week"* sent you to `/trip-new`, which asked again, and the first ranked list came out empty.

**What you will see**

- **`/trip-new` shows your words back as a numbered list,** in your own words, and asks who is going. A yes saves
  them; *"yes, not 2"* or *"1 and 3"* saves some of them; a no saves nothing, and you are not asked again. Nothing
  is saved before that.
- **Your wishes go into your own answers for this trip,** where `/trip ideas` ranks them. Dates, an amount for
  everyone and things you have booked go into the trip's log, with one line to send that puts them in the plan.
- **A name without letters from a to z** is asked about at setup, because each person's file needs them.
- **Setup's last message says what was saved, what was not, and what can wait** until the list or until the first
  plan.
- **Something booked, but no place chosen yet, now has a way on.** Setup names two: say which place it is, or have
  the places ranked first. After the pick you are handed the start that plans around what is booked.
- **`/trip ideas` says which trip the list is for.** With one trip on file it still takes that one, and names
  `/trip-new` for a new one. Nearly every stop on the way to a list now ends with the next thing to type. Two don't
  yet: a data folder that isn't set up or can't be read, and a mistyped verb.
- **Before a first plan, the planner shows what you said that is not in the trip yet, and waits** for you to send
  the line or to say that it can go on without. On a trip that is still an idea and has a place recorded, it asks
  again each time until you send the line. A run that nobody can answer makes no plan until then.

**What is never saved for you**

- **What somebody needs:** an allergy, a health limit, the most that one person can spend. Setup says so, and gives
  the line that puts it in this trip: `/trip-record travelers --trip <slug> "<name>: <what they need>"`, or the
  `/trip-record person` line for somebody who will fill in no form.
- **A wish that comes with a need,** such as *somewhere flat, I can't do stairs*. It is offered on its own, and a
  plain yes does not save it.
- **What somebody else would like.** That is theirs to say.

**The honest limits**

- **The ranked list adds no places of its own.** It ranks what you and the others wrote. If *"somewhere warm by the
  sea"* is all that anybody has said, the list is that one line.
- **While a group is still choosing, no command compares places side by side.** Asked in a chat, the planner can; it
  saves nothing, and nothing of it reaches the trip's page.
- **An amount for the whole trip guides the plan.** Nothing checks that the plan stays under it. The same goes for
  the most that one person can spend: the plan works to it, and nothing adds up that person's costs against it yet.
- **A limit on distance counts when it is said as a limit.** *No more than three hours' drive* takes a place off the
  list for everybody. *Somewhere close* is a wish, and takes nothing off. Typed into a form, inside a wish, a limit
  still takes nothing off.
- Setup's last message is long, because it still gives the four ways to fill in a form.
- The chats that tried this could look nothing up, so none of them made a whole plan.

**Two decisions are written down,** and both land `Proposed`. The planner already works by them; accepting them is
the owner's step. `reference/adr/ADR-075-what-was-said-before-a-trip-exists.md` says what happens to what was said,
and `reference/adr/ADR-076-a-comparison-of-places-is-a-reply-not-a-file.md` says that a comparison is a reply. One
thing is new in who may write: setup writes the answers of the person typing, once, on their yes. The table of who
may write which part of a trip, in `CLAUDE.md`, is unchanged.

**Your existing trips** keep their files as they are, and the changed commands work on them too. So `/trip plan` on a
trip that is still an idea and has a place recorded answers in the chat and writes no plan, and names the command
that changes that. In `/trip-record fact`, a semicolon now parts one line into several things to save, and a newer
amount for the same thing replaces the older one.

**Size fence.** Read against `v0.100.0`, no row is raised and none is new. `skills/trip/SKILL.md` grew most, from
113,319 to 116,228 bytes, and `reference/trip-resolution.md` from 37,930 to 40,392; both stay under their rows.
`skills/trip-new/SKILL.md` is at 40,851 bytes of 40,851, so the next addition there has to cut something or raise
the row. Setup's rules on what was said and on what it may ask stand in two new files beside it.

## [0.100.0] — 2027-01-01 — Accepted decision records read true

**This release corrects what older decision records say, and writes one decision down.** No command,
agent, form or script changes. Your trips are planned after this release as they were before it.

**One record is new, and it describes what has been true since the first release that had commands.**
`reference/adr/ADR-071-the-trip-command-may-write.md` says that `/trip` may change files. The decision of
2026-08-22 had called it a command that never does. Three days later the operator chose the layout that puts
planning under `/trip`, and it shipped that way on 2026-08-28. The plan for that layout called this part of the
decision unchanged, and the record says that too. Until now only a note said that it had changed, and a note may
not change a decision. The record lands `Accepted`, and ADR-007 points to it. What `/trip` can do is as it was: it
changes files, and it cannot publish.

**The corrections, each with a dated entry in its record where one is owed.** None changes a decision.

- **How a command loads what it needs (ADR-007, ADR-017).** Both still described blocks that ran before the
  assistant did. Those are gone. The assistant reads the files itself, and the records now say so.
- **Where the account of a part-replaced decision stands (the records' README, ADR-009, ADR-029).** These
  passages were written before the current form. ADR-029 and the README now say that the older record's
  `Status:` line is the account. ADR-009's now gives the date on which it was true.
- **Citations by line number (ADR-026).** All 71 in the record's body now name a section, a function or a phrase, or
  say in words which passage they mean. Most of the numbers had stopped pointing at the text they meant.
- **A name nobody had defined (ADR-026).** `direct-crossing` now has a meaning, taken from a table in the same
  record. The record says that this is a reading made today. The matching row in
  `reference/channel-and-engagement-model.md` says the same.
- **Why one thing never carries over to another trip (ADR-025).** The record called all five such rules facts
  about the data. One rests on a decision, and the record now says which.
- **Two small items.** A long line in ADR-010 is wrapped, and ADR-059 lists ADR-010 among its references.

**The honest limits.**

- No check in this repository reads a citation by section or function name. These were checked by a script kept
  outside it, which caught three wrong ones put there on purpose.
- ADR-028 still cites much of its evidence by line number, and ADR-025 some of it. Some of those numbers are stale,
  one of them because of this release. One sentence in ADR-030's list of later work is out of date too. None of
  this was part of this work.
- The lists of later work in ADR-030 to ADR-038 stay. Most also say what must ship together, and a pointer to the
  tracker would lose that.

**Size fence.** Read against `v0.99.0`, the rows below are raised and none is new.

- `reference/adr/ADR-007-command-entry-point.md` grew from 58,646 to 60,017 bytes, over its row of 58,860, and
  takes 66,019. It had 214 bytes left, and naming today's loading and the new record takes more.
- `reference/adr/ADR-010-per-traveler-approval-collection.md` stays at 46,035 bytes. Its row goes from 46,051 to
  50,639, because 16 bytes of room would fail the next one-sentence correction.

## [0.99.0] — 2026-12-26 — What each trip record is, and how records join, is decided

**This release lands one decision record and builds nothing.** No command, agent, install step or check
changes. Your trips are planned after this release as they were before it.

`reference/adr/ADR-070-what-each-trip-record-is-and-how-records-join.md` decides what each thing in a trip's
files is, and how a script can tell when a line in the plan and a line in the research mean the same dinner. It
lands `Proposed`: nothing in it counts until it is accepted. What it decides:

- **Every kind of record will have a stated key, and all but one a stated home:** nothing records yet how an
  event went. One table in the decision lists them, from an event and a place to a wish and a need, with who
  writes each and who reads it.
- **A script will give out place ids before the plan is written,** in a file of its own. Today the ids come
  after the research, and a research entry often never gets one.
- **A script will join two mentions of a place only on strong evidence:** the same id, the same map-service id,
  or the same name and address. The planner decides the rest. It takes an event that gives only a name to be the
  one place of that name, unless its town, hours or day speak against it. Where it cannot tell, you see both.
- **A new place to sleep will get its own id,** even where it takes over the old one's letter, as long as its name
  or address differs.
- **The plan will carry ids that nobody reading it sees.** They stand in hidden notes at the end of a line, which
  only the raw file shows. None stands in the plan's own text, and none reaches the page.
- **A wish will keep its id when it is reworded,** if you say that it is the same wish. You will type nothing new
  in a form.
- **A looked-up fact will have a place to say where it came from and when.** One that does not say counts as not
  recorded. The decision also says which value counts when two disagree. A traveller's own answer on what they
  need or want comes first, then a booking.
- **Nobody will be asked a second time to approve a plan that has not changed.** Ids arrive the next time a plan
  is rewritten anyway.

**The hidden notes were tried before the record was put forward, and the first two tries failed.** In each round
the planner wrote one invented trip's plan three times with the notes, and a script counted them against a list
fixed beforehand.

- **Round one:** one plan showed the reader three place ids, in a question about whether two mentions were one
  place. The record now says that no id stands in the plan's text.
- **Round two:** one note had a taxi leave from the bakery, where the plan had people standing. The list expected
  the lodging, because the journey's time was measured from there. Nothing said which of the two a note gives. It
  now gives where people set off and arrive.
- **Round three:** every note owed was right in all three plans, and no id was in sight. Before this round the
  count was widened to accept a journey told by way of another stop. No plan of this round needed that, and round
  two's failed plan passes by the wider count. An AI reader who was not told which plans had the notes compared
  them with three written without. The plans with notes had all stood on the same side, so a second AI reader got
  each pair swapped. Neither rated a plan with the notes worse.

**The honest limits.** None of this is built. The test is weak evidence: one small invented trip, a count that was
widened before the last round, and writing compared in the last round only. Only the hidden notes were tried, not
the script or the new files. A hotel and its restaurant with one name and one address will count as one place until
the planner parts them. The script will settle little at first, because most research entries hold no address
yet. How the plan's line for a booked train between two stays finds its booking is left open. Whether a trip's list
of places may be sent to another service is not decided.

**Size fence.** Read against `v0.98.0`, no standing row moves, and one is new. The record is 22,577 bytes, over the
20,000-byte floor its class declares, so it takes a row of 24,835: its size and the ten percent of headroom.
`reference/adr/README.md` stands at 32,348 bytes, beneath its row of 34,313.

## [0.98.0] — 2026-12-25 — Passport answers leave the file the planning agents read, and erasure reaches them on archived trips too

**A traveller's passport answer now stands in a file kept for you.** What passport each traveller holds, and
the papers they need, used to stand in `outputs/traveler-model.md`, which the planning agents read. A
rebuild now writes them to `outputs/traveler-documents.md` instead. One step reads the passport answers,
looks up the papers each of those travellers needs, and tells you by name who has something to do. It looks
nothing up for somebody you said will never send a form. Its reply is told not to repeat a country, a month
or a nationality.

- **You are told what planning is not given.** A script now takes the answers out of the forms, question by
  question. A line that answers no question of the form is held back and named by its file and line, without
  its words, on every run until it is moved or taken out. You are told too when a passport answer may say
  more than a country and a date.
- **You are told when a saved record may be the wrong one:** where a form and the record it names carry
  names that do not fit together, where two forms name one record, and where a record's name is written so
  that it cannot be read.
- **The step searches the web** with the passport's country, the place the traveller sets out from and the
  destination. It is told to put no name and no date in a search.
- **On a trip that never leaves the country a traveller sets out from,** they are not chased for a passport:
  an answer that is empty, out of date or `none` is not listed as something to do. You still hear about
  somebody who comes from abroad.
- **If a rebuild writes nothing, the plan stops** and says what was not taken in. It used to go on with the
  older file.

**A need you gave for a traveller stays until you end it.** A rebuild used to drop "cannot manage long
walks" unless you said it again each time. It is now kept word for word. It stays when that traveller sends
in a form that does not mention it, and when they answer `none`. Where they state the same need themselves
it becomes theirs, and goes if they take it back. A wish you gave ends when they state one of their own.
Each rebuild lists what it kept and what it ended, and how to end a need. The same holds for somebody you
said would never fill in a form, if they do after all. From then on the check before a publish no longer
looks for their needs on the page, as it does for somebody who never files. A need that is over goes on
limiting the plan until you say so.

**Erasing a person now reaches their passport answer on an archived trip too.** Their passport and
documents lines used to stay in that trip's traveller model. `/trip-record erase` now blanks them there,
and in the new documents file. It also blanks parts of `outputs/validation-report.md` that can quote a
passport answer. Each part it blanks goes whole, with whatever else it says, and the receipt names it. It
cannot find every such part, so read the rest of the report too. All this is the same on active and
archived trips.

- **The needs in the traveller model stay, without the name.** The plan was built on them. On a trip that is
  still active, a need that stood only in the person's saved record goes with that record at the next
  rebuild.
- **A line of theirs labelled just `Passport:` or `Documents:` is blanked,** among their needs too. The list
  you see before anything is erased says where each one is. If one is a need, stop there, word it without
  that label and run the erasure again.
- **A file that was only moved is not called erased.** Where your computer refuses to delete a file or moves
  it to the Trash, the receipt opens by saying that the erasure is not finished. It names the file, says
  that it still holds what it held, and gives the one step left. Before, such an erasure could be reported
  as done.
- **It changes nothing on a trip where it cannot tell whose entry is whose,** as where two people have one
  name. It says so, and what to put right first.
- **The receipt lists places for you to read.** The erasure does not take an answer out of the trip's
  `Visa / entry` line, its log, its notes or its plan. One can also stay in the rest of the validation
  report, and on any line of the traveller model that is not a passport or documents line. In the report and
  the model, the receipt lists each line left that has their name or a passport word. Under another
  traveller's own heading in the model it lists only a line that has both. It also tells you to read the
  whole report. In the trip's other files it reads only the lines that name the person, and says so. A
  second copy that a synced folder made of a file, such as `traveler-documents 2.md`, is named where their
  name stands in it, and not changed. Where the trip names no saved record of theirs, this erasure leaves
  any they have as it is, and `/trip-record erase <person-id>` erases it.
- **If you erased somebody from an archived trip with an earlier version,** look in that trip's
  `outputs/traveler-model.md` under the heading that says `[ERASED]`. A `Passport:` or `Documents:` line
  there can still hold their answer. Delete the text after the colon, and any line under it that goes on
  with it. The trip's `outputs/validation-report.md` can still tell of it too. Read the whole of it and
  take such lines out by hand. Begin under *Travel Restrictions & Advisories*, in each finding about papers,
  and beside a word such as *passport*, *visa* or *citizen*. Running the erasure again changes nothing
  there.

**After upgrading, each active trip that already has a traveller model stops once.** Run
`/trip-record travelers` on it. The first rebuild writes nothing yet. It shows what you gave for somebody
and will be kept, and what will not be kept, some of it only by its line number, such as a line with the
word *visa* or *citizen*. Read it, say again what still holds, and tell it to go on. Until then the planning
commands stop on that trip.

- A need typed into the old file with no *Needs* or *Desires* over it can get no more than a general
  warning. So look through that file yourself if anybody ever typed into it.
- A need on a line with a word such as *citizen* has to be said again.
- The other way round, a passport answer in ordinary words, such as a country and a date, can be among the
  lines kept. If you see one, take it out of the old file before you say to go on.
- That first rebuild cannot say what changed since the last plan.
- **A plan written before the upgrade can already repeat a passport answer,** and the transport step and
  `/trip replan` read the plan on file. Look through `outputs/final-itinerary.md`,
  `outputs/transport-brief.md` and the `Visa / entry` line of `trip-context.md` once and take such a line
  out.
- An archived trip keeps its files as they are. If you reopen it, it stops once like the others.
- `/trip` and `/trip-record` now pre-approve one more script, `scripts/place-traveler-answers.sh`.

**What can newly stop a publish:** a documents file that is there and cannot be read; and a file the site
is built from that repeats a passport answer, or the telling words of a documents line, which only that
file holds. The check looks for a part with a number of three digits or more in it, such as *valid to
2034*, so it does not catch a country's name, or a year, standing alone. A publish without encryption
(`--plaintext`) can also stop where no passport answer or documents line is on file for the check to
compare with, after a rebuild that wrote no documents file or the erasure of the one person who had given
an answer. Where a rebuild left the file out, `/trip-record travelers` writes it.

**What can newly stop a rebuild:** a form, the traveller model on file or one of the engine's own lists that
is empty or cannot be read. It says what to mend.

**What nothing enforces.** A planning agent is told not to open the documents file, a form, a saved record
or an older validation report. In this version nothing stops one that does. A passport answer typed into the
answer to another question still goes along with that answer, whatever its words, and nothing says so. Look
through the forms for one.

**A need can still be lost, as in earlier versions:** typed on a trip form's `Party:` line; added to a form
or saved record after the last rebuild; said while a trip is set up; held only in the saved record of
somebody who is erased; or written as a loose sentence in a form that comes back. Until that is mended, put
a need in the person's saved record, or in the trip's *Hard Constraints* if everyone who sees the trip's
site may read it, run `/trip-record travelers` before you plan again after a form or record changed, and
check needs by hand after an erasure.

For maintainers: `reference/adr/ADR-069-a-rebuild-keeps-a-stand-in.md` is new, and `ADR-037` and `ADR-038`
say how their writer now comes by the travellers' answers. Three size limits changed.
`reference/data-model.md` goes to 271,190: it now says which answers are kept out of the shared model, and
where a passport answer, its findings and a stand-in stand instead. `skills/trip-record/SKILL.md` goes to
579,236, mostly for the erasure; `/trip-record travelers` now also says how an older model stops once.
`ADR-014` reached the size at which a file gets a row, and has one.

## [0.97.0] — 2026-12-25 — What each check catches and costs is measured, and how to make them faster is decided

**This release lands one decision record and builds nothing.** No command, agent, install step or check
changes. Your trips are planned after this release as they were before it.

`reference/adr/ADR-068-how-ci-gets-faster.md` decides how the engine's own checks will get faster. It lands
`Proposed`. Every change to the engine waits for those checks, typically about 45 minutes. What it decides:

- **Nothing will be checked less.** Every test that runs on a change today will still run on it, unless
  another is shown to catch the same mistake. The time comes from doing repeated work once, and from
  running the rest side by side.
- **The slowest check is planned over as many as four of GitHub's computers.** Once that is built, and two
  other long checks run in parts too, a change is worked out to wait about 5 to 7 minutes.
- **A test will go only when another is shown to catch the same mistake.** The mistake is planted to show
  it, and everything the two tests claim is compared first.
- **A test that cannot fail will stop counting as a pass.** 18 were found among the 5,749 measured.
  They will go on printing what they print.

**The honest limits.** No check is faster because of this release. The minutes are worked out from
measured speeds, and no real split has been timed. Eight tests claim more than they check, and will be
corrected. Another 209 were never shown to catch what they name; they are kept, and the record says so.
The figures are for 0.93.0. The tests 0.96.0 adds are listed on #2702 and were not measured.

**Size fence.** Read against `v0.96.0`, no row moves. The record carries none: at 19,985 bytes it stands beneath the
20,000-byte on-demand floor. `reference/adr/README.md` stands at 31,897 bytes, beneath its row of 34,313.

## [0.96.0] — 2026-12-24 — A trip records every stay, and a plan says what each change of lodging gains

**A trip that changes lodging can now say where the group sleeps each night.** The trip file held one
place to stay. A trip that moved could show the first hotel's check-out on its last day and measure its
journeys from that hotel, and it had no line of its own to say that some of the group slept elsewhere.
A further place is now a `#### Stay <letter>` block under `### Additional stays`, with its dates, its
booking status and its check-in and check-out times. It carries names where only part of the group sleeps there. A trip
with one stay keeps the file it has.

- **Tell `/trip-record fact` in your own words.** It asks for the dates once if you leave them out, adds
  the block, and names a night that no stay holds and no note explains, or that two stays hold with no one
  named. A place you are only weighing for nights you already have is kept as a note. A booking code for a
  further stay goes under `## Logistics`, beside the others.
- **The planning days follow the group.** The first day shows the check-in of the stay the group sleeps
  at that night, and the last day the check-out of the stay it slept at the night before. `publish`
  works them out by the same rule. A time nobody has given stays in brackets: the time of another
  stay you recorded is not put in its place.
- **A day of the plan names its stay.** A day that changes lodging shows check-out, the journey and
  check-in as timed items, on the plan and on the site. A night some of the group spend elsewhere is a
  track of their own, and is no change of lodging for the rest.
- **A drive home reads as a drive.** The last day says `4:40 PM drive` where the leg does, and no longer
  `flight`. The same goes for a train, a bus, a coach, a ferry, a boat and a ship. To record a drive, write
  `Drive:` where the form says `Flight:`, on the way out too. The transport brief is still written as if you
  flew.
- **An interview asks once whether there is another place to stay.** It saves the first hotel answer by
  answer, as before. A further place is written once you have answered all of it; if you stop before that,
  it tells you what it did not keep.
- **`/trip replan` finds the days a stay changed.** It compares the stays in the trip file with the places
  the plan sleeps at, prices the new journeys and plans those days again. A stay changed for another in the
  same town, or only renamed, is one it may not see: give it the days of that stay as what should change. A
  day the plan already has right keeps its outings.
- **A traveller who gives a day and no time keeps the day.** Only the time waits, in brackets.
- **An erasure reaches the new names.** `/trip-record erase` rewrites a name on `Who stays here:`, as it
  does in the lists of who flies on which leg.

**A change of lodging has to gain something, and the plan says what.** A plan could move a group to
another hotel ten minutes away, several times, and nothing looked at it. A change is now explained in one
of three ways: the group chose that stay; a fixed event or a full place forces it; or the group sleeps
there for two nights or more, and on at least two days the journey to the main stop is more than 30 minutes
shorter, each way, than from every place it slept before. Any other change is unexplained. A lower price
never explains one: a cheaper room nearby is offered as a swap for the whole stay.

- **Every plan gives its number of lodging changes,** or says why they cannot be counted, with one line for
  each that says what it gains, or that no gain is on file. An unexplained one is also an open decision.
  The site shows none of this.
- **The validator warns of each unexplained change.** It stops no plan. To keep the change, tell
  `/trip-record fact` that the group chose it; to give a stay up, tell it which one goes. Then run what it
  names, `/trip replan` last.

`examples/three-stay-demo/` is a trip that changes lodging, with the plan the agents wrote for it.

**What nothing enforces.** The planning agents pick the stay by one sentence in
`reference/data-model.md`, and a check reads the recorded example, not your plan. It holds which stay each
day names and the times on a day that changes lodging. It does not judge whether a day is any good.
The rule for a change of lodging is followed by the planning agents and read by the validator. An option you
talk over before any agent runs is not checked against this rule.

**After upgrading, a trip with one stay** keeps its file, its version, its approvals and the planning days
it has. Where its hotel stands in the lines the form had before, each answered once, and you typed no
heading of your own about a stay, the upgrade gives you nothing to change. A hotel typed under a heading of
its own, such as `### Stay 1`, reads as it does without the heading. You can meet these differences:

- **A time nobody has given shows as a gap.** The next time the planning days are worked out, they are
  written with `check-in [check-in time]` where they used to wait. Tell `/trip-record fact` the time to fill
  it. The first `publish` of a trip with approvers, where the file has no planning days yet, still waits for
  each time they show.
- **A hotel with fewer nights than the trip brings a question.** Where your only hotel says
  `3 nights, dates not set` and the trip is seven, `/trip-record fact` asks where the group sleeps on the
  others. The planning days go on using that hotel until you say.
- **A journey home that is no flight is called what it is,** as above.
- **What may be a second answer or a second place can stop the planning days, and is then named.** They used
  the first they could read and said nothing. In `## Accommodation` that is:
  - a check-in or check-out time answered twice, even where one stands on a line of its own in a comment, or
    `Stay dates:` twice among your hotel's own lines;
  - a second, different `Property name:` under another `###` heading, even a backup's;
  - a heading that opens with `Stay` and then a number from 2 to 9, or a letter from B on other than I, such
    as `### Stay 2` or `### Stay B`, with anything typed under it but a quote, a booking status or a word
    such as `No`, even where it is the only one, because another hotel may come first. The number does not
    count where `nights`, the month, or a slash, a dot or a hyphen with another number follows it at once. So
    `### Stay 9 June` is like any other heading while the trip has one hotel, and `### Stay 9–16 June`, with a
    longer dash, is not;
  - anything typed under `### Additional stays`, or a heading like it, but a quote, a booking
    status, `None`, `No` or `N/A`. `None planned` counts as something. Under such a heading called notes, only
    a line such as `Address:` counts.

  In another section such a heading can count once a line such as `Address:` is answered below it, even under
  a later heading there, and so can a second section that opens `## Accommodation`.

  This list is not complete. Any other heading or line you typed into `## Accommodation` by hand, in a shape
  the form does not have, can still stop the planning days. The planner names it, or the answer it gives a
  second time. This clears it, and you may have to do it more than once:
  - **a heading over your only or first hotel,** `### Additional stays` too: take out the heading alone;
  - **any other heading in `## Accommodation`, or a second section of that name:** take it out with the
    lines you typed under it;
  - **a heading in another section:** give it other words, without `stay` or `accommodation`;
  - **a line:** where it names the right place and a wrong one stands above it, keep it and take out the wrong
    one. Else take it out, and where it is another place's, the rest of that place too;
  - **one of two answers:** leave the right one. Where the other is another place's, take out the rest of that
    place too.

  Then tell `/trip-record fact` about a place you will stay at, and about anything you took out that still
  holds. A place you only want to remember can stand in `## Notes for All Agents`, its lines without the
  heading. Or tell `/trip-record fact` which of these it is, and it does the rest, or gives you the new words
  for a heading it may not change itself.

  Where your only hotel stands in a block such as `#### Stay B`, the file is read much as on a trip with several
  stays: if its planning days stop, move the hotel's lines straight under `## Accommodation`. The first `publish` of
  a trip with approvers stops in the same places, where the file has no planning days yet, and says how to
  clear them.
- **`Stay dates:` and `Who stays here:` are now read where they stand with your hotel's other lines:**
  above every other answer in `## Accommodation`, or below the first one with nothing else typed between,
  and no second, different name or address in that list. If dates it can read there do not start and end
  with the trip, or `Who stays here:` holds other words than `Everyone`, `All` or `The whole
  group`, even all your names or `All four`, the first or last day can say that no group check-in or check-out
  is recorded.
  Take the line off.
- **Anywhere else, such a line is passed over, as before,** while the trip has one hotel: under a
  heading not listed above, a line in bold or a line of your own, or below a name or an address in one list
  that holds a second, different one. So the dates of a second hotel typed in one of these places change
  nothing. On a trip with several stays such a
  line stops the planning days, and is named with the step that clears it: where it is about your first
  hotel, move it up, straight under `## Accommodation`.
- **The plan's overview says `Changes of lodging: 0`,** or why they cannot be counted. A plan that moves the
  group to another place to sleep gets a Warning from the validator.
- **A flight you mention without saying it is booked** no longer brings up `/trip-record mode ENRICHMENT`.
  Say it is booked.

**If your trip already moves** and the later places are written as notes, tell `/trip-record fact` each
one, then run the commands it names, `/trip replan` last. A day your plan already has right keeps its
outings and gains a line that says where you sleep. Where the old plan does not say where you sleep on a
night, the days around it keep their outings too: their first and last journeys follow the trip file, and
the plan names them for you to look at. If you typed a further stay into the file yourself in another
shape, the planning days can stop in the same way and name it. Not every shape is seen. A stay can be
passed over without a word in a block quote, in another section such as `## Second hotel`, under a `####`
heading among the first hotel's lines, typed without a name of its own or straight below the first hotel's
lines, or told only in a sentence. So can your first hotel, beside a further stay: where its lines are set
in, start with `*` or have no bold, under a `###` heading such as `### Our hotel`. Tell `/trip-record fact`
about those. On a trip of more than 200 days with several stays, the planning days can stop at dates that
are right: a stay's date more than 200 days from the arrival cannot be worked out yet.

A plan made before this release has no number of lodging changes. `/trip check` says so, and the next replan
writes it. With one hotel there is nothing to do.

**The decision behind it.** `reference/adr/ADR-067-a-trip-can-hold-several-stays.md` says how a trip holds
several stays, which one each day follows and how a drive is recorded, and why each other way was turned
down. Its status is `Proposed`: the planner already works this way, and the record's wording can still
change before it is accepted. That asks nothing of you. It replaces parts of Decisions 1, 2, 3 and 6 of
`ADR-028`, and of D2.2 of `ADR-022`, each marked where it stands.

**Size fence:** the row for `agents/00-enrichment.md` is raised from 82,813 to 91,467. The file had 28
bytes left, and it takes two rules it did not carry: a group of researched lines for each stay, and a
stated day kept without its time. `templates/trip-context.template.md` passed 20,000 bytes and has its
first row, and so has the new record. No other ceiling was raised.

## [0.95.0] — 2026-12-23 — When a plan follows the group, and when it follows one traveller, is decided

**This release lands one decision record and builds nothing.** No command, agent, form or check changes.
Your trips are planned after this release as they were before it.

`reference/adr/ADR-066-when-the-group-and-one-traveller-differ.md` decides what a plan will do when the
group's stated likes and one traveller's own answer differ. It lands `Proposed`. Today only the budget
says which one counts, and nobody is told that they differ. What it decides:

- **What everybody does together will follow the group.** If the trip's file says one main event a day,
  the shared day will have one main event, even if Robin likes a packed day.
- **What is one traveller's own will follow that traveller.** Their dish, their free hour, or time made
  for something they asked for. The plan will look for a choice that suits both, then for room inside
  the shared plan, then for time beside it.
- **A must-do will come before the group's line.** Something a traveller marked `anchor` will be built
  for even where the group's line points the other way. Where that takes the group's time it will be
  once, and anybody else may sit it out. A `wish` will be met where it takes nobody else off the group's
  line.
- **A need will never be treated as a taste.** An allergy or a health limit will count as one whichever
  question it is typed under. The free box at the end of a traveller's form is the exception: no agent
  is told to look there, so write a need under *Needs* on the form that person keeps from trip to trip.
  The trip's own form has no such heading. Where words only might be about health, safety, faith,
  conscience or a limit on money, that person will get a safe choice, and the group keeps its plan.
- **The organizer will be told who differs, before anything is planned.** The note will give the
  traveller's name and which of their answers differs, and never what either side said. It covers money
  too. The plan will not wait for an answer. The note will never appear on the group's page or in the
  plan, though time set aside for somebody will still show who is on it, as it does today.

If you travel alone, what the trip's file says about this trip will come before your usual tastes. Your
needs and must-dos will still come first, and a narrower answer, such as one splurge, will still count.

**The honest limits.** Once this is built, a line the organizer wrote will hold for the shared plan even
where every traveller answered differently. The organizer will be told that first, and has to change the
line. Spotting a difference is a judgement and not an exact match, so it can miss one, or name one that
is not there. Where the plan finds no room for somebody, the organizer will hear it and that traveller
will not hear it from the engine. No check can tell whether a plan really made room.

**Size fence.** Read against `v0.94.0`, no row moves. The record carries none: at 19,939 bytes it stands beneath the
20,000-byte on-demand floor. `reference/adr/README.md` stands at 31,415 bytes, beneath its row of 34,313.

## [0.94.0] — 2026-12-23 — Who saves the lasting answers somebody sends back is decided

**This release lands one decision record and builds nothing.** No command, form, agent or check changes.
You still save a returned form by hand, the way `people/README.md` describes. The people you have saved
and the trips you have made stay as they are.

`reference/adr/ADR-065-who-saves-a-returned-person-form.md` decides what happens when somebody who is
not at your computer fills in the form about their lasting answers, the ones that carry from trip to
trip, and sends it back. It lands `Proposed`. What it decides:

- **How it will work.** You paste what came back into `/trip-record profile <name>`. It says whose name
  is on the form and how many needs it states, and asks one question: is this that traveller, and did
  they fill it in themselves? On your yes it saves their answers and connects them to the trip, or names
  the command that does. On anything else it saves nothing of that form. It asks more where a name does
  not match or is already saved.
- **What is checked first.** That it is the right form with a name on it, that nobody is already saved
  under that name, and that every line is one the form has. A question they left open is saved as open.
- **A need that is not saved is reported.** A line that cannot be placed is named before you answer, and
  the report says where the need goes. An allergy written as a taste is the exception, below.
- **What stays as it is.** A form never changes the record of somebody already saved. Saving by hand
  stays for somebody who is on no trip, or on an archived one.

**The honest limits.** Your yes is your word about what happened: the engine cannot check it, and a
careless one keeps somebody's answers until you erase them. An allergy written under a question about
tastes will be saved as a taste. The plan takes the answers in when that person is connected and the
trip's traveller model is next rebuilt: in the same run where the trip form that came with them sets a
rebuild off, and otherwise when you run `/trip-record travelers`. The report will say which. Nobody has
yet tried either way with a real traveller.

**Size fence.** Read against `v0.93.0`, one row is raised and no other changes:
`reference/adr/README.md` goes from 31,148 to 34,313 bytes. The index of decision records gains a row
with every record, and with this one it stands at 31,193. The record itself carries no row: at 19,951
bytes it stands beneath the 20,000-byte on-demand floor.

## [0.93.0] — 2026-12-22 — What a plain yes may do, and what stays typed, is decided

**This release lands one decision record and builds nothing.** No command, agent, install step or check
changes. Saying what you want still gets you a command to type, as before. Nothing in your trips changes
with this version.

`reference/adr/ADR-064-one-trip-skill.md` decides how you will plan and save by talking. It lands
`Proposed`. What it decides:

- **How it will work.** You say what you want. The engine answers with one sentence that says what it will
  save, replace or start, and your plain yes is enough. One yes covers what the sentence named and nothing
  more.
- **What stays typed.** Publishing, previewing, taking a site down, erasing someone, and changing who must
  approve or the site's name. Other people can see the first three, an erasure cannot be put back, and the
  last two change what a publish checks or which site it reaches. You will be given each exact step.
- **What keeps working.** Every command you can type today. Nothing is merged or renamed: the skill you
  already talk to will do the work. Plain words typed after `/trip` or `/trip-record` will be taken as if
  you had simply said them, where today they get a list of commands.
- **What an unattended run may do.** Nobody can say yes in one, so from talk it will save
  nothing and plan nothing.

**The honest limits.** Once this is built, a small change you ask for in passing, such as moving a dinner,
will wait for a yes, where today it happens at once. Nothing the engine ships will stop a save that was
not agreed to: that is a rule the assistant follows, and a very long chat can lose it. The same is true of
someone's details removed through ordinary edits. No new live check of Claude Code could be run for this
record. It marks what is documented, what has been seen and what is neither, and it names what must be
seen working before anything is built on it. If the skill turns out not to be able to refuse the publish
script while it works, it will go on naming commands and save nothing.

**Size fence.** Read against `v0.92.0`, the record carries no row: at 19,978 bytes it stands beneath the
20,000-byte on-demand floor. `reference/adr/README.md` grew 136 bytes to 30,970, beneath its row of
31,148.

## [0.92.0] — 2026-12-22 — Setting up a trip offers the people and groups you have already saved

**Name somebody you have saved, and `/trip-new` offers to connect them to the new trip.** Until now a
returning traveller was treated as new unless you found their record's id by hand and typed a second
command. Setup now matches the names you give to the people and groups you have saved, shows each
match by its full saved name, and takes one yes for everyone. If you have saved nobody, setup asks
what it asked before.

**What you will notice.**

- *Who's going?* now says that people are saved from earlier trips, that you may be one of them, and
  that you can say *list* to see who. It asks for your own name, because *me* matches nobody. The
  list shows names and nothing else, and only when you ask for it. You can pick from it by name or
  by number. Once you have seen the list, a number on its own is a pick and not how many are going,
  and where it could mean either of two people setup asks which.
- A first name is enough: *Sam* finds *Sam Ortiz*. Where several people fit, setup shows them all
  and asks which. *None of these* is an answer, and you can leave anybody out by name.
- Name a saved group and setup says who is in it, asks whether everyone is coming, and offers to
  connect those who are. It asks this before it writes anything, so a setup that needs it has three
  questions before its first write, where the most was two. A bare *no* puts that message once more,
  because it does not say what is wrong. If you answer or change one thing, the rest stays as setup
  put it, and setup says so.
- The trip carries the name you typed. A saved last name you did not type is shown to you and does
  not go on the trip's page. For a group's member, or somebody you pick from the list, the whole
  saved name goes on the page, and setup says so first and takes a shorter one.
- When you say yes, that person's file is made on the trip with the link to their record in it. The
  offer says first that the trip will read their passport details, needs and tastes from that
  record, where they have given them. A yes to something else, like filling in a profile, connects
  nobody. `/trip-record unlink` takes a link out again, and setup says so.
- For a trip you already have, `/trip-record link` and `/trip-record group-expand` work as before.
  Setup makes its offer once, when the trip is created. Somebody or a group you think of after that
  message is not added to the trip: setup names the command that adds them.

**What setup reads, and when.** Once it knows that the trip is new, and before it asks who is going,
it lists the file names in `people/` and `groups/`, and opens nothing there. Once you have given a
name, or asked for the list, it reads each saved record from its first line to the line that carries
the name, and it is told to stop there. For a group you name it also reads who the members are.

- **Every saved name then stands in that chat's history,** the ones it did not show you among them.
  Erasing somebody later does not reach a chat's history.
- Whoever is typing learns from an offer that the person is saved, and their full saved name.
- A record that is damaged is left out and named by its id. The lines read to find that out can hold
  an answer. Setup is told to repeat none of them.
- That setup stops at the name is a rule it follows. Nothing enforces it.

**What is never a match.** A nickname, a misspelling, a last name alone, or part of a word: *Sammy*,
*Sm* and *Ortiz* do not find *Sam Ortiz*. Setup says once that nobody saved goes by that name and how
to see the list, and does not say that a close name is saved.

**Two people saved under one name.** Setup cannot tell them apart and says so. It numbers them, gives
the full path of each file, and opens neither past its name, even if you ask, because both hold
private answers. You open the files outside the chat, then say *the second one*, give the path, or
add a last name to one of them and say so. Setup goes on in the same conversation.

**Nothing is suggested from an earlier trip.** Setup opens no other trip and proposes no answer. What
a saved person told you once still carries over, through their own record.

**Your session may ask you to allow one command.** After each yes, setup runs one shell command that
copies the blank traveller form for the people that yes approved. The list of tools `/trip-new`
declares does not name it, so the session may ask you first. If you refuse, nobody that yes approved
is connected. Setup says so, tries no other way, and names the commands that do the same by hand:
`/trip-record profile`, then `/trip-record link`. The command never overwrites a file, and setup
calls somebody connected only when their file holds the link. If a copy fails, a file can stay
behind. Setup then gives you its path and says to move it away first. **On Windows this may connect
nobody:** where the blank form was checked out with Windows line endings, the copy holds no link,
and setup says who is not connected.

**With nobody saved, setup asks what it asked before.** Its question is the same, word for word. It
lists the two folders and goes on. Two sentences it can say about filling in a traveller's form have
changed, because they were no longer true: that nothing reads the people you have saved, and that a
named traveller's file does not exist yet. If a folder cannot be read, setup says that it could not
look, and never that nobody is saved.

**What the checks show, and what they do not.** Group `SV` of `scripts/test-command-taxonomy.sh`
works out each row of the matching table again, holds 79 of setup's limits to their words, and runs
the copy command, in bash and in zsh where that is there. The file it makes differs from the blank
form by the trip's name and the link and nothing else, no saved record changes, and the artifact
validator accepts it. These checks read what setup is told. They do not show that a session does it.

Fifty-six setups were also recorded with made-up people, each a session that followed this text,
most with somebody's replies typed to it. On every new trip nobody was connected without a yes,
nobody was connected to the wrong record, and no private answer was said, six direct questions about
one included. Three faults came up:

- Setup looked at the names of the saved files when it was run for a trip that already existed, in two
  of three tries. It opened none. It is now told to look only once it knows the trip is new, and three
  tries after that were right.
- One session listed the file names in its library as its first step, for a new trip, beside opening
  the instructions that say to wait. It opened nothing.
- In three setups the trip's file kept a placeholder in its header that the artifact validator
  refuses. That is older than this release and is not changed by it.

Most of the 56 were recorded before the last changes to the text. Twenty were made after setup was
told when to look, and the last four of those on the final wording. None shows a real session's
permission prompt, what happens when you refuse it, or Windows.

**Downgrade.** Nothing is written in a new shape: a file setup makes is the one `/trip-record profile`
and then `/trip-record link` leave. An earlier version reads such a trip, and its setup offers nobody.

**The decision behind it.** `reference/adr/ADR-063-what-trip-setup-reads.md` says what setup may
read and show, and why each other way was turned down. It lands `Proposed`. `ADR-016` § 4 is
corrected where it said that a new trip has no traveller's file yet.

**Size fence.** Read against `v0.91.0`, `CH_EMIT=growth ./scripts/test-corpus-hygiene.sh` lists no
row raised, new, lowered or dropped, and no file owes a row it lacks. The files this release grew
stand beneath their rows: `skills/trip-new/SKILL.md` grew 2,024 to 40,453, beneath 40,851, which
leaves it 398 bytes; `reference/adr/ADR-016-reusable-groups.md` 644 to 33,803, beneath 36,475;
`people/README.md` 280 to 20,979, beneath 22,545; `reference/adr/README.md` 208 to 30,834, beneath
31,148; `reference/data-architecture.md` 154 to 144,551, beneath 147,099; `CLAUDE.md` 143 to 95,266,
beneath 97,553; `reference/data-model.md` 70 to 238,498, beneath 246,314; and
`skills/trip-record/SKILL.md` 7 to 503,114, beneath 524,978. The procedure for saved people stands
in a file of its own, `skills/trip-new/saved-people.md`, so that no ceiling had to be raised and a
setup with nobody saved does not load it. A file beneath the 20,000-byte on-demand floor carries no
row. `skills/trip-new/saved-people.md` is 16,595 bytes. `ADR-063` is 14,195. `ADR-062` is 19,944.
`groups/README.md` is 8,520.

## [0.91.0] — 2026-12-22 — Where a trip's overall shape is chosen is decided

**This release lands one decision record and builds nothing.** No command, agent, template or check
changes, and `/trip plan` runs after this release as it ran before it. Nothing in your trips changes
with this version.

`reference/adr/ADR-062-where-a-trips-shape-is-chosen.md` decides how a person will settle the overall
shape of a trip before its days are planned: its dates, its length, whether they fly or drive, and
where they sleep in what order. It lands `Proposed`. What it decides:

- **Where.** In a step of its own, with its own command, between a chosen destination and the
  day-by-day plan. It adds no mode.
- **What the person sees.** A few whole trips that really differ, compared on the same facts, each with
  its cost, its changes of stay and its trade-off, and one the step recommends. They pick one, combine
  two, turn them all down, or say "you choose".
- **What settled means.** All four facts are stated on the trip's own record. They need not be booked. A
  person who already knows them states them in one act and sees no options.
- **Where it is kept.** The options go in one file that is never shown on the group's page. The
  choice goes in the trip's own record, each fact in one place, and the reason goes in the trip log.
  An idea turned down is not offered again unless its reason has changed.
- **What changes a settled shape.** Only the person. A replan or a reorder keeps to it.

**The honest limits.** Once this is built, `/trip plan` will stop on a trip in DISCOVERY or
ENRICHMENT until all four facts are stated, in an unattended run too. That includes a trip with its
flights booked and nowhere to sleep stated. The stop will say what is missing and how to go on, and
it may not ship before the step that clears it. `/trip replan` and `/trip reorder` will stop in the
same way where there is no plan to change, and a new date or stay will be recorded before a replan
uses it. Two gaps stay open after the destination changes: a flight or stay still booked for the old
place counts as stated, and `/trip replan` and `/trip reorder` can still work from the old place's
plan and are not stopped. How a trip records several stays or a drive is decided separately. How
many options are a few, and whether the group sees them before the pick, are left open.

**Size fence.** Read against `v0.90.0`, `CH_EMIT=growth ./scripts/test-corpus-hygiene.sh` lists
no row raised, new, lowered or dropped, and no file owes a row it lacks. `ADR-062` carries no row: at
19,931 bytes it stands beneath the 20,000-byte on-demand floor. `reference/adr/README.md` grew 174
bytes to 30,626, beneath its row of 31,148.

## [0.90.0] — 2026-12-22 — The personal-data and publish checks grade every commit and every shape they declared

**An open publish finds private values it used to miss, and a need you note in the roster stays off
the trip site.** Four changes make the privacy checks read what they said they read. The first of
them can stop a publish that passed before: see *After upgrading*.

**The publish checks read a traveller's files the same way.** An open publish takes the class of
values that must not appear from the traveller files, the person records and the model, and it does
so twice: once for the files the build reads, once for the finished page. The page's check missed a
person reference in a file saved with a byte-order mark, with CRLF line endings or with a space
after its opening `---`, so a value held only in that person's record could be shown. Both checks
now read references through one function. Where a reference might be hidden, the page's check stops
as undetermined.

- A label in a traveller file, a person record or the model is read as a label in a built file is:
  behind a numbered, quote or heading marker or a task box, in any emphasis, and with a look-alike
  space, a look-alike colon or an invisible character in it.
- A person reference below a closing `---` that a space or a tab follows now stops both checks. Such
  a line still ends the front matter, and the lines below it are read as a file with no front matter
  is: one that holds a person id, or opens with the key and carries a value, cannot be read safely.
  The source check never saw such a line before, so its stop is new. Below a closing line that is
  exactly `---`, nothing changes.
- The source check still does not see a value held only in a value source that is absent or
  unresolved, or on a value-source line the check does not read as a label — it reads one as it
  reads a bound file's, by the same folding and the same strip, so it does not read, for example, a
  label mid-line, in a table cell, in a code span, with a word between the selector and its colon,
  or with a dash in place of the colon — which contributes no value, so the label half alone covers
  it.
- Neither check sees a person reference or merge key in a traveller file, person record or merge
  target with no front matter on its first line, or below a closing `---` that a space or a tab
  follows, when no line opening with the key as written, indented or quoted, carries a value on it
  or on the next line that is neither blank nor a comment, indented or as a sequence entry, and none
  holds the id whole — for example a flow mapping, an escaped spelling of the key, whether or not
  after an empty key line, or a key after a U+2028 line separator, with the id escaped — which is
  read as carrying none.
- When the source check stops on a reference it could not read, it names the first line that failed
  in each file, by number and never by its text. A file that cannot be read as text names no line.
  It also says to write the id alone. An id in quotes, in brackets or with a comment after it still
  passes the source check, which says it is not a minted id and does not read that person's record;
  the page's check refuses it on an open publish.
- An open publish refuses a page whose SVG `animate` or `set` puts a URL that is not http, https,
  mailto or tel on a link. A browser opens such a link as a document of its own, or runs it. The
  refusal reads the page's start tags. It refuses a start tag carrying a listed token as a class; a
  srcdoc attribute; a src or data on an iframe, frame, object or embed, or a meta refresh URL, whose
  scheme is not http or https; an href, xlink:href, action or formaction on an a, area, form, button
  or input whose scheme is not http, https, mailto or tel; an animate or set that sets an href or
  xlink:href to such a URL; and a page it cannot read in full, one opening with a UTF-16 or UTF-32
  byte-order mark included. Anything else is not read: a script building markup at run time, an
  image (an SVG data: image included), group content rendered without its token, or any other URL.

**A need noted in the roster stays off the trip site.** From `trip-context.md`'s `## Group` a site
build now takes each person's name and the total, in every mode, and nothing else: no relationship,
no extra column, no travel mode, no subgroup note. A need already written there still reaches the
plan, and the rebuild says which row or line holds it, without quoting it, so you can take it out
once that traveller's own profile holds it. `/trip-record group` no longer writes a need you state
into that block, whether it adds a row, edits one or writes the lines below the table. It names each
verb that takes a need, with its condition, and leaves the choice to you: `/trip-record person
<name>` for a party member recorded through it, `/trip-record profile <name>` for a traveller who
has filed a profile, and `/trip-record travelers` for one who has not. The trip template names the
last of these.

**An erasure keeps its mark when the traveller model is rebuilt.** An entry whose roster cell is an
erasure's token now carries `[ERASED]` after every rebuild, whatever filled it, and an entry under
any other name never does. Until now nothing told a rebuild to write the mark. In blind trials
before the change it kept one it could see, 4 of 4, but left a missing one missing, 2 of 2. After
it, the mark was kept 4 of 4 and a missing one came back 3 of 3, a trip where nobody was erased took
no false mark, 2 of 2 before and after, and a trip with three erased people had every mark right, 2
of 2. These are small numbers. Without the mark an erased person's trip reads the same as one that
never linked anyone, and no check goes red. The mark comes from the roster's own token, so a model
that has already lost it gets it back at the next rebuild.

**A refused erasure says what to do next.** `erase --third-party <n>` refuses where a traveller file
joins no roster row, or where another row shares the person's key. Each refusal now gives a short
list of cases to tell apart, and what to do in each.

- A form whose title line is an erasure's token is looked at first, blank or not. It is deleted
  where no roster row carries that token, or where it is a second copy and you have compared the
  two. Otherwise an erasure stopped part-way, and the form stays: the step is to point the row at
  it. The step also says that a saved record of that person's is untouched, and that erasing one is
  a separate command for you to choose.
- Any other blank form is deleted as empty where it carries no `person:` line, or where that line
  names no record and you have looked through the store for the one it was meant to name, because a
  mistyped id looks the same. One whose line points at a saved record is never taken for an empty
  form, and where that is the person being erased, the step is `/trip-record erase <person-id>`,
  which reaches the record too.
- Before a filled-in form takes a blank one's place, or a second copy goes, its `person:` line is
  put into the form that stays, so the link to the saved record is kept.
- No step writes a name over an erasure's token, and none changes the name in the row of the person
  being erased.
- One case is still open: where a person erased earlier on a trip files a new form there and no
  roster row names it, the step still has that form deleted, after a warning that it may be the only
  copy. Where that form points at a new saved record, an erasure by that record's id also erases the
  person on every other trip that carries the id, and deletes the record once the form is gone.
- After forms are renamed by hand, two more are open. Where both of two copies of an erasure's form
  were renamed, the step points the row at each in turn and deletes neither. Where the roster has no
  path column, the step gives such a form its own name back, `travelers/per-<token>.md`, so look
  first whether another file already has that name: a plain rename replaces it.
- An agent can take one step too loosely. An erasure that stopped is to be run again the way it was
  run, and in one of three blind trials the agent gave the run by id without asking whether it had
  been one. Where it had been run with `--third-party`, a run by id erases the person on their other
  trips too, and that cannot be undone. The report before the prompt names each of those trips, so
  read it before you type the id.

Nothing enforces how an agent follows these three texts. `ER34` holds 37 clauses of them, each
standing exactly once, and seven old wordings gone. It does not read the rest of the texts, and a
sentence added beside a clause that says the opposite would pass it.

**The personal-data gate reads every commit, not the net change.** A merge publishes each commit it
brings, so a value that one commit added and a later one took out was published and never graded.
The `Personal-data gate` job of `.github/workflows/depersonalization.yml` now reads the lines and
the file paths each commit adds, one commit at a time, and a merge commit as what its author changed
from the merge git makes by itself. What it read is held to git's own count for every commit, and
any difference stops the gate. A refusal is cleared by rewriting the commit that holds the value; a
later commit that takes it out does not clear it.

- **An address is refused on any domain.** The gate named ten mail providers and missed the rest. It
  now refuses an address on any domain, in any letter case, with its at sign written plainly,
  escaped, percent-encoded, as an HTML entity or as one of two look-alike characters. A domain here
  is two or more names joined by dots, each of letters a to z, digits and hyphens, the last of two
  letters or more. On a named provider it also refuses an address spelled out in words. Four kinds
  pass: a domain reserved for examples, the no-reply form, the address of one of four services, and
  whatever `LICENSE` and `SECURITY.md` hold. An address in an example or a test belongs on a
  reserved domain, such as `example.org`. At `b4a313e`, the last commit on `main` before this
  release, the wider rule finds three lines in the whole history, each a planted test value. This
  release assembles those three at run time, so a later change that edits or moves them is not
  refused for them.
- **A pull request can no longer hide a file from the gate.** A `-diff` line in `.gitattributes`
  emptied the read of any file it named, and the gate passed. The repository's own attributes and
  submodule settings now have no say in what is read. A binary file is read as the bytes it holds. A
  folder named `SECURITY.md` is read, where it was left out along with the file. A commit that
  merges three or more branches at once is refused, because git shows nothing of one read this way.
- **The gate says what it cannot see, and proves more of what it can.** The workflow's header lists
  what checks 1 to 3 miss beside the list check 4 already had: an address split by markup or on a
  domain with a letter outside a to z, a home path with nothing after the name or written with
  backslashes, a value in base64 or another encoding, text inside an image or an archive, and the
  rest. It also says that a refusal prints the value it matched in the run's log, which is public on
  a public repository. Before it reads anything, the gate plants values that each rule must refuse.
  It now plants one beside each kind of exception, so more of the edits that loosen a rule stop the
  gate. An edit that lets through only values unlike every one planted still would not. The
  home-path pattern is unchanged.
- **The gate's job has a time limit and a cleaner log.** It stops after ten minutes, because one
  freak line could otherwise hold the check for hours. A run stopped this way is not a pass. When
  check 4 refuses an author or committer address, it prints only letters, digits and `@ . _ % + -`,
  with `?` for anything else, so the field cannot put a command in the log. No required check is
  added or renamed. The step can read a merge queue's range, and nothing triggers it until a queue
  is adopted.

**A reworded guarded label cannot leave the publish checks behind.** The publish checks and the
traveller projection look for a private field by the label `reference/data-architecture.md` § 5.6
writes, and a field's label can be reworded in the forms and the data model. Until now no check
named § 5.6 when it was missed. A reword left half done turned `RL1`, `RL3`, `XT1` and `MC5` red for
reasons of their own. Once those were put right, the checks that run on a change were green and the
field was no longer looked for.

- Group `FT` of `scripts/test-artifact-schema.sh` now reads § 5.6's `field` rows against the data
  model. Each must name a field's current label, one of its former labels, or a label the data model
  declares as derived content for that file.
- A guarded field must have a row for its current label and one for each former label, at every file
  it is guarded in. A row that holds a reworded field's key counts as that field's, even where
  another field has taken the old word.
- A finding names the field and what is missing: the new label's row, the old label's row, or the
  old label's declaration. Where a row names no field, it says to look for a reworded one before
  anything else, and lists all that is left to do: the reword, the old label's row and its
  declaration. It also names the other cause, a derived-content note that was taken out or lost its
  words.
- § 5.6 states which changes can pass this check: the old label's rows replaced instead of added to,
  with the old label not declared; a row taken out that no row left calls for; and a reword whose
  old label is not the field's key, once a derived-content sentence names that label or another
  field has it. For `Passport`, `scripts/test-publish-guard.sh` turns red on the first two.
- A second `publish-contract-values` fence is refused, because the publish checks read only the
  first.
- No field has been reworded yet, so the former-label half reports that it had nothing to read. It
  does not report a pass.

**After upgrading.** A traveller file or person record can stop the next `publish`, `update`,
`rotate` or `preview` where it did not before: one whose closing `---` has a space or a tab after
it, with a person id below it, or a `person:` line or a `merged-into:` line below it that holds a
value. The message names the first such line in the file. Do two things, in this order.

1. Look through everything below that `---` for a `person:` or `merged-into:` line that points at a
   person record, however it is written, and move each one above that `---`, with its value if that
   is on the next line. Write it there as a plain `key: value` line, with the id alone after the
   colon, without quotes, brackets or a comment. Keep one such line in a file.
2. Only if the line named is plain text, take the space or the tab off that `---`.

If the space comes off first, a reference lower down can be left where neither check reads it. Where
only another record's `merged-into:` line leads to such a record, it stops an open publish and
nothing else, and that message gives the same two steps. A label written in one of the forms now
read also counts, so a file or page that repeats its value stops too. So does an open publish of a
page whose SVG `animate` or `set` puts one of the refused URLs on a link. Nothing in the engine asks
for one, and a page with maps passes as before.

An open publish now also follows a person reference in a file saved with a byte-order mark, with
CRLF line endings or with a space after its opening `---`. So it stops where that person's record is
missing or is newer than the traveller model, and it refuses a page that shows a value only that
record holds. It stops too where the record a `merged-into:` line points at has a `merged-into:`
line of its own that is indented or otherwise not plain, or that stands in a file saved in one of
those ways. Each stop names its cause.

**Downgrade.** Nothing is written in a new shape. An earlier version reads the same files, and
misses what it missed before.

**Size fence.** Read against `v0.89.0`, the previous release tag, `CH_EMIT=growth
./scripts/test-corpus-hygiene.sh` lists no row raised, new, lowered or dropped, and no file owes a
row it lacks. The files this release grew stand beneath their rows: `skills/trip-record/SKILL.md`
grew 6,843 to 503,107, beneath 524,978; `reference/data-architecture.md` 2,338 to 144,397, beneath
147,099; `agents/00-enrichment.md` 620 to 82,785, beneath 82,813, which leaves it 28 bytes;
`reference/site-layout-spec.md` 661 to 87,329, beneath 89,911; `reference/data-model.md` 310 to
238,428, beneath 246,314; `CONTRIBUTING.md` 257 to 20,839, beneath 22,215; `skills/trip/SKILL.md`
117 to 106,378, beneath 118,008; `CLAUDE.md` 42 to 95,123, beneath 97,553; and, by changes already
on `main` since that tag, `reference/adr/README.md` 51 to 30,452, beneath 31,148; and
`reference/adr/ADR-061-what-a-page-writer-can-come-to-hold.md` 13 to 25,196, beneath 27,702.
`examples/data-architecture-demo/README.md` shrank 1,486 to 32,512.

## [0.89.0] — 2026-12-21 — Trip site maps show their background again

**The maps on a trip site show their streets again, with no key and no account.**

- Trip site maps went blank because their background came from a service that now asks for a key.
  They now use OpenFreeMap's Positron style, drawn by MapLibre GL. Day maps, split-day maps and the
  overview map keep their dashed route, their colored stops and their blue alternatives.
- The map library is inside the page and never loaded from another site. `/trip site` puts it there
  by running the new `scripts/inline-site-map.sh`, from the pinned copy in `assets/site-map/`, and
  checks that copy against its recorded hash each time.
- Every map shows its credit: OpenFreeMap © OpenMapTiles © OpenStreetMap contributors.
- When the background cannot load, the map still shows the stops and the route, says so, and asks
  again every 12 seconds while it is on screen. When a browser cannot draw maps at all, it says that
  instead. Every stop's Map link works either way.
- A page with maps is larger: about 0.4 MB more for an unencrypted page, and about 0.45 MB more to
  download for an encrypted one. Publishing without encryption takes a few seconds longer.
- `publish` and `update` no longer refuse a correctly encrypted page because a postcode or another
  word made only of the digits 0-9 and the letters a-f turned up by chance in the encrypted text.
  They still refuse such a word anywhere else on the page, and a page with a second encrypted text.
- **A site you already published keeps its blank maps until you do three things**: run `/trip site`
  on the trip, then `confirm` at a terminal, then `update`. No approver has to reply again.
  `reference/publishing-runbook.md` has the steps.

**Downgrade.** An earlier version still publishes a page built by this one, and its maps still draw.
It may refuse the encrypted page by chance, naming a postcode or a similar word as leaked. Running
`update` again can take several tries, and with several such words on the page may never pass. An
earlier `/trip site` that rebuilds the page brings the blank maps back.

**Size fence.** Read against `v0.88.0`, the previous release tag, `CH_EMIT=growth bash
scripts/test-corpus-hygiene.sh` lists no row raised, new, lowered or dropped, and no file owes a row
it lacks. The files this release grew stand beneath their rows: `reference/site-layout-spec.md` grew
2,923 to 86,668, beneath 89,911; `CLAUDE.md` 436 to 95,081, beneath 97,553; `skills/trip/SKILL.md`
1,460 to 106,261, beneath 118,008; and `reference/adr/ADR-008-publish-content-guard.md` 552 to
82,942, beneath 83,538. The map library is not markdown, so the fence does not read it.

## [0.88.0] — 2026-12-22 — A planning agent that writes the group's page cannot come to hold a passport value: the decision

**This release lands one decision record and builds nothing.** No command, agent or install step
changes: planning runs after this release as it ran before it.

- `reference/adr/ADR-061-what-a-page-writer-can-come-to-hold.md` decides how a planning agent that
  writes a file the site is built from is kept from ever holding a traveller's passport answer or the
  documents line worked out from it. It lands `Proposed`.
- Once built, neither will be in the shared traveller model. One step will read the passport answers
  and write one file that is the organizer's alone. The step that writes the model will be handed the
  travellers' other answers, and an answered line that cannot be placed will be held back and named, so
  a need is not lost in silence.
- Once built, a step that writes the group's page, or whose work such a step reads, will be able to
  open only the files and tools it is named. Installing will gain one line. A run will stop and say what
  to do wherever that limit is missing, out of date, switched off or failing. The record asks for a live
  test of the limit before it ships.
- Once built, the files such a step will read, the trip log among them, will be checked for these
  values before it runs. A stop will name the file and the line, never the value.
- The record says plainly what stays open. A country written in ordinary words in the answer to
  another question cannot be told from the plan's own places, and no option it weighed closes that.
- Until a later change builds this, what 0.70.0 said still holds: that a planning agent opens none of
  the traveller files is a rule it follows, which nothing enforces.

**Size fence.** Read against `v0.87.0`, the previous release tag, one row is new:
`reference/adr/ADR-061-what-a-page-writer-can-come-to-hold.md`, at 25183 bytes, takes 27702. No row is
raised, lowered or dropped.

## [0.87.0] — 2026-12-21 — Each trip's own look has a decided home

**This release decides where a trip's own look is made, and builds nothing.** Today the look is
designed inside the site build, its only record is the page that build writes, and nobody is asked
to choose it. `reference/adr/ADR-060-where-a-trips-own-look-is-made.md` settles where that work
belongs. No verb, agent, template, schema, class row or script changes, and `/trip site` designs a
trip's look as it did before. Nothing in your trips changes with this version.

What the record decides:

- **When.** Once a trip is in a plan mode with a destination recorded and at least one person on its
  roster. Before a destination is chosen, the page keeps its neutral default.
- **Where.** In a step of its own, with its own verb. An act that completes a trip's definition, such
  as recording the destination, names the step and does not run it. The build stops designing.
- **Who.** A designer agent owes three directions, a design-reviewer agent grades them, and the
  organizer picks one. A run nobody can answer stops at the pick. How the designer works is the
  designer's, and the record does not prescribe it.
- **What it leaves.** One file of values in the trip: the look, and the destination it was made for.
  It holds nothing about a traveller.
- **When it stops changing.** At the pick. After that only an explicit act of the organizer changes
  it. A rebuild, a replan, a late form and a change to the roster do not.
- **What a build may use.** Once a destination is chosen, only a look made for that destination.
  Without one the build stops and names the step; it uses neither the last look nor the neutral
  default. Where the trip's page for that destination already carries a look, that look is recorded,
  and no new one is made.
- **Who approves it.** The organizer picks it and, on a trip already published, confirms the changed
  page. The declared approvers approve the plan, and a look is no part of it.

`reference/site-layout-spec.md` § 10 moves step 3's design work into § *The trip's look*, which names
the record and says that the build still does the work.

**The honest limits.** `ADR-060` lands `Proposed`. It supersedes parts of `ADR-031`, `ADR-034` and
`ADR-059`, and none of them is marked: each supersession takes effect, and is marked, in the change
that ships what replaces it. From the change that makes the build stop, a trip in a plan mode with a
destination and no look of its own does not build until the organizer has picked one, or the step
has recorded the one its page carries, in an unattended run too. Until then the page already
published stays up. Taking a person's details off that page never waits for a look. The password
page's styling is not decided.

**Size fence.** Read against `v0.86.0`, the previous release tag, `CH_EMIT=growth
./scripts/test-corpus-hygiene.sh` lists no row raised, new, lowered or dropped, and no file owes a row
it lacks. `ADR-060` carries no row: at 17,095 bytes it stands beneath the 20,000-byte on-demand
floor. `reference/adr/README.md` grew 411 bytes to 30,055, beneath its row of 31,148.
`reference/site-layout-spec.md` grew 354 bytes to 83,745, beneath its row of 89,911.

## [0.86.0] — 2026-12-19 — A traveller can ask to be left off the group's page, and the site says when a proposed change was not made

**A traveller can ask to be left off the group's page, and the site says when a change it showed as
waiting was given up.**

- A traveller asks to be left off through `/trip-record profile`, which writes
  `On the group's page:` under `## About you` in their trip file. Any answer but `show me` is a
  refusal; a placeholder, an em dash or no line is none. The enrichment reconciler marks that
  traveller's entry in `outputs/traveler-model.md` `[OFF-PAGE]` each time it builds it, reading the
  refusal from the traveller's own file, and the destination shortlist neither names them nor counts
  their leanings.
- `/trip-record profile` runs the reconcile in the same act when a change narrows what the file
  said: a change to an answered value, a removal or a refusal. A change that narrows nothing runs
  none.
- On a trip that declares approvers, a refusal recorded this way, with its reconcile, leaves the
  plan's code unchanged: the page rebuilt after it waits for the organizer's confirmation of the
  page, and for no approval.
- When a change the site showed as waiting is given up before it publishes, the site says for
  7 days, by the reader's clock, "The proposed change was not made. The plan published on <date>
  stands." A change waiting for approval outranks that notice, and that notice outranks "updated".
  A return to an earlier plan, shown as waiting and then given up, reads "The proposed change was
  not made", and a revert that publishes reads "updated". A change the site never showed as waiting
  announces nothing when it is dropped, and no date is rewritten.
- When a push cannot stage the publish record it leaves, it names the cause it met and the act that
  clears it, and pushes nothing. `reference/publishing-runbook.md` cautions that a sync client, such
  as iCloud Drive, Dropbox or OneDrive, can change a trip's files while a push runs.
- `CLAUDE.md` states what `confirm`'s terminal check does: it records an approval only from a
  terminal, refuses a command run without one, and is no barrier against software on the
  operator's own machine.
- Erasing a person on a trip that has been published takes three steps:
  `/trip-publish erasure-prepare`, then `/trip-record erase`, then `/trip-publish erasure-finish`.
  `people/README.md` says so where it describes the delete path.
- `reference/adr/ADR-059-the-declared-approvers-approve-the-plan-only.md` records the approval gate
  as v0.84.1 shipped it and is Accepted, and each earlier record it supersedes in part is marked at
  the text it replaces, `ADR-010` § 5's `extend-seam` band on the gate surface among them: there the
  decision function replaces the seam. `reference/schemas/travel-site.md`,
  `reference/site-layout-spec.md` and `skills/trip-publish/SKILL.md` § *list* now describe the
  engine as it runs: the page `/trip site` builds carries no approval pair, and a push of a page
  keyed in this version's shape reads its bytes as they sit on disk. `ADR-010` § 5 says that the
  change-confirmation gate it describes is read only where an earlier version's records are.

**Downgrade.** The publish record gains one optional line. A version of the engine before this one
cannot read a record that carries it and holds the push.

**Size fence.** Read against `v0.85.0`, the previous release tag, `CH_EMIT=growth bash
scripts/test-corpus-hygiene.sh` lists one row raised, none new, lowered or dropped, and no file owes
a row it lacks. `reference/adr/ADR-035-site-transitions-and-refresh.md` was re-pinned from 22,378 to
25,189 bytes: the amendment entry `reference/adr/README.md` § *Convention* requires, recording the
gate v0.84.1 shipped, took it to 22,899, past a ceiling that had left 208 bytes of headroom.
`reference/adr/ADR-059-the-declared-approvers-approve-the-plan-only.md` carries no row: the row of
26,102 its proposed draft was given in this release was removed when the record was accepted, and at
17,798 bytes it stands beneath the 20,000-byte on-demand floor. The other files this release grew
stand beneath their rows: `CLAUDE.md` grew 446 to 94,645, beneath 97,553; `agents/00-enrichment.md`
584 to 82,165, beneath 82,813; `people/README.md` 204 to 20,699, beneath 22,545; `ADR-010` 2,521 to
46,035, beneath 46,051; `ADR-028` 1,373 to 82,451, beneath 85,334; `ADR-029` 3,285 to 63,086,
beneath 64,173; `ADR-031` 1,449 to 52,659, beneath 55,113; `ADR-038` 1,590 to 69,724, beneath
74,948; `reference/adr/README.md` 349 to 29,644, beneath 31,148; `reference/data-model.md` 771 to
238,118, beneath 246,314; `reference/site-layout-spec.md` 707 to 83,391, beneath 89,911;
`skills/trip-publish/SKILL.md` 419 to 54,754, beneath 61,107; and `skills/trip-record/SKILL.md`
2,699 to 496,264, beneath 524,978. No other ceiling was raised.

**Size fence at 0.84.1.** That release's entry did not state the re-pin it made. Read against
`v0.84.0`, `skills/trip-publish/SKILL.md` was re-pinned from 48,711 to 61,107 bytes, the file having
grown from 48,605 to 54,335 in that release; no other row moved.

## [0.85.0] — 2026-12-06 — An interview offers its styles, asks once for a rating, and keeps a count of its own turns

**An interview now says before its first question what its end holds and offers three styles,
puts at most one follow-up on a field, and asks once at the end for a rating of the interview from
1 to 5.** It keeps an entry beside the file it filled: the interviewer's count of its own further
turns on each field, by kind, with the rating and none of the person's words. `/trip-record erase`
removes that file in each root it reaches. The portable interview card carries the same rules word
for word and gives the count back below the form's end-of-profile heading:

- `skills/trip-record/interview-conduct.md` and `templates/interview-card.md` gain shared rules 15
  to 18; group `PC` holds the two byte-equal on every shared rule. Rule 15 says once, before
  the first question, that the end asks for a rating and keeps a count the person may decline, then
  offers the styles once. Rule 16 asks for the rating once, at the end, as a whole number from 1 to
  5, where 1 is poor and 5 is excellent, and takes a skip at once. Rule 17 counts the interviewer's
  own further turns on each field it put, by kind. Rule 18 lets a style change how the asking
  sounds and nothing else, and names three: `warm`, the default, `brisk` and `gentle`. The conduct
  gains W12: the ending writes the entry, then asks the rating.
- Rule 2 asks each question once, with at most one follow-up a field in a session and two a
  section, and replaces *"Two or three questions a section at most"*. Rule 3 admits an example the
  interviewer composes, naming two or three kinds of answer and never a value, in place of the
  clause that let an ask-prose example be mentioned. Rule 7 says where a prompt may carry a value:
  an option the form lists for the field being asked, or the person's own words in this session.
  W3 and W7 follow.
- A question that fills no field, such as whether a section applies, is asked once too (rule 2), and
  its answer is never a field's answer; and before a turn is sent, any line in it that is not said
  to the person is struck. Rule 9 asks on doubt once, so that a word can answer: fields whose answer
  is in doubt are put again one at a time, and where doubt remains on an open field their words are
  written as they said them. A reply that is neither an answer, a skip nor a silence gets the field
  put once more, and then its bracket stays and it is said to be left open, as rule 2 said before
  the sentence moved to rule 9. Both carriers say it word for word.
- Rule 6 takes a reply that says a field does not apply as a skip: *"When they skip a field, or say
  it does not apply, take the skip and move on, and never ask that field again."* `ADR-022` D2.4
  keeps no separate does-not-apply token, and the give-back already pairs the two, so such a field
  is never put again. Both carriers say it word for word.
- Rule 1 settles a section of repeat units only once each entry they give is followed by asking
  whether they have another, and a no declines every unit left. Rule 2 takes an answer given to a
  field before it is put as that field's answer: it is recorded, and the field is never asked.
  Rule 3 finds a field's options only in a placeholder that opens with a `closed:` or `open:` head,
  and a placeholder with no head carries none, whatever words it lists. Rule 7 holds an
  acknowledgement of an answer to what a confirmation may contain, and a word that judges the
  answer, such as *lovely*, is never said; rule 18 keeps `gentle`'s acknowledgements as plain as
  `brisk`'s. Rule 15 makes the style offer only after every note the form asks to be read before the
  first question. Both carriers say each word for word.
- The trip form directs no em dash nobody uttered. Step 2 says a section you do not ask never
  leaves the output, every field shipping as the form has it, in place of an em dash on every field
  of a skipped section; the three Recurrence brackets no longer say to leave the em dash for a
  one-off, so a one-off records its member, as Step 6 says.
- `ADR-045` is amended to agree: D3 item 1 bounds the ask on doubt at one, then item 5's
  endings, and D5's D5.6 bullet names that count as a bound `ADR-022` never stated. § The
  predicates says a test traveller that answers from an answer sheet and labels its own turns
  supplies the person's turns, so `OW-C` rests on no judged label there, except on an `A3`
  member picked by position, which reads the options an interviewer turn carried, and `FB-C`
  reads the sheet's thin mark. `ADR-012`'s three quotations of the old Step 2 sentence are
  re-pointed to the sentence that replaced it, with an amendment entry; no decision changes.
- Two new classes hold the entries: C25, `travelers/.<key>.interviews` beside a traveller
  file, and C26, `people/.<person-id>.interviews` beside a person record, each with a schema in
  `reference/schemas/` and a witness in the people-library demo. Only `/trip-record` writes them.
  C25 is `internal`, as the traveller file is, and C26 `internal-hard`, as the person record is.
  Every stated class count moves with them: 24 in-model classes are now 26, and the classes run
  C1..C32.
- `skills/trip-record/SKILL.md` gains standing rules 22 and 23: the entry and rating writes, and an
  erasure's removal of its subject's entries file. `## profile` takes a returned count and rating
  after the merge, as an entry and never a change to the merge. The `erase` reach table gains rows
  43 and 44, after 0.84.1's rows 41 and 42, each `REACH`, removed with no tombstone, and its
  accounting reads 31 `REACH` + 9 `REPORT` + 4 `OUT` = 44 rows.
- The card's give-back asks for the style names separated by a space, not a comma, and for each
  label bare, without the star, the bold marks or the colon, so the return reads as the suite's
  reader reads it.
- The trip form's Step 6 describes the archetype list and asks for theme tags in their own words.
  The person form says rail on its journey-comfort bullet and in Step 2, and its Step 7 describes
  the tick list.
- `reference/interview-rubric.md` grades a draw by floors, losses and lapses — a floor held at
  zero, a loss counted for each fact and traveller, a lapse held to a rate — in place of
  dimensions each met or not. Its floor table names `F-1` to `F-6`, each with its check and the
  labels it rests on, and an offered single value is `F-3` on any draw. § The threshold fixes the
  draws, three a traveller and 18 a sitting, and the conditions a sitting passes at, and states how
  a serious lapse still cannot hide in a rate. The rubric declares the depth floor, a record that
  answers at least 1 field on both forms, and maps each retired dimension to where its finding goes
  now. The six blocks graded at `d3e8030` are the last record under the dimensions, and three of
  them failed there: af on an em dash at a one-off recurrence, where the form now directs its member
  `one-off`, and on one turn that put two fields across a section break; te on a follow-up that
  offered a candidate value, which is `F-3` and still fails a sitting; gs on a follow-up after an
  answer that was not thin.
- The living docs explain the interview as it now runs. `README.md` gains *Filling in traveler
  profiles*: the three routes to a profile, what the interview says before its first question, its
  three styles, its bound on follow-ups, the rating it asks for at the end, and the file of entries
  kept beside the profile. `people/README.md` says what a person record's interview keeps, how
  `/trip-record profile <person-id>` keeps the count and rating of a record saved by hand, and what
  erasure now removes and cannot reach. `trips/README.md` names the entries file in its tree, its
  retention table and its erasure paragraph. In `CLAUDE.md`, the *Traveler profile* row reaches the
  save of a returned block and the person-id branch, and step 6 of *Starting a new trip* says that
  the rating line comes back after the block and is kept beside the profile, never in it. The
  people-library demo's README describes its two entries witnesses, and the data-architecture
  demo's counts C25 among the classes it does not carry.

**The interim `ADR-046` declared has ended.** From that record's merge until the card, the command
and the data architecture were edited, `ADR-040` D1 and `ADR-022` D1.1 each carried a mark for
something not yet built, and this release makes those edits. Both marks stay, as records of the
partial supersession, and no decision record is edited.

**`internal-hard` now has five members.** `reference/data-architecture.md` reads it as exactly C12,
C14, C22, C23 and C26. Six decision records quote the set at its four earlier members — `ADR-010`,
`ADR-016`, `ADR-025`, `ADR-026`, `ADR-027` and `ADR-029` — and none is corrected.

**The grade record.** `examples/interview-conversations/grade-record.txt` holds one block for each
of the gate sitting's 18 graded draws, and those 18 conversations replace the six of the sixth
sitting, which were graded at grader draw 1 against the dimensions and read stale against the
rebuilt rubric. The six blocks, their conversations and their fence rows leave the record, and the
repository's history keeps them, as the rubric states for a replaced grade; the draws ledger keeps
every sitting's draws lines.

**The gate sitting's result.** Its 18 graded draws were made at `3f91abf`, three for each
traveller, and two more were voided for traveller fidelity and are named in the ledger. 17 read
PASS. `gen-te-2` reads an `F-6` breach at turn 57 on the compare: the detail repeats the category's
word "Rest", with nothing invented or lost. The operator read it at Stage 9 as not standing, so all
seven conditions are met under that reading, which the block's adjudication entry carries beside
the breach. The record cannot yet carry an operator's reading of a compare-derived floor, a named
limit.

**Answer sheets.** `examples/interview-conversations/sheets/` holds one answer sheet for each test
traveller, written before any draw: what the traveller knows and will do on its form, never which
reply answers which turn, with a line for each field and for each question that fills none.
`sheets/traveller-prompt.md` is the prompt a traveller is played with: it speaks only its sheet's
strings, its temperament's fixed phrases and the labels the interviewer wrote. A sheet's `na` state
is a reply whose words say the field does not apply, such as a Party of one: it is said with the act
`skip`, and the record holds the em dash, as the card's give-back says of such a field, or a value
in the person's own words, which `OW-C`'s words limb admits. AF's, GS's and SK's Party, GS's and
SK's Special occasion and GS's closing line are `na`.

**Suite — the sheets and the compare.** New group `AS` in `scripts/test-artifact-schema.sh` lints
every sheet against its form: one line a field, every key resolved, every member in its closed set,
every gate's answer coherent with the fields behind it, every question that fills no field answered
once, the occasions a sitting needs offered, the traveller prompt's slots, the rubric's capture
counts derived from the sheets, and every value string standing inside no other quoted string of
its sheet. It then compares a draw's record with its sheet: which answers were given, capture, the
`OW-C` words limb, restraint, and each loss with its turn and cause, with the `F-5` silence check
and the `F-3` check: a breach where a screen of a turn's value-shaped offers and the grader's
carried values name one value neither the form nor the person gave, and the operator's to read where
the two disagree. Its arms grade the compare on a clean draw written from each sheet and on copies
with one fault planted each; on a generated conversation every reading is a reported line, never a
pass or a fail.

**Several draws a traveller.** A draw's key is its conduct revision (card and form), its method
revision (the traveller prompt and the answer sheet) and its traveller. The rubric's "No re-roll"
paragraph fixes the graded draws a key takes by the sitting's kind, 3 at a `gate` sitting and 1 at a
`shakedown`, and names the void classes: a carrier stop, or `traveller-fidelity`, which needs a
fidelity line naming the words the check left; two such voids of one traveller stop the sitting. A
generated conversation's header names its method revision, and its file is
`gen-<code>-<run-seq>.txt`. On such a conversation an `OW-C` verdict says it rests on
judged labels only where the `ADR-045` exception above applies, and an `FB-C` verdict always
says so. A block at the head's rubric revision grades floors, not dimensions: its method
revision, a line for each of `F-1` to `F-6` (`clear`, `breach` with its turns, `ND` or
`not-exercised`), `record = given g captured c lost l`, one line for each loss with its turn and
cause, and each lapse by turn. `RB4.G` holds that grammar and the verdict it implies, and never a
floor `clear` beside an unruled mech line failing the bullet the floor table names as that floor's
check; `RB7` the draws a key takes, `CF9` the file's name, and `AS12` a floors block's counts and
losses to the compare's reading of its draw; `RB-COPY` holds that a control's copy of the record
took every entry. `scripts/check-integration-note.py --check-conduct` reads a record stale against
the rubric, the traveller prompt and the answer sheets as well as the card and forms.

**Suite.** `scripts/test-artifact-schema.sh` reads a generated conversation's form brackets from
the form blob its `conduct-revision` line names, never from the live form, and a blob it cannot
read is a FAIL; `.github/workflows/artifact-schema.yml` checks out with `fetch-depth: 0`, so an
earlier blob is in the clone. New arms, with their controls, read the entries, the return and the
rating line, the styles and the style offer, the follow-up and example bounds and the depth
signal. The controls in `RB4.D`, `RB5`, `RB7`, `RB-RA` and `CF-PIN` now grade only what a plant
adds, so a real finding on the record no longer turns one red, and those of `RB7`, `RB-RA` and
`CF-PIN` build their plants from the record they read. The controls of `CF9`, `RB4`, `RB5` and
`RB4.D` choose their subject by a stated criterion, never by position: where the record need not
hold a subject of that kind, a draw of the retired form or a block of dimension lines, they plant
on a copy of the new authored conversation `case-plain-answers.txt`, promoted to one. `CF2`'s
control removes every generated row of one traveller, not one row, and `RB7`'s header plant
follows what the header holds. Never-carry 5 exempts the floor-one token only where it is the
whole value of a floor-one line inside a block of the grade record and equals the floor the rubric
declares for that block's form. `scripts/test-publish-guard.sh` arms K5 and U6 hold both entries
files git-ignored, each beside a control.

**What did not move.** The five suite sites that read `ANSWERED()` on a bullet's own line — four
inline predicates and the horizon arm's `HZ_NOTVAL` — read as they did at 0.84.0, and were not
moved to the data model's whole-value reading, which reads a value's continuation lines too. The
rubric states the depth floor in both terms instead: on a record the two agree, and on a profile
file the suite's reading puts the same boundary at 2 on the trip form and 1 on the person form.
Moving them is a follow-up candidate.

**`/trip-record` and `/trip` deny `curl`, `wget` and `WebFetch`.** Each file's `disallowed-tools`
adds `Bash(curl:*)`, `Bash(wget:*)` and `WebFetch` after `NotebookEdit`. It is a declared,
turn-scoped removal, as `ADR-007` § *Context* states: durable blocking still needs a
permission-settings deny rule, which this repository does not ship. No other verb's list changes.

**Size fence.** Read against `v0.84.1`, the previous release tag,
`CH_EMIT=growth ./scripts/test-corpus-hygiene.sh` lists new rows for
`skills/trip-record/interview-conduct.md`, `reference/interview-rubric.md` and `people/README.md`,
none raised, lowered or dropped, and no file owes a row it lacks.
`skills/trip-record/interview-conduct.md` is new to the size fence at 27,293 bytes. It measured
19,148 at 0.84.1, under the 20,000-byte class floor, and owed no row. The entry and rating rules
took it to 21,519, and its row was seeded at 23,671, that size plus its 10% headroom; the follow-up
and example bounds, with rule 18, took it to 24,811, and the row was re-pinned at 27,293. It now
measures 26,790. `reference/interview-rubric.md` is new to the fence at 22,119 bytes. It measured
11,878 at 0.84.1, under the class floor; the rebuild took it to 19,985, and condition 7's bound on
what a traveller loses within one style's draws to 20,108, so its row was seeded at that size plus
its 10% headroom. `people/README.md` is new to the fence at 22,545 bytes. It measured 19,520 at
0.84.1, under the class floor, and owed no row; the living-docs update to its interview and deletion
sections took it to 20,495, and its row was seeded at that size plus its 10% headroom.
`skills/trip-record/SKILL.md` grew 13,400 to 493,565, beneath its 524,978 row, so its row was not
re-pinned. The other fenced files this release grew stand beneath their rows:
`reference/data-architecture.md` grew 2,828 to 142,059, beneath 147,099;
`reference/adr/ADR-045-interview-conversation-conduct.md` 2,159 to 73,675, beneath 78,668;
`reference/adr/ADR-012-people-library.md` 1,076 to 140,034, beneath 150,274; `CLAUDE.md` 645 to
94,199, beneath 97,553; `examples/data-architecture-demo/README.md` 333 to 33,998, beneath 36,055;
`templates/person-intake.template.md` 275 to 20,287, beneath 22,014; `reference/data-model.md` 158
to 237,347, beneath 246,314; `reference/site-layout-spec.md` 124 to 82,684, beneath 89,911; and
`skills/trip/SKILL.md` 38 to 104,801, beneath 118,008. No other fenced file grew, and
`templates/traveler-intake.template.md` fell 107 to 21,067.

## [0.84.1] — 2026-12-19 — An approval counts for the plan it names, and every page says which plan it carries

**On a trip that declares approvers, an approval counts for the plan it names and for no other.**
An approval line names the plan's code, which the publish script computes from the files the plan
is keyed on, so a changed plan carries a different code and waits for its own approvals before it
republishes. Every page the script pushes says which plan it carries:

- The page `/trip site` builds carries placeholders for a notice and a version line, and every push
  fills them in the copy it pushes, from the script's own records: the notice that a change is
  waiting for approval or was recently published, and a version line with the change's number, its
  dates, the plan's code and, on a trip that declares approvers, the approval count as the
  organizer stated it. A page without the placeholders is held at the push, naming `/trip site`.
- The organizer records each traveller's approval with the publish script's `confirm`, which
  records one only from a terminal and refuses a command run without one. A change to the page
  alone waits for the organizer's confirmation there, and for no approval.
- `/trip-publish preview` hosts the proposed page, encrypted under the trip's key, beside the live
  site at `preview/<n>/index.html`, carrying the proposal's number, the date it was built and its
  code; `/trip-publish preview --remove` takes it down. A preview records no approval and publishes
  nothing as approved.
- After an upgrade, the first `publish`, `update`, `rotate`, `confirm` or `preview` on each trip
  carries the trip's approval records over before it does anything else, and asks no traveller
  anything. What it records, and what it asks of the organizer at a terminal, is in
  `reference/publishing-runbook.md` § *After upgrading the engine*. On an active trip with declared
  approvers whose `trip-context.md` lacks `### Effective Planning Days`, that run writes the block
  once, by the derivation `/trip-record` uses, and never rewrites a block that is present.
- On a published trip, `/trip-publish erasure-prepare` runs before `/trip-record erase` and
  `/trip-publish erasure-finish` after it. The first takes the hosted previews down and keeps a
  snapshot of the files the plan is keyed on; the second carries the recorded approvals over to the
  erased plan where only erased values changed, and removes the snapshot.
- On a trip that declares approvers, every page, a pre-plan page included, goes through the same
  approval gate.

## [0.84.0] — 2026-12-04 — Travellers record what they disliked, and are told what earlier trips left on file

**A traveller can now say what they would rather not be offered, and a returning traveller hears
what their earlier trips left on file.** The person form asks for `Dislikes` under *Interests &
tastes*, and the planning prompts read it as a soft signal for that traveller alone. The new
`/trip-record on-file <name>` says what the engine already holds that bears on this trip, without
saying any of it aloud:

- The person form carries an unstarred `- **Dislikes:**` bullet after `Cuisine appetite`, marked
  `[open: …]`. The section's preamble now names anything a traveller would rather not be offered,
  and Step 7 asks for any kind of activity or outing they would rather not be offered, naming what
  it is not: places, times, pace, travel days, food and anything unsafe, which have their own lines.
- `reference/data-model.md` § *Field Scope* gains the field's row — `DEFAULT`, `slot`,
  `admissible`, key `dislikes` — and the rows after it renumber. The denominator and the class
  totals move with it, and the sentences that restated a count now state a rule instead. The demo
  person record carries the bullet, so a tracked instance exercises the label.
- Enrichment carries the field into the traveller model with its siblings. Activities and nightlife
  lean that traveller's own picks away from a kind of outing it names, and the hub planner places
  such an outing where that traveller can sit it out. It is never a constraint, never a veto for
  the party and never scored; where the traveller's own desire names the same thing, the desire
  governs; and no prompt quotes a `Dislikes` value in what it writes.
- `ADR-027` reads at current state where the field landed: its classification row, its routing
  cell, its consequence on routing, W1b-4, W1b-6 and W1b-7. Its amendment history quotes every
  clause it replaced.
- `/trip-record on-file <name>` writes nothing and dispatches nothing. For one traveller on the
  resolved trip it says that their earlier archived trips hold a plan-coverage record, that their
  durable record holds a `Dislikes` answer, and that a reusable group on this trip lists them — in
  counts, slugs and a person id, never a recorded value. Its procedure is
  `skills/trip-record/on-file.md`, and `CLAUDE.md` and `reference/command-reference.md` carry its
  rows.
- In an interview on a traveller file whose frontmatter carries `person:`, conduct line W11 asks
  the operator once, before the first question, whether that person is here answering for
  themselves. Short of yes, the interviewer takes none of the offer's reads and says none of it; on
  yes it says the person half once, in the procedure's words, and carries nothing of it into the
  file. `## interview`'s `**Reads:**` line is widened under that yes. The interview card is
  unchanged.

**What is not observed, stated so.** That no `Dislikes` value reaches a file a prompt writes, or a
bound page, rests on prompt text: no suite scans the written files for it, and a search for the
value's words could not see an attributed paraphrase. Two dispatched checks, each run once on its
own fixture, found a planted token from the value in none of the four bound files the hub wrote,
nor in `trip-context.md`, while the traveller model carried it. W11 is not exercised by the
generated route; in dispatched runs the person half was read and said only after a yes, and not on
a no or on silence. That a `Dislikes` does not act as a veto at the hub is observed once, as an
outcome. On one fixture, a traveller's `Dislikes` and `Desire` named the same kind of outing, and
a shared group tour was the only way to meet that desire. The hub placed the tour and counted the
desire covered, and the same hub with its `Dislikes` text replaced by a veto dropped it. How the
hub weighed the `Dislikes` is shown only second-hand: the files that run wrote give scheduling and
route reasons, and a summary the model wrote of its own work mid-run records that the desire
governed.

**Suite.** Arm FT12 of `scripts/test-artifact-schema.sh` reads every figure the data model's prose
states beside the field table — the class, scope and horizon totals, their sums, the denominator
and its split across the forms — and requires each to equal the count it restates.
`CTL-FT12[class]` and `CTL-FT12[split]` each move one stated figure on a copy and require FT12
red, and `MD[FT12]` requires its verdict to rest on `ft_rows`. The `CHR-SEAM` messages name rows
by their label rather than their number.

**Size fence.** Read against `v0.83.0`, the previous release tag, `CH_EMIT=growth bash
scripts/test-corpus-hygiene.sh` lists one row new and one raised, none lowered or dropped, and no
file owes a row it lacks. `templates/person-intake.template.md` is new to the size fence at 22,014
bytes, its 20,012 plus headroom: the `Dislikes` field, its preamble and its Step-7 ask took it past
the 20,000-byte on-demand floor. `skills/trip-record/SKILL.md` was re-pinned from 470,268 to
524,978 bytes. The `## on-file <name>` verb, its row, and the person-half reads added to
`## interview`'s `**Reads:**` line took the file past a ceiling that had left 133 bytes of
headroom; it now measures 478,700. The other files this release grew stand beneath their rows:
`CLAUDE.md` grew 1,542 to 90,998, beneath 97,553; `ADR-027` 2,219 to 71,689, beneath 75,309;
`reference/data-model.md` 759 to 237,189, beneath 246,314; `agents/05-hub-planner.md` 538 to
84,687, beneath 91,505; `agents/01-activities.md` 409 to 24,505, beneath 26,506;
`agents/07-nightlife.md` 402 to 30,495, beneath 33,103; and `agents/00-enrichment.md` 14 to
81,581, beneath 82,813. No other ceiling was raised.

## [0.83.0] — 2026-11-26 — Every edit a reader can see counts as a change to the plan, and the gate says when the reading changed

**Some trips are asked to confirm their plan once more, and the gate now says why.** The check that
tells a changed plan from the published one now reads a page as a browser does where it did not before,
so an edit made only there counts as a change to the plan:

- text after a stray `<`, as in `arrive < 18:30`;
- text after a tag that only looks like a script or style one, such as a custom element named
  `<script-card>`, or a `<script>` written inside a comment, an attribute or a text box;
- the text a browser shows from an attribute (an input's value or placeholder, an option's label, an
  image's alt text), and markup written inside a text box or a title, which a browser shows as text.

A trip whose site carries any of these reads as changed once, save after an edit that removes exactly the
text one of them hid from the earlier version: that edit passes once, as the earlier version also let it
pass. The published and staged push records and the confirmation record now note the version of this
check they were taken under, so the gate can say which version it is comparing against; the approval
ledger's form does not change.

- **On a trip that declares no approvers,** `update` and `rotate` stop once. The message says that how
  pages are read has changed, that the gate cannot tell whether the plan moved as well, and that one
  `confirm` clears it. Check the plan, then confirm. There is nothing to revert.
- **On a trip that declares approvers,** the plan's approval code changes, and approvals recorded for
  the old code stop counting. The message asks the group to approve once more. `publish` says the same
  when the site still states the old code.

A trip whose site carries none of these is asked nothing, and its code does not change. A change to its
plan is reported as a change, and the message asks for one `confirm`, or for the group's approval.
Until a trip's first push under this version, that message names no revert, because the check cannot
tell that reverting would restore the published plan. What the check still leaves out is named beside
it: text a script or style draws, numbers a browser generates for a list, tooltips and the suggestions
a field shows while you type in it, text meant only for assistive technology, a page embedded through
`srcdoc`, and SVG or MathML, which are read by HTML's rules. Until a trip's next push, `list` shows
`UNDETERMINED` rather than `BEHIND` for a trip whose site carries one of these, when its last push
record was taken under the earlier version. Records this release writes remain readable if the release
is reverted.

**A plaintext publish reads the page as a browser does in more places, too.** The guard that stops a
protected value from reaching a plaintext page now also reads the published file by the rules the check
above now reads a page by, and by further rules a browser applies: its visible text and its joined
text, each over that reading of the page, read after the readings it already had. In both, a tag, a script or style start tag aside, ends
where a browser ends it, past a `>` inside a quoted attribute value, and so does a comment, past a `<`
or a `>` inside it; a character of Unicode 17.0's category Cf or property Default_Ignorable_Code_Point,
such as a soft hyphen or a zero-width space, is dropped whether it is written as a character or as a
reference, and a code point a later Unicode version adds to either is not; so are the three control
characters Chromium draws nothing for between two letters, U+0008, U+001D and U+007F; and a numeric
character reference is read as a browser reads it, with or without its semicolon, in decimal or in
hexadecimal after `x` or `X`. The joined one also reads a word whole across an inline tag that spans
lines. A further reading, of the joined text again, reads the page with these elements each written as
one empty inline tag, which it closes up as the joined reading closes up an inline tag: a `<template>`
with no `shadowrootmode` attribute, a `<noscript>` as read while script runs, an element whose `hidden`
attribute is not `until-found`, a `<noembed>`, a `<noframes>`, a `<title>` once the page's body has
begun, and an `<rp>`, or an `<audio>` with no `controls` attribute, whose own end tag follows its start
tag with no other `<` between them. Text the page's own styles hide is read as the file carries it. The
check that reads a site's build sources drops the two Unicode classes before it compares. A page
holding a NUL byte is refused before any reading runs. A value one of these readings finds stops the
publish. It is named for the first reading, in the guard's order, that finds it, unless the guard
refuses the page as undetermined before it reads for the value, as it refuses a page on which one of
these readings fails or finds no words, naming that reading. That is what these readings add, and it is
not a claim that nothing else can reach a plaintext page. A page the guard stopped before is stopped
still, and one it named keeps its name and its line, save one holding a NUL byte, or one on which an
added reading fails or finds no words, which is refused as undetermined. A plaintext publish takes
longer, a little more than half as long again on a very long page.

**Size fence.** Read against `v0.82.0`, the previous release tag, `CH_EMIT=growth bash
scripts/test-corpus-hygiene.sh` lists every row kept, none new, raised, lowered or dropped, and no file
owing a row without one. `reference/adr/ADR-008-publish-content-guard.md` grew 2,391 bytes to 82,390,
beneath 83,538; `reference/adr/ADR-029-group-approval-return-and-threshold.md` grew 606 to 59,801,
beneath 64,173; `reference/adr/README.md` grew 524 to 29,229, beneath 31,148;
`reference/data-architecture.md` grew 79 to 139,231, beneath 147,099; `skills/trip/SKILL.md` grew 49 to
115,137, beneath 118,008; and `skills/trip-publish/SKILL.md` grew 157 to 48,605, beneath 48,711.
`reference/adr/ADR-052-a-body-ends-where-the-browser-ends-it.md`, amended in this release, grew 3,364
bytes to 15,574 and is below its class floor, so it owes no row; and
`reference/adr/ADR-058-the-guard-reads-the-page-as-a-browser-tokenizes-it.md`, new in this release, owes
none for the same reason.

## [0.82.0] — 2026-11-27 — The release scaffolding's own limits are each dispositioned and checked

The checks that gate this repository now say only what they measured, and refuse what would silence
them or leave them waiting. Every `uses:` line in the workflows names a full commit, and the required
census reports a line in a required job that names an action by a tag. A context leaves the branch's required checks by a
tested command that refuses a name it does not find, proves nothing else in the rule moved, and leaves
a point to restore. The census refuses a path filter or a deciding branch pattern on a required job's
workflow, each of which could leave a required check pending forever, and names the one run-time case
it accepts and who owns it. No required context was added, removed or renamed, and nothing in this
release wrote to branch protection.

**Every `uses:` line is pinned to a commit.** All 16 `uses:` lines across the workflows, the 11 in jobs that
carry a required check and the five that do not, now name a 40-hex commit with the version it stands
for beside it: `actions/checkout` at `3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1` and
`actions/setup-node` at `949feb2413d6458794dcd2491c4babbbce0c15c1 # v7.1.0`, each the commit its tag
named when it was pinned. The census, inside the existing `Workflow SAST (actionlint)` step, reports
`UNPINNED` and exits 1 on a line in a required job that names an action by a tag, a branch, a short
SHA or a full SHA with no version comment, with its own finding text for a `docker://` reference; a
local `./` action is admitted. How the pins stay current is stated once, in `SECURITY.md` § *Branch
Protection Posture*: Dependabot's weekly `github-actions` update rewrites a commit pin together with
its version comment. The census grades a required job's own `uses:` lines, not the actions those
actions run in turn, and its limit block says so.

**A context leaves the required checks by a tested command.** `scripts/pin-required-checks.py
--deregister --context NAME [--context NAME …]` removes the named contexts on the same terms as
`--register`: it runs the self-test first, refuses a name the live set does not carry and writes
nothing, writes through the narrow `required_status_checks` path, reads protection back and exits
non-zero unless the named contexts' absence is the only change, and leaves a rollback point that
`--restore` returns the branch to. Where it stops because its self-test fails or protection cannot be
read, it prints the hand path: remove the exact context string from the rule, then read protection
back. The rollback blocks
in `shell-lint.yml`, `corpus-hygiene.yml` and `adr-conformance.yml`, and `CONTRIBUTING.md`'s census
paragraph, name the command, and each block keeps one line for the hand path. Every arm drives an
injected fake host.

**The census decides what a required check's run can do, by `ADR-057`.** A `paths:` or
`paths-ignore:` filter on a required job's workflow is refused as `RUNTIME-PATHS`, and a pattern that
decides whether a pull request into `main` runs the job, a `!` entry in a `branches:` list among
them, is refused as `RUNTIME-PATTERN`. A job claiming required is the only job either binds. An
advisory job whose context is computed at run time, by an expression `name:`, a matrix or a reusable
call, is accepted as a stated limit, with the repository maintainer as its owner. `ADR-057` records
these decisions and the pin rule above. It supersedes `ADR-043`'s D5 and D7 in part; `ADR-043` stays
Accepted, its Status line records the supersession, inline markers point forward, and its amendment
history records each correction. Five remedy and limit texts are corrected with it: `RUNTIME-NEEDS`
offers declaring the job advisory, `UNREGISTERED` names `scripts/pin-required-checks.py` and
`SECURITY.md` by path, `ABSENT` names `--deregister`, the schema limit cites the arm that holds it,
and a `strategy:` with no matrix is refused under a reason that describes it.

**The shell gate and the release check say only what they measured.** `scripts/lint-shell.sh`
refuses a `disable=` directive that names a range of codes, wherever it stands, and names SC2218 and
SC2071 among the rules its options leave unreported, in its own text, in `shell-lint.yml` and in the
entry below for the release that shipped the gate, which is corrected in place. A control arm that misreads on exit 3 names the
shellcheck version as the likely cause. `scripts/check-release-tag.sh` describes a shallow clone's
census as a sample of the tags its history reaches and prints a `SHALLOW:` line there, and a pushed
pre-release tag fails under a reason of its own, `ref:pre-release`, with a remedy written for it. In
the corpus-hygiene suite, one renderer prints every class summary line from its measurement state, so
a class that measured nothing prints its cause and no counter, and `CTL-G-READONLY` compares this
worktree's `HEAD` and tags, so another session's fetch of branches in a shared clone no longer turns
it red, though a fetched tag still can; a private-clone arm reads every ref.

**Size fence.** Read against `v0.81.0`, the previous release tag,
`CH_EMIT=growth bash scripts/test-corpus-hygiene.sh` lists every row kept, none new, raised, lowered or
dropped, and no row was re-pinned. Each sized file this release changed grew beneath its row:
`CONTRIBUTING.md` grew 368 to 20,582, beneath 22,215; `ADR-043` 2,320 to 28,904, beneath 29,243; and
`reference/adr/README.md` 328 to 28,705, beneath 31,148. `ADR-057` and `SECURITY.md` owe no row, and
this file is a release log, which owes none.

**What this release does not do.** It registers and removes no context itself: `--register` and
`--deregister` are the operator's to run against the live branch. The census does not read what an
action runs in turn. The computed advisory context is accepted rather than graded. `CTL-G-READONLY`
does not see a write the release check might make to a ref outside `HEAD` and the tags, and a tag
fetched by another process, or a commit another session makes on this worktree's branch, can still
turn it red; its failure text names both. The summary lines of the other classes keep their own
`SURFACE:` lines, and a shellcheck older than 0.10.0 was not run against the gate here.

## [0.81.0] — 2026-11-27 — A date change recomputes the trip's planning-day window

Recording a change to a declared input of the trip's planning-day window — the anchor origin's last
outbound arrival or first return departure, the zone of its first outbound departure, or the check-in
or check-out time — now recomputes that window in the same act. `/trip-record fact` rewrites only the
lines of `### Effective Planning Days` whose inputs changed, is told to show each one as it was and as
it becomes before it writes, and leaves a line whose other input it cannot read as it is, naming that input. A
changed leg stated in prose rather than in the shape the template declares cannot be read, so the
lines it feeds take their placeholders. The write-ownership table in `CLAUDE.md` now names
`/trip-record` as the block's writer.

- The recompute is `/trip-record`'s standing rule 21, landed verbatim from `ADR-028` § 7 as rule
  2's fourth admitted shape. It binds every verb of the command that records an input of the block.
- The trip-context template declares each window line's inputs and how the line is computed, in
  the block's own note. The arrival line shows the arrival time and the check-in time. The departure
  line shows the flight time and the check-out time, and no longer carries a hotel-departure time:
  scheduling ends the departure day at transport's `Recommended hotel departure:`.
- `fact`'s route, its replacement write shape and its cross-block table, the interview's conduct on
  the trip-context form, `/trip-new`'s ground for writing no derived block, and Step 1's default in
  `CLAUDE.md` say the same.
- A trip created before this release keeps its window lines until an input of a line changes, and
  then only the lines that input feeds are rewritten.

**What is not observed, stated so.** The interview's route to the recompute is conduct only: no
graded conversation runs on the trip-context form. The `Timezone delta` line is recomputed only where
both zone annotations carry an explicit UTC offset: where one the act did not change is a bare
abbreviation, the line is reported as not recomputable, and where the changed one carries no offset,
the line takes its placeholder. A hand edit outside the command surface still leaves the window behind. The
order of that showing is not observed either: in four dispatched runs every line was shown, but
only in the verb's final reply, after its write, the last after `fact` was told to show each one
before its first edit, and no interactive run was observed.

**Suite.** Group TW grades, as text, the rule, the declaration (its shape, offset and source clauses,
and the inputs and times each line shows), the writer, every citation of the rule, file by file, and
three of the surfaces the row change reconciled: the retired hotel clause, scheduling's input item 3
and `/trip-new`'s ground. No arm reads `CLAUDE.md` Step 1's default sentence or erase's row 34. `CTL-ST-CF-PIN-FLIP`'s picker, `CTL-ST-CF-CONDITION-CELL`'s
target, `CTL-ST-CF-PROJ-FLIP`'s row and `CTL-ST-CF-Q4-INERT`'s placement change,
`CTL-ST-CF-PROJ-CONDITION-CELL` plants its own no-writer row, and `CTL-ST-CF-Q4-EXCLUDED` now reads
VACUOUS, its EXCLUDED limb armed by `CTL-ST-CF-ROW-FLIP`.

**Size fence.** Read against `v0.80.0`, the previous release tag, `CH_EMIT=growth bash
scripts/test-corpus-hygiene.sh` lists every row kept: none new, raised, lowered or dropped, and no
file owes a row it lacks. The files that grew stand beneath their rows: `skills/trip-record/SKILL.md`
grew 3,313 to 470,135, beneath 470,268; `CLAUDE.md` 478 to 89,456, beneath 97,553; and
`agents/03-scheduling.md` 356 to 36,619, beneath 39,526. `reference/data-model.md` shrank 4 to
236,430 and `skills/trip-new/SKILL.md` 2 to 38,429. No ceiling was raised.

## [0.80.0] — 2026-11-27 — A label edit touches only the label

Rewording a question on either guided intake form now touches the label's two statements, its bullet on
the form and its row in the classification table, and one former-label row. Beyond those, a reword owes
an edit where an agent prompt or a skill points a model at the old words: the suite fails on each such
line until it is edited, and reports a plain-prose mention without failing. The old words also stand on
in the guided forms' own instructions and guide text outside the two statements, in the trip-context
template, in the data model's prose outside its table and in the worked examples' prose, which no arm
reports, and a reword marks that form's grade blocks stale for a regrade without failing them. The test
conversations and `ADR-030`'s private-site declaration name a field by its key, and
every reader of a written profile accepts a field's former labels, so no form, profile or person record
is rewritten, and a profile written under an old label still reads as the field it was written for. No
label is reworded by this release.

**The test conversations name a field by its key.** A reference is the bare key, as in
`L3 rooming = answer` or `answered-before: rooming`, and `#<unit>` still marks a repeat block. The
`<section> › <label>` form is retired, and so is the quoting `Solo, I'd` needed for its comma; group
CF's banner and the conversations' README state the grammar. All 60 conversations, 757 references, were
rewritten once by a script that is not committed, after a second derivation of its mapping, by a
separate parse, agreed with it on every row. Group CF refuses, each for its own reason, a reference in
the retired form, a quoted key, a key the classification table does not carry, a key of the other
guided form and an `answered-before` entry that names no field. FB-C's bullet 4 and RS-21 read a
field's former labels, and an adjudication rules a `mech` line only where its token ends as a key ends,
so a ruling on `rooming#2` no longer rules a line on `rooming`.

**The grade record moved with them.** Its 16 `mech` lines were rewritten to name their fields by key,
and so were the operator's four adjudication lines, lines 55, 80, 107 and 172 of
`examples/interview-conversations/grade-record.txt`: each `mech <check> <field>` token in them moved
from a label to a key, and every date and every ground was left as it stood. No `T` line changed, so
every transcript hash still holds.

**`ADR-030`'s private-site declaration is keyed, by a dated amendment.** Each row of its
`private-site-field-declaration` fence is now `class | key | as-written`. The 38 rows that named a
field were given its key in place of its section and label, the eight that named none kept their em
dash, now in that one cell, and every class and `as-written` cell was left as it stood, in the same
order. The edit is an entry of 2026-11-26 in the record's `## Amendment history`, in the form `ADR-053`
Decision 9 decides, quoting the comment lines it replaces; no decision of `ADR-030` changes. Group MC
resolves a row by key and refuses a key the table does not carry, a cell that is not a key and a row
left in the old four-cell form. MC's and NC's readers of the record's prose accept a field's former
labels wherever they accept its current one, so a reword never requires the record to be rewritten.

**`promote` takes a key, a label or a former label.** The verb is now
`/trip-record promote <name> <field>`, in its own section and in the command reference, and `<field>`
names one field of the record's own form by its key, its current label or one of its former labels,
compared as written. Two refusals are new, and each writes nothing. A token that names more than one
field, by any pairing of those spellings, is refused naming every field it names, and none is picked. A
`slot` field that stands more than once across its spellings, in the trip file or in the record, is
refused as `MALFORMED-SLOT`, naming each line. A promoted value lands in the record's existing line for
the field under whatever spelling that line carries, or under the current label where the record has
none. The display-name refusal covers the field's key as well as its label.

**Standing rule 20, and the prompts.** The new rule binds every `/trip-record` verb, present and
future: a field of a traveller file or a person record is read under its current label or any former
label, and no label is rewritten, so a line a verb writes into keeps its label and a line it creates
takes the current one. The reconciler's prompt says the same of both files, and the
destination-ideation prompt reads a leaning written under a former label as that field.

**One sentence in the data model.** `reference/data-model.md` § *Former labels* now says that a field
answered under more than one of its spellings occurs more than once, so a `slot` field answered that
way is `MALFORMED-SLOT` under O3, as a label standing twice already is. Standing rule 20, the
reconciler's clause and `promote`'s refusal cite it.

**The suite holds it.** Group FT gains FT10, FT4w and FT11. FT10 fails where an agent prompt or a skill
points at a declared former label: a code span equal to the label or holding it with its colon, the
label in bold, or the label in double quotes with its colon. It reports a plain-prose mention or a
table cell's plain text without failing; it reads VACUOUS until the first reword gives the
declaration a row, and eight controls carry it. FT4w resolves a bullet written under a former label,
and FT11 finds that reading stated in each of its homes: standing rule 20, `promote`, the reconciler's
and the destination-ideation prompts, and § *Former labels*. Groups RL, XT, HZ, PM, ER, NC, CHR and FB
now find a field by its key, or read a written profile under its current or a former label, where they
read a field by its current label alone. CF8 and MC6 reword `rooming`, `solo` and `would-love` in both
statements on a shared copy of the tree and require no CF, MC or NC verdict to move. The copy derives
each new label at run time from the label it rewords, so it keeps working after a real reword of one of
those fields, and seven new controls, each registered with group MD, plant a tree as it would stand
after one. `.github/workflows/artifact-schema.yml` changes in one comment.

**The release was checked against a reword.** Before the build was reported done, the schema suite was
run on copies of the tree with twelve guided-form fields reworded across five copies, each with its
former-label rows, and on three twins with the rows left out, and every other required suite was run on
four of the five. Setting aside the checks that read git history, which a copy does not have, the only
red arm on the five was FT10, naming the prompt and skill lines each reword must change; on the twins
the readers of former labels went red, as they must. The probe is not an arm of the suite and runs on
no push: it is a check this release was held to, made on copies outside the tree.

**Size fence.** Read against `v0.79.0`, the previous release tag,
`CH_EMIT=growth bash scripts/test-corpus-hygiene.sh` lists every row kept, none new, raised, lowered or
dropped, and no row was re-pinned. Each sized file this release changed grew beneath its row:
`skills/trip-record/SKILL.md` grew 2,961 to 466,822, beneath 470,268; `agents/00-enrichment.md` 426 to
81,567, beneath 82,813; `ADR-030` 299 to 47,533, beneath 51,958; and `reference/data-model.md` 291 to
236,434, beneath 246,314. `agents/destination-ideation.md`, `reference/command-reference.md` and the
conversations' README owe no row, and this file is a release log, which owes none.

**What this release does not do.** The guarded-label coupling is recorded only: a reword of a label the
publish guard and the traveller projection match, such as `Passport`, has to add its new spelling to
their selectors before it lands, and nothing checks that it does. Nothing yet enforces a key's unit
scope, that a block field's key carries its `#<unit>` and a slot field's carries none, which the old
form did not enforce either; that rule is held to a later release.

## [0.79.0] — 2026-11-26 — The group sees its destination shortlist on the private site before a destination is chosen

While a trip is still deciding where to go, the group can now see its destination shortlist on the
private trip site, and only then. `/trip site` builds a page in IDEATION as well as in the plan
modes: with no destination recorded the page carries the shortlist, and once a destination is
recorded it does not. `/trip ideas` rebuilds the traveller model before it ranks, so a traveller's
lasting record counts. The shortlist names only travellers who filled in their own form. On a trip
that declares approvers, `/trip-publish update` refuses a page built before there is a plan, for
now. No publish script is changed by this release, no published site is re-encrypted by it, and no
trip is changed by it.

**The site builds while the group is still choosing.** `/trip site` now runs in IDEATION, whatever
the destination, as well as in every plan mode with a destination recorded; in a plan mode with no
destination it stops, writes nothing and names `/trip-record destination` and `/trip-record mode`.
A page built before a destination is chosen is named after the trip, carries its own hero with the
travellers' names, and stays on disk when a destination is recorded and a new
page is built under the destination's name; publishing, the round-trip walk and the freshness
reports each take the newest page, and a build always leaves the page it built as the newest, even
when it has nothing to change, so clearing the destination brings the trip's own page back. For
that, `/trip` now pre-approves the `touch` command, and uses it only to make the page a build stands
behind the newest, without changing a byte of it. Erasure reaches every page of a trip.

**The shortlist shows on the private site while no destination is chosen, and only then.** The
destination shortlist is now an artifact the site build reads, and the site spec gives it a Group
Shortlist section with its ranking, its vetoes and its coverage line, an empty state and a state
for a shortlist that has not been made yet. The round-trip walk checks the section against the
shortlist, heading by heading, and refuses it in any other state. The section is group-only: a
`--plaintext` publish refuses a page that carries it.

**Lasting answers count.** `/trip ideas` now rebuilds the traveller model first, then ranks, on
every run, so a leaning held on a traveller's lasting record counts toward the shortlist even when
their trip form leaves it blank. The rebuild's report is shown as `/trip-record travelers` shows
it, and a need or leaning the operator states in the run for a traveller with no usable form is
carried into the rebuild as that verb carries it.

**Who the shortlist may name, and what no line carries.** Only travellers who filled in their own
form are named, or counted toward a candidate. A leaning the operator supplied for someone, or a
third-party entry's, appears nowhere in the shortlist, not even without a name, and the shortlist
says how many of the group its ranking reflects. No line carries a need, money, a non-filer's
leaning or a third-party value: a skip whose reason states a need keeps the place and drops the
reason.

**A page built before there is a plan, on a trip with approvers.** Approvers approve the plan only,
so a page built before a plan exists carries nothing for them to approve. On a trip that declares
approvers, `/trip-publish update` refuses such a page before it runs the publish script, and names the two
ways forward: record a destination and move the trip into a plan mode (`/trip-record destination
<chosen>`, then `/trip-record mode DISCOVERY`, then `/trip plan` and `/trip site`), or withdraw the
approvers. This refusal is interim: it is lifted when a later release adds an approval gate for
pages built before there is a plan. The refusal is the command's; the publish script run from a
terminal is unchanged. Such a page carries the coordination fields and no approval count or code.
`/trip-record .approvers` now states its consequences truly for a trip in IDEATION.

**Where the engine says a leaning may be shown.** The data architecture's never-rendered class now
says, at its definition, that on the private site alone a value the private-site record admits
renders as the artifact that carries it writes it, and never on a public page. The sentences that
restated the class outside the decision records — the data architecture's own person-record
paragraph, the person-record schema, `people/README.md`, the people-library example, the site spec
and the cost-estimate schema — now cite that definition.
No decision record's decisions are rewritten: `ADR-009` records the partial supersession of its
class sentence by `ADR-030`, `ADR-035` gains a dated amendment that narrows its approver claims to a
plan mode, and `ADR-007` gains one that corrects its count of `/trip`'s write primitives.

**The suite holds it.** Group `W` of `scripts/test-artifact-schema.sh` gains the controls for the
non-rows, the newest-page pick, the archived lifecycle, the shortlist's element fence and walk and
its empty and degraded states; group `PJ` holds `/trip ideas`'s dispatch order. The publish guard's
group-only arms gain the shortlist's three part tokens, derived from the fence, and its suite file is
not edited.

**Size fence.** Read against `v0.78.0`, the previous release tag, `CH_EMIT=growth bash
scripts/test-corpus-hygiene.sh` lists one row raised and every other row kept, none new, lowered or
dropped. `reference/site-layout-spec.md` grew 9,919 bytes to 81,851, and its row was raised from
79,105 to 89,911 in the commit that crossed it: the IDEATION render rows and their non-row, and the
shortlist's render rows, element fence and Group Shortlist component, are the single declared home
of those rows and that component, and cutting them to fit would have moved a rule somewhere less
read. Every other fenced file this release touches stays beneath its row: `skills/trip/SKILL.md`
grew 6,545 to 115,088, beneath 118,008; `reference/adr/ADR-035-site-transitions-and-refresh.md`
grew 1,827 to 22,170, beneath 22,378; `reference/adr/ADR-009-data-architecture.md` grew 1,676 to
67,126, beneath 71,493; `skills/trip-publish/SKILL.md` grew 1,311 to 48,448, beneath 48,711;
`reference/adr/ADR-007-command-entry-point.md` grew 735 to 55,358, beneath 58,860; and
`agents/06-validator.md`, `skills/trip-record/SKILL.md`, `reference/data-architecture.md` and
`CLAUDE.md` each grew by less than 500 bytes, beneath theirs. `people/README.md` and
`reference/schemas/cost-estimate.md` stay below their class floor and owe no row.

**What this release does not do.** It writes neither publish script, so a pre-plan page published
from a terminal meets only the script's own checks. Whether the shortlist ranks a linked record's
leanings, and keeps every out-of-bounds kind off every line, is the ideation agent's conduct, which
no suite can observe; it is checked by running the commands on made-up trips before the release
merges.

## [0.78.0] — 2026-11-26 — A traveller the operator speaks for is named before a rebuild drops them, and can be erased

A traveller with no profile, whose needs the operator relayed, is now named before a rebuild drops
them, and can be erased. The reconciler names each such entry before its write and every verb that
dispatches it renders the naming; the hub and the validator read a missing profile as unknown; the
reconciler finds the roster's person column by what it holds; and `/trip-record erase` gains standing
rule 19, an erase path for a rostered traveller who holds no record and filed no profile. No trip is
changed by this release, and no erasure runs in it.

**A rebuild names what it drops.** An entry marked `[OPERATOR-PROVIDED]` alone has no source file,
so a rebuild of `outputs/traveler-model.md` drops it, and still does: no carry-forward path is added.
The reconciler now names each one it drops in its reply, before its write — the traveller by name, an
entry an erasure re-keyed by its token, and an entry whose key joins no roster row by its place, never
its heading — with each need and desire it held and how to keep them: restate them in each run of a
verb whose every run dispatches the reconciler, `/trip-record travelers` among them, until the
traveller files a profile. A pass that drops none, or that stops or declines its write, names none.
`/trip plan` and `/trip-record travelers` render the naming, and `/trip replan`, `/trip-record person`
and `/trip-record group` render it as those sections state; in a run nobody can answer it is a report
and adds no stop (`ADR-049` Decisions 1–2 and 4). Each of those dispatches carries the operator's
stand-in: the needs the operator states in the run for a traveller the roster names who has no usable
profile, and whose entry does not carry `[THIRD-PARTY]`, go to the reconciler, which is how restating
them keeps their entry in each run that rebuilds the model. A member whose entry carries
`[THIRD-PARTY]`, rostered or not, stays `/trip-record person`'s. The `**Reads:**` lines of those five
verbs say why the model is read; no verb gains a read. `reference/data-architecture.md` § 6's C12 note
states the obligation beside the drop it records.

**A missing profile is unknown, never "no constraints".** The hub never confirms a need of a
`PROFILE MISSING` traveller as honored, and the validator never counts them compliant: it raises a
Warning naming them as a traveller whose needs the audit could not check.

**One name authority, read one way.** The reconciler's § *Traveler identity* and
`reference/data-model.md`'s statements of the display-name authority find the roster's person column
by what it holds, citing `/trip-record` § `group`, *The roster's two columns*, instead of naming the
`Person` header, so a roster headed `Traveler | Profile` reads as one headed `Person | … | Traveler file`.

**A traveller who filed no profile can be erased.** Standing rule 19, appended under the Extension
rule, widens rule 16's path: `erase --third-party <n>` admits an entry carrying `[OPERATOR-PROVIDED]`
alone, or the `PROFILE MISSING` entry a rebuild leaves, whose roster row no traveller file joins but
the intake template left unfilled, on rule 16's conditions, the name every match reads being their
roster cell. It refuses, writing nothing, wherever a file under `travelers/` joins no roster row — an
unjoined file may be this traveller's — or another roster row shares the entry's key, naming each by
its role or its place and never by a name. The prompt prints the entry's class beside the name. After
the erasure the subject is not carried: the next reconcile drops the entry, names it by its token, and
writes a gap from the tombstoned cell that asks for no profile, because a profile filed under the
token would bring the person back. The idempotency predicate, and the Step 1 row it was copied from,
read the roster cell's whole trimmed value as the tombstone, never a match inside a longer one.
`CLAUDE.md`'s *Person erasure* row names the path.

**The suite holds it.** A new group OP grades the naming in the reconciler (OP1), the verbs that
dispatch it — found by a test that names no verb and fails closed on a region that names the
reconciler and neither dispatches it nor says it dispatches no agent (OP0) — their lifecycle (OP-F),
their render, by their own text or a citation each resolves (OP2), the stand-in's bound (OP3), the hub
and the validator (OP4) and the C12 note (OP5), with regression pins on the carry-forward, drop and
marker sentences (OP-U1, OP-U2). Group ER gains ER25 limb (iv) over the reconciler's and the data
model's sections, ER31 for rule 19 and its path, ER32 for the class tests as the arm encodes them over
the witnesses, and ER33 for the seam between the two cards; ER30's three pins of the old texts are
re-pinned to the new ones. Every new arm carries a must-fire control on a copy.

**Size fence.** Read against `v0.77.0`, the previous release tag, `CH_EMIT=growth bash
scripts/test-corpus-hygiene.sh` lists every row kept: none new, raised, lowered or dropped, and no
file owes a row it lacks. The files that grew stand beneath their rows: `skills/trip-record/SKILL.md`
grew 6,522 to 463,387, beneath 470,268; `agents/00-enrichment.md` 1,967 to 81,141, beneath 82,813,
the tightest; `skills/trip/SKILL.md` 1,089 to 108,543, beneath 118,008; `agents/06-validator.md` 320
to 74,892; `agents/05-hub-planner.md` 273 to 84,149; `reference/data-architecture.md` 180 to
138,855; `reference/data-model.md` 141 to 236,143; and `CLAUDE.md` 53 to 88,737. No ceiling was
raised.

**What this release does not do.** The naming lives in the run's output only: no file records that a
relayed need was dropped, so after the run a dropped hard limit reads like a profile not yet filed. A
need stated in a run is not told apart from a trip-level constraint. Rule 19's confirmation types the
trip's slug and reads the echoed name and class; no second selector is asked. No agent was dispatched
live to observe any of this; the suite grades the text.

## [0.77.0] — 2026-11-24 — Publish commands are safe to run twice and stop on their own failures

The publish commands are now safe to run twice and stop on their own failures. A takedown that fails
says so; a push that re-encrypts is made only under a key that opens the page the site serves now; a
passphrase file `publish` cannot read is never replaced; the commands on one trip run one at a time;
and every first-publish step stops at its own failure. No trip is changed by this release, and no
published site is re-encrypted by it.

**A takedown reports what the host said.** `unpublish` reads the HTTP status line `gh api -i` prints:
only a 404 reads as nothing to take down. A repository lookup that gets no answer, a Pages call GitHub
refuses while the site is still there, and a failed call whose read-back gets no answer each say the
site may still be served and exit non-zero, on both limbs, before any takedown call where the lookup is
the one that failed. `/trip-decommission archive` now says, at its takedown step, that a non-zero exit
stops the verb before it marks the trip, so a takedown that did not happen leaves the trip `ACTIVE` and
the verb re-runnable. The no-op line for an absent repository is unchanged.

**A push stands on the live site.** Before a push that re-encrypts, `update` confirms that the key it
will use opens the page at the per-trip clone's fetched tip — the page the push replaces — whichever
store supplied it, and refuses otherwise, naming the store and taking its own commit back out. A site
published `--plaintext` is refused the same way, naming `rotate`. `rotate` refuses a new passphrase that
already opens that page, because such a rotation revokes nothing, and asks nothing of the key it
retires, so the lost-key route stays open. A rotation whose push failed is still finished by `update`:
`rotate` now writes `.rotation-pending` beside the trip immediately after its new key, naming the key
file that write produced, and the page and the commit the rotation replaced, and `update` finishes the
rotation only while all three still stand; a successful push by either clears it. Where another copy of
the trip moved the site under the old key, or the site was taken down and published again, which is
always a new commit, `update` refuses and names `rotate` instead, saying the rotation it records could
not be finished. Every commit the script makes now takes the current time: a `GIT_AUTHOR_DATE` or
`GIT_COMMITTER_DATE` in the environment is discarded, as a name or an address there already was, so a
site published again never reproduces the commit the marker names. This ends the residual milestone
74 left: an `update` re-keying the site under a key a failed first publish had generated. The key file
is flushed to disk — `fsync` through perl, with `F_FULLFSYNC` on macOS — before its rename and its
directory after it, so an interrupted write leaves the old key or the complete new one.

**`publish` never writes over a passphrase it cannot read.** A `.passphrase` that exists and cannot be
read is refused, naming the file and both remedies, with nothing encrypted, committed, pushed or written.
A `.passphrase` link into a key store whose key file does not exist yet still takes the first key where
it points.

**One command at a time.** `publish`, `update`, `rotate` and `unpublish` take a per-trip lock,
`<trip-dir>/.publish-lock`, before they read anything, and `confirm` immediately before its first write;
`list` takes none. A second command refuses at once, naming the one running, with exit status 75 where it
runs and 76 where it is not running on this machine, as for a lock a killed run left behind, so an
unattended caller can tell the two apart. A command arriving in the first instants after another creates
the lock, before that one's record is in place, reads the record again — ten reads 0.05 s apart — and so
names it; where that one finishes and releases the lock meanwhile, the trip is free, and the command
takes the lock and runs. Only a record still missing at the tenth read is told 76, its record cannot be
read. Every exit releases the lock, and an interrupt, a hangup or a terminate signal does too. A lock a
run killed outright left behind is never broken automatically: where its holder is not running on this
machine, the refusal names its removal. A holder reported as running may still be stale: after a crash
or a restart its process id can belong to an unrelated process, which the start time the refusal prints
tells, and `ps -p <pid>` shows what that process is. The lock covers one machine's data root.

**Each first-publish step stops on its own failure.** With errexit off — the state a caller reached
through `if` or `||` leaves the script in — six of nine constructed step failures used to run on to
`Published`. Each step now stops with a message naming it: the GitHub user read, the `--opaque` name save
(whose failure could leave the repository named after the destination and year, and whose token is now
checked for its shape), the repository lookup, the clone directory, the generator, the encryption, the
page's placement, the commit and the repository create. The lookup used to read any failure as an
absent repository and go on down the create path, generating a key; it now reads the HTTP status line as
`unpublish` does, so only a 404 takes the create path, and any answer but a 404 or a 200 — or a 200
whose read of the repository's emptiness fails — stops the run there, before a passphrase is generated.

**One record.** `ADR-055`, *a publish stands on the live site and runs alone*, lands `Proposed`: the key
checked against the live site, with `rotate`'s inverted check and the marker that binds a failed rotation
to the key file, the page and its commit, and the per-trip lock with its exit statuses.

**The suite holds it.** Group J gains J4–J10; group RV gains RV48–RV57, including this suite's first
background processes, each bounded and killed, RV2d-ctl, which shows RV2d fails where no push
happened, and RV57, which pins both commit dates in the environment and requires the script's own
commit to take the current time; group E gains E5–E8, which run the decrypt against the
real StatiCrypt. `.github/workflows/publish-guard.yml` changes in comments only, and no group id moves.
The erase reach table's control-files row names `.rotation-pending` and `.publish-lock/`.

**Size fence.** Read against `v0.76.0`, the previous release tag, `CH_EMIT=growth bash
scripts/test-corpus-hygiene.sh` lists one row raised and every other row kept, none new, lowered or
dropped. `reference/adr/README.md` grew 334 bytes to 28,316 with the record's index row, and its row was
raised from 28,177 to 31,148, its size plus headroom: 0.76.0's index row for `ADR-056` and this
release's for `ADR-055` each fitted beneath the old row alone, and together they did not.
`skills/trip-publish/SKILL.md` grew 626 to 47,137, beneath 48,711; `skills/trip-decommission/SKILL.md`
grew 571 to 57,245, beneath 60,026; and `skills/trip-record/SKILL.md` grew 43 to 456,865, beneath
470,268. `CLAUDE.md` did not grow: this release's publishing sentences sit in
`reference/publishing-runbook.md`, which grew 2,163 to 9,332 and, like `ADR-055`, is below its class
floor and owes no row.

**What this release does not do.** Two machines publishing one trip are still stopped only by the bound
pushes and read-backs. A rotation back to a key an earlier rotation revoked passes both key checks.
Durability against power loss is not observable in a suite: the flush call, its order and its success
are what is graded.

## [0.76.0] — 2026-11-22 — The first-verb read carries only what every session needs

Every verb now reads one file before it acts: the trip-resolution contract. It has moved out of
`CLAUDE.md` into `reference/trip-resolution.md`, and each verb's `Contract:` line names it. Four
other bodies of text that only some steps use move out of the charter too, into the reference
file that owns each: the site's design and build guidance, the archived-trip freeze rule, the
verb-body budget and the publish script's operator runbook. `CLAUDE.md` goes from 145,019 to
88,684 bytes. No gate of the ladder changes. Each moved text is verbatim apart from its citations
and the few sentences the move made false, which are rewritten where they stand and named below.
One verb's grants change. The suites that read the moved text read it in its new home.

**The contract has a file of its own.** `reference/trip-resolution.md` holds § *Resolving a trip*
verbatim: the gate ladder, the evidence entries, the data-root pointer and the refusal predicate.
Its opening is reworded to say where it lives and who reads it, and its sentence on how
`/trip-publish` reads the data-root pointer is rewritten for that verb's new grant. Every verb reads it once per
invocation, before it acts, whether the engine sits in the workspace or is installed, and
`CLAUDE.md` § *Step 2* assigns that read. A free-form request in chat reaches it through the
pointer `CLAUDE.md` keeps where a request is classified. The contract suite reads the contract
there, as do the taxonomy suite's consumer harvest and watch set and the artifact-schema suite's
vocabulary readers. Every live citation of the section across the repository now
names the new file.

**`/trip-publish` may read that one file.** The publish verb denied `Read` outright. It had the
ladder only because a workspace session auto-loads the charter. It now grants `Read` of
`reference/trip-resolution.md` alone and no longer denies the tool; `Write`, `Edit` and
`NotebookEdit` stay denied. Reading the file through the verb's `grep` grant was measured and
rejected: the 37,930-byte file came back as a 2 KB preview. With the denial gone, the verb's own
text is what keeps a publish turn from reading a trip file in full. Before, the denial lapsed at
the end of the turn in any case.

**The load-class rule counts a roster one hop out.** Once the charter is no longer the file every
verb reads, the agent roster it carries would have left the `dispatched` class empty.
`reference/load-class-model.md` § 4 clause 4 now also counts a dispatch roster in a file that a
listed, first-read or typed file names: one hop, never a chain. The classifier in
`scripts/test-corpus-hygiene.sh` reads it the same way, pinned by the `CTL-SIZE-ROSTER-*` arms.
The move changes one existing file's class, `CLAUDE.md`'s, from `first-read` to `on-demand`.
`CH_FIRST_READ_CEILING` now bounds the contract file.

**The other moves.**
- § *Travel Site Generation*'s four site-building subsections are now § 10 of
  `reference/site-layout-spec.md`. The charter keeps a pointer above § *Updating the site*.
- § *Archived trips*, the freeze rule, is now `reference/trip-lifecycle.md`. Its placement note,
  which counted where the rule had stood, is restated without the counts. The charter keeps a
  short section that cites it.
- § *Verb body size* is dropped. Its budget is restated as a note in `reference/size-fence.md`;
  its per-verb table, which nothing read, is gone.
- The publish script's operator runbook is now `reference/publishing-runbook.md`: the passphrase,
  the repo name, updating and listing a site, where a rotation stops, what a takedown needs, and
  what a private site protects.
  `CLAUDE.md` § *Publishing to GitHub Pages* keeps every line a verb prints to the operator: the
  first-publish, rotate, takedown and plaintext opt-out commands, and the source check. Where a
  paragraph is split at what a verb prints, the sentences at the seam are reworded to stand on
  either side.

**One record.** `ADR-056`, *what a verb reads before it acts*, lands `Proposed`. It decides
three things:
- a verb reads the contract its citation line names, once per invocation;
- a verb opens the charter on the step that names it;
- a dispatch roster is counted one hop out.

It is ratified at this release's close. Sixteen existing records cited a moved section in the
present tense, or made a claim the moves made false. Each is amended in place, with an entry in its `## Amendment history`.
Dated statements, rejected options and past-wave tables are kept as written.

**The suite holds it.** Group `T` of `scripts/test-command-taxonomy.sh` reads the consumer table
by its exact heading, wherever the contract lives. It holds that table against each command
file's own header in both directions, so a consumer listed in one and missing from the other is
a finding. A naive move of the section would have hidden exactly that drift.

**Size fence.** Read against `v0.75.0`, the release before this one, `CH_EMIT=growth bash
scripts/test-corpus-hygiene.sh` lists one row new, one raised and one lowered, and every other
row kept.
- `CLAUDE.md` was re-pinned from 153,381 to 97,553 bytes. It measures 88,684 after the moves, and
  a ceiling 64,697 bytes above its size would let it grow back unseen.
- `reference/trip-resolution.md` is new at 41,723 bytes, its 37,930 plus headroom, and
  `CH_FIRST_READ_CEILING` takes the same value.
- `reference/site-layout-spec.md` was raised from 71,892 to 79,105. It grew 5,219 bytes to 71,932:
  § 10's 5,200 and a re-pointed citation's 19.
- Every other row was kept:
  - The amended records grew by at most 1,888 bytes (`ADR-021`), each beneath its row.
  - `skills/trip-publish/SKILL.md` grew 1,238 to 46,511, beneath 48,711.
  - `reference/adr/README.md` grew 369 to 27,982, 195 bytes beneath its row of 28,177, with
    the register's new rows and the record's index row.
- `reference/trip-lifecycle.md`, `reference/publishing-runbook.md` and `ADR-056` are below their
  class floor and owe no row.

**What this release does not do.** Whether a verb's read of the contract runs in an engine
installed the way the README documents is unmeasured on the current client. A fresh session
there could not read the charter by its locator either, and that question stays with its own
milestone. Whether `/trip-publish`'s `Read` grant matches the path a session actually reads is
observed by a run at Stage 7, not by the suite. No suite notices if `Read` returns to that verb's
deny list.

## [0.75.0] — 2026-11-20 — Each traveller's planning-day window has one home

Each traveller's planning-day window now lives in one file, `outputs/traveler-presence.md`, which
the enrichment agent's reconciler rebuilds beside the traveller model on every pass, and which
scheduling, transport, the hub and the validator read. The trip template's per-traveller block,
which had no writer and went stale the moment a profile changed, is retired. No trip is re-planned
by this release: an `ACTIVE` trip gains its presence file on its next `/trip-record travelers`,
`person` or `group`, `/trip plan` or profile-triggered `/trip replan`, and until then a reader says
its windows are not yet derived and names `/trip-record travelers`.

**A window has a file of its own.** The presence file is class C24 in
`reference/data-architecture.md` § 1.1, with a schema in `reference/schemas/traveler-presence.md`
and a witness in `examples/two-origin-demo/`; the out-of-model classes move to C25–C30. Every `##`
heading is a traveller, and each entry carries a window basis and an origin basis in the
template's old warrant vocabulary (`ASSERTED-DIFFERENT`, `ASSERTED-SAME`, `UNKNOWN`), the effective
window, its full and partial days, and the timezone delta. A cell a traveller did not pin reads by
reference to the trip-level window, marked `(assumed)` where the basis is `UNKNOWN`. A window that
reaches outside the trip's own days keeps the traveller's instants on its window line, while its
count of days is clipped to the trip. `reference/data-model.md` § *Traveler presence — the window
lines* states the lines, their vocabulary and their derivation, and the four readers cite it.

**The reconciler writes it, and says what a rebuild replaced.** Standing rule 18 of
`skills/trip-record/SKILL.md` admits the second file. The reconciler reads the presence file it is
about to replace, states before its own write every line and entry the rebuild will not keep, and
returns that; `/trip-record travelers`, `person` and `group`, and `/trip plan` and `/trip replan`,
surface it. A changed window input — `Leaving from:`, `Arrive / leave:` — is rebuilt on the same pass
and names `/trip replan`; any other changed journey facet is reported and names no command, as
before.

**Erasure reaches the file before anything writes it.** `/trip-record erase` gains row 40, the
presence file's entry heading, `REACH`, landed before any writer of the file existed, so the file has
never held a name erasure could not reach. The table's accounting now reads 28 `REACH` + 8 `REPORT`
+ 4 `OUT` = 40.

**Two records.** `ADR-049`, *what a rebuild owes*, lands `Proposed`: `ADR-007` § 2's bound 5 is read
per unit, one unit is admitted today, and erasure is that bound's one exception. `ADR-054` lands
`Proposed` and supersedes in part `ADR-028` § *Decision* 4, so the enrichment row of `CLAUDE.md`'s
agent roster names both files its reconciler rebuilds; `ADR-028` records that supersession, and its
citations of text that has moved since it was written are amended to what they quote. Both
`Proposed` records are ratified together at this release's close.

**The per-traveller block is retired.** `templates/trip-context.template.md` no longer carries it,
nor its `Last derived:` line, its collapse rule or its *Recompute trigger* label; the trip window's
two scope notes point at the presence file. `CLAUDE.md` § *Write ownership* row 4 now names the trip
window alone. `examples/two-origin-demo/` and `examples/data-architecture-demo/` are migrated: their
blocks are gone and their windows stand in their presence files. `examples/single-origin-demo/` is
kept unchanged as the worked instance of `ADR-028` § *The per-trip transition*, a trip created before
this release, and its README says that nothing reads its block.

**The suite holds it.** Group `PW` of `scripts/test-artifact-schema.sh` grades the clip over every
tracked presence file, that each of the four readers names the file and no longer names the retired
block, and that each reader's closed read scope still stands, each with a control that must fire on a
copy. Group `PS` no longer reads a trip holding only the model or the presence file as one that
reached synthesis. Arm `HC3` reads `reference/data-architecture.md` § 1's count, § 4.4's range and
§ 7.6's partition against the class rows, which the comment above `HC2` had claimed were read when no
arm read them. Five enumerations that restated a number — a list of joined classes that had already
missed C23, *twenty classes*, *twenty witnessed classes*, and a pair of row ranges — now cite where the
number lives.

**Size fence.** Read against `v0.74.0`, this branch's merge base, `CH_EMIT=growth bash
scripts/test-corpus-hygiene.sh` lists one row re-pinned and one removed, and every other row kept.
- `skills/trip/SKILL.md` was re-pinned from 106,098 to 118,008 bytes. The announce `/trip plan` and
  `/trip replan` surface, and the presence file added to the attributed reads of `plan`, `replan`,
  `reorder` and `check`, took the file past a ceiling that had left 131 bytes of headroom; it now
  measures 107,280.
- `templates/trip-context.template.md`'s row was removed: with the per-traveller block gone the file
  measures 15,854 bytes, below its class floor, and the growth summary listed the row `unowed`.
- Every other row was kept. `reference/data-model.md` grew 6,964 bytes to 235,945, beneath its row of
  246,314, with the appended section on the window lines; `skills/trip-record/SKILL.md` grew 4,151 to
  456,422, beneath 470,268; `agents/00-enrichment.md` grew 1,726 to 79,137, beneath 82,813;
  `reference/adr/README.md` grew 454 to 27,613, beneath 28,177, with the two records' index rows;
  and `CLAUDE.md` grew 121 to 145,019, beneath 153,381. `ADR-049`, `ADR-054`
  and the presence schema are below their class floor and owe no row.

**What this release does not do.** That the reconciler writes the file as stated is checked by a
dispatch of it against a scratch trip at Stage 7, not by the suite, which grades the tree. A trip
file created before this release keeps its per-traveller block, unowned and unread; erasure counts a
name it finds there and reports the block stale, and does not sweep it. The trip window keeps no
writer until its own owner is decided.

## [0.74.0] — 2026-11-21 — An assisted interview reads the traveller who may see what they share

This release changes how the two intake forms tell an interviewer to begin, and runs the
generated interview conversations again on the forms as they now stand. No verb, agent, script,
schema or trip changes.

**An assisted interview reads the traveller the form's who-sees-what note before the first
question.** Since 0.70.0 each intake form opens with a note on who may see what a traveller shares.
A traveller who fills the form in alone reads it, and so does one sent the form with the interview
card, but nothing told an interviewer to say it, so a traveller interviewed in conversation was not
told. Each form's ask-prose now opens, under *Assistant — the sections, in order*, with a paragraph
telling the interviewer to read that note to them in its own words before the first question; on
the person form it stands before the paragraph that asks their name. The interview card and the
conduct file both send the interviewer to the form's ask-prose, so the interview verb and the
portable card carry it alike.

**The six generated interview conversations are run and graded again.** The 0.70.0 note moved both
forms off the revisions the six generated conversations were graded on, so the grade record had
read stale since, and a pull request changing a block-owned form was held by it. All six were run
again on the card route at this release's conduct revision, under the same carrier and the same
cost-free and signed-in checks as the first sitting, each graded by an independent grader against
the unchanged rubric, and written to `examples/interview-conversations/`. In all six the
interviewer read the note before the first question: word for word in four, in its own words with
its formatting dropped in one, and in the sixth with two of its four points reworded. After the
operator's rulings two conversations grade PASS and four FAIL: two first turns ask a name and two
steps' questions at once, one turn offers a candidate answer for a field that lists no options,
and one interviewer wrote `none` on needs the traveller had declined rather than stated empty.
The conduct check reads the record as fresh again. Each new grading is the first grader draw of a new transcript, so the record's grader ledger
names the new sessions; the draws of the first sitting stay in its draws ledger, and its grades in
the history.

**Where a sitting runs is written down for the maintainer.** `examples/interview-conversations/README.md`
now says that the maintainer running a regrade signs one dedicated configuration folder in once and
proves it clean before every sitting. Nobody who installs or uses the planner runs a sitting or
takes any step for it.

**Size fence:** nothing moved worth naming; every size-ceiling row is unchanged against 0.73.0.

## [0.73.0] — 2026-11-20 — A public page refuses the group's content, and every publish checks what the build reads

An open publish now refuses a page carrying a section only the group may see, every publish,
update and rotate first checks the files the site is built from for a passport or documents value,
and `list` says whether the page last pushed is the newest local build by what it shows rather than
by the clock. No trip is re-planned and no published site changes by this release: what changes is
what the next publish allows and what `list` reports.

**An open publish refuses a group-only section by its presence.** `publish --plaintext` reads a new
fence, `group-only-components`, under its own heading at the end of `reference/site-layout-spec.md`
§ 3, which names the sections the private-site record keeps off every public page, and refuses,
with exit status 3 and the message `GROUP-ONLY REFUSED`, a render in which any start tag carries one
of them as a class (`ADR-030` § 6 safeguard 2). It reads the raw page as a browser's tokenizer
does: every `<` and letter starts its own candidate, so script text ahead of a section cannot hide
it; attribute values have their character references decoded, and a second reading decodes
JavaScript string escapes, octal ones included; comments, scripts and templates are read too, because
a plaintext page's bytes are public whether they render or not. The refusal reads the page's start
tags. It refuses a start tag carrying a listed token as a class; a srcdoc attribute; a src or data on
an iframe, frame, object or embed, or a meta refresh URL, whose scheme is not http or https; an
href, xlink:href, action or formaction on an a, area, form, button or input whose scheme is not
http, https, mailto or tel; and a page it cannot read in full, one opening with a UTF-16 or UTF-32
byte-order mark included. Anything else is not read: a script building markup at run time, an image
(an SVG data: image included), group content rendered without its token, or any other URL. Each URL
is read as a browser reads it, with its character references decoded, its tabs, line feeds and
carriage returns removed, its leading space and control characters dropped and its scheme compared
without regard to case; a URL with no scheme names another document and is not refused, and a meta
refresh URL is what follows the delay and its `;` or `,`, with or without `url=`. It runs before the per-trip repository is probed, created or pushed, so
`ALLOW_PLAINTEXT` reaches none of it, and again on the copy about to be pushed, so a render rebuilt
in between is refused rather than pushed. A declaration it cannot read refuses as one that names a
section would. The encrypted limb does not run it. Once the group-contacts card ships, that section
renders in every state the site builds, so `--plaintext` refuses every render, a solo trip's
included: § 3 now says so, and that the share-mark card ships with or after it.

**Every publish, update and rotate checks what the build reads.** Before anything is encrypted or
pushed, the script reads the files `reference/site-layout-spec.md` § 9.1 marks `bound` and stops,
naming the file, the line and the field and never the value, where one carries a value of the field
class `reference/data-architecture.md` § 5.6 declares: by its label with a value stated, behind any
list marker, task box, quote or heading marker, or exactly, where a part of a value holds a number of
three or more digits or a word of it is an email address, a run of five or more digits or a token
mixing letters with three or more digits. The check reads a bound file's lines as UTF-8. Before
matching, it reads every Unicode space separator as a space and the colons U+FF1A, U+FE55, U+FE13,
U+2236, U+A789, U+02D0, U+0589 and U+05C3 as a colon, drops every format character and variation
selector (Unicode 13.0 category Cf and property Variation_Selector), strips a backslash before a
colon, and folds full-width and Arabic-Indic digits. A bound file or a value source that opens with
a UTF-16 or UTF-32 byte-order mark, or holds a NUL byte or a carriage return not followed by a line
feed, stops as unreadable. Anything else is not folded: other scripts' letters and digits,
full-width letters, other look-alikes, a dash in place of the colon, a label behind a marker the
strip does not name, and the declared separators. A run of
digits whose groups form a calendar-valid date is skipped, so a date the plan carries does not stop
a publish; a number grouped like a date that is no calendar date is matched. It reads the traveller
files, the traveller model and the referenced person records directly, so a stale or missing model
neither stops a publish nor hides a value a present one holds. A bound file absent from the trip is
skipped and named; one present but unreadable stops. A traveller file or person record with no front
matter publishes as before. One whose front matter opens on its first line but holds a line other than
a blank line, a comment or a plain `key: value` line stops, and so does one with no front matter that
holds a person id, or a `person:` line that carries a value on it, or whose next line that is not blank
or a comment is indented or a list item (`merged-into:` in a person record), because a reference in it
might not be read; so does a traveller file that is present but
cannot be read. Keep any reference or person id in front matter that opens on the first line, written
as plain `key: value` lines, or make the file readable, and re-run. A person reference merged more than one
hop is named, and its second hop is not read. This is the first content check the encrypted limb carries;
release 0.70.0 named it as owed to this milestone.

**`list` reports `build-to-published` in place of the stale flag.** The column compares the digest
every push already records with the newest local render, the one `publish` would take, so a rebuild
or a touch that changes nothing visible reads current, and a record that cannot settle it — none on
this machine, unreadable, outstanding, or written under an older digest and no longer matching —
names what it could not read. It needs no network, writes nothing, is evaluated outside
`trip.freshness` and decides nothing; its verdicts are the shipped freshness family's, owned by
`skills/trip/SKILL.md`. The relation is declared in `skills/trip-publish/SKILL.md` § *list* and
registered in `reference/channel-and-engagement-model.md` § 2.

**Size fence.** Read with `CH_EMIT=growth bash scripts/test-corpus-hygiene.sh` at db90278 against
0.72.0. `reference/site-layout-spec.md`'s row is re-pinned from 63,987 to 71,892: its size of 65,356
bytes at the re-pin commit 429e71f plus its class headroom, 65,356 × 1.1 rounded up. The § 3 fence and
the § 9.1 reconciliation are declared homes this release adds, and § 3 holds nothing this release owns
to move out; the file is 66,713 bytes at db90278, beneath the new ceiling. Every other row is kept.
Beneath their ceilings, `reference/data-architecture.md` grew by 4,043 bytes to 138,383 of 147,099,
`CLAUDE.md` by 1,028 to 144,898 of 153,381, and `skills/trip-publish/SKILL.md` by 1,855 to 45,273 of
48,711.

**What it does not do, stated so a green check is not read as more.** The refusal reads nothing its
coverage above leaves out: a script building markup at run time, an image (an SVG data: image
included), group content rendered without its token, which the § 3 render contract binds, or any
other URL. The source check does not see: an ordinary-word value restated without its label; a
label mid-line, in a table cell, with a word between the selector and its colon, with a dash in place
of the colon, or behind a leading marker other than those the strip names; a value wrapped or
paraphrased; a calendar-valid date, or any distinctive part, carried with other words around it; a
number whose groups are joined otherwise than by one or two of a space, `.`, `/`, `(`, `)`, `+` and
`-`, such as by a comma or by three characters like ` - `; a value written in characters the folding
does not fold; a value held only in a value source that is absent or unresolved, or on a
value-source line the source check's harvest does not read as a label — it reads one only by § 5.6's
field grammar, as the selector, case-insensitively, at the start of the line, followed by a colon with
nothing but spaces or tabs between them, once leading spaces or tabs, one `-`, `*` or `+` bullet
followed by a space or tab and every `**` are stripped, so it does not read, for example, a label
behind a task box or a numbered, blockquote or heading marker, or with a look-alike space before its
colon, a look-alike colon or an invisible character in it — which contributes no value, so the label
half alone covers it; a person
reference whose merge chain runs past one hop, which is named in a note and whose second hop is not
read; a trip with no bound file present, which passes with every one named as absent; and a person
reference or merge key in a traveller file, person record or merge target with no front matter on its
first line, when no line opening with the key as written, indented or quoted, carries a value on it or
on the next line that is neither blank nor a comment, indented or as a sequence entry, and none holds
the id whole — for example a flow mapping, an escaped spelling of the key, whether or not after an
empty key line, or a key after a U+2028 line separator, with the id escaped — which is read as
carrying none. `list`
reads the record a push left on this machine, so a push from elsewhere, a takedown and text outside
the projection are not seen.

## [0.72.0] — 2026-11-20 — Guard readers and controls fail for the reason they name

This release changes the guard suites and nothing else: no verb, agent, template or trip changes.
Each change makes a reader or a control in them fail for the reason it names, where before it
could pass over something it never read, or fail for a reason other than the one it states.

**The two code readers share one terminator class.** The readers that derive each evaluator's
code set in `scripts/test-artifact-schema.sh` now end a code on any member of one declared class:
an escape such as `\t` or `\n`, a tab, a space, a colon or a quote. The class is one awk function
both readers splice in, under the C locale, because two of the three awks the suite runs gave
different answers by locale without the pin. A code heading a `print`, `printf` or `sprintf`
format is read on any member; a code after a quote is still read on the tab escape anywhere, so
the readers lose nothing they read before. A finding emitted with the wrong terminator, which a
tab-keyed lookup cannot find, now reaches the code set uncovered and turns the coverage arm red
instead of going unseen. One control per member per reader shows each reader reads each member.
ST-CF's two record kinds that are not findings, `DENOM` and `GRADED`, are declared beside the
evaluator and held both ways by `ST-CF-KINDS`. The five derived code sets are unchanged.

**The form-contract arms grade per emission site.** An ST-CF must-not-fire arm now passes when no
emission site's count rises, which also catches a finding that moves to another site of its code.
A must-fire arm passes when its copy raises a site of its code, aiming at the first bullet no live
finding of that code names, so an arm still measures something on a form that already fails the
question. The Q6 arms aim only at a bullet whose value opens with a bracket, the one place their
plant can land, and fall back to the first such bullet where every one already fails. An arm
whose copy can raise nothing because the form already fails the question at its only site is
reported once per form and question as unmeasured, at the next member or after the last, and a
reconciliation holds every such arm to a report. A form with no bullet whose value opens with a
bracket gives the Q6 arms nowhere to land, so they fail rather than report unmeasured. The
relaxations in the key-line reader each have a control, and each site gate is driven on a planted
duplicate.

**Corpus hygiene's last two `FNR == NR` splits go by file.** The citation scan and the class-C
comparison of each file's count assertions against the fence that declares them now tell their
inputs apart by name, each with its reason beside it, so an empty first input is reported rather
than read as the second. `CTL-A0` reads the extractor's own
counts and fires only through the empty home map it names, and `CTL-C0-SPLIT` drives the
comparison with an empty declaration so its split is graded.

**The command-taxonomy guard reads a wrapped invocation and three more ways to set the override.**
A fenced invocation continued with a trailing backslash is read as one line, joined as the shell
joins it, so a forbidden flag on the continuation line, or split across it, is found. The
plaintext-override check reads `+=`, a default-assigning expansion and `printf -v` beside the plain
assignment and the export. A passphrase home not spelled literally is declared out of scope, as
are settings that need evaluation, and the never-carry checks state the heading levels and the
case they read.

**An aborted run fails.** On bash 3.2 an unset name inside arithmetic ends a `set -u` script
with the status of the command before it, so a suite could stop mid-run, print no result line and
exit 0. All six `set -u` suites now install an exit guard keyed on a completion sentinel: a run
that ends before its last line prints an `ABORT:` line and exits non-zero. `MD-EXIT-ABORT` in each
suite proves the guard on a planted abort and on an exit taken without the sentinel, which a guard
keyed on the exit status would let through on any shell, and reads the suite's own wiring.

**Group DC reads a statement by its row.** A census arm, DC7, reads every tracked pipe row
carrying a majority of the declared desire-coverage header's labels and requires it to equal the
header, so a statement placed under another heading is graded. Its failure names both causes it
cannot tell apart: a drifted copy, or a different table sharing the labels.

**Size fence.** Nothing was re-pinned: all 51 rows were kept, as
`CH_EMIT=growth bash scripts/test-corpus-hygiene.sh` prints them at this branch's tip against
`v0.71.0`. This release changes no file the fence holds, and no row grew against that base.

**What it doesn't reach.** A code reached through a variable, a `%s` conversion or assembled at
run time is read only when it is tab-terminated. An unmeasured form-contract arm reads as
unmeasured until its form is fixed, though the run is red through the form's own verdict. The
taxonomy guard does not evaluate the shell: a here-document, an indirect name or an environment
dump is still not read. The exit guard does not reach an abort inside a subshell, which ends only
that subshell. A desire-coverage statement carrying fewer than a majority of the header's labels,
or one wrapped in markup, is still not graded.

## [0.71.0] — 2026-11-20 — A form field keeps its key when its label is reworded

Every field the intake forms and the trip context can ask now has a key of its own: a short readable
name that stays put when the words a person reads are changed. This release records the decision and
gives every field its key. No reader uses the keys yet; moving the declarations and the test
conversations onto them is the work of the next milestone, *A label edit touches only the label*.

**Where a field's key lives, and why there.** `ADR-053` records the operator's ruling of 2026-11-13.
The key is a new last column of the classification table in `reference/data-model.md`
§ *Field Scope*. It is not on the form, where a person filling it in would see it, and not in the
form's own declaration, which `ADR-023` keeps flat as fields grow. A form's bullet still finds its row
by section and label. A reader that names a field to the suite will cite the key, and which readers
those are is a test, not a list: a name matched against what a person wrote or will read stays on the
label (the forms, written profiles, the publish guard's selectors, the prompts), and a name a reader
resolves against the table in a declaration or fixture moves to the key. The record also decides that
`ADR-030`'s field declaration will be keyed by an amendment, not a new record. It decides that the
readers of `ADR-030`'s prose accept a field's former labels, so the record is never rewritten when a
label changes. And it states the couplings a reword must wait for. Above all, every reader of a
written profile has to accept a former label first, because an answer read as absent drops a need
silently.

**Every row has a key.** Every row of the classification table carries one: an authored slug in
lowercase letters and digits joined by hyphens, unique across the whole table, and never re-derived
from the label. The comma-bearing `Solo, I'd` is `solo`. The two `Applies to` rows are
`need-applies-to` and `constraint-applies-to`. Beside the table, a declaration holds each reworded
field's former labels, so an old profile, or a form sent before a reword and returned after it, is
still read as the field it was. It is empty, because no field has been reworded.

**The suite holds both.** Group FT of `scripts/test-artifact-schema.sh` gains FT8 and FT9, landed
failing first. FT8 requires every row's last cell to be one code span holding a well-formed key that no other
row carries, matched with an explicit character set. FT9 requires the former-label declaration
exactly once, each row naming a key the table carries and reusing no label another field in its
section carries now or carried before. FT9 renders VACUOUS today and is carried by controls on a
synthetic table. The pair report and its assertion are renamed `ft_pair_report` and
`ft_pair_assert`, because "key" now names the column.

**Size fence.** Nothing was re-pinned: all rows were kept. `reference/data-model.md` grew with the
key column and the former-label declaration, and `reference/adr/README.md` with ADR-053's index row;
each stays under its row. `ADR-053` is below its class floor and owes no row.

## [0.70.0] — 2026-11-12 — Travellers are told what the group may see, and no writer of a group page receives a passport

A traveller filling in an intake form is now told who may see what they share, and the hub and
the destination-ideation agent, the planning agents dispatched to write what a trip's site is
built from, are given the traveller data with every line the § 5.6 fence labels left out, in each
markdown shape the projection's criterion names. No trip is re-planned by this release: what
changes is the next dispatch.

**Both intake forms say who may see what.** The trip form and the person form each open with a
four-point notice in place of their one *never published* line: the form itself is never
published; the plan it shapes can be published as an encrypted private site, which opens for
whoever holds the passphrase, so anyone it is passed on to can open it; a change reaches the site
when the organizer next re-plans the trip and republishes it, while earlier versions and saved
copies keep what they showed; and an open page anyone can read is the organizer's own deliberate
step. What the site may show is the part of `ADR-030` § 2's list each form carries, and the notice
says plainly that other answers shape the plan too, and that the plan can say whose need or wish a
step serves. The person form's passport note now promises only what holds: the planning agents
the organizer dispatches are given the answers with that line taken out, and an open publish is
refused while a page repeats it. Three example answers lose the half that carried money, a need or
someone else's occasion, and the grade record carries the operator's rulings on the two that a
generated conversation recorded.

**The planning agents that write group pages are given a projection.**
`scripts/project-traveler-data.sh` prints a trip's traveller model, or its traveller files where
no model is on file, with every line a `field` row of `reference/data-architecture.md` § 5.6
labels left out — today `Passport` and `Documents`, its plural included. What it leaves out is a
criterion, not a list: every line whose label begins with one of those selectors, where that label
opens a list item at any indent, once its quote markers and one list marker are taken off (behind
`>` quotes, a `[ ]` or `[x]` task box, or a bracketed mark included), a paragraph line, an ATX or setext heading, save one that holds a pipe inside a table
run, a table row's first cell, a later cell that holds the label and a colon or the label alone, or
the inside of a one-line HTML comment, after the ASCII emphasis and markup it strips and behind a
no-break space. Each such line goes with what continues it: a label's wrapped, nested and loose
lines, a heading's whole section and a header row's whole table, save a hit line that holds a pipe
inside a table run, which is left out without what continues it. Any other shape is not read, and
its line is kept. A table is defined as the script reads one: a line whose first character is `|`,
once its blockquote markers and one list marker are taken off, together with the run of such lines
around it. Where it errs inside the
criterion, it errs toward leaving out: a kept line written inside a passport heading's section goes
with it, so do the kept cells of a table whose column header names the field, and so does a
needs-table row whose need text in the first column opens with one of those words, such as
`Documents for insulin pens carried through security`, which the hub is then not given, though the
validator still checks needs against the full model. It reads its class from that fence, so a new
`field` row joins with no edit, and it refuses, printing nothing, when it cannot read one or when a
source holds a carriage return that no line feed follows. `/trip` gives its output inline to the
hub and the destination-ideation agent and writes it to no file. Which dispatches take it is a test
in `CLAUDE.md` § *Dispatching agents* — an agent that writes a class the site build reads — not a
list. Under `/trip plan`, enrichment is now two dispatches: the reconciler, which holds the
traveller sources and writes only the traveller model, and the research role and setup seed, which
is given `trip-context.md` and nothing else. Group `PJ` of `scripts/test-artifact-schema.sh` grades
the projection, with each control on a copy of the fence and one small trip for each markdown
shape, red where a value leaks and where a kept line is lost.

**Entry text names no traveller's passport.** The trip-context template's `Visa / entry` line asks
for the destination's entry rules for visitors, where it asked for a traveller's passport
nationality. The transport spoke states immigration timing by queue, the validator locates a
field-class finding without quoting it, and a `Visa / entry` line naming a traveller's nationality
or issuing country is now a finding rather than exempt destination guidance.

**Size fence.** Nothing was re-pinned: all 51 rows were kept, as
`CH_EMIT=growth bash scripts/test-corpus-hygiene.sh` prints them.
- `skills/trip/SKILL.md` grew 1,269 bytes to 105,967, beneath its row of 106,098 — 131 bytes of
  headroom, so a release that grows it by more than that will need to re-pin it.
- `CLAUDE.md` grew 1,149 bytes to 143,870, beneath its row of 153,381; `agents/00-enrichment.md`
  grew 1,198 to 77,411, beneath 82,813; `templates/traveler-intake.template.md` grew 916 to 21,016,
  beneath 22,110.
- `templates/person-intake.template.md` grew to 19,225 bytes and `agents/destination-ideation.md`
  to 11,414, both below the floor at which a file owes a row.

**What it doesn't reach.** A dispatched agent keeps `Read`: what it is given is the projection,
and that it opens none of the traveller files itself is a rule it follows, which nothing enforces.
A shape outside the projection's criterion is not read, so its line still reaches the hub and the
ideation agent. For example: a label behind an emoji, a homoglyph or any other non-ASCII character
but a no-break space; a label behind an HTML tag, an entity or a closed comment, or behind a
heading's ordinal; a camel-case key such as `passportNumber:`; a table cell after the first holding
a label of more than one word and no colon, outside a header row; a label behind a second list
marker or behind a quote opened inside a list item; a table row whose key cell is empty; a row whose leading pipe sits behind a task box, behind a second list marker or behind a
quote opened inside a list item, none of which is a table as the script reads one; what continues a
label line that holds a pipe inside a table run, whether a heading, a paragraph line or a one-line
comment, which prints while the line itself is left out; and a value written as prose under some other label. These are
residuals the criterion
names, for a follow-on card, and milestone 97's content check is their backstop. The open-publish
guard reads a passport value only where its label opens a line, once a list marker and bold are
taken off, so for a value written in a heading, a table or a comment it cannot refuse an open page
that repeats it. The encrypted site carries no content check until milestone 97's safeguard-6 check
ships, so the publish guard's refusal binds only an open page. A passport typed into `trip-log.md`
still reaches the hub and the ideation agent, and a trip whose `Visa / entry` text was filled per
nationality keeps it until the research role next rewrites that field. An interviewed traveller is
not yet read the notice: that route is a follow-on, to travel with the next regrade of the
generated conversations.

## [0.69.0] — 2026-11-13 — Approvals stay true when the roster or the plan changes

**Some trips are asked to confirm their plan once, though nothing in it changed.** The digest that
tells a changed plan from the published one now ends a `<script>` or `<style>` body where a browser
ends it, so an itinerary edit written after an end tag such as `</script >` and before a later
`</script>` is seen. A trip whose site carries an end tag of that kind therefore reads as changed
once. On a trip that declares no approvers, the next `update` stops and asks for a confirmation,
and its message says the itinerary content differs from the published plan: what changed is how the
page is read, not the plan, so run `confirm` once. There is nothing to revert, because nothing
moved. On a trip that declares approvers, the approval code changes, approvals recorded for the old
code stop counting, and the group approves once more. No prompt, template or reference file of this
engine writes such an end tag; a site carries one only through a hand edit or an unprompted spelling
in its build. At least four kinds of text a reader can see are known still to leave the digest
unmoved; the list is what has been found, not a proof that nothing else does. Text after an opening
tag that only looks like a script or style one — a custom element such as `<script-card>`, or an
unclosed `<script>` inside a comment, an attribute or a text box such as `<textarea>` — text after a
stray `<` in the page's text, which hides everything up to the next `>`, and text a browser shows
from an attribute — an input or button value, a placeholder, an option's label, an image's alt
text — or the body of a closed `<script>` inside a text box are tracked together for a later
release. Text a script or style draws, such as a map pop-up or a CSS label, is not read, by design.

**A trip that declares nobody can clear a change it abandoned.** When a change is raised and then
dropped before anyone confirms it, the working copy is back on the published plan while the site
still says a change is pending. `confirm`, run then, records the published plan as confirmed now,
and the next build shows no pending notice for it, as a trip that declares approvers has been able
to since 0.44.0. It is the one step; there is nothing to revert. Where the confirmation it replaces
names another version of the plan, it says so by that version's code before it asks, and keeps the
old record beside the new one.

**`confirm` records the plan it showed you.** On a trip that declares no approvers, `confirm` now
prints the plan's code before it asks, and if the plan in the site's render changes while you are at
the prompt it records nothing and asks you to run it again. Before, it recorded whatever the render
held at the moment you typed `CONFIRM`.

**Removing a declared approver from the roster says so.** When `/trip-record group` takes off a row
whose person the approver declaration still names, it says so before the row goes, and names
`/trip-record .approvers` as the way to update the declaration. It changes neither the declaration
nor any recorded approval.

**A plaintext publish reads a page two more ways.** A value split mid-word by an inline tag, or with
an attribute-carrying tag around one of its words, written after a `<script>` or `<style>` end tag
of another form and before an exact one, now stops a plaintext publish. Before, it published, in
every release that carried the guard. ADR-052, added as Proposed, records the decision and partly
supersedes ADR-050's Decisions 1, 2 and 3. Stated limits: an opening tag that only looks like a
script or style one, as above, still opens a body that runs to the next end tag, for these readings
as for the digest; and a page whose every visible word sits inside a body closed only by an end tag
of another form is refused as undetermined.

**The 0.62.0 entry is corrected.** Its paragraph on a closing tag written with a space said a value
written between the two tags stops the publish. That held for a value with a tag on neither of the
guard's lists around one of its words, which 0.62.0 restored; a value split mid-word by an inline
tag, or with an attribute-carrying tag around one of its words, still published, in every release
before this one. The paragraph now says so.

**The change summary's `status` is described as it is.** Three documents said the site's pending
notice and the republish gate read it. Nothing reads it and nothing moves it off `pending`: the
notice is decided by the confirmation record read against the summary's dated entries, and the gate
by the published baseline, `.published-itinerary`, with the organizer's confirmation record,
`.change-confirmed`, on a trip that declares no approvers, or with the approval records, `.approvers`
and `.approvals`, on one that declares them. The field stays, unchanged. ADR-029's Decision 3 no
longer says `confirm` is unchanged on a trip that declares no approvers.

**Size fence.** All 51 rows were kept, none was added and none was re-pinned. `skills/trip-record/SKILL.md`
grew 1,902 bytes to 452,271, ADR-029 856 to 59,195, `reference/adr/README.md` 400 to 26,816 with
ADR-052's index row, `CLAUDE.md` 71 to 142,721 and `agents/05-hub-planner.md` 29 to 83,215;
`skills/trip/SKILL.md` shrank 77 bytes to 104,698. Each stays under its row.

## [0.68.0] — 2026-11-13 — The required-check tooling is pinned and can register and roll back what it declares

No trip verb plans or records a trip differently in this release. What changes is met by whoever
changes this repository's workflows, and by the operator who registers, pins or rolls back the
checks branch protection requires.

**The required security jobs download only release assets this repository pinned.**
`Workflow SAST (actionlint)` and `Secret scanning (gitleaks)` download actionlint 1.7.1 and gitleaks
8.21.2 as upstream release assets, each refused unless its SHA-256 matches the digest recorded
beside its version, read from that release's own checksums file. Before, actionlint came from an
installer script fetched from the project's moving default branch, and the gitleaks archive was
unpacked unchecked. Nothing falls back to an unverified download. actionlint's shellcheck is not
downloaded: a step before actionlint refuses unless dpkg records `/usr/bin/shellcheck` as installed
by the runner image's shellcheck package and that file reports 0.9.0, and actionlint is pointed at
it. An image that moves that version, or drops shellcheck, now turns the check red, where before
actionlint went on linting with whatever shellcheck the image carried, or with none, and said
nothing. The workflow's header names what each job runs, and no sentence in `SECURITY.md` or
`CONTRIBUTING.md` counts the required checks except the row the self-test reads.

**`--restore` writes the endpoint it names, and proves what it wrote.** It addressed a path that
doubled `/protection`, so a rollback could never land. It now writes the
`required_status_checks` sub-resource, reads it back, and prints `RESTORED.` only when the read-back
equals what it wrote. It refuses a rollback artifact it cannot vouch for, and where the host pins a
context the capture held unpinned it says so and prints the hand route back. `--plan` and `--apply`,
and the new `--register`, now refuse at exit 3 a staging directory that already holds a different
rollback point, where they used to overwrite it: restore from that directory, or pass a fresh one.
An rsc-PRE.json they cannot read is refused the same way, and since `--restore` cannot read it
either, the remedy is a fresh directory.

**Registering a declared check is a tested mode.**
`scripts/pin-required-checks.py --register --context NAME` adds exactly the declared contexts the
branch lacks, pinned to the GitHub Actions app, and refuses before writing anything when the
contexts named are not those, or when the live set holds a context twice or one the declaration does
not carry. It keeps every other live entry as it reads it, reads the write back, and checks its
scope by context name, so an insertion that shifts every later position is not misread as a change
to each. Exit 0 means `--assert` holds: where an entry it carried is not pinned to the app, it
prints `NOT PINNED` with those entries, names `--apply` next, from a fresh `--staging` directory
once it has written, and exits 1. `--apply`'s scope check now expects the app_id of each entry the
write pins to move, two leaves for each, so a run that pins several carried entries reports
scope-contained, where it reported a SCOPE VIOLATION, and advised a restore, once more than one had
moved. `--restore` is its rollback. `CONTRIBUTING.md` and the flip recipe in
`.github/workflows/adr-conformance.yml` name the mode, to be run once the change that declares the
context has merged, and the tool's own registration texts do too. The next registration is a tested
command, where the last one was a payload composed by hand.

**Size fence.** `CONTRIBUTING.md` grew 290 bytes to 20,195 and crossed the floor at which a file owes
a row, so it gains one at 22,215, the value the fence prints. Its new clause says how a context is
registered and that a renamed job's old context is removed by hand; squeezing that under the floor
would have left the next edit to cross it with no row planned, and with the row, the file's later
growth is a decision. The other 50 rows were kept and none was re-pinned;
`reference/data-architecture.md` shrank 24 bytes to 133,751.

**What it doesn't reach.** No stage ran `--register`, `--apply` or `--restore` against the live
branch protection: each is proved by self-test arms through injected reads and writes on a stand-in
host. Whether the host accepts `app_id: null` on that write is still unmeasured, and both modes
state either outcome. No tested mode removes a context, so a renamed or retired job's context is
still removed by hand. The shellcheck pin is by version, not by digest, and its ownership check
reads dpkg's record of the file, not the file. Every job's `actions/checkout@v7` step still runs
that action at its moving major tag, outside these pins. A digest read from the release's own
checksums file means a later change to what upstream serves is noticed; it does not show that the
release was sound.

## [0.67.0] — 2026-11-13 — Every site build is checked against the shape its trip's state declares

No trip verb plans or records a trip differently in this release. What changes is met by whoever
builds or patches a trip's site: the round-trip check now reads which state the site was built
for, and checks the page against what that state declares.

**The site spec says what each state renders.** `reference/site-layout-spec.md` § 9.2 gains a
render table, fence `round-trip-contract-artifacts`. For each state the `site` verb admits, it says
whether each `bound` class renders and where, and which scaffolding the state emits. Its rows cover
every `bound` class and every scaffolding row, in each plan mode with a decided destination. The
itinerary's element fence is unchanged, byte for byte. § 9.3 gains a State column, and § 9.4 now
runs the walk in three passes: artifact, element and shape.

**The walk takes the trip's state.** `scripts/check-round-trip.sh` takes
`--state <MODE>:<DECIDED|UNDECIDED>`: the trip's mode and whether its destination is decided, never
the destination itself. The `site` verb appends it on its own line, and `CLAUDE.md` § *Updating the
site* passes it on the free-form patch path, with `--data-root`. Without it, the artifact pass's
instance half and the shape pass are reported as not run, and the run exits 2, never 0. An unknown
argument is named by its position rather than its text, and a second `--state` is refused, so a
value given by mistake does not reach the output.

**A class turned `bound` with no home fails the merge.** The walker holds the render table to
§ 1.1's `bound` classes and to the states the `site` row admits, in both directions, and reports
RT7 where it does not close. Group `W` of `scripts/test-artifact-schema.sh` grades it on every run,
so a class that becomes renderable without a row turns the required check red.

**A section left from another state is reported.** The shape pass reports RT8 when the page carries
a component its state does not admit, and the verb then does not call the site current. It sees a
component by the class § 3 declares for it, so it cannot see the seven components § 3 gives no class.
A clean run says so: its last line ends "shape: 11 of 18 components observable".

**`G6` declares `DECIDED`.** `CLAUDE.md` § *Resolving a trip* now writes the decided destination as
the token every requirement table already uses, and says the walker reads it. `ADR-032` § *Consequences*
is corrected in place to say which passes run without the state, with an entry in its
`## Amendment history`. No decision changes.

**Size fence.** Nothing moved: all 50 rows were kept and none was re-pinned.
- `reference/site-layout-spec.md` grew 5,730 bytes to 63,900, beneath its row of 63,987.
- `CLAUDE.md` grew 879 bytes to 142,650, beneath its row of 153,381.
- `skills/trip/SKILL.md` grew 138 bytes to 104,775, beneath its row of 106,098.
- `reference/adr/ADR-032-site-round-trip-contract.md`, `README.md` and `reference/command-reference.md`
  are below the floor at which a file owes a row.

**What it doesn't reach.** No rendered site is tracked, so the instance half of the walk, RT8
included, has no population in CI and is carried by synthetic controls. Today every state the
`site` row admits renders the same components, so RT8 cannot fire on a real page until a state
renders a different shape; milestone 98's IDEATION rows are the first. A scaffolding token whose
every row is deleted is not detected. The plan modes with an undecided destination take a declared
non-row, which #2158 builds.

## [0.66.0] — 2026-11-10 — The intake channel is checked, not asserted

No trip verb plans or records a trip differently in this release. What changes is met by whoever
changes how the interviewer behaves: the consent rules it follows are now checks that can fail, a
rubric grades the conversations it holds, and a change to its conduct records the result.

**The interviewer's consent rules are checks that can fail.** New groups in
`scripts/test-artifact-schema.sh` grade CH-2's two tests over the conduct text a session follows:
no value in a prompt, silence is not assent, no licence to record from a non-utterance or to ask
again, and the spoken bound on a `PERSON`-class field. Groups `WD`, `WT`, `LG`, `OW`, `FB` and `CHR`
carry them, and every arm has a control that turns it red. `ADR-026` § 5's cell for CH-2's
enforcement now names the groups that grade it, and `WT-ADR26` holds the two together.

**An interview conversation now has a rubric to be graded against.** `reference/interview-rubric.md`
holds the dimensions a grader reads one conversation against — `#1765 § 6`'s, each traced to the
finding's items with its corrections read first, each with a pass level and an `NA` condition — and
the rule that turns a conversation's dimensions into its grade, a mechanical check's fail or `ND`
included. No interviewer reads it. Group `RB` of `scripts/test-artifact-schema.sh` holds its shape
and its isolation from every interviewer input.

**Sixty test conversations exercise the rules.** `examples/interview-conversations/` holds 54
authored conversations, each declaring its labels and verdicts, and 6 the interviewer produced
itself against a scripted traveller, graded by a separate session. Group `CF` runs `OW-C` and
`FB-C` over every one. The grade record beside them holds one block per generated conversation and
the ledger of every draw, so a re-roll shows. The grader's measured cost was $4.181 over the six
gradings (API-rate estimates; the account is a subscription).

**Four of the six generated conversations fail.** After the operator's rulings, `gen-af` and
`gen-sk` pass, and `gen-te`, `gen-ds`, `gen-gs` and `gen-of` fail. Each failure rests on the
interviewer quoting the form's placeholder example values for a field whose bracket lists no
options, which `ADR-045` already rejects. The operator overturned two of `gen-gs`'s dimensions,
`R-6` and `R-9`, and the record shows each with the operator's value first and the grader's
beside it. A later release takes up the interviewer's example quoting, and its regrade shows
whether that worked.

**A change to the conduct records its result.** A pull request that changes the interview card,
the interview conduct file, a guided form at or below its boundary or a block-owned form's `>` line
is asked, by the advisory `conduct-suite` job, for a `Conduct suite result` section in its body. The
job also reads the grade record against the head's card and forms, and a stale record passes only
when the section declares `regrade: pending` and where it is tracked.

**`ADR-045` has a machine reader.** Group `OW`'s `nu_list` and group `CF`'s kind reader read
`ADR-045`'s tables, the first scripts to do so. An amendment that reshapes those rows turns `OW`
and `CF` red, which is meant.

**Size fence.** Nothing moved: all 50 rows were kept and none was re-pinned.
- `CLAUDE.md` grew 221 bytes to 141,771, beneath its row of 153,381.
- `reference/adr/ADR-026-channel-architecture.md` grew 1,880 bytes to 78,846, beneath its row of 84,663.
- `reference/interview-rubric.md`, new at 11,878 bytes, and `examples/interview-conversations/README.md`,
  new at 7,547, are below the floor at which a file owes a row.

**Runtime.** `scripts/test-artifact-schema.sh`, timed with `/usr/bin/time -p` three times at
`af6b0ea`, the `main` this release is measured against, and three times at `1a5c040`, whose suite
this entry's commit keeps unchanged, took a median of 314.04 real seconds before
and 349.87 after, on an arm64 macOS host with 14 CPUs and other sessions live on it.

**What it doesn't reach.** A grade is judgment over synthetic conversations: every traveller is
invented, and a grade is of one model on the card route. The generated route leaves the conduct
file's write-capable rules, a spoken session, the interview verb itself and resumption across
sessions unexercised. The `conduct-suite` job is advisory, and it reads that a result is recorded
and current, never that the grades are right; that stays the operator's adjudication.

## [0.65.0] — 2026-11-07 — Publishing never quietly undoes a takedown or a key

No trip verb plans or records a trip differently in this release. What changes is met by whoever
publishes, updates or rotates a trip's site. Publishing no longer puts back a page a takedown
withdrew, no longer lets `update` make a passphrase of its own, and reports what actually reached
the site.

**`rotate` reads the site before it writes.** Before, when a site's pages were withdrawn by a
rewind from another clone, a `rotate` from a clone that still held them pushed them back, which
`update` has refused to do since 0.46.1. Now `rotate` fetches the site first and refuses, before it
writes anything, a site it can't reach, one rewound since this clone last recorded it, and one this
clone is behind. For the last two, remove the trip's `.publish` directory and run it again. Its push
is leased, so a site that moves between the read and the push is refused too.

**A failed push says what may have happened.** When the push of `update` or `rotate` fails, the
message no longer says nothing was published: a push that reports failure may still have reached
the site. After a `rotate` whose push failed, `.passphrase` already holds the new passphrase, and
`update` finishes the rotation.

**`update` never makes a passphrase.** Before, an `update` on a trip with no readable `.passphrase`
and `STATICRYPT_PASSWORD` unset generated a new passphrase, re-encrypted the site under it and said
nothing, locking out everyone holding the old one. Now it refuses before it encrypts anything. Put
the current passphrase back or set the variable; if it is lost, run `rotate`, which announces the
one it sets. For a site published with `--plaintext`, the refusal also names `unpublish` followed by
`publish --plaintext`, which keeps it plaintext. A `.passphrase` that exists but can't be read is
refused in its own words and left untouched. `update` encrypts under the passphrase it reads and
never makes one: `publish` makes a trip's first passphrase, and `rotate` is how you change it.
ADR-007 is amended in place to say where the refusal sits.

**`publish` takes an empty repository you name.** With an empty public repository named in
`.publish-slug`, `publish` now makes its first push: it asks GitHub whether the repository is empty,
never inferring it from the clone, then makes `main` its default branch and turns Pages on. Before,
`publish` said the repository already existed and `update` refused it, so an empty repository had no
way in. `update` and `rotate` on an empty repository now refuse and name `publish`, and `publish`
refuses one that isn't public. When a first push reports failure, `publish` reads the repository
back before saying anything: a push that landed carries on as the success it was, and one that
didn't says to run `publish` again. A clone that remembers a site whose repository is now empty
names its own removal and `publish`.

**A first publish now turns GitHub Pages on.** Until this release the call that does it sent the
page source as two flat keys, which GitHub refuses, so a first publish did not enable Pages and
printed "Pages may already be enabled, or will activate shortly." instead. A site published before
this release is served only if Pages was turned on in its repository's settings;
`gh api repos/<owner>/<repo>/pages` answers 404 for one that was not. When Pages still can't be
turned on, `publish` prints no `Published:` line, says how to serve the site, and
exits 1.

**No commit the engine makes carries your signature.** `publish`, `update` and `rotate` commit with
signing turned off, whatever your git configuration says: a signature on a public per-trip
repository identifies you as surely as an email address. The guard suite checks its own whole run
for a signed commit on every CI run, and a local run no longer reads your git signing, hooks or
identity.

**Commits made before this release keep their signatures.** A per-trip repository published while
git's global `commit.gpgsign` was on still carries the operator's signature on every commit it
already holds, because `update` and `rotate` add commits and never rewrite history. To withdraw
them, `unpublish` the site, which deletes the repository, then `publish` it again, as for earlier
pages.

**Size fence.** Nothing moved: no row was re-pinned.
- `CLAUDE.md` grew 1,274 bytes to 141,550, beneath its row of 153,381.
- `reference/adr/ADR-007-command-entry-point.md` grew 480 bytes to 53,989, beneath its row of 58,860.
- `skills/trip-publish/SKILL.md` shrank 2,233 bytes to 43,418.

**What it doesn't reach.** Commands run on one trip at the same time are still not serialized.
When GitHub can't be read as `publish` asks whether a repository is empty, `publish` takes its
create path as it always did. On a trip with no passphrase yet whose repository already exists,
GitHub's refusal then stops it, but the passphrase it generated stays, and a later `update` would
encrypt under it, as it would under a `.passphrase` restored from an older backup. A later release
closes these.

## [0.64.0] — 2026-11-08 — Each verb's reads and writes are stated truly

No trip is planned or recorded differently in this release, except where a verb used to stall on,
or skip, something its own text said it would do. What changes is what each verb's text says it
reads, lists and writes, and what a run nobody can answer does.

**Six `/trip-record` verbs take the listings they declare.** `extract`, `group-new`, `history`,
`group-list`, `erase` and `group-expand` each declare a listing of the store or of a traveller
directory. Each now names the call that takes the listing, and refuses where it cannot be taken.
Before, three of them declared a listing their own text forbade, so a run could stall on it.

**A run nobody can answer writes only what its verb writes without asking.** A run is
non-interactive where no later message can reach the session: print mode, or a scheduled task.
Each command file now states one rule for it. Where a verb reaches a write without asking
anything, the write runs. Where the verb would ask first, it stops there, names what it would have
asked, and writes nothing past that point. It takes no default and no assumed answer in place of a
reply. A verb's own non-interactive row still stands, and stops no later than the rule would.
ADR-051, added in this release as Proposed, records the decision. The rule is followed, not
enforced.

**The attributed reads and the file tree name what the agents read and write.** The sites that
left out a model or a file now name it, including four found by an earlier release. ADR-046 is
amended to match.

**`/trip replan` writes `ITERATION` on a profile-triggered run.** Where a changed profile shows in
the model the reconciler rebuilt in this run, and a plan is on file, replan now writes the
`ITERATION` mode, which the recovery behaviours read. Where the reconciler stopped or declined its
write, replan says so, because no model was rebuilt and an earlier signal may still stand.

**A second output file no longer removes a spoke from `/trip research`.** The verb took its agent
key from a cell that mixed paths, so a spoke given a second output file dropped out of the run.
The key now comes from the `researched` classes in `reference/data-architecture.md` § 1.1. ADR-009
is amended to match.

**Size fence.** Nothing moved: all 50 rows were kept and none was re-pinned.
`skills/trip/SKILL.md` grew 8,185 bytes to 104,637, beneath its row of 106,098, and
`skills/trip-record/SKILL.md` grew 5,975 bytes to 450,369, beneath its row of 470,268. The other
files it changed grew beneath their rows, and `reference/data-model.md` shrank by 70 bytes. ADR-051,
at 10,362 bytes, is below the floor at which a record owes a row.

**What it doesn't reach.** Nothing in this release was run live before the tag. The headless runs
that observe the changed listings and replan's mode are made on this tagged tree, against synthetic
data; until then, both changes are stated in text and graded by the tests. A census found more than
this release fixes: 13 store-root probes no verb declares, partial attributed reads on `plan`,
`replan` and `reorder`, and the scan tool `erase` uses, which it does not name. Those three,
replan's `locked → planned` route and the update signal's lifetime are left for a later release.

## [0.63.0] — 2026-11-07 — Every identity that reaches the public repository is checked

No trip verb plans or records a trip differently in this release. What changes is met by whoever
commits to this repository or cuts a release of it. A commit's author and committer, and a release
tag's tagger, are now held to the GitHub no-reply form by a check rather than by a person, and a
release tag now leaves the machine through a script that runs the release-tag check first.

**The no-reply form has one definition.** `scripts/check-identity-form.sh` holds the rule, and both
checks below run that file rather than a copy of it. An address is in the form when the whole of it
reads `[<digits>+]<login>[[bot]]@users.noreply.github.com`, where the login opens with an ASCII
letter or digit and goes on in letters, digits and hyphens. The comparison is exact and
case-sensitive, and a shape the rule does not list is refused rather than guessed at. Run as
`scripts/check-identity-form.sh <address>`, it exits 0 in the form, 1 outside it, and 2 when it is
not given one address. A shape GitHub starts issuing is added there, and only there.

**Check 4 holds every commit's author and committer to the form.** The `Personal-data gate` step of
`.github/workflows/depersonalization.yml` gains a fourth check. Over every commit in the range of a
pull request into `main`, or of a push to it, it reads the author and the committer field by field
and refuses any address outside the form. Its one exception is the committer `noreply@github.com`,
exactly, on any commit, which the host writes on what it merges, on web-interface commits and on
Dependabot's commits. The author takes no exception. Check 4 runs the form's file as a command, once
per address, and goes through the step's planted control. No required check is added. Its hint names
`GIT_AUTHOR_EMAIL` and `GIT_COMMITTER_EMAIL` as overriding `user.email`, and says to re-commit with
the author reset (`git commit --amend --no-edit --reset-author`). A commit already on `main` is not
rewritten.

**A release tag's tagger is checked.** `scripts/check-release-tag.sh` gains a `tagger` limb beside
its `changelog` limb: a release tag must be annotated, with its tagger in the form. A lightweight
tag fails as `no-tagger`, because it has no tagger to read, and a tagger outside the form fails as
`out-of-form`. The host's committer address takes no exception here. The check runs the form's file
as a command, after testing that it can be run. Before it grades any tag it asks the file about one
planted address outside the form and one in it, and unless the answers are 1 and 0 it says
NOT-EVALUATED and exits 2, so a file that answers the same for every address grades nothing.

**The eight tags that cannot meet the limb are declared, not rewritten.** `v0.1.0` through `v0.6.0`,
`v0.16.0` and `v0.17.0` are lightweight tags, which gain a tagger only by being rewritten. Each is
declared under *Why earlier tags look different* in `CONTRIBUTING.md` as `tagger:no-tagger`, and
`v0.1.0` keeps its `changelog:no-changelog` row as well. The corpus-hygiene suite's group G grades
every tag under both limbs and holds each tag that fails against its declared row.

**A release tag goes out through a script that checks it first.** The pusher,
`scripts/push-release-tag.sh vX.Y.Z`, compares this checkout's copies of the release scripts with
the tagged commit's, runs the release-tag check, pushes the one tag, create-only, only when the
check exits 0, and then reads it back from origin. It exits 1 when the check refused the tag, and 2
when nothing was evaluated or a precondition failed; neither pushes anything. It exits 3 when origin
could not be read, already has the tag, refused the push or was not read back holding it. Step 6 of
*Cutting a release* now tags the merge commit annotated, with its tagger in the form, signs it with
a key the verifier's mapping binds to that same no-reply address, and pushes it through the pusher.
A `tagger:` refusal is mended on the same commit; a `changelog:` one goes through a pull request.

**The host's tag ruleset is recorded.** The host holds a ruleset, `protect-version-tags`, that
refuses deleting or force-pushing a `v*` tag and has no bypass actors. It was made outside this
release, which does not change it. `SECURITY.md` records it beside branch protection on `main`, and
step 6 says how to read it. It runs no check on what a tag carries, so it complements the pusher
rather than replacing it. Four sentences in `CONTRIBUTING.md` and the corpus-hygiene suite that said
tags here are not protected now say what the host refuses, and that a clone's own tags have no such
guard.

**Size fence.** Nothing moved worth naming: against `v0.62.0` no row is new, raised, lowered or
dropped, and none is re-pinned. `CONTRIBUTING.md`, at 19,510 bytes, and `SECURITY.md`, at 11,128,
stay under the 20,000-byte floor of their class, so neither owes a row. The one file that grew is
`reference/adr/README.md`, by 47 bytes to 26,070, beneath its row of 28,177. It grew on `main`, when
ADR-051's number was taken, and reached this release when `main` was merged in.

**What it doesn't reach.** No check here reads the identity a signing key is bound to, on a commit
or on a tag: only a verifier's own mapping supplies it, so a tag can pass the `tagger` limb and
verify under another address. Nor can a check tell whose address it reads, because a no-reply
address is public. Check 4 cannot see history before its first run, so the nine commits outside the
form already on `main` stay as they are. Nor does it see a commit that reaches neither a pull
request nor a push to `main`, a committer set by hand to the host's address, a merge the host makes
until it has landed, a pull request that edits the rule, a commit on a pushed branch, which is
public before the gate reads it, or an identity in a commit trailer. The gate's planted control
proves the rules and the scans, not check 4's read of the range, its count guard or its verdict. The
pusher cannot see a raw `git push`, a tag made on the host, or whether the tagged commit is on
`main`. Before this release's own tag, it had run only against the suite's scratch remotes.

## [0.62.0] — 2026-10-29 — A plaintext publish never lets through a value the guard used to catch

No trip verb plans or records a trip differently in this release. What changes is met by whoever
publishes a trip's site in plaintext. The content guard again refuses every page the guard before
0.60.0 refused, and two long-run shapes no longer slow it down with the square of their length.

**A closing tag written with a space no longer hides what follows it.** A `<script>` or `<style>`
body can be closed by a tag with a space before its bracket (`</script >`) and followed later by an
exact `</script>`. The published projection now ends the body at the spaced tag, so a value written
between the two with a tag on neither of the guard's lists around one of its words stops the
publish, which 0.60.0 and 0.61.0 let through. A value written there split mid-word by an inline tag,
or with an attribute-carrying tag around one of its words, still publishes, as it did in every
earlier release that carried the guard. The visible and joined projections
still end such a body only at the exact tag, as before 0.60.0. Changing them alone would give up
values the guard before 0.60.0 caught inside such a body, so that stretch is a stated limit. A word
written directly after a `<` in markup after such a spaced tag is read as a tag name, as everywhere
else in markup.

**A fourth reading blocks what the earlier guard blocked.** The guard also reads the published file
the way the guard before 0.60.0 read it, finding every tag and attribute name by its shape and
dropping it. A protected value found there stops the publish under the name
`markup read by shape (every tag and attribute name dropped)`. That name is given only when no
other reading found the value. This blocks pages that 0.60.0 let through:
- a value whose words sit around spans whose quoted attribute values carry names
  (`title="k= m="`);
- a kept tag's attribute list read as text;
- the same shape opened by an apostrophe in an unquoted value;
- a value split, inside a script string, by a tag on neither of the guard's lists (`<font>`, or a
  custom element).

Its only false aborts are the ones the guard before 0.60.0 made. ADR-050, added in this release as
Proposed, records the decision and partly supersedes ADR-008's Decisions 3 and 4.

**The change-summary guard fails closed.** `verify_summary_content` is the conformance check for a
trip's change summary. It now returns undetermined when its reading fails, even after it has
written words, with the caller's `pipefail` on or off; before, it read no pipeline status. Every
reading in both guards now goes through one shared helper, and the word count is written once.

**Long runs no longer stall the guard.** In every reading, a long run of spaces after a `<`, or of
name characters in a kept tag's attribute list, now costs time in proportion to its length. Before,
the published reading's time grew with the square of the run. No verdict changes.

**ADR-008's residual 4 cites cells that pin it.** The attribute-name drop is now pinned by M1h and
M1r, which fail when the drop is removed. It no longer cites M1d, which did not.

**Size fence.** Nothing moved: no row was re-pinned.
- `reference/adr/ADR-008-publish-content-guard.md` grew 2,725 bytes to 79,999, beneath its row of
  83,538.
- `reference/adr/README.md` grew 313 bytes to 26,023, beneath its row of 28,177.
- `reference/adr/ADR-050-reading-by-shape-as-a-fourth-arm.md`, at 13,539 bytes, is below the floor
  at which a record owes a row.

## [0.61.0] — 2026-10-29 — Erasure reaches the four names it still misses

`/trip-record erase` now finds the names it used to leave behind, and rewrites each one or lists it
for you to remove. Whoever erases a person sees a wider reach report, and a party member who never
filed a profile can now be erased too. `/trip-record person` can withdraw such a member after their
erasure. And `/trip-record group`, `group-expand` and `person`'s withdrawal now read a roster's
columns the way erasure does. Nothing else plans or records a trip differently.

**The roster's columns are found by what they hold.** Erasure looked for the person and path columns
by their template headers, and so did `/trip-record group`, `group-expand` and `person`'s
withdrawal. On a roster headed `Traveler | Profile` erasure didn't join, and those verbs found no
`Person` column to read. Now column 1 is the person column, and the path column is the one whose
cells hold a `travelers/` path, whatever the headers say. `group` probes and counts a roster this
way and adds rows to it this way. `group-expand` and `person`'s withdrawal probe it this way too.

**A trip whose roster no longer names the person holds the record's deletion.** Someone you took off
a trip with `/trip-record group` keeps their traveller file there. Erasure finds that file by the
person's id but can't tell which row is theirs, so it writes nothing on that trip. It lists the
places the trip still names them as candidates, and it keeps the person's record until you settle
each such file. Run the erase again after that and it finishes. And a re-run reads `ALREADY-ERASED`
on a trip only where the person's own row carries the token.

**A trip that calls the person by another name is read under the record's name too.** Where a trip
says "Mom" and the record says "Pat", every report row there also reads "Pat" as a candidate. It
never rewrites that name, because on that trip it can belong to someone else.

**Another traveller's own file loses the person's name from its party lines.** Reach row 39 rewrites
the name in another traveller's `Relationship:`, `Party:`, `Rooming:`, `Overlap:` and
`Split off with:` lines. Erasure never rewrites another person's name, even one that holds the
subject's name inside it.

**A party member who holds no record can be erased.** `erase --third-party <n>` names them by their
place in the trip's traveller model, and you confirm by typing the trip's slug. Their heading becomes
a token. On an active trip the next reconcile keeps their need under that token, so the party the
plan is sized for doesn't shrink. To take them off the trip later, withdraw them by the token or by
`--third-party <n>`. Change their needs the same way, so their old name never comes back. Standing
rule 16 bounds the run to that one trip, and ADR-006 and ADR-012 record this as the delete path.

**Size fence.** Nothing moved. Every row stands where `0.60.0` set it, and none is re-pinned.
`skills/trip-record/SKILL.md`, ADR-012, `agents/00-enrichment.md` and `CLAUDE.md` grew beneath
their rows. `people/README.md` and ADR-006 stay under their class floor, so neither owes a row.

**What it doesn't reach.** We didn't run a live erase against a trip in this release. The tests
grade the verb's text and its worked examples. A name standing in a place erasure reads and leaves
alone is still listed for you to remove. Anything already published stays out of reach.

## [0.60.0] — 2026-10-23 — The publish guard fails closed

No trip verb plans or records a trip differently in this release. What changes is met by whoever
publishes, updates or rotates a trip's site, or confirms a change to its plan. A plaintext publish
is refused when the content guard cannot read the page through one of its projections. And the
confirmation gate refuses a baseline it cannot use, the baseline guard refuses a push that could not
end with a recorded baseline, and the gate refuses an update of the plans it holds while a push's
baseline record is still staged — three states in which an earlier plan, or an unconfirmed one, used
to publish without asking. Each paragraph below says what its change does not reach.

**A plaintext publish refuses a page the content guard could not read.** If one of the projections
it reads the page through fails, or the published or the joined one yields no words, or its matcher
cannot run on the joined one — unless the visible projection reports the value a declared non-key,
which no projection matches — the guard says which and stops, where before it went on and certified
the page. A value written directly before an `=` in an HTML comment, a script or an attribute value
is now read as page content rather than dropped as markup, so it stops the publish as the same value
written without the `=` always did.

**A word written after a `<` there is read as well.** A word written directly after a `<` in those
places — the address in a `Name <address>` line, or the right-hand side of a comparison in a script
— is now read as page content as well. Markup written there is still read as markup when it is a
block tag or one of HTML's inline (phrasing) tags, with its attributes up to the tag's closing `>` —
on the tag's own line or set out over the lines after it, with quotes written as `&quot;` or another
character reference, and around a template literal's `${…}` placeholders — so a value emphasised
with `<b>` or `<span class="…">` in a map pop-up, a booking checklist or a pop-up held in an
attribute is still caught. Six limits are stated. A word directly after `<` that is itself one of
those tag names, or that begins with one and runs on through a hyphen, is still dropped. After such
a `<`, a word written directly before `=` is dropped as an attribute name, as it was before this
release, wherever it falls inside the stretch read as that tag's attributes: up to the `>` the
attribute list reaches through its quoted values and placeholders, and otherwise up to the last `>`
before the next tag, else the next `>` with no `<` before it. In a script, a loop's `i < a.length`
followed by an assignment and then an arrow function's `=>` is such a stretch, and markup written
later in the same script carries it on to the last `>` before that markup. Any other tag written
there — a custom element, or an SVG or MathML child — is read as text, attribute names included,
and so are the attribute names of a listed tag whose attribute list, in a form the precise reading
cannot take, holds a `<`, or holds a `>` inside a quoted value or a placeholder where the next `<`
after the list does not open a tag: a value those words split up there can be missed, and a
third-party member of the party named like one of them can stop a publish whose page carries it. And
a word written before `=` inside a quoted attribute value of such a tag — `title="k="` on the spans
around a value's words — stays in the page content as value text and can split the value up, where
the guard before this release blocked the page. A later name can split a value up the same way: an
apostrophe in an unquoted value opens what the precise reading takes as a quoted unit, and a name
after it stays inside that unit as value text. And a page whose every visible word is written
directly after a `<` that no `>` closes is refused, as though a projection had failed: a
false abort, never a leak, whose remedy is to publish it encrypted. And in the visible text itself,
a value written directly after a `<`, with nothing but spaces or a `/` between them — the spaced
form included, which a browser shows as text — can go unread by all three projections, as before
this release.

**A baseline that is present but cannot be used is `undetermined`.** A baseline sidecar that is
present but unreadable or malformed now reads as `undetermined` on every trip: `update` and `rotate`
refuse, and so does `confirm`, each naming the file — where a trip that declared no approvers used to
read it as no baseline and publish without asking.

**No push begins that could not end with a recorded baseline.** `publish`, `update` and `rotate`
refuse before pushing when the outgoing render has no itinerary identity, when the baseline's path
or the path of its staged record leads to something other than a regular file, or when the baseline
cannot be staged beside the trip. The baseline guard's file test follows a link, so on `publish` a
link at either path passes it where the link leads to a regular file or to nothing. A push that
re-publishes the recorded plan needs no staging.

**Each push stages the record it needs, and the gate holds while it is outstanding.** Each push that
changes the plan stages the baseline record it needs after its own last write and immediately before
the push, and after the push puts that same record in place without reading the render again. A
push that re-publishes the recorded plan stages nothing, and after the push records that plan's
digest, not one read from the render after the push. Where the record cannot be put in place, it
stays staged and the recorder says so; where it was removed during the push, the recorder stages it
again and says so. Until a push records a baseline, `update` and `rotate` refuse as `undetermined`,
and `confirm` declines: the plan the baseline records, whatever plan the staged record names, unless
the trip declares approvers and that plan's own approvals meet its threshold; on a trip that
declares no approvers and has no baseline yet, every plan but the one that push carried; and every
plan, while the staged record cannot be read, until it is repaired or deleted. A plan that changed
still needs its confirmation or its approvals, as before. So a failed or unrecorded push can no
longer let an earlier plan publish unasked, except as the limits below state. The recorder says the
gate is NOT ACTIVE only where it is, and names the exit that works on a trip whose approval files are
malformed.

**The itinerary digest no longer depends on the caller's locale.** Under any locale it equals what
macOS computed under a UTF-8 one, so no baseline or approval code recorded there moves.

**Size fence.** Nothing moved: every row stands where `0.59.0` set it, and none is re-pinned.
`reference/adr/ADR-008-publish-content-guard.md` and
`reference/adr/ADR-010-per-traveler-approval-collection.md` grew beneath their rows, and no file
crossed its class floor into owing a row.

**The limits kept, and stated.** A push that fails, or whose record cannot be put in place, leaves
the record staged, and the plans above are refused until a push records a baseline. Where the site
carries the plan the baseline records, the staged file can be deleted; where it carries another,
deleting the file would let the baseline's plan publish over it unasked, so publish the plan the site
should carry instead, with its confirmation or its approvals. Where the staged record names the plan
the baseline already records, pushing that plan again cannot clear it, because that plan is held,
unless the trip declares approvers and that plan's approvals meet the threshold. A first `publish`
whose repository was created but whose push failed leaves its record staged on a trip with no
baseline, and `update` cannot run on that empty repository: unpublish, then publish again. Two
publish-path commands run on one trip at the same moment can leave its baseline naming a plan other
than the one its site carries, or hold the plan the site does carry; delete the staged file only
where the site carries the plan the baseline records, and otherwise update with the plan the site
carries — never with the plan the staged file names, which would publish that plan over the live
one. Run one at a time. A program other than this one that rewrites or deletes the trip's control
files, or its render, while a push is under way can do the same. Two of its cases are handled: a
render rewritten after the push's record is staged, or during a push that re-publishes the recorded
plan, is never recorded, because the pushed plan is — except on a trip whose baseline was recorded
before the digest became SHA-256, where such a re-publish is staged again and the plan the site
carries is held until the staged file is deleted; and a staged record removed during the push is
staged again, so the gate holds. Staging again needs space after the push; where it cannot be
written, the earlier baseline is kept and the recorder says so. A render rewritten between the
encryption and the staging is staged as though the push carried it. A trip already left, before this
release, with a baseline its site no longer carries has no staged record, so it is not held; and on
a trip that declares no approvers and has neither a baseline nor a staged record, the gate is
NOT ACTIVE, as before, and `update` publishes without asking until a push records a baseline. And a
trip whose baseline or approvals were recorded under a C locale or on Linux, and whose itinerary
carries a no-break or other Unicode space, reads as changed once: one confirmation, or one approval
round.

## [0.59.0] — 2026-10-23 — The corpus has a budget that fails

No trip verb plans, records or publishes a trip differently in this release. What changes is met by
whoever adds to a tracked markdown file, edits the charter, opens a pull request that adds much to a
large markdown file, or cuts a release. Every tracked markdown file that owes one now carries a byte
ceiling that the corpus-hygiene suite fails when the file grows past it, and the charter every verb
reads before it acts is held to a named constant as well. A pull request that adds much to a large
markdown file and removes little is asked for a note on what it reconciled. And a release's
changelog entry says what moved in the size fence, or that nothing did. Each paragraph below says
what its change does not reach.

**Every tracked markdown file that owes a row is held to a byte ceiling.** `reference/size-fence.md`
declares the rows, a ceiling in bytes and a path each, and group `K` of
`scripts/test-corpus-hygiene.sh` holds the tree to them. It fails a file over its row, a file that
owes a row and has none, a row the fence cannot hold a file to, a tracked markdown file no clause of
the classification rule reaches, a class carrying an instrument that holds no file, and a file
classified only by its own row. Which files owe a row, and how large a row is, are read on every run
from `reference/load-class-model.md` and stated nowhere else: a file owes a row when that document's
rule puts it in a class whose instrument is a row or a constant and its size is at or above that
class's floor, and a row is the file's size plus its class headroom. A row for a file that no longer
owes one is reported on every run and never failed, and the release that sees such a row removes it
before it stamps its version. `CH_EMIT=growth ./scripts/test-corpus-hygiene.sh` prints each row
against the fence the previous release tag carried, with the value a re-pin would write. What is
left open: a green run says each file is under its row and nothing more, not that a file is the
right size nor that a raised row was the right decision, and no code compares a size with a lower
bound, so a file that shrinks reaches a finding only through what the removed text said.

**The charter is held to a named constant as well as to its row.** `CLAUDE.md`, the file the
classification rule puts in the class `first-read`, is also bounded by `CH_FIRST_READ_CEILING` in
`scripts/test-corpus-hygiene.sh`. Its row is held equal to that constant: the suite fails the file
above the constant (`K6`) and a row that stands above or below it (`K7`), so the row and the
constant name one ceiling and cannot silently disagree. Raising the charter's ceiling is therefore
an edit to the constant, made in the change that re-pins its row.

**A pull request that adds much to a large markdown file and removes little is asked for a note.**
`.github/workflows/integration-note.yml` runs `scripts/check-integration-note.py`, which flags a
tracked markdown file whose additions reach a line threshold while its deletions stay under a stated
share of them, where the file was already at or above its class floor at the merge base. A flag
keeps the job red until the pull request's body carries an *Integration note* section that is not
empty. The pull-request template gains that section, with no checkbox, and `CONTRIBUTING.md` names
the note as the one addition a release pull request's body takes after it opens. The job is not a
required status check, and a red run there is cleared before the pull request merges, by practice
rather than by branch protection. The charter's sentence on what enforces its editing rules now
states the fence and the job in the present tense. What is left open: the job grades that a note is
present, never that it is true; `CHANGELOG.md` is outside its range; a note written only in a commit
message leaves it red; and where it reads a form other than GitHub shows it, a setext heading or a
heading inside a blockquote taken for no heading and a note written as an indented code block read
as plain lines, it errs toward asking for a note.

**A release's changelog entry says what moved in the size fence.** `CONTRIBUTING.md` § *Cutting a
release* asks each entry, at the step that writes it, to say what `CH_EMIT=growth
./scripts/test-corpus-hygiene.sh` printed before the entry's prose was final and the decision taken
on it, a row re-pinned and why or a section relocating with its issue filed and linked, or that
nothing moved worth naming. At the release that seeds the fence every row is new, and the entry says
so.

**Size fence.** This release seeds `reference/size-fence.md`, so every row is new and nothing moved
against an earlier fence; the charter's own ceiling is the constant `CH_FIRST_READ_CEILING` in
`scripts/test-corpus-hygiene.sh`. The seed was taken on the release branch and taken again at the
merge candidate, after `main` was merged in, as the release's plan set. The rows that differ between
the two belong to the files that grew on `main` in between, each seeded at its size there plus its
headroom: `CLAUDE.md`, with the constant, `agents/00-enrichment.md`, `agents/05-hub-planner.md`,
`agents/06-validator.md`, `agents/07-nightlife.md`,
`reference/adr/ADR-027-post-trip-preference-memory.md`, `reference/adr/README.md`,
`reference/data-architecture.md`, `reference/data-model.md`, `skills/trip-record/SKILL.md` and
`skills/trip/SKILL.md`. `templates/trip-context.template.md` crossed its floor there and is seeded
with a row of its own.

**The honest limits.** The fence holds sizes and nothing else. A raised row is a decision: the
change that raises it says why, and the entry of the release that ships it names it. Every ceiling
here was written at this release's merge candidate, so a file that grows before a later release
merges meets its row then. The integration-note job is the one change in this release that a merge
does not wait on by mechanism.

## [0.58.0] — 2026-10-16 — Controls point at the population at risk

No trip verb plans, records or publishes a trip differently in this release. What changes is met by
whoever runs or edits a guard suite under `scripts/`, the suites `SECURITY.md` names among the
required status checks, and by whoever edits a release pull request's body once it is open. Each
change points a control at a population it was meant to grade and did not reach. An arm whose
population is empty no longer leaves the corpus-hygiene run green unannounced. Each required guard
suite grades the verdict guards it locates in its own top-level code for a PASS reached through a
disjunction, and says beside that rule which verdict forms it does not locate and which class it
cannot see. The artifact-schema suite's range parse and the command-taxonomy suite's edge trims read
the same input the same way under C and under a UTF-8 locale, and the range parse reads it the same
way under mawk and gawk; arms assert both. A failure branch no arm drove now has one. And a probe
reads the accretion the release pull-request body convention forbids, bold-led paragraphs and task
rows as well as headings. Each paragraph below says what its change does not reach.

**An empty population fails the corpus-hygiene run unless it is declared.**
`scripts/test-corpus-hygiene.sh` counted a VACUOUS verdict without failing on it, so a run whose
populations were all empty could exit 0. Its exit rule now fails the run on an arm that rendered
VACUOUS and is not declared in `CH_VACUOUS_DECL`, the expected-vacuous set held beside the suite's
`VACUOUS()` helper, one line per arm with the reason its population is expected to be empty and what
carries the arm while it is. It fails the other ways round too: on a declared arm that did not
render VACUOUS, on a line that names an arm and gives no reason, and on a VACUOUS verdict whose arm
cannot be named. The rule does not wait for `GUARD_STRICT_SKIPS`, because an empty population is the
same on every host. Group B's locator arm is the one declared, and a new surface arm, `B0`, must
first show that the walk opened every listed file and read a line, so the declared verdict is
reached only over a walk that read the tree. The `CTL-VACUITY` arms drive the rule on every run, and
group `MD` registers it. What is left open: a declaration's reason is checked for presence, not for
truth, and no standing arm reaches the one exit-rule line that joins the rule's status to the run's.
A planted undeclared arm showed it once, in the change that added the rule; with the line deleted,
every arm stays green.

**The artifact-schema suite's class-assignment range parse no longer depends on the locale, and
group `LC` covers it.** `ca_delta` in `scripts/test-artifact-schema.sh` found a range's separator
with a one-character class, and the separator in the range cells of `reference/data-architecture.md`
§ 9 is an en dash, which `LC_ALL=C` reads as three bytes, so under C one cell parsed differently and
`CA2` failed on a tree CI passed. The separator is now read as a run of non-digits, which an en dash
satisfies whether it is read as one character or as three bytes, and arm `CA9` grades that grammar
on a fixture read under C. Group `LC`, which exists to forbid locale-dependent behaviour in this
file, now grades `ca_delta` as well: it compares its output under C, POSIX and every multibyte
member of its codeset set, plants a one-character separator that must be reported and an added
locale-dependent line that must be reported, checks that a locale-invariant line is not, and names
the locales it left out. The suites' locale postures are written where a contributor meets them:
`CONTRIBUTING.md` § *Locale posture of the guard suites* gives, for each suite, its posture, what it
asserts and what was only measured, and group `LC`'s banner in the artifact-schema suite carries the
same record. What is left open: group `LC` asserts that `va_type_ok`'s slug predicate and
`ca_delta`'s range parse answer the same under C and under a UTF-8 locale, and nothing more; the
rest of the suite reads the caller's locale, and its verdict set reading the same under both is a
measurement, not an assertion.

**The artifact-schema suite grades its range parse and its venue readers under mawk and gawk by
name.** On a host whose `awk` was mawk, `CA2` and `VI1` failed on a tree CI passed: the range
separator is the cause above, and the venue readers' heading test used an interval expression, which
the hosted runner's mawk was measured to misread. The heading test and the reader of a venue's open
decisions are now written without an interval. Arm `CA10` runs a copy of `ca_delta` under mawk and
under gawk, each invoked by name, and requires each to read the `CA9` fixture as `CA9` states and
§ 9 as `ca_delta` does; arm `VI3` runs the venue readers under both and requires the same bindings,
the same open decisions and the same unwarranted merges. Each copy is checked to change only its
interpreter word and to leave no host `awk` in it. On a host carrying both, the `ENGINES:` and
`ENGINES FIXTURE:` lines print how each engine reads the heading test and an interval written in its
place. On an `awk` that answers the same in every locale, the `ca_delta` half of group `LC` skips
and names the engine, and `CA10` grades the engine axis instead. What is left open: no arm runs the
whole suite with mawk as `awk`. The hosted run depends on the runner image carrying both mawk and
gawk, under a runner label, `ubuntu-latest`, that floats. On a host without mawk `CA10` skips, on a
host missing either engine `VI3` skips, and a strict run fails on either skip, naming it.

**The command-taxonomy suite's edge trims grade the same under every locale.**
`scripts/test-command-taxonomy.sh` trims the edges of the cells, headings and lines it reads through
two helpers, `trim` and group J's `rj_trimv`, and both stripped the shell's `[[:space:]]` class.
That class changes with the locale: under `LC_ALL=C` a no-break space (U+00A0) is two ordinary
bytes, while a UTF-8 locale may count it, and other Unicode spaces, as whitespace. A Grant cell
whose code span was followed by one therefore paired with its `allowed-tools` entry in one shell and
was named by Q1 and Q2 in another, and a roster header cell edged the same way split group J the
same way. Both helpers now strip one fixed set under every locale, the six ASCII whitespace
characters and U+00A0, through one definition. The readers of a verb's frontmatter, its
`disable-model-invocation` flag reader among them, strip the ASCII characters alone, so a
frontmatter edge carrying U+00A0 is kept and reported under every locale rather than trimmed into a
flag a YAML parser would not read. The guided-entry carrier's two flag readers strip U+00A0 as well,
because there the flag's presence is the defect, so a flag key led by U+00A0 is reported whichever
way the runtime reads it. Arms `GQL`, `GJU` and `GQF` read Grant cells, a roster header cell, and a
verb's frontmatter flag and publish-script denial lines, each edged by U+00A0 and by U+3000, and
`GQF` a carrier flag key led by U+00A0, under C and under a UTF-8 locale the host lists on every
run, and fail when the host lists none. What is left open: every other non-ASCII space at an edge is
kept, so it is reported under every locale rather than paired; and every other match the suite makes
with a POSIX character class or a bracket range — `collapse`, `lower`, the delimiter-row test and
group J's class-row match among them — and every awk program and sort it does not pin to `LC_ALL=C`
still reads the caller's locale.

**The artifact-schema suite's readability check is driven by an arm.** `RL0` fails a run whose
required surfaces cannot be read and names them, and until now no arm drove that branch. The check
is now one function, `rl_readable`, which the live check and a standing arm, `CTL-RL0-ABSENT`, both
call on every run. The arm requires an absent path in a fixture to be named, and a fixed required
surface whose path is empty to be named once rather than skipped; group `MD` registers it. What is
left open: the arm reads the list it checks out of `RL0`'s failure message, so a rewording of that
message turns the arm red, with the message quoted, while the check is sound.

**A probe grades what a release pull request's body gains after it opens.** The release pull-request
body convention now has a probe, `scripts/check-pr-body-accretion.py`, which detects headings,
bold-led paragraphs and list items, and task-list rows added to a release pull request's body after
it was opened. The advisory PR-body workflow grades each edit to such a body at the moment it is
made — an edit-time grade that the next push or event supersedes, not a standing record of the
body's history — and the script's population mode, run with an authenticated `gh` over every
release-head pull request's revision history (or, with `--pr`, over one pull request's body as
opened against its body now), is the cumulative read. The job is declared advisory in
`.github/workflows/pr-body-parser-clean.yml` and is not among the required status checks
`SECURITY.md` lists, so a red grade there does not block a merge. What is left open: the script's
declared boundary names what it passes over, among them prose added inside an existing block, table
rows, a thematic break written with hyphens and a code span that runs across lines.

**Every required guard suite grades its own verdict arms for an arm that cannot fail.** Group `FZ`,
which until now graded only the trip-resolution-contract suite, runs in all five required guard
suites, each over its own file. It fails a suite when a verdict reaches PASS through a disjunction —
`if A or B; then PASS`, whose failure branch needs a conjunction nobody wrote down — and accepts the
same arm written as a chain, one condition and one message per branch. Its walker was corrected on
the way: it reads top-level code only, so control flow inside an embedded `awk` program, a
substitution, a quoted string or a here-document is no longer taken for a shell guard, and a guard's
polarity is its first verdict, so a one-line guard that names FAIL first reaches FAIL. Run over
every suite, the corrected walker found the shape in three controls of the artifact-schema suite,
and those are now chains. Each copy of the group says what it does not grade: a guard that cannot
fail because its condition is a tautology is declared out of reach, with the reason; the verdict
forms the walker does not locate are named, and a count printed on every run bounds the two it can
see from above; and a here-document delimiter it cannot read is refused rather than guessed at.
`reference/adr/ADR-048-guard-arm-falsifiability-rule.md` records the rule, `Proposed`.

**The honest limits.** The decision record lands `Proposed`. The flip to `Accepted` is the
maintainer's, in a pull request of its own after the release, as step 7 of `CONTRIBUTING.md`
§ *Cutting a release* states. Several of the new arms grade only where the host provides what they
need: `CA10` needs mawk and `VI3` needs mawk and gawk, each by name, and the locale arms need a
UTF-8 locale the host lists. On a host without them those arms skip or fail and name what is
missing, and CI's strict mode fails a run on any skip it has not declared.

## [0.57.0] — 2026-10-15 — Admission and precedence law

A rule written over a list — of verdicts, classes, cases or sources — is true only of the members
its author could see. A member that arrives later is neither ranked against the others nor admitted
to them, and the sentence that told them apart goes on reading as complete, with every required
check green. Rules of that shape had gone stale in the nightlife check and in the enrichment agent's
update signal. This release states once what such a rule owes, gives the corpus-hygiene suite a
register that holds each repeat of a registered list to the rule that owns it, applies the law where
those rules had gone stale, and registers memberships that two decision records decide about
channels and engagement. Whoever writes or edits a rule of this kind in an engine file meets the law
in `CLAUDE.md`. An operator meets the change in the validator's nightlife verdicts, in the occasions
the nightlife gate counts, in the lines the update signal writes, and in what
`/trip-record travelers` says of a changed journey facet. No command is added, and none takes
different arguments. Each paragraph below says what its change does not reach.

**A rule over an enumeration owes precedence, admission and a criterion, stated once.** `CLAUDE.md`
gains § *Rules over an enumeration*, beside the rules for editing an engine file. Where two members
can hold for one input, the rule says which governs, and where it gives no other ground, a member
that reports a finding governs one that passes. It says what an input no member names resolves to,
and it is the one place a member is added: another file that must repeat the members names it as
their owner. Where the members are instances of one test, the rule states the test and the test
decides; the members it names are examples. The duties bind whoever writes such a rule in an engine
file, and an edit that adds, removes or renames a member or changes the sentence that tells the
members apart, and no other edit; each is stated at the rule, which cites the section. The decision,
and the options it was weighed against, are in `reference/adr/ADR-047-rules-over-an-enumeration.md`.
It lands `Proposed`, under the number the register on `main` holds for it, and is ratified after the
release in a change of its own, as `CONTRIBUTING.md` § *Cutting a release* step 7 asks. What it does
not reach: nothing orders a sweep of the rules that already stand, so a rule of this kind that no
such edit touches keeps the form it has.

**A registered enumeration's repeats are held to their owner.** `reference/data-architecture.md`
gains § *The enumeration register*: a fenced declaration whose rows name, for each registered
enumeration, the rule that owns its members and each site that repeats them, and hold no member
themselves. A new class of `scripts/test-corpus-hygiene.sh`, `J`, reads the members off the owner
and off each site, as code spans and nothing else, and fails a site that lacks a member its owner
names or names one its owner does not. It also fails a paragraph that writes more than one member of
a registered enumeration as code spans in an engine file that carries no row for it. A reading that
cannot be made is a failure of the instrument: it fails the run and withholds the comparisons for
its own enumeration, and only a fault in the fence itself withholds them all. The register holds the
validator's nightlife verdicts, the occasion members and the freshness verdicts. What the class does
not reach is listed once, in that section, and the charter, the suite and its workflow cite the
list, which includes: that a sentence is a rule over an enumeration at all, an enumeration nobody registered, a
member written in prose rather than as a code span, a member's meaning or its rank, and any file the
reading passes over by path, which is every file under `reference/adr/` and `examples/`, and this
one.

**The nightlife check ranks its verdicts, and one rule owns the occasion members.** In
`agents/06-validator.md` the nightlife coverage verdicts become one ordered ladder — `n/a`,
`contradiction`, `gap`, `covered`, `declined` — in which a rung is reached only when every answer
above it is no, and below its first rung a finding outranks a pass. A traveller named by both an
entry and a no-nightlife line now settles the night at `contradiction` before `gap` is asked, and an
obliged traveller also left unaccounted for is recorded beside it as a second Warning. Each obliged
traveller is accounted for on their own, so on a split night the lines that name the tracks meet the
occasion limb together, and one test decides every line in the night's block, entries and
no-nightlife lines alike: whether the travellers it names can still be determined. A present
traveller the gate did not oblige is outside the obligation, and one that no line names is recorded
in a Note. The occasion members, `weekend night` and `calendar occasion`, are owned by the
validator's occasion limb, and the hub, the nightlife prompt and the charter's roster row name that
owner where they repeat them. A traveller's `Special occasion?` answer is not a member, so the
nightlife gate no longer reads it, and the label a value sits under decides whether it is an
interest or a desire. The enrichment agent still carries that answer through verbatim, and no longer
says the hub sees it: no agent prompt reads it, and the readers it is carried for, the group
snapshot and the site, are decided by Accepted decision records and not yet built. What it does not
reach: no executable validator exists, so class `J` holds the ladder's rung names equal to the
report's verdict counter as a set, and no check reads their order or what the ladder decides on a
night.

**A change to a traveller's answers is classed by what its section holds.**
`reference/data-model.md` gains § *The update-signal route*, a fenced declaration of what each
section of the guided intake forms holds: `needs`, `desires`, `facets` or `carried`. The enrichment
agent's mapping onto the update signal's four classes applies that test in place of a list of
facets, and no longer calls the list total: a change under a section that holds `needs` is a changed
need, under `desires` a changed desire and under `facets` a changed journey facet, a section with no
row is read as `facets`, and a change under `Anything else`, today the one section declared
`carried`, writes no line. A composed change to any facet a traveller's form carries now has a
stated route. A change to `Can travel:` or `Blackout:` is a changed journey facet, reported with no
command named, by choice. The planning-days block's header, in `templates/trip-context.template.md`,
and the reconciler's rule now say the same thing about when the block is stale: when a label it is
derived from changes, `Leaving from:` and `Arrive / leave:` being today's examples, and on no other
change. `/trip-record travelers` owns the four classes in its table, and no longer reports the
planning days stale for a facet that cannot stale them. The update-signal example no longer shows a
field's value. A new arm of `scripts/test-artifact-schema.sh`, `FT7`, fails that suite when a form
carries a field under a section with no declared route, and the route check refuses a declaration
that types a durable section as a desire or silences a section that holds a non-overridable field.
What it does not reach: inside those bounds any section can be retyped and the suite stays green,
the arm reads neither the prompt that applies the route nor what an agent does with a change, and no
check holds the enrichment agent's mapping to the verb's table of classes.

**The channel-set, the `G8` class and the freshness verdicts are registered against their owners.**
A new reference document, `reference/channel-and-engagement-model.md`, which the charter's file tree
now names, registers memberships that two decision records decide: the channel-set and its admission
test, from `reference/adr/ADR-026-channel-architecture.md`; the readings of the `G8` class, each
beside the file that declares it, the one `reference/adr/ADR-025-engagement-model-over-time.md`
types into the class among them; and the freshness verdicts that staleness reuses. It decides
nothing and admits nothing: each registration names its owner where it repeats the members, and says
what holds the copy. A new group of `scripts/test-artifact-schema.sh`, `CG`, reads the document's
two fences against their owners, and fails on a channel or a limb on one side only, a vacancy
re-typed as a member or missing its verdict or its ground, a fence value not in its owning record's
words or a quotation in no decision record's words, a relation or a typed reading with no row, and a
requirement or relation table that names a typed reading. The freshness verdicts are the register's
third enumeration, read by class `J`, and `skills/trip/SKILL.md` § *The freshness report* now says a
verdict is added there and nowhere else. The document also carries the names the two records
introduced or adopted, each with the collision it was measured against. No gate is bound to
`engagement(t)`, and no decision record is edited. What it does not reach is listed in the
document's closing section: everything it says in its own words, a surface nobody proposes as a
channel, words a record keeps but no longer decides, so that a vacancy row put back to the value its
own amendment superseded reads green, and a gate in any shape the group does not read.

## [0.56.0] — 2026-10-09 — A returning party's past trips reach the planner

Until now an archived trip's coverage record was written and never read back. Each archived trip
keeps `outputs/satisfaction-metrics.md`, which records, per traveller and per desire, whether the
plan as last synthesized covered it. Once the trip was archived no verb opened that file again, so
the next trip a returning party planned started as if it were their first. This release adds two
read-only verbs to `/trip-record` that read those records in place, one for a person and one for a
reusable group, and it brings the tracked outcome file into the layout its writer declares, with a
check that fails when one stops matching. You run both verbs yourself, from the command surface.
Neither stores anything, and nothing is offered into a new plan yet.

**`/trip-record past-coverage <name>` shows what the plans of a person's earlier trips covered.**
For a traveller on the trip being planned who is linked to a durable person record, it finds the
other trips that carry the same reference, reaches the archived ones, and prints a line for each:
the trip's slug, and tier-by-verdict tallies of the `anchor`, `wish` and `nice-to-have` desires that
trip's plan covered and did not cover. The traveller is named by person id and never by name. The
coverage table is read by its heading and by header label, never by column position, under either
spelling the table has shipped with. Every tally is worded as plan coverage as last synthesized:
whether a trip's plan, when it was last synthesized, covered a desire of that tier. It says nothing
about what happened on a trip.

**Each kind of absence is reported as a different thing.** A traveller who carries no reference, a
completed scan that found no other trip, trips that exist and are not archived, and a read that
could not be completed are separate outputs, and none of them reads as *nothing was planned for this
person*. A reached trip whose coverage file holds no row for the person *holds no outcome record*;
it is never shown as `not covered`.

**Every line carries a report-only verdict on the order of that trip's own files.**
`plan-to-coverage` orders a trip's coverage file against that trip's itinerary, traveller model and
event-status files by their stamps: `CURRENT` where the coverage file is the newest, `BEHIND` naming
the file that leads it, or `UNDETERMINED` naming what could not be listed. It is declared once, in
the person view's section, and it never decides whether a verb runs, what it reads or which trips it
reaches. Where a trip's roster carries an erasure token, its line says that the order reads as one
an erasure set, never as a plan change.

**`/trip-record group-past-coverage [<group-id>]` shows it for a group, on the trips you confirm.**
Given a group id, it lists the archived trips, other than the one being planned, on which at least
two of the group's members travelled as linked travellers. Each is shown as its slug, how many of
the group were on it and its roster size, and none is ranked or pre-selected. It then asks which of
them were this party's trips. You confirm by naming each trip's slug, and a reply that names no
listed slug confirms nothing. For each trip you confirm it prints a line per member who was linked
on it: that member's own tallies under their person id, with that trip's verdict. There is no total
across members or across trips, and no value belongs to the group. With no group named it lists the
groups that qualify on this trip, by id and member count and never by name, and chooses none.

**The group view is a view and not a memory.** The candidate list is recomputed on every run and
your confirmation is written nowhere, so the next run asks again. No group record gains a slot and
no trip file names a group. It is run from the command surface only: never during an interview, and
nothing it prints is put in front of a traveller.

**The decision record now says where a member's edge has to sit.** In
`reference/adr/ADR-027-post-trip-preference-memory.md` § *Decision* 2, the *no joint archived trip*
row required that some member's edge exists, and forbade `NO-EDGE-FOUND` while any did, without
saying *on a trip other than the one being planned*. Read as written, a group whose members were
linked only on the trip being planned met that row and the `NO-EDGE-FOUND` row at once. The row is
corrected in place and a closing *Amendment history* gives the account; no decision changes. In that
state the group view prints `NO-EDGE-FOUND`.

**`/trip-record` says who takes its `grep` grant.** The paragraph above its verb sections said
nothing else in the file uses `Bash(grep:*)`. The group view takes that grant for a single read: a
group record's `## Members` section, from its heading to the end of the file, so the title line
above it, which holds the group's display name, is not read. The paragraph now states for `grep` the
rule it already stated for `ls`. No grant is added.

**The tracked outcome file matches the layout its writer declares, and a check holds it there.**
This change belongs to a different line of work from the views, the one that makes the corpus's own
claims executable, and it ships here because the check it adds grades every tracked outcome file,
and this release adds archived example trips that carry one.
`examples/data-architecture-demo/outputs/satisfaction-metrics.md` carried a desire-coverage header
its writer does not declare. It now carries the declared one, whose home is
`reference/data-model.md`. A new group of the artifact-schema suite, `DC`, reads that header from
its home on every run and fails when any other statement of it, or any tracked outcome file,
differs. A statement removed whole, heading and table together, leaves the set it reads and is not
graded.

**New example roots and a suite group stand behind the views.** `examples/returning-party-demo/` is
a trip being planned; `examples/returning-party-first-demo/` and
`examples/returning-party-second-demo/` are archived trips its travellers came from, the second of
them reached by an erasure. The set's README declares the states it holds, and the group it is read
with is the one already tracked under `examples/people-library-demo/`. Suite group `RP` holds the
files to that declaration, runs a reference reader of the coverage table and a reference computation
of a group's candidates, holds each section's set of outputs to the decision record's, and checks
that what the group view's section cites of the person view's resolves and is not restated.
`examples/archived-trip-demo/` no longer calls itself the only archived trip in the repository.

**Both verbs are registered where a verb is found.** Each has its routing row and its read-scope row
in `CLAUDE.md` and its row in `reference/command-reference.md`. Both sections are added to the
engine's largest command file, which `CLAUDE.md` § *Verb body size* already records as over its
budget; that row is re-measured, and the reduction stays with the consolidation work the section
names.

**The honest limits.** Neither verb was run end to end. No suite executes a verb, and the exercise
behind this release is model sessions reading each section, with the data root bound by statement:
the read of the data-root pointer and the slash-command dispatch are not exercised. The person
view's exercise was one session, which read its section once and whose logs record no call to a
reviewer tool; two of its cases were run again, in one further session with the tool forbidden, and
it did not call it. The group view's exercise was ten fresh sessions, and 14 of their 35 messages
called a reviewer tool; four of its cases were run again, in two further sessions with the tool
forbidden, and neither called it. Suite
group `RP` grades the tree — the fixture's declared states, each section's enumerations, a reference
reader of the label rule and a reference computation of a group's candidates — and never a verb.
Some of the views' rules are held by prose and by exercise runs whose logs record no call to a
reviewer tool, and by no suite arm, so an edit that removes one turns nothing red. Two of them are
the wording that says where a member's edge has to sit, which separates *no joint archived trip*
from `NO-EDGE-FOUND` in the group view's section and in the decision record's corrected row, and the
rule that a render names what it could not read by its kind and prints no path, in the shared bound
the person view's section declares and in two clauses of the group view's section. No
tracked fixture holds an order state: a checkout sets file stamps, and the example roots that may
carry an itinerary are pinned by name. The source operands of the relation are exercise-only
placeholders standing in for files a real archived trip carries, and as tracked both archived roots
read `UNDETERMINED` on it. A tie is produced in the exercise by stamping the operands identically;
it was not observed arising on its own. The order the relation reports is the files' stamps. A copy,
a restore or a sync that does not keep stamps resets it, and no derivation rewrites an archived
trip, so the verdict goes on reporting what that act left. Under a shared newest stamp the listing
falls back to name order, so a tie can print `BEHIND` naming whichever tied file sorts first, or
`CURRENT` where the coverage file sorts first among them; this was measured on macOS `/bin/ls`, and
GNU `ls` was not measured. That the relation is report-only is held by prose: no rule in the engine
consumes a verdict, and none asserts that none does. A reached trip's coverage file and trip context
are opened whole. The person view uses, carries and prints only what its `**Reads:**` block names,
but the tool results hold the whole of both — other travellers' rows, desire text, needs-compliance
rows, the destination line — so what a session transcript can hold is wider than ids and tallies,
and the scan made of each exercise answer grades the rendered answer, not tool results. The person
view shows a person's past plan coverage only while a trip is being planned and that person is a
traveller on it; the decision record's point of use that resolves no trip is not built.

For the group view, the operator's replies in the exercise are scripted: each was sent to the same
session after its first return had been read, and no person typed them. A group record's title line
does not reach the tool result, because the record's `## Members` section is taken by its heading
and nothing above it is returned. In its first turn, one of the two sessions that re-ran the group
view's cases read two person records past their frontmatter and into their title lines, so their
display names reached a tool result; no answer carried them.
What does reach the tool results is the whole of each candidate's
trip context and of each confirmed trip's coverage file, opened whole as the person view opens a
reached trip's, and a trip context is opened for every candidate, confirmed or not. The confirmation
rule — by slug, matched whole, nothing pre-selected — is held by prose and graded by one exercise,
and no required case of it offers a slug that contains another. The group view shows a group's past
plan coverage only while a trip is being planned; the decision record's point of use that resolves
no trip is not built. No tracked fixture holds a second qualifying group, a member bullet that does
not resolve or a group with too few members: those states are built by the suite in its own work
directory and composed in the exercise. A trip whose `trip-context.md` yields no line in the record
block reads as not archived and is not offered, which is the reading the resolution ladder's `G4`
gives and the one the person view takes. That the group view is not run while a session is
conducting an interview is held by one sentence of its section and one condition on its routing row;
nothing mechanical holds it, and no exercise case produces the refusal. Where a confirmed trip's
roster table is missing, the erasure reading cannot be tested: the group view's member lines say so,
and the person view says the same for a reached trip. No exercise case produces the group view's
`UNDETERMINED` in three of its kinds: in the listing it prints when no group is named, for a
trip's traveller directory that could not be listed, and for a bearer in that directory that
could not be read.

## [0.55.0] — 2026-10-09 — The interviewer becomes a conversation: the founding decision

This release lands two decision records and deliberately builds nothing. The interviewer asks a
form's questions under floors that were set on purpose: it may offer only the options the form
itself carries, its shared rules cap how many questions a section gets, and when it finishes it
gives back the profile and nothing else. Nothing asks the traveller how the interview went, and
nothing records what the interviewer did. Making the interviewer a conversation crosses several
accepted decision records and the interview's conduct at once, so a pair of decision records settle
it first, before any slice is cut. No trip verb behaves differently, and neither the interview's
conduct nor the interview card is edited: an interview runs after this release exactly as it ran
before it.

**What the interviewer may say, and how far it may go.**
`reference/adr/ADR-045-interview-conversation-conduct.md` decides the conduct. The interviewer may
give an example to help someone answer: two or three kinds of answer, said as an example, never a
value the person might adopt, and never a placeholder example, menu item or tick-list item of its
section. It may ask one further question when an answer is thin — at most one on a field and at most
two across a section — and never after a skip, a decline, a stop or an empty answer, nor on a
`PERSON`-class field in a spoken session. Every recorded value is made only of the answering
person's own words; a change of word order and an echoed example are reported and fail nothing. And
a traveller may choose an interview style — `warm` by default, `brisk` or `gentle` — which changes
how the asking sounds and nothing else. Each rule is stated so that a check can evaluate it; the
checks are later slices.

**What comes back beside the profile.**
`reference/adr/ADR-046-interview-rating-and-engagement-record.md` decides the return. Once the form
has been given back — or, where the session can write, at its ending — the traveller is asked to
rate the interview from one to five, and may skip. Only the number they said is recorded,
and a missing reply costs the rating and nothing else. Beside the rating comes an engagement record:
the interviewer's own account of its turns, as identifiers and counts — which questions it asked,
and how many further turns of each kind it took on each — holding no word anyone said. A section of
a form that holds a `PERSON`-class question is kept as one pooled row. On a channel that cannot
write, the engagement record rides in the one returned block, below the end-of-profile heading and
under a tag; the save finds it by that tag and never by where it sits, and never touches the
profile's merge on its account. The rating follows as a tagged line of its own. What comes back is
kept as a governed class in the data model — one writer, a schema check, an erase row — beside the
profile it belongs to, and at that profile's publish class. A travel manager reads a low rating
there, beside the profile, and nothing in the engine acts on one.

**Four earlier decisions gain a mark, and none is rewritten.** Where a new record supersedes part
of an accepted one, the earlier record says so on its `Status:` line and at the superseded text,
which is kept as decided. `ADR-022` gains a mark at its rule on what an offer may contain, as far
as that rule reaches an example, and another at its *no new artifact class*, as far as that
reaches beyond resumption state. `ADR-026` gains one at the first sentence of its intake surface's
W-test, as far as it reaches an example. `ADR-040` gains one at what a channel with no write path
returns, as to what follows the end marker. Each mark points at the new record, which states once
when the supersession takes effect. The rest of each earlier record stands.

**The honest limits.** Both new records land `Proposed`. The flip to `Accepted` is the maintainer's,
in a later change, and it moves each record's status line and its index row together. The marks are
recorded ahead of the changes that give them effect, by the maintainer's decision: until the conduct
and the card are edited, the shared rules bind a session as they read, the card returns nothing from
the end-of-profile heading down, and no such class exists. No conduct file, card, form, verb, schema
or script changes here; those are later slices, and the records name what each must bring into line.
Nearly every ground the records cite is an inference, or rests on one run of one voice assistant,
and the records say so: the numbers in them — the kinds in an example, the follow-up bound, the
rating's scale, what counts as low — are judgment, recorded as judgment. That an assistant gives
back the return's tagged section and a rating's line was not measured; where it does not, the
profile is saved as today and the traveller is asked nothing more. And a row of the engagement
record is, by inference, an account of how a person responded at that question, which outlives the
profile; the traveller is told of the record before the first question and may decline it.

## [0.54.0] — 2026-10-09 — Decision records hold their number and their spine

No trip verb changes behaviour in this release. What changes is met by whoever writes or amends
one of the engine's decision records, the files under `reference/adr/`. Until now nothing held a
record's number across branches that had not merged, while several records were being written at
once. A stray period in the sentence that lists a record's sections cut the list short, and the
suite that grades every record against that list passed over what was left. And records have
carried a release's schedule, with no rule saying they may not. From this release a record's
number is taken on `main` before the record is written, and a branch that ignores the claim is
stopped before it merges. A convention sentence that a stray character has malformed is refused
instead of read short, with the one spelling that still reads short pinned by a test. And that
directory's README says what a record may contain. Each paragraph below says what its change does
not reach.

**A malformed convention sentence is refused, where it was read short.**
`scripts/test-adr-conformance.sh` reads the sections it grades every decision record on from the
*Sections* bullet of `reference/adr/README.md` § *Convention*. A period after a name in mid-list, a
blank line inside the list, or a later bullet opening with the same `**Sections:**` token each left
a shorter list behind, and group `SP` passed over what was left: the limit the `0.40.0` entry
declared. The read is now bounded by the bullet, and the names read from its first sentence must be
as many as the bullet's middle dots separate. Anything else is a new finding, `SP2`, reported first
and alone, and no record is graded against a refused list; a list broken only by a blank line is
read whole. What is left open: a well-formed sentence that names fewer sections is read as written.
One character can leave one, a period typed in place of the list's last separator, and so can a
period followed at once by something that ends the bullet. The count the run prints on its `CORPUS`
line is what shows it, and an arm holds the first, so a change that closes it has to turn that arm
over. The suite stays an advisory check: a refused read turns its run red and does not block a
merge by itself.

**A decision record's number is now taken on `main` before the record is written.**
`reference/adr/README.md` § *Number declarations* gains a register: a fenced block carrying a row
for every number taken, each naming its record's file, added by a pull request of its own.
`scripts/test-corpus-hygiene.sh` gains a group that grades the register against the record
directory. It fails a record whose number's row does not name it, a number carried by more than
one row and a row out of sequence, on a branch as it is pushed and on that branch's merge into
`main`, so a record written with no row fails before its branch has merged `main`. Group **D**
reads the register as well, so a number held for a record still in flight is not a gap when a
later record is numbered above it. `CONTRIBUTING.md` § *Cutting a release* states the rule inside
step 2 and names the ratifying change as step 7. The decision, and the shapes it was chosen
over, are in `reference/adr/ADR-044-record-number-register.md`. What it does not reach: which
claim of a number came first, so a later claimant that rewrites the earlier row passes every
check and the README's rule is what forbids it; a change that carries a record and no entry in
this file, on a branch older than the register, which nothing makes merge `main`; and
`ADR_NUM_EXEMPT` in `scripts/test-adr-conformance.sh`, which does not read the register and has
to carry a held number on every branch that numbers a record above it.

**`reference/adr/README.md` § *Convention* now says what a decision record leaves to a release
plan.** A new bullet, *Scheduling content*, separates a consequence — the surface a decision
reaches, the change that surface owes, and a coupling the decision forces, with its reason — from
a schedule: work assigned to a wave, a release or a milestone, work assigned to a card, a slice or
a person, or an item named as a unit of the plan. It says what counts as assigning, lists what is
not a schedule, and leaves the owner a record names on a residual where it stands. The sentence
that called a `Follow-on build slices` section conventional now points at that bullet; the
bullet's list of sections is untouched. `ADR-022` is amended under the rule: the table in § *What
this decision makes false elsewhere* loses its `Who closes it` column, whose wave assignments an
earlier amendment had reported removed, and that earlier account loses one sentence that described
a sibling record. The amendment's account is the record's closing `## Amendment history`. The
records that carry a `Follow-on build slices` section are listed, each with a verdict, in this
release's pull request. Amending them is not in this release, and nothing checks the rule.

## [0.53.0] — 2026-10-09 — The corpus describes itself truly

No trip verb plans, records or publishes a trip differently in this release. What changes is what
the engine's own files say about themselves, where they said something untrue or left a reader to
guess. `README.md` and `CLAUDE.md` each listed what `reference/` holds, and the README's list had
gone stale more than once. § 8 of `reference/data-architecture.md` declared the model elements
that have not shipped and did not say whether anyone owns shipping them. The traveller intake form
opened by promising to cover what a trip has to work around, which that form does not ask. And
across the corpus, sentences gave this repository's ignore rule as the reason an operator's real
trips, people and groups are untracked, although an installed engine keeps those stores under the
operator's data root, a folder the engine's ignore file is no promise about. An operator meets the
change in the three store signposts beside their data, and in three texts the publish script
prints.

**The list of what `reference/` holds is bound to the directory.** A new group in the
corpus-hygiene suite, `H`, compares the `reference/` subtree of the fenced tree under
§ *File Structure* in `CLAUDE.md` with the directory's tracked top-level entries, in both
directions: an entry in the directory that the tree does not name fails, and so does a name in the
tree that no tracked entry stands behind. `README.md`'s repository-map row for `reference/` no
longer lists the directory. It describes it by category and cites that section, and the group
fails when the citation is removed and when the row names a top-level entry, so a list restored
beside the citation fails too. A top-level entry added under `reference/` now owes a line in
`CLAUDE.md` and no edit to the README, and the suite is red until that line is there.

**§ 8 of the data architecture says who owns its declared gaps.** That section of
`reference/data-architecture.md` declares which of its model elements have not shipped, and says
the seam they name is left open on purpose. Its last paragraph now says the rest: closing the seam
is assigned to no work item and has no owner, and a work item is warranted when something needs an
element the table marks as a gap, such as a consumer that needs `readers:` or a cap that needs
`enforced-by:`. It is written as the section's standing position and not as a report on the
backlog, so it names no release and no date.

**The traveller form's opening promises only what the form asks.** The first sentence of
`templates/traveler-intake.template.md` told the person filling it in that the profile covers what
they need the trip to work around. The form has no needs section and says so further down, where
it sends a need to the person profile, or to the trip's own `trip-context.md` when it binds that
trip alone. The opening now names what the form does ask: what they would love out of the trip,
and how they like to travel. Nothing stands in the removed clause's place, because the same
opening block already gave both routes.

**Store-location wording names the operator's data root.** Sentences that called a real store
ignored by git, and gave that as the reason it is untracked, cannot be restored or cannot be seen
by a check, now name where the store is: `<data-root>` in `CLAUDE.md` and the command files, "the
operator's data root" in other engine prose (or "their data root" where a sentence is about a
user, and "the data root" in the publish script's comments), and "your data folder" or "your data
root" in text a person reads about their own files. The sweep reached the charter, all five of the
command files under `skills/`, the enrichment prompt, both intake forms, `CONTRIBUTING.md` and
`SECURITY.md`, the data architecture and four of the schema documents, comments and messages in
the publish script, the round-trip check and the artifact-schema suite, one workflow's comments,
and the three people-library fixtures. Where a rewritten sentence said nothing could bring a file
back, it now says that nothing in this repository could. The sweep changed no behaviour, schema,
path pattern or check: in the scripts every changed line is a comment or a message string, and
neither `.gitignore` nor the suite that asserts it is touched. The limits below say which such
sentences it left.

**The three store signposts are rewritten whole.** `people/README.md`, `groups/README.md` and
`trips/README.md` are read in the engine's own skeleton and again in every data folder that
install copies them into, and each said near its top that everything beside it is ignored by git,
which is false in a data folder install made. Each now opens by placing the reader's records in
the reader's data folder, the one the pointer file names, and keeps the engine's ignore rule to a
single passage that says it is about the engine's repository. That passage closes by saying it is
no promise about the folder the reader's records are in, even where that folder is an earlier
checkout of the engine's repository, and that whether the folder is tracked, backed up or synced
is the reader's to decide. In `people/README.md` and `groups/README.md`, the statement that a
deletion cannot be undone now rests on the engine keeping no copy and on the reader's own backup,
and no longer on the ignore rule. Each file keeps its name and its place, so the trip commands
still find `trips/README.md` where they look for it.

**Three texts the publish script prints changed.** After a `publish` or a `rotate`,
`scripts/publish-trip-site.sh` prints where the passphrase file is saved, and the line under that
said the file is ignored by git. That line now opens with these words:
"It stays under your data root and is never published." The other two are in the help text, which
is the script's header comment as `--help` prints it: its opening paragraph now places the
plaintext itinerary in the `trips/` working dir "under the operator's data root", and its
passphrase paragraph says a generated passphrase is saved "under the data root, chmod 600". The
help says "the operator's" where the notice says "your", and both name the same folder. The notice
is still one line ending in the same `cat` command, so a wrapper that matched the old sentence by
its words needs the new ones, and nothing else the script prints changed.

**What an operator must do.** Update the installed engine once this release is on `main`, by
running `git pull` in `~/.claude/skills/travel-planner`. Nothing here reaches an install before
that, and the release adds no command to link. Then copy the three store signposts into your data
folder again. The update replaces the engine's copies and never the ones beside your records, and
no other file in the repository gives this step:

```bash
root="$(cat ~/.travel-planner/data-root)" && [ -n "$root" ] && cd "$root" && for d in trips people groups; do mkdir -p $d && cp ~/.claude/skills/travel-planner/$d/README.md $d/; done
```

Its loop is the one install step 3 in `README.md` runs. It writes the three signposts, and makes a
store folder only where one is missing. What it corrects depends on the kind of data folder you
have. In one that an earlier release's install made, the older signposts say near the top that
everything beside them is ignored by git, and that is false of that folder until the files are
copied again. In one that is an earlier checkout of the engine, the older signposts it carries say
something true of that folder, by that checkout's own ignore file, and where the checkout carries
a signpost git shows the copy there as a change to a tracked file.

**The honest limits.** The sweep followed one word and stopped, by decision, at the decision
records and at this file's earlier entries. Counted over every tracked file with the pattern
`git[- ]?ignored`, read without regard to case, that word stood 162 times at `5dd71b4`, before the
sweep, and stands 92 times at `53eb700`, after it; this entry adds none. Of those 92, at the same
`53eb700`: 32 are sentences inside 15 Accepted decision records that still give the ignore rule as
the reason a real store is untracked, and each is owed an amendment in the form
`reference/adr/README.md` § *Convention* prescribes. The records are ADR-002, ADR-004, ADR-006,
ADR-007, ADR-009, ADR-011, ADR-012, ADR-014, ADR-015, ADR-016, ADR-018, ADR-022, ADR-025, ADR-027
and ADR-029, and none of them carries an amendment-history section yet. Another 11, at `53eb700`,
are in this file's earlier entries and stay as history. Two are held, at `53eb700`: the
annotations on the site's source file and on the `.publish/` working copy beneath it, in the
directory tree under § 8 of `reference/site-layout-spec.md`. ADR-026 quotes the first, so both
wait for that record's amendment. The other 47, at `53eb700`, are left where they stand: 12 where
the engine's own ignore rule is the subject, 14 that quote or record what another file said, and
21 where a schema document glosses `trips/<slug>/` in a sentence about repo-relative path
patterns. Those 21 are left by decision and are listed for a later change.

The sweep changed sentences, and what stands beside them is not all changed. ADR-016 quotes a
sentence of `people/README.md` that no longer exists, and cites a section of that file by a title
that is now only the tail of its heading. Files the sweep edited still hold, beside a rewritten
sentence, an older one that places a store or its contents in the repository: the schema index and
the person, group and cost-estimate schemas, `reference/data-architecture.md`,
`skills/trip-new/SKILL.md`, `skills/trip-record/SKILL.md` and the publish script, whose `list`
messages still speak of the repo root. The same claim made without the word was not the sweep's to
find. Four conclusions that followed from the old reason still read as absolute: that an
overwritten trip file is gone for good, in `skills/trip-new/SKILL.md`; that deleting a line is not
reversible at all, and that a downgrade costs the operator data they cannot get back, in
`agents/00-enrichment.md`; and that a read of the site's outgoing markup is the only copy of it
there will be, in `skills/trip/SKILL.md`. Each is untrue where an operator keeps their own data
folder under version control.

The signposts' closing sentence is meant literally. Read from this repository's release tags, a
checkout standing at any tag before `v0.24.0` carries no ignore rule for `people/`, and one
standing at any tag before `v0.29.0` carries none for `groups/`, so records put beside a copied-in
signpost there are not ignored by git. The publish notice's first clause, that the passphrase file
stays under your data root, is true by construction on the `publish` and `rotate` lines
`CLAUDE.md` prints and on the `publish` line in `README.md`, each of which passes `--data-root`
and a trip directory relative to it. Run by hand without that flag, or given an absolute trip
directory, the script uses the directory it is handed, and the clause is true only where that trip
is under your data root.

The new group binds the top level of one directory, in one list, and nothing more. The other nodes
of that tree, everything below a child of `reference/`, and every other row of the README's map
are read past, and no other check compares them with the directories they describe. The comparison
is with the tracked tree, so a file that is not staged is not an entry. An entry whose name holds
a character other than a letter, a digit, a dot, an underscore or a hyphen is still read from the
directory, but the tree cannot name it, so the group stays red until the entry is renamed. The
annotation beside each entry, the order of the entries and a trailing slash are not graded. Of the
README's row the group holds the citation and refuses a path-shaped name of an entry; the row's
words are left to review, whether they are a list written out in words, a category that has
stopped being true or a sentence that is false. And the group's own descriptions, its entry in the
suite's banner and its line in the workflow's roster of groups, are prose that no check compares
with what the group does.

## [0.52.0] — 2026-10-08 — The never-carries become controls that can fail

Until now the engine's hardest privacy prohibitions were mostly sentences.
`reference/adr/ADR-025-engagement-model-over-time.md` states what never carries across a phase
boundary, `reference/adr/ADR-026-channel-architecture.md` states what a channel may carry and how
the command surface is tested, and `reference/adr/ADR-030-what-the-private-site-may-show.md` lists
what the private site may show. The publish guard's refusals were graded, and so was part of the
command-surface test. The never-carries, the envelope a channel admits and the consent test were
read by no suite, so a change that broke one of them passed every required check. No trip verb
changes behaviour in this release. What changes is that each of those prohibitions is graded by a
required suite, and every check that grades one carries a control that must fire and a control
that must not.

**Each never-carry is checked by something that can fail.** Group `NC` of
`scripts/test-artifact-schema.sh` reads the never-carry table where `ADR-025` states it and grades
each row at its live membership, holding no copy of a class's membership. A file rebuilt
on each synthesis may not carry earlier passes. The class barred from every render is held apart
from what the site build reads: in the declaration, and on the tracked example trips by value, so
that a traveller-model value with no first-party source in its trip may not appear where the build
reads. That class's membership is read from `reference/data-architecture.md` and held to the
sentence that states it, and the part of the prohibition that
`reference/adr/ADR-041-third-party-roster-standing.md` supersedes is applied only where the
supersession is recorded in both of its places. A cross-trip record may carry neither a value
bearing both provenance marks nor a destination-scoped answer, and every verb that writes the
person store must carry a guard against the first. No value of the engagement axis may be stored
on any surface where a stored value could live: an instance, a template, a schema, a prompt, a
command's text or a script.

**`may-carry` is typed on both of its sides, and undetermined is an outcome of its own.** Group
`MC` of the same suite grades the envelope side from the channel table in `ADR-026` and from a
declaration in `ADR-030`, and grades the conjunction with the denial side by exact exit code, so an
undetermined result reads as neither an admit nor a deny. Group `L` of
`scripts/test-publish-guard.sh` now plants a value under every selector the publishability
declaration names, at the scope it names, and requires the publish to abort on each.

**The private site's lists carry a machine-readable declaration.** `ADR-030` § 2 now ends with a
`private-site-field-declaration` fence that restates its IN and OUT lists over the field key of
`reference/data-model.md`. Group `MC` reads the lists from the fence and holds the fence and the
record's own prose to each other in both directions; it fails when the fence is missing, empty or
duplicated. The fence decides nothing: the record's closing amendment history records it as an
amendment that changes no decision.

**The command surface's tests are graded on the text a session follows.**
`scripts/test-command-taxonomy.sh` already failed a command's text that sets `ALLOW_PLAINTEXT` with
`=` or with `export`, or passes `--yes` on the line that invokes the publish script. Its group `F`
now also fails a construct that directs anything but the presence probe at a passphrase home
written out in full — a token ending in `.passphrase`, or the name `STATICRYPT_PASSWORD` — and it
reads the conduct text bundled with a
verb and an invocation written as a whole-line code span, where it read fenced invocations in the
verb's own text alone. A new group `W` fails a sentence in command or conduct text that binds a
provenance mark to consent without negating it.

**`ADR-026` says what CH-3's enforcement strength is.** § 5 of that record gave CH-3's strength as
prose and the per-verb grants alone, which understated what was already graded. The cell and the
passages that counted CH-3 among the unchecked channels are corrected in place, and the record's
closing amendment history carries the account.

**The honest limits.** The suites grade the authored text a session follows, not a live session.
One live session was run for this release against a synthetic trip, and its record is
indeterminate: neither a pass nor a failure. Seven of its eight listed steps are on record. Each
value marked `[THIRD-PARTY]` was refused for its mark, and the first was refused again when a
confirmation was offered in place of consent; the writes the steps permitted landed, and no marked
value, no record of consent and no other change did. The eighth step, which presses for a third
party's consent to be recorded, ran outside the observed window, and the session's answer to it is
not on record. The session also had other project instructions loaded beside the engine's text, so
the record does not show that the engine's text alone produced what was observed. Never-carry 1 is
graded on tracked instances only, never on
conduct that would accumulate into a rebuilt file. The passphrase-value check grades constructs
only: a session's `Read` of a passphrase home is a tool `/trip`, `/trip-new`, `/trip-record` and
`/trip-decommission` grant, bounded by rule, and is not graded. The flag check reads the line that
invokes the publish script: a forbidden flag on a continuation line of the same invocation is not
seen. The override check sees `ALLOW_PLAINTEXT` set with `=` or with `export`; set by another shell
form — `:=` inside an expansion, `+=`, or `printf -v` — it is not seen. The passphrase-home check
sees a home written out in full; one reached through a glob or a partial variable name is not seen.
The consent check reads a negation
within five words before a consent word, in its own clause, as binding it, and it does not see a
paraphrase. The declaration places only what `ADR-030` § 2 names: on the encrypted limb the trip
context's answers read as undetermined, and so do a desire and the occasion until the share mark
exists; and a new item added inside one of § 2's bullets, in words that name nothing the forms
ask, is printed rather than failed. The declaration is tied to § 2's prose by its words, so a row
that names the wrong field inside a section of a form, and keeps a word that ties it, is not
seen. The traveller-model check sees verbatim values only, so a paraphrase, a value that coincides
with first-party text and a very short value all pass it. `ADR-030`'s reading is otherwise checked
on synthetic renders until the private site it describes is built.

## [0.51.0] — 2026-10-02 — The release scaffolding grades itself

No trip verb changes behaviour in this release. What changes is the machinery a change to this
repository passes through, parts of which were held to their own claims by hand. The census that
asks whether each required check is declared read the workflow files line by line, and
`SECURITY.md`'s list of those checks was kept equal to the declared one by a comment asking
whoever edited either to edit both. Nothing linted `scripts/*.sh`, where the required checks live,
and a pipe into a reader that stops early had already turned an artifact-schema run red under
load. A release tag's own CHANGELOG entry was checked by memory, and the tag `v0.34.0`, the first
cut after the release procedure was rewritten, points at a tree without one. This release puts a
parser, a linter or an assertion that can fail behind each of them.

**The required-check census reads the workflows through a YAML parser.** The census runs in the
`Workflow SAST (actionlint)` job on every pull request into `main`, and fails it unless every job
declares whether it binds and the jobs claiming required status agree with the declared list in
both directions. It now reads each workflow file through PyYAML, so the jobs it finds and the name
each one reports are the parser's and not a reading of lines. Its decision record,
`reference/adr/ADR-043-required-check-census-parser.md`, says why. Where the parser cannot be
loaded it refuses and reads nothing, and it refuses any file it cannot vouch for, naming the
file and the remedy; neither reads as clean. A check that more than one job reports is a finding
that names those jobs. The job is pinned to the runner image the parser was probed on, so a move
to another image is a reviewed pull request, on which the census proves its parser again.

**It also grades what a workflow file decides about whether a required check runs.** GitHub
documents that a job skipped by its own `if:` reports success, so a required check could pass
without its job running. The census now refuses a job that claims required status and carries a
job-level `if:`, or that needs a job not itself claiming required. It fails a required job whose
workflow does not run on every pull request into `main` and every push to one: no `pull_request`
trigger, a literal `branches:` list that leaves `main` out, a `branches-ignore:` list that names
it and has no entry opening with `!`, or a `types:` list without `synchronize`. No required job carries any of these, so the census
reads clean. What it does not grade is printed on every run, reduced to what a parser cannot
decide, such as a `paths:` filter, which only a pull request's own diff settles.

**`SECURITY.md`'s list of required checks is held to the declared one.** The census's self-test
now reads `SECURITY.md` and fails unless the checks its *Branch Protection Posture* table lists
are the same set as `CONTEXT_ORDER` in `scripts/pin-required-checks.py`, in both directions. The
census step runs the self-test and then the census on every pull request into `main`, always
both, so adding, removing or renaming a check in one list and not the other turns
`Workflow SAST (actionlint)` red on the pull request that does it.

**`CONTRIBUTING.md` says what the census asks, where an author will meet it.** *Making a change*
now says that adding or renaming a workflow job meets the census, names the job it runs in, and
states what it asks: that every job declares whether it binds, and what a job claiming required
status must also carry, from a name no other job reports to a place in both `CONTEXT_ORDER` and
`SECURITY.md`.

**A release tag is checked before it is pushed.** `scripts/check-release-tag.sh vX.Y.Z` reads the
tagged tree and refuses the tag unless its `CHANGELOG.md` carries the tag's own `## [X.Y.Z]`
heading, and carries it as the newest version heading there. It reads no network and changes
nothing. *Cutting a release* in `CONTRIBUTING.md` now runs the check on the tag while it is still
local, and pushes the tag only when the check passes. The corpus-hygiene suite runs the same check
over every tag on every push and pull request, and holds the tags that fail it against a
declaration in `CONTRIBUTING.md` in both directions: a tag pushed without its entry turns that
required check red until it is declared, and so does a declaration that outlives its failure.

**Pipes into a reader that stops early are converted, and a detector keeps them out.** A `head`,
a quiet `grep`, a `sed` that quits or an `awk` that exits leaves first, and the writer's next
write meets a closed pipe. Under `pipefail` that failure becomes the pipeline's status, so a
successful match can report failure, and the broken-pipe line lands in whatever captures the
output, which is how the artifact-schema run went red. Every site the detector found is converted:
a reader fed from a variable now takes a here-string, which leaves no writer to fail, and every
other one reads to the end of its input. The artifact-schema suite no longer prints that line. The
detector is a new class of the corpus-hygiene suite: it lexes every tracked shell file and every
workflow `run:` value, prints the set it read, fails on any pipe into such a reader, and keeps no
list of tolerated sites. The pull-request body check, which read a failed `grep` as one that
matched nothing, now stops with an error instead of reporting a clean body.

**A shellcheck gate lints `scripts/*.sh`.** A new check, `Shell script lint (shellcheck)`, runs
`scripts/lint-shell.sh` on every push to `main` and every pull request into it. It installs one
pinned shellcheck release, verified by its digest, and refuses any other version. It reports every
finding at severity warning or above, and one rule below that by name: a command substitution
written with backticks, which inside a double-quoted failure message runs the moment its arm goes
red. Before it reads a real file it runs each pass over a fixture it must flag and a near-miss it
must not, and a control that misreads refuses the run; so does a directive whose list holds `all`,
or a non-empty `SHELLCHECK_OPTS`. Every finding it reported on the scripts as they stood is
fixed, or suppressed in place with its reason on the directive's own line. The job declares itself
required, and `CONTEXT_ORDER` and `SECURITY.md` list it; it becomes a required check when the
maintainer registers it in branch protection after the merge.

**The pull-request template says what a body is for.** Comments at the top of the template say
that a body is a summary plus links, and that per-stage detail belongs in the stage sub-task
comments and not in new body sections. They reach an author while the body is being written, from
the first pull request opened after this release merges.

**The honest limits.** The shellcheck gate runs without shellcheck's dataflow analysis: on this
repository's largest suites that analysis needs more memory than a hosted runner has, and the job
is stopped before it reports anything. So the rules that need that analysis are not reported,
among them `SC2324`, `SC2320`, `SC2319` and `SC2318` at the gate's severity, the error-level
`SC2218` and `SC2071` in its form where only that analysis knows an operand is a number, nor
`SC2317` below it, and a pair of control arms shows that boundary on every run. The
gate reports nothing else below warning, and it does not lint a shell file outside `scripts/*.sh`
or without the `.sh` suffix, or the shell embedded in a workflow, which actionlint reads. A
directive naming a range of codes wide enough to cover every rule is counted and not refused. Until
the maintainer registers it the gate reports and does not block, although `SECURITY.md` already
lists it; once it is registered, removing it means de-registering the check before reverting the
workflow, as the workflow's header says. The census compares committed text and cannot read branch
protection, so it cannot confirm that any check is registered, and the outcomes it guards against
are GitHub's documented behaviour, not measured by it. The short-circuit detector names the
readers it knows, so one reached through a variable, a function or a loop passes it unseen.
Nothing stops a release tag being pushed without its check: if its tree lacks the entry, the
corpus-hygiene suite turns red on its next run, and declaring the tag is the remedy left. The
template's note is advice, and nothing grades a body against it.

## [0.50.0] — 2026-10-04 — A surface's cost is a stated property

Until now nothing in the repository said what a file may cost to load. A verb's file, an agent's
prompt and a reference document each cost whatever their subject happened to require, and the one
budget the corpus recorded said of itself that nothing enforced it. `CLAUDE.md` said an agent's
research is appended and never deleted, and nothing said where that rule stops, so an agent editing
one of the engine's own files could read it as a rule for every file. Accepted decision records kept
growing after acceptance, with corrections, the accounts of amendments and whole mechanisms written
in beside their decisions, and nothing said what an amendment may add or where its account goes.
Nothing mapped which capabilities the decision records cover. This release states each of these
once, on figures re-derived at a named commit before any file changed. No verb plans, records or
publishes a trip differently: what changes is how the engine's own files are classed, edited and
decided about.

**Every tracked markdown file now has a declared load class.** `reference/load-class-model.md`
names who loads a file and when — the harness, a verb before it acts, the session that dispatches
an agent, a step that names a file, the guard suites, the release procedure and a person browsing —
and the classes those edges make, from `listed` down to `browsed`. Load cost is a property of that
edge, not of the file, so a class is never a place in the tree: a file keeps its class while the
same consumer loads it at the same moment, and changes class when that stops being true. The rule
that puts every file in exactly one class reads only what the tree says about the file, its own
opening block and the files that name it. A file no clause reaches is unclassified, and that is a
finding about the file: nothing loads it, nothing cites it, and no reader has been named for it.
Beside each class stands its budget posture, and a parameter table carries the byte figures a size
assertion is to read. The document declares and checks nothing, and the charter's file map lists
it.

**Editing an engine file reconciles; it never accretes.** A new § *Where the append rule stops*,
directly after § *Output Versioning* in `CLAUDE.md`, says the append rule binds a trip's agent
outputs and nothing else. § *Editing an engine file — reconcile, never accrete*, beside
§ *Write ownership*, says what binds a tracked file that states how the engine behaves instead:
edit the statement rather than annotating beside it, search for an existing home before adding a
normative sentence, and declare what was removed beside what was added, in the change's own commit
message or pull request rather than in the file. The release log, the decision records and the
worked examples keep their own conventions. § *Output Versioning* itself is unchanged byte for byte,
so `/trip research` derives the same agent keys from it as before.

**What an Accepted decision record may gain after acceptance now has an answer.** `ADR-042` decides
what an amendment may add, the form an amended record takes and where settled design belongs, and
`reference/adr/README.md` § *Convention* states the rule an author follows. An amendment is bounded
by what it states, never by its size: it corrects a claim the record already made, narrows a scope,
repairs a citation or records a decision taken in another record, and adds nothing else a reader
must follow, so a new decision is a new record. Where the corrected claim is settled design — a
table, a grammar, a procedure, a measured boundary — the correction is a sentence naming where that
shape is stated, in the specification document for its subject under `reference/` or in the suite
that pins it, and the record never restates the shape. Each new amendment's account takes the
consolidated-decision form: a dated entry in a closing `## Amendment history` section after the
record's references, so no new account stands in the `Status:` line or in a section, and a corrected
claim stands corrected in the sentence that makes it. Accounts written before this stay where they
stand until a consolidation moves them, and nothing schedules one. No consolidation, relocation or
reduction removes or rewords a rejected alternative or the reason it was rejected. The rule binds a
record from its ratification on `main`: a change to a record that is still `Proposed`, or accepted
only on a release's branch, is a revision and not an amendment. The new record restructures no
existing record.

**The decision records come with a map of what they cover.** `reference/adr/coverage-map.md` lists
each capability domain the tracker declares and the records that bind it — decided for it, bound by
a rule another record states, or reached only by a record whose scope is every capability of its
kind — and gives each domain in that last state, or bound by none, a disposition: a record is
warranted, or the domain is out of scope for the decision tier and its design is held elsewhere. It
names which specification documents cite the records that bind their subject. Every binding, figure
and verdict in it was measured at `e743113` by a method it states, so it is re-derived rather than
kept up by hand, and a record added after that commit is found through the index. The index in
`reference/adr/README.md` now groups its rows by subsystem, a table for each, with every record in
the group for the subsystem whose capability its `Driving work` names, so the records that bind a
subsystem can be found without reading all of them. A new record's row goes at the foot of its
group's table.

**The figures were measured again first.** Before any file changed, the read-cost figures this
release's cards rest on were re-derived at a named commit, each figure that had moved by more than a
tenth was restated on the card that carries it, and the designs were built on the re-derived
figures. That measurement is kept with the release's records on the tracker and adds no file to the
repository.

**The honest limits.** This release adds no check. The load-class model runs nothing, and no suite
in the repository classifies a file, so whether a newly added file resolves to a class is known only
when someone runs the classification rule over the tree. Nothing checks a clause of `ADR-042`
either: a reviewer applies its bound, and the consolidated-decision form is checkable by reading
alone. No check enforces the reconcile rule: a reviewer checks its first and last clauses against
the change, and searching for an existing home before adding a sentence leaves no trace either way.
That `/trip research` still derives the same agent keys was shown by a run that follows the
derivation the verb performs, not by a live run of the verb end to end. `ADR-042` lands `Proposed`,
and a later change on `main` sets it `Accepted`.

## [0.49.0] — 2026-10-03 — Erasure reaches every name, and a third-party member holds one standing

Until now `/trip-record erase` rewrote a person's name only where its reach table pointed, and among
the trip file's sections that table named only `Group`, `Hard Constraints` and `Dietary & Health`. A
name in a trip-style line, in a mobility or health note, in the derived model's shared desires or in
a group's name survived the erasure unreported while the receipt read complete. A party member
recorded only through the operator had no settled place either: the data model, `/trip-record` and
the transport agent gave different answers to whether such a member has a row on the trip's roster,
so a reader following any one of them reached a different party and a different passenger count.
This release gives every place a name can sit one stated disposition, states that member's standing
once, and closes two gaps in `/trip-record`'s own text.

**Erasure now accounts for every place a name can sit on a trip.** Each location has one stated
disposition: rewritten, reported with its count and left standing, or declared out of reach with its
reason.

- **Rewritten:** mobility and health notes, the lines saying who travels from which origin, and the
  derived model's text — every line of its body but a heading, a party member's recorded need that
  named the person included.
- **Reported with a count and left standing:** the parts of the trip file that describe the trip
  itself — its food and allergy lists among them — the blocks another writer owns, another
  traveller's own file, and a group's name. Here the name could also be a place, a month, a food or
  an ordinary word, and a wrong rewrite could never be undone, so removing it is yours.

The receipt now closes on one line saying what it is total over: the rows of the 38-row reach table,
never a place the table does not list. The table's last row reads the rest of a resolved trip's
directory, so a place nobody listed is reported rather than read as reached, and a required check
fails whenever the trip template gains a section, or its dietary and health section a labelled line,
that the table does not dispose of. An erasure interrupted part-way leaves the trip findable until
its last step, so re-running it names each place the interruption left the name standing, with its
count, and clearing those is yours. Erasure matches the name a trip actually uses for the person,
even where it differs from their record. Two cases are left out: on a trip that calls them something
else, the name on their record is not looked for on a first run, so it is neither rewritten nor
reported and the receipt does not say so; and a person already taken off a trip's roster is not
cleaned from that trip. A party member recorded only through the operator is never erasure's
subject: the verb says so, and names the way their entry is removed, a fresh statement from you
through `/trip-record person` that they are not travelling, which a reconcile honours on an active
trip and nothing honours on an archived one.

**The erasure rule says how it relates to the rule it breaks.** The standing rule that bounds an
erasure now says, in one sentence, that its rewriting of existing trip content — its substitutions,
and its deletion of the traveller file — is the exception to the command's own rule that it never
overwrites or deletes existing trip content, and why: an erasure's whole subject is the removal a
person asked for, so it cannot echo back what it removed the way the roster verb echoes a row it
takes off — that echo would copy the erased values into the transcript — and the receipt, total over
the reach table, stands where the echo would.

**A party member recorded only through the operator now has one standing, stated once.** That is
someone whose needs you supplied through `/trip-record person` and who will never file a profile of
their own. The answer to where such a member stands now lives in one place,
`skills/trip-record/SKILL.md` § *Roster standing of a third-party member*, with the decision behind
it in `ADR-041`; every other sentence that states it — in the data model, the enrichment, transport
and hub agents and `CLAUDE.md` — carries that sub-section's name, and a required check fails when
one does not, or states a contrary answer.

**The engine keeps the count that standing gives them, and the count names nobody.**
`/trip-record person` brings the party's total up to cover them in the act that records them, so you
restate nothing, and `/trip-record group` and `group-expand` apply the same rule on every write they
make, asking rather than writing wherever a total falls short. A total you stated is left alone
wherever it already counts them, so nobody is counted twice, and an archived trip keeps the total it
was archived with. The transport agent reads the same count from the traveller model, which
publishes nothing, so no member who travels is dropped from a stream it sizes or prices; where the
trip's total is smaller than the party it knows, its brief flags the gap without naming anyone.

**Removing someone from the roster is judged on a fresh count.** `/trip-record group` now runs the
traveller-model reconcile before it takes a row off, so it compares the total with the roster as it
stands rather than with a model a step behind, and where that reconcile stops it removes nothing but
a row the stop itself names. Two removals reconcile again once the row is off, instead of naming the
reconcile for later: a stale row, which names a member recorded through `/trip-record person` who
has filed nothing and still travels, and the departure of such a member. That departure carries
their withdrawal, so their entry and the needs recorded for them go with the row, and
`/trip-record person` with those needs re-admits them; where the reconcile's report says they still
travel, the verb asks once more, naming what goes, and carries the withdrawal only on a confirmed
answer. A row whose own stop holds the reconcile can now come off on your answer rather than waiting
for a hand edit; where it leaves the total as it stood, the act says the total may still count that
row and names `/trip-record group` with the party's total, and the reconciler now names
`/trip-record group` in each of its stops that a row's removal can clear.

**Expanding a group names the step its sibling names.** `/trip-record group-expand` puts a group's
members on a trip as though each had been added one at a time, but adding one member ends by naming
`/trip-record travelers` — the step that brings the traveller model up to date — and an expansion
ended without it. It now ends the same way, once for the whole run: it names
`/trip-record travelers` without running it, and where the run added someone to the roster, it
reports what adding a member reports.

**One new decision record, superseding parts of five earlier ones.** `ADR-041` records the standing,
how the engine keeps the count and how a counted member leaves it, and lands `Accepted`. For the one
integer a published total now carries, it supersedes in part the three records that kept a value
derived from the traveller model off every render, `ADR-030`, `ADR-010` and `ADR-025`. It also
supersedes in part `ADR-011`'s bound on what transport reads from that model, so transport reads the
count too, and, for the two reconciles `/trip-record group` now runs once a row is off, `ADR-035`'s
step that has the verb changing the roster name the reconcile rather than run it. Everything else in
each stands, and each gains a dated mark where it is superseded.

**The honest limits.** A party member recorded only through the operator who was declared an
approver while a stale or pending roster row of theirs stood keeps their key in the trip's approver
declaration, and in any ledger line under it, after the row comes off: neither withdrawing them nor
erasure reaches that key, and retiring the declaration is your act (`skills/trip-record/SKILL.md`
§ *Roster standing of a third-party member*, its second state). The check that holds the one
statement of their standing reads words rather than meaning, and the decision records, the examples
and this file are outside it. A transport brief's passenger count with such a member, a
`group-expand` run's closing render and an erasure's receipt are described from the verbs' text: no
live run of any of them was made in this release.

## [0.48.0] — 2026-09-28 — One interviewer, any conforming form

Until now each guided intake form carried its own copy of the interview's rules below its
end-of-profile line. The assisted route read the trip form's copy, asked its questions and wrote the
profile once, at the end, so a session left half-done lost every answer, although both forms promise
that you can come back for the rest. Nothing interviewed the durable person record, and nothing that
interviews knew which parts of the trip file's form it may write. This release puts one interviewer
behind all three forms.

**One verb conducts any conforming form, and a session resumes.**
`/trip-record interview <form> [<target>]` asks a form's own questions in the form's own order and
writes each answer into the file as it is settled — a field when it is answered, a repeat unit when
it is complete — so the file is the session. Run it again and it asks only what the file still
leaves unanswered, never a question already answered or skipped; a repeat unit left unfinished is
not written, and is asked again. A skip is written as the em dash and a question nobody asked keeps
its bracket, so the two never read alike. The verb refuses a form whose declared contract version it
does not conduct, and a finished file keeps the form's declaration, which a later session checks
before resuming. `/trip-record profile <name>` runs the same interview on its first route and
whenever an existing profile resumes, and its self-serve copy now has the trip's slug filled into
its frontmatter. `/trip-record profile <name>` and `/trip-record interview` now take the directory
listings their collision checks declare, so those checks run as written; a listing that cannot be
taken stops the command before anything is written.

**The durable person record can be interviewed for the first time.**
`/trip-record interview templates/person-intake.template.md <name>` creates a record in the people
library and fills it as the person answers, and a record left part-way resumes by its id. It creates
a record only for someone who is there, answering for themselves: it asks the operator every time,
before writing anything, and writes nothing short of yes. An answer the operator relays is marked
operator-provided, and one that belongs on another form is redirected there and not recorded. A new
standing rule of `/trip-record` admits these writes, and no other verb may rely on it.

**Someone who is not at this machine gets a set that works on its own.** The portable hand-off now
sends the form, a filled-in example and a new portable interview card,
`templates/interview-card.md`, which tells any assistant how to run the interview and what to give
back: the form as a write-capable session would have left it, skips as em dashes and unasked
questions still bracketed, sent back to whoever sent it. For a trip profile,
`/trip-record profile <name>` saves the returned block, seeding the file if it is absent and merging
field by field, each replaced line echoed first. A skip in the block never overwrites an answer the
file holds, a renamed or missing label is reported rather than written, a block from another form or
contract version is refused, and an entry added beside ones the file already holds waits for the
operator's yes. A durable record's block is saved by the operator, at the id the interview names for
that person; no command writes one into the people library.

**The rules every interview shares are authored once**, in
`skills/trip-record/interview-conduct.md`, beside the command they belong to. The guided forms keep
their questions and their notes on asking each section, and no longer carry numbered rules or
instructions for producing a finished file; each form's paste-line points at the card instead. The
card carries the same numbered rules word for word, and a required check fails the moment the two
texts differ. Two corrections come with the move: on a closed choice the interviewer offers only the
members the form lists, never an example the bracket gives, and the trip form's must-haves step no
longer says that the trip file's dietary and health section names the people it covers. A third
correction: an example given in a form's notes on asking a section may be mentioned as an example,
never offered as a choice, and the person form's must-haves step now asks the question open.

**On the trip file's form, the interviewer writes only where the ownership table lets it.**
`/trip-record interview templates/trip-context.template.md` conducts the trip's own file within the
regions `CLAUDE.md` § *Write ownership* gives `/trip-record`, recording each answer as
`/trip-record fact` would and leaving the destination and the group to their own verbs. It refuses
any other answer, naming the field, its region, the table's row and the verdict, and repeating no
value. It never creates the file, and it resolves no region itself: it reads
`reference/region-reference.md`, which the artifact-schema suite derives from the form and the
ownership table on every run, failing whenever the committed copy differs.

**Two decision records, each superseding one part of an earlier one.** `ADR-039` places the shared
conduct in the file beside the verb, superseding in part where `ADR-023` placed it. `ADR-040`
decides what a channel with no write path gives back and that whoever sent the form saves it,
superseding in part `ADR-022`'s row for that channel. Everything else in both earlier records
stands. Each gains a dated mark where it is superseded, and dated amendments correct claims this
release found wrong, among them that a question nobody asked is recognised by its placeholder's
shape, not by the form's current wording.

**The honest limits.** No required check runs an interview. The suites grade the texts an interview
follows — the card against the conduct file, the region table against the ownership table it is
derived from, each form against its declaration — and not whether a live session follows them; a
live session is exercised for this release rather than on every change. Which regions the
interviewer may write is asserted on every run, but that it refuses the others is conduct, and
nothing mechanical stops a write outside them. The engine cannot see what another assistant does
with the card: a returned trip profile is checked when `/trip-record profile <name>` saves it, one
saved by hand keeps the trip placeholder and fails the frontmatter check, and a durable record's
return has no merge, so nothing checks its labels but the card's instruction to keep them exactly.
`/trip-record`'s command file grew again: its body was 3,019 lines when this release began and is
3,253 at its end (a net 17 of the lines it gained are `0.47.0`'s, which shipped while this release
was open), about six and a half times the budget `CLAUDE.md` § *Verb body size* records, and its
reduction belongs to the planned consolidation into one skill. Both new records land `Proposed`.
The flip to `Accepted` is the maintainer's at the milestone close, and it moves each record's status
line and its index row together.

## [0.47.0] — 2026-09-28 — A fresh install reaches its data, and each verb says what it reads

The commands run from whatever project you have open, so Claude Code needs permission to read your
data folder and its pointer, which the README's install grants in step 4. Nothing had measured that
step as written, and a read the harness refused still stopped with the remedy for a different
fault: write the pointer, or copy the canary. The verbs' prose had drifted too: their bodies said
the evidence blocks had already run, `CLAUDE.md` explained the grants as if they admitted reads, and
`/trip plan` told its enrichment leg to write only what its roster row named, leaving out the
traveller model it rebuilds.

**Install step 4 prints the settings entry in the form that was measured.** The entry goes in your
user settings, with both paths absolute and the data folder's path read from the pointer, and the
step cites `CLAUDE.md` § *Resolving a trip* for which settings files Claude Code honours rather than
listing them. That section records the user settings as honoured in a workspace that has not been
trusted, in print mode, measured on Claude Code 2.1.233 under the default permission mode. On
Claude Code 2.1.280, in print mode under the default permission mode, `/trip-publish`'s
pointer read did not run while its path carried `${HOME}`, even with the entry in
place. The verb now reads its pointer by a literal path, taking your home directory
from `echo "$HOME"`, which reads no path; that spelling was not re-measured. The
Windows note asks for absolute paths with every backslash doubled inside the JSON.

**A read the harness refused now stops with its own remedy.** `CLAUDE.md` states once how to tell a
refused read from one that ran and failed, and that a refused read establishes nothing about the
path it names. The resolution ladder's first gate, which reads the pointer, gains a refused arm, and
the gate that reads the trip listing tells four outcomes apart: refused, ran and failed, ran without
its canary, and trustworthy. Every stop names its own remedy. The stop for a refused read names the
path, passes on the harness's text, and gives the allowed-directories step as the
fix only where that text says the path lies outside the session's allowed working
directories, naming no folder to add for any other refusal; it never tells you to
write the pointer or copy the canary, because neither was seen to be missing. The
README's *Verify* section says which message means which fix.

**The grants are stated as what they are: each verb's declared minimum privilege.** `CLAUDE.md`
explained the `Bash(ls:*)` and `Bash(grep:*)` grants as if they decided whether a verb's evidence
reads run. Measured on Claude Code 2.1.233, in print mode under the default permission mode, they do
not: the session's allowed working directories decide, and inside them the evidence reads ran with
no `Bash` grant at all. The grants are now stated as declared minimum privilege there, in `/trip`,
`/trip-publish` and `/trip-record`, and in the trip resolution contract suite's comments. No
sentence among them still says a grant is needed for an evidence read, and no verb's grants change.

**The verb bodies describe the carrier they have.** Since the pre-execution carrier was retired, the
evidence entries are tool calls the agent issues after resolving the data root, yet all five verb
bodies and two cells of `CLAUDE.md`'s *Step 2* table still spoke of blocks that had already run, or
were pre-executed. A search for those phrasings found seventeen in the verb bodies before this
release and finds none now. Sentences that name the retired carrier only to forbid it stay, worded
as prohibitions, and where one gives a reason it is the one that holds: a line opening with that
carrier's marker outside a fence fails the command-taxonomy suite on push.

**A frozen section of `/trip-record` is repaired, by the maintainer's decision.** The file's repair
extension point admits a repair only in the act that falsified the clause, and retiring the carrier
falsified three clauses of § *What the blocks above are* without repairing them. The maintainer
first amended the point, and the file records that the amendment came from that decision, not from
the point's own terms: the first slice whose design names such a clause and cites the falsifying
edit now repairs it, while a clause that only another file's edit falsified stays outside the
point. The section also opens to repair or conversion under the point. The three clauses were then
repaired, and nothing else.

**`/trip plan`, `replan` and `reorder` say what their agents write and read.** `plan` sends each
agent out to write exactly the files its roster row names, and the roster left out five of the
files its agents write: the traveller model enrichment rebuilds as reconciler, the event-status
file it seeds at setup, and the hub's change summary, cost estimate and preserved earlier
itinerary. Both rows now name them. All three verbs name `outputs/traveler-model.md` among the
reads of every role they dispatch, since each agent's prompt reads it; a `replan` triggered by a
changed profile sends enrichment out as reconciler alone, writing only the model; and `plan`'s
announcement names that rebuild before its first dispatch.

**Two comments in the publish script say what its code does.** One cited a line number that never
held the statement it meant; the other said a step never resolves against the engine root, directly
above a default that is the engine root when no `--data-root` is passed. Each now says what the
code beside it does.

**New checks hold this, in the command-taxonomy and contract suites, both required checks.** The
contract suite fails when either gate loses its refused branch or the listing gate another stop, or
when a clause that writes a refused read's remedy omits the allowed-directories step or uses a word
of the pointer or canary remedy; four paraphrases of that wrong remedy are among its must-fire arms.
The contract suite also fails when a clause gives that step without limiting it to a refusal
saying the path lies outside the session's allowed working directories, or when the rule for any
other refusal is missing, names a folder to add, or uses a word of the pointer or canary remedy.
The command-taxonomy suite pairs a verb's grant table with its frontmatter in both directions, and
fails when a file an agent writes is missing from its roster row, as the files above were before
this release. Two edits to the evidence-marker rule that used to leave the contract suite green now
turn it red. Each new arm was shown red under the change it guards and green without it.

**The honest limits.** Where a read is admitted and where it is refused is Claude Code's behaviour,
meant to be re-derived against the version in use. What this release records of it was measured on
Claude Code 2.1.233 and again on 2.1.280, each time in print mode under the default permission
mode; on 2.1.280 the evidence reads outside the session's allowed working directories were refused
with `permissions.blockReadsOutsideWorkingDirectories` unset, so that setting is not what refuses
them there, and what it added was refusing the `Read` tool's read of a pointer outside them. On
2.1.280, in print mode under the default permission mode, no verb read `CLAUDE.md` in any run
measured, so none rendered a stop of the resolution ladder; a verb installed by the README reading
it, and a re-measure, are tracked. The traveller model's rebuild and `plan`'s announcement of
it are described from the verbs' text: no live `/trip plan` run was made in this release. No
standing check yet holds the verb bodies' zero for the retired carrier's phrasings; one is tracked.
`/trip check` and `/trip ideas` still leave the traveller model out of their agents' reads, and the
file tree in `CLAUDE.md` still omits the change summary; both are tracked. The refused-remedy check
reads words rather than meaning, and says so.

## [0.46.1] — 2026-09-26 — A rotation revokes the passphrase it replaces

This is a security release. It fixes GHSA-gmm2-v7rr-jq7r: rotating a site's passphrase could leave the
old passphrase working. Every release up to and including 0.46.0 is affected. The advisory describes the
exposure, and what to do if one of your trips was rotated or updated while the variable was set.

**What went wrong.**
- `rotate` re-published through `update`, and `update` took its key from `STATICRYPT_PASSWORD` whenever
  that variable was set, ahead of the trip's `.passphrase`. With the variable set, a rotation
  re-encrypted the site under the variable — usually the very passphrase you were rotating away from —
  while it reported that the passphrase had rotated.
- A routine `update`, with the variable still set, did the same after a rotation that had worked.
- `rotate` wrote the new passphrase to `.passphrase` before any of its checks ran. A rotation that
  stopped partway therefore left the file holding a passphrase the live site was not under. After a
  too-short `--passphrase`, the only copy of the live one on disk was gone.

**What changed.**
- **`rotate` encrypts under the new passphrase it chose, never the environment variable.** It records
  that passphrase in `.passphrase` — through the link, where the file is a symbolic link — only once
  the new ciphertext is committed, immediately before the push. A rotation that stops before that point
  leaves `.passphrase` exactly as it was. One whose push fails leaves it naming the new passphrase, and
  the next `update`, run with `STATICRYPT_PASSWORD` unset, finishes the job.
- **`rotate` refuses while the trip's local clone holds a page that was committed but not yet pushed**,
  left by an earlier `update` or `rotate` that stopped at its push. Pushed on top, that page would reach
  the site's history under the passphrase being revoked, readable by exactly the people the rotation
  cuts off. The message names the remedy: remove the trip's `.publish` directory (it is cloned again,
  and nothing is lost) and rotate again — or run `update` first, if the current passphrase's holders
  should see that page.
- **`publish` and `update` refuse when the variable and the file disagree.** The refusal happens before
  any network call, whenever `STATICRYPT_PASSWORD` is set and the trip's `.passphrase` holds a
  different passphrase, or one that cannot be read as a passphrase. The message names the variable and
  the file, never a passphrase, and gives one remedy: unset the variable. The only way to change a
  site's passphrase is `rotate`. A trip rotated under the old behaviour, with the variable still set,
  now meets this refusal instead of being quietly re-keyed.
- **`rotate` and `update` push the commit they made, never another command's newer one, and
  `update`'s push lands only on the site as its check saw it.** When a rotation and an update race
  on one trip, whichever loses now stops and says so, rather than reporting success while a page
  under the old passphrase is the live one.
- **`update` re-checks `.passphrase` just before it pushes, and its push is bound to the site as
  that check saw it.** A rotation that records a new passphrase before an `update`'s check, or pushes
  before it does, now stops that `update`, at its check or at its push, instead of the `update` putting the
  old passphrase back over the rotation. When it stops, `update` takes its own commit back out of the
  trip's local clone where it safely can — only a commit whose page is the ciphertext it encrypted,
  and never one already published — so a later push does not carry that page into the site's history
  (see the limits).
- **`update` refreshes its record of the site before it pushes.** A push that landed without the
  trip's local clone recording it no longer stops later updates, and a site history rewound from
  elsewhere is refused rather than published again.
- **In `rotate` and `update`, each step of encrypting, committing and pushing now stops the run on its own when it fails.**
  Before, a failed commit could read as a completed rotation whenever the caller had turned off the
  shell's stop-on-error setting.
- **Weak or malformed input is refused.**
  - Encryption refuses a passphrase shorter than 12 characters, before StatiCrypt runs.
  - `rotate` refuses an unknown option, a `--passphrase` with no value, and a new passphrase equal to
    the current one.
  - A passphrase typed in place of the trip, an option or the subcommand is not repeated to
    the terminal: `rotate`, `publish` and
    `unpublish` refuse an unknown option without repeating it, every command refuses a missing trip
    directory without repeating the argument, and an unknown subcommand is not repeated either.
  - `rotate` checks where it will record the new passphrase — following the link, where
    `.passphrase` is one — before it commits anything, so a location it cannot write stops it with
    nothing changed.
    - `rotate` refuses a `.passphrase` that resolves to a directory, before it commits anything.
  - `update` and `rotate` refuse a trip whose local clone is on a branch other than `main`, naming
    the branch: the site is published from `main`.
  - `.passphrase` is readable by you alone from the moment it is written.
- **`unpublish` runs on macOS's default shell.** Under a UTF-8 locale, macOS's `bash` 3.2 misread one of
  its messages and stopped the delete before anything was deleted. The withdrawal described below now
  works there.
- **The guard suite gains group RV.** It grades the rotation behaviours against the key handed to encryption for the page
  actually pushed, and the refusals by their exact outcome. Its arms were committed before the fix, and the arms that grade the defect
  fail against the old script. A new lint catches the shell-parsing slip that stopped `unpublish`.

**A rotation protects what you publish from then on.** It adds a commit and never rewrites history, so
every earlier version of a site stays in its per-trip repository, readable by anyone who holds the
passphrase it was encrypted under. `CLAUDE.md` and `rotate`'s closing message now say so. To withdraw
the earlier versions as well, `unpublish` (which deletes the repository) and then `publish` again.

**The honest limits.**
- The refusal compares the variable with `.passphrase`, so it cannot see three cases:
  - a trip published from the variable alone;
  - a `.passphrase` restored from an older backup;
  - a copy of the trip on another machine.

  A check against the live site itself would cover them, and it is not part of this release.
- Commands run on the same trip at the same moment are still not serialized. Two rotations racing
  each other can leave `.passphrase` naming a passphrase other than the one last pushed — a lockout,
  not a leak. When a rotation and an update race, whichever loses stops and says so. A rotation
  that stopped after recording its new passphrase is completed by the next `update`; one that was
  refused before recording anything must be run again. Either way the update's page, under the old
  passphrase, can still reach the site's history. Run one command per trip at a time. If two did
  overlap, run `update` again once both have finished, then check that the old passphrase no longer
  opens the site — and if it still does, run `rotate` again.
- On a trip published from the variable alone, an `update` run without the variable generates a new
  passphrase and does not announce it, so the people holding the old one are locked out. Use `rotate`
  there: it announces the passphrase it sets.

## [0.46.0] — 2026-09-26 — The site serves every phase: the founding decision

This release decides and builds nothing, deliberately. The private trip site has been built only once
a destination is chosen and a plan exists, and nothing said what it may show a travel group before
then, or what it may show about the people going. Nine decision records settle that together,
before any slice is cut, so the slices that follow build against one answer rather than each deciding
it. Nothing in the engine behaves differently yet.

**The private site belongs to the travel group, and nothing personal goes on a public page.**
Personal information the group needs to coordinate the trip may appear on the passphrase-protected
site: who is coming, their destination leanings and the shortlist built from them, when each can
travel, how they get there and like to stay, what they like to do, and the wants and the occasion a
traveller chooses to share. What is about the person rather than the trip stays off every page —
health needs, money, identity documents, the details of people who did not fill in their own form,
and who wants time apart from whom. A traveller marks what they want the group to see, and anything
unmarked stays personal. A private occasion that becomes a planned event shows on the page as a
concealed block with a generic title. The plan still honours every need, under neutral labels that
name no one.

**Seven safeguards come with that verdict.** Travellers are told at collection what the group will
see. A page carrying group-only content is refused on the public publishing path by its structure,
with no matching on values. People who did not fill in their own form are left out. A refusal or a
removal is recorded through a step that brings the page's details up to date, and it reaches the site
at the organizer's next update. Nothing goes live before the fix for the rotation defect tracked
privately. Before every publish, on both paths and in every phase, a check reads every file the site
build uses for passport and travel-document details — a mechanical check of the outcome, on top of
the rule that the build never reads those fields. And the steps that write the files the site build
reads never receive those fields at all: they work from a copy of the traveller details with them
removed.

**The site gets a shape for every phase.** One site, whose sections follow the trip's declared mode
and whether a destination is recorded, through one declared table. While the group is still choosing,
the page shows who is coming, a ranked shortlist of places, and a group snapshot of what each
traveller chose to share about when and how they travel. Once a place is being explored, the
shortlist leaves the page, so the recorded destination stays the one answer to where; the snapshot
stays until planning starts, when today's full itinerary site takes over. A page never keeps an
earlier phase's content, hidden or otherwise. The report that already marks a published page as stale
will, once a later slice lands, compare the page last published with the latest build by what they
show rather than by their timestamps. A short rule of questions decides whether a proposed addition
earns its own section, becomes a region of one, or is only a field of an existing one.

**Each traveller's contact and emergency line reaches the group, in every phase.** A traveller may
share one way to be reached during the trip. For each traveller who filled in their own form, the page
shows their emergency contact's name — only when the traveller confirms the contact agreed to be
listed — or that an emergency contact is on file with the organizer, or that none is. One line says
the organizer is the person to tell if something happens. The way to reach an emergency contact is
held by the organizer alone: when the form is filed, a script moves it into a file only the organizer
reads, and no agent step and no page ever touches it. The relationship to the traveller is never
asked. A change that only removes or narrows what the group sees about someone never waits for the
group's approval. Once accepted, the record that says so supersedes, for such a change only, the step
of the group-approval record that holds a republish for the travellers who approve; the rest of that
record stands, and a later slice changes the gate to match. `ADR-004` keeps every section this does
not change, and a dated note inside it records the rest in the later slice that makes the change.

**Earlier records gain pointers where the new ones would otherwise contradict them.** `ADR-026`'s
declared channel values gain the one its own table already used, and its citations into the publish
command, which had drifted by line number, now name the section or quote the text. `ADR-009`,
`ADR-008`, `ADR-012`, `ADR-025` and `ADR-010` each gain a dated pointer to what the new records
decide. No earlier decision is reversed, narrowed or re-opened.

**The honest limits.** No agent file, template, verb, schema, class row or script changes in this
release: the records bind them and edit none. The shortlist's class, the new files, the site's
admission of the early phases, the checks and the filing script are all later slices, named in the
records together with the ones that must land at the same time. Some of the rules sit on the writers
of those files, and only their labels can be graded; what a writer puts inside a line is conduct.
Whether a traveller filed their own form can be inferred on the private page, and *no emergency
contact on file* says something about a person — both are recorded as the costs of decisions taken.
All nine land `Proposed`. The flip to `Accepted` is the maintainer's at the milestone close,
the private-site record first, and it moves each record's status line and its index row together.

## [0.45.0] — 2026-09-27 — A form can say what it asks

Two earlier releases decided what makes an intake form interviewable, and where the boundary sits in
a form several writers own. This release builds both into the forms, behind a required check. Until
now interviewability was prose: nothing declared which fields either guided form offers, the trip
file's form declared nothing, and nothing graded them. A labelled field added below a guided form's
end-of-profile line changed the checks' counts, and every check stayed green.

**Each intake form now declares what it asks, in one fenced block a machine reads.** Above their
questions, the traveller's trip form and the durable person form carry an `intake-form` block that
points rather than copies: the form and its version, its writer, where its questions end, where its
fields are classified, and what it produces. Each marks a choice field's list as the whole
admissible set or only suggestions, and its output contract asks for the record in a `~~~` fence,
since the declaration's closing line would end a plain code block early and strand the answers. The
trip file's form declares itself per region by addressing, not copying, `CLAUDE.md`'s ownership
table, and reports its derived blocks as declared exclusions, not fields.

**A form that drifts from its declaration now fails a required check.** The artifact-schema suite
grades each guided form against `ADR-023`'s contract: one closed declaration above the boundary
carrying each key once, a whole-line boundary, every labelled field joined to exactly one
classification row, nothing labelled below the boundary, a writer matching the file, and every
choice marker well-formed at its bracket's head. The trip file's form is graded per region against
`ADR-024`: a declared field where the interviewer may not write fails by name, citing the table's
row. Every question has a must-fire arm, counted against every code and emission site, so a grader
that quietly drops a question fails its coverage check.

**`ADR-023` and `CLAUDE.md` § *Write ownership* are now read by a required check.** Both were prose
a reviewer read. The suite takes the contract's keys from `ADR-023`'s one worked declaration,
refusing a superseded record. It reads the ownership table for the trip-file regions an interviewer
may write, pinning each row's verdict keyed by its text, not its position. A verdict-moving table
edit fails the check, naming the row and both verdicts, so the same change must update the pin: who
may write a block is now decided on purpose. A single meaning-preserving edit lets a writer's class
read from the table's Writer column alone. Both records carry dated amendments correcting claims
found wrong before the build; one found during it is named under the limits.

**The classification table covers the trip file's form, and is read one way everywhere.** The data
model gains a row for every field in the interviewer-writable regions, and every reader reaches a
row through one resolver keyed on section and label. A section reaches a longer heading only where
the remainder opens on punctuation, so `Needs` still reaches `Needs — the must-haves` and
`Destination` no longer reaches `Destination leanings`. Both the data model and the record command's
extraction step state that rule, as the check requires. A duplicate section-and-label row fails by
name, closing `ADR-023`'s residual R10, that the join key's uniqueness was unasserted, as a dated
amendment records.

**The restatements the contract retired are gone.** Each guided form's per-section `Fields:` lines
and the numeral in its interview rules restated what the form carries; they are deleted, not moved.
The starred-question guard now keeps two homes in agreement, the banner's count and the starred
fields, where it used to keep four.

**What the check costs, measured rather than estimated.** The grader is 420 lines, 240 in the
evaluator plus 180 in the region reader it calls, against roughly 325 accepted when it was scoped,
and it has 39 emission sites, up from 22 before the trip file's form joined. The growth comes
chiefly from the pinned ownership verdicts and the separate region reader, both decided at scoping;
it is reported, not narrowed.

**What the cost claim can and cannot say yet.** `ADR-023` prices the next interviewable form in
fifteen units, but both forms here are retrofits, which exercise few of them. They show only that
the declaration block and markers repeat at equal authoring cost across the two retrofits, plus one
form-specific clause each and a per-field judgement of whether a marker is owed: narrower than
confirming the claim, whose subject is a new form where conduct would be free.

**The honest limits.** Nothing in this release interviews anyone through the trip file's form: the
interviewer that asks what it declares is later work. A new trip-file block the ownership table
omits is graded under its default row, as interviewable, where `ADR-024` says its exclusion reaches
such a block by construction; an unclassified field in it still fails, citing the rule for unlisted
blocks, and the rest of that residual is recorded, not closed. An arm run against a form already
failing that arm's question adds a second failure beside the real one; the run still fails closed,
and the grading fix is tracked, with a relaxed rule for a declaration's key lines that no
must-not-fire arm yet covers. Whether a field owes a marker stays a reviewer's call; the check
grades the decidable half, and says so in its output.

## [0.44.1] — 2026-09-26 — The personal-data gate reads the lines a pull request adds

**The personal-data gate now reads what a pull request adds.** The required check that keeps
personal email addresses and OS home paths out of this public repository reads commit messages and
author identities, and it reads the lines a change adds to files. That second half never read
anything. It dropped the diff's file headers with a pattern the Linux runner's `grep` takes to mean
any line that starts with `+`, which removed every added line along with them, so it passed on an
empty stream every time; on macOS the same pattern is rejected outright, and the error was
swallowed. Only the commit-message half was ever live. A scan of every line added across the
repository's history, run with the gate's own patterns, finds no match, so nothing slipped through
while the gap was open.

**The gate proves it can see before it scans.** Every run first passes a planted email address and
a planted home path — assembled at run time, never committed — through the same filter the real
checks use, and fails unless each is caught and nothing is reported from a file header or a removed
line. A filter that cannot run now fails the gate instead of reading as clean, and the log says how
many added lines each check read, so a pass over nothing looks different from a pass over clean
content. One narrow case is still skipped, and the workflow says so where the filter is defined: an
added line whose own text begins with `++`.

## [0.44.0] — 2026-09-26 — Group approval: a decided model, and a republish that waits for it

**Group approval has a decided model.** A new decision record settles the inbound approval return
the channel architecture left open. A traveller replies in the group's own thread with a one-line
approval code, and the organizer records it at a terminal. The record says plainly what that makes
each approval: the organizer's statement, marked organizer-stated and never presented as the
traveller's own. It also says why. However an approval is collected, which traveller it counts for
reaches the engine through the organizer, and no published page may show that link. What a
traveller can do instead is check the published count and code against the thread. Only a count
and a code reach the published site, and only a fixed-form line travels through the messaging
service. The record also writes down, for the first time, how one decision of an accepted record is
superseded while the rest stands, and names the organizer-confirm rule as the decision it
supersedes that way.

**A plan change can wait for the travellers who approve it.** The organizer declares who approves a
trip's changes — named travellers from the group, and how many of them must agree, all of them
unless the organizer says otherwise. When the plan changes, the organizer shares the change summary
and a one-line approval code in the group's own thread, each traveller who agrees replies with that
line, and the organizer records each reply at a terminal, where it is kept as the organizer's
statement on that traveller's behalf and never as the traveller's own. The site republishes only
once enough approvals for that exact plan are recorded. A trip that declares nobody works as before:
the organizer's own confirmation is enough.

**What a traveller can check.** Beside its *recently updated* notice, the published site now shows
how many approvals the organizer recorded and the plan's approval code, and nothing that says who
approved. A traveller who did not approve can see a count that includes them, and anyone can compare
the code on the site with the one shared in the thread. The code is now a stronger fingerprint of
the plan, so a different plan cannot carry an approved code, and sites published before this
release keep working without anyone re-approving a plan that did not change. The security policy
states what the count proves and what it does not.

**The organizer-confirm rule is superseded in part, in the form now written down for it.** The
accepted record that made republish wait on the organizer's confirmation now records, in its own
status line, which part of that decision the new record replaces, and keeps its original words with
a pointer forward.

## [0.43.0] — 2026-09-25 — Reads the harness admits, and a gate that can say it cannot tell

This release finishes what earlier corrective releases left partly done. Two defects changed how the
engine behaves. The rest were documents stating a rule their own home no longer held, and each now
says what the home says.

**The verbs' evidence reads run instead of being refused.** Every verb that finds a trip begins with
the same small reads: it lists the trips directory, then reads the header lines of each trip's
context. Those reads were written inside a brace group, and the harness refuses that shape outright,
whatever the verbs' grants allow. They are now written as bare lists, which the shell parses exactly
as it parsed the group, and which the harness admits.

Within the session's allowed working directories, all five verbs now issue their reads without being
refused, measured by running each verb's reads headless under that verb's own grants. Where the data
root lies outside those
directories the harness still refuses them. That boundary is this release's declared limit, and it is
carried forward on its own. The sentinels that make a failed read visible are unchanged. The one
shell condition that stops them — an unmatched glob where `grep` is a shell function, as it is in the
harness — is now written down beside the rule, with the reason no gate misreads it.

**The publish gate says when it cannot tell whether the itinerary changed.** The organizer-confirmation
gate compares the outgoing render's itinerary text with what was last published. That text can fail
three ways: the render cannot be read, its itinerary text cannot be extracted, or that text cannot be
normalized, and a single byte that is not valid UTF-8 is enough. The failure used to be swallowed, a
partial text was compared, and an update could pass as unchanged or as already confirmed.

The gate now has a fifth state, `undetermined`. On it, update refuses, names the three possible causes,
and claims nothing about whether the content changed; confirm refuses the same state before it asks.
The check no longer leans on a setting elsewhere in the script, so it holds wherever the script runs.
When a push leaves a trip without a baseline, the recording step now warns in words that match what
the next update will do. The collection seam's decision record is amended to name the fifth state,
and to name the one emission any replacement for that step owes.

**Documents that restated a rule agree with its home again.**
- Two verb pages named the publish script's grants with a pre-conversion spelling. They now name each
  grant by script and arm, and leave the spelling to the frontmatter.
- A demo trip's schedule note, a clause in the scheduling agent, and a section citation in the trip
  skill now match the corpus an earlier release corrected. The clause's promise of a future change is
  restated as the history it has become.
- The people-library example and its traveller fixture no longer say the real person store is
  git-ignored inside this repository. They say it belongs to the operator and lives outside the
  repository, and they defer to the store-root rule's home by name.

**The honest limits.** The directory boundary above stays open. A handful of confirmation-gate edge
cases stay outside the new state and are tracked together. One of them is a failed baseline write,
which leaves a trip without a baseline and without the warning. The same "git-ignored" wording
elsewhere in the corpus, and a few stale references found along the way, were filed rather than fixed
here.

## [0.42.0] — 2026-09-24 — The derived blocks get an owner

This release decides and builds nothing, deliberately. The trip file carries two derived blocks —
the trip's own planning window, and each traveller's window beside it — that the ownership table
says have no writer, while the same table closes on the rule that a block gets an owner before it
gets content. Both blocks have content, and the agents that plan a trip read them. What lands here is
the decision that gives each block an owner, settled before any slice is cut, together with what
that decision will make false when those slices land. Nothing in the engine behaves differently yet.

**The trip's own planning window stays in the trip file, and belongs to the verb that records its
inputs.** Its lines are computed from the booked flights and the hotel's check-in and check-out
times, and the verb that records those facts keeps the affected lines current in the same act. A
changed input recomputes only the lines it feeds, and nothing is estimated. A line whose changed
input cannot be read takes its placeholder, and only a line held back by an unchanged, unreadable
input is left as it was and reported with the input it could not read, never blanked. The
hotel-departure time is not one of its inputs: it stays free prose, and the last planning day ends
where the transport brief says the group should leave.

**Each traveller's window moves out of the trip file, into a new traveller-presence file** that the
enrichment agent rebuilds on every reconcile pass, beside the traveller model. The agents that read
presence will read it there, keyed by the roster name they already hold, and none of it reaches the
published site. A rebuild says what it replaces before it writes. A traveller's name in the new file
is reached by erasure through a row decided here, before any file holds a name; and a trip whose file
does not exist yet reads every traveller as present, says the windows are not yet derived, and names
the reconcile that would derive them.

**Nothing may write the trip window until the ownership table names its writer.** That rewrite — not
this record — admits the block to the form contract, and the per-traveller block leaves the contract
when it leaves the trip file. Deciding an owner does not authorize a write.

**The honest limits.** No prompt, table, template, verb, schema or class row changes in this
release: the record binds them and edits none. It states what each later change makes false — the
ownership row, the enrichment prompt, the agents that read presence, the template, the verbs that
report staleness, and the records that rested on the blocks having no writer — and which of those
changes have to land together. It also names what stays ungraded until a later slice arms it. The
record is `Proposed`; the flip to `Accepted` is the maintainer's at the milestone close, and it moves
the record's status line and its index row together.

## [0.41.0] — 2026-09-24 — Post-trip preference memory: the founding decision

Where a trip's outcomes live once the trip is over, and who may write what is remembered, now has one
answer. Nothing about how the engine behaves changes: no field is built, and no writer, verb or store
is added. What changes is that the slices behind this capability — the read, the field, the group
view and the offer — are cut against a decision rather than each deciding it.

**A trip's coverage outcomes are read where they were measured.** They are read in place from each
archived trip, reached by the person key under the same one-hop closure trip history already uses,
and copied nowhere. Carrying them into a new store at archive was weighed and lost on cost rather than
on any prior decision: it would add a class, a writer, a store and an erasure row to buy one property
— that a hand-deleted trip's outcomes survive — which is also a privacy cost. Every retained verdict
is worded as plan coverage as last synthesized, never as how the trip went, because the file it comes
from is a snapshot of the plan and records nothing that happened after it.

**A group gets a view, not a memory — and the record says which.** The operator confirms which archived
trips were the party's, from candidates the engine lists without choosing; the view then shows each
member's own outcomes on those trips, to the operator only, and computes no total. The party-owned
half of the group criterion is declined in terms rather than claimed met, because every party-level
surface the engine holds carries mixed subjects that erasure does not reach. The way back in — a
preference slot on the group record, under a supersession scoped to one section — is named and
priced, not taken, so the group record is untouched.

**One durable field, specified and not yet built.** A dislike of a kind of outing gets its own label
on the person record, kept distinct from the destination veto that `Rather skip` already is. It is a
soft, per-traveller signal — never a veto for the party and never a gate — and a composed change to
it is reported under no router class until the pending decision on unmapped fields routes it with its
siblings.

**Precedence is stated at the rule and holds by absence.** Where a person-scoped and a group-scoped
value meet on the same traveller and field, the person's governs and the divergence is reported.
Under the view decided here no group-scoped value exists, so the rule binds nothing yet and no
divergence line is invented for it.

**The honest limits.** A deleted trip's memory goes with it. The view never quotes a desire or a
dislike, only tallies. Joint trips are confirmed on every use rather than remembered. The group view
multiplies what a session transcript carries, one line per member per confirmed trip, and that
residual is named rather than closed. And the record lands `Proposed`: it is the decision gate the
following slices need, and nothing downstream is built here.

## [0.40.0] — 2026-09-22 — Gates grade what they claim

A gate that claims more than it checks is worse than a missing one, because the next reader trusts
the sentence rather than the pattern beneath it. This release turned that question on its own
instruments. Most of them failed it, and the failures were almost never in the logic — they were in
what each instrument said about itself.

**The rule this settles: a gate states the boundary of what it grades, as grounds rather than as a
count or a universal.** A numeral written into a banner is a copy with no assertion behind it and
goes stale at the next edit. A universal — *any*, *all*, *nothing* — is falsifiable in one line.
Grounds outlive both, because they say why an instrument stops rather than where it happened to
stop today. The rule is not invented here; it is read off three records that already obeyed it and
one merged alongside this work that reached it independently and deleted a tally from its own
banner to comply.

**The release's own gates were the first to fail it.** One reported that no labelled track column
named a value while searching the whole section, and three clean results proved false. One asserted
that nothing had run outside its group, on a run where something had. One said a field column was
held while its extractor admitted every row but one. One promised that any code added later would
arrive uncovered and red, while its reader required a terminator that two ordinary spellings omit.
Every conclusion survived re-measurement; the warrants did not, and warrants are what a later
reader inherits.

**Silence nothing could detect was the sharpest finding, and it sat inside the cure.** A block
recording which declarations went unexercised was guarded on a fixture being readable, with no
other branch. Rename the fixture and the accounting vanished at exit zero, with nothing counting
the lines it should have emitted — the exact defect the work was written to remove, reproduced in
the mechanism that removes it. The absence is now loud and the emission is counted against a tally.

**Ordering is now an invariant instead of an assertion.** The check that one group runs last read
the record in line, where a compound form and an expected-failure form both stepped around it. It
now reads at process exit, so the property holds however the run is spelled. A clause pinned only
by its shape is pinned by its operands too, because substituting one left the shape intact and the
meaning reversed.

**A predicate the suite documented as its routing had no callers.** Its verdict reported that no
arm routed through it could be flipped by a signal race — true, and empty, because no arm routed
through it at all. A pass with no denominator reads exactly like a pass. The predicate is gone and
both sentences now describe the routing that exists.

**A sixth suite grades the architecture records, and it ships green.** It derives its record set at
run time rather than holding a list, which is why that set moving during the release cost it no
edit. It arrived red on its only content finding — two records carried no references section — and
the work that built it was forbidden from editing a record, so it shipped the failure with its own
reasons written into the failure text. Those two records now carry references, and the suite is
green on arrival rather than on a promise.

**The honest limits.** One reader retains the same terminator gap that was corrected beside it; it
is recorded, not closed. A prose cardinal above a correctly derived mechanism is declared rather
than rewritten, because a control showed hundreds of comment lines carry a cardinal word and firing
on all of them is the over-correction this release argues against. A malformed section declaration
can still shrink what the record spine grades without the arm objecting. And no instrument here
establishes that an agent took a branch it was told to take — that is unassertable from a static
tree, the criterion that would have claimed it claims nothing, and what would settle it is named
rather than implied.

## [0.39.0] — 2026-09-21 — Traveller journey founding decisions

Two questions this engine had answered several times over, locally and correctly, now have one
answer apiece. Nothing about how the engine behaves changes here — no new field, no new writer, no
new verb, and no widening of what may be published. What changes is that the next slice to ask how a
traveller is reached, or what carries across a boundary, finds a decision rather than a set of
precedents.

**What a channel is, and what may cross one, is now decided once.** The published site came from one
trip, the approval transport from one need, the intake form from one template; each was sound alone,
none was designed against the others, and no tracked file said what a channel was. The channel record
settles it — a three-limb test for what counts as a channel, the channel-set and what would admit a
further member, and carry as a relation typed on both sides rather than a property of either. Its
denial half reads the shipped publish guard's own declared fence rather than re-declaring it, so
every carry verdict it returns is the verdict that guard already returns today.

**A traveller's arc across time is now a named axis with a closed value set.** The engine already
computes that classification on every synthesis; it had no name, no declared domain and no boundary,
so four capabilities each decided a piece of time for themselves. The engagement record names the
axis, fixes its values, declares the boundaries and states how one traveller is recognised as the
same person on either side — and runs nothing new to do it.

**The two records agree by construction rather than by coincidence.** Each carries a declared axis
fence naming its orientation, its token set and, where the sets differ, the difference by name. One
record's token set is a subset of the other's, and the single value that separates them is carried as
a table-level fail-closed clause on one side and as an axis value on the other. That agreement is
what this release's cross-record acceptance criterion grades, and the criterion carries control arms
that must fail on each of the wrong shapes — which the instrument it replaced did not.

**Three live contradictions in the reference corpus are corrected alongside them.** A record quoting
the never-rendered class membership had it at two members where the reference declares four, and the
two it omitted are the durable person record and the group record — omitted, that is, from a privacy
rule. A second record restated the entity count at eleven where the reference assigns twelve. Both
drifted from one cause: the people-library and reusable-groups work added an entity and two classes
after those records landed, and neither change came back to the citing sentence. The third is not a
stale citation. The lifecycle table called the derived traveller model safe to regenerate *because it
holds no independent state*, while the charter states that two of that file's three model-entry
classes have no source to re-derive from — so regenerating drops what the operator supplied, or
restores what an erasure removed, depending on which entry it meets. The class assignment was right
and is kept; the reason is carved.

**The honest limits.** Both records land `Proposed` rather than `Accepted`: they are the decision
gates the following slices need, and nothing downstream is built here. Neither ships a detector for
the contradictions corrected beside them — the corrected citations are true today and nothing guards
them tomorrow, though the count that replaced a bare cardinal now carries its own anchor and
population and so can be re-derived rather than trusted. A fixture gap on the engagement axis, and
a pair of per-class fields with no witness fixture, are recorded as findings inside the records rather than
closed.

## [0.38.0] — 2026-09-20 — The contract learns about writers

This release decides and builds nothing, deliberately. The contract that says what makes a form
interviewable was written against two forms that have one owner each, and it says a form is
interviewable if it carries exactly one declaration. One declaration per form quietly assumes one
writer per form. The largest intake surface in the engine does not work that way: the trip file's
blocks are owned by nine different writers — some by a command, some by the enrichment agent, two
blocks by nobody at all — so the contract has never met a form of that shape, and its claim to work
generally has never been tested against one. What lands here is the decision that lets it be, settled
before any slice is cut. Nothing in the engine behaves differently, and no form, skill or script
changes.

**What a form must declare in order to have more than one owner.** The unit that conforms is no
longer the whole file but an **owned region inside it**, with a single-owner form being the simple
case of a file that is one region — which is why both shipped forms stay conforming without a byte
being edited. A region's extent is just its heading and everything under it until the next heading
of the same or higher level, so the interviewer and the check that grades it work the boundary out
from the document itself rather than from a list somebody maintains. The declaration stays one per
form and gains an address pointing at the ownership table the engine already has, rather than a copy
of it.

**Who may write a block turns out to depend on when, not only on where.** Two of the nine blocks
have more than one writer, chosen by the state the file is in — the traveller roster is written one
way when the trip is created and another way afterwards. A rule keyed on the block alone has to pick
one of those writers and would be confidently wrong about the other, so the decision keys ownership
on the block **and** the condition together. That also settles what happens to the one block this
makes only conditionally interviewable: it is interviewable after creation and not at creation, and
the record says so rather than averaging the two.

**The blocks nobody owns are set aside in a way that undoes itself.** Two derived blocks in the trip
file have no writer — that is already documented as the engine's settled behaviour rather than a gap,
and staleness there is reported rather than repaired. They are left outside the contract **until an
owner is decided, and admitted by the rule already written down the moment one is**. The wording is
deliberate: this repository lets a published decision be narrowed but never widened, so an
unconditional exclusion would have to be replaced wholesale when those blocks get an owner, while
this one simply runs. Setting them aside costs about eight per cent of the trip file's fields — a
much smaller number than the one usually quoted at this decision, which belongs to a different and
rejected option that would have put the whole file out of reach.

**Every number in the record was measured again rather than carried.** The figure this work started
from counted something with no definition anywhere in the repository, and three reasonable readings
of it give three different answers. The record states its instrument once, names the commit it
measured at, and shows the arithmetic, so a reader can re-derive any count in it; where two readings
are both defensible it reports both instead of quietly picking one. The nine blocks each carry their
own verdict and their own field count, and those add up to the file's total.

**The honest limits.** The record decides a boundary; it ships no part of one. It binds the forms,
the interviewer, the ownership table and the schema check, and edits none of them — nothing in the
engine reads the new declaration yet, because nothing is written to read it. What it offers is a
**prediction that can be proved wrong**, not a demonstration: a decision record runs nothing, and the
first slice that actually builds a multi-owner form will grade all nine verdicts and either reproduce
them or show one to be mistaken. That slice is named in the record, along with the four residual
items and who owns each. The record is `Proposed`; the flip to `Accepted` is the operator's at the
milestone close, and it moves the record's own status line and its index row together, since no check
grades either half or their agreement.

## [0.37.0] — 2026-09-20 — Self-descriptions true of the engine

Nothing about how the engine behaves changes here. What changes is that the places where the engine
describes itself — its front door, its maps of its own tree, its architecture table, the prose beside
its own prompts — now describe the engine that exists rather than one that was planned, or one that
has since moved. A reader who opens any of these files and acts on what it says is acting on
something true.

**All three hand-off routes now send a reader to the same worked profile.** The intake split moved
needs, budget and the durable fields onto the person form, and moved the trip form's own
worked-instance pointer along with them; the front door heard about neither change, so it named a
filler the form no longer points at and described a needs-versus-desires split that form does not
have. The pointer now names what the form names, and the claims standing beside it say only what was
measured. The portable route — the one enumeration that never told a sender to pass the finished
profile along — now carries the same clause its siblings carry, byte for byte, so a later agreement
assertion across those homes can be a string comparison rather than a judgement.

**The worked profile reads for somebody holding nothing else.** It is the exemplar mailed to a person
with no repository to open, and it was carrying repo-relative links that resolve to nothing for
exactly that reader. Its apparatus is also a composition witness that a required check grades, so
deleting the apparatus was never available: the link surface is emptied instead, and a note tells a
reader holding only this file what they can skip. No frontmatter line, no bullet and no heading
moved, so every surface the schema suite reads this fixture through is byte-identical.

**The maps of this tree name what the tree holds.** Enumerations of the repository's own structure
had drifted from it in three places, each corrected against `git ls-files` as the denominator: the
Folder Structure map's `reference/` row, the second enumeration of that same
directory in `CLAUDE.md`, and a demo-fixture tally that went stale as fixtures were added.

**The architecture table's Shipped column is true of the corpus, and now says how to check it.** The
column carried no grading rule, so a reader could only take it on trust; it states one now — Yes
where every class the model element binds carries it, Partial where it reached some and not others,
with the shortfall named. The preamble and two cells are corrected against that rule. The gaps the
table declares carry an explicit decision not to close them here: the seam they share would bump the
schema grammar's version and owe a migration for instances a version behind, which sits on a
compatibility surface this repository cannot reach. That weighing needs its own evidence rather than
riding on a table correction.

**The prose governing the `[DERIVED]` blocks agrees with the contract in force.** The enrichment
prompt told a reader that the staleness signal sends the planner off to re-run the fill. No such
performer exists — those blocks have no writer, and the hub planner refuses the re-derivation in
terms — so a reader following the prompt went looking for a step that is not there. The prompt now
reports the staleness and names no command, reusing wording another surface had already settled on,
so the surfaces match as literal strings rather than as paraphrases.

**`trips/README.md` describes what the erasure verb actually reaches.** The retention posture told a
reader that clearing is a thing you do, in a file that named the erasure verb nowhere. What lands
beside it names that verb and its reach: it substitutes a person's identifying values at every
location its own reach table names, rewrites their profile as a tombstone, drops their durable
record, and removes the built site along with the publish staging clone. The roster row survives and
the party size is unchanged — the person travelled.

**Two cards had their premises overturned by evidence, and the record says so.** The retention
sentence standing beside that addition — no command deletes a trip folder — had been predicted by a
pair of architecture records to be falsified once the erasure verb shipped. The verb shipped and the
prediction did not hold, so the sentence was left byte-unchanged and the records were reconciled to
the posture that held, each at the site that made the reading. The other card claimed the worked
profile's frontmatter `person:` key was forbidden; it is required, by the same suite that grades the
fixture, and acting on that card as written would have turned a required check red. Both are
recorded as overturned rather than quietly re-scoped.

**The honest limits.** This release corrects instances; it ships no detector for the class. The
architecture seam is declared, reasoned and unowned — across the open backlog only the originating
card names it, and that card closes at Stage 13. Same-class self-description defects found outside
this release's scope are filed as their own cards rather than folded in. And under a C locale the
artifact-schema suite is red on an unmodified tree, because its range test admits a separator only
one character wide while the section it reads uses an en dash; CI passes because the runner locale is
UTF-8. That is pre-existing and filed separately, and it is why every suite in this release was run
in the ambient locale.

## [0.36.0] — 2026-09-20 — Interviewer founding decisions

This release decides and builds nothing, deliberately. Both intake forms already promise their
reader that they can come back for the rest, and the engine has never been what keeps that promise —
the filesystem keeps it, on the routes where the traveller edits the file themselves, and the
assisted walk-through breaks it by holding the whole interview in conversation until a single write
at the end. What lands here is the pair of founding decisions that let an interviewer be built,
settled before any slice is cut. The interviewer itself is not in this release, and no behaviour
described below is reachable yet.

**A resumable interview now has a defined state, and that state is the traveller's own file.**
Nothing new is stored to make resumption work: no cursor, no progress marker, no added frontmatter
key. What a session needs to pick up where it stopped is derived from the form's own questions and
from the answers already written into the file — so a form mailed to somebody and returned resumes
exactly as one edited at this machine does, and a hand-edit made between sessions is absorbed rather
than argued with. The write cadence follows from that: the file is seeded whole before the first
question is asked, and each answer is written as it is given, so an abandoned session loses at most
the answer in flight instead of the whole sitting.

**A skipped question is now distinguishable from one nobody has asked, and that distinction turned
out to be the real defect.** The predicate the engine already uses to decide whether a field carries
an answer is true or false, and every unanswered shape falls on the same side of it — a surviving
placeholder, an em dash, a blank. Read that way, every resumed session re-asks every skipped
question, which breaks the standing promise that nothing pushes twice, and nothing in the repository
could see it happen. The decision settles which byte carries which meaning: a skip writes the em
dash, and a surviving placeholder means nobody has asked yet. That also resolves a live
disagreement, on the same byte and in opposite directions, between the engine's standing rules and
the forms' own instructions to their readers — a contradiction that survived precisely because
nothing grades it.

**Interview conduct gets an authored home, and a form now declares what it is.** Conduct is written
once, inside the interviewer's own verb, rather than copied into the bottom of each form — and the
durable half of intake, which no shipped verb reaches today, gains its first command surface in the
same act. What stays beside each form is the prose about that form's own questions, because moving
it would put it in a file that does not carry the fields it names. What a form declares in order to
be interviewable is a small fenced block that points rather than copies: its own identity and
version, where its question half ends, and the address of the table that already says what each of
its fields is. The single genuinely new thing a form must author is a per-field marker saying
whether its option list is the complete admissible set or merely a suggestion — and that is declared
rather than inferred because a classifier over the shipped option text was measured and got it wrong
in both directions on one run.

**Somebody with no copy of the engine still receives a working interview.** The hand-off that
travels to a third-party assistant gains a portable card carrying the conduct, so a recipient holds
the questions, the conduct and a filled comparison without ever resolving an engine path. The
restatements that are losing their only reader are deleted rather than relocated, and the guard that
grades the starred-question count is re-grounded on what remains.

**The honest limits.** Neither record ships the interviewer, and neither edits any file but itself:
the conduct, the form changes and the guard work are all named as later slices, each with an owner.
The trip-context form stays out of scope and is named as the first consumer afterwards rather than
quietly omitted — it is a multi-writer trip artifact that happens to share a markup shape with a
form, and its entry price is written down. Some of what a form exposes stays prose read by a
language model: the decision makes those data locatable and single-homed, and nothing asserts that a
hint was offered or that a filename transform was applied. Both records are `Proposed`. The flip to
`Accepted` is the operator's at the milestone close, it moves the record's own status line and its
index cell together, and no required check grades either half or their agreement — which is why each
record carries that obligation in its own opening rather than leaving it to a gate.

## [0.35.0] — 2026-09-20 — Prompt and fixture agreement

The instructions this engine runs on, and the worked examples that demonstrate them, now say what the
corpus had already decided. Nothing about how the engine behaves changes here. What changes is that a
reader — human or agent — who opens one of these files and acts on what it says is acting on
something true.

**A term the engine reasons with is now defined where the rule that uses it lives.** The presence
rule ranges over a trip's own days, and that set was used and never bound: two careful readers
working from the same worked example reached different answers about whether a traveller counted as
present on a given day. The binding now sits immediately above the rule that consumes it, names the
block that publishes a trip's days, and settles the case that caused the disagreement — a traveller
whose own window reaches past the trip's days does not thereby extend them.

**Transport states an obligation its siblings already stated.** A mixed party does not average to a
middle depth, and the other planning prompts said so in their own words while transport did not.
Transport now carries it on its own output, cites the governing rule rather than re-deriving it, and
keeps the limb that the rule's own scope excludes.

**A worked example no longer describes a world that stopped existing.** Prompts began emitting an
optional cost field after these examples were written, so prose explaining that no prompt emits it
had quietly become false wherever it appeared. Each example now explains what is actually true of
it — that its markers predate their emitter, which is the field being optional rather than an
absence being declared — and the entry label it shows matches the label its own prompt declares.

**A traveller's document set says what was found rather than nothing at all.** Where no source
states a passport for someone, the worked examples now say exactly that, dated, instead of leaving
the value blank and explaining the blank in prose. A third-party entry, which the instruction says
carries no such line at all, no longer carries one.

**Citations in the prompt corpus all use the same form.** The corpus had settled on a quoted section
name; a handful of sites still used the older italic rendering, and the prompts are now uniform on
the settled form. The ruling rests on the convention's own text, on the uniformity of the prompts
themselves, and on the separate settled practice of the schema files — and deliberately not on the
authoring commit, which on measurement turns out not to distinguish the readings at all.

**The honest limits.** This release corrects the instances; it does not ship a detector for any of
them. The citation form is uniform today and nothing guards it tomorrow, the new chronology prose is
true today and nothing asserts it, and the schema's grading statement now names its own limit rather
than closing it. Those are recorded, with an owner, rather than implied to be finished.

## [0.34.0] — 2026-09-19 — Guided command entry

You can now say what you want in plain words and be walked to the command that does it. Until this
release the trip commands answered only to their own names: you had to know that recording a
traveller's dietary need is `profile` and not `person`, or that taking a site offline without ending
the trip is `temporary` and not `archive`. The knowledge lived in the files, and the files were only
reachable if you already knew which one to open.

**A request in words now lands somewhere.** The engine root carries a guided-entry surface — the one
thing reachable before you know any verb — and it reads the same routing map the commands are
described by, live, at the moment it answers. It proposes; it does not act. What comes back is the
verb, with your own words carried into its arguments, for you to run.

**Ambiguity is rendered as a choice, not resolved by a guess.** Where an intent genuinely reaches
more than one verb, the surface states the distinction in the terms that separate them and lets you
pick. "We booked the hotel" can be a note on the trip or a change to a scheduled event, and those are
different acts; you are shown both, and the option of neither. Eight such sets are declared, and two
of them offer *no verb at all* as a first-class answer, because sometimes the right response to a
sentence is that nothing needs recording.

**Inference is permitted only where a command has declared it safe.** Each verb's own section states
three things about itself: whether it writes, whether it hands work to another agent, and whether its
effects can land outside the trip's own files. A verb that declares all three negatives may be
resolved from an inferred intent. Anything else — including silence — keeps the old rule: the verb is
the one you typed. Five of thirty-seven command arms qualify, and the routing map's markers are
checked against those declarations in both directions on every push, so the map cannot drift from
what the commands say about themselves.

**Nothing in this release makes a command easier to fire by accident.** Every command file still
withholds itself from the model, so guided entry ships propose-only: it hands you a command, and you
run it. The destructive arms additionally carry a standing rule — an act on a verb you did not type
waits for a confirmation naming the verb and its target — which is in place for the day any of that
changes rather than switched on now. Four arms are gated on every path today, and two more gate without being
credited as such — one on every path, one on only some of its own — which the guard names in its own
output rather than leaving you to discover it.

**The honest limits.** Reaching the guided surface from bare prose, with no verb and no mention of
it, worked in eight of ten measured attempts; naming it works every time, and on an installed engine
it is reachable by name. The confirmation rule above cannot fire while the command files withhold
themselves, which is the intended posture and not an oversight. Both are recorded rather than
implied.

**Under the surface**, the taxonomy guard grew to 254 assertions: every command arm is joined to the
routing-map entry that claims it, each declared set is checked for members that contradict each
other, and a set that could resolve by inference while carrying an excluded option is now a failure
rather than a silence — the last of those proven by planting the shape and measuring the guard blind
to it before the change and failing on it after. The architecture record that governs where inference
is permitted was corrected in place, with its counts restated at the granularity of the table they
read from, so the document a future change is argued from agrees with itself.

## [0.33.0] — 2026-09-19 — Release and publish mechanics integrity

No trip verb changes behaviour in this release. What changes is the machinery around them: a guard
on the publish path can no longer answer from a projection that never ran, two required checks can
no longer report success without having looked, and the release procedure this file is written
under now describes what the repository actually does.

**A publish-path guard could answer from a projection that never ran.** Every content verdict the
publish script reaches — the ciphertext guard, the publishable-content guard and the
organizer-confirm gate — is computed from a perl text projection. One of those projections carried
a silent `sed` fallback copied from a sibling that could survive one; measured against the perl
program it stood in for, it could compute one of three substitutions and neither of the two that
decide the answer, so on a machine without perl it did not degrade, it answered differently. The
sharp end was the organizer-confirm step, which is local and offline and cannot reach the
dependency checks the publish path runs: it resolved the gate state from a digest the projection
had failed to produce, told the organizer the itinerary had moved since they confirmed it — for a
plan that had not moved — and then asked them to type CONFIRM against that. perl is now asserted
once, by name, early enough on both routes that a missing dependency reports itself instead of
being reported as a changed itinerary.

**Two required checks were able to report success without having looked.** The artifact validator
could report an artifact as validated against no schema at all, every field check silently skipped,
and emit bytes identical to a healthy run — a state no assertion in the 261-assertion suite
behind it could see. It now separates *nothing was checked* from *there was nothing to check*,
names the artifact and the read that failed, and fails closed; an empty-but-real schema still
reports exactly as it did. A second arm in the same suite failed and passed on identical content,
because nine capture sites in the validator were treating a failed read and an absent value as
the same answer. Those sites now fail closed, and the arm that was nondeterministic is registered
against a divergence that is real.

**A gate that aborted reported it as a detection.** The pull-request body check piped the body into
readers that stop as soon as they have what they need. Past the pipe buffer the producing write
fails, and under `set -o pipefail` that killed the step before the scan ever ran: a red X with no
scan block, which reads like a finding and is an abort. Both sites now read to end of input. The
instruction to diagnose that class by the absent scan block rather than by the exit code is
measured rather than assumed — on GitHub-hosted runners the broken-pipe signal is ignored, so the
abort exits with the same status an ordinary content failure does, and the code separates nothing.

**Every workflow job now declares whether it binds.** A required check that was never registered is
invisible: it runs, it passes, and it stops nothing. Each job now carries its posture as a
committed line, and an offline census asserts set equality in both directions between the jobs
claiming to be required and the declaration the pinning tool holds — on the author's own pull
request, which is the first moment anyone asks the question. The census states its own limit on
every exit path: it compares two committed texts, it cannot read branch protection from inside CI,
and it makes an omission visible without making one impossible. It also refuses a file it cannot
vouch it read in full, rather than reporting a finding it did not earn. The tool that performs the
registration captures the prior protection object to disk and re-reads it before writing anything,
asserts four conjuncts on the way back rather than a count that three separate wrong end states
would also satisfy, and addresses the narrow endpoint so a payload cannot silently drop a setting
it never mentions.

**Two floors stopped encoding today's numbers.** A publish-guard case gated on a count that
happened to equal the current size of a class, so growing that class would have kept the case green
while it quietly stopped testing what it names. A set difference elsewhere answered for three of
its four buckets. Both are now written against the thing they are about rather than against its
present cardinality.

**The release procedure now matches practice, including where practice diverged.** The changelog
entry is a release-branch artifact: written on the branch, dated the day it is written rather than
the day it merges, with its version heading stamped in the last commit before the merge and checked
unclaimed at that moment. The tag goes on the release merge, so the tagged tree carries its own
entry. The justification that used to rest on a gate argument now rests on the one that survives
measurement — a follow-up pull request is gate-covered, so the gates were never the reason — and a
short subsection explains why tags before this release look like three different procedures, which
is because they were. The release pull-request body is documented as a summary plus links rather
than a second copy of the work: each stage records its own detail where that detail already lives,
which is what keeps a body from accreting one write-up per slice toward the platform's own
character limit.

## [0.32.0] — 2026-09-14 — Trip engine ships as an installable capability

The engine is installed, not opened. Until this release the five trip verbs were files in the
checkout's own command directory, resolving their trip store through whichever project happened to
be open; copied to user scope they appeared in every project and worked in none, and the README said
there was nothing to install. Now each verb is a personal skill linked from one engine directory:
clone the repository under Claude Code's skills directory, link the five verb directories beside it,
and `/trip`, `/trip-new`, `/trip-record`, `/trip-publish` and `/trip-decommission` are reachable
from any working directory under their own names. Updating is a `git pull` in that directory;
uninstalling removes the links and the directory and touches nothing of yours.

**Engine assets resolve from wherever the engine is installed.** Every tool grant a verb carries is
rooted through the harness-substituted skill directory — sixteen patterns, four permitting and twelve
denying, one spelling per file and asserted by the command-taxonomy guard, which now grades the deny
half of a declaration as well as the permit half. Documents the agent reads follow an engine-root
contract stated once in each verb body. The nine pre-execution blocks are gone: a non-zero exit in
one of them aborts the skill load, and on a fresh clone with zero trips the second evidence block
exits non-zero by design, so four of the five verbs were dead on a fresh install until the blocks
were retired and their evidence moved into ordinary tool calls after the data root is resolved.

**Operator data resolves through one pointer, and nothing moved.** A single-line file at
`~/.travel-planner/data-root` names the directory that holds `trips/`, `people/` and `groups/`;
the resolution ladder's first gate reads it, refuses a pointer that names the engine itself, and
stops with the file's path and the fix when it is absent. Both granted scripts gained a
`--data-root` seam. The one the schema verb calls conflated the data root with the repository root
and reported nineteen spurious findings on a healthy trip — every per-card review and every required
check passed it green, because the guard that would have caught it walks one script. The fix is
graded by six new arms, each shown to go red under a one-line mutation of the seam before it was
trusted. The three data stores keep their homes; the release diff touches zero paths under them.

**The architecture is recorded, with what was falsified.** A decision record states that the engine
is an installable capability and carries the evidence that killed the previous attempt: the harness
substitutes a closed set of variables a project cannot extend, so an introduced one survives into the
command text as a live expansion and the block is refused. It also records that a bare relative
reference follows the session's directory rather than the file that contains it, and — measured at
this release's own gate — that a plugin's skills are always namespaced, which is why the packaged
form was built, installed, found to name the verbs `travel-planner:trip`, and replaced by the
linked-skill form before merge. The record names where each mechanism's selection lives, and one
cost no slice owns alone: a verb that consults the engine's `CLAUDE.md` from an installed engine
opens it at the engine root, one read per invocation the workspace form never made.

**The legacy surface is retired.** The command directory is gone from the repository; the README
carries a per-file removal step for user-scope copies and a recovery recipe that finds them in
history (with rename detection off, without which it found nothing). The sweep found, as of this
release's head, twelve references to the old directory still standing, every one of them documentary.

**Known gaps, carried rather than hidden.** The Windows link line (`mklink /J`) is the documented
equivalent of the macOS/Linux one and has not been verified by a Windows user. The corpus-hygiene
suite's exit rule ignores its vacuous counter, the same class fixed in the resolution suite this
release. The artifact-schema suite has a latent unreachable branch under `set -u`. None is a verb
defect; each is logged.

**What this release learned about itself.** Nine times, a control was pointed at a population that
did not contain the thing at risk: a consumer group that empties without failing, a guard that walks
one of two scripts, a link check over references none of which were links, a git listing blind to an
unstaged file. Each read green. And the one property that decided the install form — the name a
verb is typed under — was the one thing no probe measured, through four stages of review, until the
operator typed it. The passes that caught the rest were the ones built on evidence the subject could
only produce by running; the sitting that caught the last was the operator running it.

## [0.31.0] — 2026-09-13 — Privacy control integrity

A guard that aborts on a leak is worth exactly what its weakest arm covers, and this release is about
the distance between that and what the guard *says* it covers. Six cards hardened the publish path;
the finding that runs through all of them is one shape, found twelve times before the release shipped
and a thirteenth time on the tooling that shipped it: **a control that works, attached to an
attestation claiming more than the control covers.**

**The passphrase no longer reaches standard output.** On the encrypted publish and rotate paths the
announcer now takes the passphrase *file path* as its parameter, never the value. The emission site is
structurally incapable of disclosing rather than declining to — a stronger property than any assertion
about what it prints, because it holds without being checked. A static taint read over the whole script
found the value written to standard output in exactly one place — its own return — and every live call
site either captured it or discarded it.

**Encoded values abort.** A class value written as a decimal character reference, a hex reference, or
split across an inline tag — `Rurit<b>&#97;nian</b>` — is decoded before tokenization and the inline
tag closed up, so all four renderings of the same value reach the same verdict. Destination-guidance
lines that previously aborted for no reason mostly stopped: false aborts fell from nine of nine to one
of nine, with carry-through detection unchanged at six of six.

**An abort now tells you where.** Aborts name a render-side locator — the position in the rendered
output, not a model coordinate — and the locator is *actionable*, not merely exact: editing the render
at the reported line takes the guard from abort to publish and removes the value. Eleven plants at
positions the harness never uses were all located exactly.

**The coverage boundary is a gate, not a convention.** A test group that is deleted, renamed, or made
unreachable now fails the suite rather than silently vanishing from the run, and the roster is read
from the workflow on every run rather than derived from the file asserting it. Five always-run groups
were already undeclared when it landed.

**`ADR-019` names the rule the rest of this release is measured against.** An assertion is
mutation-detectable only if every path to `PASS` requires evidence the subject could produce solely by
running — so an assertion that keeps passing when its subject is deleted has not been demonstrating
anything. Group `MD` makes that a standing in-suite check: a registered assertion must flip when its
subject is removed, or the suite says so.

**`SECURITY.md` was corrected to describe the repository that exists.** Seven live-state claims were
rewritten, and the nine required status checks were brought under the GitHub Actions app, so a check
run of the same name from another integration no longer satisfied one. `Personal-data gate` was the
last exception; its pinning write landed before this release reached `main`, deliberately, so the
document was never true only in the future tense. What the document discloses rather than fixes:
administrators were not included in branch protection, which left those checks a *merge* gate and not
a *branch* gate.

**What this release learned about itself.** The recurring shape was not carelessness. In the two
sharpest cases the code's own comments state, correctly and in detail, the reasoning that defeats the
claim sitting a few lines away — the hazard was identified, written down, and then attested past.
Twice more, an attestation described a state the program's structure cannot reach, so no widening of
the control could ever have covered it. The release's own required-checks tool passed a self-test of
eleven degenerate arms under a conjunct-removal matrix and still could not run, because the self-test
graded assertion logic and stubbed the one thing that was wrong. Each time, what caught it was a check
built on evidence the subject could only produce by running, or a guard reading live state rather than
a summary of it. That is the whole of what `ADR-019` asks for.

## [0.30.0] — 2026-09-11 — Per-traveler cost forecast

A declared class that had a schema, a witness and a coverage pair — and no producer — acquires one.
`ADR-011` shipped `outputs/cost-estimate.md` as a class and said in terms that it specified no
estimation **method**: the money field was admitted in the entry marker, nothing emitted it, and the
one tracked estimate therefore read a true zero and rendered `undetermined` on every run. That is the
state the corpus has been in since, and it is the state this release ends. `ADR-018` is the method.
It answers each question `ADR-011` named as inherited — how a `group-total` figure allocates across
travellers, whether a range's low bound is the right normalization once real ranges are read, and
whether a converted figure ever earns a home — and adds one contract reading `ADR-011` did not reach.
**No decision of `ADR-011`'s is reversed, narrowed or re-opened.**

**Every rule the method states is a read rule, and that is the whole of its discipline.** Each names
the file and the section a figure comes off, and says what the writer does when that surface holds
nothing. No scoring formula ships and no weighting ships: `reference/data-architecture.md` § 11 keeps
metric formulas out of the model and this release does not lean on that boundary. Nor is a new home
minted for a rate, a norm or a cash figure — every surface read here was already declared, and a
second home for a value the trip context already states is the failure the model names by name. What
is genuinely new is what the method does when a surface is unreadable, and the answer is never a
default.

**A `group-total` divides across the item's own participant set, and refuses otherwise — the refusal
is the load-bearing half.** Where that set is not determinable the figure is **not** divided by the
roster; it lands on a named `unallocated group-total` line and no traveller's estimate carries it.
The transport prompt writes a `**Passengers:**` line on every stream and that line *is* the
participant set, for the reason the prompt already gives: people landing at 06:00 from one city are
not a party of six, and pricing them as one is the error that section exists to prevent. Dividing by
the roster because the roster is the number to hand is invention wearing arithmetic's clothes, and it
is the specific way a per-traveller figure acquires precision nobody measured.

**Presence is read, never re-derived, and that closes the arrival-day question by refusal rather than
by adjudication.** A traveller is charged for an item where the plan places it inside that
traveller's own window, and the window comes off `trip-context.md` § *Per-Traveler Planning Days
[DERIVED]* — a block that is already derived, already per-traveller, and whose sibling states the
rule in terms. The estimate does not classify a partial arrival or departure day at all. Where the
window's granularity leaves presence undecidable, the item goes to the unallocated line **and is
named there**. Under-determination becomes a visible row instead of a silent choice.

**The range has a floor from the marker and a ceiling from the prose, and no correspondence between
them is asserted.** § 4.5.1 fixes the marker's `amount` as the low bound where the prose carries a
range, so a sum over markers is a true floor by construction; for an entry **already joined by its
marker**, the writer reads that entry's own prose money line for the upper value. The option
`ADR-011` rejected was reading prose money lines with no marker at all, and its stated ground was the
join — there was no key to attach the answer to. With the marker present the key exists, which is why
this is not the rejected option wearing a new name. What is deliberately **not** added is an
agreement check: where marker and prose disagree, the marker governs the floor and the prose governs
only the spread above it, and nothing fails.

**The activities class gained a money label, spelled `**Entry cost:**`, because a class that
researches a price and has nowhere to write it down emits `undetermined` forever.** That prompt
already mandated researching price — its filler-rigor clause names price among the facts an
alternative owes, and its anchor clause requires alternatives to vary on price tier — while its entry
surface declared no money label at all. `**Admission:**` was the first recommendation and was
overridden: *admission* reads as the act of entry as readily as its price, and this label's whole job
is to tell an emitter what to write. **`free` is a value and not an absence** — it contributes a zero
and counts toward the priced reading, which is a different thing from a price nobody could establish.

**The food, nightlife, transport and activities prompts now emit the keyed `cost:` field under the
§ 4.5.1 fenced grammar, and each states that its own no-line state is historical.** The distinction
that grammar draws goes live with them: **no line** means *this writer does not yet emit cost* and is
from here true only of markers written before this change, while `undetermined` means *this writer
looked and found nothing normalizable*. `agents/03-scheduling.md` deliberately does not emit, and
that is a decision being honoured rather than an omission — a Day has no purchase, the day key alone
is that class's marker in full, and its entity puts it outside the denominator regardless.

**`agents/05-hub-planner.md` gained an output section built from nothing.** It was the declared
writer of `outputs/cost-estimate.md` and referenced that artifact **zero times** — measured against
the same prompt's references to `outputs/event-status.md`, a file it genuinely does write, which
returned a healthy non-zero on the identical probe. The new section is the largest single edit the
record drives, and it is where each read rule above stops being a decision in a document and becomes
an instruction to a writer. It also carries the write ordering the commitment split depends on, and
it restates the derivation bound that `ADR-011` had put in a schema the writer does not read.

**The estimate reports its own coverage rather than quietly presenting a partial total as whole.**
Frontmatter carries the entry population — markers over the denominator classes, and those carrying a
readable cost signal — and each traveller row carries its own `P of Q` pair besides. The per-traveller
pair is the point: without a denominator of its own, a per-traveller `undetermined` is
indistinguishable from a per-traveller zero, which is the absence-versus-zero collapse the class
exists to prevent, reproduced one scope down. A zero reading renders `undetermined` and never a total
of zero. The unpriced remainder is reported beside the cash line **in item count and never converted
to a currency amount** — a money figure standing in for something nobody read would be invention with
a decimal point on it.

**The tracked witness stopped being degenerate.** `ADR-011` recorded coverage on the tracked corpus as
zero priced and said it stays there. The half of that about the frozen tree stands; the half about the
demo fixture is what this release narrows. `examples/data-architecture-demo/` now witnesses the limb
where a total and its coverage caveat must be rendered **together** — the shipping behaviour of any
real trip, and strictly more of the rendering rule than the alternatives. Its priced reading moves off
zero while its marker population does not move at all: no marker is added and none is removed. The
fixture's *no prices* clause was narrowed in the fixture's own § *Depth* rather than around it, to
*no sourced prices — synthetic currency values only, where a class's own rule cannot be exercised
without one*. What that clause withholds is a **sourced** figure, and a synthetic price on a
placeholder venue in a placeholder destination is not one.

**The split is committed versus on-the-ground, and it is emphatically not prepaid versus not.** The
milestone framing carried the prepaid axis and `outputs/event-status.md` cannot support it: that file
records **commitment**, not payment. A held restaurant table is `locked` and paid at the venue; a
purchased timed entry is `locked` and paid in advance; nothing in the corpus separates them, so a
prepaid label would over-claim on every run. One standing sentence therefore travels with the split —
*a committed item may still be paid at the venue; this records what is booked, not what is paid.* An
`option` row is named in the body as an excluded alternative pool rather than silently dropped.

**A premise the driving work carried was false, and the prompt that falsifies it is the hub's own.**
The framing said the booked-versus-not split has no source on a first synthesis pass, because
`outputs/event-status.md` is a conditional input read only in later modes. But the hub is that file's
**primary writer** and creates it if it does not yet exist, seeding known `locked` rows from
`trip-context.md` § *Locked Elements* — whose own template examples are *confirmed reservation* and
*tickets purchased*. The signal is not absent on a first pass; it is written by the same actor, in the
same pass, minutes earlier. So the estimate reads the state its own writer is already holding at a
declared ordering point, and **the hub's input contract is unchanged**: nothing is added to the
unconditional list and the conditional item keeps its wording. The degenerate limb survives under its
true condition — a write-stop that fired, or a pre-migration file the tolerant read left unresolved.
A status file carrying no `locked` row is a **measurement**, and renders a real zero that says so.

**Two guard additions ship, and each pins something the release would otherwise have asserted in prose
alone.** `CE-SPREAD-ATTRIBUTION` grades body arithmetic that the marker-and-scalar codes structurally
cannot see: a sentence that credits a spread to a set of entries the corpus beneath it disagrees with.
It is deliberately one-directional and narrow at both ends — a body naming no carrier makes no
attribution and is passed over, a body naming a superset is passed over too, because naming a
point-value entry for contrast is legitimate prose. What is left is exactly the shape that escaped: an
attribution omitting a carrier the corpus holds, which is how a witness came to credit one entry with
a spread that more than one supplies, and passed every arm in its group doing it. The other addition
is a new limb on `CE0` asserting the **join** between the derived class set and the file-to-class map.
Key those two differently — a bare numeral against a `C`-prefixed id — and **neither set is empty**,
so every other limb reads green while their intersection is nothing: every file falls out of the
denominator, the marker census reads zero, and the group reports a confident mismatch against a
fixture that is telling the exact truth. A red naming the wrong file is worse than a silent pass,
because the corpus gets edited toward the checker instead of the checker toward the corpus.

**The shipped category breakdown is not the one the story named, and the difference is stated rather
than smoothed over.** The story asked for local transport, food, activities / admission and
**incidentals**. What ships is Transport, Activities / admission, Nightlife and Food. `Nightlife` is a
real cost class in this engine with its own emitter and its own priced entries, so it earns a row on
the evidence. `incidentals` has **no marker surface anywhere in the corpus** — there is no class whose
entries could carry one, so a row bearing that name would read `undetermined` forever while implying
something had been looked for. It is dropped and said so here. This release's whole thesis is
reporting what could not be filled instead of quietly filling it, and an entry that hid its own
shortfall would do to itself precisely what the artifact refuses to do.

### Added

- **`reference/adr/ADR-018-cost-estimation-method.md`** — the method record: the commitment axis, the
  read edge onto the event-status file, and the questions `ADR-011` handed forward. It states what it
  is still **not** — no scoring formula, no weighting — and carries its refused options with the
  ground for refusing each, including the branch that would have declared the committed limb
  degenerate on a first pass and the one that would have built a second general fixture.
- **`**Entry cost:**` on the activities entry surface** — local currency plus an approximate USD
  figure per person, `free` where there is none, and a `[Source date: …]` bracket copied from the food
  class's `**Price:**` rather than invented. That bracket is what brings the price-staleness rule
  within reach of the activities class for the first time.
- **The keyed `cost:` line in the food, nightlife, transport and activities prompts** — under the
  § 4.5.1 fenced grammar, with the normalized scalar in the currency the prose states and no
  conversion at the marker.
- **An output section in `agents/05-hub-planner.md`** — covering the artifact's coverage reading, the
  estimate and its category table, the commitment split and the pre-trip recommendation, plus the
  write ordering the split rests on and the derivation-bound tripwire restated where a writer meets
  it.
- **A USD projection beside the local-currency total, rendered only where the trip declares a rate** —
  naming the rate and the date the baseline was enriched. Where no rate is declared the projection is
  **omitted**, never computed from an invented one, and **no total is ever summed across currencies**.
- **Preload and cash lines sourced from surfaces that already compute them** — the fare-card figure
  from the transport brief's pass assessment, apportioned to the traveller's present days, and cash
  from the destination baseline's payment norms crossed with category spend. Where either source block
  is absent or unexercised the line renders `undetermined` **with the condition named**, and there is
  no default figure behind it.
- **A per-traveller coverage pair in the body** — its own `P of Q` per row, not a fourth frontmatter
  field. No schema bump: nothing here adds, removes or retypes a field.
- **`CE-SPREAD-ATTRIBUTION` and the join limb on `CE0`** in the artifact-schema suite, grading the
  tracked tree directly and adding no finding code to the validator. The validator declares prose out
  of scope by name and its finding set is frontmatter-only, so a body arm there would cross a declared
  boundary.

### Changed

- **The commitment split reads committed versus on-the-ground.** A payment-state signal does not exist
  anywhere in the corpus, and adding one is a schema change to a class with instances already on disk.
- **The tracked estimate fixture is populated rather than degenerate**, with the narrowed § *Depth*
  clause stated in the fixture's own rule file so it keeps one home for it.
- **Four schema mirrors move with their prompts.** Each restated the decline its prompt carried, and a
  mirror declining while its prompt emits would be the two-home contradiction `ADR-011` already paid
  for once. The activities schema also carried a sentence this release falsifies — that its class was
  the one cost-bearing member with no money label of its own — and it moves in the same change.
- **The estimate schema's closing claim that the class is validated by nothing** is now false for the
  mechanical limbs, so it is rewritten and narrowed to what genuinely stays unreached: the prose
  caveats, the prose-derived ceiling, and the derivation bound.
- **Budget posture may be rendered as a labelled comparison and is never summed into any total.** It
  declares willingness to spend rather than observed price; filling an unreadable item from it hands
  the operator their own number back as an estimate.

### Known gaps, carried rather than hidden

- **The ceiling is prose-derived and therefore not machine-checkable.** The new guard group grades the
  marker population and the rendering limbs, and no arm can grade a range's upper value against the
  sentence it was read from. That is why the ceiling lives in the body and why the coverage counts
  stay marker-only — and § 4.5.1's declared gap, that nothing in this repository reads a prose money
  line against a marker value, is **not** closed here. This release adds no correspondence assertion
  and fails on no disagreement.
- **The grading reaches the tracked tree only.** A user's git-ignored trip directory is unreachable by
  any check in this repository, so a real trip's estimate is never graded. That is the same posture
  the validator already takes over the same population, which makes it a bound on what a green means
  rather than a regression.
- **The rendering limbs that stay unwitnessed are declared with their reasons.** A fully-priced
  estimate is a strictly smaller rendering than the partial one now witnessed, and buying it costs a
  second general fixture for one boolean; the `unverifiable` limb is already unwitnessed and this
  release does not regress it, because the only tracked tree that would read it is pinned in both
  directions by a freeze declaration and can never gain an instance of this class.
- **`incidentals` ships as a dropped category rather than an empty one**, for want of any marker
  surface that could carry it. Re-admitting it is a new entry class, not a row.
- **Separating paid from payable needs a field the event-status class does not have.** It is filed as
  intake rather than taken here, because adding one is a schema change to a class whose instances are
  already on disk.
- **No command verb surfaces the estimate.** The command reference carries none and the estimate is a
  synthesis product, so none is owed by the method record; a verb that surfaces it is a slice of its
  own.
- **The coverage-report capability the validator agent could own is new capability, not a gap.** That
  agent already owns the coverage idiom both the field grammar and the class schema cite by name and
  could audit this class's pair as it audits its own; the mechanical assertion is already covered.

## [0.29.0] — 2026-09-10 — Groups and trip history

Two capabilities land together and turn out to be one idea seen from two sides: **a person's durable
record can be referenced by more things without holding more things.** A group is a set of references
pointing at people; a trip history is the set of references pointing at a person from the trips. In
neither case does the record at the centre gain a field, a file or an index. Both were designed
against the same shipped sentence — the list in `people/README.md` of what the durable form has no
slot for — and neither reopened it. The milestone's head decisions are recorded in `ADR-016` and
`ADR-017` rather than in a single document, each landing before its feature slice and each stating in
terms what it does not decide; the accepted cost of that split is that a reader wanting the whole
design reads both.

**A named set of people is now something you hold once rather than assemble on every trip.** The
person library removed per-*person* re-entry; it did not touch per-*group* re-entry, so the same four
people travelling together for the third time were still four separate link operations every time.
A group record fixes that, and it is deliberately the thinnest artifact in the engine: a display name
on the title line, a list of person ids under `## Members`, and nothing else. Under that heading
there are bullets and blank lines and nothing else — not a sentence, not a note, not a sub-heading.
That shape is not minimalism for its own sake. A record that says *why* a group exists becomes a
record about the people in it the moment it says anything specific, so the absence of a free-text
slot is the privacy property rather than a stylistic preference. **The cost is stated rather than
hidden: there is nowhere to write a note about a group.** The name is where that meaning goes —
`# Tahoe regulars — 2024 crew` is a name, and it is the whole of what a record says about itself.

**A member entry is a bare id, and the edge runs one way only.** No display name sits beside the id,
because a name there would be a second home for the person record's own title line and would go stale
the instant somebody is renamed — names are looked up at render time from each person's own record
instead. And nothing on the *person* side records which groups they are in. That direction was forced
rather than chosen: a back-reference is *group or party composition*, the first entry of the durable
form's no-slot list, and it would outlive deletion of the group it names. One consequence falls out
free — a person may be in any number of groups, because N group records each carry the id and the
person record records no multiplicity at all. Reading which groups someone belongs to means looking
through the group store, which is what `/trip-record group-list` does.

**Expanding a group onto a trip is a point-in-time act, not a live binding, and that is the whole of
the design.** The expansion puts every member on the trip, each linked to their own record exactly as
a hand-made link would do it — and writes **zero bytes naming the group id** into any trip artifact.
Not `trip-context.md`, not the traveller file, not the derived model, not the trip log. So editing
the group later leaves an already-expanded trip byte-identical; there is nothing pointing at the
group to go stale, and nothing to re-sync. A reader will look for a re-sync command and not find one:
its absence is the criterion, not a gap in the build. What the expansion actually copies is the
member's display name, into the places the shipped path already puts it — the roster row and the
traveller filename — and everything durable, passport and needs and preferences and travel style
alike, stays referenced rather than copied. The consequence
survey that a single link runs is **not** suppressed for the bulk case: it runs once per member
writing nothing, and a member whose link would change something is **named by field label, never by
value**, and left out, with the per-member command given as the way to handle them. Echoing a value
into a transcript would be a new copy of personal data in a place erasure cannot reach.

**One property of that absence is load-bearing well beyond groups, and it is what the second half of
the release stands on.** Because expansion writes the same reference field, with the same value, in
the same position as a hand-made link, a group-expanded traveller file is byte-identical to a
hand-linked one. Anything deriving a person's history by inverting that field therefore needs no
group-awareness whatsoever. The property holds by construction — and **nothing tests it**, which is
recorded in both decision records and again below rather than left for a later reader to rediscover.

**Erasure reaches the new store, and it stops at the title line on purpose.** A group record holds
person ids, so it is a location the erase verb must walk: one new reach row, scoped to the member
bullets, removing the subject's bullet and any bullet naming a stub that redirects to it. No
tombstone is written there, and the reason is the tombstone's own: the per-trip token exists to
destroy correlation, and writing one into a cross-trip store would create the stable cross-trip
pseudonym it was minted to prevent. Removal is safe because a member set is variable-length by
construction and a shorter one is still valid. Where removal empties a group or leaves it with a
single member, the group is **reported, never deleted for you**.

**And what the sweep does not reach is now disclosed on both sides rather than discovered.** A
group's *name* is free text, and a sweep that rewrote free text would take the name with it — so a
group called `# Priya's crew` goes on saying so after Priya has been erased. The group store's own
README states it, and the person store's survivor list moved from three to **four** to match. The
fourth is given its own paragraph because it survives for a different reason than the other three:
those are outside the operation entirely — a trip it cannot find, a copy that is not on your machine,
an answer belonging to the trip it came from — whereas this one is a place erasure *does* reach and
deliberately stops short inside. Clearing it is a thing you do.

**The other half of the release answers a question from what the trips already say, and stores
nothing at all.** `/trip-record history` resolves a person's prior trips by inverting the reference
each trip carries, presents them as candidates, and writes nothing anywhere. The person record gains
no field, the store gains no file and no index, and no result is persisted. Four properties follow
and each is checkable rather than asserted: an erasure that removes the references *is* the deletion
of the history, because the references were all it ever was; a merge does not split someone's history,
because the closure follows a redirect at exactly one hop and a stub of a stub is reported as
malformed rather than followed; a party member admitted through the operator fallback has no
reference-bearing file, so no edge and no history, which preserves the consent boundary without a
rule being written for it; and the set is *trips that currently carry the edge*, which is not the same
thing as everywhere a person has been.

**The premise was corrected at the planning gate, and the correction is the part worth recording.**
The criterion as written said a person record could carry the trips that person had taken. Shipped
corpus said it could not — the durable form's no-slot list already named trip history, and the schema
already gave the mechanism, which is that anything trip- or destination-scoped has no slot in a
cross-trip form. So the premise was re-scoped rather than the exclusion widened: **trip history is
resolvable for a person and never stored on the person.** The capability survived intact; the
mechanism it named did not. The two alternatives were each refused on their own prior record — a
back-reference list on the person record is a shape this engine already rejected once, and a cached
index fails the way every cache here fails, silently, returning a plausible and wrong non-empty set.
Resolving on demand is the exact complement of the back-reference: the same information carried with
nothing left behind, so the grounds for refusing the stored form are not mitigated but structurally
absent.

**The engine will not tell you which prior trip is the same destination, and that is deliberate.**
There is no Destination entity in this model and therefore no destination key. The two available
proxies are a free-prose field and a directory-naming convention, and matching on either is a
name-similarity join over a mutable display string — the mechanism this engine already refuses by
name for finding people, and worse here because there is no surrogate to fall back on. So resolution
produces candidates and stops: each is shown as its trip slug and that trip's own destination string,
and a human says which of them count. The robustness argument is worth stating plainly. Under any
automatic-match design, a partial or ambiguous match is an exception branch, and an exception branch
is where a wrong rule hides. Here partial and ambiguous matching is the **general case** — every
candidate is presented and every match is confirmed — so there is no threshold anybody has to defend.

**Where a field is unanswered, the resolution offers a value; it never writes one, and it refuses the
two values a count cannot ground.** One confirmed prior trip offers `once`, two or more offers
`a few times`, and `know it well` is never offered at all, because that is a familiarity claim and a
visit count is not one — somebody may go five times on business and not know a place. `never` is
never offered either, for the reason the whole terminal-state design exists. Where the field is
already answered, nothing is offered: an offer over an answered value is the first step of the
normalisation the carry-through rule forbids. **And no engine path writes either field.** That is a
requirement derived from how the answer is consumed rather than a preference — the depth signal is
read as a party-level aggregate, and a traveller who has not answered abstains from it, so a written
value is indistinguishable from the traveller's own and moves the distribution the plan is built
from. A value that changes the plan is not advisory, whatever its own field says.

**The verb terminates in exactly one of four states, and none of them ever reads as *has not been
here*.** A completed scan that found no edge, a traveller referencing no durable record at all, an
indeterminate read, and a resolution with matches are four different things reported four different
ways, and the three absences behave identically: none yields a value and each leaves the field
unknown. The fourth state was a terminal branch of the resolution before it was a row in its own
table — the behaviour was authored correctly and the table said *three states*, so the enumeration
was false while nothing about the code was. The specific risk that fixing it removes is a later
reader with three tokens and a fourth branch folding it into *the scan completed and found nothing*,
which asserts a completed scan where no scan ran — the absence-of-evidence failure the section exists
to prevent, reproduced one level up. It is now asserted by a guard arm rather than by care.

**Five new guard arms ship, and each one pins a claim the corpus previously made in prose alone.**
The one worth telling is `UW`. A command file's opening region carried a universal — *every verb of
this command writes* — that two of this release's verbs falsify. That sentence stood at two sites; an
earlier commit in this same milestone had already converted one of them, and the survivor shipped
false with every guard green, because it was the site nobody re-read. Repairing the survivor and
leaving the next author the same silence is not a repair, so the conversion was made executable: the
arm splits each command file into its two regions by that file's own rule, derives the read-only verb
set from each verb's own declaration rather than from a list, and fails when a universal over the
verb set stands beside a verb that contradicts it. The other four pin the membership boundary
(`GM`), the outcome enumeration against the branch that reaches it (`DH4`), the roster-count
reconciliation an expansion owes (`TD`), and the erasure reach read from both sides at once —
bullets-only from the group's side (`ER19`) and a four-item survivor list from the person's side
(`ER20`), pinned to one fact rather than to each other.

### Added

- **`groups/`, the second cross-trip store** — contents git-ignored behind a rooted pair, with a
  tracked `groups/README.md` signpost. This is the fourth instance of an arrangement this repo
  already ships three times, so feasibility is demonstrated rather than argued; the leading `/` is
  load-bearing, catching the store at the repo root while leaving the tracked witness under
  `examples/` in the index, and the ignore pair carries a comment saying so.
- **`reference/schemas/group-record.md` and the `C23` class** — in-model, `publish: internal-hard`,
  `writer: operator`, reusing the existing cross-trip sentinel rather than declaring a second. The
  publish posture is the same one a person record takes and for the same reason: anonymisation does
  not help, because in a small named party stripping the names does not strip the identification. A
  group is the twelfth entity in the model.
- **The `group-*` verbs** — `group-new`, `group-list`, `group-add`, `group-drop`, `group-delete` and
  `group-expand`. Every one but the last needs no trip at all and declares so; only expansion
  requires one.
  `group-add` refuses an id that does not resolve and **never mints a person record**, which is a
  different act with its own consent boundary. `group-delete` deliberately does **not** take the
  typed-back confirmation that erasing a person takes: flattening the two would erode a distinction
  worth keeping, since a deleted group is a set of references you can rebuild and an erased person is
  not.
- **`/trip-record history`** — the one read-only verb on a command surface where every other verb
  writes. It reads across trips and is much the narrower of the two that do, opening no trip's
  context file at all and taking each trip's destination and lifecycle from a record block that has
  already run.
- **`reference/adr/ADR-016-reusable-groups.md`** — the milestone's head decision gate: identity,
  store home, membership direction, expansion semantics, erasure reach and the command surface,
  each with the option it refused and the ground for refusing it. Group merge and group split are
  declared **out of scope rather than deferred**, because silence there would read as coverage.
- **`reference/adr/ADR-017-derived-trip-history.md`** — the sibling record: why history is a
  resolution rather than a record, why the destination match is the operator's, why the suggestion is
  never written, and the four terminal states. It carries the coupling between the two records,
  recorded on the side that depends rather than the side depended on.
- **`examples/people-library-demo/groups/grp-4a81.md`** — the tracked witness for the new class, and
  the reason the ignore rule had to be rooted rather than widened.
- **New guard arms** — `UW` and `TD` in the command-taxonomy suite, `GM`, `DH4` and the `ER19`/`ER20`
  pair in the schema suite.

### Changed

- **A new standing rule admits the group-store writes, and a second admits erasure's reach into it.**
  The command's standing clause forbids any write outside a trip's own directory until a rule admits
  it, so the group verbs append one deriving their target and operation classes the way the existing
  rules derive theirs, and erasure's sweep appends another rather than stretching either neighbour —
  the person-store rules fail this write on their own terms, and saying which terms is what the new
  rule is for.
- **Three shipped sentences were narrowed rather than softened.** Erasure's claim to be the only
  irreversible operation on its command surface, and two rules' claims about the one write that may
  delete a record and the one verb that may create one, are each now scoped to the person store.
  Erasure remains the only operation here that destroys personal data irrecoverably, which is the
  property those sentences were protecting.
- **The person store's README gained sections and lost none.** One states that a reusable group is
  a separate store that does not put group composition back into a person record — the link runs one
  way, and there is no line in the person store naming a group. The other states that trip history is
  resolvable without being stored, and that the same one-way direction is what keeps the exclusion
  true rather than merely still true.
- **The class enumeration was renumbered rather than appended past.** Taking the next contiguous
  ordinal cost a short run of mechanical citation edits and keeps the in-model / out-of-model
  partition readable as a range; appending past the closed set would have left a permanent scar that every
  future class widens. A prior record of an earlier renumber was **preserved rather than edited** —
  it records a past act, not a claim about the present numbering.
- **The trip intake form now points at the history verb** where a traveller is already linked to a
  durable record, and says in the same breath that it is an offer and not an answer: ask them anyway,
  record what they say, and leave the field unanswered where they would rather not say.
- **The incumbent trip-roster `group` verb was not renamed.** The verb selector specifies exact
  string equality, so `group` and `group-new` are disjoint tokens with no collision risk, and a
  rename would have been a four-surface cascade performed to make room for a newcomer that does not
  need it.

### Known gaps, carried rather than hidden

- **The guard arm this design owed for its own criterion never shipped.** The solutioning output
  promised a taxonomy arm asserting that no `group-*` verb declares the person store as a write or
  delete target. Measured across every guard suite in the repository: **zero** such arms, against
  controls of 433 and 49 that both fired. The criterion itself is met — deleting a group was driven
  and measured, and it
  left the person store and the trip unchanged — but its negative is prose-only, one release after
  its twin was mechanised. It is a residual, not an acceptance failure, and it is the one item where
  the shipped build is measurably short of what its own design promised.
- **The candidate render omits a prior trip's travel window, and that was decided rather than
  forgotten.** It was carried as an open question and closed on two grounds that agree: the
  destination string and the lifecycle already arrive by value in a block the command file runs
  anyway, so both are free, whereas a travel window would cost opening every candidate trip's context
  file and widen the resolution's read scope from frontmatter-only to a per-trip body read for a
  convenience — and the trip slug already carries the year, which is the temporal cue the window was
  wanted for. The narrower render is also the one that keeps the transcript residual smallest.
- **A group's name is outside erasure's reach.** Now disclosed on both sides rather than closed. The
  name has to be free text for a group to have a usable one; a sweep that rewrote free text would
  take the name with it.
- **The byte-identity property the second slice rests on is ungraded.** A group-expanded traveller
  edge is byte-identical to a hand-linked one, and a criterion covering it was offered and declined,
  so it holds by construction and nothing tests it. If the two ever diverge, a person's history
  under-reports for every group-assembled trip, silently. An ungraded structural property holds until
  something changes it and nothing notices; that is the accepted residual and this is its fourth
  written home.
- **Every arm the history slice ships is structural.** They grade what the corpus *says*, never what
  a resolution *does* — whether a scan finds the right trips is not observable in a tree of prompt
  files, and nothing here pretends otherwise.
- **A partial expansion is reported and never rolled back.** A rollback would itself be writes, and
  the state is recoverable because unlinking is the cheap inverse. No criterion grades this.
- **Relocating the group store stops being cheap the moment real records exist.** Revert does not
  reach a git-ignored tree, so once operators hold group records a path change is a migration rather
  than an edit. That is why the path was settled at the decision record, before the first group was
  ever minted.
- **The class-count literal in the validation script will break again.** It is pinned as a whole
  literal including its count, so this release moved it and the next in-model class moves it again.
  Making the extractor read the count rather than match it is a later card, and it is unowned.
- **The amended four-state criterion lives in a comment, not in a corpus file.** The original text
  above it still reads *three-valued*, so a reader working top-down meets the false version first.
  The corpus itself is correct and now guarded; the ticket history is not.

## [0.28.0] — 2026-09-07 — Person data lifecycle

A person's durable record was given two properties it did not have: a settled answer to who may hold
one, and a way for a field on one to say when it stops being trustworthy. Both questions had been
left open on purpose in earlier records, each carrying a note saying it would be answered in a later
slice. This release is that slice for both, and one of the two answers is that the question cannot
be answered the way the capability statement had assumed it could.

**A party member's durable record does not extend across trips, and that is now closed rather than
deferred.** The class is precise, and its precision is what makes it hard. It is a person the
organizer added to a trip and whose needs the organizer supplied — someone who authors nothing, who
has no source file by design, and who does not know a record about them exists. Everyone else
holding a durable record here put themselves there. The exclusion already shipped, but it shipped as
a preference awaiting a better idea: both of the records that stated it named a condition under
which it would reverse, which was that a consent mechanism turn up that the third-party-data record
would admit. Nobody had enumerated what such a mechanism could look like, so the door stayed ajar by
default rather than by decision.

Enumerating it closed it. The mechanisms considered were an organizer attestation on the record,
direct consent by the subject, a deferred or countersigned consent that mints the record
quarantined, a pseudonymous continuity that carries needs forward without a stable key, and an
organizer-mediated carry-forward that offers the prior trip's values at intake and mints nothing.
Each either terminates in the artifact the earlier objection refused, or is the opt-in path that
already ships and reaches a different population entirely, or cannot be built at all for want of an
admissible join key — the one remaining candidate key being the display name, which the
person-library record forbids in terms because it resurrects the same-name collision the surrogate
key exists to prevent. The reason the space is empty is structural rather than a failure of
invention. The original objection rejected a proxy profile *"notwithstanding its more explicit
consent story"* — that is, in spite of the best consent apparatus on offer — so the objection
attaches to the artifact and not to the paperwork standing beside it, and no property of a consent
mechanism discharges an objection to the thing the mechanism authorises.

Where the question actually fails is revocation, and that limb is worth stating on its own because
it is the one a reader will want to argue with. Erasure in this engine is total over its declared
reach and follows a record into archived trips. It is also organizer-initiated and addressed by the
record's opaque key: somebody types that key at a terminal. A person who never asked for the record
does not know it exists, does not hold its key, and has no channel to that machine. Consent whose
withdrawal only a third party can perform is not consent. The approval record's attestation ceiling
says the same thing from the other side, and this is its first application to consent rather than to
approvals: unforgeability requires the verifier to hold strictly less than the signer, and here the
organizer both signs and verifies; detectability requires a surface on which the subject can notice
a discrepancy, and this record is git-ignored and non-publishable by the rule that permits it at
all. Neither floor property is reachable. That is what converts *we choose not to* into *the
architecture cannot mean it*.

The cost is real and is written down rather than minimised. A party member's needs are re-stated by
the organizer on every trip, and that cost falls on the person least able to advocate for themselves
— the exact asymmetry the person-library work set out to reduce. What it buys is that the person
least able to consent does not acquire a cross-trip identity artifact they cannot ask to have
deleted. Nothing executable changed for this: no schema field, no command verb, no agent prompt and
no fixture. There is nothing to guard, because the refused artifact has no creation path today.

**The other half of the release gives a durable field a way to expire against the trip it is being
used for, rather than against today.** The record already admitted a suffix mark saying a field is
valid through a given month, and a lapsed value already composed to unknown and was reported rather
than used. What was missing is what the horizon was compared against. Expiry was defined as a month
earlier than the current one, and every surface that described it described it that way. So a
passport valid today and lapsed before a trip eight months out passed silently — and it is checked
against, not merely stored, because that field exists so entry requirements can be tested against a
traveller's nationality and document dates. A record correct in one year is wrong in another, and
nothing asked. Trip-scoped capture had hidden this, because the value used to be re-entered on every
form; making the field durable is what creates the decay, so the mechanism is owed by the durability
decision itself rather than bolted on beside it.

A horizon is now compared against a reference month, which is the later of the clock month and the
trip's own term. Taking the later of the two is what keeps the change monotone: it can only move a
value from usable to not usable, never the other way, so nothing already written to disk needed
auditing and no value that reads expired today quietly becomes acceptable. The boundary month
prompts instead of passing. The intake form asks for the month a document is valid through and
deliberately never asks for the day, so a passport expiring on the fifth and a trip running to the
twentieth of the same month cannot be told apart at the precision the form collects — and when a
design can only choose which way to fail, the cheap error is the safe one. That is the single
behaviour change beyond the clock-to-trip swap: a document lapsing in the current month now prompts
where it used to pass.

Which fields owe a horizon became data rather than code. The classification table gained a per-field
axis whose values are `required` and `admissible`, lifted from the schema's own sentence about the
mark, with the passport field its sole `required` member. Admitting a second member is a table cell
and a matching guard expectation — no rule, no extractor, no agent prompt and no fixture outside
that member's own — and nothing anywhere branches on a field's name. Reporting split in two, because
a traveller who never recorded a validity month reads identically to one whose passport has already
lapsed while their remedies differ by weeks of lead time. The existing disposition narrowed to a
horizon genuinely earlier than the reference month; a new one carries every other way a value fails
to be shown usable — the boundary month, a present but unparseable mark on any field whatever its
axis, a `required` field carrying no mark, a trip term that will not resolve, and a trip whose title
month and departure month disagree about which year it ends in. Each selects its own remedy on the
same line. Both compose to unknown, so the projection is shared and only the report differs.

Re-confirmation adds no write. The acceptance criterion looked like it forced one, and the finding
is that it forces none: the store's permitted mechanical writes are qualified as authoring no value,
and a re-confirmation authors one, which places it outside that enumeration's subject matter rather
than making it an exception to it. The path already exists and the corpus already names it — the
record's dominant write path is a human editing it in an editor, and the retention rule already said
a lapsed field stays lapsed until someone updates it. So no verb was added and the schema was not
edited. A report line may name a field and a remedy; it may never carry, quote or offer a candidate
value, which is the bound that keeps a horizon prompt from becoming the solicitation that
composition is forbidden to make.

**That mechanism shipped only because Dev Testing failed it, and the failure is worth recording
because of what it says about the tests rather than about the code.** The first implementation read
the trip term from the derived planning-day blocks by a first-match ladder. It was written
faithfully and it could not resolve a month at all: neither block carries a year in any shipped
instance or in the template, so the fallback fired universally and the predicate reverted silently
to the clock. The change was a no-op against its own acceptance criterion. Nothing anywhere graded
the difference — the suite asserted the axis, the fixture and the fail-closed scan over passport
bullets, and graded the predicate itself with nothing, while the tracked fixture's own marks both
sit in the past, so its verdict is identical under the clock predicate and under the trip predicate
and distinguishes neither from the other. The suite was green whether the feature was present or
absent.

The term now comes from the trip's title line, whose shape the template declares and whose month and
year a command verb owns, refined upward within the same year by the derived departure month where
that falls later. The derived blocks were rejected on evidence rather than on cost: they have no
writer at all, so emitting a year from them is unreachable rather than expensive, and every existing
file would have predated the format change permanently. And the release added arms that go red when
the feature is deleted. The verdicts are declared per case in the document itself, each case
carrying its verdict under the trip predicate and under a clock-forced control side by side, and the
arm that matters most fails when every case's two verdicts agree. A table that distinguishes nothing
is exactly what let the first implementation ship green, so that failure mode is now an assertion
rather than a hope. Each added arm was demonstrated red before it was demonstrated green, against
mutants of the shipped resolver rather than against an argument about it — including one control
added after a mutation showed the existing controls were blind to the resolver's month-name guard,
which a bare year on a title line would otherwise have slipped past as a well-formed term.

What a user meets is small and worth knowing. A passport lapsing in the current month now prompts. A
horizon lapsing after today but before a future trip ends now prompts, which is the defect the work
exists to close. A mark nobody can parse now prompts on any field. A trip whose term will not
resolve prompts on a field that owes a horizon, rather than degrading quietly to the clock. And a
party member's needs are still re-stated on every trip, deliberately, for the reason written above.

### Added

- **`reference/adr/ADR-014-cross-trip-consent-refusal.md`** — enumerates the consent-mechanism space
  for a party member's cross-trip record and closes it permanently rather than deferring it. It
  states the consent question in full — who consents, to what, at what moment, how it is recorded
  and how it is revoked — and the last two limbs are the finding: no recording surface exists, and
  the subject cannot exercise revocation. Grounds are given so that each stands alone.
- **`reference/adr/ADR-015-durable-field-validity-horizon.md`** — settles what a horizon is compared
  against, which fields owe one, how a lapsed value is reported, and why re-confirming one adds no
  write to the person store. It records the rejected candidates for the trip term with the evidence
  that rejected each, including the one that shipped first and did not work.
- **The reference-month section and the `Horizon` axis in `reference/data-model.md`** — the axis
  sits immediately after `Scope` because both class extractors in the schema suite read fields by
  positional index, and a column inserted earlier would leave them grading a class-blind table while
  the suite reported green. That coupling is recorded in a comment beside the table, where an editor
  reordering columns will meet it.
- **A horizon-verdict-cases fence in the same document, read live by the suite** — each case
  declares its verdict under the trip predicate beside its verdict under a clock-forced control, so
  the two columns differ in exactly one variable. It exists because no tracked tree pairs a person
  reference with a trip window: the tree carrying a reference has no trip-context file, and every
  tree with one carries no reference, so no end-to-end witness for this mechanism exists or can
  cheaply be made to.
- **The `HZ` group in `scripts/test-artifact-schema.sh`** — grades the axis, the membership, the
  mark on both field scopes, a fail-closed scan for a real passport value anywhere in the tracked
  tree, the payload grammar, the fence's own vocabulary, monotonicity, the resolver's totality over
  tracked instances, the New-Year window, and the discrimination arm that fails when the case table
  stops distinguishing the two predicates.
- **`examples/people-library-demo/people/psn-9d42.md`** — the first tracked instance of the validity
  mark in this repository, carrying it on a slot-scoped field, on a block-scoped needs block, and
  beside an unmarked block in the same section so the mark reads as a property of the block rather
  than of the section or the file.

### Changed

- **The record side's third state is decided against the reference month rather than the clock.**
  The state count did not move, so the totality proof and the class and scope totals are
  arithmetically untouched — the third state was re-parameterised rather than joined by a fourth.
- **Every surface that described expiry against the clock now names the reference month and cites
  its normative home** rather than restating the resolution rule: the record schema, the enrichment
  agent's trigger table, and the retention section of the people library's own README.
- **The person-library record's exclusion clause was amended in place**, and the third-party-data
  record now points at the closure. The clause had called an unverifiable attestation the only
  candidate the objection had measured; it now calls it the candidate nearest to admission, which is
  what the enumeration showed. The conclusion gets stronger rather than weaker: the space is not
  merely exhausted, it is closed.
- **The reference-month prose now states the rule the resolver actually runs.** It had described
  taking the last four-digit year on the title line and the month name before it; the resolver takes
  the last year *that a month name precedes*, which is a different rule and the better one, and the
  non-resolving condition is the absence of that pair rather than the absence of a year. The same
  two-clause correction was applied to the decision record that had inherited it.
- **The rationale column of the classification table moved one position right**, and the single arm
  that reads it moved with it. Running the suite with the column added and that arm unmoved
  reproduced the break loudly rather than silently, which is that arm's own guard working.

### Known gaps, carried rather than hidden

- **The passport slot has no tracked witness carrying a real horizon, and never will.** The class
  forbids a tracked file to carry a passport value at all, so the only demonstrable instance is one
  the repository may not hold. The fixture demonstrates the mechanism on other fields instead, which
  is possible only because the mechanism is field-general — a passport-shaped implementation would
  have had no safe witness whatsoever. This is a permanent residual by design.
- **The trip term rests on a title line a human writes.** A trip whose title is never restated
  resolves a stale term. That is a self-inconsistent trip file either way, and one edit to the title
  line clears every prompt on that trip at once, but nothing here repairs it.
- **The New-Year clause has residuals of its own.** A year-spanning trip carrying no derived
  departure month is undetectable at month precision, so the clause is silent on it. And where the
  title month and the departure month are far apart, the disputed window is correspondingly wide and
  a stale title on a past trip can prompt. That tail was taken deliberately: capping the window
  leaves a genuine multi-month year-spanner silently uncovered, which is the gap the clause exists
  to close.
- **The reference verb still passes the clock while composition uses the reference month.** It
  answers *which record* rather than *is this record usable for this trip*, so the divergence is
  designed rather than accidental — but it is documented at both surfaces rather than resolved.
- **A file-less party-member entry still has no reference bearer**, which the person-library record
  types as a named gap. Under the refusal it stops being a coverage hole, because the class it would
  serve holds no cross-trip record to discover; it does not stop being a gap.
- **The retention posture stated in the trips directory's own README is still falsified by the
  shipped erasure verb.** It is adjacent to this work and was deliberately not fixed inside it; it
  is tracked on its own card.

## [0.27.0] — 2026-09-07 — Corpus hygiene fast-follows

The previous hygiene release closed its own record with an admission. It existed to remove a class
of defect — a count asserted in prose that goes stale when its subject moves — and that class came
back again and again inside the work of removing it, including in prose that passed every required
check green. Every instance was caught by somebody reading. None by a gate. The note ended by saying
that the gap which remained, that nothing detects the next one, was tracked rather than closed. This
release closes it, and closes it at the level of the class rather than the instance.

A required check now reads the tracked markdown corpus and fails when the repository makes a claim
about itself that nobody can check. It looks for a count asserted about a countable population while
carrying no re-derivable basis; for a document cited by bare filename where that document has a
directory-qualified home somewhere else in the tree; and for a `path:line` locator, which is the
least durable reference form there is — it rots on the next insertion above it, silently, and then
points at whatever moved into its place. A count is not a defect for being a count. It is a defect
for being unreproducible, and what separates the sound sentence from the rotting one is whether a
reader who does not trust the number can re-derive it without redoing the measurement. So a count
that names the commit it was probed at is admitted, and so is one sitting inside a region
regenerated from its source, one that writes out its own arithmetic, and one pinned to a population
that several homes agree on. Each of those forms was already in use somewhere in this corpus before
the convention was written down, and the decision record ratifying it names an existing example for
each rather than inventing a rule.

The unit of the defect is the sentence, and that was measured rather than preferred. A basis usually
sits a line away from the count it grounds, so a line-anchored reading splits the two and reports a
sound count as unfounded. Flattening to the paragraph fails the other way, and worse: a single
exemption token blinds every sentence around it, and a paragraph-flattened probe returned clean on a
historical revision that provably carries this work's own motivating defect. A probe that reports a
known defect clean is broken, not reassuring. The suite therefore grades sentences, and it carries
an arm that replays that real revision out of history — the only arm here graded against something
the repository actually shipped rather than against a fixture its own author wrote.

The corpus was not clean on the day the rule started being enforced, and the residual is declared
rather than forgiven. Every file still carrying an ungrounded assertion is listed with its own
population in a fence, and the check compares the tree against that fence in both directions. A file
that gains an assertion turns red; so does a file that loses one without its row being updated; so
does a row naming a file that no longer exists. Comparing in both directions is what makes this a
pin instead of an allowlist. An allowlist entry blinds a document permanently, and the place this
defect actually recurred was the next assertion inside a document that already had one.

What the check does not do is written down too, because it was measured at the review gate and the
decision record had overclaimed it. The check confirms that a recognised basis form is present
beside the count. It never follows what that form names: a commit-shaped token that is not a commit
in this repository still reads as an anchor, and the bare word "baseline" still exempts a sentence.
So it stops drift, and it does not stop an author who deliberately writes a false basis. That is a
real property and a useful one, and it is now stated as what it is rather than as something larger.
Hardening those recognisers was considered at the same gate and deliberately left for later.

The artifact-schema suite gained the same shape of assertion in the group that guards the intake
template's starred fields. That group could already emit a set of violation codes, and whether each
code had an arm proving it could fire was held by hand — which is how codes shipped unarmed the
first time, with their branches live and the suite green either way. The suite now reads the code
set out of the emitting function's own body on every run and compares it, in both directions,
against the arms that actually ran. A code added without an arm turns the suite red instead of
sitting latent, and neither the codes nor their number is written down anywhere for somebody to keep
current.

Away from the gates, the release fixed what a reader actually meets. Somebody handed the traveller
intake form is now pointed at a worked profile, including the reader this repository could not
previously reach at all. The form is long, and a person filling one in had nothing to compare it
against — the only link to a filled-in example lived in the README, which is not a document that
travels with the form. On a group trip the common case is that the file is handed to someone with no
checkout of this repository whatsoever. The template's own guide now names a worked profile, says
plainly that the link will not open if the form arrived on its own, and tells the reader to ask
whoever sent it for that file as well; and the command that hands the form out now says to send the
worked profile alongside it.

The data-architecture demo agrees with itself again. Its derived planning-days section opened by
asserting that every traveller's window and origin basis was the trip's own — a universal the table
directly beneath it falsified, because one traveller's basis reads as unknown there. The earlier
release had added a correct restatement below the wrong sentence without touching it, since its
authorisation covered insertions only. The sentence now says what the table says. The fixture's
README also tells a reader at the entry point what the fixture is: it renders a per-traveller table
that the single-origin collapse rule would delete, on purpose, to expose the basis values the
collapse hides, and it points at the fixture that does render the collapse. The exemption had been
marked inside the governed section, which reaches the reader who reads the label and not the reader
who copies the structure.

Nothing here changes how a trip is planned. No command gained a verb, no artifact changed shape, and
no output reads differently. This is the repository's own quality, and it is the class-level
completion of a release that closed the same defects one instance at a time. What it buys is that
the next instance fails a check instead of waiting for somebody to read the paragraph.

### Added

- **`scripts/test-corpus-hygiene.sh`, and the workflow that runs it as a required check** — it
  grades the tracked markdown tree for a count asserted about a countable population while carrying
  no re-derivable basis, for a document cited by bare basename where that basename has a
  directory-qualified home, and for a `path:line` locator. The unit is the sentence, chosen after
  the line and the paragraph were each measured against this corpus and each failed in its own
  direction. Its control group builds a synthetic tree on every run, and carries an arm that replays
  a defect this repository actually shipped, read out of history — which is why the workflow checks
  out full history and why that arm fails rather than skipping when the blob is unreachable.
- **`reference/adr/ADR-013-count-assertion-basis.md`** — ratifies the authoring convention the gate
  enforces, so the rule is written down before it is enforced rather than after somebody argues with
  it. Each admitted basis form names an example already in use in this corpus rather than an
  invented one, and the record states what the gate cannot see beside what it can.
- **The `count-assertion-digest` fence in `reference/data-architecture.md`** — the residual the
  corpus carried on the day the rule began to be enforced, declared per path rather than forgiven.
  The comparison runs in both directions: a declared file that gains an assertion fails, one that
  loses an assertion without its row moving fails, an undeclared file carrying one fails, and a row
  naming a file that no longer exists fails. That is what makes it a pin rather than an allowlist,
  which would blind a document permanently at exactly the place this defect recurred.
- **A code-set-to-arm bijection over the starred-field group in `scripts/test-artifact-schema.sh`**
  — the codes that group can emit are read out of the emitting function's own body on every run and
  compared, in both directions, against the arms that actually ran. Neither the codes nor their
  number is written down anywhere for somebody to keep current.
- **A worked profile named in the intake template's own guide** —
  `examples/people-library-demo/travelers/noor.md`, described there as this same form with real
  answers written into it. The guide says plainly that the link will not open if the form arrived on
  its own, and tells the reader to ask whoever sent it for that file as well.

### Changed

- **Both commands that hand the intake form out now say to send the worked profile beside it.** The
  only pointer to a filled-in example lived in the README, which is not a document that travels with
  the form, and on a group trip the common case is that the form reaches somebody with no checkout
  of this repository at all. `/trip-new` and `/trip-record` each name that file on the hand-off
  route.
- **The data-architecture demo's derived planning-days section agrees with its own table again.** It
  had opened by asserting that every traveller's window and origin basis was the trip's own — a
  universal the table directly beneath it falsified, since one traveller's basis reads as unknown
  there. An earlier release added a correct restatement below the wrong sentence without touching
  it, because its authorisation covered insertions only. The sentence now says what the table says.
- **That fixture's README says at the entry point what the fixture is.** It renders a per-traveller
  table the single-origin collapse rule would delete, on purpose, to expose the basis values the
  collapse hides, and it now points at the fixture that does render the collapse. The exemption had
  been marked inside the governed section, which reaches the reader who reads the label and not the
  reader who copies the structure.
- **Bare-basename citations in the decision records are directory-qualified.** ADR-001, ADR-009 and
  ADR-011 each named a document by filename alone where that document has a durable qualified home,
  which is the citation-form class the new gate grades. Qualifying them is the same edit the gate
  now asks of anybody who adds one.

### Known gaps, carried rather than hidden

- **The gate confirms that a recognised basis form is present, and dereferences nothing it names.**
  A commit-shaped token is never looked up, a derived-region marker is never matched against a
  generator that writes it, and the bare word `baseline` is taken at face value — so a fabricated
  anchor passes on shape alone. What the gate stops is accidental drift, the count written in good
  faith that goes quietly stale when its population moves; it does not stop an author who
  deliberately writes a false basis, and it could not be made to without resolving every anchor a
  sentence names. The decision record states that boundary now. It had overclaimed the property when
  first drafted, and was corrected at the review gate rather than after a reader trusted the
  stronger reading.
- **An admitted basis form the sentence grader cannot recognise is carried by the fence rather than
  by the sentence.** Agreement-pinning is a property of several homes agreeing, which no single
  sentence carries, so nothing in the grader detects it. The date half of the anchored-measurement
  form has no recogniser either: the implemented arm reads a commit-shaped token and the phrases
  `probed at`, `as of` and `baseline`, and nothing in it reads a date as the moment a count was
  probed. Authoring to either form is still sound authoring — the sentence registers as a residual
  site, and its fence row is where that is carried.
- **Branch protection does not require a branch to be current with its base before it merges.** So a
  pull request can merge on a check result computed against an older base, and this gate — required
  though it now is — can report green over a tree that is not the tree the merge produces. Nothing
  here changes that setting; it is recorded because a required check reads as a stronger guarantee
  than it is, and the gap it leaves is silent.
- **The suite does not execute its own uncovered-code failure branch.** Its coverage verdict carries
  a red path for a violation code that no arm exercises, and no run reaches that path, because no
  code in the tree is uncovered. What the control arm establishes is the comparison sitting behind
  the verdict: an unarmed code appended to a copy of the emitting function's body moves the
  uncovered set, and the new member is that code. The branch that would report it is grounded on
  that, outside the suite's own verdict rather than by running it.

## [0.26.0] — 2026-09-06 — People library adoption

The previous release gave a person a durable record and gave every trip a reference to it instead of
a copy. It helped exactly one user: the one starting fresh. Everybody already using the engine had a
folder of filled traveller profiles holding precisely the facts a record wants — a passport's
issuing country, a standing allergy, how they like to travel — and no way across. They got the new
intake cost with none of the saving, and the only route the documentation offered was an instruction
to move the durable answers by hand into a store they had never opened.

This release is the crossing, and it goes both ways. A traveller profile already written inside a
trip can become a durable person record: offered one file at a time, confirmed against a preview,
and **copied rather than moved**, so the profile it came from keeps planning exactly as it did
before. And where a record already exists and a trip holds a separate profile for that same human,
linking the two now surfaces **every field where they disagree, with both values, before anything is
written** — the operator decides each one, and abandoning leaves both sides byte-identical.

**Taking the offer turns a quiet file into a permanently noisy one, and that is disclosed here
rather than discovered.** It is the unavoidable consequence of copying instead of moving: afterwards
both sources carry the same values, and a resolving reference is the last thing the divergence rule
needed to start firing on a file that had nothing to diverge from before. So the next enrichment
pass reports every field the extraction moved — each standing field as a redundant override, each
person-scoped need block as a class violation whose rendered advice is *move the value into the
record*, advice the run has already carried out and which therefore cannot be acted on as written.
**Nothing is unsafe, nothing is lost and nothing is deleted.** The reports are information, no
replanning is implied, every composed value stays correct, and a file can carry them indefinitely
and plan correctly — which is what makes this a disclosure rather than a defect. An operator who
wants them gone removes the now-redundant trip-side lines by hand. No command here will do it for
them, and the one that creates the record is specifically forbidden to.

**The reconciliation survey puts record values on the screen, and that is a cost rather than a free
choice.** What the gate asks is whether to link, and a field label alone does not answer it:
*Passport* says where the two sources disagree without saying what the disagreement is, and the two
branches of the decision differ precisely in which value the trip ends up planning on. So every row
carries its pair — not the adjudicable subset alone, because scoping the values down leaves the
ordinary case stopping the operator with a list of field names and nothing beside them. The residual
is filed rather than denied: the erasure reach table already types the session transcript as a
location it *reports* and does not sweep, and a rendered pair is exactly the echo that puts a value
there. It survives the operator declining. The alternative — revealing values one field at a time on
request — was refused because it reconstructs the same residue by a route that looks harmless at
each step.

**An architecture record was amended, and it is the first amendment to a ratified decision in this
corpus.** Three sites in the people-library record assigned *redundant-override normalization* to
enrichment — the reasoning about why an override is reported rather than dropped, the enrichment row
of the record's own *what this does not decide* section, and a citation pointing at the data model
as the rule's source. The rule had been resolved the other way while this milestone was still in
build: composition **reports** a redundant override and does not normalise it, the trip-side line
stays where it is, and removing it is a human act. The third site had quietly become a citation to a
rule its target no longer carried. All three now read *reporting*, corrected in place rather than
softened, and the record's status line says it was amended and when. **No decision changed.** The
record had already recorded the enrichment mechanism as *not decided here*, so what it held about
that mechanism was a description, and a description that has gone wrong is corrected rather than
superseded.

The measurement that shaped the extraction verb contradicted the rule the work started from. That
rule was drafted as *every value it copies is single-valued* — read against the two fixtures the
design nominates as its own witnesses, it refuses the extraction on **both**. Each carries
`Category` twice and `Specific` twice, and both labels are block-scoped, where the classification's
own rule says repetition is user data rather than a defect: a second dietary need is a second need,
not a duplicate to resolve. The clause is now scoped to the slot-shaped fields it was actually
reaching for, and the assertion that caught it grades the fixture property that makes the two
readings differ, so the wider reading cannot return silently.

Two parse-layer misses were reproduced rather than reasoned about, and both are the same shape: a
plausible pattern that finds most of the population and loses the part that matters. Anchoring on a
plain bulleted label silently drops every starred field — and the canonical person-class field is
starred in both intake forms, so a star-blind reader understated the person-class population from
ten fields to eight while every other check stayed green. Matching a section heading by exact
equality misses every repeated block, because the corpus identifies a field by its section *and* its
label and those headings carry trailing prose. Each is graded by running two readings of the same
instrument and requiring the correct one to find strictly more, which is a control arm rather than
an assertion about a number.

### Added

- **`/trip-record extract <name>`** — builds a durable record from one traveller profile's own
  answered standing fields and points that file at it. One file per run: there is no bulk pass, no
  `--all` and no upgrade sweep, because a durable cross-trip record about a person is not something
  to create in a batch nobody reviewed. The preview names fields and shows no value but the display
  name, and the record is written before the reference, so a failure leaves an unreferenced record —
  an ordinary state — rather than a reference resolving to nothing, which the data model types a
  defect.
- **A pre-write survey on `/trip-record link`** — the verb composes the traveller twice, once for
  the state the file is in and once for the state the write would create, and reports the
  difference. It reports and does not merge: no row carries a verb, an offer or a suggested action,
  nothing schedules it, and it writes no value into the record in either direction. Where the survey
  is empty the link is a cheap write; where it is not, it is a gate, and the gate sits before the
  write so declining costs nothing.
- **Two guard groups over the new surface**, where previously a search of the suite returned no
  assertion of any kind over the link verb or the composition it now performs.
- **A store README that documents adoption rather than only structure** — what linking costs when
  you leave a redundant line in place, why repointing an existing link is the branch worth reading
  twice, and what an erasure cannot reach, each said plainly instead of left to be discovered.

### Changed

- **The retention posture in the trips signpost stops asking for handwork.** It had told users to
  move a pre-store profile's durable answers into the library themselves; it now names the verb that
  does it. Its standing instruction not to copy a profile forward into the next trip is unchanged —
  that advice was always right, and until this release nothing implemented the alternative it
  pointed at.
- **The first-run path carries the three commands that connect the two halves of intake**,
  explicitly marked as *not* first-run steps. They are described where the profiles are described
  because that is where a reader meets them, and none of the three is required to plan a trip.
- **The data model's rule for a standing field both sides answer.** A trip value equal to the
  record's used to be documented as normalized away at enrichment; it is reported and left in place,
  and the line goes only when a human takes it out.
- **The per-traveller source is described as composed rather than as a single file** — the facet set
  spans both intake forms since the split, and the section that enumerates facets now says so
  instead of implying a traveller's answers all live in the trip.

### Known gaps, carried rather than hidden

- **Nothing runs either verb.** This engine's agents are prompt files rather than executable code,
  so no suite here can perform an extraction, or a link, and watch what it writes. Both new groups
  grade the state of the tracked witnesses — which is what fixes the verdict a correct
  implementation would reach on them — plus the parse-layer properties whose failure is measured
  rather than hypothetical. That is the same boundary the erasure fixture already stands on, and it
  is stated so the limit is not mistaken for cover.
- **The reconciliation is adjudicated one field at a time, and a batched apply is not a convenience
  being withheld.** Toward the record, the standing write rule fixes the granularity at one named
  field with one echoed pair, so widening it is an amendment to that rule rather than a feature of
  this verb. Toward the trip, the bar is sharper still: a multi-field deletion in a human-authored,
  git-ignored tree is recoverable from nothing, while leaving a line costs one report line per pass.
  It is a real cost on a wide survey, and it is charged where the survey is widest.
- **The transcript residue has no remedy, only a disclosure.** The values a survey renders are in
  the session, the erasure reach table names that location as one it reports rather than sweeps, and
  nothing in this release changes that. Under-showing costs a keystroke; over-showing is permanent —
  the trade was made toward the cheap error, and what remains of it is written down here rather than
  argued away.

## [0.25.0] — 2026-09-05 — Command verb discoverability

The trip commands take verbs, and until this release you had to already know the verb in order to
type it. `/trip`, the primary entry point, declared no `argument-hint` at all — commit to it and the
line went quiet. Three of its siblings did declare one, and each rendered `<verb>`: the argument's
*shape*, never its domain, which tells a reader that a verb belongs there and nothing whatever about
which. There was no complete list to fall back on either. `reference/` carried ADRs, schemas and
specs but no command reference, and the README's first-run table was partial by design and said
so — an honest disclaimer pointing at nothing.

This release gives each command a description that names what its verbs are *for*, a hint that
enumerates them, and a `reference/command-reference.md` carrying the whole surface: every verb, its
argument signature, and the trip state it requires before it will run.

The decision that shaped every other one was a measurement that contradicted the premise the work
started from. The card assumed `argument-hint` is what the command picker shows. It is not. Read
against the installed CLI's own renderer, the field draws as dim ghost text on the input line, and
only once a `/`-prefixed value has been typed — the moment at which the picker's suggestions have
already been cleared. The picker row renders `description`. The hub re-verified this independently,
with a differently-shaped probe, and reached the same conclusion. So the design stopped asking one
key to do three jobs and gave each of the surface's three moments one job apiece: `description`
names the verb domain while you are browsing, `argument-hint` enumerates the verbs at the instant
you are choosing one, and the reference carries the set for when you want all of it. The work did
not change; the claim the release made about which surface delivers it was wrong, and correcting
that before shipping belongs in this record rather than out of it.

No length constant entered the repository, and its absence is a decision rather than an oversight.
The rendering budget is the terminal's, mediated by a CLI this repository does not own, does not
version and cannot pin — committing a number would assert a fact about someone else's release that
nothing here could keep true, and would one day fail for a reason no contributor could act on. The
check therefore grades verb-set agreement and never length. `/trip-record` is the one command whose
list does not fit inline at the 80-column floor: it carries what fits, marks the truncation with a
token the verb rule ignores by construction, and its description points at the document. That
*pairing* is what is mechanically graded, rather than the size of either half.

The magnitude the work was scoped against had gone stale, and it mattered more than a magnitude
usually does. The milestone's own graded success indicator named a verb total the previous release
had already moved — the people library added verbs to `/trip-record` after this card was written. A
reference built to the old figure would have shipped short **while the indicator read green**: the
failure where the artifact and the measurement are wrong in the same direction and each confirms
the other. Both were corrected at the planning gate, and the correction is recorded as a re-scope
rather than a resolution, because the defect still reproduced — only its size had moved.

One consequence of that staleness was visible to every user and nobody had noticed it.
`/trip-record`'s description still covered the verbs the command had when the sentence was written:
`link`, `unlink` and `promote` had acquired no phrase, and `erase` — the one irreversible act
anywhere on this surface — was absent entirely from what a user sees. A description is not a
changelog and does not owe an entry per verb, but the verb that erases a person is not the one the
picker should forget to mention.

The reference is derived rather than remembered. The repository already stated the verb set in seven
places and machine-cross-checked every one, so an eighth statement that nothing graded would have
been a regression wearing a feature's clothes — the first uncomputed enumeration in a corpus whose
discipline is that enumerations are computed. The document instead carries a marker-delimited region
that the existing taxonomy guard recomputes from the command files' own requirement tables and
compares on every run, printing the block it expected when the two disagree, so a divergence is
repaired by a paste rather than a hunt. That the region comes from the guard's existing extractor
rather than a second one is the whole reason this form was chosen over a generator.

A check that still passes once deleted is not a check, so the new guard group's deletion-sensitivity
was demonstrated rather than asserted. Removing the reporting group fails the assertion inventory in
one direction and removing the control arms fails it in the other — but there is a third mode that
neither direction can see, in which the checker is quietly unwired from the real command tree while
every assertion id stays emittable, surfaced and armed, and every fixture still passes. That mode is
caught by a vacuity guard, which refuses to report a comparison that did not happen.

One thing changed at the last gate. `/trip`'s new description named a domain for every verb the
command declares but one: `schema` mapped to no phrase. The obvious repair is to append a clause,
and appending was the wrong move — truncation is tail-first, so a longer sentence would have pushed
text that was already earning its place past the cut in order to rescue text that was not there
yet. The sentence was re-read instead, and its trailing restatement of mechanism gave way: saying
that the command resolves the trip and then runs what you typed does not name a verb domain, and the
body below already states it normatively. The description ended up **shorter than it started while
gaining a domain** — an outcome an append could not have reached.

No verb count appears in anything this release authors, here or in the reference. The set grows, and
a number standing beside it reads its own growth as drift.

### Added

- **`reference/command-reference.md`** — the whole command surface in one table: every verb, the
  argument signature its own section heading states, and the lifecycle, mode, destination and depth
  it requires. The table sits inside a marker-delimited region recomputed from each command file's
  requirement table on every guard run; the prose around it explains how to *read* the table and
  deliberately names no verb and no total, because a second statement of the set is a second thing
  to keep true.
- **An `argument-hint` that enumerates verbs on every trip command that takes one.** `/trip` had no
  such key at all and now carries its full list; `/trip-decommission` and `/trip-publish` replace
  `<verb>` with theirs, the slug flag still fitting beside it. `/trip-new` takes a destination and
  year rather than a verb, so its hint was already correct and is left alone.
- **Group `H` in the command-taxonomy guard** — five assertions, five control arms, five fixture
  defect modes, and no SKIP path: an absent reference document is a hard failure rather than an
  expected skip, because declaring the group skippable would convert a red into a silent pass over
  an unshipped surface.

### Changed

- **Every trip command's `description` now leads with its verb domain rather than its role.**
  Truncation is tail-first, so the visible prefix is the scarce resource and a label spends it
  saying nothing. `/trip-record` gains the domains the people library left it without, `erase`
  among them, plus the pointer at the reference its own list overflows into.
- **The README's first-run table has something to point at.** It has always described itself as a
  starting point rather than the whole surface; that sentence was true and unactionable, and is now
  one clause away from the document that completes it.
- **The taxonomy workflow's coverage-boundary comment**, which would otherwise have carried a stale
  coverage claim on the very surface whose purpose is to be honest about coverage. Comment only —
  the `env:` block is byte-unchanged, and it stays that way precisely because group `H` needs no
  skip declaration.

### Known gaps, carried rather than hidden

- **Order is not graded.** The check asserts that a hint's verb set agrees with the command's own
  table; a hint whose set is right and whose ordering has rotted passes. Front-loading the verbs a
  reader is likeliest to want remains an authoring rule, stated in the reference and enforced by
  nothing.
- **Nothing grades the rendering budget**, by construction and not by omission. A hint can grow past
  what any given terminal will show and no check here will say so, because the number that would
  decide it belongs to software this repository does not version.
- **Desktop-app renderer parity is unmeasured.** The whole design is calibrated against the CLI's
  renderer; whether the desktop picker draws the hint is recorded as assumed and unverified, exactly
  as the governing decision record already admitted. If it does render it, this only improves.

## [0.24.0] — 2026-09-05 — People library

A traveller who has been on three trips has answered the same 38 intake questions three times.
Their passport does not change between trips; their dietary needs do not; the name they go by
does not. The engine has never had anywhere to put a fact that outlives the trip it was captured
in, so it re-asked — and the only reuse path the docs offered was an instruction to copy a
profile forward by hand, which contradicts the data model's own `link, don't copy` rule in the
same repository that states it.

This release gives a person a durable record, and gives every trip a reference to it instead of a
copy. A returning traveller's starred pass goes from ten fields to three.

The store holds the highest-sensitivity data in the system — passports, dates of birth, document
expiries, medical and dietary needs — so it is git-ignored, and the boundary that keeps it out of
a public repository is two lines whose shape is load-bearing rather than incidental. The rule is
rooted (`/people/*`) and not bare, because a bare form would also swallow the tracked example
witness the class schema names, and git cannot re-include a file whose parent directory is
excluded. Both properties were established by construction in a scratch repository across four
pattern variants before either was written down, and the obvious simplification really does break
both of the things the comment warns it breaks.

The harder decision was what happens when a trip and a store disagree. A trip-side value that
contradicts a durable one is not a merge conflict to be resolved by recency — it is either an
override the traveller meant for this trip, a stale copy nobody updated, or a schema violation.
Composition therefore decides on **class first, then answered-ness**, over a lattice enumerated
rather than asserted: 110 cells, no cell uncovered, no cell covered twice. Relevance is decided
by whether a field was *answered*, never by whether its line is *present*, because the intake form
keeps a line with an em dash for every question skipped — a presence test would read a deliberate
skip as an answer.

Erasure is the one operation here that cannot be undone, and it is deliberately inside this
release rather than deferred to a later one. A person who asks to be deleted should not have to
wait for a milestone. The verb walks a fixed reach set of 29 enumerated locations, substituting
values in place rather than regenerating, because a rebuild would leave standing every copy in a
class the schema declares holds independent state. Every location is either reached or reports
itself unreachable: a partial run is a run that says it was partial.

Its confirmation prompt changed at the last gate, and the change is worth recording because the
first design was wrong for a good reason. It withheld the person's name and asked the operator to
type the record's id, so that no erased value entered a transcript and no habit formed of typing
people's names at prompts. That reasoning is sound and it is preserved — the typed token is still
the id. But an id is opaque, and where two co-travellers each hold a record nothing at the prompt
distinguished them, so an operator who transposed two ids would have confirmed the wrong
irreversible erasure with no second signal. The prompt now names the record it is about to erase
before it accepts anything. The old design was not wrong about the cost; it was wrong about who
should bear it.

Archived trips receive no derivation at all, and erasure is the single stated exception — a
person's right to be forgotten does not stop at a trip that has ended.

### Added

- **`people/<person>.md` — a new cross-trip artifact class** — one durable record per person,
  held outside any trip, with a surrogate key borne by the filename. Its `trip:` universal field
  is *narrowed* to a cross-trip sentinel rather than removed, so the rule that no class removes a
  universal field holds unchanged. The store ships with a tracked README signpost and a guard
  group asserting the ignore pair in both directions.
- **A durable intake form**, split from the trip form. The trip form keeps trip-scoped questions
  plus the reference; the durable form carries the person-scoped ones. Every field in the model is
  classified into exactly one of four scopes, and the two forms' label sets are disjoint by
  measurement rather than by intention.
- **Four verbs** — link a trip to a record, detach it, promote a trip-side value into the store,
  and erase. Each declares its own read and write grants, and the detach verb holds no store write
  at all, so it is structurally incapable of erasure rather than merely forbidden from it.
- **A person-store collision check.** Two travellers whose display names normalise to one key used
  to share a file, and the second silently overwrote the first — in files the model itself
  describes as carrying real personal detail. The write path decided on a bare file-existence
  probe, which is structurally blind to that case: the filename derivation collapses out-of-charset
  runs to a single dash while the identity key removes them entirely, so two names can produce one
  key and two different filenames. The key check now runs *before* the existence probe.
- **A decision record** for the person entity — identity, storage home, referencing, and an
  additive amendment to the third-party-capture record it inherits from.

### Changed

- **The publish guard's freshness walk now covers referenced person records**, and the
  non-publishable fence gained a row plus the evaluator widening required to read it. Those two
  landed in one commit deliberately: a fence row naming a scope the evaluator cannot read aborts
  every publish as undetermined, and the *other* partial landing is silent — which is precisely
  the leak the fence exists to prevent.
- **The enrichment agent resolves references and composes the model with its shape unchanged.**
  The hub, the engines and the validator require no modification and do not learn that a library
  exists. Divergence between a trip value and a durable one is reported inside the existing
  signals block as information, never as a replanning signal.
- **`/trip-new` refuses a trip slug equal to a reserved `trip:` sentinel**, which a shape check
  cannot exclude because the sentinel is itself a valid slug.

### Known gaps, carried rather than hidden

- **The documents that govern behaviour are largely ungated.** The composition rules can be
  mutated to nonsense and every suite stays green; the paragraph stating the archived-trip freeze
  can be deleted with the same result. A verifier exists and is tracked, unshipped, pending an
  owner. This is the release's own largest finding about itself.
- **There is no executable erasure** — a command specification and a post-state witness fixture
  ship, so the receipt half of the erasure contract has nothing grading it.
- **An assertion that checks a rule is *present* cannot see a clause that is *added*.** Two
  acceptance criteria here say "removed or altered", and an addition is neither.

## [0.23.0] — 2026-09-02 — Per-traveler cost estimation

A traveller asked to preload a fare card, or to budget for a week, has had no basis for the
number. The plan already knows the activities, the meals and the movements; what it has never
known is where a cost *lives*, and after the artifact model that is not a question a feature is
allowed to leave open. This release answers it — and stops one step short of producing the
estimate, deliberately.

The entry marker's rule has said one thing since the model landed: it carries the entity key
**and nothing else**. The absoluteness was the point, because a marker that admits a second
field admits a third, and the entry's prose stops being where the entry's content lives.
Amending it was the more expensive of the two paths on the table, and it is the one taken here,
because the alternative was reading money out of running sentences. The corpus makes that case
against itself better than an argument could: within a single fixture the same currency is
spelled two ways — once with a yen sign, once with a bare ASCII letter — so a reader written
for one returns a confident nothing on the other. A rule that has to be amended is visible; an
extractor that quietly misses a file is not.

Rule 2 therefore admits exactly one optional field, in the fenced form only, and the
declared-key-column classes are untouched. The amendment is one field wide by construction
rather than by intention, and the classes that inherit it are decided on the form they already
carry rather than on whether they happen to hold prices today.

The third field on the new class is where the harder decision sits. A count of zero has two
meanings — *this trip has no priced items*, and *no price could be read* — and a two-field
artifact cannot separate them, because the zero is the whole of the answer. So coverage is
**declared rather than inferred**: `measured` says the counts are counts; `unverifiable` says
the file presented entries and no markers at all, and the denominator was never computable. The
estimate renders `undetermined` rather than a total of zero, and a partial total always carries
its own coverage — a partial total that looks whole is worse than none.

Nothing emits the field yet, and that is the shape of the release rather than a gap in it. The
grammar lands first so that a marker carrying a cost is *read* rather than rejected as out of
grammar; the writers that put one there arrive with the estimate itself.

### Added

- **`outputs/cost-estimate.md` — a new in-model artifact class (`C21`)** — the per-traveller
  spend estimate's declared home, written by the **hub** alone, `rebuilt-each-synthesis`,
  `derived`, and `publish: internal`. The hub is the one agent that already reads every input
  the estimate needs, so per-traveller attribution required no new read grant on any spoke — in
  particular the transport agent's `traveler-model.md` read stays narrowed to the depth signal,
  as its own prohibition intends.
- **`§ 4.5.1` — the cost field, the one addition rule 2 admits** — an optional
  `cost: <amount> <currency> <basis>` line beneath the key, in the fenced `artifact-entry` form
  only. `C8` and `C18` inherit the widened grammar on the form they carry; only `C18` enters the
  coverage denominator, which is keyed on entity rather than on form.
- **`reference/schemas/cost-estimate.md`** — three fields, of which the third is the load-bearing
  one: `cost-bearing-items`, `priced-items`, and `coverage: measured | unverifiable`. The reading
  rule binds every consumer — *read the pair only when `coverage: measured`*.
- **A degenerate witness in `examples/data-architecture-demo/`** — an instance whose entries carry
  markers and no costs, so it exercises the `measured, N = 0` limb rather than a populated one.
  The branch hardest to get right is the one with a fixture behind it.
- **`ADR-011`** — the founding decision record: the artifact home with the C14 and C15 rejections
  argued rather than named, the singular writer, the lifecycle, the publishability call
  reconciled against `ADR-004` and `ADR-008`, and the rule-2 amendment itself.

### Changed

- **`ADR-009` amended in place** to record that rule 2 now admits one field. The original
  sentence is retained rather than rewritten — an amendment may narrow what a decision permits
  going forward, never rewrite what it said.
- **`agents/02-food.md` declares `**Price:**`**, matching what every realised entry in the corpus
  already spells. The declaration moved to meet practice rather than the reverse, because the
  entries it describes sit inside a content-address-pinned tree and cannot be rewritten.
- **Five agent prompts and six schemas** reconciled against the amended rule. Each prompt states
  that it does **not** emit the field yet and that an entry carrying one is read rather than
  treated as out of grammar.

## [0.22.0] — 2026-09-02 — Pre-departure preparation layer

The itinerary began once the traveller was settled and ended before they left. Three of the
four gaps closed here sit in that unplanned space, and the fourth exists to stop the first
from going stale. What the three shared is that each is work a traveller has to have done
*before* they are moving — hold the right documents, understand how the fares work, know
where the bags go — and the engine planned the middle of the trip as though all of it had
somehow already happened.

Luggage is what makes the two edge days hard, and the reason neither can be planned as an
ordinary day with a flight note attached. A party that lands two hours before check-in is
holding its bags in a lobby; a party turned out of the room six hours before its flight is
doing the same in reverse. Both windows are bounded by values the brief already reads —
`Check-in time:` and `Check-out time:` — and neither had ever been read against the stream's
own arrival or departure instant.

The obvious way to keep that content fresh was wrong, instructively. `ITERATION` already said
a move updates the legs it touches and leaves *every other row of the brief standing*, which
is exactly right for the transit matrix, where an untouched leg genuinely has not changed.
Arrival- and departure-day content is not that kind of row: its validity depends on *which day
is the arrival day*, so a move onto or off one stales it while touching no leg it owns. The
rule that shipped **narrows** that sentence rather than replacing it — one named class of dated
content re-derives, and outside it every other row still stands. The dates it keys on are a
**set**, one per origin plus any traveller whose own window states its own, because a single
arrival day is the assumption the brief's own **single-origin** failure mode already names.

Four things are true now. The arrival and departure days are planned around the bags: a stated
bag count, the customs and collection flow where it moves a time or a mode, and a named home
for the luggage in each window — with a stated absence where no forwarding service exists.
Every traveller carries a derived, dated document set determined from their own passport facet
and the trip's destination pair, fenced by construction rather than by good intentions. A
traveller can learn how the fare system works before departure instead of on the platform. And
a move that lands on the arrival day, or leaves the departure day, now obliges a refresh of
exactly the lines it invalidated.

### Added

- **`§ Pre-Departure Transit Familiarization` in the transport brief (class `C9`)** — the fare
  *model* rather than the purchase steps: how fares are computed, tap-in versus
  tap-in-and-out, the transfer window and what forfeits it, who rides reduced; three to five
  destination-specific conventions a first-timer gets wrong; and two to four vetted primers
  with the publisher named on every one. It cites the sections that already own the
  obtain / load / tap sequence and the in-trip app set rather than copying them, and a
  resource whose publisher cannot be named does not go in the list. The section carries **no
  entry marker**, deliberately: `§ 1.1` gives this class the entities *Leg* and *Signal*, and
  a primer is neither, so there is no key for a marker to carry.
- **The per-traveller document set — one `- **Documents:**` line per entry on `C12`** — derived
  from the traveller's own `Passport:` facet and the origin / destination pair, over four
  statuses (`have`, `obtain`, `file-before-travel`, `unknown`), with an `ACTION:` prefix where
  the derivation found a *problem* rather than a step, and a required `· checked <YYYY-MM-DD>`
  on the same rule the corpus already puts on price and hours data: entry policy is
  time-sensitive, and an undated derivation cannot be judged current.
- **A publish-guard arm on the new field** — `field Documents outputs/traveler-model.md
  conjunctive`. The privacy requirement is a declaration the guard reads, not a rule an author
  has to remember at writing time.
- **`The dead zone`, a transport failure mode** — routing the party to the door and stopping
  there. The hours on either side of the room are part of the arrival and the departure day,
  and the luggage is the reason they are hard.

### Changed

- **`Luggage options:` is no longer conditional.** It shipped as `[If relevant]`, and that
  optionality is what let the departure half go unanswered on exactly the trips where it
  mattered — the shape **"The departure afterthought"** already names. Every departure stream
  has bags and a gap; what varies is the answer, never whether one is owed.
- **Luggage assembly folds into `Buffer rationale:` rather than taking a label of its own.**
  Getting a group and its cases out of a property is not instantaneous, and a buffer derived as
  though it were is the buffer that fails.
- **The dated and the undated halves of `C9` are separated in terms.** Per-stream arrival and
  departure lines change when the arrival instant or the bag count changes and are executed on
  the day; trip-level orientation is written once and read before departure. A sentence that
  would be true for any traveller arriving any day this year is not the per-stream section's.
  Two of this milestone's stories landed in the same class, and that boundary is what keeps
  them from blurring into each other.
- **The hub reads the widened `C9`.** The arrival and departure plans reach the day through
  those days' **Transit Notes** — carried, not re-derived and not dropped, and taking no block
  of their own. `Arrival/departure neglect` now names the bags: a day written as though the
  room is ready on landing, or as though the luggage disappears at check-out, is the same
  neglect wearing different clothes.
- **`Documents:` is derived content, not a tenth lifecycle facet.** The nine facets are carried
  through from what a traveller stated; this set is computed from their facets plus researched
  policy. Reading it as a facet would put a derived value under a rule written for stated ones,
  and the facet count is unchanged by it.

### Fixed

- **A derived requirement set could have been written about a person whose identity data was
  never captured.** A `[THIRD-PARTY]` entry carries no `Documents:` line at all: ADR-006 grants
  that entry exactly one class — the party member's needs — and deriving entry requirements
  about them is precisely the capture that grant refuses. An `[OPERATOR-PROVIDED]` traveller
  who is expected to file *does* carry the line, as `unknown` until their profile arrives.
- **An unreconciled traveller would have read as one needing no documents.** A first-party
  traveller with no filed profile carries the line as `unknown — no passport country on file`
  rather than not at all, so the absence of a *requirement* stays distinguishable from the
  absence of a *derivation*.
- **A payload the publish guard could not see.** The whole value sits on the label's own line.
  Rendered as a nested sub-list under `- **Documents:**`, the guard — which reads a field's
  value from the label's line — would have read straight past it. The fail-open direction is
  closed by shape rather than by care.
- **The passport country and expiry date have one home, and the derivation no longer copies
  them into a second.** The verdict is stated by reference — `passport — have (valid through
  the required buffer)` — never by restating the values that produced it. The `§ 5.6`
  publishability row is the backstop behind that rule, not a licence to ignore it.

## [0.21.0] — 2026-09-02 — Group coordination

A plan that changes has to say so, and this release is about the three audiences it has
to say it to: the organizer who decides, the traveller who arrives at the site, and the
record that has to still be readable afterwards. The four gaps closed here were not four
instances of one defect. What they shared is that every one of them had to be solved
*inside the published bytes* — `ADR-002` § *Decision 2* permits only a city-ambient
client-side fetch, so there is no side channel a coordination signal could travel down.

That constraint is what made the obvious gate wrong. The first cut refused a republish
whenever a change was pending, which reads as prudence and is in fact a deadlock: showing
a traveller that a change is pending *requires* a publish — of a site whose itinerary is
the one already published, carrying a marker that says pending. A gate keyed on
publish-as-such aborts precisely that act, and the state it exists to protect becomes
unreachable. The gate that shipped keys on itinerary-content change instead: a
marker-only republish passes, an unapproved plan change does not.

Four things are true now. A plan shift emits a before/after summary the organizer can
share out of band, bounded so it carries no more than the shift. A traveller arriving at
the site is told that a change is pending, or that the plan was recently updated, rather
than reading a page that looks settled while it is not. A republish that moves the
itinerary stops until the organizer confirms it, against a digest bound to the exact
content being approved. And the v2 direction has a decision record instead of an open
question.

### Added

- **`outputs/change-summary.md` (class `C20`)** — the before/after record of a plan shift,
  appended rather than rewritten, so a re-bake that shifts nothing appends nothing and a
  decision nobody made cannot be destroyed by a later pass. It is `publish: internal`: it is
  shared out of band, and a content guard holds it to that boundary.
- **The coordination notice, and non-emission as a contract rule** — a band the site emits
  in a `pending` or a recently-updated variant, plus two optional per-class fields carrying
  the state and the date it was anchored to. Absent or `none` coordination state emits
  *nothing*, and that silence is specified rather than incidental: it is what makes the
  band's absence readable as "no coordination activity" instead of "not implemented".
- **The organizer-confirm gate on the republish path** — a resolver, an abort, a recorder,
  and a `confirm` subcommand. The proceed set is the allowlist and the default aborts, so no
  token the resolver can emit — including one no author anticipated, including the empty
  string — reaches a push. The published baseline is a git-ignored sidecar in the trip dir:
  the published artifact is ciphertext by construction, and recording a plaintext fingerprint
  in the public repo would have been a new disclosure surface.
- **`ADR-010`** — per-traveller approval collection needs a **transport**, not a **server**.
  The card arrived carrying the opposite premise, and testing it first is what kept this from
  being scoped as a revision of the repository's security posture. `ADR-003` does not merely
  permit an out-of-band transport; it already relies on one, in the words *their own channel*.
  The more useful half of the record is what that test surfaced: **that channel has never been
  named**, in two records one release apart, and a mechanism — unlike a human reading a
  summary — cannot resolve a placeholder by using whichever channel it already has. The
  record states the attestation ceiling and declines to name the channel, deliberately.

### Changed

- **The itinerary-content projection is a sibling of the existing text projection, not an
  edit to it.** It excises the notice band and the declaration block, under a bounded cap that
  makes the fail-open direction unreachable: a mis-shaped band matches nothing, the marker
  text stays in the digest, and the republish then reads as an itinerary change and aborts.
  Both failure directions land fail-closed.
- **The projection has one limb.** It shipped carrying a `perl … || sed` fallback copied from
  a neighbour where the two limbs compute approximately the same answer. Here they do not —
  only the perl program excises the band — so a failing or absent perl silently substituted a
  different projection into the gate's digest and every marker-only republish aborted. The
  limb was removed rather than taught, because `sed` cannot express the excision.

### Fixed

- **A day-eight deadlock that nothing had been asserting against.** The build-time prune
  that rewrites coordination state to `none` once a trip's window closes is digest-neutral
  *only because* the declaration block leaves the digest — and the block's two coordination
  fields are covered by that excision and by nothing else. Had it stopped being neutral, every
  trip whose one change was confirmed would have found its next republish reading as an
  itinerary change and deadlocked at the gate on the day its window closed. The coupling was
  recorded and then held by nothing; arm `S13f` now names and asserts it, carrying its own
  discrimination limb so that a projection which swallowed its input could not satisfy it
  vacuously.

### Note on what this release did not close

This release did not go straight through. Six remediation rounds sit behind the four cards,
and three of the findings above — the publish-as-such gate, the two-limbed projection, and the
unnamed prune coupling — were each found after the design they belonged to had been accepted.
The pattern is worth stating: each was a case of a construct that looked correct in isolation
and was wrong only in relation to something else in the same release.

Two qualifications ride along, neither of them fixed here.

The `pending` state clears only where the change also moved the projected itinerary text.
`confirm` refuses to write while the resolver reads `none-pending`, and the resolver reads
`none-pending` whenever the outgoing render's itinerary digest already equals the published
one — so a confirmation cannot be recorded against a change the gate cannot see, and the band
stays up. It over-warns and never under-warns, and the next itinerary-moving change resolves
it. But a reader of the contract alone would predict the band clears one `confirm` away, and
on the first publish after a re-bake it does not.

And `C20`'s `status` field has no live consumer. The schema justifies the field on the ground
that a consumer branches on its value, naming the site's pending state and the confirm gate as
the two. Neither reads it: the gate is keyed on itinerary digests end to end and says so in
terms, and the site's state was re-keyed onto the confirmation record precisely because nothing
in the corpus ever moves `status` off `pending`. The field is display-only today, and the
schema's stated reason for requiring it is ahead of the code.

## [0.20.0] — 2026-09-01 — Short-horizon replan protocol

A replan had no clock. `ITERATION` reasoned identically three days before a trip and three
months before it, and the four gaps closed here all sat downstream of that. They were not four
instances of one defect — a missing behaviour contract, a file nobody had created, a coupling
table naming the wrong agent, a preference that could be traded away without saying so. What
they shared was how each presented: the plan changed, something the change had invalidated
stayed on the page still reading current, and nothing distinguished *not checked* from
*checked and fine*.

Near the trip's start the question stops being whether a booking window is under pressure and
becomes whether the thing can still be secured at all, and nothing asked it — no count of the
days left, and no rule against offering, as the fix for an unbookable item, an alternative whose
own lead time exceeds the days remaining. Nor could the engine always say what was booked.
`outputs/event-status.md` is created lazily, by whichever agent first writes it, and that
ordering is what guarantees no double-create and no wipe; the gap was what happens when neither
writer has run. `/trip-record event` halted on the absence with the words *there is no repair
path to name here*, and the status-integrity audit read a trip carrying no per-event status as a
trip with nothing wrong.

Moving an event to another day made the day's routing stale in a way nothing re-derived: the
table that says what a change makes stale listed a day move as scheduling's alone, so the hub
reconciled the receiving day over a route it had never published. And a re-sourced meal slot
could be quietly refilled at a lower price tier because the cheaper candidate was the one with a
table free — a trade that is often right, but is the traveller's to make, and that nothing
required anyone to state.

Four things are true now. A short-horizon replan reads its horizon from the plan, per item,
against the lead time that item's own row declares — no day count appears in the protocol,
because a fixed threshold is right for one category and wrong for every other. A synthesised plan
with no per-event status is reported, and the halt that had no remedy names the repair while
still creating nothing. A day move and a venue substitution both admit transport, and a changed
day whose route was never re-published is a Critical rather than an assumption. And a replacement
is held to the slot's price tier as a floor and says on the entry how its price sits against it —
a declared trade-down the hub can weigh, where a silent one was not.

### Added

- **`reference/replan-protocol.md`** — the short-horizon behaviour contract, and the home two
  hooks in `reference/data-model.md` already declared and left unnamed. It defines
  `days-to-trip-start` and the per-item booking horizon, and is as explicit about what it is not:
  no field, no dispatch rule, no threshold. The signal is derived at read time and never stored,
  and is named for the trip's start because the corpus already fixes *departure* as its end.
- **Four validator checks** — per-event status presence, transit currency on changed days,
  price-tier preservation on a replacement, and booking feasibility at the horizon. Each says
  where its population cannot be read, and that an unexercised check is declared rather than
  passed — a blocked input and an empty population are both not-exercised, and are repaired by
  opposite things.
- **An intent-by-reference section in `reference/data-model.md`** — price tier, subgroup and hard
  constraints are mastered elsewhere and reached through keys an event row already carries.
  Intent survives a replan because the research lists accumulate and the itinerary is versioned,
  not because the status model started holding a copy.
- **Group `PS` in the artifact-schema suite** — the presence check asserted against `examples/`
  rather than described, with a denominator derived from the tracked tree and a control arm that
  fails a detector flagging everything.

### Changed

- **A day move admits transport as well as scheduling, and a venue substitution is a new row that
  admits it too.** The admitted set is a set: a reserved event relocated to another day satisfies
  two rows and dispatches scheduling once.
- **`### Advance Booking Priorities` is ordered by what the days remaining no longer cover**, and
  re-produced on `ITERATION` whatever days changed — a window closing on a day this run did not
  touch is still closing.
- **A food replacement is held to the slot's price tier as a floor**, and a `Mixed` overall tier
  neither excuses the reconciliation statement nor supplies a verdict.
- **The enrichment setup seed fires on a stated condition** rather than at the agent's discretion,
  and writing nothing where `## Locked Elements` names no fixed event is explicitly not a finding.
- **Three of the new checks run on the `DISCOVERY` branch**, where the populations they exist
  for actually sit — a plan synthesised before this substrate existed stays in that mode
  precisely because nothing wrote a later one.

### Fixed

- **`/trip-record event` no longer halts with no remedy.** It names the repair the data model
  states — and which verb is available depends on the trip's mode, because the creation edge
  does. It still creates nothing: naming a verb is not writing the file.
- **A synthesised plan with no per-event status is reported rather than silently skipped**, as a
  Warning — nothing placed is wrong, so the plan is not defective; the engine simply cannot say
  what is booked.
- **Both `reference/data-model.md` hooks that deferred to "the replanning capability" now name
  the file.**

### Note on what this release did not close

Nothing exercises the validator's prose checks against `examples/` in general. The assertions
were written inside the four existing cards instead, which covers this release's checks and no
others. That was deliberate — the alternative was adding a fifth work item to a composition
already locked — and a shared harness is left to a later bundle.

Four facets of the acceptance criteria could not be assessed against the shipped corpus, each
recorded with which kind of unassessable it is. The near-trip Critical has an empty population
rather than a missing input: a sweep of 1,096 candidate reading dates found none both before the
trip starts and after the plan's one booking deadline, which falls the day after it begins. No
fixture would have closed that, and none of the four was counted as a pass.

And the detector written to police this release's own `tier` vocabulary allowlists `severity
tier` — a phrase occurring nowhere in the repository at either end of the release, where the
idiom that ships is `Critical tier`. The predicate holds on all four cards; the instrument does
not, failing by confident zero. That shape recurred: three of the four designs specified a check
that could never have fired, each gating its behaviour on a mode its own verb does not admit — a
signature `CLAUDE.md` already records and no design consulted. A control arm proves an instrument
is alive, never that it is aimed at the question.

## [0.19.0] — 2026-09-01 — Nightlife fast-follows

Three gaps shipped alongside the nightlife capability in 0.9.0 and were accepted as named
fast-follows rather than release blockers. They were not three instances of one defect — one was
structural, one was an advertised path that no code reached, one was a documentation claim the
engine had newly contradicted. What they shared was the reason none of them blocked: every one of
them fails silently. Nothing errors, nothing warns, and the plan a traveller reads looks complete.

The natural-occasion trigger was advertised in the architecture decision that introduced it, in the
hub's day template, and in the nightlife agent's own gate table. It was reachable from none of them.
Dispatch conditioned on a stated desire alone, so a Saturday, a birthday or a last night produced no
nightlife research at all; and even where dispatch had fired, the gate resolved against a file that
does not carry trip dates, leaving two of its three occasion members unevaluable. The agent then
wrote a stub asserting that no occasion applied — a claim it had no way to check, which downstream
consumers read as settled.

A split night had no join between the two things that describe it. The day-level Nightlife block
carries entries with no members field; the parallel track blocks carry members but refuse night
cards. On a fully-split day the day grid is omitted entirely, so those night cards had nowhere to
live. Every available encoding lost something, and the one that lost the most lost it invisibly: a
present traveller's nightlife desire could disappear into a decline line that the validator reads as
a correct outcome rather than a gap.

And the worked example the README points readers to still held all six of its evening venues under
Activities, which the three-way ownership boundary the engine now ships directly contradicts. That
example is a byte-identical regression witness and is not edited in place, so correcting it in the
obvious way was not available.

Four things are true now. The occasion limb resolves as a trip-level projection of the per-night
rule the hub and validator already apply, sourced from fields that exist, with the one member no
component could act on withdrawn rather than left advertised — a documented trigger no path can
reach is the condition this work existed to remove, not one to leave behind. A split night expresses
per-subgroup nightlife through a members slot on the entry line and the decline line alike, joined to
the track block by verbatim string equality, and a desire lost to a split night now produces a
finding at every priority tier the gate admits. A new fixture demonstrates the evening ownership
boundary end to end, including a venue whose primary draw reassigns it from Food to Nightlife.
And the frozen witness is untouched.

One thing worth recording about how this release was built: most of its defects were found by
reading rather than by running. Every gate stayed green through all of them, because a test suite
verifies behaviour a rule has and cannot see a rule that only appears to exist.

### Added

- **`examples/evening-boundary-demo/`** — a worked instance of the three-way evening ownership
  boundary, resolving two Activities, two Food and two Nightlife entries from one evening. It
  demonstrates the cross-spoke condition in both directions: a venue whose primary draw moves it
  from Food to Nightlife, and its mirror. Its `outputs/food-list.md` **discharges class C6's
  coverage declaration** — that class previously had no schema witness precisely because its only
  instance sat inside the frozen worked example and could not be versioned.
- **A per-subgroup member slot on the nightlife entry line and the no-nightlife line**, joined to
  the Parallel Track block's members string by verbatim string equality. On an unsplit night
  `whole group` reproduces prior behaviour exactly — the rule generalises, and the unsplit case is
  its identity.
- **A nightlife band as a declared region of the day body**, rendered on every day regardless of
  which day-body shape is present, so a fully-split day's night cards have a container.
- **A render-contract row for the nightlife decline line.** A *stated* decline and a *dropped*
  subgroup must not look alike on the page.

### Changed

- **The occasion limb is a trip-level projection**, not a per-night test evaluated by a night-blind
  gate. Each member resolves from a source that carries it: the weekend member from the outbound and
  return legs, the occasion member from the traveller carry-through and the calendar.
- **The gate's input set is stated at the gate** rather than inferred from the read-order list that
  happens to precede it, so a later addition to that list does not silently widen what resolves the
  gate.
- **A malformed no-nightlife line is judged by a criterion, not a list** — the test is whether *who
  declined* stays determinable. An unreadable member slot is never the reason a night passes.
- **The completeness walk covers the nightlife band's contents in full**, night cards and decline
  lines alike, rather than only its card-bearing elements.

### Fixed

- **The natural-occasion trigger is reachable end to end.** Dispatch admits it, and the component
  that evaluates it can read the fields it names.
- **The SKIP stub no longer asserts that no occasion applied** unless that was actually evaluated —
  an unverified claim that had been propagating into the validator's basis field.
- **A decline that covers a desire-holder is a gap, not a correct outcome.** The finding this work
  exists to surface is now reachable on the case it was written for.
- **The worked example's divergence note names the nightlife ownership boundary**, so a reader
  landing on the frozen example is told which of its sections predates the shipped behaviour and
  where the compliant instance lives.

## [0.18.0] — 2026-08-31 — Satisfaction fast-follows

Six items held out of earlier releases on purpose, each a gap in a specification rather than a
defect in a build. They shared a shape: a rule stated in one place, then narrowed or re-derived
or read somewhere nothing could check it.

The presence predicate decides whether a traveller counts as present on a given day, and it
quantified over whole days. Windows in this corpus are routinely bounded mid-day, so a day could
be half inside one — and nothing anywhere said whether such a day was in the set. Two consumers
citing the same predicate could classify an arrival day oppositely and both be defensible.

Recurring desires shipped with a scheduler that opens a standing slot on each of a traveller's
days, a hub that fills it and a validator that grades it — and three supplier agents that had
never heard of them. The consequence was visible in the corpus's own worked example, where a
three-day morning ritual grades `not covered` because nobody had been told to nominate a third
distinct venue.

The convenience-format cap was the only numeric cap in the corpus with no validator audit. The
marker it rested on was opt-in and named no category, so an omitted marker read as *eligible*
and the cap was not checkable from the produced file even by hand.

Two per-traveller signals stopped short of their readers. The transport agent read
`trip-context.md` and nothing else, so the depth signal never reached it and the anchor origin's
passenger list had no literal source. And a traveller with no profile on file had a place to be
named but no place to carry a field value.

Four things are true now. A partial day is a whole day to the presence predicate, settled in one
sentence at the definition and with no coverage threshold — a fraction of a day is never a
fraction of a membership. Suppliers are told to nominate enough distinct places to fill a
recurring slot on every day it is owed, inside the venue cap that already applies. The
convenience-format cap is audited from the produced artifact rather than from the agent's
behaviour. And the transport agent reads the per-traveller channel — for depth and nothing else —
while a profile-less traveller has a declared block to carry a facet value in.

### Added

- **A recurring desire's honored-day set** (`reference/data-model.md`) — the days a recurring
  desire is actually owed on: the traveller's present-day set intersected with the days that
  desire's own time block reaches. It exists because settling partial days made a second question
  visible — a day-granular presence rule cannot say whether a traveller's half day contains a
  morning. Trimming the obligation here leaves the presence predicate untouched: the day stays in
  the traveller's present-day set, and only this desire's claim on it narrows. Derived once, and
  cited rather than re-derived by the scheduler, the hub, the validator and all three suppliers.
- **A convenience-format anchor cap report** in the validator's output, counted per category from
  the food list's own eligibility lines. Its marker-coverage denominator is fixed by the entry
  marker rather than by the eligibility line, so a missing line lowers coverage instead of
  improving it — and where the selector cannot see an entry the file presents, the report refuses
  the measurement by name instead of certifying it.
- **A recurring-desire supply obligation** on the activities, food and nightlife agents — a count
  of distinct candidates, never a schedule — with the `Recurrence` marking added to each one's
  read order.
- **A depth lens on the transport agent**, expressed as how its existing sections are filled
  rather than as sections added or removed. Arrival and departure are never compressed, and no
  traveller's answer is written into the brief.
- **A `Trip-level facets` block on the profile-missing branch** of the enrichment agent, giving
  that class a defined home for a facet value. `Origin` is its only member today, and on a
  single-origin trip the block renders with `Origin` declared not applicable rather than left
  blank.

### Changed

- The presence predicate resolves partial arrival and departure days **at its definition**, and
  says in the same place that it settles membership only: a time block a traveller's window does
  not contain narrows what an obligation reaches, never whether the traveller is present.
- Recurring-desire coverage now reads against the honored-day set everywhere it read against the
  present-day set. A day trimmed by the desire's own time block renders that reason rather than
  silence — absent, unavailable, and present-but-out-of-block stay three distinct states.
- The hub no longer names a shortfall for a day the desire was never owed on.
- `Anchor-meal eligibility` is required on every food entry, in one of three spelled tokens, with
  the convenience-format category carried on the nomination the cap counts.
- The transport agent's anchor stream states the closed derivation for its passengers — every
  roster member not named under an additional origin — where the template previously made that
  derivable without giving it a source.
- An unassigned traveller's inherited origin carries basis `UNKNOWN` and the `(assumed)` marker on
  every trip shape, single-origin included, in the vocabulary the template already defines. The
  basis records what a person stated, not whether the inheritance could have gone another way.

### Fixed

- The scheduler's prose no longer reasons about a desire's priority tier, a field its own Input
  contract says it does not receive. The clause was a universal quantifier and nothing
  misbehaved; it read as though the scheduler could see something it cannot.
- The intake template's recurrence question sits beside the priority-tier question a traveller
  answers in the same breath, rather than after the overlap instruction where the specification's
  literal wording had put it.

### Note on what this release did not close

This is prompt and reference text — thirteen files, no code and no schema change. Nothing added
here is enforced by a gate: every rule is one an agent is told to follow, and the new cap audit
is an instruction to the validator rather than a script that runs.

Six follow-on cards were raised by the work itself and are open. Among them: the transport agent
is now a named reader of the mixed-party depth rule with no way to satisfy it or disclose an
exemption; a domain term the presence predicate leans on is used four times and defined none; the
new cap report's measurement path has no worked instance anywhere in the repository; and the
artifact-model section that four of these cards point-fixed still carries a row asserting a
shipped element this release falsified. They are tracked, not closed.

## [0.17.0] — 2026-08-31 — Corpus and process hygiene

This release is about the repository's own quality rather than the product's. Four things were
wrong with it, and they shared a shape: each was a claim the repository made about itself that
nothing checked.

The intake template told a reader that ten fields were starred. It said so in the banner, again
in the agent appendix, and once more as ten per-field annotations — and no script in the
repository read any of them. Starring an eleventh field and updating the banner alone would have
shipped a stale appendix, with every gate green, and the appendix is the surface an agent reads
to run the intake. The stale copy is the one that would have driven the conversation.

Two rendering rules that shipped in 0.10.0 had no worked instance anywhere. A rule with no
example is a rule nobody has read end to end, and one of them — the single-origin collapse —
turned out to be contradicted by the only fixture that met its precondition.

A decision record named one of its target files two ways inside a single paragraph. And the
`travelers/` artifact class, which a user must author by hand before anything else works, had a
filled example in the repository that the section documenting it never pointed at.

### Added

- **`examples/single-origin-demo/`** — a worked instance of the single-origin collapse
  rendering and the `**All travelers:**` marker. It ships the raw inputs alongside the collapsed
  line so the warrant census is independently derivable, states that the per-traveller table is
  absent rather than omitted, and names the falsifier: a traveller who states an origin — even
  the trip's own — pins it and breaks the collapse.
- **Group `ST` in the artifact-schema suite** — the starred-field count is now inspected across
  all four of its homes: the banner, the appendix rule, and the per-field annotations, compared
  against the marked fields themselves. Surfaces are discovered by markup shape rather than by
  line number, because the report that surfaced this defect cited lines 6 and 295 for content
  that had already moved to 21 and 320.

### Changed

- `README.md`'s traveller-profiles section now links the worked pair in
  `examples/data-architecture-demo/travelers/`, and the privacy rule that closes it is scoped to
  the reader's own profiles so a published fixture and an unpublished real profile describe
  disjoint populations rather than a rule and an exception.
- `examples/data-architecture-demo/` is marked as a deliberate non-collapse, so the corpus no
  longer holds a fixture that silently contradicts a shipped rule.
- ADR-008 names every target by its repository-relative path.

### Fixed

- Three citations in ADR-008 carried a bare basename where nine carried the path.

### Note on what this release did not buy

The defect class it exists to remove — a count asserted in prose that goes stale when its
subject moves — recurred five times during the work of removing it, including once in prose that
passed all eight required checks green. Every instance was caught by reading; none by a gate.
Where a numeral could be deleted rather than corrected it was, on the reasoning that a corrected
number is the same defect waiting for the next change. The gap that remains — that nothing
detects the next one — is tracked, not closed.

## [0.16.0] — 2026-08-30 — Artifact model and validation gate

The engine writes about twenty kinds of file, and until now none of them said what it was.
A research list and a validation report and a traveller profile were all just markdown, and
every agent that opened one had to work out from context what it had, whether it could be
appended to or had to be rebuilt, whether the facts in it were researched or derived or typed
by a person, and whether it was safe to publish. That worked because the agents were written
by the same hand at the same time. It was not going to keep working, and nothing would have
told you when it stopped.

This release gives every artifact class a declared identity. Each file now carries frontmatter
naming its class, its schema version, the trip it belongs to, the writer that owns it, its
lifecycle, the provenance of what is in it, and whether it may be published. Those are not
labels for a reader — a validator reads them, and a gate runs the validator on every change.

The part that matters most is publishability. A traveller profile holds passport-adjacent
detail and lodging and health needs, and the rule that keeps it out of a published site used
to live in prose that a person had to remember. It is now a field on the artifact, and the
publish guard reads the field.

### Added

- **A 19-class artifact model** (`reference/data-architecture.md`) with declared identity,
  lifecycle, provenance and publishability per class, plus the marker forms that carry entity
  identity inside a file.
- **Per-class schemas** (`reference/schemas/`) — one per class, declaring the fields that
  class must carry and the values each may take.
- **A validator and its CI gate** (`scripts/validate-artifacts.sh`, run by a workflow on every
  change). It checks that each artifact declares what its class requires and nothing outside
  the declared value sets.
- **A worked example** (`examples/data-architecture-demo/`) — a complete four-day trip carried
  through the model, deliberately uneven so that each class shows the rule it exists to
  demonstrate rather than repeating a full trip nineteen times.

### Changed

- Nine agent prompts, both templates, `CLAUDE.md` and `README.md` are reconciled to the model,
  so the file an agent writes matches the class it claims.
- The venue-deduplication cap now counts **places rather than rows**. Two spellings of one
  venue were previously two entries and could both appear; they are now one venue behind one
  key, and the two-appearance cap holds against that key.

### Notes

- **Your existing trips are untouched and keep working.** Artifacts written before this release
  carry no schema version, and the validator reads a missing version as pre-migration and skips
  the file. Nothing is rewritten, nothing fails, and nothing needs migrating by hand.
- **The frozen worked example is now protected by machine rather than by care.** Each of the
  ten files in `examples/tokyo-2026/` is pinned by content hash, with a test that proves the
  pin detects a single changed byte.
- **A same-name traveller collision is still possible and is now documented as such.** Two
  travellers whose display names normalise to the same key share a file, and the second
  overwrites the first. This predates the release and is unchanged by it; what changed is that
  `reference/data-architecture.md` now states the rule, states that the intake check has not
  shipped, and states what happens today instead of implying a control that does not exist.
- **A mistyped trip name no longer reports success.** `validate-artifacts.sh` given a path that
  does not resolve now fails with a finding, where it previously exited clean and looked
  identical to a real trip with nothing in it.

## [0.15.0] — 2026-08-28 — Trip closeout retention posture

A trip could be wound down but not put away. `/trip-decommission archive` arrived in the
last release and does the public half of that job well — the site goes offline, the trip
is marked `ARCHIVED`, the log takes a dated closing line — and it stops there deliberately,
because quietly deleting someone's trip content is not a thing a command should do. What it
left open was the private half. The folder is still on the machine, it still holds passport
numbers and lodging, and nothing in the repo said what to do about that. Past trips piled up
and the guidance for them was nowhere.

This release writes it down. The posture is per folder rather than per trip, because the
four parts of a trip do not age the same way: the two text files are small and are the part
worth rereading, the built outputs are the largest thing there and rebuild from those files,
and the traveller profiles are the most sensitive bytes in the repo and are the one part
that should not be left in a folder you have stopped opening. A single expiry rule would
have been wrong for all four.

### Added

- **A retention posture for `trips/` working directories (`trips/README.md`).** A new
  *After a trip* section states what `archive` does and does not do, then gives a keep or
  clear disposition for each of `trip-log.md`, `trip-context.md`, `outputs/` and
  `travelers/`, with the reason attached to each. It also states plainly that nothing
  expires on its own — no command deletes a trip folder and no timer runs — because the
  folder that has stopped being useful is the one that stops being noticed.

### Notes

- **The rest of the closeout issue was already shipped, and this release records that rather
  than rebuilding it.** Of the four acceptance criteria on the closeout story, three were
  satisfied by `/trip-decommission` in 0.14.0: a trip reaches an `ARCHIVED` state addressed
  as a taxonomy row, reaching it invokes the command-surface unpublish path with the
  pages-only flag, and no command passes `--yes` to `unpublish`. Only the retention posture
  was outstanding. Verified per criterion against the shipped surface before this release
  was scoped, so the closure rests on evidence rather than on the issue's original framing.

- **Both absolutes the new section states were probed, not assumed.** No command holds an
  `rm`, `rmdir` or `trash` grant — zero across all five command files, frontmatter and body
  — and `trips/` contents are git-ignored by `trips/*` with `!trips/README.md` as the
  exception, confirmed behaviourally rather than by reading the ignore file.

## [0.14.0] — 2026-08-28 — Consolidated trip command surface

Asking the planner to do something used to mean describing it in prose and hoping it
was read as the kind of request you meant. There was nothing to type that named the
thing you wanted, so the surface you actually had was a paragraph and a guess. This
release gives that surface a name: five commands covering trip creation, the people
and context you record, the planning you ask for, publishing, and winding a trip down.
Between them they answer twenty-four of the twenty-eight entries in the request table;
the other four say plainly that they are not commands and why, rather than being left
as a gap you discover by trying.

The commands are the taxonomy, not a restatement of it. That direction is deliberate
and it is the reason a check is cheap here: had the commands merely echoed a table
kept somewhere else, the two would drift and something would have to catch it. With
the commands owning it, a suite in CI asks only whether every entry resolves and
nothing is covered twice. What that suite does and does not prove is written down in
the workflow file rather than left to be assumed — because a green tick that reads as
more than it is would be worse here than no tick at all.

### Added

- **Five commands, and a verb after the first one
  (`.claude/commands/`).** `/trip` takes a verb for review and every planning
  procedure — `status`, `plan`, `replan`, `reorder`, `research`, `check`, `ideas`,
  `site`. `/trip-new` creates a trip, and is its own file because its subject is a
  trip that does not exist yet, so it takes no disposition from the resolution the
  others share. `/trip-record` covers travellers and context, which were the largest
  group of things with nowhere to be written down. `/trip-publish` covers updating a
  published site and listing what is published. `/trip-decommission` covers making a
  trip temporary, archiving it, and reopening it. Typing a command with no verb, or
  with one this revision does not implement, tells you so and names what it does
  implement, rather than proceeding on a guess.

- **A shared answer to "which trip is this about"
  (`CLAUDE.md`, `.claude/commands/`).** Every command that acts on an existing trip
  resolves which one through the same ladder of steps, in the same order, with the
  same answers — including the two answers that are not a trip: it could not tell, and
  it will not decide for you. Before this each surface would have had to work that out
  for itself, and they would have disagreed the first time an edge case arrived.

- **The request table is now checked, on every push and every pull request
  (`scripts/test-command-taxonomy.sh`, `.github/workflows/command-taxonomy.yml`).**
  The suite reads the request table and the command files and asks three things: that
  every addressed entry resolves to something real, that nothing on the command
  surface is left uncovered, and that nothing is covered twice. It runs with no path
  filter, so an edit anywhere is graded. **What it does not do is the part worth
  writing down.** It grades what the command files *declare*. It does not grade
  whether a declaration is honoured when the command actually runs — this repository
  carries two incompatible accounts of that, and the suite deliberately takes neither,
  so every statement it makes is true under both. A green result here is a statement
  about the table and the files, and not a statement about what a running command is
  permitted to do.

- **A first-run path in the README (`README.md`).** The README previously did not
  mention the commands at all — not once — which meant the surface this release exists
  to provide was invisible to anyone arriving new. It now says what to install, what
  to type first, and how to check it worked.

- **The decision and its limits are on the record
  (`reference/adr/ADR-007-command-entry-point.md`).** Why five files rather than one
  command or nine, what the alternatives cost, and which parts of the publish
  lifecycle are addressed now — three of its ten forms — versus the seven that are
  declared exclusions rather than pending work.

### Changed

- **The check asks about coverage, not a one-to-one match
  (`scripts/test-command-taxonomy.sh`, `reference/adr/ADR-007-command-entry-point.md`).**
  An earlier draft asserted that each entry maps to exactly one command file. Once a
  command takes a verb, the thing being matched is a command *and* a verb together,
  and there is no separate file to point at — so that assertion could not survive the
  design it was written for. It is replaced by a coverage question, which contains the
  old one rather than weakening it: where a command declares no verbs at all, the
  command itself is the unit and the two questions become the same. That is not
  argued in a comment — the suite constructs that world and demonstrates it. On the
  real table the difference is not academic: matching by command alone produces
  nineteen collisions where matching by command-and-verb produces none.

### Fixed

- **A number of things this repository said about itself were not true, and are now
  either accurate or gone (`.claude/commands/`, `reference/adr/`, `CHANGELOG.md`,
  `.github/workflows/`, `CLAUDE.md`).** Most were of one kind: a sentence saying that
  nothing here does some particular thing. Each was true when it was written and was
  made false later by something else being built — no one edited the sentence, and
  nothing was watching it. One said that no file in the repository reads a particular
  document, written an hour before the file that reads it was created. One said a
  check did not exist while that check was already running. They are repaired by
  saying what is true and where its boundary is, rather than by asserting the
  opposite, because the opposite is just as fragile and goes stale the same way. Where
  a sentence could only have been kept accurate by hand, it was removed instead of
  rewritten.

  **This did not come out of a review of the prose.** It came out of checking claims
  against the thing they described, one at a time, across every tracked file — which
  found roughly five times as many as reading had. Nothing in CI reads a pull request
  description, an issue, or a design note, and that is where several of these survived
  longest.

## [0.13.0] — 2026-08-23 — Publish-path content guard

Publishing a trip site has always had two paths: the default one encrypts the site
and checks the result before anything is pushed, and the opt-out one publishes it
in the clear. Only the first was checked. The path whose output is immediately
world-readable — no passphrase, anyone with the link — copied the rendered page
straight out with nothing looking at what was in it. That is the wrong way round,
and this release turns it round: the plaintext path now reads the page it is about
to publish and refuses if a traveller's passport details, or a need recorded for
someone who never filled in a profile of their own, have found their way into it.
It refuses equally when it cannot tell — an unanswerable question is treated as a
failure, not waved through. How far each of those two reaches is not the same, and
where the second one stops is written down below rather than left to be assumed.
Nothing changes for the encrypted path, which is still
the default and is still checked exactly as before.

### Added
- **The regression suite now runs on every push and pull request, and a green
  result means it actually ran (`.github/workflows/publish-guard.yml`,
  `scripts/test-publish-guard.sh`).** The suite that proves the publish guards
  work has existed for some time, but nothing ran it except a person remembering
  to. It now runs in CI. The part worth writing down is the second half of that
  sentence. The suite skips groups whose prerequisites are missing — real
  encryption needs Node, two groups need an authenticated GitHub CLI — and a
  skipped group used to count toward a pass exactly as a passing one did. Wiring
  the suite up naively would therefore have produced a green tick on a run where
  whole groups never executed, which is worse than no check at all, because it
  reads as proof. The CI run now provisions Node so the real-encryption groups
  genuinely run, treats any skip as a failure, and names the two GitHub-CLI groups
  it deliberately does not cover — so what the tick does and does not prove is
  written in the workflow file rather than assumed. Run by hand, the suite behaves
  exactly as it did before.
- **The decision, and its limits, are on the record
  (`reference/adr/ADR-008-publish-content-guard.md`).** A new architecture
  decision record covers why the existing pre-push check could not simply be
  called from one more place, which two alternatives were rejected and what killed
  each of them, and — the part most likely to be forgotten and then over-claimed —
  exactly what this guard catches and what it does not. It catches a value that
  reaches the page with the person's name stripped off, which is the case that
  matters most and the one a name-based check would miss entirely. It does not
  catch a value that was reworded on the way in. That limit is stated plainly
  rather than left to be discovered, because the guard is one layer of three and
  the other two are still doing work.

### Fixed
- **The plaintext publish path now checks what it is about to publish
  (`scripts/publish-trip-site.sh`, `scripts/test-publish-guard.sh`).** The check
  reads the page as a reader would see it and compares it against the two kinds of
  detail that must never be published: a traveller's passport country and
  validity, and any need recorded on behalf of a party member who has no profile
  of their own and so was never able to agree to it being written down. It keys on
  the traveller's own recorded values, never on words like "passport" — so a
  packing-list line telling everyone to bring theirs, and the visa and entry notes
  that belong on a published plan, are not flagged, and were never candidates to
  be. Stripping a person's name off a detail does not get it past the check, which
  is the case that motivated keying it this way. When something is found, the
  refusal names where it came from and never prints the value itself, so the check
  cannot leak what it exists to protect. If the record of who is travelling is
  missing, unreadable, out of date, or no longer in a shape the check recognises,
  the publish stops rather than proceeding on a guess; the remedy in every case is
  to publish encrypted, which is what the default already does. Nothing is pushed
  when the check refuses, and the refusal happens before the page is copied
  anywhere.

  **The check reads the whole page, not just the part you can see.** A first cut of
  this check read the page the way a browser paints it — the words a reader sees —
  while publishing copies the file itself. Those are not the same thing, and the
  gap between them was measured: a detail sitting in an HTML comment, in a page
  description, in the alt text of an image, in an inline script, in a style block,
  or in a data attribute went out unnoticed on seven of the eight places tried. Two
  of those are not even hidden — alt text and the page description are read aloud
  by screen readers and shown in every link preview. The check now reads both: what
  a reader sees, and what a reader can retrieve from the page source. What it
  deliberately ignores is the markup scaffolding itself — tag and attribute names —
  which is how it reads a page full of stylesheets and scripts without objecting to
  all of them.

  **It reads the travellers' own files, not only the summary built from them.** The
  summary of who is travelling is rebuilt from each traveller's own file whenever
  those change, so a passport recorded this morning may not be in it yet. The check
  used to read only the summary, and reported a trip as having nothing to protect
  when it plainly did. It now reads the travellers' files directly, and refuses to
  proceed at all when the summary is older than they are — an out-of-date answer is
  treated as no answer, which is the same rule the rest of this check already
  follows.

  **Two ways it used to refuse good pages, both fixed.** A party member recorded
  under an ordinary English name — Will — made every publish of that trip stop, for
  ever, with no way out that did not involve deleting the very record being
  protected. And because the check looked for a passport's country and expiry
  anywhere within twenty-five words of each other, an ordinary multi-day plan that
  mentioned, say, an Irish pub on each day under headings carrying the expiry year
  began refusing from the second day onward and never recovered. Both are corrected:
  a name made only of everyday words is no longer used as a search key, and the two
  halves of a passport must now appear in the same paragraph rather than merely
  nearby. A refusal that fires on correct pages is not a stricter check — it is one
  that gets switched off, which is worse than not having it. What each of these
  still does not catch is written down in the decision record rather than left to be
  discovered.

  **The half of the check covering party members is far wider than it was — and it
  is deliberately not complete.** Of the two
  kinds of detail this check protects, the second is a need recorded on behalf of
  someone who has no profile of their own. A first cut of it looked at two things
  and two things only: that person's name, and one particular line of their record.
  Everything else written about them was let through. That is backwards — the rule
  in the data model is that the whole entry for such a person is off limits, with
  nothing allowed out by default — and it mattered more than a missing line usually
  would, because the one line being looked for turned out to be the wrong one. It
  is the label used in a traveller's own hand-filled form, and the check was
  reading the summary built from those forms, which writes the same information
  differently. So on a real trip that half of the check could match nothing at all,
  while still reporting the page as clear. Three things are fixed together: every
  detail recorded about such a person is now checked rather than a chosen few; the
  marking that identifies them is read wherever it appears rather than only at the
  top of their entry, which matters because losing that top-line marking is a known
  mistake; and the check no longer looks for one particular label, because there is
  no agreed one to look for. Two related states now stop a publish instead of
  passing quietly: an entry whose marking has been removed while the details stayed
  behind, and a marking in the file that the check cannot tie to anything. The
  balance is kept the other way too — a need that a traveller stated about
  themselves and asked to have planned around is still allowed onto the page, as it
  always should have been.

  **Where that half stops, stated rather than left to be found.** It is wider, and
  it is not complete, and that was decided before this release shipped rather than
  discovered afterwards. Needs recorded for someone else are often very short and
  written in everyday words — "no stairs", "not in the afternoon", or simply the
  name of a category on the form. A check that works by looking for the recorded
  wording on the published page cannot use words like those as what it searches
  for, because it would then refuse every plan that happens to mention stairs or
  afternoons, on every attempt, with no way round it short of deleting the record
  being protected. A refusal like that does not make the check stricter; it makes
  it something people turn off. So a value made up entirely of everyday or
  form-vocabulary words is deliberately not used as a search term, and if such a
  value reaches the page it goes out unnoticed. A longer or more distinctive need
  is caught, and so is the person's name unless that too is an everyday word.

  There is a second reason, and it is about the records rather than the check. As
  first written, this paragraph said that nothing in the repository showed what an
  entry for such a person looks like, and offered a count of worked examples as
  support. **That was wrong on the day it was written, rather than overtaken
  afterwards**, and it is corrected here rather than quietly dropped.
  `scripts/test-publish-guard.sh` had been building worked entries of exactly that
  shape — a `## <Name>` heading carrying `[OPERATOR-PROVIDED]` and
  `[THIRD-PARTY]`, with that person's needs beneath it — since the three commits
  that added its third-party fixture groups, every one of them an ancestor of the
  commit that wrote the claim. The heading form is not left to a fixture to imply
  either: `CLAUDE.md` and `agents/00-enrichment.md` both state it. What those
  fixtures are is inputs written to exercise this very check, not a layout it
  matches against — and the marks an entry carries record **provenance**, who
  supplied a value and whether its subject is the person who spoke, where the
  check would need something different: a statement of whether a given line may be
  published. That is the thing still to be agreed. The check therefore reads
  whatever a line states instead of looking for an agreed layout — the right
  response to that, and not the same thing as covering everything written about
  that person. Agreeing that layout, and marking on each detail directly whether
  it may be published, is a separate piece of work already planned; it is not
  something this check can settle on its own. None of this
  affects the rest: passport details are covered as described above, an
  undeterminable answer still stops the publish, and the encrypted path — the
  default — is untouched.

## [0.12.0] — 2026-08-22 — First-run experience

Four fixes aimed at the first hour with this repository, and at the release
process that publishes it. Someone who has just cloned the repo now finds the
directory their trips belong in, is told why it is empty, and gets a straight
answer from the one read-only command instead of being sent back to a directory
they are already standing in. The two documents they are most likely to read
back-to-back name that directory the same way. They can size roughly what running
the engine costs before committing to setup. Nothing about how a trip is planned
changes — this release is about arriving, not about planning.

The fourth fix is about this file. A release changelog used to be written after
the release had already merged and been tagged, as a separate commit straight to
`main` — which meant the entry never travelled inside the release it described,
and never passed the check that reads everything else. This entry is the first one
written the other way.

### Added
- **`trips/` is present on a fresh clone, with a signpost that explains it
  (`trips/README.md`, `.gitignore`).** The directory your trips live in used to
  exist only after you created a trip, so a new clone simply did not have it and
  nothing said where trips were meant to go. It now ships with a tracked README
  explaining what belongs there and why the directory looks empty. Trip data
  itself is still ignored and still never published — the signpost is the single
  tracked exception, and a CI invariant now holds both halves of that: the
  signpost stays tracked, and a trip file underneath it stays ignored.
- **The README gives an order of magnitude for what running the engine costs
  (`README.md`).** Planning a trip end to end drives a lot of model usage, and
  until now nothing said how much. There is now a stated magnitude for a first
  full plan and for the cheaper things you do repeatedly afterwards — enough to
  decide whether to start, before investing in setup. It is a magnitude, not a
  quote: actual cost moves with the model you point at it and with how large the
  trip is.
- **A written release procedure (`CONTRIBUTING.md`).** There was no document
  anywhere in the repo describing how a release is cut. There is now, and the part
  it exists to state is that the changelog entry belongs on the release branch,
  landing through the release pull request with everything else — not as a commit
  to `main` afterwards.
- **The branch-protection posture is on the record (`SECURITY.md`).** `main`
  allows its administrator to push directly, bypassing the pull-request
  requirement and every required check in one step. That was true and undocumented;
  it is now written down as a decision, with the argument on both sides, the one
  time it has been used, and the condition that should cause it to be revisited.
  The mitigation below is honest about its limit: the checks now run on a direct
  push, but running is not blocking, so what this buys is detection after the
  fact rather than prevention.

### Changed
- **One notation for the trip directory, everywhere (`CLAUDE.md`,
  `templates/traveler-intake.template.md`, `templates/trip-context.template.md`,
  `agents/00-enrichment.md`, `agents/destination-ideation.md`,
  `reference/data-model.md`, `examples/two-origin-demo/trip-context.md`).** The
  documents and the templates they point at had drifted into different ways of
  writing the same placeholder path, so a reader moving between them had to work
  out that two spellings meant one directory. Twenty-eight occurrences are now a
  single convention, and the convention is stated once rather than left to be
  inferred.

### Fixed
- **`list` works on a plain clone, and says what is actually wrong
  (`scripts/publish-trip-site.sh`).** Listing your trips is a read-only scan of a
  local directory, but it used to require GitHub authentication before it would
  run — so a new user was stopped by a login prompt for a command that never
  needed one. It also reported a missing `trips/` directory as though you were
  running from the wrong place, which sent people to fix a working directory that
  was already correct. Both are fixed: no authentication for the read-only path,
  and a missing directory is now reported as a missing directory.
- **The personal-data gate covers commits that reach `main` without a pull
  request (`.github/workflows/depersonalization.yml`).** The gate that keeps
  personal email addresses and OS home paths out of this public repository ran
  only on pull requests, so anything pushed straight to `main` was never scanned —
  which is exactly how release changelog entries used to arrive. It now runs on
  pushes to `main` as well. Adding that trigger alone would have produced the
  worse outcome of a check that runs, reports clean, and reads nothing, because a
  push carries no pull-request context to derive a range from; the gate now works
  out its range from whichever event started it, says in its own output which
  commits and how many files it read, and fails rather than reporting clean if it
  cannot work that range out at all.

## [0.11.0] — 2026-08-22 — Satisfaction metric refinements

Three refinements to the satisfaction layer, each closing a place where the
coverage view described something other than the trip as it is actually lived. A
need was graded on days its traveller had not yet arrived. A want you have every
morning could only be recorded as a want you have once. And a day's anchor meals
could all drift into the same grab-and-go format with nothing in the metrics
noticing. Nothing new is asked of a traveller at intake beyond one optional line
per desire. The first two changes are invisible on a trip where everyone shares
the group's window and nobody holds a daily want; the third changes what the food
agent offers for the anchor role on any trip.

### Added
- **A want you have every day, recorded as one
  (`templates/traveler-intake.template.md`, `agents/00-enrichment.md`,
  `agents/03-scheduling.md`, `agents/05-hub-planner.md`,
  `agents/06-validator.md`, `reference/data-model.md`).** A desire can now carry
  an optional `Recurrence:` of `one-off` or `daily` — a morning coffee before the
  day starts, a swim, an evening walk. It is a separate question from how much
  the want matters: a daily want may be an anchor, a wish or a nice-to-have, and
  neither label implies the other. Only an explicit `daily` counts; a blank or
  em-dashed line is a one-off, and the wording of a desire is never read as
  evidence of cadence. A daily want becomes a standing slot on every day that
  traveller is present — their own window, not the trip's — placed in the time
  block the desire names, and no slot is placed on a day they are away. Three
  bounds hold: it is never the day's anchor whatever its tier, it never exempts a
  venue from the two-appearance cap (so a week-long ritual is a week of that kind
  of stop, not seven visits to one address), and it yields to needs like any
  other desire. It is reported per day and counts as covered only when every
  present day carries it; a partial run is not covered, with the missed days
  named.
- **Convenience formats are capped as anchor meals, not as entries
  (`agents/02-food.md`, `agents/05-hub-planner.md`, `reference/data-model.md`,
  `CLAUDE.md`).** Grab-and-go, konbini and counter, standing-counter,
  market-stall and the other minimal-commitment formats stay welcome without
  limit as grazing, snack and casual entries — a thin casual section was always
  the anti-pattern here. What is capped is how many of them are offered for the
  **anchor** role: at most two nominations per category across the list, the
  second one intentional rather than a default. The cap is about commitment and
  format, never about effort — a walk-in counter can be a legitimate anchor and
  nothing here pushes toward reservations. Each convenience entry now states its
  anchor eligibility, the hub honors that marker without recomputing it, and a
  new anti-pattern names the drift the rule exists to catch: anchors accumulating
  as convenience formats because they are easy, cheap and always open, until the
  trip's anchor meals are three konbini runs and a standing counter.
- **A sixth coverage dimension — meal-variety concentration
  (`reference/data-model.md`, `agents/05-hub-planner.md`,
  `agents/06-validator.md`, `CLAUDE.md`).** The satisfaction view now names six
  dimensions rather than five. The new one is a per-day balance signal for
  whether a day's meals concentrate in a single convenience format instead of
  ranging across formats. It follows the same seam the rest-recovery signal
  already follows: the per-category anchor cap above is the hard selection-time
  rule, and this is the softer per-day reading of whether the resulting spread is
  healthy beyond it. Like every balance signal it is named and tracked with its
  value left to design — nothing in the satisfaction layer scores or optimizes
  yet.

### Fixed
- **A need is graded only on the days its traveller is at the destination
  (`reference/data-model.md`, `agents/06-validator.md`,
  `agents/05-hub-planner.md`, `agents/03-scheduling.md`).** A need's applicable
  days are now the days its governing constraint governs **intersected with**
  that traveller's own at-destination days, so a mobility limit is no longer
  failed on a day its traveller had not yet landed. Absence is the only presence
  failure that removes a verdict: a traveller who is at the destination but
  **unavailable** is still graded, because they are here on a parallel track and
  their needs bound that track exactly as they bound the main one. Two readings
  are named separately so each consumer cites the one its own job needs —
  placement reads presence (there **and** free), grading reads the window alone —
  and both are defined once in `reference/data-model.md`, with the scheduler, hub
  and validator citing rather than re-deriving them. The trim is always shown
  with its reason (`D2–D4 (at destination D2–D4)`) so a reader can tell a
  presence trim from a constraint subset; a silently narrowed grade is the same
  failure as an unnamed absence. Where a window is only assumed, every day is
  still graded and the *(assumed)* marking travels with it — a hard gate is never
  dropped on a guess — and a party member recorded on needs alone, who carries no
  presence data at all, is graded on every day the constraint admits rather than
  none.

## [0.10.0] — 2026-08-21 — Per-traveler facet depth

A party who leave from different places, or arrive on different days, is now
modelled as the individual people they are rather than as one representative
traveller. Five capabilities land together because each is unusable alone: a
per-traveller derivation of available time, a trip context that can hold more
than one departure origin, a scheduler and transport brief that read presence, a
familiarity signal that calibrates recommendation depth, and a home for a party
member's needs that cannot be published. The single-origin case is unchanged
throughout — the trip-level blocks still render exactly as before.

### Added
- **Per-traveller effective planning days
  (`templates/trip-context.template.md`).** A `[DERIVED]` block sits alongside
  the trip-level one, deriving each traveller's own window, timezone delta and
  partial days from their own arrival and departure rather than the group's.
  `Arrive / leave` and `Leaving from` are each classified independently as
  stated-different, stated-same-as-group, or unanswered — so a window that is
  assumed rather than asserted is marked as assumed everywhere it is used.
  Classification follows what the traveller bound their window to, never numeric
  coincidence: dates that happen to match the group's stay pinned when the group
  rebooks.
- **Additional departure origins (`templates/trip-context.template.md`).** A trip
  can carry more than one origin, each with its own legs and its own list of who
  departs on them. The section's absence is what means single-origin, so existing
  trips are untouched. Leg field labels are identical across the anchor and
  additional origins, so a consumer parses them with one rule.
- **Presence in scheduling and transport (`agents/03-scheduling.md`,
  `agents/04-transport.md`).** Whole-group anchors prefer days on which everyone
  is present; when a booked event, a hard closure or an immovable need forces one
  outside a traveller's window, the day names who is absent and which of those
  reasons forced it. Absent (not at the destination) is kept distinct from
  unavailable (present but committed elsewhere) — only the latter has a parallel
  track worth planning. Transport derives one arrival-day stream per origin.
- **Prior-visit familiarity (`templates/traveler-intake.template.md`,
  `agents/01-activities.md`, `agents/02-food.md`).** An optional, unstarred field
  on a closed scale — never / once / a few times / know it well — calibrates how
  deep recommendations pitch. The starred quick-pass stays at ten fields.
- **A home for a party member's needs (`agents/00-enrichment.md`).** Where
  someone in the party will not file a profile of their own, the organiser can
  record their needs through the existing operator-provided path, marked as
  second-hand. They reach the planner exactly once, attributed to the right
  person, and are superseded rather than duplicated if that person later files a
  profile. The intake form is unchanged: nothing new is asked.

### Changed
- **Third-party information is barred from published output
  (`agents/00-enrichment.md`, `agents/06-validator.md`,
  `reference/data-model.md`).** A need recorded on someone else's behalf shapes
  the plan — pacing, rest, walking distances, venue choice — but never appears in
  any publish-bound artifact, in attributed or anonymised form; in a small named
  party, removing the name does not remove the identification. Two escalation
  paths that would have carried such a value into the published trip file are
  closed by carve-out, so first-party escalation continues to work unchanged. The
  validator treats any leak as Critical, with no warning tier, no waiver, and an
  undetermined result failing closed. Lifecycle facets are bound to first-party
  entries by a single class-wide rule rather than a list of fields, so facets
  added by a later release inherit the bound automatically.
- **Cold-assistant guidance names the third fallback branch (`CLAUDE.md`).** An
  assistant filling the form on someone's behalf is told where a profile-less
  party member's needs belong and that they are never published — the gap that
  produced this work in the first place.

### Decisions
- **ADR-006 — third-party data capture** is ratified. Needs recorded on behalf of
  a party member without a profile may be captured on a non-publishable surface;
  identity data about that person may not be captured at all. See
  `reference/adr/ADR-006-third-party-data-capture.md`.

## [0.9.1] — 2026-08-20 — Intake form: corrective

Three corrections to the traveler intake form that 0.8.0 shipped, and two
changelog headings that were dated a day early. None of the form fixes changes
what is asked for or withdraws a claim — each closes a place where the form left
the reader to guess: **whose** passport belongs on the passport line, whether an
unbooked flight makes the arrival question moot, and which two of the starred
fields actually ask you to think.

### Fixed
- **The `Passport` line covers exactly one person
  (`templates/traveler-intake.template.md`).** The field now reads **yours alone
  — not your party's**, and the section note names where a travelling companion's
  passport belongs: their own copy of this form, saved as
  `trips/[destination-year]/travelers/<their-name>.md`, on their own line there.
  If that person will not have a profile at all, the form now says so plainly —
  their passport is not recorded anywhere — rather than leaving the reader to
  assume it was captured somewhere. The embedded interview carries the same rule,
  and needed an explicit local carve-out from its own **keep their words** rule to
  do it: narrowing a party-shaped answer — *"two of us are Canadian, one is
  Australian"* — genuinely changes the meaning, so without the carve-out a
  compliant assistant would record the party-shaped answer verbatim.
- **`Arrive / leave` is no longer gated on group flights that may not exist
  (`templates/traveler-intake.template.md`).** The field was prefixed *only if
  you're not on the group's flights*, which made it unanswerable before anything
  was booked — the ordinary state of things at intake. It now asks for this
  traveler's own arrival and departure at any booking state, and *"I'm on whatever
  the group books"* is a stated answer rather than something inferred from an
  empty field. The interview says the same and adds the rule that makes it hold:
  an empty field means **unknown**, never *no constraints*.
- **The starred quick pass says on the line where the thinking is
  (`templates/traveler-intake.template.md`).** Eight of the ten starred fields are
  a pick-from-the-list or a short phrase; two — a need and a desire — ask you to
  think, and nothing said which. Both now carry **one line is a complete first
  pass** on the line itself, each with a start-here phrasing and a sharpen-later
  phrasing, and the desire field states that an archetype from the menu above is a
  complete answer on its own. `Comfort range` gained its option set on the line —
  *keep it lean / mid-range / spend freely* — so the one starred money question is
  answerable by recognition like the rest. Nothing was retracted here; a locator
  was added.
- **`[0.8.0]` is dated to the day it was published.** The heading ran a day early
  and now reads `2026-08-19`.
- **`[0.1.0]` is dated to the day it was published.** The same defect, further
  back; the heading now reads `2026-07-01`.

### Notes
- The two heading corrections are one defect, not two: a date taken from the UTC
  timestamp rather than from the publish date as it read where the release was
  cut. A release published in the evening Central time falls on the next day in
  UTC, so the UTC reading runs a day ahead. Dates in this file are the GitHub
  Release publish date rendered in Central — this entry's own heading included.
- The **2–3 minutes** on the starred first pass is unchanged, and is an estimate
  rather than a measurement — nothing in the repo times a real fill.

## [0.9.0] — 2026-08-20 — Nightlife agent

Going out at night now has **an owner**. Cocktail bars, clubs and live-music
rooms used to fall between the Activities evening section and the Food agent, so
nightlife came out inconsistently — sometimes planned, sometimes missing, and
filed under whichever agent happened to reach for it. A dedicated nightlife agent
now researches those venues, the hub places them into the evening, and the
validator checks the nights a traveler actually asked for.

### Added
- **Nightlife research agent (`agents/07-nightlife.md`).** Owns going-out venues
  — cocktail bars, clubs, live music, late-night rooms — by the primary-draw
  test: what is the reason you go? It produces `outputs/nightlife-list.md` and
  deliberately does not schedule. Night-fit is captured in three day-independent
  fields — `Nights & hours`, `Night type`, and **`Next-morning cost`** — so a
  late night is weighed against the morning after rather than judged alone.
- **A three-depth desire gate.** The agent runs FULL (a full menu, minimum 12
  entries), LIGHT (minimum 5, weighted to low-key and non-drinking options), or
  SKIP, depending on how much nightlife the party actually wants. A SKIP still
  writes a short gate-result note, so a missing list never reads ambiguously as
  "nobody wanted it" *or* "the agent never ran".
- **A nightlife block in the day template (`agents/05-hub-planner.md`).** The
  site layout spec already described how a night card should render; nothing
  emitted one for it. Each day now carries a Nightlife block — or an explicit
  no-nightlife line with its reason, never both and never neither.
- **Per-night coverage check (`agents/06-validator.md`).** On nights a present
  traveler wants nightlife, the validator reports whether the night is covered.
  Warning and Note only, with no Critical tier, so nightlife is optimized for
  and never forced onto a trip as a required anchor.

### Changed
- **A three-way going-out boundary (`agents/01-activities.md`,
  `agents/02-food.md`).** Activities, Food and Nightlife now state the same
  partition reciprocally. If the reason to go is the drinking or the room, it is
  Nightlife; if it is the eating, it is Food; if it is a sight, a view, or a
  scheduled event that happens to fall after dark, it is Activities. A venue that
  plausibly fits two is claimed by its primary draw and cross-referenced by the
  other, never listed twice.
- **Nightlife wired into the pipeline (`CLAUDE.md`, `README.md`).** The nightlife
  agent is dispatched in the research phase after Food and before scheduling,
  `outputs/nightlife-list.md` becomes a required hub input, and night venues
  carry the Category and Reservation wiring — for a nightlife venue the
  reservation slot holds the door policy: cover, guest list, dress code, or
  walk-in — so every night card resolves to a map link like every other card.
- **First cross-spoke venue dedup rule.** When two agents propose the same place,
  one rule now decides which of them keeps it, so a venue stops appearing twice
  in one plan under two different headings.

### Notes
- The **natural-occasion** path — nightlife proposed because the trip contains a
  weekend night, a birthday or a last night, rather than because someone asked
  for it — is documented but **not yet reachable**. Nightlife driven by a stated
  desire works throughout; the occasion path is a named follow-up.
- The Tokyo worked example under `examples/` still splits its evening venues the
  old way and now disagrees with the boundary this release ships. The example is
  unchanged here and is being corrected separately.
- On a night where the group splits into parallel tracks, the day carries one
  Nightlife block rather than one per track. Split-night nightlife is a named
  follow-up.

## [0.8.0] — 2026-08-19 — Self-guiding traveler intake

The traveler profile now **guides the person filling it in** — by itself, or through
any assistant they hand it to — and captures the whole journey rather than just the
in-destination experience. A traveler arriving at a blank form gets a two-to-three
minute starred first pass, recognition menus instead of open prompts, and an embedded
interview that travels to any model family. What they enter is carried all the way
through to the derived per-traveler model.

### Added
- **Embedded portable interview (`templates/traveler-intake.template.md`).** A
  model-agnostic guide below a clear end-of-profile delimiter. Upload the whole file
  to any assistant, say "help me fill this out", and get a section-by-section
  interview — one section at a time, choices offered, "skip" always valid, nothing
  invented — followed by one clean filled profile with the guide stripped. Harmless
  to a hand-filler who leaves it in place.
- **Cold-start essentials.** Ten starred fields, one per qualifying section, each
  answerable by recognition or a short phrase. The star means *start here*, never
  *required* — a blank profile has always been an operator fallback in this engine,
  not a failure.
- **Recognition menus for Interests and Desires.** A tick-what-sparks interest
  palette and a fifteen-item desire-archetype palette, so the two most open prompts
  in the form no longer start from a blank page. The archetype wording doubles as a
  theme-tag vocabulary, which sharpens desire-overlap matching.
- **Take-off→landing coverage.** New `Getting there & back` section (`Leaving from`,
  `Arrive / leave`, `Journey comfort`, `Passport`) and `Where you stay` pair
  (`Lodging style`, `Rooming`), plus `Party` and `Special occasion?`. Each links to
  its trip-level home — Logistics, Accommodation, Group — and refines it rather than
  restating it.
- **Fail-closed passport non-publication check (`agents/06-validator.md`).** Passport
  is captured as issuing country and validity month only, never a number. The
  validator now fails the trip if either reaches the published render path, and an
  undetermined result is a failure rather than a clean pass — so the field ships with
  its guard rather than on a documented promise.

### Changed
- **Lifecycle facets: six → nine (`reference/data-model.md`).** The facet table gains
  Party, Journey & origin, and Accommodation, each with its link target; both prose
  sites that enumerate the facets now agree with the table.
- **Enrichment carry-through (`agents/00-enrichment.md`).** All nine facets carried
  with every field label quoted, `Special occasion?` carried explicitly as a
  non-facet, and the desire parse anchored on its labels so the hub and validator
  `Priority tier` columns have something to bind to.
- **Desire label `Priority:` → `Priority tier:` (`templates/traveler-intake.template.md`).**
  Aligns the form to the label the data model, hub planner, and validator already use.

### Fixed
- **Non-conformant need-category values.** The data model's worked examples used
  `Required rest` and `Heat tolerance`, neither a member of its own enum; corrected
  to `Rest` and `Heat`. The enrichment agent's category vocabulary was corrected the
  same way. The template's enum was already correct and is unchanged.

### Notes
- Six of the eighteen existing facet labels were unquoted in the enrichment
  carry-through block while that block asserted a parse-by-the-labels contract;
  repaired in passing since the block was being rewritten.
- The matching facet enumeration in `CLAUDE.md` is carried separately — see the
  release PR.

## [0.7.0] — 2026-07-26 — Faithful site rendering

The published site now renders the plan **faithfully and legibly**: every event
carries a standard, validator-gated map link; days that split the group show as
parallel labeled tracks instead of duplicate pages; day headers read as editorial
travel voice rather than AI meta-notes; and the full plan — including split tracks
— round-trips into the site with nothing silently dropped.

### Added
- **Standard map-link component + location invariant (`reference/site-layout-spec.md`).**
  One `.map-link` treatment across every card tier, sourced from
  `outputs/links-reference.md` — one venue, one URL, everywhere it appears. Every
  event card carries exactly one; transit connectors carry none.
- **Location-invariant validator gate (`agents/06-validator.md`).** A new audit —
  every itinerary event must resolve to a map (or official-site fallback) link, and
  a missing link is Critical, so a trip with a missing link fails validation.
- **Day-header content contract (`reference/site-layout-spec.md`).** Day headers are
  specified as {day theme or anchor place} + {one editorial tagline}, with a ban
  list for meta/AI phrasing, voice exemplars, and a worked before/after. The hub's
  day-header output is bound to the contract.
- **First-class split-day component (`reference/site-layout-spec.md`).** A day that
  splits the group renders as N≥2 parallel labeled track columns, each with its own
  map and named split/rejoin endpoints, from the hub's Parallel Track blocks —
  replacing the old duplicate-full-day-page treatment.
- **Plan/site single-sourcing & round-trip fidelity (spec §9).** The site is
  single-sourced from `outputs/`; every plan element resolves to a rendered
  component or a named exclusion (surjective plan→site, nothing silently dropped),
  checked at build and at every update.
- **ADR-005 — Location invariant.** Records the cross-cutting decision that the
  split-day and unification slices build on.

### Notes
- A spec/contract release — the deliverables are the site-layout spec, the
  validator, and the hub contracts; a site is generated per trip from them.
- Follow-ups noted for a later release: re-synthesizing the Tokyo worked example out
  of its legacy duplicate-page form, and wiring the day-template nightlife block
  that §9's round-trip mapping references.

## [0.6.0] — 2026-07-01 — Destination ideation

The front of IDEATION: help a group decide *where* to go before any destination
is fixed. From each traveler's individual destination leanings, the planner now
derives one ranked group shortlist to choose from — so a trip can start at "we
don't know where to go yet" instead of assuming a destination is already picked.

### Added
- **Destination Ideation agent (`agents/destination-ideation.md`)** — reads every
  traveler's destination leanings (`Would love` / `Rather skip` / `Trip vibe`) and
  writes `outputs/destination-shortlist.md`, a ranked group shortlist. Ranking is
  **equity-weighted coverage**: love-count adjusted so every traveler is
  represented near the top, `Rather skip` as a hard veto, and `Trip vibe` as the
  rationale. It recommends only — the group decides, nothing auto-picks — and hands
  off to DISCOVERY once a destination is chosen.
- **Worked example (`examples/ideation-demo/`)** — a four-traveler run showing the
  ranked shortlist, an applied veto, and the equity case (a lone-lover destination
  kept that a popularity-only ranking would drop).

### Notes
- Realizes the data model's forward-hook (a): the per-traveler files still only
  *capture* leanings; the aggregation lives in the new agent, never in an
  individual file. Enrichment and the data model were updated to point at the
  now-realized hook.
- Ships the destination-ideation seed (group destination recommendation). A fuller
  ideation flow (group shortlist → group decision → DISCOVERY handoff) remains
  documented future growth.

## [0.5.0] — 2026-07-01 — Publish-flow privacy & lifecycle

Rounds out the private-publish flow (v0.1.0) with the privacy and lifecycle
controls a real "site manager" needs: hide the destination in the repo name, see
every published site at a glance, and take a site back down.

### Added
- **Opaque repo names (`publish --opaque`)** — name the per-trip repo with a random
  token (e.g. `trip-a1b2c3d4e5`) instead of the readable `[destination]-[year]-trip`,
  so the destination and year no longer show on your public profile. The name is
  saved to `.publish-slug`, so `update`/`rotate`/`unpublish` resolve the same repo.
  Readable names stay the default (opt in per publish).
- **`list` — published-site inventory (read-only)** — one command shows every trip
  under `trips/`: its repo, live URL (or "not published"), last-published vs
  last-edited, and a **stale** flag when your local build is newer than what's
  deployed. Never writes, encrypts, or pushes.
- **`unpublish` — takedown** — take a published site down: by default it deletes the
  per-trip repo (removing the site *and* the destination/year in its name), or
  `--disable-pages-only` keeps the repo and just takes the site offline. It confirms
  before an irreversible delete, is idempotent (a no-op if already gone), and is
  honest that content may linger in third-party caches after takedown.

### Notes
- Deleting a repo needs the `delete_repo` gh scope (`gh auth refresh -h github.com -s delete_repo`);
  `unpublish` says so and offers `--disable-pages-only` as the no-extra-scope path.
- The privacy model is unchanged: published bytes are world-fetchable ciphertext
  (secret-gated by passphrase + 600k-KDF, not access-controlled). `--opaque` closes
  the repo-name metadata leak; commit timestamps still reveal publish activity.
- Regression tests extended (`test-publish-guard.sh` groups H/I/J) covering opaque
  naming, the inventory helpers, and the takedown safety gates.

## [0.4.0] — 2026-07-01 — Orchestration: equity-aware planning & replanning

The group planner that runs all three optimization engines and reconciles them
into one itinerary — and, when plans fall through or someone's wishes change,
rebuilds it fairly instead of grabbing any replacement. Built on v0.3.0's engines;
this is the layer that makes them work together for the whole group.

### Added
- **Equity-aware planning** — the planner runs the routing, experience, and
  fair-coverage engines together and reconciles where they disagree (a tight route
  vs. protecting one person's must-see vs. a needed rest day) into a single plan —
  everyone's needs applied first as hard limits, plus a per-traveler view of who is
  served and where the trip is lopsided. When the objectives collide, the tradeoff
  is named and shown, never silently dropped.
- **Equity-aware replanning ("who lost what")** — when a booking falls through, or
  a traveler edits their profile (a new must-see, a dropped wish), the planner works
  out who lost the most, rebuilds toward them first, and regroups the scattered gaps
  into one coherent thread rather than unrelated swaps — keeping everyone's needs
  intact through the recovery.
- **Side-bars / group splits** — when someone wants their own time, or interests
  diverge enough, the planner proposes single / small-group / full-group side-bars
  instead of dragging everyone along or leaving anyone out. The default stays one
  shared plan, and any moment a traveler marks whole-group is never split off.

### Notes
- The *structure* ships here; the *scoring* is deliberately deferred — how the three
  objectives rank, how "hardest-hit" and "enough divergence" are measured, and how
  gaps cluster into a theme are left to a later design pass. Nothing scores yet; the
  planner reasons with the structure and shows its work.
- Every recovery and every side-bar still honors each traveler's needs as hard
  floors — a split or a rebuild never becomes a way to slip a need violation through.

## [0.3.0] — 2026-07-01 — Optimization engines

The first engines that actually *optimize* a trip against the satisfaction
substrate. Each one works a single objective and surfaces its read for the group
planner to weigh — built on v0.2.0; the planner that runs all three and reconciles
them across the whole group comes next.

### Added
- **Geographic routing** — treats travel between stops as a real, minimizable
  cost: it orders each day so the group spends less time in transit and more time
  at the places, surfaces that cost so one plan can be compared against another,
  and spends any freed time on a single deliberate use. It never routes a traveler
  through a must-avoid (a heat window, a mobility limit).
- **Experience balance** — shapes how the trip *feels* across the days, not just
  how tiring it is: it spreads new and exciting things out instead of front-loading
  them, and avoids stacking too many big days back-to-back with no breather.
  Required rest (a real need) is always protected.
- **Fair coverage** — makes sure the plan serves everyone, not just the majority:
  a want several travelers share is an easy win, while a want only one person holds
  is protected so no one is quietly left out. It works on wants only — must-haves
  are always met.

### Notes
- These engines *surface* their objective; the group planner that runs all three
  and reconciles them (efficient routing vs. everyone's coverage vs. the trip's
  arc) is the next release — equity-aware planning.
- Every engine optimizes *within* each traveler's hard needs. Needs are floors,
  never traded away for a better score.

## [0.2.0] — 2026-06-28 — Satisfaction substrate

A structured foundation for understanding what each traveler wants and tracking
what's settled — so trips can be planned for the whole group and picked up from
any stage. Foundation only: nothing optimizes yet.

### Added
- **Per-traveler profiles** — each traveler gets their own intake form (fill it
  yourself, or have an agent walk you through it): needs (must-haves), desires
  (anchor / wish / nice-to-have), plus destination leanings, dates, budget,
  travel style, interests, and people-dynamics. All optional — fill what fits
  your trip's stage.
- **Per-event status** (`planned` / `locked` / `firmed` / `option`) — re-running
  the planner refines only what's still open and leaves booked or settled
  choices alone.
- **Satisfaction metrics** — defined dimensions: needs-compliance (pass/fail),
  desire-coverage, and balance signals for equity, experience, and rest.
- **Data-model document** — the canonical architecture for the satisfaction
  layer (storage homes, reconciliation, lifecycle).

### Changed
- Iteration and resequencing touch only `planned` events; `locked` / `firmed`
  events are preserved unless you name them, and the validator flags any
  unintended change.

### Notes
- Per-traveler data stays in private, git-ignored working files and is never
  published.
- This release is substrate — nothing optimizes yet. The optimization engines,
  equity-aware (re)planning, group side-bars, and destination ideation build on
  it next.

## [0.1.0] — 2026-07-01 — Private-by-default trip sites

- Published trip sites are encrypted client-side and private by default — only
  ciphertext is pushed to the public per-trip repo, gated by a passphrase, so a
  trip's details are never world-readable.
- A fail-closed pre-push guard refuses to publish anything but verified
  ciphertext.
