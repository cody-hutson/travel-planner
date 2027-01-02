# Travel Site Design System

> Complete specification extracted from the Tokyo 2026 site. Apply to all future trip sites. Destination-specific elements (colors, landmarks, typography mood) change per trip — structural patterns, component architecture, and responsive behavior are universal.

---

## 1. Typography

### Font Stack
Three Google Fonts, each with a distinct role:

| Font | Role | Usage |
|---|---|---|
| **Display sans** (Tokyo: Bebas Neue) | Headlines, hero title, day names, section numbers | All-caps, tight tracking, large scale. Sets the editorial tone. |
| **Display serif** (Tokyo: DM Serif Display) | Venue names, dates, taglines, meal pick previews | Elegant, readable at medium sizes. The "magazine" voice. |
| **Body sans** (Tokyo: Karla) | Everything else — descriptions, notes, metadata, UI | Clean, neutral, highly readable at small sizes. |

### Type Scale (base 16px)

| Element | Size | Weight | Notes |
|---|---|---|---|
| Hero title | `clamp(7rem, 22vw, 18rem)` | 400 | Display sans. Responsive clamp. |
| Day headline (mobile) | `clamp(2rem, 5vw, 3.2rem)` | 400 | Display sans. |
| Day headline (desktop) | `1.6rem` | 400 | Display sans. Compact hero bar. |
| Venue name (act-card) | `0.95rem` | 400 | Display serif. |
| Venue name (mini-card) | `0.72rem` | 400 | Display serif. |
| Food card name | `0.78rem` | 400 | Display serif. |
| Timeline title | `0.84rem` | 700 | Body sans bold. |
| Timeline note | `0.76rem` | 400 | Body sans. |
| Card description | `0.74rem` | 400 | Body sans. |
| Section header | `0.58rem` | 800 | Body sans. Uppercase, letter-spacing 3px. |
| Tags/pills | `0.52-0.55rem` | 800 | Body sans. Uppercase. |
| Metadata/muted | `0.6-0.66rem` | 400-700 | Body sans. Muted color. |

**Rule:** Never override base font sizes in desktop compact CSS. Space savings come from collapsing containers, not shrinking text.

---

## 2. Color Architecture

### Variable System
Define all colors as CSS custom properties in `:root`. Every trip changes these values:

```css
:root {
  /* ── Destination accent (changes per trip) ── */
  --accent: #BC002D;        /* Primary brand color */
  --accent-deep: #7A001B;   /* Dark variant */

  /* ── Structural (consistent across trips) ── */
  --navy: #0F1117;          /* Dark backgrounds, nav, overlays */
  --navy2: #1a1a2e;         /* Booking section, night cards */
  --gold: #C5973A;          /* Highlights, tips, rules */
  --gold-light: #F2D98B;
  --cream: #FAF8F5;         /* Page background */
  --white: #FFFFFF;         /* Card backgrounds */
  --border: #E4DDD5;        /* Subtle dividers */
  --muted: #8A8078;         /* Secondary text */

  /* ── Semantic (consistent across trips) ── */
  --safe: #2A7D4F;          /* Green — outdoor safe, walk-up, open */
  --caution: #D0692A;       /* Orange — heat caution, book ahead */
  --danger: #BC002D;        /* Red — heat danger, advance booking */

  /* ── Spacing tokens ── */
  --r: 14px;                /* Card border radius */
  --r-sm: 8px;              /* Small element radius */
  --shadow: 0 6px 30px rgba(15,17,23,0.1);
  --shadow-lg: 0 12px 50px rgba(15,17,23,0.15);
}
```

### Opacity Scale for Dark Backgrounds
Used consistently on nav, hero, overview, booking sections:

| Opacity | Usage |
|---|---|
| `0.9` | Active/hover text |
| `0.7` | Primary text on dark |
| `0.45` | Secondary text on dark |
| `0.35` | Tertiary/muted on dark |
| `0.25` | Decorative text, kana |
| `0.15` | Watermark numbers |
| `0.08` | Subtle borders |
| `0.06` | Card borders, dividers |

### Booking Status Colors
Same across all trips:

| Status | Background | Text |
|---|---|---|
| Advance required | `#fdecea` | `var(--danger)` |
| Book ahead | `#fff3e0` | `#C07000` |
| Walk-up | `#f3f9f0` | `var(--safe)` |
| Free/open | `#f0f0f0` | `var(--muted)` |

### Tag Colors
| Tag | Background | Text |
|---|---|---|
| Hot/danger | `#fdecea` | `#BC002D` |
| AC/safe | `#e8f5e9` | `#2A7D4F` |
| Walk | `#e3f2fd` | `#1565C0` |
| Book | `#fff3e0` | `#C07000` |
| Star | `#fffde7` | `#A07800` |
| Free | `#f3e5f5` | `#6A1B9A` |

### Energy Level Colors
Per-day nav pills and overview dots:

| Level | Color | Hex |
|---|---|---|
| Survival | Red | `#BC002D` |
| Fragile | Orange | `#C0652B` |
| Building | Yellow | `#C09000` |
| Peak | Green | `#2A7D4F` |
| Selective | Yellow | `#C09000` |
| Comfort | Orange | `#C0652B` |

---

## 3. Component Catalog

### Hero Section
- Full viewport height (`100svh`) on initial load
- Gradient background: `linear-gradient(160deg, navy 0%, accent-deep 45%, accent 100%)`
- Radial overlay for subtle lighting effect
- Staggered `fadeup` animation on children (0.1s intervals)
- Stats grid: 4 columns, display sans numbers in gold
- "Scroll ↓" bounce animation at bottom

**Pre-plan variant (IDEATION).** The hero of a build in IDEATION, in either destination state
(§ 9.2). Its title, with no destination recorded, is `trip.slug` exactly as the resolution record
spells it, and is never read as a destination; with a destination in play it names that
destination as under consideration rather than chosen. It renders every name in
`trip-context.md`'s `## Group` table and a relationship for nobody — the fail-closed default while
the build cannot read who filed their own form from a `bound` artifact (`ADR-031` § 2). The trip's
own dates and `- **Total travelers:**` render only where set, and the stats grid carries only cells
whose value is set. It never renders a placeholder: a value that opens with `[` and closes with `]`
is not an answer, and its element is omitted rather than shown blank. § 7's destination-specific
elements take the neutral default declared there.

**The pre-plan page's design intent.** *Audience:* the travel group, while it is still choosing.
*Belief:* "we are deciding this together, and here is where we stand".
*Contrast:* the shortlist pasted into the group chat, against one private page that ranks the
options and shows who would love or skip each.

### Coordination Notice (`.coord-notice`)
Trip-level band carrying the coordination state ADR-003 § *Decision 3* makes **pull-based**:
there is no server and no push channel, so an async traveler learns a change is pending by
opening the site. The state has to be complete on open, which is what every rule below follows
from. **The engine writes the band, and the build writes only its place.** The `site` build puts
`<!--tp:notice-->` where the band goes and writes no band, no rule or script for one, and the
class token nowhere in the page; at each push `scripts/publish-trip-site.sh` fills that
placeholder, in the copy of the page it pushes, from the records it reads.

- Written **only** where the state the engine stamps is `pending`, `dropped` or `updated`
- Placement: immediately after the Hero Section, before the Overview Dashboard — where the build puts `<!--tp:notice-->`
- Three variants: `.coord-notice.is-pending` · `.coord-notice.is-dropped` · `.coord-notice.is-updated`
- Content: a static label string + the date the state began — the open change's date on `is-pending`, the publish date on `is-updated`. On `is-dropped`, the band says the proposed change was not made and shows the published plan's publish date; the date the state began, when a push first said so, is carried for the decay and not shown. **Nothing else**: the change's number, the approval count and the code are on the version line the engine writes at `<!--tp:version-->`
- No link, no expander, no traveler control — the state is complete on open or it is not delivered

**Placement is derived, not chosen.** The Hero is `100svh`, so a band *inside* it competes with
the hero content; a band below the Overview Dashboard is below the fold on mobile. Directly after
the Hero is the first position reached by the initial scroll gesture at every §4 breakpoint.

**The `is-updated` and `is-dropped` variants decay, and the decay is evaluated at open rather than at build.**
Window **W = 7 days** from the date the state began — the date `is-updated` states, and on `is-dropped` the date a push first said the change was not made; past it the engine's script removes the band at open. Seven is the
minimum that works rather than a round number: pull-based means a traveler learns of a change
only by opening the site, so the notice must survive at least one full weekly open cycle or an
async traveler misses it between opens. Comparing the stamped date against the
reader's own clock is **local computation over baked bytes, not a fetch**, so ADR-002 §
*Decision 2* — which governs fetches — is untouched. A window evaluated at build time would
freeze: a site built six months ago would still announce itself as recently updated.

**Absent a pending change, a change recently dropped or a recent update, NOTHING IS EMITTED.** Where the stamped state is
`none`, the engine's notice block is empty: **no node, no CSS rule and no script branch** for this
component. Not `display:none`, not an empty container, not a zero-height div — non-emission. On
this artifact that is a byte-level property rather than a stylistic preference: the site is a
single self-contained file encrypted wholesale (§8), so a hidden-but-present element changes the
plaintext, changes the ciphertext, and produces a publish diff on a trip with no coordination
activity at all. The page the build writes carries no band in any state, so the
itinerary-content projection in `scripts/publish-trip-site.sh`, which excises this band by the
`coord-notice` class token, finds nothing to excise in it and is exactly what it was before this
component existed.

