# Publishing Runbook — the Publish Script's Operator Reference

**This document is the operator's reference for `scripts/publish-trip-site.sh`.** `CLAUDE.md` § *Publishing to GitHub Pages* keeps what an agent hands to the operator and can read nowhere else: what `<engine-root>` and `<data-root>` stand for, the first publish and the guard it runs, a rotation, the deleting takedown, and the plaintext opt-out with the rule that an agent never runs it. This document carries the rest, and every command in it runs as printed from any directory, its placeholders read as that section defines them.

## Private by default

A trip itinerary — dates, lodging, who you're travelling with — must not be world-readable, which is why the publish flow encrypts it (`CLAUDE.md` § *Publishing to GitHub Pages*). Free public Pages hosting still works because decryption happens client-side, in the viewer's browser, after they enter the passphrase.

## What a first publish prints

After the push, `publish` enables Pages and prints the live URL plus **where the passphrase is saved** — the path, never the value. Where the host reports no Pages site built from `main` at its root once the push has landed, it prints no URL, says how to serve the site, and exits non-zero: the one `gh api` line that enables Pages where no Pages site could be read back, or the repository's Pages settings, with the source the host reported, where one is built from elsewhere. The passphrase itself never reaches standard output on any path, so a captured or transcript-injected publish cannot disclose it; read it yourself with `cat <data-root>/trips/<destination>-<year>/.passphrase`, the path the publish prints.

## Passphrase

**Passphrase.** The trip's key of record is `trips/<destination>-<year>/.passphrase` (under `<data-root>`, never published); `publish` generates a strong one and saves it there when no key file exists there; a `.passphrase` that exists but cannot be read is refused, never replaced. `update` never generates a key: with no key it can read and `$STATICRYPT_PASSWORD` unset it refuses, naming `rotate`, and a site published `--plaintext` is in that state, where `rotate` encrypts it from then on and `unpublish` followed by `publish --plaintext` keeps it plaintext. `$STATICRYPT_PASSWORD`, when set, is used in its place — but where the trip also has a `.passphrase` holding a different key, or one that cannot be read as a key, `publish` and `update` refuse rather than choose between the two, before any network call. The remedy is to unset the variable; the only way to change the key is `rotate`. Before a push that re-encrypts, `update` confirms that the key it will use opens the page the site serves now, whichever store supplied it, and refuses otherwise, naming the mismatch; nothing is pushed. The key file is flushed to disk before any push that depends on it. Share the passphrase over a private channel — anyone with the passphrase can view the site; without it, the page is just a prompt.

## One at a time

**One at a time.** Publish commands on one trip run one at a time: a second `publish`, `update`, `rotate`, `preview`, `unpublish`, `confirm`, `erasure-prepare` or `erasure-finish` refuses at once, naming the one running. One that arrives in the first instants after another starts, before that one has recorded itself in the lock, reads the lock again — ten reads 0.05 s apart — and names it then, or, where that one has finished and released the lock meanwhile, takes the lock and runs; only where that record is still missing at the tenth read — a run stopped between taking the lock and recording itself, say — does the refusal say which command holds the lock is unknown. A lock left by a run that was killed outright is named in the refusal together with how to remove it, where that run's process is no longer running. A holder reported as running may still be stale: after a crash or a restart its process id can belong to an unrelated process, which the start time the refusal prints tells, and `ps -p <pid>` shows what that process is.

**A sync client is a writer the lock does not hold back.** Where the trips live in a folder that iCloud Drive, Dropbox or OneDrive syncs, the client can land a conflicting copy of a trip's files, or remove one, while a push runs, and the command does not detect it. The publish record left after that push can then name a plan and a page the site does not carry, and a failed push's message can describe a staged record that is no longer as it says. Keep the trips outside a synced folder, or pause syncing while a publish command runs.

## Repo name

