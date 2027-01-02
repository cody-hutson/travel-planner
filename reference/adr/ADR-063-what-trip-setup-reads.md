# ADR-063: What trip setup reads from the people library — names, no answers

- **Status:** Accepted (2026-12-22). **Superseded in part (2027-01-02, Saturday)** — Decision 4, that the
  file setup writes is the blank form with its slug and link, and Decision 8, that one shell command
  makes it: for the person typing alone, by [ADR-075](ADR-075-what-was-said-before-a-trip-exists.md).
  Decision 6 counts what puts a question again without being a new one, and that record adds one more.
  The rest stands.
- **Deciders:** repo maintainer
- **Driving work:** #2788, under #2780, in the *Whether trip setup may offer the people already
  saved is decided, and the offer is built if it may* milestone. On 2026-12-22 the operator ruled
  that setup lists people only when asked and offers a saved person when the typed name matches, a
  first name included; that it suggests no answer from an earlier trip; and that where several
  people match, it offers them all by full name and asks which.

## Context

Before this record, `/trip-new` read neither `people/` nor `groups/`. Its own file said why: *"no
command lists the library for you, which is deliberate: those are the most sensitive bytes in the
repository and nothing here reads them."* So a returning traveller was treated as new, unless the
operator found an id by hand and typed `/trip-record link` or `/trip-record group-expand`.

That rule guarded a record's body: a passport's country and month, health needs, tastes. It also shut
out the title line, which *"carries their display name and nothing else"* (`people/README.md`).
`extract` and `group-list` read that line already.

A trip has its own name for each traveller. Its `## Group` roster is *"the authoritative display
name"* (`reference/data-model.md`), setup writes it once, and the group's page shows every name in
it.

## Decision drivers

- **Reuse what is saved, as easily as possible:** the operator's stated goal.
- **Read no answer.** What a command reads stands in the session's transcript, where an erasure
  cannot reach it.
- **The command surface is the operator's** (`ADR-026` § 2), but somebody else may be at it.
- **One name is not one person** (`ADR-012` § 1), and a wrong pick puts another person's health and
  passport answers on the trip.
- **One shape for a traveller file** (`ADR-016` § 4).
- **The fewest tools that do the work** (`ADR-007` § 2).

## Options considered

**What setup may read**

1. **Nothing, as today.** Rejected: the typed steps and the id stay.
2. **Nothing until a name is typed, which is then looked up.** Rejected: to compare one name is to
   open every title line.
3. **A text search that returns only the match.** Rejected: setup has no search tool.
4. **Whole records.** Rejected: no offer needs an answer.
5. **The entry names and the title lines of both stores.** Chosen.

**When names are shown**

6. **A list at the start of every setup.** Rejected: whoever starts a trip would see who is saved.
7. **Never a list.** Rejected: nobody can choose from what they cannot see.
8. **An offer on the whole saved name alone.** Rejected: people answer with first names.
9. **An offer on a close name.** Rejected: it guesses at people.
10. **A list when asked, and an offer on the whole name or either one's first whole words.** Chosen.

**What tells apart several people who match**

11. **The record's id alone.** Rejected: nobody can choose from it.
12. **A private answer, their trips, their groups or the file's date.** Rejected: the first three
    tell more than a name does, and a date does not say who is who.
13. **Connecting none of them.** Rejected: saved people would go unoffered.
14. **Every full saved name, and a question.** Chosen.

**How a chosen person is connected**

15. **Setup names the typed commands and stops.** Rejected: that is today.
16. **Setup writes the traveller file with its link.** Chosen.

**Which name the trip carries**

17. **The saved name, always.** Rejected: it puts a surname on the group's page unasked.
18. **A first name worked out from the saved one.** Rejected: a guess, for *Mary Ann Smith* or a
    name written family name first.
19. **The name the person gave.** Chosen.

**What setup may suggest from an earlier trip**

20. **`Been here before?`, offered by setup itself.** Rejected: it rests on a destination the
    operator matched (`ADR-017` § 3), and setup records none.
