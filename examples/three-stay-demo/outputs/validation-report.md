---
artifact: outputs/validation-report.md
schema-version: 1
trip: three-stay-demo
writer: validator
lifecycle: rebuilt-each-synthesis
provenance: derived
publish: internal
generated: 2026-12-24
critical-count: 0
---

### Validation Summary

| Check | Status | Critical | Warning | Note |
|-------|--------|----------|---------|------|
| Venue deduplication | No venue over the cap; no anchor doubles as an alternative | 0 | 0 | 2 |
| Hours / closure matrix | No venue closed on its day by the hours on file; 17 of 70 placements unconfirmed; one part of the market shut at the planned time | 0 | 2 | 2 |
| Holiday closure cascades | Clean: no public holiday from Jun 10 to 18 | 0 | 0 | 0 |
| Reservation availability | Nothing missed; the hire car is not booked | 0 | 1 | 1 |
| Price staleness | Old or conflicting prices found | 0 | 1 | 1 |
| Travel restrictions | Entry rules cannot be settled without passport countries | 0 | 1 | 0 |
| Local happenings | Race weekend confirmed; road closures not published | 0 | 1 | 3 |
| Business status | One place the plan depends on is closed today: the Vogel cable car | 0 | 1 | 2 |
| Constraint compliance | No breach. The last report's Critical is resolved; the hut's booking condition differs between files | 0 | 1 | 3 |
| Profile-privacy non-publication (fail-closed) | Clean: the traveler model was read in full and holds no value the rule guards. Five of the six publish-bound files exist and were read; there is no destination shortlist | 0 | 0 | 0 |
| Status integrity (protected events + needs-booking) | Clean: the 3 locked stays are unchanged since v1; bookings, single status and matrix agree | 0 | 0 | 0 |
| Satisfaction metrics (needs-compliance + coverage report) | No `fail`; needs missing or ungraded for three travelers | 0 | 2 | 0 |
| Bailout completeness | Days 2, 3, 5, 6, 7 and 8 each name an indoor bailout. Days 1, 4 and 9 name none, and none is required: no outdoor block there reaches 3 hours | 0 | 0 | 1 |
| Location-link completeness (every event has a Maps link) | All 73 events have a Maps link. Cards not checked: no site has been built | 0 | 0 | 0 |
| Structural integrity | Every day has an anchor and an anchor meal; some legs are untimed | 0 | 1 | 2 |
| Changes of lodging (each one explained; no Critical tier) | 2 changes, 1 unexplained; the plan's own count and reasons match | — | 1 | 0 |
| Experiential arc (stacked-peak + rest-need floors) | Clean: peaks on Days 5 and 8, not back to back; no required rest on file | 0 | 0 | 0 |
| Nightlife coverage (applicable nights; no Critical tier) | Clean: 3 applicable nights, no gap | — | 0 | 0 |
| Convenience-format anchor cap (per category; no Critical tier) | Clean: no category over 2; all 45 entries marked | — | 0 | 0 |
| Per-event status presence (synthesised plan; Warning only) | Clean: the status file is present, 73 rows | — | 0 | 0 |
| Transit currency on changed days (routing signal re-derived) | Not run in ENRICHMENT, so not a pass | — | — | — |
| Price-tier preservation on a replacement (food-list only; no Critical tier) | Nothing to check: the food list has no replacement options | — | — | — |
| Booking feasibility at the horizon (items inside their own lead time) | Clean: 15 items read, none inside its lead time, none past its deadline | 0 | 0 | 0 |
| Recovery equity (losses not concentrated; needs still hold) | Not exercised: there has been no recovery | — | — | — |
| Full-pass day coverage after a resequence (all days, not only changed) | Not exercised: there has been no resequence | — | — | — |

**Total issues requiring action:** 12 Warning, 17 Note — the Critical total is carried in frontmatter as `critical-count` and is not restated here.

---

### Critical Issues
> Must be resolved before this itinerary is finalized.

None. The last report's C1, Sam's supper on Day 5, is resolved. Each version of that evening now names a vegetarian main:

- **At the hut:** the hut's own supper, since the checklist allows a booking only once a vegetarian one is confirmed in writing, with a packed supper behind it.
- **If storms stop the cable car:** Tavči Kuhna in Lesce, a vegan kitchen.
- **If there is no hut night:** one meat-free dish for all four in the apartment.

W2 and W5 are about how that fix is carried out. Neither leaves Sam without a meal.

---

### Warnings
> Should be resolved if possible. Trip can proceed without resolution
> but with known risk.

W2 and W5 are new. The other numbers match the last report.

**[W1] — Venue closed today, reopening date unknown — Days 5 and 6 — Vogel cable car**
- **Finding:** The only lift to the hut is closed. The hut night, Zadnji Vogel pasture, Orlove glave and the Rjava skala fallback all depend on it.
- **Evidence:** vogel.si, read Dec 24, 2026: closed, not running over the Christmas holidays, reopening date to be announced. The trip file records that a planned Dec 1 reopening slipped. Nothing found says it will be closed in June 2027, so this is a Warning and not a closed venue on the day.
- **Suggested action:** Keep the plan's rule: no booking until vogel.si shows it open. Check on the first of each month until the Thu, Apr 15, 2027 decision date.

**[W2] — Shop shut at the planned time — Day 3 — Central Market**
- **Finding:** The plan buys Tolminc cheese at 2:30 PM on Sat, Jun 12. Local cheeses are listed in the covered building, which shuts at 2:00 PM on Saturdays. Only the open-air stalls are open after that, and nothing on file says they sell cheese. Sam's packed supper on Day 5 and breakfast on Day 6 now rest on this shop, so it matters more than it did in v1.
- **Evidence:** visitljubljana.com (Slovenian page), read Dec 24, 2026: covered market 7 AM–2 PM on Saturday, with local cheeses listed inside it. The plan's own Day 3 line gives the 2 PM closing. `outputs/food-list.md`, entry 30, says to go before 11 AM. Most shops are shut on Sunday.
- **Suggested action:** Either visit the market in the morning, before Tivoli, or buy the bread and cheese in Bled. SOS Market is 12 minutes on foot from the apartment and sells both; it is listed as open 24 hours, on a page from May 2025. That would be its second use, which is within the cap.

**[W3] — Transport not booked — Day 4 — Hire car**
- **Finding:** Days 4 to 9 depend on a hire car, and nothing on file says it is booked. The two airport transfers are not booked either.
- **Evidence:** `outputs/final-itinerary.md`, *Arrange as well*. The car is due by Mon, Mar 15, 2027; the transfers by Thu, May 27 and Sun, May 30, 2027. The pick-up is on a Sunday, which is also race day.
- **Suggested action:** Book the car first, with the desk's Sunday hours, both drivers and the motorway vignette confirmed in writing.

