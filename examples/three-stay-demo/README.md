# Three-Stay Demo — a trip that changes lodging

An illustrative, sanitized trip. The people are placeholders, the dates are illustrative and nothing is
booked. It exists to show one thing: a trip's file holding every place the group sleeps, and what each
reader works out from it.

The group sleeps in Ljubljana, then on the north shore of Lake Bled, then on its south shore. Robin and
Sam also spend a night at a mountain hut. The file holds each as a stay: Stay A under `## Accommodation`,
and Stays B, C and D under `### Additional stays`.

## Which stay each night belongs to

| Night of | The group's base | Who sleeps elsewhere | The group changes lodging that day |
|---|---|---|---|
| Thu, Jun 10 to Sat, Jun 12 | Stay A, Ljubljana | nobody | no |
| Sun, Jun 13 | Stay B, Bled north shore | nobody | yes, from Ljubljana |
| Mon, Jun 14 | Stay B | Robin and Sam, at Stay D | no |
| Tue, Jun 15 | Stay B | nobody | no |
| Wed, Jun 16 and Thu, Jun 17 | Stay C, Bled south shore | nobody | yes, 25 minutes away, door to door |

The rules are in `templates/trip-context.template.md` → `### Effective Planning Days [DERIVED]`, under
*Whose check-in and check-out*. By them:

- **The first day** shows Stay A's check-in, 3:00 PM, because the group sleeps there on the night it lands.
- **The last day** shows Stay C's check-out, 11:30 AM, because the group slept there the night before it
  flies.
- **The hut is not a change of lodging for the group.** It names two people, so it is theirs alone, and
  Alex and Jordan keep the apartment that night.
- **The group changes lodging twice.** The first change says what it gains: two days of shorter drives. The
  second gives a similar room for a little less, 25 minutes away, door to door. By `reference/data-model.md` §
  *When a change of lodging is explained*, the first is explained, because the group chose it. The second
  is not, so the plan and the validation report both say so.

## What is here

| File | What it is |
|---|---|
| `trip-context.md` | The trip file. A person's own lines, and the `[ENRICH]` blocks the planning run wrote |
| `outputs/traveler-presence.md` | Which days each traveller is there, and their own first and last times |
| `outputs/transport-brief.md` | Each journey, from the stay it starts at |
| `outputs/scheduling-framework.md` | The shape of each day |
| `outputs/final-itinerary.md` | The plan |
| `outputs/event-status.md` | Whether each planned stop is still on |
| `outputs/validation-report.md` | What the validator found |

## How the plan was made

The run was made on Wednesday, December 23 and Thursday, December 24, 2026. The agents wrote every file
under `outputs/`, and two small things were changed afterwards, both named below. Each agent was given its
own prompt from `agents/` at commit `738706b`, this trip file and the earlier outputs its step needs, and
was told nothing about what a check reads.
From the activities agent on, each was also told to write no email address. They ran in the order
`CLAUDE.md` § *Dispatching agents* gives, with the research agents one after another and not side by side.

| Order | Agent | Written |
|---|---|---|
| First | Enrichment | The `[ENRICH]` blocks, the traveller model and the presence file |
| Then, one after another | Activities, food, nightlife, transport | One research file each |
| Then | Scheduling | The scheduling framework |
| Then | Hub planner | The itinerary, its status file and its other files |
| Then | Validator | A report that found one Critical |
| Then | Hub planner, again | The corrected itinerary and status file |
| Last | A fresh validator | The validation report, with no Critical |

- **The Critical** was the supper at the mountain hut, where nobody had confirmed a vegetarian main. The
  itinerary, the status file and the report kept here are the second ones.
- **The hub planner** was given the traveller projection (`skills/trip/SKILL.md` § *Standing clause*) in
  place of the traveller model.
- **Two things were changed after an agent wrote them**, for this repository's own rules. In an `[ENRICH]`
  block of the trip file, "ask" and a business's email address became "ask through vogel.si", because no
  real address is kept here. That was done before any later agent read the file. In the validation report,
  one label became "Passport validity", because a line labelled with the bare word is refused here in case
  it holds a traveller's own details. This one holds only a government's general rule.
- **The Vintgar gorge** is a flat boardwalk that suits all four in the trip file, as a person wrote it. The
  research found that it does not suit Jordan, and the plan sends only Robin and Sam. The trip file's line
  is left as it was, on purpose.
- **The mode** in the trip file still reads `ENRICHMENT`, with no plan made yet. It is left as it was when
  the run began.

The other research files, the traveller model and the hub's other files are not kept. This example is
about the stays, and the kept files show those.

No run before this one reached a plan. An earlier start was stopped before any file was written, because a
prompt was about to change. Two agents were interrupted partway, by a restart of the machine and by a
pause. Each was started again from the beginning, and nothing it had written was used. A run is repeated
only after a prompt changes, never to get a better answer.

To see whether the prompts have changed since, run `git diff 738706b -- agents/`.
