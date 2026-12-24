---
artifact: outputs/scheduling-framework.md
schema-version: 1
trip: three-stay-demo
writer: scheduling
lifecycle: accumulate-append
provenance: researched
publish: internal
generated: 2026-12-23
---

# Scheduling Framework — Slovenia, June 2027

Web sources were checked on Dec 23, 2026, and give 2026 hours unless a line says otherwise. "Stay A" is the Ljubljana guesthouse, "Stay B" the Bled north-shore apartment, "Stay C" the Bled south-shore guesthouse and "Stay D" the Vogel hut (Robin and Sam, one night). The trip file gives no street for the two Bled stays, so walks there are measured from the Castle Lido (Stay B) and from Mlino (Stay C).

The places named below mark a type of slot. The activities and food research fills the slots, and the hub chooses. No restaurant is chosen here except where one serves as a bailout.

The trip file has no Events & Calendar section and no Weather Context section, so the weather and closure notes here come from this run's own research.

### Destination Scheduling Profile

The trip has two bases that work differently: Ljubljana's old town, done on foot, and Bled, where the hire car reaches Lake Bohinj or the Vintgar gorge in 50 minutes from Stay B. The days are shaped less by sights than by two changes of lodging (Sun, Jun 13 and Wed, Jun 16), a hut night that splits the group (Mon, Jun 14) and a 12:45 PM departure on Fri, Jun 18. June is mild and wet rather than hot, averaging 26°C by day and about 10 rain days in Ljubljana, and 23°C and about 14 rain days near Bled, with some afternoon thunderstorms, so the main thing usually goes in the morning. Kitchens rarely start before noon, dinner runs from about 7 PM, and most shops and the Ljubljana market close on Sunday, the day the group reaches a self-catering apartment. The two main risks are the Vogel cable car, which is closed with no reopening date, and the gorge, a 5.7 km one-way circuit that does not fit Jordan's short walks.

**Stay to suggest:** none. Only one day (Mon, Jun 14) is anchored at Lake Bohinj, so no other stay would bring two days' anchors more than 30 minutes nearer. Stay B and Stay C are 25 minutes apart, so that move shortens no journey enough to count either. The nights stay as the trip file has them.

**One change from what the trip file expected:** it chose Stay B to cut the drive to both Bohinj and the gorge. This framework puts the gorge on Thu, Jun 17, from Stay C, because Robin and Sam's hut night takes the Tuesday morning. The gorge is 5 minutes farther each way from Stay C.

| Zone | From the stay (transport brief) | Pairs with |
|---|---|---|
| Ljubljana old town, market and castle | Stay A: market 5 min, castle 20 min | Ljubljana west and south |
| Ljubljana west and south (Tivoli, Špica) | Stay A: Tivoli 15 min, Špica 25 min | Old town |
| Bled north shore and castle | Stay B: castle 15 min by car; Castle Lido on the same shore | Nothing else needed |
| Bled south shore, Mlino and the island | Stay C: on the same shore | Bled center, 15 min by car |
| Lake Bohinj and Vogel | Stay B 50 min, Stay C 45 min | The hut night |
| Vintgar gorge | Stay B 50 min, Stay C 55 min | Nothing: at least three hours on site |

### Jet Lag & Travel Fatigue Model

**Delta:** +1 hour, eastbound (BST to CEST). It covers Alex, Jordan, Robin and Sam. Each one's timezone delta in `outputs/traveler-presence.md` reads "the trip-level delta (assumed)", so everything below is assumed too.

One hour needs no recovery window. What tires the group is the early start for a 9:05 AM flight from Gatwick, not the clock.

- **Day 1, Thu, Jun 10:** short of sleep from the early start, flat by mid-afternoon. Implication: nothing booked or ticketed, one short level walk, dinner at 7:00 PM.
- **Day 2, Fri, Jun 11:** 8:00 AM feels like 7:00 AM. Implication: leave the guesthouse at 10:00 AM, not before.
- **Day 3, Sat, Jun 12:** adjusted. Implication: full capacity, but keep the evening light because Sunday is a moving day.
- **Day 4, Sun, Jun 13:** adjusted. Implication: the limit today is bags and driving, so nothing demanding before 3:00 PM.
- **Later:** the tiredness that matters most is Robin and Sam's on Tue, Jun 15, after leaving the hut at about 4:20 AM for the sunrise walk. Tuesday is paced for them.
- **Going home:** one hour westbound. No effect on the plan.

### Hard Constraint Schedule Impact

**Vegetarian meals (Sam, severity High)**
- **How it shapes the daily structure:** every group lunch and dinner needs one vegetarian main on the menu, checked before the place is proposed. A meal slot is not filled until its vegetarian main is named.
- **Specific time blocks affected:** the long lunch (12:30–2:30 PM) and dinner (7:00–8:30 PM), every day. Sam is at the destination on all nine days (assumed), so it applies Thu, Jun 10 through Fri, Jun 18.
- **Days of highest impact:**
  - Mon, Jun 14 and Tue, Jun 15: the hut is the only kitchen on the mountain, so Sam has no fallback at dinner or breakfast.
  - Fri, Jun 11: the Open Kitchen food stalls may change from week to week, so the vegetarian main has to be confirmed shortly before.
  - Thu, Jun 10: lunch comes at about 2:15 PM after a flight, when a tired group takes the first free table.
  - Fri, Jun 18: a short lunch before the airport.
- **Built-in mitigation:** book the hut only if it confirms a vegetarian dinner and breakfast. Name a sit-down backup for Friday's stalls. Choose Thursday's arrival lunch before the trip. Buy Friday's picnic, with Sam's part named, on Thu, Jun 17.

**Not a hard constraint on file: Jordan's short walks.** The traveler model lists this as a need with no governing constraint, and nobody has said what "short" means. Until Jordan confirms, this framework keeps Jordan's walks level and to about 15 minutes at a stretch. That figure is an assumption, taken from the transport brief's advice on when to take a taxi in Ljubljana. It shapes four days:
- **Fri, Jun 11:** funicular up to the castle, not the climb.
- **Sat, Jun 12:** no walk to Špica, 25 minutes each way.
- **Wed, Jun 16:** 99 steps from the landing on Bled Island. Jordan should know before boarding.
- **Thu, Jun 17:** the gorge. The trip file calls it "a flat boardwalk that suits all four". The operator describes a one-way 5.7 km circuit of at least three hours, and advises people who find long walks hard to skip it. This framework follows the operator and splits the morning.

