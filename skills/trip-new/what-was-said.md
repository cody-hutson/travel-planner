# What was said already — how `/trip-new` shows it and saves it

**This file is `/trip-new`'s procedure for what somebody said about a trip before it existed, authored here and nowhere else in this command.** `skills/trip-new/SKILL.md` § *Create* opens it before that section asks anything, and binds setup to follow it. **This file declares no read**: every file a step below opens is named on that section's `**Reads:**` line. Everything here belongs to a trip being created.

You don't have to say it again: setup shows what you have already said, and saves what it can when you say yes.

*The speaker* is the person typing. Two rules hold throughout.

- **Nothing that was said is saved without a yes.**
- **The words are the speaker's own.** Words may be left out. None is added, changed or moved.

## What counts

A statement counts when all four of these hold.

1. **The speaker typed it in this conversation, and the words can still be seen.** What the assistant said does not count, even where the speaker answered *yes* or *sounds good*. Nor does a pasted text, a file, or a summary of earlier talk.
2. **It is about this trip.** An earlier trip is not, nor is another one being planned. A comparison with an earlier trip, like *same as last year but cheaper*, is left out whole. An aside about one is cut, and the rest stands: *not Spain, we went last year* is *not Spain*.
3. **It states something.** A question, a joke and another person's words do not.
4. **The speaker has not changed it since.** The latest words stand. Taking a wish back is no wish to stay away: after *a beach place*, *scrap the beach, let's do a city* leaves `Would love: a city` and no `Rather skip`.

Where it is not clear that all four hold, leave it out. The speaker can add it.

**Something the speaker asks to keep from somebody is not listed or saved,** and neither is the ask. Say that one thing was left out, and that the trip's files can be read by whoever opens them.

Three things are never on the list, because setup takes them another way: who is going, how many are going, and a named place that is settled. The first two answer *Who's going?*. The third goes in the trip's name and title, and `/trip-record destination` records it. **A place the trip is named after that is not settled, or a kind of place where nothing else they said names one, is on the list,** as a place they would love, also where it was typed only in the command.

## Where each thing goes

One sentence can say several things. Take them one at a time through these steps, in this order. **The first step that fits decides.**

| Step | What was said | Where it goes |
|---|---|---|
| 1 | **A need, of anybody.** What somebody's health, body, diet, faith or care requires: an allergy, what they never eat, trouble with stairs, a pregnancy. So is a limit on what one of them can spend: *I can't go over 500*. It makes no difference whose it is, or whether they are named | **Nowhere.** Not the trip's log, and not under another step |
| 2 | **A wish or a dislike of somebody else's,** named or not: *Lena would love hiking*, *the kids need a pool*, *he hates flying* | **Nowhere** |
| 3 | **Whole days (not hours), money or plans of the speaker alone:** *I can't do the first week of June*, *about 500 for me* | The speaker's own answers for this trip |
| 4 | **A firm fact.** Days of the trip, or of *we*. An amount for everyone, or for each, also where it is said as a limit. A thing said to be chosen or booked. A fact about somebody that is no need and no wish: *one of us has to work that day*, *Jonas has to work on the 14th* | The trip's log, and one line to send |
| 5 | **Any other answer of the speaker's own** with a line in the table below. A wish of *we* is the speaker's alone: *we'd all love the sea* | The speaker's own answers for this trip |
| 6 | Anything else | The trip's log |

- **The word *need* makes no need.** Ask what happens if the plan ignores it. If somebody is harmed or shut out, it is a need. If they are let down, it is a wish. What they would like to spend, as in *cheap* or *not too expensive*, is no limit. Where you cannot tell, it is a need.
- **A wish given because of a need is part of the need:** *somewhere flat, I can't do stairs*. A plain yes keeps nothing of it. Where the need is the speaker's own, setup offers the wish by itself, without the reason, and saves it only where the reply names it. What the need itself requires, like *no flying* when pregnant, is no wish and is not offered. Where you cannot tell whether the need is the reason, it is. Other things they typed still go through the steps: *somewhere warm, and I'm allergic to nuts* keeps *somewhere warm*.
- **No other line setup writes repeats a need, or anything on the list that the reply struck out or did not agree to:** not the reason for the mode, and not the month in the title. Where the reply takes away or adds what the mode rests on, set the mode again from what stands. *No place settled, nothing booked* is reason enough.
- **A passport is not saved here either.** Only the interview `skills/trip-new/questions.md` names takes one, and only from the person it belongs to: give no other line for it.
- **Words that only explain a statement stay with it,** unless they are about an earlier trip. *Budget's tight, say 500 each* is one firm fact.
- **Days are dates on the calendar,** such as *3 to 10 October* or *the first week of June*. A month, a season, *mid-June* and *a weekend* are not days, whoever says them and however firmly. They are step 5.
- **A kind of place is step 5 too, even where it is said as settled.** So is a named place, such as *two weeks in Japan*, unless the speaker says it is decided.

