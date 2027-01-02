# Saved people — how `/trip-new` offers the people and groups already saved

**This file is `/trip-new`'s procedure for saved people, authored here and nowhere else in this command.** `skills/trip-new/SKILL.md` § *Create* opens it where its `people/` listing names a record, and binds setup to follow what is written here. **This file declares no read**: every file a step below opens is named on that section's `**Reads:**` line. Everything here belongs to a trip being created. A resumed trip opens neither store.

Three rules hold throughout.

- **Setup shows the names of people and groups, and nothing else a record holds.** A record it could not read, and a group member it could not follow, are named by id.
- **Setup offers and the person picks.** It never chooses between two people, and never connects anybody without a yes.
- **Who is who is settled by record id**, never by comparing two shown names. One record is one traveller at most.

## Reading a name out of a record

A record holds health and passport answers below its title line, so it is **never opened whole**. Give every `Read` its `offset` and `limit`, and stop where this table says. Records can be read side by side.

| Read | Go on | Stop |
|---|---|---|
| line 1, alone | it is the opening `---`: read line 2, alone | it is the title. If it is blank, go on one line at a time to the first line with text, and stop there |
| line 2, alone | it is the record's `artifact:` line: read lines 3 to 10 together. It is another `key: value` line: go on one line at a time | it is neither `key: value` nor the closing `---` |
| past line 10, the frontmatter still open | one line at a time, to the closing `---` | at the first line that is neither `key: value` nor the closing `---` |
| after the closing `---` | one line at a time, where the title was not among the lines already read | at the first line with text: that is the title line |

- **A header line is `key: value`:** a lower-case key at the left edge, then a colon. A blank line is none, and neither is one that starts with `-`, `#`, `>` or a space. **Where one of lines 3 to 10 is neither a header line nor the closing `---`, and the header is still open, the record stopped there.** Read no more of it, and take no name from the lines already read, whatever they show.
- **The title line is `# ` and a name, and the name is all that is taken from it.** A name still in brackets is no name yet, and that record is not listed.
- **A record with a `merged-into:` line is not listed**, and its title line is not read.
- **A record that will not open, that stopped inside its frontmatter, that ends before any line with text, or whose first line with text is no title, could not be read.** Leave it out, name it by its id, and repeat nothing that was read from it.
- **For a group the person names or picks, read on** from its title line to the end of the bullets under `## Members`. Each bullet is one id. Read that person's title line as above. Where their record carries `merged-into:`, follow it one step, to the record it names. A member whose record is gone, could not be read or leads to a second `merged-into:` could not be followed.

**A title line is read only once the person has given a name or asked to see who is saved.** Names given with the command count. Until then setup knows from the listing that somebody is saved, and nothing more.

**Where `groups/` holds no record or does not exist, say nothing of groups.** Where its listing failed any other way, say beside the question that the saved groups could not be looked at.

## The question

Where somebody is saved, *Who's going?* is put in these words, in place of the ones in `skills/trip-new/SKILL.md` § *Travelers — count and names*:

> *"Who's going? First names are fine, and use your own name for yourself. People are saved from
> earlier trips, and you may be one of them: say 'list' to see who. If you don't know everyone yet,
> tell me how many there are in total."*

**When they ask for the list,** show every saved person and every saved group by name, numbered, and nothing beside a name. Keep any names given in the same reply. Name by id any record that could not be read. Say that somebody picked from the list goes on the trip, and on its page, under the name shown, and that they can give a shorter one. They may pick by name or by number: a number alone is a pick, never a count of the party. Then put the question again without its last sentence: it is the same question and not a second one. Where no name can be listed, say so in place of the list.

**Once the trip's files are written, the roster stands:** ask instead who on the trip is saved, and under which name. Where a pick could be more than one traveller, ask which they are. For a group, name `/trip-record group-expand <group-id>`, which adds its members. For a person not on the trip, name `/trip-record group <name>`.

## What a name matches

Take the key of each name by `reference/data-architecture.md` § 3.2. A typed name matches a saved **person** when either holds:

- the two keys are equal; or
- the typed name's words, split at spaces and each reduced to its key, are the saved name's first words. A word whose key is empty is skipped. **The saved name's words may be the typed name's first words instead**, but only where no person and no group is saved under the whole typed name.

A typed name matches a **group** only when the two keys are equal, as typed or with a leading *the* dropped from what was typed. An empty key matches nothing. **Nothing else is a match**: no nickname, no misspelling, no last name alone, no part of a word and no likeness.

| Typed | Saved | Match |
|---|---|---|
| Sam | Sam Ortiz | yes |
| sam-ortiz | Sam Ortiz | yes |
| Mary Ann | Mary Ann Smith | yes |
| Sam Ortiz | Sam | yes |
| the Beach Crew | Beach Crew (group) | yes |
| The Smiths | The Smiths (group) | yes |
| Beach | Beach Crew (group) | no |
| Sammy | Sam Ortiz | no |
| Sm | Sam Ortiz | no |
| Ortiz | Sam Ortiz | no |
| me | Sam Ortiz | no |
| Maryann | Mary Ann Smith | no |
| Sam Ortiz | Sam J. Ortiz | no |