> VERIFY: with Jordan, whether short walks are a limit or a preference, and how many minutes is comfortable. If 5.7 km is fine, the gorge becomes a whole-group anchor and Thursday's split goes away.

### Group Energy Arc

- **Day 1, Thu, Jun 10 — Low.** Rationale: early start, a passport queue of unknown length, room not ready until 3:00 PM. Day type: arrival. Appropriate: a late lunch and a short level walk by the river. Avoid: timed tickets, climbs.
- **Day 2, Fri, Jun 11 — Medium.** Rationale: first rested morning, everything close to the door. Day type: wander. Appropriate: one cultural sight in the morning, food stalls at lunch. Avoid: a second ticketed sight in the afternoon.
- **Day 3, Sat, Jun 12 — Low.** Rationale: a deliberately light day before the heaviest bag day. Day type: wander. Appropriate: park, river, groceries, packing. Avoid: a late night.
- **Day 4, Sun, Jun 13 — Medium.** Rationale: 130 minutes of transfer, car collection and driving, with the bags handled twice. Day type: wander, on a change of lodging. Appropriate: long lunch, then one short sight after 3:00 PM. Avoid: anything demanding before 3:00 PM, and any errand in Ljubljana on race day.
- **Day 5, Mon, Jun 14 — High.** Rationale: the longest day out, with the hut transfer at the end of it. Day type: day trip. Appropriate: one seated outing on the water and one long lunch. Avoid: a lakeside hike for Robin and Sam before the hut.
- **Day 6, Tue, Jun 15 — Low.** Rationale: Robin and Sam have been up since about 4:00 AM. Day type: recovery. Appropriate: lunch, a swim, sitting by the lake. Avoid: any drive, any second walk, a late dinner.
- **Day 7, Wed, Jun 16 — Medium.** Rationale: second change of lodging, and six hours between check-out and check-in. Day type: wander, on a change of lodging. Appropriate: the boat to the island and a long lunch, all on foot from Mlino. Avoid: leaving a loaded car at a trailhead or lakeside car park.
- **Day 8, Thu, Jun 17 — High for Robin and Sam, Medium for Alex and Jordan.** Rationale: the gorge circuit for two, a gentle morning for the others, an early finish for all. Day type: intense for Robin and Sam, wander for Alex and Jordan. Appropriate: one active morning, then lunch and packing. Avoid: anything after dinner, because the group asked for an early night.
- **Day 9, Fri, Jun 18 — Low.** Rationale: loading, check-out, a drive and a flight. Day type: departure. Appropriate: breakfast, the Mlino lakefront, a picnic. Avoid: driving anywhere except the airport.

### Structural Unit Template

- **Anchor event slot:** 10:00 AM–12:30 PM. One main thing a day, outdoors or a single sight. It moves to late afternoon on Sun, Jun 13 and Tue, Jun 15.
- **Anchor meal slot:** 12:30–2:30 PM, a sit-down long lunch with a named vegetarian main. The trip file asks for a long lunch on most days; this gives one on eight of nine, with Thursday's arrival lunch shorter if passport control is slow.
- **Supporting experience slots:** 4:00–6:00 PM, time by the water. 8:30–9:30 PM, an optional short stroll; sunset is about 8:55 PM all week.
- **Recurring-desire slots:** none. No traveler has a daily desire on file, because no traveler profile has been collected.
- **Alternative axes:** price (free, or paid at about €15–25 each) and effort (seated or level, or a real walk). Every day needs one free, easy alternative and one paid or more active one. Two lake walks at no cost are one alternative, not two.
- **Bailout slot:** 2:30–5:00 PM is when storms are most likely to matter. The bailout is an indoor place in the same zone, named under each day.
- **Buffer / unscheduled window:** 2:30–4:00 PM every day, for rest at the stay. On Sun, Jun 13 it runs from the 2:00 PM check-in. On Wed, Jun 16 the room is not ready until 4:00 PM, so the buffer is spent at the lunch table.

How the unit lands on each day. No alternative is another day's anchor.

| Day | Anchor event slot | Anchor meal slot | Alternatives: free and easy / paid or more active |
|---|---|---|---|
| 1, Thu, Jun 10 | Short level riverside walk, 4:30–5:30 PM | Late lunch in the old town, about 2:15 PM | Sit on Kongresni trg / a short guided old-town walk |
| 2, Fri, Jun 11 | Ljubljana Castle by funicular | Open Kitchen stalls, or a sit-down lunch beside the market | Trnovski pristan riverside steps / Robin and Sam walk up to the castle |
| 3, Sat, Jun 12 | Tivoli's level paths in the morning, then time on or beside the river | Long lunch near Stay A | Gornji trg, the quiet end of the old town / the full riverside walk to Špica for Robin and Sam |
| 4, Sun, Jun 13 | Bled Castle by car, after 3:00 PM | Long lunch near Stay B, on foot | North-shore benches / bike or boat hire by the hour |
| 5, Mon, Jun 14 | Lake Bohinj from the water, on the panoramic boat | Long lunch at Ribčev Laz | Lakeside at Ribčev Laz / a longer shore walk for Robin and Sam |
| 6, Tue, Jun 15 | Swim or sit at the Castle Lido, after 3:30 PM | Long lunch, all four, near Stay B | Rowing promenade benches / a massage or spa hour |
| 7, Wed, Jun 16 | Boat from Mlino to Bled Island | Long lunch at Mlino | Sitting in the shade at Stay C / the shore path to Velika Zaka for Robin and Sam, 25 minutes each way |
| 8, Thu, Jun 17 | Vintgar gorge (Robin and Sam); level shore morning (Alex and Jordan) | Last long lunch together, about 1:45 PM | Šum waterfall from Blejska Dobrava, if the walk proves short / Straža chairlift and toboggan |
| 9, Fri, Jun 18 | Last half hour on the Mlino lakefront | Unhurried breakfast at Stay C, plus a picnic | Coffee at the guesthouse / none, because there is no time for a second plan |

### Daily Time Block Template