21. **Any earlier answer, for a yes.** Rejected: `ADR-017` § 4, `ADR-027` § 4 and the interview's
    rule that no confirmation proposes a value (#1205) stand.
22. **Nothing.** Chosen.

## Decision

**1. What setup reads.** When it creates a trip, `/trip-new` may read these, under the store root
`reference/data-model.md` yields, and nothing else in either store:

| Path | How far |
|---|---|
| `people/` and `groups/` | the entry names |
| `people/psn-<token>.md` | from the first line to the title line |
| `groups/grp-<token>.md` | the same; for a group the person names or picks, its `## Members` ids as well |

The title line is the first line with text after the frontmatter, or the first in a record that has
none. Setup stops there. Inside the frontmatter it also stops at the first line that is neither
`key: value` nor the closing fence. A record it stops in that way, or whose first line of text is no
title, is one it could not read: it is left out and named by its id. A title still in brackets is no
name, and is not listed. A person record that carries `merged-into:` is read to the end of its
frontmatter and not listed. A group's member that points at one is followed one step.

A title line is read only once the person has given a name or asked to see who is saved. A run that
resumes a trip reads neither store.

**2. What setup shows.** The names of people and groups, and nothing else from a record.

- **A question that helps.** Where a record is saved, *Who's going?* also says so, that the person
  typing may be one of them, and how to see the list. It asks for their own name, because *me*
  matches nobody.
- **A list only when it is asked for.**
- **An offer when a typed name matches a saved one.** It matches when the two have one key under
  `reference/data-architecture.md` § 3.2, or when its words, split at spaces and each normalized
  that way, are the saved name's first whole words: *Sam* matches *Sam Ortiz*. The other way counts
  too, so *Sam Ortiz* matches a saved *Sam*, but only where no person or group is saved under the
  whole typed name. *Sammy*, *Sm*, *Ortiz* and an empty key match nothing. No nickname, similarity
  or distance counts. A group matches on its whole name alone. A match is always shown by its full
  saved name.
- **One line on no match,** once, after the trip's files are written, for every unmatched name
  alike. It says how to see the list, and never that a close name is saved. The person may then say
  who a name on the trip is, and setup offers to connect them.
- **Nobody saved, no match and a store that could not be read are three answers.** With nobody
  saved, setup reads as it does today.

**3. More than one match.** Setup offers every one by full saved name and asks which. *None of
these* is an answer, and setup never picks. One record is one traveller at most. Two typed names
stay two travellers, and where both match one record, setup asks which of them it is.

Two people may be saved under one name, say *Noor*, and on purpose (`ADR-012` § 1). Both are
offered:

- **Setup shows** that two saved people are called *Noor*, says that it cannot tell them apart by
  name, and numbers them in file-name order, each with its file's full path.
- **The person** opens the files outside the session. Setup opens neither, even when asked: both
  hold answers. They say *the second Noor*, give the path, or add a last name to one title line and
  say so. A rename breaks no link, because trips and groups point at the id.
- **Setup goes on in the same conversation.** It connects the one chosen from the list as shown, or
  reads both title lines again and offers each by the name it now has, its number unchanged. The
  rest of the list does not wait.

Setup writes no person record, and none has to change to be offered.

**4. One approval.** Setup lists everyone it would connect, the trip's name beside the full saved
one, and takes one yes for all of them. Where the saved name is the shorter, it asks if that is the
same person, and *somebody else* is an answer. It also asks which match is meant, where there are
several. Anyone can be left out by name, and declining connects nobody. It says once, in the same
words for everyone, that the trip will read their passport details, needs and tastes from their
record, where they have given them.

For each person it then writes one file: the blank trip form, with the trip's slug in place of
`<trip-slug>` and the `person:` line as the last line of its frontmatter. That is the file
`/trip-record profile` and then `link` leave. Setup only ever writes a file that does not exist. It
then says who was connected and who was not, and names `/trip-record travelers` and, where somebody
was connected, `/trip-record unlink`. No file of the trip names the group.

*(Superseded in part by [ADR-075](ADR-075-what-was-said-before-a-trip-exists.md) Decision 4.)*

**5. The trip carries the name the person gave.** What was typed goes on the roster, and so into the
traveller file's name and the group's page, and connecting changes none of them. A saved surname
nobody typed stays in what setup says: no publish check would keep it off the page.

Where nobody typed a name, for a group's member or someone picked from the list, the whole saved
name goes on the trip, as an expansion writes it today. The list, and the message that names a
group's members, say that the page will show it and ask for any shorter one. Where a shorter one
would give two travellers one name, the whole name stays. Two travellers on one trip cannot carry
one name, so setup shows the full saved names that match, with each file's path where they read
alike, and asks what the trip should call each. A name with no a-z letter or digit is not connected,
and setup says that it needs a filename.

**6. What is settled before the first write.** Setup writes the roster and the total once, so
whatever changes them is settled first, in one message: who in a group is not coming and any shorter
names, with its members named and any it could not follow; whether someone typed is one of those
members; who is in a group that is named and not saved; which group a name means, or whether it
means a person or a group; and two travellers with one name. The approval changes neither, so it
comes after the trip's files, and no answer to that message counts as one.

**So setup asks at most two questions before it writes anything, as today, and three where that
message is needed.** Asking for the list puts *Who's going?* again, and a reply that does not answer
that message, like a bare *no*, puts it again once. Neither is a new question. Anyone a reply makes
clear goes on the roster, and a reply that answers or changes one thing leaves the rest as the
message put it. What is still open is treated as an unanswered *Who's going?* is: setup invents no
name and no count, and says what is unrecorded. A run nobody can answer stops at the first
question it meets (`ADR-051`), so it connects nobody, and makes no trip where that message is needed.

*(One more repeat is added by [ADR-075](ADR-075-what-was-said-before-a-trip-exists.md) Decision 2.)*

**7. Nothing is suggested from an earlier trip.** Setup opens no other trip's files and proposes no
value. A person's lasting answers already carry over through their own record. When it has connected
someone, setup names `/trip-record on-file` and `/trip-record history`, the commands that draw on
earlier trips today.

**8. No new grant, and two folders setup did not read before.** `/trip-new` already holds
`Bash(ls:*)`, `Read` and `Write`, with no limit to a path. A grant ends at the next message, so what
follows an answer runs on the session's own permissions and may prompt. The traveller files are made
that way: after each yes, one shell command that no grant covers copies the blank form for everyone
that yes approved. It never overwrites a file. Where it is refused, nobody that yes approved is
connected, and setup says so.

*(Superseded in part by [ADR-075](ADR-075-what-was-said-before-a-trip-exists.md) Decision 4.)*

**How this stands to other records.** It supersedes and narrows none. The finished traveller file is
the one `ADR-016` § 4 and `ADR-012` § 3 decide, and `ADR-017` § 8 rests on that.

## Consequences

**What it gives.** A returning traveller, or a whole group, joins a new trip on one approval.
`/trip-record unlink` takes any link out again.

**What it costs, and is accepted.**

- **Reading is more than showing.** To offer one name, setup reads every saved name into that
  session's transcript.
- **An offer tells.** Whoever types *Sam* learns that a Sam is saved, and their surname. Naming a
  group shows who is in it.
- **A damaged record can give up an answer.** With no title, the line setup reads to learn that may
  be one. So may lines read with a header cut short by hand. None is shown.
- **Nothing proves that a session stops at the title line.**
- **The reads grow with the library,** by about four short ones for each record.
- **Setup offers once.** Someone left out, or added later, is brought in by the typed commands, id
  included. `group-expand` looks for members by saved name, so it would offer to add *Sam Ortiz*
  beside a linked *Sam*, or the reverse. If a write fails part way, setup says who was connected,
  and undoes nothing.
- **Room.** The command file is near its size limit.

**What it makes false elsewhere, once setup does this.**

- `skills/trip-new/SKILL.md`: what § *Create* reads; that no file is made in `travelers/`; the
  question's words and its limit of two; that nothing reads the library; and that a named
  traveller's file does not exist yet.
- `skills/trip-record/SKILL.md`: that `travelers/` stays empty until a profile is filled, and that
  the file's create path has one home. `ADR-016` § 4 says so too, and is amended then.

## References

- #2788 — what trip setup may read and show; #2780 — its epic; #1205 — the interview epic.
- [ADR-007](ADR-007-command-entry-point.md) § 2; [ADR-012](ADR-012-people-library.md) §§ 1 and 3;
  [ADR-016](ADR-016-reusable-groups.md) § 4; [ADR-017](ADR-017-derived-trip-history.md) §§ 3, 4 and
  8; [ADR-026](ADR-026-channel-architecture.md) § 2;
  [ADR-027](ADR-027-post-trip-preference-memory.md) § 4;
  [ADR-051](ADR-051-a-verb-runs-until-it-asks.md).
- `reference/data-architecture.md` § 3.2; `reference/data-model.md` § *The display name has one
  authority — the `## Group` roster*.
