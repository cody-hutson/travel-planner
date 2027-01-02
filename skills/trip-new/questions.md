# What setup may ask — the whole list

**This file is `/trip-new`'s closed list of questions, authored here and nowhere else in this command.** `skills/trip-new/SKILL.md` § *Create* opens it before that section asks anything, and binds setup to follow it. **This file declares no read.** Everything here belongs to a trip being created.

Four rules hold throughout.

- **Setup asks nothing that is not on this list.** It asks for what the next step uses, and says what can wait.
- **What the person has said already is not asked for.** It is shown back, and they can correct it. Asking whether to run this command, where nobody typed it, a message put again for want of an answer, and a name asked for again because its shape was refused, ask nothing new.
- **A question nobody answers stays unanswered.** Its line keeps the square brackets the form ships. Setup writes no *none*, no *unknown* and no dash on it, and its last message says once what is still open.
- **No command setup shows holds a value nobody gave.** It holds a name that is on the trip, and what was said. Setup's files write a command with its blanks, like `<name>`, and often without its trip. Setup shows it filled in, and with `--trip <slug>` where it is a command for this trip. Where something is still to be said, setup says in words what it needs, and gives the whole line once it is said.

## Before the trip is made

| Setup asks | Only where | Which start | The step that uses the answer | Where it is kept |
|---|---|---|---|---|
| **The name.** *"What shall I call this trip? A place and a year, like `lisbon-2027`, or an idea and a year, like `beach-2027`. If it's a place, is it settled?"* An example it gives is a name no trip on file has. Where `--trip` and the name typed disagree: which was meant | no name came with the command, and the talk has settled no place and year | any | every later command, which finds the trip by it | the folder's name |
| **Whether the place is settled.** *"Is Lisbon settled, or still one of the options?"* | a place was named, and nobody said which | `IDEATION`, `DISCOVERY` | the next command: a ranked list of places, or a plan | `## Mode` |
| **Which of two starts.** *"Two starts fit what you said. Plan around what is booked (ENRICHMENT), or plan with nothing fixed (DISCOVERY). Which one?"* | a place is settled, something is booked, and something else says that the booking, or the place, may change. Where it is not asked, the first rule that matches in `skills/trip-new/SKILL.md` § *The starting mode* stands: `ENRICHMENT` where a flight, a train or a place to stay is booked. `Mode notes` say what may still change. Where a place is settled, something booked may still change and the start was not asked, setup's last message says which start it took and what may still change, and gives `/trip-record mode DISCOVERY --trip <slug>` for planning with nothing fixed | `DISCOVERY`, `ENRICHMENT` | the plan, which keeps what is booked or does not | `## Mode` |
| **Who is going, or how many.** *"Who's going?"*, in the words `skills/trip-new/SKILL.md` or `skills/trip-new/saved-people.md` gives it. The list of what was said, and the yes to it, go in the same message | always. Names said already are shown, and only what is missing is asked | any | the ranked list and the plan, which count each person, and one form for each | `## Group` |
| **Who somebody is, where it changes the roster.** One message. **Two travellers on one trip cannot carry one name,** or two names with one key (`reference/data-architecture.md` § 3.2), like *Zoë* and *Zoé*, or *Sam B.* and *Sam. B*: it asks what the trip should call each. Two left with one name both count in the total, and neither gets a row. **Where that section's rule leaves nothing of a name,** as with *李*, *Ольга* or *Ø*, it gives no file name: for anybody named, it asks what the trip should call them in letters from a to z, like *Li*. Where somebody is saved, it asks as well what `skills/trip-new/saved-people.md` § *What is settled before the first write* lists: *"Is everyone coming, and is the Sam you named Sam Ortiz?"* | two travellers were given one name, or two names with one key, or a name gives no file name, whoever is saved; or somebody is saved, and one of that section's cases holds | any | the same as the row above | `## Group` |

**That is at most two questions, and three where the last row applies.** Name, place and start never add up: where the name and the start are both open, one message asks both, and where it takes an answer to settle the place, the start is not asked after it. Where the answer names a place and does not say that it is settled, it is still one of the options, and setup does not ask again.

**Where nobody can answer,** setup stops at the first of these it meets and makes no trip. It says that nothing was saved, and that `/trip-new <name>`, or `/trip-new` where there is no name yet, starts again in a chat where somebody can answer.

A name made of an idea, or of a place that is not settled, is no destination: the trip file's title line keeps its `[DESTINATION]`, and the name stands in the log's title. Any place can still come first on the ranked list.

## Once the trip's files are written

| Setup asks | Only where | Which start | The step that uses the answer | Where it is kept |
|---|---|---|---|---|
| *"Which name is yours?"* | the person typing gave answers of their own, or a need, and no words say who they are | any | the ranked list, which reads each person's own answers, and the line that takes a need | their own form, or that line |
| **Whether to connect saved people,** on one yes, as `skills/trip-new/saved-people.md` § *The offer* words it. With it: which of several, *"which one, or none of these?"*; *"Is that the same person?"*; *"Is Priya, or Priya Nair, the saved Priya Nair?"*; § *Two people saved under one name*; and, where they ask for the list only now, who on the trip is saved and under which name | a name on the trip matches somebody saved, or was picked | any | the ranked list and the plan, which then read their saved answers | the `person:` line of their form |

One that is left open is put once more, and not again.

## What can wait, and until when