The standard full day. Days 1, 4, 5, 7, 8 and 9 bend it, and each says how.

- **Slow start, 8:00–10:00 AM.** Breakfast at the guesthouse (Stays A and C) or in the apartment (Stay B). Avoid timed bookings before 10:00 AM, except the gorge slot on Thu, Jun 17. No bailout needed.
- **Main thing, 10:00 AM–12:30 PM.** The day's anchor event. Best light and lowest storm risk. Avoid stacking two sights. Bailout applies when the block runs outdoors into the afternoon.
- **Long lunch, 12:30–2:30 PM.** Sit-down, with a vegetarian main named in advance. Avoid arriving before noon, when most kitchens are not yet cooking. If the terrace gets wet, ask for an inside table when booking. No other bailout needed.
- **Quiet time, 2:30–4:00 PM.** Rest at the stay. Avoid filling it. It is the buffer for a late lunch, a slow road or a storm. No bailout needed.
- **By the water, 4:00–6:00 PM.** Swimming, sitting, a short level walk. Avoid long shore walks for Jordan. Bailout applies.
- **Dinner, 7:00–8:30 PM.** Within about 15 level minutes of the stay, or by car with one driver not drinking. Avoid places with no vegetarian main. On Thu, Jun 17 it starts at 6:30 PM. No bailout needed.
- **Wind-down, after 8:30 PM.** Optional stroll at sunset. Fri, Jun 11 and Sat, Jun 12 are the weekend nights; a night out is an extra and never replaces the day's main thing. Avoid it on Sat, Jun 12 (moving day follows) and Thu, Jun 17 (flight follows). No bailout needed: skip it in rain.

### Day-by-Day Framework

All four travelers' windows read `UNKNOWN` in `outputs/traveler-presence.md`, so everyone's presence is inherited from the trip dates and marked (assumed). No one has availability limits on file.

**Day 1 — June 10, 2027 — Thursday**

```artifact-entry
day: 2027-06-10
```

- Energy level: Low
- Recommended geographic zone(s): Ljubljana old town
- Day type: arrival
- Fixed time constraints on this day:
  - 12:20 PM: flight lands. Book the driver for 1:15 PM.
  - About 2:00 PM: at Stay A. The room is not ready, so the cases go into its luggage store.
  - 3:00 PM: check-in at Stay A.
  - The night is at Stay A.
- Present today: all travelers — Alex, Jordan, Robin and Sam (assumed)
- Absent today: none
- Recurring desires today: none
- Anchor outside a window: none
- Group split required: No
- Bailout required: No — the only outdoor block is about an hour. If it rains, skip it.
- Advance reservation flag: Yes — the airport transfer, with four people and four large cases stated. Choose the lunch place before the trip so the vegetarian main is known.
- Closure watch: kitchens that stop between lunch and dinner. Lunch falls at about 2:15 PM, or nearer 3:00 PM if passport control is slow.

**Day 2 — June 11, 2027 — Friday**

```artifact-entry
day: 2027-06-11
```

- Energy level: Medium
- Recommended geographic zone(s): Ljubljana old town, market and castle
- Day type: wander
- Fixed time constraints on this day: none. The day starts and ends at Stay A.
- Present today: all travelers — Alex, Jordan, Robin and Sam (assumed)
- Absent today: none
- Recurring desires today: none
- Anchor outside a window: none
- Group split required: No. Robin and Sam may walk up to the castle, about 20 minutes, while Alex and Jordan take the funicular from Krekov trg. All four meet at the top station, so no separate track is needed.
- Bailout required: Yes — castle and food stalls together run from about 10:20 AM to 2:15 PM, mostly outdoors. Go to the **City Museum of Ljubljana, Gosposka ulica 15**, about 830 m from the market (11 minutes on the map at a solo pace). Open Tuesday to Sunday, 10 AM–6 PM (mgml.si). Air conditioning: one travel guide says yes; the museum's own page does not say.
- Advance reservation flag: No for the castle. Yes for the backup lunch table, because the stalls stay away in bad weather.
- Closure watch: the Open Kitchen runs on fair-weather Fridays only, 10 AM–9 PM in 2026 (visitljubljana.com). Its 2027 season is not published.

**Day 3 — June 12, 2027 — Saturday**

```artifact-entry
day: 2027-06-12
```

- Energy level: Low
- Recommended geographic zone(s): Ljubljana west (Tivoli), then the old-town riverside
- Day type: wander
- Fixed time constraints on this day: groceries for Stay B before the market closes at 4:00 PM, because most shops are shut on Sunday. Bags packed tonight for a 10:00 AM departure. The day starts and ends at Stay A.
- Present today: all travelers — Alex, Jordan, Robin and Sam (assumed)
- Absent today: none
- Recurring desires today: none
- Anchor outside a window: none
- Group split required: No. In Tivoli, Robin and Sam can take the longer paths while Alex and Jordan stay on the level ones. Meet back at the east edge at noon.
- Bailout required: Yes — park and river together pass three hours outdoors. Go to the **National Gallery, Prešernova cesta 24**, about 400 m from Tivoli's east edge (4 minutes on the map at a solo pace), or about 920 m from the old town. Open Saturday 10 AM–6 PM (museums.si). Air conditioning: yes; the gallery's own site says its system serves the exhibition halls.
- Advance reservation flag: Yes — a Saturday lunch table for four, with a vegetarian main confirmed.
- Closure watch: the open-air market closes at 4 PM and does not open on Sunday. The Marathon Franja is on Sunday, so check franja.org for any set-up or side event that closes streets on Saturday.

**Day 4 — June 13, 2027 — Sunday**

```artifact-entry
day: 2027-06-13
```

- Energy level: Medium
- Recommended geographic zone(s): Bled north shore and castle
- Day type: wander, on a change of lodging
- Fixed time constraints on this day:
  - **Check-out, Stay A:** leave at 10:00 AM (the limit is 11:00 AM). On race day this falls between the marathon starts and before the city closures seen in 2026.
  - **Journey, Stay A to Stay B:** 130 minutes by transfer to the airport, hire car, then the drive. Arrival about 12:10 PM.
  - **Check-in, Stay B:** 2:00 PM. Lunch comes first, on foot, with the cases locked in the trunk if Stay B lets the group park from noon.