**The band carries no plan content, and that is a construction rather than a review finding.**
On the site's page its entire data input is `{state, date}`, and on `is-dropped` the publish date as well. The version line adds the change's number,
the plan's code and, on a trip that declares approvers, the approval count, where the number and
the count are numbers and the code is a digest from which no plan content can be read. There is no
slot for a venue, a person, a time or a *what moved*, and the label strings are fixed words from one
table in `scripts/publish-trip-site.sh`, each held to a closed character set before it is written,
rather than values interpolated from plan content — so it cannot emit a member of the ADR-008
non-publishable class, and it needs no privacy mechanism of its own. ADR-003 § *Decision 2* has the
organizer share the proposed change out of band; this band says only that there is one.

**The approval count is on the version line, and only where the trip declares approvers.** The
engine writes the version line at `<!--tp:version-->` on every page it pushes: the change's number,
its dates and the plan's code. Where the trip declares approvers, the line for a published version
carries one static statement and the two values: **Approvals, as stated by the organizer:** the
count, and the plan's code as a grouped eight-character prefix beside the full code. Where it
declares none, the line carries the code without the statement or the count. The statement names
the organizer as the source of the count and shows no threshold; it never says that travellers
approved, because every approval it counts is the organizer's statement on a traveller's behalf.
The prefix is for comparison by eye, and a comparison by eye is bounded by it: it catches an honest
mistake, not a forgery.

**The band's markup stays flat** — no element inside it carries the band's own tag name — **and its
content stays inside the excision cap** the publish script declares for this band. Both bound the
itinerary projection, which excises the band by a bounded, lazy match to the first closing tag of
the band's own name, so a nested element of that name, or a band longer than the cap, is left in
the digest. That projection is read now only where records an earlier version wrote are read:
when a gated command carries a trip over from them, and when `list` compares against one. No push
of a page keyed in this version's shape reads it — that page's key is a hash of its bytes as they
sit on disk, the band's among them.

**Neither §9 element table gains a row.** This component is **site-additive scaffolding**, which §9.2
permits in terms. §9.2's completeness rule is surjective plan → site, so an element with no
`final-itinerary.md` source needs no mapping-table row; §9.3's exclusion list is for plan
elements the site does not render, which this is not. Stated because editing both tables is the
obvious wrong move. Its §9 rows are the render table's `<coordination-notice>` rows, IDEATION's
and the plan modes', and both read `rendered`: the build writes the notice's place in every state it
builds, the engine's stamp fills it in every phase, and the block it writes is empty where its state
is `none`.

**The state comes from one place, and this section does not say how it is derived.** The engine
derives the state and the date it states at each push, from the records `scripts/publish-trip-site.sh`
keeps; the `site` verb's section in `skills/trip/SKILL.md` declares that the build reads none of
them. This section owns where the notice goes, what it says and when it is written; it holds no
second copy of how the state is derived.

### Overview Dashboard
- Navy background, 4×2 card grid (responsive: 2-col on mobile, 1-col at 480px)
- Each card: date pip (colored dot) + day name (display sans) + highlights + booking action tag
- Watermark day number (display sans, 3.2rem, 5% opacity, z-index:0 behind text)
- Alert strip above grid for next booking deadline
- Cards clickable — navigate to that day

### Sticky Navigation
- Glassmorphism: `backdrop-filter:blur(20px) saturate(180%)` on dark bg at 96% opacity
- Pills with energy-level-colored underline on hover/active
- Desktop: full-width, pills spread evenly, sub-text showing day highlights (1200px+)
- Mobile: horizontal scroll, no scrollbar

### Day Hero Banner
- Unique gradient per day (`.bg-d1` through `.bg-dN`)
- Energy pill + date label + headline + tagline + summary stats
- Large watermark day number (mobile only, desktop hidden)
- Desktop: compact bar (~114px), click to expand tagline
- Mobile: full banner with tagline visible

### Day-Header Content Contract

The Day Hero Banner (above) renders two content elements — a **headline** and a
**tagline**. This contract governs what those two elements *say*. A day header is
the first thing a reader sees on each day's page; it must read as if a travel
editor wrote it, not as if a planning tool generated it. The failure this
prevents: headers that read as AI meta-commentary — narrating the plan, or the
tool that built it, instead of the day itself.

**The two parts**

| Element | What it is | Form | Example |
|---|---|---|---|
| **Headline** | The day's *theme* **or** its *anchor place* — the name of what the day is | A noun phrase, never a sentence. A neighborhood or pairing, a landmark, or a thematic name for the day. No verb-promise, no logistics list, no day-number prefix in the content itself. | `Tsukiji + Ginza` · `DisneySea` · `Arrival` · `A Slow Day, On Purpose` |
| **Tagline** | One editorial line about the day | One sentence, or two short ones. Speaks about the place and the day — its rhythm, its reason, the one thing worth knowing before you start. Concrete and useful; it earns its place. | `Jet lag will wake you at five — use it. The market is a morning thing, and after that the day loosens on purpose.` |

**What "editorial travel voice" means here**

- **Addresses the reader about the destination** — a magazine standfirst, or a
  friend who has been there. Second person or plain declarative.
- **Concrete.** It names a real thing: a time window, a neighborhood, a sensory
  detail, a constraint made human ("your body thinks it's 2 AM").
- **Has a point of view.** It knows *why* the day is shaped this way and says so
  plainly, without hedging.
- **Earns its place.** Delete it and the reader loses orientation — not just a
  flourish. If the line would fit any day of any trip, it is filler; cut it.
- **Present, active energy** where it's natural ("Land, eat, sleep." "Use it.").

**Banned — meta / AI phrasing.** A header must never break the fourth wall
(reveal itself as generated) or narrate the plan instead of the trip. The
following patterns are prohibited in both the headline and the tagline:

| # | Banned pattern | Why it fails | Do not write |
|---|---|---|---|
| B1 | Design / optimization meta-talk | Describes the plan's construction, not the day | "This day is designed to…", "an optimized itinerary", "carefully balanced", "we've structured this day so that…", "strategically scheduled" |
| B2 | Assistant / concierge framing | The voice of a chatbot, not an editor | "Here's your…", "we've curated…", "we've hand-picked…", "get ready to…", "enjoy your…" |
| B3 | Generator self-reference | Reveals the header was machine-made | "AI-generated", "based on your preferences", "tailored to your group", "as requested" |
| B4 | Empty hype with no referent | Travel-brochure filler that states nothing true | "unforgettable", "the perfect day", "a magical experience", "immerse yourself", "hidden gems", "a feast for the senses" |
| B5 | Logistics-as-headline | The schedule already lists the day's mechanics | a headline that em-dash-lists the plan: "Breakfast, then the museum, then dinner — with a rest in between" |
| B6 | Scaffold labels leaking into prose | Emits the template instead of the content | the words "Theme:", "Day type:", or placeholder text like "One honest line about…" appearing in the rendered tagline |

**Voice exemplars.** Each pair is the same day written two ways. The ✗ column is
the failure the contract exists to stop; the tag names the ban rule it trips.

| Day shape | ✗ AI-notes (banned) | ✓ Editorial voice |
|---|---|---|
| Arrival, after a long flight | **Your Optimized Arrival Experience** <br> *This day is thoughtfully designed to ease you into your trip and help you recover from your long flight.* <br> — trips B1 | **Arrival** <br> *You land at four, but your body says it's the middle of the night. Adrenaline carries about ninety minutes — eat something close and sleep before it makes the choice for you.* |
| Market morning, slow afternoon | **A Curated Day of Local Culture & Cuisine** <br> *Get ready to immerse yourself in an unforgettable culinary adventure through the city's most iconic market!* <br> — trips B2, B4 | **Tsukiji + Ginza** <br> *Jet lag will wake you at five — use it. The market is a morning thing; after that the day loosens on purpose, and a cool department-store floor is minutes away when the heat lands.* |
| Full theme-park day | **Maximizing Your Theme-Park Value** <br> *We've strategically structured this high-energy day to optimize your time and make the most of your park experience.* <br> — trips B1, B2 | **DisneySea** <br> *One park, one day, no second act. Be at the gate for rope-drop, ride the headliner first, then let the afternoon heat set the pace.* |
| Peak day with a special dinner | **The Perfect Peak Day** <br> *Immerse yourself in a magical, unforgettable experience showcasing the very best the city has to offer!* <br> — trips B4 | **Ghibli + Shibuya** <br> *The tickets you booked months ago. The morning is slow and green; the night is the dinner you'll still be describing when you're home.* |
| Departure / travel-out day | **Efficient Departure Logistics** <br> *This carefully planned day ensures a smooth, stress-free transition to the airport based on your preferences.* <br> — trips B1, B3 | **Departure** <br> *One last breakfast at the market, then the airport train while the city is still yawning. Pack the night before — morning-you will be grateful.* |
| A deliberate rest day | **A Balanced Recovery Day for Optimal Rest** <br> *Recharge and rejuvenate with this thoughtfully curated day of relaxation and self-care.* <br> — trips B2, B4 | **A Slow Day, On Purpose** <br> *Nothing here is required. A late lunch, the pool, a nap — this is the day that makes the last three possible.* |

**Worked before / after.** A real market-and-neighborhood day (jet-lagged early
wake, market breakfast, no trains, a mandatory afternoon rest, department-store
AC when midday turns hot):

*Before — AI-notes:*

> **Day 2 — Thu, Jul 16 — An Optimized Day of Market Exploration and Neighborhood Immersion**
> *Theme: This day is carefully designed to balance a high-energy morning at the market with a relaxed, curated afternoon, optimized to accommodate the group's rest needs while maximizing cultural exposure.*

The headline is a sentence-shaped mission statement (B1, B5); the tagline
narrates the plan's *design* ("designed to balance", "optimized to", "curated")
rather than the day (B1, B2). Nothing in it could only be true of *this* day.

*After — editorial voice:*