**[W4] — Departure times not published — Days 3, 5 and 6 — River boat, Lake Bohinj boat, coach from Vogel**
- **Finding:** Three timed items rest on timetables that do not exist yet for June 2027: the river boat at 5:00 PM on Sat, Jun 12; the Lake Bohinj boat at 10:50 AM on Mon, Jun 14; and Robin and Sam's coach on Tue, Jun 15.
- **Evidence:** `outputs/links-reference.md` ("last June sailing not confirmed"; "2027 timetable not published") and Day 6 Transit Notes. By the plan's own account, the 10:50 AM sailing "sets the whole day" on Day 5.
- **Suggested action:** Re-check visitljubljana.com, bohinj.si and arriva.si in May 2027. If the 10:50 AM sailing moves, re-time lunch and the drive to the cable car, because check-in at the hut is 5:00 PM.

**[W5] — Booking condition differs between files — Day 5 — Vogel hut**
- **Finding:** The itinerary holds the hut booking until two things are true: the cable car is open, and the hut has confirmed vegetarian meals in writing. The status and links files give only the first. Someone working from either could book before Sam's meals are settled.
- **Evidence:** `outputs/final-itinerary.md`, the first checklist row and the hut row under OPEN DECISIONS, against the hut rows in `outputs/event-status.md` and `outputs/links-reference.md`. Day 5 adds to the doubt: it says Sam eats packed food until the hut confirms, which the checklist rule would never let happen. The last report asked for the packed supper and the strict rule together, so the mix did not start with the planner.
- **Suggested action:** Put the itinerary's two conditions in both files. The group may prefer to book on packed food alone, if the hut allows it indoors. That is their choice to make under OPEN DECISIONS, not an edit for the hub.

**[W6] — Unexplained change of lodging — Day 7 — Bled, north shore to Bled, south shore**
- **Finding:** On Day 7, Wed, Jun 16, 2027, the group changes from Bled, north shore to Bled, south shore, and nothing on file explains it.
- **Evidence:** `Why this stay:` for the south shore opens "Suggested by the planner" and gives "a similar room for a little less". A lower price is not a ground. The two stays are 25 minutes apart in the transport brief, which is 30 minutes or less, so no shorter journey counts and no other time is needed. The other change, on Day 4, is explained: the group chose it.
- **Suggested action:** Stay at Bled, north shore for these nights, or take Bled, south shore for the whole stay. No saving amount is on file. To keep the change, record it as chosen by the group with `/trip-record fact`, then run `/trip replan`.

**[W7] — Untimed journeys — Days 2, 5, 7 and 8 — Several legs**
- **Finding:** The plan relies on journeys that have no time in the transport brief. It now lists them under *Arrange as well*, but they are still untimed:
  - Day 2: the way down from the castle to the square.
  - Day 5: Ribčev Laz to Koča pri Savici, and Koča pri Savici to the cable car.
  - Day 7: the crossing to the island.
  - Day 8: the drives between the guesthouse and the VINTGAR LIP car park.
- **Evidence:** The Transit Notes for those days say so. Day 5 matters most: its two legs carry allowances of 35 and 30 minutes, ahead of a 5:00 PM check-in and a last car up at 6:00 PM on 2026 hours.
- **Suggested action:** Run `/trip research transport` for these legs, then `/trip replan`.

**[W8] — Race-weekend road closures — Day 4 — Transfer from Ljubljana to the airport**
- **Finding:** The Marathon Franja is on Sun, Jun 13, 2027, the day the group leaves Ljubljana. The long race starts at 9:00 AM and the medium one at 10:30 AM, on either side of the 10:00 AM transfer. The 2027 road closures are not published.
- **Evidence:** franja.org, read Dec 24, 2026. The only recent closure notice it links to was uploaded in May 2026, for that year's race.
- **Suggested action:** Keep the 10:00 AM start and the airport pick-up. The plan already says to read the closure notice and promet.si in the first week of June.

**[W9] — Entry requirements cannot be derived — Day 1 — All four travelers**
- **Finding:** No passport country is on file for anyone, so nobody can say what each person needs at the border.
- **Evidence:** `outputs/traveler-model.md`, all four entries. The flight leaves from London Gatwick, which says nothing about nationality.
- **Suggested action:** The plan now asks each traveler to record this by Mon, Mar 15, 2027. The rules that would apply to UK passports are under *Travel Restrictions & Advisories*.

**[W10] — Needs could not be checked — All days — Alex and Robin**
- **Finding:** Neither has a profile, so their needs are unknown. That is not the same as having none, and this audit does not count them as compliant.
- **Evidence:** `outputs/traveler-model.md` marks both `PROFILE MISSING`. No desire is on file for any of the four, so desire coverage has nothing to grade either.
- **Suggested action:** Collect both profiles, then run `/trip replan`. The plan already asks for this by Mon, Mar 15, 2027.

**[W11] — Need with no limit on file — All days — Jordan**
- **Finding:** Jordan "prefers short walks", but no hard constraint carries it and nobody has said how far is too far. It cannot be graded on any day, so it is reported here and not passed.
- **Evidence:** `outputs/traveler-model.md`, Jordan: no governing constraint. The plan now takes a taxi back from Kavarna Park on Day 7, which was the longest walk, and asks Jordan for a limit under OPEN DECISIONS.
- **Suggested action:** Get Jordan's answer by Mon, Mar 15, 2027. If it is a limit, add it to Hard Constraints in the trip file, then run `/trip replan`.

**[W12] — Old or conflicting prices — Several days**
- **Finding:** Two prices rest on sources more than 12 months old: Bled Castle, €19 (January 2025), and the Belvedere cream slice, €9 (August 2024). The rowing boat, €12–30, comes from sources that disagree.
- **Evidence:** Source dates in `outputs/activities-list.md` and `outputs/food-list.md`. The table under *Price Flags* has the rest.
- **Suggested action:** Re-check each on the venue's own site in May 2027. None is large enough to change the plan.

---

### Notes
> Informational. No action required, but worth knowing.

**[N1] — Vegetarian mains that rest on an old, undated or changing menu**
- **Finding:** Day 7 dinner at The Oldest Bled Cellar uses a May 2025 menu. Day 1 lunch at Julija uses an undated one. Day 2 lunch at Gostilna na Gradu uses a winter menu that will change by June. At Pop's Pizza on Day 3, the hard cheeses are made with animal rennet.
- **Context:** Each has a named vegetarian main today, so each day passes. The plan already asks for a re-check at Julija and The Oldest Bled Cellar; add Gostilna na Gradu, and ask Sam about rennet. The marinara at Pop's has no cheese.

**[N2] — The trip file disagrees with itself about the Vintgar gorge**
- **Finding:** Its day-trip table calls the gorge "A flat boardwalk that suits all four". Its transit notes give 5.7 km one way round, at least three hours, and say it does not suit Jordan.
- **Context:** The plan followed the transit notes, which come from the operator, and split Day 8. The table row should be corrected so that a later plan does not pick up the wrong line.

**[N3] — Nobody has published June 2027 hours yet**
- **Finding:** Every "Open" in the Closure Matrix rests on 2026 or winter hours. The seasonal places are the ones to watch: Vintgar gorge, Grajska plaža, the Castle Lido and Open Kitchen.
- **Context:** The Castle Lido closes in rain, and Open Kitchen is cancelled in bad weather. Both have another plan on their day.