- Present today: all travelers — Alex, Jordan, Robin and Sam (assumed)
- Absent today: none
- Recurring desires today: none
- Anchor outside a window: none
- Group split required: No
- Bailout required: No — the outdoor block is under three hours, and the castle has its own indoor museum. It is open 8 AM–8 PM, April to October (blejski-grad.si), so a visit at 4:00 PM can slide to 5:30 PM around a storm.
- Advance reservation flag: Yes — the hire car, the 10:00 AM transfer and a Sunday lunch table in Bled.
- Closure watch: most shops, all day. The Bled International Regatta was held on Jun 13–15 in 2025 and Jun 12–14 in 2026; the 2027 dates are not published. If it falls on this weekend, expect crowds and tight parking on Stay B's shore.

**Day 5 — June 14, 2027 — Monday**

```artifact-entry
day: 2027-06-14
```

- Energy level: High
- Recommended geographic zone(s): Lake Bohinj and Vogel
- Day type: day trip
- Fixed time constraints on this day:
  - Leave Stay B at 9:15 AM to reach Ribčev Laz by about 10:05 AM, while there is parking.
  - Leave Ribčev Laz by 3:45 PM, so Robin and Sam reach the hut at about 4:45 PM. Leave by 3:15 PM if the hut is at Zadnji Vogel, which adds 30 minutes on foot.
  - **Check-in, Stay D (Robin and Sam only):** 5:00 PM. The last cable car up is at 6:00 PM on 2026 hours.
  - The night is at Stay B for Alex and Jordan, and at Stay D for Robin and Sam.
- Present today: all travelers — Alex, Jordan, Robin and Sam (assumed)
- Absent today: none. Robin and Sam are at the hut tonight, not away from the trip.
- Recurring desires today: none
- Anchor outside a window: none. The boat and the long lunch both finish before the group splits.
- Group split required: Yes — from the Vogel lower station, at about 4:15 PM, until late Tuesday morning.
  - **Robin and Sam:** cable car up, check in, dinner at the hut with Sam's vegetarian main confirmed at booking. Then the Rjava skala viewpoint, 2 minutes from the upper station, or the level pasture walk at Planina Zadnji Vogel, 33 minutes from it. Lights out by 9:30 PM. Overnight packs only.
  - **Alex and Jordan:** 45 minutes by car from the lower station to Stay B. A swim at the Castle Lido if they are back before it closes at 7 PM, then dinner within a short level walk, and the Zdraviliški park promenade at sunset. Alex and Jordan are the two drivers on file, so one stays under the alcohol limit until the car is parked.
  - **Rejoining:** Stay B, Tue, Jun 15, about 11:15 AM.
- Bailout required: Yes — the lakeside day passes three hours outdoors. Go to the café at **Hotel Jezero, Ribčev Laz 51**, about 200 m from the lakefront church (3 minutes on the map). Its café hours are not published and air conditioning is not confirmed. Second choice: the **Triglav National Park Centre, Stara Fužina 37–38**, Monday to Friday 9 AM–3 PM (bohinj.si). It is 1.5 km from the hotel, so drive. If storms stop the cable car, Robin and Sam ride back to Stay B with the others.
- Advance reservation flag: Yes — two hut bunks with dinner and breakfast, but only once vogel.si shows the cable car open. Also a lunch table at Ribčev Laz.
- Closure watch: the cable car. Restaurants, because Monday is the usual day off in resort areas. Museums, many of which close on Mondays.

**Day 6 — June 15, 2027 — Tuesday**

```artifact-entry
day: 2027-06-15
```

- Energy level: Low
- Recommended geographic zone(s): Bled north shore
- Day type: recovery
- Fixed time constraints on this day:
  - Robin and Sam: leave the hut at about 4:20 AM; sunrise is about 5:10 AM.
  - **Check-out, Stay D (Robin and Sam only):** 9:00 AM, then the cable car down and the coach.
  - About 11:15 AM: Robin and Sam reach Stay B, if the coach connects. All four sleep at Stay B tonight.
- Present today: all travelers — Alex, Jordan, Robin and Sam (assumed)
- Absent today: none
- Recurring desires today: none
- Anchor outside a window: none. The long lunch and the lake afternoon both start after everyone is back.
- Group split required: Yes — until about 11:15 AM.
  - **Robin and Sam:** Orlove glave for sunrise, about 40 minutes up, with head torches. Back for the hut breakfast at about 7:00 AM, with something vegetarian for Sam. Check out by 9:00 AM, cable car down, 6 minutes' walk to the Žičnica Vogel križišče stop, then the coach to Bled bus station and the walk to Stay B.
  - **Alex and Jordan:** late breakfast in the apartment and a load of laundry. From about 10:00 AM, the level promenade at Zdraviliški park, 6 minutes from Stay B at a solo pace, with a coffee on the way.
  - **Rejoining:** Stay B at about 11:15 AM. If the coach is missed, Alex or Jordan drives to the lower station. Settle that by message before Robin and Sam leave the hut.
- Bailout required: Yes — the lake afternoon can pass three hours. Go to the **Triglavska roža info centre, Ljubljanska cesta 27**, which has a café and an exhibition and is open daily 8 AM–6 PM in June (bled.si). It is 1.6 km from the Castle Lido, 21 minutes on foot, so take the car. Air conditioning is not stated. The apartment is the quick shelter.
- Advance reservation flag: No, beyond a lunch table for four at 12:30 PM.
- Closure watch: the Castle Lido closes in rain, and its 2027 opening date is not published. Check any Bled restaurant for a Tuesday closure.

**Day 7 — June 16, 2027 — Wednesday**

```artifact-entry
day: 2027-06-16
```

- Energy level: Medium
- Recommended geographic zone(s): Bled south shore, Mlino and the island
- Day type: wander, on a change of lodging
- Fixed time constraints on this day:
  - **Check-out, Stay B:** 10:00 AM, with the car already loaded.
  - **Journey, Stay B to Stay C:** 25 minutes by car. Arrival about 10:25 AM.
  - **Check-in, Stay C:** 4:00 PM. Until then the cases are with the guesthouse, or locked in the trunk in its parking.
