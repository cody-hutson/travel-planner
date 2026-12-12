---
artifact: people/<person>.md
schema-version: 1
trip: cross-trip
writer: human
lifecycle: persist-mutable
provenance: human
publish: internal-hard
---

# [Name]

> **This is *your* durable profile** — the answers about you that stay the same from one
> trip to the next. One file per person, written once and pointed at by every trip, so you
> never fill them in twice.
>
> **The fence above is not a field you fill in.** Leave it exactly as it stands, including
> `trip: cross-trip` — that value says this record belongs to no single trip. **Your name
> does not go in it** — it goes in the title line above, replacing `[Name]`, and nowhere in
> the fence. Field shapes and permitted values: `reference/data-architecture.md` →
> "Universal frontmatter".
>
> **Your name is the one thing this record cannot do without.** The title line is the
> display name and nothing else — not a decorated heading — because it is what a duplicate
> record is checked against.
>
> **Short on time? Fill the ⭐ fields first — about 2–3 minutes.** There are six of them,
> at most one in a section, and most are a pick-from-the-list or a short phrase. The one
> that asks you to think — a must-have — says so on the line: one line is a complete first
> pass there. Nothing here is compulsory, and you can come back for the rest.
>
> **How to use it:**
> - Copy this template to `people/psn-<token>.md`, then fill it in — or just ask, and an
>   agent will walk you through it question by question. `<token>` is four hex characters
>   minted once for you: **the filename carries your id, the title line carries your name.**
> - **This record itself is never published.** It lives in the `people/` store of your data
>   folder, so put your real details here. It shapes each trip's plan, and a plan can be published
>   as its trip's **private site**. The private site is encrypted: it opens for whoever holds that
>   trip's passphrase, which the organizer gives the group, so anyone it is passed on to can open
>   it.
> - **A trip's site may show its group** your destination leanings, where you set out from, how
>   you like to travel there, the kind of place you sleep in, your interests and how you eat, and your
>   pace and day rhythm. Your other answers shape the plan too, and the plan on the site can
>   reflect them and say whose need or wish a step serves — a rest stop, or a step-free route.
>   The passport line is handled differently, as the note under it says.
> - **A change reaches a site when its organizer next re-plans that trip and republishes it.**
>   Earlier versions of the site, and any copy someone saved, keep what they showed.
> - **An organizer can also publish a plan as an open page that anyone can read.** That is
>   their own deliberate step.
> - **This record is used by every trip and is never trip-specific.** Anything true of only
>   one trip — your dates, what you want to do there, who you are rooming with — belongs on
>   that trip's own form, `templates/traveler-intake.template.md`, not here.
> - A trip picks this record up through a single `person:` line in that trip form's fence.
>   You can write this record before your first trip, between trips, or years after — there
>   is no order to get right.
> - Every question has a short example and a "skip if it doesn't apply." Replace each
>   `[bracketed placeholder]` with your own answer. If a question doesn't apply to you,
>   keep the line and put a single em dash (`—`) where the answer would go. **Don't leave
>   the placeholder text sitting there** — a leftover `[bracketed placeholder]` reads as
>   *unanswered*, exactly like an empty line, and a profile still carrying its brackets
>   reads as one nobody has filled in yet.
> - A bracket that opens with `closed:` lists every answer that question takes; one that
>   opens with `open:` lists suggestions, and an answer of your own is just as good. That
>   opening word is a note to you, not part of your answer — replace the whole bracket
>   either way. Skipping works exactly as it does everywhere else, and so does `none` for
>   the needs below.
> - For the repeatable need blocks, **add as many as you like and delete the rest.**
>
> **Your needs are why this file is worth keeping.** A need is non-negotiable — the boundary
> a plan has to stay inside (a heat ceiling, a mobility limit, an allergy, a rest floor). A
> plan that breaks a need is broken. A need is also the answer least likely to change
> between trips, which is exactly why it is written here once instead of retyped every time.
> What you *want* out of a particular trip is a **desire**, and desires are asked for on the
> trip form, not here.
>
> Placeholders only in this template — no real personal data in the template file itself.
>
> **The `intake-form` block below is not a field you fill in.** It tells the engine what this
> form asks, and in a finished record it only notes which form was filled in. Leave it
> exactly as it stands.

```intake-form
form: templates/person-intake.template.md
form-version: 1
writer: human
boundary: <!-- PROFILE-END -->
classification: reference/data-model.md § Field Scope → The classification
output: people/<person>.md
```