**[N4] — Most booking windows are not open yet, and six deadlines fall during the trip**
- **Finding:** With 168 days to go, no deadline has passed. Six fall while the group is traveling: Blejska hiša (Jun 10), the river boat and Pop's Pizza (Jun 11), the Lake Bohinj boat (Jun 13), The Oldest Bled Cellar (Jun 14) and Oštarija Peglez'n (Jun 15).
- **Context:** Several of these are booked by phone. Making the restaurant bookings before Jun 10 would remove the job from the trip.

**[N5] — Places in the plan with no price found**
- **Finding:** No price was found for Julija, Blejska hiša, The Oldest Bled Cellar, Oštarija Peglez'n, Gelateria Romantika, Čokl, Koča pri Savici, SOS Market, the Vogel hut or the three booked stays.
- **Context:** The cost estimate already reads as a partial total. The trip file has no Budget Posture section, so no budget cap was checked.

**[N6] — The Bled rowing regatta may fall during the stay**
- **Finding:** It ran Jun 12–14 in 2026. No 2027 date was found.
- **Context:** The last report also gives Jun 14–16 in 2024 and Jun 13–15 in 2025. On that pattern it could meet the arrival on Sun, Jun 13 or the last day, Fri, Jun 18. Bled also hosts the European Rowing Championships on May 28–30, 2027, before the trip. Whether that affects the regatta's date is not known.

**[N7] — Roadworks in Bled**
- **Finding:** Work on the next part of the southern bypass could start in early spring 2027 (gov.si, Aug 26, 2026). It still needs its building permit.
- **Context:** The plan now marks the works past Grand Hotel Toplice as unconfirmed, which is right: this audit found nothing current on them either. Check promet.si in the week before.

**[N8] — Ljubljana, Jun 10–13**
- **Finding:** Pot Ovinki, one of the castle paths, is closed until about summer 2027. The 2027 dates for June in Ljubljana are not published.
- **Context:** Both come from the trip's own research of Dec 23, 2026 and were not looked up again. Robin and Sam can use Študentovska pot, Reber, Ulica na grad or Lutkarska pot, which were open in December.

**[N9] — Places checked for signs of closing**
- **Finding:** Nothing found says Julija or Oštarija Peglez'n has closed, though the evidence is on listing sites only. Pekarna Planika (Day 6) has two addresses on file.
- **Context:** No other restaurant gave a specific reason for doubt, so the rest were not looked up again. Their status rests on the food list, checked Dec 23, 2026.

**[N10] — Research entries not yet joined to their venue keys**
- **Finding:** 107 entries still read `venue: unminted`: all 45 in `outputs/food-list.md`, all 52 in `outputs/activities-list.md` and all 10 in `outputs/nightlife-list.md`. The hub's reference files already hold keys for these venues.
- **Context:** The appearance count below uses the hub's keys, so it is not affected.

**[N11] — Two pairs that may be one place each**
- **Finding:** Lectar Gingerbread Museum and Lectar Inn; Kavarna Park and Aperitiv Bar Park.
- **Context:** Both are already under OPEN DECISIONS. Only Kavarna Park is in the plan, once, so neither pair affects the cap today.

**[N12] — Bailouts with a gap in them**
- **Finding:** Day 7's Vila Bled restaurant opens at noon on an undated listing, but the boat is at 10:45 AM; until then the plan relies on the guesthouse lending a common room. On Day 8 the choice is made at about 8:30 AM and the museum opens at 10 AM; once inside the gorge, there is no way out except round.
- **Context:** Each of these days still names an indoor place, so the check passes. Day 5 is better than before: the park center, which has published hours, is now first, and the Hotel Jezero café, which has none, is second.

**[N13] — Alternatives missing a detail**
- **Finding:** Savica waterfall (June hours), the Mostnica gorge (no hours), Živa Wellness (no day price), Hotel Starkl (hours not confirmed) and the Straža chairlift (June 2027 hours).
- **Context:** The plan marks each gap in the table, so nobody would be misled.

**[N14] — Sections the trip file does not have**
- **Finding:** `trip-context.md` has no Budget Posture, Destination Baseline, Events & Calendar or Weather Context section.
- **Context:** Without them this audit had no budget cap to read and no dated local events to test against the evenings.

**[N15] — Belvedere pavilion, now marked closed**
- **Finding:** The pavilion is still closed. brdo.si, read Dec 24, 2026, expects it to reopen in May 2027 and gives no hours.
- **Context:** The plan and `outputs/links-reference.md` now say the same, so the last report's W5 is resolved. Nothing else on Day 8 depends on it.

**[N16] — Sam's packed supper: three things to settle**
- **Finding:** The rolls are made before 9:15 AM and eaten after 5:00 PM, with hours in a parked car in June, so they need a cool bag. The hut may not allow outside food indoors; the plan already says to ask. Some hard cheeses are made with animal rennet, and nobody has checked Tolminc or asked Sam.
- **Context:** Day 5 passes even on a strict reading. Under the checklist rule, the hut is booked only after it confirms vegetarian meals, so Sam is never there without one. If the group books on packed food alone, that changes: the constraint asks for a main "on the menu", and the pass would then rest on the packed meal. The food list calls bread, cheese and nuts a backup; the plan states that it uses them as the meal, and why.

**[N17] — Tavči Kuhna's Monday closing time**
- **Finding:** Its own site, read Dec 24, 2026, says 11 AM–8 PM every day. A listing on HappyCow shows 7 PM on Mondays, which would be tight for a 6:30 PM dinner on a storm night.
- **Context:** The plan already says to confirm. Call before driving there; if it closes at 7 PM, go by 6:00 PM or cook at the apartment.

---

### Venue Deduplication Report

One key joins every appearance. Of the 69 placed venues, three appear on two days and none on more. No venue is an anchor on one day and an alternative or bailout on another.

| Venue key | Venue | Appearances | Days | Role per day | Status |
|-----------|-------|-------------|------|-------------|--------|
| ven-2bwvc7 | Spa Park | 2 | D4, D6 | Supporting D4 / Supporting D6 (Alex and Jordan) | OK: at the cap, on purpose |
| ven-e5tklo | Lake Bled shore path | 2 | D8, D9 | Anchor D8 (Alex and Jordan) / Anchor D9 | OK: at the cap, on purpose |
| ven-exftxg | Tavči Kuhna | 2 | D5, D9 | Bailout D5 (storm-night dinner) / Alternative D9 (wet-weather lunch) | OK: at the cap, on purpose, never an anchor |
| ven-havlcu | Bled south-shore guesthouse | 1, plus the stay itself | D9 | Farewell breakfast D9 | OK: the stay is not a day appearance |
| — | The other 65 placed venues, the other three stays included | 1 each | One day, or one stay | As in `outputs/venue-matrix.md` | OK |
| `unresolved` | 107 research mentions still marked `unminted` | — | — | In `outputs/food-list.md` (45), `outputs/activities-list.md` (52) and `outputs/nightlife-list.md` (10) | See N10 |

Proximity venue usage (hotel-neighborhood):

