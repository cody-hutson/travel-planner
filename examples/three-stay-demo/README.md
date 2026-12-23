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
| Wed, Jun 16 and Thu, Jun 17 | Stay C, Bled south shore | nobody | yes, about ten minutes away |

The rules are in `templates/trip-context.template.md` → `### Effective Planning Days [DERIVED]`, under
*Whose check-in and check-out*. By them:

- **The first day** shows Stay A's check-in, 3:00 PM, because the group sleeps there on the night it lands.
- **The last day** shows Stay C's check-out, 11:30 AM, because the group slept there the night before it
  flies.
- **The hut is not a change of lodging for the group.** It names two people, so it is theirs alone, and
  Alex and Jordan keep the apartment that night.
- **The group changes lodging twice.** The first change says what it gains: two days of shorter drives. The
  second gives a similar room for a little less, about ten minutes away.

## What is here

| File | What it is |
|---|---|
| `trip-context.md` | The trip file, as a person and `/trip-record` would leave it before any planning |
