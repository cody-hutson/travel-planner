---
artifact: trip-context.md
schema-version: 1
trip: three-stay-demo
writer: block-owned
lifecycle: persist-mutable
provenance: human
publish: bound
---

# Trip Context — Slovenia June 2027 (Illustrative Example)

> **Illustrative, sanitized example. Not a real trip.** Placeholder people, illustrative dates, and no
> real bookings. `README.md` says what it is for.

---

## Mode

**Current mode:** ENRICHMENT

**Mode notes:**
Flights and the group's three stays are treated as booked. No plan has been made yet.

---

## Destination

- **Primary destination:** Slovenia — Ljubljana and Lake Bled
- **Secondary destinations:** Lake Bohinj, the Vintgar gorge
- **Neighborhood base:** Ljubljana old town, then Lake Bled

---

## Logistics

- **Primary traveler:** Alex
- **Confirmation code(s):** [Illustrative example — no real bookings]

### Outbound
- **Leg 1:** LGW -> LJU
  - Flight: [illustrative] | Departs: Thu, Jun 10, 9:05 AM BST (UTC+1) | Arrives: Thu, Jun 10, 12:20 PM CEST (UTC+2)
- **Notes:** One booking for all four.

### Return
- **Leg 1:** LJU -> LGW
  - Flight: [illustrative] | Departs: Fri, Jun 18, 4:40 PM CEST (UTC+2) | Arrives: Fri, Jun 18, 6:05 PM BST (UTC+1)
- **Notes:** The hire car goes back at the airport.

### Effective Planning Days [DERIVED]

> Derived block. Not manually edited — see `CLAUDE.md` § *Write ownership*.

- **Jun 10 (Thu):** Arrival day — arrives ~12:20 PM local; check-in 3:00 PM
- **Jun 11 (Fri) – Jun 17 (Thu):** Full planning days (7 days)
- **Jun 18 (Fri):** Departure day — 4:40 PM flight; check-out 11:30 AM
- **Total:** 7 full days + 2 partial days = 9 effective planning days
- **Timezone delta:** BST (UTC+1) to CEST (UTC+2) = +1 hours, eastbound

---

## Accommodation

- **Stay dates:** Thu, Jun 10 to Sun, Jun 13, 3 nights
- **Why this stay:** Chosen by the group — three days on foot in the old town before picking up the car
- **Property name:** [Illustrative — old-town guesthouse]
- **Booking status:** Confirmed
- **Address:** Ljubljana old town
- **Room type:** Two twin rooms
- **Key amenities:** Breakfast, luggage store
- **Check-in time:** 3:00 PM
- **Check-out time:** 11:00 AM

### Additional stays

#### Stay B
- **Stay dates:** Sun, Jun 13 to Wed, Jun 16, 3 nights
- **Why this stay:** Chosen by the group — sleeping at the lake cuts the drive to Bohinj and the gorge on two days
- **Property name:** [Illustrative — lakeside apartment]
- **Booking status:** Confirmed
- **Address:** Bled, north shore
- **Room type:** Apartment, two bedrooms
- **Key amenities:** Kitchen, laundry, parking
- **Check-in time:** 2:00 PM
- **Check-out time:** 10:00 AM

#### Stay C
- **Stay dates:** Wed, Jun 16 to Fri, Jun 18, 2 nights
- **Why this stay:** Suggested by the planner — a similar room for a little less
- **Property name:** [Illustrative — south-shore guesthouse]
- **Booking status:** Confirmed
- **Address:** Bled, south shore
- **Room type:** Two twin rooms
- **Key amenities:** Breakfast, parking
- **Check-in time:** 4:00 PM
- **Check-out time:** 11:30 AM

#### Stay D
- **Stay dates:** Mon, Jun 14 to Tue, Jun 15, 1 night
- **Who stays here:** Robin, Sam
- **Why this stay:** Chosen by the group — a sunrise walk from the hut that the other two are skipping
- **Property name:** [Illustrative — mountain hut]
- **Booking status:** Not yet booked
- **Address:** Vogel, above Lake Bohinj
- **Room type:** Two bunks in a shared room
- **Key amenities:** Dinner and breakfast
- **Check-in time:** 5:00 PM
- **Check-out time:** 9:00 AM