- Present today: all travelers — Alex, Jordan, Robin and Sam (assumed)
- Absent today: none
- Recurring desires today: none
- Anchor outside a window: none
- Group split required: No. If Jordan would rather not climb the 99 steps on the island, Alex or another traveler stays with Jordan by the landing, or the two wait on the Mlino lakefront, 1 minute from Stay C. Allow about two hours for the outing. That is an estimate: the boats leave when full, and there is no time limit on the island.
- Bailout required: Yes — the group has no room from 10:00 AM to 4:00 PM. Go to the **Vila Bled restaurant, Cesta svobode 18**, about 600 m along the flat shore path from Mlino (6–8 minutes on the map). It has 65 indoor seats and lists vegetarian dishes (bled.si). An undated listing gives noon–3 PM and 6–10 PM. Air conditioning is not confirmed. Before noon, ask Stay C for the use of a common room. Do not plan on the Belvedere café on the same estate: it is closed until May 2027 and is up steps.
- Advance reservation flag: Yes — a lunch table at Mlino. Also ask Stay C now to hold the cases and let the car park from 10:30 AM. The island boats leave when full, so they need no booking.
- Closure watch: check any Bled restaurant for a Wednesday closure. Check bled.si for roadworks near Mlino.

**Day 8 — June 17, 2027 — Thursday**

```artifact-entry
day: 2027-06-17
```

- Energy level: High for Robin and Sam, Medium for Alex and Jordan
- Recommended geographic zone(s): Vintgar gorge in the morning (Robin and Sam), Bled south shore for everyone else and everything after
- Day type: intense for Robin and Sam, wander for Alex and Jordan
- Fixed time constraints on this day: leave Stay C at 8:15 AM for a 9:30 AM gorge slot. The brief allows 55 minutes to the entrance, and slots are strict, so this keeps 20 minutes spare. Dinner at 6:30 PM, back at the guesthouse by 8:30 PM for the early night the group asked for. The day starts and ends at Stay C.
- Present today: all travelers — Alex, Jordan, Robin and Sam (assumed)
- Absent today: none
- Recurring desires today: none
- Anchor outside a window: none
- Group split required: Yes — from the drop-off at VINTGAR LIP, soon after 8:30 AM, to about 1:15 PM.
  - **Robin and Sam:** dropped at the VINTGAR LIP car park, e-shuttle to the entrance, 9:30 AM slot. The 5.7 km circuit takes at least three hours, then the shuttle back to VINTGAR LIP by about 1:15 PM.
  - **Alex and Jordan:** drop the others and drive back to Stay C. A slow level morning on the shore path from Mlino toward Vila Bled, 6 minutes each way at a solo pace, with a coffee stop. Then pack. If the walk from Blejska Dobrava to Šum waterfall proves short enough, that is the alternative: it shows them the end of the same gorge.
  - **Rejoining:** VINTGAR LIP car park at 1:15 PM, by car. Long lunch together at about 1:45 PM.
  - **If Jordan is happy with 5.7 km:** no split, and all four take the 9:30 AM slot. The car is then a conflict for the hub to settle. VINTGAR LIP allows four hours, and this visit runs past that: from arrival before 9:00 AM to about 1:15 PM. The transport brief recommends the car. One way out is the coach from Bled Mlino and the Vintgar Shuttle, which the brief has not timed.
- Bailout required: Yes — the gorge is over three hours outdoors, and this is a gap. No indoor place was found at the gorge, and once inside, the group cannot turn back. The only cover is the shaded waiting area at the VINTGAR LIP hub, which has toilets and refreshments (vintgar.si). So decide on arrival at the car park, before Robin and Sam board the shuttle: if storms are forecast before 1:00 PM, do not go in. All four then have a coffee at the hub and go by car to the **Museum of Apiculture, Linhartov trg 1, Radovljica**, open Tuesday to Sunday 10 AM–6 PM (mro.si). It is not within walking distance, and its air conditioning is not confirmed.
- Advance reservation flag: Yes — the timed gorge slot for two, or for four if Jordan joins. Also the 1:45 PM lunch, because it is late for a sit-down meal.
- Closure watch: vintgar.si for the day's status and the 2027 hours. The Straža chairlift's June hours, if it is used.

**Day 9 — June 18, 2027 — Friday**

```artifact-entry
day: 2027-06-18
```

- Energy level: Low
- Recommended geographic zone(s): Bled south shore only
- Day type: departure
- Fixed time constraints on this day:
  - 8:30–10:00 AM: breakfast at Stay C, unhurried. This is the day's anchor meal.
  - 10:00–11:00 AM: last lakeside walk or coffee.
  - 11:00 AM: start loading the car. Two rooms take about 20 minutes.
  - **Check-out, Stay C:** 11:30 AM.
  - 11:30 AM–12:35 PM: picnic on the Mlino lakefront, bought on Thursday, with Sam's part vegetarian. Most kitchens only start at noon, too late for a sit-down lunch.
  - **12:45 PM: leave Stay C for the airport.** This is the transport brief's recommended hotel departure, and the usable day ends here.
- Present today: all travelers — Alex, Jordan, Robin and Sam (assumed)
- Absent today: none
- Recurring desires today: none
- Anchor outside a window: none
- Group split required: No
- Bailout required: No — the outdoor block, from 11:30 AM to 12:45 PM, is short, and the car is parked at Stay C.
- Advance reservation flag: No. Ask Stay C to let the loaded car stay until 12:45 PM.
- Closure watch: promet.si for the motorway. If the airline closes bag drop more than 60 minutes before the flight, leave at 12:15 PM instead.

**If the hut night does not happen.** The Vogel cable car has been closed since Sep 21, 2026, and there was no reopening date on Dec 23, 2026. Without it there is no hut, and Robin and Sam sleep at Stay B, which the group keeps that night anyway.
- **Mon, Jun 14** keeps the Bohinj boat and the long lunch. There is no split, and all four are back at Stay B for dinner.
- **Tue, Jun 15** takes the gorge morning from Thursday, with the same split and the same go/no-go. From Stay B it is 50 minutes each way, not 55.
- **Thu, Jun 17** becomes a quiet lake day, which suits the early night better.
- This is a fallback for the hub to hold, not a change to the nights in the trip file.

### Transit Cost & Routing Signal