**A match is always shown by its full saved name**, whatever was typed. Two typed names stay two travellers.

## What the trip calls each person

**The trip carries the name the person gave**, on its roster, in the traveller's filename and on its page. Connecting somebody changes none of them. The whole saved name goes on the trip only where nobody typed one: for a group's member, and for somebody picked from the list.

A shorter name the person gives is used, unless it would leave two travellers with one key. Then the whole name stays, and setup says so. **Two travellers on one trip cannot carry one name.**

## What is settled before the first write

The roster and the total are written once, so whatever changes them is settled first, **in one message**, and only where one of these holds:

| What was said | What the message asks |
|---|---|
| a saved group | whether everyone in it is coming, and any shorter name to use. It names the members, says that the trip's page will show those names, and names by id any member it could not follow |
| a saved group, and a name that matches one of its members | whether they are the same person. If so they are one traveller, under the name that was typed |
| a name that matches a person and a group, or more than one group | which is meant, with each group's members named |
| two names with one key | what the trip should call each. It shows the full saved names that match, by § *Two people saved under one name* where those read alike |
| a name that reads as a group's and matches none | who is in it |

> *"Beach Crew is Sam Ortiz, Priya Nair and Theo Lund. One more member could not be found, so I've left
> them out: `psn-0000`. The trip's page will show these names, so tell me if you want a shorter one for
> anyone. Is everyone coming, and is the Sam you named Sam Ortiz?"*

**Word its yes-or-no questions so that one *yes* answers them all,** as here. A bare *no* does not say what is wrong, and a bare name answers no yes-or-no question: put the message again, once, and ask what is meant. It is no new question. A reply that answers or changes one thing leaves the rest as the message put it, and setup says so.

Whatever the reply makes clear goes on the roster. **What it says about who somebody is, or is not, stays settled,** and a name changed here keeps the matches it had as it was first typed. Neither is matched again under the new name. **No answer to this message is a yes to connect anybody.** The offer still comes once the trip's files are written, and takes its own yes. What is still open is treated as an unanswered *Who's going?* is: no name and no count is invented, `- **Total travelers:**` stays bracketed where the number is not known, and setup says what is unrecorded. Two travellers left with one name both count in the total, and neither gets a row. **Where nobody can answer, setup stops at this message and makes no trip.**

## The offer — one approval, after member 9

The approval changes nothing on the roster, so it comes once the trip's files are written, **and last in its message, after the intake hand-off.** It is one list and one question:

> *"I can connect these people to their saved records: Sam → Sam Ortiz, and Theo Lund. This trip will
> then read their passport details, needs and tastes from their record, where they have given them.
> To connect them I copy the blank trip form once for each of them, and this session may ask you to
> allow it. Priya could be 1, Priya Nair, or 2, Priya Shah: which one, or none of these? Say yes
> to connect everyone, or name anyone to leave out."*

- **List everyone on the roster who matched, was picked, came from a group or was settled before the first write**, the trip's name beside the full saved name where the two differ.
- **What the trip will read, and how the copy is made, are said once, in those words, for everyone.** They stand in the first message that asks about a connection, so where the question in § *Two people saved under one name* is the whole offer, they go there. Never say who has given which, and never show a value.
- **The person typing, where `skills/trip-new/what-was-said.md` has answers of theirs to write:** add, *"Ash, you may be saved already, as Ash Lee. If so, what you said here stands in, on this trip, for your saved answer to the same question. That includes places you'd rather skip: if one of those still holds, say it now. Until you answer, what you said is in the trip's log, and the first list can't use it."* Where nobody has said which name is theirs, ask that here, and open with *"If one of these is you,"*.
- **Several matches:** name every one in full, numbered from 1, ask which, and offer *none of these*. Read a number against these alone. Where two names have choices, or the list was shown since, ask what it means.
- **The saved name is the shorter:** *"Sam Ortiz: someone is saved as just Sam. Is that the same person? If not, say 'somebody else'."* A plain yes to the whole offer says that they are.
- **Two names on the trip match one record:** settle that before any other choice is put, the trip's names first: *"Is Priya, or Priya Nair, the saved Priya Nair?"* The answer is a name on the trip. The other is not connected to that record.
- **A name with no a-z letter or digit** is not connected. Say that it needs a filename.
- **Names that matched nobody:** one line for all of them, in these words whatever was typed: *"No saved person goes by Dana or Sammy. Say 'list' to see who is saved."* Never say that a close name is saved. Where the person then says who somebody on the trip is, offer to connect them the same way.

