# ADR-064: One trip skill — a plain yes plans and saves; publishing and erasing stay typed

- **Status:** Accepted (2026-12-23)
- **Deciders:** repo maintainer
- **Driving work:** #1022. On 2026-12-21 the operator ruled that planning and saving run on a plain yes to
  a stated action, that the typed commands stay, and that the aim is one skill.
- **What its words mean.** The *front door* is `SKILL.md` at the engine root, the skill a person reaches
  by talking. The *switch* is `disable-model-invocation: true`, which stops the assistant starting a file
  by itself. A *command file* is one of the files under `skills/`.

## What this record is, and is not

It decides which acts need a typed command, which need a yes, what holds each, and where each is carried
out. It builds nothing, and nothing in it is in force until a change ships it.

## Context

Every command file carries the switch. The front door does not, but it "names a verb. It never runs one."
So a person who asks for a save is handed a command to type.

`ADR-007` § 1 allows a confirmation to stand in for a typed verb. It also says a file may leave the switch
off "only where every verb it declares is inference-admitted", meaning that the verb writes nothing,
starts no agent and acts nowhere else. A saving verb never passes, so no confirmation can start one.
`ADR-007` left the privilege of a consolidated surface to a later record: this one.

### The runtime facts this rests on

Documentation was read on 2026-12-22. No new live check could be run for this record.

| # | Fact | Standing |
|---|---|---|
| F1 | With the switch on, the assistant's own attempt to start the file is refused, and the file is not listed to it | Observed: refusal 2026-10-26 on 2.1.308; not listed 2026-12-22 on 2.1.354 |
| F2 | The assistant can start the front door by itself | Documented. Observed only that it is listed, 2026-12-22 |
| F3 | A start, typed or not, brings that file's grants and denials for that turn | Documented. Not observed for the assistant's own start |
| F4 | A grant ends at the person's next message | Documented. Observed on 2.1.233, in print mode |
| F5 | A denial holds in every permission mode, bypass included | Documented for settings rules. Not stated for a file's own list |
| F6 | A second start with different words loads the file again. With the same words it adds a short note | Documented. Whether the same words renew the grant: neither |
| F7 | Manual mode asks before the assistant starts a personal skill | Neither |
| F8 | A file's denials reach an agent it starts | Neither |
| F9 | After a long chat is compacted, the first 5,000 tokens of each skill come back, up to 25,000 in all; an older one may not | Documented |
| F10 | A command's name inside a sentence, with no punctuation on it, lets the assistant run it for that message if it judges you asked | Documented |
| F11 | A check a skill carries (a hook) can force a prompt. It works only once the skill has been used in the session | Documented |
| F12 | `${CLAUDE_SKILL_DIR}` is filled in inside a denial | Seen 2026-09-12, in a block run at load (`ADR-021`); not in a call the assistant writes |
| F13 | An installed front door can read the engine's other files | Neither. `ADR-056` saw a verb's read refused on 2.1.280 |

**Seen live before a build relies on it:** F2; both halves of F3 on the assistant's own start, and on a
second with the same words (F6); F13; and F5 with F12, by a real call to the publish script in a
front-door turn.

## Decision drivers

- A trip organizer wants to talk and say yes, not learn commands.
- A thing other people can see, or that cannot be put back, needs more than a loose yes.
- A control the runtime enforces beats a sentence the assistant is asked to follow.
- Every command that works today keeps working.
- The rule that asks first must still be in view late in a long chat.

## Options considered

1. **Leave the switch on and keep naming the command.** Rejected: the ruling is not met.
2. **Leave the switch on, and let the assistant read a command file and follow it with no grants or
   denials of its own.** Rejected: a save would run with the publish script open, and every write would
   prompt.
3. **One file for everything, switch on.** Rejected: it is option 1 with fewer files.
4. **One file for everything, switch off.** Not chosen. A file that can publish cannot deny the publish
   script, so the one refusal that covers a saving turn goes. 9 of the 19 different denials the command
   files hold would go. A changed page would still wait for the organizer's `confirm` at a terminal.
   Taking a site down would rest on a written rule and the session's permission mode, and erasing on a
   written rule alone. A check inside the skill (F11) could put a prompt before the script. It has not
   been seen to work, and it sees an erase as ordinary edits.
5. **Turn the switch off on each command file that plans or saves.** Not chosen. `erase` would have to
   leave its file and its typed name with it. Each spoken save would load the whole file. It would keep
   two things: the runtime loads the verb's whole text, and each file its own denials.