> **Day 2 — Thu, Jul 16 — Tsukiji + Ginza**
> *Theme: Jet lag wakes everyone at five — use it. The market is best before the heat, and the rest of the day slows on purpose: no trains, no far neighborhoods, just a cool floor to duck into when midday turns red.*

The headline names the day (anchor places). The tagline is concrete (five AM,
the heat, no trains), has a point of view (the slow afternoon is deliberate), and
would fit no other day of the trip.

### Day Grid
- **Desktop 1200px+:** `grid-template-columns: 1fr 1.3fr 1fr 0.8fr` (schedule · highlights · food · map)
- **Tablet 769-1200px:** `1fr 1.2fr 1fr` (map goes full-width at bottom)
- **Mobile ≤768px:** single column

### Featured Stop Cards (`.act-card`)
Structure:
```
.act-vis      — Emoji gradient banner (80px mobile, 32px desktop compact, 60px expanded)
.act-body
  .act-links  — Website/Tickets pills (absolute top-right, via JS wrapping); the map link is the standard .map-link, a sibling of this cluster (see Map-Link Component) and exempt from the compact-hide
  .act-kicker — Category · Location (uppercase, muted)
  .card-transit — Mode + time from hotel (the stay `reference/data-model.md` → "Which stay a night is spent at" gives for that time of day, where the plan names several)
  .act-name   — Venue name (display serif)
  .act-desc   — Description (hidden when compact)
  .act-meta   — Duration + cost (hidden when compact)
  .book-status — Booking tier pill
  .act-tip    — Insider tip (gold-bordered box, hidden when compact)
  .act-timing — Best time (muted, hidden when compact)
  .act-group  — Group fit tags (colored pills, hidden when compact)
```
- Desktop: compact by default, click to expand (`card-open` class)
- Mobile: always fully expanded
- Side-by-side: JS wraps in `.act-card-row` (flex-wrap, min-width:180px per card)

### Mini Cards (`.act-mini`)
Compact always. Two-column grid in `.alt-grid`. Structure:
```
.mini-em    — Emoji icon
.mini-body
  .mini-name    — Venue name (plain text; the map link is the sibling .map-link, see Map-Link Component)
  .mini-sub     — Category · Area
  .card-transit — Mode + time
  .mini-note    — Short description
  .book-status  — Booking tier pill
  .mini-links   — Optional extra links (website / booking); the standard .map-link is separate and always present
```

### Food Cards (`.food-card`)
Two-column grid in `.meal-cards`. Structure:
```
.fc-tag     — Option letter (A/B/C, absolute top-right)
.fc-em      — Emoji
.fc-name    — Restaurant name (display serif)
.fc-type    — Cuisine · qualifier (hidden desktop compact)
.fc-desc    — Description (hidden desktop compact)
.fc-foot    — Price + transit
.book-status — Booking tier pill
.fc-links   — Site links (absolute top-right on desktop); the map link is the standard .map-link, adjacent (see Map-Link Component)
```

### Night Cards (`.night-card`)
Dark background (navy). Structure:
```
.nc-em    — Emoji
.nc-name  — Venue name (display serif)
.nc-meta  — Location · details
.nc-desc  — Description (hidden desktop compact)
.nc-links — Standard .map-link (see Map-Link Component)
.nc-who   — Whose night: the subgroup members verbatim, or "whole group"
```

**Placement — the nightlife band (`.night-zone`).** Night Cards render in a nightlife band: a
region of the day body, rendered after the day's primary content region — after the day grid on
an unsplit or partially-split day, and after `.split-day` on a fully-split one, where the day
grid is omitted. The band renders on **every** day whose `final-itinerary.md` carries a
`**Nightlife**` block with content, and it is the unit the viewport-fit collapse priority
already names as "nightlife". On a split night each card's `.nc-who` carries the same verbatim
members string `.track-label` carries above it, so a reader matches a night card to its track
column by identical text.

### Section Toggles
Used for alternative venue sections (coffee, nearby stops, outdoor/indoor):
```html
<div class="sec-toggle" onclick="this.classList.toggle('open')">
  <span class="st-icon">☕</span>
  <span class="st-label">Nearby Coffee</span>
  <span class="st-meta">2 cards</span>
  <span class="st-chev">▾</span>
</div>
<div class="sec-body"><!-- mini-cards here --></div>
```
- CSS: `.sec-body{display:none}` / `.sec-toggle.open+.sec-body{display:block}`
- Desktop: managed by `fitDayToViewport` JS (expand/collapse to fit screen)
- Mobile: always collapsed, click to expand

### Meal Toggles
```html
<div class="meal-toggle" onclick="this.classList.toggle('open')">
  <span class="mt-icon">🌅</span>
  <span class="mt-label">Breakfast</span>
  <span class="mt-pick">Full Market Wander</span>
  <span class="mt-chev">▾</span>
</div>
<div class="meal-cards-wrap"><!-- meal-label + food-cards --></div>
```

### Collapsible Boxes (Desktop)
| Element | Collapsed | Expand | Click handler |
|---|---|---|---|
| `.prep-box` | 28px (header only) | `max-height:500px` | `.prep-open` class |
| `.transport-box` | 40px (header only) | `max-height:200px`, and `none` on a day that changes lodging | `.prep-open` class |
| `.split-panel .warn-box` | 22px | `max-height:300px` | `.prep-open` class |

### Heat/Weather Strip
Gradient bar showing thermal zones across the day:
- Green (safe outdoor) → Red (indoor required) → Amber (evening possible)
- Desktop: legend hidden for space. Mobile: legend visible.

### Maps
Every map on the page follows this section: a day's map, a split-day track's, and the overview map
where the page has one.

**The build writes a map's data, and the engine draws it.** The background is OpenFreeMap's Positron
style, drawn by MapLibre GL; it needs no key and no account. A map is one block:

```html
<div class="map-zone">
  <div class="map-canvas"></div>
  <script type="application/json" class="map-data">
  {"label": "Day 2 map",
   "stops": [{"name": "Tsukiji Outer Market", "at": [35.6655, 139.7707], "type": "star"},
             {"name": "Kagari Ramen", "at": [35.6721, 139.7653], "type": "food"}],
   "others": [{"name": "Kabukiza Theatre", "at": [35.6695, 139.7677]}]}
  </script>
</div>
```

- `stops`: the main stops, in visiting order. A dashed line joins them, and each is a circle colored
  by its `type`: `star` red, `food` gold, `hotel` navy, `night` purple, `other` gray.
- `others`: side items and alternatives. Each is a separate blue circle (`#0EA5E9`), off the line.
- `at`: latitude, then longitude, in decimal degrees. `label` names the map for a screen reader.
- A `<` in a name or a label is written `\u003c`, because a browser can end the block at one.

**The slot.** The page carries `<!--tp:map-->` exactly once, after its last map and before
`<!--tp:version-->`. After every build and every patch, run `scripts/inline-site-map.sh <page>`. It
fills the slot with the engine's pinned library and `assets/site-map/site-map.js`, which draws every
map; run again on an unchanged page, it writes nothing. The page loads no other map library, no copy
of this one from a CDN, and names no tile address: `site-map.js` names the tile source, once, and
reads the style and its tile description each time the page is opened. The filled slot is one block
of about 0.4 MB, so find it with `grep -n '<!--tp:map-->'`, read and patch only the lines above it,
and never edit inside it.

**What a reader sees.** Every map shows its credit: OpenFreeMap © OpenMapTiles © OpenStreetMap
contributors. When a map cannot load, the rest of the page is unaffected and every `.map-link` still
works:

| What failed | What the map shows |
|---|---|
| The style or the tile description cannot be reached or read | The stops and the line on a plain background, and "The map background did not load. Each stop's Map link still works." The map asks again every 12 seconds while it is on screen, and uses a late answer: any tile or tile description, and a style that takes no more than a minute |
| The tile host answers, but not with a map tile | The same |
| The browser has no WebGL, or is too old to unpack the library (before Safari 16.4, Chrome 103 or Firefox 113) | "The map could not be drawn here. Each stop's Map link still works." |

- Desktop: in grid column 4, flex-stretches to fill height. The page's own CSS sizes `.map-zone`
- Mobile: hidden by default, "View Day Map" trigger button
- Each map is drawn when it nears the screen. Past six drawn at once, one that is off screen is put away, and drawn again when it returns

### Booking Checklist
- Dark background (navy2)
- Groups sorted by action date with emoji headers
- Each item: checkbox + venue + booking date/time + website link + booking rule
- localStorage persistence per trip (rename key per destination)
- Progress bar with gradient fill
- Desktop: inline section at page bottom (or slide-up overlay on mobile)

**Derives from tracked event status.** The checklist, book-by dates,
"needs booking" flags, and the per-item links are not authored independently —
they derive from per-event status in `outputs/event-status.md` (the
persist-mutable status layer; see `reference/data-architecture.md`
§ *Lifecycle Classes*). The rules:

- **An item appears on the checklist only if it "needs booking"** —
  `status = planned` **and** `requires booking? = yes`. Those are the open
  bookings the user still has to act on.
- **`firmed`, `locked`, and `option` events never show as "needs booking."**
  A `locked` event is already booked (show it as booked / done, or omit it from
  the open list); a `firmed` event has nothing to book; an `option` is an
  alternative, not a primary slot, so it carries no booking obligation. None of
  these belong in the "still to book" set.
- **"All booked" / empty checklist** is the rendering of *all events locked* —
  no `planned`-needs-booking event remains. The progress bar reaches 100% when
  that set is empty, even if the itinerary still contains `firmed` and `option`
  events (those are not outstanding bookings).
- **Booking-status pills elsewhere on the site** (the advance / book-ahead /
  walk-up / open tiers on each card — see Booking Status Colors) read from the
  same status: a `planned`-needs-booking card shows its booking tier; a `locked`
  card shows as booked; `firmed`/`option` cards do not show a "needs booking"
  state.