Setup says this in its last message. **It asks for none of it, and waits for none of it.** Leave out a line whose answer was said already, and the whole part where nothing is left.

| What | Until when | Enough for now |
|---|---|---|
| a place, or a kind of place, each person would love or rather skip | `/trip ideas`, which ranks nothing else | *"somewhere warm by the sea"* |
| the dates, and whether they are fixed | `/trip plan` | *"12 to 16 June 2027"*. A month or a length said early does not count as the dates |
| flying or driving | `/trip plan` | *"driving from Leeds"* |
| the budget, kept under `## Budget Posture` | `/trip plan` | *"about 3,000 for all of us"* |
| where to sleep | `/trip plan` | *"near the old town"* |
| what each person needs, like food, health or an easy walk, and any limit on what they can spend | `/trip plan`. Nothing plans around a need until the line for it is sent | whose it is, and what it is. The line is in § *What takes a need, and a limit on spending* |

The first row counts as said once one person has named a place or a kind of place: the forms ask the others. Where it stays in, put it first, and write *Only the first of these is for the ranked list.* for *The ranked list needs none of this.* An answer to it is the person's own: name `/trip-record profile <name>` for it, and never the line below. Where the trip starts at `DISCOVERY` or `ENRICHMENT`, leave out the first row, and *The ranked list needs none of this.* Nothing stops a plan made without the others. It then has less to go on.

> **What can wait.** The ranked list needs none of this. It's worth sending before the first plan.
>
> - **Are the dates fixed?** They're fixed · they can move · not known yet
> - **How will you get there?** Flying · driving · not known yet
> - **What can you spend, all together?** A rough amount is enough
> - **Where to sleep** can wait too
> - **What somebody needs,** like food or health, or a limit on what they can spend: tell me whose it is and what it is, and I'll give you the line that saves it. Nothing plans around it until you send that line
>
> Pick one, or say it your own way. This much is plenty: "12 to 16 June 2027, driving from Leeds, about 3,000 for all of us." Tell me here, and I'll give you the line that saves it.
>
> Leave out what you don't know yet. It stays open, and nothing is made up for it.

- **The words in quotation marks are an example, and never a command.** They show how little is enough. Leave out of them what was said already.
- **Where they answer, give them the line filled in,** ready to send: `/trip-record fact --trip <slug> "<their words>; <their words>"`. It holds what they have said, before the trip was made or since, and nothing else. Setup does not write these parts of the trip. *Not known yet* gives no line.
- **One line, and not two.** Where setup gives a line for what was said already, these go in it, and the message says *"Tell me here, and I'll put it in the line above"* in place of *"Tell me here, and I'll give you the line that saves it."*
- **Each thing is parted by a semicolon,** and the two choices each open with *note for all agents:*, which tells `/trip-record fact` where they go. Once a day is known, the journey is sent again with it, and goes among the trip's legs. **What somebody needs never goes in this line, or in a note:** it goes the way of the last row above.
- **The part on needs shows no line,** because nobody has said one yet. Leave that part out where the message has given the line for a need already.

## What takes a need, and a limit on spending

**Setup saves neither. It gives the line that does,** in its last message for one that was said, and here in the chat once somebody says one. Every such line is made from this section. This one comes first, because it works at once, for this trip:

| Whose it is | The line, in the words that were said |
|---|---|
| the speaker's | `/trip-record travelers --trip <slug> "Ash: I'm allergic to nuts"` |
| somebody else's, named | Both of these, and which goes with which case. If Sam will fill in a form: `/trip-record travelers --trip <slug> "Sam: uses a wheelchair"`. If not, or if you don't know yet: `/trip-record person Sam --trip <slug> "uses a wheelchair"`, which also asks to take Sam off the group list, because the trip's page shows that list. Sam still counts as going, and a form Sam fills in later takes over |
| somebody's who is not named | None yet. A rule about places can stand in for the need and name nobody, like step-free places only: *"Tell me whose it is, or give me a rule like that, and I'll give you the line that saves it."* |
| a limit on what one person can spend | The line for that person, with the limit in it: `/trip-record travelers --trip <slug> "Ash: can't go over 500"`. Say that it may ask what the amount covers, and in which currency. Say as well that the planner works to the limit, and that nothing adds up that person's costs against it yet |

- **The name stands in front, with a colon.** Without it `/trip-record travelers` asks whose the need is, and saves nothing. Where setup does not know the speaker's name, it asks for that first, as § *Once the trip's files are written* words it.
- **Second, for keeping a need for every trip:** `/trip-record interview templates/person-intake.template.md <name>`, answered by that person. Where they are saved, their record's id stands in place of the name. Say with it: *"Tell me once it's saved, and I'll give you the line that connects it to this trip, because this trip reads it only then."* That line is `/trip-record link <name> <person-id> --trip <slug>`. Where they have no form on this trip, `/trip-record profile <name> --trip <slug>` comes before it. Where they are connected to their record already, the interview alone is enough, and that sentence is left out.
- **A limit mostly holds for one trip.** Give the interview for it only where they say that it holds for every trip.
- **Never `/trip-record fact` for a need or a limit,** and nothing of either in `trip-log.md` or `trip-context.md`.

## Choices

- **Where an answer is one of a few, the message says each of them in words,** as above. So it works where nothing can be clicked.
- **Where the assistant can show choices to pick from, it may,** in the same words, and with room to type something else.
- **Any answer in the person's own words counts.** Where it fits none of the choices, take what it says, and do not push it into one.