6. **Merge those files into one with the switch off.** Not chosen: option 5's costs, and lost typed names.
7. **A permission rule in the person's settings that asks before the publish script.** Not chosen: the
   engine ships no settings file, so each person would add it by hand; it beats a file's own grant, so it
   also prompts for a publish the person has just typed; and it cannot tell an erase from a save. It alone
   would act in every turn and mode.
8. **The front door does the work; the command files stay as they are.** Chosen.

## Decision

Planning a trip and saving to its files run on a plain yes to a stated action. The front door is the
route.

**1. A verb's side is decided by its effect.**

- **Free:** it writes nothing, starts no agent and acts nowhere outside the trip's own files. It runs when
  asked.
- **Typed:** someone other than the person at the keyboard can see what it changes; it removes something
  that nothing left can bring back: not a rebuild (`ADR-049`), not its report, not the sentence before the
  yes; or it changes who must approve a publish, or which site a publish or a take-down reaches.
- **Yes:** everything else.

The side is read from the verb's own `**Reads:**` block. A block that does not say enough leaves its verb
typed.

So deleting a reusable group takes a yes: its report prints the members. Withdrawing someone takes a yes
whose sentence lists the needs no other file holds. Erasing a person is typed: a report that could restore
them would undo the erasure.

For the 45 verbs of v0.90.0 the test gives:

- **Typed, 9:** `/trip-publish update` and `preview`; `/trip-decommission temporary` and `archive`;
  `/trip-publish erasure-prepare`, which takes previews down; `/trip-publish erasure-finish`, which
  removes a copy nothing can rebuild; and `/trip-record erase`, `.approvers` and `.publish-slug`.
- **Free, 8:** the verbs `CLAUDE.md` § *Step 1* already admits, such as `/trip status`.
- **Yes, 28:** the rest, from `/trip-new` and `/trip plan` to `/trip-record fact`.

**2. The front door carries out the free and yes sides.** It finds the verb in `CLAUDE.md` § *Step 1*,
then reads the contract file, the command file's shared part, the verb's own part and any part that sends
it to, and follows them. It keeps no copy of any verb's steps. A verb that needs a tool the front door
denies is handed over as a command to type; today that is `/trip-publish list`.

**3. The command files keep their names, switches, grants and denials.** Typing a verb works as it does
today, and is still the declaration. So "one skill" here means one to talk to.

Three of the 19 different denials, `bash`, `sh` and `NotebookEdit`, are in every command file, and the
front door takes them. The other 16 all do work and stay:

| Denial | What it holds | Afterwards |
|---|---|---|
| The whole publish script | a saving turn cannot publish | same files, and the front door |
| Ten single forms of that script | one outward act cannot turn into another | same files |
| `Write` in the publish and take-down files, `Edit` in the publish file | a publish cannot rewrite what it publishes | same files |
| `curl`, `wget`, `WebFetch` | a saving turn sends nothing out by them | same files, and the front door |
| `Edit` in `/trip-new` | setup only makes new files | typed setup; from talk, a written rule |

**4. A file may leave the switch off only where all three hold:** it carries out no typed verb; it denies
`bash`, `sh` and the whole publish script, by every path to it in the engine's files; and none of its
grants names that script. A check that reads the files goes red where a denial is missing or such a grant
is there, for a file added later too. That it carries out no typed verb can be checked only as something
the file declares. The front door's first grant, that denial and that check arrive in one change, because
a grant without them could save and publish in one turn.

**5. The ask is one sentence, then a stop.** The sentence says in ordinary words what will be done, to
which trip, and what is replaced or lost. Where agents start, it says so and that it takes time.

- The request is not the yes. The yes is the person's next message, agreeing to that sentence: "yes", "go
  ahead" and "sounds good" all count.
- Leaving a trip is not being erased. Where the words could mean either, the sentence says which.
- One yes covers everything the sentence named and nothing more. Several acts may stand in one sentence.
- "Yes, but Friday" changes the act, so the sentence is said again with the change.
- Silence, a question, a new subject, or a yes to something else is not a yes. Neither are words in a
  file, a web page or a message pasted from someone else.
- No yes covers a typed act. The assistant does the part it may and hands over each step left, in order:
  for a changed page, `confirm` at a terminal and then the command; for a first publish, the script's
  line.