The site is a read surface for status — it never writes `event-status.md`. The
hub is the **primary writer** of that file (the validator only reads it; the
enrichment agent may seed initial `locked` rows on setup); the site renders what
the hub has recorded.

### Map-Link Component

Every event on the site carries the **same** map-link treatment: a single standard `.map-link`
element. This replaces the former per-tier ad-hoc links — the map pill inside the featured-stop
link cluster, the map link embedded in the mini-card name, the food-card link cluster, and the
night-card links — which rendered maps four different ways and let some cards ship with no map
link at all.

**What is an event.** An *event* is any itinerary element that names a venue with a physical
location and renders as a card — a **featured stop**, a **mini / alternative / bailout** card, a
**food** card, or a **night** card — including **each per-track venue on a split day**. Every event
is a place a traveler navigates *to*, so every event card carries **exactly one** `.map-link`.
Transit connectors — the mode-and-time transit field, and route/direction links — are **not**
events (they describe movement *between* events, not a destination) and carry no `.map-link`.

**The location invariant.** Every event card resolves to a map link. A card whose venue has
neither a map URL nor an official-site URL is a broken card. This is an audited invariant — the
validator treats a missing or unresolvable link as a hard failure.

**What it renders.** One anchor:

    <a class="map-link" href="{maps_url}" target="_blank" rel="noopener">📍 Map</a>

- A pin glyph + the label **Map** — concise and legible at every card scale (featured, mini, food,
  night).
- `href` = the venue's map URL, **sourced from `outputs/links-reference.md`** (the canonical venue
  list): the venue's Google Maps URL, or — when that venue has no map pin (an in-park venue, or a
  service reachable only via an official page) — its official-site URL as the fallback. The href is
  **never hand-authored per card**: the site reads it from `links-reference.md`, so one venue has
  one URL everywhere it appears.
- **Resolved by venue key, never by display name.** The event carries the venue's `ven-<token>` in
  `outputs/event-status.md`, and `links-reference.md` declares the same key as its own key column;
  the site joins the two on that token. It does **not** match the venue's rendered name against the
  link list — one venue can carry more than one display string across artifacts, so a name match
  both misses links that exist and invents matches that do not. This is what makes "one venue, one
  URL" hold by construction rather than by care, and what makes the validator's unresolvable set
  decidable.

**Placement and visibility.**
- On tiers that also carry website / tickets / booking links (featured stops, food cards), those
  extra links stay in the tier's existing link cluster (`.act-links`, `.fc-links`); the `.map-link`
  sits **adjacent to** that cluster as a **sibling element, not inside it**. On tiers without a standing
  website / tickets cluster (mini, night), the `.map-link` is the primary link affordance; a
  mini card may still carry optional extra links (`.mini-links`) beside it.
- **Always reachable, even when a card is compact.** The desktop compact/collapse rules hide a
  featured stop's description, meta, tips, and its extra-links cluster (`.act-links`). Because the
  `.map-link` is a **sibling** of that cluster — not a child — the existing `display:none` on
  `.act-links` leaves it visible with no extra CSS. **Do not add `.map-link` to any compact-hide
  selector**: a reader must be able to navigate to any venue without expanding the card.
- **Mini cards:** the venue name (`.mini-name`) is **plain text**; the map link is the sibling
  `.map-link`, not a link embedded in the name.
- **Print:** the `.map-link` prints (a usable URL on paper). It is a per-card affordance, distinct
  from the day map (`.map-zone`) that print styles hide — hiding the day map does not hide
  the per-card map links.

**Not the day map.** The `.map-link` is the per-event navigation link. It is separate from the
day-map visual (see **Maps** above), which plots the day's route. The two are independent:
the day map may be collapsed or hidden without removing any event's `.map-link`.

### Split-Day Component

Some days divide the group into parallel tracks — a subgroup does one thing while another does
something else, then they rejoin. The site renders this as a **single day** with a first-class
**split-day region**: N ≥ 2 labeled track columns side by side, each self-contained with its own
stops, its own map, and its named endpoints. This replaces the former treatment of duplicating the
whole day into one full page per subgroup ("take the version for your group"), which forced the
reader to work out which page was theirs and made who-is-on-which-track invisible at a glance.

**Where the data comes from.** The split-day region renders **from the hub's Parallel Track
blocks** — on a split day the itinerary already carries one Parallel Track block per track (subgroup
members, grain, trigger, named venues with timing, and rejoin logistics). The component renders those
blocks: **one Parallel Track block → one track column.** It introduces no new data and never
duplicates the day.

**Structure.** A `.split-day` region — full-width, within the one-day viewport — containing:

- `.split-point` — a shared lead-in naming the place and time the group divides (e.g.
  "Hotel · ~1:30 PM", or the stay by its place, where the plan names several). The whole-group
  portion of the day that precedes the split renders normally in the day grid above; when the entire day is split, the day grid is omitted and `.split-day` is the
  day body.
- N `.track-col` columns, one per Parallel Track block, laid side by side. Each column holds:
  - `.track-label` — the subgroup members, verbatim (e.g. "Sam · Pat · Riley"). This is what makes
    who-is-on-which-track legible at a glance.
  - `.track-grain` — a small badge: single / small-group / full-group.
  - `.track-why` — a one-line muted kicker from the block's trigger (why this track exists).
    Optional; omit when absent.
  - `.track-stops` — the block's named venues, in order, each rendered as an event card using the
    existing card tiers (mini card by default for column fit; a featured card for the track's anchor
    stop — no new card type). **Every stop carries the standard `.map-link`** (see Map-Link
    Component), sourced from `outputs/links-reference.md` — one venue, one URL, everywhere it appears.
  - `.track-map` — the track's **own** map (a `.map-zone` instance; see Maps), plotting only
    this track's stops plus its rejoin point. Each track has its own map.
  - `.track-rejoin` — the named rejoin endpoint and timing, from the block's rejoin logistics (e.g.
    "Rejoin: Hotel · ~noon next day", or the stay by its place, where the plan names several).
    Same-day or next-day.

**Named endpoints.** Every track states two named endpoints: the shared **split point** (where it
starts) and its **rejoin point** (where and when it reconverges). Neither is a vague "meet up
later" — both are named places with times, taken straight from the Parallel Track block.

**One day, one header.** A split day keeps a single day section and a single day header; the header
names the split (e.g. "PokePark AM · Split PM"). The day is never duplicated into per-subgroup
pages — the split lives in the body, expressed as parallel columns.

**Not rendered.** The Parallel Track block's *Whole-group bound* and *Needs honored* fields are audit
confirmations (for the validator), not reader content; the component does not render them.

**Distinct from `.split-panel`.** The `.split-day` region (parallel tracks) is unrelated to the
`.split-panel .warn-box` collapsible caution box above — different components; they share no
selectors.

### Group Shortlist (`.group-shortlist`)

The destination shortlist, `outputs/destination-shortlist.md`, as its agent wrote it, in IDEATION
with no destination recorded and in no other state (§ 9.2). It is group-only: its root carries
`group-shortlist` in every state it renders, its empty and degraded states included, and each part
below carries its own class, which the same fence lists (§ *Group-only components*). It serves the
pre-plan page's design intent (*Hero Section*): the group deciding together, seeing the ranked
options and who would love or skip each.

- **Placement:** directly after the Hero Section.
- **Title and standfirst:** the shortlist's H1 without its `[DERIVED]` mark, which is provenance
  metadata, and the blockquote beneath it.
- `.gs-ranked` — the ranked candidates in the agent's order, each entry's text as written; nothing
  is turned into a score, a bar or a badge.
- `.gs-vetoes` — the applied vetoes as written. A veto whose reason the writer withheld reads
  exactly as one given with no reason.
- `.gs-coverage` — conflicts and coverage, as written.
- **Not rendered:** `Handoff to DISCOVERY` and the frontmatter (§ 9.3).

**Its states, none inferred from which files exist.** Present with a ranking: the parts above.
Present with an empty ranking: the ranked part carries `is-empty` beside `gs-ranked`, with the
agent's own text for the empty result, and the vetoes, gaps and request render as written. Absent:
the root carries `is-degraded` beside `group-shortlist`, with one static line saying the group's
shortlist has not been put together yet and no engine command; the walk reports the degraded read,
and the `site` verb names `/trip ideas`.

### Group-only components

**A section the private-site record keeps off every public page carries its token as a class on its
root element, in every state it renders, its empty and degraded states included.** `publish
--plaintext` reads this fence and refuses a render in which any start tag carries a listed token as a
class (`ADR-030` § 6 safeguard 2): by structure, never by value, never by redaction. A component is
group-only when that record admits its content to the private site and keeps it off every public page;
the rows are its instances. A component this fence does not name is not refused, so one is added here in
the commit that first renders it. The shortlist's parts are listed beside its root, so a part rendered
without the root is refused by its own token. Any one listed component refuses, and every one present is named; no
member outranks another, because each resolves to the same refusal.

The refusal reads the page's start tags. It refuses a start tag carrying a listed token as a class; a
srcdoc attribute; a src or data on an iframe, frame, object or embed, or a meta refresh URL, whose scheme
is not http or https; an href, xlink:href, action or formaction on an a, area, form, button or input whose
scheme is not http, https, mailto or tel; an animate or set that sets an href or xlink:href to such a
URL; and a page it cannot read in full, one opening with a UTF-16 or UTF-32 byte-order mark included. Anything else is not read: a script building markup at run time, an
image (an SVG data: image included), group content rendered without its token, or any other URL. It reads
start tags as a browser's tokenizer does, through comments, scripts and templates alike: each class
attribute with its character references decoded, and again after JavaScript string escapes, octal ones
included, are decoded; each URL as a browser's URL parser reads it, so a URL with no scheme names another
document and is not refused. A refused srcdoc or URL holds or opens a document the refusal does not
read, so the page is refused as undetermined, whatever frame that document would open into. Group content
rendered without its token is what this section's render contract binds.