| Venue key | Venue | Proximity | Appearances | Intentional? |
|-----------|-------|-----------|-------------|-------------|
| ven-2bwvc7 | Spa Park | Bled, north shore | 2 | Yes: evening on Day 4, morning on Day 6 |
| ven-e5tklo | Lake Bled shore path | Bled, south shore | 2 | Yes: a walk on Day 8, a picnic on Day 9 |

Every other venue near a stay appears once.

---

### Convenience-Format Anchor Cap Report

| Category | Anchor-eligible nominations | Ordinals seen | Cap | Verdict |
|----------|-----------------------------|---------------|-----|---------|
| konbini/counter | 1 (Moji štruklji Slovenije) | 1 | 2 | OK |
| market-stall | 1 (Open Kitchen) | 1 | 2 | OK |

**Marker coverage:** 45 of 45 entries carry an **Anchor-meal eligibility** line. The other 43 read "not convenience-format" (35) or "grazing/snack only" (8).

---

### Closure Matrix

"Open" means the hours on file cover the planned day and time. Those are 2026 or winter hours; none is a published June 2027 timetable. 53 placements read Open, 17 Unconfirmed and none Closed. The three booked stays are left out.

| Venue | Scheduled Day | Day of Week | Status | Holiday Impact | Notes |
|-------|--------------|-------------|--------|---------------|-------|
| Vogel hut | Day 5 | Monday | Unconfirmed | None | The cable car is closed today with no reopening date (vogel.si). See W1 |
| Julija | Day 1 | Thursday | Open | None | 11:30 AM–10 PM on Thursday; planned 2:15 PM |
| Ljubljanica riverside walk | Day 1 | Thursday | Open | None | Public riverside, no gate |
| Gelateria Romantika | Day 1 | Thursday | Open | None | To 11:30 PM; planned 5:30 PM |
| Slovenska hiša | Day 1 | Thursday | Open | None | 8 AM–midnight; planned 7:00 PM |
| Gornji trg and Stari trg | Day 1 | Thursday | Open | None | Public streets |
| June in Ljubljana open-air evenings | Day 1 | Thursday | Unconfirmed | None | 2027 dates not published; the 2026 edition ran Jun 8–21 |
| Slovene Ethnographic Museum | Day 1 | Thursday | Open | None | Closed Monday; Thursday to 8 PM; planned 5:00 PM |
| Ljubljana Castle | Day 2 | Friday | Open | None | No closing day found; the castle's own hours page did not show June times |
| Gostilna na Gradu | Day 2 | Friday | Open | None | Mon–Sat noon–10 PM; planned 12:30 PM. The Michelin listing shows other hours |
| Čokl | Day 2 | Friday | Open | None | Mon–Fri 7 AM–11 PM; planned 2:35 PM |
| Open Kitchen | Day 2 | Friday | Unconfirmed | None | Right weekday (Fridays only), but the 2027 season is not published and bad weather cancels it |
| Ljubljančanka | Day 2 | Friday | Open | None | Friday 11 AM–11 PM; planned 7:30 PM |
| Šuklje Wine Bar | Day 2 | Friday | Open | None | Closes midnight or 1 AM, sources differ; planned 9:00 PM |
| City Museum of Ljubljana | Day 2 | Friday | Open | None | Closed Monday; 10 AM–6 PM |
| Krakovo and Trnovo garden streets | Day 2 | Friday | Open | None | Public streets |
| Plečnik House | Day 2 | Friday | Open | None | Closed Monday; 10 AM–6 PM; planned 4:00 PM |
| Tivoli Park | Day 3 | Saturday | Open | None | Public park |
| Landerik | Day 3 | Saturday | Open | None | Noon–5 PM and 6–10 PM; planned 12:30 PM |
| Central Market | Day 3 | Saturday | Open | None | Closed Sunday. Open-air stalls to 4 PM on Saturday. The covered hall, where local cheeses are listed, shuts at 2 PM, before the 2:30 PM visit. See W2 |
| Wooden electric boat on the Ljubljanica | Day 3 | Saturday | Unconfirmed | None | Hourly, but the last June sailing is not confirmed; planned 5:00 PM. See W4 |
| Pop's Pizza | Day 3 | Saturday | Open | None | Noon–11 PM; planned 6:00 PM |
| National Gallery of Slovenia | Day 3 | Saturday | Open | None | Closed Monday; Saturday 10 AM–6 PM |
| Šmarna gora | Day 3 | Saturday | Open | None | Open hill |
| National and University Library | Day 3 | Saturday | Open | None | Closed Sunday; visitors Saturday 2:30–6 PM; planned 3:30 PM |
| Grajska plaža | Day 4 | Sunday | Open | None | 10 AM–10 PM, Apr 20–Nov 1 in 2026; planned 12:45 PM. Confirm the 2027 season |
| Bled Castle | Day 4 | Sunday | Open | None | 8 AM–8 PM, April to October; planned 4:00 PM |
| Spa Park | Day 4 | Sunday | Open | None | Public park |
| Sunday antiques market | Day 4 | Sunday | Open | None | Sundays only, 8 AM–3 PM; planned 8:45 AM |
| Bled Castle Restaurant | Day 4 | Sunday | Open | None | Noon–10 PM, by booking; planned 6:00 PM |
| Lake Bohinj panoramic boat | Day 5 | Monday | Unconfirmed | None | 2027 timetable not published; the plan needs a 10:50 AM sailing. See W4 |
| Koča pri Savici | Day 5 | Monday | Open | None | 7 AM–9:30 PM; planned 12:45 PM. Confirm for June |
| Zadnji Vogel pasture | Day 5 | Monday | Unconfirmed | None | No gate, but reached only by the cable car. See W1 |
| Rowing boat on Lake Bled | Day 5 | Monday | Unconfirmed | None | No hours on file; planned 5:20 PM |
| Pizzeria Rustika | Day 5 | Monday | Open | None | Sun–Thu noon–9 PM; planned 6:30 PM |
| Triglav National Park Centre | Day 5 | Monday | Open | None | Mon–Fri 9 AM–3 PM |
| Hotel Jezero café | Day 5 | Monday | Unconfirmed | None | Café hours not published. See N12 |
| Savica waterfall | Day 5 | Monday | Unconfirmed | None | June hours not published |
| Slovenian Alpine Museum | Day 5 | Monday | Open | None | Daily 9 AM–5 PM, May 1 to October 31 |
| Tavči Kuhna | Day 5 | Monday | Open | None | Its site says 11 AM–8 PM every day; planned 6:30 PM. One listing shows 7 PM on Mondays. See N17 |
| Castle Lido | Day 6 | Tuesday | Open | None | June 9 AM–7 PM; planned 3:45 PM. Closed in rain. The 2027 opening date is not published; in 2026 it was Jun 6 |
| Orlove glave | Day 6 | Tuesday | Unconfirmed | None | No gate, but depends on the hut and the cable car. See W1 |
| Pekarna Planika | Day 6 | Tuesday | Open | None | Mon–Fri 6 AM–6 PM on an undated listing; two addresses on file. See N9 |
| Spa Park | Day 6 | Tuesday | Open | None | Public park |
| Restavracija Murka | Day 6 | Tuesday | Open | None | Noon–10 PM; planned 12:30 PM |
| Centralna postaja | Day 6 | Tuesday | Open | None | Noon–10 PM; planned 6:45 PM |
| Triglavska roža information centre | Day 6 | Tuesday | Open | None | 8 AM–6 PM, April 15 to September 30 |
| Rjava skala viewpoint | Day 6 | Tuesday | Unconfirmed | None | Beside the upper station, so it depends on the cable car. See W1 |
| Goreljek peat bog | Day 6 | Tuesday | Open | None | Open moor |
| Živa Wellness pools | Day 6 | Tuesday | Open | None | Tuesday 7 AM–9 PM; day entry to be asked by phone |
| Bled Island by pletna | Day 7 | Wednesday | Open | None | Island 8:30 AM–7 PM, May to September; boats leave when full |
| Old Cellar Bled · Lake View | Day 7 | Wednesday | Open | None | Noon–10 PM; planned 1:15 PM |
| Kavarna Park | Day 7 | Wednesday | Open | None | 11 AM–9 PM, May to September; planned 3:00 PM |
| The Oldest Bled Cellar | Day 7 | Wednesday | Open | None | Noon–10 PM; planned 7:00 PM |
| Vila Bled restaurant | Day 7 | Wednesday | Unconfirmed | None | An undated listing gives noon–3 PM and 6–10 PM |
| Mala Osojnica viewpoint | Day 7 | Wednesday | Open | None | Open path; not in rain |
| Ambrožič beekeepers | Day 7 | Wednesday | Unconfirmed | None | By arrangement only |
| Vintgar Gorge | Day 8 | Thursday | Open | None | 8 AM–5 PM, Jun 1 to Jul 5, on the 2026 calendar; planned 9:30 AM. Closed now for the winter; 2027 slots not on sale |
| Lake Bled shore path | Day 8 | Thursday | Open | None | Public path |
| Blejska hiša | Day 8 | Thursday | Open | None | Noon–10 PM; planned 1:45 PM |
| SOS Market | Day 8 | Thursday | Open | None | Open 24 hours, on a May 2025 page |
| Belvedere pavilion | Day 8 | Thursday | Unconfirmed | None | Closed now; brdo.si expects it to reopen in May 2027. See N15 |
| Oštarija Peglez'n | Day 8 | Thursday | Open | None | Noon–10 PM; planned 6:30 PM |
| Museum of Apiculture | Day 8 | Thursday | Open | None | Closed Monday; Thursday 10 AM–6 PM |
| Stara Fužina and the Mostnica gorge | Day 8 | Thursday | Unconfirmed | None | No hours found |
| Straža chairlift and toboggan | Day 8 | Thursday | Unconfirmed | None | About 10 AM–7 PM; June 2027 hours not confirmed; closed in rain |
| Bled south-shore guesthouse | Day 9 | Friday | Open | None | Breakfast is part of the confirmed stay, 8:30–10:00 AM |
| Lake Bled shore path | Day 9 | Friday | Open | None | Public path |
| Hotel Starkl restaurant | Day 9 | Friday | Unconfirmed | None | Listed as daily 8 AM–10 PM, undated |
| Tavči Kuhna | Day 9 | Friday | Open | None | 11 AM–8 PM; planned about 11:50 AM. The tourist board shows other hours |

