---
artifact: outputs/event-status.md
schema-version: 1
trip: three-stay-demo
writer: hub
lifecycle: persist-mutable
provenance: recorded
publish: bound
generated: 2026-12-24
---

# Event Status

> One row per placed event. Exactly one status each.
> Iteration changes only `planned` rows; `locked` / `firmed` are preserved unless the user names them.
> `option` rows are alternatives/bailouts — never auto-promoted into a primary slot.

| Event ID | Venue | Event | Day | Time | Status | Requires booking? | Needs booking (derived) | Notes |
|----------|-------|-------|-----|------|--------|-------------------|-------------------------|-------|
| evt-znfnns | ven-xiopox | Stay in the Ljubljana old town | — | — | locked | yes | no | Nights of Jun 10, 11 and 12. Confirmed in the trip file. Check-in 3:00 PM, check-out by 11:00 AM; the group leaves at 10:00 AM |
| evt-ag2dg7 | ven-rte3tm | Stay on the Bled north shore | — | — | locked | yes | no | Nights of Jun 13, 14 and 15. Confirmed in the trip file. Robin and Sam sleep at the hut on Jun 14. Check-in 2:00 PM, check-out 10:00 AM |
| evt-54t26w | ven-havlcu | Stay on the Bled south shore | — | — | locked | yes | no | Nights of Jun 16 and 17. Confirmed in the trip file. Check-in 4:00 PM, check-out 11:30 AM |
| evt-fpebyq | ven-b3hzam | Hut night, with supper and breakfast (Robin and Sam) | — | — | planned | yes | yes | Night of Jun 14. Do not book until vogel.si shows the cable car open. Check-in 5:00 PM, check-out 9:00 AM. Sam's supper and breakfast are packed until the hut confirms vegetarian ones in writing |
| evt-crncz7 | ven-b7apfq | Arrival lunch | Day 1 | 14:15 | planned | no | no | Anchor meal; walk-in. About 60 min |
| evt-bl5tji | ven-cbfbls | Level riverside walk | Day 1 | 16:30 | planned | no | no | Anchor; 60 min |
| evt-wcd6py | ven-r2b2jj | Ice cream by the river | Day 1 | 17:30 | planned | no | no | 20 min |
| evt-ejrvzf | ven-v6k7kz | Dinner by the river | Day 1 | 19:00 | planned | no | no | Walk-in |
| evt-govmhl | ven-qevzzi | Old streets after dark | Day 1 | 20:40 | planned | no | no | 40 min; skip if tired |
| evt-ruej52 | ven-phywnl | Open-air evening | Day 1 | 20:00 | option | no | no | Alternative to evt-govmhl; only if a 2027 edition is published |
| evt-zcnkr5 | ven-4ct5vi | Museum, late Thursday opening | Day 1 | 17:00 | option | no | no | Alternative to evt-bl5tji in rain; open to 8 PM on Thursday |
| evt-bjn3cu | ven-l6enfs | Castle by funicular | Day 2 | 10:20 | planned | no | no | Anchor; about 2 h |
| evt-wkgxqd | ven-kxqizr | Lunch in the castle courtyard | Day 2 | 12:30 | planned | yes | yes | Anchor meal; about a week ahead |
| evt-wpclhz | ven-kbw34a | Coffee beside the funicular | Day 2 | 14:35 | planned | no | no | 30 min |
| evt-tvciai | ven-3pxfau | Friday food stalls, small plates | Day 2 | 16:45 | planned | no | no | 45 min; fair-weather Fridays only; not a meal in this plan |
| evt-vidacu | ven-4vszws | Dinner | Day 2 | 19:30 | planned | yes | yes | Friday evening; one or two days ahead |
| evt-ghpfiy | ven-w56w3i | A glass by the river | Day 2 | 21:00 | planned | yes | yes | Ask for an outside table for four; home by about 10:15 PM |
| evt-y6ttxu | ven-jhhoxa | Rain plan for the castle morning | Day 2 | 10:20 | option | no | no | Bailout for evt-bjn3cu |
| evt-34i2zd | ven-miklsv | Garden streets | Day 2 | 16:45 | option | no | no | Alternative to evt-tvciai |
| evt-qw4vv7 | ven-vuq6v4 | Guided house tour | Day 2 | 16:00 | option | yes | no | Alternative to evt-tvciai; tours on the hour, last about 5 PM |
| evt-huvluj | ven-4x2ls2 | Tivoli in the morning | Day 3 | 10:15 | planned | no | no | Anchor; about 1 h 45 min; meet at the east edge at noon |
| evt-hx4uwh | ven-7wpbxr | Long lunch | Day 3 | 12:30 | planned | yes | yes | Anchor meal; about a week ahead; 48 hours' notice widens the vegetarian choice |
| evt-574rv7 | ven-ohucl5 | Food shopping for Bled | Day 3 | 14:30 | planned | no | no | 45 min; open-air stalls close at 4 PM on Saturday |
| evt-grbxzx | ven-dei3zp | The city from the river | Day 3 | 17:00 | planned | yes | yes | 50 min; book the day before; last June sailing not confirmed |
| evt-eqgly6 | ven-bve7oq | Early dinner by the river | Day 3 | 18:00 | planned | yes | yes | Saturday evening; a day ahead |
| evt-c2vnfb | ven-b6qr4x | Rain plan for Tivoli | Day 3 | 10:15 | option | no | no | Bailout for evt-huvluj |
| evt-dm2baf | ven-eln2y2 | Hill walk | Day 3 | 08:30 | option | no | no | Alternative to evt-huvluj for Robin and Sam |
| evt-klyu2h | ven-egard3 | Reading-room visit | Day 3 | 15:30 | option | no | no | Alternative to evt-grbxzx; Saturday visitor opening 2:30–6 PM |
| evt-wxlbhd | ven-vfjpw5 | Lunch at the water's edge | Day 4 | 12:45 | planned | yes | yes | Anchor meal; mostly outdoor |
| evt-merbl2 | ven-ptl5yr | Bled Castle in the late afternoon | Day 4 | 16:00 | planned | no | no | Anchor; about 1 h 45 min; go by car |
| evt-tl6qvq | ven-2bwvc7 | Dusk on the promenade | Day 4 | 20:15 | planned | no | no | 60 min; sunset about 8:55 PM |
| evt-hndmwd | ven-wj4cte | Antiques stalls before leaving Ljubljana | Day 4 | 08:45 | option | no | no | Extra for the morning, before evt-wxlbhd; back by 9:30 AM |
| evt-sqsg7f | ven-zurce3 | Dinner on the castle terrace | Day 4 | 18:00 | option | yes | no | Follows evt-merbl2, in place of dinner at the apartment, which has no row; one to two weeks ahead |
| evt-hsmgce | ven-5lcjnj | Lake Bohinj from the water | Day 5 | 10:50 | planned | yes | yes | Anchor; round trip, back about noon; 2026 spring timetable; book the day before |
| evt-fx6fi7 | ven-vjwibo | Long lunch at the head of the valley | Day 5 | 12:45 | planned | no | no | Anchor meal; walk-in |
| evt-i7eof4 | ven-7hbl4o | Evening pasture walk (Robin and Sam) | Day 5 | 19:00 | planned | no | no | 1.5 h; after the hut supper |
| evt-6wsqai | ven-xl7ufy | An hour in a rowing boat (Alex and Jordan) | Day 5 | 17:20 | planned | no | no | 60 min; walk up, carry cash |
| evt-33c6ts | ven-kf7egv | Pizza near the apartment (Alex and Jordan) | Day 5 | 18:30 | planned | no | no | Takes no bookings |
| evt-qridxm | ven-xhtwxx | Second rain plan by the lake | Day 5 | 10:15 | option | no | no | Bailout for evt-hsmgce, after evt-jh3lm3; café hours not published |
| evt-jh3lm3 | ven-7i7sh2 | Rain plan by the lake | Day 5 | 10:30 | option | no | no | Bailout for evt-hsmgce; Mon–Fri 9 AM–3 PM |
| evt-bhvzfx | ven-exftxg | Storm-night dinner in Lesce, all four | Day 5 | 18:30 | option | no | no | Bailout for evt-fpebyq and evt-33c6ts if storms stop the cable car; 12 min by car from the apartment; confirm that it is open to 8 PM |
| evt-rw6mul | ven-lt3f3d | Waterfall steps from the lunch table | Day 5 | 14:15 | option | no | no | Extra beside evt-fx6fi7; about 553 steps |
| evt-5zpz2y | ven-kakfgs | Wet-Monday museum | Day 5 | 11:00 | option | no | no | Alternative to evt-hsmgce; last entry 4 PM |
| evt-eq3stw | ven-ripdpl | Swim and sit by the lake | Day 6 | 15:45 | planned | no | no | Anchor; about 2 h; closed in rain |
| evt-x5e255 | ven-cqt5rw | Sunrise walk (Robin and Sam) | Day 6 | 04:20 | planned | no | no | About 2 h; sunrise about 5:12 AM; needs the hut night |
| evt-plrm7t | ven-3m5xsx | Bread and pastries (Alex and Jordan) | Day 6 | 09:15 | planned | no | no | Walk-in |
| evt-upwykf | ven-2bwvc7 | Morning promenade (Alex and Jordan) | Day 6 | 10:00 | planned | no | no | 45 min; second visit on purpose, in morning light |
| evt-dto6te | ven-plfivp | Lunch, all four | Day 6 | 12:30 | planned | yes | yes | Anchor meal |
| evt-ry6nuk | ven-4azwfx | Easy dinner | Day 6 | 18:45 | planned | no | no | Walk-in |
| evt-plohgl | ven-ftdwv5 | Rain plan for the lake afternoon | Day 6 | 15:45 | option | no | no | Bailout for evt-eq3stw; closes 6 PM |
| evt-gqhfim | ven-jf5ia2 | Sunrise without the walk | Day 6 | 04:50 | option | no | no | Bailout for evt-x5e255; 2 min from the upper station |
| evt-ywmegy | ven-fypdwg | Peat-bog loop (Alex and Jordan) | Day 6 | 08:15 | option | no | no | Alternative to evt-upwykf; about 30 min each way by car |
| evt-5ydszi | ven-nswyln | Indoor pools | Day 6 | 15:45 | option | yes | no | Alternative to evt-eq3stw; call the same morning |
| evt-z4kwci | ven-inihaj | Wooden boat to the island | Day 7 | 10:45 | planned | no | no | Anchor; about 2 h; boats leave when full |
| evt-nqt2me | ven-s5mxux | Long lunch facing the lake | Day 7 | 13:15 | planned | yes | yes | Anchor meal; about a week ahead |
| evt-6ogjrn | ven-i2oowr | Cream slice on the terrace | Day 7 | 15:00 | planned | no | no | 35 min; walk-in |
| evt-ok7wah | ven-4r55xg | Dinner | Day 7 | 19:00 | planned | yes | yes | One or two days ahead; go by car |
| evt-khbch6 | ven-tnqu42 | Rain plan before check-in | Day 7 | 12:00 | option | yes | no | Bailout for evt-z4kwci; hours not confirmed |
| evt-mo7an5 | ven-dq7xk4 | High view over the island | Day 7 | 16:30 | option | no | no | Extra for Robin and Sam, after evt-6ogjrn; not in rain or just after it |
| evt-corm3l | ven-zynqum | Beekeepers' visit | Day 7 | 16:30 | option | yes | no | Extra for the late afternoon, after evt-6ogjrn; two to three days ahead |
| evt-glq4it | ven-avz4ms | Gorge circuit (Robin and Sam) | Day 8 | 09:30 | planned | yes | yes | Anchor for this track; 5.7 km one-way circuit, 3 h or more |
| evt-wu4k3z | ven-e5tklo | Level shore morning (Alex and Jordan) | Day 8 | 10:00 | planned | no | no | Anchor for this track; Mlino to Vila Bled and back |
| evt-a5niao | ven-t6ki3s | Last long lunch together | Day 8 | 13:45 | planned | yes | yes | Anchor meal; late sitting |
| evt-wirujp | ven-ei5oqv | Picnic shopping for Friday | Day 8 | 15:20 | planned | no | no | 20 min |
| evt-pgqmi7 | ven-523pll | Late light over the island | Day 8 | 16:45 | planned | no | no | 45 min; short steep stairs; closed now, expected to reopen in May 2027. Drop it if it has not |
| evt-dt2qlf | ven-7w6psh | Early dinner | Day 8 | 18:30 | planned | yes | yes | One or two days ahead by phone; back by 8:30 PM |
| evt-ezjg5v | ven-fxazqd | Storm plan instead of the gorge | Day 8 | 10:00 | option | no | no | Bailout for evt-glq4it and evt-wu4k3z; decide at the car park |
| evt-6yp22m | ven-kbg7ll | Gorge the whole group can walk | Day 8 | 09:30 | option | no | no | Alternative to evt-glq4it and evt-wu4k3z; anyone can turn back at the bridge |
| evt-hatojf | ven-roainq | Chairlift and toboggan | Day 8 | 10:30 | option | no | no | Alternative to evt-wu4k3z; closed in rain |
| evt-fjptr4 | ven-havlcu | Farewell breakfast at the guesthouse | Day 9 | 08:30 | planned | no | no | Anchor meal; included with the stay |
| evt-bcmgmp | ven-e5tklo | Last lake hour, then a picnic | Day 9 | 10:00 | planned | no | no | Anchor; 10:00–11:00 AM, and the picnic from 11:30 AM to 12:35 PM, both at the Mlino end of the path |
| evt-ogxkqn | ven-h7di3a | Coffee facing the boats | Day 9 | 10:15 | option | no | no | Extra beside evt-bcmgmp |
| evt-qkfird | ven-exftxg | Wet-weather lunch on the airport road | Day 9 | 11:50 | option | no | no | Alternative to the picnic in evt-bcmgmp; leave Bled at check-out |