Content the plan itself carries for the group, a marked desire or a shared occasion, has no token of its
own: the refusal keys on the group contacts section. That holds by the order two cards ship in — the
share-mark card ships with or after the group-contacts card — and not by anything the hub reads. Its
consequence is stated here because no card can choose it away: from the group-contacts card on, that
section renders in every state the site builds (`ADR-031`), so `--plaintext` refuses every render, a solo
trip's included. Changing that takes a record.

```group-only-components
# component
group-shortlist
gs-ranked
gs-vetoes
gs-coverage
group-snapshot
group-contacts
```

---

## 4. Responsive Architecture

### Desktop (min-width:769px) — One Day Per Viewport

**Viewport-fit hierarchy:**
1. Start with all sections expanded
2. Measure natural height vs viewport (`window.innerHeight - nav.offsetHeight`)
3. Collapse in priority order until content fits: nightlife → sec-toggles → meal-toggles

**Key CSS:**
```css
.day-section { min-height: calc(100svh - var(--nav-h)); display:flex; flex-direction:column }
.day-body { flex:1; display:flex; flex-direction:column }
.day-grid { flex:1 }
.reveal { opacity:1 !important; transform:none !important } /* no scroll animation */
```

**Cards compact by default:**
```css
.act-card .act-desc, .act-card .act-meta, .act-card .act-tip,
.act-card .act-timing, .act-card .act-group, .act-card .act-links { display:none }
.act-card.card-open [above selectors] { display:block }
```

**JS triggers:** `window.load` (with readyState check) + `window.resize` (debounced 300ms)

### Tablet (769-1200px)
- 3-column grid, map full-width at bottom
- Featured stops stack vertically (no side-by-side)
- Must go AFTER desktop block in CSS (cascade override)

### Mobile (≤768px)
- Single column, all desktop rules overridden with `!important`:
  ```css
  .day-section { height:auto !important; min-height:auto; overflow:visible !important }
  .day-body { display:block !important; flex:none !important }
  ```
- Progressive disclosure: sec-toggle, meal-toggle, show-more-tl, map-trigger all visible and functional
- Bottom nav: Map / Eat / Schedule / Bookings
- One day at a time: `.day-section{display:none}` / `.mob-active{display:block}`

### Print
```css
@media print {
  .day-nav, .bottom-nav, .map-zone, .booking-overlay { display:none !important }
  .day-section { display:block !important; page-break-inside:avoid }
  .day-grid { grid-template-columns:1fr !important }
  .reveal { opacity:1 !important; transform:none !important }
}
```

### Split-Day Region

The `.split-day` region extends the one-day-per-viewport model — the whole day (shared portion +
split band) still targets a single viewport.

- **Desktop (≥769px):** track columns lay out side by side (`grid-template-columns: repeat(N, 1fr)`
  for N tracks) within the day viewport, below the shared-portion day grid. Each column carries its
  own `.map-zone` inline. Extend the viewport-fit collapse priority
  (nightlife → sec-toggles → meal-toggles) with **track maps last**: if the day still overflows,
  per-track maps collapse to a per-track "Show track map" trigger — maps are the core affordance of a
  split day, so they are the last thing collapsed. On a split day the day grid's own map column shows
  only the shared/whole-group route, or is omitted; the per-track maps are the day's maps.
- **Tablet (769–1200px):** track columns **stack** (one per row), each a full-width labeled block
  with its stops, then its `.map-zone` full-width below — matching the tablet convention that the map
  drops to full width at the bottom. Labels keep each track legible when stacked.
- **Mobile (≤768px):** tracks stack, one labeled block each, inside the single active `.day-section`
  (one day at a time is preserved). Each track's map sits behind a per-track "View map" trigger
  (tap-to-show), matching the mobile map-trigger pattern; each stop's `.map-link` stays visible.
- **Print:** tracks print stacked and labeled; per-track `.map-zone` maps are hidden (as all
  maps are in print), and each stop's `.map-link` prints as a usable URL.

---

## 5. Scroll & Navigation