---

### Location-Link Report

All 73 events, on 69 venue keys, resolve to a Google Maps link in `outputs/links-reference.md`. Meals eaten at a stay use that stay's link, and the Day 9 picnic uses the shore path's. The links were checked for being present and well formed; they were not opened one by one. No site has been built, so whether a card shows its link is not checked, which is neither a pass nor a miss.

| Event | Day | Card tier | Link in links-reference? | Rendered on card? | Verdict |
|-------|-----|-----------|--------------------------|-------------------|---------|
| Ljubljana old-town guesthouse | Days 1–4 | Stay | Maps | Not checked: no site built | OK on the link |
| Bled north-shore apartment | Days 4–7 | Stay | Maps | Not checked: no site built | OK on the link |
| Bled south-shore guesthouse | Days 7–9 | Stay | Maps | Not checked: no site built | OK on the link |
| Vogel hut | Days 5–6 | Stay | Maps | Not checked: no site built | OK on the link |
| Julija | Day 1 | Food | Maps | Not checked: no site built | OK on the link |
| Ljubljanica riverside walk | Day 1 | Featured | Maps | Not checked: no site built | OK on the link |
| Gelateria Romantika | Day 1 | Food | Maps | Not checked: no site built | OK on the link |
| Slovenska hiša | Day 1 | Food | Maps | Not checked: no site built | OK on the link |
| Gornji trg and Stari trg | Day 1 | Featured | Maps | Not checked: no site built | OK on the link |
| June in Ljubljana open-air evenings | Day 1 | Mini | Maps | Not checked: no site built | OK on the link |
| Slovene Ethnographic Museum | Day 1 | Mini | Maps | Not checked: no site built | OK on the link |
| Ljubljana Castle | Day 2 | Featured | Maps | Not checked: no site built | OK on the link |
| Gostilna na Gradu | Day 2 | Food | Maps | Not checked: no site built | OK on the link |
| Čokl | Day 2 | Food | Maps | Not checked: no site built | OK on the link |
| Open Kitchen | Day 2 | Food | Maps | Not checked: no site built | OK on the link |
| Ljubljančanka | Day 2 | Food | Maps | Not checked: no site built | OK on the link |
| Šuklje Wine Bar | Day 2 | Night | Maps | Not checked: no site built | OK on the link |
| City Museum of Ljubljana | Day 2 | Mini | Maps | Not checked: no site built | OK on the link |
| Krakovo and Trnovo garden streets | Day 2 | Mini | Maps | Not checked: no site built | OK on the link |
| Plečnik House | Day 2 | Mini | Maps | Not checked: no site built | OK on the link |
| Tivoli Park | Day 3 | Featured | Maps | Not checked: no site built | OK on the link |
| Landerik | Day 3 | Food | Maps | Not checked: no site built | OK on the link |
| Central Market | Day 3 | Featured | Maps | Not checked: no site built | OK on the link |
| Wooden electric boat on the Ljubljanica | Day 3 | Featured | Maps | Not checked: no site built | OK on the link |
| Pop's Pizza | Day 3 | Food | Maps | Not checked: no site built | OK on the link |
| National Gallery of Slovenia | Day 3 | Mini | Maps | Not checked: no site built | OK on the link |
| Šmarna gora | Day 3 | Mini | Maps | Not checked: no site built | OK on the link |
| National and University Library | Day 3 | Mini | Maps | Not checked: no site built | OK on the link |
| Grajska plaža | Day 4 | Food | Maps | Not checked: no site built | OK on the link |
| Bled Castle | Day 4 | Featured | Maps | Not checked: no site built | OK on the link |
| Spa Park | Day 4 | Featured | Maps | Not checked: no site built | OK on the link |
| Sunday antiques market | Day 4 | Mini | Maps | Not checked: no site built | OK on the link |
| Bled Castle Restaurant | Day 4 | Mini | Maps | Not checked: no site built | OK on the link |
| Lake Bohinj panoramic boat | Day 5 | Featured | Maps | Not checked: no site built | OK on the link |
| Koča pri Savici | Day 5 | Food | Maps | Not checked: no site built | OK on the link |
| Zadnji Vogel pasture | Day 5 | Featured | Maps | Not checked: no site built | OK on the link |
| Rowing boat on Lake Bled | Day 5 | Featured | Maps | Not checked: no site built | OK on the link |
| Pizzeria Rustika | Day 5 | Food | Maps | Not checked: no site built | OK on the link |
| Triglav National Park Centre | Day 5 | Mini | Maps | Not checked: no site built | OK on the link |
| Hotel Jezero café | Day 5 | Mini | Maps | Not checked: no site built | OK on the link |
| Savica waterfall | Day 5 | Mini | Maps | Not checked: no site built | OK on the link |
| Slovenian Alpine Museum | Day 5 | Mini | Maps | Not checked: no site built | OK on the link |
| Tavči Kuhna | Day 5 | Food | Maps | Not checked: no site built | OK on the link |
| Castle Lido | Day 6 | Featured | Maps | Not checked: no site built | OK on the link |
| Orlove glave | Day 6 | Featured | Maps | Not checked: no site built | OK on the link |
| Pekarna Planika | Day 6 | Food | Maps | Not checked: no site built | OK on the link |
| Spa Park | Day 6 | Featured | Maps | Not checked: no site built | OK on the link |
| Restavracija Murka | Day 6 | Food | Maps | Not checked: no site built | OK on the link |
| Centralna postaja | Day 6 | Food | Maps | Not checked: no site built | OK on the link |
| Triglavska roža information centre | Day 6 | Mini | Maps | Not checked: no site built | OK on the link |
| Rjava skala viewpoint | Day 6 | Mini | Maps | Not checked: no site built | OK on the link |
| Goreljek peat bog | Day 6 | Mini | Maps | Not checked: no site built | OK on the link |
| Živa Wellness pools | Day 6 | Mini | Maps | Not checked: no site built | OK on the link |
| Bled Island by pletna | Day 7 | Featured | Maps | Not checked: no site built | OK on the link |
| Old Cellar Bled · Lake View | Day 7 | Food | Maps | Not checked: no site built | OK on the link |
| Kavarna Park | Day 7 | Food | Maps | Not checked: no site built | OK on the link |
| The Oldest Bled Cellar | Day 7 | Food | Maps | Not checked: no site built | OK on the link |
| Vila Bled restaurant | Day 7 | Mini | Maps | Not checked: no site built | OK on the link |
| Mala Osojnica viewpoint | Day 7 | Mini | Maps | Not checked: no site built | OK on the link |
| Ambrožič beekeepers | Day 7 | Mini | Maps | Not checked: no site built | OK on the link |
| Vintgar Gorge | Day 8 | Featured | Maps | Not checked: no site built | OK on the link |
| Lake Bled shore path | Day 8 | Featured | Maps | Not checked: no site built | OK on the link |
| Blejska hiša | Day 8 | Food | Maps | Not checked: no site built | OK on the link |
| SOS Market | Day 8 | Food | Maps | Not checked: no site built | OK on the link |
| Belvedere pavilion | Day 8 | Featured | Maps | Not checked: no site built | OK on the link |
| Oštarija Peglez'n | Day 8 | Food | Maps | Not checked: no site built | OK on the link |
| Museum of Apiculture | Day 8 | Mini | Maps | Not checked: no site built | OK on the link |
| Stara Fužina and the Mostnica gorge | Day 8 | Mini | Maps | Not checked: no site built | OK on the link |
| Straža chairlift and toboggan | Day 8 | Mini | Maps | Not checked: no site built | OK on the link |
| Bled south-shore guesthouse | Day 9 | Food | Maps | Not checked: no site built | OK on the link |
| Lake Bled shore path | Day 9 | Featured | Maps | Not checked: no site built | OK on the link |
| Hotel Starkl restaurant | Day 9 | Mini | Maps | Not checked: no site built | OK on the link |
| Tavči Kuhna | Day 9 | Mini | Maps | Not checked: no site built | OK on the link |