### Transit Access [ENRICH]

**Stay A**
- Researched from Mestni trg, the middle of the old town, because the file gives no street. In this block every walking time is the map-routing time plus 20% for luggage, and every source was checked on 23 Dec 2026.
- Letališče Brnik (airport bus stop, opposite Terminal A) — 2 min walk from arrivals — Arriva / LPP airport bus — connects to Ljubljana bus station in 30 min direct or 45–50 min on stopping runs. €4 one way, paid to the driver by card or cash; up to two an hour on weekdays, 9 AM–9 PM (e-slovenie.com, updated 20 Dec 2026).
- Ljubljana bus station (temporary site on Masarykova cesta, about 200 m east of the old one, since 24 Aug 2026) — 23 min walk — airport bus; Arriva Ljubljana–Bled–Bohinj coaches — connects to the airport and to Bled (about 1 h 20 min). No toilets or luggage lockers when it opened (24ur.com, 24 Aug 2026).
- Kolodvor (city stop for the rail and bus stations) — 16 min walk — LPP lines 2, 9, 12, 12D, 25, 27, 27B, 27K — connects to the old town on line 2, which saves the walk with bags.
- Lutkovno gledališče (Krekov trg) — 8 min walk — LPP line 2 — connects to Kolodvor, and is the stop beside the castle funicular.
- Zmajski most (Dragon Bridge) — 7 min walk — LPP lines 13, 20, 20Z — connects to the market end of the old town.
- Pošta / Konzorcij (Slovenska cesta) — 7 min walk — LPP lines 1 (Pošta only), 1B, 2, 3, 3B, 3G, 6, 6B, 9, 11, 11B, 14, 18, 18L, 19B, 19I, 27 — connects to Kolodvor on lines 2, 9 and 27, and to most of the city.
- Ljubljana railway station — 17 min walk, plus about 10 min for the building works — Slovenian Railways, main line to Jesenice — connects to Lesce-Bled, which is 5 km short of the lake, so the coach is the better way to Bled without a car.
- City bus fare: €1.50 in zone 1 by bank card or Urbana card; changes within 90 min are free with Urbana (LPP price list valid from 1 Sep 2026).
- The old town is closed to cars, so a taxi or shuttle stops at its edge. The free Kavalir electric carts cover the last stretch, 6 AM–10 PM daily, five passengers each, ordered on +386 31 666 331 (visitljubljana.com). The page gives no luggage rule.
- Taxi or shared shuttle from the airport: taxi about €38–62 for the car, GoOpti shuttle from €6–20 each; 27 km, about 25–30 min.
> VERIFY: the airport bus timetable for Thu, Jun 10, 2027 — check arriva.si or ap-ljubljana.si in May 2027. The 2027 summer times are not published, and sources disagree on the line number (28 or 64), so go by the destination on the front of the bus.
> VERIFY: city bus routes near the station — detours around Vilharjeva cesta began on 24 June 2026 (lines 27, 60, 3G, 6B, 11B, 12D) with no clear end date. Check lpp.si the week before arrival.
> VERIFY: a hire-car office that is open on Sun, Jun 13 — city offices differ on Sundays. Sixt at the railway station lists 8 AM–8 PM every day, Avis downtown lists Sunday closed, and Europcar listings show a morning only. Confirm the hours with the company before booking.