### The speaker's own answers, line by line

| What they said | The line |
|---|---|
| a place or a kind of place they would love, and how far to go, said as a wish: *within three hours* | `Would love` * |
| a place or a kind of place to stay away from, and a limit on how far to go, said with a *no* or a *not* | `Rather skip` * |
| a mood with no place in it: *I want to relax* | `Trip vibe` |
| when they can go, a month included | `Can travel` |
| whole days they cannot go, or are on the trip and not free: *I'll be working on the Friday*. Hours of a day, like *I have calls until 11 each morning*, are a firm fact: step 4, and not step 3 | `Blackout` |
| how long | `Trip length` |
| travel they have arranged for themselves alone | `Arrive / leave` |
| what they would like to spend | `Comfort range` * |
| where they set out from; what a long journey should be like | `Leaving from` *; `Journey comfort` * |
| what kind of place they like to sleep in, and what it must have: *a pool* | `Lodging style` * |
| what they like in general; what they like to eat; what they would rather not do | `Interests` *; `Cuisine appetite` *; `Dislikes` * |
| one thing to see or do on this trip | the first `Desire` still in brackets, its other lines left as they are. The form has three: a fourth goes to the log |
| what the trip marks: *it's my 40th* | `Special occasion?` |

A line with a * is not on the blank trip form. Add it under the heading it has on `templates/person-intake.template.md`. The trip form has every such heading but `## Budget appetite`: add that one directly above `# END OF PROFILE`. Two things on one line are parted by a semicolon, in the order they were said.

### What may be cut

Keep the words that carry the answer and cut the rest, such as *please* or *I'd love*.