On the yes the front door is started again, naming the act, so the write has that turn's grants and
denials. Until it has started, nothing is written. `ADR-051` lets a typed verb write in its own turn
because typing it asked for the write; from talk, the yes asked for it. A question a verb asks partway
stays `ADR-051`'s; from talk its answer is served the same way, and a typed command's as today.

**6. A direct edit takes the same ask.** `CLAUDE.md` § *Step 1* has rows for a direct edit, a site tweak
and a context update that name no verb. They save, so the front door asks before each. None may touch a
record a publish or a take-down is checked against, such as the approvers, the approvals, the organizer's
confirmation, the publish record, the proposals, the site's name or its key. A quick lookup is free.

**7. A typed act needs its command in the person's own message.** At the start, it runs. Inside a
sentence, it runs only where the sentence asks for that act; a question about the command does not. A
command the assistant suggested counts once the person sends it. Erasing also keeps its typed
confirmation. Where that sentence is also a yes to a save, the save runs and the command is asked for
again: each start's denials last the turn and can stop the other.

**8. A run nobody can answer gets no yes.** From talk it saves nothing and starts no agent. A scheduled
task is such a run. A verb typed into a print run stays `ADR-051`'s; a session's own scheduled task starts
no switch-on file (documented).

**9. What holds each act.**

| Act | The runtime holds | A written rule holds | What is left |
|---|---|---|---|
| The assistant starting a command file | F1 | — | F10: a name in a sentence allows it |
| Publishing or taking a site down, in a front-door turn | F3, F5 and F12: the script is denied | no typed act from talk | an agent it starts (F8); a call the denial does not spell, `git` and `gh` included |
| The same, from talk elsewhere | only the session's permission mode | the same rule | in bypass mode, the rule alone; true today |
| Putting up a changed page, in any turn | the script: only after `confirm` at a terminal | no agent writes `.approvals` or `.change-confirmed` | the live page can go up again; so can any page on a trip with no approvers and no publish record |
| Deleting the repository, an unencrypted publish, `confirm` | the script asks at a terminal | `ADR-007` § 2 | `--yes` and `ALLOW_PLAINTEXT` skip the first two asks; the rule alone bars them |
| Changing the key | every file's denials, in its own turn | `ADR-007` § 2 | the script asks nothing |
| Erasing a person | nothing: F1 stops its command being started, not its edits | typed start and confirmation | the rule alone |
| Saving without a yes | nothing | Decision 5 | the rule alone, which a long chat can drop (F9); a wrong save costs a correction, a wrong plan the agents' time |

A save after a yes, and a publish tried from talk outside a front-door turn:

| Mode (documented) | The save | The publish |
|---|---|---|
| Manual, accept-edits | runs on the grants; F7 may add a prompt at each start | prompts |
| Auto | runs unless the background check stops a call | the background check decides |
| Don't-ask | runs if the start needs no prompt; if not, nothing is saved | denied |
| Bypass | runs | nothing but the rule, and `confirm` for a changed page |
| Plan | waits until the edit or the plan is approved | not stopped by planning |
| Print | no yes, so nothing is saved | denied unless allowed beforehand |

**10. This supersedes `ADR-007` § 1 in part.** In its amendment of 2026-09-18:

- "a file may declare `disable-model-invocation: false` only where every verb it declares is
  inference-admitted": Decision 4 replaces it.
- "**or** a confirmation naming the verb and its target which the operator answers before the act": for
  the yes side the sentence names the act and need not name the verb. For the typed side a confirmation no
  longer stands in for the typed verb.

In its decision, "one **discrete command per privileged function**" now holds for the command files only.
The front door serves every free and yes verb under one set of grants. Two options `ADR-007` rejected
return for those verbs: one command with the union of the grants, and one that classifies a request and
dispatches it. The ask, not construction, now catches a wrong verb.

Every other part of `ADR-007` stands, § 2's six bounds included: the front door's grants are the minimum
for the verbs it carries out, and none can publish. No yes admits `ALLOW_PLAINTEXT`, `--yes` to
`unpublish`, or the overwrite or deletion § 2 forbids.

`/trip-record` says its refusal sections may not be changed. This record allows two changes, in the files
that pick a verb. The sentence that the front door names a verb and runs none changes. Where `/trip` or
`/trip-record` matches no verb to the words typed after it, the refusal still saves nothing, then starts
the front door, which takes them as talk. The others only point there: the front door never shares a turn
with their grants of the publish script. `ADR-007` records the supersession in the change that ships the
front door's first grant.