---

## Destination leanings

> Where you'd love to go, and where you'd rather not — in general, across any trip. A trip
> that has already picked its destination simply doesn't read these.

- **Would love:** [Places or kinds of places you'd be thrilled to go — e.g., "somewhere coastal in Portugal", "Japan", "anywhere with great food and walkable cities". Skip if nothing comes to mind.]
- **Rather skip:** [Anywhere you'd generally prefer to avoid — e.g., "long-haul flights", "anywhere very hot in summer". Skip if nothing comes to mind.]

> These are *your* standing leanings. When a trip is still choosing, the planner gathers
> everyone's into a group shortlist — you're not picking a destination here.

---

## Getting there & back

> Your side of any journey — where you set out from, and what a long travel day does to
> you. Skip anything that doesn't apply to you.

- ⭐ **Leaving from:** [The city or airport you'd set out from — e.g., "Austin (AUS)", "Manchester". Skip if it changes from trip to trip.]
- **Journey comfort:** [What you can take on a travel day — long-haul, red-eyes, layovers — and whether you lean towards flying, rail, or driving — e.g., "one long-haul is fine, no red-eyes; happy to go by rail if it's under 5 hours". Skip if you're easy.]
- **Passport:** [*International trips only — the issuing country and the month it's valid through. Never the number.* **Yours alone — not your party's.** e.g., "United States, valid through March 2029". Skip for a domestic trip.]

> These refine a trip's Logistics — they never set them. Your usual origin tells the planner
> where your journey starts; the booked flights stay in each trip's own file. The passport
> line exists only so a trip's entry requirements can be checked against your nationality
> and your document's dates — which is why it never needs a number, and why it covers
> exactly one person: you. **Never put a second person's passport on yours.** Anyone else
> whose entry requirements need checking has a record of their own, and their passport goes
> on their own line there. This line is a **declared non-publishable field** — its class is
> declared in `reference/data-architecture.md` § *Publishability*. The planning agents the
> organizer dispatches to write what a trip's site is built from are given your answers with
> this line taken out, and an open publish is refused while a page repeats it.

---

## Where you stay

> The kind of place you're comfortable sleeping in. Who you share a room with is a
> per-trip answer and is asked on the trip form instead.

- ⭐ **Lodging style:** [open: Hotel, rental, or hostel — plus anything that's a must for you — e.g., "rental with a kitchen", "a small hotel over a big one", "anywhere quiet". Skip if you're happy with whatever the group picks.]

> This refines a trip's Accommodation — it doesn't choose it. The property, the booking, and
> the room list stay in each trip's own file.

---

## Budget appetite

> How you like to spend on a trip — your personal lean. Skip either part if you'd
> rather not say.

- ⭐ **Comfort range:** [open: Your day-to-day spend comfort — keep it lean / mid-range / spend freely, plus anything worth adding — e.g., "mid-range; happy with simple lunches and a nice dinner", "keep it lean", "comfortable spending freely". Skip if you'd rather not say.]
- **Splurge appetite:** [What you'd happily pay up for versus stay lean on — e.g., "splurge on one standout meal, save on the rest", "pay for comfort on transit, casual on food". Skip if nothing stands out.]

> This is *your* personal lean. It refines — it doesn't replace — the trip-level budget
> the group sets together.

---

## Needs — the must-haves

> **Anything a trip MUST accommodate for you?** These are the non-negotiables — the
> boundaries a plan has to stay inside. Write *your* specific detail: the *how much* and the
> *what exactly*. You are not linking it to anything here. Each trip has its own rules (a
> heat ceiling, a mobility limit, an allergy), and an agent is the one that points your need
> at the matching rule when it reads this record — you never write that link yourself.
>
> **Add a block for each need you have, and delete the rest.** If you have a real need no
> trip has captured as a rule yet (say, a rest floor), still write it here — an agent flags
> it so it can be added. Pick the closest **Category** for each:
> Heat / Mobility / Dietary-health / Rest / Budget cap / Timing / Sensory / Other.
>
> **If you have no must-haves at all, write `none`** rather than leaving it blank — blank
> reads as *not answered yet*, and the planner treats an unanswered need as unknown, never
> as none. **`none` means *"I have none"*, and only that.** It is the one answer this form
> spells out where another field would take the em dash, because for needs the difference
> between *"I have none"* and *"not asked yet"* is load-bearing. If you'd rather not say,
> the em dash means "no answer" here as it does everywhere else, and is read as unknown,
> never as none.

- **Category:** [closed: One of: Heat / Mobility / Dietary-health / Rest / Budget cap / Timing / Sensory / Other — e.g., Heat]
- ⭐ **Specific:** [Your personal detail — the *how much* and the *what exactly*. **One line is a complete first pass.** e.g., start with "no direct sun after early afternoon", sharpen later to "fades fast above ~82°F / 28°C in direct sun; needs shade or indoors by early afternoon on hot days." Skip the block entirely if this one doesn't apply to you.]

- **Category:** [closed: Heat / Mobility / Dietary-health / Rest / Budget cap / Timing / Sensory / Other]
- **Specific:** [Second must-have — e.g., "prefers under ~15 minutes continuous walking before a sit-down break; step-free routing." Delete this block if you have only one need.]

- **Category:** [closed: Heat / Mobility / Dietary-health / Rest / Budget cap / Timing / Sensory / Other]
- **Specific:** [Third must-have — e.g., "tree-nut allergy; carries an epi-pen; needs nut-free confirmation before any tasting menu." Delete this block if it doesn't apply.]

> Add as many need blocks as you like; delete the spares. Each need is exactly one Category.
> A need is non-negotiable — if it's more of a "would be nice," it is a desire, and desires
> are asked for on a trip's own form.

---

## Travel style & pace

> How you like a trip to *feel*, day to day. Skip any line that doesn't fit.

- ⭐ **Pace:** [open: packed / balanced / relaxed — e.g., "balanced: a couple of things a day with room to breathe." Skip if you're easy.]
- **Day rhythm:** [open: morning or evening person — e.g., "early riser, fading by 9 PM", "slow mornings, alive at night." Skip if it varies.]
- **Novelty vs comfort:** [how far you like to stray from the familiar — e.g., "love the unfamiliar", "a bit of adventure, but a comfortable base." Skip if no strong lean.]
- **Planning style:** [open: planned / spontaneous — e.g., "like a loose plan with room to wander", "book everything in advance." Skip if you don't mind.]

---

## Interests & tastes

> The broad stuff you're drawn to, and anything you'd rather not be offered — a soft signal
> that helps shape what gets picked on any trip. Skip any line if nothing stands out.
>
> **Tick what sparks.** Scan the list and copy across the ones that land — add anything
> that's missing. Three or four is plenty; there's no right number.
>
> `museums` · `history` · `art & design` · `architecture` · `nature & hiking` ·
> `beaches & water` · `food & markets` · `coffee & cafés` · `bars & nightlife` ·
> `live music` · `shopping` · `sport` · `photography` · `walking a neighbourhood` ·
> `festivals & events` · `spa & wellness`

- ⭐ **Interests:** [Copy across the ones that spark from the list above, comma-separated — e.g., "museums, food & markets, walking a neighbourhood." Skip if you're open to anything.]
- **Cuisine appetite:** [open: How you eat when you travel — adventurous / familiar / specific loves & avoids — e.g., "adventurous; love street food; not big on seafood." Skip if no strong feelings.]
- **Dislikes:** [open: Kinds of activity or outing you'd rather not be offered on a trip — e.g., "theme parks, big guided group tours, shopping, nightclubs". Where you'd rather not go is Rather skip; early starts and late nights are Day rhythm; how full a day gets is Pace; travel days are Journey comfort; food is Cuisine appetite; anything that would make a trip unsafe for you is a Need. Skip if nothing comes to mind.]

> This is a soft signal that informs selection. Whether you have been to a *particular*
> destination before, and what you already did there, are per-trip answers and are asked on
> the trip form.

---

## People dynamics & togetherness

> What you'd do with time to yourself. How much together-time you want on a given trip is a
> per-trip answer and is asked on the trip form.

- **Solo, I'd:** [What you'd love to do on your own if there's a chance — e.g., "find a quiet café and read", "go for a long morning run." Skip if nothing comes to mind.]

---

# END OF PROFILE — the guide below is not part of your profile
<!-- PROFILE-END -->

> **Filling this in by hand? You're finished — everything above is your profile.** You can
> stop here. Delete this guide or leave it; the planner ignores anything below this line.

### What a filled-in one looks like

A worked record ships with this engine at
[`examples/people-library-demo/people/psn-3c7e.md`](../examples/people-library-demo/people/psn-3c7e.md).
It carries this form's own sections and labels — the same ones, in the same order — with answers
written into them and an em dash on every question its person skipped, and between the sections a
few notes explaining the record, which are not part of one. Read it beside this form to see how
long an answer needs to be, which is the one thing a blank form cannot show you. It is an invented
example person and carries no real personal detail.

**If this file reached you on its own, that path will not open** — it lives in the repository this
form came from. Ask whoever sent you this form to send that record too: it reads on its own, and
nothing else from the repository is needed to use it.

### Filling this out with an assistant

**This form is handed on as three files:** this form, the filled-in record `psn-3c7e.md` named
above, and the portable interview card, `interview-card.md`. The questions are here. How to run the
interview, and what to give back at the end, is on the card — so if the card did not come with
this form, ask whoever sent it to send that too before you start.

Upload or paste **this whole file and the interview card** into any assistant — Claude, ChatGPT,
Gemini, DeepSeek, Grok, whatever you use — and say:

> *Help me fill out this durable travel profile. Follow the interview card.*

That is all you need to say. The card tells the assistant how to run the interview; the notes
below, headed *Assistant — the sections, in order*, tell it how to ask about each part of this form.

### Assistant — the sections, in order

**Before Step 1 — who sees what.** Before the first question, read them the note at the top of
this form on who can see what they share, in its own words.

**Before Step 1 — their name.** The title line is the one required field in this file.
Ask it first and put it in the `# ` heading, plain: **Name** — the display name and nothing
else. It never goes in the frontmatter fence.

**Everything in this file is cross-trip.** If an answer comes back shaped like one trip
("I want to see the castle", "we're going in May", "I'm sharing with Sam"), that is a
*trip* answer: tell them it belongs on that trip's own form,
`templates/traveler-intake.template.md`, and do not record it here.

### Step 1 — Destination leanings
Where would they love to go in general, and anywhere they would rather avoid. These are
standing leanings, not a vote on any one trip.

### Step 2 — Getting there & back
Where do they usually set out from? Journey comfort covers long-haul, red-eyes, layovers,
and whether they lean towards flying, rail, or driving. Passport is for international
trips and is **country and expiry month only — never a passport number.** If they start to
give you a number, stop them. It covers **this person alone, never their party** — if the
answer comes back party-shaped ("two of us are Canadian, one is Australian"), record only
this person's own country and dates. This is the one field where you narrow what they said
rather than **keeping their words**: a second person's passport never goes on this
line. Anyone else whose entry requirements need checking has a record of their own.

### Step 3 — Where you stay
Hotel, rental, or hostel — plus anything that is a must for them (a kitchen, a lift, quiet).

### Step 4 — Budget appetite
Offer the three shapes — keep it lean, mid-range, or spend freely — then ask what they would
happily pay up for. This is their personal lean, not any group's budget.

### Step 5 — Needs — the must-haves
This is the important one, and it is the reason this record exists. Ask whether anything has
to be worked around for them, as an open question. To show them what counts, give some
kinds of need as examples — heat, walking or stairs, food or allergies, rest, a
spending ceiling, a fixed time, noise or crowds — and say that they are only examples,
never a list to choose from: the answer is theirs, whether or not it names one of
them. One block per need, in their own words, as specific
as they can make it — one line is a complete first pass, so take what they give you rather
than pressing for more. If they tell you nothing is a hard must, write `none` rather than
leaving it blank — blank reads as *not answered yet*, and the planner treats an unanswered
need as unknown, never as none. **`none` is written only when they tell you they have
none.** It is the one answer this form spells out where another field would take the
em dash, because for needs the difference between *"I have none"* and *"not asked yet"* is
load-bearing. A skip or a decline here takes the em dash, as it does everywhere else, and
never `none`. Do not link the need to any trip rule — that link is computed when a trip
reads this record.

### Step 6 — Travel style & pace
Offer packed, balanced, or relaxed. Then morning or evening person, how far they like to
stray from the familiar, and planned versus spontaneous.

### Step 7 — Interests & tastes
Describe what the section's tick list covers, and never read it out; let them name what
draws them — three or four is plenty. Then how they eat when they travel,
including anything they avoid. Then any kind of activity or outing
they'd rather not be offered — not places, times, pace, travel days, food or anything unsafe,
which have their own lines.

### Step 8 — People dynamics & togetherness
What they would love to do on their own given the chance.