How to read these figures:
- Every number is the door-to-door group time from `outputs/transport-brief.md`. Where the brief gives one direction, the same figure is used for the way back.
- A leg the brief does not cover has no number here, and the day's total says it is partial.
- Meal stops have no time until the hub chooses a venue. The totals leave them out.

**Day 1 — June 10, 2027 — Thursday**

```artifact-entry
day: 2027-06-10
```

- Ordered stop sequence: LJU arrivals -> Stay A (leave the cases) -> late lunch in the old town -> Stay A (check-in, 3:00 PM) -> riverside walk -> dinner -> Stay A
- Per-leg transit cost: LJU to Stay A: 45 min · every other leg is a walk inside the old town and is not in the brief
- Total transit cost: 45 min, partial
- Compared alternative ordering: LJU -> Stay A -> riverside walk -> check-in -> late lunch -> Stay A: total 45 min, partial. The same transit, but lunch slips past 3:00 PM after an early start.
- Needs guardrail: none binding on the order. Lunch still needs its vegetarian main.
- Slack allocation: no slack freed this day

**Day 2 — June 11, 2027 — Friday**

```artifact-entry
day: 2027-06-11
```

- Ordered stop sequence: Stay A -> Ljubljana Castle (funicular) -> Open Kitchen, beside the Central Market -> Stay A (rest) -> dinner -> Stay A
- Per-leg transit cost: Stay A to castle: 20 min · castle to the market: not in the brief · market to Stay A: 5 min
- Total transit cost: 25 min, partial (castle to market missing)
- Compared alternative ordering: Stay A -> Central Market -> castle -> Stay A: total 25 min, partial, with the same leg missing. A tie on transit. The recommended order wins on timing: the castle comes before the afternoon storm risk, and the stalls fall at lunchtime.
- Needs guardrail: none binding. Jordan's short walks are not a confirmed need, but they put the funicular in the sequence in place of the climb.
- Slack allocation: no slack freed this day

**Day 3 — June 12, 2027 — Saturday**

```artifact-entry
day: 2027-06-12
```

- Ordered stop sequence: Stay A -> Tivoli, east edge -> Stay A (long lunch nearby, then rest) -> riverside by the Central Market (river time and groceries) -> Stay A
- Per-leg transit cost: Stay A to Tivoli: 15 min · Tivoli to Stay A: 15 min · Stay A to the market riverside: 5 min · back to Stay A: 5 min
- Total transit cost: 40 min, all on foot. If the hub picks a river boat, its landing point is not in the brief.
- Compared alternative ordering: Stay A -> Tivoli -> Špica riverside -> Stay A: total 40 min, partial, because Tivoli to Špica is not in the brief. The real total is therefore higher, and the walk back from Špica is 25 minutes in one stretch.
- Needs guardrail: none binding. Jordan's short walks, unconfirmed, also count against Špica.
- Slack allocation: no slack freed this day

**Day 4 — June 13, 2027 — Sunday**

```artifact-entry
day: 2027-06-13
```

- Ordered stop sequence: Stay A -> LJU (collect the hire car) -> Stay B (park) -> long lunch on foot -> Stay B (check-in, 2:00 PM) -> Bled Castle by car -> Stay B
- Per-leg transit cost: Stay A to Stay B through the airport: 130 min · Stay B to castle: 15 min · castle to Stay B: 15 min
- Total transit cost: 160 min
- Compared alternative ordering: the same day with the car collected at Ljubljana railway station: 140 + 15 + 15 = total 170 min. Ten minutes more, and it means loading a car in the city on race day. Visiting the castle on the way in was also considered; the brief has no time from the airport to the castle, and it would leave a loaded car in a public car park.
- Needs guardrail: none binding
- Slack allocation: no slack freed this day

**Day 5 — June 14, 2027 — Monday**

```artifact-entry
day: 2027-06-14
```

- Ordered stop sequence: Stay B -> Ribčev Laz -> Vogel lower station -> Stay D (Robin and Sam) or Stay B (Alex and Jordan)
  - All four: Stay B -> Ribčev Laz (boat, long lunch, lakeside)
  - Robin and Sam: Ribčev Laz -> Vogel cable car -> Stay D
  - Alex and Jordan: Ribčev Laz -> Vogel lower station -> Stay B
- Per-leg transit cost: Stay B to Ribčev Laz: 50 min · Ribčev Laz to Stay D: 60 min (Robin and Sam) · Ribčev Laz to the lower station: no separate time in the brief (Alex and Jordan) · lower station to Stay B: 45 min (Alex and Jordan)
- Total transit cost: Robin and Sam 110 min. Alex and Jordan 95 min, partial.
- Compared alternative ordering: Stay B -> Ribčev Laz -> Stay B (rest) -> Stay D: total 50 + 50 + 95 = 195 min for Robin and Sam. Going straight on from the lake saves them 85 minutes.
- Needs guardrail: none binding on the order. Lunch at Ribčev Laz and dinner at the hut both need a vegetarian main for Sam.
- Slack allocation: the 85 minutes go to one thing, a full two-hour lunch at the lake

**Day 6 — June 15, 2027 — Tuesday**

```artifact-entry
day: 2027-06-15
```

- Ordered stop sequence: Stay D (Robin and Sam) and Stay B (Alex and Jordan) -> Stay B, together from about 11:15 AM -> long lunch -> Stay B (rest) -> Castle Lido -> Stay B
  - Robin and Sam: Stay D -> cable car -> coach -> Stay B
  - Alex and Jordan: Stay B -> Zdraviliški park promenade -> Stay B
  - All four: Stay B -> long lunch -> Stay B (rest) -> Castle Lido -> Stay B
- Per-leg transit cost: Stay D to Stay B: 135 min (Robin and Sam) · Stay B to the promenade and back: not in the brief · Stay B to the Castle Lido: not in the brief; the trip file measures Stay B's walks from the lido itself
- Total transit cost: Robin and Sam 135 min. Alex and Jordan: no leg covered, so no total. The coach times are not published yet.
- Compared alternative ordering: Stay D -> Stay B collected by car: total 95 min for Robin and Sam, plus about 90 min of driving for Alex or Jordan (45 min each way). The coach is slower for two people but leaves the others' morning whole. A second alternative, meeting at Ribčev Laz for another Bohinj day: 60 + 50 = total 110 min for Robin and Sam and 100 min for Alex and Jordan. It turns the recovery day into a second day out.
- Needs guardrail: none binding
- Slack allocation: no slack freed this day