---

### Reservation Status

| Venue | Scheduled Day | Reservation Type | Window Status | Action Required |
|-------|--------------|-----------------|--------------|----------------|
| Vogel hut | Day 5 | Required | Closed: no booking while the cable car is shut | Decide by Thu, Apr 15, 2027 |
| Vintgar Gorge | Day 8 | Required, timed slot | Not open yet: 2027 slots not on sale | Book when June opens, by Thu, Jun 3, 2027 |
| Gostilna na Gradu | Day 2 | Required | No window published | Book by Fri, Jun 4, 2027 |
| Landerik | Day 3 | Recommended at lunch | No window published | Book by Sat, Jun 5, 2027; ask for the wider vegetarian choice |
| Grajska plaža | Day 4 | Recommended | No window published | Book by Sun, Jun 6, 2027 |
| Restavracija Murka | Day 6 | Recommended | No window published | Book by Tue, Jun 8, 2027 |
| Ljubljančanka | Day 2 | Recommended | No window published | Book by Wed, Jun 9, 2027 |
| Šuklje Wine Bar | Day 2 | Recommended, outside table | No window published | Ask by Wed, Jun 9, 2027 |
| Old Cellar Bled · Lake View | Day 7 | Recommended at lunch | No window published; few seats | Book by Wed, Jun 9, 2027 |
| Blejska hiša | Day 8 | Recommended | No window published | Book by Thu, Jun 10, 2027, the arrival day |
| Wooden electric boat on the Ljubljanica | Day 3 | Recommended | Not open yet: June times not confirmed | Book by Fri, Jun 11, 2027 |
| Pop's Pizza | Day 3 | Recommended | No window published | Book by Fri, Jun 11, 2027 |
| Lake Bohinj panoramic boat | Day 5 | Recommended | Not open yet: 2027 timetable not published | Book by Sun, Jun 13, 2027 |
| The Oldest Bled Cellar | Day 7 | Recommended | No window published | Book by Mon, Jun 14, 2027; confirm the vegetarian mains |
| Oštarija Peglez'n | Day 8 | Recommended | No window published | Book by Tue, Jun 15, 2027 |
| Hire car | Days 4–9 | Required | Not booked | Book by Mon, Mar 15, 2027 |
| Airport transfers | Days 1 and 4 | Required | Not booked | Book by Thu, May 27 and Sun, May 30, 2027 |

- **Booking feasibility at the horizon:** 0 inside their own horizon, of which 0 past a declared deadline

The trip starts in 168 days. The longest lead time on the checklist is 60 days, for the hut, which is 172 days away. All 15 rows carry a lead time and a deadline that agree with each other and with the calendar.

---

### Status Integrity Report

- **Event status read:** present

Protected-event check — v2 compared with v1. No earlier status file is kept, so this rests on the two itineraries and `outputs/change-summary.md`, whose latest entry adds one event and changes no other.

