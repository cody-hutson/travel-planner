# On file — how `/trip-record on-file` finds what is already held

**This file is `/trip-record on-file`'s procedure, authored here and nowhere else in this command.** `skills/trip-record/SKILL.md` § `## on-file <name>` is the verb — its signature, what it reads, the audience per half, the wording rule and transcript bound it cites, and what it never carries — and it binds the verb to follow what is written here. **This file declares no read**: every file a step below reads is named on that section's `**Reads:**` line, or, for § *In an interview*, on `## interview <form> [<target>]`'s, which is the read scope of the session it is said in.

## The person half

**The resolution is `## past-coverage <name>` § *The resolution — `history`'s scan, then the archived trips*, cited and not re-authored**, and it ends in the output that section's § *The outcomes, and the absences are not the same one* names, under the same conditions and in the same order. **One departure, stated here:** a reached trip is not opened. For each reached trip the half takes the listing of its `outputs/` directory and asks one thing of it — whether `satisfaction-metrics.md` is among the names.

**Under `RESOLVED(n)`**, under the person id, it prints `n`; the count `m` of reached trips whose listing names `satisfaction-metrics.md`; each reached trip's slug in the listing block's order, with *no plan-coverage record* beside a slug whose listing does not name it; and then:

> Each record counted here is plan coverage as last synthesized, and says nothing about how a trip went. What a plan covered is shown by `/trip-record past-coverage`. What this traveller wants from this trip is stated in this trip's `Desires`; nothing from an earlier trip is carried into it.

**Under any other output** it prints that output as § *The outcomes, and the absences are not the same one* words it, and nothing about coverage. A listing of a reached trip's `outputs/` that the harness refused is that trip's line reading *its outputs could not be listed*, and the trip is not counted in `m`.

**The `Dislikes` reading.** Wherever the resolution reached a live record — the referenced one, or the survivor its stub names — count that record's `Dislikes` bullet line twice:

    grep -c -E '^- \*\*Dislikes:\*\*[[:space:]]*[^[:space:][]' "<store-root>/people/<person-id>.md"
    grep -c -E '^- \*\*Dislikes:\*\*[[:space:]]*—[[:space:]]*$' "<store-root>/people/<person-id>.md"

A count is the number the call prints. Exit status 1 with a printed `0` is a count of zero, not a failure. A call fails only where it exits 2 or above, or prints no number.

**An answer exists where the first count exceeds the second.** The first counts a bullet whose value opens with neither a blank nor `[`; the second counts one whose value is exactly the em dash. Those are `ANSWERED()`'s four false members — absent, blank, exactly `—`, a surviving bracket — read on the bullet's own line, so a value whose bullet line is blank and continues below it, or that opens with `[` without being a placeholder, reads as no answer. **The reading can miss an answer and never claims one that is not there.** Where it finds one, print: *`<person id>`'s record holds a `Dislikes` answer. It is that person's to change, in their own record; this trip's files carry none of it.* Where it finds none, print nothing about it. Where a call fails, print *the `Dislikes` reading could not be taken*, naming the record by its id.

## The group half — on the command surface alone

**A group qualifies by the test `## group-past-coverage [<group-id>]` § *Choosing the group — and the engine chooses none* states, cited**: at least two of its members carry an edge on the resolved trip, members and edges read as that section's § *The members, and the scan* reads them. The half counts the qualifying groups whose members include this person, and prints:

> `g` reusable groups on this trip list this person and qualify for the group view. `/trip-record group-past-coverage`, with no group named, lists them, and the operator confirms there.

with `g` as counted, and nothing else — no group id, member count or display name — and it runs the view for none. With no `groups/` directory in the store, it prints *no group store*; a group store that cannot be listed, or a record whose `## Members` section cannot be read, prints *the group half could not be read*, naming what could not be read by its kind.

## In an interview — the person half on the intake surface

**Said only in the session `skills/trip-record/interview-conduct.md` W11 admits**: `## interview <form> [<target>]` on a traveller file whose frontmatter carries `person:`, after the operator has said the person that key names is here, answering for themselves. The half runs as § *The person half* runs it, and what is said to the person, once and before the first question, is each of these whose evidence holds and no other:

> Your earlier trips are on record, and the plans of `m` of them hold a note of what they covered for you, as each plan last stood. The organizer can show it. What you want from this trip, you say when we reach this trip's desires; nothing from an earlier trip is carried in.

> Your own record holds an answer under Dislikes. It is yours to change, in that record; nothing of it is written here.

The first is said only under `RESOLVED(n)` with `m` at least one, and the second only where the `Dislikes` reading finds an answer. **Neither names a trip, a person id, a verb, a value or a tally**, and under any other output nothing is said. The group half is never said here.