| Scenario | Behavior |
|---|---|
| Fresh visit | Hero at top, no auto-jump |
| Refresh within 5 min | Restore scroll position (sessionStorage) |
| Stale session (>5 min) | Start from top |
| Nav pill click (desktop) | Smooth scroll to day hero |
| Nav pill click (mobile) | Show that day, hide others |
| Hash link (#day3) | Scroll to that day |
| Window resize | Re-run fitDayToViewport (debounced) |

---

## 6. Animations

| Animation | Trigger | CSS |
|---|---|---|
| `fadeup` | Hero children on load | `opacity:0 → 1`, `translateY(24px) → 0`, staggered 0.1s |
| `bounce` | "Scroll ↓" text | `translateY(0 → 8px)`, infinite 2.5s |
| `reveal` | Scroll into viewport | `opacity:0 → 1`, `translateY(30px) → 0`, 0.6s ease. Disabled on desktop (forced visible). |
| Card hover | Mouse enter | `translateY(-3px)`, shadow elevation |
| Toggle chevron | `.open` class | `rotate(180deg)`, 0.25s |

---

## 7. Destination-Specific Elements

These change per trip — everything else stays the same:

| Element | Tokyo Example | What Changes |
|---|---|---|
| `--accent` | `#BC002D` (Japanese red) | Color palette per destination |
| Hero background | Navy → deep red → red gradient | Gradient that evokes destination |
| Hero decorative | `.hero-kana` (東京), `.hero-sun` (radial glow) | Destination-specific CSS art |
| Font choice (display) | Bebas Neue | Typography that matches mood |
| `.act-vis` gradients | `.av-temple`, `.av-disney`, etc. | Activity-specific card header colors |
| Day hero gradients | `.bg-d1` through `.bg-d8` | Unique gradient per day |
| Energy level names | Survival, Fragile, Building, Peak... | Jet lag / climate specific labels |
| Heat strip colors | Green/Red/Amber thermal zones | Climate-specific zone visualization |
| Booking checklist dates | Tokyo venue-specific dates | Destination booking windows |

**In IDEATION these take a declared neutral default** (`ADR-031` § 2): `--accent` and
`--accent-deep` take § 2's `--gold` and `--navy2`; the hero background keeps § 3's gradient over
those values; no hero decorative is emitted; and the display-sans role takes the body sans family,
so no mood face loads. The table's other rows have no component in IDEATION (§ 9.2) and take no
default. A destination in play does not lift it: the page names that destination as under
consideration, and styling it would read as chosen. A build in a plan mode writes this table's
destination values over every neutral default, including on the page it patches from an IDEATION
build with a destination in play; that lift is stated here and graded by no check.

---

## 8. File Structure for Site Generation

```
trips/<destination>-<year>/
├── outputs/<destination>-travel-site.html   ← Source file (plaintext, stays local, git-ignored)
└── .publish/                                ← per-trip public repo working copy (git-ignored)
    ├── .git/
    └── index.html                           ← ENCRYPTED artifact — ciphertext only, never plaintext
```

The published `index.html` is the **encrypted** output of the source file, not a raw copy: the publish flow passphrase-gates the site (StatiCrypt) and pushes only ciphertext, so the design system above is what the viewer sees *after* decrypting in-browser. See the publish flow in `CLAUDE.md`.

Site is a single self-contained HTML file. External dependencies:
- Google Fonts (3 families via CDN)
- OpenFreeMap's map style and tiles, read when the page is opened. MapLibre GL, which draws them, is inside the file (§ 3 *Maps*)
- One build step, `scripts/inline-site-map.sh`, and no framework. Works offline, except fonts and map backgrounds

---

## 9. Plan/Site Single-Sourcing & Round-Trip Fidelity

The site is a **rendering of the plan, single-sourced from `outputs/`.** It reads the plan
artifacts and renders them; it never authors plan content of its own and never writes back to any
`outputs/` file. §3's Booking Checklist already establishes this read-surface principle for one
slice — booking status derives from `event-status.md`, and the site never writes it. This section
generalizes that principle to the **entire** plan: every element the site shows traces to an
authoritative `outputs/` artifact, and nothing in `final-itinerary.md` is silently dropped on the
way to the page.

### 9.1 Single-source authority — which artifact owns which element

Each site element has exactly one authoritative source. Where two artifacts could carry the same
fact, the authority column decides and the others are read-only consumers of it (one source per
fact).

| Site element | Authoritative artifact | The site reads it for |
|---|---|---|
| Itinerary structure — days, day headers, anchors, supporting stops, bailouts, alternatives, food, transit, nightlife, and **every track of a split day** | `final-itinerary.md` | The plan content and its per-day shape |
| Every venue link — each `.map-link` href, plus website / tickets / booking links | `links-reference.md` | One URL per venue, everywhere it appears — resolved by venue key (§3) |
| Day assignment + deduplication — which venue sits on which day, the appears-at-most-twice rule, anchor vs. alternative/bailout placement | `venue-matrix.md` | Placing a venue on the right day, not double-showing it |
| Booking status, "needs booking" flags, checklist membership, per-card booking-tier pills | `event-status.md` | Whether an event is booked / to-book / settled (per §3's read-surface rule) |
| Group (names and total only, below), dates, home base (each stay and its nights, where there are several), trip-level hard constraints — hero + overview facts | `trip-context.md` | Trip-level header and constraint framing |
| The destination shortlist — ranked candidates, vetoes, conflicts and coverage, in IDEATION with no destination recorded | `destination-shortlist.md` | The pre-plan shortlist section, rendered as its writer leaves it |

**What a build takes from `## Group`, in every state:** each person's name and
`- **Total travelers:**`, and nothing else — no relationship, no other column, no travel mode, no
subgroup note. A relationship shows only for a traveller who filed their own form, which a build
cannot read from this file (`ADR-031` § 2). A need, or who splits off with whom, shows for nobody
(`ADR-030` § 2), whichever cell or line it was written in. A day the group splits is read from
`final-itinerary.md`.

**One traveller's spending limit is taken from no line of `trip-context.md` or `final-itinerary.md`.**
Where an older trip's file or plan holds one, as in a day's *Constraint Compliance*, the page leaves it
out and does not say so.

Three artifacts are **authoritative internally but not reader-facing site content:**
`traveler-model.md` and `satisfaction-metrics.md` hold per-traveler needs, desires, and coverage, and
`traveler-documents.md` holds each traveller's passport answer and documents line.
They are the planner's internal view and carry personal detail that lives only in the working dir
and is never published — the site does **not** render them by default (see the Intentional-
Exclusion list in 9.3).

The rule, stated once: **the site renders `outputs/`; it writes none of it.** A build or update
reads these artifacts and produces the HTML — it never edits an `outputs/` file as a side effect.

**The machine-readable projection of this section.** The table above remains the authority for
which artifacts are publish-bound; the fence below is its projection, and the two are required to
agree. It exists so that the publish-bound artifact set has **one declared home**, and so a source
added to the build lands there rather than in whichever consumer needed it. **It is now an asserted
home.** `scripts/test-artifact-schema.sh` group `PB` resolves this fence and checks it against § 1.1
in both directions: every fence row has a class row carrying the same publishability, and every such
class row has a fence row. "The publish-bound artifact set is sourced from § 9.1" is a checked claim
rather than a stated one.

```publish-contract-artifacts
# artifact                          class
trip-context.md                     bound
outputs/final-itinerary.md          bound
outputs/links-reference.md          bound
outputs/venue-matrix.md             bound
outputs/event-status.md             bound
outputs/destination-shortlist.md    bound
outputs/traveler-model.md           internal-hard
outputs/satisfaction-metrics.md     internal-hard
outputs/traveler-documents.md       internal-hard
people/<person>.md                  internal-hard
groups/<group>.md                   internal-hard
people/.<person>.interviews         internal-hard
```

The `class` values are the closed four-value enum in `reference/data-architecture.md` § 5.1
(`bound` | `internal` | `internal-hard` | `output`). An `internal-hard` row is never rendered, and
its values reach a page only by the private-site reading that section states.

**Six classes carry `internal-hard`, and only three of them are § 9.3 exclusions.** That is not an
inconsistency, and the distinction is the reason this fence is asserted in **both** directions rather
than only against what the build reads. `outputs/traveler-model.md`,
`outputs/satisfaction-metrics.md` and `outputs/traveler-documents.md` sit inside a trip's `outputs/`, which is the directory the build
walks — so they must be *named* as exclusions or 9.2's completeness rule would read them as silent
drops. **`people/<person>.md`, `groups/<group>.md` and `people/.<person>.interviews` are not
per-trip artifacts at all**: they are the durable person record, the reusable-group record and a
person's file of interview entries, held at the repo root outside every trip, and no build input set
ever reaches any of them. Listing them in 9.3 would assert that the build
considered and declined them, which is the opposite of true. **They are here because group `PB`
compares this fence against § 1.1's publish column in both directions** — a class carrying a declared
publishability and no fence row is a failure whether or not the site build can see it, and that is
what keeps this the single home of the assignment rather than a list of what the renderer happens to
touch. **The cross-trip half of that set grows with the model rather than staying at one**, which is
why this paragraph names the property those rows share instead of naming the one class that had it.

**The artifact-schema gate and the source check both read this fence.** The gate, in group `PB`,
asserts it against § 1.1 in both directions; and the source check that `scripts/publish-trip-site.sh` runs before every
`publish`, `update` and `rotate`, and before every `preview` that puts a page up, reads its `bound`
rows as the set of files the site build reads, and stops where one carries a value of the field class
`reference/data-architecture.md` § 5.6 declares. A
`bound` artifact absent from a trip is skipped and named; a fence that yields no `bound` row stops the
publish. The content guard reads § 5.6 alone, not this fence. A third intended consumer does not read
it: `agents/06-validator.md` still restates the six `bound` artifact names inline, in the same file
that cites § 5.6's sibling fence as the single home of the class it does read — the one second
enumeration that remains.

### 9.2 Round-trip completeness — every plan element has a rendered home

Round-trip fidelity is **surjective from plan onto site**: every element in `final-itinerary.md`
maps to something the site renders. It is **not** bijective — the site may add reference and
navigation scaffolding (a hero, an overview dashboard, an essentials card, a trip-at-a-glance,
appendices) that has no single plan-element source. Additive site scaffolding is legitimate;
**dropped plan detail is not.** The invariant runs one way: plan → site is total; site → plan need
not be.

**The mapping table (the anti-silent-loss mechanism).** Every element type the itinerary format
defines resolves to a named site component or to a named exclusion. A day-by-day plan element that
is neither is a **silent drop** — the defect this contract forbids.

| Itinerary element type | Renders as (site component, §3) |
|---|---|
| Advance Booking Checklist | Booking Checklist — status ← `event-status.md`, links ← `links-reference.md` |
| Trip Overview | Hero + Overview Dashboard. Its *Changes of lodging* lines are for whoever plans, and are left out |
| Day header — energy / zone / type / theme, and the stay where the plan carries one | Day Hero Banner + energy-coded day nav |
| Anchor | Featured Stop Card (`.act-card`) with its `.map-link` |
| Supporting Experiences | Featured Stop Cards (side-by-side) or Mini Cards |
| AC Bailout | Mini Card in a Section Toggle, bailout-flagged, with its `.map-link` |
| Alternatives | Mini Cards in `.alt-grid` under a Section Toggle — Alt/B placement ← `venue-matrix.md` |
| Food Anchors — breakfast / lunch / dinner + options | Food Cards under Meal Toggles |
| Transit Notes | `.card-transit` field + collapsible transport-box, which opens with `.prep-open` on a day that changes lodging, its timed lines first |
| Nightlife / later-tonight options | Night Cards (`.night-card`) in the nightlife band (`.night-zone`); on a split night each card carries its `.nc-who` members string |
| Nightlife decline — the `No nightlife tonight` line | A stated line in the nightlife band (`.night-zone`), carrying its member slot verbatim in the same `.nc-who` form the cards use — `whole group` on an unsplit night, the subgroup's members string on a split one. A decline produces no `.night-card`, so this introduces **no new card type**; the band already renders whenever the block has content, and a decline is content. It is rendered rather than excluded because a *stated* decline and a *dropped* subgroup must not look alike on the page — which is the silent drop this contract forbids. |
| Constraint Compliance | Heat/Weather Strip + constraint note |
| Parallel Track — a split day | **Split-Day Component** — one labeled track column per subgroup (N≥2), each with its own day map and named endpoints; every per-track event carries its `.map-link` |

**Split days are the sharpest test of this rule.** A split day carries two or more parallel tracks,
and the failure this contract exists to prevent is a track — or a track's detail — silently
collapsing into one. Every track of every split day renders as its **own labeled column** through
the Split-Day Component; no track is merged away, and each track's events each get the
location invariant's `.map-link`. (The Split-Day Component and its exact class names are
defined by the split-day component section; this contract requires only that all per-track plan
content route through it, with no track dropped.)

Trip-level reference matter — an essentials card, a trip-at-a-glance table, a key-closures list,
appendices — is **site-additive** reference content: render it when the plan provides it, sourced
from `final-itinerary.md`'s front/back matter and `trip-context.md`. It is static reference, not
the per-day plan detail the completeness rule gates — not a drift risk, and not part of the round-
trip core.

**The machine-readable projection of this section.** The mapping table above and § 9.3's
exclusion list below remain the authority for how each element type disposes; the fence here is
their projection, and the two are required to agree — the identical relationship § 9.1 already
declares of its own fence. It exists so that the plan→site disposition of an element type has
**one declared home**, and so an element added to the itinerary grammar lands there rather than
in whichever consumer happened to notice it. **It is an asserted home.**
`scripts/check-round-trip.sh` resolves this fence and grades it against the itinerary grammar in
`agents/05-hub-planner.md` in both directions — an element the grammar emits with no fence row
is a finding, and so is a fence row naming an element the grammar no longer emits — and
`scripts/test-artifact-schema.sh` group `W` drives that comparison on every run. That is what
makes it a pin rather than an allowlist: a declaration cannot outlive the element it declares.

**Columns are separated by two or more spaces**, and that is a parsing requirement rather than a
formatting preference: an element label carries single spaces of its own, so a single-space split
would cut `Food Anchors` in half. The `element-label` column carries the grammar's own spelling,
verbatim — the whole reason the fence exists is that the grammar's spelling and this document's
prose spelling do not match on every row, and a similarity match between them would fail in the
one direction that matters, silently re-matching a renamed label onto a near neighbour.

```round-trip-contract-elements
# element-label                                                            disposition  component
ADVANCE BOOKING CHECKLIST                                                  rendered     booking-checklist
TRIP OVERVIEW                                                              rendered     hero-section|overview-dashboard
Day [N] — [Date] — [Day of week] — [Day theme or anchor place]             rendered     day-hero-banner
Anchor                                                                     rendered     act-card
Supporting Experiences                                                     rendered     act-card|act-mini
AC Bailout                                                                 rendered     act-mini
Alternatives                                                               rendered     alt-grid
Food Anchors                                                               rendered     food-card
Transit Notes                                                              rendered     transport-box
Nightlife                                                                  rendered     night-card
Constraint Compliance                                                      rendered     heat-weather-strip
Parallel Track — [Subgroup members] — [single / small-group / full-group]  rendered     split-day|track-col
Spoke Deviations                                                           excluded     —
OPEN DECISIONS                                                             excluded     —
ITINERARY VERSION LOG                                                      excluded     —
<nightlife-decline>                                                        rendered     night-zone
<artifact-frontmatter>                                                     excluded     —
<traveler-model+satisfaction-metrics+traveler-documents>                   excluded     —
```

The `disposition` column is the closed enum `rendered` | `excluded`, matching this section
(*renders as*) and § 9.3 (*intentional exclusions*) exactly. There is deliberately no third
`additive` value: additive scaffolding is a property of the **site**, has no plan element to key
on, and this section's invariant runs one way. Each `rendered` row names a component § 3 defines,
by that component's own class token or by its heading — several components may serve one element,
and `|` separates them.

**The angle-bracketed rows are a declared residual, not a fudge.** This section and § 9.3 each
carry an entry with no bold-label counterpart in the grammar: the nightlife decline, which is a
*line* inside the Nightlife block rather than a block of its own; artifact frontmatter; and the
per-traveler model. Naming them here is what keeps the both-directions comparison total. Leaving
them implicit would make that diff permanently non-empty and train a reader to ignore it, which
is how a pin decays into decoration.

**The artifact grain.** The fence above is the element grain: one fence per rendered artifact,
mode-blind. The fence below is the artifact grain: for each state σ the `site` verb admits —
the trip's mode and its destination's disposition (`reference/trip-resolution.md` § *Resolving a trip*, `G5` and
`G6`) — whether each `bound` class renders and where, and which scaffolding the state emits.
`reference/adr/ADR-031-site-phase-model.md` § 2 decided the rows and
`reference/adr/ADR-032-site-round-trip-contract.md` the table; `scripts/check-round-trip.sh`
reads it. Columns are separated by two or more spaces:

- **`artifact`**: a § 1.1 class as § 1.1 spells it, an angle-bracketed scaffolding token, or
  `<build>`, the non-row token below.
- **`modes`**, **`destination`**: `G7`'s cell grammar, comma-separated. A mode is one `G5`
  resolves, or `UNSET`; a destination is `DECIDED` (`G6`'s decided branch) or `UNDECIDED`.
  **Never `any`**, which under `G7` admits `UNSET`.
- **`disposition`**: `rendered` or `excluded`, as in the fence above.
- **`home`**: for `rendered`, § 3 components joined by `|`, where `elements:<fence-tag>` stands
  for the components that element fence names, and `—` only on a scaffolding row § 3 gives no
  component. For `excluded`, `§9.3`, where the reason is named.

**The two non-rows.** A state the `site` row admits and its verb then stops in takes a `<build>`
row — `excluded`, its home `§9.3` — and the walk reads it as states in which no page is built: no
class or scaffolding token owes a row there, and the walk's state passes report not run in it. The
one such state is a plan mode with no destination recorded (`ADR-034` § 1). `ARCHIVED` takes no
row: the table keys no row on lifecycle, the `site` row's lifecycle cell reads `ACTIVE`, and the
walk reports RT7 if it reads anything else.

**The rule over its rows** (`CLAUDE.md` § *Rules over an enumeration*). *Criterion:* the classes
that take rows are § 1.1's `bound` classes, read there; a class that is `internal`,
`internal-hard` or `output` is excluded by its class and takes no row. The states rows cover are
those the `site` row of `skills/trip/SKILL.md` admits, read there, less the states a `<build>` row
covers. *Precedence:* one row per artifact and state; two rows covering one are refused, never
ranked; where a `<build>` row and another row cover one state, the `<build>` row governs and the
other is a row for a state with no build. *Admission:* a `bound` class, or a scaffolding token the
table names, with no row for a state a build runs in is undispositioned, and so is a row for a
class that is not `bound` or for a state the `site` row does not admit; the walk reports each. A
`<build>` row disposed of as anything but `excluded` is refused, and so is one covering a state the
verb builds in: it covers only `UNDECIDED` states of a mode other than IDEATION, the one stop
`ADR-034` § 1 decides. A row is added here and nowhere else.

```round-trip-contract-artifacts
# artifact                  modes                                           destination  disposition  home
trip-context.md             DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING  DECIDED      rendered     hero-section|overview-dashboard
outputs/final-itinerary.md  DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING  DECIDED      rendered     elements:round-trip-contract-elements
outputs/links-reference.md  DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING  DECIDED      rendered     map-link
outputs/venue-matrix.md     DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING  DECIDED      rendered     day-grid|alt-grid
outputs/event-status.md     DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING  DECIDED      rendered     booking-checklist
<sticky-navigation>         DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING  DECIDED      rendered     sticky-navigation
<coordination-notice>       DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING  DECIDED      rendered     coordination-notice
<reference-matter>          DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING  DECIDED      rendered     —
trip-context.md             IDEATION                                        UNDECIDED, DECIDED  rendered     hero-section
outputs/final-itinerary.md  IDEATION                                        UNDECIDED, DECIDED  excluded     §9.3
outputs/links-reference.md  IDEATION                                        UNDECIDED, DECIDED  excluded     §9.3
outputs/venue-matrix.md     IDEATION                                        UNDECIDED, DECIDED  excluded     §9.3
outputs/event-status.md     IDEATION                                        UNDECIDED, DECIDED  excluded     §9.3
<sticky-navigation>         IDEATION                                        UNDECIDED, DECIDED  excluded     §9.3
<coordination-notice>       IDEATION                                        UNDECIDED, DECIDED  rendered     coordination-notice
<reference-matter>          IDEATION                                        UNDECIDED, DECIDED  excluded     §9.3
<build>                     DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING  UNDECIDED           excluded     §9.3
outputs/destination-shortlist.md  IDEATION                                        UNDECIDED  rendered  elements:round-trip-contract-elements-destination-shortlist
outputs/destination-shortlist.md  IDEATION                                        DECIDED    excluded  §9.3
outputs/destination-shortlist.md  DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING  DECIDED    excluded  §9.3
```

`<reference-matter>` is the site-additive reference content described above. § 3 defines no
component for it, so its row names none and the shape pass cannot see it.

**The shortlist's element fence.** `outputs/destination-shortlist.md` renders with its own element
fence, graded against the headings of `agents/destination-ideation.md`'s output template: the walk
reads which headings the shortlist carries and whether the site carries the component each one
names, and never a candidate's value. It adds no entry marker to the artifact (`ADR-032` § 1).

```round-trip-contract-elements-destination-shortlist
# element-label                          disposition  component
Group Destination Shortlist [DERIVED]    rendered     group-shortlist
Shortlist (ranked)                       rendered     gs-ranked
Vetoes applied (Rather skip)             rendered     gs-vetoes
Conflicts & coverage                     rendered     gs-coverage
Handoff to DISCOVERY                     excluded     —
<artifact-frontmatter>                   excluded     —
```

### 9.3 Intentional exclusions — named, so nothing is silent

Some itinerary elements are **deliberately not reader-facing.** They are named here so that "not
rendered" is an explicit decision with a reason — not a silent drop. Excluding a listed element is
correct; dropping an *unlisted* plan element is the defect.

| Excluded element | State | Why it is not on the site |
|---|---|---|
| Spoke Deviations | wherever its artifact renders | The planner's trace of why the plan diverged from a specialist's recommendation. Audit-trail, not reader content. |
| Open Decisions | wherever its artifact renders | Pre-decision options for the planner, not finalized plan. Not a reader-facing commitment. |
| Itinerary Version Log | wherever its artifact renders | Document metadata. |
| The Trip Overview's *Changes of lodging* lines | wherever its artifact renders | A count and an open question for whoever plans. The site shows each day's stay. |
| Handoff to DISCOVERY | wherever its artifact renders | An instruction to whoever operates the engine, not reader content (`ADR-031` § 2). |
| Per-traveler model + satisfaction metrics + documents file | wherever its artifact renders | Internal view carrying personal detail; kept out of the published surface by design (see 9.1). |
| Artifact frontmatter — the YAML block a plan artifact opens with | wherever its artifact renders | Machine-readable identity, lifecycle, provenance and publishability, read by the schema gate and by the agents. It is metadata *about* the artifact rather than plan content in it, and has no reader-facing form. Named here because 9.2's completeness rule is total over every element of `final-itinerary.md`, so once a migrated itinerary carries a block, an unlisted block would read as a silent drop on every build. |
| `outputs/final-itinerary.md` | IDEATION × UNDECIDED, DECIDED | IDEATION's shape is pre-plan (`ADR-031` § 2): a plan artifact left from an earlier phase is superseded by the declared return. |
| `outputs/links-reference.md` | IDEATION × UNDECIDED, DECIDED | As the itinerary's row. |
| `outputs/venue-matrix.md` | IDEATION × UNDECIDED, DECIDED | As the itinerary's row. |
| `outputs/event-status.md` | IDEATION × UNDECIDED, DECIDED | As the itinerary's row. |
| `<sticky-navigation>` | IDEATION × UNDECIDED, DECIDED | IDEATION renders no plan, so there are no Day sections to navigate. |
| `<reference-matter>` | IDEATION × UNDECIDED, DECIDED | No plan front or back matter exists. |
| `outputs/destination-shortlist.md` | IDEATION × DECIDED; DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING × DECIDED | Once a destination is recorded the question the shortlist answers is closed and `/trip ideas` refuses; its producer is skipped, so a rendered shortlist would drift; and a ranking beside the recorded destination would be a second source for *where* (`ADR-031` § 2). |
| `<build>` | DISCOVERY, ENRICHMENT, ITERATION, RESEQUENCING × UNDECIDED | The `site` verb stops in its own section and builds nothing: no plan-phase page is built without a destination (`ADR-034` § 1). |

**The State column.** A row whose State reads *wherever its artifact renders* is an element row and
applies wherever its artifact renders: `Handoff to DISCOVERY` is the shortlist's, the frontmatter row
binds both rendered artifacts, and the rest are `final-itinerary.md`'s. A row for a class, a scaffolding token, or
`<build>` that a state does not render names it as a code span — a class as § 1.1 spells it — and
its states as `<modes> × <destinations>` in the render table's cell grammar, groups separated by
`;`; the walk reads that cell. A class excluded by its own class value is never listed.

### 9.4 The completeness check — run at build and at update

At **site build** and again at every **site update**, the walk runs three passes over σ, the
trip's resolved mode and its destination's disposition:

1. **Artifact pass.** Contract half, on the tracked tree: every `bound` class, and every
   scaffolding token the table names, has a render-table row for each state a build runs in — one
   the `site` row admits and no `<build>` row covers — each row names one of them and an admitted
   state, each `excluded` row is named in § 9.3 in that state, and the `site` row's lifecycle cell
   reads `ACTIVE`. Instance half, at the verb: every artifact the table renders in σ is readable; one
   that is not is a degraded read, never a smaller site.
2. **Element pass.** The walk below, once per rendered artifact, against its own element fence.
3. **Shape pass.** The render carries no § 3 component σ does not admit — the surplus direction;
   the deficit stays with the element pass. A section a patch leaves behind across a change of
   state is this pass's finding. It sees a component by a class § 3 declares for it, in its
   heading or as its own class token, so it cannot see a component § 3 gives no class, nor
   reference matter.

**Without σ, the artifact pass's instance half and the shape pass are reported as not run, never
as clean, and the check does not close.** The walk never infers σ. The element pass walks 9.2's
mapping against each artifact σ renders — in a plan mode, the current `final-itinerary.md`; in
IDEATION, which renders no plan, no itinerary is read, and with no destination recorded the shortlist
is walked against its own fence instead, heading by heading (§ 9.2). For the itinerary:

- Every day resolves to a Day Hero Banner and a day body — a day grid, a `.split-day` region,
  or both; every card-bearing element (anchor, supporting, bailout, alternative, food,
  nightlife) resolves to its component, and the nightlife band renders regardless of which
  day-body shape is present. The band's contents are walked in full — night cards **and** any
  `No nightlife tonight` line, which is block content rather than absence, and which on a split
  night is the only thing that distinguishes a stated decline from a dropped subgroup.
- Every track of every split day resolves to its own labeled Split-Day Track column.
- Every rendered event carries its `.map-link` (the location invariant).
- Every element type present in the plan is either rendered (mapping table) or on the
  Intentional-Exclusion list.

An **update** is the higher-risk moment: patching only the changed sections is correct (do not
regenerate from scratch), but the walk must still confirm the patch dropped nothing — most often a
**second track of a split day** changing while only the first was patched. A patch that leaves any
plan element unrendered and unexcluded fails the check.

### 9.5 Structural-gap boundary — what is a later slice, not this one

The completeness check separates two failures that look alike but scope differently:

- **A build/update that forgot to place an element whose component exists** is an ordinary build
  defect. The check catches it; fixing it is **in scope** — re-place the element.
- **A reader-facing plan element type for which no site component can represent it** — a
  structurally unrepresentable element — is a **component gap.** Designing the missing component is
  a **fast-follow**, tracked as its own work item and shipped in a later patch release. It is
  **not** an in-scope expansion of this single-sourcing contract.

**Per state, the same two cases hold, and a third is neither.** A component the render table
admits in a state and the build did not place is the first case. An artifact a state renders with
an element type no component represents is the second; `reference/adr/ADR-033-site-section-ceiling.md`
decides whether its component becomes a section, a region or a field. **An artifact whose class
forbids rendering is never a gap**, in any state. This section routes no class change: an artifact
reaches the build only through a record that lands in § 1.1 and the § 9.1 fence together.

This contract's job is to make the mapping **total over the elements today's components can
render**, and to **surface** any structural gap as a named finding — not to build new components
under the banner of round-trip fidelity. If the completeness walk turns up an element type with no
possible rendered home, record it and route it to a fast-follow; do not grow this contract to
absorb it.

---

## 10. Designing and Building a Site

How a trip's site is designed and built. `CLAUDE.md` § *Travel Site Generation* keeps what every session needs of the site — what it is, how a patch is checked, and how it is published.

### Design Principles

- **Destination-specific aesthetic.** Every site reflects its destination: color palette, landmark visuals, typography mood. Tokyo got Japanese red (`#BC002D`) with kana characters and torii-gate gradients. Lisbon would get Portuguese blue/azulejo tones. Paris would get something else entirely.
- **Editorial luxury quality.** High-end travel magazine feel. Not a data dump — a designed experience you'd want to browse on your phone at the airport.
- **Functional on the ground.** Sticky navigation, collapsible days, Google Maps links on every venue, booking checklist with progress tracking. It's a planning tool AND a reference tool during the trip.
- **Grows with the plan.** The site isn't generated once at the end. It's created when there's enough content and updated as the plan evolves. Early versions may be lighter. Final versions are comprehensive. It can be built from IDEATION, before a destination is chosen, when it carries the pre-plan hero and what the group needs to decide.

### What a good site includes

Based on the quality bar established by previous trips:
- Hero section with destination name, dates, group, key stats
- Trip overview dashboard with booking action tags per day
- Sticky day navigation with energy-level color coding and sub-text
- **Desktop: one day per viewport** — 4-column grid (schedule · highlights · food · map), auto-expand/collapse to fit any screen size
- **Mobile: progressive disclosure** — one day at a time, bottom nav, collapsible sections
- **Tablet: 3-column fallback** — map goes full-width at bottom
- Per-day sections: schedule timeline, featured stop cards (side-by-side, compact/expandable), food cards, transport notes
- **Booking status indicators** on every card (advance/ahead/walkup/open)
- **Transport field** on every card (mode + time from hotel, or from the stay by its place, where the plan names several)
- **Featured card enrichments**: insider tips, best timing, group-fit tags
- Heat/weather zone visualizations where relevant
- Maps in dedicated grid column (desktop) or tap-to-show (mobile)
- Interactive booking checklist sorted by action date with booking window rules
- Collapsible prep-boxes, transport-boxes, and warn-boxes on desktop
- Responsive across all screen sizes — viewport-fit JS adapts automatically
- CSS-art landmark visuals (not stock photos — pure CSS/SVG)
- Print styles (hide nav, maps, toggles; single-column)
- §§ 1–9 above are the full implementation specification

### How to build it

When the user says "build the site" or "create the travel site":

1. **Read the content sources.** In a plan mode:
   - `outputs/final-itinerary.md` (primary content)
   - `outputs/links-reference.md` (all venue URLs for maps/links)
   - `outputs/venue-matrix.md` (day assignments)
   - `trip-context.md` (names and total from `## Group`, dates, constraints for the hero)

   In IDEATION: `trip-context.md`'s names, total and dates, for the pre-plan hero (§ 3), and, while no
   destination is recorded, `outputs/destination-shortlist.md`, for the shortlist section.

2. **Read reference sites for quality standard:**
   - Check the Site References section below for previous trip sites
   - Use them as design inspiration — not as templates to copy
   - Match or exceed the quality bar; adapt the aesthetic to the new destination

3. **Give the page the trip's look**, as § *The trip's look* below says.

4. **Build the full HTML site** as a single self-contained file:
   - All CSS inline (no external stylesheets except Google Fonts)
   - Each map as its data block, and the one `<!--tp:map-->` slot (§ 3 *Maps*)
   - No framework — one HTML file that works offline, except fonts and map backgrounds
   - Write to `outputs/<trip.slug>-travel-site.html` while no destination is recorded, and to `outputs/[destination]-travel-site.html` once one is (`ADR-034` § 1)
   - Run `scripts/inline-site-map.sh` on the written page, which puts the map library in it
   - **Follow this specification** for responsive architecture, viewport-fit logic, card system, booking indicators, and mobile/desktop interaction patterns

5. **Iterate with the user.** The first version won't be final. Expect:
   - Color tweaks ("more muted", "warmer tones")
   - Content additions as the plan evolves
   - Section reordering
   - New features for this specific trip

### The trip's look

`ADR-060` decides that a trip's own look is made in a step of its own, which the build does not run. That step does not exist and no file of its own holds a look, so the build still designs one. In IDEATION the page takes the neutral default § 7 declares. In a plan mode, design the destination aesthetic:

- Choose a color palette that evokes the destination
- Design CSS-art landmark visuals specific to the location
- Select typography that fits the mood (editorial, elegant, destination-appropriate)

### Site References

Previous trip sites that set the quality bar. Read these when building a new site. Each establishes a different destination aesthetic while maintaining the same editorial quality standard.

| Trip | Itinerary Source | Design Notes |
|------|------------------|-------------|
| Tokyo 2026 (worked example) | [`examples/tokyo-2026/outputs/final-itinerary.md`](../examples/tokyo-2026/outputs/final-itinerary.md) | Japanese red (#BC002D), Bebas Neue + DM Serif Display + Karla fonts, CSS-art landmark visuals, day maps, interactive booking checklist, energy-level nav, 3-column day layout, scroll animations, heat zone strips |

> The published HTML for each trip lives in its own standalone public repo (per `CLAUDE.md` § *Publishing to GitHub Pages*), not in the engine repo. The example above is the markdown source set; the rendered HTML is produced fresh from those sources per trip.
>
> As more trip examples are added, append them here. Each becomes a reference for future sites — an expanding library of design patterns and destination aesthetics.