**Repo name.** By default the per-trip repo is `<destination>-<year>-trip`. Pass `--opaque` to `publish` to name it with a random token instead (`trip-<hex>`, no destination/year); the name is saved to `.publish-slug` so every later command resolves the same repo. To publish to a custom or pre-existing repo — a shorter shared name or an existing site — put the bare repo name in `trips/<destination>-<year>/.publish-slug` (under `<data-root>`). `publish`/`update`/`rotate`/`preview`/`list`/`unpublish` all resolve it the same way, and so does `erasure-prepare` when it takes previews down. A pre-existing repo must serve its site from `main`: `update`, `rotate`, `preview` and `erasure-prepare`'s preview takedown refuse a trip whose clone is on any other branch, and name it. Its first push belongs to `publish`, and it must then be empty and public, as the host reports it: `publish` refuses a repo that holds anything, enables Pages and sets `main` as the default branch itself, and `update`, `rotate`, `preview` and `erasure-prepare`'s preview takedown refuse an empty repo, naming `publish`.

**Site is live at:** `https://<github-username>.github.io/<destination>-<year>-trip/` — the URL shows a passphrase prompt, not the itinerary.

## Updating after edits

**Updating after edits** (re-encrypt and re-publish only ciphertext):
```bash
<engine-root>/scripts/publish-trip-site.sh update trips/<destination>-<year> --data-root <data-root>
```

## What the live page says about a change

The page `/trip site` builds carries two placeholders, and every push fills them in the copy it pushes, from the trip's own records: the notice that a change is waiting for approval, was recently published, or was proposed and not made, and a version line with the change's number, its dates, the plan's code and, on a trip that declares approvers, the approvals as the organizer stated them. The notice: after an edit, the live page shows the pending notice once `confirm` or `preview` proposes it; `update` before that shows none. When the plan is put back as it was published while the live page shows a change waiting, the next push says the proposed change was not made and the plan published on its date stands. That notice shows for 7 days from that push, by the reader's own clock when the page opens, the same whether or not the change had its approvals, and the published plan's date, approval count and code do not change; a change proposed, shown and dropped again starts its 7 days again. A change dropped before any push showed it waiting shows no notice.

## After upgrading the engine

The first `publish`, `update`, `rotate`, `confirm` or `preview` on each trip after an upgrade carries the trip's approval records over before it does anything else, and asks no traveller anything. What it records follows from what the trip held:

- **Nothing waiting for approval.** The page on disk is recorded as the published plan, change 1, and every approval recorded for it counts for it.
- **A change approved and not yet pushed.** It is recorded as an open proposal with its threshold met, and the approvals recorded for it count for it.
- **A change still collecting approvals, or one whose approvals went stale.** It is recorded as an open proposal, the approvals recorded for it count for it, and the published plan is recorded as carried over.
- **A state the run cannot read.** The trip is held, nothing is written, and the message names the reason.

A change the live page showed as waiting before the upgrade, and dropped before a push by this version showed it, shows no notice that it was not made. One push while the change is still open closes that gap: its drop is announced from then on.

A traveller's reply that names the plan's code as it stood before the upgrade is accepted by `confirm` and counts for the open proposal. Four cases ask you for one act at a terminal:

- **A page built before the upgrade** has no place for the notice. The live site keeps serving it, and every command above holds, naming `/trip site`: rebuild the page, then, once the change has its approvals, run `confirm` at a terminal to confirm the rebuilt page.
- **A page rebuilt with the placeholders before the first run after an upgrade** is held by every push until you run `confirm` at a terminal to confirm it.
- **A file the plan is keyed on that is newer than the page**: the first run asks, at a terminal, whether to key the plan as the files now stand, and you confirm by typing `CONFIRM`; anywhere else it holds, naming that.
- **A trip with approvers that was never published** holds its first publish until you run `confirm` once more at a terminal.