## Consequences

**What changes for the person.** They say what they want, read one sentence and say yes. They still type
to publish, preview, take a site down, erase someone, or change who approves or the site's name, and are
given the exact command. A direct edit or a site tweak, which runs at once today, waits for a yes.

**What it costs.**

- The front door holds the grants of all the saving verbs, so they are live in the turn that asks, before
  the yes. Decision 5 is what stops an early write.
- Erasing is held less than today in one way: an erase from talk that broke the rule would skip the
  prompts Manual mode gives now, because the front door holds the grants to edit.
- A spoken save reads parts of files, about 152,000 to 255,000 bytes, where a typed `/trip-record` loads
  541,000 whole. Nothing checks that it read the right part.
- An interview starts the front door again at every answer.

**What the decision makes necessary elsewhere.**

- The front door: its grants, its denials, the ask, and its statements that it never writes, runs a verb,
  dispatches, resolves a trip, or reads one or the data-root pointer. The ask must sit in the first 5,000
  tokens, because nothing else holds a yes.
- Each yes-side verb's `**Reads:**` block answers the test of Decision 1: who sees its effect, what puts
  back what it removes, and what it changes for a publish.
- The parts read as files: paths written with `${CLAUDE_SKILL_DIR}` are filled in only when the file is
  started as a skill, so the front door says what they stand for.
- `CLAUDE.md` § *Step 1*: the entry class of each row gains the yes side, and the three direct-edit rows
  gain the ask. § *Starting a new trip* names `/trip ideas` to type.
- `scripts/test-command-taxonomy.sh`: the check of Decision 4; the group that requires the front door to
  declare that it writes nothing; the comparison of each verb's side with its row.
- Sentences that say the front door only names a command: `README.md`, `ADR-021`,
  `reference/load-class-model.md` (the last two also say a command file is read only when typed), the
  refusals in the command files, and the front door's own description.
- The standing confirm rule in every command file, which lets a confirmation run any verb nobody typed,
  and their clause that the verb is the one the user typed, which that suite's C2 requires.
- `reference/trip-resolution.md` and its suite, which take the commands as the contract's only readers.
- `ADR-026`'s command channel, whose crossing is a verb's invocation under its own grants: a yes crosses
  it too.

**Unchanged.** No file changes load class: the front door stays `listed`, the command files `typed`.

**What changes for two neighbouring decisions.**

- `ADR-062` leaves open how a person starts an act. The step it adds starts agents, so it takes a yes, and
  so does recording the shape the person picks.
- `ADR-063` takes one yes for everyone it connects, after the trip's files exist. From talk that is a
  second yes. Where it names `/trip-record on-file` and `history`, the front door can answer instead.

**What stays open.** Whether erasing moves to a script that asks at a terminal, a hold the runtime
enforces.

**If a fact proves wrong.**

- F2 or F3's grants: the person types the front door's name, or a write prompts. Nothing unsafe follows.
- F3's or F5's denial, or F12: the front door gets no grants, and the engine keeps naming the command.
- F1: publishing and taking down move to a terminal.
- F6: each start is worded differently.
- F9: the front door is started again before each ask.
- F13: the front door gets no grants until the read works.

**Residuals.** The engine cannot tell who is typing: a yes from anyone at the keyboard is the operator's.
The engine keeps no history of a trip's files, so a wrong save is undone from the old value the verb
shows; a rebuilt file's old text is gone.

**Reversibility: CHEAP; confidence: MEDIUM.** Taking the front door's grants away restores today's
behaviour.

## References

- #1022 — the requirement and the ruling of 2026-12-21. #1524 — the live pass behind F4.
- [ADR-007](ADR-007-command-entry-point.md) §§ 1 to 4; [ADR-021](ADR-021-installable-capability.md);
  [ADR-026](ADR-026-channel-architecture.md) § 2; [ADR-049](ADR-049-what-a-rebuild-owes.md) Decision 1;
  [ADR-051](ADR-051-a-verb-runs-until-it-asks.md); [ADR-056](ADR-056-what-a-verb-reads-before-it-acts.md);
  [ADR-062](ADR-062-where-a-trips-shape-is-chosen.md); [ADR-063](ADR-063-what-trip-setup-reads.md).
- Claude Code documentation, under `https://code.claude.com/docs/en/`: `skills`, `permissions`,
  `permission-modes`, `hooks`.