**Stay B**
- Researched from the Castle Lido (Grajsko kopališče), the middle of the north shore, because the file gives no street. The group has the car from this stay on, and the apartment has parking.
- Bled bus station (Bled AP) — 10 min walk — Arriva Ljubljana–Bled–Bohinj coach; Vintgar Shuttle e-bus — connects to Ljubljana, Lake Bohinj (Ribčev Laz and Ukanc) and the Vintgar gorge.
- Blejski grad (castle stop) — 11 min walk — Bled Bus lake line, summer only — connects to the castle and the lake shore.
- Bled Union — 20 min walk — Arriva Ljubljana–Bled–Bohinj coach — connects to the same places as the bus station, which is closer.
- Bled Jezero railway station — 27 min walk, uphill at the west end of the lake — Bohinj railway, Jesenice–Bohinjska Bistrica–Nova Gorica — connects to Bohinjska Bistrica, which is not on Lake Bohinj, so drive to the lake instead.
- By car: Vintgar LIP car park 4.5 km, about 8 min; Ribčev Laz on Lake Bohinj 27 km, about 30–35 min; Vogel cable car at Ukanc 32 km, about 40 min; Ljubljana 55 km, about 45–50 min.
- Vintgar gorge has no car access at the entrance. Park at VINTGAR LIP and take the e-shuttle (every 7 min, about 20 min), or ride it from Bled bus station (every 15 min) and change at LIP. Entry is by timed slot, booked ahead; open 8 AM–5 PM from 1 June to 5 July; €15 adult all-in-one pass, 2026 price (vintgar.si).
- Vintgar gorge is one-way. The 1.6 km boardwalk ends at Šum waterfall, and the way back is a separate 4.1 km hill trail. The operator gives 5.7 km in all, moderate difficulty and at least 3 hours, and advises anyone who has trouble with long walks to skip the gorge and see Šum waterfall from Hom or Blejska Dobrava. That does not suit Jordan's short walks as it stands.
> VERIFY: Vintgar opening hours, price and slots for June 2027 — check vintgar.si when 2027 booking opens. The 2026 pages do not agree with each other on price.
> VERIFY: Bled Bus dates and lines for 2027 — the 2026 service ran 1 June to 30 September on a €5 day pass. Check bled.si in spring 2027.
> VERIFY: trains on the Bohinj railway in June 2027 — parts of the line were closed in autumn 2026. Check sz.si in May 2027, and only if a train is planned.

**Stay C**
- Researched from Mlino, the middle of the south shore, because the file gives no street. The guesthouse has parking.
- Bled Mlino — 1 min walk — Arriva Ljubljana–Bled–Bohinj coach — connects to Lake Bohinj (Ribčev Laz and Ukanc) one way, and to Bled bus station and Ljubljana the other. To Bohinj: about hourly, 36–44 min, €3–4 (2026, travel guides).
- Bled Union — 29 min walk — the same coach — connects to nothing that Bled Mlino does not.
- Bled bus station (Bled AP) — 31 min walk — Arriva coaches; Vintgar Shuttle e-bus — connects to the Vintgar gorge. Take the coach from Bled Mlino, or drive.
- By car: Stay B's shore 2.6 km, about 6 min; Vintgar LIP car park 5.2 km, about 10 min; Ribčev Laz 24 km, about 25–30 min; Ljubljana airport 36 km, about 30–37 min.
- On Fri, Jun 18 the drive to the airport leaves about 4.5 hours between the 11:30 AM check-out and the 4:40 PM flight, before the car return and the airport check-in are taken off.
> VERIFY: the Bled–Bohinj coach timetable for June 2027 — check arriva.si in May 2027. Arriva's extra summer runs ended on 1 Sep 2026, and the 2027 dates are not published.
> VERIFY: road works in Bled — building of the next part of the southern bypass (Betina roundabout to Ribenska cesta) was forecast to start in spring 2027. Check bled.si in May 2027 for closures on the south side.

**Stay D**
- Researched from the upper station of the Vogel cable car (1,535 m), because the hut is not booked or named. Robin and Sam only.
- Vogel cable car, lower station (Ukanc) — the only lift from the valley — connects to the upper station and the huts around it. Normal hours are 8 AM–6 PM, every half hour, so the last car leaves an hour after the 5 PM check-in, and the first car down fits the 9 AM check-out. Adult €24 one way, €32 return, 2026 price for 24 April to 30 June (vogel.si).
- Žičnica Vogel križišče — 6 min walk from the lower station — Arriva Ljubljana–Bled–Bohinj coach (Ukanc) — connects to Ribčev Laz, Bled Mlino and Bled bus station.
- Bohinj Zlatorog (Ukanc) — 13 min walk from the lower station — the same coach — connects to the west end of Lake Bohinj.
- By car from Stay B: 32 km, about 40 min, to free parking under the lower station; the paid P5 Naklova glava is €3 an hour (vogel.si, 2026). Alex and Jordan can drop Robin and Sam on Mon, Jun 14 and collect them on Tue, Jun 15.
> VERIFY: that the Vogel cable car is running — closed for major maintenance since 21 Sep 2026. The planned 1 Dec 2026 reopening slipped, and no new date was given on 23 Dec 2026 (vogel.si, vsezamojdan.si). Check vogel.si before the hut is booked; without the cable car this night has no lift up.
> VERIFY: that a return ticket bought on Mon, Jun 14 is valid down on Tue, Jun 15 — ask Vogel. If not, two one-way tickets cost €48 each person, not €32.

