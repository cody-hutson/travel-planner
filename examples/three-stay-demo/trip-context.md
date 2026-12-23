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

[Not filled yet — no enrichment agent has run on this example.]

### Walkable Proximity [ENRICH]

[Not filled yet — no enrichment agent has run on this example.]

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