**Day 7 — June 16, 2027 — Wednesday**

```artifact-entry
day: 2027-06-16
```

- Ordered stop sequence: Stay B -> Stay C (cases and car) -> Mlino boat landing -> Bled Island -> Mlino (long lunch) -> Stay C (check-in, 4:00 PM)
- Per-leg transit cost: Stay B to Stay C: 25 min · Stay C to the landing, the crossing both ways and the walk back: not in the brief
- Total transit cost: 25 min, partial
- Compared alternative ordering: Stay B -> Vintgar gorge -> Stay C, with the island moved to Thursday: total 50 + 55 = 105 min. Rejected because the loaded car would stand at the gorge car park for over three hours, against the brief's advice. Taking the boat from the Castle Lido before driving over costs the same 25 min, but the car would have to stay at Stay B after check-out.
- Needs guardrail: none binding. The six hours between check-out and check-in set the order, not a need.
- Slack allocation: no slack freed this day

**Day 8 — June 17, 2027 — Thursday**

```artifact-entry
day: 2027-06-17
```

- Ordered stop sequence: Stay C -> VINTGAR LIP (the group splits) -> VINTGAR LIP (the group rejoins) -> long lunch near Stay C -> Stay C
  - Robin and Sam: Stay C -> VINTGAR LIP -> gorge entrance -> gorge circuit -> VINTGAR LIP -> long lunch near Stay C -> Stay C
  - Alex and Jordan: Stay C -> VINTGAR LIP (drop-off) -> Stay C -> shore path at Mlino -> VINTGAR LIP (pick-up) -> long lunch near Stay C -> Stay C
- Per-leg transit cost: Stay C to gorge entrance: 55 min (Robin and Sam) · gorge entrance to Stay C: 55 min (Robin and Sam) · Stay C to VINTGAR LIP, four times: no group time in the brief (Alex and Jordan)
- Total transit cost: Robin and Sam 110 min. Alex and Jordan: no leg covered, so no total.
- Compared alternative ordering: long lunch first, gorge from about 2:30 PM: total 110 min for Robin and Sam, the same. Rejected because it puts a one-way outdoor circuit in the stormier part of the day, close to the gorge's 5 PM closing, and it breaks the early night.
- Needs guardrail: none binding. The split comes from Jordan's short walks, which are unconfirmed, and from the operator's own advice.
- Slack allocation: no slack freed this day

**Day 9 — June 18, 2027 — Friday**

```artifact-entry
day: 2027-06-18
```

- Ordered stop sequence: Stay C (breakfast, load, check out by 11:30 AM) -> Mlino lakefront (picnic) -> Stay C car park (12:45 PM) -> LJU terminal
- Per-leg transit cost: Stay C to the lakefront and back: not in the brief · Stay C to LJU terminal: 80 min, including refueling and returning the car
- Total transit cost: 80 min, partial (two short walks missing)
- Compared alternative ordering: Stay C -> LJU terminal at 12:00 PM, picnic at the airport: total 80 min. The same drive with 45 minutes more margin, but the group waits with its bags at an airport with no luggage storage.
- Needs guardrail: none binding. The 12:45 PM departure sets the end of the day.
- Slack allocation: no slack freed this day

**Legs to add with `/trip research transport`:**
- Ljubljana Castle to the Central Market (Jun 11)
- Ribčev Laz to the Vogel lower station, for Alex and Jordan (Jun 14)
- Stay B to Zdraviliški park (Jun 15)
- Stay C to the Mlino landing, and the crossing to Bled Island (Jun 16)
- Stay C to the VINTGAR LIP car park, as a group time (Jun 17)
- Bled Mlino to the gorge entrance by coach and shuttle (Jun 17). It may be the answer to the four-hour parking limit if all four go, and in the split plan it would save Alex and Jordan four drives.
- For bailouts: Castle Lido to Ljubljanska cesta 27 (Jun 15), and VINTGAR LIP to Radovljica (Jun 17)

### Experience Balance Signal

**Day 1 — June 10, 2027 — Thursday**

```artifact-entry
day: 2027-06-10
```

- Experiential profile: excitement Low · newness Med · fun Med · rest High
- Newness note: first sight of the old town. Newness starts gently, with a bigger first tomorrow.
- Arc placement: recovery — follows the early flight, precedes a build on Day 2
- Rest floor: none need-required (any slower pacing here is preference, balanced not floored)

**Day 2 — June 11, 2027 — Friday**

```artifact-entry
day: 2027-06-11
```

- Experiential profile: excitement Med · newness High · fun High · rest Med
- Newness note: funicular, castle and the Friday food stalls, which run on no other day. Spread, not clumped: Day 3 is mostly familiar ground.
- Arc placement: build — follows a recovery on Day 1, precedes a recovery on Day 3
- Rest floor: none need-required (any slower pacing here is preference, balanced not floored)

**Day 3 — June 12, 2027 — Saturday**

```artifact-entry
day: 2027-06-12
```

- Experiential profile: excitement Low · newness Low · fun Med · rest High
- Newness note: the city from the river is the one new thing. This is the flattest day before the lakes, so a seat on the river is worth more here than another walk.
- Arc placement: recovery — follows a build on Day 2, precedes a build on Day 4
- Rest floor: none need-required (any slower pacing here is preference, balanced not floored)

**Day 4 — June 13, 2027 — Sunday**

```artifact-entry
day: 2027-06-13
```

- Experiential profile: excitement Med · newness High · fun Med · rest Low
- Newness note: a new zone and the first view of the lake, from the castle. It follows a low-newness day, so it is well spaced.
- Arc placement: build — follows a recovery on Day 3, precedes a peak on Day 5
- Rest floor: none need-required (any slower pacing here is preference, balanced not floored)

**Day 5 — June 14, 2027 — Monday**

```artifact-entry
day: 2027-06-14
```

- Experiential profile: excitement High · newness High · fun High · rest Low
- Newness note: a second lake for everyone, and a mountain night for Robin and Sam. High newness on Days 4 and 5 back to back; Day 6 has little on purpose.
- Arc placement: peak — follows a build on Day 4, precedes a recovery on Day 6
- Rest floor: none need-required (any slower pacing here is preference, balanced not floored)