**A site whose maps are blank** was built before the engine drew its own maps. Its map background needs a key it never had. In the engine, run `/trip site` on the trip, which moves the maps and leaves the plan alone. Then run `confirm` at a terminal and `update`. `confirm` asks you to type `CONFIRM`. On a trip that declares approvers it first asks for a reply: press Enter there, because the approvals already given still stand. Without `confirm`, `update` never publishes the new page: it either stops and names `confirm`, or pushes the page already live once more, blank maps included, and still says `Updated`.

## A rotation that stops, and what it refuses

If an earlier `update` or `rotate` stopped at its push, `rotate` refuses until that page is dealt with: remove the trip's `.publish` directory (it is cloned again, and nothing is lost), or run `update` first if the current passphrase's holders should see the page. It reads the site before it writes anything, and refuses one it cannot reach, one rewound since this clone last recorded it, and one this clone is behind; the remedy for the last two is the same removal. A push that fails may still have reached the site: `.passphrase` already holds the new passphrase, and `update` finishes the rotation. Where the failed push's message says it left a staged publish record, the run it names finishes the push with that record, needing no terminal, while the plan and the page stay as the failed push left them; if either changes first, every push holds on that record until `confirm`, run at a terminal, asks which plan the live site carries. `rotate` records that rotation beside the trip immediately after it writes the new key — the key file it wrote, and the page and the commit it replaced — and that record is what lets `update` publish under a key the live page is not yet under, while all three still stand; a site taken down and published again is a new commit, so it never matches. A successful push by `update` or `rotate` clears it. `rotate` also refuses a new passphrase that already opens the live page, because such a rotation would revoke nothing.

## Listing published sites

**Listing published sites** (read-only — never writes, encrypts, or pushes):
```bash
<engine-root>/scripts/publish-trip-site.sh list --data-root <data-root>
```
Prints every trip under `<data-root>/trips/` with its repo, live URL (or "not published"), last-published vs last-edited dates, and `build-to-published`: whether the page last pushed is the newest local build, compared by content rather than by clock. It is evaluated outside `trip.freshness`, is report-only, and needs no network (`skills/trip-publish/SKILL.md` § *list* declares it).

## What a takedown needs, and what persists after it

The default `unpublish` deletes the per-trip repo, and `CLAUDE.md` § *Publishing to GitHub Pages* carries both takedown lines. Deletion needs the `delete_repo` gh scope (grant once with `gh auth refresh -h github.com -s delete_repo`), and prompts you to type the repo name to confirm. `--disable-pages-only` instead disables Pages and keeps the repo (reversible). Either way `unpublish` is idempotent: it is a no-op where GitHub reports the repository — or, under `--disable-pages-only`, its Pages site — already gone. Where GitHub cannot be asked, or refuses the takedown, it says the site may still be served and exits non-zero, so `/trip-decommission archive` stops before it marks the trip. Content may persist in third-party caches or clones after takedown.

## What "private" means here

> **What "private" means here.** The published bytes are world-fetchable ciphertext; security rests on passphrase strength plus the 600k-iteration KDF, not on access control — anyone can download the file and attempt an offline guess. Use a strong passphrase. This is privacy-by-construction (a fresh repo, only ciphertext ever committed), not an identity-gated ACL.
>
> **What still leaks (metadata).** By default the per-trip repo is named `<destination>-<year>-trip` and is public, so the destination and year show on your GitHub profile even though the itinerary itself is encrypted; commit timestamps reveal when you publish. Only the itinerary *content* is protected — not the fact that the trip exists. Pass `--opaque` at publish (or set a custom name in `trips/<destination>-<year>/.publish-slug`) to keep destination/year out of the repo name; commit timestamps still reveal publish activity.
>
> **Trust boundary.** Encryption runs via `npx staticrypt` (pinned to an exact version); your passphrase is passed to that package at publish time, so you are trusting the pinned StatiCrypt release and the npm supply chain.
>
> The trip repo is independent from this engine repo — a standalone public repo containing only encrypted pages: the site's `index.html` and, while a change is previewed, its preview at `preview/<n>/index.html`. The plaintext itinerary, agent outputs, and `.passphrase` stay under `<data-root>/trips/` and are never published.