**A yes connects everyone settled.** Anybody named to be left out is left out, and a no connects nobody and leaves the trip as it stands. A reply that says whom to connect, like *just Sam* or *yes, Sam*, is the yes for them and leaves out the rest. A yes that also answers a choice, like *yes, Priya Nair* or *yes, 1*, settles that choice and connects everyone. Where a yes leaves a choice open, connect the rest and ask about it once more. **Where setup asked which one is meant, the answer, by name, by number or by path, is the yes for that one and for nobody else.** A bare name that answers no such question is somebody to leave out, as the offer says, and never the yes for them. Where the answer to a choice is *both*, say that one name on the trip is one person, and ask which. **Any other reply is no yes,** one about filling in a profile among them. Where somebody still has neither a yes nor a no, say so and ask once more. Where the person typing has answers to write, a no or an unclear reply of theirs goes by `skills/trip-new/what-was-said.md` § *What is written*, and they are not asked again.

Where nobody matched and nobody was picked, there is nothing to approve: say the one line, where a name matched nobody, and end. **Where nobody can answer, setup stops at this offer.** The trip stands, nobody is connected, and setup says what it would have asked, and then the next move, as `skills/trip-new/what-was-said.md` § *What setup says at the end* gives it.

**At the intake's fourth route, say that setup makes this offer itself**, and that the two typed steps are for anybody it does not connect.

## Two people saved under one name

People may be saved under one name on purpose. Whether the name was typed or picked from the list, offer both:

> *"Two saved people are both called Noor, and I can't tell them apart by name. 1: `<full path>`.
> 2: `<full path>`. Open them outside this chat to see which is which. I won't open them, because they
> hold private answers. Then say 'the second Noor', give me the path, or say 'none of these'. Or add a
> last name to the title line of one and tell me."*

- **Number them in filename order**, and give each file's full path, from the root of the disk.
- **Setup opens neither past its title line, even when asked to.** The person opens them, outside the session.
- **The rest of the offer does not wait** for this answer.
- **An answer by number, by path, or by a name only one of them now has** connects the one chosen from the list as it was shown here. A number is never read against the longer list of everyone saved, and where that list was shown since, ask what it means. Say which file was used.
- **After a title is changed,** read both title lines again, and nothing else. Offer each by the name it now has, its number unchanged. Where both still read alike, put the question again. The rename breaks no link, because trips and groups name the id.

## What is written

**Where the person typing has answers to write, their file is made as `skills/trip-new/what-was-said.md` says and not by the command below.** For each other approved person, one file at the path in their roster row's `Traveler file` cell. It is `templates/traveler-intake.template.md` as it ships, with two changes:

- `<trip-slug>` in the frontmatter becomes the trip's slug; and
- `person: psn-<token>` is added as the last line of the frontmatter, directly above the closing `---`. The id is that of the record whose title line was used: for a member followed through `merged-into:`, the record it led to.

**One shell command makes the files, and each yes gets its own,** naming only the people that yes approved. Run it as it stands:

```bash
set -o noclobber; LC_ALL=C
{ read -r form; read -r to; while read -r file id; do
  case $id in psn-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]) test -s "$form" && awk -v id="$id" '/^---$/ && (n += NR == 1 || n) == 2 && ($0 = "person: " id "\n" $0) || n == 1 && sub(/^trip: .*/, "trip: <slug>") || 1' "$form" > "$to/$file" && grep -q "^person: $id\$" "$to/$file" && echo "made $file";; esac
done; } <<'EOF'
<engine-root>/templates/traveler-intake.template.md
<data-root>/trips/<slug>/travelers
sam.md psn-0a11
theo-lund.md psn-0e55
EOF
```

- **Fill in** `<engine-root>`, the engine root named at the top of `skills/trip-new/SKILL.md`; `<data-root>`; `<slug>`, both times; and a line for each person: the filename from their row, then the record's id. **Write each path from the root of the disk, its `..` kept, and escape nothing.** Change nothing else, and put in no name as it was typed.
- **`set -o noclobber` stays first.** It keeps a file already there from being overwritten.
- **Somebody is connected once `made` and their filename come back, and not before.** The person typing, whose file that command does not make, is connected once their own file is written with its `person:` line. Where their file was there already, name `/trip-record link <name> <person-id>`. Where the command is refused or will not run, or that line does not come back for somebody, say who is not connected, and name the steps that connect them: `/trip-record profile <name>`, then `/trip-record link <name> <person-id>`. **Try no other way.** Unless the shell says the file was already there, a failed copy may have left one: give its path, and say that a file there must be moved away first.

Each file is the one those two steps leave, so everything that reads a linked traveller reads this one. **No file of the trip names the group**, and setup writes nothing in either store.

## What setup says at the end

Say these first, each command with `--trip <slug>` but for the interview. Then say what `skills/trip-new/what-was-said.md` gives under the same heading: its last line is the next move.

- Who was connected, and who was not, by the trip's names. **Undo nothing that was made.**
- `/trip-record travelers`, to see where everybody stands.
- Where somebody was connected, `/trip-record unlink <name>`, which undoes it, and `/trip-record on-file` and `/trip-record history`, the commands that draw on earlier trips. **Setup itself opens no earlier trip and suggests nothing from one.**