**Day 6 — June 15, 2027 — Tuesday**

```artifact-entry
day: 2027-06-15
```

- Experiential profile: excitement Low (High before 7:00 AM for Robin and Sam) · newness Low · fun Med · rest High
- Newness note: the sunrise is new for Robin and Sam only. For the group, the first swim is the new thing.
- Arc placement: recovery — follows a peak on Day 5, precedes a build on Day 7. For Robin and Sam the peak runs on until check-out at 9:00 AM, so their recovery starts at about 11:15 AM.
- Rest floor: none need-required (any slower pacing here is preference, balanced not floored). Even so, the hub should not fill this afternoon: it follows a start at about 4:00 AM.

**Day 7 — June 16, 2027 — Wednesday**

```artifact-entry
day: 2027-06-16
```

- Experiential profile: excitement Med · newness Med · fun High · rest Med
- Newness note: the wooden boat and the island are new, on a lake the group already knows. Evenly spaced between the two peaks.
- Arc placement: build — follows a recovery on Day 6, precedes a peak on Day 8
- Rest floor: none need-required (any slower pacing here is preference, balanced not floored)

**Day 8 — June 17, 2027 — Thursday**

```artifact-entry
day: 2027-06-17
```

- Experiential profile: excitement High for Robin and Sam, Low for Alex and Jordan · newness High for Robin and Sam, Low for Alex and Jordan · fun Med · rest Med
- Newness note: the gorge is the last big first of the trip, and only two people see it. Šum waterfall or the Straža toboggan would give Alex and Jordan something new as well.
- Arc placement: peak — follows a build on Day 7, precedes a recovery on Day 9. It ends by lunchtime.
- Rest floor: none need-required. The early night is a stated group preference, and this framework keeps it.

**Day 9 — June 18, 2027 — Friday**

```artifact-entry
day: 2027-06-18
```

- Experiential profile: excitement Low · newness Low · fun Med · rest Med
- Newness note: nothing new, by design. A last hour in a place the group already likes.
- Arc placement: recovery — follows a peak on Day 8, closes the trip
- Rest floor: none need-required (any slower pacing here is preference, balanced not floored)

**Stacked-peak flag**

No two peak days run back to back. The peaks are Day 5 (Bohinj and the hut) and Day 8 (the gorge), with two lighter days between them.

Two things to watch:
- **Robin and Sam's Day 5 to Day 6.** Their peak runs from Monday afternoon to 9:00 AM on Tuesday, on a short night. Anything active added to Tuesday would make a two-day run for them.
- **Alex and Jordan's share.** Both peaks end in something only Robin and Sam do. If the group wants it more even, the simplest places to add for Alex and Jordan are Monday evening and Thursday morning.

No need-required rest floor is on file, so none sits inside or beside a peak.

### Advance Booking Priorities

Nothing is inside its booking horizon. On Dec 23, 2026 the trip starts in 169 days, and every lead time below is shorter than the days left. The lead times are this framework's planning estimates, not operators' rules. The item with the least room leads.

| Category | Lead Time Required | Why It Books Out | How to Book |
|----------|-------------------|-----------------|-------------|
| Hire car from Ljubljana Airport, Sun, Jun 13 to Fri, Jun 18 (172 days away) | 90 days | An estate car for four adults and four large cases is a small part of any fleet, and it is a race weekend. Nothing on file says a car is booked. | On the hire company's own site, for the airport desk. Six rental days, Alex and Jordan both named as drivers, e-vignette confirmed in writing. |
| Hut bunks for two, Mon, Jun 14 (173 days away) | 60 days | Huts are small: one of the two found has 8 beds. **Do not book yet.** The cable car is closed with no reopening date. | Through vogel.si once it shows the cable car open for June. Ask for a vegetarian dinner and breakfast for Sam. |
| Airport transfers, Thu, Jun 10 (169 days away) and Sun, Jun 13 | 14 days | Four people with four large cases need an estate car or a van. Jun 13 is race day in Ljubljana. | A fixed-price transfer firm. Give the flight number and the number of cases. |
| Bag and parking requests to Stay A (Jun 10), Stay B (Jun 13) and Stay C (Jun 16 and 18) | 14 days | Not a booking, but Days 1, 4, 7 and 9 depend on the answers. Stay C lists no luggage store. | Message each stay when confirming arrival times. |
| Vintgar gorge timed slot, Thu, Jun 17 (176 days away) | 14 days | Entry is by timed slot and numbers are limited. 2027 booking is not open yet. | vintgar.si. Two people, or four if Jordan is happy with 5.7 km. Ask for 9:30 AM. |
| Long-lunch tables, Sat, Jun 12 to Thu, Jun 17 | 7 days | Weekend and lakeside tables fill first, some places close on Mondays, and each needs a vegetarian main checked. | Each restaurant's own site or phone, after the hub chooses. Ask for an inside table if it rains. |

No booking needed: Ljubljana Castle, Bled Castle, the Castle Lido, the Bohinj boat and the boats to Bled Island. Buy those on the day.

> VERIFY: that the Vogel cable car is open and its June 2027 hours, at vogel.si, before the hut is booked. If it is not confirmed 60 days out, by Thu, Apr 15, 2027, use the fallback for Jun 14 and 15.
> VERIFY: the Bohinj boat timetable for Mon, Jun 14, 2027. The 2026 spring timetable, valid to Jun 24, has departures from Ribčev Laz at 9:30 and 10:50 AM and from Ukanc at 11:30 AM; the crossing takes 30 minutes (bohinj.si).
> VERIFY: the 2027 date of the Bled International Regatta, at bled.si or veslaska-zveza.si. It could fall on the group's arrival in Bled or on their last days there.
> VERIFY: the slope from the upper car park to Bled Castle for Jordan. The castle gives 50 m and 3 minutes (blejski-grad.si) but does not describe the ground.
> VERIFY: all bailout hours in the week before, and air conditioning everywhere except the National Gallery.
> VERIFY: each traveler's arrival and departure, needs and wishes. No profile is on file for anyone, so this framework balances the group without knowing what each person most wants to do.