### Walkable Proximity [ENRICH]

**Stay A**
- Measured from Mestni trg. In this block the times are map-routing times at an ordinary pace without bags, and every source was checked on 23 Dec 2026. Where a climb is named, the time is an estimate that adds 1 min for each 10 m up.
- Tromostovje (Triple Bridge) and Prešernov trg — 2 min walk — the flat centre of the old town, and an easy meeting point if the group splits.
- Vodnikov trg and the Central Market — 3 min walk — good for a picnic or a light lunch. Open air Mon–Fri 6 AM–6 PM, Sat 6 AM–4 PM, closed Sunday (visitljubljana.com), so Fri, Jun 11 or Sat, Jun 12. The Open Kitchen food stalls are next to it on Pogačarjev trg on Fridays.
- Čevljarski most (Cobblers' Bridge) — 4 min walk — start of the level riverside, a short walk for Jordan.
- Krekov trg (castle funicular, lower station) — 6 min walk — the way up to the castle without the climb, for Jordan.
- Zmajski most (Dragon Bridge) — 6 min walk — the far end of the market, on the same flat walk.
- Gornji trg — 7 min walk — the quieter upper end of the old town, for an evening walk.
- Kongresni trg — 8 min walk — an open square with shade, on the way to Tivoli.
- Tivoli park, east edge — 10 min walk — level paths for Jordan and longer ones for Robin and Sam.
- Trnovski pristan (riverside steps) — 14 min walk — flat all the way, a place to sit by the water.
- Špica — 18 min walk — the end of the level riverside walk, for a longer outing.
- Ljubljana Castle on foot — about 20 min walk, uphill — for Robin and Sam; the other two can take the funicular. Grounds open 9 AM–10 PM, May to September (OpenStreetMap).
> VERIFY: the market hours and the Open Kitchen Fridays for June 2027 — the pages found carry no year. Check visitljubljana.com in May 2027; the food stalls stay away in bad weather.
> VERIFY: which castle paths are open — Pot Ovinki was closed in Dec 2026 and expected back in summer 2027. Študentovska pot, Reber, Ulica na grad and Lutkarska pot were open (vsezamojdan.si). Check ljubljanskigrad.si in June 2027.

**Stay B**
- Measured from the Castle Lido (Grajsko kopališče).
- Castle Lido — 0 min walk, the point measured from — lake swimming. €15 adult day ticket; 9 AM–7 PM in June, closed in rain (kopalisce-bled.si, 2026).
- St Martin's Church — 5 min walk — on the way to the castle path.
- Zdraviliški park (Spa Park) and the east promenade — 6 min walk — flat lakeside with benches, a short walk for Jordan.
- Bled bus station — 9 min walk — for the Vintgar shuttle without moving the car.
- Bled Castle — about 20 min walk, steep uphill — for Robin and Sam; Alex and Jordan can drive up.
- Veslaška promenada, west end (rowing centre) — 16 min walk — flat lakeside, and easy to turn back from at any point.
- Velika Zaka — 26 min walk — the west end of the lake, flat, for a longer walk.
- Mlino (pletna boats to Bled Island) — 29 min walk — the south shore, where Stay C is. A pletna also leaves from the Castle Lido, which is closer. About €20 return for an adult (travel guides, 2026).
> VERIFY: the Castle Lido opening date for 2027 — it opened on 6 June in 2026. Check kopalisce-bled.si in May 2027.
> VERIFY: the pletna price and how to pay — no official 2026 price list was found, and guides give €18–22 and cash only. Ask at the landing on arrival.

**Stay C**
- Measured from Mlino.
- Mlino lakefront and pletna landing — 1 min walk — the boat to Bled Island without the car. The landing on the island is at the foot of 99 steps, which Jordan should know before boarding.
- Vila Bled — 6 min walk — flat lakeside path, a short walk for Jordan.
- Straža chairlift and summer toboggan, lower station — 17 min walk, some climb — a short outing on the last full day, Thu, Jun 17.
- Zdraviliški park (Spa Park) — 23 min walk — flat, into the centre of Bled for dinner.
- Velika Zaka — 25 min walk — flat lakeside, and the start of the Osojnica paths.
- Castle Lido — 29 min walk — flat, back to Stay B's shore for a swim.
- Mala Osojnica viewpoint (685 m) — about 40 min walk, steep, 210 m up — the high view over the island, for Robin and Sam only.

**Stay D**
- Measured from the upper station of the Vogel cable car. Sunrise on Tue, Jun 15 is about 5:12 AM by calculation; the ridges change when the sun is first seen.
- Koča Merjasec (1,535 m) — 3 min walk — the closest hut to the cable car, which makes the 5 PM check-in and the 9 AM check-out easy.
- Rjava skala viewpoint — 2 min walk — the easiest sunrise place, looking over Lake Bohinj.
- Orlove glave (1,682 m) — about 40 min walk, 150 m up — the best fit for a sunrise walk; leave by about 4:20 AM with a head torch. The chairlift does not start until 9 AM.
- Koča na Zadnjem Voglu (1,445 m, 8 beds) — 33 min walk — the other hut found. From here the walk to the cable car has to come out of the morning, and the 5 PM check-in means a cable car by about 4 PM.
- Planina Zadnji Vogel — 33 min walk — the pasture beside that hut, for a level walk in the evening.
- Šija (1,880 m) — about 1 h 15 min walk, 345 m up — a longer morning walk for two keen walkers.
- Vogel summit (1,922 m) — about 1 h 45 min walk, 390 m up — too far for sunrise and back by the 9 AM check-out, unless the start is in full darkness.
> VERIFY: which hut, and whether it sells two bunks with dinner, breakfast and a vegetarian main for Sam on Mon, Jun 14 — ask through vogel.si. Every time above moves with the hut. Vogel lists both a Merjasec hut and a Merjasec apartment for 2 to 4, and neither was confirmed to sell bunks in a shared room.
> VERIFY: snow and path conditions on the ridge in mid-June — ask the hut or Vogel in the week before.

---

## Group

| Traveler | Age | Notes |
|----------|-----|-------|
| Alex | 41 | Plans the trip. Drives |
| Jordan | 43 | Drives. Prefers short walks |
| Robin | 38 | Keen walker |
| Sam | 39 | Keen walker. Vegetarian |

- **Total travelers:** 4
- **Travel mode:** One group, except the hut night
- **Subgroup notes:** Robin and Sam sleep at the hut on the night of Mon, Jun 14. Alex and Jordan stay at the lake.

---

## Hard Constraints

### Vegetarian meals
- **Severity:** High
- **Who it affects:** Sam
- **What it prohibits:** A group meal at a place with no vegetarian main
- **What it requires:** One vegetarian main on the menu, checked before the place is proposed
- **Planning rule:** Every group lunch and dinner names the vegetarian option
- **Applies in all contexts:** Yes

---

## Soft Preferences

- One long lunch on most days
- An early night before the flight home

---

## Trip Style

Easy pace. One main thing a day, and time by the water.

---

## Possible Day Trips

| Destination | Travel time | Why it works for this group | Priority |
|-------------|-------------|-----------------------------|----------|
| Lake Bohinj | About 35 minutes by car from Bled | A quieter lake, and the way up to the hut | High |
| Vintgar gorge | About 10 minutes by car from Bled | A flat boardwalk that suits all four | High |

---

## Locked Elements

Nothing is fixed to a time yet.

---

## Notes for All Agents

The times and distances in this file are illustrative.