| Event | Status | Named in change? | Changed this pass? | Verdict |
|-------|--------|------------------|--------------------|---------|
| Ljubljana old-town guesthouse | locked | no | no | OK: unchanged |
| Bled north-shore apartment | locked | no | no | OK: unchanged |
| Bled south-shore guesthouse | locked | no | no | OK: unchanged |

Needs-booking vs. status — the 23 rows that need a booking are listed. The other 50 rows need none, and none of them is on the checklist.

| Event | Status | Requires booking? | Needs booking (expected) | On booking checklist? | Verdict |
|-------|--------|-------------------|--------------------------|-----------------------|---------|
| Ljubljana old-town guesthouse | locked | yes | no | no | OK |
| Bled north-shore apartment | locked | yes | no | no | OK |
| Bled south-shore guesthouse | locked | yes | no | no | OK |
| Vogel hut | planned | yes | yes | yes | OK |
| Gostilna na Gradu, Day 2 | planned | yes | yes | yes | OK |
| Ljubljančanka, Day 2 | planned | yes | yes | yes | OK |
| Šuklje Wine Bar, Day 2 | planned | yes | yes | yes | OK |
| Plečnik House, Day 2 | option | yes | no | no | OK |
| Landerik, Day 3 | planned | yes | yes | yes | OK |
| Wooden electric boat on the Ljubljanica, Day 3 | planned | yes | yes | yes | OK |
| Pop's Pizza, Day 3 | planned | yes | yes | yes | OK |
| Grajska plaža, Day 4 | planned | yes | yes | yes | OK |
| Bled Castle Restaurant, Day 4 | option | yes | no | no | OK |
| Lake Bohinj panoramic boat, Day 5 | planned | yes | yes | yes | OK |
| Restavracija Murka, Day 6 | planned | yes | yes | yes | OK |
| Živa Wellness pools, Day 6 | option | yes | no | no | OK |
| Old Cellar Bled · Lake View, Day 7 | planned | yes | yes | yes | OK |
| The Oldest Bled Cellar, Day 7 | planned | yes | yes | yes | OK |
| Vila Bled restaurant, Day 7 | option | yes | no | no | OK |
| Ambrožič beekeepers, Day 7 | option | yes | no | no | OK |
| Vintgar Gorge, Day 8 | planned | yes | yes | yes | OK |
| Blejska hiša, Day 8 | planned | yes | yes | yes | OK |
| Oštarija Peglez'n, Day 8 | planned | yes | yes | yes | OK |

- **One status per event:** confirmed — 73 rows, 73 different events: 3 locked, 43 planned, 27 option
- **Status ↔ matrix agreement:** confirmed — all 27 `option` rows show as Alt or B, and none is an anchor
- **"All events locked" determinable:** Yes — 15 planned-needs-booking remain

---

### Satisfaction Metrics Report

> Reported (not scored) to `outputs/satisfaction-metrics.md`. pass/fail and
> covered/not are determinable from the plan; balance-signal scoring is left to
> design. Needs-compliance must agree with the Constraint Compliance audit above.

**Needs-compliance — pass/fail, per need × per applicable day**

| Traveler | Need (category) | Applicable days | Per-day verdict | Overall |
|----------|-----------------|-----------------|-----------------|---------|
| Sam | Vegetarian meals (Dietary-health) | D1–D9 (assumed window) | D1 pass · D2 pass · D3 pass · D4 pass · D5 pass · D6 pass · D7 pass · D8 pass · D9 pass | pass |

Day 5 passes at the hut, on the storm plan and on the no-hut option alike; N16 gives the reading behind that grade. The scheduling framework lists nobody as absent on any day, which agrees with grading all nine days. Three travelers have no row, and that is not a pass. Jordan's preference for short walks has no hard constraint to grade it against (W11). Alex and Robin have no profile (W10).

**Desire-coverage — covered / not, per traveler × per desire**

| Traveler | Desire | Priority tier | Per-day coverage | Covered? |
|----------|--------|---------------|------------------|----------|

No desire is on file for anyone, so the table has no rows. That means unknown, not covered.

**Balance signals — named; scoring left to design**

| Balance dimension | Granularity | Value |
|-------------------|-------------|-------|
| Group-equity | per trip | (left to design) |
| Experience axis — creativity | per trip | (left to design) |
| Experience axis — fun | per trip | (left to design) |
| Experience axis — excitement | per trip | (left to design) |
| Experience axis — newness | per trip | (left to design) |
| Rest-recovery balance | per trip | (left to design) |
| Meal-variety concentration | per day | (left to design) |

- **Needs-compliance → constraint-compliance agreement (forward only):** confirmed — there is no needs-compliance `fail` and no constraint Critical

---

### Nightlife Coverage Report

> Per applicable night only — a night with no present nightlife desire and no
> natural occasion is not applicable and is never a gap. Warning and Note only;
> nothing here blocks finalization.

| Night | Date / weekday | Applicable? | What made it applicable | Block content | Verdict |
|-------|----------------|-------------|-------------------------|---------------|---------|
| Day 1 | 2027-06-10, Thu | no | — | no-nightlife note (whole group) | `n/a` |
| Day 2 | 2027-06-11, Fri | yes | weekend night | 1 entry: Šuklje Wine Bar (whole group) | `covered` |
| Day 3 | 2027-06-12, Sat | yes | weekend night | no-nightlife note (whole group) | `declined` |
| Day 4 | 2027-06-13, Sun | no | — | no-nightlife note (whole group) | `n/a` |
| Day 5 | 2027-06-14, Mon | no | — | 2 no-nightlife notes (Robin and Sam / Alex and Jordan) | `n/a` |
| Day 6 | 2027-06-15, Tue | no | — | no-nightlife note (whole group) | `n/a` |
| Day 7 | 2027-06-16, Wed | no | — | no-nightlife note (whole group) | `n/a` |
| Day 8 | 2027-06-17, Thu | no | — | no-nightlife note (whole group) | `n/a` |
| Day 9 | 2027-06-18, Fri | yes | weekend night | no-nightlife note (whole group) | `declined` |

- **Applicable nights:** 3 of 9
- **Verdicts:** 1 `covered` · 2 `declined` · 0 `gap` · 0 `contradiction` · 6 `n/a`
- **Gate basis:** All four travelers were read for the desire limb, and none has a desire on file. All four are present on every day (assumed window). Friday and Saturday were read as weekend nights. Day 9 counts by date, although the group flies home at 4:40 PM. The trip file has no calendar of events, so no calendar occasion could apply.
- **Nightlife list read:** full menu, 10 entries

---

### Price Flags

The ranges are this audit's estimates, not quotes. Prices in the plan were not changed.