- **Never cut a word that changes the meaning:** a *not*, an *if*, an *or*, a *maybe*, a limit. *Japan if it weren't so far* is kept whole. So is any sentence that cannot be cut without changing what it means. The points below name the only exceptions.
- **One *not* does go: the one `Rather skip` already says.** *Anywhere but Portugal* becomes `Rather skip: Portugal`. *Nowhere crowded* becomes `Rather skip: crowded`. *No more than three hours' drive* becomes `Rather skip: more than three hours' drive`, and *no long-haul flights* `Rather skip: long-haul flights`. The rest of the sentence stays a wish: *by the sea, no more than three hours' drive* gives one line on each. **Never turn a wish into a skip by adding a word:** *somewhere close* stays on `Would love`, whole.
- **A booking that tells of a need is noted without the words about the need:** *we booked an accessible apartment* becomes *we booked an apartment*.
- **Money always comes out of a wish for a place,** and goes on `Comfort range`. *A cheap beach place* becomes `Would love: a beach place` and `Comfort range: cheap`. The ranked list shows no money, and nothing tells the ranking what to do with a wish that holds some.
- **Where the money is the wish's own *if*, write it twice.** *If flights are cheap, Iceland* becomes `Would love: Iceland`, without the condition, and `Comfort range: If flights are cheap, Iceland`, whole. What somebody likes to spend stays off every page, and no page shows `Comfort range`. Show both on the list, each under its own number, so that the speaker can strike either.
- **What describes a place stays with it,** a mood included. *Somewhere relaxing with good food* goes on `Would love`, whole.

## The message

Send it before the first write, with *Who's going?* in it. It has six parts, in this order: the speaker's own answers, what is for the whole trip, what is kept only if they ask, what will not be saved, who is going, and how to say yes. Leave out a part that has nothing in it.

> Here is what you've told me so far, in your words. Nothing is saved yet.
>
> **Your own answers for this trip**
> 1. "somewhere warm": a place you'd love
> 2. "a week": how long feels right
> 3. "not too expensive": what you'd like to spend
>
> The group's page may show 1 and 2 beside your name. It never shows 3.
>
> **For the whole trip**
> 4. "one working remotely and one off": I'll note it, and give you one line to send that puts it in the plan
>
> **Only if you ask for it**
> 5. "somewhere flat": I can keep this as a place you'd love, without the reason. The group's page may show it beside your name. A plain yes leaves it out. To add it: "yes, and 5".
>
> **I won't save** "I can't do stairs" or "one of us uses a wheelchair". They are about what somebody needs, and setup keeps nothing like that. Once the trip is made I'll tell you where they can go.
>
> You said four of us. Who's going? First names are fine. Say which name is yours, like "I'm Ash, with Sam", or say that you aren't going.
>
> Say yes and I'll save the list, 1 to 4, when I make the trip. To change one: "yes, and 2: ten days". To drop one: "yes, not 3".

- **Show the exact words that will be saved,** and say where each goes in everyday words. Under each heading, keep the order they were said in.
- **Say what the group's page may show:** every answer of the speaker's own but money, and a thing to do or an occasion only where their form marks it for the group.
- **Where the numbered list shows anything for `Rather skip`, say there that it can take a place off the ranked list for everybody.**
- **Say what will not be saved.** Where a wish of the speaker's goes with their own need, offer it under **Only if you ask for it**, with its own number. Only a reply that names it, by number or in its words, adds it. Where the need is somebody else's, offer nothing.
- **Names or a number said already are shown, and not asked for again:** *"You said Ash, Sam and Priya, so those three are going. Tell me if that is wrong, and which name is yours."*
- **Where somebody is saved,** *Who's going?* keeps the words `skills/trip-new/saved-people.md` gives it.
- **Where nothing was said,** there is no list and nothing to say yes to. The question stands as it does without this file. Where the only thing to save is one offered apart, leave out the last part, and do not put the message again for want of a yes.

### What the reply settles

- **A yes saves the list as it was shown,** but for what is offered under **Only if you ask for it**. A reply can change or drop one item with its yes. The rest stands. **A reply that names the ones to save is the yes for them,** and leaves out the rest.
- **Something new in the same reply** goes through the steps above, and setup's last message says where it went.
- **Names and no yes:** the names stand. Put the same message again, once, and ask for the yes. It is no new question. Where that brings no yes, make the trip, save nothing that was on the list, and say so.
- **A no to the list is an answer:** save nothing on it, and do not ask again.
- **A yes and no names:** the list is settled. Put *Who's going?* again, once, in the same way.
- **The order of the names settles nothing.** Only words that say it do, such as *I'm Ash, with Sam*. Where none do, make the trip, and then ask *"Which name is yours?"* before the speaker's answers are written. With no answer, write none.
- **One message asks for one yes, and says what it is for.** A yes to the list connects nobody. A yes to a connection saves nothing that was dropped from the list.
- **Where the last row of the first table in `skills/trip-new/questions.md` applies,** settle that in its own message first. Then, where the list has no yes yet, put the list again.

**Where nobody can answer, setup stops at this message and makes no trip.** It says that nothing was saved, and that `/trip-new <name>` starts again in a chat where somebody can answer. The same holds where the list was shown and nobody can answer any more: nothing is saved, no trip is made, and that command is the last line.

## What is written

**The trip's log.** The first entry ends with the lines below. Each is one line, opens with exactly these words, and is there only where it holds something. Each thing said stands in quotation marks, parted by semicolons. Quotation marks and semicolons inside what was said are left out, here and in the line to send.

| Opening words | What the line holds |
|---|---|
| `**Said before the trip was made:**` | every firm fact, and nothing else. `/trip` finds this line by its opening words before a first plan, and shows it with the `/trip-record fact` line that saves it |
| `**What the person typing would like:**` | the speaker's own answers, only where their file is not written in the same go |
| `**Said, and not in any answer yet:**` | what step 6 caught |

The log keeps what was said. The speaker's file is what is read.

**The speaker's file.** Setup writes one where the reply said yes to at least one answer of the speaker's own, and the speaker is going under a name setup knows, **and that name gives a file name**. Otherwise it writes none, and what they said yes to goes on the second of the log's lines.

- Read `templates/traveler-intake.template.md` and `Write` it, whole and once, at the path in the speaker's `Traveler file` cell, where no file is there yet. Three things change: `<trip-slug>` in the frontmatter becomes the trip's slug, `[Name]` in the title line becomes their name on the roster, and the lines above take their words. Where they said yes to the connection, a fourth: `person: psn-<token>` is the last line of the frontmatter. Everything else stays as the form ships.
- **Never put the speaker's words in a shell command.**
- **Write it with the trip's files,** where nobody saved matches the speaker and their name is clear. Otherwise write it after the answer that settles it.

**A speaker who matches somebody saved** gets the offer in `skills/trip-new/saved-people.md` § *The offer* first, because setup cannot add a link to a file that is there. *"Which name is yours?"* can go in the same message.

| Their reply to the offer | What setup writes |
|---|---|
| a yes for them | the file, with their answers and the `person:` line |
| a no for them, or a reply that answers neither way | the file, with their answers and no link. They are not asked again. Name `/trip-record link <name> <person-id>`, filled in, which can add it |
| no reply | nothing. Their words are in the log |

What they add in that reply about a place they would still skip, or still love, goes on the same line, in their words.

**Once the speaker's file is written, setup saves nothing more of what is said.** Where there will be none, that holds once the trip's files are written. Name `/trip-record profile <name>` for an answer of theirs, `/trip-record fact` for a firm fact, and `/trip-record destination` for a place they now say is decided.

## What setup says at the end

In this order, and only what applies. Every command carries `--trip <slug>`, but for the interview, which belongs to no trip, and **none holds a value nobody gave** (`skills/trip-new/questions.md`).

1. **What was saved and where, and what was not,** in the speaker's words.
2. **The firm facts.** Name what the line really holds: *"Send this to put your dates and budget in the plan: `/trip-record fact --trip <slug> "12 to 16 June 2027; about 3,000 for all of us"`. It may ask you one thing, or name a second command. If it has no place for something, send that again with *note for all agents:* in front of it. Until you send it, they are only in the trip's log."* Where the line holds an amount, add: *"The budget guides what the plan picks. Nothing checks that the plan stays under it."*
3. **Each thing not kept, or kept in the log alone, with what takes it:**

| What was said | What setup says |
|---|---|
| a need, whoever's it is | *"I haven't kept "I'm allergic to nuts", so nothing will plan around it yet."* Then the line that takes it, from `skills/trip-new/questions.md` § *What takes a need, and a limit on spending* |
| a limit on what one person can spend | the same, with the line that section has for a limit |
| a wish or a dislike of somebody else's | *"I haven't kept "Lena would love hiking", because that is Lena's to say. Lena can put it in their own answers. Or send `/trip-record travelers` with it: the plan then knows, and the ranked list still waits for Lena."* For somebody not named, offer a rule about places instead, which names nobody |
| something a form asks that setup does not fill | *"I noted "my own room" in the trip's log only. Send `/trip-record profile <name>` with it."* |

4. **The forms,** as `skills/trip-new/SKILL.md` § *Traveler intake — always render this* gives them. Leave them out where the message with the offer to connect somebody gave them already.
5. **What can wait, and until when,** as `skills/trip-new/questions.md` § *What can wait, and until when* words it. Where item 2 gives a line to send already, add to that one: one line, and not two.
6. **The next move, as the last line of all:** `/trip ideas --trip <slug>` where the trip starts at `IDEATION`, and `/trip-record destination <place> --trip <slug>` where a place is settled, then `/trip plan --trip <slug>`. **Where something is booked and no place is settled, neither fits.** Say so, and give both ways: tell me the place, or send the last line, `/trip-record mode IDEATION --trip <slug>`, and then `/trip ideas --trip <slug>`. In `IDEATION`, show no command for what comes after the list: the list's own message names it. There, where the speaker's file names no place and no kind of place to go to, say before the last line: *"Nothing saved yet names a kind of place, so the first list will have nothing to rank."* Where somebody else was connected, add *"unless somebody you connected has saved wishes"*. Where the speaker's wishes are only in the log, say that the list cannot use them there, and name `/trip-record profile <name>` where they are going. Where what was saved names kinds of place only, say just above the last line: *"The list ranks the places people name, and adds none of its own."*