| Venue | Listed Price | Source Age | Likely Current Range | Action |
|-------|-------------|-----------|---------------------|--------|
| Bled Castle | €19 | January 2025, over 12 months | €19–22 | Check blejski-grad.si |
| Belvedere pavilion | €9 for a cream slice | August 2024, over 12 months | €9–12 | Check brdo.si once it reopens |
| Rowing boat on Lake Bled | €12–30 an hour | 2025–26; sources disagree | €25–30, on the newest guide | Carry €30 in cash |
| National Gallery of Slovenia (bailout) | €8–10 | 2025–26 guides, not confirmed | €8–12 | Check ng-slo.si |
| Slovene Ethnographic Museum (alternative) | €4.50 | Undated page | €4.50–8 | Check etno-muzej.si |
| Šuklje Wine Bar | €5–9 a glass | A guide, not a menu | €5–10 | Ask when booking the table |
| Vintgar Gorge | €15 | 2026; the operator's pages disagree | €15–18 | Check vintgar.si when 2027 opens |
| Ljubljana Castle | €15–19 | 2026 guides, not the castle's page | €15–21 | Check ljubljanskigrad.si |
| Vogel cable car | €24 one way, €32 return | 2026 | Unknown after the works | Check vogel.si on reopening |
| Savica waterfall parking (alternative) | €7 or €2 | 2026; two pages disagree | €7 | Check promet.bohinj.si |
| The Oldest Bled Cellar | No price | Menu of May 2025, over 12 months | Not estimated | Ask when booking |
| SOS Market | No price | May 2025, over 12 months | Not estimated | None needed |

---

### Travel Restrictions & Advisories

No passport country is on file for any traveler, so none of this can be applied to a named person yet (W9). The trip file and its research carry no entry rules, so there is nothing earlier to compare it with.

**If a traveler holds a UK passport** (gov.uk, last updated Dec 18, 2026, read Dec 24, 2026):

- **Visa:** none for up to 90 days in any 180-day period in the Schengen area.
- **Passport validity:** issued less than 10 years before arrival, and valid for at least 3 months after leaving the Schengen area.
- **Entry/Exit System:** in force. A first visit may mean registering fingerprints and a photo at the border, free of charge. Allow longer at passport control on Day 1 and Day 9; the plan's 30–45 minutes on arrival could run short at a busy time.
- **ETIAS:** not known to be in operation. The EU's own page could not be read. News reports quoting the European Commission (imidaily.com, traveltomorrow.com) put the launch in April to June 2027, with at least six months when applying is optional. On that timetable it would not be compulsory in June 2027. Check travel-europe.europa.eu in May 2027.
- **Safety and health:** gov.uk gives no warning against travel to Slovenia. It names tick bites, including tick-borne encephalitis, poor air quality in places, and altitude sickness. It asks travelers to check vaccines at least 8 weeks ahead, which is by Thu, Apr 15, 2027. Ticks matter most for the gorge trail, the pasture and the peat bog.

**Other passports:** not looked up.

---

### Local Happenings During Travel Dates

- **Thu, Jun 10** — June in Ljubljana, dates not published (Jun 8–21 in 2026) — a possible free evening for Day 1 — check visitljubljana.com in May 2027.
- **Fri, Jun 11** — Franja time trial, Ljubljana to Domžale and back, 5:00 PM — roads to the north-east; the group is on foot in the old town — none.
- **Sat, Jun 12** — Franja side events: a mountain-bike ride from 7:00 AM, a road ride at 8:00 AM and a family ride at 4:00 PM — possible delays for Robin and Sam's bus if they choose Šmarna gora — check franja.org.
- **Sun, Jun 13** — Marathon Franja, starts at 9:00 and 10:30 AM — the transfer to the airport leaves between them — see W8.
- **About Jun 11–20** — Bled International Regatta, date not published — crowds and tight parking on the lakeshore — see N6.
- **Spring 2027 onward** — Bled southern bypass, next phase planned but not permitted yet — possible delays on the south side of Bled — see N7.
- **Until about summer 2027** — Pot Ovinki, Ljubljana Castle, closed — the other paths were open in December — see N8.
- **Outside the dates, no effect found:** European Rowing Championships in Bled, May 28–30, 2027; a running event at Lake Bohinj, Jun 5–6, 2027; Statehood Day, Fri, Jun 25, 2027.

---

### Hub Agent Remediation Instructions

> Prioritized action list for the hub agent's remediation pass. A finding of a
> value a `field` row of `reference/data-architecture.md` § 5.6 labels — here and in
> its **[C<n>]** entry above — is located by artifact, day and line, and never quotes
> the value.

No Critical is open, so nothing here has to be fixed before the plan is finalized.

1. **W2, Day 3:** Move the Central Market visit to before 2:00 PM, or have Sam's bread and cheese bought at SOS Market in Bled. If SOS Market is used, mark its second appearance as intended in the venue matrix, and add its event row. This is a small edit that protects the Day 5 fix.
2. **W5, Day 5:** Add the second condition, vegetarian meals confirmed in writing, to the hut rows in `outputs/event-status.md` and `outputs/links-reference.md`. Leave the checklist rule and the decision date as they are. Booking on packed food alone is a choice for the group; if it is offered, put it under OPEN DECISIONS.
3. **W6:** This stays under **OPEN DECISIONS**, where it already is. Do not change the days.
4. **W7:** Request `/trip research transport` for the untimed legs, Day 5 first.
5. **W1, W3, W4, W8, W9, W10, W11, W12:** The plan already carries these. Accept them as known risks, with the dates it gives.
6. **N16 and N17, if there is time:** Add a cool bag to Day 5, and add "call first" to the storm-night dinner.
7. **N2:** Tell the trip owner that the Vintgar row in the trip file's day-trip table is wrong.
8. **N10:** Leave the three research files to their own agents; the missing keys do not block this plan.

---

### Validation Metadata

- **Validated:** carried in frontmatter as `generated`; not restated here.
- **Itinerary version audited:** v2, all nine days
- **Since the last report, on v1:** C1 (Sam's supper), W2 (storm-night dinner) and W5 (Belvedere's record) are resolved. W2 and W5 now name two new findings.
- **Items confirmed clean:** 9 of 25 checks — holiday closures, profile privacy, status integrity, location links (links only), experiential arc, nightlife, anchor cap, status presence, booking feasibility. Twelve checks have findings, and four did not run or had nothing to check.
- **Read again for this report, Dec 24, 2026:** vogel.si, visitljubljana.com (market hours), tavci-kuhna.si, brdo.si, franja.org and gov.uk. The regatta, the bypass, ETIAS, the HappyCow hours, Julija and Oštarija Peglez'n were checked through search results only. Everything else, including opening times, prices, the 2024 and 2025 regatta dates and the Lake Bohinj run, comes from the trip's research or the last report and was not read again.
- **Items requiring human verification:**
  - Whether the Vogel hut will serve vegetarian meals, and whether packed food may be eaten indoors
  - The Vogel cable car's reopening date (vogel.si)
  - Whether Sam eats cheese made with animal rennet
  - Each traveler's passport country and expiry date
  - Jordan's walking limit; Alex's and Robin's needs
  - June 2027 times for the Lake Bohinj boat, the river boat and the coach from Vogel
  - Tavči Kuhna's Monday closing time
  - June 2027 hours for the 17 placements marked Unconfirmed
  - The 2027 Franja closure notice and the Bled regatta date
  - Map links on the finished cards, once a site is built
