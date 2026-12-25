#!/usr/bin/env bash
#
# publish-trip-site.sh — private-by-default publishing for travel-planner trip sites.
#
# Encrypts a generated trip site with StatiCrypt (AES-256-CBC + HMAC-SHA256,
# 600k PBKDF2-SHA256) and publishes ONLY the ciphertext to a per-trip PUBLIC repo
# with GitHub Pages.
# The plaintext itinerary never leaves the trips/ working dir under the operator's data
# root (reference/trip-resolution.md § Resolving a trip), and is never written to the per-trip repo or its
# history. Because each trip is a fresh repo, privacy is by construction.
#
# Security model (be honest about it): the published artifact is world-fetchable
# ciphertext. Anyone can download it and attempt an OFFLINE brute force. The privacy
# guarantee therefore reduces to passphrase strength x KDF cost (600k iterations,
# fixed by StatiCrypt). This is "secret-gated", not "access-controlled". Use a strong
# passphrase and share it over a private channel.
#
# Usage:
#   publish-trip-site.sh publish   <trip-dir> [--plaintext] [--opaque]
#   publish-trip-site.sh update    <trip-dir>
#   publish-trip-site.sh confirm   <trip-dir>   (interactive; records each approver's reply to the plan as the organizer's statement,
#                                                where approvers are declared, and the organizer's confirmation of the page as built)
#   publish-trip-site.sh rotate    <trip-dir> [--passphrase <new>]
#   publish-trip-site.sh preview   <trip-dir> [--remove]   (hosts the preview of a proposed change beside the live site;
#                                                          --remove takes a hosted preview down)
#   publish-trip-site.sh erasure-prepare <trip-dir>   (before /trip-record's erase verb: previews down, a private snapshot)
#   publish-trip-site.sh erasure-finish  <trip-dir>   (after it: approvals carried over where they can be; snapshot removed)
#   publish-trip-site.sh list                       (read-only inventory of all trips under trips/; gh optional)
#   publish-trip-site.sh unpublish <trip-dir> [--disable-pages-only] [--yes]
#
#   <trip-dir>     A trip working dir, e.g. trips/tokyo-2026 (contains outputs/<name>-travel-site.html).
#                  A relative one resolves against --data-root when that is given, else against the
#                  working directory; an absolute one is used as given.
#   --data-root <dir>
#                  Accepted by every subcommand, after it: the operator data root, the directory
#                  holding trips/, people/ and groups/. Roots a relative <trip-dir>, list's scan and
#                  the person store. Name it when the engine is installed apart from your data.
#   --plaintext    Opt OUT of privacy: publish the unencrypted site (default is encrypted).
#   --opaque       Name the per-trip repo opaquely (random slug — no destination/year); persisted to .publish-slug.
#   --passphrase   Supply a specific new passphrase for rotate (else one is generated).
#   --disable-pages-only   unpublish: take the site offline but KEEP the repo (reversible). Default DELETES the repo.
#   --yes          unpublish: skip the interactive confirmation (required for a non-interactive delete).
#
# Approval gate (ADR-029, which supersedes in part the organizer-confirm rule of ADR-003 §
# Decision 2). Every push — publish, update, rotate and preview — reads two keys of the working copy: the
# itinerary key, over the plan's source files, and the page key, over the built page. It compares them with the
# published record (.published-itinerary: plan=, page=) and decides by one table (publish.check). A page goes out
# only where the organizer has confirmed, at a terminal, that it renders this exact plan (.change-confirmed:
# plan=, page=) and, on a trip that declares approvers, the declared number of them have approved this exact
# plan; a first publish of a trip with no approvers is the organizer's own act. Where the new page is held, a push
# serves the published page with a fresh notice, or holds and names the act that clears it. The engine writes the
# notice and the version line into the page's placeholders, so a page built before this version holds until it is
# rebuilt with /trip site. A trip published under the released scheme is carried over first, once, with no one
# asked again. A staged publish record left by a push of this version's that failed is finished by the next publish,
# update or rotate whose plan and page are that record's, through the whole gate; any other holds every push until
# confirm, at a terminal, asks which plan the live site carries.
#   - A trip that declares no approvers is gated on the organizer's one confirmation of the pair.
#   - A trip that declares approvers (<trip-dir>/.approvers, written by /trip-record .approvers) is gated
#     on the declared number of them approving this exact plan, each approval recorded by the organizer at
#     a terminal as the organizer's statement, and then on the organizer's confirmation of the page.
# Record either with `confirm` (terminal only, no override flag). An approval binds to that exact
# itinerary content, so a later edit re-opens the gate.
#
# Passphrase resolution for publish and update (in order): $STATICRYPT_PASSWORD, then
# <trip-dir>/.passphrase. With neither, publish, and only publish, first generates a strong one and
# saves it to <trip-dir>/.passphrase (under the data root, chmod 600); the resolver itself never
# generates, and refuses. update never generates a key: with neither source it refuses, before the
# resolver, naming rotate. When the variable is set AND the trip also has a .passphrase holding
# a different key — or one that cannot be read as a key — publish and update REFUSE rather than
# choose, before any network call: .passphrase is the key of record, and a silent choice between
# two keys is how the next routine update used to undo a rotation (GHSA-gmm2-v7rr-jq7r). The only
# remedy offered is to unset the variable; keys change only through rotate. Before a push that re-encrypts,
# update confirms that the key it will use opens the page the site serves now, read from the clone's fetched tip,
# whichever store supplied the key, and refuses otherwise. The one exception is a rotation whose push failed, which
# <trip-dir>/.rotation-pending records — the key file it wrote, and the page and the commit its push would have
# replaced — and update finishes while all three still stand. rotate refuses a new key that already opens that page.
# A key file is flushed to disk before any push that depends on it. rotate never reads
# the variable for its key: it re-encrypts under the new passphrase, and records it in
# .passphrase only once that ciphertext is committed, immediately before the push. update
# re-reads .passphrase just before its own push, after fetching the site's current state; a
# rotation that has recorded a different key by then, or that pushes first, stops it, and it takes
# its own commit back out where it safely can, so a later push cannot carry it.
# rotate refuses while the per-trip clone holds a page an earlier run committed but did not
# push: pushed on top, that page would reach history under the key being revoked. It also reads the
# site before it writes anything, and refuses one it cannot reach, one rewound since this clone last
# recorded it, and one this clone is behind. A push carries the commit its own run made, never another
# command's newer one, and update's and rotate's pushes are bound to the site as each last fetched it
# — so a run that loses a race to another command stops and says so instead of reporting success, in
# words that allow its push may have reached the site. The site is published from main, and a
# clone on any other branch is refused.
#
# Commands on one trip are serialized by a per-trip lock (#1819): a directory, <trip-dir>/.publish-lock,
# created atomically with mkdir and holding one record of the command, its process id and its start time
# — no key and no path. publish, update, rotate and unpublish (both limbs) take it before they read
# anything; confirm takes it immediately before it writes a record, so an organizer at its prompt holds
# nothing; list takes none. A command that finds the lock held refuses at once, naming the command that
# holds it and whether that process is still running on this machine; it never waits for it. A lock held by a
# running command refuses with exit status 75, and one whose holder is not running on this machine, or
# whose record cannot be read, with 76, so an unattended caller can tell a busy trip from a lock left
# behind without reading the message; every other refusal exits 1. A command that arrives in the first
# instants after another creates the lock, before that one's record is in place, reads the record again,
# ten reads 0.05 s apart, and names the holder once the record lands; where that one finishes and
# releases the lock meanwhile, the trip is free, and the command takes the lock and runs. Only a record
# still missing at the tenth read — a holder stopped between creating the lock and writing its record,
# say — is told 76, its record cannot be read. Every exit releases the lock, a
# refusal included, and so do an interrupt, a hangup and a terminate signal. A run killed outright, a
# crash or a power loss leaves the directory in place. It is never broken automatically, because its
# holder may be running on another machine that shares the data root; where its holder is not running,
# the refusal names its removal for once no command is running on the trip. A holder reported as running
# may still be stale: after a crash or a restart its process id can belong to an unrelated process, which
# the start time the refusal prints tells, and ps -p <pid> shows what that process is. The lock covers
# one machine's data root. Two machines
# publishing one trip are still stopped only by the bound pushes and read-backs above.
#
# Repo slug resolution (in order): <trip-dir>/.publish-slug, else the convention
# <destination>-<year>-trip. Drop a repo name in .publish-slug to publish to a custom or
# pre-existing repo instead of the derived one (resolved identically by every subcommand). A
# pre-existing repo takes its first push from publish, and only while the host says it is empty and
# public; update and rotate refuse it, naming publish, and publish refuses any repo holding anything.
# --opaque generates such a name for you (a random slug) and saves it there on first publish.
#
set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# Output helpers
# ─────────────────────────────────────────────────────────────────────────────
info() { printf '\033[1;34m▸\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m✗ ERROR:\033[0m %s\n' "$*" >&2; exit 1; }

# ─────────────────────────────────────────────────────────────────────────────
# Preflight — required tooling
# ─────────────────────────────────────────────────────────────────────────────
# Read-only preflight — gh only (no publish tooling). Used by list / unpublish.
preflight_ro() {
  command -v gh  >/dev/null 2>&1 || die "gh (GitHub CLI) not found."
  gh auth status >/dev/null 2>&1 || die "gh is not authenticated. Run: gh auth login"
}

# perl is not optional, and it is asserted HERE — in ONE place, with ONE message — so that
# its absence is an early, named, actionable failure rather than a projection that quietly
# answers differently mid-run. Every verdict this file reaches about the CONTENT of a
# render is computed from a perl text projection — strip_to_text (verify_ciphertext),
# strip_to_published_text and strip_to_text_blocks (verify_publishable_content) and
# strip_to_itinerary_text (the #552 organizer-confirm gate). None of the last three has an
# equivalent expressible in sed, so there is nothing to degrade to; see the notes above
# strip_to_text_blocks and strip_to_itinerary_text.
#
# TWO CALLERS, AND THEIR REASONS ARE NOT THE SAME ONE (#749). preflight calls it, so
# cmd_publish and cmd_update reach it BEFORE the render is resolved and before the gate
# runs: on a machine without perl the operator is told the cause, that perl is missing,
# rather than meeting a symptom of it further on — with a baseline recorded, for one, the
# gate cannot identify the render's itinerary content and aborts `undetermined` (#1184).
# cmd_confirm calls it DIRECTLY, and has to — it cannot call preflight at all, because
# preflight also demands npx and an authenticated gh while confirm is local, TTY-only and
# offline. Its own reason
# is the CAUSE, not the symptom: without this assertion it resolves the gate state first,
# is handed an empty digest by a projection that could not run, and the state reads
# `undetermined` — which confirm refuses before the terminal check and the prompt (#1184).
# That is safe, but the refusal names the symptom ("could not determine whether its
# itinerary changed") where the truth is that perl is missing. Before #1184 the same path
# PRINTED a gate state that perl's absence fabricated — "the itinerary moved since you
# confirmed it", for a plan that may not have moved — and asked the organizer to type
# CONFIRM against it, which is why #749 put this assertion here. Asserting perl first names
# perl, so the assertion belongs before that resolution, not merely before the prompt.
#
# A SEPARATE FUNCTION RATHER THAN A SECOND COPY. Two spellings of one dependency assertion
# are two messages that drift apart. This is the file's existing require_* shape — assert
# a condition, die otherwise, return nothing — and its body is builtins only, so it runs to
# its verdict under a stripped PATH with nothing stubbed. Graded by S11g (in place, inside
# preflight), S11h (on its own, with no gh or npx stub in scope) and S11i (reached from
# cmd_confirm, and reached in time).
require_perl() {
  command -v perl >/dev/null 2>&1 || die "perl not found — this script derives every content verdict (the ciphertext guard, the publishable-content guard, and the organizer-confirm gate) from perl text projections. Install perl and re-run."
}

preflight() {
  command -v npx  >/dev/null 2>&1 || die "npx not found (install Node.js — StatiCrypt runs via npx)."
  require_perl
  preflight_ro
}

# ─────────────────────────────────────────────────────────────────────────────
# No-reply commit identity — never leak a real email into a public per-trip repo.
# Derives the canonical GitHub no-reply address: <id>+<login>@users.noreply.github.com
# ─────────────────────────────────────────────────────────────────────────────
NOREPLY_NAME=""
NOREPLY_EMAIL=""
resolve_noreply_identity() {
  local login id
  login=$(gh api user --jq '.login') || die "could not read GitHub user."
  id=$(gh api user --jq '.id')        || die "could not read GitHub user id."
  NOREPLY_NAME="$login"
  NOREPLY_EMAIL="${id}+${login}@users.noreply.github.com"
}

commit_noreply() { # <repo_dir> <message>
  local repo_dir="$1" msg="$2"
  # Identity is set via BOTH -c config AND the GIT_* env vars. The env vars take
  # PRECEDENCE over -c, so a hostile GIT_AUTHOR_EMAIL / GIT_COMMITTER_EMAIL already
  # in the environment cannot override the no-reply identity into a public repo.
  # Signing is pinned off here, with -c, which outranks the operator's global and repository
  # configuration and GIT_CONFIG_*: an operator's signature on a public per-trip repository is the
  # same leak as their email, and no signing program may run for a commit this script makes.
  # A GIT_AUTHOR_DATE or GIT_COMMITTER_DATE in the environment is discarded, in a subshell so the
  # caller's environment is untouched, and the commit takes the current time: with the identity and
  # the message fixed, a republished plaintext site's root commit differs from the one it replaced only
  # by its dates, and the pending-rotation marker's base-commit binding rests on that difference.
  ( unset GIT_AUTHOR_DATE GIT_COMMITTER_DATE
    GIT_AUTHOR_NAME="$NOREPLY_NAME"    GIT_AUTHOR_EMAIL="$NOREPLY_EMAIL" \
    GIT_COMMITTER_NAME="$NOREPLY_NAME" GIT_COMMITTER_EMAIL="$NOREPLY_EMAIL" \
    git -C "$repo_dir" -c "user.name=${NOREPLY_NAME}" -c "user.email=${NOREPLY_EMAIL}" -c commit.gpgsign=false \
      commit --quiet -m "$msg" )
}

# ─────────────────────────────────────────────────────────────────────────────
# Passphrase generation and resolution.
# NOTE: With KDF iterations fixed at 600k, passphrase entropy IS the security margin.
# Default = 6 word list words chosen with a CSPRNG (/dev/urandom), ~14 bits/word from a
# ~25k-word list ≈ 88 bits. Falls back to 48 hex chars (192 bits) with no word list.
# Override the policy here if you want longer/stronger passphrases.
# ─────────────────────────────────────────────────────────────────────────────
# rc 1, with no passphrase printed and its word list removed, where the CSPRNG read fails.
gen_passphrase() {
  local wl=/usr/share/dict/words n idx r out="" tmp
  if [ -r "$wl" ]; then
    tmp="$(mktemp "${TMPDIR:-/tmp}/tp-words.XXXXXX")" || return 1
    LC_ALL=C grep -E '^[a-z]{4,8}$' "$wl" > "$tmp" 2>/dev/null || true
    n=$(wc -l < "$tmp"); n=${n//[^0-9]/}
    if [ "${n:-0}" -ge 2000 ]; then
      for _ in 1 2 3 4 5 6; do
        # Uniform-ish CSPRNG index: 4 random bytes from /dev/urandom, mod n.
        r="$(od -An -N4 -tu4 < /dev/urandom | tr -d ' ')" || r=""
        case "$r" in ''|*[!0123456789]*) rm -f "$tmp"; return 1 ;; esac
        idx=$(( r % n + 1 ))
        out="${out:+$out-}$(sed -n "${idx}p" "$tmp")"
      done
      rm -f "$tmp"; printf '%s' "$out"; return
    fi
    rm -f "$tmp"
  fi
  # Fallback: 48 hex chars (192 bits) straight from the CSPRNG.
  od -An -N24 -tx1 /dev/urandom | tr -dc 'a-f0-9'
}

# update never generates a key. A key made here would re-encrypt the site and lock out everyone
# holding the current passphrase, with nothing announced; rotate is the command that announces the one
# it sets. Called in cmd_update before the resolver. The resolver generates nothing either and would
# refuse too, but in words that cannot tell absence from an unreadable file and that name no remedy
# for a published trip. The test is the resolver's own, so what passes here is what the resolver can read.
# Absence and an unreadable file are different conditions and take different words (ADR-007 § 2): the
# second is a key that may well be the live one. Value-free, as every refusal here is. Whether a trip was
# published --plaintext is not recorded anywhere, so the first message speaks to both kinds of trip.
require_key_for_update() { # <trip_dir>
  local pf="$1/.passphrase"
  [ -z "${STATICRYPT_PASSWORD:-}" ] || return 0
  [ -r "$pf" ] && return 0
  if [ -e "$pf" ] || [ -L "$pf" ]; then
    die "update refused — $pf exists but cannot be read, and update never generates a key: a new one would lock out everyone holding the current passphrase. Nothing was encrypted, committed or pushed, and the file was not touched. Restore read access to it and re-run update, or, to change the site's passphrase, run rotate."
  fi
  die "update refused — this trip has no key at $pf and STATICRYPT_PASSWORD is unset, and update never generates a key: a new one would lock out everyone holding the current passphrase. Nothing was encrypted, committed or pushed, and no passphrase was written. If you hold the current passphrase, put it back at that path, or set STATICRYPT_PASSWORD, and re-run update. If it is lost, run rotate, which announces the passphrase it sets. If this site was published --plaintext: rotate encrypts it from then on, while earlier pages stay in its history; unpublish followed by publish --plaintext keeps it plaintext."
}

# publish's first key (#1614, review CD-1). A trip publish has never published has no key yet, so one
# is generated and recorded here, immediately before the resolver: the resolver then holds no generation
# path at all, and no update can reach one in any window. It generates only with the variable unset and no
# key file where the key path resolves, and a link into a key store still takes the key where it points.
# A key file that is there and cannot be read is refused, never replaced (#2213): it may hold a passphrase
# already given out, for an earlier site of this trip or for this one, and a new key would stop it opening
# the site. update refuses the same state in its own words. rotate makes its own key and does not come
# through here.
ensure_first_key() { # <trip_dir>
  local pf="$1/.passphrase" p t
  [ -z "${STATICRYPT_PASSWORD:-}" ] || return 0
  [ -r "$pf" ] && return 0
  t="$(resolve_key_path "$pf")" || die "could not follow $pf to the file it links to — nothing was recorded."
  if [ -e "$t" ]; then
    die "publish refused — $pf exists but cannot be read$( [ "$t" = "$pf" ] || printf ' (it links to %s)' "$t" ), and publish never writes over a passphrase it could not read: it may be one you have already given out, for an earlier site of this trip or for this one, and a new key would stop it opening the site. Nothing was encrypted, committed or pushed, no passphrase was written, and the file was not touched. Restore read access to it and re-run publish; or, to have publish make a first key, move it aside — rename it — and re-run publish."
  fi
  p="$(gen_passphrase)" || die "publish: the passphrase generator failed. Nothing was encrypted, committed or pushed, and no passphrase was written. Re-run publish."
  [ "${#p}" -ge 12 ] || die "publish: the passphrase generator produced no usable passphrase. Nothing was encrypted, committed or pushed, and no passphrase was written. Re-run publish; if it happens again, check that /dev/urandom and od are available."
  write_passphrase_file "$pf" "$p"
}

# The key publish and update encrypt under. It reads a key and never makes one: publish generates a
# trip's first key before it calls this, and update refuses before it when no key can be read. rotate
# does NOT come through here: it supplies its own new key, so this resolver's environment branch can
# never pre-empt a rotation.
get_passphrase() { # <trip_dir>
  local trip_dir="$1" pf="$1/.passphrase" p=""
  if [ -n "${STATICRYPT_PASSWORD:-}" ]; then
    p="$STATICRYPT_PASSWORD"
  elif [ -r "$pf" ]; then
    p="$(cat "$pf")"
  else
    die "no key could be read at $pf and STATICRYPT_PASSWORD is unset, and the passphrase resolver reads a key and never makes one. Nothing was encrypted, committed or pushed, and no passphrase was written. If the file was there when this command began, another program removed or changed it while the command ran: put the current passphrase back at that path and re-run. A trip's first key is generated by publish, and a new one is set by rotate."
  fi
  [ "${#p}" -ge 12 ] || die "passphrase too weak (need ≥12 chars for a public, brute-forceable ciphertext). If STATICRYPT_PASSWORD is set, unset it. Otherwise the key in $pf is too short: on a published trip, change it with rotate; on a trip not yet published, replace it with a longer one, or delete the file and publish will generate one."
  printf '%s' "$p"
}

# The file a key actually lives in. A .passphrase that is a symbolic link — into a key store,
# say — is followed, so a new key lands where the link points and the link survives. Bounded:
# a chain of more than eight links, or a link readlink cannot read, is refused, not guessed at.
resolve_key_path() { # <path> -> the path to write, on stdout
  local p="$1" t n=0
  while [ -L "$p" ]; do
    n=$((n+1)); [ "$n" -le 8 ] || return 1
    t="$(readlink "$p")" || return 1
    case "$t" in /*) p="$t" ;; *) p="$(dirname "$p")/$t" ;; esac
  done
  printf '%s' "$p"
}

# Record a passphrase in <pf>: owner-only from creation (mktemp creates 0600, where
# `printf > f; chmod 600 f` leaves the file world-readable until the chmod), and atomic — a
# rename in the same directory as the file the key lives in — so a crash cannot leave half a key
# behind, and a symlinked <pf> keeps its link. On any failure the staged copy is removed and
# nothing is recorded.
# The same path, proven BEFORE anything is committed. rotate records its key only at its commit
# point, after committing, so a link it could not follow, or a directory it could not stage in,
# stopped it there with a commit left in the clone, which the next rotate then refused as an
# earlier run's unpushed page. Same refusals, same words, nothing committed yet. A key store that
# disappears between this proof and the write is still caught by write_passphrase_file itself.
prove_key_path() { # <passphrase_file>
  local pf dir
  pf="$(resolve_key_path "$1")" || die "could not follow $1 to the file it links to — nothing was recorded."
  [ ! -e "$pf" ] || [ -f "$pf" ] || die "could not record a passphrase at $pf — it is not a regular file. Nothing was recorded."
  dir="$(dirname "$pf")"
  [ -d "$dir" ] && [ -w "$dir" ] || die "could not stage a passphrase beside $pf — nothing was recorded."
}

# Flush <path> — a file, or a directory whose entry a rename just changed — to the device (#1821). fsync(2) through
# perl, which every key writer already requires (preflight); on darwin also F_FULLFSYNC (51), which asks the drive to
# flush its own cache, as fsync(2) on that host says a write needs for a tighter guarantee. A filesystem that refuses
# F_FULLFSYNC still has its fsync. Non-zero only when fsync itself fails.
_flush_path() { # <path>
  perl -MIO::Handle -e 'open(my $h, "<", $ARGV[0]) or exit 1; $h->sync or exit 1;
    if ($^O eq "darwin") { fcntl($h, 51, 0); } exit 0' "$1"
}

# The staged copy is flushed before the rename and the directory after it, so the key a push depends on is on disk
# before the push starts (#1821). With defer-dir-flush the caller flushes the directory itself: rotate writes the key
# and then its pending-rotation marker, and flushes once after both, so a directory that cannot be flushed is reported
# by the state both writes left rather than from inside this writer, before the marker exists (review CD-4).
write_passphrase_file() { # <passphrase_file> <passphrase> [defer-dir-flush]
  local pf p="$2" tmp
  pf="$(resolve_key_path "$1")" || die "could not follow $1 to the file it links to — nothing was recorded."
  [ ! -e "$pf" ] || [ -f "$pf" ] || die "could not record a passphrase at $pf — it is not a regular file. Nothing was recorded."
  tmp="$(mktemp "${pf}.XXXXXX")" || die "could not stage a passphrase beside $pf — nothing was recorded."
  if ! { printf '%s\n' "$p" > "$tmp" && _flush_path "$tmp"; }; then
    rm -f "$tmp"; die "could not write and flush the passphrase beside $pf — nothing was recorded."
  fi
  mv -f "$tmp" "$pf" || { rm -f "$tmp"; die "could not record the passphrase in $pf — nothing was recorded."; }
  [ "${3:-}" != defer-dir-flush ] || return 0
  _flush_path "$(dirname "$pf")" \
    || die "the passphrase was written to $pf, but the directory holding it could not be flushed to disk, so a crash could still undo the write. Nothing was pushed. Re-run the command."
}

# 0 when <pf> is a readable regular file and its key — read exactly as the resolver reads it,
# through $(cat) — is <passphrase>. Regular files only: cat on a FIFO would block forever. A
# value-free comparison: nothing is printed either way.
passphrase_file_holds() { # <passphrase_file> <passphrase>
  [ -f "$1" ] && [ -r "$1" ] && [ "$(cat "$1")" = "$2" ]
}

# The one refusal both callers of require_passphrase_sources_agree share. Value-free: it names
# the variable and the path, never a value, a length or a prefix. It offers ONE direction —
# unset the variable — because "make the two match" would copy a revoked key back into the key
# of record on exactly the trips this refusal exists to find.
refuse_passphrase_conflict() { # <passphrase_file>
  die "STATICRYPT_PASSWORD is set, and $1 — this trip's key of record — holds a different passphrase, or cannot be read as one. Refusing rather than choosing between two keys: one of them is a key you meant to retire. Unset STATICRYPT_PASSWORD and re-run; to change the site's passphrase, use rotate. Nothing was cloned, encrypted or pushed."
}

# TWO KEYS MAY NOT BOTH SPEAK (GHSA-gmm2-v7rr-jq7r). publish and update take their key from
# STATICRYPT_PASSWORD when it is set, and rotate records its new key in .passphrase. When both are
# present and are not the same key, this run is about to publish under a key someone meant to
# retire — which is exactly how a routine update used to undo a rotation. So refuse; never choose.
#
# Called FIRST by cmd_update and cmd_publish, before preflight: it is read-only and local, so the
# refusal happens with no network call at all. Its name deliberately does not contain the
# resolver's name — the guard suite counts the resolver's call sites in cmd_publish (PP6).
require_passphrase_sources_agree() { # <trip_dir> -> returns 0, or dies via refuse_passphrase_conflict
  local pf="$1/.passphrase"
  [ -n "${STATICRYPT_PASSWORD:-}" ] || return 0   # an empty variable is unset, here as in the resolver
  [ -e "$pf" ] || [ -L "$pf" ] || return 0        # no key of record at all: nothing to disagree with
  # A .passphrase that exists but cannot be read AS the variable's key — unreadable, not a regular
  # file, empty, a second line, a CRLF — is a disagreement, never an absence: falling back to the
  # variable there was the old resolver's fail-open. Compared as the resolver reads it, via $(cat).
  passphrase_file_holds "$pf" "$STATICRYPT_PASSWORD" && return 0
  refuse_passphrase_conflict "$pf"
}

# Take THIS run's own commit back out of the per-trip clone, and nothing else. <commit> is the one
# encrypt_verify_commit read back and proved by its page, so it is this run's own. Two more tests.
# Unpublished: another command's push can carry this commit beneath its own, and a page already on
# the site is not discarded by moving a local branch — so a commit on the remote, or a remote that
# cannot be read, is left alone. Position: main moves back to the commit's parent only while it
# still points at <commit>, a compare-and-swap, so whatever sat beneath this one (a rotation's
# committed-but-unpushed page, which the next update exists to carry) stays. Never a reset of the
# clone: resetting a clone another run is using can turn that run's push into a no-op that still
# reports success. The index and working tree are left alone; the next run's copy and add replace
# them.
discard_own_commit() { # <pub_dir> <this-run's-own-commit>
  local parent
  [ -n "${2:-}" ] || return 1
  git -C "$1" rev-parse --verify -q refs/remotes/origin/main >/dev/null || return 1
  git -C "$1" merge-base --is-ancestor "$2" refs/remotes/origin/main
  case $? in 1) ;; *) return 1 ;; esac
  parent="$(git -C "$1" rev-parse --verify -q "$2^")" || return 1
  git -C "$1" update-ref -m "discard own commit: key of record changed" refs/heads/main "$parent" "$2"
}

# The key of record, re-read immediately before a push, and again after a push that reported failure.
# If .passphrase no longer holds the key this run encrypted under, another rotate or update recorded a
# different key after this run resolved its own, and pushing now would put a revoked key back over it.
# So stop — and take this run's own commit back out first: it is a page under the replaced key, and the
# clone is reused as it stands, so a commit left there rides the next push. A trip with no .passphrase
# (the variable supplies its key) has no record to compare, and passes. Before a push the refusal says
# this run pushed nothing, which is then true. After a push that reported failure that is not known — a
# push that reports failure may still have landed — so that caller passes the sentence that says so and
# names the remedy, and the refusal says it in place of claiming nothing was pushed.
require_key_of_record() { # <trip_dir> <passphrase-this-run-encrypted-under> <pub_dir> <this-run's-own-commit> [<after-the-push sentence>]
  local pf="$1/.passphrase"
  [ -e "$pf" ] || return 0
  passphrase_file_holds "$pf" "$2" && return 0
  if discard_own_commit "$3" "$4"; then
    [ -z "${5:-}" ] || die "$pf changed while this update was running — another rotate or update recorded a different key after this run resolved its own. This run discarded its own commit from $3. $5"
    die "$pf changed while this update was running — another rotate or update recorded a different key after this run resolved its own. This run pushed nothing and discarded its own commit, so no later push can carry its page under the replaced key. Re-run update."
  fi
  [ -z "${5:-}" ] || die "$pf changed while this update was running — another rotate or update recorded a different key after this run resolved its own. This run could not confirm its own commit in $3 and take it back — another command may have committed on top of it. $5"
  die "$pf changed while this update was running — another rotate or update recorded a different key after this run resolved its own. This run pushed nothing itself, but could not confirm its own commit in $3 and take it back — another command may have committed on top of it, and may already have published it. Remove $3 before re-running update, so no later push from it carries a page under the replaced key."
}

# Whether <passphrase> opens the page at <tip> in the per-trip clone — the page the site serves now, read from the
# clone's fetched tip, which is exactly the page a leased push replaces (#1820, decision 10). The page goes to a
# private temp file and back out; a page that cannot be read is undetermined. Nothing here dies.
_key_opens_live_page() { # <pub_dir> <tip> <passphrase> -> a _key_opens_page verdict
  local kl_f kl_v=""
  kl_f="$(mktemp)" || { printf 'undetermined'; return 0; }
  if git -C "$1" show "$2:index.html" > "$kl_f" 2>/dev/null; then kl_v="$(_key_opens_page "$kl_f" "$3")"; fi
  rm -f "$kl_f"
  printf '%s' "${kl_v:-undetermined}"
}

# The identity of the file a key lives in — inode, mtime, size — or nothing. Any rewrite changes it: a rename gives
# a new inode, and a restore from a copy that keeps the mtime still lands as a new file.
_key_file_identity() { # <passphrase_file>
  local ki_p ki_i ki_m ki_s
  ki_p="$(resolve_key_path "$1")" || return 0
  [ -f "$ki_p" ] || return 0
  ki_i="$(ls -di "$ki_p" 2>/dev/null)" || return 0; ki_i="${ki_i#"${ki_i%%[![:space:]]*}"}"; ki_i="${ki_i%%[[:space:]]*}"
  ki_m="$(_epoch_of_file "$ki_p")"; ki_s="$(wc -c < "$ki_p" 2>/dev/null)"; ki_s="${ki_s//[^0-9]/}"
  [ -n "$ki_i" ] && [ -n "$ki_m" ] && [ -n "$ki_s" ] || return 0
  printf '%s:%s:%s' "$ki_i" "$ki_m" "$ki_s"
}
pending_rotation_path() { printf '%s' "$1/.rotation-pending"; }

# The pending-rotation marker (#1820, D-3; review CD-1, bound to the commit as well after Stage 7's F-02). rotate
# writes it immediately AFTER it records the new key, naming the identity of the key file that write produced;
# base-page, the git blob id of the page the rotation's commit replaces; and base-commit, the commit its leased push
# would have replaced. update finishes a rotation only while .passphrase is still that file AND the site's tip is
# still that commit carrying that page. A key file rewritten since, a site moved under the old key by another copy of
# the trip, or a repository published again falls outside it, and update refuses naming rotate: a site taken down and
# published again is always a new commit, because commit_noreply dates every commit from the clock whatever dates the
# environment pins, even where an unchanged plaintext render reproduces the page's blob. Written
# before the key it would name the old file, which the key write's rename replaces, and would never match. It holds no
# key and no person data: an inode, a time, a size, and the content address of a public page and of a public commit.
# Its directory is flushed by the caller, once, after the key and the marker are both written (review CD-4).
_record_pending_rotation() { # <trip_dir> <base-page blob> <base-commit> -> 0, or non-zero with nothing left
  local rp_f rp_id rp_tmp
  [ -n "${2:-}" ] && [ -n "${3:-}" ] || return 1
  rp_f="$(pending_rotation_path "$1")"
  rp_id="$(_key_file_identity "$1/.passphrase")"; [ -n "$rp_id" ] || return 1
  rp_tmp="$(mktemp "${rp_f}.XXXXXX")" || return 1
  if printf 'key-file=%s\nbase-page=%s\nbase-commit=%s\nsince=%s\n' "$rp_id" "$2" "$3" "$(_iso_now)" > "$rp_tmp" \
     && _flush_path "$rp_tmp" && mv -f "$rp_tmp" "$rp_f"; then return 0; fi
  rm -f "$rp_tmp"; return 1
}
# 0 only when the marker is a readable regular file whose key-file= names .passphrase as it stands now, whose
# base-commit= is the commit <tip> names, and whose base-page= is the page at <tip>. An empty identity — an unreadable
# key file, a link that cannot be followed — or a marker with no base-page or no base-commit never matches. With
# key-file-only, the key file alone is compared: refuse_key_not_live asks it to tell a rotation whose site moved from
# one whose key file was rewritten.
_pending_rotation_matches() { # <trip_dir> <pub_dir> <tip> [key-file-only]
  local pm_f pm_line pm_rec="" pm_base="" pm_commit="" pm_now pm_page pm_tip
  pm_f="$(pending_rotation_path "$1")"
  [ -f "$pm_f" ] && [ -r "$pm_f" ] || return 1
  while IFS= read -r pm_line || [ -n "$pm_line" ]; do
    case "$pm_line" in
      key-file=*) pm_rec="${pm_line#key-file=}" ;; base-page=*) pm_base="${pm_line#base-page=}" ;;
      base-commit=*) pm_commit="${pm_line#base-commit=}" ;;
    esac
  done < "$pm_f"
  pm_now="$(_key_file_identity "$1/.passphrase")"
  [ -n "$pm_rec" ] && [ -n "$pm_now" ] && [ "$pm_rec" = "$pm_now" ] || return 1
  [ "${4:-}" != key-file-only ] || return 0
  pm_page="$(git -C "$2" rev-parse --verify -q "$3:index.html" 2>/dev/null)" || pm_page=""
  pm_tip="$(git -C "$2" rev-parse --verify -q "$3^{commit}" 2>/dev/null)" || pm_tip=""
  [ -n "$pm_base" ] && [ -n "$pm_page" ] && [ "$pm_base" = "$pm_page" ] \
    && [ -n "$pm_commit" ] && [ -n "$pm_tip" ] && [ "$pm_commit" = "$pm_tip" ]
}
# Run after a push that landed, so it warns and never dies.
_clear_pending_rotation() { # <trip_dir>
  local cp_f; cp_f="$(pending_rotation_path "$1")"
  [ -e "$cp_f" ] || [ -L "$cp_f" ] || return 0
  rm -f "$cp_f" || warn "could not remove $cp_f; the rotation it names has now been published, so delete it."
  return 0
}

# update's refusal when the key it would encrypt under does not open the page the site serves now (#1820). This run's
# own commit is taken back out first, compare-and-swap, as require_key_of_record takes it back: it is a page under a
# key the site is not under, and the clone is reused as it stands. <src> names the store, never the key: the variable's
# name, or the path of .passphrase. Value-free, as every refusal here is (CIAC-4). Where the trip holds a rotation whose
# key file still stands but whose site has moved since it read it (review CD-1's narrowing), the refusal says so first,
# with rotate on a fresh clone as its remedy, because the generic remedies after it would abandon that rotation (Stage
# 7's F-04). A marker whose key file was rewritten since is not that state, and gets the generic text alone.
refuse_key_not_live() { # <trip_dir> <pub_dir> <this-run's-own-commit> <does-not-open|not-encrypted|undetermined> <src> <tip> <owner/slug>
  local said tip moved=""
  if _pending_rotation_matches "$1" "$2" "$6" key-file-only && ! _pending_rotation_matches "$1" "$2" "$6"; then
    moved=" The rotation recorded beside the trip in $(pending_rotation_path "$1") could not be finished, because the site changed after that rotation read it, so rotate on a fresh clone is the remedy: remove $2 (it is cloned again from the published site) and run rotate, which sets a new passphrase and announces it."
  fi
  if discard_own_commit "$2" "$3"; then
    said="this run took its own commit back out of $2"
  else
    said="this run could not confirm its own commit in $2 and take it back — remove $2 (it is cloned again from the published site) before re-running"
  fi
  tip="$(git -C "$2" rev-parse --short "$6" 2>/dev/null)" || tip="$6"
  case "$4" in
    does-not-open)
      die "update refused — the key this run would encrypt under, from $5, does not open the page the site serves now ($7 at ${tip}). Publishing under it would lock out everyone who holds the current passphrase. Nothing was pushed, and $said.${moved} If you hold the passphrase that opens the site, put it in $1/.passphrase (or set STATICRYPT_PASSWORD to it) and re-run update. If it is lost, run rotate, which sets a new passphrase and announces it." ;;
    not-encrypted)
      die "update refused — the page the site serves now is not encrypted (this site was published --plaintext), and update would encrypt it under a key nobody was told about. Nothing was pushed, and $said.${moved} To encrypt it from now on, run rotate, which announces the passphrase it sets. unpublish followed by publish --plaintext keeps it plaintext." ;;
  esac
  die "update refused — could not establish whether the key this run would encrypt under opens the page the site serves now (the page could not be read from $2, or StatiCrypt could not be run). Nothing was pushed, and $said. Re-run update when it can."
}

# After a rotation: STATICRYPT_PASSWORD still set, and not the new key, means the next publish or
# update will refuse. Say so — a boolean, on stderr, never a value.
warn_if_environment_differs() { # <new_passphrase>
  [ -n "${STATICRYPT_PASSWORD:-}" ] || return 0
  [ "$STATICRYPT_PASSWORD" = "$1" ] && return 0
  warn "STATICRYPT_PASSWORD is still set in this environment and is not the new passphrase: publish and update will refuse until you unset it. .passphrase is the key of record; change keys only with rotate."
}

# Announce WHERE the site passphrase is, never WHAT it is. Both publish and rotate
# announce through here, and neither writes a passphrase to standard output itself.
#
# Two properties are load-bearing, and neither is a style choice.
#
# (1) THE VALUE IS NOT A PARAMETER. This function is INCAPABLE of disclosing the
#     passphrase; it does not decline to. There is no branch, descriptor or environment
#     here that could withhold it wrongly, because the secret never arrives. An edit that
#     wanted to print the value would have to change both call sites too, which is a
#     visible change rather than a one-character one.
# (2) THERE IS NO BRANCH ON THE CALLER. No terminal test, no flag, no environment probe.
#     A conditional on any of those makes a privacy property depend on HOW the script was
#     invoked, and the caller this bound exists for — bash pre-execution inside a command
#     file, whose standard output is injected into the session transcript — is precisely
#     the one that would take the disclosing limb on a host that allocates a
#     pseudo-terminal. That is the whole objection to a `[ -t 1 ]` gate, and it stands on
#     the SHAPE alone: such a gate makes disclosure a property of the INVOCATION rather
#     than of the code, so the same script withholds or discloses according to how it was
#     run. That is true whether or not a harness can reach the disclosing limb, which is
#     why the bound is stated as "there is no branch" rather than as "the branch is
#     tested" — a property the caller decides is not a property this guard holds.
#
# The branch below is on the DESTINATION's state, not the caller's, and BOTH limbs are
# value-free — it selects which true sentence to print, never whether to disclose. The
# second limb exists because no file is written when STATICRYPT_PASSWORD supplies the
# value, while the message this replaces announced it as saved there
# unconditionally: that claim was already false on that path, and a pointer-only rewrite
# that ignored it would have inherited the falsehood as a dangling pointer.
announce_passphrase_file() { # <label> <passphrase_file>
  local label="$1" pf="$2"
  if [ -r "$pf" ]; then
    printf '\n  %s saved to: %s\n' "$label" "$pf"
    printf '  It stays under your data root and is never published. Read it when you are ready to share it, over a private channel:  cat %s\n' "$pf"
  else
    printf '\n  %s: no file exists at %s, so this run stored no copy of it.\n' "$label" "$pf"
    printf '  The value you supplied is the only copy — keep it, and share it over a private channel.\n'
  fi
}

# ─────────────────────────────────────────────────────────────────────────────
# Locate the trip's generated site HTML and derive the per-trip repo slug.
# ─────────────────────────────────────────────────────────────────────────────
# The newest render, by modification order: the member publish, update and rotate take, and the source
# side of list's build-to-published relation (#2157). One function for both, so the relation compares the
# page as last pushed with the render a push would take, by construction rather than by two copies of
# one selection agreeing. Prints the path, or nothing.
newest_site_html() { # <trip_dir>
  ls -1t "$1"/outputs/*-travel-site.html 2>/dev/null | awk 'NR == 1' || true
}

resolve_site_html() { # <trip_dir>
  local trip_dir="$1" hit
  hit="$(newest_site_html "$trip_dir")"
  [ -n "$hit" ] || die "no *-travel-site.html found in $trip_dir/outputs/ — build the site first."
  printf '%s' "$hit"
}

# Repo slug resolution (in order): <trip-dir>/.publish-slug, else the convention
# <basename>-trip. A .publish-slug file lets a convention-named trip dir publish to a
# custom or pre-existing repo name (e.g. trips/tokyo-2026 -> tokyo-trip) instead of the
# derived one. The slug names a PUBLIC repo, so it is not secret; it lives in the
# trips/ tree under the data root regardless. Resolved identically by publish/update/rotate.
slug_for() { # <trip_dir>
  local trip_dir="$1" sf="$1/.publish-slug" slug
  if [ -s "$sf" ]; then
    slug="$(tr -d '[:space:]' < "$sf")"
  else
    slug="$(basename "$trip_dir")-trip"
  fi
  case "$slug" in
    ''|*[!A-Za-z0-9._-]*) die "invalid publish slug '$slug' — allowed chars: A-Z a-z 0-9 . _ - (fix ${sf} or remove it to use the default '<dir>-trip')" ;;
  esac
  printf '%s' "$slug"
}

# --opaque: give the per-trip repo a name that leaks neither destination nor year.
# Generates a random slug ONCE and persists it to .publish-slug (the file slug_for()
# resolves first), so publish/update/rotate all converge on the same repo. A pre-existing
# .publish-slug always wins — --opaque never overwrites a name the user already chose.
ensure_opaque_slug() { # <trip_dir>
  local trip_dir="$1" sf="$1/.publish-slug" tok
  if [ -s "$sf" ]; then
    info "opaque: .publish-slug already set ('$(tr -d '[:space:]' < "$sf")') — keeping it."
    return
  fi
  tok="trip-$(od -An -N5 -tx1 /dev/urandom | tr -dc 'a-f0-9')"
  # Each step stops on its own failure, whatever errexit is (#1822): a token the random source did not fill would
  # give every such trip one shared name, and a name that did not save would leave this run creating the
  # repository under the destination-and-year name --opaque exists to keep off a public profile.
  case "$tok" in
    trip-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]) ;;
    *) die "publish: could not generate the opaque repository name — the random source gave no usable token. Nothing was created or pushed; without it this run would have named the repository after the trip's destination and year. Re-run publish --opaque; if it happens again, check that /dev/urandom and od are available." ;;
  esac
  { printf '%s\n' "$tok" > "$sf" && [ "$(tr -d '[:space:]' < "$sf")" = "$tok" ]; } \
    || die "publish: could not save the opaque repository name to $sf. Nothing was created or pushed; without it this run would have named the repository after the trip's destination and year. Make $sf writable (a link there must point at a writable place) and re-run publish --opaque."
  ok "opaque: per-trip repo will be '$tok' (saved to $sf — reused by update/rotate)."
}

# ─────────────────────────────────────────────────────────────────────────────
# Encrypt the site into a fresh temp dir; echo that dir. Output file: <dir>/index.html
# ─────────────────────────────────────────────────────────────────────────────
encrypt_to_tmp() { # <src_html> <passphrase>
  local src_html="$1" passphrase="$2" stage enc log
  # The floor lives HERE, at the one place StatiCrypt is invoked, and it stops the run itself
  # rather than relying on the caller's errexit (GHSA-gmm2-v7rr-jq7r). StatiCrypt reads an empty
  # STATICRYPT_PASSWORD as absent, and a short one is brute-forceable offline.
  [ "${#passphrase}" -ge 12 ] || die "refusing to encrypt under a passphrase shorter than 12 characters. Nothing was encrypted."
  stage=$(mktemp -d); enc=$(mktemp -d); log=$(mktemp)
  cp "$src_html" "$stage/index.html"
  if ! ( cd "$stage" && STATICRYPT_PASSWORD="$passphrase" \
        npx --yes staticrypt@3.5.4 index.html --short --config false -d "$enc" ) >"$log" 2>&1; then
    warn "staticrypt failed:"; sed 's/^/    /' "$log" >&2
    rm -rf "$stage" "$enc"; rm -f "$log"; die "encryption step failed."
  fi
  if [ ! -f "$enc/index.html" ]; then
    rm -rf "$stage" "$enc"; rm -f "$log"; die "encryption produced no $enc/index.html"
  fi
  rm -rf "$stage"; rm -f "$log"   # plaintext copy + log removed; only ciphertext (enc) remains
  printf '%s' "$enc"
}

# Whether <passphrase> opens the StatiCrypt page <page_file> — the check every re-encrypting push makes against the
# page the site serves now (#1820). One answer on stdout: opens | does-not-open | not-encrypted | undetermined.
# Three properties of staticrypt@3.5.4's --decrypt, measured at Stage 5, shape it: without --salt it hashes the key
# with a fresh random salt, so the page's own salt is passed; it exits 0 on every outcome, so the verdict is read from
# the file it writes and the line it prints; and with no key in the environment it prompts, so stdin is closed. The
# key reaches it only through the prefix assignment, never argv (RV12). The decrypted page is plaintext: it is written
# into a private temp directory that is removed before this returns, and nothing in this function dies.
_key_opens_page() { # <page_file> <passphrase> -> opens | does-not-open | not-encrypted | undetermined
  local kp_page="$1" kp_key="$2" kp_salt="" kp_dir kp_out kp_rc=0 kp_v=undetermined
  [ -f "$kp_page" ] && [ -r "$kp_page" ] || { printf 'undetermined'; return 0; }
  grep -q '"staticryptEncryptedMsgUniqueVariableName"' "$kp_page" || { printf 'not-encrypted'; return 0; }
  kp_salt="$(sed -n 's/.*"staticryptSaltUniqueVariableName":[[:space:]]*"\([0-9a-f]\{32\}\)".*/\1/p' "$kp_page")"
  IFS= read -r kp_salt <<<"$kp_salt" || :
  [ "${#kp_salt}" -eq 32 ] || { printf 'undetermined'; return 0; }
  kp_dir="$(mktemp -d)" || { printf 'undetermined'; return 0; }
  cp "$kp_page" "$kp_dir/live.html" || { rm -rf "$kp_dir"; printf 'undetermined'; return 0; }
  kp_out="$( cd "$kp_dir" && STATICRYPT_PASSWORD="$kp_key" \
             npx --yes staticrypt@3.5.4 live.html --decrypt --config false --salt "$kp_salt" -d out </dev/null 2>&1 )" || kp_rc=$?
  if [ "$kp_rc" -eq 0 ] && [ -s "$kp_dir/out/live.html" ]; then kp_v=opens
  elif [ "$kp_rc" -eq 0 ] && [ ! -e "$kp_dir/out/live.html" ]; then
    case "$kp_out" in *'could not decrypt'*) kp_v=does-not-open ;; esac
  fi
  rm -rf "$kp_dir"
  printf '%s' "$kp_v"
}

# Visible text of an HTML file — markup and <script>/<style> blocks removed.
# Used so the guard derives leak-tokens from itinerary *content*, not shared markup.
# A block ends here at an exact closing tag only, and deliberately so: this projection feeds
# verify_ciphertext, which reads ciphertext, where the stretch after a spaced closing tag that
# strip_to_published_text reads does not exist, and #550's AC 5 holds its behaviour fixed.
strip_to_text() { # <html_file> -> visible text on stdout
  perl -0777 -pe 's/<(script|style)\b[^>]*>.*?<\/\1>//gis; s/<[^>]+>/ /g' "$1" 2>/dev/null \
    || sed -E 's/<[^>]*>/ /g' "$1"
}

# Everything a reader can retrieve from the PUBLISHED FILE that is not markup machinery:
# visible text, HTML comment BODIES, every attribute VALUE, and <script>/<style> BODIES.
# strip_to_text above is the VISIBLE projection and is deliberately left byte-for-byte as
# it was — verify_ciphertext consumes it, and AC 5 holds that function's behaviour fixed.
#
# Why a second projection exists at all (a third, strip_to_joined_text, is defined below
# and exists for a different reason — an inline tag that splits a WORD, which every
# space-substituting projection including this one hides): cmd_publish copies the WHOLE FILE, so the whole
# file is the evaluand, and strip_to_text is not it. strip_to_text deletes script/style
# bodies wholesale and turns every tag into a space, which discards comments and every
# attribute value. Measured on the shipped guard, a class value carried ONLY in an HTML
# comment, a meta description, an img alt, an inline script, an aria-label, a style
# comment or a data-* attribute published at rc=0 — 7 of the 8 surfaces tried. (The
# eighth, <title>, is visible text and was already caught; the review's 8/8 is 7/8.)
# Two of the seven, the img alt and the meta description, are read out by assistive
# technology and by every link preview, so they are not even "hidden".
#
# This is verify_ciphertext check (d)'s idiom — that check greps the RAW BYTES, all but the
# one encrypted message, precisely because the visible projection is not what gets
# published — carried across to a content predicate. (d) needs boilerplate subtraction because StatiCrypt's shell shares ordinary
# vocabulary with an itinerary; make_boilerplate builds a CONTENT-FREE artifact from the
# same build and (d) skips any token found in it. This repo has no site build to run a
# decoy through — the site is authored per trip — so the same subtraction is made
# STRUCTURALLY instead: tag names and attribute NAMES are the entire machinery vocabulary
# and the only part of the file guaranteed to carry no trip content, so they are dropped
# at extraction rather than differenced away afterwards. Same mitigation, same reason,
# obtained without a decoy that cannot be built here.
#
# MACHINERY IS FOUND BY ITS PLACE, NOT ITS SHAPE. An attribute name is the word before a `=`
# inside a tag, outside that tag's quoted values; a tag name is the word directly after a `<`
# that opens a tag. Found by shape alone — any word followed by `=`, or following a `<` with
# nothing but spaces or a `/` between them, anywhere — the two rules also took a word written
# that way in a comment body, a script body or an attribute value, so `<!-- Ruritanian= … -->`,
# `var Ruritanian = …`, `?Ruritanian=…`, `n<Ruritanian` and `Travel Desk <quillon …>` lost the
# value's key token and published at rc=0 where the same text without the `=` or the `<`
# aborted. So each tag is read whole: a quoted value stays as it stands, an unquoted value
# travels with its name so a `=` inside it is never taken for another name, and a comment body,
# a <script>/<style> body — which ends at its closing tag with or without whitespace before the
# `>`, as a browser ends it — and every attribute value pass as TEXT. None of them is markup, so
# each `<` in them becomes a space before the tag-name rule below runs, and that rule finds the
# `<` of a tag and nothing else. TWO KINDS OF `<` ARE KEPT IN THOSE SURFACES, because markup
# written inside them is still markup to the page that renders it: a `<` that opens a block tag
# (_GUARD_BLOCK_TAGS), and a `<` that opens an inline tag on _GUARD_INLINE_TAGS, HTML's
# phrasing content. A tag kept there is read as a tag is: where its attribute list runs on to a
# `>`, with no `<`, `;`, `(`, `)`, `{` or `}` outside its quoted values, each attribute NAME and
# its `=` go and every VALUE stays, as text, as inside any tag. Three units of that list hold a
# stop character and stop nothing: a character reference in one of HTML's reference shapes
# (`&name;`, `&#34;`, `&#x22;`), the `;` that closes it included; a template literal's unquoted
# `${…}` placeholder that closes on its own line with no brace and no `<` inside it, whatever else
# it holds; and a quoted value written directly after a `=`, which may run over lines. The list
# runs on past the end of its line only through lines this reader takes as a list of names and
# `name=value` pairs, with a closing `/`: a value there is quoted, or holds no whitespace, quote,
# `<`, `>`, `=`, backtick, `;`, `(`, `)`, `{` or `}` outside a character reference. Every tag
# head and every name run — each run of spaces or tabs on those lines among them — is read one
# way only, a name run from its start, so a long run costs time in proportion to its length
# rather than stalling the read. WHERE THAT READ
# CANNOT REACH THE TAG'S `>`, the text from the tag's name is read as its list instead, and its
# attribute names go the same way: up to the last `>` before the next tag — the next `<`, where a
# `/`, a `!` or a letter follows it — else up to the next `>` with no `<` before it. The reader
# above decides how far a list can run, never whether a list that ends at a `>` keeps its names.
# A placeholder whose braces nest or run over lines, a placeholder or any other word on a line
# after the tag's own, and the second line of an entity-quoted value therefore no longer let a
# kept tag's names into the stream wherever that text reaches the tag's own `>`, which it does
# when no `<` stands in the list and either no `>` stands inside it or the next `<` after the list
# opens a tag. A `<` still ends that text, so a word written after one is
# read as it is everywhere else in those surfaces. The block boundary below therefore splits a
# script string's `<p>…</p><p>…</p>` exactly as it always did, so every block sentinel this
# projection emits stands where it stood, which is what the conjunctive window's block scoping
# reads; and the tag-name rule drops a kept tag's name there as it does in markup, so a map
# pop-up's `<span class="flag">Ruritanian</span> passport, <em>valid</em> to 2033` keeps its
# words next to each other. Graded by group M, M1e–M1u.
# RESIDUAL, stated rather than discovered, in both directions. OPEN: a key token written directly
# after `<` in one of those surfaces, with nothing but spaces or a `/` between them, is dropped
# there as a tag's name when it is a block-tag or a listed inline-tag name, or begins with one and
# runs on through a hyphen, which takes the whole hyphenated word; a block-tag name becomes a block
# boundary as well (`<!-- needs a <table near the door -->`, or `Travel Desk <mark-ellis …>` for a
# member named Mark Ellis). OPEN, and the price of reading a kept tag's attribute list: a key token
# written directly before `=` after such a `<` is dropped as an attribute name, as the shipped
# guard dropped it, wherever it stands inside the text read as that tag's list — up to the `>` the
# read above reaches, through a quoted value or a placeholder where it takes the list, and
# otherwise up to the last `>` before the next tag, else the next `>` with no `<` before it.
# `n<b && Ruritanian=="…" > 0` in a script pays it, as do the same comparison closed by `)` with a
# `>` later on and a loop's `i < a.length` followed by `Ruritanian = "…"` and then an arrow
# function's `=>`; markup written later in the same script carries that text on to the last `>`
# before it, and the `-->` that closes a comment is such a `>` too. Outside that text the word is
# kept: after the `>` that ends it, as in `n<b && x > 0 && Ruritanian=="…"` with no tag after it;
# past a `<` the read does not step over; and where the comment, script or value ends with no `>`
# after the `<`. OPEN TOO: a tag on neither list — a custom element, an SVG or MathML child, or an
# element outside phrasing content — written inside one of those surfaces is read as text, its
# name and its attribute names with it, and so are the attribute names of a kept tag whose list
# the read above cannot take, wherever the text read in its place stops short of the tag's own
# `>`: when the list holds a `<` (a `${…}` placeholder or a quoted value carrying one, as in
# `<span ${i<k} class="…">`), or holds a `>` inside a quoted value or a placeholder ahead of the
# tag's own and the next `<` after the list opens no tag (#2070). A value those words break up there can
# go unmatched: the phrase rule loses a value whose every five-word run crosses one, and the
# conjunctive rule one whose key tokens they push past its window. CLOSED: those names reach this
# stream, so a third-party member named as one aborts the publish — a false abort, remedied by the
# encrypted publish or by editing the markup. OPEN TOO, the price of keeping every value (#2068):
# a word written before `=` inside what that list's reader takes as a quoted value — `title="k="`
# on spans around a value's words — stays in this stream as value text between the words around
# it, where the shipped rule dropped it and blocked the page, and can push a value's key tokens
# apart as those names do; so can a later name kept as value text where an apostrophe in an
# unquoted value opens what that reader takes as a quoted unit. What those words do to a value, in
# each OPEN TOO above, they do on this arm alone: strip_to_shape_text, the guard's fourth arm,
# drops every tag and attribute name by its shape, so such a value is matched there, as the guard
# before 0.60.0 matched it (ADR-050; M7).
# The same reading reaches the visible text through a stray `<`: it opens a tag that the reader
# above takes whole, its quote-aware attribute list running on to the next unquoted `>`, so an
# apostrophe after that `<` opens a quoted unit that can span real visible markup, and that unit is
# read as an attribute value, under every rule above for those surfaces. In the visible text itself
# the tag-name rule still drops a word written directly after a `<`, with nothing but spaces or a
# `/` between them — the spaced form included, which a browser shows as text — the visible and
# joined projections read the same span as a tag up to the next `>`, and the shape projection drops
# the word as a tag name, so the first six arms do not read such a word. The seventh, eighth and ninth,
# the readings over the page as a browser tokenizes it, read the spaced form as text, as a browser
# shows it: _browser_read_markup writes that `<` as text (M10a). Markup after a <script> or <style> closing tag written with a space before its
# `>` is markup like any other, so a word written directly after a `<` there is read as a tag name,
# as everywhere else in markup.
#
# NEWLINE-PRESERVING, and that is a precondition rather than a nicety. Every destructive
# substitution below can span a line — [^>] and \s both match a newline — so each one
# re-emits the newlines it consumes: `\$& =~ tr/\n//cdr` deletes every character that is
# NOT a newline and returns the rest, i.e. exactly the match's own newlines. A newline and
# a space are the same thing to _norm_words, so THE TOKEN STREAM IS UNCHANGED; only the
# line structure of the intermediate is preserved, which is what makes a reported line
# number the source's line number. Any transform added here later must do the same, or it
# will silently shift every locator downstream of it while the suite stays green.
#
# STDERR IS KEPT, BY THE ONE RULE THIS FILE APPLIES TO EVERY perl PROGRAM (#1184). A program
# discards its stderr only when a fallback limb follows it: the discard exists to silence
# perl before the fallback answers, and without a fallback there is nothing to answer. This
# program has none. A discard here would therefore silence the only account of WHY a
# failure happened: the caller refuses a projection that failed or yielded nothing, and
# names it, but only perl's own message says what went wrong. strip_to_text is the single
# program in this file with a fallback and the single one that discards; the reason it
# keeps that limb is stated above strip_to_text_blocks. THE
# ACCEPTED COST: a perl diagnostic that is not a failure — an overflowing numeric character
# reference, or a locale perl cannot set — now reaches the terminal on a successful run too.
# That is noise rather than a fault, and restoring the discard to hide it would hide the
# failure with it. Graded by S15h and S15i.
strip_to_published_text() { # <html_file> -> retrievable non-machinery content on stdout
  perl -0777 -pe "
    sub inert { my \$v = shift; \$v =~ s{<(?:(\s*+/?\s*+(?:$_GUARD_BLOCK_TAGS|$_GUARD_INLINE_TAGS)\b)((?:(?:&(?:[A-Za-z][A-Za-z0-9]*|#[0-9]+|#[xX][0-9A-Fa-f]+);|\\\$\{[^{}<\n]*\}|=[ \t\n]*(?:\"[^\"]*\"|'[^']*')|[^<>\"';(){}\n=]|=(?![ \t\n]*[\"'])|\"[^\"\n]*\"|'[^'\n]*')*(?:\n[ \t]*+(?:[-A-Za-z_:][-A-Za-z0-9_:.]*(?:[ \t]*=[ \t]*(?:\"[^\"]*\"|'[^']*'|(?:&(?:[A-Za-z][A-Za-z0-9]*|#[0-9]+|#[xX][0-9A-Fa-f]+);|[^\s\"'<>=\`;(){}])+))?(?:[ \t]++[-A-Za-z_:][-A-Za-z0-9_:.]*(?:[ \t]*=[ \t]*(?:\"[^\"]*\"|'[^']*'|(?:&(?:[A-Za-z][A-Za-z0-9]*|#[0-9]+|#[xX][0-9A-Fa-f]+);|[^\s\"'<>=\`;(){}])+))?)*)?[ \t]*+/?[ \t]*+)*|[^<]*(?=>[^<>]*<[/!A-Za-z])|[^<>]*+)(?=>)|))?}{ my (\$h, \$r) = (\$1, \$2); defined \$h ? '<' . \$h . attrs(\$r) : ' ' }gie; \$v }   # TEXT, not markup: each < becomes a space, unless a block tag or a listed inline tag follows it, read as a tag whose attribute NAMES go
    sub attrs { my \$v = shift; \$v =~ s{(\"[^\"]*\"|'[^']*')|(?<![-A-Za-z0-9_:.])([0-9.]*+)([-A-Za-z_:][-A-Za-z0-9_:.]*+\s*=\s*)([^\s\"'>]*)}{ defined \$1 ? inert(\$1) : \$2 . ' ' . (\$3 =~ tr/\n//cdr) . inert(\$4) }ge; \$v }   # one tag: each attribute NAME and its = go, every VALUE stays, as text
    s{<!DOCTYPE[^>]*>}{ ' ' . (\$& =~ tr/\n//cdr) }gie;      # the doctype is machinery
    s{(<!--.*?(?:-->|\z))|(<\s*(script|style)\b)((?:[^>\"']|\"[^\"]*\"|'[^']*')*)(>.*?(?=</\3\s*>|\z))|(<\s*+/?\s*+[A-Za-z][-A-Za-z0-9]*)((?:[^>\"']|\"[^\"]*\"|'[^']*')*)}{ my (\$c, \$s, \$sa, \$sb, \$t, \$ta) = (\$1, \$2, \$4, \$5, \$6, \$7); defined \$c ? '<!--' . inert(substr(\$c, 4)) : defined \$s ? \$s . attrs(\$sa) . inert(\$sb) : \$t . attrs(\$ta) }gise;   # names only inside a tag; a comment or script/style BODY passes whole, as text
    s/<!--/ /g; s/-->/ /g;                             # drop the delimiters, KEEP the body
    s{<\s*+/?\s*+($_GUARD_BLOCK_TAGS)\b}{ ' $_GUARD_BLOCK ' . (\$& =~ tr/\n//cdr) }gie;   # block boundary, before tag names go
    s{<\s*+/?\s*+([A-Za-z][-A-Za-z0-9]*)}{ ' ' . (\$& =~ tr/\n//cdr) }ge;   # the tag NAME (with its \"<\") is machinery
  " "$1"
}

# The VISIBLE projection, block-sentinelled. Byte-identical in outcome to strip_to_text
# except that a block-level tag leaves a sentinel where it left a space, and the matcher
# drops the sentinel from the token stream — so the visible arm sees exactly the tokens it
# always saw, plus the knowledge of where one block ended. strip_to_text itself is NOT
# touched: verify_ciphertext consumes it and AC 5 fixes that behaviour.
# Newline-preserving, for the reason stated on strip_to_published_text above. The
# <script>/<style> deletion is the worst offender — it removes a whole multi-line block.
#
# ONE LIMB, AND THE ASSESSMENT THAT DECIDED IT (#749, D-5(A) as extended by D-14). This
# function shipped with strip_to_text's `perl … 2>/dev/null || sed …` idiom copied onto
# it, and the question the card asked is the one #552 D10 already answered for
# strip_to_itinerary_text: A FALLBACK IS HONEST ONLY WHERE THE FALLBACK CAN COMPUTE THE
# SAME ANSWER. Measured here, it cannot. The perl program is three substitutions; the sed
# limb was one.
#
#   1  script/style BODIES deleted   needs a -0777 slurp, a back-reference to the opening
#                                    tag name and a lazy bound              sed cannot
#   2  the BLOCK SENTINEL emitted    needs the block-tag class and an emission
#                                                                           sed cannot
#   3  tag -> space                                                         sed can
#
# SUBSTITUTION 2 IS THE ENTIRE REASON THIS FUNCTION EXISTS APART FROM strip_to_text, so
# losing it is not a degradation — it is a different projection wearing this one's name.
# With no sentinel every token lands in block 0, _guard_match's conjunctive rule finds its
# same-block conjunct vacuously true for every pair, and the rule degrades to a bare word
# window: verbatim the N-squared day-pairing false abort that ADR-008's first amendment
# exists to fix, and which measured as a permanent abort from two days onward. Substitution
# 1's absence compounds it — script and style bodies survive into the token stream on the
# arm that carries the verdict, and inflate the very word count the 20-word
# degraded-extraction floor is there to catch. Both directions are fail-CLOSED, a false
# ABORT, which is exactly why nothing ever caught this: a false abort looks like the guard
# working.
#
# WHY IT WAS REACHABLE AT ALL, since preflight now asserts perl. `||` reads a non-zero
# STATUS, not an absence — a perl too old for a construct, a memory limit on the -0777
# slurp of a large render, a locale abort. And verify_publishable_content, this function's
# sole caller, is the natural predicate for any later non-interactive publish path; today
# it is safe only because both its production callers preflight. Removing the limb makes it
# safe BY CONSTRUCTION rather than by caller discipline.
#
# The limb is REMOVED rather than taught, for the reason the note above
# strip_to_itinerary_text gives at length: POSIX sed expresses neither substitution, and an
# approximation would put a FAIL-OPEN direction back on the table. `2>/dev/null` goes with
# it, for that note's reason too — it existed to silence perl before falling back, and with
# nothing to fall back to it would silence the one message that explains the failure,
# leaving the caller's own wording ("yielded only 0 words of visible text") naming the
# symptom and never the cause. perl is asserted in require_perl instead of assumed here.
#
# strip_to_text keeps ITS identical limb, deliberately and not by oversight: S11f and S14f
# both use it as their SENSITIVITY arm, so removing it would zero the control that makes
# their zeroes measurements, and #550 AC 5 byte-freezes it besides. A future change
# extending there must re-point both arms in the same commit. Graded by group S14.
#
# Its <script>/<style> deletion ends at an exact closing tag only, where a browser also ends a
# body at one written with a space, because ending it there too would delete a body whose only
# closing tag is spaced and so let through a class of pages the guard before 0.60.0 blocked by
# reading that body as visible text (M1x, M1y). The reading that ends the body where the browser
# does is the guard's fifth arm, strip_to_text_blocks_at_browser_end — this projection, unchanged,
# over the copy _browser_end_tags writes; the guard ORs the two, so neither catch is lost (M9a).
strip_to_text_blocks() { # <html_file> -> visible text with block sentinels on stdout
  perl -0777 -pe "
    s{<(script|style)\b[^>]*>.*?</\1>}{ \$& =~ tr/\n//cdr }gise;
    s{<\s*+/?\s*+($_GUARD_BLOCK_TAGS)\b[^>]*>}{ ' $_GUARD_BLOCK ' . (\$& =~ tr/\n//cdr) }gie;
    s{<[^>]+>}{ ' ' . (\$& =~ tr/\n//cdr) }ge;
  " "$1"
}

# The THIRD projection, and it exists because a tag can split a WORD. `Rurit<b>anian</b>`
# is the value with three characters of markup inserted mid-token; both projections above
# substitute a SPACE for that tag, so _norm_words yields `rurit` and `anian` and the value
# is never matched. Measured on the shipped guard: that render, and the numeric-entity form
# `&#82;uritanian`, both published at rc=0 against a verbatim control that aborted.
#
# WHY A SEPARATE ARM AND NOT A ONE-LINE CHANGE TO THE VISIBLE PROJECTION. The rejoin
# cannot be made conditional on anything the markup offers: `Rurit<b>anian</b>` and
# `Dublin</a><a href="y">Galway` are the same shape — an inline tag with word characters
# on both sides. Making the primary visible projection join them would fuse two legitimate
# adjacent links into one false token ON THE ARM THAT CARRIES THE VERDICT, in the same
# change that removes a false abort. As a separate arm OR-ed into the verdict it can only
# ADD match opportunities to a stream nothing else reads, and the two existing arms stay
# byte-unchanged. This is the shipped composition — verify_publishable_content already ORs
# two arms — extended by one, not a new mechanism.
#
# THE THIRD AND FOURTH SUBSTITUTIONS ARE SEPARATE, and that is the line-map rule above
# applied at its sharpest point. `<[^>\n]+>` removes a single-line inline tag with NO
# space and, by its own character class, can consume no newline — so the join is safe.
# A tag that SPANS lines cannot be joined without destroying the line map, so it falls to
# the fourth substitution and keeps the space-substituting, newline-re-emitting behaviour.
# Its stderr is kept, by the rule stated above strip_to_published_text: no fallback, no discard.
# Its <script>/<style> deletion ends at an exact closing tag only, as strip_to_text_blocks's does,
# because ending it at a spaced one too would let through pages the guard before 0.60.0 blocked.
# Its browser-ended twin is the guard's sixth arm, strip_to_joined_text_at_browser_end (M9a), and its
# browser-read twins the eighth and the ninth, strip_to_joined_text_at_browser_read and
# strip_to_joined_text_at_browser_render (M10a).
strip_to_joined_text() { # <html_file> -> visible text with INLINE tags removed, NO space
  perl -0777 -pe "
    s{<(script|style)\b[^>]*>.*?</\1>}{ \$& =~ tr/\n//cdr }gise;
    s{<\s*+/?\s*+($_GUARD_BLOCK_TAGS)\b[^>]*>}{ ' $_GUARD_BLOCK ' . (\$& =~ tr/\n//cdr) }gie;
    s{<[^>\n]+>}{}g;
    s{<[^>]+>}{ ' ' . (\$& =~ tr/\n//cdr) }ge;
  " "$1"
}

# A <script> OR <style> BODY ENDED WHERE A BROWSER ENDS IT (#2117, the record on ending a body where the
# browser does). A browser ends such a body at the first `</` followed by the element's name, in any
# letter case, and then whitespace (tab, line feed, form feed, carriage return or space), a `/` or a
# `>`; the end tag then runs to its `>`. The visible and joined projections end a body at the exact
# tag alone, `</script>` or `</style>`, so they delete the stretch between an end tag of another form
# and a later exact one, and read as visible text a body whose only end tag is of another form. This
# pre-pass writes each body's first browser end tag in the exact form, so either projection, run over
# its output, ends the body where the browser does. It changes nothing else: on a page whose every
# end tag is already exact its output is byte-identical to its input. Newline-preserving, for the
# reason stated above strip_to_published_text: the newlines an end tag spans are re-emitted after it.
_browser_end_tags() { # <html_file> -> the file, each <script>/<style> body's first browser end tag written exactly, on stdout
  perl -0777 -pe 's{(<(script|style)\b[^>]*>.*?)(</\2(?=[\t\n\f\r />])[^>]*>)}{ $1 . "</" . $2 . ">" . ($3 =~ tr/\n//cdr) }gise' "$1"
}

# The FIFTH and SIXTH projections: the visible and the joined projection, each over a copy whose
# <script>/<style> bodies end where a browser ends them. Each is its twin, unchanged, read over
# _browser_end_tags's output, so the guard ORs two readings of where a body ends and keeps every
# catch each makes: the twin's reading of a body whose only end tag is of another form (M1x, M1y),
# and this reading of the stretch after such an end tag, which the twin deletes. On a page whose end
# tags are all exact each stream is byte-identical to its twin's. `pipefail` is set inside, so a
# pre-pass that fails is this projection's failure, which the guard refuses.
strip_to_text_blocks_at_browser_end() { # <html_file> -> strip_to_text_blocks over the browser-ended copy, on stdout
  ( set -o pipefail; _browser_end_tags "$1" | strip_to_text_blocks /dev/stdin )
}
strip_to_joined_text_at_browser_end() { # <html_file> -> strip_to_joined_text over the browser-ended copy, on stdout
  ( set -o pipefail; _browser_end_tags "$1" | strip_to_joined_text /dev/stdin )
}

# THE PAGE AS A BROWSER TOKENIZES IT, FOR THE THREE RULES THE ITINERARY DIGEST READS (#2285). Writes the file
# back with three changes and nothing else: (1) a <script>/<style> opener that is not a real start tag in the
# page's text — a name that runs on (<script-card>), or one inside a comment, an attribute value, a doctype or
# bogus comment, a text box or another raw-text element — is made inert (<x-script), so no reader opens a
# body there; a real one whose end tag never comes is made inert too, since no reader can close it; (2) a <
# before anything but an ASCII letter, /, ! or ? is written &lt;, text, as a browser shows it; (3) after the
# start tag of an element a browser paints attribute text for — <input> value (save the types whose value is
# not painted as text), placeholder and an image input's alt, <textarea> placeholder, <option>/<optgroup>
# label, <img> alt — that text is written out, its line breaks as spaces and its < as &lt;. Bodies a browser
# paints as written (<textarea>, <title>, <xmp>, and everything after <plaintext>) have every < written &lt;;
# bodies it does not paint while script runs (<noscript>, <iframe>, <noembed>, <noframes>) keep their bytes, and
# an opener inside one is made inert unless it is a real start tag whose own end tag follows it there, so a style
# block a <noscript> wraps is still removed whole. A tag's end is found as a browser finds it, past quoted values;
# a tag the file ends inside, or whose quoted value never closes, takes the rest of the file, made inert, as a
# browser reads it. On a page carrying none of the three, the output is byte-identical to the input, so the
# digest is unchanged by construction (S34d). Linear: every search either consumes its input or ends the scan
# (S34e). A comment ends where a browser ends it: at <!--> or <!--->, else at the first --> or --!> after its
# opener, else at the end of the file. A second argument, guard, gives the guard's copy, which differs from the
# digest's copy in three ways: raw \001 bytes are dropped; a > inside a quoted attribute value of a tag the pre-pass bounded, a script or style start tag aside, is written &gt;;
# and each < and > inside a comment is written &lt; and &gt;, a comment the file ends inside ended by a > after
# the file's last byte. So a reading of it ends each such tag and each comment where a browser ends them (M10i). A
# second argument of render gives the guard's copy with these elements written out: a <template> with no
# shadowrootmode attribute, a <noscript>, an element whose hidden attribute is not until-found, a <noembed>, a
# <noframes>, an <rp>, and an <audio> with no controls attribute, whose own end tag follows its start tag with no
# other < between them, and a <title> once the body has begun — after a start
# tag HTML does not place in a head, <body> among them, or after text other than white space outside a tag, a
# comment and the body of an element this function reads whole, such as a <style> (a byte-order mark opening the
# file is not such text). Each, from its
# start tag to the end of its own end tag, nested elements of its name counted, a void or raw-text one whole in one
# step and one never ended running to the end of the file, is written as one empty inline tag carrying its line
# breaks (M10p). Its readers are strip_to_itinerary_text, the
# guard's seventh and eighth readings with guard, and its ninth with render (M10g).
_browser_read_markup() { # <html_file> [guard|render] -> the file with the three browser rules written in, on stdout
  perl -0777 -ne '
    BEGIN { my $m = shift @ARGV; $G = ($m eq "guard" or $m eq "render"); $R = $m eq "render" }
    my $s = $_; $s =~ tr/\001//d if $G; my $n = length $s; my $o = ""; my $i = 0; my %noend; my $nocom = 0; my @qs;
    my ($dn, $dd, $hs, $ho, $pend, $bb) = ("", 0, 0, 0, 0, 0);
    sub inert { my $v = shift; $v =~ s/<(?=(?:script|style)\b)/<x-/gi; return $v }
    sub inert_open { my $v = shift; my %last; my $g;
      while ($v =~ /<\/(script|style)(?=[\t\n\f\r \/>])/gi) { $last{lc $1} = $-[0] }
      $v =~ s{<(?=(script|style)\b)}{ my $m = lc $1; my $t = substr($v, $-[0] + 1 + length $m, 1);
        $g = index($v, ">", $-[0]) unless defined $g and ($g < 0 or $g > $-[0]);
        ($t =~ /\A[\t\n\f\r \/>]\z/ and defined $last{$m} and $g >= 0 and $g < $last{$m}) ? "<" : "<x-" }gie;
      return $v }
    sub endtag { my ($nm, $from) = @_;
      return ($n, $n) if $noend{$nm};
      pos($s) = $from;
      return ($-[1], $+[1]) if $s =~ /\G.*?(<\/\Q$nm\E(?=[\t\n\f\r \/>])[^>]*>)/gcsi;
      $noend{$nm} = 1; return ($n, $n) }
    sub attrs { my $p = shift; my @a;
      while (1) {
        pos($s) = $p; $s =~ /\G[\t\n\f\r \/]*/gc; $p = pos($s);
        return (-1, \@a) if $p >= $n;
        return ($p + 1, \@a) if substr($s, $p, 1) eq ">";
        $s =~ /\G([^\t\n\f\r \/>][^\t\n\f\r \/>=]*)/gc; my $k = lc $1; $p = pos($s);
        $s =~ /\G[\t\n\f\r ]*/gc;
        if (pos($s) < $n and substr($s, pos($s), 1) eq "=") {
          pos($s) = pos($s) + 1; $s =~ /\G[\t\n\f\r ]*/gc; my $q = pos($s); my $c = substr($s, $q, 1);
          if ($c eq "\x22" or $c eq "\x27") {
            my $e = index($s, $c, $q + 1);
            return (-1, \@a) if $e < 0;
            push @a, [$k, substr($s, $q + 1, $e - $q - 1)]; push @qs, [$q + 1, $e]; $p = $e + 1;
          } else { pos($s) = $q; $s =~ /\G([^\t\n\f\r >]*)/gc; push @a, [$k, $1]; $p = pos($s) }
        } else { push @a, [$k, ""] }
      } }
    sub tagtext { my ($j, $e) = @_; my $t = substr($s, $j, $e - $j);
      return $t unless $G;
      for my $q (reverse @qs) { my $v = substr($t, $q->[0] - $j, $q->[1] - $q->[0]); $v =~ s/>/&gt;/g;
        substr($t, $q->[0] - $j, $q->[1] - $q->[0]) = $v }
      return $t }
    sub comtext { my ($j, $e, $k) = @_; my $w = inert(substr($s, $j + 4, $e - $j - 4 - $k));
      $w =~ s/</&lt;/g; $w =~ s/>/&gt;/g;
      return "<!--" . $w . ($k ? substr($s, $e - $k, $k) : ">") }
    my %WHOLE = map { $_ => 1 } qw(script style textarea title xmp plaintext noscript iframe noembed noframes
                                   area base br col embed hr img input link meta source track wbr);
    my %DROP = map { $_ => 1 } qw(noembed noframes);
    my %HEAD = map { $_ => 1 } qw(html head base basefont bgsound link meta title noscript noframes style script template);
    sub fin { my $x = shift; my $nl = substr($s, $hs, $x - $hs) =~ tr/\n//;
      substr($o, $ho) = "<x-hidden" . ("\n" x $nl) . ">"; $dd = 0; $pend = 0 }
    my %SHOWN = (input => {value => 1, placeholder => 1, alt => 1}, textarea => {placeholder => 1},
                 option => {label => 1}, optgroup => {label => 1}, img => {alt => 1});
    my %NOTEXT = map { $_ => 1 } qw(hidden checkbox radio password file image range color);
    sub shown { my ($tn, $at) = @_; my (%seen, %first, @v);
      return "" unless $SHOWN{$tn};
      for my $a (@$at) { $first{$a->[0]} = $a->[1] unless exists $first{$a->[0]} }
      my $ty = lc(defined $first{type} ? $first{type} : "");
      for my $a (@$at) { my ($k, $v) = @$a;
        next if $seen{$k}++; next unless $SHOWN{$tn}{$k};
        next if $tn eq "input" and $k eq "value" and $NOTEXT{$ty};
        next if $tn eq "input" and $k eq "alt" and $ty ne "image";
        $v =~ tr/\n\r/  /; $v =~ s/</&lt;/g; push @v, $v }
      return @v ? " " . join(" ", @v) . " " : "" }
    while ($i < $n) {
      fin($i) if $pend;
      my $j = index($s, "<", $i);
      if ($j < 0) { $o .= substr($s, $i); last }
      $bb = 1 if $R and not $bb and ($i ? substr($s, $i, $j - $i) : substr($s, 0, $j) =~ s/\A\xEF\xBB\xBF//r) =~ /[^\t\n\f\r ]/;
      $o .= substr($s, $i, $j - $i); $i = $j;
      my $c1 = substr($s, $j + 1, 1);
      if (substr($s, $j, 4) eq "<!--") {
        pos($s) = $j + 4; my ($e, $k);
        if ($s =~ /\G-?>/gc) { $e = pos($s); $k = $e - $j - 4 }
        elsif (not $nocom and $s =~ /\G.*?(--!?>)/gcs) { $e = pos($s); $k = length $1 }
        else { $nocom = 1; $e = $n; $k = 0 }
        $o .= $G ? comtext($j, $e, $k) : inert(substr($s, $j, $e - $j)); $i = $e; next }
      if ($c1 eq "!" or $c1 eq "?" or ($c1 eq "/" and substr($s, $j + 2, 1) !~ /^[A-Za-z]$/)) {
        my $e = index($s, ">", $j + 1); $e = $e < 0 ? $n : $e + 1;
        $o .= inert(substr($s, $j, $e - $j)); $i = $e; next }
      if ($c1 =~ /^[A-Za-z]$/ or $c1 eq "/") {
        my $end = $c1 eq "/";
        pos($s) = $j + ($end ? 2 : 1); $s =~ /\G([^\t\n\f\r \/>]*)/gc; my $tn = lc $1;
        @qs = (); my ($e, $at) = attrs(pos($s));
        if ($e < 0) { $o .= inert(substr($s, $j)); last }
        my $tag = tagtext($j, $e);
        if ($R) {
          my ($ha) = grep { $_->[0] eq "hidden" } @$at;
          if ($dd) { if ($tn eq $dn) { if ($end) { $pend = 1 unless --$dd } elsif (not $WHOLE{$tn}) { $dd++ } } }
          elsif (not $end and (($tn eq "template" and not grep { $_->[0] eq "shadowrootmode" } @$at)
                 or $tn eq "noscript" or ($ha and lc($ha->[1]) ne "until-found") or $DROP{$tn}
                 or ($tn eq "rp" and lc(substr($s, index($s, "<", $e) < 0 ? $n : index($s, "<", $e), 5)) =~ m{\A</rp[\t\n\f\r />]\z})
                 or ($tn eq "audio" and not grep({ $_->[0] eq "controls" } @$at)
                     and lc(substr($s, index($s, "<", $e) < 0 ? $n : index($s, "<", $e), 8)) =~ m{\A</audio[\t\n\f\r />]\z})
                 or ($tn eq "title" and $bb))) {
            ($dn, $dd, $hs, $ho, $pend) = ($tn, 1, $j, length $o, $WHOLE{$tn} ? 1 : 0) }
          $bb = 1 unless $end or $HEAD{$tn} }
        if (not $end and ($tn eq "script" or $tn eq "style")) {
          my ($bs, $be) = endtag($tn, $e);
          if ($bs >= $n) { $o .= inert($tag); $i = $e; next }
          $o .= substr($s, $j, $be - $j); $i = $be; next }
        if (not $end and ($tn eq "textarea" or $tn eq "title" or $tn eq "xmp" or $tn eq "plaintext")) {
          my ($bs, $be) = $tn eq "plaintext" ? ($n, $n) : endtag($tn, $e);
          my $body = substr($s, $e, $bs - $e); $body =~ s/</&lt;/g;
          $o .= inert($tag) . shown($tn, $at) . $body . substr($s, $bs, $be - $bs); $i = $be; next }
        if (not $end and ($tn eq "noscript" or $tn eq "iframe" or $tn eq "noembed" or $tn eq "noframes")) {
          my ($bs, $be) = endtag($tn, $e);
          $o .= inert($tag) . inert_open(substr($s, $e, $bs - $e)) . substr($s, $bs, $be - $bs); $i = $be; next }
        $o .= inert($tag) . ($end ? "" : shown($tn, $at)); $i = $e; next }
      $bb = 1 if $R; $o .= "&lt;"; $i = $j + 1 }
    fin($n) if $R and ($pend or $dd);
    print $o;
  ' "${2:-digest}" "$1"
}

# THE EIGHTH READING'S JOIN ACROSS A LINE (#2285). Removes each inline tag that spans lines, with no space, and
# keeps its line breaks as \001 bytes, which _guard_fold_invisible writes after the word the tag sat in: so the
# word is read whole, the line count is kept, and a hit reports the tag's first line, where the word now is. A
# script or style element is matched first and passed through whole, so no line inside a body is touched, and a
# block tag or a script or style opener is left for strip_to_joined_text, which writes it as a sentinel or a
# space. Every <…> is matched once, in one alternation, and decided in the callback, so the step is linear.
_guard_join_spanning_tags() { # stdin -> each line-spanning inline tag removed, its line breaks kept as \001 until its word ends
  perl -0777 -pe "
    tr/\001//d;
    s{(<(script|style)\b[^>]*>.*?</\2>)|<([^>]*)>}{ my (\$m, \$e, \$t) = (\$&, \$1, \$3); defined \$e ? \$e : (\$t =~ tr/\n// and \$t !~ m{\A\s*+/?\s*+(?:$_GUARD_BLOCK_TAGS|script|style)\b}i) ? \"\001\" x (\$t =~ tr/\n//) : \$m }gise;
  "
}

# THE ADDED READINGS' LAST STEP (#2285). Writes each kept line break after its word, so the line count is
# what it was. Drops each character of the three classes _GUARD_CF_OCTAL, _GUARD_DI_OCTAL and _GUARD_CC_OCTAL
# define, raw, or written as a numeric reference, or as one of the named references whose expansion is in them: the
# names below are every such name in HTML's table (2,231 entries), and each is dropped only where its code point is
# in a class. Reads a
# numeric reference as HTML's tokenizer reads it — decimal, or hexadecimal after x or X, with or without its
# semicolon and with any leading zeros; zero, a surrogate or a value past U+10FFFF read as U+FFFD, and 0x80–0x9F
# through the Windows-1252 table HTML names — and writes one it does not drop as &#<code point>;, the form
# _decode_entities reads. Runs before _guard_arm's decode, line by line, and every substitution consumes what it
# reads, so it is linear.
_guard_fold_invisible() { # stdin -> kept line breaks written after their word; a dropped character, raw or as a reference, removed; a numeric reference read as a browser reads it
  CF="$_GUARD_CF_OCTAL" DI="$_GUARD_DI_OCTAL" CC="$_GUARD_CC_OCTAL" perl -pe '
    BEGIN { $D = qr/(?:$ENV{CF}|$ENV{DI}|$ENV{CC})/;
      %N = (shy => 0xAD, ZeroWidthSpace => 0x200B, NegativeVeryThinSpace => 0x200B, NegativeThinSpace => 0x200B,
            NegativeMediumSpace => 0x200B, NegativeThickSpace => 0x200B, zwnj => 0x200C, zwj => 0x200D, lrm => 0x200E,
            rlm => 0x200F, NoBreak => 0x2060, ApplyFunction => 0x2061, af => 0x2061, InvisibleTimes => 0x2062,
            it => 0x2062, InvisibleComma => 0x2063, ic => 0x2063);
      %W = (0x80 => 0x20AC, 0x82 => 0x201A, 0x83 => 0x0192, 0x84 => 0x201E, 0x85 => 0x2026, 0x86 => 0x2020,
            0x87 => 0x2021, 0x88 => 0x02C6, 0x89 => 0x2030, 0x8A => 0x0160, 0x8B => 0x2039, 0x8C => 0x0152,
            0x8E => 0x017D, 0x91 => 0x2018, 0x92 => 0x2019, 0x93 => 0x201C, 0x94 => 0x201D, 0x95 => 0x2022,
            0x96 => 0x2013, 0x97 => 0x2014, 0x98 => 0x02DC, 0x99 => 0x2122, 0x9A => 0x0161, 0x9B => 0x203A,
            0x9C => 0x0153, 0x9E => 0x017E, 0x9F => 0x0178) }
    sub dropped { my $c = shift; return 0 if $c > 0x10FFFF; my $u = chr($c); utf8::encode($u); return $u =~ /\A$D\z/ }
    sub code { my ($h, $d) = @_; my $v = defined $h ? $h : $d; $v =~ s/\A0+//;
      return 0xFFFD if length($v) > (defined $h ? 6 : 7);
      my $c = $v eq "" ? 0 : defined $h ? hex($v) : $v + 0;
      return 0xFFFD if $c == 0 or $c > 0x10FFFF or ($c >= 0xD800 and $c <= 0xDFFF);
      return exists $W{$c} ? $W{$c} : $c }
    s/$D//g;
    s{&#(?:[xX]([0-9A-Fa-f]++)|([0-9]++));?}{ my $c = code($1, $2); dropped($c) ? "" : "&#$c;" }ge;
    s{&(shy(?!;)|[A-Za-z]++;)}{ my ($m, $k) = ($&, $1); $k =~ s/;\z//; (exists $N{$k} and dropped($N{$k})) ? "" : $m }ge;
    if (index($_, "\001") >= 0) { s{(\S+)}{ my $w = $1; my $k = ($w =~ tr/\001//); if ($k) { $w =~ tr/\001//d; $w .= "\n" x $k } $w }ge }
  '
}

# The SEVENTH and EIGHTH projections: the visible and the joined projection, each over the guard's copy of the
# page as a browser tokenizes it — _browser_read_markup's guard copy, each script and style body then ended at
# the first end tag of its name followed by white space, / or > (_browser_end_tags). The eighth joins a word across an inline tag that spans lines; both then drop the
# characters of the three classes _guard_fold_invisible reads and read a numeric reference as a browser reads it
# (_guard_fold_invisible). Read and credited after the six earlier readings, so where an earlier arm hits, the
# page keeps that arm's name (M10b); a page on which either fails or finds no words is refused before any arm is
# matched (M10e). Line-count preserving (M10f). `pipefail` is set inside, so a step that fails is this
# projection's failure, which the guard refuses (M10e).
strip_to_text_blocks_at_browser_read() { # <html_file> -> strip_to_text_blocks over the page as a browser tokenizes it
  ( set -o pipefail; _browser_read_markup "$1" guard | _browser_end_tags /dev/stdin | strip_to_text_blocks /dev/stdin | _guard_fold_invisible )
}
strip_to_joined_text_at_browser_read() { # <html_file> -> strip_to_joined_text over the same copy, words joined across a line
  ( set -o pipefail; _browser_read_markup "$1" guard | _browser_end_tags /dev/stdin | _guard_join_spanning_tags | strip_to_joined_text /dev/stdin | _guard_fold_invisible )
}

# The NINTH projection: the joined projection over the pre-pass's render copy — the guard copy with each element
# its render mode names written as one empty inline tag carrying its line breaks — read with the eighth's steps, so
# the text on either side of that tag is read joined, as the eighth reads it across an inline tag. Read and credited
# after the eighth, so where an earlier arm hits, the page keeps that arm's name (M10b), and the seventh and eighth
# read what they read without it (M10p); a page on which it fails or finds no words is refused before any arm is
# matched (M10e). Line-count preserving (M10f); `pipefail` is set inside (M10e).
strip_to_joined_text_at_browser_render() { # <html_file> -> strip_to_joined_text over the render copy, the elements it names written out
  ( set -o pipefail; _browser_read_markup "$1" render | _browser_end_tags /dev/stdin | _guard_join_spanning_tags | strip_to_joined_text /dev/stdin | _guard_fold_invisible )
}

# The FOURTH projection: the published projection as the guard before 0.60.0 wrote it, kept as
# an arm of its own beside the reading that replaced it (ADR-050). It finds machinery by SHAPE —
# a tag name is any word directly after a `<`, an attribute name any word before a `=`, wherever
# either stands — and keeps every other byte. The published projection above finds machinery by
# its PLACE instead, which is what keeps a key token written directly before `=` in a comment, a
# script or an attribute value; but the bytes a page around a value needs dropped and the bytes
# that keep that key token are the same shape, a word, a `=` and a space inside a quoted value
# (`title="k= m="` against `title="Ruritanian= passport, valid to 2033"`), so no one reading can
# hold both. The guard ORs its arms, so this one can only add a catch: it restores every catch the
# earlier reading made, among them a value split by a tag on neither list inside a script string,
# and it can bring back only that reading's own false aborts. It is read and credited after the
# joined arm and before the two browser-ended readings (#2117), so where an earlier arm hits, the page keeps
# that arm's name. It is the earlier program with #2072's
# anchors, a possessive tag head and a `=` rule anchored at the start of a name run, which change
# none of its output and make it linear on a long run of either. Newline-preserving, for the
# reason stated above strip_to_published_text, and verify_publishable_content is its one reader.
# Its stderr is kept, by the rule stated there: no fallback, no discard. FROZEN, BUT NOT ITS
# INPUTS: the program interpolates _GUARD_BLOCK_TAGS and _GUARD_BLOCK from this shell at run time,
# so a change to either changes this arm, and the pre-0.60.0 parity oracle in
# scripts/test-publish-guard.sh with it. Graded by group M, M7a–M7h.
strip_to_shape_text() { # <html_file> -> retrievable content, every tag and attribute NAME found by shape, on stdout
  perl -0777 -pe "
    s{<!DOCTYPE[^>]*>}{ ' ' . (\$& =~ tr/\n//cdr) }gie;
    s/<!--/ /g; s/-->/ /g;
    s{<\s*+/?\s*+($_GUARD_BLOCK_TAGS)\b}{ ' $_GUARD_BLOCK ' . (\$& =~ tr/\n//cdr) }gie;
    s{<\s*+/?\s*+([A-Za-z][-A-Za-z0-9]*)}{ ' ' . (\$& =~ tr/\n//cdr) }ge;
    s{(?<![-A-Za-z0-9_:.])([0-9.]*+)([-A-Za-z_:][-A-Za-z0-9_:.]*+\s*=\s*)}{ \$1 . ' ' . (\$2 =~ tr/\n//cdr) }ge;
  " "$1"
}

# Character-reference decoding, applied to every arm AFTER its strip. `&#82;uritanian`
# reaches the published page as the value and normalizes to the two tokens `82` and
# `uritanian` undecoded — so the value is not matched and the render publishes. Three
# properties are load-bearing and none is cosmetic:
#
#   1. IT RUNS AFTER THE STRIP, NEVER BEFORE. Decoding `&lt;` ahead of tag removal would
#      manufacture tags out of CONTENT and hand the stripper an attacker-chosen parse.
#      Every call site is `strip_* | _decode_entities | _line_sentinels | _norm_words`,
#      which also keeps the line sentinel injected LAST — after every transform that
#      could eat a line, which is the ordering rule _line_sentinels states for itself.
#
#   2. IT DECODES ONLY TO PRINTABLE ASCII [33..126]; EVERYTHING ELSE BECOMES ONE SPACE.
#      This is the line-count-preservation rule at its sharpest point: `&#10;` and
#      `&#13;` decode to newlines, and a decoder that emitted them would silently shift
#      every reported line downstream of the first encoded value while the token stream
#      stayed valid and the suite stayed green. Range-restricting is what makes that
#      impossible by construction rather than by care. Mapping a non-ASCII reference to a
#      space is symmetric with _norm_words, whose [a-z0-9] reduction already splits on
#      the decoded character.
#
#   3. NO FALLBACK LIMB, AND NO DISCARD. strip_to_published_text carries no sed fallback
#      either, and adding one here would be a SECOND projection semantics, which is the
#      defect S11 exists to pin. With nothing to fall back to, stderr is kept, by the rule
#      stated above strip_to_published_text. On a perl-less host the visible stream empties,
#      the 20-word floor fires, and the verdict is rc=2 UNDETERMINED — fail-closed and
#      audible, which is measured rather than assumed — and now audible about the CAUSE as
#      well as the symptom, because perl's own message reaches the terminal ahead of the
#      floor's "only 0 words of visible text".
_decode_entities() { # stdin -> stdin, character references resolved to printable ASCII
  perl -pe '
    s/&#x([0-9A-Fa-f]+);/ my $c = hex($1); ($c > 32 && $c < 127) ? chr($c) : " " /ge;
    s/&#([0-9]+);/ my $c = $1;            ($c > 32 && $c < 127) ? chr($c) : " " /ge;
    s/&(amp|lt|gt|quot|apos|nbsp);/ /g;
  '
}

# StatiCrypt boilerplate reference — encrypt a token-LESS decoy so the guard can tell
# StatiCrypt's fixed shell vocabulary (already, center, click, password…) apart from a
# genuine itinerary leak. The readable boilerplate is passphrase-independent; only the tiny
# decoy ciphertext blob varies, so coincidental token matches are negligible. Echoes a temp
# dir whose index.html is the decoy output; the caller removes it.
make_boilerplate() { # -> echoes temp dir (boilerplate = <dir>/index.html)
  local d enc
  d="$(mktemp -d)"
  printf '<!DOCTYPE html><html><head><title>x</title></head><body>trip</body></html>' > "$d/src.html"
  enc="$(encrypt_to_tmp "$d/src.html" "staticrypt-boilerplate-decoy-passphrase")"
  rm -rf "$d"
  printf '%s' "$enc"
}

# ─────────────────────────────────────────────────────────────────────────────
# PLAINTEXT CONTENT GUARD (#123) — the second pre-push predicate.
#
# verify_ciphertext (below) answers "is this encrypted?". It cannot answer "is this
# safe to publish?": every one of its checks inverts on plaintext input, so wiring it
# into the plaintext limb would abort every plaintext publish rather than guard it.
# The plaintext limb therefore gets its own predicate here. verify_ciphertext is
# unchanged and still guards the encrypted limb of publish and all of update.
#
# The class of non-publishable content has ONE home: nonpublishable_values(). The
# predicate is a pure consumer of the records that function emits and holds no
# knowledge of what the class IS — so re-keying the class to a declared publishability
# attribute later (#278) is a change to one function body, not a rewrite.
#
# COVERAGE BOUNDARY, stated rather than implied. A value that reaches the render
# DE-ATTRIBUTED — the traveler name stripped — is caught, by construction: the name
# was never the join key, so removing it changes nothing. A value the hub REWORDED on
# its way into the render is NOT caught; detecting a paraphrase is a judgement no
# string match can make.
#
# THE REWORDING LIMIT IS MEASURED, AND IT IS NOT ONE NUMBER — it differs by RULE, and
# the earlier phrasing ("a REWORDED value is not caught") understated it on both rules
# by leaving a reader to assume a rewrite was needed.
#   • `phrase` (the entry limb, and any value of GUARD_NGRAM tokens or more): ONE
#     substituted word defeats any value of NINE TOKENS OR FEWER. Derivable rather
#     than arbitrary — a substitution at position k leaves surviving runs of k-1 and
#     n-k, so the value survives only when one of those still reaches F, i.e. when
#     n >= 2F. Measured n=5..12, flipping at exactly 10.
#   • `conjunctive` (the Passport and Documents rows): ONE substituted DISTINCTIVE
#     word defeats the match AT ANY LENGTH. The rule requires every distinctive token
#     of the value to occur, so removing one ends it — n=5..12 all missed. Control:
#     substituting a STOPLISTED word instead leaves the match intact, so the limit is
#     the distinctive-token requirement and not fragility in general. This is the
#     member #123 narrowed AC 3 to, so it is the sharper of the two limits and it
#     applies to the row the narrowing kept.
#
# THE TWO LIMBS ALSO DIFFER ON A WRAPPED VALUE, and one of them used to be wrong. On
# the ENTRY limb every line of a marked entry is its own record. On the FIELD limb the
# value was whatever followed the colon on the FIRST line, so a render carrying only
# the continuation half of a wrapped `Passport:` published while the first line and
# the whole value both aborted. The field limb now emits each continuation line as a
# sibling record, so both limbs read a wrapped value line by line.
#
# That closure is deliberately a SIBLING RECORD rather than a JOINED VALUE. Joining
# the lines into one value would catch a run that SPANS the wrap — which a sibling
# record still misses, and which is this boundary's remaining limit here — but it
# lengthens the value fed to `conjunctive` and so widens the very window the slack
# calibration below narrowed. Measured neutral: with and without the continuation
# line, the over-block candidate, the carry-through and the clean render all return
# the same verdict.
#
# This layer does not subsume the validator profile-privacy
# audit, which reads the five publish-bound SOURCES and judges; this guard reads the
# RENDER and matches. Both are needed. Full rationale + rejected alternatives:
# reference/adr/ADR-008-publish-content-guard.md.
# ─────────────────────────────────────────────────────────────────────────────

# Match parameters. All three are load-bearing and were chosen on a measured sweep
# rather than by taste (design record: sub-task #315, extended by #328):
#   GUARD_NGRAM  = 5  — at 3 an incidental three-word run aborts a clean render; at 6
#                       and above a real five-word carry-through is missed. 4 and 5
#                       both discriminate; 5 is the tighter of the two.
#   GUARD_WINDOW = 25 — unbounded (or 200+) an innocent render that mentions one token
#                       early and the other late FLIPS to a false abort; 50 and below
#                       does not. It is now the OUTER BOUND rather than the operative
#                       limit: the conjunctive rule derives its window from the value
#                       and caps it here, so for a 2-5 word passport value W never
#                       binds. Its calibration record above stays true and is the
#                       ceiling a long value would reach.
#   GUARD_CONJ_SLACK  — the conjunctive rule's proportional slack, added to the span
#               = 4     the value's OWN distinctive tokens occupy. Swept over a
#                       19-fixture discrimination matrix (9 over-block candidates /
#                       6 true carry-throughs / 3 clean / 1 paraphrase) built on the
#                       group-N render, counting carry-throughs still CAUGHT and
#                       over-blocks still ABORTING:
#                             0 -> TP 1/6 · FP 0/9      5 -> TP 6/6 · FP 2/9
#                             2 -> TP 5/6 · FP 0/9      8 -> TP 6/6 · FP 2/9
#                             3 -> TP 5/6 · FP 0/9     25 -> TP 6/6 · FP 3/9
#                             4 -> TP 6/6 · FP 1/9
#                       No clean fixture aborts at any setting, and the paraphrase
#                       publishes at every setting. 4 is the KNEE — the smallest slack
#                       at which no measured carry-through is lost — and every value
#                       above it costs over-blocks for nothing. 25 is the flat window
#                       that shipped, i.e. this limb made non-binding.
#                       A FLAT window cannot separate the two classes at all: a real
#                       carry-through spans 3-7 tokens and a false one spans 2, so
#                       every flat value admitting the first admits the second.
#                       ONE over-block survives at 4 and is irreducible rather than
#                       mis-tuned: `the Irish ferry to the islands runs until 2027` and
#                       the carry-through `the Irish one you carry is valid to 2027`
#                       have the SAME span (7) and both carry `to`, so no setting of
#                       this parameter and no connective test separates them. It is
#                       carried as a residual in ADR-008, not tuned away.
GUARD_NGRAM=5
GUARD_WINDOW=25
GUARD_CONJ_SLACK=4

# The conjunctive window is scoped to ONE STRUCTURAL BLOCK as well as to W words.
# W=25 alone was calibrated on a fixture carrying one occurrence of each token, and a
# real itinerary repeats both: measured, `Passport: Irish, valid to 2027` against a clean
# multi-day render that mentions an Irish pub each day under 2027 date headings aborts
# from TWO DAYS onward and never recovers, while the same render with a 2033 validity
# publishes — so the cause is token recurrence across day boundaries, not a real
# carry-through. A flat word window cannot tell "both facts in one sentence" from "one
# fact at the end of Tuesday and the other in Wednesday's heading". A block boundary can.
#
# The sentinel is an ordinary-looking lowercase token because _norm_words keeps only
# [a-z0-9] and anything else would be filtered out before the matcher saw it. If a render
# ever contained this literal string it would split a block that should not have split —
# which narrows matching rather than widening it, so the failure direction is a missed
# match, not a false abort. Both are stated in ADR-008.
_GUARD_BLOCK='zzguardblockzz'
_GUARD_BLOCK_TAGS='p|div|h[1-6]|li|tr|td|th|dt|dd|section|article|header|footer|aside|nav|main|ul|ol|dl|table|blockquote|figure|figcaption|br|hr|form|fieldset|pre'

# The two classes of character the build-source check and the added readings drop, as their UTF-8 bytes in
# octal, generated from the Unicode 17.0 database (the code points are listed in the comment above
# _GUARD_LABEL_AWK): category Cf, and property Default_Ignorable_Code_Point less Cf, so the two are disjoint
# and together are the union of the two properties at that version. A code point a later Unicode version adds
# to either property is outside them.
# ONE definition: fold(), in _GUARD_LABEL_AWK, drops both from every line a label is read on and from everything
# the build-source check compares, and the guard's added readings drop both, raw or written as a reference
# (_guard_fold_invisible). Octal, so the text names the same bytes to awk
# and to perl on every host (M10h).
_GUARD_CF_OCTAL='\302\255|\330[\200-\205\234]|\333\235|\334\217|\340\242[\220\221]|\340\243\242|\341\240\216|\342\200[\213-\217\252-\256]|\342\201[\240-\244\246-\257]|\357\273\277|\357\277[\271-\273]|\360\221\202\275|\360\221\203\215|\360\223\220[\260-\277]|\360\233\262[\240-\243]|\360\235\205[\263-\272]|\363\240\200[\201\240-\277]|\363\240\201[\200-\277]'
_GUARD_DI_OCTAL='\315\217|\341\205[\237\240]|\341\236[\264\265]|\341\240[\213-\215\217]|\342\201\245|\343\205\244|\357\270[\200-\217]|\357\276\240|\357\277[\260-\270]|\363\240\200[\200\202-\237]|\363\240[\202-\277][\200-\277]'
# A third class, beside the two: the code points of category Cc that Chromium 156 draws nothing for between two
# letters, measured raw and as a reference — U+0008, U+001D and U+007F. U+0000 is refused whole, in
# verify_publishable_content. ONE definition, read by the guard's added readings alone (_guard_fold_invisible),
# raw or written as a numeric reference (M10r).
_GUARD_CC_OCTAL='\010|\035|\177'
# The INLINE tags strip_to_published_text keeps as markup inside a comment body, a
# <script>/<style> body and an attribute value, beside the block tags above, and reads as tags
# there, so each one's attribute names go with its name. It has one reader, that projection's
# text helper; the visible and joined projections never read it, and the joined projection's own
# "inline tag", any non-block tag on one line, is not this set. The set is HTML's PHRASING
# CONTENT (HTML Living Standard, § 3.2.5.2.5): the elements HTML allows inside a run of text,
# where markup sits between a value's words. `br` is phrasing content as well and is already a
# block tag above. A member the standard qualifies (`area`, `link`, `meta`, `selectedcontent`) is
# listed by name, because the projection does not track the context the qualifier names. NOT on
# it, and read as text inside those surfaces with their attribute names: custom elements, SVG and
# MathML children, and every element outside phrasing content — the residual stated above
# strip_to_published_text. A name on the list is dropped after `<` in those surfaces and a name
# off it reaches the stream from them, so the list follows the standard's category, not the tags
# one page happens to use; M1s renders every name from a literal copy of its own, so a name taken
# off here turns it red. Never empty: an empty value adds an empty alternative to the helper's
# pattern, which matches in front of every word, so every `<` before a word in those surfaces is
# kept and the `<` fix is undone; M1j to M1m are the arms that fail.
_GUARD_INLINE_TAGS='a|abbr|area|audio|b|bdi|bdo|button|canvas|cite|code|data|datalist|del|dfn|em|embed|i|iframe|img|input|ins|kbd|label|link|map|mark|math|meta|meter|noscript|object|output|picture|progress|q|ruby|s|samp|script|select|selectedcontent|slot|small|span|strong|sub|sup|svg|template|textarea|time|u|var|video|wbr'

# The LINE sentinel — the block sentinel's idiom carried from block boundaries to line
# boundaries, for the same reason and with the same properties. It is injected once per
# line of a projection, counted by the matcher, and DROPPED from the token stream, so
# every rule sees exactly the stream it saw before this existed plus the knowledge of
# which source line each token came from. That is what lets an abort name a position in
# the ARTIFACT the operator has to edit instead of a coordinate in the model.
#
# Lowercase alnum for the same reason as _GUARD_BLOCK: _norm_words keeps only [a-z0-9],
# so anything else would be filtered out before the matcher saw it. The same residual
# applies too — a render containing this literal string would split one source line into
# two, shifting reported lines after it. That narrows nothing about MATCHING (the token
# stream is unchanged either way); it can only misreport a position, and the direction is
# stated rather than discovered.
_GUARD_LINE='zzguardlinezz'

# Injects a line sentinel before every line of a projection, on stdin. It runs AFTER the
# strip, not before, and the ordering is the whole design. Injecting into the raw file
# first is the obvious implementation and it is measurably wrong: a multi-line tag
# swallows the sentinels inside it and a <script> deletion swallows every sentinel in the
# block, so a true line 8 reports as 6 and a true line 9 as 6 — always too small, always
# plausible, and no assertion notices. A confidently wrong line number is the exact
# failure class this guard exists to close, so the projections were made lossless instead
# and the sentinel is injected where nothing can eat it.
_line_sentinels() { # stdin -> stdin with one line sentinel before each line
  awk -v S="$_GUARD_LINE" '{ print S; print }'
}

# Non-distinctive vocabulary, subtracted before a value is used as a key: articles,
# prepositions, auxiliaries, and the structural words a document-field value is written
# with. Requiring these would key on grammar rather than on the traveler value.
# This is NORMALIZATION vocabulary — it decides nothing about MEMBERSHIP, which is
# nonpublishable_values()'s job alone.
# Kept on ONE line by concatenation, deliberately: awk -v rejects a newline inside an
# assignment value on the BSD/macOS awk, and a stoplist that silently kills the matcher
# is a fail-closed guard that never actually matches anything.
_GUARD_STOP=' a an and any are as at be been being but by can cannot could did do does '\
'for from good had has have he her hers him his i if in into is it its me more most my '\
'no nor not of on or our ours out she so some such than that the their theirs them then '\
'there these they this those through thru till to too until up us valid validity valids '\
'was we were what when where which while who whom will with would you your yours '\
'passport passports document documents expire expired expires expiring expiry issue '\
'issued issuing issuance date dates day days month months year years number numbers '

# Shared normalization — ONE definition, used on BOTH sides of every comparison.
# stdin -> one lowercase [a-z0-9] token per line. Inlining this twice is exactly how
# the two sides drift apart, so it is a function and both sides call it.
_norm_words() {
  LC_ALL=C tr '[:upper:]' '[:lower:]' \
    | LC_ALL=C sed -e 's/[^a-z0-9]/ /g' -e 's/  */ /g' \
    | LC_ALL=C tr ' ' '\n' \
    | sed '/^$/d'
}

# _guard_arm <decode|raw> <projection> <evaluand> <words_file>
#   Runs ONE arm of a content guard into <words_file>: <projection> <evaluand>, then
#   _decode_entities under `decode` and not under `raw`, then _line_sentinels and _norm_words.
#   Returns the whole pipeline's status: 0 when every stage exited 0, otherwise the status of
#   the last stage that did not, so a stage that fails after writing a prefix is non-zero
#   although the stream it left is not empty. Writes nothing to stdout. A first argument that
#   is neither mode runs nothing and returns 2.
#
# EVERY ARM OF BOTH CONTENT GUARDS RUNS THROUGH THIS FUNCTION, so an arm cannot be added
# without its status being read, and the stages after the projection are written here once.
# `decode` is the HTML guard's mode: a render carries character references, and each is
# resolved before tokenization on every arm. `raw` is the change-summary guard's: its markdown
# projection has never had that stage, and the mode keeps its token stream as it was.
#
# `pipefail` IS SET INSIDE, in this function's own subshell, for the reason itinerary_digest
# sets it inside its substitution: a caller that sourced this file can turn `pipefail` off
# after this file's own `set` line, and a status read that leaned on the caller's option would
# see only the last stage, which succeeds on a prefix. What a caller refuses on a non-zero
# status, and in what order against its word floor, is stated at each caller.
_guard_arm() { # <decode|raw> <projection> <evaluand> <words_file> -> the pipeline's status
  case "${1:-}" in
    decode) ( set -o pipefail; "$2" "$3" | _decode_entities | _line_sentinels | _norm_words > "$4" ) ;;
    raw)    ( set -o pipefail; "$2" "$3" | _line_sentinels | _norm_words > "$4" ) ;;
    *)      return 2 ;;
  esac
}

# _guard_words <words_file> -> the arm's word count on stdout
#   The one word count every arm of both content guards takes. NEITHER sentinel is a word, and
#   both are subtracted. The line sentinel matters most: there is one per source line, so
#   counting them would let a render of twenty near-empty lines clear a twenty-word floor that
#   exists precisely to catch an extraction that yielded nothing. On a file it cannot read it
#   prints nothing; every caller reads that as 0 through its own `${n:-0}`, and every arm
#   refuses 0. That default is load-bearing: an empty count in a numeric test is an error, not
#   a number below the floor, and the test would read as false.
_guard_words() { # <words_file> -> count on stdout
  awk -v B="$_GUARD_BLOCK" -v L="$_GUARD_LINE" '$0 != B && $0 != L { c++ } END { print c + 0 }' "$1"
}

# _guard_match <rule> <value_tokens_file> <render_tokens_file>
#   exit 0  the value matched the render under <rule>          (a HIT)
#        1  no match
#        3  the value is below <rule>'s keyability floor — UNDETERMINED, never a pass
#        4  DECLARED NON-KEY — the value carries no distinctive token at all (token rule
#           only). Not a hit and NOT undetermined: a deliberate, bounded fail-open.
#   any other exit is the matcher itself failing, which the caller also treats as
#   UNDETERMINED. 3 rather than 2 on purpose: awk exits 2 on its OWN program error, and
#   a broken matcher must not be reported to the operator as "your value is too short".
#
# RESIDUAL, stated next to the paraphrase residual above and repeated in ADR-008.
# Exit 4 is a fail-open, and it reaches BOTH ARMS of the [THIRD-PARTY] member — the
# name and the need text alike. Within THIS matcher it is emitted from the `token` rule
# and from nowhere else, so its real scope is exactly the set of records
# nonpublishable_values assigns that rule to, and that set is two things:
#   • The NAME arm, ALWAYS. An entry name is emitted as `token` unconditionally, so a
#     member whose name is made only of stoplisted words is a declared non-key and
#     their name reaching the render is not caught by this guard.
#   • The VALUE arm, whenever the stated value is SHORTER THAN GUARD_NGRAM (5) tokens.
#     The rule assignment below picks `token` under that floor, so a short need value
#     with no distinctive token in it — `Timing: not on the day`, `Specific: no more
#     than most` — is a declared non-key too, and the need text reaching the render is
#     not caught either. An earlier revision of this note claimed the value arm was
#     untouched. That was true only while the third-party value rule was a hard-coded
#     `phrase`, which has no exit-4 path; the entry-denylist change replaced it with
#     the word-count choice, and that is what extended exit 4 to the value arm. State
#     it as the cost it is: `phrase` on a four-word value exits 3, and a sub-floor
#     UNDETERMINED aborts every publish of that trip forever, with no remedy — the same
#     unusable fail-closed control the token-branch note argues against. This buys that
#     back at the price of a wider fail-open, deliberately.
# What exit 4 does NOT reach, equally worth knowing:
#   • The PASSPORT member. It is always matched under `conjunctive`, which has no
#     exit-4 path — under two distinctive tokens is exit 3, UNDETERMINED, and aborts.
#     Exit 4 is a [THIRD-PARTY]-only fail-open.
#   • A third-party value of 5 tokens or more. That takes `phrase`, which has no exit-4
#     path either; its all-stopword windows are skipped and it ends at 1, not 4.
# Do not confuse any of this with the unrelated `exit 4` in the model-parse awk inside
# nonpublishable_values: that one is the orphaned-mark backstop and means UNDETERMINED,
# the opposite polarity. Same digit, different program, different contract.
# Layers 1 and 3 still cover everything exit 4 lets through. And _GUARD_STOP is
# NORMALIZATION vocabulary, not a list of names: it is not extended here, so May, Art,
# Grace and Rosa still key and can still over-block; only words already inside the
# stoplist (Will) become non-keys. The general problem — an ordinary-word name, or a
# short value written entirely in ordinary words — is narrowed, not solved.
#
# Per-member-class matching is deliberate, and a uniform word-count floor is the
# design error it exists to avoid: reference/data-model.md defines a passport value as
# "country + validity only — never a number", which is 2-5 words by construction, so a
# single floor across the whole class would make EVERY plaintext publish undetermined
# forever. The rule travels with the record; this function only applies it, and knows
# nothing about which class member produced it.
_guard_match() { # <rule> <value_tokens_file> <render_tokens_file>
  awk -v rule="$1" -v vfname="$2" -v W="$GUARD_WINDOW" -v SLACK="$GUARD_CONJ_SLACK" -v F="$GUARD_NGRAM" -v STOP="$_GUARD_STOP" -v BLOCK="$_GUARD_BLOCK" -v LINE="$_GUARD_LINE" '
    function is_stop(t) { return index(STOP, " " t " ") > 0 }
    # Reports the SOURCE LINE of the winning render position and exits 0. Every path to a
    # HIT goes through here, so a hit always carries a position and a non-hit never
    # fabricates one — the exit-1/3/4 paths print nothing at all and the caller gets an
    # empty locator. A position with no recorded line (only possible if a projection
    # stopped preserving its line map) reports 0, which the caller renders as unknown
    # rather than as line zero.
    function _loc(p) { printf "%d\n", (p in lin ? lin[p] : 0); exit 0 }
    BEGIN {
      gsub(/[ \t\n\r]+/, " ", STOP)
      if (substr(STOP, 1, 1) != " ") STOP = " " STOP
      if (substr(STOP, length(STOP), 1) != " ") STOP = STOP " "
      blkid = 0; linid = 0
    }
    FILENAME == vfname { v[++vn] = $0; next }
    # Line and block sentinels advance their counters and are DROPPED from the token
    # stream, so rn, the phrase rule and the token rule see exactly the stream they saw
    # before either existed. Only the conjunctive rule reads blk[]; only _loc reads lin[].
    $0 == LINE         { linid++; next }
    $0 == BLOCK        { blkid++; next }
                       { r[++rn] = $0; blk[rn] = blkid; lin[rn] = linid }
    END {
      if (rn == 0) exit 3
      if (rule == "conjunctive") {
        # Every distinctive token of the value must appear, and the occurrences must
        # fall inside one window derived FROM THE VALUE. This is a direct encoding of
        # the class definition ("issuing country AND validity" — two facts), and it is
        # strictly more sensitive here than n-gram containment: it catches a reworded or
        # order-swapped carry-through that no contiguous run would match.
        #
        # TWO LIMBS, both derived from the value rather than from a flat constant, and
        # both required. The flat W read "both facts within 25 words", which on a trip
        # TO the country in the passport year is satisfied by ordinary destination
        # guidance: `Visa / entry: Irish passport holders need no visa; check that
        # validity runs beyond 2027` carries both class tokens legitimately and aborted
        # every publish of that trip. Measured: 3 of 3 such lines aborted.
        #   LIMB A, the proportional window. lim = the span the value own distinctive
        #     tokens occupy, plus SLACK, capped at W. The rule comment above says it
        #     encodes "both facts in one sentence"; a flat 25-word window does not.
        #   LIMB B, connective evidence. At least one of the value OWN stoplisted
        #     tokens must occur in the matched block. A carry-through copies the value
        #     connective tissue (`valid`, `to`) along with its facts; an ambient
        #     co-occurrence of a nationality adjective and the trip year does not.
        # Neither limb alone suffices, and one fixture each proves it: a heading
        # `Galway 2027 - an Irish adventure` has a render span of 2 and is rejected only
        # by limb B; `the Irish ferry to the islands runs until 2027` contains `to` and
        # is rejected only by limb A.
        #
        # THE COST, stated rather than discovered. This NARROWS what the rule catches:
        # a carry-through that drops the value own connective vocabulary entirely — a
        # paraphrase of the validity predicate, `the Irish passport you carry expires in
        # 2027` — is no longer matched. That falls inside the paraphrase class ADR-008
        # already declares out of coverage, and it is carried there as its own residual
        # rather than folded into the existing one. The alternative is the status quo: a
        # fail-closed control that aborts correct content forever, which this file argues
        # three separate times is fail-open in practice because it gets worked around.
        # (No apostrophes in this block: it lives inside a single-quoted awk program.)
        k = 0; vlo = 0; vhi = 0; ncon = 0
        for (i = 1; i <= vn; i++) {
          t = v[i]
          if (is_stop(t)) { if (!(t in conn)) { conn[t] = 1; ncon++ } ; continue }
          if (t in seen) continue
          seen[t] = 1; k++; key[k] = t; kidx[t] = k
          if (vlo == 0) vlo = i
          vhi = i
        }
        if (k < 2) exit 3
        lim = (vhi - vlo) + SLACK
        if (lim > W) lim = W
        m = 0
        # cblk[] mirrors blk[] exactly as blk[] already mirrors r[], and is filled on
        # the SAME single pass that builds the occurrence list — no second scan.
        for (p = 1; p <= rn; p++) {
          if (r[p] in conn) cblk[blk[p]] = 1
          if (r[p] in kidx) { m++; pos[m] = p; who[m] = kidx[r[p]] }
        }
        if (m < k) exit 1
        left = 1; covered = 0
        for (right = 1; right <= m; right++) {
          cnt[who[right]]++
          if (cnt[who[right]] == 1) covered++
          while (covered == k) {
            # Same block AND inside lim AND carrying the value own connective tissue.
            # blk[] is non-decreasing, so equal endpoints mean every token between them
            # is in that block too. This is what separates "both facts in one sentence"
            # from "one fact per day, N days apart", and the two added conjuncts are
            # what separate it from "both facts in one sentence ABOUT SOMETHING ELSE".
            # The window LEFT edge is the reported position: it is where the
            # carry-through starts, which is the line an operator opens to fix it.
            #
            # ncon == 0 is a DECLARED ESCAPE, not an oversight. A value with no
            # stoplisted tokens of its own (`Passport: Irish 2027`) has no connective
            # tissue to require, so limb B is vacuously satisfied and limb A alone
            # applies. Measured on that value: the heading over-block persists and a
            # real carry-through is still caught. The fix is proportional to how much
            # connective tissue the value carries, and that is stated here rather than
            # found later.
            #
            # A window failing either new conjunct does not exit: the enclosing loop
            # advances left and keeps scanning, exactly as it already does when the
            # span or the block test fails. NO NEW exit-0 PATH IS CREATED and none is
            # moved, so every HIT still routes through _loc and carries a position.
            if (pos[right] - pos[left] <= lim && blk[pos[right]] == blk[pos[left]] && (ncon == 0 || (blk[pos[left]] in cblk))) _loc(pos[left])
            cnt[who[left]]--
            if (cnt[who[left]] == 0) covered--
            left++
          }
        }
        exit 1
      }
      if (rule == "phrase") {
        # Contiguous F-word containment. Catches the verbatim and the de-attributed
        # form; the floor bounds how small a partial carry-through may be and still
        # count as a key. A pure-stopword window is not a key.
        if (vn < F) exit 3
        for (s = 1; s + F - 1 <= vn; s++) {
          allstop = 1
          for (j = 0; j < F; j++) if (!is_stop(v[s + j])) { allstop = 0; break }
          if (allstop) continue
          for (p = 1; p + F - 1 <= rn; p++) {
            ok = 1
            for (j = 0; j < F; j++) if (r[p + j] != v[s + j]) { ok = 0; break }
            if (ok) _loc(p)
          }
        }
        exit 1
      }
      if (rule == "token") {
        # Whole-word match on the normalized stream. is_stop is applied HERE too, as the
        # two sibling branches already do — its absence was a defect, not a design.
        # Without it a third-party member named with an ordinary English word keys on
        # grammar: "will" already sits in _GUARD_STOP above, so a member named Will made
        # EVERY publish of that trip abort, forever, with no remedy available to the
        # operator — the entry cannot be deleted without deleting the very record the
        # guard exists to protect. An unusable fail-closed control is fail-open in
        # practice, because it gets worked around.
        # (No apostrophes in this block: it lives inside a single-quoted awk program.)
        if (vn < 1) exit 3
        distinctive = 0
        for (j = 1; j <= vn; j++) if (!is_stop(v[j])) { distinctive = 1; break }
        if (!distinctive) exit 4        # DECLARED NON-KEY — see the residual note above
        for (p = 1; p + vn - 1 <= rn; p++) {
          ok = 1
          for (j = 0; j < vn; j++) if (r[p + j] != v[j + 1]) { ok = 0; break }
          if (ok) _loc(p)
        }
        exit 1
      }
      exit 3   # unknown rule -> undetermined, never a pass
    }
  ' "$2" "$3"
}

# ── the evaluator for the declared non-publishable class ─────────────────────
# nonpublishable_values <trip_dir>
#   stdout : one TAB-separated record per line —  <member> <field> <rule> <value>
#            <member> the declaring limb of the row that put the value in class:
#                     `field` or `entry`. Sourced from the declaration, never
#                     enumerated here.
#            <field>  a DE-IDENTIFIED locator, e.g. "entry 3 / Specific". Never the
#                     traveler name: a third-party entry NAME is itself a member of
#                     this class, so reporting it would leak what the guard protects.
#            <rule>   one of: conjunctive | phrase | token
#   return : 0  class enumerated (possibly EMPTY — a determinate measurement)
#            2  UNDETERMINED — the class could not be determined; caller must abort
#
# The match RULE still travels WITH the record, because membership and matchability are
# one decision — but both halves of that decision now come from the declaration's row
# rather than from a literal in this body. The predicate consumes
# (member, field, rule, value) and knows nothing else.
#
# THE RE-KEY LANDED HERE, and the promise ADR-008 made about this seam held: the stdout
# contract, the return contract, the predicate, the call site and every content-guard
# assertion but one are unchanged. This body is now a parameterized evaluator — it
# knows how to PARSE an artifact and how to APPLY a row, and it knows no member of the
# class. Adding a member is a row in the declaration and no edit to this file.
#
# CD-4 — the [THIRD-PARTY] member is an ENTRY DENYLIST, not a field allowlist.
# The shipped guard enumerated exactly two things per third-party entry: the heading
# name, and the value of a line labelled `Specific:`. Every other field DEFAULT-ALLOWED.
# reference/data-model.md § Lifecycle facets states the opposite polarity outright — "The
# bound is the entry class, not a list of fields, so it holds for every facet below and for
# any facet a later release adds ... there is no default-allow outside it" — and the re-key
# would have inherited the allowlist shape from this seam. So: under a third-party entry,
# EVERY stated field value is in class, minus the short non-member list below.
#
# The label binding was independently wrong, which is why the polarity fix alone is not
# enough. `Specific:` is the PROFILE label. Measured over this repository: the
# line-anchored form occurs 3x in reference/data-model.md — all three under
# `# Traveler — Jordan` / `# Traveler — Pat`, i.e. `travelers/<name>.md` — and 2x in
# templates/traveler-intake.template.md, which governs that same profile. It occurs 0x in
# agents/00-enrichment.md, the spec that WRITES this file, and 0x in agents/06-validator.md,
# which defines the class. The derived model's own worked example (reference/data-model.md
# § Worked example — a per-traveler file)
# writes a need as `- Need → Hard Constraints "<c>" (Applies to: <n>); specific: <v>.` —
# a mid-line lowercase label, 4 occurrences, none of them line-anchored. The guard was
# parsing the derived file with the profile's label.
#
# And the third-party need's own line shape is UNDERSPECIFIED, which is the finding that
# decides the design. A third-party need cannot carry the first-party derived shape at
# all: reference/data-model.md § Needs (the stated third-party exception) bars it from ever
# escalating to a trip-level constraint or onto an `Applies to:` roster, and
# agents/06-validator.md § What You Audit, in its third-party mirror case, says it "by
# design has no governing trip-level constraint to key to". So the link head and the
# Applies-to are both unavailable to it, and what remains — a category and a specific —
# is serialized nowhere.
# Probed: of 44 fenced example blocks across every .md in the repository, 12 carry a
# `## <Name>` heading and 0 carry a [THIRD-PARTY] entry. There is no worked example.
# Binding to any label is therefore guessing, and a guard bound to a guessed shape is the
# defect this replaces. The entry denylist needs no label: it takes what the line states.
#
# EXCLUDED AS NON-MEMBERS, and this is the whole anti-over-block mechanism:
#   • the `Passport:` LABEL. The class is keyed on a traveler CAPTURED VALUE, never on
#     the word "passport" — so a legitimate packing-list line and a Destination
#     Baseline `Visa / entry` note are structurally outside the class rather than
#     stoplisted after the fact. They were never members.
#   • the `Applies to:` link, in both the parenthesized derived form and the standalone
#     profile form, and the quoted constraint name in the derived need-line head.
#     reference/data-model.md § Needs — "This is the link, **never a copy** of the
#     constraint text." Its target lives in trip-context.md, which IS publish-bound and
#     legitimately rendered; keying on it would abort on correct published content.
#   • a value made ENTIRELY of the closed need-category enum (_GUARD_NEED_ENUM) — schema
#     vocabulary, not a captured value. Same structural exclusion as the `Passport:`
#     label. Without it a `Category:` line keys on `rest` or `other` and aborts every
#     publish whose itinerary uses an ordinary English word. `Category:` is the EXAMPLE,
#     not the scope: enum_only() takes the value text and no field, so the exclusion is
#     FIELD-BLIND and applies under any label. Scoping it to `Category:` looks like the
#     obvious fix and is the wrong one — ADR-008 § Coverage boundary records why.
#   • every field of a non-third-party entry other than `Passport:` — so the designed
#     escalation path for a first-party operator-relayed need stays open. The key is
#     the third-party mark (the subject could not consent), not who supplied the value.
#
# CD-3 — the class binds to FIRST-PARTY SOURCES, not to a derived cache alone.
# outputs/traveler-model.md is a `[DERIVED]` projection: CLAUDE.md makes
# travelers/<traveler>.md authoritative and has the enrichment agent refresh the model
# from those files whenever they change. Binding the class to the projection alone means
# a passport sitting in travelers/rowan.md right now, but not yet reconciled, is reported
# as "class parsed and genuinely EMPTY" and the trip publishes at rc=0 — measured. That
# is a silent fail-open wearing the costume of a clean determinate measurement, which is
# worse than a loud refusal on an irreversible action. So the class now (a) reads the
# per-traveler files for the Passport member as well, and (b) refuses when the projection
# is behind them. Only Passport is read from the profiles: a `[THIRD-PARTY]` subject has
# no file anywhere, by construction, so the model remains their only source.
#
# Shared awk helpers, defined ONCE and used by BOTH parses below. Inlining them twice is
# exactly how the model parse and the profile parse would drift apart on what counts as
# "stated"; the same reasoning that makes _norm_words a function makes these one string.
_GUARD_AWK_HELPERS='
    function clean(s) {
      gsub(/\[[^]]*\]/, " ", s)          # bracketed provenance marks are metadata
      gsub(/[*_`]/, " ", s)              # markdown emphasis
      gsub(/[ \t]+/, " ", s)
      sub(/^ +/, "", s); sub(/ +$/, "", s)
      return s
    }
    function stated(s,   t) {            # a field present but not filled in is not a member
      t = tolower(s); gsub(/[^a-z0-9]/, "", t)
      if (t == "") return 0
      if (t == "na" || t == "nil" || t == "none" || t == "tbd") return 0
      if (t == "unknown" || t == "unspecified" || t == "notstated") return 0
      return 1
    }
    # Token count under the SAME normalization _norm_words applies, so a rule chosen
    # here from a word count is chosen against the stream the matcher will actually see.
    function wordcount(s,   t, a) {
      t = tolower(s); gsub(/[^a-z0-9]+/, " ", t)
      sub(/^ +/, "", t); sub(/ +$/, "", t)
      if (t == "") return 0
      return split(t, a, " ")
    }
    # ── the two declaration-driven primitives, shared by BOTH parses ───────────
    # True when <lab> is the declared field selector used as a label: the selector,
    # optional whitespace, then a colon. Case-insensitive, matching the shipped
    # behaviour. Deliberately index()-based rather than a built regex: a selector is
    # corpus text, and a selector carrying a regex metacharacter must not silently
    # become a pattern — a class definition that matched more than it declared would
    # be as wrong as one that matched less.
    function field_hit(lab, sel,   rest) {
      if (sel == "") return 0
      if (index(tolower(lab), tolower(sel)) != 1) return 0
      rest = substr(lab, length(sel) + 1)
      sub(/^[ \t]+/, "", rest)
      return (substr(rest, 1, 1) == ":")
    }
    # The rule the declaration put on the row, resolved against the value at emission
    # time. `by-wordcount` is the declared NAME of the shipped word-count choice, so
    # naming it expresses the existing behaviour rather than changing it:
    #   >= F tokens : prose. The phrase rule catches the verbatim and the de-attributed
    #                 carry-through.
    #   <  F tokens : the phrase rule would exit 3 (below its keyability floor) and every
    #                 publish of the trip would abort as UNDETERMINED, forever, with no
    #                 remedy — the unusable fail-closed control the token-branch note
    #                 calls fail-open in practice. The token rule is determinate on a
    #                 short value, and its is_stop / exit-4 path already handles a value
    #                 with nothing distinctive in it. Mitigated, not accepted.
    # An unrecognised rule token is returned verbatim and the matcher exits 3 on it —
    # undetermined, never a pass. A malformed declaration cannot widen what publishes.
    function rule_for(r, val,   n) {
      if (r == "by-wordcount") { n = wordcount(val); return (n >= F ? "phrase" : "token") }
      return r
    }
    # True when every token of the value is closed-enum SCHEMA vocabulary.
    function enum_only(s,   t, a, n, i) {
      if (ENUM == "") return 0
      t = tolower(s); gsub(/[^a-z0-9]+/, " ", t)
      sub(/^ +/, "", t); sub(/ +$/, "", t)
      if (t == "") return 0
      n = split(t, a, " ")
      for (i = 1; i <= n; i++) if (index(ENUM, " " a[i] " ") == 0) return 0
      return 1
    }
    # Everything a [THIRD-PARTY] entry line STATES, minus the non-member list below.
    # Shape-independent by construction: it removes the LINK constructs and an optional
    # label prefix, then takes whatever the line states. That reads the derived-model
    # need line, the profile-style block, and a bare bullet identically — which is the
    # point, because the corpus does not specify a third-party need line label at all.
    #
    # NON-MEMBERS, and this is the whole list:
    #   - the "Applies to" link, in both its parenthesized derived form and its
    #     standalone profile form. reference/data-model.md § Needs states it outright:
    #     "This is the link, never a copy of the constraint text." The constraint it
    #     points at lives in trip-context.md, which IS publish-bound and legitimately
    #     rendered, so keying on the link text would abort on correct published content.
    #     That section stated exception also bars a third-party person from an
    #     Applies-to roster, so on this member the field is doubly not a captured value.
    #   - the quoted constraint name in the derived need line head, for the same reason:
    #     it is that same link target.
    #   - a value that reduces entirely to the closed need-category enum. That enum is
    #     the SCHEMA vocabulary, not a traveler captured value — the same structural
    #     exclusion as the "Passport:" LABEL, and it is what stops a Category line
    #     aborting every publish whose itinerary says rest, timing, or other.
    #     The test is FIELD-BLIND: enum_only takes only the value text and is passed no
    #     field, so it applies under ANY label, not only Category. That is deliberate,
    #     and narrowing it to Category is the wrong fix — see ADR-008 coverage boundary.
    #   - a STRUCTURAL SUB-HEADING of the entry. The derived model writes an entry body
    #     under such sub-headings — `**Needs**`, `**Desires**`, `**Derived**` — and they
    #     name a section rather than stating a traveler value. This is the same
    #     structural exclusion the enum already makes, one shape over: `**Needs**` was
    #     ALREADY a non-member, but only by the accident that `needs` happens to be a
    #     member of the need-category enum, while its two siblings were emitted as class
    #     values. Both were measured aborting a publish on the word alone (`derived`,
    #     `desires`) against a control render that published, on the shipped
    #     archived-trip-demo in this repository.
    #
    #     WHOLE-LINE EMPHASIS IS NOT THE PREDICATE, and shipping it as the predicate was
    #     a FAIL-OPEN. Emphasis is typography; "this line names a section" is semantics,
    #     and one does not imply the other. A third-party VALUE written as a bare bold
    #     line — `- **Trigger: <value>**`, `- **<value>**`, `**<value>**` — was excluded
    #     from the class exactly as a section name was, and a render carrying that value
    #     verbatim went from ABORT to PUBLISH against the baseline of that same revision.
    #     Measured end to end, one variable, on three renderings of one value.
    #
    #     The predicate is now the shape AND two bounds it has to clear, and each bound
    #     is a property of the LINE rather than a name on a list:
    #       1. NOT A LIST ITEM. A list item STATES something; a section name is a bare
    #          line. The corpus is one-sided here: 21 of 21 in-entry whole-line emphasis
    #          spans across both shipped models are bare lines, 0 are list items — while
    #          the ONLY entry-body line shape the corpus specifies at all, the derived
    #          `- **Documents:**` line (agents/00-enrichment.md § Output), IS a list item
    #          and IS a value. So the list marker is a divider the corpus itself draws.
    #       2. A BARE LABEL, not a statement: no sentence punctuation (`. , ; : ! ?`)
    #          anywhere in the span, at most three words, at most 40 characters. Both
    #          bounds are borrowed, not invented — 40 is the same "a label prefix is a
    #          SHORT run" bound tp_value already applies below, and three words sits one
    #          word above the longest structural section name the corpus declares
    #          (`Update signals`, `Desire overlap`, reference/data-model.md § Reserved
    #          keys) and strictly below GUARD_NGRAM, the word count at which this
    #          rule selection in this guard calls a value PROSE. The exclusion therefore
    #          can never reach a value this file itself classifies as prose.
    #
    #     Still deliberately NOT a list of the three literals, for the reason first
    #     given: a literal list would be a second home for the class, and — sharper —
    #     it would be a home with no corpus original, because nothing in the schema or
    #     the enrichment contract names those three sub-headings at all. Still
    #     deliberately NARROW — any text beside the span leaves the line in class, so
    #     `**Source:** none — …` and `**Documents:** unknown` are untouched.
    #     It is tested on the RAW line, which is why the raw line is a parameter: the
    #     caller strips `**` before this function sees the label, so the shape is gone
    #     by then.
    #
    #     THE RESIDUAL THIS LEAVES, stated rather than claimed closed: a third-party
    #     value that is itself bare, unpunctuated, three words or fewer and under 40
    #     characters — `**Vertigo**` on a line of its own — is still excluded. A shape
    #     test cannot separate that from a section name, because at that point the two
    #     are the same object. Two alternatives were measured and rejected rather than
    #     assumed: STRUCTURAL POSITION (blank line before, blank line after, content
    #     following) returns an IDENTICAL signature on all 21 shipped sub-headings and
    #     on a bolded value planted in the same position, so it discriminates nothing
    #     here; and a VALUE-VOCABULARY test collapses into the literal list above, since
    #     the only vocabulary that separates `Derived` from a value is the list of
    #     section names itself — and that list could not be READ from the corpus either,
    #     because this is a NARROWING control and the declaration block below states
    #     that narrowing controls stay in code, behind a diff. ADR-008 residual 10.
    # Everything else under the entry is IN. reference/data-model.md § Lifecycle facets —
    # "The bound is the entry class, not a list of fields ... there is no default-allow
    # outside it."
    #
    # TYPOGRAPHY ONLY, and the name says so. This function answers "is the whole line one
    # strong-emphasis span?" and nothing else. It is kept separate from the exclusion that
    # consumes it precisely because conflating the two is the defect corrected above: a
    # reader who needs the shape can have the shape, and cannot mistake it for a verdict.
    function bold_only(raw,   t) {
      t = raw
      sub(/^[ \t]*[-*+][ \t]+/, "", t)
      sub(/^[ \t]+/, "", t); sub(/[ \t]+$/, "", t)
      return (t ~ /^\*\*[^*]+\*\*$/)
    }
    # The EXCLUSION: true only for a line that is a structural sub-heading on all three
    # counts above. Every conjunct narrows the exclusion, which is to say every one of
    # them WIDENS the guarded class — the fail-closed direction. A future edit that drops
    # one is removing values from the guarded set, whatever it says it is doing.
    function structural_subheading(raw,   t, inner, a, n) {
      if (!bold_only(raw)) return 0
      if (raw ~ /^[ \t]*[-*+][ \t]+/) return 0            # a list item states something
      t = raw; sub(/^[ \t]+/, "", t); sub(/[ \t]+$/, "", t)
      inner = substr(t, 3, length(t) - 4)                 # the text inside the span
      sub(/^[ \t]+/, "", inner); sub(/[ \t]+$/, "", inner)
      if (inner ~ /[.,;:!?]/) return 0                    # a label carries no sentence
      if (length(inner) > 40) return 0                    # the SHORT-run bound below
      n = split(inner, a, " ")
      if (n < 1 || n > 3) return 0                        # below GUARD_NGRAM by construction
      return 1
    }
    function tp_value(s, raw,   t, c, nxt) {
      if (structural_subheading(raw)) return ""
      t = s
      sub(/^[Nn]eed[^"]*"[^"]*"[ \t]*/, "", t)                       # derived link head
      gsub(/\([ \t]*[Aa]pplies[ \t]+to[ \t]*:[^)]*\)/, " ", t)       # parenthesized link
      sub(/[Aa]pplies[ \t]+to[ \t]*:.*$/, "", t)                     # standalone link
      sub(/^[ \t]*[;,][ \t]*/, "", t)
      c = index(t, ":")
      nxt = substr(t, c + 1, 1)
      # A label prefix is a SHORT run followed by a colon and whitespace. The whitespace
      # test is what keeps a clock time in a value (no fixed plan before 10:00) from
      # being read as a label and having the value cut away behind it.
      if (c > 1 && c <= 40 && (nxt == " " || nxt == "\t" || nxt == "")) t = substr(t, c + 1)
      t = clean(t)
      if (enum_only(t)) return ""
      return t
    }
'

# The MODEL-PARSE program, held in a variable rather than inline because it now has TWO
# callers: the live parse of the trip model, and the in-process PARSE SENSITIVITY ARM the
# zero-record path runs before it accepts a zero (fix 5c). Inlining it twice is exactly how
# a control arm drifts away from the thing it is controlling, so there is one copy and both
# callers pass the same -v assignments to it.
_GUARD_MODEL_AWK='
    # Index of the first declared entry selector occurring in s, or 0. The selectors and
    # their rules arrive as parallel space-joined lists — the declaration grammar makes a
    # selector whitespace-free, so joining on a space is lossless and both lists are built
    # from the same filtered rows in the same order.
    function esel_in(s,   i) { for (i = 1; i <= esn; i++) if (index(s, es[i]) > 0) return i; return 0 }
    # The same selectors with bracketing stripped and case folded — how the token reads
    # once it is prose rather than a mark. Used ONLY by the supersession detector below.
    function ebare_in(s,   i) { for (i = 1; i <= esn; i++) if (ebare[i] != "" && index(s, ebare[i]) > 0) return i; return 0 }
    # A mark is APPLIED rather than merely NAMED when it sits in the LABEL of a model
    # value line: a list item whose label ends at a colon, with the selector inside that
    # label. That is the shape agents/00-enrichment.md § Missing or blank profile requires
    # the mark on — "every value sourced this way" — and it is the same bulleted
    # label-colon-value shape the field limb binds to.
    #
    # The distinction is load-bearing and was forced by measurement, not anticipated.
    # Without it, prose that NAMES the token counts as a declaration, and the shipped
    # examples/data-architecture-demo — whose own body explains the token four times,
    # once of them under a reserved heading — stopped publishing. A corpus document that
    # documents the guard must not be refused by it.
    function applied_mark(raw,   t, c) {
      if (raw !~ /^[ \t]*[-*+][ \t]+/) return 0
      t = raw; sub(/^[ \t]*[-*+][ \t]+/, "", t)
      c = index(t, ":")
      if (c < 2) return 0
      return (esel_in(substr(t, 1, c)) > 0)
    }
    BEGIN {
      esn = split(ESEL,    es, " ");  ern = split(ERULE,   er, " ")
      efn = split(EFIELDS, ef, " ");  efr = split(EFRULES, ers, " ")
      for (i = 1; i <= esn; i++) { ebare[i] = tolower(es[i]); gsub(/[][]/, "", ebare[i]) }
      entries = 0; idx = 0; tp = 0; ei = 0; live = 0; tprecs = 0; sawmark = 0; supersede = 0
      premark = 0; orph = 0; mline = 0; cont = 0; cn = 0
    }
    # The raw text is inspected for a declared entry selector BEFORE any per-line
    # handling, so the orphaned-mark backstop in END sees marks the parse may fail to
    # resolve.
    #
    # mline carries that observation into the per-line rules below so each mark can be
    # ATTRIBUTED to a position rather than only counted file-wide. It is cleared first, on
    # every line, so it can never leak from the line above it.
    { mline = 0 }
    esel_in($0) { sawmark = 1; mline = 1 }
    # A supersession removes the provenance mark by design (agents/00-enrichment.md
    # § Missing or blank profile, "supersede, do not merge"). Recording that it happened is what separates a sanctioned
    # provenance change from the bad merge the same passage forbids; the shell limb below
    # verifies it is supported. It cannot key on the mark — a supersession is exactly the
    # state in which the mark is gone — so it keys on the DECLARED selector read as prose.
    tolower($0) ~ /supersed/ { if (ebare_in(tolower($0))) supersede = 1 }
    /^##[ \t]/ {
      head = $0; sub(/^##[ \t]+/, "", head)
      nm = clean(head)
      key = tolower(nm); gsub(/[^a-z0-9]/, "", key)
      # Every member of the declared reserved-key list, not one literal. Space-padded on
      # both sides so a key is matched whole and never as a substring of another.
      # A mark ON a reserved heading is a class declaration the reserved-key suppression
      # swallows. It can never resolve, because nothing under a reserved heading is ever
      # read as class — that is what reserving the key MEANS.
      cont = 0
      if (index(RESERVED, " " key " ") > 0) { live = 0; tp = 0; ei = 0; if (mline) orph++; next }   # structural section, not a person
      entries++; idx = entries; live = 1
      ei = esel_in(head); tp = (ei > 0)
      if (mline) emark[idx] = 1
      # The NAME record keeps the token rule as a property of the PARSE, not of the row:
      # an entry heading is a proper noun, and a proper noun is matched as a token
      # whatever match rule the row declares for the values beneath it.
      if (tp && stated(nm)) { printf "entry\tentry %d / Name\ttoken\t%s\n", idx, nm; tprecs++; erecs[idx]++ }
      next
    }
    # A deeper heading stays INSIDE the entry, so a mark on one belongs to that entry.
    # A heading cannot be a list item, so outside a live entry it is a mention.
    /^###/    { cont = 0; if (mline) { if (live == 1) emark[idx] = 1; else premark++ } next }
    /^#[ \t]/ { cont = 0; if (mline) premark++
                live = 0; tp = 0; ei = 0; next } # the file title ends any entry
    # An APPLIED mark on a line the parse never reads as class — outside any live entry,
    # which is to say under a reserved heading — is the same suppressed declaration a mark
    # on the reserved heading itself is, and can never resolve. A mark merely NAMED there
    # is a mention and joins the file-wide class below. This rule sits BEFORE the
    # live-entry rule so it can only see lines that rule will not handle.
    mline && live != 1 { if (applied_mark($0)) orph++; else premark++ }
    live == 1 {
      if (mline) emark[idx] = 1
      raw = $0
      lab = $0
      sub(/^[ \t]*[-*+][ \t]+/, "", lab)
      gsub(/\*\*/, "", lab)
      sub(/^[ \t]+/, "", lab)
      # ── the FIELD limb: every declared field selector scoped to this artifact ──
      fh = 0
      for (i = 1; i <= efn; i++) {
        if (field_hit(lab, ef[i])) {
          val = lab; sub(/^[^:]*:[ \t]*/, "", val); val = clean(val)
          if (stated(val)) printf "field\tentry %d / %s\t%s\t%s\n", idx, ef[i], rule_for(ers[i], val), val
          fh = 1
          # Arm the continuation limb below. A wrapped field value is the ONE shape where
          # the two limbs of this class behave differently, and the difference was an
          # under-block: see the limb note on that rule.
          cont = 1; csel = ef[i]; crule = ers[i]; cn = 0
          break
        }
      }
      if (fh) next
      # ── the ENTRY limb: a DENYLIST over the entry, not a field allowlist ───────
      # The declared selector is read at BOTH granularities and the two are a UNION. The
      # heading limb alone was the shipped defect: agents/00-enrichment.md § Missing or
      # blank profile, which requires the mark on "every value sourced this way" and names
      # mark-stripping as a KNOWN agent error which "silently strip[s] the key the
      # publication guard depends on" — the exact state in which a heading-only read
      # enumerates zero records for this limb and publishes.
      #
      # ORDERING IS LOAD-BEARING: the value-level selector is read off the RAW line,
      # before clean() runs. clean() deletes every bracketed provenance mark as metadata,
      # so a selector consulted after it has already been erased.
      vi = esel_in(raw)
      if (tp || vi > 0) {
        val = tp_value(lab, raw)
        if (stated(val)) {
          # Membership and matchability are still one decision — but both halves now come
          # from the row that put this value in class, not from a literal here. The rule
          # keys off the VALUE and never off a field label: the label shape of an
          # entry-limb value is precisely what the corpus does not specify.
          ri = (vi > 0 ? vi : ei); if (ri < 1) ri = 1
          printf "entry\tentry %d / field %d\t%s\t%s\n", idx, ++fno[idx], \
                 rule_for(er[ri], val), val
          tprecs++; erecs[idx]++
        }
        cont = 0
        next
      }
      # ── the FIELD limb, CONTINUED: the later lines of a wrapped value ────────
      # THE TWO LIMBS OF THIS CLASS TREAT A WRAPPED VALUE DIFFERENTLY, and until now only
      # one of them was right. On the ENTRY limb every line of a marked entry becomes its
      # own record, so a wrapped value is matchable line by line. On the FIELD limb the
      # value was whatever followed the colon ON THE FIRST LINE, and the continuation
      # matched no field label, sat under no marked entry, and fell through to nothing —
      # so a render carrying ONLY the continuation half of a wrapped `Passport:` published,
      # while the first line and the whole value both aborted. Measured end to end.
      #
      # That is an under-block on the very member the class was narrowed to, so it is
      # raised rather than documented. Each continuation line becomes a SIBLING record
      # under the same declared rule — entry-limb parity, and the shape already shipped
      # and tested over there. It is purely additive: no existing record changes, so no
      # current verdict can flip, and the only new verdicts are aborts on content that
      # previously published.
      #
      # A continuation is an INDENTED, non-blank line that opens no new list item and no
      # heading. The contiguity is the whole predicate — a blank line, a new bullet, a new
      # field or a new entry all end the value, and each clears the flag below.
      if (cont && raw ~ /^[ \t]+[^ \t]/ && raw !~ /^[ \t]*[-*+][ \t]/ \
                && raw !~ /^[ \t]*[0-9]+[.)][ \t]/ && raw !~ /^[ \t]*#/) {
        val = clean(lab)
        if (stated(val)) printf "field\tentry %d / %s cont %d\t%s\t%s\n", idx, csel, ++cn, \
                                rule_for(crule, val), val
        next
      }
      cont = 0
    }
    END {
      if (entries == 0) exit 3
      # ORPHANED-MARK BACKSTOP, PER MARK. The file carries the non-publication key but the
      # parse resolved it to nothing. That is not an empty class — it is the parse failing
      # on a file that says outright it has third-party content, which is the silent
      # fail-open this guard exists to refuse. Absence is not zero; an unresolved PRESENCE
      # is not zero either.
      #
      # The check used to ask whether ANYTHING parsed: `sawmark && tprecs == 0`. tprecs is
      # a FILE-WIDE counter, so one entry producing one record absolved every other mark in
      # the file — an orphaned mark was swallowed the moment any unrelated entry parsed.
      # test-publish-guard.sh L11b measured that and pinned it as the shipped behaviour.
      # The question is now asked per mark, in one sentence:
      #
      #   a mark resolves when the entry it sits in produced a class record; a mark sitting
      #   in NO entry — on a reserved heading, under one, or after the file title past the
      #   first entry — resolves never; and a mark in the file PREAMBLE, before any entry
      #   exists to sit in, resolves when the file produced a class record.
      #
      # The preamble clause is the old rule, unchanged, applied to the one class of mark it
      # was ever right for: prose above the first entry describes the file rather than
      # declaring an entry, and the shipped examples/archived-trip-demo carries exactly
      # that — a summary table naming the mark three times above the entries it describes.
      # Every other clause is strictly stronger than what it replaces, so nothing that
      # aborted before publishes now: when tprecs is 0 every erecs is 0 too, so any mark in
      # any class still orphans.
      for (k in emark) if (erecs[k] + 0 == 0) orph++
      if (premark > 0 && tprecs == 0) orph++
      if (orph > 0) exit 4
      if (supersede) exit 5
    }
'

# The closed need-category enum (agents/00-enrichment.md § Where the source files come
# from) plus the schema words a
# need line is written with. This is SCHEMA vocabulary — it is not a list of names and it
# is not _GUARD_STOP, which is normalization vocabulary shared by all three match rules.
# Kept separate and used in ONE place: deciding that a value made only of these states no
# traveler fact. Extending it narrows the class, so it stays exactly the documented enum.
_GUARD_NEED_ENUM=' need needs category categories heat mobility dietary health '\
'rest budget cap timing sensory other specific '

# The RESERVED KEYS — the normalized keys of `## ` headings that the derived model's own
# shape defines as a STRUCTURAL SECTION rather than a person. Declared in the corpus at
# reference/data-model.md § *Reserved keys*, which is where a slice adding a structural
# section adds its key.
#
# HELD HERE RATHER THAN READ FROM THERE, and the asymmetry stated below the declaration
# block is exactly why. Reserving a key SUPPRESSES a heading from the entry and field
# limbs — it REMOVES values from the guarded set — so this is a NARROWING control, and a
# narrowing control read from a document is a fail-open surface: a corpus edit could widen
# the suppression without passing a diff of this script. Membership rows are declared
# because they widen; these are held because they narrow. Same rule, opposite direction.
#
# The list carries TWO members and carried one until this release. The second, the
# derived model's desire-overlap section, was counted as a person, and the consequence
# was not confined to the entry limb: `entries` is the operand of the END block's
# `entries == 0` fail-closed sentinel, so a structural section counted as a person is a
# phantom entry that keeps that sentinel from firing — a model drifted to carry no
# recognisable person parsed as a clean EMPTY class and published. Both directions are
# pinned by scripts/test-publish-guard.sh: L11c asserts the sentinel now fires, and L11d
# measures what the suppression costs under the second heading.
#
# Space-padded, and matched space-padded, so `overlap` never matches `desireoverlap` —
# the same containment rule _GUARD_NEED_ENUM is read with.
_GUARD_RESERVED_KEYS=' updatesignals desireoverlap '

# ═════════════════════════════════════════════════════════════════════════════
# THE PUBLISHABILITY DECLARATION — where the class lives now
# ═════════════════════════════════════════════════════════════════════════════
# Class MEMBERSHIP no longer lives in this file. It is declared in the corpus, in a
# named fenced block, and read from there. This script holds no copy of any row of
# it — that separation is the one-home property test-publish-guard.sh case L8
# asserts on every push, in both directions: the class source and the predicate must
# each hold ZERO declared selectors while the declaration holds all of them.
#
# What moved and what did NOT, because the asymmetry is the safety property:
# membership is a WIDENING control — a new row ADDS values to the guarded set — so it
# is declared. _GUARD_NEED_ENUM, _GUARD_STOP and tp_value()'s non-member list are
# NARROWING controls: extending any of them REMOVES values from the guarded set. They
# stay here, in code, behind a diff. "Finish the job by moving the rest of the class
# constants out" reads like tidying and is a fail-open change.
_GUARD_REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# A plain assignment, and the two things it deliberately is not:
#   • NOT ${_GUARD_DECLARATION:-...}. An environment-defaulted path on a fail-closed
#     control is a fail-open surface — a caller could point the guard at a declaration
#     with fewer rows and narrow the class from outside the repository. This assignment
#     overwrites whatever it inherits, so a subprocess invocation cannot redirect it.
#   • NOT readonly. test-publish-guard.sh SOURCES this file and re-points the variable
#     inside its own process, which is how L9a/L9b/L10 prove the guard's verdict really
#     does follow the declaration rather than merely being described as following it.
# _GUARD_DATA_ROOT — the OPERATOR DATA root, which is a different thing from the engine
# root above and is the whole reason this variable exists. `_GUARD_REPO_ROOT` is derived
# from BASH_SOURCE and locates this engine's own assets — correctly, because the
# declaration below IS an engine asset and must follow the script wherever it is
# installed. The person store is not: it is operator data that lives wherever the
# operator keeps it, and after an install the engine's own `people/` is a record-free
# skeleton of one tracked README. Resolving step 2 of the store-root rule against the
# engine therefore returns RESOLVED on the directory and UNDETERMINED on every record,
# which is the outcome the RESIDUAL note in _guard_match's header states as
# "UNDETERMINED aborts every publish of that trip forever".
#
# It defaults to the engine root, so a run that passes no flag behaves exactly as it did
# before this seam existed, and it is set ONLY by an explicit `--data-root` argument —
# NEVER from the environment, for the reason stated two blocks above about the
# declaration: an environment-defaulted path on a fail-closed control is a fail-open
# surface, and a caller could point this guard at a store with fewer records and narrow
# the class from outside the repository. An argument is visible in the invocation the
# grant admits; an inherited variable is not.
#
# The store is not its only consumer. list roots its scan here, and resolve_trip_dir, beside
# the parser below, roots a relative <trip-dir> — each ONLY when the flag was given, never on
# the engine-root default above.
#
# The flag is `--data-root` and deliberately NOT `--root`. This script has TWO roots to
# name and they diverge the moment the engine is installed — a `--root` here would read as
# "the root of everything this script uses" and is exactly the invitation to point the
# declaration at operator-supplied ground.
#
# This block once read that validate-artifacts.sh "has one root to name" and so could
# spell its equivalent `--root`. That was wrong, and the error was this seam's own: that
# script also has two — a corpus root (reference/data-architecture.md, reference/schemas/)
# and a population root — and the single `--root` conflated them, so pointing it at an
# operator data home aimed the corpus at a directory holding none. It now carries the same
# `--data-root` seam, spelled and validated the same way, and the reasoning above is the
# reasoning for both.
_GUARD_DATA_ROOT="$_GUARD_REPO_ROOT"
_GUARD_DATA_ROOT_EXPLICIT=0
_GUARD_DECLARATION="$_GUARD_REPO_ROOT/reference/data-architecture.md"
_GUARD_DECL_FENCE='publish-contract-values'
_GUARD_DECL_HEADING='### 5.6 The declaration'
_GUARD_DECL_ARTIFACT_MODEL='outputs/traveler-model.md'
_GUARD_DECL_ARTIFACT_PROFILE='travelers/<traveler>.md'
_GUARD_DECL_ARTIFACT_PERSON='people/<person>.md'
_GUARD_DECL_ARTIFACT_DOCS='outputs/traveler-documents.md'
# The group-only component declaration (#2155): the fence under its own heading in the site spec, read by
# _group_only_rows, and the status its refusal exits with. Plain assignments, never environment-defaulted,
# for the reason stated above for _GUARD_DECLARATION: a fail-closed control whose declaration a caller could
# re-point is a fail-open surface. test-publish-guard.sh re-points the path inside its own process, which is
# how L18e proves the reader fails closed.
_GROUP_ONLY_SPEC="$_GUARD_REPO_ROOT/reference/site-layout-spec.md"
_GROUP_ONLY_FENCE='group-only-components'
_GROUP_ONLY_HEADING='### Group-only components'
_EXIT_GROUP_ONLY=3
# The files the site build reads (#2156): the `bound` rows of the site spec's § 9.1 fence, read by
# _build_source_rows. The heading is copied byte for byte, because fence_block matches it exactly. Plain
# assignments for the same reason as the declaration's; the suite re-points the path inside its own process.
_BUILD_SOURCES_SPEC="$_GUARD_REPO_ROOT/reference/site-layout-spec.md"
_BUILD_SOURCES_FENCE='publish-contract-artifacts'
_BUILD_SOURCES_HEADING='### 9.1 Single-source authority — which artifact owns which element'

# The reference grammar the walk below resolves against. Consumed from
# reference/data-model.md § Composition and reference/schemas/traveler-profile.md; declared
# NOWHERE ELSE in this file, so this is a consumption of that grammar and not a second home
# for it.
#
# THESE STAY IN CODE, and it is the same asymmetry stated above rather than a second rule.
# Every constant here is a NARROWING control: mistyping the reference key, the merge key or
# the surrogate pattern makes a bearer read as NOT-REFERENCING, and a record that is never
# resolved is a record whose values are never guarded. Getting one wrong REMOVES files from
# the walk, silently, in the fail-open direction. The store directory name is the same shape
# — a wrong name resolves no store, and with no bearer key present that is indistinguishable
# from a trip that references nothing. A reader who moves these into the fence to "finish
# the job" weakens the control while appearing to complete it, exactly as the paragraph
# above says of _GUARD_NEED_ENUM.
#
# The surrogate pattern is a shell glob, matched with `case`, and its class is spelled out
# rather than written `[0-9a-f]`: a range in a bracket expression is resolved by the
# locale's collation order, and this control must not vary with LC_COLLATE.
_GUARD_REF_KEY='person'
_GUARD_MERGE_KEY='merged-into'
_GUARD_PERSON_STORE='people'
_GUARD_PERSON_KEY_GLOB='psn-[0-9abcdef][0-9abcdef][0-9abcdef][0-9abcdef]'

# Lines of the first fenced block carrying <info> inside the section headed <heading>.
# Emitted verbatim — nothing is trimmed here, because the row parse below owns that.
#
# Lifted from scripts/test-trip-resolution-contract.sh, the repository's only fenced-
# block reader, already executed by trip-resolution-contract.yml on every push to every
# branch. Pure bash, no external dependency: a fail-closed control standing in front of
# an irreversible action must not acquire a parser to do its job.
#
# ONE adaptation from the source, and it is measured rather than stylistic: this file
# runs under `set -e` and that one does not. A `while` whose last executed body command
# is a failing `&&` list returns 1, and `x="$(fence_block ...)"` would then abort the
# whole script. The explicit `return 0` is what makes the lift safe here; the algorithm
# is otherwise unchanged, byte for byte.
fence_block() {  # <file> <info> <heading>
  local f="$1" info="$2" heading="$3"
  local in_sec=0 in_fence=0 line
  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$in_sec" -eq 0 ]; then
      [ "$line" = "$heading" ] && in_sec=1
      continue
    fi
    if [ "$in_fence" -eq 1 ]; then
      [ "$line" = '```' ] && break
      printf '%s\n' "$line"
      continue
    fi
    # Outside a fence, the next heading of level 1-3 ends the section.
    case "$line" in
      '# '*|'## '*|'### '*) break ;;
    esac
    [ "$line" = '```'"$info" ] && in_fence=1
  done < "$f"
  return 0
}

# The declaration's rows, normalized: one row per line as
#   <limb> <selector> <artifact-scope> <rule>
# Comment rows (first non-blank character `#`) and blank rows are dropped, and a row
# that does not carry exactly four fields is dropped rather than half-read — a
# malformed row that silently contributed three fields would be a class definition
# nobody wrote. Dropping every malformed row is what makes "zero rows" reachable, and
# zero rows is UNDETERMINED at the call site below, never an empty class.
_guard_declared_rows() {
  [ -f "$_GUARD_DECLARATION" ] && [ -r "$_GUARD_DECLARATION" ] || return 0
  fence_block "$_GUARD_DECLARATION" "$_GUARD_DECL_FENCE" "$_GUARD_DECL_HEADING" \
    | awk 'NF == 4 && $1 !~ /^#/ { print $1, $2, $3, $4 }'
  return 0
}

# Every row the declaration OFFERS: non-blank and non-comment, whatever its shape.
# _guard_declared_rows keeps only the well-formed four-field rows, so a difference
# between the two counts is a row the reader silently DROPPED — and a dropped row
# narrows the guarded class without narrowing anything the suite can observe.
_guard_declared_candidates() {
  [ -f "$_GUARD_DECLARATION" ] && [ -r "$_GUARD_DECLARATION" ] || return 0
  fence_block "$_GUARD_DECLARATION" "$_GUARD_DECL_FENCE" "$_GUARD_DECL_HEADING" \
    | awk 'NF > 0 && $1 !~ /^#/ { c++ } END { print c + 0 }'
  return 0
}

# Every selector the declaration names, one per line, de-duplicated in first-seen order.
# This is the probe surface case L8 runs against both function bodies; it is defined
# here, beside the declaration it reads, so the suite holds no copy of the fence name,
# the heading or the path either.
_guard_declared_selectors() {
  _guard_declared_rows | awk '!seen[$2]++ { print $2 }'
  return 0
}

# The selectors of one limb, scoped to one artifact class, space-joined; and the rules
# that travel with them, space-joined in the same order. Two accessors rather than one
# parsed structure, because awk receives them as parallel -v strings and a selector can
# contain no whitespace by the declaration's own column grammar.
_guard_limb_selectors() { # <limb> <artifact-scope>
  _guard_declared_rows | awk -v L="$1" -v A="$2" '$1 == L && $3 == A { printf "%s%s", (n++ ? " " : ""), $2 }'
  return 0
}
_guard_limb_rules() { # <limb> <artifact-scope>
  _guard_declared_rows | awk -v L="$1" -v A="$2" '$1 == L && $3 == A { printf "%s%s", (n++ ? " " : ""), $4 }'
  return 0
}

# Every occurrence of <key> in a file's LEADING frontmatter block, one value per line.
# Four properties, and each of them is the specification rather than an implementation
# detail:
#
#   1. LEADING BLOCK ONLY. `inb` is set only when line 1 is `---`, so a `---` appearing
#      later in the body is never entered. A file with NO frontmatter emits NOTHING, which
#      is the NOT-REFERENCING disposition — and that is the pre-existing and permanent
#      state of every traveler file written before the person store existed
#      (reference/schemas/traveler-profile.md: the reference field is permanently optional
#      and no upgrade pass will ever add it).
#   2. ONE LINE PER OCCURRENCE, never "last one wins". The caller counts and refuses more
#      than one, so the single-valuedness rule is ENFORCED here rather than restated.
#   3. index() == 1 rather than a regex, for the same reason field_hit is index-based: a
#      key is corpus text and must not silently become a pattern. It also makes the match
#      exact rather than prefixed — `person:` does not match a `personal:` line.
#   4. An explicit `return 0`, the same `set -e` adaptation fence_block documents above.
# Both checks reach it through _guard_source_key (below), which first rules out a file whose key it would not see.
_guard_frontmatter_key() { # <file> <key> -> one line per occurrence
  awk -v K="$2" '
    NR == 1  { if ($0 != "---") exit 0; inb = 1; next }
    inb && $0 == "---" { exit 0 }
    inb && index($0, K ":") == 1 {
      v = substr($0, length(K) + 2); sub(/^[ \t]+/, "", v); sub(/[ \t]+$/, "", v); print v
    }
  ' "$1"
  return 0
}

# ── ONE READ OF A VALUE SOURCE (#2408) ───────────────────────────────────────
# The page guard (nonpublishable_values) and the source check (_field_class_values, _build_source_hits) take the
# class from the same files: the derived model, the documents file, the traveller files and the person records those name. What they
# share of that read is defined here, once, so a shape one of them reads the other reads too.
#
# _GUARD_LABEL_AWK — how a line is read as a label. Run under LC_ALL=C: every multibyte character is named by its
# UTF-8 bytes in octal, so the read is byte-exact on every host and awk.
#   fold(s)         the folding the source check states. Each class is generated from the Unicode 17.0 database
#                   and grouped by leading bytes: category Cf (U+00AD, U+0600–U+0605, U+061C, U+06DD, U+070F,
#                   U+0890–U+0891, U+08E2, U+180E, U+200B–U+200F, U+202A–U+202E, U+2060–U+2064, U+2066–U+206F,
#                   U+FEFF, U+FFF9–U+FFFB, U+110BD, U+110CD, U+13430–U+1343F, U+1BCA0–U+1BCA3,
#                   U+1D173–U+1D17A, U+E0001, U+E0020–U+E007F) and property Default_Ignorable_Code_Point less Cf
#                   (U+034F, U+115F–U+1160, U+17B4–U+17B5, U+180B–U+180D, U+180F, U+2065, U+3164, U+FE00–U+FE0F,
#                   U+FFA0, U+FFF0–U+FFF8, U+E0000, U+E0002–U+E001F, U+E0080–U+E0FFF) dropped, a code point a
#                   later version adds to either being outside them; category Zs bar U+0020 (U+00A0, U+1680,
#                   U+2000–U+200A, U+202F, U+205F, U+3000) read as a space; the colon set read as `:`; a
#                   backslash before a colon stripped; full-width and Arabic-Indic digits read as ASCII digits.
#   label_of(s)     the folded line with every leading list marker, task box, blockquote marker and heading
#                   marker taken off, in any order, and all emphasis: how a bound line and a value-source line
#                   are both read for a label.
#   narrow_label(s) the line as the value parses strip it: one `-`, `*` or `+` bullet, and every `**`.
#   after_colon(s)  what follows the first colon of the line as written, the emphasis around it taken off.
_GUARD_LABEL_AWK='
    function fold(s,   k) {
      if (!(10 in FWD)) {
        split("\357\274\220 \357\274\221 \357\274\222 \357\274\223 \357\274\224 \357\274\225 \357\274\226 \357\274\227 \357\274\230 \357\274\231", FWD, " ")
        split("\331\240 \331\241 \331\242 \331\243 \331\244 \331\245 \331\246 \331\247 \331\250 \331\251", AID, " ")
      }
      gsub(/'"$_GUARD_CF_OCTAL"'/, "", s)
      gsub(/'"$_GUARD_DI_OCTAL"'/, "", s)
      gsub(/\302\240|\341\232\200|\342\200[\200-\212\257]|\342\201\237|\343\200\200/, " ", s)
      gsub(/\313\220|\326\211|\327\203|\342\210\266|\352\236\211|\357\270\223|\357\271\225|\357\274\232/, ":", s)
      gsub(/\\:/, ":", s)
      for (k = 1; k <= 10; k++) { gsub(FWD[k], k - 1, s); gsub(AID[k], k - 1, s) }
      return s
    }
    function label_of(s,   was) {
      s = fold(s)
      do {
        was = s
        sub(/^[ \t]*(>[ \t]*)*/, "", s)
        sub(/^#+[ \t]+/, "", s)
        sub(/^([-*+]|[0-9]+[.)])[ \t]+/, "", s)
        sub(/^\[[ xX]\][ \t]+/, "", s)
      } while (s != was)
      gsub(/[*_]/, "", s)
      sub(/^[ \t]+/, "", s)
      return s
    }
    function narrow_label(s) {
      sub(/^[ \t]*[-*+][ \t]+/, "", s); gsub(/\*\*/, "", s); sub(/^[ \t]+/, "", s)
      return s
    }
    function after_colon(s) {
      if (!match(s, /:|\313\220|\326\211|\327\203|\342\210\266|\352\236\211|\357\270\223|\357\271\225|\357\274\232/)) return ""
      s = substr(s, RSTART + RLENGTH)
      sub(/^[ \t]*[*_]+/, "", s); sub(/[*_]+[ \t]*$/, "", s)
      return s
    }
'

# _guard_label_lines <file> <selectors, space-joined> -> the file as its value parses read it: a leading UTF-8
# byte-order mark and trailing carriage returns removed, and, beside each line that is a declared label to
# label_of and not to narrow_label, that field again in the parses' own form, `- <selector>: <value>`. So the
# parses and field_hit read the wide grammar unchanged. The line itself is kept, so no record it already gave is
# lost; the added line follows it, so a wrapped value still continues, save at a heading, which it goes ahead of,
# because a `#` heading ends the model entry the field belongs to.
_guard_label_lines() { # <file> <selectors, space-joined>
  LC_ALL=C awk -v SELS="$2" "$_GUARD_AWK_HELPERS$_GUARD_LABEL_AWK"'
    BEGIN { n = split(SELS, S, " ") }
    {
      if (NR == 1) sub(/^\357\273\277/, "")
      sub(/\r+$/, "")
      plain = narrow_label($0); lab = label_of($0); added = ""
      for (i = 1; i <= n; i++) {
        if (field_hit(plain, S[i])) break
        if (field_hit(lab, S[i])) { added = "- " S[i] ":" after_colon($0); break }
      }
      if (added != "" && /^#/) print added
      print
      if (added != "" && !/^#/) print added
    }' "$1"
}

# _guard_source_bytes <file> — 0 when a file's lines can be read as text; 1 when it cannot be opened, opens with a
# UTF-16 or UTF-32 byte-order mark, or holds a NUL byte or a carriage return not followed by a line feed, which
# every reader here would take for part of one line though a Markdown renderer ends a line there. Decided by the
# bytes, so no host's awk moves it. Applied to every bound file and to every value source the source check reads,
# and to every file either check reads a reference from.
_guard_source_bytes() { # <file>
  LC_ALL=C perl -e 'open(my $f, "<:raw", $ARGV[0]) or exit 1; local $/; my $t = <$f>; defined $t or $t = "";
    exit(($t =~ /\A(?:\xFF\xFE|\xFE\xFF|\x00\x00\xFE\xFF)/ or index($t, "\0") >= 0 or $t =~ /\r(?!\n)/) ? 1 : 0)' "$1"
}

# _guard_source_key <file> <key> -> every value of a reference key, one per line, as _guard_frontmatter_key reads
# them, once the file is known to hide none.
#   0  read; an empty output is a file that carries no such key
#   1  the file fails _guard_source_bytes, or could not be read
#   2  the front-matter check failed: the key might be written where the reader does not see it. The number of the
#      first line that failed is printed in place of a value.
# The file is read with a leading UTF-8 byte-order mark and trailing carriage returns removed, and a line that is
# `---` followed only by spaces or tabs read as `---`, so a file saved with any of these resolves as its plain
# twin does. THE FRONT-MATTER CHECK. Front matter opening on the first line passes when every line up to the next
# `---`, or to the end where none closes it, is blank (spaces or tabs only), a comment (spaces or tabs, then `#`),
# or a plain key line — at column 0 a letter, digit or `_`, then letters, digits, `_`, `.` or `-`, then a colon
# followed by a space, a tab or the line's end — and none holds U+0085, U+2028 or U+2029, which a YAML 1.1 reader
# takes as line breaks. On such lines the top-level keys are exactly the literal keys, and the reader reads every
# one. A `...` line is not a closer, so it fails; the body, after a closer that is exactly `---`, is not read. Any
# other file has no front matter on its first line, a version-0 file (reference/data-architecture.md § 7.2), and is
# read whole. So is the body below a closer that spaces or tabs follow (#2408): another reader may not take that
# line for a closer, and then a reference below it is front matter still. In both, a line fails when it holds a
# minted person id — P, the shape _GUARD_PERSON_KEY_GLOB names, read as a pattern, every character of which is a
# literal or a bracket expression — or when it opens with the key, indented or quoted, and carries a value on it
# (rule (b)); and where that value is empty, the next line that is neither blank nor a comment fails if it is
# indented or a sequence entry. The key is matched by index(), never as a pattern.
_guard_source_key() { # <file> <key>
  local sk_out sk_rc
  _guard_source_bytes "$1" || return 1
  sk_out="$(LC_ALL=C awk -v K="$2" -v P="$_GUARD_PERSON_KEY_GLOB" '
    function keyed(s,  r) {
      sub(/^[ \t]+/, "", s); sub(/^["\047]/, "", s)
      if (index(s, K) != 1) return 0
      r = substr(s, length(K) + 1); sub(/^["\047]/, "", r); sub(/^[ \t]+/, "", r)
      return (substr(r, 1, 1) == ":")
    }
    function fail() { if (!bad) bad = NR }
    { if (NR == 1) sub(/^\357\273\277/, ""); sub(/\r+$/, ""); spaced = sub(/^---[ \t]+$/, "---"); L[NR] = $0 }
    NR == 1 { if ($0 == "---") { fm = 1; next }; v0 = 1 }
    fm && $0 == "---" { fm = 0; v0 = spaced; next }
    fm && /\302\205|\342\200\250|\342\200\251/ { fail() }
    fm && !(/^[ \t]*$/ || /^[ \t]*#/ || /^[A-Za-z0-9_][A-Za-z0-9_.-]*:([ \t]|$)/) { fail() }
    v0 && $0 ~ P { fail() }
    /^[ \t]*$/ || /^[ \t]*#/ { next }
    pend { if (/^[ \t]/ || /^-[ \t]/ || $0 == "-") fail(); pend = 0 }
    v0 && keyed($0) { if (substr($0, index($0, ":") + 1) ~ /^[ \t]*$/) pend = 1; else fail() }
    END { if (bad) { print bad; exit 3 }; for (i = 1; i <= NR; i++) print L[i] }' "$1")" && sk_rc=0 || sk_rc=$?
  case "$sk_rc" in
    0) _guard_frontmatter_key - "$2" <<<"$sk_out" ;;
    3) printf '%s' "$sk_out"; return 2 ;;
    *) return 1 ;;
  esac
}

# _guard_closer_steps -> what to do about a closing `---` that spaces or tabs follow, for the two messages that may
# be about one. _guard_source_key stops at the first line that fails, so a reference below that line is not named.
# With the spaces taken off, nothing below the `---` is read, and that reference would go unread by both checks. So
# the move comes first, and the spaces come off only for a line that is plain text. The id has to stand alone: one
# in quotes or brackets, or with a comment after it, is no minted id, so the source check names it on its pass line
# and does not read that person's record. That is why these steps, and the stop message itself, say how to write it.
_guard_closer_steps() {
  printf '%s' "do these two things in this order. First, look through everything below that --- for a $_GUARD_REF_KEY: or $_GUARD_MERGE_KEY: line that points at a person record, however it is written, and move each one above that ---, with its value if that is on the next line. Write it there as a plain key: value line, with the id alone after the colon, without quotes, brackets or a comment. Keep one such line in a file. Second, and only if the line named here is plain text, take the space or the tab off that ---."
}

nonpublishable_values() { # <trip_dir> [site_html]
  local trip_dir="${1:-}" site_html="${2:-}" model out rc zprobe zout zn
  local model_epoch profile_epoch render_epoch pf pout prc had_profiles=0
  local decl_rows decl_n decl_cand decl_eval esel erule mfields mrules pfields prules
  local rfields rrules rout rrc recs="" rtab refs rkey rstore rfile rmerge rtarget rhop krc record_epoch
  local mtext ptext rtext pidx=0 dfile dfields drules dtext dout
  local zprobe zout zn
  if [ -z "$trip_dir" ]; then
    warn "guard: the non-publishable class needs a trip dir and none was given"; return 2
  fi

  # ── the SIXTH fail-closed path: the declaration itself ─────────────────────
  # Five UNDETERMINED paths below are properties of the artifact parse and the
  # freshness gate, and the re-key touches none of them. This one is new, and it is
  # stated here rather than discovered: a guard that cannot read its own class
  # definition has not measured an empty class, it has failed to measure. Falling
  # through to an empty record set would put the fail-open this guard refuses one
  # layer up, at the declaration instead of at the artifact.
  decl_rows="$(_guard_declared_rows)"
  decl_n="$(printf '%s' "$decl_rows" | awk 'NF { c++ } END { print c + 0 }')"
  if [ "$decl_n" -eq 0 ]; then
    warn "guard: the publishability declaration at $_GUARD_DECLARATION could not be read or yielded no rows — the class is UNDETERMINED, not empty"; return 2
  fi
  # The same path, for a PARTIAL read. The reader keeps four-field rows and drops the
  # rest, so a declaration that parses in part yields a class that is narrower than the
  # one declared — silently, and with the aggregate test above still satisfied. That is
  # the same fail-open this block refuses, one row down instead of one layer up.
  decl_cand="$(_guard_declared_candidates)"
  if [ "${decl_cand:-0}" -ne "$decl_n" ]; then
    warn "guard: the publishability declaration at $_GUARD_DECLARATION offers ${decl_cand:-0} rows but only $decl_n parse as four whitespace-separated fields — a partial read is UNDETERMINED, not a narrower class"; return 2
  fi
  # And the same path once more, for a row that PARSES but is never QUERIED. This
  # evaluator asks exactly five (limb, artifact-scope) questions; a row naming any
  # other pair is well-formed, accepted, selected by nothing, and observed by nobody —
  # so it reads as a member of the class while guarding none of it. That is the shape
  # fail-open above, one column over: there the row is dropped by the reader, here it
  # survives the reader and dies at the query. § 5.6 advertises both columns as open
  # domains, so a row outside the queried set is the documented extension path, not a
  # hypothetical.
  decl_eval="$(awk -v m="$_GUARD_DECL_ARTIFACT_MODEL" -v p="$_GUARD_DECL_ARTIFACT_PROFILE" \
                   -v r="$_GUARD_DECL_ARTIFACT_PERSON" -v d="$_GUARD_DECL_ARTIFACT_DOCS" '
      ($1 == "entry" && $3 == m) || ($1 == "field" && $3 == m) || ($1 == "field" && $3 == p) ||
      ($1 == "field" && $3 == r) || ($1 == "field" && $3 == d) { c++ }
      END { print c + 0 }' <<<"$decl_rows")"
  if [ "${decl_eval:-0}" -ne "$decl_n" ]; then
    warn "guard: the publishability declaration at $_GUARD_DECLARATION parses $decl_n rows but this guard evaluates only ${decl_eval:-0} of them — a row naming a limb or artifact-scope the guard never queries guards nothing, and a class that silently guards less than it declares is UNDETERMINED"; return 2
  fi
  esel="$(_guard_limb_selectors entry "$_GUARD_DECL_ARTIFACT_MODEL")"
  erule="$(_guard_limb_rules     entry "$_GUARD_DECL_ARTIFACT_MODEL")"
  mfields="$(_guard_limb_selectors field "$_GUARD_DECL_ARTIFACT_MODEL")"
  mrules="$(_guard_limb_rules     field "$_GUARD_DECL_ARTIFACT_MODEL")"
  pfields="$(_guard_limb_selectors field "$_GUARD_DECL_ARTIFACT_PROFILE")"
  prules="$(_guard_limb_rules     field "$_GUARD_DECL_ARTIFACT_PROFILE")"
  rfields="$(_guard_limb_selectors field "$_GUARD_DECL_ARTIFACT_PERSON")"
  rrules="$(_guard_limb_rules     field "$_GUARD_DECL_ARTIFACT_PERSON")"
  dfields="$(_guard_limb_selectors field "$_GUARD_DECL_ARTIFACT_DOCS")"
  drules="$(_guard_limb_rules     field "$_GUARD_DECL_ARTIFACT_DOCS")"

  model="$trip_dir/outputs/traveler-model.md"
  if [ ! -e "$model" ]; then
    warn "guard: $model is absent — the non-publishable class cannot be determined"; return 2
  fi
  if [ ! -f "$model" ] || [ ! -r "$model" ]; then
    warn "guard: $model is not a readable regular file — the class cannot be determined"; return 2
  fi
  if [ ! -s "$model" ]; then
    warn "guard: $model is empty — an empty read is not an empty class"; return 2
  fi

  # ── freshness gate (CD-3) ──────────────────────────────────────────────────
  # _epoch_of_file / _is_stale are this file's own staleness idiom — cmd_list already
  # flags a locally-rebuilt site against its deployment with them. A probe over the guard
  # block for that idiom returned 0 while the same probe over the whole file returned 11,
  # so the guard was the one consumer of a derived artifact that never asked how old it
  # was. Ties do not fire: _is_stale is a strict >, and mtime granularity is one second.
  model_epoch="$(_epoch_of_file "$model")"
  if [ -z "$model_epoch" ]; then
    warn "guard: the mtime of $model could not be read — its freshness is undetermined, and an undetermined result is never a pass"; return 2
  fi
  if [ -d "$trip_dir/travelers" ]; then
    for pf in "$trip_dir"/travelers/*.md; do
      [ -e "$pf" ] || continue
      had_profiles=1; pidx=$((pidx + 1))
      if [ ! -f "$pf" ] || [ ! -r "$pf" ]; then
        warn "guard: a per-traveler profile is not a readable regular file — the class cannot be determined"; return 2
      fi
      profile_epoch="$(_epoch_of_file "$pf")"
      if [ -z "$profile_epoch" ]; then
        warn "guard: a per-traveler profile's mtime could not be read — freshness undetermined"; return 2
      fi
      if _is_stale "$profile_epoch" "$model_epoch"; then
        warn "guard: a per-traveler profile is newer than $model — the [DERIVED] projection has not absorbed it, so the class is UNDETERMINED, not empty"; return 2
      fi

      # ── the transitive half of the freshness gate (CD-4) ────────────────────
      # The gate above compares the projection against the sources INSIDE this trip. A
      # referenced person record is a durable source OUTSIDE it: a passport edited only in
      # the library leaves every file under this trip untouched, so every comparison above
      # reads fresh while the projection is behind its actual source set. Widening the
      # SOURCE SET of a block that already exists — never a new blocking predicate, and
      # never during trip resolution: this runs from cmd_publish, after resolution has
      # already returned.
      #
      # The walk is a TWO-STEP KEY LOOKUP, not a graph traversal, and every bound below is
      # structural rather than defensive:
      #   • resolution is by key, never a directory scan, so an unbounded store cannot
      #     produce an unbounded walk;
      #   • the chain grammar has depth 1 — a second merge hop is MALFORMED — so a cycle
      #     A->B->A is refused at the third-edge branch and NO VISITED-SET IS NEEDED. The
      #     absence of a cycle guard is a consequence of the grammar; do not "fix" it;
      #   • every branch either continues the loop or returns 2. No branch here returns 0,
      #     which is the one-line proof that no ordering of the source set can turn an
      #     UNDETERMINED verdict into a clean one.
      #   • THE READ IS THE SOURCE CHECK'S (_guard_source_key), so a profile whose reference
      #     might go unread is UNDETERMINED here as it is there, never a profile with none.
      refs="$(_guard_source_key "$pf" "$_GUARD_REF_KEY")" && krc=0 || krc=$?
      case "$krc" in
        0) ;;
        2) warn "guard: per-traveler profile $pidx, in name order, might hold a '$_GUARD_REF_KEY:' reference this guard cannot read (line ${refs:-?}) — it cannot be ruled out, so the class is UNDETERMINED, not empty"; return 2 ;;
        *) warn "guard: per-traveler profile $pidx, in name order, cannot be read as UTF-8 text with LF or CRLF line endings — the class is UNDETERMINED, not empty"; return 2 ;;
      esac
      # NOT-REFERENCING / TOMBSTONED: NO STORE READ IS ATTEMPTED. This `continue` is what
      # keeps an absent store from degrading a trip that references nothing — with no
      # reference, no read is attempted, so there is nothing to fail. That is the rule in
      # reference/data-model.md -> "Composition — the trip-side read of a durable record".
      [ -n "$refs" ] || continue
      if [ "$(awk 'NF { c++ } END { print c + 0 }' <<<"$refs")" -ne 1 ]; then
        warn "guard: a per-traveler profile carries more than one '$_GUARD_REF_KEY:' key — the reference is not single-valued, so the class is UNDETERMINED, not empty"; return 2
      fi
      rkey="$refs"
      # The value domain, and the reason the locator below is safe to print. A key that is
      # not a minted opaque surrogate is MALFORMED and never resolves, so the only token
      # this function can ever echo is one that is named for nobody.
      # shellcheck disable=SC2254  # the person-key glob is a pattern held in a variable; quoted, it would match only its own text
      case "$rkey" in
        $_GUARD_PERSON_KEY_GLOB) ;;
        *) warn "guard: a per-traveler profile's '$_GUARD_REF_KEY:' value is not a minted person-record id — the reference is MALFORMED, so the class is UNDETERMINED, not empty"; return 2 ;;
      esac
      # Store root: trip-root first, then the DATA root. TWO STEPS, no upward search — an
      # upward search is non-deterministic when both roots exist. Step 2 resolves against
      # $_GUARD_DATA_ROOT, which defaults to the engine root unless --data-root is passed.
      # /trip-publish always passes the flag (skills/trip-publish/SKILL.md § Invocation),
      # so that default binds only a direct operator run. That variable's own block above
      # says why the two roots are not the same thing once this engine is installed.
      if [ -d "$trip_dir/$_GUARD_PERSON_STORE" ]; then
        rstore="$trip_dir/$_GUARD_PERSON_STORE"
      else
        rstore="$_GUARD_DATA_ROOT/$_GUARD_PERSON_STORE"
      fi
      if [ ! -d "$rstore" ] || [ ! -r "$rstore" ]; then
        warn "guard: person record $rkey is referenced but the person store at $rstore is not a readable directory — the class cannot be determined. Step 2 of the store-root rule resolves against the data root; pass --data-root <dir> to name the directory holding your people/ store."; return 2
      fi
      rfile="$rstore/$rkey.md"
      if [ ! -e "$rfile" ]; then
        warn "guard: person record $rkey is referenced but resolves to no file under $rstore — an unresolvable reference is UNDETERMINED, not an empty class. If $rstore is the engine's own record-free people/ skeleton rather than your store, pass --data-root <dir>."; return 2
      fi
      if [ ! -f "$rfile" ] || [ ! -r "$rfile" ]; then
        warn "guard: person record $rkey is not a readable regular file — the class cannot be determined"; return 2
      fi
      recs="${recs:+$recs
}$rkey	$rfile"
      # THE STUB IS A SOURCE, NOT A POINTER. A merge stub's own bytes decide which record
      # answers, so an edit to the stub changes the class; stat-ing only the target would
      # leave a re-point invisible. Both join the source set.
      rmerge="$(_guard_source_key "$rfile" "$_GUARD_MERGE_KEY")" && krc=0 || krc=$?
      case "$krc" in
        0) ;;
        2) warn "guard: person record $rkey might hold a '$_GUARD_MERGE_KEY:' key this guard cannot read (line ${rmerge:-?}) — a redirect cannot be ruled out, so the class is UNDETERMINED, not empty"; return 2 ;;
        *) warn "guard: person record $rkey cannot be read as UTF-8 text with LF or CRLF line endings — the class is UNDETERMINED, not empty"; return 2 ;;
      esac
      if [ -n "$rmerge" ]; then
        if [ "$(awk 'NF { c++ } END { print c + 0 }' <<<"$rmerge")" -ne 1 ]; then
          warn "guard: person record $rkey carries more than one '$_GUARD_MERGE_KEY:' key — the chain is MALFORMED, so the class is UNDETERMINED, not empty"; return 2
        fi
        # shellcheck disable=SC2254  # the person-key glob is a pattern held in a variable; quoted, it would match only its own text
        case "$rmerge" in
          $_GUARD_PERSON_KEY_GLOB) ;;
          *) warn "guard: person record $rkey names a '$_GUARD_MERGE_KEY:' target that is not a minted person-record id — the chain is MALFORMED, so the class is UNDETERMINED, not empty"; return 2 ;;
        esac
        rtarget="$rstore/$rmerge.md"
        if [ ! -f "$rtarget" ] || [ ! -r "$rtarget" ]; then
          warn "guard: person record $rkey redirects to $rmerge, which does not resolve to a readable regular file — the class is UNDETERMINED, not empty"; return 2
        fi
        # The THIRD EDGE. The chain grammar stops at depth 1, so a target that itself
        # redirects is MALFORMED rather than a hop to follow. This branch is also what
        # refuses a cycle, which is why no visited-set appears above.
        rhop="$(_guard_source_key "$rtarget" "$_GUARD_MERGE_KEY")" && krc=0 || krc=$?
        case "$krc" in
          0) ;;
          2) warn "guard: person record $rmerge might hold a second '$_GUARD_MERGE_KEY:' hop this guard cannot read (line ${rhop:-?}) — it cannot be ruled out, so the class is UNDETERMINED, not empty. One cause is a space or a tab after the record's second --- line, the one that ends its front matter. If it has one, $(_guard_closer_steps)"; return 2 ;;
          *) warn "guard: person record $rmerge cannot be read as UTF-8 text with LF or CRLF line endings — the class is UNDETERMINED, not empty"; return 2 ;;
        esac
        if [ -n "$rhop" ]; then
          warn "guard: person record $rmerge is itself a redirect — a second '$_GUARD_MERGE_KEY:' hop is MALFORMED, so the class is UNDETERMINED, not empty"; return 2
        fi
        recs="$recs
$rmerge	$rtarget"
      fi
    done

    # The resolved records, de-duplicated by resolved path, join the SAME comparison the
    # per-traveler files above are held to: newer than the projection is UNDETERMINED.
    # Iterated with a here-string rather than `for r in $(...)`, deliberately: both
    # $_GUARD_REPO_ROOT and $trip_dir can contain whitespace, and the suite's own mktemp
    # paths are the first place that would bite.
    if [ -n "$recs" ]; then
      recs="$(awk -F'\t' '!seen[$2]++' <<<"$recs")"
      rtab="$(printf '\t')"
      while IFS="$rtab" read -r rkey rfile; do
        [ -n "$rfile" ] || continue
        record_epoch="$(_epoch_of_file "$rfile")"
        if [ -z "$record_epoch" ]; then
          warn "guard: the mtime of person record $rkey could not be read — its freshness is undetermined, and an undetermined result is never a pass"; return 2
        fi
        if _is_stale "$record_epoch" "$model_epoch"; then
          warn "guard: person record $rkey is newer than $model — the [DERIVED] projection has not absorbed it, so the class is UNDETERMINED, not empty"; return 2
        fi
      done <<<"$recs"
    fi
  fi

  mtext="$(_guard_label_lines "$model" "$mfields" 2>/dev/null)" \
    && out="$(awk -v F="$GUARD_NGRAM" -v ENUM="$_GUARD_NEED_ENUM" -v RESERVED="$_GUARD_RESERVED_KEYS" \
            -v ESEL="$esel" -v ERULE="$erule" -v EFIELDS="$mfields" -v EFRULES="$mrules" \
            "$_GUARD_AWK_HELPERS$_GUARD_MODEL_AWK" <<<"$mtext" 2>/dev/null)" && rc=0 || rc=$?
  case "$rc" in
    0) ;;
    3) warn "guard: no '## <Name>' entry was recognized in $model — the derived-model format has drifted, so the class is UNDETERMINED, not empty"; return 2 ;;
    4) warn "guard: $model carries a declared entry mark ($esel) that resolved to no class record — the mark is orphaned or the entry did not parse, so the class is UNDETERMINED, not empty"; return 2 ;;
    5)
      # A recorded supersession is sanctioned ONLY by the person having filed their own
      # profile — that is the event that triggers it (agents/00-enrichment.md § Missing or
      # blank profile), and their own file is what becomes authoritative. A supersession
      # claimed with no profile anywhere is unsupported: the marks are gone and nothing
      # backs the drop, which is indistinguishable from the bad merge that section
      # forbids by name. Undetermined, never a pass.
      # had_profiles is the freshness gate's own glob result, computed above — reused
      # rather than re-scanned. Deliberately not `find -maxdepth 1 -print -quit`: that
      # is the same BSD/GNU divergence class as the _epoch_of_file defect this release
      # already tripped over, and the shell glob has one behaviour everywhere.
      if [ "$had_profiles" -ne 1 ]; then
        warn "guard: $model records a supersession of a declared entry class ($esel) but no per-traveler profile exists to support it — the provenance change is unverifiable, so the class is UNDETERMINED"; return 2
      fi
      ;;
    *) warn "guard: $model could not be parsed (exit $rc) — the class is undetermined"; return 2 ;;
  esac

  # ── first-party sources (CD-3) ─────────────────────────────────────────────
  # The FIELD limb read from the authoritative per-traveler files rather than only from
  # the projection of them — the rows whose declared artifact-scope is the profile class.
  # The label shape is the same one the model parse binds to — the intake template writes
  # each field as a bulleted, bold-emphasised label followed by a colon and the value — so
  # the same two lines of label handling serve both, on the lines _guard_label_lines gives,
  # and the placeholder brackets of an
  # unfilled form are
  # removed by clean() and rejected by stated(). The locator is "profile N", never the
  # file name: a file under travelers/ is named for the traveler, and naming them would
  # leak on the same axis this guard protects. N is the position in the shell's sorted
  # glob, so it is stable between runs.
  #
  # Only the FIELD limb is read here, and that is a property of the declaration rather
  # than of this code: an entry-limb subject has no profile file anywhere by
  # construction, so no row scopes that limb to this artifact class.
  if [ "$had_profiles" -eq 1 ]; then
    pidx=0
    for pf in "$trip_dir"/travelers/*.md; do
      pidx=$((pidx + 1))
      ptext="$(_guard_label_lines "$pf" "$pfields" 2>/dev/null)" \
        && pout="$(awk -v F="$GUARD_NGRAM" -v ENUM="$_GUARD_NEED_ENUM" -v idx="$pidx" \
                  -v PFIELDS="$pfields" -v PFRULES="$prules" "$_GUARD_AWK_HELPERS"'
        BEGIN { pfn = split(PFIELDS, pf, " "); pfr = split(PFRULES, pr, " ") }
        {
          lab = $0
          sub(/^[ \t]*[-*+][ \t]+/, "", lab)
          gsub(/\*\*/, "", lab)
          sub(/^[ \t]+/, "", lab)
          for (i = 1; i <= pfn; i++) {
            if (field_hit(lab, pf[i])) {
              val = lab; sub(/^[^:]*:[ \t]*/, "", val); val = clean(val)
              if (stated(val)) printf "field\tprofile %d / %s\t%s\t%s\n", idx, pf[i], rule_for(pr[i], val), val
              break
            }
          }
        }
      ' <<<"$ptext" 2>/dev/null)" && prc=0 || prc=$?
      if [ "${prc:-0}" -ne 0 ]; then
        warn "guard: the per-traveler profiles under $trip_dir/travelers could not be parsed (exit $prc) — the class is undetermined"; return 2
      fi
      [ -z "$pout" ] || out="${out:+$out
}$pout"
    done
  fi

  # ── durable sources (CD-4) ─────────────────────────────────────────────────
  # The FIELD limb read from the referenced person records. Same shape as the profile
  # parse above and deliberately so: it binds the same label handling and the same shared
  # helpers, because a durable field and its per-trip twin carry byte-identical labels and
  # a second reading of them would be a second definition of what counts as stated.
  #
  # THE LOCATOR IS `record <key>`, AND THAT IS A DIVERGENCE FROM THE PROFILE LIMB WITH A
  # REASON. The profile limb is positional — "profile N", never the file name — because a
  # file under travelers/ is NAMED FOR THE TRAVELER, so naming it would leak on the same
  # axis this guard protects. That reason does not hold here: a record's filename is a
  # minted opaque surrogate that is named for nobody, and the walk above refuses any key
  # that is not one, so the safety is by CONSTRUCTION rather than by care. What is gained
  # is diagnosability — with a positional locator an operator cannot tell which record is
  # stale without re-deriving the set. The value itself is still never echoed.
  #
  # Only the FIELD limb is read, and that is the declaration's property rather than this
  # code's: an entry-limb subject has no durable record anywhere — a cross-trip record
  # about someone who never spoke is refused by the class outright — so no row scopes that
  # limb to this artifact class.
  if [ -n "$recs" ]; then
    rtab="$(printf '\t')"
    while IFS="$rtab" read -r rkey rfile; do
      [ -n "$rfile" ] || continue
      rtext="$(_guard_label_lines "$rfile" "$rfields" 2>/dev/null)" \
        && rout="$(awk -v F="$GUARD_NGRAM" -v ENUM="$_GUARD_NEED_ENUM" -v RKEY="$rkey" \
                  -v RFIELDS="$rfields" -v RFRULES="$rrules" "$_GUARD_AWK_HELPERS"'
        BEGIN { rfn = split(RFIELDS, rf, " "); rfr = split(RFRULES, rr, " ") }
        {
          lab = $0
          sub(/^[ \t]*[-*+][ \t]+/, "", lab)
          gsub(/\*\*/, "", lab)
          sub(/^[ \t]+/, "", lab)
          for (i = 1; i <= rfn; i++) {
            if (field_hit(lab, rf[i])) {
              val = lab; sub(/^[^:]*:[ \t]*/, "", val); val = clean(val)
              if (stated(val)) printf "field\trecord %s / %s\t%s\t%s\n", RKEY, rf[i], rule_for(rr[i], val), val
              break
            }
          }
        }
      ' <<<"$rtext" 2>/dev/null)" && rrc=0 || rrc=$?
      if [ "${rrc:-0}" -ne 0 ]; then
        warn "guard: person record $rkey could not be parsed (exit $rrc) — the class is undetermined"; return 2
      fi
      [ -z "$rout" ] || out="${out:+$out
}$rout"
    done <<<"$recs"
  fi

  # ── the documents file ─────────────────────────────────────────────────────
  # The FIELD limb read from the trip's documents file, the one home of both values once the
  # model carries neither (ADR-061 Decision 2). Same label handling and shared helpers as the
  # two parses above.
  #
  # NO FILE IS NOT A GAP, and it is not a stop: an archived trip and every trip last reconciled
  # before that decision have none, and their values come from the sources above. A file that is
  # THERE and cannot be read is UNDETERMINED, by the source check's own test, so the two checks
  # stop on the same file. An empty one holds no value and stops neither.
  #
  # NOTHING HERE ASKS HOW OLD THE FILE IS. The gates above hold the model against the forms and
  # records, and those are read above for their own values, so a file that lags them can only add
  # a value to the class and never hide one.
  #
  # The locator is positional, "documents N", N being the entry's place in the file, for the
  # profile limb's reason: each heading there is a traveler's name.
  dfile="$trip_dir/$_GUARD_DECL_ARTIFACT_DOCS"
  if [ -n "$dfields" ] && { [ -e "$dfile" ] || [ -L "$dfile" ]; }; then
    if [ ! -f "$dfile" ] || [ ! -r "$dfile" ] || ! _guard_source_bytes "$dfile"; then
      warn "guard: $dfile is there but is not a readable file of UTF-8 text with LF or CRLF line endings — the class is UNDETERMINED, not empty"; return 2
    fi
    dtext="$(_guard_label_lines "$dfile" "$dfields" 2>/dev/null)" \
      && dout="$(awk -v F="$GUARD_NGRAM" -v ENUM="$_GUARD_NEED_ENUM" \
                -v DFIELDS="$dfields" -v DFRULES="$drules" "$_GUARD_AWK_HELPERS"'
      BEGIN { dfn = split(DFIELDS, df, " "); dfr = split(DFRULES, dr, " "); at = 0 }
      /^##[ \t]/ { at++ }
      {
        lab = $0
        sub(/^[ \t]*[-*+][ \t]+/, "", lab)
        gsub(/\*\*/, "", lab)
        sub(/^[ \t]+/, "", lab)
        for (i = 1; i <= dfn; i++) {
          if (field_hit(lab, df[i])) {
            val = lab; sub(/^[^:]*:[ \t]*/, "", val); val = clean(val)
            if (stated(val)) printf "field\tdocuments %d / %s\t%s\t%s\n", at, df[i], rule_for(dr[i], val), val
            break
          }
        }
      }
    ' <<<"$dtext" 2>/dev/null)" && rc=0 || rc=$?
    if [ "$rc" -ne 0 ]; then
      warn "guard: $dfile could not be parsed (exit $rc) — the class is undetermined"; return 2
    fi
    [ -z "$dout" ] || out="${out:+$out
}$dout"
  fi

  # An EMPTY class is a MEASUREMENT only if the projection is at least as new as the
  # thing it is being asked about. Empty plus older-than-the-render is the exact shape of
  # the measured fail-open, so it is refused.
  #
  # Deliberately conditioned on emptiness rather than applied unconditionally, and this
  # is a narrowing of the counter-design that is worth stating. In the normal authoring
  # order the render is written AFTER the model — enrichment reconciles, then the hub
  # synthesises, then the site is built — so an unconditional "render newer than model"
  # gate refuses every correct publish rather than more of them. That is the unusable
  # fail-closed control the token-branch note above describes, and it ends as a
  # workaround rather than a guard. A non-empty class needs no such inference: the
  # projection demonstrably holds class content, and it is matched.
  if [ -z "$out" ] && [ -n "$site_html" ] && [ -e "$site_html" ]; then
    render_epoch="$(_epoch_of_file "$site_html")"
    if [ -n "$render_epoch" ] && _is_stale "$render_epoch" "$model_epoch"; then
      warn "guard: the class read EMPTY but $model predates the rendered site — an empty read from a projection older than the render is UNDETERMINED, not an empty class"; return 2
    fi
  fi

  if [ -z "$out" ]; then
    # ── the PARSE SENSITIVITY ARM (fix 5c) — the EIGHTH fail-closed path ──────
    # A zero whose control arm also returns zero is a broken probe, not a clean result.
    # This guard reports "no class content" on the same branch a genuinely empty model
    # reaches, so the two are indistinguishable in every observable — which is the
    # degenerate-PASS shape ADR-019 exists to eliminate, sitting inside the PRODUCTION
    # predicate rather than inside a suite assertion. The rule is stated over suite
    # assertions; applying it to the guard is a faithful extension, because the guard's
    # own zero IS a zero-population claim.
    #
    # The fixture is built from the DECLARED selector rather than a literal, so it
    # exercises the class the declaration actually names and cannot rot away from it, and
    # it runs the SAME awk program the live parse ran — one copy, two callers.
    zprobe="$(printf '# Traveler Model [DERIVED]\n\n## Wren %s\n- Specific: a control value of five words\n' "${esel%% *}")"
    zout="$(awk -v F="$GUARD_NGRAM" -v ENUM="$_GUARD_NEED_ENUM" -v RESERVED="$_GUARD_RESERVED_KEYS" \
                -v ESEL="$esel" -v ERULE="$erule" -v EFIELDS="$mfields" -v EFRULES="$mrules" \
                "$_GUARD_AWK_HELPERS$_GUARD_MODEL_AWK" <<<"$zprobe" 2>/dev/null)" || zout=""
    zn="$(awk 'NF { c++ } END { print c + 0 }' <<<"$zout")"
    if [ "${zn:-0}" -eq 0 ]; then
      warn "guard: the class read EMPTY, and so did the parse's own control fixture — the model parse is not enumerating anything, so this zero is a broken probe rather than an empty class, and it is UNDETERMINED"; return 2
    fi

  fi

  [ -z "$out" ] || printf '%s\n' "$out"
  return 0
}

# verify_publishable_content <site_html> <trip_dir>
#   return 0  no non-publishable value reached the render — safe to copy
#          1  HIT          — a non-publishable value is in the render
#          2  UNDETERMINED — the class or the render could not be determined
#
# Three return codes where verify_ciphertext has two, because the test suite has to be
# able to tell a HIT from an UNDETERMINED: under a binary contract a guard that aborted
# for the WRONG REASON would still pass its own tests. The call site collapses both to
# one die, so cmd_publish behaviour stays binary; only the tests read the distinction.
#
# This function contains NO class knowledge — no field labels, no member names. It
# consumes records. That is mechanically checkable, and the suite checks it.
#
# It also NEVER echoes the matched value, deliberately diverging from the sibling guard
# below, which prints the offending token. The strings this one matches are passport
# values and third-party health needs, and this suite runs in a public Actions log —
# echoing them would make the guard leak exactly what it exists to protect. Member and
# field only. Stage 8: this is a decision, not an inconsistency to fix.
_guard_holds_nul() { # <file> -> 0 when the file holds a NUL byte, by the byte count the build-source check reads
  [ "$(($(wc -c < "$1")))" -ne "$(($(LC_ALL=C tr -d '\000' < "$1" | wc -c)))" ]
}
verify_publishable_content() { # <site_html> <trip_dir>
  local site_html="${1:-}" trip_dir="${2:-}"
  local recs rc rcv rcp rcj rcs rcb rck work rfile pfile jfile sfile bfile kfile vfile n np nj ns nb nk field rule value hit=0 undet=0
  local locv="" locp="" locj="" locs="" locb="" lock="" loc="" proj="" stv=0 stp=0 stj=0 sts=0 stb=0 stk=0
  local rce rcf efile ffile ne nf loce="" locf="" ste=0 stf=0 rcg gfile ng locg="" stg=0

  if [ -z "$site_html" ] || [ -z "$trip_dir" ]; then
    warn "guard: content check needs a rendered site and a trip dir"; return 2
  fi
  if [ ! -r "$site_html" ]; then
    warn "guard: the rendered site is absent or unreadable — what would be published cannot be certified"; return 2
  fi
  # A render holding a NUL byte is refused here, before any reading runs, as the build-source check refuses a bound
  # file holding one: the readings below read the render as text, and a render holding a NUL byte is not read as
  # text (M10q).
  if _guard_holds_nul "$site_html"; then
    warn "guard: the rendered site holds a NUL byte, so it is not read as text and what would be published cannot be certified. An undetermined result is a failure, never a clean pass, and no reading ran. Save the page without the byte and re-run."; return 2
  fi

  work="$(mktemp -d)" || { warn "guard: could not stage the content check"; return 2; }
  rfile="$work/render.words"; pfile="$work/published.words"; jfile="$work/joined.words"; sfile="$work/shape.words"; bfile="$work/browser-visible.words"; kfile="$work/browser-joined.words"; vfile="$work/value.words"
  efile="$work/read-visible.words"; ffile="$work/read-joined.words"; gfile="$work/render-joined.words"

  # NINE projections of the same file, matched independently, because publish copies the
  # file and not the painting of it. The visible arm is what a reader sees; the published
  # arm is what a reader can retrieve; the joined arm is what a reader sees once an inline
  # tag that SPLIT A WORD is closed up; the shape arm is what a reader can retrieve read as the
  # guard before 0.60.0 read it, every tag and attribute name found by its shape, so a page that
  # guard blocked is blocked still (ADR-050); the fifth and sixth are the visible and the joined
  # arm over a copy whose <script>/<style> bodies end where a browser ends them, so the stretch
  # after an end tag of another form is read as the page it is (#2117); the seventh and eighth are
  # the visible and the joined projection over the pre-pass's guard copy of the page, and the ninth
  # the joined projection over its render copy, the elements that copy names written out (#2285). Each
  # runs through _guard_arm in `decode` mode, so all nine use the SAME _norm_words on both sides of
  # the comparison — one normalization, eighteen streams, no chance of the sides drifting — and all
  # nine resolve a character reference before tokenization rather than on whichever arm was
  # remembered.
  #
  # EACH ARM'S STATUS IS READ, AND AN ARM THE GUARD COULD NOT READ IS UNDETERMINED — NEVER A
  # PASS. An arm is a pipeline of four stages — projection, entity decoding, line sentinels,
  # normalization — and a stage that fails leaves nothing behind it, or a prefix. Either way the
  # stream is not the render, and matching it would certify a file nobody read: a value past the
  # point of failure would publish. So each arm's status is _guard_arm's, which is the whole
  # pipeline's whatever the caller's `pipefail`, the stages inside _norm_words included; the
  # helper says why it sets the option itself. Every refusal below comes before the class is
  # read, so no value is in scope when it is written — it names the projection from the closed
  # enum below and nothing else — and an empty class does not excuse it: a render the guard
  # could not read is not certified, whatever the trip holds.
  _guard_arm decode strip_to_text_blocks "$site_html" "$rfile" || stv=$?
  # Neither sentinel is a word, and the floor counts neither: _guard_words says why.
  n="$(_guard_words "$rfile")"; n="${n:-0}"
  if [ "$n" -lt 20 ]; then
    rm -rf "$work"
    warn "guard: the rendered site yielded only $n words of visible text — a degraded extraction is not a clean result"
    return 2
  fi
  # The floor is asked first, so a visible projection that failed and left little behind is
  # reported by the floor, as it always was, with the projection's own diagnostic above it. One
  # that failed after writing twenty words or more clears the floor, and its status refuses it.
  if [ "$stv" -ne 0 ]; then
    rm -rf "$work"
    warn "guard: a projection of $site_html could not be read (visible text): its pipeline exited $stv and yielded $n words. A projection that failed or yielded nothing has not read the render, so what would be published cannot be certified, and an undetermined result is a failure, never a clean pass. The PROJECTION is the subject here, not the render or a model record: editing either clears nothing until the projection runs."
    return 2
  fi
  # No word FLOOR on the published arm, and no empty stream either. This projection removes
  # only markup machinery — the doctype, the comment delimiters, tag names and attribute names —
  # so on a render that cleared the floor above it carries the visible words as well as what the
  # markup carries, and a page with no comments, attributes or scripts yields its visible text
  # here, not nothing. An empty stream therefore means the projection did not run as it should,
  # even where every stage reported success, and it is refused as a failed one is. RESIDUAL,
  # stated rather than discovered: a word written in the visible text directly after a `<`,
  # with nothing but spaces or a `/` between them — the spaced form included, which a browser
  # shows as text — is dropped here as a tag name is, so a render whose EVERY visible word is so
  # written, with no `>` after it, projects to nothing and is refused — a false abort, the
  # closed direction, whose remedy is the encrypted publish. What the same rule does in a
  # comment, a script or an attribute value, in both directions, is stated above
  # strip_to_published_text.
  _guard_arm decode strip_to_published_text "$site_html" "$pfile" || stp=$?
  np="$(_guard_words "$pfile")"; np="${np:-0}"
  if [ "$stp" -ne 0 ] || [ "$np" -eq 0 ]; then
    rm -rf "$work"
    warn "guard: a projection of $site_html could not be read (retrievable markup (comment, attribute or script body)): its pipeline exited $stp and yielded $np words. A projection that failed or yielded nothing has not read the render, so what would be published cannot be certified, and an undetermined result is a failure, never a clean pass. The PROJECTION is the subject here, not the render or a model record: editing either clears nothing until the projection runs."
    return 2
  fi
  # No word floor and no empty stream on the joined arm either. It keeps every visible character
  # and only closes an inline tag up, which can join two words into one but never removes one, so
  # after the floor above it always carries at least one word; an empty one is refused as a
  # failed one is.
  _guard_arm decode strip_to_joined_text "$site_html" "$jfile" || stj=$?
  nj="$(_guard_words "$jfile")"; nj="${nj:-0}"
  if [ "$stj" -ne 0 ] || [ "$nj" -eq 0 ]; then
    rm -rf "$work"
    warn "guard: a projection of $site_html could not be read (joined markup (an inline tag split a word)): its pipeline exited $stj and yielded $nj words. A projection that failed or yielded nothing has not read the render, so what would be published cannot be certified, and an undetermined result is a failure, never a clean pass. The PROJECTION is the subject here, not the render or a model record: editing either clears nothing until the projection runs."
    return 2
  fi
  # No word floor and no empty stream on the shape arm, for the published arm's reason: it removes
  # only machinery, so after the floor above it carries the visible words too, and an empty one is
  # refused as a failed one is. Read after the joined arm and before the two browser-ended readings,
  # so every refusal still comes before the class is read.
  _guard_arm decode strip_to_shape_text "$site_html" "$sfile" || sts=$?
  ns="$(_guard_words "$sfile")"; ns="${ns:-0}"
  if [ "$sts" -ne 0 ] || [ "$ns" -eq 0 ]; then
    rm -rf "$work"
    warn "guard: a projection of $site_html could not be read (markup read by shape (every tag and attribute name dropped)): its pipeline exited $sts and yielded $ns words. A projection that failed or yielded nothing has not read the render, so what would be published cannot be certified, and an undetermined result is a failure, never a clean pass. The PROJECTION is the subject here, not the render or a model record: editing either clears nothing until the projection runs."
    return 2
  fi
  # The two readings of a body ended where a browser ends it (#2117). No word floor: on a render that
  # cleared the floor above, a stream with no words means a projection that did not run, or a render
  # whose every visible word sits inside a <script> or <style> body closed only by an end tag of
  # another form, which a browser does not show; both are refused, the second a false abort in the
  # closed direction. Read after the shape arm, so every refusal still comes before the class is read.
  _guard_arm decode strip_to_text_blocks_at_browser_end "$site_html" "$bfile" || stb=$?
  nb="$(_guard_words "$bfile")"; nb="${nb:-0}"
  if [ "$stb" -ne 0 ] || [ "$nb" -eq 0 ]; then
    rm -rf "$work"
    warn "guard: a projection of $site_html could not be read (visible text, a script or style body ended where a browser ends it): its pipeline exited $stb and yielded $nb words. A projection that failed or yielded nothing has not read the render, so what would be published cannot be certified, and an undetermined result is a failure, never a clean pass. The PROJECTION is the subject here, not the render or a model record: editing either clears nothing until the projection runs."
    return 2
  fi
  _guard_arm decode strip_to_joined_text_at_browser_end "$site_html" "$kfile" || stk=$?
  nk="$(_guard_words "$kfile")"; nk="${nk:-0}"
  if [ "$stk" -ne 0 ] || [ "$nk" -eq 0 ]; then
    rm -rf "$work"
    warn "guard: a projection of $site_html could not be read (joined markup, a script or style body ended where a browser ends it): its pipeline exited $stk and yielded $nk words. A projection that failed or yielded nothing has not read the render, so what would be published cannot be certified, and an undetermined result is a failure, never a clean pass. The PROJECTION is the subject here, not the render or a model record: editing either clears nothing until the projection runs."
    return 2
  fi
  # The seventh and eighth readings, of the page as a browser tokenizes it (#2285). No word floor: on a render that cleared
  # the floor above, a stream with no words is refused as a failed one is, whether the projection did not run or
  # read no word of the page. Read after the two browser-ended readings, so every refusal still comes before the
  # class is read.
  _guard_arm decode strip_to_text_blocks_at_browser_read "$site_html" "$efile" || ste=$?
  ne="$(_guard_words "$efile")"; ne="${ne:-0}"
  if [ "$ste" -ne 0 ] || [ "$ne" -eq 0 ]; then
    rm -rf "$work"
    warn "guard: a projection of $site_html could not be read (visible text, the page read as a browser tokenizes it): its pipeline exited $ste and yielded $ne words. A projection that failed or yielded nothing has not read the render, so what would be published cannot be certified, and an undetermined result is a failure, never a clean pass. The PROJECTION is the subject here, not the render or a model record: editing either clears nothing until the projection runs."
    return 2
  fi
  _guard_arm decode strip_to_joined_text_at_browser_read "$site_html" "$ffile" || stf=$?
  nf="$(_guard_words "$ffile")"; nf="${nf:-0}"
  if [ "$stf" -ne 0 ] || [ "$nf" -eq 0 ]; then
    rm -rf "$work"
    warn "guard: a projection of $site_html could not be read (joined markup, the page read as a browser tokenizes it): its pipeline exited $stf and yielded $nf words. A projection that failed or yielded nothing has not read the render, so what would be published cannot be certified, and an undetermined result is a failure, never a clean pass. The PROJECTION is the subject here, not the render or a model record: editing either clears nothing until the projection runs."
    return 2
  fi
  # The reading of the render copy, the elements it names written out (#2285). No word floor, for the same reason:
  # a stream with no words is refused, whether the projection did not run or every word the eighth reads sits in
  # what the render copy writes out. Read after the eighth, so every refusal still comes before the class is read.
  _guard_arm decode strip_to_joined_text_at_browser_render "$site_html" "$gfile" || stg=$?
  ng="$(_guard_words "$gfile")"; ng="${ng:-0}"
  if [ "$stg" -ne 0 ] || [ "$ng" -eq 0 ]; then
    rm -rf "$work"
    warn "guard: a projection of $site_html could not be read (joined markup, the page read as a browser tokenizes it, text it never renders dropped): its pipeline exited $stg and yielded $ng words. A projection that failed or yielded nothing has not read the render, so what would be published cannot be certified, and an undetermined result is a failure, never a clean pass. The PROJECTION is the subject here, not the render or a model record: editing either clears nothing until the projection runs."
    return 2
  fi

  recs="$(nonpublishable_values "$trip_dir" "$site_html")" && rc=0 || rc=$?
  if [ "$rc" -ne 0 ]; then rm -rf "$work"; return 2; fi
  # A parsed-and-empty class is a MEASUREMENT; an unrecognized file is a DEGRADATION.
  # Collapsing them would make a broken parser indistinguishable from a trip that has
  # neither a passport value nor a third-party entry. Absence is not zero.
  if [ -z "$recs" ]; then rm -rf "$work"; return 0; fi

  while IFS="$(printf '\t')" read -r _ field rule value; do
    [ -n "${rule:-}" ] || continue
    printf '%s' "$value" | _norm_words > "$vfile"
    # _guard_match now writes the winning render position to stdout on a HIT and nothing
    # at all otherwise, so all nine arms are captured. The exit-status contract is unchanged,
    # and so is the errexit behaviour: this function already runs as the left operand of
    # `||` at its call site, which suspends errexit through the whole body — the same
    # property the `rcv=$?` idiom depended on before.
    locv="$(_guard_match "$rule" "$vfile" "$rfile")"; rcv=$?
    locp="$(_guard_match "$rule" "$vfile" "$pfile")"; rcp=$?
    locj="$(_guard_match "$rule" "$vfile" "$jfile")"; rcj=$?
    locs="$(_guard_match "$rule" "$vfile" "$sfile")"; rcs=$?
    locb="$(_guard_match "$rule" "$vfile" "$bfile")"; rcb=$?
    lock="$(_guard_match "$rule" "$vfile" "$kfile")"; rck=$?
    loce="$(_guard_match "$rule" "$vfile" "$efile")"; rce=$?
    locf="$(_guard_match "$rule" "$vfile" "$ffile")"; rcf=$?
    locg="$(_guard_match "$rule" "$vfile" "$gfile")"; rcg=$?
    # Combine the nine arms. A hit on ANY projection is a hit — the value is in the
    # file either way. Otherwise the first arm, in the arms' own order, whose code is not a
    # plain no-match carries the verdict. Every such code but one is a property of the VALUE
    # (its keyability floor, its distinctiveness) rather than of the projection, so the arms
    # agree on it by construction — no arm reaches this point empty, because the checks above
    # refuse an arm that yielded no words. The one that is not is a matcher that could not
    # run, which can fire on one arm alone; it is reported from whichever arm it fired on, the
    # joined and the shape arm included, so a matcher failure on any arm is undetermined, never
    # a no-match — unless the visible arm reports the value a declared non-key (4), which carries
    # the verdict before any other arm's code is read, so a matcher failure there is not
    # reported. No value can pass that way: a declared non-key is unmatched on every arm.
    if   [ "$rcv" -eq 0 ] || [ "$rcp" -eq 0 ] || [ "$rcj" -eq 0 ] || [ "$rcs" -eq 0 ] || [ "$rcb" -eq 0 ] || [ "$rck" -eq 0 ] || [ "$rce" -eq 0 ] || [ "$rcf" -eq 0 ] || [ "$rcg" -eq 0 ]; then rc=0
    elif [ "$rcv" -eq 1 ] && [ "$rcp" -ne 1 ]; then rc="$rcp"
    elif [ "$rcv" -eq 1 ] && [ "$rcj" -ne 1 ]; then rc="$rcj"
    elif [ "$rcv" -eq 1 ] && [ "$rcs" -ne 1 ]; then rc="$rcs"
    elif [ "$rcv" -eq 1 ] && [ "$rcb" -ne 1 ]; then rc="$rcb"
    elif [ "$rcv" -eq 1 ] && [ "$rck" -ne 1 ]; then rc="$rck"
    elif [ "$rcv" -eq 1 ] && [ "$rce" -ne 1 ]; then rc="$rce"
    elif [ "$rcv" -eq 1 ] && [ "$rcf" -ne 1 ]; then rc="$rcf"
    elif [ "$rcv" -eq 1 ] && [ "$rcg" -ne 1 ]; then rc="$rcg"
    else rc="$rcv"; fi
    # The HIT arm reports a position in the EVALUAND — the file the guard was asked to
    # certify — because that is the artifact the operator has to edit. The model
    # coordinate is retained as PROVENANCE: it still says WHAT leaked, which is needed to
    # judge the render edit, but it is no longer the leading, actionable coordinate. The
    # `member` column is gone: it only ever carried the declaring parse limb (`entry` or
    # `field`), never a member name, so it named nothing an operator could act on.
    #
    # Only the nine HIT arms carry a locator. The other three fire when NOTHING matched,
    # so no render position exists and none may be synthesised; their finding is genuinely
    # about the record, so the model coordinate is the right one and each says which
    # surface its remedy is on.
    #
    # INT-1 — THE PROJECTION ENUM IS CLOSED AND NOW CARRIES NINE VALUES. It shipped as a
    # closed TWO-value enum; the joined arm required a third, the shape arm a fourth (ADR-050),
    # the two browser-ended readings a fifth and a sixth (#2117), and the three browser-read readings
    # a seventh, an eighth and a ninth (#2285), and the selection order is
    # the arms' own order so the attribution names the WEAKEST projection that saw it — visible
    # text first, because that is the one the operator can read on the page, and each added arm
    # after every earlier one, so a page an earlier arm hits keeps that arm's name. The tag stays a structural fact carrying no class content: a
    # path, an integer and one enum value, never the matched text.
    case "$rc" in
      0) if   [ "$rcv" -eq 0 ]; then loc="$locv"; proj="visible text"
         elif [ "$rcp" -eq 0 ]; then loc="$locp"; proj="retrievable markup (comment, attribute or script body)"
         elif [ "$rcj" -eq 0 ]; then loc="$locj"; proj="joined markup (an inline tag split a word)"
         elif [ "$rcs" -eq 0 ]; then loc="$locs"; proj="markup read by shape (every tag and attribute name dropped)"
         elif [ "$rcb" -eq 0 ]; then loc="$locb"; proj="visible text, a script or style body ended where a browser ends it"
         elif [ "$rck" -eq 0 ]; then loc="$lock"; proj="joined markup, a script or style body ended where a browser ends it"
         elif [ "$rce" -eq 0 ]; then loc="$loce"; proj="visible text, the page read as a browser tokenizes it"
         elif [ "$rcf" -eq 0 ]; then loc="$locf"; proj="joined markup, the page read as a browser tokenizes it"
         else loc="$locg"; proj="joined markup, the page read as a browser tokenizes it, text it never renders dropped"; fi
         [ -n "${loc:-}" ] && [ "$loc" != "0" ] || loc="?"
         warn "guard: a non-publishable value reached the published file at $site_html:$loc ($proj)."
         warn "guard: fix the RENDER at that line — deleting the model record clears this abort WITHOUT clearing the leak."
         warn "guard: provenance — the model record at '$field'. The value is deliberately not echoed."
         hit=1 ;;
      1) ;;
      3) warn "guard: the model record at '$field' is below the keyability floor for rule '$rule' — its carry-through cannot be determined, and an undetermined result is a failure, never a clean pass. The RECORD is the subject here, not the render: deleting it clears this abort without establishing that the render is clean."; undet=1 ;;
      4) warn "guard: the model record at '$field' carries no distinctive token and is a DECLARED NON-KEY — it is not matched, by design. This is advisory and aborts nothing; the record is the subject. See ADR-008 § Coverage boundary." ;;
      *) warn "guard: the match for the model record at '$field' could not be run (matcher exit $rc) — undetermined, not clean. The MATCHER is the subject here, not the value: deleting the record hides a broken matcher instead of fixing it."; undet=1 ;;
    esac
  done <<EOF
$recs
EOF

  rm -rf "$work"
  [ "$hit"   -eq 0 ] || return 1
  [ "$undet" -eq 0 ] || return 2
  return 0
}

# ─────────────────────────────────────────────────────────────────────────────
# The markdown sibling of the guard, for an artifact that is never published.
#
# ── WHY A SECOND EVALUAND AND NOT A SECOND MECHANISM ─────────────────────────
# outputs/change-summary.md (C20) is `publish: internal`. It is shared by the
# organizer out of band and never reaches the render, so verify_publishable_content
# never sees it: that function is HTML-bound on all nine of its projections and is called
# from exactly one site, cmd_publish's plaintext limb, on the file being published.
# Reusing it here would mean either widening it to a second evaluand class or calling
# it on a file it was not written for.
#
# What IS reused is everything below it, and all of it is evaluand-agnostic by
# construction: nonpublishable_values (the class SOURCE), _guard_arm and _guard_words (an
# arm's pipeline, its status and its word count, called as each HTML arm calls them),
# _norm_words (the shared normalization), and _guard_match (the matcher, which consumes two
# token files and knows nothing about the class that produced them). This function
# therefore adds one projection and no membership knowledge — it declares ZERO selectors,
# no literal field label and no literal member name, exactly as its HTML sibling does. That is
# the property test-publish-guard.sh case L8 grades, and L8 names its target functions
# explicitly, so this one is added to that list in the same change.

# The degraded-extraction floor for a markdown summary. DELIBERATELY NOT the 20-word
# floor verify_publishable_content applies, and copying that number here would be the
# error rather than the safe default.
#
# CALIBRATION. That floor is derived from a rendered multi-day site, where fewer than
# twenty visible words means the HTML extraction fell over. This artifact's minimum
# legitimate shape is one rendered change line: `Tuesday dinner moved 19:00 to 20:00`
# normalizes to SEVEN tokens. A floor of 20 would return 2 — UNDETERMINED, never a
# pass — on every small summary, and an UNDETERMINED that no correct input can clear
# is a fail-closed control with no remedy, which ADR-008 argues against twice and which
# in practice gets worked around rather than satisfied.
#
# 4 sits below the seven-token minimum with margin, and above what the cases this floor
# exists to catch actually produce: an empty, unreadable or truncated file yields 0.
# Note the asymmetry with the HTML arm and why it is correct — the markdown projection
# below is NON-LOSSY (it inserts sentinels and drops nothing), so there is no extraction
# machinery here that can silently degrade. The floor guards the file; the arm's status,
# read as every arm's is, guards the pipeline.
GUARD_SUMMARY_FLOOR=4

# strip_md_to_text_blocks <markdown_file> -> text with block sentinels on stdout
#
# The markdown counterpart of strip_to_text_blocks. THE SENTINEL IS THE WHOLE POINT and
# it is not cosmetic: _guard_match's `conjunctive` rule requires both distinctive tokens
# of a value inside ONE structural block as well as inside its value-derived window
# (GUARD_CONJ_SLACK, capped at GUARD_WINDOW). With no
# sentinel every token lands in block 0, blk[pos[right]] == blk[pos[left]] is true for
# every pair, and the rule degrades to a bare word window — which is verbatim the
# N-squared day-pairing false abort that ADR-008's first amendment exists to fix, and
# which measured as a permanent abort from two days onward. A summary accumulates a
# dated section per re-bake, so it has exactly the recurrence shape that defect needs.
#
# The block boundaries are markdown's own: a blank line, an ATX heading, a list item, a
# table row, a rule or frontmatter fence, a code fence, a block quote. Emitted BEFORE
# the line's own text, so the line opens the new block rather than closing the old one.
#
# ONE OUTPUT LINE PER SOURCE LINE, which is the markdown counterpart of the
# newline-preservation the four HTML projections now carry. The sentinel used to be
# printed on a line of its own AHEAD of the line that opened the block, so a source line
# opening a block produced two output lines and the line map ran ahead of the file. It is
# emitted as a PREFIX on the line instead. The token stream is unchanged: _norm_words
# splits on every non-alphanumeric, so `B` on its own line and `B ` ahead of the text
# yield the same tokens in the same order — and a line matching two boundary rules still
# emits two sentinels, because the prefix accumulates exactly as the old rules stacked.
# A blank line already emitted exactly one line and is left alone.
strip_md_to_text_blocks() { # <markdown_file> -> visible text with block sentinels on stdout
  awk -v B="$_GUARD_BLOCK" '
    /^[[:space:]]*$/                                  { print B; next }
    {
      pfx = ""
      if ($0 ~ /^[[:space:]]*#{1,6}[[:space:]]/)             pfx = pfx B " "
      if ($0 ~ /^[[:space:]]*([-*+]|[0-9]+[.)])[[:space:]]/) pfx = pfx B " "
      if ($0 ~ /^[[:space:]]*\|/)                            pfx = pfx B " "
      if ($0 ~ /^[[:space:]]*(---|===|___|\*\*\*)/)          pfx = pfx B " "
      if ($0 ~ /^[[:space:]]*(```|~~~)/)                     pfx = pfx B " "
      if ($0 ~ /^[[:space:]]*>/)                             pfx = pfx B " "
      print pfx $0
    }
  ' "$1"
}

# verify_summary_content <change_summary_md> <trip_dir>
#   return 0  no non-publishable value reached the summary
#          1  HIT          — a non-publishable value is in the summary
#          2  UNDETERMINED — the class or the summary could not be determined
#
# The same three-code contract as verify_publishable_content, for the same reason: a
# binary contract cannot tell a guard that aborted for the RIGHT reason from one that
# aborted for the wrong one, and the suite has to.
#
# ── THIS IS LAYER 2. LAYER 1 IS THE DERIVATION BOUND AND IT IS THE STRONGER ONE ──
# agents/05-hub-planner.md constrains the generator to read only `publish: bound`
# classes — C11, C13 and C1 — and never an `internal-hard` one, so the derived rows
# carry no more than the site already encrypts. That is a PROVABLE bound: a value never
# read cannot leak. What Layer 1 does not bound is free text an agent writes into the
# summary alongside the derived rows, and that residue is what this function grades.
#
# It NEVER echoes the matched value, deliberately, for the reason its HTML sibling
# states: the strings matched here are passport values and third-party health needs,
# and this runs in a public Actions log.
#
# ONE projection, not four. The HTML sibling matches visible, published, joined and shape arms
# because publish copies the file rather than the painting of it. There is no such split
# here: the projection below drops nothing, so the tokens it yields ARE the file's, and a
# second arm would be the same stream twice.
verify_summary_content() { # <change_summary_md> <trip_dir>
  local summary_md="${1:-}" trip_dir="${2:-}"
  local recs rc work sfile vfile n field rule value hit=0 undet=0
  local loc="" sts=0

  if [ -z "$summary_md" ] || [ -z "$trip_dir" ]; then
    warn "guard: the summary check needs a change summary and a trip dir"; return 2
  fi
  if [ ! -r "$summary_md" ]; then
    warn "guard: the change summary is absent or unreadable — what would be shared cannot be certified"; return 2
  fi

  work="$(mktemp -d)" || { warn "guard: could not stage the summary check"; return 2; }
  sfile="$work/summary.words"; vfile="$work/value.words"

  _guard_arm raw strip_md_to_text_blocks "$summary_md" "$sfile" || sts=$?
  # Neither sentinel is a word, and the floor counts neither: the one count every arm takes.
  n="$(_guard_words "$sfile")"; n="${n:-0}"
  if [ "$n" -lt "$GUARD_SUMMARY_FLOOR" ]; then
    rm -rf "$work"
    warn "guard: the change summary yielded only $n words — below the $GUARD_SUMMARY_FLOOR-word floor, so a degraded read is not a clean result"
    return 2
  fi
  # The floor is asked first, as on the HTML guard's visible arm, so a projection that failed
  # and left little behind is reported by the floor, as it always was. One that failed after
  # writing $GUARD_SUMMARY_FLOOR words or more clears the floor, and its status refuses it: the
  # stream is a prefix of the summary, and a value past the point of failure would read as
  # absent. Like every refusal here it comes before the class is read, so no value is in scope
  # when it is written, and an empty class does not excuse it.
  if [ "$sts" -ne 0 ]; then
    rm -rf "$work"
    warn "guard: a projection of $summary_md could not be read: its pipeline exited $sts and yielded $n words. A projection that failed has not read the summary, so what would be shared cannot be certified, and an undetermined result is a failure, never a clean pass. The PROJECTION is the subject here, not the summary or a model record: editing either clears nothing until the projection runs."
    return 2
  fi

  # The class comes from the declaration, through the one function that owns it. The
  # second argument is the artifact being certified: nonpublishable_values uses it only
  # for the empty-class-versus-stale-model mtime comparison, which is not HTML-specific,
  # so passing the summary preserves the semantics exactly — the class read empty but
  # the model predates the artifact ⇒ 2.
  recs="$(nonpublishable_values "$trip_dir" "$summary_md")" && rc=0 || rc=$?
  if [ "$rc" -ne 0 ]; then rm -rf "$work"; return 2; fi
  # A parsed-and-empty class is a MEASUREMENT; an unrecognized model is a DEGRADATION,
  # and nonpublishable_values has already returned 2 for that above. Absence is not zero.
  if [ -z "$recs" ]; then rm -rf "$work"; return 0; fi

  while IFS="$(printf '\t')" read -r _ field rule value; do
    [ -n "${rule:-}" ] || continue
    printf '%s' "$value" | _norm_words > "$vfile"
    loc="$(_guard_match "$rule" "$vfile" "$sfile")"; rc=$?
    # Same shape as the HTML sibling, minus the projection tag: this guard has ONE
    # projection by design, so there is no second arm to attribute a hit to.
    case "$rc" in
      0) [ -n "${loc:-}" ] && [ "$loc" != "0" ] || loc="?"
         warn "guard: a non-publishable value reached the change summary at $summary_md:$loc."
         warn "guard: fix the SUMMARY at that line — deleting the model record clears this abort WITHOUT clearing the leak."
         warn "guard: provenance — the model record at '$field'. The value is deliberately not echoed."
         hit=1 ;;
      1) ;;
      3) warn "guard: the model record at '$field' is below the keyability floor for rule '$rule' — its carry-through cannot be determined, and an undetermined result is a failure, never a clean pass. The RECORD is the subject here, not the summary: deleting it clears this abort without establishing that the summary is clean."; undet=1 ;;
      4) warn "guard: the model record at '$field' carries no distinctive token and is a DECLARED NON-KEY — it is not matched, by design. This is advisory and aborts nothing; the record is the subject. See ADR-008 § Coverage boundary." ;;
      *) warn "guard: the match for the model record at '$field' could not be run (matcher exit $rc) — undetermined, not clean. The MATCHER is the subject here, not the value: deleting the record hides a broken matcher instead of fixing it."; undet=1 ;;
    esac
  done <<EOF
$recs
EOF

  rm -rf "$work"
  [ "$hit"   -eq 0 ] || return 1
  [ "$undet" -eq 0 ] || return 2
  return 0
}

# ═════════════════════════════════════════════════════════════════════════════
# verify_ciphertext — THE PRE-PUSH SAFETY GUARD  ◀── your high-judgment function
# ═════════════════════════════════════════════════════════════════════════════
# This is the single mechanism standing between "private site" and "accidentally
# re-published my plaintext itinerary." It is called immediately before every push
# and MUST be FAIL-CLOSED: return 0 only when the output is provably safe to publish;
# return non-zero for ANY doubt, which aborts the push.
#
# Contract:
#   verify_ciphertext <encrypted_index_html> <plaintext_source_html> [boilerplate_html]
#   return 0  -> verified ciphertext, safe to push
#   return 1  -> NOT safe, abort (do not push)
#   [boilerplate_html] is a token-less decoy encrypted with the same StatiCrypt build; any
#   token found there is StatiCrypt's own vocabulary (not an itinerary leak) and is not flagged.
#
# Design latitude (this is why it's yours to own):
#   • Proof of encryption is STRUCTURAL, not keyword-based: the published page's visible
#     text (markup + scripts stripped) must be near-empty, because StatiCrypt replaces the
#     body with a tiny prompt and the itinerary survives only as ciphertext. This is
#     casing-independent — it catches an all-lowercase plaintext a token scan would miss.
#   • The token backstop additionally rejects any distinctive source term that leaked into
#     the raw bytes, all but the one encrypted message. A false abort is safe; a false pass
#     leaks — bias to abort.
#   • Earlier lesson baked in: a naive "any capitalized word" scan flagged markup like
#     DOCTYPE (present in the shell too) and aborted every publish — hence visible-text
#     derivation + a stoplist + the length-based structural proof.
#
# Below is a working DEFAULT. Replace the body with your own predicate to taste.
# _published_around_message <html> — the published bytes with StatiCrypt's encrypted message taken out:
# the one value under the payload key when it is hexadecimal and nothing else. Any other value stays, so
# a page written there in the clear is still read. The page comes in on standard input, because perl
# exits 0 on a file name it cannot open and the caller's refusal would then never be reached.
# What it gives up: a source word written only in 0-9 and a-f, standing inside the one hexadecimal
# message, is not read. Only StatiCrypt writes that message, and there such a word falls by chance.
_published_around_message() {
  perl -pe 's/("staticryptEncryptedMsgUniqueVariableName":\s*")[0-9a-f]{64,}(")/$1$2/g' < "$1"
}
verify_ciphertext() { # <enc> <src> [boilerplate_html]
  local enc="$1" src="$2" boiler="${3:-}" tok enc_visible enc_shell boiler_shell=""
  local stoplist='^(doctype|html|head|body|title|meta|link|script|style|charset|viewport|password|passphrase|protected|loading|decrypt|please|enter|button|submit|remember|window|document|function|staticrypt|leaflet|google|fonts)$'
  # Self-check: never certify the source file as its own ciphertext.
  if [ "$enc" -ef "$src" ]; then warn "guard: enc and src are the same file"; return 1; fi
  # (a) Positive: StatiCrypt ENCRYPTED-PAYLOAD markers (not merely the word "staticrypt",
  #     which a plaintext file could contain).
  grep -qiE 'staticryptEncrypted|staticryptConfig|cryptoEngine' "$enc" \
    || { warn "guard: StatiCrypt encrypted-payload markers absent"; return 1; }
  # (b) Positive: a passphrase prompt must be present (the gate the viewer hits).
  grep -qiE 'password|passphrase' "$enc" || { warn "guard: no passphrase prompt in output"; return 1; }
  # (c) STRUCTURAL fail-closed proof (casing-independent): the visible text of the
  #     published page must be near-empty. Real ciphertext shows only the prompt
  #     (~40 chars); a plaintext itinerary's visible text runs to hundreds+ of chars.
  enc_visible="$(strip_to_text "$enc" | tr -s '[:space:]' ' ' | sed 's/^ *//; s/ *$//')"
  if [ "${#enc_visible}" -gt 200 ]; then
    warn "guard: output has ${#enc_visible} visible chars (>200) — looks unencrypted"; return 1
  fi
  # (d) Negative backstop: no distinctive plaintext token from the source's visible text
  #     may appear in the published bytes (raw, scripts included) around the encrypted message.
  #     The message is hexadecimal, so a source word written only in 0-9 and a-f, such as a
  #     postcode, turns up in it by chance, and the more often the longer the page (#2696).
  #     A page has one message. A second is not StatiCrypt's, so a page with two is refused
  #     rather than read around twice.
  #     A token found is a leak UNLESS it belongs to
  #     StatiCrypt's own fixed shell vocabulary. Common itinerary words (Check, Close, Center,
  #     Already…) also occur in StatiCrypt's HTML/CSS/JS, so without subtracting that vocabulary
  #     the backstop false-aborts every real itinerary. When a boilerplate reference is supplied
  #     (a token-less decoy from the same StatiCrypt build), a token found there is boilerplate,
  #     not a leak, and is skipped; a distinctive leak token (a place/surname) is absent from
  #     the decoy and still aborts. Check (c) remains the primary structural proof.
  if [ "$(grep -oaF '"staticryptEncryptedMsgUniqueVariableName"' "$enc" | wc -l)" -gt 1 ]; then
    warn "guard: output holds more than one encrypted message, and StatiCrypt writes one"; return 1
  fi
  enc_shell="$(_published_around_message "$enc")" || { warn "guard: the published bytes could not be read"; return 1; }
  if [ -n "$boiler" ]; then boiler_shell="$(_published_around_message "$boiler")" || boiler_shell=""; fi
  while IFS= read -r tok; do
    [ -n "$tok" ] || continue
    if grep -qiF -- "$tok" <<<"$enc_shell"; then
      if [ -n "$boiler_shell" ] && grep -qiF -- "$tok" <<<"$boiler_shell"; then continue; fi
      warn "guard: plaintext token '$tok' leaked into output"; return 1
    fi
  done < <(strip_to_text "$src" \
            | grep -oE '[A-Za-z0-9]{5,}' \
            | grep -ivE "$stoplist" \
            | grep -E '[A-Z0-9]' \
            | sort -u | awk 'NR <= 80')
  return 0
}

# ═════════════════════════════════════════════════════════════════════════════
# ORGANIZER-CONFIRM GATE (#552) — ADR-003 § Decision 2
# ═════════════════════════════════════════════════════════════════════════════
# ADR-003 decided a republish gates on the ORGANIZER's confirmation, not on a system-counted quorum.
# This block holds that decision's released reading, change_confirmation_state, which migration reads
# to carry a trip's approvals over; every push that carries a page decides on publish_check, below. It is deliberately placed
# BELOW the ADR-008 guard region and ABOVE every subcommand, so it shares no hunk with either.
#
# That rule is superseded in part by ADR-029's second decision; the default configuration
# reproduces it exactly. The approval collection that replaced it (#719) extends this same
# block: SEAM S2's body, the digest primitive, and the approval sidecars and their readers.
#
# ── WHAT THE GATE MEASURES, AND WHY IT IS NOT "A PUBLISH IS HAPPENING" ────────
# The first cut of this design blocked a republish whenever a change was pending.
# That is wrong here, and the reason is structural rather than stylistic: ADR-002
# Decision 2 permits only a city-ambient client-side fetch, so ALL coordination
# state lives inside the published bytes. Showing a traveller that a change is
# pending therefore REQUIRES a publish — of a site whose itinerary content is the
# one already published, carrying a coordination marker that says pending. A gate
# keyed on publish-as-such aborts exactly that act, and the "change pending" state
# becomes unreachable.
#
# So the gate keys on ITINERARY-CONTENT CHANGE:
#   • itinerary content == what is currently published  -> nothing to confirm
#   • itinerary content moved, and no confirmation      -> abort
# A coordination-marker-only republish passes. An unapproved plan change does not.
#
# ── THE ITINERARY-CONTENT BOUNDARY, STATED SO A REVIEWER CAN SEE THE BYTES ────
# "Itinerary content" is the VISIBLE TEXT of the site render, whitespace-collapsed,
# with the coordination-notice band excised. Three parts, each grounded:
#
#   (1) VISIBLE TEXT, not the whole file. This repository already names that
#       projection as itinerary content: strip_to_text's own contract line is
#       "so the guard derives leak-tokens from itinerary *content*, not shared
#       markup." Taking the whole file, or strip_to_published_text, would put the
#       notice's CSS rule, its script branch, its `is-pending` class token and
#       every attribute value inside the digest — and a marker-only republish
#       would then read as an itinerary change, which is the deadlock again.
#       strip_to_text deletes <script>/<style> bodies wholesale and turns every
#       tag into a space, so a pure styling or scripting change moves nothing here
#       by construction. That is the property this boundary needs. This projection
#       ALSO excises C19's DECLARATION BLOCK as a construct, which strip_to_text
#       does not — see strip_to_itinerary_text — so on a render carrying that block
#       the two are deliberately not the same answer.
#   (2) WHITESPACE-COLLAPSED, so a re-indent or a markup reflow is not a plan
#       change. The collapse is verify_ciphertext check (c)'s own idiom
#       (tr -s '[:space:]' ' ' then trim), reused rather than reinvented.
#   (3) THE NOTICE BAND EXCISED. The band is visible text, so without this it
#       would sit inside the digest. It is identified by its class token, and the
#       excision is bounded — see strip_to_itinerary_text.
#
# WHAT IS OUTSIDE THE BOUNDARY, stated rather than implied: markup, C19's
# declaration block, attribute values other than the text a browser paints from them (see
# _browser_read_markup), <script> and <style> bodies. A change confined to one
# of those does not move the digest and can ride a standing confirmation. That is
# the same coverage boundary ADR-008 draws between the visible and the retrievable
# projections of the guard (which also carries a joined projection, for a word an inline tag
# split — a distinction this digest deliberately does not make), and it is
# the deliberate price of (1): pulling those surfaces in would make every CSS or
# script edit — including #551's own — read as an itinerary change. THE DECLARATION
# CLAUSE IS HONOURED BY AN EXCISION OF ITS OWN: the tag strip alone cannot collapse
# a comment whose body carries a `>`, and C19's declaration block always carries one.
# THAT EXCISION IS ANCHORED TO THE BLOCK'S DECLARED POSITION, so it is narrower than
# "comment bodies" and deliberately so: a comment ELSEWHERE in the body is left to the
# tag strip, and one whose body carries a `>` leaves residue INSIDE the digest, where a
# change to it fires the gate. Noisier, and the closed direction — the alternative read
# `<!--` as an opener inside a quoted attribute value and swallowed plan text between it
# and the next `-->`, which failed OPEN. See strip_to_itinerary_text.
#
# ── WHY A PUBLISHED BASELINE EXISTS AT ALL ───────────────────────────────────
# "Differs from what is currently published" needs a local anchor, and there is
# none to be had from the published artifact: it is ciphertext by construction,
# which is the whole point of ADR-002. Recording a fingerprint of the plaintext in
# the per-trip PUBLIC repo would be a new disclosure surface, so it is not done.
# The anchor is therefore a local sidecar in the trip dir, under the data root,
# written by the publish paths after a push succeeds. Absent, the gate has no anchor
# and the trip republishes exactly as it does today — which is also the back-compat
# property every trip published before this change relies on.
# ═════════════════════════════════════════════════════════════════════════════

# SEAM S4 — the coordination notice's class token. The engine's stamp writes the notice under
# it, as `.coord-notice.is-pending`, `.is-dropped`, `.is-updated` or `.is-preview`, into the copy of the page it
# pushes, and writes an empty notice block for `none`. stamp_placeholder_rule reads an unstamped
# page carrying the token as `class-token-present`, which is never stamped, and
# _itinerary_program excises a band carrying it. _STAMP_NOTICE_STYLE spells the token in its
# rules, and reference/site-layout-spec.md § 3 declares it, so a change to the token changes
# this line, that style and the spec together.
_COORD_NOTICE_CLASS='coord-notice'
# The excision cap, in source characters. #551 declares the band's content as "a
# static label string + the coordination-since date. Nothing else." — so a few
# hundred characters is generous. The cap is what makes the FAIL-OPEN direction
# unreachable: an unterminated or mis-shaped band matches nothing, the marker text
# stays in the digest, and a marker-only republish then reads as an itinerary
# change and ABORTS. Both failure directions land fail-closed; only an excision
# that ran PAST the band could hide a plan change, and the cap forbids it.
_COORD_NOTICE_CAP=512

# The itinerary-content projection. A SIBLING of strip_to_text, not an edit to it:
# verify_ciphertext consumes strip_to_text and #550's AC 5 holds its behaviour
# fixed, so this file's established pattern is a new projection beside it — the
# same reason strip_to_text_blocks and strip_to_published_text exist.
#
# ONE LIMB, AND WHY (#552 D10). This function shipped with strip_to_text's
# `perl … 2>/dev/null || sed -E 's/<[^>]*>/ /g'` idiom copied onto it. That idiom
# is honest THERE — strip_to_text's perl program is a tag-stripper and little else,
# so the sed limb computes approximately the same answer — and dishonest HERE,
# because the two limbs compute different things: this perl program also excises
# the coordination band, and the sed limb does not. A failing or absent perl
# therefore substituted a DIFFERENT projection into the gate's digest, silently
# (`||` reads a status, and `2>/dev/null` threw away the only message), a
# marker-only republish read as an itinerary change, and the gate aborted — which
# is operator decision D6 conditionally reinstated. Graded by group S11.
#
# The limb is REMOVED rather than taught to excise, because sed cannot express this
# program: it slurps the whole file (-0777), back-references the band's own tag name
# (\1), and BOUNDS the excision with a lazy quantifier. The bound is the single
# property that keeps the excision from running past the band into plan content — an
# over-running excision deletes plan text, the digest then reads "unchanged", and an
# unapproved change ships behind a marker. An approximate sed limb would put that one
# FAIL-OPEN direction back on the table, so there is no honest fallback to offer;
# strip_to_published_text, whose program is likewise inexpressible in sed, already has
# this shape. perl is asserted in preflight instead of assumed here.
#
# stderr is deliberately NOT discarded. The `2>/dev/null` existed to silence perl
# before falling back; with nothing to fall back to it would silence the one message
# that explains the failure. The non-zero status now reaches itinerary_digest, which
# turns it into this file's existing "nothing" answer for a projection it could not
# take — an answer the resolver reads as `undetermined`.
#
# ── THE DECLARATION BLOCK IS EXCISED BY THE CORPUS'S OWN FRONTMATTER GRAMMAR ──
# (#552, fourth remediation — AI-012, and the AI-014 wording it corrects)
#
# `s/<[^>]+>/ /g` stops at the first `>`, so it cannot collapse a comment whose body
# contains one — it consumes `<!--` through that inner `>` as if it were a tag and leaves
# the rest of the comment standing as visible text. C19's declaration rides an
# `<!-- ... -->` block, and its `artifact:` field — `required` on its own fence, and held
# equal to the selecting class's declared string by validate-artifacts.sh finding A5 —
# carries a `>` inside `outputs/<destination>-travel-site.html`. The `>` is therefore
# mandatory on every CONFORMANT render: this was the normal path, not an edge case.
# `generated:` sits in that same block and changes on every build, so a next-day republish
# carrying no itinerary change at all digested differently and the gate asked the organizer
# to confirm a routine rebuild — decision D6's content-keying collapsing back toward
# publish-keying. Graded by group S12.
#
# THIS RESTORES A BOUNDARY THIS FILE ALREADY DECLARED rather than drawing a new one: the
# boundary note above lists HTML comment bodies among the surfaces OUTSIDE the digest.
#
# WHY THE MATCH IS ANCHORED, AND WHY THE PREVIOUS `s/<!--.*?-->/ /gs` WAS NOT SAFE. That
# expression was a regex over raw text with no notion of HTML structure, so it read `<!--`
# as a comment opener WHEREVER it appeared — including inside a QUOTED ATTRIBUTE VALUE,
# where HTML5 says it is character data and not a comment at all. The lazy match then ran
# from that attribute to the next genuine `-->` and deleted everything between,
# reader-visible plan text included. THAT FAILED OPEN: a real itinerary edit inside the
# swallowed span left the digest unmoved, the gate read "content unchanged", and an
# unapproved plan change would publish behind a confirmation the organizer never gave.
# Every other residual on this gate leaves MORE in the digest and therefore ABORTS; that
# one left less, which is the one direction ADR-003 § Decision 2 cannot tolerate. Graded
# by group S13.
#
# AND THE RENDER THAT REACHED IT WAS WELL-FORMED. The note that stood in this position
# reasoned about the over-reach as though the offending render were malformed, and called
# the span taken "exactly the span the comment grammar designates for that opener". An
# `html.parser` oracle over such a render says otherwise: it reads the attribute-borne
# `<!--` as an attribute VALUE and reports TWO comments where the regex found three. The
# comment grammar designates nothing for that opener, because inside a quoted attribute
# value there is no opener. Reading the case as malformed input under-estimates its
# reachability, which is why the wording is corrected here rather than left to mislead.
#
# WHAT THE EXPRESSION MATCHES NOW: exactly the block `scripts/validate-artifacts.sh` reads.
# `va_frontmatter` locates C19's declaration with
# `NR==1 && $0 != "<!--" { exit } ... $0 == "-->" { exit }` — line 1 exactly `<!--`, and a
# terminator line that is exactly `-->`. `\A<!--\n … \n-->(?=\n|\z)` is that grammar
# written as a regex. ONE CONTRACT, TWO READERS, AGREEING BY CONSTRUCTION: this projection
# excises precisely what the validator reads as frontmatter, so the two cannot drift on
# what the declaration block is.
#
# AND THAT IS WHAT REMOVES THE ATTRIBUTE HAZARD — by construction rather than by care. The
# match can begin only at byte 0. An attribute value sits inside a tag and a tag has a `<`
# to its left, so an attribute-borne `<!--` is never at byte 0, and there is no unanchored
# comment matcher left in this program for one to catch on.
#
# WHAT IT NO LONGER MATCHES, STATED AS A COST RATHER THAN LEFT TO BE DISCOVERED. A comment
# in the BODY is no longer excised as a construct. One whose body carries no `>` is still
# collapsed wholesale by the tag strip below and never reaches the digest. One whose body
# DOES carry a `>` now leaves residue as visible text, so a change to it moves the digest
# and fires the gate. That is noisier, and it is the CLOSED direction: the organizer is
# asked to confirm something that was not a plan change, which ABORTS a republish rather
# than publishing an unapproved one. The excision is narrowed back to the requirement that
# produced it, which was never "excise every comment" but "keep C19's declaration out of
# the digest" — and the over-generalisation from the first to the second is what opened
# the hazard.
#
# EVERY OTHER SHAPE FAILS CLOSED, AND THE ANCHOR IS THE REASON. An unterminated block, a
# block that is not at line 1, and a CRLF block each fail the match, so the block stays in
# the digest, a routine republish reads as an itinerary change, and it ABORTS. Each of
# those is also REJECTED by `va_frontmatter`, so the projection and the validator disagree
# about no render. A cap is neither needed nor wanted here: the match runs from byte 0 to
# the first line-anchored `-->`, which is the validator's own terminator, and a frontmatter
# that grew past a cap would silently stop being excised.
#
# ORDER IS NO LONGER LOAD-BEARING FOR THIS LIMB, and it is kept in place rather than moved.
# The previous expression had to run after the script/style limb because a `<script>` body
# may legitimately contain the characters `<!--`, and an unanchored match would start
# there. An anchored match cannot start inside a script body, or anywhere but byte 0, so
# that ordering constraint is discharged by the anchor rather than by the sequence. The
# limb stays where it was because moving it would change no answer and cost a reader the
# diff.
#
# THE REPLACEMENT IS A SPACE, not nothing — the tag strip's idiom, and what keeps
# `foo<!--c-->bar` from digesting as a single token.
#
# A <script>/<style> BODY ENDS HERE WHERE A BROWSER ENDS IT (#2117): at the first `</` followed by the
# element's name, in any letter case, and then a tab, a line feed, a form feed, a carriage return, a
# space, a `/` or a `>`, the end tag running to its `>`. The class is written out rather than `\s`,
# because perl's `\s` also takes a vertical tab and a browser does not. Ending a body only at the
# exact tag left out the stretch between an end tag of another form and a later exact one — page
# content a reader sees — so an itinerary edit written only there left the digest unmoved and the
# gate read a changed plan as the published one: the open direction.
#
# THE COST, PAID ONCE AND STATED. A render whose body is ended by a tag of another form digests
# differently from before — with a later exact tag, because the stretch is now in the digest, and
# without one, because the body is now out of it — and so does its legacy CRC token,
# _legacy_itinerary_digest reading this projection too. Such a trip reads as changed once. On a trip
# that declares no approvers the next update or rotate stops as `unconfirmed`, or `stale` where an
# earlier confirmation is on record; since #2286 its message names the reading change, and the remedy
# is one `confirm` — not a revert, because the plan did not move. On a trip that declares approvers its approval code changes, approvals recorded for the
# old code stop counting, and the group approves once more. No shim accepts the old digest: the old
# reading is the one that misses the edit. The guard's two browser-ended readings end a body by the same
# rule (_browser_end_tags), and S32d holds the two to it; its three browser-read readings run the same step.
# Graded by S32a–S32d.
#
# THE THREE BROWSER RULES (#2285). _browser_read_markup writes the page back as a browser reads it before
# the program below runs: a <script> or <style> opener that is not a real start tag is made inert, so a
# custom element named <script-card>, or a <script> written inside a comment, an attribute value or a
# text box, no longer hides what follows it; a stray < (`arrive < 18:30`) is written as text; and the text
# a browser paints in an element's own box from an attribute is written out after its tag. Markup written
# inside a text box or a title is read as text too, as a browser shows it. The attribute text read, one
# element and attribute per entry, which S34j holds equal to the pairs %SHOWN carries:
#   READ: input value, input placeholder, input alt, textarea placeholder, option label, optgroup label, img alt
# An <input>'s value is read save where its type is one whose value is not painted as text, the type
# matched as the page writes it, with no trimming of the space around it, as a browser matches it.
# THE COST, PAID ONCE AND STATED. A render carrying any of these digests differently from before, so its
# trip reads as changed once: the gate's message names the reading change (_ITINERARY_READING is 2), one
# `confirm` clears it on a trip that declares no approvers, and on a trip that declares approvers the group
# approves once more. A render carrying none keeps its digest, because the pre-pass writes it back byte for
# byte. And a render whose digest now equals the earlier reading's digest of the plan last confirmed — an
# edit that removed exactly a construct's hidden text — passes once, as it did before this change; the
# next record taken under reading 2 ends that. Graded by S34a–S34l. The plaintext guard's seventh and eighth
# readings read the same copy, in its guard form (_browser_read_markup <file> guard), and its ninth in its render
# form (_browser_read_markup <file> render), graded by M10a–M10u.
#
# WHAT STILL STAYS OUT OF THE DIGEST, NAMED SO THIS IS NOT READ AS THE WHOLE ANSWER; the list is what has
# been found, not a proof that nothing else does:
#   (c) text a script or style draws — a map pop-up, a CSS `content:` label — which this program does
#       not read, by design: it reads the page's text, not what its code makes of it; and numbers a
#       browser generates, such as list markers from <ol start> or <li value>;
#   attribute text a browser shows outside the element's box — title tooltips, aria-* labels — and the
#       suggestions a <datalist> draws while its field has focus;
#   a document embedded through <iframe srcdoc>, which would mean reading an attribute as a page; and
#   SVG and MathML, which are read by HTML's rules.
#   OUT: title, aria-*, datalist, srcdoc, svg, mathml
# How many renders carry a construct is unmeasured: the repository tracks no render.
strip_to_itinerary_text() { # <html_file> -> visible itinerary text on stdout, or nothing on failure
  ( set -o pipefail; _browser_read_markup "$1" | _itinerary_program )
}

# THE v0.77.0 PROGRAM, MOVED HERE UNCHANGED (#2285), reading standard input. Its four substitutions are the
# ones the comment above strip_to_itinerary_text states, in that order: the band, the script-and-style limb,
# the declaration block, the tag strip. strip_to_itinerary_text runs it over _browser_read_markup's output,
# and _itinerary_digest_at_reading_1 over the raw file, which is reading 1, so there is no second copy of it.
_itinerary_program() { # stdin -> the itinerary text the v0.77.0 program reads from it, on stdout
  COORD_CLASS="$_COORD_NOTICE_CLASS" COORD_CAP="$_COORD_NOTICE_CAP" \
  perl -0777 -pe '
    my $c = quotemeta($ENV{COORD_CLASS}); my $cap = 0 + $ENV{COORD_CAP};
    s{<\s*([A-Za-z][-A-Za-z0-9]*)\b[^>]*\bclass\s*=\s*(["\x27])[^"\x27]*(?<![-\w])$c(?![-\w])[^"\x27]*\2[^>]*>.{0,$cap}?<\s*/\s*\1\s*>}{ }gis;
    s/<(script|style)\b[^>]*>.*?<\/\1(?=[\t\n\f\r \/>])[^>]*>//gis;
    s/\A<!--\n(?:.*?\n)?-->(?=\n|\z)/ /s;
    s/<[^>]+>/ /g;
  '
}

# THE READING (#2286). One number for everything between a render file and its digest: _browser_read_markup,
# _itinerary_program and strip_to_itinerary_text, the band variables _COORD_NOTICE_CLASS and
# _COORD_NOTICE_CAP the program reads, _ITINERARY_WS_SED and the normalization in itinerary_digest, and
# _digest_of. A change to what any of them computes moves it up by one, in the same change; S34h pins each
# reading's digests, and a re-pin under one reading is caught by review, not by that arm. Reading 1 is the
# v0.77.0 program over the raw file (_itinerary_digest_at_reading_1); reading 2 is that program over the
# pre-pass's output (#2285). The published and staged baselines and the confirmation record carry it as
# their last line, reading=<n>, and a record with none reads as reading 1: it was taken before this field
# existed. Approval-ledger lines do not carry it: an approval is read against the outgoing plan's code
# under an earlier reading, where one is known (_reading_measured). No verdict reads it: it chooses the
# words of an abort that has already been decided (S33g). No environment variable or argument sets it.
_ITINERARY_READING=2

# SEAM (#88) — the digest primitive, reading STDIN, and since #719 the digest an approval
# BINDS: SHA-256 over the bytes, printed as 64 lowercase hex characters (ADR-029 § Decision 5).
# One value serves the gate, the approval line the organizer shares, the code the render
# states and every approval record, so there is one function to trust rather than several.
#
# THE ADVERSARY IS REAL NOW. This body was cksum — CRC-32 plus length — on the stated ground
# that it detects change and need not resist forgery, because the trust sat with the organizer
# and nothing compared a digest across hands. An approval changes that: a traveller compares the
# code they approved with the code the published site states, and a code that a chosen edit can
# be made to collide with proves nothing. CRC-32 is constructibly collidable, so the swap this
# seam's earlier comment anticipated is taken.
#
# WHY CORE PERL. Digest::SHA ships with perl, and perl is already a dependency this file asserts
# in one place — require_perl — so the swap adds none. It also avoids the BSD-versus-GNU split
# between shasum and sha256sum, the dialect class this file documents at length above
# _epoch_of_file. The program slurps stdin EXPLICITLY and hashes the empty string on empty
# input, rather than relying on perl's -n or -0777 loop behaviour, which differs on empty input:
# an empty projection must still yield the real empty-string token, as S11d and S15e require. It
# carries no fallback limb and discards no stderr — S15i's rule for every perl program here.
#
# The CRC-32 body survives only as _legacy_digest_of below, for the legacy-baseline shim and for
# confirm's undeclared exit, which meets a legacy baseline with it (_itinerary_digest_pair).
_digest_of() { # (stdin) -> one stable identity token: SHA-256 of the bytes, 64 lowercase hex
  perl -MDigest::SHA=sha256_hex -e 'binmode STDIN; local $/; my $s = <STDIN>; $s = q() unless defined $s; print sha256_hex($s)'
}

# The pre-#719 digest primitive, kept for TWO readers of one comparison: the legacy-baseline shim,
# _baseline_matches, and confirm's undeclared exit, through _itinerary_digest_pair (#1556).
# A baseline recorded before the swap reads `<digits>-<digits>` — CRC-32 and byte length, a shape
# disjoint from 64 lowercase hex — and each reader compares it with this function's answer over the
# same projection, so a published plan that did not move is never re-read as a plan change merely
# because the digest function changed. It is never an approval's digest: no record is written with
# its token, and nothing that counts an approval calls it.
_legacy_digest_of() { # (stdin) -> the pre-#719 CRC-32-plus-length token
  cksum | awk '{ printf "%s-%s", $1, $2 }'
}

# THE ITINERARY'S WHITESPACE, PINNED (#1468 case 1). The normalization stages run under LC_ALL=C,
# so no verdict, baseline or approval code depends on the caller's locale, the rule the approval
# readers above already keep. Under a UTF-8 locale macOS `tr` counts 18 non-ASCII code points as
# [:space:] — U+00A0, U+1680, U+2000–U+200A, U+2028, U+2029, U+202F, U+205F and U+3000, Unicode's
# White_Space set less U+0085, measured over every scalar value — and C counts none of them; that
# difference was the whole locale dependence. So those 18 are rewritten to an ASCII space, byte
# for byte, before the C-locale `tr` squeezes, and a digest recorded under a UTF-8 locale on macOS
# is reproduced exactly under any locale. A UTF-8 encoding cannot occur inside another
# character's, so a byte match is a character match. Graded by S30.
_ITINERARY_WS_SED=$'s/\xc2\xa0/ /g;s/\xe1\x9a\x80/ /g;s/\xe2\x80\x80/ /g;s/\xe2\x80\x81/ /g;s/\xe2\x80\x82/ /g;s/\xe2\x80\x83/ /g;s/\xe2\x80\x84/ /g;s/\xe2\x80\x85/ /g;s/\xe2\x80\x86/ /g;s/\xe2\x80\x87/ /g;s/\xe2\x80\x88/ /g;s/\xe2\x80\x89/ /g;s/\xe2\x80\x8a/ /g;s/\xe2\x80\xa8/ /g;s/\xe2\x80\xa9/ /g;s/\xe2\x80\xaf/ /g;s/\xe2\x81\x9f/ /g;s/\xe3\x80\x80/ /g'

# The itinerary-content identity of a site render. Nothing on an unreadable file — the
# caller decides what an unreadable render means: the resolver reads it as `undetermined`,
# neither a match nor a change (#1184).
#
# A FAILED PROJECTION TAKES THAT SAME "NOTHING" PATH (#552 D10), and the projection is
# therefore run and CHECKED before the pipeline rather than inside it. Written as a
# pipeline, a projection that failed still emitted nothing INTO the pipeline, and
# `cksum` over nothing is a perfectly well-formed token (`4294967295-0`) that
# _record_digest's charset test accepts and change_confirmation_state compares. The
# gate would then be deciding from a digest that identifies no itinerary at all. So
# the status is read first, and it is the ONLY discriminator: a render whose visible
# text is legitimately empty still projects successfully and still gets that token,
# because an empty itinerary is a real identity a trip may hold. Emptiness of the
# OUTPUT means "empty render"; a non-zero STATUS means "no answer". Graded by S11b/S11d.
#
# `local text` is declared on its own line and assigned on the next, then read with an
# explicit `||` — the combined `local text="$(…)"` form returns the status of `local`
# and would mask exactly the failure this is here to catch. Same bash trap
# require_change_confirmation names below, same reason.
#
# The output is byte-identical to the pipeline it replaces for every input the
# projection can take: command substitution strips trailing newlines, which
# `tr -s '[:space:]' ' '` followed by `sed 's/ *$//'` had already collapsed and
# trimmed. That claim is about THIS function's shape and is unaffected by the comment
# excision added to strip_to_itinerary_text afterwards — which does move the token on a
# comment-bearing render, once. No published trip is exposed to that: the sidecar, the
# gate and the projection all arrive in the same unreleased milestone, so there is no
# baseline recorded under the earlier projection anywhere outside this branch. A sidecar
# written by an earlier commit OF this branch does not match and re-anchors on the next
# confirmed republish — fail-closed, and the only direction it could go.
#
# A FAILED NORMALIZATION TAKES THE SAME PATH (#1184). Before the pin above, BSD `tr` and `sed`
# under a UTF-8 locale exited 1 on a byte that is not valid UTF-8, after writing the prefix they
# had read; under LC_ALL=C neither does, and such a byte is digested as it stands. A stage can
# still fail after writing a prefix for another reason, and a digest of that prefix is a
# well-formed token for a TRUNCATED itinerary, which is fail-OPEN: a day appended after the
# last published text whose own text opens with such a byte digests equal to the baseline (the
# state reads `none-pending`) or to the confirmation record (it reads `confirmed`), and the gate
# lets an unapproved change through on either route. So the pipeline's status is read too, in
# the same way the projection's is: the command substitution carries the status of the
# whole pipeline, and a failure in any stage is "no answer".
#
# `pipefail` IS SET INSIDE THE SUBSTITUTION ITSELF, and that placement is the closure. The
# substitution inherits its caller's shell options, and a caller that sources this file can
# turn `pipefail` off after this file's own `set` line has run. Without it the status read is
# the last stage's alone, so a stage that failed after writing a prefix digests as the
# truncated itinerary and the fail-open above returns on both routes. Setting it here makes
# the read independent of that `set` line and of every caller. Success-path bytes are
# unchanged — a pipeline that succeeds prints the same token it printed before. Graded by
# S15c, and by S15k, which turns `pipefail` off in a fresh shell so this is the only one left.
itinerary_digest() { # <html_file> -> identity token, or nothing
  [ -r "${1:-}" ] || return 0
  local text dg
  text="$(strip_to_itinerary_text "$1")" || return 0
  dg="$(set -o pipefail; printf '%s' "$text" | LC_ALL=C sed "$_ITINERARY_WS_SED" | LC_ALL=C tr -s '[:space:]' ' ' | LC_ALL=C sed 's/^ *//; s/ *$//' | _digest_of)" || return 0
  printf '%s' "$dg"
}

# The same identity under the PRE-#719 digest, for the legacy-baseline shim alone. A sibling of
# itinerary_digest rather than a parameter of it, with the same shape for the same reasons: the
# projection's status is read first, and `pipefail` is set inside its own substitution, so a
# stage that fails yields NOTHING rather than a token for a truncated itinerary. The pipeline is
# duplicated rather than factored out of itinerary_digest deliberately — that function's shape is
# what groups S11 and S15 grade, and this one must not be able to move it.
_legacy_itinerary_digest() { # <html_file> -> the pre-#719 CRC-32 identity token, or nothing
  [ -r "${1:-}" ] || return 0
  local text dg
  text="$(strip_to_itinerary_text "$1")" || return 0
  dg="$(set -o pipefail; printf '%s' "$text" | LC_ALL=C sed "$_ITINERARY_WS_SED" | LC_ALL=C tr -s '[:space:]' ' ' | LC_ALL=C sed 's/^ *//; s/ *$//' | _legacy_digest_of)" || return 0
  printf '%s' "$dg"
}

# BOTH TOKENS FROM ONE READ, for confirm's undeclared exit alone (#1556; the scope-lock's
# amendment 2). The exit checks the plan it is about to record against the published baseline,
# and a baseline recorded before #719 is a CRC token, which only _legacy_itinerary_digest can
# meet. Read through itinerary_digest and then through _baseline_matches, the two tokens came
# from two reads of the render, and the shim's legacy branch read it again: the token checked
# was not the token recorded. Here one projection read yields both, so the SHA-256 token the
# exit records is the one whose plan the check found published, under either baseline shape.
# The normalization and both digest primitives are the two functions' own, run over the same
# text; neither function's shape moves (S11 and S15 grade itinerary_digest's). It prints the
# two tokens on one line, SHA-256 first, or NOTHING where either stage fails.
_itinerary_digest_pair() { # <html_file> -> "<sha256-token> <legacy-token>" from one read, or nothing
  [ -r "${1:-}" ] || return 0
  local text dg lg
  text="$(strip_to_itinerary_text "$1")" || return 0
  dg="$(set -o pipefail; printf '%s' "$text" | LC_ALL=C sed "$_ITINERARY_WS_SED" | LC_ALL=C tr -s '[:space:]' ' ' | LC_ALL=C sed 's/^ *//; s/ *$//' | _digest_of)" || return 0
  lg="$(set -o pipefail; printf '%s' "$text" | LC_ALL=C sed "$_ITINERARY_WS_SED" | LC_ALL=C tr -s '[:space:]' ' ' | LC_ALL=C sed 's/^ *//; s/ *$//' | _legacy_digest_of)" || return 0
  [ -n "$dg" ] && [ -n "$lg" ] || return 0
  printf '%s %s' "$dg" "$lg"
}

# The three sidecars, one resolver each. All three sit inside the trip dir, which
# .gitignore excludes (`trips/*`) and which no subcommand ever copies into the
# per-trip repo — so none of them is a publish surface.
#
# SEAM S1 (#550) — deliberately not load-bearing for the gate. #550 landed the
# pending change as outputs/change-summary.md (class C20) carrying a `status`
# field, not as a presence-marker file. The gate does not read it: keying on it
# would key on publish-as-such, which is exactly what this design must not do.
# cmd_confirm prints it so the organizer confirms against a named artifact.
# Since #719's item 8 the declared path's RECORD WRITER reads it too — the dates of its
# entry headings and nothing else, through _undecided_entry. The reason is the site's
# `pending` band: a change raised after the published plan's approval record was dated,
# and abandoned before any approval, leaves an entry the site's mapping reads as
# undecided, and only a record re-dated past that entry lets the band clear. On a trip that
# declares no approvers, confirm's exit reads the same headings, through _undeclared_band, for the
# same reason (#1556). `status` is
# still read by nothing: nothing ever moves it off `pending`, which is why
# skills/trip/SKILL.md § site does not read it either.
pending_change_path()     { printf '%s' "$1/outputs/change-summary.md"; }
# The pair record: the organizer's confirmation of one page for one version of the plan (ADR-059 § 3), not an approval.
change_confirmation_path() { printf '%s' "$1/.change-confirmed"; }
# The plan as of the last successful push. Put in place by published_record_commit, which _push_record calls
# after a push from publish, update and rotate, from the staged twin staged_record_path names.
published_itinerary_path() { printf '%s' "$1/.published-itinerary"; }
# The two approval sidecars (#719, ADR-029 § Decisions 2–4), under the same trip dir in the data root
# and, like the three above, never copied into the per-trip repo. The site build reads NEITHER:
# both hold roster keys, and the render may carry only the aggregate (ADR-029 § Decision 6).
#   .approvers  the declaration — who approves, and how many must; written by /trip-record .approvers
#   .approvals  the ledger — one organizer-stated record per approval or withdrawal, written ONLY by
#               confirm, by an atomic append that preserves every prior byte
approver_declaration_path() { printf '%s' "$1/.approvers"; }
approval_ledger_path()      { printf '%s' "$1/.approvals"; }
# The baseline record a push has staged and not yet put in place (#1468 D-6): the baseline's
# staged twin. published_record_stage writes it immediately before a push, and
# published_record_commit moves it over .published-itinerary after the push succeeds. It is
# present between the two, and stays wherever that move fails, so the gate can read that a push's
# record is outstanding. The previous release never opens it.
staged_record_path()       { printf '%s' "$1/.published-itinerary.next"; }

# The `digest=` line of a record, or NOTHING when the file is absent, the
# line is missing, or the token is not a well-formed digest. Folding those three
# into one empty answer is what keeps a malformed `.change-confirmed` from ever
# reading as an approval, the conservative direction for that record. The published
# baseline is read through `_baseline_record` instead, because there an empty answer
# is the permissive direction (#1468). Written as a read loop rather than a pipeline
# on purpose — a `sed ... | head -1` would be the early-exit-under-pipefail shape this
# suite's group PF grades against.
_record_digest() { # <record_file> -> digest token, or nothing
  local f="${1:-}" line tok=""
  [ -r "$f" ] || return 0
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      digest=*) tok="${line#digest=}"; break ;;
    esac
  done < "$f"
  case "$tok" in
    ''|*[!A-Za-z0-9-]*) return 0 ;;
  esac
  printf '%s' "$tok"
}

# The reading a record's digest was taken under (#2286, the constant _ITINERARY_READING): the value
# of its `reading=` line; `1` where it has none, a record written before the field existed, and where
# the file is absent or unreadable; and `?` where the value is not a whole number from 1 to 9999
# written without a leading zero, which differs from every reading an engine uses. No caller reaches
# it without first reading a usable digest from the same record. A read loop, as _record_digest is,
# for the same reason.
_record_reading() { # <record_file> -> the reading its digest was taken under: <n>, 1 where it names none, ? where unreadable
  local f="${1:-}" line v="" seen=0
  [ -r "$f" ] || { printf '1'; return 0; }
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in reading=*) v="${line#reading=}"; seen=1; break ;; esac
  done < "$f"
  if [ "$seen" -eq 0 ]; then printf '1'; return 0; fi
  case "$v" in
    [123456789]|[123456789][0123456789]|[123456789][0123456789][0123456789]|[123456789][0123456789][0123456789][0123456789]) printf '%s' "$v" ;;
    *) printf '?' ;;
  esac
}

# The published baseline, classified (#1468 case 5). Exactly one answer on stdout:
#   absent     no sidecar at the path — no file and no link. The one answer that means "never
#              recorded", and the only one THE NO-BASELINE BRANCH in SEAM S2 is reached by.
#   unusable   a sidecar is present — a file, a link (dangling or not), a directory — but no
#              baseline can be read from it: it is not a readable regular file, it has no
#              digest= line, or its token is neither 64 lowercase hex characters nor the legacy
#              <digits>-<digits> shape.
#   <token>    the recorded digest.
# ADR-007 § 2: absence and a malformed or truncated file are different conditions and never the
# same branch. _record_digest's fold put them on one branch, which for this sidecar — unlike
# .change-confirmed — is the permissive one: an unreadable baseline on a trip that declares no
# approvers read as no baseline and published whatever went out. Every caller branches on the
# VALUE printed here and none tests the path itself. Presence is existence OR a link, as
# _approval_policy reads it. The regular-file test comes before any read, so a FIFO cannot block
# the gate.
_baseline_record() { # <record_file> -> absent | unusable | the recorded digest token
  local f="${1:-}" tok
  if [ ! -e "$f" ] && [ ! -L "$f" ]; then printf 'absent'; return 0; fi
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf 'unusable'; return 0; fi
  tok="$(_record_digest "$f")"
  if [ "${#tok}" -eq 64 ]; then
    case "$tok" in *[!0123456789abcdef]*) ;; *) printf '%s' "$tok"; return 0 ;; esac
  fi
  case "$tok" in
    ''|*[!0123456789-]*|-*|*-|*-*-*) ;;
    *-*) printf '%s' "$tok"; return 0 ;;
  esac
  printf 'unusable'
  return 0
}

# ── THE APPROVAL READERS (#719, ADR-029 § Decisions 2–5) ─────────────────────────
# Pure readers over the two approval sidecars. SEAM S2's body below is their caller on the gate's
# path; confirm's declared branch and the render guard call them too. Each is a bash read loop —
# no associative array (bash 3.2) and no pipeline into an early-exiting reader (group PF) — and
# every character class is ENUMERATED rather than written as a range, so no verdict here depends
# on the locale's collation order.

# The approval policy of a trip: exactly one of `none`, `declared` or `malformed` on stdout.
#   none       neither sidecar is present — the trip is gated on the organizer's own
#              confirmation, the rule ADR-003 § Decision 2 shipped
#   declared   the declaration is present, and both files are readable and on their grammars
#   malformed  a ledger with no declaration (#718's FM-2 ii), or either file unreadable or off its
#              grammar; one warn line on stderr names the file and the rule it broke
# A file is PRESENT when it exists OR is a symbolic link, so a dangling link is present and
# unreadable rather than absent. An existence-only test would read a broken declaration as no
# declaration at all and hand the trip back to the organizer-confirm default (S16m).
# The grammars are strict and ONE bad line poisons the whole file rather than being skipped: a
# reader that skipped bad lines would let a corrupted `withdraw` drop out of the count and
# re-open an approval the organizer had withdrawn (S16g).
_approval_policy() { # <trip_dir> -> none | declared | malformed
  local trip_dir="$1" dfile lfile dpres=0 lpres=0 why
  dfile="$(approver_declaration_path "$trip_dir")"
  lfile="$(approval_ledger_path "$trip_dir")"
  if [ -e "$dfile" ] || [ -L "$dfile" ]; then dpres=1; fi
  if [ -e "$lfile" ] || [ -L "$lfile" ]; then lpres=1; fi
  if [ "$dpres" -eq 0 ] && [ "$lpres" -eq 0 ]; then printf 'none'; return 0; fi
  if [ "$dpres" -eq 0 ]; then
    warn "the approval state of $trip_dir is malformed: $lfile is present and $dfile is not. A ledger with no declaration counts no approval, so every plan change is held until the two agree."
    printf 'malformed'; return 0
  fi
  why="$(_approvers_grammar "$dfile")"
  if [ -n "$why" ]; then
    warn "the approval state of $trip_dir is malformed: $dfile — $why. Every plan change is held until it is repaired."
    printf 'malformed'; return 0
  fi
  if [ "$lpres" -eq 1 ]; then
    why="$(_approvals_grammar "$lfile")"
    if [ -n "$why" ]; then
      warn "the approval state of $trip_dir is malformed: $lfile — $why. Every plan change is held until it is repaired."
      printf 'malformed'; return 0
    fi
  fi
  printf 'declared'
  return 0
}

# The declaration's grammar (#719 EG-3). Prints the FIRST rule the file breaks, or nothing.
#   line 1      exactly `threshold=all`, or `threshold=<n>` with <n> an integer from 1 to the
#               number of approver= lines, written without a leading zero
#   lines 2..   one or more `approver=<key>`, <key> a canonical traveller key — [a-z0-9]+, the
#               normalization reference/data-architecture.md § 3.2 fixes — pairwise distinct
#   every line  newline-terminated; no blank line, no comment, no other line
# A rule names a line NUMBER and never a value: this diagnostic reaches whatever captured the
# caller's standard error, and a key is a projection of a traveller's name.
_approvers_grammar() { # <declaration_file> -> the first rule it breaks, or nothing
  local f="$1" line n=0 thr="" keys=" " nk=0 key last=0
  if [ ! -r "$f" ]; then printf 'it is present but cannot be read'; return 0; fi
  while :; do
    if ! IFS= read -r line; then
      if [ -z "$line" ]; then break; fi
      last=1
    fi
    n=$((n+1))
    if [ "$last" -eq 1 ]; then printf 'its line %d is not newline-terminated' "$n"; return 0; fi
    if [ "$n" -eq 1 ]; then
      case "$line" in
        threshold=all) thr=all ;;
        threshold=[123456789]*)
          thr="${line#threshold=}"
          case "$thr" in *[!0123456789]*) printf 'its line 1 is not threshold=all or threshold=<n>'; return 0 ;; esac ;;
        *) printf 'its line 1 is not threshold=all or threshold=<n> with <n> of 1 or more'; return 0 ;;
      esac
      continue
    fi
    case "$line" in
      approver=*) key="${line#approver=}" ;;
      *) printf 'its line %d is not an approver=<key> line' "$n"; return 0 ;;
    esac
    case "$key" in
      ''|*[!abcdefghijklmnopqrstuvwxyz0123456789]*)
        printf 'its line %d does not carry a canonical traveller key, [a-z0-9]+' "$n"; return 0 ;;
    esac
    case "$keys" in *" $key "*) printf 'its line %d declares an approver a second time' "$n"; return 0 ;; esac
    keys="$keys$key "; nk=$((nk+1))
  done < "$f"
  if [ "$n" -eq 0 ]; then printf 'it is empty, and its line 1 must be threshold=all or threshold=<n>'; return 0; fi
  if [ "$nk" -eq 0 ]; then printf 'it declares no approver= line'; return 0; fi
  if [ "$thr" != all ]; then
    if [ "${#thr}" -gt 4 ] || [ "$thr" -gt "$nk" ]; then
      printf 'its threshold is larger than the number of approvers it declares'; return 0
    fi
  fi
  return 0
}

# The ledger's grammar (#719 EG-3). Prints the FIRST rule the ledger breaks, or nothing.
# One record per line, exactly five fields separated by single spaces, and no free text:
#     organizer-stated <key> <approve|withdraw> <64 lowercase hex> <YYYY-MM-DDTHH:MM:SSZ>
# The provenance token leads every record (#719 INT-5), so no line here can be read as a
# traveller's own statement. An empty ledger conforms and counts nothing. As above, a rule
# names a line number and never a value.
_approvals_grammar() { # <ledger_file> -> the first rule it breaks, or nothing
  local f="$1" line n=0 last=0 f1 f2 f3 f4 f5 f6 D='[0123456789]'
  if [ ! -r "$f" ]; then printf 'it is present but cannot be read'; return 0; fi
  while :; do
    if ! IFS= read -r line; then
      if [ -z "$line" ]; then break; fi
      last=1
    fi
    n=$((n+1))
    if [ "$last" -eq 1 ]; then printf 'its line %d is not newline-terminated' "$n"; return 0; fi
    case "$line" in
      ''|' '*|*' '|*'  '*) printf 'its line %d is not five fields separated by single spaces' "$n"; return 0 ;;
    esac
    f1=""; f2=""; f3=""; f4=""; f5=""; f6=""
    IFS=' ' read -r f1 f2 f3 f4 f5 f6 <<<"$line"
    if [ -z "$f5" ] || [ -n "$f6" ]; then printf 'its line %d is not five fields separated by single spaces' "$n"; return 0; fi
    if [ "$f1" != 'organizer-stated' ]; then printf 'its line %d does not open with the provenance token organizer-stated' "$n"; return 0; fi
    case "$f2" in
      *[!abcdefghijklmnopqrstuvwxyz0123456789]*) printf 'its line %d does not carry a canonical traveller key, [a-z0-9]+' "$n"; return 0 ;;
    esac
    case "$f3" in approve|withdraw) ;; *) printf 'its line %d records neither approve nor withdraw' "$n"; return 0 ;; esac
    if [ "${#f4}" -ne 64 ]; then printf 'its line %d does not carry a 64-character code' "$n"; return 0; fi
    case "$f4" in *[!0123456789abcdef]*) printf 'its line %d carries a code outside lowercase hex' "$n"; return 0 ;; esac
    case "$f5" in
      $D$D$D$D-$D$D-$D${D}[T]$D$D:$D$D:$D${D}[Z]) ;;
      *) printf 'its line %d does not end in a YYYY-MM-DDTHH:MM:SSZ time' "$n"; return 0 ;;
    esac
  done < "$f"
  return 0
}

# The tally for one plan (#719 INT-1 b): "k t s" on stdout. Called only on a `declared` policy,
# so both files have already passed their grammars.
#   t  the declared threshold, with `all` read as the number of declared approvers
#   k  the number of declared approvers whose LATEST record bearing <digest> is `approve` — an
#      approval, a withdrawal and a re-approval count once, as the last of them says
#   s  1 when some declared approver holds an `approve` record for any OTHER digest: approvals
#      exist, but for a version of the plan that is no longer the one going out
# A record by a key that is not declared counts for nothing, and the count is not clipped to the
# threshold (S16c). Nothing here reads a traveller file, a person record, the derived model or a
# provenance mark (#719 INT-8): a change in anybody's engagement changes no verdict.
_approval_tally() { # <trip_dir> <digest> -> "k t s"
  local trip_dir="$1" dg="$2" dfile lfile line thr="" keys="" nk=0 k=0 s=0 key latest r f2 f3 f4
  dfile="$(approver_declaration_path "$trip_dir")"
  lfile="$(approval_ledger_path "$trip_dir")"
  if [ -r "$dfile" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in
        threshold=*) thr="${line#threshold=}" ;;
        approver=*)  keys="$keys ${line#approver=}"; nk=$((nk+1)) ;;
      esac
    done < "$dfile"
  fi
  if [ "$thr" = all ]; then thr="$nk"; fi
  # A threshold that resolves to nothing, or to zero, is never met: it is printed as a
  # non-number, which S2's own shape check reads as `unconfirmed`. The declaration's grammar
  # already refuses both; this keeps the tally from depending on that.
  case "$thr" in ''|0|*[!0123456789]*) thr=none ;; esac
  for key in $keys; do
    latest=""
    if [ -r "$lfile" ]; then
      while IFS= read -r line || [ -n "$line" ]; do
        r="${line#* }"; f2="${r%% *}"; r="${r#* }"; f3="${r%% *}"; r="${r#* }"; f4="${r%% *}"
        if [ "$f2" != "$key" ]; then continue; fi
        if [ "$f4" = "$dg" ]; then
          latest="$f3"
        elif [ "$f3" = approve ]; then
          s=1
        fi
      done < "$lfile"
    fi
    if [ "$latest" = approve ]; then k=$((k+1)); fi
  done
  printf '%s %s %s' "$k" "$thr" "$s"
  return 0
}

# THE LEGACY-BASELINE SHIM (ADR-029 § Decision 5, a requirement on #719). A published baseline
# recorded before the digest swap reads `<digits>-<digits>`, a shape disjoint from 64 lowercase
# hex, so a direct comparison with the outgoing SHA-256 digest can never be equal and every
# published trip would read as moved. So a CRC-shaped baseline is compared with the LEGACY
# projection of the outgoing render instead: equal means the published plan did not move, the
# state is `none-pending`, and the next successful push re-records the baseline in SHA-256.
# Only S2 calls this, and only with the BASELINE. A
# CRC-shaped confirmation or ledger digest is never an approval: the ledger's grammar admits 64
# hex alone, and a CRC-shaped `.change-confirmed` can never equal a 64-hex outgoing digest, so on
# a trip that declares no approvers it reads `stale`.
_baseline_matches() { # <trip_dir> <baseline-digest> <outgoing-digest> -> 0 when the outgoing plan is the published one
  local trip_dir="$1" base="$2" out="$3" legacy
  if [ -z "$base" ]; then return 1; fi
  if [ "$base" = "$out" ]; then return 0; fi
  case "$base" in
    ''|*[!0123456789-]*|-*|*-|*-*-*) return 1 ;;
    *-*) ;;
    *) return 1 ;;
  esac
  legacy="$(_legacy_itinerary_digest "$(resolve_site_html "$trip_dir")")"
  if [ -n "$legacy" ] && [ "$legacy" = "$base" ]; then return 0; fi
  return 1
}

# SEAM S2 (#88) — the resolver. Pure: reads files, no network, no TTY, no writes.
# #719 replaced THIS BODY (ADR-029 § Decisions 2–5), as ADR-010 § 5 anticipated: on a trip that
# declares approvers the verdict is the tally of organizer-stated approvals against the declared
# threshold; on a trip that declares none it is the organizer-confirm rule ADR-003 § Decision 2
# shipped, unchanged except that a legacy CRC-shaped confirmation never counts. The five-token
# contract and require_change_confirmation's body survive the replacement unchanged, and the
# allowlist-proceed case there still aborts on anything outside this vocabulary. THE EMISSION
# THE REPLACEMENT OWES (#1184) is kept: `undetermined` whenever the verdict depends on the
# outgoing render's itinerary content and that content cannot be identified — on every policy,
# the declared no-baseline branch included, and whenever a baseline sidecar is present but cannot
# be used (#1468). Group S15 grades it whatever body this function holds.
#
#   none-pending  no baseline on a trip that declares no approvers, and no other plan's record
#                 staged; OR the outgoing itinerary content is exactly what is published —
#                 directly, or through the legacy-baseline shim — and no push's record is
#                 still staged                                                        -> proceed
#   undetermined  whether the itinerary moved is UNKNOWN: a baseline sidecar is present but
#                 cannot be used (_baseline_record), on every policy; or a push's baseline
#                 record is still staged and the outgoing plan is the baseline's own,
#                 whatever plan that record names, or, with no baseline on a trip that
#                 declares no approvers, is not that record's own — where the answer would
#                 otherwise be none-pending, save on a trip that declares approvers whose
#                 approvals of the outgoing plan meet its threshold, which is confirmed
#                 (#1468 D-6); or the verdict depends on the outgoing render, and it could
#                 not be read, projected or normalized. Never written to any sidecar  -> abort
#   unconfirmed   itinerary content moved and no approval covers it: no parseable
#                 confirmation, too few declared approvals, or a malformed approval state -> abort
#   stale         itinerary content moved since it was approved                       -> abort
#   confirmed     the approval covers this exact itinerary content — the organizer's
#                 confirmation, or the declared threshold met by approvals for it     -> proceed
#
# AN UNUSABLE BASELINE ANSWERS FIRST, ON EVERY POLICY (#1468 case 5): ADR-007 § 2 makes absence
# and a malformed or truncated file different conditions and never the same branch, so only
# `absent` reaches THE NO-BASELINE BRANCH, which stays first for a trip that declares no
# approvers: with no anchor there is nothing to compare, so the answer does not depend on the
# render. A trip that DOES declare approvers is evaluated against its approvals even with no
# baseline (#718's FM-2 i) — a declaration exists to hold plan changes, and one with no anchor
# would otherwise wave every change through. A MALFORMED approval state is never the legacy
# default (FM-2 ii): it reads `unconfirmed` wherever the plan cannot be shown unchanged, and
# `none-pending` only where the outgoing plan equals the baseline, where nothing new can be
# publishing (#719 DR-2).
#
# A STAGED RECORD HOLDS THE TWO VERDICTS THAT REST ON KNOWING WHICH PLAN IS LIVE (#1468 D-6).
# published_record_stage writes .published-itinerary.next immediately before a push, and the
# committer moves it into place after; while it is present the site may carry its plan, or the plan
# of an earlier push whose record it replaced, rather than the baseline's. So the outgoing plan
# matching the baseline becomes undetermined whatever plan that record names, its own included —
# a record of the baseline's own plan is left where a push of it failed after another plan's record
# was outstanding (X-FM-2 of the #1468 amendment-2 review) — and no baseline on a trip that declares
# no approvers becomes undetermined where the outgoing plan is not that record's own. One exception:
# on a trip that declares approvers, a baseline's own plan whose approvals meet the threshold is
# confirmed, because a met threshold covers a plan whichever plan is live (CD-1 of the #1468
# amendment-1 review). On every other policy (a trip that declares no approvers, or one whose
# approval sidecars are malformed) that plan stays held, whatever the confirmation record says.
# Every other answer stands: a changed plan still needs its approval whichever plan is live, and a
# confirmation or a met threshold for it covers it whichever that is. A staged record that cannot be
# read is undetermined on every policy, as an unusable baseline is. Only `absent` leaves THE
# NO-BASELINE BRANCH where it was.
change_confirmation_state() { # <trip_dir> -> one token on stdout
  local trip_dir="$1" pol base_dg nxt_dg out_dg rec_dg k t s held=0
  pol="$(_approval_policy "$trip_dir")"
  base_dg="$(_baseline_record "$(published_itinerary_path "$trip_dir")")"
  case "$base_dg" in
    absent)      base_dg="" ;;                         # never recorded: THE NO-BASELINE BRANCH below
    unusable|'') printf 'undetermined'; return 0 ;;    # present but unusable, on every policy (#1468 case 5)
  esac
  nxt_dg="$(_baseline_record "$(staged_record_path "$trip_dir")")"
  case "$nxt_dg" in
    absent)      nxt_dg="" ;;                          # no push's record is outstanding
    unusable|'') printf 'undetermined'; return 0 ;;    # an outstanding record that cannot be read (#1468 D-6)
  esac
  if [ -z "$base_dg" ] && [ -z "$nxt_dg" ]; then
    case "$pol" in
      none)      printf 'none-pending'; return 0 ;;   # the shipped first branch, undeclared trips only
      malformed) printf 'unconfirmed';  return 0 ;;   # FM-2: never the legacy default
    esac                                              # declared: FM-2(i), evaluated below
  fi
  out_dg="$(itinerary_digest "$(resolve_site_html "$trip_dir")")"
  if [ -z "$out_dg" ]; then printf 'undetermined'; return 0; fi
  # A push's record is outstanding and this is not that push's plan. On a trip with no baseline that
  # declares no approvers, which plan the site carries is then unknown, so the ungated verdict cannot
  # be given (#1468 D-6). The unchanged verdict below is held whatever plan the record names (X-FM-2).
  if [ -n "$nxt_dg" ] && [ "$nxt_dg" != "$out_dg" ]; then held=1; fi
  if [ -n "$base_dg" ] && _baseline_matches "$trip_dir" "$base_dg" "$out_dg"; then
    if [ -z "$nxt_dg" ]; then printf 'none-pending'; return 0; fi
    # Held on the baseline's own plan while a push's record is outstanding, whichever plan that record
    # names: a record of this same plan is left where a push of it failed after another plan's record
    # was outstanding, and that other plan may be the one live (X-FM-2 of the #1468 amendment-2
    # review). A trip that declares approvers is not held where that plan's own approvals meet the
    # threshold: a met threshold covers a plan whichever plan is live (CD-1 of the #1468 amendment-1
    # review). Every other policy, and a shortfall, is held.
    if [ "$pol" = declared ]; then
      read -r k t s <<<"$(_approval_tally "$trip_dir" "$out_dg")"
      case "$k$t" in
        ''|*[!0123456789]*) ;;
        *) if [ "$k" -ge "$t" ]; then printf 'confirmed'; return 0; fi ;;
      esac
    fi
    printf 'undetermined'; return 0
  fi
  if [ -z "$base_dg" ] && [ "$pol" = none ]; then    # no baseline, and a push's record outstanding
    if [ "$held" -eq 1 ]; then printf 'undetermined'; else printf 'none-pending'; fi
    return 0
  fi
  case "$pol" in
    malformed) printf 'unconfirmed'; return 0 ;;
    declared)
      read -r k t s <<<"$(_approval_tally "$trip_dir" "$out_dg")"
      case "$k$t" in ''|*[!0123456789]*) printf 'unconfirmed'; return 0 ;; esac
      if [ "$k" -ge "$t" ]; then printf 'confirmed'; return 0; fi
      if [ "$s" = 1 ]; then printf 'stale'; return 0; fi
      printf 'unconfirmed'; return 0 ;;
  esac
  # none — the organizer-confirm rule ADR-003 § Decision 2 shipped. A legacy (CRC-shaped)
  # record never equals a 64-hex digest, so it reads `stale` and never counts.
  rec_dg="$(_record_digest "$(change_confirmation_path "$trip_dir")")"
  if [ -z "$rec_dg" ]; then printf 'unconfirmed'; return 0; fi
  if [ "$rec_dg" = "$out_dg" ]; then printf 'confirmed'; return 0; fi
  printf 'stale'
}

# THE READING-CHANGE WORDS (#2286). The gate decides on digests alone; these choose the words of its
# `*)` abort after that verdict, and never before it. _reading_measured names the record the outgoing
# plan's state was decided from, where that record names another reading than this engine's: on a
# trip with no approvers the baseline, and `moved` when the state is stale and the confirmation was
# taken under this engine's reading; on a declared trip the baseline, then .change-confirmed, then the
# approvals on file, read by the outgoing plan's code under an earlier reading
# (_approvals_at_earlier_reading).
_reading_words() { case "$1" in '?') printf 'a reading the record does not name' ;; *) printf 'reading %s' "$1" ;; esac; }
_reading_measured() { # <trip_dir> <state> -> nothing | moved | baseline <r> | record <r> | ledger <r>
  local trip_dir="$1" state="$2" pol rb="" rr="" l
  pol="$(_approval_policy "$trip_dir" 2>/dev/null)"
  case "$(_baseline_record "$(published_itinerary_path "$trip_dir")")" in
    absent|unusable|'') ;;
    *) rb="$(_record_reading "$(published_itinerary_path "$trip_dir")")" ;;
  esac
  if [ -n "$(_record_digest "$(change_confirmation_path "$trip_dir")")" ]; then
    rr="$(_record_reading "$(change_confirmation_path "$trip_dir")")"
  fi
  case "$pol" in
    none)
      if [ -z "$rb" ] || [ "$rb" = "$_ITINERARY_READING" ]; then return 0; fi
      if [ "$state" = stale ] && [ "$rr" = "$_ITINERARY_READING" ]; then printf 'moved'; return 0; fi
      printf 'baseline %s' "$rb" ;;
    declared)
      if [ -n "$rb" ] && [ "$rb" != "$_ITINERARY_READING" ]; then printf 'baseline %s' "$rb"; return 0; fi
      if [ -n "$rr" ] && [ "$rr" != "$_ITINERARY_READING" ]; then printf 'record %s' "$rr"; return 0; fi
      l="$(_approvals_at_earlier_reading "$trip_dir")"
      if [ -n "$l" ]; then printf 'ledger %s' "$l"; fi ;;
  esac
  return 0
}
# Whether a render reads the same under a record's reading as under this engine's, and whether an
# approval on file was taken under an earlier reading: each answers only for a pair of readings it can
# show to read a render alike, and this engine knows one pair, reading 1 and reading 2. _reading_agrees
# holds for it where the render's reading-1 digest equals its reading-2 digest and _browser_end_tags leaves
# the render byte-identical, so the page reads the same under the end-tag rule before 0.69.0 as well;
# _approvals_at_earlier_reading names reading 1 where an approval on file names the outgoing plan's
# reading-1 code and that code is not its code now. Every other pair, and a step that fails, answers no or
# names nothing, and the abort then says it cannot tell, the message that claims nothing. Each status
# chooses a message, never a verdict (S33g). A record taken before 0.60.0's locale pin can differ on
# non-ASCII text in a way neither conjunct sees; for such a record the narrowed message can say the plan
# moved when only the locale reading did, which costs one check and never passes a change.
#
# The reading-1 digest repeats itinerary_digest's normalization rather than factoring it out, as
# _legacy_itinerary_digest does and for the reason stated there: itinerary_digest's shape is what groups
# S11 and S15 grade, and this function must not be able to move it.
_itinerary_digest_at_reading_1() { # <html_file> -> the digest reading 1 takes of it: _itinerary_program over the raw file
  [ -r "${1:-}" ] || return 0
  local text dg
  text="$( ( set -o pipefail; _itinerary_program < "$1" ) )" || return 0
  dg="$(set -o pipefail; printf '%s' "$text" | LC_ALL=C sed "$_ITINERARY_WS_SED" | LC_ALL=C tr -s '[:space:]' ' ' | LC_ALL=C sed 's/^ *//; s/ *$//' | _digest_of)" || return 0
  printf '%s' "$dg"
}
_reading_agrees() { # <html_file> <record-reading> -> 0 where the render reads the same under that reading as under this engine's
  [ "$2" = 1 ] && [ "$_ITINERARY_READING" = 2 ] || return 1
  [ -r "$1" ] || return 1
  local now was
  now="$(itinerary_digest "$1")"; was="$(_itinerary_digest_at_reading_1 "$1")"
  [ -n "$now" ] && [ "$now" = "$was" ] || return 1
  _browser_end_tags "$1" | cmp -s - "$1"
}
_approvals_at_earlier_reading() { # <trip_dir> -> 1 when an approval on file names the outgoing plan's code under reading 1, and that code is not its code now
  local trip_dir="$1" site now was k t s
  [ "$_ITINERARY_READING" = 2 ] || return 0
  site="$(resolve_site_html "$trip_dir" 2>/dev/null)"; now="$(itinerary_digest "$site")"; was="$(_itinerary_digest_at_reading_1 "$site")"
  [ -n "$was" ] && [ "$was" != "$now" ] || return 0
  read -r k t s <<<"$(_approval_tally "$trip_dir" "$was")"
  case "$k" in ''|*[!0123456789]*) return 0 ;; esac
  [ "$k" -ge 1 ] && printf '1'
  return 0
}
# The gate's `*)` abort (#2286), which never returns. Every record the state was decided from at this
# engine's reading, or a malformed approval state: the shipped abort, byte for byte, whose revert does
# restore the published code there. Otherwise the record named above is said to have been taken under
# another reading: the plan has moved where the render reads the same under both readings, or since a
# confirmation this engine recorded; elsewhere the gate cannot tell whether it moved, and names the one
# step, `confirm` on a trip with no approvers or approval once more on a declared one, and no revert. On a
# declared trip they say what the approvals on file for the outgoing code come to, read through
# _approval_tally as the gate reads them: none names it, or they do not yet meet the threshold (S33e).
_abort_unconfirmed() { # <trip_dir> <state> -> never returns
  local trip_dir="$1" state="$2" rm_note r what kept='' pol k t s appr_its appr_new
  pol="$(_approval_policy "$trip_dir" 2>/dev/null)"
  case "$(_baseline_record "$(published_itinerary_path "$trip_dir")")" in absent|unusable|'') ;; *) kept=' and the published plan is unchanged' ;; esac
  rm_note="$(_reading_measured "$trip_dir" "$state")"
  case "$rm_note" in
    '') die "GUARD ABORTED — the itinerary content differs from the published plan and no organizer confirmation covers it (state: ${state:-empty}). Nothing was pushed and the published plan is unchanged. Either confirm the change:  $(basename "$0") confirm ${trip_dir}  — or revert the working copy to the published plan and re-run." ;;
    moved) die "GUARD ABORTED — the itinerary content differs from the plan last confirmed, which this engine recorded, so the plan has moved since that confirmation (state: ${state}). Nothing was pushed${kept}. Confirm the change:  $(basename "$0") confirm ${trip_dir}  — and re-run update or rotate." ;;
  esac
  r="${rm_note#* }"
  case "${rm_note%% *}" in baseline) what='the published plan' ;; record) what='the plan last approved' ;; *) what='the plan the approvals on file were given for' ;; esac
  appr_its='no approval on file names its code'; appr_new='no approval on file names the new code'
  if [ "$pol" = declared ]; then
    read -r k t s <<<"$(_approval_tally "$trip_dir" "$(itinerary_digest "$(resolve_site_html "$trip_dir" 2>/dev/null)")")"
    case "$k$t" in
      ''|*[!0123456789]*) ;;
      *) if [ "$k" -ge 1 ] && [ "$k" -lt "$t" ]; then
           appr_its='the approvals on file for its code do not yet meet the threshold'
           appr_new='the approvals on file for the new code do not yet meet the threshold'
         fi ;;
    esac
  fi
  if _reading_agrees "$(resolve_site_html "$trip_dir" 2>/dev/null)" "$r"; then
    if [ "$pol" = declared ]; then
      die "GUARD ABORTED — the itinerary content differs from ${what}, which an engine that reads pages differently recorded (that engine used $(_reading_words "$r"); this one uses reading ${_ITINERARY_READING}); this page reads the same under both, so the plan itself has moved, and ${appr_its} (state: ${state}). Nothing was pushed${kept}. Check that the plan going out is the one the group should see, then ask for approval: run  $(basename "$0") confirm ${trip_dir}  at a terminal, share the approval line it prints in the group's thread, and record each reply with it. Once the approvals meet the threshold, rebuild the site and re-run update or rotate."
    fi
    die "GUARD ABORTED — the itinerary content differs from ${what}, which an engine that reads pages differently recorded (that engine used $(_reading_words "$r"); this one uses reading ${_ITINERARY_READING}); this page reads the same under both, so the plan itself has moved (state: ${state}). Nothing was pushed${kept}. Confirm the change:  $(basename "$0") confirm ${trip_dir}  — and re-run update or rotate."
  fi
  if [ "$pol" = declared ]; then
    die "GUARD ABORTED — ${what} was recorded by an engine that reads pages differently (that engine used $(_reading_words "$r"); this one uses reading ${_ITINERARY_READING}), so the plan's approval code has changed whether or not the plan has, and the gate cannot tell which; ${appr_new} (state: ${state}). Nothing was pushed${kept}. Check that the plan going out is the one the group should see, then ask for approval once more: run  $(basename "$0") confirm ${trip_dir}  at a terminal, share the approval line it prints in the group's thread, and record each reply with it. Once the approvals meet the threshold, rebuild the site and re-run update or rotate."
  fi
  die "GUARD ABORTED — the published plan was recorded by an engine that reads pages differently (that engine used $(_reading_words "$r"); this one uses reading ${_ITINERARY_READING}), so the plan's code has changed whether or not the plan has, and the gate cannot tell which (state: ${state}). Nothing was pushed and the published plan is unchanged. Check that the plan going out is the one you mean to publish, then confirm it once, at a terminal:  $(basename "$0") confirm ${trip_dir}  — and re-run update or rotate."
}

# SEAM S3 (#85) — THE GATE. One argument, no side effects, no TTY, no network, and
# bound to the site-HTML artifact rather than to any caller's locals — which is why
# relocating it onto #85's event-driven path is moving this one call line.
#
# THREE PROPERTIES ARE LOAD-BEARING AND MUST NOT BE VARIED:
#
#  1. `local state` is DECLARED on its own line and ASSIGNED on the next. A combined
#     `local state="$(…)"` returns the exit status of `local`, masking the command
#     substitution's status so `set -e` can never fire on it. Known bash trap.
#  2. The PROCEED SET IS THE ALLOWLIST and `*)` is the abort. Written the other way
#     round — enumerating the abort cases with a permissive default — an unknown or
#     empty token would PUBLISH. That inversion is the whole risk this design was
#     built against: with this ordering there is no value the resolver can emit,
#     including one no author anticipated and including the empty string, that
#     reaches a push. It is unreachable rather than merely tested.
#     Do NOT add a marker-only exemption branch here. Keying the gate on itinerary
#     content is what makes the marker-only republish pass; an exemption inside a
#     fail-closed guard is the failure mode this shape exists to remove.
#  3. `undetermined` HAS AN ARM OF ITS OWN, AND IT IS AN ABORT (#1184). `*)` would abort
#     on it too, but `*)`'s text asserts that the itinerary content differs — a claim
#     nobody could have computed, and exactly the fabricated statement this token exists
#     to remove. So the arm exists for its MESSAGE and not for its verdict: the proceed set
#     is unchanged, `*)` is still the default, and the arm is not an exemption. Its message
#     names whichever side the gate could not establish, read again through `_baseline_record` in
#     the order the resolver reads them: a baseline sidecar present but unusable (#1468 case 5), a
#     push's baseline record present but unreadable, the outgoing render's identity, or a push's
#     baseline record still staged (#1468 D-6). It never speaks of change in either direction,
#     because that is all the gate failed to establish. S15f and S28b grade it, and S31b and S31i.
#     `*)`'s text is chosen by _abort_unconfirmed after the verdict; it never changes which tokens
#     proceed (#2286, S33g).
require_change_confirmation() { # <trip_dir>
  local trip_dir="$1"
  local state out_dg
  state="$(change_confirmation_state "$trip_dir")"
  case "$state" in
    none-pending|confirmed) return 0 ;;
    undetermined)
      case "$(_baseline_record "$(published_itinerary_path "$trip_dir")")" in
        unusable|'') die "GUARD ABORTED — the published baseline of ${trip_dir} is present but cannot be used (state: undetermined): $(published_itinerary_path "$trip_dir") is not a readable regular file, or it carries no well-formed digest= line. The gate compares the outgoing plan with that baseline, and without it nothing could be compared, so nothing was pushed and the published site was not touched. confirm refuses this state as well. Restore read access to that file, or replace it from a backup, or delete it: on a trip that declares no approvers the next update then publishes without asking and records a new baseline, and on one that declares approvers it waits for approvals of the outgoing plan." ;;
      esac
      case "$(_baseline_record "$(staged_record_path "$trip_dir")")" in
        unusable|'') die "GUARD ABORTED — a baseline record an earlier push staged at $(staged_record_path "$trip_dir") is present but cannot be read (state: undetermined): it is not a readable regular file, or it carries no well-formed digest= line. While it is there the gate cannot tell which plan the published site carries, so it refuses every update; nothing was pushed, and the published site was not touched. confirm refuses this state as well. Repair that file, or delete it, then re-run; once it is gone the gate compares the outgoing plan with the baseline alone." ;;
      esac
      out_dg="$(itinerary_digest "$(resolve_site_html "$trip_dir")")"
      if [ -n "$out_dg" ]; then
        case "$(_baseline_record "$(staged_record_path "$trip_dir")")" in
          absent) ;;
          "$out_dg") die "GUARD ABORTED — a baseline record an earlier push staged is still outstanding at $(staged_record_path "$trip_dir") (state: undetermined), and it names the plan going out, which the published baseline records as well: that push may have reached the published site without its record being put in place, or failed after an earlier push of another plan did, so which plan the site carries is unknown, and the gate could not compare the outgoing plan with it. Nothing was pushed, and the published site was not touched. confirm refuses this state as well. While that record stands this plan stays held, so re-running update with it cannot clear the record. If the site carries the plan the published baseline records, which is this one, the record is redundant: delete that file and re-run. If it carries another plan, keep the file, because deleting it would let this plan publish over that one unasked: publish the plan the site should carry through update instead, with its confirmation or its approvals, which stages that plan's record over this one and records it; or unpublish, then publish again." ;;
          *) die "GUARD ABORTED — a baseline record an earlier push staged is still outstanding at $(staged_record_path "$trip_dir") (state: undetermined): that push may have reached the published site without its record being put in place, so which plan the site carries is unknown, and the gate could not compare the outgoing plan with it. Nothing was pushed, and the published site was not touched. confirm refuses this state as well. If the site carries the plan the published baseline records, the record is redundant: delete that file and re-run. If it carries another plan, keep the file. Re-run update with the plan the site should carry — usually the plan that push carried — with its confirmation or its approvals: that push stages its plan's record over this one and records it. Where that push was a first publish, its per-trip repository may hold no page at all: publish takes that empty repository, and update refuses it." ;;
        esac
      fi
      die "GUARD ABORTED — could not identify the itinerary content of the outgoing render of ${trip_dir} (state: undetermined): it could not be read, its itinerary text could not be projected, or that text could not be normalized; any error printed above names the cause. Nothing was pushed, and the published site was not touched. confirm refuses this state as well, because a confirmation binds to an identified itinerary and there is none: fix whichever of the three it is, then re-run." ;;
    *) _abort_unconfirmed "$trip_dir" "$state" ;;
  esac
}

# ── THE RECORDING ACT'S PRIMITIVES (#719, ADR-029 § Decisions 3 and 6) ─────────────

# A code as a traveller compares it by eye: its first eight characters, grouped in fours.
_code_prefix() { # <code> -> "xxxx xxxx"
  printf '%s %s' "${1:0:4}" "${1:4:4}"
}

# The approval line's grammar at the recording act — ADR-029 § Decision 6's R-test, with the two
# normalizations #719 chose (O-E, EG-4), neither of which can admit a byte able to carry a name, a
# need or a URL:
#   * the blanks AROUND the line are trimmed — space, tab, CR and LF, the bytes a paste or a
#     messaging service adds at the ends of a line;
#   * the verb's letter case is folded, through two enumerated patterns rather than ${v,,}
#     (bash 3.2 has none) or tr (whose classes depend on the locale).
# BETWEEN the two tokens only spaces and tabs are admitted, so a line break there makes two lines,
# and two lines are refused. The code stays strict: exactly 64 characters from an enumerated
# lowercase-hex class, so an uppercase code, a truncated or overlong code, a CRC token and a URL
# are all refused. The blank set is written out rather than taken from [[:space:]], whose members
# depend on the locale — under a UTF-8 locale it can include a non-breaking space, which this
# grammar refuses in every position.
# Prints the normalized `approve <code>` or `withdraw <code>` and returns 0; otherwise it writes
# one reason line to stderr, echoing no part of the line, and returns 1. It writes no file.
_approval_line_parse() { # <raw line> -> "verb code" on stdout, or a reason on stderr and 1
  local s="$1" ends=$' \t\r\n' mid=$' \t' verb code
  s="${s#"${s%%[!$ends]*}"}"
  s="${s%"${s##*[!$ends]}"}"
  case "$s" in
    '') printf '%s\n' "not an approval line: it is empty" >&2; return 1 ;;
    *$'\n'*|*$'\r'*) printf '%s\n' "not an approval line: it spans more than one line" >&2; return 1 ;;
  esac
  verb="${s%%[$mid]*}"
  if [ "$verb" = "$s" ]; then
    printf '%s\n' "not an approval line: it has one word, and an approval line is a verb and a 64-character code" >&2; return 1
  fi
  code="${s#"$verb"}"
  code="${code#"${code%%[!$mid]*}"}"
  case "$code" in
    *[$mid]*) printf '%s\n' "not an approval line: it has more than two words" >&2; return 1 ;;
  esac
  case "$verb" in
    [Aa][Pp][Pp][Rr][Oo][Vv][Ee]) verb=approve ;;
    [Ww][Ii][Tt][Hh][Dd][Rr][Aa][Ww]) verb=withdraw ;;
    *) printf '%s\n' "not an approval line: its first word is neither approve nor withdraw" >&2; return 1 ;;
  esac
  if [ "${#code}" -ne 64 ]; then
    printf '%s\n' "not an approval line: its code is ${#code} characters long, and a code is 64" >&2; return 1
  fi
  case "$code" in
    *[!0123456789abcdef]*) printf '%s\n' "not an approval line: its code carries a character outside lowercase 0-9 and a-f" >&2; return 1 ;;
  esac
  printf '%s %s' "$verb" "$code"
  return 0
}

# The ledger's only writer: one organizer-stated record appended, atomically. The existing bytes
# are copied into a temp file beside the ledger, one record is appended there, and the result is
# moved into place — so a failure at any step removes the temp file and leaves the ledger exactly
# as it was, and a partial line never lands (#719 INT-5, S20).
_ledger_append() { # <trip_dir> <key> <approve|withdraw> <digest> -> 0, or non-zero with nothing changed
  local f tmp
  f="$(approval_ledger_path "$1")"
  tmp="$(mktemp "${f}.XXXXXX")" || return 1
  if [ -e "$f" ]; then cat "$f" > "$tmp" || { rm -f "$tmp"; return 1; }; fi
  printf 'organizer-stated %s %s %s %s\n' "$2" "$3" "$4" "$(_iso_now)" >> "$tmp" || { rm -f "$tmp"; return 1; }
  mv -f "$tmp" "$f" || { rm -f "$tmp"; return 1; }
}

# THE CHANGE SUMMARY'S ENTRY DATES, read the one way skills/trip/SKILL.md § site's mapping reads
# them (#719, item 8 of the locked corrections — the abandoned-change exit, the operator's
# decision). 0 when outputs/change-summary.md holds an entry that mapping reads as UNDECIDED
# against <confirmed-value>: an entry whose date is later than that value's YYYY-MM-DD prefix. An
# entry is a dated heading — a line opening `## ` and then a YYYY-MM-DD date, the heading the hub
# appends for each change (agents/05-hub-planner.md § Output: outputs/change-summary.md) and the
# only part of the file the mapping reads. `status` is never read; § site records why it is not
# the signal. This is the declared writer's read of the summary; the undeclared exit reads it
# through _undeclared_band, which calls this only with a confirmed= it has read as a date; SEAM
# S2 makes none.
#
# THE FAIL DIRECTION IS "NO UNDECIDED ENTRY", and it is chosen rather than defaulted. It keeps the
# record's date, which is what the writer did before this read existed, and it can never put a
# false "recently updated" on the site: a date moves only where the mapping itself reads an entry
# as undecided. So 1 is returned when the summary is absent; when it is present but is not a
# readable regular file — a dangling link, a directory, a file that cannot be opened; and when
# <confirmed-value> does not open with a YYYY-MM-DD date to measure against. A heading that is not
# a dated entry — a deeper heading, or a date not written YYYY-MM-DD — is no entry here, as it is
# none to the mapping. The dates compare as the integers YYYYMMDD, which on well-formed dates is
# the mapping's own order and depends on no locale; the classes are enumerated for the reason the
# approval readers above give. Graded by S23i.
_undecided_entry() { # <trip_dir> <confirmed-value> -> 0 when the change summary holds an entry dated later
  local f="" line="" d="" c="${2:-}" D='[0123456789]'
  c="${c:0:10}"
  # shellcheck disable=SC2254  # $D is the spelled digit set [0123456789]; quoted, the pattern would match only its own text
  case "$c" in $D$D$D$D-$D$D-$D$D) ;; *) return 1 ;; esac
  f="$(pending_change_path "$1")"
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then return 1; fi
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      "## "$D$D$D$D-$D$D-$D$D*)
        d="${line:3:10}"
        if [ "${d//-/}" -gt "${c//-/}" ]; then return 0; fi ;;
    esac
  done < "$f"
  return 1
}

# THE UNDECLARED EXIT'S READING OF THE BAND (#1556). On a trip that declares no approvers, whether the
# site's `pending` band stands for a change the working copy no longer carries: one token on stdout,
# read the one way skills/trip/SKILL.md § site's mapping reads it.
#   held      outputs/change-summary.md holds a dated entry, and either no .change-confirmed exists
#             (no file and no link: the mapping has no approval to measure the entry against) or the
#             record's confirmed= date is earlier than an entry's (_undecided_entry)
#   clear     no readable summary, no dated entry in it, or no entry later than the record's date —
#             the mapping reads no undecided entry
#   unusable  a dated entry stands and a .change-confirmed is present but cannot be read as a dated
#             confirmation: not a readable regular file, no well-formed digest= line, or a confirmed=
#             value that does not open YYYY-MM-DD. The mapping reads the band pending there; the exit
#             refuses it and names the file, because absence and a malformed record are different
#             conditions and never the same branch (ADR-007 § 2)
# _undecided_entry's own fail direction is untouched: it is the declared writer's reading, and this
# function calls it only with a confirmed= value it has already read as a date. Read-only, and 0 on
# every path. Graded by S23j.
_undeclared_band() { # <trip_dir> -> held | clear | unusable
  local f rec line conf="" n=0 D='[0123456789]'
  f="$(pending_change_path "$1")"
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf 'clear'; return 0; fi
  while IFS= read -r line || [ -n "$line" ]; do
    # shellcheck disable=SC2254  # $D is the spelled digit set, as in _undecided_entry
    case "$line" in "## "$D$D$D$D-$D$D-$D$D*) n=1; break ;; esac
  done < "$f"
  if [ "$n" -eq 0 ]; then printf 'clear'; return 0; fi
  rec="$(change_confirmation_path "$1")"
  if [ ! -e "$rec" ] && [ ! -L "$rec" ]; then printf 'held'; return 0; fi
  if [ ! -f "$rec" ] || [ ! -r "$rec" ] || [ -z "$(_record_digest "$rec")" ]; then printf 'unusable'; return 0; fi
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in confirmed=*) conf="${line#confirmed=}"; break ;; esac
  done < "$rec"
  # shellcheck disable=SC2254  # as above
  case "${conf:0:10}" in $D$D$D$D-$D$D-$D$D) ;; *) printf 'unusable'; return 0 ;; esac
  if _undecided_entry "$1" "$conf"; then printf 'held'; else printf 'clear'; fi
  return 0
}

# ─────────────────────────────────────────────────────────────────────────────
# THE GROUP-ONLY REFUSAL (#2155; ADR-030 § 6 safeguard 2). publish --plaintext refuses a render that
# carries a section the private-site record keeps off every public page, and it refuses by that section's
# PRESENCE — by structure, never by value, never by redaction. It runs first of the plaintext limb's content
# controls, before the per-trip repository is probed, created or pushed (cmd_publish), and once more on the
# staged copy before the commit, so
# the bytes pushed are the bytes checked: a render rebuilt between the two would otherwise reach the push
# unchecked by it (F18). The encrypted limb never runs it, as ADR-031 S4 intends: the same page ships there.
#
# THE SET IS DECLARED, AND ONLY THERE. The components are the rows of the `group-only-components` fence in
# reference/site-layout-spec.md § Group-only components, which states the criterion, the admission duty and
# the precedence. No token is written in this file — test-publish-guard.sh case L18i asserts it — so a
# component the fence admits is refused here with no edit to any shell script. The reader fails closed: a
# file that is absent or unreadable, a heading that is not found, zero rows, or more candidate rows than
# well-formed ones (a partial read, as _guard_declared_candidates guards the class) is UNDETERMINED, and an
# undetermined read is refused exactly like a found section. An empty read is not an empty set.
#
# WHAT IT READS IS THE RAW PAGE, NEVER A PROJECTION. Measured at Stage 5 over thirteen fixtures: the visible
# projections see a token only in prose, and the published and shape projections see it in prose, href, id,
# data-* and title values, script strings and CSS selectors alike, so neither tells a marker from a mention.
# The scan below reads start tags, and it reads them as a browser's tokenizer does:
#   • EVERY `<` FOLLOWED BY AN ASCII LETTER STARTS ITS OWN CANDIDATE. Candidates overlap, so a quoted span in
#     an earlier candidate never hides a later tag — a loop's `i<n` and an apostrophe in a script string ahead
#     of a conformant section cannot mask it (F1). A bogus tag opened by script text can only add classes to
#     what is read, never remove one, which fails closed.
#   • ATTRIBUTES AS THE HTML TOKENIZER READS THEM. A name runs to whitespace, `/`, `>` or `=`; a value is
#     double-quoted, single-quoted, or unquoted to whitespace or `>`; `/` and a closing quote separate
#     attributes. Every `class` attribute is read, a repeated one included (a browser applies the first; the
#     refusal takes all of them, failing closed).
#   • EACH CLASS VALUE as a browser decodes it: numeric references, decimal or hexadecimal, with or without the
#     `;` and with any leading zeros, and `&Tab;`, `&NewLine;` and `&amp;`; split on HTML whitespace (tab, line
#     feed, form feed, carriage return, space); each class compared with each token case-insensitively, whole.
#   • COMMENT, SCRIPT, STYLE AND TEMPLATE BODIES ARE READ. A plaintext page's bytes are world-readable whether
#     or not a browser renders them, so a section commented out, held in a template or written into a script
#     string is still carried by the page. A second reading decodes JavaScript string escapes first (`\"`,
#     `\'`, `\uXXXX`, `\u{…}`, `\xXX`, and a backslash followed by one to three octal digits, read as a
#     sloppy-mode string literal reads it), so a section written literally into a string, its quotes or
#     brackets escaped in any of those forms, is seen; what either reading finds is refused.
#   • A NESTED DOCUMENT IS UNDETERMINED (S7-01, S7P2-01). A `srcdoc` attribute on any start tag, empty or not;
#     a `src` or `data` on an iframe, frame, object or embed, or a meta refresh URL, whose scheme is not http or
#     https; an `href`, `xlink:href`, `action` or `formaction` on an a, area, form, button or input whose
#     scheme is not http, https, mailto or tel; or an SVG `animate` or `set` whose `attributeName` is `href` or
#     `xlink:href` and whose `values`, `to`, `from` or `by` holds such a URL, each piece of `values` between
#     semicolons read as one (#2408): the browser sets it on the link the element animates. Each holds or opens a document this scan does not read — a link,
#     image-map area, form or button opens it on a reader's action, into the page or into a frame the page
#     carries by a target, a formtarget or a <base target> — so the render is refused as undetermined (status
#     5). The value is read as a browser's URL parser reads it: character references decoded (`&colon;`,
#     `&semi;`, `&comma;`, `&equals;`, `&period;`, `&plus;` and the quotes among them), tab, line feed and
#     carriage return removed, leading space and C0 controls dropped. A scheme is a letter, then letters,
#     digits, `+`, `.` or `-`, then `:`, and it is compared with the allowed ones case-insensitively. A value
#     with no scheme — relative, fragment or protocol-relative — names another document, not this page's
#     bytes, and is not this rule's. A meta refresh is a meta start tag whose `http-equiv` is refresh; its URL
#     is what follows the delay (digits and dots) and one `;` or `,` in its `content`, behind an optional
#     `url=` and an optional quote, as the HTML refresh parser reads it. A conformant render carries none of
#     these but its http, https, mailto and tel links. The test that needs a tag name is applied after each
#     candidate's walk, from tag-independent flags remembered beside the class mask, so a tail an earlier
#     candidate walked first cannot hide a later iframe's `src`, a meta's refresh or a link's `href`; the tag
#     name is read only when it is seven bytes or fewer, so a candidate inside a long shared name costs nothing
#     (case L18m-run).
#   • A RENDER OPENING WITH A UTF-16 OR UTF-32 BYTE-ORDER MARK IS UNDETERMINED (S7-08). A browser decodes it by
#     the mark, and this scan reads bytes as ASCII-compatible text, so it is refused (status 6), never read
#     as clean. A UTF-8 mark leaves the bytes readable and is scanned.
#   A section the scan finds is named before a nested document is reported: both refuse with status 3, and
#   the found one names more.
# COVERAGE, worded identically in § 3, the CHANGELOG and the PR body: The refusal reads the page's start tags.
# It refuses a start tag carrying a listed token as a class; a srcdoc attribute; a src or data on an iframe,
# frame, object or embed, or a meta refresh URL, whose scheme is not http or https; an href, xlink:href, action
# or formaction on an a, area, form, button or input whose scheme is not http, https, mailto or tel; an animate or
# set that sets an href or xlink:href to such a URL; and a page it cannot read in full, one opening with a UTF-16 or UTF-32 byte-order mark included. Anything else is not
# read: a script building markup at run time, an image (an SVG data: image included), group content rendered
# without its token, or any other URL.
# DECLARED RESIDUALS, that "anything else", each asserted by an arm so a change that closes or moves one updates
# this list (group N's pattern):
#   R-run  a script building markup at run time (cases L18g-a, L18g-c, L18g-atob, L18g-uri, L18g-fcc);
#   R-b    an image, an SVG data: image included, and group content rendered without its token — a
#          non-conformant build, which the § 3 render contract binds and this check cannot see, because it
#          reads structure and never content (cases L18g-svg-img, L18g-svg-css, L18g-svg-use);
#   R-url  any other URL, the coverage's own boundary (cases L18g-poster, L18g-link-href).
# A `<` and a letter in script text can open a bogus tag that picks up a class; that over-refuses the
# plaintext limb only, and the encrypted limb is the remedy.
#
# BOUNDED. Each candidate's attribute walk is remembered by position, so candidates that share a tail scan it
# once, and the scan stops at a budget of 64 bytes read per byte of page. A page that would cost more is
# UNDETERMINED and refused rather than scanned on (status 4; case L18m-budget reads that status itself).
#
# THE STATUS IS NAMED (D-2155-EXIT): 3, from refuse_group_only and nowhere else in this file, for a found
# section and for an undetermined read alike. Both have one remedy, the encrypted limb, so one status serves
# them; the message tells them apart, so a caller that must distinguish them reads it. The status is a
# constant beside the declaration's (_EXIT_GROUP_ONLY).

# The scan program. perl is asserted by preflight before any render is read. The tokens arrive through the
# environment, one space-separated list, and are compared as strings — never interpolated into a pattern.
# Status 0 prints what was found (possibly nothing); any other status is UNDETERMINED to the caller: 2 the
# render or the tokens could not be read, 4 the byte budget, 5 a nested document, 6 a UTF-16 or UTF-32 mark.
_GROUP_ONLY_SCAN='
no warnings;
my $f = $ARGV[0];
open(my $fh, "<:raw", $f) or exit 2;
local $/; my $raw = <$fh>; close $fh;
defined $raw or exit 2;
exit 6 if $raw =~ /\A(?:\xFF\xFE|\xFE\xFF|\x00\x00\xFE\xFF)/;
my @tok = split " ", lc($ENV{GROUP_ONLY_TOKENS} // "");
@tok or exit 2;
@tok <= 60 or exit 2;
my %bit; $bit{$tok[$_]} |= 1 << $_ for 0 .. $#tok;
sub cp { my $c = shift; ($c == 0 || $c > 0x10FFFF || ($c >= 0xD800 && $c <= 0xDFFF)) ? "\x{FFFD}" : chr($c) }
sub classmask {
  my $v = shift; my $m = 0;
  $v =~ s/&(?:#[xX]0*([0-9a-fA-F]{1,8})(?![0-9a-fA-F]);?|#0*([0-9]{1,9})(?![0-9]);?|(Tab|NewLine|amp|AMP);)/defined $1 ? cp(hex $1) : defined $2 ? cp($2) : $3 eq "Tab" ? "\t" : $3 eq "NewLine" ? "\n" : "&"/ge;
  $m |= ($bit{lc $_} // 0) for split /[\t\n\f\r ]+/, $v;
  return $m;
}
my %nref = (Tab => "\t", NewLine => "\n", colon => ":", semi => ";", comma => ",", equals => "=", quot => "\"", QUOT => "\"", apos => "\x27", period => ".", plus => "+", amp => "&", AMP => "&");
sub refs { my $v = shift; $v =~ s/&(?:#[xX]0*([0-9a-fA-F]{1,8})(?![0-9a-fA-F]);?|#0*([0-9]{1,9})(?![0-9]);?|(Tab|NewLine|colon|semi|comma|equals|quot|QUOT|apos|period|plus|amp|AMP);|(quot|QUOT|amp|AMP)(?![A-Za-z0-9=]))/defined $1 ? cp(hex $1) : defined $2 ? cp($2) : $nref{defined $3 ? $3 : $4}/ge; return $v }
sub scheme { my ($v, $link) = @_; $v =~ s/[\t\n\r]//g; $v =~ s/\A[\x00-\x20]+//; return 0 unless $v =~ /\A([a-z][a-z0-9+.\-]*):/i; my $s = lc $1; return ($s eq "http" || $s eq "https" || ($link && ($s eq "mailto" || $s eq "tel"))) ? 0 : 1 }
sub hrefname { my $v = refs(shift); return ($v =~ /\A[\t\n\f\r ]*(?:xlink:)?href[\t\n\f\r ]*\z/i) ? 1 : 0 }
sub animurl { for my $u (split /;/, refs(shift)) { return 1 if scheme($u, 1) } return 0 }
sub refresh { my $v = refs(shift); return ($v =~ /\A[\t\n\f\r ]*refresh[\t\n\f\r ]*\z/i) ? 1 : 0 }
sub refreshurl { my $v = refs(shift); $v =~ s/\A[\t\n\f\r ]*[0-9.]*[\t\n\f\r ]*[;,]?[\t\n\f\r ]*//; $v =~ s/\A[Uu][Rr][Ll][\t\n\f\r ]*=[\t\n\f\r ]*//; if ($v =~ /\A(["\x27])/) { my $c = $1; $v = substr($v, 1); my $i = index($v, $c); $v = substr($v, 0, $i) if $i >= 0 } return $v }
my $over = 0; my $nested = 0;
sub scan {
  my $s = shift; my $n = length $s; my $budget = 64 * $n + 1000000; my $spent = 0;
  my (@cand, %memo, %dmemo); my $mask = 0; my $tn = -1;
  while ($s =~ /<(?=[A-Za-z])/g) { push @cand, pos($s) - 1 }
  for my $p (@cand) {
    my $e;
    if ($tn > $p + 1) { $e = $tn } else { pos($s) = $p + 1; $s =~ /\G[A-Za-z][^\t\n\f\r \/>]*/gc; $e = pos($s); $spent += $e - $p; $tn = $e }
    my $tl = $e - $p - 1; my $tag = $tl <= 7 ? lc substr($s, $p + 1, $tl) : "";
    my $q = $e; my @path; my $m = 0; my $d = 0;
    while (1) {
      if (exists $memo{$q}) { $m = $memo{$q}; $d = $dmemo{$q}; last }
      pos($s) = $q; $s =~ /\G[\t\n\f\r \/]*/gc;
      if (pos($s) >= $n || $s =~ /\G>/gc) { push @path, [$q, 0, 0]; last }
      $s =~ /\G([\s\S][^\t\n\f\r \/>=]*)/gc; my $name = $1;
      $s =~ /\G[\t\n\f\r ]*/gc;
      my $val;
      if ($s =~ /\G=/gc) {
        $s =~ /\G[\t\n\f\r ]*/gc;
        if    ($s =~ /\G"([^"]*)"?/gc)        { $val = $1 }
        elsif ($s =~ /\G\x27([^\x27]*)\x27?/gc) { $val = $1 }
        elsif ($s =~ /\G(?=>)/gc)              { $val = "" }
        else  { $s =~ /\G([^\t\n\f\r >]*)/gc; $val = $1 }
      }
      my $ln = lc $name;
      $nested = 1 if $ln eq "srcdoc";
      push @path, [$q, ($ln eq "class" && defined $val) ? classmask($val) : 0, !defined $val ? 0 : ($ln eq "src" || $ln eq "data") ? scheme(refs($val)) : $ln eq "http-equiv" ? 2 * refresh($val) : $ln eq "content" ? 4 * scheme(refreshurl($val)) : ($ln eq "href" || $ln eq "xlink:href" || $ln eq "action" || $ln eq "formaction") ? 8 * scheme(refs($val), 1) : $ln eq "attributename" ? 16 * hrefname($val) : ($ln eq "values" || $ln eq "to" || $ln eq "from" || $ln eq "by") ? 32 * animurl($val) : 0];
      $spent += pos($s) - $q + 1;
      if ($spent > $budget) { $over = 1; return 0 }
      $q = pos($s);
    }
    for my $pe (reverse @path) { $m |= $pe->[1]; $d |= $pe->[2]; $memo{$pe->[0]} = $m; $dmemo{$pe->[0]} = $d }
    $mask |= $m;
    $nested = 1 if (($d & 1) && $tag =~ /\A(?:iframe|frame|object|embed)\z/) || (($d & 6) == 6 && $tag eq "meta") || (($d & 8) && $tag =~ /\A(?:a|area|form|button|input)\z/) || (($d & 48) == 48 && $tag =~ /\A(?:animate|set)\z/);
  }
  return $mask;
}
my $mask = scan($raw);
exit 4 if $over;
(my $js = $raw) =~ s/\\(?:u\{0*([0-9a-fA-F]{1,6})\}|u([0-9a-fA-F]{4})|x([0-9a-fA-F]{2})|([0-3][0-7]{0,2}|[4-7][0-7]?)|([\s\S]))/defined $1 ? cp(hex $1) : defined $2 ? cp(hex $2) : defined $3 ? chr(hex $3) : defined $4 ? chr(oct $4) : ($5 eq "n" ? "\n" : $5 eq "t" ? "\t" : $5 eq "r" ? "\r" : $5 eq "f" ? "\f" : $5)/ge;
$mask |= scan($js) if $js ne $raw;
exit 4 if $over;
exit 5 if $nested && !$mask;
print join(" ", grep { $mask & $bit{$_} } @tok), "\n";
exit 0;
'

# The fence's well-formed rows, one token per line: exactly one field, a lowercase class token. A comment row
# and a blank row are dropped; a row of any other shape is dropped here and counted by the next function, so
# the difference is visible. Shaped as _guard_declared_rows, with its explicit `return 0`.
_group_only_rows() {
  [ -f "$_GROUP_ONLY_SPEC" ] && [ -r "$_GROUP_ONLY_SPEC" ] || return 0
  fence_block "$_GROUP_ONLY_SPEC" "$_GROUP_ONLY_FENCE" "$_GROUP_ONLY_HEADING" \
    | awk 'NF == 1 && $1 ~ /^[a-z][a-z0-9-]*$/ { print $1 }'
  return 0
}
# Every row the fence offers: non-blank and non-comment, whatever its shape.
_group_only_candidates() {
  [ -f "$_GROUP_ONLY_SPEC" ] && [ -r "$_GROUP_ONLY_SPEC" ] || { printf '0'; return 0; }
  fence_block "$_GROUP_ONLY_SPEC" "$_GROUP_ONLY_FENCE" "$_GROUP_ONLY_HEADING" \
    | awk 'NF > 0 && $1 !~ /^#/ { c++ } END { print c + 0 }'
  return 0
}

# The scan program run over one render, the tokens space-joined in its environment. A function of its own,
# holding the perl invocation and nothing else, so S15i's policy reads it as the other perl programs are read:
# it discards nothing, because it has no fallback limb, and its caller reads its status.
_group_only_scan() { # <html_file> <tokens, space-joined>
  GROUP_ONLY_TOKENS="$2" perl -e "$_GROUP_ONLY_SCAN" "$1"
}

# group_only_sections <html_file> -> the listed tokens a start tag in the render carries as a class,
# space-joined, on stdout.
#   return 0  the read succeeded; an empty output is a render that carries none
#          2  UNDETERMINED — the fence could not be read, is empty or reads in part, or the render could
#             not be read or scanned, carries a nested document, or opens with a UTF-16 or UTF-32 mark;
#             the warn line names which, by the scan's status
# The scan's stderr is kept: a fail-closed control with no fallback limb says what went wrong (S15i's rule).
group_only_sections() { # <html_file>
  local html="${1:-}" go_rows go_n go_cand go_out go_rc go_why
  go_rows="$(_group_only_rows)"
  go_n="$(printf '%s' "$go_rows" | awk 'NF { c++ } END { print c + 0 }')"
  if [ "$go_n" -eq 0 ]; then
    warn "group-only: the declaration at $_GROUP_ONLY_SPEC (fence $_GROUP_ONLY_FENCE) could not be read or names no component — the set is UNDETERMINED, not empty"; return 2
  fi
  go_cand="$(_group_only_candidates)"
  if [ "${go_cand:-0}" -ne "$go_n" ]; then
    warn "group-only: the declaration at $_GROUP_ONLY_SPEC offers ${go_cand:-0} rows but only $go_n parse as one component token — a partial read is UNDETERMINED, not a smaller set"; return 2
  fi
  if [ ! -f "$html" ] || [ ! -r "$html" ]; then
    warn "group-only: the render is not a readable regular file, so whether it carries a group-only section could not be determined"; return 2
  fi
  go_out="$(_group_only_scan "$html" "$(printf '%s' "$go_rows" | tr '\n' ' ')")" && go_rc=0 || go_rc=$?
  if [ "$go_rc" -ne 0 ]; then
    case "$go_rc" in
      4) go_why="reading it would pass the scan's byte budget" ;;
      5) go_why="it carries a nested document — a srcdoc attribute; a src or data on an iframe, frame, object or embed, or a meta refresh URL, whose scheme is not http or https; an href, xlink:href, action or formaction on an a, area, form, button or input whose scheme is not http, https, mailto or tel; or an animate or set that sets an href or xlink:href to such a URL — whose markup the scan does not read" ;;
      6) go_why="it opens with a UTF-16 or UTF-32 byte-order mark, so a browser reads its bytes in an encoding the scan does not" ;;
      *) go_why="the start-tag scan of it did not complete" ;;
    esac
    warn "group-only: whether the render carries a group-only section could not be determined: $go_why (status $go_rc) — UNDETERMINED"; return 2
  fi
  printf '%s' "$go_out"
  return 0
}

# Prints the refusal in die's format and exits with the named status. The only `exit 3` in this file.
refuse_group_only() { # <message>
  printf '\033[1;31m✗ ERROR:\033[0m %s\n' "$*" >&2
  exit "$_EXIT_GROUP_ONLY"
}

# refuse_group_only_render <html_file> [<the render it is reported as>] [<a staged copy to remove first>]
# Returns 0 when the render carries no listed section and the read succeeded; otherwise refuses, by status 3,
# naming the tokens found or saying the read was undetermined. Its status is captured rather than left to
# errexit, so a caller without errexit is refused as well.
refuse_group_only_render() {
  local html="$1" shown="${2:-$1}" discard="${3:-}" found rc
  found="$(group_only_sections "$html")" && rc=0 || rc=$?
  if [ "$rc" -ne 0 ]; then
    [ -z "$discard" ] || rm -f "$discard"
    refuse_group_only "GROUP-ONLY REFUSED publish --plaintext — whether $shown carries a group-only section could not be determined: the group-only component declaration could not be read or names no component, or the render could not be read or scanned, or it carries a nested document or a byte-order mark whose content the scan does not read; the line above names the cause. A plaintext publish that cannot rule out a group-only section is refused like one that carries one. Nothing was published. Publish it encrypted: drop --plaintext."
  fi
  if [ -n "$found" ]; then
    [ -z "$discard" ] || rm -f "$discard"
    refuse_group_only "GROUP-ONLY REFUSED publish --plaintext — $shown carries the group-only section(s) $found, which never go on a public page (ADR-030 § 6 safeguard 2; reference/site-layout-spec.md § Group-only components). Nothing was published. Publish it encrypted: drop --plaintext."
  fi
  return 0
}

# ─────────────────────────────────────────────────────────────────────────────
# THE SOURCE CHECK (#2156; ADR-030 § 6 safeguard 6). Before anything is encrypted or pushed, every publish,
# update and rotate — both limbs, every phase — and every preview that puts a page up reads the files the site
# build reads and stops where one carries a value of the non-publishable field class. A render reaches a page;
# these files reach the render, so a value stopped here never reaches a page at all, private or public.
#
# WHAT IT READS, AND FROM WHERE. Two declarations, each read and never copied:
#   • the files the build reads: the `bound` rows of reference/site-layout-spec.md § 9.1's
#     `publish-contract-artifacts` fence, each a trip-relative path, a `<token>` read as `*`;
#   • the field class: every `field` row of reference/data-architecture.md § 5.6, whatever its artifact scope,
#     read through _guard_declared_rows. Its selectors are matched as labels, and its values are taken from
#     the files the rows scope — every scope a trip-relative path except the person store, whose records are
#     reached through the `person:` references the traveller files carry (trip root first, then the data root,
#     one merge hop; a longer chain is named, not followed), each read only from front matter that opens on its
#     file's first line and holds nothing but blank lines, comments and plain `key: value` lines (the front-matter
#     check, in _guard_source_key, which the page guard reads a reference through too). A `field` row added there joins both halves below with no edit here, wherever its
#     scope is a trip-relative path or the person store.
# A value is the text after a label's colon on the label's own line, after clean(), admitted by stated() —
# the guard's profile parse, through the same shared helpers. The page guard and this check read a value source
# through one function, _guard_label_lines: a leading UTF-8 byte-order mark and trailing carriage returns are
# removed, and a line is read for its label as a bound line is.
#
# FOLDING (S7P2-02, S7P2-06), worded identically in § 5.6: The check reads a bound
# file's lines, and a value source's, as UTF-8. Before matching, it reads every Unicode space separator as a space and the colons
# U+FF1A, U+FE55, U+FE13, U+2236, U+A789, U+02D0, U+0589 and U+05C3 as a colon, drops every format character and
# default-ignorable character (Unicode 17.0 category Cf and property Default_Ignorable_Code_Point; a code point a
# later version adds to either is not dropped), strips a backslash before a colon, and folds full-width and
# Arabic-Indic digits. A bound file or a value source that opens with a UTF-16
# or UTF-32 byte-order mark, or holds a NUL byte or a carriage return not followed by a line feed, stops as
# unreadable. Anything else is not folded: other scripts' letters and digits, full-width letters, other
# look-alikes, a dash in place of the colon, a label behind a marker the strip does not name, and the declared
# separators.
# The folds are fold() in _GUARD_LABEL_AWK, applied alike to every bound line, to every value-source line read for
# its label, and to every stated value; the colon set is a set, not a class, and each class's byte sequences are generated from the Unicode 17.0 database.
#
# THE TWO HALVES (D-2156-MATCH, with D-NEW-1). A bound line, folded, stops the publish when:
#   1. LABEL. Stripped of every leading list marker (bulleted or numbered), task box (`[ ]`, `[x]`), blockquote
#      marker and heading marker, in any order, and of emphasis, it is a declared selector used as a label —
#      field_hit, unchanged, reached by the folded line — with a stated value after the colon. An ordinary-word
#      value, a country, is caught only this way.
#   2. EXACT. It carries, case-folded, with emphasis and runs of whitespace normalized — the same normalization
#      applied to the values — either
#      (a) a distinctive component of a stated value: the value split at `,` `;` `·` `(` `)` `:` and `—`, a
#          component distinctive when one of its words holds three or more digits — except a component that is
#          nothing but a number of four or fewer digits (a year, a day: the trip's own), and the Documents
#          grammar's derivation stamp `checked <YYYY-MM-DD>` (agents/00-enrichment.md), which is provenance and
#          by construction the run's `generated:` date; or
#      (b) a word distinctive in itself: an email-shaped token; a run of five or more digits whose groups are
#          joined by one or two of space `.` `/` `(` `)` `+` `-`, once those are dropped (a phone or a document
#          number), compared within the line's own runs; a mixed token of six or more letters and digits
#          holding at least three digits, compared whole.
#   The two exclusions in (a), and the calendar-valid dates (b) skips, are NARROWING controls: each removes
#   values from what is matched. That is why they are here, in code behind a diff, and not in the declaration,
#   which only widens (the rule § 5.6 states for narrowing controls). A run is a calendar-valid date, and
#   skipped, only when it has two or three groups, exactly one of them a four-digit year 19xx or 20xx standing
#   first or last, and the rest read as a valid month (1–12), or a month and a day (1–31) in year-month-day,
#   day-month-year or month-day-year order (the operator's ruling on Stage 7's S7-03, option C). A number
#   grouped like a date whose groups are no calendar date — a phone number written 07 2019 55, an account
#   number written 19 2031 — is matched. The skip is what keeps (b) from becoming the full-date rule the
#   operator declined (D-NEW-1): a full date reaches the match only inside a distinctive component, so a
#   calendar-valid date carried with other words around it is a declared residual.
# The split, the normalization and the folding run under LC_ALL=C, with each multibyte character named by its
# exact bytes before an ASCII split (#2156's review, F19), so a host's locale and awk cannot move a verdict.
#
# ABSENT IS NOT UNREADABLE (D-2). A fence that reads no `bound` row, or reads in part, stops; a field class
# that reads no `field` row, or reads in part, stops. A `bound` artifact absent from the trip — no file and no
# link, as an IDEATION trip's itinerary is — is skipped and named; one present but not a readable regular
# file, or one that opens with a UTF-16 or UTF-32 byte-order mark, or holds a NUL byte or a carriage return not
# followed by a line feed, stops, naming it. A value
# source absent, or a person reference unresolvable or whose value is malformed, is named
# and contributes no values (D-2156-VALSRC): this check reads the sources of record directly, so it needs no
# freshness inference, and a present, readable source contributes its values whatever its age or its entry
# structure (#2156's review, F8). A value source present but not a readable regular file, or one that opens with
# a UTF-16 or UTF-32 byte-order mark, or holds a NUL byte or a carriage return not followed by a line feed,
# stops, named by its scope, never by a traveller file's name; so does a traveller file read for its person
# reference that is not a readable regular file, that opens with such a mark or holds such a byte, whose front
# matter opens on its first line but holds a line other than a blank line, a comment or a plain key line, or that
# has no front matter on its first line, or a space or a tab after the `---` that closes it, and from there on holds
# a minted person id, or a line opening with its key, indented or quoted, that carries a value on it or on the next
# line that is neither blank nor a comment, indented or as a sequence entry (rule (b)), which is named after the
# scope by what was found; and so does a person record that fails the same way, named as the record by what was
# found. The message names the first line of each file
# that failed the front-matter check, by the file's place in name order or the record's id (#2408); a file that
# fails on its bytes is read for no line, so none is named. A traveller file or record with no front matter
# on its first line that fails neither is a version-0 file (reference/data-architecture.md § 7.2): it is read as
# carrying no reference, and its values are harvested. Nothing it prints is a value.
#
# DECLARED RESIDUALS, worded alike in § 5.6, the CHANGELOG and the PR body; test-publish-guard.sh group L's
# L19v arms assert a shape of every residual below but the first, the third and the eighth, and its L19z arms
# the eighth. The source check does not see:
#   • an ordinary-word value restated without its label;
#   • a label mid-line, in a table cell, with a word between the selector and its colon, with a dash in place
#     of the colon, or behind a leading marker other than those the strip names;
#   • a value wrapped or paraphrased;
#   • a calendar-valid date, or any distinctive part, carried with other words around it;
#   • a number whose groups are joined otherwise than by one or two of a space, `.`, `/`, `(`, `)`, `+` and
#     `-`, such as by a comma or by three characters like ` - `;
#   • a value written in characters the folding does not fold;
#   • a value held only in a value source that is absent or unresolved, or on a value-source line the check does
#     not read as a label — it reads one as it reads a bound file's, by the same folding and the same strip, so
#     it does not read, for example, a label mid-line, in a table cell, in a code span, with a word between the
#     selector and its colon, or with a dash in place of the colon — which contributes no value, so the label
#     half alone covers it;
#   • a person reference whose merge chain runs past one hop, which is named in a note and whose second hop
#     is not read;
#   • a trip with no bound file present, which passes with every one named as absent;
#   • a person reference or merge key in a traveller file, person record or merge target with no front matter
#     on its first line, or below a closing `---` that a space or a tab follows, when no line opening with the key
#     as written, indented or quoted, carries a value on it or on the next line that is neither blank nor a
#     comment, indented or as a sequence entry, and none holds the id whole — for example a flow mapping, an
#     escaped spelling of the key, whether or not after an empty key line, or a key after a U+2028 line separator,
#     with the id escaped — which is read as carrying none.
# Over-stops fail closed: a distinctive component that happens to occur in a bound file, such as an expiry
# month and year equal to the trip's own, stops the publish, and the remedy is one edit.
#
# PLACEMENT (D-2156-PLACE). require_publish_guards runs it last, so update and rotate run it and a relocation
# of that one call line carries it, ahead of any clone and of the key write; cmd_publish runs it on both limbs
# after the group-only refusal and before the per-trip repository is probed, created or pushed. It writes
# nothing and needs no network.

# The `bound` rows' paths, one per line; and the fence's candidate and well-formed row counts, whose
# difference is a partial read. Shaped as _guard_declared_rows, with its explicit `return 0`.
_build_source_rows() {
  [ -f "$_BUILD_SOURCES_SPEC" ] && [ -r "$_BUILD_SOURCES_SPEC" ] || return 0
  fence_block "$_BUILD_SOURCES_SPEC" "$_BUILD_SOURCES_FENCE" "$_BUILD_SOURCES_HEADING" \
    | awk 'NF == 2 && $1 !~ /^#/ && $2 == "bound" { print $1 }'
  return 0
}
_build_source_candidates() {
  [ -f "$_BUILD_SOURCES_SPEC" ] && [ -r "$_BUILD_SOURCES_SPEC" ] || { printf '0'; return 0; }
  fence_block "$_BUILD_SOURCES_SPEC" "$_BUILD_SOURCES_FENCE" "$_BUILD_SOURCES_HEADING" \
    | awk 'NF > 0 && $1 !~ /^#/ { c++ } END { print c + 0 }'
  return 0
}
_build_source_wellformed() {
  [ -f "$_BUILD_SOURCES_SPEC" ] && [ -r "$_BUILD_SOURCES_SPEC" ] || { printf '0'; return 0; }
  fence_block "$_BUILD_SOURCES_SPEC" "$_BUILD_SOURCES_FENCE" "$_BUILD_SOURCES_HEADING" \
    | awk 'NF == 2 && $1 !~ /^#/ { c++ } END { print c + 0 }'
  return 0
}

# ── THE ITINERARY KEY AND THE PAGE KEY (version.read) ────────────────────────────────────────────────────
# Two primitives, read by the gate (publish_check), proposal.open, stamp.data, confirm, preview, the migration and
# the erasure carry-over.
#
# itinerary_version_read <trip_dir> prints records on stdout and returns 0 on every path:
#   itinerary <64 hex>                 the SHA-256 of the manifest below
#   page <64 hex> | page none          page_key_of the trip's newest outputs/*-travel-site.html, or none on file
#   state <pre-plan|plan> <DECIDED|UNDECIDED> | state unrecognized
#   file <path> <64 hex>               one per keyed file, sorted by path: the SHA-256 of its canonical bytes
# or, where any of that cannot be read, exactly one record and no key:
#   undetermined <cause>               the cause names the file or the fence that could not be read
#
# THE MANIFEST is the domain line, then the state line, then the file lines, each ended by one line feed:
#   travel-planner/itinerary-version/1
#   state <pre-plan|plan> <DECIDED|UNDECIDED>        (or: state unrecognized)
#   file <path> <sha256 of that file's canonical bytes>
# so the itinerary key is a pure function of the state and the canonical bytes of the keyed files.
#
# THE KEYED FILES are the `bound` rows of § 9.1's fence (_build_source_rows) present in the trip. Present
# means the path exists, or is a link; a present file that is not a readable regular file is undetermined,
# never absent. A fence read in part, or yielding no `bound` row, is undetermined. For a recognized state the
# render table (round-trip-contract-artifacts) leaves a file out where exactly one of its rows covers the
# state and that row is `excluded`, or is `rendered` with a non-empty home every component of which is in
# the group-only-components fence, read through its element fence where the home names one. No row, two
# rows, a malformed table, or an element fence that does not read: the file is keyed. A trip state that is
# absent or unrecognized keys every bound file present, and is not by itself undetermined. Two reads key
# nothing and are undetermined instead, since a key over no file is one constant that never moves: a trip
# path that is not a readable directory, and a trip in which no file is keyed.
#
# THE STATE is read from trip-context.md: exactly one `**Current mode:**` line whose trimmed value is IDEATION
# (pre-plan) or one of the four plan modes (plan), and exactly one `- **Primary destination:**` line, a
# bracketed placeholder being UNDECIDED and any other value DECIDED. Anything else is unrecognized.
#
# CANONICAL BYTES, by byte-exact rules only; no rule reads the plan's prose, and every failure of a rule
# puts more in the key:
#   1. CRLF becomes LF.
#   2. A leading front-matter block is left out where line 1 is exactly `---` and a later line is exactly
#      `---`; otherwise the whole file counts.
#   3. trip-context.md counts whole less the `##` blocks _IV_LEFT_OUT_BLOCKS names, each matched on an exact
#      heading line and running to the next line starting `## `; less, inside the block the first line of
#      _IV_DROPPED_LINE names, every line starting with its second line; and keeping, inside the left-out
#      block the first line of _IV_KEPT_SUBBLOCK names, the sub-block its second line heads, from that exact
#      line to the next line starting `## ` or `### `. A misspelt or unknown heading counts.
#   4. outputs/event-status.md, under exactly one header line equal to _IV_STATUS_HEADER, keeps the first
#      _IV_STATUS_KEEP cells of each `|` row of the table that header opens; any other header, or the header
#      more than once, and the whole file counts. The two forms carry distinct first lines, so neither can
#      equal the other.
#   5. Every other keyed file counts byte for byte.
#
# page_key_of <file> prints the SHA-256 of _PAGE_KEY_DOMAIN, a line feed, then the file's bytes as they sit on
# disk, and returns 0; or prints nothing and returns 1 where the file does not read. Nothing is excised and
# nothing is parsed. The page domain line keeps a page key from ever equalling an itinerary key, and the
# preimage is raw bytes, so it never equals the older itinerary_digest's normalized text.
#
# The block list is the operator's ruling and lives in one constant; changing the ruling changes it alone.
# The three constants are assigned, not declared readonly, so a test can measure a changed list.
_IV_DOMAIN='travel-planner/itinerary-version/1'
_PAGE_KEY_DOMAIN='travel-planner/page/1'
_IV_LEFT_OUT_BLOCKS='## Soft Preferences
## Trip Style
## Budget Posture
## Weather Context [ENRICH]
## Destination Baseline [ENRICH]
## Events & Calendar [ENRICH]
## Possible Day Trips
## Locked Elements
## Current Itinerary Status
## Validation Requirements
## Notes for All Agents
## Dietary & Health
## Hard Constraints
## Logistics'
_IV_KEPT_SUBBLOCK='## Logistics
### Effective Planning Days [DERIVED]'
_IV_DROPPED_LINE='## Accommodation
- **Booking status:**'
_IV_STATUS_HEADER='| Event ID | Venue | Event | Day | Time | Status | Requires booking? | Needs booking (derived) | Notes |'
_IV_STATUS_KEEP=5

# The one perl program behind both keys and the engine stamp. Operations: `digest <kind> <file>` and
# `canon <kind> <file>`, kind being context, status or plain; `state <file>`; `keep <spec> <mode>
# <disposition> <group-only tokens> <path>…`; `page <file>`; and, for the stamp below, `placeholders <page>`
# and `stamp <page> <notice block> <version block>`, the second exiting 4 with nothing printed where the page
# fails the placeholder rule or a block carries a placeholder or a marker string. A file that does not open
# exits 3 with nothing printed.
_IV_PROG='
use strict; use warnings;
use Digest::SHA qw(sha256_hex);
binmode STDOUT;
my $op = shift @ARGV;
exit 2 unless defined $op;
sub slurp { my ($p) = @_; exit 3 unless -f $p; open(my $h, "<:raw", $p) or exit 3; local $/; my $s = <$h>; close($h) or exit 3; return defined $s ? $s : q(); }
sub unfront { my ($s) = @_; return ($s =~ /\A---\n(?:[^\n]*\n)*?---(?:\n|\z)/) ? substr($s, $+[0]) : $s; }
sub left_out { my ($out, $blk) = @_; return $out->{$blk}; }
sub context {
  my ($s) = @_;
  my %out = map { $_ => 1 } grep { length } split /\n/, (defined $ENV{IV_LEFT_OUT} ? $ENV{IV_LEFT_OUT} : q());
  my ($subp, $subh) = split /\n/, (defined $ENV{IV_KEPT_SUB} ? $ENV{IV_KEPT_SUB} : q()), 2;
  my ($dropb, $dropp) = split /\n/, (defined $ENV{IV_DROPPED_LINE} ? $ENV{IV_DROPPED_LINE} : q()), 2;
  $subp = "\n" unless defined $subp and defined $subh and length $subh;
  $dropb = "\n" unless defined $dropb and defined $dropp and length $dropp;
  my ($blk, $insub, $o) = (q(), 0, q());
  for my $l ($s =~ /[^\n]*\n|[^\n]+\z/g) {
    my $t = $l; $t =~ s/\n\z//;
    if (substr($t, 0, 3) eq "## ") { $blk = $t; $insub = 0; }
    elsif ($blk eq $subp and substr($t, 0, 4) eq "### ") { $insub = ($t eq $subh) ? 1 : 0; }
    if (left_out(\%out, $blk)) { $o .= $l if $insub and $blk eq $subp; next; }
    next if $blk eq $dropb and index($t, $dropp) == 0;
    $o .= $l;
  }
  return $o;
}
sub status {
  my ($s) = @_;
  my $h = defined $ENV{IV_STATUS_HEADER} ? $ENV{IV_STATUS_HEADER} : q();
  my $k = defined $ENV{IV_STATUS_KEEP} ? $ENV{IV_STATUS_KEEP} : q();
  my @l = split /\n/, $s, -1;
  my $n = grep { $_ eq $h } @l;
  return "whole\n" . $s unless $n == 1 and length $h and $k =~ /\A[1-9]\z/;
  my ($in, $o) = (0, "columns\n");
  for my $t (@l) {
    if ($t eq $h) { $in = 1; $o .= "L$t\n"; next; }
    if ($in and substr($t, 0, 1) eq "|") {
      my @c = split /\|/, $t, -1;
      if (@c == 11 and substr($t, -1) eq "|" and index($t, "\\|") < 0) { $o .= "R|" . join("|", @c[1 .. $k]) . "|\n"; next; }
      $o .= "L$t\n"; next;
    }
    $in = 0; $o .= "L$t\n";
  }
  return $o;
}
sub canonical {
  my ($kind, $p) = @_;
  my $s = slurp($p); $s =~ s/\r\n/\n/g; $s = unfront($s);
  return context($s) if $kind eq "context";
  return status($s) if $kind eq "status";
  return $s;
}
sub state_of {
  my ($s) = @_; $s =~ s/\r\n/\n/g;
  my @m = ($s =~ /^\*\*Current mode:\*\*(.*)$/mg);
  my @d = ($s =~ /^- \*\*Primary destination:\*\*(.*)$/mg);
  return "unrecognized" unless @m == 1 and @d == 1;
  my ($m, $d) = ($m[0], $d[0]);
  for ($m, $d) { s/\A[ \t]+//; s/[ \t\r]+\z//; }
  my $c = $m eq "IDEATION" ? "pre-plan" : ($m =~ /\A(?:DISCOVERY|ENRICHMENT|ITERATION|RESEQUENCING)\z/ ? "plan" : q());
  return "unrecognized" unless length $c;
  return join(" ", $c, $m, ($d =~ /\A\[.*\]\z/s) ? "UNDECIDED" : "DECIDED");
}
sub fence {
  my ($lines, $tag) = @_;
  my ($n, $in, @r) = (0, 0);
  for my $x (@$lines) {
    if (not $in and $x eq "```$tag") { $n++; $in = 1; next; }
    if ($in and $x eq "```") { $in = 0; next; }
    next unless $in;
    my $t = $x; $t =~ s/\A\s+//; $t =~ s/\s+\z//;
    next if $t eq q() or substr($t, 0, 1) eq "#";
    push @r, $t;
  }
  return ($n == 1 and not $in) ? \@r : undef;
}
sub cell { my ($c, $v) = @_; for my $x (split /,/, $c) { $x =~ s/\A\s+//; $x =~ s/\s+\z//; return 1 if $x eq $v; } return 0; }
sub keep {
  my ($spec, $mode, $disp, $go, @paths) = @_;
  my %go = map { $_ => 1 } grep { length } split /\s+/, $go;
  open(my $h, "<:raw", $spec) or return @paths;
  my @L = map { my $x = $_; $x =~ s/\r?\n\z//; $x } <$h>;
  close($h);
  my $rt = fence(\@L, "round-trip-contract-artifacts");
  return @paths unless $rt;
  my @rows;
  for my $r (@$rt) { my @f = split /\s\s+/, $r; return @paths unless @f == 5; push @rows, \@f; }
  my @k;
  PATH: for my $p (@paths) {
    my @hit = grep { $_->[0] eq $p and cell($_->[1], $mode) and cell($_->[2], $disp) } @rows;
    if (@hit != 1) { push @k, $p; next; }
    next if $hit[0][3] eq "excluded";
    if ($hit[0][3] ne "rendered") { push @k, $p; next; }
    my @comp;
    for my $part (split /\|/, $hit[0][4]) {
      next if $part eq q();
      if ($part =~ /\Aelements:(.+)\z/) {
        my $ef = fence(\@L, $1);
        unless ($ef) { push @k, $p; next PATH; }
        for my $e (@$ef) {
          my @x = split /\s\s+/, $e;
          unless (@x >= 3) { push @k, $p; next PATH; }
          push @comp, grep { length } split /\|/, $x[2] if $x[1] eq "rendered";
        }
      } else { push @comp, $part; }
    }
    next if @comp and not grep { not $go{$_} } @comp;
    push @k, $p;
  }
  return @k;
}
if ($op eq "digest") { print sha256_hex(canonical($ARGV[0], $ARGV[1])); exit 0; }
if ($op eq "canon") { print canonical($ARGV[0], $ARGV[1]); exit 0; }
if ($op eq "state") { print state_of(slurp($ARGV[0])), "\n"; exit 0; }
if ($op eq "keep") { print map { "$_\n" } keep(@ARGV); exit 0; }
if ($op eq "page") { my $s = slurp($ARGV[0]); print sha256_hex($ENV{PAGE_DOMAIN} . "\n" . $s); exit 0; }
sub env_of { my ($k) = @_; return defined $ENV{$k} ? $ENV{$k} : q(); }
sub occurrences { my ($s, $n) = @_; return 0 unless length $n; my ($c, $i) = (0, 0); while (($i = index($s, $n, $i)) >= 0) { $c++; $i += length $n; } return $c; }
sub placeholders {
  my ($s) = @_;
  my @m = split /\n/, env_of("STAMP_MARKS");
  my ($ns, $vs, $cl) = (env_of("STAMP_NOTICE_SLOT"), env_of("STAMP_VERSION_SLOT"), env_of("STAMP_CLASS"));
  return "rule-unset" unless @m == 4 and 4 == grep({ length } @m) and length $ns and length $vs and length $cl;
  for my $m (@m) { return "engine-marker-present" if occurrences($s, $m); }
  return "class-token-present" if occurrences($s, $cl);
  for my $p (["notice", $ns], ["version", $vs]) {
    my $c = occurrences($s, $p->[1]);
    return "$p->[0]-placeholder-missing" if $c == 0;
    return "$p->[0]-placeholder-repeated" if $c > 1;
  }
  return "ok";
}
if ($op eq "placeholders") { print placeholders(slurp($ARGV[0])), "\n"; exit 0; }
if ($op eq "stamp") {
  my $pg = slurp($ARGV[0]);
  my @m = split /\n/, env_of("STAMP_MARKS");
  my ($ns, $vs) = (env_of("STAMP_NOTICE_SLOT"), env_of("STAMP_VERSION_SLOT"));
  exit 4 unless @ARGV == 3 and placeholders($pg) eq "ok";
  for my $blk (@ARGV[1, 2]) { for my $x (@m, $ns, $vs) { exit 4 if occurrences($blk, $x); } }
  my @r = sort { $b->[0] <=> $a->[0] } ([index($pg, $ns), length $ns, $m[0] . $ARGV[1] . $m[1]], [index($pg, $vs), length $vs, $m[2] . $ARGV[2] . $m[3]]);
  substr($pg, $_->[0], $_->[1]) = $_->[2] for @r;
  print $pg;
  exit 0;
}
exit 2;
'

_iv_perl() { # <op> [args…] -> the program's output; its status is the program's
  IV_LEFT_OUT="$_IV_LEFT_OUT_BLOCKS" IV_KEPT_SUB="$_IV_KEPT_SUBBLOCK" IV_DROPPED_LINE="$_IV_DROPPED_LINE" \
  IV_STATUS_HEADER="$_IV_STATUS_HEADER" IV_STATUS_KEEP="$_IV_STATUS_KEEP" PAGE_DOMAIN="$_PAGE_KEY_DOMAIN" \
  STAMP_NOTICE_SLOT="$_STAMP_NOTICE_SLOT" STAMP_VERSION_SLOT="$_STAMP_VERSION_SLOT" STAMP_MARKS="$_STAMP_MARKS" \
  STAMP_CLASS="$_COORD_NOTICE_CLASS" \
    perl -e "$_IV_PROG" "$@"
}

_iv_kind() { # <bound path> -> the canonical-bytes kind its digest is taken under
  case "$1" in
    trip-context.md)         printf 'context' ;;
    outputs/event-status.md) printf 'status' ;;
    *)                       printf 'plain' ;;
  esac
}

page_key_of() { # <file> -> 64 lowercase hex, rc 0; or nothing, rc 1
  local k
  [ -f "$1" ] && [ -r "$1" ] || return 1
  k="$(_iv_perl page "$1")" || return 1
  [[ "$k" =~ ^[0-9a-f]{64}$ ]] || return 1
  printf '%s\n' "$k"
}

itinerary_version_read() { # <trip_dir> -> records on stdout (above); returns 0
  local d="$1" bound cand wf p present="" st cls disp keyed dg man key page pk files=""
  # A path that is not a readable directory keys nothing, so it never yields a key: a key over no file
  # would be the same constant for every mistyped path, and would read as unchanged.
  if ! [ -d "$d" ] || ! [ -r "$d" ] || ! [ -x "$d" ]; then
    printf 'undetermined the trip directory is not a readable directory\n'; return 0
  fi
  bound="$(_build_source_rows)"
  cand="$(_build_source_candidates)"; wf="$(_build_source_wellformed)"
  if [ -z "$bound" ]; then
    printf 'undetermined the bound rows of the publish-contract-artifacts fence read none\n'; return 0
  fi
  if [ "$cand" != "$wf" ]; then
    printf 'undetermined the publish-contract-artifacts fence reads in part: %s rows offered, %s well-formed\n' "$cand" "$wf"; return 0
  fi
  # Every bound file present is probed before any is read: present and not a readable regular file is held.
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    if [ -e "$d/$p" ] || [ -L "$d/$p" ]; then
      if [ -f "$d/$p" ] && [ -r "$d/$p" ]; then
        present="$present$p
"
      else
        printf 'undetermined %s is present and is not a readable regular file\n' "$p"; return 0
      fi
    fi
  done <<<"$bound"
  st=unrecognized
  case "$present" in
    *'trip-context.md
'*)
      if ! st="$(_iv_perl state "$d/trip-context.md")"; then
        printf 'undetermined trip-context.md did not read\n'; return 0
      fi ;;
  esac
  if [ "$st" = unrecognized ]; then
    keyed="$present"
  else
    cls="${st%% *}"; disp="${st##* }"; p="${st#* }"; p="${p% *}"
    # shellcheck disable=SC2086
    if ! keyed="$(_iv_perl keep "$_BUILD_SOURCES_SPEC" "$p" "$disp" "$(_group_only_rows | tr '\n' ' ')" $present)"; then
      keyed="$present"
    fi
    st="$cls $disp"
  fi
  if [ -z "$keyed" ]; then
    printf 'undetermined no keyed file is present\n'; return 0
  fi
  man="$_IV_DOMAIN
state $st
"
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    if ! dg="$(_iv_perl digest "$(_iv_kind "$p")" "$d/$p")" || ! [[ "$dg" =~ ^[0-9a-f]{64}$ ]]; then
      printf 'undetermined %s did not read\n' "$p"; return 0
    fi
    files="${files}file $p $dg
"
  done <<<"$(printf '%s' "$keyed" | LC_ALL=C sort)"
  man="$man$files"
  key="$(printf '%s' "$man" | _digest_of)"
  if ! [[ "$key" =~ ^[0-9a-f]{64}$ ]]; then
    printf 'undetermined the manifest did not digest\n'; return 0
  fi
  page="$(newest_site_html "$d")"
  if [ -z "$page" ]; then
    pk=none
  elif ! pk="$(page_key_of "$page")"; then
    printf 'undetermined %s did not read\n' "${page#"$d"/}"; return 0
  fi
  printf 'itinerary %s\npage %s\nstate %s\n%s' "$key" "$pk" "$st" "$files"
  return 0
}

# ── THE ENGINE STAMP (stamp.data), THE LOCAL PAGE COPY AND THE PREVIEW RECORD ───────────────────────────────
# cmd_preview stamps its preview page and writes the preview record's hosted lines; update, rotate, preview and a
# full unpublish write its removal lines. A push that carries a page stamps the copy it pushes (_push_stage), and
# one that lands keeps the page it served as the published page's copy (_push_record).
#
# THE STAMP is written into an outgoing copy of the model-written page, never into outputs/. The page carries
# _STAMP_NOTICE_SLOT and _STAMP_VERSION_SLOT, each exactly once, and stamp_page replaces those bytes with a
# block of the engine's own, bounded by the marker strings in _STAMP_MARKS (notice begin, notice end,
# version begin, version end). The placeholder rule is counted over the raw bytes by the perl op
# `placeholders`, and its clauses are tried in one order, the first that holds deciding: the rule's own
# strings unset, then a page already carrying a marker string, then one carrying the notice's class token
# (_COORD_NOTICE_CLASS), then a notice placeholder missing or repeated, then a version placeholder missing or
# repeated. A page none of them holds for reads `ok`, and only an `ok` page is stamped.
#
# The stamped page is a pure function of the page's bytes and the stamp's data: no clock, no environment and
# no file but the page is read. Replacing each marked block with its placeholder returns the page byte for
# byte; in the `none` state the notice block is empty, so the bytes come back then too. The `updated` and `dropped`
# notices carry their own 7-day decay, evaluated by the reader's browser at open against the date the state began,
# so a page stamped months ago does not still announce a recent update or a change recently dropped.
#
# THE DATA IS AN ENUM, DATES, TWO NUMBERS, A SOURCE AND A CODE, and stamp_data_ok admits a record only where
# every field has its shape, so the stamp has no slot that could carry a venue, a person or a time of day. Its
# words come from _STAMP_LABELS alone, each checked against _STAMP_LABEL_RE before it is written. A record,
# in this order:
#   state      none | pending | dropped | updated | preview
#   since      YYYY-MM-DD for pending, dropped and updated, the date the state began: the date pending and updated
#              state, and for dropped the date a push first said the change was not made, which drives its decay
#              and is not shown; `-` for none and preview
#   change     the change number, a positive whole number with no leading zero
#   published  YYYY-MM-DD, the publish date; `-` in preview
#   refreshed  YYYY-MM-DD, the date the page was refreshed; in preview, the date the preview was built
#   count      the approval count, a whole number, or `-` where the trip declares no approvers; `-` in preview
#   source     the count's source, one of _STAMP_SOURCES, where count is a number; `-` where count is `-`
#   code       the itinerary key, 64 lowercase hex, shown as a grouped eight-character prefix beside itself
# A preview carries no count, no source and no publish date, so nothing on it can read as an approval.
_STAMP_NOTICE_SLOT='<!--tp:notice-->'
_STAMP_VERSION_SLOT='<!--tp:version-->'
_STAMP_MARKS='<!--tp:notice:begin-->
<!--tp:notice:end-->
<!--tp:version:begin-->
<!--tp:version:end-->'
_STAMP_SOURCES='organizer-stated'
_STAMP_DATE_RE='^[0-9]{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$'
_STAMP_LABEL_RE='^[A-Za-z0-9 .,:-]+$'
# The stamp's words, one table, `key<TAB>text`. The app layer may reword a text; the keys, and the block each
# is written into, are the mechanism's. Where a key appears twice the first row governs; a key absent from the
# table, or a text outside _STAMP_LABEL_RE, stops the stamp.
_STAMP_LABELS='notice.pending	A change to this plan is waiting for approval, proposed
notice.updated	This plan was updated
notice.dropped.lead	The proposed change was not made. The plan published on
notice.dropped.tail	stands.
notice.preview.lead	Preview of proposed change
notice.preview.tail	Not approved. Not published.
version.change	Change
version.proposed	Proposed change
version.published	published
version.refreshed	page refreshed
version.built	built
version.awaiting	awaiting approval
version.approvals	Approvals
version.code	Code
source.organizer-stated	as stated by the organizer'
_STAMP_NOTICE_STYLE='<style>.coord-notice{display:block;box-sizing:border-box;width:100%;margin:0;padding:.75rem 1rem;text-align:center;border-bottom:1px solid currentColor}.coord-notice.is-preview{font-weight:700;border-bottom-width:3px}</style>'
_STAMP_VERSION_STYLE='<style>.tp-version{margin:1rem;font-size:.85em;opacity:.85}.tp-version code{word-break:break-all}</style>'
# Removes the `updated` or `dropped` band at open once 7 days (6048e5 ms) have passed since the date it carries in
# data-since, or where that date does not parse.
_STAMP_DECAY_SCRIPT='<script>(function(){var s=document.currentScript,b=s&&s.previousElementSibling,t;if(!b)return;t=Date.parse(b.getAttribute("data-since")+"T00:00:00Z");if(!(t>0)||Date.now()-t>=6048e5)b.parentNode.removeChild(b);})();</script>'

_stamp_label() { # <key> -> its text, rc 0; nothing, rc 1, where the key is absent or its text is off _STAMP_LABEL_RE
  local k t re="$_STAMP_LABEL_RE"
  while IFS='	' read -r k t; do
    [ "$k" = "$1" ] || continue
    [[ "$t" =~ $re ]] || return 1
    printf '%s' "$t"
    return 0
  done <<< "$_STAMP_LABELS"
  return 1
}

stamp_data_ok() { # <state> <since> <change> <published> <refreshed> <count> <source> <code> -> rc 0 where every field has its shape
  local d="$_STAMP_DATE_RE" n='^[1-9][0-9]*$' w='^(0|[1-9][0-9]*)$' h='^[0-9a-f]{64}$' s
  [ "$#" -eq 8 ] || return 1
  [[ "$3" =~ $n ]] && [[ "$5" =~ $d ]] && [[ "$8" =~ $h ]] || return 1
  case "$1" in
    pending|updated|dropped) [[ "$2" =~ $d ]] || return 1 ;;
    none|preview)    [ "$2" = - ] || return 1 ;;
    *)               return 1 ;;
  esac
  if [ "$1" = preview ]; then
    [ "$4" = - ] && [ "$6" = - ] && [ "$7" = - ]
    return
  fi
  [[ "$4" =~ $d ]] || return 1
  if [ "$6" = - ]; then
    [ "$7" = - ]
    return
  fi
  [[ "$6" =~ $w ]] || return 1
  for s in $_STAMP_SOURCES; do
    [ "$7" != "$s" ] || return 0
  done
  return 1
}

# The notice state of the site, from three facts the gate's records hold: whether a proposal is open, whether the
# published version replaced an earlier one, and whether the record says a proposed change was not made. An open
# proposal outranks a dropped change, and a dropped change a recent update; an input that is neither yes nor no
# prints nothing and returns 1. The preview state is never derived: only a preview takes it.
stamp_state_of() { # <proposal open: yes|no> <the published version replaced an earlier one: yes|no> <a change was dropped: yes|no> -> pending | dropped | updated | none
  case "$1" in yes|no) ;; *) return 1 ;; esac
  case "$2" in yes|no) ;; *) return 1 ;; esac
  case "${3:-}" in yes|no) ;; *) return 1 ;; esac
  if [ "$1" = yes ]; then printf 'pending'
  elif [ "$3" = yes ]; then printf 'dropped'
  elif [ "$2" = yes ]; then printf 'updated'
  else printf 'none'
  fi
}

_stamp_notice_block() { # <state> <since> <change> <published> -> the notice block, empty for none; rc 1 where a label fails
  local a b
  case "$1" in
    none) return 0 ;;
    pending)
      a="$(_stamp_label notice.pending)" || return 1
      printf '%s<div class="%s is-pending" role="status"><span>%s</span> <time datetime="%s">%s</time></div>' \
        "$_STAMP_NOTICE_STYLE" "$_COORD_NOTICE_CLASS" "$a" "$2" "$2" ;;
    updated)
      a="$(_stamp_label notice.updated)" || return 1
      printf '%s<div class="%s is-updated" role="status" data-since="%s"><span>%s</span> <time datetime="%s">%s</time></div>%s' \
        "$_STAMP_NOTICE_STYLE" "$_COORD_NOTICE_CLASS" "$2" "$a" "$2" "$2" "$_STAMP_DECAY_SCRIPT" ;;
    dropped)
      a="$(_stamp_label notice.dropped.lead)" && b="$(_stamp_label notice.dropped.tail)" || return 1
      printf '%s<div class="%s is-dropped" role="status" data-since="%s"><span>%s</span> <time datetime="%s">%s</time> <span>%s</span></div>%s' \
        "$_STAMP_NOTICE_STYLE" "$_COORD_NOTICE_CLASS" "$2" "$a" "$4" "$4" "$b" "$_STAMP_DECAY_SCRIPT" ;;
    preview)
      a="$(_stamp_label notice.preview.lead)" && b="$(_stamp_label notice.preview.tail)" || return 1
      printf '%s<div class="%s is-preview" role="status"><strong>%s %s. %s</strong></div>' \
        "$_STAMP_NOTICE_STYLE" "$_COORD_NOTICE_CLASS" "$a" "$3" "$b" ;;
    *) return 1 ;;
  esac
}

_stamp_version_block() { # <state> <change> <published> <refreshed> <count> <source> <code> -> the version line; rc 1 where a label fails
  local grp sep=' &middot; ' l1 l2 l3 l4="" l5 lc
  grp="$(_code_prefix "$7")"
  lc="$(_stamp_label version.code)" || return 1
  if [ "$1" = preview ]; then
    l1="$(_stamp_label version.proposed)" && l2="$(_stamp_label version.built)" && l3="$(_stamp_label version.awaiting)" || return 1
    printf '%s<p class="tp-version">%s %s%s%s %s%s%s%s%s <span>%s</span> <code>%s</code></p>' \
      "$_STAMP_VERSION_STYLE" "$l1" "$2" "$sep" "$l2" "$4" "$sep" "$l3" "$sep" "$lc" "$grp" "$7"
    return 0
  fi
  l1="$(_stamp_label version.change)" && l2="$(_stamp_label version.published)" && l3="$(_stamp_label version.refreshed)" || return 1
  if [ "$5" != - ]; then
    l4="$(_stamp_label version.approvals)" && l5="$(_stamp_label "source.$6")" || return 1
    l4="$sep$l4, $l5: $5"
  fi
  printf '%s<p class="tp-version">%s %s%s%s %s%s%s %s%s%s%s <span>%s</span> <code>%s</code></p>' \
    "$_STAMP_VERSION_STYLE" "$l1" "$2" "$sep" "$l2" "$3" "$sep" "$l3" "$4" "$l4" "$sep" "$lc" "$grp" "$7"
}

stamp_placeholder_rule() { # <page> -> `ok`, or the first clause of the placeholder rule the page fails; rc non-zero where it cannot be read
  _iv_perl placeholders "$1"
}

stamp_page() { # <page> <out> <stamp data record: 8 fields, above> -> rc 0 with <out> the stamped page; non-zero with <out> unchanged
  local page="$1" out="$2" rule nb vb tmp
  shift 2
  stamp_data_ok "$@" || return 1
  rule="$(stamp_placeholder_rule "$page")" || return 1
  [ "$rule" = ok ] || return 1
  nb="$(_stamp_notice_block "$1" "$2" "$3" "$4")" || return 1
  vb="$(_stamp_version_block "$1" "$3" "$4" "$5" "$6" "$7" "$8")" || return 1
  tmp="$(mktemp "$out.XXXXXX")" || return 1
  if _iv_perl stamp "$page" "$nb" "$vb" > "$tmp"; then
    mv -f "$tmp" "$out" && return 0
  fi
  rm -f "$tmp"
  return 1
}

# THE LOCAL PAGE COPY. One copy of the unstamped page last published, kept in the trip folder — which no
# subcommand copies into the per-trip repository — so a push that changes only the notice can stamp the page
# the site already serves, though the file on disk was rebuilt since. It is served only where its own page key
# equals the one asked for, so a copy that does not match the published record is never used.
published_page_copy_path() { printf '%s' "$1/.published-page"; }
keep_published_page() { # <trip_dir> <page> -> rc 0 with the copy in place; non-zero with any earlier copy unchanged
  local f tmp
  f="$(published_page_copy_path "$1")"
  [ -f "$2" ] && [ -r "$2" ] || return 1
  tmp="$(mktemp "$f.XXXXXX")" || return 1
  if cp "$2" "$tmp" && cmp -s "$2" "$tmp"; then
    mv -f "$tmp" "$f" && return 0
  fi
  rm -f "$tmp"
  return 1
}
published_page_for_key() { # <trip_dir> <page key> -> the copy's path, rc 0, where its page key equals <page key>; nothing, rc 1, otherwise
  local f k h='^[0-9a-f]{64}$'
  [[ "$2" =~ $h ]] || return 1
  f="$(published_page_copy_path "$1")"
  k="$(page_key_of "$f")" || return 1
  [ "$k" = "$2" ] || return 1
  printf '%s\n' "$f"
}

# THE PREVIEW RECORD, local and append-only, in the trip folder; it never leaves the machine. Two line shapes:
#   preview <N> <itinerary key> <page key> <time> hosted <commit>
#   preview-removed <N> <time> <commit | -> <cause>
# N is the proposed change's number; the keys are 64 lowercase hex; <time> is _iso_now's; <commit> is 40 or 64
# lowercase hex, and `-` only where the cause is `unpublish`, which deletes the repository and leaves no commit
# to name. <cause> is one of _PREVIEW_REMOVAL_CAUSES. Each line is appended whole, by copy, append and rename.
_PREVIEW_REMOVAL_CAUSES='replaced published closed rotate rotation-finished remove unpublish erase'
preview_record_path() { printf '%s' "$1/.previews"; }
_preview_append() { # <trip_dir> <line> -> 0, or non-zero with nothing changed
  local f tmp
  f="$(preview_record_path "$1")"
  tmp="$(mktemp "$f.XXXXXX")" || return 1
  if [ -e "$f" ]; then cat "$f" > "$tmp" || { rm -f "$tmp"; return 1; }; fi
  printf '%s\n' "$2" >> "$tmp" || { rm -f "$tmp"; return 1; }
  mv -f "$tmp" "$f" || { rm -f "$tmp"; return 1; }
}
_preview_cause_ok() { # <cause> -> rc 0 where it is one of _PREVIEW_REMOVAL_CAUSES
  local c
  for c in $_PREVIEW_REMOVAL_CAUSES; do
    [ "$1" != "$c" ] || return 0
  done
  return 1
}
preview_record_hosted() { # <trip_dir> <N> <itinerary key> <page key> <commit> -> 0, or non-zero with nothing changed
  local n='^[1-9][0-9]*$' h='^[0-9a-f]{64}$' c='^([0-9a-f]{40}|[0-9a-f]{64})$'
  [[ "$2" =~ $n ]] && [[ "$3" =~ $h ]] && [[ "$4" =~ $h ]] && [[ "$5" =~ $c ]] || return 1
  _preview_append "$1" "preview $2 $3 $4 $(_iso_now) hosted $5"
}
preview_record_removed() { # <trip_dir> <N> <commit | -> <cause> -> 0, or non-zero with nothing changed
  local n='^[1-9][0-9]*$' c='^([0-9a-f]{40}|[0-9a-f]{64})$'
  [[ "$2" =~ $n ]] && _preview_cause_ok "$4" || return 1
  if [ "$3" = - ]; then
    [ "$4" = unpublish ] || return 1
  else
    [[ "$3" =~ $c ]] || return 1
  fi
  _preview_append "$1" "preview-removed $2 $(_iso_now) $3 $4"
}
# The status of proposed change N's preview, from the record's last line about N: none (no line, or no record),
# hosted (hosted, and both keys equal the ones given), hosted-out-of-date (hosted under other keys), removed.
# Any line off both shapes, or a record present and unreadable, prints `undetermined <cause>` instead, whatever
# the lines about N say. Prints one line and returns 0.
preview_record_status() { # <trip_dir> <N> <itinerary key> <page key>
  local f l a b c d e g k x last="" i=0 n='^[1-9][0-9]*$' h='^[0-9a-f]{64}$' cm='^([0-9a-f]{40}|[0-9a-f]{64})$'
  local t='^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$'
  if ! [[ "$2" =~ $n ]]; then printf 'undetermined the change number is not a positive whole number\n'; return 0; fi
  f="$(preview_record_path "$1")"
  if ! [ -e "$f" ] && ! [ -L "$f" ]; then printf 'none\n'; return 0; fi
  if ! [ -f "$f" ] || ! [ -r "$f" ]; then printf 'undetermined the preview record is not a readable file\n'; return 0; fi
  while IFS= read -r l || [ -n "$l" ]; do
    i=$((i+1))
    a=""; b=""; c=""; d=""; e=""; g=""; k=""; x=""
    read -r a b c d e g k x <<< "$l"
    if [ "$a" = preview ] && [ "$l" = "$a $b $c $d $e $g $k" ] && [[ "$b" =~ $n ]] && [[ "$c" =~ $h ]] && [[ "$d" =~ $h ]] \
       && [[ "$e" =~ $t ]] && [ "$g" = hosted ] && [[ "$k" =~ $cm ]]; then
      [ "$b" != "$2" ] || last="hosted $c $d"
    elif [ "$a" = preview-removed ] && [ "$l" = "$a $b $c $d $e" ] && [[ "$b" =~ $n ]] && [[ "$c" =~ $t ]] \
       && _preview_cause_ok "$e" && { [[ "$d" =~ $cm ]] || { [ "$d" = - ] && [ "$e" = unpublish ]; }; }; then
      [ "$b" != "$2" ] || last=removed
    else
      printf 'undetermined the preview record line %s is off both shapes\n' "$i"; return 0
    fi
  done < "$f"
  case "$last" in
    '')      printf 'none\n' ;;
    removed) printf 'removed\n' ;;
    *)       if [ "$last" = "hosted $3 $4" ]; then printf 'hosted\n'; else printf 'hosted-out-of-date\n'; fi ;;
  esac
  return 0
}

# ── THE PROPOSAL REGISTER, THE DECISION FUNCTION AND THEIR RECORDS (proposal.open, publish.check, page.confirm,
# approval.record, stamp.data) ─────────────────────────────────────────────────────────────────────────────────
# publish, update, rotate, confirm and preview decide on publish_check (_gate_run); confirm and preview open the
# proposal, confirm records the page confirmation and each approval, and a push that carries a page stamps it and
# writes the plan=/page= record. proposal.open, page.confirm and approval.record take the per-trip lock in their own
# process, and the last two read the version they act on again under it. The published-record stager and committer
# take none: the push that calls them already holds it.
#
# THE REGISTER, `.proposals` in the trip folder, local and append-only. An entry is one proposal line and then one or
# more file lines, the version's own lines as version.read reports them:
#   proposal <N> <itinerary key> <replaced key | none> <YYYY-MM-DDTHH:MM:SSZ> <YYYY-MM-DD | none>
#   file <path> <64 lowercase hex>
# N runs 1, 2, 3 … with no gap and no leading zero; a key appears once, so the same content is the same proposal. The
# replaced key is the published plan when the entry was opened; the last field is the change summary's entry date.
# Every entry is appended whole, by copy, append and rename. One line off its shape holds every read of the register.
# Between entries, and before the first, the register also holds alias lines, written by migration and by the erasure
# carry-over and by nothing else:
#   carried <from key> <to key> <YYYY-MM-DDTHH:MM:SSZ>
# An approval of <from> counts for <to>, as if it named it; a key carried over is not an entry. Both keys are 64
# lowercase hex and differ, and a key is carried over once. <to> need not be an entry's key.
proposal_register_path() { printf '%s' "$1/.proposals"; }

# The register's grammar. Prints the FIRST rule the file breaks, naming a line number and never a value, or nothing.
_proposals_grammar() { # <register_file> -> the first rule it breaks, or nothing
  local f="$1" line n=0 last=0 want=1 open=0 keys=" " froms=" " prev="" a b c d e g x
  local h='^[0-9a-f]{64}$' t='^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$' dd="$_STAMP_DATE_RE"
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf 'it is present and is not a readable regular file'; return 0; fi
  while :; do
    if ! IFS= read -r line; then
      if [ -z "$line" ]; then break; fi
      last=1
    fi
    n=$((n+1))
    if [ "$last" -eq 1 ]; then printf 'its line %d is not newline-terminated' "$n"; return 0; fi
    a=""; b=""; c=""; d=""; e=""; g=""; x=""
    read -r a b c d e g x <<< "$line"
    case "$a" in
      proposal)
        if [ "$open" -eq 1 ]; then printf 'its line %d opens a proposal before the one above lists a file' "$n"; return 0; fi
        if [ -n "$x" ] || [ "$line" != "$a $b $c $d $e $g" ]; then printf 'its line %d is not six fields separated by single spaces' "$n"; return 0; fi
        if [ "$b" != "$want" ]; then printf 'its line %d does not carry the next change number' "$n"; return 0; fi
        if ! [[ "$c" =~ $h ]]; then printf 'its line %d does not carry a 64-character lowercase key' "$n"; return 0; fi
        case "$keys" in *" $c "*) printf 'its line %d proposes a key a second time' "$n"; return 0 ;; esac
        if [ "$d" != none ] && ! [[ "$d" =~ $h ]]; then printf 'its line %d replaces neither a key nor none' "$n"; return 0; fi
        if ! [[ "$e" =~ $t ]]; then printf 'its line %d does not carry a YYYY-MM-DDTHH:MM:SSZ time' "$n"; return 0; fi
        if [ "$g" != none ] && ! [[ "$g" =~ $dd ]]; then printf 'its line %d carries neither a date nor none' "$n"; return 0; fi
        keys="$keys$c "; want=$((want+1)); open=1 ;;
      file)
        if [ "$want" -eq 1 ]; then printf 'its line %d lists a file before any proposal' "$n"; return 0; fi
        if [ "$prev" = carried ]; then printf 'its line %d lists a file after a line that carries a key over' "$n"; return 0; fi
        if [ -n "$d" ] || [ "$line" != "$a $b $c" ]; then printf 'its line %d is not three fields separated by single spaces' "$n"; return 0; fi
        case "$b" in
          ''|/*|*[!ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._/-]*)
            printf 'its line %d names a path off the charset, or from the root' "$n"; return 0 ;;
        esac
        if ! [[ "$c" =~ $h ]]; then printf 'its line %d does not carry a 64-character lowercase hash' "$n"; return 0; fi
        open=0 ;;
      carried)
        if [ "$open" -eq 1 ]; then printf 'its line %d carries a key over before the proposal above lists a file' "$n"; return 0; fi
        if [ -n "$e" ] || [ "$line" != "$a $b $c $d" ]; then printf 'its line %d is not four fields separated by single spaces' "$n"; return 0; fi
        if ! [[ "$b" =~ $h ]] || ! [[ "$c" =~ $h ]]; then printf 'its line %d does not carry two 64-character lowercase keys' "$n"; return 0; fi
        if [ "$b" = "$c" ]; then printf 'its line %d carries a key over to itself' "$n"; return 0; fi
        case "$froms" in *" $b "*) printf 'its line %d carries a key over a second time' "$n"; return 0 ;; esac
        if ! [[ "$d" =~ $t ]]; then printf 'its line %d does not carry a YYYY-MM-DDTHH:MM:SSZ time' "$n"; return 0; fi
        froms="$froms$b " ;;
      *) printf 'its line %d is neither a proposal line, a file line nor a carried line' "$n"; return 0 ;;
    esac
    prev="$a"
  done < "$f"
  if [ "$open" -eq 1 ]; then printf 'its last proposal lists no file'; return 0; fi
  return 0
}
_proposal_register_state() { # <trip_dir> -> absent | ok | bad
  local f
  f="$(proposal_register_path "$1")"
  if [ ! -e "$f" ] && [ ! -L "$f" ]; then printf 'absent'; return 0; fi
  if [ -n "$(_proposals_grammar "$f")" ]; then printf 'bad'; else printf 'ok'; fi
  return 0
}
# Lookups, on a register whose grammar has already been read.
_proposal_find() { # <trip_dir> <n | key> <value> -> "N key replaced time date" of that entry, or nothing
  local f l a b c d e g
  f="$(proposal_register_path "$1")"
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then return 0; fi
  while IFS= read -r l || [ -n "$l" ]; do
    case "$l" in "proposal "*) ;; *) continue ;; esac
    read -r a b c d e g <<< "$l"
    if [ "$2" = n ] && [ "$b" = "$3" ]; then printf '%s %s %s %s %s' "$b" "$c" "$d" "$e" "$g"; return 0; fi
    if [ "$2" = key ] && [ "$c" = "$3" ]; then printf '%s %s %s %s %s' "$b" "$c" "$d" "$e" "$g"; return 0; fi
  done < "$f"
  return 0
}
_proposal_files() { # <trip_dir> <key> -> that entry's file lines, one per line
  local f l a b c d in=0
  f="$(proposal_register_path "$1")"
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then return 0; fi
  while IFS= read -r l || [ -n "$l" ]; do
    case "$l" in
      "proposal "*)
        read -r a b c d <<< "$l"
        if [ "$in" -eq 1 ]; then return 0; fi
        if [ "$c" = "$2" ]; then in=1; fi ;;
      "file "*)
        if [ "$in" -eq 1 ]; then printf '%s\n' "$l"; fi ;;
    esac
  done < "$f"
  return 0
}
_proposal_last_n() { # <trip_dir> -> the last entry's number, or 0
  local f l a b c n=0
  f="$(proposal_register_path "$1")"
  if [ -f "$f" ] && [ -r "$f" ]; then
    while IFS= read -r l || [ -n "$l" ]; do
      case "$l" in "proposal "*) read -r a b c <<< "$l"; n="$b" ;; esac
    done < "$f"
  fi
  printf '%s' "$n"
}
_proposal_append() { # <trip_dir> <lines, each newline-terminated> -> 0, or non-zero with nothing changed
  local f tmp
  f="$(proposal_register_path "$1")"
  tmp="$(mktemp "$f.XXXXXX")" || return 1
  if [ -e "$f" ]; then cat "$f" > "$tmp" || { rm -f "$tmp"; return 1; }; fi
  printf '%s' "$2" >> "$tmp" || { rm -f "$tmp"; return 1; }
  mv -f "$tmp" "$f" || { rm -f "$tmp"; return 1; }
}
# THE ALIASES. A key and every key carried over into it, directly or through a chain, one per line, the key first. A
# cycle ends, because a key already in the set is never added again. With no register, or no alias line, the key alone.
_carried_set() { # <trip_dir> <key> -> keys, one per line
  local f
  f="$(proposal_register_path "$1")"
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf '%s\n' "$2"; return 0; fi
  awk -v k="$2" '$1 == "carried" && NF == 4 { n++; fr[n] = $2; to[n] = $3 }
    END {
      s[k] = 1; print k
      do {
        ch = 0
        for (j = 1; j <= n; j++) if ((to[j] in s) && !(fr[j] in s)) { s[fr[j]] = 1; print fr[j]; ch = 1 }
      } while (ch)
    }' "$f"
}
# The code a carried-over key was first shared under: the key's single chain of aliases followed back to its start.
# Where a key on the chain has more than one alias into it, or the chain returns to a key it passed, the key itself.
_carried_root() { # <trip_dir> <key> -> one key
  local f
  f="$(proposal_register_path "$1")"
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf '%s' "$2"; return 0; fi
  awk -v k="$2" '$1 == "carried" && NF == 4 { c[$3]++; fr[$3] = $2 }
    END {
      cur = k; seen[cur] = 1
      while (cur in c) {
        if (c[cur] != 1) { printf "%s", k; exit }
        nx = fr[cur]
        if (nx in seen) { printf "%s", k; exit }
        seen[nx] = 1; cur = nx
      }
      printf "%s", cur
    }' "$f"
}
# The tally of _approval_tally, "k t s", with every key carried over into <key> read as <key>: k counts the declared
# approvers whose latest record bearing any key of the set is `approve`; s is 1 where one holds an `approve` record for
# a key outside it. Where nothing is carried over into <key> it is _approval_tally's own answer, by delegation.
_approval_tally_carried() { # <trip_dir> <key> -> "k t s"
  local trip_dir="$1" ks dfile lfile line thr="" keys="" nk=0 k=0 s=0 key latest r f2 f3 f4 nl='
'
  ks="$(_carried_set "$trip_dir" "$2")"
  if [ "$ks" = "$2" ]; then _approval_tally "$trip_dir" "$2"; return 0; fi
  dfile="$(approver_declaration_path "$trip_dir")"
  lfile="$(approval_ledger_path "$trip_dir")"
  if [ -r "$dfile" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in
        threshold=*) thr="${line#threshold=}" ;;
        approver=*)  keys="$keys ${line#approver=}"; nk=$((nk+1)) ;;
      esac
    done < "$dfile"
  fi
  if [ "$thr" = all ]; then thr="$nk"; fi
  case "$thr" in ''|0|*[!0123456789]*) thr=none ;; esac
  for key in $keys; do
    latest=""
    if [ -r "$lfile" ]; then
      while IFS= read -r line || [ -n "$line" ]; do
        r="${line#* }"; f2="${r%% *}"; r="${r#* }"; f3="${r%% *}"; r="${r#* }"; f4="${r%% *}"
        if [ "$f2" != "$key" ]; then continue; fi
        case "$nl$ks$nl" in
          *"$nl$f4$nl"*) latest="$f3" ;;
          *) if [ "$f3" = approve ]; then s=1; fi ;;
        esac
      done < "$lfile"
    fi
    if [ "$latest" = approve ]; then k=$((k+1)); fi
  done
  printf '%s %s %s' "$k" "$thr" "$s"
  return 0
}
# The change summary's entry date for a new proposal: the newest dated entry later than <published date>, or the
# newest at all where nothing is published; `none` where there is no such entry or no readable summary. An entry is a
# `## YYYY-MM-DD` heading, as _undecided_entry reads it, and a date off the calendar is no entry.
_proposal_summary_date() { # <trip_dir> <published date | empty> -> YYYY-MM-DD | none
  local f l d best="" c="${2:-}" D='[0123456789]' re="$_STAMP_DATE_RE"
  f="$(pending_change_path "$1")"
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf 'none'; return 0; fi
  while IFS= read -r l || [ -n "$l" ]; do
    # shellcheck disable=SC2254  # $D is the spelled digit set, as in _undecided_entry
    case "$l" in
      "## "$D$D$D$D-$D$D-$D$D*)
        d="${l:3:10}"
        [[ "$d" =~ $re ]] || continue
        if [ -n "$c" ] && [ "${d//-/}" -le "${c//-/}" ]; then continue; fi
        if [ -z "$best" ] || [ "${d//-/}" -gt "${best//-/}" ]; then best="$d"; fi ;;
    esac
  done < "$f"
  printf '%s' "${best:-none}"
}
# One record of version.read's output: the value of its `itinerary` or `page` line.
_iv_field() { # <version.read output> <itinerary | page> -> that line's value, or nothing
  local l
  while IFS= read -r l; do
    case "$l" in "$2 "*) printf '%s' "${l#"$2 "}"; return 0 ;; esac
  done <<< "$1"
  return 0
}
# The changed lines of an entry against the entry it replaced: `changed <path>` for each file whose hash moved, that
# was added or that was dropped; `changed-state` where the files are the same and only the state line moved;
# `changed-unknown` where the replaced version has no entry; every file where nothing was replaced.
_proposal_changes() { # <trip_dir> <the entry's file lines> <replaced key | none>
  local t="$1" new="$2" rep="$3" old l a b c n=0 nl='
'
  if [ "$rep" = none ]; then
    while IFS= read -r l; do
      [ -n "$l" ] || continue
      read -r a b c <<< "$l"; printf 'changed %s\n' "$b"
    done <<< "$new"
    return 0
  fi
  old="$(_proposal_files "$t" "$rep")"
  if [ -z "$old" ]; then printf 'changed-unknown\n'; return 0; fi
  while IFS= read -r l; do
    [ -n "$l" ] || continue
    case "$nl$old$nl" in *"$nl$l$nl"*) continue ;; esac
    read -r a b c <<< "$l"; printf 'changed %s\n' "$b"; n=$((n+1))
  done <<< "$new"
  while IFS= read -r l; do
    [ -n "$l" ] || continue
    read -r a b c <<< "$l"
    case "$nl$new" in *"${nl}file $b "*) continue ;; esac
    printf 'changed %s\n' "$b"; n=$((n+1))
  done <<< "$old"
  if [ "$n" -eq 0 ]; then printf 'changed-state\n'; fi
  return 0
}

# PROPOSAL.OPEN. Opens the working version as a proposal, or names the one it already is:
#   proposal <N> <key> <replaced key | none> <date | none>, then its changed lines
#   nothing-proposed          the working version is the published one; nothing is written
#   undetermined <cause>      keys, released-record, published-record, register, write-failed
proposal_open() { # <trip_dir> -> the lines above on stdout; rc 0
  local t="$1" v i pr plan=none pubd="" x2 x4 e n fl now date rep
  _take_trip_lock "$t" proposal-open
  v="$(itinerary_version_read "$t")"
  case "$v" in undetermined*) printf 'undetermined keys\n'; return 0 ;; esac
  i="$(_iv_field "$v" itinerary)"
  pr="$(published_record_read "$t")"
  case "$pr" in
    absent) ;;
    recorded\ *) read -r _ plan x2 pubd _ x4 <<< "$pr" ;;
    released) printf 'undetermined released-record\n'; return 0 ;;
    *) printf 'undetermined published-record\n'; return 0 ;;
  esac
  if [ "$(_proposal_register_state "$t")" = bad ]; then printf 'undetermined register\n'; return 0; fi
  if [ "$i" = "$plan" ]; then printf 'nothing-proposed\n'; return 0; fi
  e="$(_proposal_find "$t" key "$i")"
  if [ -z "$e" ]; then
    n=$(( $(_proposal_last_n "$t") + 1 ))
    now="$(_iso_now)"
    date="$(_proposal_summary_date "$t" "${pubd:0:10}")"
    fl="$(awk '$1 == "file"' <<< "$v")"
    if ! _proposal_append "$t" "proposal $n $i $plan $now $date
$fl
"; then
      printf 'undetermined write-failed\n'; return 0
    fi
    e="$n $i $plan $now $date"
  fi
  read -r n _ rep x2 date <<< "$e"
  printf 'proposal %s %s %s %s\n' "$n" "$i" "$rep" "$date"
  _proposal_changes "$t" "$(_proposal_files "$t" "$i")" "$rep"
  return 0
}

# PROPOSAL.STATUS of change N: `<state> <closure> <count> <threshold>`, one line, rc 0.
#   published   its key is the published plan
#   open        its key is the working version, not published, and not approved
#   approved    the same, approved: k ≥ t on a declared trip; on one with no approvers, the pair names its key
#   closed      reverted, where the working version is the published one this entry replaced; replaced otherwise
# The count and threshold are the tally's for the entry's key on a declared trip, `- -` otherwise. `unknown` where no
# entry has that number; `undetermined <cause>` where a record it reads cannot be read.
proposal_status() { # <trip_dir> <N>
  local t="$1" nn='^[1-9][0-9]*$' pr plan=none x2 x4 v i pol pc e n key rep st clo=- k=- th=- s tl
  if ! [[ "$2" =~ $nn ]]; then printf 'undetermined change-number\n'; return 0; fi
  if [ "$(_proposal_register_state "$t")" = bad ]; then printf 'undetermined register\n'; return 0; fi
  pr="$(published_record_read "$t")"
  case "$pr" in
    absent) ;;
    recorded\ *) read -r _ plan x2 _ x4 _ <<< "$pr" ;;
    released) printf 'undetermined released-record\n'; return 0 ;;
    *) printf 'undetermined published-record\n'; return 0 ;;
  esac
  v="$(itinerary_version_read "$t")"
  case "$v" in undetermined*) printf 'undetermined keys\n'; return 0 ;; esac
  i="$(_iv_field "$v" itinerary)"
  pol="$(_approval_policy "$t")"
  if [ "$pol" = malformed ]; then printf 'undetermined sidecar\n'; return 0; fi
  pc="$(pair_confirmation_read "$t")"
  if [ "$pc" = unusable ]; then printf 'undetermined sidecar\n'; return 0; fi
  e="$(_proposal_find "$t" n "$2")"
  if [ -z "$e" ]; then printf 'unknown\n'; return 0; fi
  read -r n key rep _ x2 <<< "$e"
  if [ "$pol" = declared ]; then
    tl="$(_approval_tally_carried "$t" "$key")"; read -r k th s <<< "$tl"
  fi
  if [ "$key" = "$plan" ]; then
    st=published
  elif [ "$key" = "$i" ]; then
    st=open
    if [ "$pol" = declared ]; then
      case "$th" in ''|*[!0123456789]*) ;; *) if [ "$k" -ge "$th" ]; then st=approved; fi ;; esac
    else
      case "$pc" in "pair $key "*) st=approved ;; esac
    fi
  else
    st=closed; clo=replaced
    if [ "$i" = "$plan" ] && [ "$rep" = "$plan" ]; then clo=reverted; fi
  fi
  printf '%s %s %s %s\n' "$st" "$clo" "$k" "$th"
  return 0
}

# THE PUBLISHED RECORD, `.published-itinerary`, in its plan=/page= shape: five lines, exactly once each, in this order,
# and an optional sixth.
#   plan=<itinerary key>  page=<page key>  published=<time>  refreshed=<time>  replaces=<key | none>
#   notice=<pending | dropped> <change number> <time>
# `published` is when this plan was first published, carried while the plan stays; `refreshed` is the last push;
# `replaces` is the plan this one replaced, carried while the plan stays; `notice`, where present, is what the push
# that left the record told the site of a proposed change (notice_next). A record carrying a `digest=` line and no
# `plan=` is the released scheme's (ADR-029), read here as `released` and left to migration; one carrying both is
# unusable, and so is one whose sixth line is not a notice line in that shape. Its staged twin is staged_record_path's,
# written and committed by the two writers below. The parse's reading is the five fields; published_record_notice
# reads the sixth.
_NOTICE_RE='^(pending|dropped) [1-9][0-9]* [0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$'
_published_record_parse() { # <file> -> absent | unusable | released | recorded <plan> <page> <published> <refreshed> <replaces>
  local f="$1" l n=0 last=0 bad=0 dg=0 pl=0 p="" g="" u="" r="" rp="" nl="" h='^[0-9a-f]{64}$' nre="$_NOTICE_RE"
  local t='^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$'
  if [ ! -e "$f" ] && [ ! -L "$f" ]; then printf 'absent'; return 0; fi
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf 'unusable'; return 0; fi
  while :; do
    if ! IFS= read -r l; then
      if [ -z "$l" ]; then break; fi
      last=1
    fi
    n=$((n+1))
    if [ "$last" -eq 1 ]; then bad=1; fi
    case "$l" in digest=*) dg=1 ;; plan=*) pl=1 ;; esac
    case "$n:$l" in
      1:plan=*)      p="${l#plan=}" ;;
      2:page=*)      g="${l#page=}" ;;
      3:published=*) u="${l#published=}" ;;
      4:refreshed=*) r="${l#refreshed=}" ;;
      5:replaces=*)  rp="${l#replaces=}" ;;
      6:notice=*)    nl="${l#notice=}" ;;
      *)             bad=1 ;;
    esac
    if [ "$last" -eq 1 ]; then break; fi
  done < "$f"
  if [ "$dg" -eq 1 ] && [ "$pl" -eq 0 ]; then
    case "$(_baseline_record "$f")" in absent|unusable|'') printf 'unusable' ;; *) printf 'released' ;; esac
    return 0
  fi
  if [ "$bad" -eq 0 ] && [ "$dg" -eq 0 ] && { [ "$n" -eq 5 ] || { [ "$n" -eq 6 ] && [[ "$nl" =~ $nre ]]; }; } \
     && [[ "$p" =~ $h ]] && [[ "$g" =~ $h ]] && [[ "$u" =~ $t ]] \
     && [[ "$r" =~ $t ]] && { [ "$rp" = none ] || [[ "$rp" =~ $h ]]; }; then
    printf 'recorded %s %s %s %s %s' "$p" "$g" "$u" "$r" "$rp"
    return 0
  fi
  printf 'unusable'
  return 0
}
published_record_read() { # <trip_dir> -> as _published_record_parse, of .published-itinerary
  _published_record_parse "$(published_itinerary_path "$1")"
}
# The notice line of a record in this version's shape; `none` where it carries none, or does not read in this shape.
published_record_notice() { # <record file> -> none | pending <n> <time> | dropped <n> <time>
  local l n=0 x=""
  case "$(_published_record_parse "$1")" in recorded\ *) ;; *) printf 'none'; return 0 ;; esac
  { while IFS= read -r l; do n=$((n+1)); if [ "$n" -eq 6 ]; then x="${l#notice=}"; fi; done < "$1"; } 2>/dev/null || :
  if [[ "$x" =~ $_NOTICE_RE ]]; then printf '%s' "$x"; else printf 'none'; fi
}
# THE NOTICE LINE a push stages: what the site is told of a proposed change, from the register and the record in place.
#   pending <n> <time>  change n is open against the plan this push leaves (stamp_data's open test); the time is carried
#                       from the record in place where it says n is pending on the same plan, and is now otherwise
#   dropped <n> <time>  none is open, the working copy is the plan this push leaves, the record in place says n is
#                       pending on the same plan, and n is not the plan pushed, whatever plan n was raised against: a
#                       return to an earlier plan, announced and then given up, is dropped like any other change. The
#                       time is now, and the band's 7 days run from its date. Once staged it is carried byte for byte
#                       while the record in place says so on the same plan and n is not the plan pushed.
#   nothing             otherwise: a first publish, another plan published, change n itself published, or a record in
#                       place that says neither.
# The same plan is the record's own plan, or a key carried over into the plan pushed (_carried_set). A pure read: it
# prints nothing where an input does not read, takes no lock and writes nothing.
notice_next() { # <trip_dir> <the plan this push leaves> -> pending|dropped <n> <time>, or nothing
  local t="$1" p="$2" v i e cur cp="" cs="" cn="" ct="" ce k same=no
  v="$(itinerary_version_read "$t")"
  case "$v" in undetermined*) return 0 ;; esac
  i="$(_iv_field "$v" itinerary)"
  cur="$(published_record_read "$t")"
  case "$cur" in
    recorded\ *)
      read -r _ cp _ <<< "$cur"
      read -r cs cn ct <<< "$(published_record_notice "$(published_itinerary_path "$t")")"
      while IFS= read -r k; do if [ "$k" = "$cp" ]; then same=yes; fi; done <<< "$(_carried_set "$t" "$p")" ;;
  esac
  e="$(_proposal_find "$t" key "$i")"
  if [ -n "$e" ] && [ "$i" != "$p" ]; then
    if [ "$same" = yes ] && [ "$cs" = pending ] && [ "$cn" = "${e%% *}" ]; then printf 'pending %s %s' "$cn" "$ct"
    else printf 'pending %s %s' "${e%% *}" "$(_iso_now)"; fi
    return 0
  fi
  case "$cs" in pending|dropped) ;; *) return 0 ;; esac
  ce="$(_proposal_find "$t" n "$cn")"
  [ -n "$ce" ] || return 0
  read -r _ k _ <<< "$ce"
  [ "$k" != "$p" ] || return 0
  if [ "$cs" = pending ] && [ "$same" = yes ] && [ "$i" = "$p" ]; then
    printf 'dropped %s %s' "$cn" "$(_iso_now)"
  elif [ "$cs" = dropped ] && [ "$same" = yes ]; then
    printf 'dropped %s %s' "$cn" "$ct"
  fi
  return 0
}
# The stager: the record this push will leave, written to the staged twin, with the notice line it is given
# (notice_next) as its sixth. Prints its path and returns 0; returns 1, writing nothing, where a key is off its shape, a
# staged record is already outstanding, or the record in place is neither absent nor in this shape (a released record
# is migration's, an unusable one is held).
published_record_stage() { # <trip_dir> <plan> <page> [<notice line>] -> the staged path on stdout, or rc 1 with nothing written
  local nx cur now pub rep tmp x2 x4 x6 nt="${4:-}" h='^[0-9a-f]{64}$'
  [[ "$2" =~ $h ]] && [[ "$3" =~ $h ]] || return 1
  nx="$(staged_record_path "$1")"
  if [ -e "$nx" ] || [ -L "$nx" ]; then return 1; fi
  cur="$(published_record_read "$1")"
  now="$(_iso_now)"
  case "$cur" in
    absent) pub="$now"; rep=none ;;
    recorded\ *)
      read -r _ x2 _ x4 _ x6 <<< "$cur"
      if [ "$x2" = "$2" ]; then pub="$x4"; rep="$x6"; else pub="$now"; rep="$x2"; fi ;;
    *) return 1 ;;
  esac
  tmp="$(mktemp "$nx.XXXXXX")" || return 1
  if printf 'plan=%s\npage=%s\npublished=%s\nrefreshed=%s\nreplaces=%s\n' "$2" "$3" "$pub" "$now" "$rep" > "$tmp" \
     && { [ -z "$nt" ] || printf 'notice=%s\n' "$nt" >> "$tmp"; } && mv -f "$tmp" "$nx"; then
    printf '%s' "$nx"
    return 0
  fi
  rm -f "$tmp"
  return 1
}
# The committer: the staged record moved over the record, the outgoing record kept beside it as
# .published-itinerary.replaced-XXXXXX. Returns 1, changing nothing, where nothing in this shape is staged or the
# record in place is not a regular file.
published_record_commit() { # <trip_dir> -> rc 0 with the staged record in place; rc 1 with nothing changed
  local nx rec keep=""
  nx="$(staged_record_path "$1")"; rec="$(published_itinerary_path "$1")"
  case "$(_published_record_parse "$nx")" in recorded\ *) ;; *) return 1 ;; esac
  if [ -e "$rec" ] || [ -L "$rec" ]; then
    if [ ! -f "$rec" ] || [ ! -r "$rec" ]; then return 1; fi
    keep="$(mktemp "$rec.replaced-XXXXXX")" || return 1
    if ! cat "$rec" > "$keep"; then rm -f "$keep"; return 1; fi
  fi
  if mv -f "$nx" "$rec"; then return 0; fi
  if [ -n "$keep" ]; then rm -f "$keep"; fi
  return 1
}

# THE PAIR RECORD, `.change-confirmed`, in its plan=/page= shape: three lines, in this order, on a declared trip and
# on one with no approvers alike.
#   plan=<itinerary key>  page=<page key>  confirmed=<time>
# The pair is confirmed only where its plan is the working itinerary key and its page the working page key. A record
# with a `digest=` line and no `plan=` is the released scheme's and reads `released`: never a confirmation here.
pair_confirmation_read() { # <trip_dir> -> absent | released | unusable | pair <plan> <page> <confirmed>
  local f l n=0 last=0 bad=0 dg=0 pl=0 p="" g="" c="" h='^[0-9a-f]{64}$'
  local t='^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$'
  f="$(change_confirmation_path "$1")"
  if [ ! -e "$f" ] && [ ! -L "$f" ]; then printf 'absent'; return 0; fi
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf 'unusable'; return 0; fi
  while :; do
    if ! IFS= read -r l; then
      if [ -z "$l" ]; then break; fi
      last=1
    fi
    n=$((n+1))
    if [ "$last" -eq 1 ]; then bad=1; fi
    case "$l" in digest=*) dg=1 ;; plan=*) pl=1 ;; esac
    case "$n:$l" in
      1:plan=*)      p="${l#plan=}" ;;
      2:page=*)      g="${l#page=}" ;;
      3:confirmed=*) c="${l#confirmed=}" ;;
      *)             bad=1 ;;
    esac
    if [ "$last" -eq 1 ]; then break; fi
  done < "$f"
  if [ "$dg" -eq 1 ] && [ "$pl" -eq 0 ]; then printf 'released'; return 0; fi
  if [ "$bad" -eq 0 ] && [ "$dg" -eq 0 ] && [ "$n" -eq 3 ] && [[ "$p" =~ $h ]] && [[ "$g" =~ $h ]] && [[ "$c" =~ $t ]]; then
    printf 'pair %s %s %s' "$p" "$g" "$c"
    return 0
  fi
  printf 'unusable'
  return 0
}

# PAGE.CONFIRM: the organizer's confirmation of the pair <itinerary key> <page key>, the keys shown to them. At a
# terminal only, with no flag to skip it (ADR-007 § 2). The keys are compared with the working ones before the lock and
# again under it, so a page rebuilt while the organizer looked is never confirmed unseen. The record it replaces is
# kept beside it, as confirm keeps it. One line, rc 0:
#   recorded | changed-while-confirming | refused <terminal-required | malformed | keys | no-page | record | write-failed>
page_confirm() { # <trip_dir> <itinerary key> <page key>
  local t="$1" h='^[0-9a-f]{64}$' v v2 i p rec keep="" tmp
  if ! _confirm_has_terminal; then printf 'refused terminal-required\n'; return 0; fi
  if ! [[ "$2" =~ $h ]] || ! [[ "$3" =~ $h ]]; then printf 'refused malformed\n'; return 0; fi
  v="$(itinerary_version_read "$t")"
  case "$v" in undetermined*) printf 'refused keys\n'; return 0 ;; esac
  i="$(_iv_field "$v" itinerary)"; p="$(_iv_field "$v" page)"
  if [ "$p" = none ]; then printf 'refused no-page\n'; return 0; fi
  if [ "$i" != "$2" ] || [ "$p" != "$3" ]; then printf 'changed-while-confirming\n'; return 0; fi
  _take_trip_lock "$t" page-confirm
  v2="$(itinerary_version_read "$t")"
  i="$(_iv_field "$v2" itinerary)"; p="$(_iv_field "$v2" page)"
  if [ "$i" != "$2" ] || [ "$p" != "$3" ]; then printf 'changed-while-confirming\n'; return 0; fi
  rec="$(change_confirmation_path "$t")"
  if [ -e "$rec" ] || [ -L "$rec" ]; then
    if [ ! -f "$rec" ] || [ ! -r "$rec" ]; then printf 'refused record\n'; return 0; fi
    keep="$(mktemp "$rec.replaced-XXXXXX")" || { printf 'refused write-failed\n'; return 0; }
    if ! cat "$rec" > "$keep"; then rm -f "$keep"; printf 'refused write-failed\n'; return 0; fi
  fi
  tmp="$(mktemp "$rec.XXXXXX")" || { if [ -n "$keep" ]; then rm -f "$keep"; fi; printf 'refused write-failed\n'; return 0; }
  if printf 'plan=%s\npage=%s\nconfirmed=%s\n' "$2" "$3" "$(_iso_now)" > "$tmp" && mv -f "$tmp" "$rec"; then
    printf 'recorded\n'
    return 0
  fi
  rm -f "$tmp"
  if [ -n "$keep" ]; then rm -f "$keep"; fi
  printf 'refused write-failed\n'
  return 0
}

# APPROVAL.RECORD: one approver's approval or withdrawal of <itinerary key>, from <source>, appended to the ledger
# through _ledger_append. The source must be one of _STAMP_SOURCES, and `organizer-stated` needs a terminal; the
# approver must be declared; the key must be the working version, or a key carried over into it (_carried_set), before
# the lock and under it, and it is appended as given. A record carrying the decision the approver's latest record on any
# key of that set already carries is not appended (§ 2.5's idempotence); with no record yet, either decision is
# appended. One line, rc 0:
#   recorded | already-recorded | stale-version | unknown-approver | source-not-permitted
#   | refused <malformed | terminal-required | no-approvers | sidecar | keys | write-failed>
approval_record() { # <trip_dir> <approver> <approve | withdraw> <source> <itinerary key>
  local t="$1" key="$2" verb="$3" src="$4" ik="$5" h='^[0-9a-f]{64}$' s ok=no pol dfile lfile l known=no v v2 i latest="" r f2 f3 f4
  local ks nl='
'
  case "$verb" in approve|withdraw) ;; *) printf 'refused malformed\n'; return 0 ;; esac
  case "$key" in ''|*[!abcdefghijklmnopqrstuvwxyz0123456789]*) printf 'refused malformed\n'; return 0 ;; esac
  if ! [[ "$ik" =~ $h ]]; then printf 'refused malformed\n'; return 0; fi
  for s in $_STAMP_SOURCES; do
    if [ "$src" = "$s" ]; then ok=yes; fi
  done
  if [ "$ok" != yes ]; then printf 'source-not-permitted\n'; return 0; fi
  if [ "$src" = organizer-stated ] && ! _confirm_has_terminal; then printf 'refused terminal-required\n'; return 0; fi
  pol="$(_approval_policy "$t")"
  case "$pol" in
    declared) ;;
    none) printf 'refused no-approvers\n'; return 0 ;;
    *) printf 'refused sidecar\n'; return 0 ;;
  esac
  dfile="$(approver_declaration_path "$t")"
  while IFS= read -r l || [ -n "$l" ]; do
    if [ "$l" = "approver=$key" ]; then known=yes; fi
  done < "$dfile"
  if [ "$known" != yes ]; then printf 'unknown-approver\n'; return 0; fi
  v="$(itinerary_version_read "$t")"
  case "$v" in undetermined*) printf 'refused keys\n'; return 0 ;; esac
  i="$(_iv_field "$v" itinerary)"
  ks="$(_carried_set "$t" "$i")"
  case "$nl$ks$nl" in *"$nl$ik$nl"*) ;; *) printf 'stale-version\n'; return 0 ;; esac
  _take_trip_lock "$t" approval-record
  v2="$(itinerary_version_read "$t")"
  i="$(_iv_field "$v2" itinerary)"
  ks="$(_carried_set "$t" "$i")"
  case "$nl$ks$nl" in *"$nl$ik$nl"*) ;; *) printf 'stale-version\n'; return 0 ;; esac
  lfile="$(approval_ledger_path "$t")"
  if [ -r "$lfile" ]; then
    while IFS= read -r l || [ -n "$l" ]; do
      r="${l#* }"; f2="${r%% *}"; r="${r#* }"; f3="${r%% *}"; r="${r#* }"; f4="${r%% *}"
      if [ "$f2" != "$key" ]; then continue; fi
      case "$nl$ks$nl" in *"$nl$f4$nl"*) latest="$f3" ;; esac
    done < "$lfile"
  fi
  if [ "$latest" = "$verb" ]; then printf 'already-recorded\n'; return 0; fi
  if _ledger_append "$t" "$key" "$verb" "$ik"; then printf 'recorded\n'; else printf 'refused write-failed\n'; fi
  return 0
}

# THE PLANNING-DAYS HEADING, read where a trip declares approvers: 0 where trip-context.md is absent, or carries the
# kept sub-block's heading line inside its block — both lines taken from _IV_KEPT_SUBBLOCK, a trailing CR stripped —
# and 1 otherwise. Where the heading is misspelt the derived planning days fall outside the itinerary key, and a
# change to them would move nothing an approval binds, so the decision function holds such a trip (row 12a).
_planning_days_heading_ok() { # <trip_dir> -> rc 0 | 1
  local f l n=0 blk="" sub="" in=0
  while IFS= read -r l; do
    n=$((n+1))
    if [ "$n" -eq 1 ]; then blk="$l"; elif [ "$n" -eq 2 ]; then sub="$l"; fi
  done <<< "$_IV_KEPT_SUBBLOCK"
  if [ -z "$blk" ] || [ -z "$sub" ]; then return 1; fi
  f="$1/trip-context.md"
  if [ ! -e "$f" ] && [ ! -L "$f" ]; then return 0; fi
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then return 1; fi
  while IFS= read -r l || [ -n "$l" ]; do
    l="${l%$'\r'}"
    if [ "$l" = "$blk" ]; then in=1; continue; fi
    case "$l" in "## "*) in=0; continue ;; esac
    if [ "$in" -eq 1 ] && [ "$l" = "$sub" ]; then return 0; fi
  done < "$f"
  return 1
}

# PUBLISH.CHECK — the decision function, read in this order: row 12 (its causes in the order below), 12a, 11, the rows
# with no published record, then rows 1-10. One line, `<token> <row> <reason>`, rc 0. The token is one of the five;
# the proceed set is {none-pending, confirmed}, as released. Whether the NEW page may go out is the reason's to say,
# not the token's: publish_check_admits_page reads both.
#   12   undetermined   keys | no-page | placeholder | staged-record | sidecar
#                       (staged-record is not read where _gate_run admitted the staged record: the gate is then judged
#                       against the record in place)
#   12a  undetermined   planning-days                 declared, the planning-days heading not in its block
#   11   undetermined   released-record               a released record: migrated first, at 4c
#   16u  none-pending   first-publish                 no approvers, no published record: the organizer's own act
#   16   by the tally   approvals-short | page-confirmed | page-unconfirmed   declared, no published record
#   1    none-pending   unchanged                     the itinerary and the page as published
#   2-3  none-pending   page-confirmed | page-unconfirmed   declared, the itinerary as published, the page moved
#   4    unconfirmed    approvals-short               declared, the itinerary moved, k < t; stale where s = 1, whatever k
#   5-7  confirmed      page-confirmed | page-unconfirmed   declared, the itinerary moved, k ≥ t: 5 the page as published
#   8    none-pending   page-confirmed | page-unconfirmed   no approvers, the itinerary as published, the page moved
#   9-10 confirmed | unconfirmed, as the pair is or is not confirmed   no approvers, the itinerary moved: 9 the page as published
# Rows 5 and 9 carry, through the row number, that the page has not changed since the itinerary did. k, t and s are
# _approval_tally_carried's for the working key: an approval of a key carried over into it counts for it.
publish_check() { # <trip_dir>
  local t="$1" v i p pg rule nx pol pr pc reg plan="" page="" x2 x4 pair=no tl k=0 th=none s=0 met=no row
  v="$(itinerary_version_read "$t")"
  case "$v" in undetermined*) printf 'undetermined 12 keys\n'; return 0 ;; esac
  i="$(_iv_field "$v" itinerary)"; p="$(_iv_field "$v" page)"
  if [ "$p" = none ]; then printf 'undetermined 12 no-page\n'; return 0; fi
  pg="$(newest_site_html "$t")"
  rule="$(stamp_placeholder_rule "$pg" 2>/dev/null)" || rule=""
  if [ "$rule" != ok ]; then printf 'undetermined 12 placeholder\n'; return 0; fi
  nx="$(staged_record_path "$t")"
  if { [ -e "$nx" ] || [ -L "$nx" ]; } && [ -z "$_GATE_STAGED_OWN" ]; then printf 'undetermined 12 staged-record\n'; return 0; fi
  pol="$(_approval_policy "$t")"; pr="$(published_record_read "$t")"; pc="$(pair_confirmation_read "$t")"
  reg="$(_proposal_register_state "$t")"
  if [ "$pol" = malformed ]; then printf 'undetermined 12 sidecar\n'; return 0; fi
  if [ "$pr" = unusable ]; then printf 'undetermined 12 sidecar\n'; return 0; fi
  if [ "$pc" = unusable ]; then printf 'undetermined 12 sidecar\n'; return 0; fi
  if [ "$reg" = bad ]; then printf 'undetermined 12 sidecar\n'; return 0; fi
  if [ "$pol" = declared ] && ! _planning_days_heading_ok "$t"; then printf 'undetermined 12a planning-days\n'; return 0; fi
  if [ "$pr" = released ]; then printf 'undetermined 11 released-record\n'; return 0; fi
  case "$pc" in "pair $i $p "*) pair=yes ;; esac
  if [ "$pol" = declared ]; then
    tl="$(_approval_tally_carried "$t" "$i")"; read -r k th s <<< "$tl"
    case "$th" in ''|*[!0123456789]*) ;; *) if [ "$k" -ge "$th" ]; then met=yes; fi ;; esac
  fi
  if [ "$pr" = absent ]; then
    if [ "$pol" = none ]; then printf 'none-pending 16u first-publish\n'; return 0; fi
    plan=""; page=""; row=16
  else
    read -r _ plan page x2 _ x4 <<< "$pr"
    if [ "$i" = "$plan" ] && [ "$p" = "$page" ]; then printf 'none-pending 1 unchanged\n'; return 0; fi
    if [ "$pol" = declared ]; then
      if [ "$i" = "$plan" ]; then
        if [ "$pair" = yes ]; then printf 'none-pending 2 page-confirmed\n'; else printf 'none-pending 3 page-unconfirmed\n'; fi
        return 0
      fi
      row=4
    else
      if [ "$i" = "$plan" ]; then
        if [ "$pair" = yes ]; then printf 'none-pending 8 page-confirmed\n'; else printf 'none-pending 8 page-unconfirmed\n'; fi
        return 0
      fi
      row=9
      if [ "$p" != "$page" ]; then row=10; fi
      if [ "$pair" = yes ]; then printf 'confirmed %s page-confirmed\n' "$row"; else printf 'unconfirmed %s page-unconfirmed\n' "$row"; fi
      return 0
    fi
  fi
  # A declared trip whose itinerary moved, or that has no published record (row 16, the page read as moved).
  if [ "$met" != yes ]; then
    if [ "$s" = 1 ]; then printf 'stale %s approvals-short\n' "$row"; else printf 'unconfirmed %s approvals-short\n' "$row"; fi
    return 0
  fi
  if [ "$row" = 4 ]; then
    row=6
    if [ "$p" = "$page" ]; then row=5; fi
    if [ "$pair" = yes ] && [ "$row" = 6 ]; then row=7; fi
  fi
  if [ "$pair" = yes ]; then printf 'confirmed %s page-confirmed\n' "$row"; else printf 'confirmed %s page-unconfirmed\n' "$row"; fi
  return 0
}
# Whether the NEW page may go out on publish_check's verdict: rc 0 only where the token is in the proceed set AND the
# reason is a confirmed pair or a first publish. Rows 1, 3, 5, 6 and 8 not confirmed, and 16 not confirmed, proceed on
# their token and still hold the new page: what such a push may serve is the published page with a fresh stamp.
publish_check_admits_page() { # <token> <reason> -> rc 0 | 1
  case "$1" in none-pending|confirmed) ;; *) return 1 ;; esac
  case "$2" in page-confirmed|first-publish) return 0 ;; esac
  return 1
}

# STAMP.DATA: the eight fields stamp_page takes, read from the records, as `stamp <state> <since> <change> <published>
# <refreshed> <count> <source> <code>`; or `undetermined <cause>`. One line, rc 0; every stamp is passed through
# stamp_data_ok before it is printed.
#   site     the record this push leaves: <record file> where one is given, else the staged twin where one is staged,
#            else the published record. state from
#            stamp_state_of — a proposal is open where the register holds the working version and it is not the
#            published plan; the published version replaced one where `replaces` is not none; a change was dropped
#            where that record's notice line reads dropped. since: the open proposal's summary date, or its own date
#            where it has none, when pending; the date of the notice line's time when dropped; the publish date when
#            updated.
#            change: the published plan's entry number. count and source: the tally's k for the published plan, every
#            key carried over into it counted as it, and organizer-stated on a declared trip, `-` `-` otherwise. code:
#            the published plan, or, where it was carried over, the code it was first shared under (_carried_root).
#   preview  the open proposal: its number, today as the build date, and as the code the working key, or, where it
#            was carried over, the code it was first shared under (_carried_root); nothing else.
stamp_data() { # <trip_dir> <site | preview> [<record file>]
  local t="$1" mode="$2" v i reg pol nx pr plan=none page pub="" ref="" rep=none e pe n st since=- cnt=- src=- k th s
  local open=no rp=no dr=no rf dn out today ed et code
  case "$mode" in site|preview) ;; *) printf 'undetermined mode\n'; return 0 ;; esac
  v="$(itinerary_version_read "$t")"
  case "$v" in undetermined*) printf 'undetermined keys\n'; return 0 ;; esac
  i="$(_iv_field "$v" itinerary)"
  reg="$(_proposal_register_state "$t")"
  if [ "$reg" = bad ]; then printf 'undetermined register\n'; return 0; fi
  pol="$(_approval_policy "$t")"
  if [ "$pol" = malformed ]; then printf 'undetermined sidecar\n'; return 0; fi
  nx="$(staged_record_path "$t")"
  if [ "$mode" = site ] && [ -n "${3:-}" ]; then
    rf="$3"
  elif [ "$mode" = site ] && { [ -e "$nx" ] || [ -L "$nx" ]; }; then
    rf="$nx"
  else
    rf="$(published_itinerary_path "$t")"
  fi
  pr="$(_published_record_parse "$rf")"
  case "$pr" in
    recorded\ *) read -r _ plan page pub ref rep <<< "$pr" ;;
    absent) ;;
    released) printf 'undetermined released-record\n'; return 0 ;;
    *) printf 'undetermined published-record\n'; return 0 ;;
  esac
  e="$(_proposal_find "$t" key "$i")"
  if [ "$mode" = preview ]; then
    if [ -z "$e" ] || [ "$i" = "$plan" ]; then printf 'undetermined no-proposal\n'; return 0; fi
    n="${e%% *}"; today="$(_iso_now)"; code="$(_carried_root "$t" "$i")"
    out="preview - $n - ${today:0:10} - - $code"
  else
    if [ "$pr" = absent ]; then printf 'undetermined no-record\n'; return 0; fi
    pe="$(_proposal_find "$t" key "$plan")"
    if [ -z "$pe" ]; then printf 'undetermined unregistered\n'; return 0; fi
    n="${pe%% *}"
    if [ -n "$e" ] && [ "$i" != "$plan" ]; then open=yes; fi
    if [ "$rep" != none ]; then rp=yes; fi
    dn="$(published_record_notice "$rf")"
    case "$dn" in dropped\ *) dr=yes ;; esac
    st="$(stamp_state_of "$open" "$rp" "$dr")" || { printf 'undetermined state\n'; return 0; }
    case "$st" in
      pending)
        read -r _ _ _ et ed <<< "$e"
        since="$ed"
        if [ "$since" = none ]; then since="${et:0:10}"; fi ;;
      dropped)
        read -r _ _ et <<< "$dn"
        since="${et:0:10}" ;;
      updated) since="${pub:0:10}" ;;
    esac
    if [ "$pol" = declared ]; then
      read -r k th s <<< "$(_approval_tally_carried "$t" "$plan")"
      cnt="$k"; src=organizer-stated
    fi
    code="$(_carried_root "$t" "$plan")"
    out="$st $since $n ${pub:0:10} ${ref:0:10} $cnt $src $code"
  fi
  # shellcheck disable=SC2086  # the eight fields, split on purpose
  if stamp_data_ok $out; then printf 'stamp %s\n' "$out"; else printf 'undetermined shape\n'; fi
  return 0
}

# ═════════════════════════════════════════════════════════════════════════════════
# MIGRATION FROM THE RELEASED SCHEME, THE STAGED-RECORD RESOLUTION AND THE ERASURE CARRY-OVER. The gate runs the
# migration on publish, update, rotate, confirm and preview (_gate_run); confirm resolves a staged record
# (_confirm_staged); the erasure's finish carries the approvals over. Each that writes takes the per-trip lock in its
# own process first.
#
# MIGRATION.READ prints, one record per line, what migration would find; it writes nothing:
#   released <token>                 change_confirmation_state's reading — the released gate itself — or `undetermined`
#                                    where it gives none (no page, or a record it cannot read)
#   site <ready | needed | no-page>  whether the newest page carries the stamp's placeholders, so /trip site is not needed
#   planning-days <state>            planning_days_state's
#   planning-days-timezone not-recomputable <label>   where the block can be derived and its timezone line cannot;
#                                    the block then carries the template's placeholder line in its place
#
# MIGRATION.APPLY maps one trip from the released records onto the register and the plan=/page= published record. It
# never writes the pair record, and leaves a released `.change-confirmed` as it stands; it keeps the released published
# record beside the new one, as the committer keeps any record it replaces. One line, rc 0:
#   migrated <published | open> <itinerary key> <files written>
#   nothing-to-migrate <migrated | unpublished>
#   wrote planning-days              a trip already carried over: its planning-days block written, and nothing else
#   held <staged-record | released-undetermined | approvers | published-record | released-date | register | planning-days
#        | keys | sources-newer terminal-required | sources-newer declined | write-failed | register-after-write>
# A trip already carried over (a publish record in this version's shape, or a register and no publish record) is not
# carried over again: where the gate would hold it on row 12a, its planning-days block is written as a trip carried over
# now gains it (_migration_planning_days). A malformed approval state holds before anything is written: read as no
# declaration, it would carry the trip over without the planning-days block its approvers need. A register beside a
# publish record that cannot be read holds `published-record`, naming the record, before the released reading is asked.
# The register's first entry is the working version, change 1. Where the released reading is none-pending it is the
# published plan, with the carried-over page key where the page already carries the placeholders: a page the released
# scheme never pushed waits for the organizer's confirmation (page.confirm). Otherwise it is open, and replaces the published plan where one is published — the carried-over key
# of the released digest, with the carried-over page key, because the sources that plan was built from are gone. One
# alias line carries the outgoing page's released digest over to the working key, so an approval recorded under the
# released code counts for it. A staged released record holds the trip until staged_record_resolve settles it. A run
# whose record did not land is finished by the next: a register holding exactly the lines this run writes, at its own
# time, is not written again.
_MIG_CARRIED_DOMAIN='travel-planner/carried/1'
_MIG_CARRIED_PAGE_DOMAIN='travel-planner/carried-page/1'
_carried_key_of() { printf '%s\n%s\n' "$_MIG_CARRIED_DOMAIN" "$1" | _digest_of; }        # <released digest> -> a key
_carried_page_of() { printf '%s\n%s\n' "$_MIG_CARRIED_PAGE_DOMAIN" "$1" | _digest_of; }  # <released digest> -> a page key

# THE PLANNING-DAYS BLOCK, derived by templates/trip-context.template.md's rule for `### Effective Planning Days`.
# Operations, each on trip-context.md: `state` (derive, or underivable <labels>: every input it cannot read or is still
# waiting for, joined by ", " — a line or a heading that cannot be read as a stay, and the dates or the names of the first
# stay on a line that may be about another place, first, by where they stand, then
# Arrives:, Departs:, Stay dates:, Check-in time: and Check-out time:, each with ` of Stay <letter>` on a trip with a
# further stay; dates nobody can read, given once on a trip's one stay, stop nothing), `timezone` (not-recomputable <label>, or nothing), `lines` (the block's lines, a time nobody has given
# as its bracket, or underivable <labels> where one cannot be read), `bases` (the group's stay each night, or none; or
# underivable <labels> where one cannot be read or one of several group stays has no dates) and `insert` (the file with
# the block added after the last line of ## Logistics, every other byte as it was). `state` waits for every time because
# the block is written once. The dates carry no year, so they are placed by their weekdays:
# the first leap/non-leap reading under which the departure falls on its own weekday is taken, and none is underivable.
_PD_PROG='
use strict; use warnings;
my ($op, $f) = @ARGV;
open my $fh, "<", $f or do { print "underivable trip-context.md\n"; exit 0 };
binmode $fh; my $raw = do { local $/; <$fh> }; close $fh;
$raw = q() unless defined $raw;
my @R = split /(?<=\n)/, $raw;
my @L = map { my $x = $_; $x =~ s/\r?\n\z//; $x } @R;
my $ls; for my $i (0 .. $#L) { if ($L[$i] eq "## Logistics") { $ls = $i; last } }
unless (defined $ls) { print "underivable ## Logistics\n"; exit 0 }
my $le = scalar @L; for my $i ($ls + 1 .. $#L) { if ($L[$i] =~ /\A## /) { $le = $i; last } }
sub block { my ($h) = @_; my $s; for my $i ($ls + 1 .. $le - 1) { if ($L[$i] eq $h) { $s = $i; last } }
  return () unless defined $s; my $e = $le; for my $i ($s + 1 .. $le - 1) { if ($L[$i] =~ /\A##/) { $e = $i; last } }
  return @L[$s + 1 .. $e - 1]; }
sub val { my ($l, $lab) = @_; return undef unless defined $l; return undef unless $l =~ /\Q$lab\E[ \t]*(.*?)[ \t]*(?:\||\z)/; return $1; }
my %MON; my @MN = qw(Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec); @MON{@MN} = (1 .. 12);
my %WD; my @WN = qw(Mon Tue Wed Thu Fri Sat Sun); @WD{@WN} = (0 .. 6);
sub leg { my ($v) = @_;
  return () unless defined $v and $v =~ /\A(Mon|Tue|Wed|Thu|Fri|Sat|Sun), (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) ([0-9]{1,2})(?:, ([0-9]{1,2}:[0-9]{2} [AP]M) (.+))?\z/;
  return ($WD{$1}, $MON{$2}, $3 + 0, $4, $5); }
my @out = block("### Outbound"); my @ret = block("### Return");
my @oa = grep { /Arrives:/ } @out; my @od = grep { /Departs:/ } @out; my @rd = grep { /Departs:/ } @ret;
my @A = leg(@oa ? val($oa[-1], "Arrives:") : undef);
my @D = leg(@rd ? val($rd[0], "Departs:") : undef);
my @O = leg(@od ? val($od[0], "Departs:") : undef);
sub off { my ($z) = @_; return undef unless defined $z and $z =~ /UTC([+-])([0-9]{1,2})(?::([0-9]{2}))?/;
  my $m = $2 * 60 + (defined $3 ? $3 : 0); return $1 eq "-" ? -$m : $m; }
if ($op eq "timezone") {
  exit 0 unless @A;
  my $t1 = @O ? off($O[4]) : undef; my $t2 = off($A[4]);
  print "not-recomputable ", (defined $t1 ? "Arrives:" : "Departs:"), "\n" unless defined $t1 and defined $t2;
  exit 0;
}
# --- stays: the lines of ## Accommodation, split into stay A (its own lines) and one unit per "#### Stay <letter>" heading,
# B on, under "### Additional stays". What stands under that heading is read or named, never passed over, and so is a
# heading for a further stay that is misspelt or stands elsewhere, except in the notes, where only the heading of the section
# counts, and only beside a further stay: %AT holds each such name with its line in the file.
my %ST; my $acc; my %AT; my %ODD; my %SEEN; my %WHOSE; my ($first, $gap, $two);
my $LAB = "Property name|Booking status|Address|Room type|Key amenities|Check-in time|Check-out time|Stay dates|Who stays here|Why this stay";
# Does a line say anything? The brackets of the form, an em dash, a rule and a booking status alone do not, nor does a plain no,
# or none or n/a, with or without a remark after a mark such as a comma or a dash. A line that goes straight on is a name.
sub blank { return $_[0] =~ /\A(?:\[.*|\x{e2}\x{80}\x{94}|no\.?|(?:none|n\/a)(?:\.?|(?:[ \t]*(?:[:;,(]|\x{e2}\x{80}[\x{93}\x{94}])|[ \t]+-).*))?[ \t]*\z/i ? 1 : 0; }
sub says { my ($l) = @_; $l =~ s/\A[ \t]*(?:[-*+][ \t]+)?//; return 0 if $l =~ /\A\**Booking status\**[ \t]*:/i;
  $l =~ s/\A\**(?:$LAB)\**[ \t]*:\**[ \t]*//i; return (!blank($l) and $l =~ /[A-Za-z0-9\x{80}-\x{ff}]/) ? 1 : 0; }
sub stray { my ($h, $i) = @_; $ODD{$h} = [$i, 0] unless $ODD{$h}; $ODD{$h}[1]++; }
sub quoted { my ($l) = @_; $l =~ s/[\x{00}-\x{1f}\x{7f}]//g; $l =~ s/\A +| +\z//g; return "\"$l\""; }
for my $i (0 .. $#L) { if ($L[$i] eq "## Accommodation") { $acc = $i; last } }
# $in: inside ## Accommodation. $sec: under "### Additional stays". $cur: the stay a line belongs to. $odd: the open heading
# nobody can read, as [name, line, level]. $top: the line of the heading a stray line is named under. $on: an answer may run on.
# $SECH, $UNITH: headings that mean the section or a further stay, in any shape. "Stay A" and "Stay 2 nights" are neither.
# $LATER: such a heading whose letter or number says that another stay comes first. "Stay 9 June" is a date, "Stay 2 Marriott" is not.
# $note: under the notes, where a place being weighed keeps its heading.
my $SECH = qr/\A[ \t]*#+[ \t]*additional stays?\b/i; my $UNITH = qr/\A[ \t]*#+[ \t]*stay (?:[b-z]\b|[0-9]+\b(?![ \t]*nights?\b))/i;
my $NOTH = qr/additional stays?[ \t]+(?:details?|notes?|info|ideas?|requests?)\b/i; my $LATER = qr/\A[ \t]*#+[ \t]*stay (?:[b-hj-z]\b|[2-9]\b(?![ \t]*(?:[\/.-][0-9]|(?:jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sept?(?:ember)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)\b)))/i;
# $own: read the file as a trip with one stay. A heading such as "### Stay 1" is then like any other, and only one of $LATER may mean
# that another stay comes first. Lines of stay A in another shape, and a second name under the heading of the first, are passed
# over, as they always were. Without $own each of these is named. $one: the line of a heading that is read as the place of stay A.
sub scan { my ($own, $one) = (@_, -1); %ST = %AT = %ODD = %SEEN = %WHOSE = (); ($first, $gap, $two) = (undef, 0, 0);
my ($in, $sec, $cur, $odd, $top, $on, $note) = (0, 0, "", undef, 0, 0, 0);
for my $i (0 .. $#L) {
  my $l = $L[$i];
  if ($l =~ /\A## / or ($in and $l =~ /\A### /) or $l =~ $SECH or $l =~ $UNITH or ($sec and $l =~ /\A[ \t]*#/)) {
    my $v = $l =~ /(#+)/ ? length $1 : 0; $on = 0; $gap = $i;
    next if $odd and $v > $odd->[2];
    $odd = undef;
    if ($l =~ /\A## /) { $in = (defined $acc and $i == $acc) ? 1 : 0; $sec = 0; $cur = $in ? "A" : ""; $top = $i; $note = $l =~ /\A## Notes for All Agents\b/ ? 1 : 0 }
    if ($i == $one) { $cur = "A"; $sec = 0; $top = $i; next }
    if ($in and $l =~ /\A### /) { $sec = $l =~ /\A### Additional stays[ \t]*\z/ ? 1 : 0; $cur = $sec ? "" : "A"; $top = $i; next if $sec }
    if ($sec and $l =~ /\A#### Stay ([B-Z])\b/) { $cur = $1; $top = $i; next }
    # A second ## Accommodation section counts once it answers one of the labels of a stay.
    my $again = (defined $acc and $i != $acc and $l =~ /\A##[ \t]+Accommodation\b/i) ? 1 : 0;
    $odd = [quoted($l) . " (line " . ($i + 1) . ")", $i, $v, $again || !$in || $l =~ $NOTH] if $sec or $again or ($l =~ $SECH and !($own and $note)) or (!$note and $l =~ $UNITH and (!$own or $l =~ $LATER));
    next;
  }
  if ($l =~ /\A[ \t]*(?:>|\z)/) { $on = 0; $gap = $i if $l =~ />/; next }
  if ($odd) { $AT{$odd->[0]} = $odd->[1] if says($l) and (!$odd->[3] or $l =~ /\A[ \t]*(?:[-*+][ \t]+)?\**(?:$LAB)\**[ \t]*:/i); next }
  next unless $in;
  if ($cur ne "" and $l =~ /\A- \*\*($LAB):\*\*[ \t]*(.*?)[ \t]*\z/) {
    my ($k, $v) = ($1, $2); $on = blank($v) ? 0 : 1;
    # A second, different name in one stay is a second place that has no heading of its own.
    if ($on and $k eq "Property name") { my $s = $SEEN{$cur} ||= [$v, $top]; stray($top, $i) if $s->[0] ne $v and !($own and $s->[1] == $top) }
    # The dates and the names on the lines of stay A count by where they stand, so %WHOSE holds each for the check below.
    # $first: the first of its other answers, bar the reason for the stay. $gap: the last line so far that is none of the form.
    # $two: a second, different name or address stands in the same unbroken list as the first of them.
    if ($on and $cur eq "A") {
      if ($k eq "Stay dates" or $k eq "Who stays here") { $WHOSE{$i} = [$k, $top, $gap] }
      elsif ($k ne "Why this stay") { $first = $i unless defined $first; $two = 1 if $gap < $first and $k =~ /\A(?:Property name|Address)\z/ and $ST{A}{$k} and $ST{A}{$k}[0] ne $v }
    }
    # A blank line is no answer, so a copy of the form left standing beside the answers counts for nothing.
    if ($on) { push @{$ST{$cur}{$k}}, $v; $ST{$cur}{filled} = 1 if $k ne "Booking status" } next;
  }
  next if $on and $l =~ /\A[ \t]+[^ \t*+|#-]/ and $l !~ /\A[ \t]*(?:$LAB)[ \t]*:/i;
  $on = 0; $gap = $i; next unless says($l) and ($sec or (!$own and $top == $acc and $l =~ /\A[ \t]*(?:[-*+][ \t]+)?\**(?:$LAB)\**[ \t]*:/i));
  stray($top, $i);
} }
# A trip is read as one with one stay until a lettered stay holds an answer. Where stay A holds none and one heading for a further
# stay holds them all, that is the one stay, unless the number or letter of the heading says that another comes first.
scan(1); my @one = (values %AT, keys %ODD);
if (@one == 1 and !(grep { $ST{$_}{filled} } keys %ST) and $L[$one[0]] !~ $LATER) { scan(1, $one[0]); scan(1) if %AT or %ODD or !$ST{A}{filled} }
scan(0) if grep { $_ ne "A" and $ST{$_}{filled} } keys %ST;
for my $h (keys %ODD) { my ($i, $n) = @{$ODD{$h}}; $AT{"line " . ($i + 1) . ($n > 1 ? " and " . ($n - 1) . " more" : "") . " under " . quoted($L[$h])} = $i }
my @SN = grep { $ST{$_}{filled} } sort keys %ST; my $units = grep { $_ ne "A" } keys %ST;
sub nm { my ($lab, $x) = @_; return $units ? "$lab of Stay $x" : $lab; }
sub said { my ($x, $lab) = @_; return scalar @{$ST{$x}{$lab} || []}; }
# A value is readable, not known yet (the bracket, an em dash or nothing), or not readable. `state` waits for every value a
# line shows, because the block is written once: @miss. `lines` stops only on one that cannot be read: @bad. `bases` stops
# there too, and on the dates of a group stay beside another, since without them no night has a base. @W: the lines that may be
# about another place, held back until every other value is read, so that all are named at once.
my (@miss, @bad, @W); sub wait_for { push @miss, $_[0]; push @bad, $_[0] if $_[1]; }
my %RK = ("Arrives:" => 1, "Departs:" => 2, "Stay dates:" => 3, "Check-in time:" => 4, "Check-out time:" => 5);
sub rk { return sprintf("0%07d", $AT{$_[0]}) if exists $AT{$_[0]}; my ($l, $x) = split / of Stay /, $_[0]; return $RK{$l} . (defined $x ? $x : ""); }
sub halt { wait_for($_, 1) for splice @W; @miss = @bad unless $op eq "state" or $op eq "insert"; return unless @miss; @miss = sort { rk($a) cmp rk($b) } @miss; print "underivable ", join(", ", @miss), "\n"; exit 0; }
wait_for($_, 1) for keys %AT;
wait_for("Arrives:", !@A) unless @A and defined $A[3];
wait_for("Departs:", !@D) unless @D and defined $D[3];
sub tm { my ($x, $lab) = @_; my $v = $ST{$x}{$lab};
  if (!said($x, $lab)) { wait_for(nm("$lab:", $x), 0); return undef }
  if (@$v == 1 and $v->[0] =~ /\A([0-9]{1,2}:[0-9]{2} [AP]M)/) { return $1 }
  wait_for(nm("$lab:", $x), 1); return undef; }
# A stay that names people is theirs alone, and is never read for the group: @G is the group stays.
my $only = @SN == 1;
my $EV = qr/\A(?:everyone|everybody|all|all of us|(?:the )?(?:whole )?(?:group|party))\.?\z/i;
my $DT = qr/(Mon|Tue|Wed|Thu|Fri|Sat|Sun), (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) ([0-9]{1,2})/;
# The dates and the names of stay A count where they stand with its other answers: above the first of them, or below it with
# nothing but lines of the form between and no second name or address in that list. Anywhere else they may be about another place. A
# trip with one stay passes them over, as it always did. Beside a further stay each is named and stops both lines.
for my $i (grep { defined $first and $_ > $first } keys %WHOSE) { my ($k, $h, $g) = @{$WHOSE{$i}}; next unless $two or $g > $first;
  pop @{$ST{A}{$k}} if $only or @{$ST{A}{$k}} > 1; next if $only;
  my $q = "$k: on line " . ($i + 1) . " under " . quoted($L[$h]); $AT{$q} = $i; push @W, $q }
my @G = grep { !(grep { $_ !~ $EV } @{$ST{$_}{"Who stays here"} || []}) } @SN;
my @U = grep { my $v = $ST{$_}{"Stay dates"}; !said($_, "Stay dates") or (@$v == 1 and ($v->[0] =~ /\A[0-9]+ nights?, dates not set\z/ or ($only and $v->[0] !~ /\A$DT to $DT, [0-9]+ nights?\z/))) } @G;
my ($cin, $cout); my ($win, $wout) = ("check-in [check-in time]", "check-out [check-out time]");
my $placed = 0;
if (!@SN) { wait_for("Check-in time:", 0); wait_for("Check-out time:", 0) }
elsif (@G == 1 and @U == 1) { $cin = tm($G[0], "Check-in time"); $cout = tm($G[0], "Check-out time") }
else { $placed = 1; my %un = map { $_ => 1 } @U;
  for my $x (@G) {
    if ($un{$x}) { wait_for(nm("Stay dates:", $x), $op eq "bases"); next }
    my $v = $ST{$x}{"Stay dates"}; wait_for(nm("Stay dates:", $x), 1) unless @$v == 1 and $v->[0] =~ /\A$DT to $DT, ([0-9]+) nights?\z/; } }
if (!@A or !@D or @bad) { halt() }
my @DIM = (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31);
sub dim { my ($m, $lp) = @_; return $DIM[$m - 1] + (($m == 2 and $lp) ? 1 : 0); }
sub doy { my ($m, $d, $lp) = @_; my $n = $d; $n += dim($_, $lp) for 1 .. $m - 1; return $n; }
my ($diff, $la, $ld);
for my $c ([0, 0, 0], [1, 1, 0], [0, 0, 1], [0, 1, 1], [1, 0, 1]) {
  my ($ya, $yd, $wrap) = @$c;
  next if $A[2] < 1 or $A[2] > dim($A[1], $ya) or $D[2] < 1 or $D[2] > dim($D[1], $yd);
  my $x = doy($D[1], $D[2], $yd) - doy($A[1], $A[2], $ya);
  if ($wrap) { $x += 365 + $ya; } elsif ($ya != $yd) { next; }
  next unless $x >= 1 and $x < 366 and ($A[0] + $x) % 7 == $D[0];
  ($diff, $la, $ld) = ($x, $ya, $yd); last;
}
unless (defined $diff) { halt(); print "underivable Departs:\n"; exit 0 }
# --- which stay: the dates of a stay are placed on the day line of the trip, day 0 being the arrival date.
my %iv; my $base = sub { return undef };
if ($placed) {
  my $place = sub { my ($ly, $wd, $m, $d) = @_; my $best;
    for my $c (-1, 0, 1) { for my $lp ($c == 0 ? ($ly) : (0, 1)) {
      next if $d < 1 or $d > dim($m, $lp);
      my $x = doy($m, $d, $lp) - doy($A[1], $A[2], $ly) + ($c == 1 ? 365 + $ly : $c == -1 ? -365 - $lp : 0);
      next unless ($A[0] + $x) % 7 == $wd; next if abs($x) > 200;
      $best = $x if !defined $best or abs($x) < abs($best); } }
    return $best; };
  my %un = map { $_ => 1 } @U;
  # The dates carry no year. Where the trip reads the same in a leap year and out of one, the stays are read both ways, together.
  my @ly = ($la); my $z = 1 - $la;
  push @ly, $z if $la == $ld and $A[2] <= dim($A[1], $z) and $D[2] <= dim($D[1], $z) and doy($D[1], $D[2], $z) - doy($A[1], $A[2], $z) == $diff;
  my @no; for my $ly (@ly) { my (%t, @b);
    for my $x (grep { !$un{$_} } @G) {
      $ST{$x}{"Stay dates"}[0] =~ /\A$DT to $DT, ([0-9]+)/;
      my $n = $7; my ($w2, $m2, $d2) = ($4, $5, $6); my $i = $place->($ly, $WD{$1}, $MON{$2}, $3); my $o = $place->($ly, $WD{$w2}, $MON{$m2}, $d2);
      if (!defined $i or !defined $o or $o - $i != $n or $n < 1) { push @b, $x } else { $t{$x} = [$i, $o, $n] } }
    if (!@b) { %iv = %t; @no = (); last } if (!@no) { @no = @b; %iv = %t } }
  if ($only and @no) { $placed = 0; $cin = tm($G[0], "Check-in time"); $cout = tm($G[0], "Check-out time"); @no = () }
  wait_for(nm("Stay dates:", $_), 1) for @no;
  my $on = sub { my ($n) = @_; return grep { $iv{$_} and $iv{$_}[0] <= $n and $n < $iv{$_}[1] } @G; };
  $base = sub { my @c = sort { $iv{$b}[2] <=> $iv{$a}[2] or $iv{$a}[0] <=> $iv{$b}[0] or $a cmp $b } $on->($_[0]); return $c[0]; };
  if (@U) {
    # A group stay with no dates could be the base of any night, so no time is shown; one that cannot be read still stops the line.
    for my $q ([0, "Check-in time"], [$diff - 1, "Check-out time"]) { for my $x ($on->($q->[0]), @U) {
      my $v = $ST{$x}{$q->[1]}; wait_for(nm("$q->[1]:", $x), 1) if said($x, $q->[1]) and !(@$v == 1 and $v->[0] =~ /\A[0-9]{1,2}:[0-9]{2} [AP]M/); } }
  } elsif ($placed and !@bad) {
    my ($s, $e) = ($base->(0), $base->($diff - 1));
    if (defined $s and $iv{$s}[0] == 0) { $cin = tm($s, "Check-in time") } else { $win = "no group check-in recorded for that day" }
    if (defined $e and $iv{$e}[1] == $diff) { $cout = tm($e, "Check-out time") } else { $wout = "no group check-out recorded for that day" }
  }
}
if ($op eq "bases") { halt() if @bad or @W; my $p; for my $n (0 .. $diff - 1) { my $b = $placed ? $base->($n) : $G[0];
  print "night ", $n + 1, ": ", (defined $b ? $b : "none"), (defined $b && defined $p && $b ne $p ? "  <- change of base from $p" : ""), "\n"; $p = $b if defined $b } exit 0 }
halt();
my $tin = defined $cin ? "check-in $cin" : $win; my $tout = defined $cout ? "check-out $cout" : $wout;
# The leg says how it is travelled where it opens with one of these words. One that opens any other way is a flight, as always.
my $word = "flight"; if (@rd and $rd[0] =~ /\A[ \t]*- (?:\*\*)?(?:[A-Za-z]+ )?(drive|car|train|bus|coach|ferry|boat|ship)\b[^:|]*:/i) { $word = lc $1; $word = "drive" if $word eq "car" }
if ($op eq "state") { print "derive\n"; exit 0 }
my @ds; my ($cm, $cd, $cl) = ($A[1], $A[2], $la);
for my $k (0 .. $diff) {
  push @ds, sprintf("%s %d (%s)", $MN[$cm - 1], $cd, $WN[($A[0] + $k) % 7]);
  $cd++; if ($cd > dim($cm, $cl)) { $cd = 1; $cm++; if ($cm > 12) { $cm = 1; $cl = $ld; } }
}
my $N = $diff - 1;
my @lines = ("- **$ds[0]:** Arrival day — " . "arrives ~" . (defined $A[3] ? $A[3] : "[arrival time]") . " local" . "; $tin");
if ($N >= 2) { push @lines, "- **$ds[1] – $ds[$diff - 1]:** Full planning days ($N days)" }
elsif ($N == 1) { push @lines, "- **$ds[1]:** Full planning days (1 day)" }
else { push @lines, "- **Full planning days:** none" }
push @lines, "- **$ds[$diff]:** Departure day — " . (defined $D[3] ? $D[3] : "[departure time]") . " $word" . "; $tout";
push @lines, "- **Total:** $N full days + 2 partial days = " . ($N + 2) . " effective planning days";
my $o1 = @O ? off($O[4]) : undef; my $o2 = off($A[4]);
if (defined $o1 and defined $o2) {
  my $dm = $o2 - $o1; my $ab = abs $dm; my $hh = int($ab / 60); my $mm = $ab % 60;
  my $hs = $mm ? sprintf("%d:%02d", $hh, $mm) : $hh;
  my $dir = $dm > 0 ? "eastbound" : $dm < 0 ? "westbound" : "no shift";
  push @lines, "- **Timezone delta:** $O[4] to $A[4] = " . ($dm < 0 ? "-" : "+") . "$hs hours, $dir";
} else { push @lines, "- **Timezone delta:** [Origin TZ] to [Destination TZ] = [+/- N hours], [eastbound/westbound]" }
if ($op eq "lines") { print map { "$_\n" } @lines; exit 0 }
if ($op eq "insert") {
  my $k; for my $i ($ls + 1 .. $le - 1) { $k = $i if $L[$i] !~ /\A[ \t]*\z/ and $L[$i] ne "---" }
  $k = $ls unless defined $k;
  my $ins = "\n### Effective Planning Days [DERIVED]\n> Derived block. Not manually edited — see `CLAUDE.md` § *Write ownership*.\n\n" . join(q(), map { "$_\n" } @lines);
  for my $i (0 .. $#R) { print $R[$i]; if ($i == $k) { print "\n" unless $R[$i] =~ /\n\z/; print $ins; } }
  exit 0;
}
exit 2;
'
_pd_perl() { perl -e "$_PD_PROG" "$@"; }   # <state | timezone | lines | bases | insert> <trip-context file>

# PLANNING_DAYS_STATE, one line: `present` where the block stands and the gate reads it; `derive` where it is absent
# and can be derived; `misspelt <line>` where it is absent and can be derived and a heading like it stands at that
# line, which the gate does not read; `n/a archived` on an ARCHIVED trip, which receives no derivation; `n/a undeclared`
# where the trip declares no approvers, whose gate does not read the block; `underivable <labels>` naming every input
# the rule cannot read, whether or not a heading like it stands.
planning_days_state() { # <trip_dir>
  local t="$1" c lc
  c="$t/trip-context.md"
  if [ ! -f "$c" ] || [ ! -r "$c" ]; then
    # A trip that declares no approvers needs no block, its gate not reading one, so it needs no file either.
    [ "$(_approval_policy "$t" 2>/dev/null)" = declared ] || { printf 'n/a undeclared\n'; return 0; }
    printf 'underivable trip-context.md\n'; return 0
  fi
  lc="$(awk '/^\*\*Lifecycle:\*\*/ { sub(/^\*\*Lifecycle:\*\*[ \t]*/, ""); sub(/[ \t\r]+$/, ""); print; exit }' "$c")"
  case "$lc" in
    ''|ACTIVE) ;;
    ARCHIVED) printf 'n/a archived\n'; return 0 ;;
    *) printf 'underivable Lifecycle:\n'; return 0 ;;
  esac
  if [ "$(_approval_policy "$t" 2>/dev/null)" != declared ]; then printf 'n/a undeclared\n'; return 0; fi
  if _planning_days_heading_ok "$t"; then printf 'present\n'; return 0; fi
  lc="$(awk 'tolower($0) ~ /^#+[ \t]*effective[ \t]*planning[ \t]*day/ { print NR; exit }' "$c")"
  if [ -n "$lc" ]; then
    case "$(_pd_perl state "$c")" in
      derive) printf 'misspelt %s\n' "$lc"; return 0 ;;
    esac
  fi
  _pd_perl state "$c"
}
_planning_days_write() { # <trip_dir> -> rc 0 with the block added; non-zero with the file unchanged
  local c="$1/trip-context.md" tmp
  tmp="$(mktemp "$c.XXXXXX")" || return 1
  if _pd_perl insert "$c" > "$tmp" && mv -f "$tmp" "$c"; then return 0; fi
  rm -f "$tmp"
  return 1
}

migration_read() { # <trip_dir> -> the records above; rc 0
  local t="$1" rel pg pd tz
  rel="$(change_confirmation_state "$t" 2>/dev/null)"
  printf 'released %s\n' "${rel:-undetermined}"
  pg="$(newest_site_html "$t")"
  if [ -z "$pg" ]; then printf 'site no-page\n'
  elif [ "$(stamp_placeholder_rule "$pg" 2>/dev/null)" = ok ]; then printf 'site ready\n'
  else printf 'site needed\n'
  fi
  pd="$(planning_days_state "$t")"
  printf 'planning-days %s\n' "$pd"
  if [ "$pd" = derive ] || [ "${pd%% *}" = misspelt ]; then
    tz="$(_pd_perl timezone "$t/trip-context.md")"
    if [ -n "$tz" ]; then printf 'planning-days-timezone %s\n' "$tz"; fi
  fi
  return 0
}

# The notice for a misspelt planning-days heading, once the block is written after the last line of ## Logistics.
_planning_days_misspelt_note() { # <trip_dir> <planning_days_state's line, misspelt <n>>
  printf 'migration: trip-context.md line %s, %s, reads like the planning-days heading but is not it. It is left in place and not read; the ### Effective Planning Days [DERIVED] block was written after the last line of ## Logistics.\n' \
    "${2#misspelt }" "$(awk -v n="${2#misspelt }" 'NR == n { print; exit }' "$1/trip-context.md")" >&2
}
# THE PLANNING-DAYS STEP ON A TRIP ALREADY CARRIED OVER. Such a trip lacks the block where it declared approvers after it
# was carried over, or the block was taken out or misspelt since. Where the gate would hold it on row 12a, the block is
# written as a trip carried over now gains it, by the same derivation, once: derivable, the whole block; misspelt, the
# block after the last line of ## Logistics, with the notice; not derivable, held, naming every input. A block that is
# present is never rewritten, and a trip the gate does not hold on row 12a is left as it is. Where the gate admitted a
# staged record of this version's (_GATE_STAGED_OWN), nothing is written: the trip holds on that record, which confirm
# settles. An archived trip receives no derivation; row 12a names its exit. One line, rc 0:
#   wrote planning-days | nothing-to-migrate migrated | held <planning-days | staged-record | write-failed>
_migration_planning_days() { # <trip_dir>
  local t="$1" pd
  if [ "$(publish_check "$t" 2>/dev/null)" != 'undetermined 12a planning-days' ]; then
    printf 'nothing-to-migrate migrated\n'; return 0
  fi
  pd="$(planning_days_state "$t")"
  case "$pd" in
    derive|misspelt\ *) ;;
    underivable*) printf 'held planning-days\n'; return 0 ;;
    *) printf 'nothing-to-migrate migrated\n'; return 0 ;;
  esac
  if [ -n "$_GATE_STAGED_OWN" ]; then printf 'held staged-record\n'; return 0; fi
  _take_trip_lock "$t" migrate
  if ! _planning_days_write "$t"; then printf 'held write-failed\n'; return 0; fi
  if [ "${pd%% *}" = misspelt ]; then _planning_days_misspelt_note "$t" "$pd"; fi
  printf 'wrote planning-days\n'
  return 0
}

migration_apply() { # <trip_dir> -> one line (above); rc 0
  local t="$1" nx rf pr reg pol rel bd="" pubd="" tre='^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$'
  local pd pg v0 v i p fl l a b c newer="" ans od now plan="" page="" kind lines first x5 tmp n=0 nl='
'
  nx="$(staged_record_path "$t")"
  if { [ -e "$nx" ] || [ -L "$nx" ]; } && [ -z "$_GATE_STAGED_OWN" ]; then printf 'held staged-record\n'; return 0; fi
  rf="$(published_itinerary_path "$t")"
  pr="$(published_record_read "$t")"
  reg="$(_proposal_register_state "$t")"
  pol="$(_approval_policy "$t" 2>/dev/null)"
  case "$pr" in
    recorded\ *) _migration_planning_days "$t"; return 0 ;;
    absent)
      if [ "$reg" != absent ]; then _migration_planning_days "$t"; return 0; fi
      if [ "$pol" = none ]; then printf 'nothing-to-migrate unpublished\n'; return 0; fi ;;
  esac
  # A staged record _gate_run admitted is a push of this version's, made after the trip was carried over: with anything
  # left to carry over, it is not that push's, and it holds before anything is written.
  if [ -n "$_GATE_STAGED_OWN" ]; then printf 'held staged-record\n'; return 0; fi
  if [ "$pol" = malformed ]; then printf 'held approvers\n'; return 0; fi
  # A register beside a publish record that cannot be read is a trip already carried over whose record broke: the hold
  # names that record and how to clear it, and the released reading, which is for a trip on the released scheme, is not asked.
  if [ "$reg" != absent ] && [ "$pr" = unusable ]; then printf 'held published-record\n'; return 0; fi
  rel="$(change_confirmation_state "$t" 2>/dev/null)"
  if [ -z "$rel" ] || [ "$rel" = undetermined ]; then printf 'held released-undetermined\n'; return 0; fi
  if [ "$pr" != absent ] && [ "$pr" != released ]; then printf 'held published-record\n'; return 0; fi
  if [ "$reg" = bad ]; then printf 'held register\n'; return 0; fi
  if [ "$pr" = released ]; then
    bd="$(_baseline_record "$rf")"
    pubd="$(awk 'index($0, "published=") == 1 { print substr($0, 11); exit }' "$rf")"
    if ! [[ "$pubd" =~ $tre ]]; then printf 'held released-date\n'; return 0; fi
  fi
  pd="$(planning_days_state "$t")"
  case "$pd" in underivable*) printf 'held planning-days\n'; return 0 ;; esac
  pg="$(newest_site_html "$t")"
  v0="$(itinerary_version_read "$t")"
  case "$v0" in undetermined*) printf 'held keys\n'; return 0 ;; esac
  # A keyed file changed after the page was built may not be on the page the released code names (decision C9).
  while IFS= read -r l; do
    case "$l" in "file "*) ;; *) continue ;; esac
    read -r a b c <<< "$l"
    if [ "$t/$b" -nt "$pg" ]; then newer="$newer$b$nl"; fi
  done <<< "$v0"
  if [ -n "$newer" ]; then
    if ! _confirm_has_terminal; then printf 'held sources-newer terminal-required\n'; return 0; fi
    printf 'migration: these files changed after the site page was built, so the page may not show them:\n' >&2
    printf '%s' "$newer" | awk '{ print "  " $0 }' >&2
    printf 'Type CONFIRM to key the plan as these files now stand, or anything else to stop: ' >&2
    ans=""; IFS= read -r ans || true
    if [ "$ans" != CONFIRM ]; then printf 'held sources-newer declined\n'; return 0; fi
  fi
  _take_trip_lock "$t" migrate
  case "$pd" in
    derive|misspelt\ *)
      if ! _planning_days_write "$t"; then printf 'held write-failed\n'; return 0; fi
      n=$((n+1))
      if [ "${pd%% *}" = misspelt ]; then _planning_days_misspelt_note "$t" "$pd"; fi ;;
  esac
  v="$(itinerary_version_read "$t")"
  case "$v" in undetermined*) printf 'held keys\n'; return 0 ;; esac
  i="$(_iv_field "$v" itinerary)"; p="$(_iv_field "$v" page)"
  fl="$(awk '$1 == "file"' <<< "$v")"
  od="$(itinerary_digest "$pg" 2>/dev/null)"
  if [ -z "$od" ]; then printf 'held keys\n'; return 0; fi
  now="$(_iso_now)"
  if [ "$reg" = ok ]; then
    first="$(awk 'NR == 1' "$(proposal_register_path "$t")")"
    read -r _ _ _ _ x5 _ <<< "$first"
    now="$x5"
  fi
  if [ "$pr" = absent ]; then
    kind=open
    lines="proposal 1 $i none $now $(_proposal_summary_date "$t" "")"
  elif [ "$rel" = none-pending ]; then
    kind=published; plan="$i"; page="$p"
    if [ "$(stamp_placeholder_rule "$pg" 2>/dev/null)" = ok ]; then page="$(_carried_page_of "$bd")"; fi
    lines="proposal 1 $i none $now none"
  else
    kind=open; plan="$(_carried_key_of "$bd")"; page="$(_carried_page_of "$bd")"
    lines="proposal 1 $i $plan $now $(_proposal_summary_date "$t" "${pubd:0:10}")"
  fi
  lines="$lines$nl$fl${nl}carried $od $i $now$nl"
  if [ "$reg" = ok ]; then
    if [ "$(cat "$(proposal_register_path "$t")")$nl" != "$lines" ]; then
      if [ "$n" -gt 0 ]; then printf 'held register-after-write\n'; else printf 'held register\n'; fi
      return 0
    fi
  else
    if ! _proposal_append "$t" "$lines"; then printf 'held write-failed\n'; return 0; fi
    n=$((n+1))
  fi
  if [ -n "$plan" ]; then
    tmp="$(mktemp "$nx.XXXXXX")" || { printf 'held write-failed\n'; return 0; }
    if ! { printf 'plan=%s\npage=%s\npublished=%s\nrefreshed=%s\nreplaces=none\n' "$plan" "$page" "$pubd" "$pubd" > "$tmp" \
           && mv -f "$tmp" "$nx"; }; then
      rm -f "$tmp"; printf 'held write-failed\n'; return 0
    fi
    if ! published_record_commit "$t"; then rm -f "$nx"; printf 'held write-failed\n'; return 0; fi
    n=$((n+1))
  fi
  printf 'migrated %s %s %s\n' "$kind" "$i" "$n"
  return 0
}

# STAGED_RECORD_RESOLVE: a released staged record beside the released published record — a push that stopped between
# its push and its rename — settled by the organizer, who looks at the live site and states which plan it carries. At a
# terminal only, with no flag to skip it (ADR-007 § 2); it reads nothing over the network and writes no confirmation.
# STAGED moves the staged record over the published one, which is kept beside it as .published-itinerary.replaced-XXXXXX;
# PUBLISHED sets the staged record aside as .published-itinerary.next.replaced-XXXXXX. Either way both records are kept,
# and migration then maps the trip as it maps any. Both files are read again under the lock, and a change between the
# question and the answer writes nothing. One line, rc 0:
#   resolved <published | staged> | nothing-staged | declined | changed-while-resolving
#   | refused <terminal-required | staged-unreadable | record | write-failed>
# A staged record in this version's shape (plan=, page=) is the one a push of this version left; it is asked about the
# same way, against a published record in the same shape or none, and STAGED puts it in place by published_record_commit.
# A pair of records in different schemes is refused as `record`.
_record_published_field() { # <record file> -> `published <time>`, or `none`
  if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'none'; return 0; fi
  awk 'index($0, "published=") == 1 { printf "published %s", substr($0, 11); f = 1; exit } END { if (!f) printf "none" }' "$1"
}
staged_record_resolve() { # <trip_dir>
  local t="$1" nx rec sp rp a b=absent ans keep="" sch
  if ! _confirm_has_terminal; then printf 'refused terminal-required\n'; return 0; fi
  nx="$(staged_record_path "$t")"; rec="$(published_itinerary_path "$t")"
  sp="$(_published_record_parse "$nx")"
  case "$sp" in
    absent) printf 'nothing-staged\n'; return 0 ;;
    released) sch=released ;;
    recorded\ *) sch=recorded ;;
    *) printf 'refused staged-unreadable\n'; return 0 ;;
  esac
  rp="$(_published_record_parse "$rec")"
  case "$sch:$rp" in released:absent|released:released|recorded:absent|recorded:recorded\ *) ;; *) printf 'refused record\n'; return 0 ;; esac
  a="$(cksum < "$nx")"
  if [ "$rp" != absent ]; then b="$(cksum < "$rec")"; fi
  printf 'A staged record stands beside the published one, so which plan the live site carries is not recorded.\n' >&2
  printf '  published record: %s\n' "$(_record_published_field "$rec")" >&2
  printf '  staged record:    %s\n' "$(_record_published_field "$nx")" >&2
  printf 'Look at the live site. Type PUBLISHED if it carries the published plan, STAGED if it carries the staged one, or anything else to stop: ' >&2
  ans=""; IFS= read -r ans || true
  case "$ans" in PUBLISHED|STAGED) ;; *) printf 'declined\n'; return 0 ;; esac
  _take_trip_lock "$t" staged-resolve
  if [ "$(cksum < "$nx" 2>/dev/null)" != "$a" ]; then printf 'changed-while-resolving\n'; return 0; fi
  if [ "$b" = absent ]; then
    if [ -e "$rec" ] || [ -L "$rec" ]; then printf 'changed-while-resolving\n'; return 0; fi
  elif [ "$(cksum < "$rec" 2>/dev/null)" != "$b" ]; then
    printf 'changed-while-resolving\n'; return 0
  fi
  if [ "$ans" = STAGED ] && [ "$sch" = recorded ]; then
    if published_record_commit "$t"; then printf 'resolved staged\n'; return 0; fi
    printf 'refused write-failed\n'; return 0
  fi
  if [ "$ans" = STAGED ]; then
    if [ "$b" != absent ]; then
      keep="$(mktemp "$rec.replaced-XXXXXX")" || { printf 'refused write-failed\n'; return 0; }
      if ! cat "$rec" > "$keep"; then rm -f "$keep"; printf 'refused write-failed\n'; return 0; fi
    fi
    if mv -f "$nx" "$rec"; then printf 'resolved staged\n'; return 0; fi
    if [ -n "$keep" ]; then rm -f "$keep"; fi
    printf 'refused write-failed\n'; return 0
  fi
  keep="$(mktemp "$nx.replaced-XXXXXX")" || { printf 'refused write-failed\n'; return 0; }
  if mv -f "$nx" "$keep"; then printf 'resolved published\n'; return 0; fi
  rm -f "$keep"
  printf 'refused write-failed\n'
  return 0
}

# THE ERASURE CARRY-OVER. An erasure (/trip-record erase) moves the itinerary key by rewriting one person's name; the
# group approved the plan before the rewrite. Approvals carry when the new version equals the old one with exactly the
# erase verb's defined rewrites applied: the roster row as the verb writes it — its name cell a `per-` token, its profile
# path repointed to that token's file, every other cell `—` — and the name replaced elsewhere: inside ## Group in
# trip-context.md, in every other keyed file, and in every retained copy. A name is matched whole, case-sensitively, on
# Unicode word boundaries, and never inside another person's whole name (another roster name, or a [THIRD-PARTY] entry
# of the traveler model). Any other change reads no-carry, and the group is asked again.
#   erasure_snapshot <trip> <dir>      keeps, before the erasure, the version, the keyed files, the retained copies
#                                      (outputs/final-itinerary-v*.md and .published-page) and the traveler model
#   erasure_carry_check <trip> <dir>   `carry <old key> <new key>` or `no-carry <cause>`; it writes nothing
#   erasure_carry_over <trip> <dir>    the alias line appended under the lock; `carried <old> <new>`, then
#                                      `page-copy <old page key> <new page key>` or `page-copy none`
# The carry-over does not write the published record. The kept page copy is served only against the record's `page=`
# (published_page_for_key), and the erasure moves the copy's page key, so the push that follows an erasure records the
# copy's new key there.
_ER_PROG='
use strict; use warnings; use Encode qw(decode encode FB_CROAK);
my $op = shift @ARGV;
sub slurp { my ($p) = @_; open my $h, "<", $p or return undef; binmode $h; local $/; my $s = <$h>; close $h; return defined $s ? $s : q(); }
sub cells { my ($l) = @_; my @c = split /\|/, $l, -1; shift @c; pop @c if @c and $c[-1] =~ /\A[ \t]*\z/;
  s/\A[ \t]+|[ \t]+\z//g for @c; return @c; }
sub group_rows { my ($s) = @_; my ($in, @rows) = (0);
  for my $l (split /\n/, $s, -1) { my $x = $l; $x =~ s/\r\z//;
    if ($x eq "## Group") { $in = 1; next }
    last if $in and $x =~ /\A## /;
    if ($in and $x =~ /\A\|/) { push @rows, $x } elsif ($in and @rows) { last } }
  return @rows; }
if ($op eq "roster") {
  my ($o, $n) = (slurp($ARGV[0]), slurp($ARGV[1]));
  exit 3 unless defined $o and defined $n;
  my @O = group_rows($o); my @N = group_rows($n);
  exit 4 unless @O >= 3 and @O == @N and $O[0] eq $N[0] and $O[1] eq $N[1];
  my ($r, $hits) = (undef, 0);
  for my $i (2 .. $#O) { my @x = cells($O[$i]); my @y = cells($N[$i]);
    if (@y and $y[0] =~ /\Aper-[0-9a-f]{4}\z/ and !(@x and $x[0] =~ /\Aper-[0-9a-f]{4}\z/)) { $r = $i; $hits++ } }
  exit 4 unless $hits == 1;
  my @x = cells($O[$r]); my @y = cells($N[$r]); my $tok = $y[0];
  exit 4 unless @x == @y;
  for my $j (1 .. $#x) {
    if ($x[$j] =~ /\A(`?)travelers\/[^`|]*\.md(`?)\z/) { exit 4 unless $y[$j] eq "$1travelers/$tok.md$2" }
    else { exit 4 unless $y[$j] eq "—" }
  }
  print "row $r\nsubject $x[0]\ntoken $tok\n";
  for my $i (2 .. $#O) { next if $i == $r; my @c = cells($O[$i]); print "other $c[0]\n" if @c and length $c[0]; }
  exit 0;
}
if ($op eq "thirdparty") {
  my $s = slurp($ARGV[0]); exit 0 unless defined $s;
  for my $l (split /\n/, $s) { next unless $l =~ /\A## (.+)\z/; my $h = $1; next unless index($h, "`[THIRD-PARTY]`") >= 0;
    $h =~ s/[ \t]*`.*\z//; print "other $h\n" if length $h; }
  exit 0;
}
if ($op eq "sub") {
  my ($subj, $tok, $others, $in, $scope, $row, $ridx) = @ARGV;
  my $s = slurp($in); exit 3 unless defined $s;
  my $u = eval { decode("UTF-8", $s, FB_CROAK) }; exit 5 unless defined $u;
  my @o = sort { length($b) <=> length($a) } grep { length } map { decode("UTF-8", $_) } split /\n/, $others;
  my $sj = decode("UTF-8", $subj); my $tk = decode("UTF-8", $tok);
  my $alt = @o ? join("|", map { quotemeta } @o) : "(?!)";
  my $re = qr/(?<!\w)(?:($alt)|\Q$sj\E)(?!\w)/;
  my $sb = sub { my ($t) = @_; $t =~ s/$re/defined $1 ? $1 : $tk/ge; return $t; };
  if ($scope eq "group") {
    my ($g, $ri, $acc) = (0, -1, q()); my $rt = decode("UTF-8", $row);
    for my $l (split /(?<=\n)/, $u) { my $x = $l; $x =~ s/\r?\n\z//;
      if ($x eq "## Group") { $g = 1; $acc .= $l; next }
      $g = 0 if $g and $x =~ /\A## /;
      unless ($g) { $acc .= $l; next }
      $ri++ if $x =~ /\A\|/;
      if ($x =~ /\A\|/ and $ri == $ridx) { my ($e) = $l =~ /(\r?\n)\z/; $acc .= $rt . (defined $e ? $e : q()); next }
      $acc .= $sb->($l); }
    $u = $acc;
  } else { $u = $sb->($u); }
  print encode("UTF-8", $u); exit 0;
}
exit 2;
'
_er_perl() { perl -e "$_ER_PROG" "$@"; }   # <roster | thirdparty | sub> <args…>

erasure_snapshot() { # <trip_dir> <snapshot dir> -> rc 0 with the snapshot written; non-zero otherwise
  local t="$1" s="$2" v l a b c f
  v="$(itinerary_version_read "$t")"
  mkdir -p "$s/kept/outputs" "$s/model" || return 1
  printf '%s\n' "$v" > "$s/version" || return 1
  : > "$s/retained" || return 1
  while IFS= read -r l; do
    case "$l" in "file "*) ;; *) continue ;; esac
    read -r a b c <<< "$l"
    mkdir -p "$s/kept/$(dirname "$b")" || return 1
    cp -p "$t/$b" "$s/kept/$b" || return 1
  done <<< "$v"
  for f in "$t"/outputs/final-itinerary-v*.md "$t/.published-page"; do
    [ -f "$f" ] || continue
    b="${f#"$t"/}"
    cp -p "$f" "$s/kept/$b" || return 1
    printf '%s\n' "$b" >> "$s/retained" || return 1
  done
  if [ -f "$t/outputs/traveler-model.md" ]; then
    cp -p "$t/outputs/traveler-model.md" "$s/model/traveler-model.md" || return 1
  fi
  return 0
}

erasure_carry_check() { # <trip_dir> <snapshot dir> -> one line (above); rc 0
  local t="$1" s="$2" v0 v1 i0 i1 r row subj tok others l a b c e k rc f cur="" nl='
'
  if [ ! -f "$s/version" ] || [ ! -r "$s/version" ] || [ ! -f "$s/retained" ]; then printf 'no-carry snapshot\n'; return 0; fi
  v0="$(cat "$s/version")"; v1="$(itinerary_version_read "$t")"
  case "$v0" in undetermined*|'') printf 'no-carry keys\n'; return 0 ;; esac
  case "$v1" in undetermined*|'') printf 'no-carry keys\n'; return 0 ;; esac
  i0="$(_iv_field "$v0" itinerary)"; i1="$(_iv_field "$v1" itinerary)"
  if [ "$i0" = "$i1" ]; then printf 'no-carry unchanged\n'; return 0; fi
  if [ "$(awk '$1 == "state"' <<< "$v0")" != "$(awk '$1 == "state"' <<< "$v1")" ]; then printf 'no-carry state\n'; return 0; fi
  if [ "$(awk '$1 == "file" { print $2 }' <<< "$v0")" != "$(awk '$1 == "file" { print $2 }' <<< "$v1")" ]; then
    printf 'no-carry file-set\n'; return 0
  fi
  r="$(_er_perl roster "$s/kept/trip-context.md" "$t/trip-context.md")" || { printf 'no-carry roster\n'; return 0; }
  row="$(awk '$1 == "row" { print $2 }' <<< "$r")"
  subj="$(awk 'index($0, "subject ") == 1 { print substr($0, 9) }' <<< "$r")"
  tok="$(awk 'index($0, "token ") == 1 { print substr($0, 7) }' <<< "$r")"
  others="$( { awk 'index($0, "other ") == 1 { print substr($0, 7) }' <<< "$r"
               _er_perl thirdparty "$s/model/traveler-model.md" | awk '{ print substr($0, 7) }'; } )"
  e="$(mktemp -d "$s/expect.XXXXXX")" || { printf 'no-carry write-failed\n'; return 0; }
  while IFS= read -r l; do
    case "$l" in "file "*) ;; *) continue ;; esac
    read -r a b c <<< "$l"
    mkdir -p "$e/$(dirname "$b")"
    if [ "$b" = trip-context.md ]; then
      _er_perl sub "$subj" "$tok" "$others" "$s/kept/$b" group \
        "$(awk -v n="$row" '/^## Group$/ { g = 1; next } g && /^## / { exit } g && /^\|/ { if (k++ == n) { print; exit } }' "$t/$b")" \
        "$row" > "$e/$b"
    else
      _er_perl sub "$subj" "$tok" "$others" "$s/kept/$b" whole > "$e/$b"
    fi
    rc=$?
    if [ "$rc" -eq 5 ]; then rm -rf "$e"; printf 'no-carry encoding\n'; return 0; fi
    if [ "$rc" -ne 0 ]; then rm -rf "$e"; printf 'no-carry keys\n'; return 0; fi
    k="$(_iv_perl digest "$(_iv_kind "$b")" "$e/$b")" || k=""
    if [ -z "$k" ] || [ "$k" != "$c" ]; then rm -rf "$e"; printf 'no-carry keyed-bytes %s\n' "$b"; return 0; fi
  done <<< "$v1"
  for f in "$t"/outputs/final-itinerary-v*.md "$t/.published-page"; do
    [ -f "$f" ] || continue
    cur="$cur${f#"$t"/}$nl"
  done
  while IFS= read -r b; do
    [ -n "$b" ] || continue
    case "$nl$cur" in *"$nl$b$nl"*) ;; *) rm -rf "$e"; printf 'no-carry retained-copy %s\n' "$b"; return 0 ;; esac
    mkdir -p "$e/$(dirname "$b")"
    _er_perl sub "$subj" "$tok" "$others" "$s/kept/$b" whole > "$e/$b"
    rc=$?
    if [ "$rc" -eq 5 ]; then rm -rf "$e"; printf 'no-carry encoding\n'; return 0; fi
    if [ "$rc" -ne 0 ] || ! cmp -s "$e/$b" "$t/$b"; then rm -rf "$e"; printf 'no-carry retained-copy %s\n' "$b"; return 0; fi
  done < "$s/retained"
  while IFS= read -r b; do
    [ -n "$b" ] || continue
    if ! grep -qxF -- "$b" "$s/retained"; then rm -rf "$e"; printf 'no-carry retained-copy %s\n' "$b"; return 0; fi
  done <<< "$cur"
  rm -rf "$e"
  printf 'carry %s %s\n' "$i0" "$i1"
  return 0
}

erasure_carry_over() { # <trip_dir> <snapshot dir> -> lines (above); rc 0
  local t="$1" s="$2" r i0 i1 f tmp k0 k1
  _take_trip_lock "$t" erasure-carry-over
  r="$(erasure_carry_check "$t" "$s")"
  case "$r" in carry\ *) ;; *) printf '%s\n' "$r"; return 0 ;; esac
  read -r _ i0 i1 <<< "$r"
  f="$(proposal_register_path "$t")"
  tmp="$(mktemp "$f.XXXXXX")" || { printf 'no-carry write-failed\n'; return 0; }
  if [ -e "$f" ] && ! cat "$f" > "$tmp"; then rm -f "$tmp"; printf 'no-carry write-failed\n'; return 0; fi
  if ! printf 'carried %s %s %s\n' "$i0" "$i1" "$(_iso_now)" >> "$tmp"; then rm -f "$tmp"; printf 'no-carry write-failed\n'; return 0; fi
  if [ -n "$(_proposals_grammar "$tmp")" ]; then rm -f "$tmp"; printf 'no-carry register\n'; return 0; fi
  if ! mv -f "$tmp" "$f"; then rm -f "$tmp"; printf 'no-carry write-failed\n'; return 0; fi
  printf 'carried %s %s\n' "$i0" "$i1"
  k0="$(page_key_of "$s/kept/.published-page" 2>/dev/null)" || k0=""
  k1="$(page_key_of "$(published_page_copy_path "$t")" 2>/dev/null)" || k1=""
  if [ -n "$k0" ] && [ -n "$k1" ]; then printf 'page-copy %s %s\n' "$k0" "$k1"; else printf 'page-copy none\n'; fi
  return 0
}

# ERASURE_PREVIEW_SWEEP: an erased person's name may stand in a hosted preview, so an erasure takes every preview down
# through the preview's own take-down, recorded with the cause `erase`. A trip with no published record, no staged one,
# no preview record and no clone answers `nothing-published` and reaches for no repository.
erasure_preview_sweep() { # <trip_dir>
  local t="$1" f
  for f in "$(published_itinerary_path "$t")" "$(staged_record_path "$t")" "$(preview_record_path "$t")" "$t/.publish"; do
    if [ -e "$f" ] || [ -L "$f" ]; then
      ( _take_trip_lock "$t" erase
        preflight; resolve_noreply_identity
        _preview_refuse_pending_rotation "$t"
        _preview_take_down "$t" erase )
      return $?
    fi
  done
  printf 'nothing-published\n'
  return 0
}

# _field_class_values <trip_dir> -> records on stdout, tab-separated:
#   V  <selector> <value>   a stated value of a declared field, from a value source on file
#   NOTE <what>             a value source not on file, or a person reference that does not resolve
#   UNREAD <what> <line>    a value source, or a traveller file read for its person reference, present but not a
#                           readable regular file, or that fails _guard_source_bytes; or a traveller file or
#                           person record that fails the front-matter check — the caller stops. <line> is
#                           there only for that check: the first line that failed, and which file it is on
# <what> is a scope as the declaration writes it, or `person record <id>` for a minted id; never a file name. A
# file failing the front-matter check is named after its scope, in parentheses, by what was found, and a
# traveller file by its place in name order.
# Each value source is read through the functions the page guard reads it through (ONE READ OF A VALUE SOURCE,
# above nonpublishable_values): its bytes tested by _guard_source_bytes, at each of the four places one is read (a
# scope's file, a traveller file read for its person reference, a person record, its merge target); each
# reference by _guard_source_key, whose comment states the front-matter check; and its lines by
# _guard_label_lines. A traveller file or person record that fails the front-matter check stops, rather than
# passing as one with no reference; a merge target, whose key is never followed, is named as a longer chain, as
# one carrying a key the reader reads is. A version-0 file that passes it is read as carrying no reference, and
# its values are harvested as any file's are.
# Returns 2 when the declaration yields no `field` row, or reads in part.
_field_class_values() { # <trip_dir>
  local trip_dir="$1" fc_rows fc_n fc_all fc_cand fc_scope fc_glob fc_f fc_any fc_pf fc_refs fc_key fc_store
  local fc_rec fc_merge fc_tgt fc_srcs="" fc_sels fc_rc fc_at fc_text tab
  tab="$(printf '\t')"
  fc_all="$(_guard_declared_rows)"
  fc_cand="$(_guard_declared_candidates)"
  if [ "${fc_cand:-0}" -ne "$(printf '%s' "$fc_all" | awk 'NF { c++ } END { print c + 0 }')" ]; then return 2; fi
  fc_rows="$(printf '%s\n' "$fc_all" | awk '$1 == "field"')"
  fc_n="$(printf '%s' "$fc_rows" | awk 'NF { c++ } END { print c + 0 }')"
  if [ "$fc_n" -eq 0 ]; then return 2; fi
  fc_sels="$(printf '%s\n' "$fc_rows" | awk '!seen[$2]++ { printf "%s%s", (n++ ? " " : ""), $2 }')"
  while IFS= read -r fc_scope; do
    [ -n "$fc_scope" ] || continue
    if [ "$fc_scope" = "$_GUARD_DECL_ARTIFACT_PERSON" ]; then
      fc_at=0
      # shellcheck disable=SC2086  # the scope's `<token>` is a glob by the declaration's own column grammar
      for fc_pf in "$trip_dir"/$(printf '%s' "$_GUARD_DECL_ARTIFACT_PROFILE" | sed 's/<[^>]*>/*/g'); do
        [ -e "$fc_pf" ] || [ -L "$fc_pf" ] || continue
        fc_at=$((fc_at + 1))
        if [ ! -f "$fc_pf" ] || [ ! -r "$fc_pf" ]; then printf 'UNREAD\t%s\n' "$_GUARD_DECL_ARTIFACT_PROFILE"; continue; fi
        # The reference is read by the shared reader (_guard_source_key). A file that fails its byte test or its
        # front-matter check stops the publish; the check's failing line is the record's third field.
        fc_refs="$(_guard_source_key "$fc_pf" "$_GUARD_REF_KEY")" && fc_rc=0 || fc_rc=$?
        case "$fc_rc" in
          0) ;;
          2) printf 'UNREAD\t%s (a person reference the check could not read from front matter opening on the first line)\tline %s of traveler file %s in name order\n' "$_GUARD_DECL_ARTIFACT_PROFILE" "${fc_refs:-?}" "$fc_at"; continue ;;
          *) printf 'UNREAD\t%s\n' "$_GUARD_DECL_ARTIFACT_PROFILE"; continue ;;
        esac
        [ -n "$fc_refs" ] || continue
        if [ "$(printf '%s\n' "$fc_refs" | awk 'NF { c++ } END { print c + 0 }')" -ne 1 ]; then
          printf 'NOTE\ta person reference that is not single-valued\n'; continue
        fi
        fc_key="$fc_refs"
        # shellcheck disable=SC2254  # the person-key glob is a pattern held in a variable; quoted, it would match only its own text
        case "$fc_key" in $_GUARD_PERSON_KEY_GLOB) ;; *) printf 'NOTE\ta person reference that is not a minted id\n'; continue ;; esac
        if [ -d "$trip_dir/$_GUARD_PERSON_STORE" ]; then fc_store="$trip_dir/$_GUARD_PERSON_STORE"; else fc_store="$_GUARD_DATA_ROOT/$_GUARD_PERSON_STORE"; fi
        fc_rec="$fc_store/$fc_key.md"
        if [ ! -e "$fc_rec" ] && [ ! -L "$fc_rec" ]; then printf 'NOTE\tperson record %s\n' "$fc_key"; continue; fi
        if [ ! -f "$fc_rec" ] || [ ! -r "$fc_rec" ]; then printf 'UNREAD\tperson record %s\n' "$fc_key"; continue; fi
        # A record is a value source even when it redirects, so it is read whichever way its merge key comes back.
        fc_merge="$(_guard_source_key "$fc_rec" "$_GUARD_MERGE_KEY")" && fc_rc=0 || fc_rc=$?
        case "$fc_rc" in
          0) ;;
          2) printf 'UNREAD\tperson record %s (a merge key the check could not read from front matter opening on the first line)\tline %s of person record %s\n' "$fc_key" "${fc_merge:-?}" "$fc_key"; continue ;;
          *) printf 'UNREAD\tperson record %s\n' "$fc_key"; continue ;;
        esac
        fc_srcs="$fc_srcs$fc_rec$tab"
        [ -n "$fc_merge" ] || continue
        # shellcheck disable=SC2254  # the person-key glob is a pattern held in a variable; quoted, it would match only its own text
        case "$fc_merge" in $_GUARD_PERSON_KEY_GLOB) ;; *) printf 'NOTE\ta merge target that is not a minted id\n'; continue ;; esac
        fc_tgt="$fc_store/$fc_merge.md"
        if [ ! -e "$fc_tgt" ] && [ ! -L "$fc_tgt" ]; then printf 'NOTE\tperson record %s\n' "$fc_merge"; continue; fi
        if [ ! -f "$fc_tgt" ] || [ ! -r "$fc_tgt" ]; then printf 'UNREAD\tperson record %s\n' "$fc_merge"; continue; fi
        # A target's own merge key is never followed, so one that is there, or might be, is named in a note.
        fc_refs="$(_guard_source_key "$fc_tgt" "$_GUARD_MERGE_KEY")" && fc_rc=0 || fc_rc=$?
        if [ "$fc_rc" -eq 1 ]; then printf 'UNREAD\tperson record %s\n' "$fc_merge"; continue; fi
        fc_srcs="$fc_srcs$fc_tgt$tab"
        if [ "$fc_rc" -ne 0 ] || [ -n "$fc_refs" ]; then printf 'NOTE\ta merge chain longer than one hop\n'; fi
      done
      continue
    fi
    fc_glob="$(printf '%s' "$fc_scope" | sed 's/<[^>]*>/*/g')"
    fc_any=0
    # shellcheck disable=SC2086  # the scope's `<token>` is a glob by the declaration's own column grammar
    for fc_f in "$trip_dir"/$fc_glob; do
      [ -e "$fc_f" ] || [ -L "$fc_f" ] || continue
      fc_any=1
      if [ ! -f "$fc_f" ] || [ ! -r "$fc_f" ] || ! _guard_source_bytes "$fc_f"; then printf 'UNREAD\t%s\n' "$fc_scope"; continue; fi
      fc_srcs="$fc_srcs$fc_f$tab"
    done
    [ "$fc_any" -eq 1 ] || printf 'NOTE\t%s\n' "$fc_scope"
  done <<EOF
$(printf '%s\n' "$fc_rows" | awk '!seen[$3]++ { print $3 }')
EOF
  [ -n "$fc_srcs" ] || return 0
  printf '%s' "$fc_srcs" | tr '\t' '\n' | awk 'NF && !seen[$0]++' | while IFS= read -r fc_f; do
    fc_text="$(_guard_label_lines "$fc_f" "$fc_sels")" \
      && LC_ALL=C awk -v SELS="$fc_sels" "$_GUARD_AWK_HELPERS$_GUARD_LABEL_AWK"'
      BEGIN { n = split(SELS, S, " ") }
      {
        lab = narrow_label($0)
        for (i = 1; i <= n; i++) {
          if (field_hit(lab, S[i])) {
            val = lab; sub(/^[^:]*:[ \t]*/, "", val); val = clean(val)
            if (stated(val)) printf "V\t%s\t%s\n", S[i], val
            break
          }
        }
      }' <<<"$fc_text" || printf 'UNREAD\ta value source that could not be parsed\n'
  done
  return 0
}

# _build_source_hits <file> -> the first line of a bound file that stops the publish, as
# "<line>\t<selector>\t<label|exact>", or nothing. The selectors arrive in BS_SELS, space-joined, and the stated
# values in BS_VALS as "<selector>\t<value>" lines, both through the environment and compared with index(),
# never as a pattern. A line's label and its folding are _GUARD_LABEL_AWK's, which a value source is read by too.
# One program, run under LC_ALL=C: every multibyte character it folds or splits at is
# named by its exact bytes, in octal, so the split and the folding are byte-exact on every host and awk.
_build_source_hits() { # <file>
  LC_ALL=C awk "$_GUARD_AWK_HELPERS$_GUARD_LABEL_AWK"'
    function norm(s) {
      s = fold(tolower(s))
      gsub(/[*_`]/, " ", s)
      gsub(/[ \t]+/, " ", s); sub(/^ /, "", s); sub(/ $/, "", s)
      return s
    }
    function digits(s) { gsub(/[^0-9]/, "", s); return s }
    function distinctive(c,   w, nw, k, hit) {
      if (c ~ /^[0-9]+$/ && length(c) <= 4) return 0
      if (c ~ /^checked [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) return 0
      nw = split(c, w, " "); hit = 0
      for (k = 1; k <= nw; k++) if (length(digits(w[k])) >= 3) hit = 1
      return hit
    }
    function cal_month(x) { return (x + 0 >= 1 && x + 0 <= 12) }
    function cal_day(x) { return (x + 0 >= 1 && x + 0 <= 31) }
    function datelike(r,   g, ng, k, y, yi) {
      ng = split(r, g, /[^0-9]+/); y = 0; yi = 0
      if (ng < 2 || ng > 3) return 0
      for (k = 1; k <= ng; k++) {
        if (length(g[k]) == 4 && g[k] ~ /^(19|20)/) { y++; yi = k }
        else if (length(g[k]) < 1 || length(g[k]) > 2) return 0
      }
      if (y != 1 || (yi != 1 && yi != ng)) return 0
      if (ng == 2) return (yi == 1) ? cal_month(g[2]) : cal_month(g[1])
      if (yi == 1) return (cal_month(g[2]) && cal_day(g[3]))
      return ((cal_day(g[1]) && cal_month(g[2])) || (cal_month(g[1]) && cal_day(g[2])))
    }
    function add(kind, needle, sel) { NN++; NK[NN] = kind; NV[NN] = needle; NS[NN] = sel }
    function wcore(v, sel,   t, nt, k, x, s, r, d, a) {
      nt = split(v, t, /[ ,;()<>"\047]+/)
      for (k = 1; k <= nt; k++) {
        x = t[k]; sub(/[.:]+$/, "", x)
        if (x ~ /^[^@]+@[^@]+\.[^@]+$/) add("E", x, sel)
      }
      s = v
      while (match(s, /[0-9]+([ .\/()+-][ .\/()+-]?[0-9]+)*/)) {
        r = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
        d = digits(r)
        if (length(d) >= 5 && !datelike(r)) add("D", d, sel)
      }
      nt = split(v, a, /[^a-z0-9]+/)
      for (k = 1; k <= nt; k++) {
        x = a[k]; d = digits(x)
        if (length(x) >= 6 && length(d) >= 3 && x ~ /[a-z]/) add("M", x, sel)
      }
      return 0
    }
    BEGIN {
      ns = split(ENVIRON["BS_SELS"], S, " ")
      nv = split(ENVIRON["BS_VALS"], VL, "\n")
      for (i = 1; i <= nv; i++) {
        p = index(VL[i], "\t"); if (p == 0) continue
        sel = substr(VL[i], 1, p - 1); val = norm(substr(VL[i], p + 1))
        v = val
        gsub(/\302\267/, ",", v); gsub(/\342\200\224/, ",", v)
        nc = split(v, C, /[,;():]/)
        for (j = 1; j <= nc; j++) { c = C[j]; sub(/^ /, "", c); sub(/ $/, "", c); if (c != "" && distinctive(c)) add("C", c, sel) }
        wcore(val, sel)
      }
    }
    {
      lab = label_of($0)
      for (i = 1; i <= ns; i++) {
        if (label_hit(lab, S[i])) { printf "%d\t%s\tlabel\n", FNR, S[i]; exit }
      }
      if (NN == 0) next
      nl = norm($0)
      ld = " "; s = nl
      while (match(s, /[0-9]+([ .\/()+-][ .\/()+-]?[0-9]+)*/)) { ld = ld digits(substr(s, RSTART, RLENGTH)) " "; s = substr(s, RSTART + RLENGTH) }
      lt = " "; nt = split(nl, a, /[^a-z0-9]+/); for (k = 1; k <= nt; k++) if (a[k] != "") lt = lt a[k] " "
      for (i = 1; i <= NN; i++) {
        if (exact_hit(i, nl, ld, lt)) { printf "%d\t%s\texact\n", FNR, NS[i]; exit }
      }
    }
    function label_hit(lab, sel,   val) {
      if (!field_hit(lab, sel)) return 0
      val = lab; sub(/^[^:]*:[ \t]*/, "", val)
      return stated(clean(val))
    }
    function exact_hit(i, nl, ld, lt) {
      if (NK[i] == "C" || NK[i] == "E") return (index(nl, NV[i]) > 0)
      if (NK[i] == "D") return (index(ld, NV[i]) > 0)
      return (index(lt, " " NV[i] " ") > 0)
    }' "$1"
}

# require_clean_build_sources <trip_dir> — returns 0 on a clean read, printing one pass line; dies otherwise.
require_clean_build_sources() { # <trip_dir>
  local trip_dir="$1" bs_rows bs_n bs_cand bs_wf bs_vals bs_vrc bs_unread bs_at bs_steps bs_sels bs_v bs_p bs_g bs_f bs_rel bs_any
  local bs_hit bs_hrc bs_read=0 bs_absent="" bs_notes bs_line bs_sel bs_kind
  bs_rows="$(_build_source_rows)"
  bs_n="$(printf '%s' "$bs_rows" | awk 'NF { c++ } END { print c + 0 }')"
  if [ "$bs_n" -eq 0 ]; then
    die "SOURCE CHECK STOPPED — the files the site build reads could not be listed: reference/site-layout-spec.md § 9.1's $_BUILD_SOURCES_FENCE fence was unreadable or named no bound artifact. An empty read is not an empty set. Nothing was published."
  fi
  bs_cand="$(_build_source_candidates)"; bs_wf="$(_build_source_wellformed)"
  if [ "${bs_cand:-0}" -ne "${bs_wf:-0}" ]; then
    die "SOURCE CHECK STOPPED — the files the site build reads could not be listed: reference/site-layout-spec.md § 9.1's $_BUILD_SOURCES_FENCE fence offers ${bs_cand:-0} rows but only ${bs_wf:-0} parse as an artifact and a class — a partial read is not a smaller set. Nothing was published."
  fi
  bs_vals="$(_field_class_values "$trip_dir")" && bs_vrc=0 || bs_vrc=$?
  if [ "$bs_vrc" -ne 0 ]; then
    die "SOURCE CHECK STOPPED — the field class could not be read: reference/data-architecture.md § 5.6's declaration yielded no field row, or reads in part. An empty read is not an empty class. Nothing was published."
  fi
  bs_unread="$(awk -F'\t' '$1 == "UNREAD" && !seen[$2]++ { printf "%s%s", (n++ ? ", " : ""), $2 }' <<<"$bs_vals")"
  if [ -n "$bs_unread" ]; then
    bs_at="$(awk -F'\t' '$1 == "UNREAD" && $3 != "" && !seen[$3]++ { printf "%s%s", (n++ ? "; " : ""), $3 }' <<<"$bs_vals")"
    bs_steps=""
    [ -z "$bs_at" ] || bs_steps=" A line named here may stand below the second --- line of its file, the one that ends its front matter, and that --- may have a space or a tab after it. If both are so, $(_guard_closer_steps)"
    die "SOURCE CHECK STOPPED — the value source $bs_unread is present but cannot be read as UTF-8 text, or carries a reference the check cannot read: it is not a readable regular file; it opens with a UTF-16 or UTF-32 byte-order mark, or holds a NUL byte or a carriage return not followed by a line feed; or, as named beside it, its front matter opens on its first line but holds a line other than a blank line, a comment or a plain key: value line, or it has no front matter on its first line, or has a space or a tab after the --- that closes its front matter, and from there on holds a person id, or a line opening with the key it is read for, indented or quoted, that carries a value on it or on the next line that is neither blank nor a comment, indented or as a sequence entry, so a person reference or a merge key in it might not be read. So the values to check for are not known. Nothing was published.${bs_at:+ The first line the check could not read: $bs_at.} Save it as readable UTF-8 text with LF or CRLF line endings, with any person reference, merge key or person id in front matter that opens on its first line and is written as plain key: value lines, with the id alone after the colon, without quotes, brackets or a comment; or remove it, and re-run.$bs_steps"
  fi
  bs_sels="$(_guard_declared_rows | awk '$1 == "field" && !seen[$2]++ { printf "%s%s", (n++ ? " " : ""), $2 }')"
  bs_v="$(awk -F'\t' '$1 == "V" { print $2 "\t" $3 }' <<<"$bs_vals")"
  while IFS= read -r bs_p; do
    [ -n "$bs_p" ] || continue
    bs_g="$(printf '%s' "$bs_p" | sed 's/<[^>]*>/*/g')"
    bs_any=0
    # shellcheck disable=SC2086  # a row's `<token>` is a glob by the fence's own grammar
    for bs_f in "$trip_dir"/$bs_g; do
      if [ ! -e "$bs_f" ] && [ ! -L "$bs_f" ]; then continue; fi
      bs_any=1; bs_rel="${bs_f#"$trip_dir"/}"
      if [ ! -f "$bs_f" ] || [ ! -r "$bs_f" ]; then
        die "SOURCE CHECK STOPPED — $bs_rel is present but cannot be read, so whether it carries a value of the non-publishable field class cannot be checked. Nothing was published. Make it readable, or remove it, and re-run."
      fi
      # Read as UTF-8 or not at all (S7P2-06): a UTF-16 or UTF-32 byte-order mark, or a NUL byte or a carriage
      # return not followed by a line feed anywhere.
      if ! _guard_source_bytes "$bs_f"; then
        die "SOURCE CHECK STOPPED — $bs_rel is present but cannot be read as UTF-8 text: it opens with a UTF-16 or UTF-32 byte-order mark, or holds a NUL byte or a carriage return not followed by a line feed, so whether it carries a value of the non-publishable field class cannot be checked. Nothing was published. Save it as UTF-8 text with LF or CRLF line endings, or remove it, and re-run."
      fi
      bs_hit="$(BS_SELS="$bs_sels" BS_VALS="$bs_v" _build_source_hits "$bs_f")" && bs_hrc=0 || bs_hrc=$?
      if [ "$bs_hrc" -ne 0 ]; then
        die "SOURCE CHECK STOPPED — $bs_rel could not be scanned (status $bs_hrc), so whether it carries a value of the non-publishable field class cannot be checked. Nothing was published."
      fi
      if [ -n "$bs_hit" ]; then
        IFS="$(printf '\t')" read -r bs_line bs_sel bs_kind <<<"$bs_hit"
        if [ "$bs_kind" = "label" ]; then
          die "SOURCE CHECK STOPPED — $bs_rel line $bs_line carries the $bs_sel label with a value. The site build reads that file, and a value of the non-publishable field class (reference/data-architecture.md § 5.6) must not reach any page, private or public. Nothing was published. Take it out of that file, rebuild the site, and re-run."
        fi
        die "SOURCE CHECK STOPPED — $bs_rel line $bs_line carries a $bs_sel value, matched exactly. The site build reads that file, and a value of the non-publishable field class (reference/data-architecture.md § 5.6) must not reach any page, private or public. Nothing was published. Take it out of that file, rebuild the site, and re-run."
      fi
      bs_read=$((bs_read + 1))
    done
    [ "$bs_any" -eq 1 ] || bs_absent="$bs_absent${bs_absent:+, }$bs_p"
  done <<<"$bs_rows"
  bs_notes="$(awk -F'\t' '$1 == "NOTE" && !seen[$2]++ { printf "%s%s", (n++ ? ", " : ""), $2 }' <<<"$bs_vals")"
  info "Source check: no value of the non-publishable field class in the files the site build reads (${bs_read} read${bs_absent:+; not in this trip: ${bs_absent}}${bs_notes:+; values not on file: ${bs_notes}})."
  return 0
}

# THE REPUBLISH PATH'S GUARDS, AS ONE CALL LINE (#2156). update and rotate call this after the gate (_gate_run and
# the page choice below) and before the clone: the source check. The approval decision is publish.check's alone, and
# the published record is written by the push itself (_push_stage, _push_record), so neither lives here.
require_publish_guards() { # <trip_dir> <site_html>
  require_clean_build_sources "$1"
  return 0
}

# ─────────────────────────────────────────────────────────────────────────────
# THE GATE ON EVERY PUSH (design § 2.9 and § 2.10). publish, update, rotate and preview run it under their own per-trip
# lock, in this order: a staged publish record holds (confirm alone resolves it, at a terminal, because which plan the
# live site carries is the organizer's to say), save one in this version's shape, which publish, update and rotate take
# on through the gate and finish where it records this run's plan and page (_push_staged_check); then migration from the released scheme, once per trip; then the
# decision function. Each primitive runs in this process with its answer through a private file: the lock is this
# process's own, and a $(…) subshell would meet it held. confirm runs the same sequence after its staged-record question.
#   _GATE_TMP    that private directory, made under ${TMPDIR:-/tmp} and removed on every exit
#   _GATE_TWIN   the publish record this run staged and has not pushed; withdrawn on every exit before the push, so a run
#                that stops early leaves no staged record. Each push clears it first: once a push is attempted it may have
#                landed, and the staged record is then what says so (the next push finishes it, or row 12 holds).
#   _GATE_STAGED_OWN  the staged record _gate_run admitted, as _published_record_parse reads it; empty where none was
#   _GATE_LINE   publish.check's line, `<token> <row> <reason>`
# Every hold names the act that clears it, and a hand step carries its own safety instruction in the message.
# ─────────────────────────────────────────────────────────────────────────────
_GATE_TMP=""
_GATE_TWIN=""
_GATE_OWNER=""
_GATE_LINE=""
_gate_cleanup() { # only in the process that made them: a subshell inherits the names, never the files
  [ -n "$_GATE_TWIN$_GATE_TMP" ] || return 0
  [ "$(exec sh -c 'printf "%s" "$PPID"')" = "$_GATE_OWNER" ] || return 0
  if [ -n "$_GATE_TWIN" ]; then rm -f "$_GATE_TWIN"; _GATE_TWIN=""; fi
  if [ -n "$_GATE_TMP" ]; then rm -rf "$_GATE_TMP"; _GATE_TMP=""; fi
  return 0
}
_gate_tmp() { # <verb> -> _GATE_TMP made; dies with nothing changed where it cannot be
  [ -z "$_GATE_TMP" ] || return 0
  _GATE_OWNER="$(exec sh -c 'printf "%s" "$PPID"')"
  _GATE_TMP="$(mktemp -d "${TMPDIR:-/tmp}/tp-gate.XXXXXX")" \
    || { _GATE_TMP=""; die "$1: could not make a private temporary directory. Nothing was written or pushed."; }
  [ -n "$_TRIP_LOCK" ] || trap '_release_trip_lock' EXIT
  return 0
}
_gate_migration_hold() { # <verb> <trip_dir> <migration's line> -> never returns
  local v="$1" t="$2" c="${3#held }" pd kr how
  case "$c" in
    staged-record)
      die "$v held — a staged publish record stands beside the published one at $(staged_record_path "$t"), so which plan the live site carries is not recorded. Run  $(basename "$0") confirm $t  at a terminal: it asks you to look at the live site and answer PUBLISHED or STAGED, and it keeps both records. Nothing was written or pushed." ;;
    released-undetermined)
      die "$v held — the approval state recorded for this trip before this version cannot be read, so it cannot be carried over. Rebuild the page with /trip site, or repair the file it is built from, then run $v again. Nothing was written." ;;
    approvers)
      die "$v held — the approval state of this trip cannot be read: its approver declaration (.approvers) or its approval ledger (.approvals) is unreadable or not in the form this version reads, or the ledger stands with no declaration beside it, so it cannot be carried over. Repair the approver declaration with /trip-record if that is the file; otherwise rename the unreadable ledger aside, keeping it. Then run $v again. Nothing was written." ;;
    published-record)
      die "$v held — the publish record $(published_itinerary_path "$t") cannot be read. If a file named .published-itinerary.replaced-… is in the trip folder, rename it back to .published-itinerary; otherwise rename .published-itinerary aside (do not delete it), and the trip then reads as never published. Then run $v again. Nothing was written." ;;
    register)
      die "$v held — the proposal register $(proposal_register_path "$t") does not read as this version expects. Rename it aside, keeping it (approvals already recorded stay in .approvals), and run $v again. Nothing was written." ;;
    register-after-write)
      die "$v held — the proposal register $(proposal_register_path "$t") does not read as this version expects. This run wrote trip-context.md's ### Effective Planning Days [DERIVED] block before it read the register, and wrote nothing else. Rename the register aside, keeping it (approvals already recorded stay in .approvals), and run $v again. Nothing was pushed." ;;
    released-date)
      die "$v held — the publish record's published= line is not in the form this version needs (published=YYYY-MM-DDTHH:MM:SSZ). Restore a kept copy, or correct that one line by hand to the time the site was published and change nothing else, then run $v again. Nothing was written." ;;
    planning-days)
      pd="$(planning_days_state "$t")"
      case "$pd" in
        "underivable trip-context.md")
          die "$v held — this trip declares approvers, and its trip-context.md is absent or cannot be read, so whether it carries the ### Effective Planning Days [DERIVED] block, and the inputs that block is derived from, cannot be read. Restore the file, or make it readable, then run $v again. Nothing was written." ;;
        "underivable Lifecycle:")
          die "$v held — this trip declares approvers and its trip-context.md has no ### Effective Planning Days [DERIVED] block, and the file's **Lifecycle:** line reads a value other than ACTIVE or ARCHIVED, so whether the block is derived for this trip cannot be read. Restore that one line to **Lifecycle:** ACTIVE or **Lifecycle:** ARCHIVED, whichever the trip is, and change nothing else, then run $v again. Nothing was written." ;;
        "underivable "*)
          how="Record that with /trip-record"
          case "$pd" in
            "underivable ## Logistics")
              how="Type that heading again exactly as the template has it, with no space after it. Where the whole section is gone, put it back from the template and fill it in with /trip-record" ;;
            "underivable Departs:")
              how="$how. Where the first Departs: under ### Return stands there complete and right, with its day, date, time and time zone as the template has them, look at the last Arrives: under ### Outbound: its date or its day of the week may be wrong" ;;
            *"line "[0-9]*)
              how="Where no line reads exactly ## Accommodation, with no space after it, type that heading again and leave the rest for the next run. Else start with what has a line number. A heading over your first or only hotel, ### Additional stays too: take out the heading alone. Any other heading under ## Accommodation, or a second ## Accommodation: take it out with the lines typed under it. A heading in another section: give it other words, without stay or accommodation."
              case "$pd" in *": on line "*) how="$how A Stay dates: or Who stays here: line about your first hotel, Stay A: move it up, straight under ## Accommodation, or take it off where one stands there already." ;; esac
              how="$how Any other line: where it names the right place and a wrong one stands above it, keep it and take out the wrong one. Else take it out, and where it is another place, the rest of that place too. If a place there is one you will stay at, or something you took out still holds, tell /trip-record fact about it" ;;
            *"Stay dates:"*|*"Check-in time:"*|*"Check-out time:"*)
              how="Tell /trip-record fact the right answer. Where one is answered twice for one stay, anywhere under ## Accommodation, leave one, the right one; if the other is another place's, take out the rest of that place too, and tell /trip-record fact about it if you will stay there. Where no line reads exactly ## Accommodation, with no space after it, type that heading again"
              case "$pd" in *" of Stay "*) how="$how. Where a stay in the file, named there or not, is no stay of this trip, take out its lines. A right date of a stay that is more than 200 days from a right arrival cannot be worked out yet, and no step here clears that. Where Stay dates: is named and stands there once, complete and right, with its days, dates and nights as the template has them, look at Arrives: and Departs:, whose date or day of the week may be wrong" ;; esac ;;
          esac
          case "$pd" in "underivable Arrives:"*|"underivable Departs:"*) how="$how. See too that ### Outbound and ### Return stand there once each, as the template has them: no space after, no other heading before their legs, no blank leg beside a filled one" ;; esac
          die "$v held — trip-context.md has no ### Effective Planning Days [DERIVED] block, and it cannot be derived: ${pd#underivable } cannot be read in the shape the template declares, has no answer yet, or does not work out with the rest of the file. $how, then run $v again: that run writes the block, or names what is left. Nothing was written." ;;
        "n/a archived")
          die "$v held — this trip declares approvers and its trip-context.md has no ### Effective Planning Days [DERIVED] block, and the trip is archived, so the block is not derived for it. Reopen the trip with /trip-decommission reopen, then run $v again: that run writes the block. Nothing was pushed." ;;
        derive|"misspelt "*)
          die "$v held — trip-context.md has no ### Effective Planning Days [DERIVED] block, and it can be derived. Run $v again: that run writes the block, derived by the template's rule. Nothing was pushed." ;;
      esac
      die "$v held — the planning-days state of this trip changed while this run read it (it now reads ${pd:-nothing}). Run $v again. Nothing was pushed." ;;
    keys)
      kr="$(itinerary_version_read "$t")"
      case "$kr" in
        "undetermined no keyed file is present")
          die "$v held — no file the plan is keyed on is present in the trip, so there is no plan to key and nothing to publish under it. Build the plan, rebuild the page with /trip site, and run $v again. Nothing was pushed." ;;
        undetermined*)
          die "$v held — the plan cannot be keyed: ${kr#undetermined }. Repair that, or rebuild the page with /trip site, and run $v again. Nothing was pushed." ;;
      esac
      die "$v held — the itinerary on the site page could not be read, so the plan cannot be keyed. Rebuild the page with /trip site, and run $v again. Nothing was pushed." ;;
    "sources-newer terminal-required")
      die "$v held — files the plan is keyed on changed after the site page was built, and whether the plan is keyed as they now stand is a question for you at a terminal. Run $v there. Nothing was written." ;;
    "sources-newer declined")
      die "$v held — you did not confirm keying the plan as the files now stand. Rebuild the page with /trip site, or run $v again and type CONFIRM. Nothing was written." ;;
    write-failed)
      die "$v held — a file could not be written while carrying this trip over to this version. Make the trip folder writable and run $v again; the steps already written are kept and are not repeated." ;;
  esac
  die "$v held — carrying this trip over to this version gave no answer it could read (${3:-nothing}). Nothing was pushed."
}
_gate_check_hold() { # <verb> <trip_dir> <publish.check line> -> never returns; the undetermined rows (12, 12a, 11)
  local v="$1" t="$2" tok row why
  read -r tok row why <<< "$3"
  case "$row $why" in
    "12 keys") _gate_migration_hold "$v" "$t" "held keys" ;;
    "12 no-page")
      die "$v held — this trip has no site page to publish. Build it with /trip site, then run $v again. Nothing was pushed." ;;
    "12 placeholder")
      die "$v held — the site page was built before this version and has no place for the approval notice. Run /trip site to rebuild it, then confirm the rebuilt page at a terminal ( $(basename "$0") confirm $t ), then run $v again. Nothing was pushed." ;;
    "12 staged-record") _gate_migration_hold "$v" "$t" "held staged-record" ;;
    "12 sidecar")
      die "$v held — an approval or publish record of this trip cannot be read (.approvers, .approvals, .published-itinerary, .change-confirmed or .proposals). Repair the approver declaration with /trip-record if that is the file; otherwise rename the unreadable record aside, keeping it, and run  $(basename "$0") confirm $t  at a terminal. Nothing was pushed." ;;
    "12a planning-days") _gate_migration_hold "$v" "$t" "held planning-days" ;;
    "11 released-record")
      die "$v held — the publish record is still in the released scheme, so it was not carried over to this version. Run $v again: it carries the record over first. Nothing was pushed." ;;
  esac
  die "$v held — the approval state of this trip reads as ${tok:-undetermined} (${row:-} ${why:-no answer}). Nothing was pushed."
}
_gate_wait_hold() { # <verb> <trip_dir> <publish.check line> -> never returns; a decided row whose new page is held
  local v="$1" t="$2" tok row why
  read -r tok row why <<< "$3"
  if [ "$why" = approvals-short ]; then
    die "$v held — this change to the plan has not been approved by enough of the group (publish.check: $tok, row $row). Record their replies with  $(basename "$0") confirm $t  at a terminal. No copy of the published page is kept in this trip to carry with a notice, so nothing was pushed."
  fi
  die "$v held on the organizer's confirmation of the page — the page as built has not been confirmed to render this plan (publish.check: $tok, row $row, $why). Run  $(basename "$0") confirm $t  at a terminal. Nothing was pushed."
}
# A run whose migration wrote the planning-days block on a trip already carried over (_migration_planning_days). The block
# is part of the plan, so this run's plan is not the one the group approved: it pushes nothing, whatever the gate reads.
# The trip is read again after the write, and the hold names the exit that state gives.
_gate_wrote_hold() { # <verb> <trip_dir> <publish.check line, read after the write> -> never returns
  local v="$1" t="$2" tok row why w x
  read -r tok row why <<< "$3"
  w="$v held — this run wrote trip-context.md's ### Effective Planning Days [DERIVED] block, derived by the template's rule, and wrote nothing else. The block is part of the plan, so the plan changed in this run, and a run that changes the plan pushes nothing"
  if [ -z "$tok" ] || [ "$tok" = undetermined ]; then
    die "$w. The approval state of this trip now reads ${tok:-no answer}${row:+ (row $row${why:+, $why})}: run $v again, and it stops on that row and names what clears it. Nothing was pushed."
  fi
  if publish_check_admits_page "$tok" "$why"; then
    x="run $v again: it pushes this plan"
  elif [ "$v" = confirm ]; then
    x="run  $(basename "$0") confirm $t  again at a terminal: it asks about this plan"
  elif [ "$why" = approvals-short ]; then
    x="this plan has not been approved by enough of the group. Record their replies with  $(basename "$0") confirm $t  at a terminal, then run $v again"
  else
    x="the page as built has not been confirmed to render this plan. Run  $(basename "$0") confirm $t  at a terminal, then run $v again"
  fi
  die "$w. Next (publish.check: $tok, row $row, $why): $x. Nothing was pushed."
}
_gate_run() { # <trip_dir> <verb> -> _GATE_LINE set; dies on a staged record it does not admit, on every migration hold, and on a run that wrote the planning-days block
  local t="$1" vb="$2" nx line="" sr=""
  _GATE_LINE=""; _GATE_STAGED_OWN=""
  nx="$(staged_record_path "$t")"
  if [ -e "$nx" ] || [ -L "$nx" ]; then
    # A staged record in this version's shape may be a push of this version's own that failed. publish, update and
    # rotate go on through the gate, judged against the record in place, and _push_staged_check finishes that push or
    # holds once this run's plan and page are known. Every other staged record, and every other verb, holds here.
    case "$vb" in publish|update|rotate) [ -L "$nx" ] || sr="$(_published_record_parse "$nx")" ;; esac
    case "$sr" in
      recorded\ *) _GATE_STAGED_OWN="$sr" ;;
      *) _gate_migration_hold "$vb" "$t" "held staged-record" ;;
    esac
  fi
  _gate_tmp "$vb"
  migration_apply "$t" > "$_GATE_TMP/migration" || die "$vb: carrying this trip over to this version could not run. Nothing was pushed."
  IFS= read -r line < "$_GATE_TMP/migration" || :
  case "$line" in
    "migrated "*) info "carried this trip's records over to this version (${line#migrated })." ;;
    "nothing-to-migrate "*) ;;
    "wrote planning-days") _gate_wrote_hold "$vb" "$t" "$(publish_check "$t" 2>/dev/null)" ;;
    *) _gate_migration_hold "$vb" "$t" "$line" ;;
  esac
  _GATE_LINE="$(publish_check "$t")"
  [ -n "$_GATE_LINE" ] || die "$vb held — the approval state of this trip gave no answer. Nothing was pushed."
  return 0
}

# THE PAGE A PUSH SERVES (design § 2.9). The new page where the decision admits it — a confirmed pair, or a first publish
# that is the organizer's own act; otherwise the published page with a fresh notice: the kept copy whose page key is the
# record's page=, or the working page where its page key is that one; otherwise held, naming the act that clears it.
#   _PUSH_KIND  new | carry          _PUSH_SRC  the page, unstamped        _PUSH_PLAN / _PUSH_PAGE  the record it leaves
#   _PUSH_KEEP  the open proposal's preview path, which a carrying update leaves hosted (design § 2.7 point 4)
#   _PUSH_REUSE set where this push finishes one of this version's own that failed (_push_staged_check)
_PUSH_KIND=""; _PUSH_SRC=""; _PUSH_PLAN=""; _PUSH_PAGE=""; _PUSH_KEEP=""; _PUSH_REUSE=""; _GATE_STAGED_OWN=""
_push_choice() { # <trip_dir> <verb> <publish.check line> <site_html>
  local t="$1" vb="$2" tok row why v i p pr plan page cp e
  read -r tok row why <<< "$3"
  [ "$tok" != undetermined ] || _gate_check_hold "$vb" "$t" "$3"
  _PUSH_KIND=""; _PUSH_SRC=""; _PUSH_PLAN=""; _PUSH_PAGE=""; _PUSH_KEEP=""
  v="$(itinerary_version_read "$t")"
  i="$(_iv_field "$v" itinerary)"; p="$(_iv_field "$v" page)"
  if publish_check_admits_page "$tok" "$why"; then
    _PUSH_KIND=new; _PUSH_SRC="$4"; _PUSH_PLAN="$i"; _PUSH_PAGE="$p"
    return 0
  fi
  pr="$(published_record_read "$t")"
  case "$pr" in
    recorded\ *)
      read -r _ plan page _ <<< "$pr"
      cp="$(published_page_for_key "$t" "$page")" || cp=""
      if [ -z "$cp" ] && [ "$p" = "$page" ]; then cp="$4"; fi
      if [ -n "$cp" ]; then
        _PUSH_KIND=carry; _PUSH_SRC="$cp"; _PUSH_PLAN="$plan"; _PUSH_PAGE="$page"
        if [ "$i" != "$plan" ]; then
          e="$(_proposal_find "$t" key "$i")"
          if [ -n "$e" ]; then _PUSH_KEEP="preview/${e%% *}/index.html"; fi
        fi
        return 0
      fi ;;
  esac
  _gate_wait_hold "$vb" "$t" "$3"
}
# A staged record _gate_run admitted is this push's own only where it records exactly the plan and the page this run
# pushes: this run then finishes that push, reusing the record. Approval is never taken from it — this run's gate passed
# what is pushed. Any other (a kind that stages nothing, or another plan or page) holds on it, row 12, before anything is
# written.
_push_staged_check() { # <trip_dir> <verb>
  local plan page
  _PUSH_REUSE=""
  [ -n "$_GATE_STAGED_OWN" ] || return 0
  read -r _ plan page _ <<< "$_GATE_STAGED_OWN"
  case "$_PUSH_KIND" in
    new|carry)
      if [ "$plan" = "$_PUSH_PLAN" ] && [ "$page" = "$_PUSH_PAGE" ]; then _PUSH_REUSE=1; return 0; fi ;;
  esac
  _gate_migration_hold "$2" "$1" "held staged-record"
}
# The staged record as a push that finishes it leaves it: every line the same, its notice line among them, refreshed=
# now. rc 1 where it no longer reads in this version's shape, or no longer records the plan and the page this run pushes.
_staged_record_refreshed() { # <trip_dir> -> five lines, or six with the notice line, on stdout
  local sr plan page pub rep nt
  sr="$(_published_record_parse "$(staged_record_path "$1")")"
  case "$sr" in recorded\ *) read -r _ plan page pub _ rep <<< "$sr" ;; *) return 1 ;; esac
  [ "$plan" = "$_PUSH_PLAN" ] && [ "$page" = "$_PUSH_PAGE" ] || return 1
  nt="$(published_record_notice "$(staged_record_path "$1")")"
  printf 'plan=%s\npage=%s\npublished=%s\nrefreshed=%s\nreplaces=%s\n' "$plan" "$page" "$pub" "$(_iso_now)" "$rep"
  if [ "$nt" != none ]; then printf 'notice=%s\n' "$nt"; fi
}
# What a failed push says of the record it staged: the run it names finishes the push with it while the plan and the page
# stay as this run pushed them, and anything else holds on it until confirm.
_push_staged_note() { # <trip_dir> <the run that finishes it>
  printf 'The publish record this run staged is left at %s: %s finishes this push with it while the plan and the page stay as this run pushed them. If either changes first, every push holds on that record until you run  %s confirm %s  at a terminal and answer which plan the live site carries.' \
    "$(staged_record_path "$1")" "$2" "$(basename "$0")" "$1"
}
# Where the stager refused, the cause, read again in the stager's own order, and the act that clears it: a plan or a page
# key off its shape; a staged record standing beside the record; the record in place in the released scheme, or in no
# shape this version reads; otherwise a file the stager makes or moves in the trip folder could not be written.
_push_stage_held() { # <trip_dir> <verb> -> never returns
  local t="$1" v="$2" nx h='^[0-9a-f]{64}$' m
  m="$v held — the publish record this push leaves could not be staged beside $(published_itinerary_path "$t")"
  nx="$(staged_record_path "$t")"
  if ! [[ "$_PUSH_PLAN" =~ $h ]] || ! [[ "$_PUSH_PAGE" =~ $h ]]; then
    die "$m: the plan or the page this push leaves is not keyed in the shape this version records. Rebuild the page with /trip site, then run $v again. Nothing was pushed."
  fi
  if [ -e "$nx" ] || [ -L "$nx" ]; then
    die "$m: a staged publish record stands there already, at $nx, so which plan the live site carries is not recorded. Run  $(basename "$0") confirm $t  at a terminal: it asks you to look at the live site and answer PUBLISHED or STAGED, and it keeps both records. Nothing was pushed."
  fi
  case "$(published_record_read "$t")" in
    absent|recorded\ *) ;;
    released)
      die "$m: the record in place is still in the released scheme. Run $v again: it carries the record over first. Nothing was pushed." ;;
    *)
      die "$m: the record in place cannot be read in this version's shape. If a file named .published-itinerary.replaced-… is in the trip folder, rename it back to .published-itinerary; otherwise rename .published-itinerary aside (do not delete it), and the trip then reads as never published. Then run $v again. Nothing was pushed." ;;
  esac
  die "$m: a file could not be made or moved in the trip folder. Make the trip folder writable, and free space on its disk if it is full, then run $v again. Nothing was pushed."
}
# The record this push leaves, staged with the notice line notice_next gives it, and the page it serves, stamped into
# $_GATE_TMP/page.html. A new plan is opened in the proposal register first (proposal.open names it where it is there
# already), because the stamp names its entry.
_push_stage() { # <trip_dir> <verb>
  local t="$1" vb="$2" line="" nx nt sd x st since ch pubd ref cnt src code
  if [ "$_PUSH_KIND" = new ]; then
    proposal_open "$t" > "$_GATE_TMP/proposal" \
      || die "$vb held — the proposal register could not be opened for this plan. Nothing was pushed."
    IFS= read -r line < "$_GATE_TMP/proposal" || :
    case "$line" in
      "proposal "*|nothing-proposed) ;;
      *) die "$vb held — the proposal register could not record this plan (${line:-no answer}). Nothing was pushed." ;;
    esac
  fi
  if [ -n "$_PUSH_REUSE" ]; then
    # This push finishes one of this version's own that failed, and its record stands staged already. It stays exactly
    # as it is until this push lands (_push_record), so a push that fails again leaves it byte for byte, and no exit
    # before the push takes it away: _GATE_TWIN is never set to it. The stamp reads a copy refreshed now, kept private.
    _staged_record_refreshed "$t" > "$_GATE_TMP/staged" \
      || die "$vb held — the publish record staged at $(staged_record_path "$t") could not be read again to finish its push. Nothing was pushed."
    sd="$(stamp_data "$t" site "$_GATE_TMP/staged")"
  else
    nt="$(notice_next "$t" "$_PUSH_PLAN")"
    nx="$(published_record_stage "$t" "$_PUSH_PLAN" "$_PUSH_PAGE" "$nt")" \
      || _push_stage_held "$t" "$vb"
    _GATE_TWIN="$nx"
    sd="$(stamp_data "$t" site)"
  fi
  read -r x st since ch pubd ref cnt src code <<< "$sd"
  [ "$x" = stamp ] || die "$vb held — the engine stamp for this page could not be read (${sd:-no answer}). Nothing was pushed."
  stamp_page "$_PUSH_SRC" "$_GATE_TMP/page.html" "$st" "$since" "$ch" "$pubd" "$ref" "$cnt" "$src" "$code" \
    || die "$vb held — the page could not be stamped: its placeholders could not be filled. Nothing was pushed."
  return 0
}
# After a push that landed: the staged record put in place, and the page it served (unstamped) kept as the published
# page's copy. Neither failure dies — the site already carries the page — and each says what the next run meets.
_push_record() { # <trip_dir> <verb>
  local t="$1" nx tmp=""
  _GATE_TWIN=""
  if [ -n "$_PUSH_REUSE" ]; then
    # A finished push is recorded with the refresh it was stamped with. Where that copy cannot be put in place, the
    # record staged before is committed: the same plan and page, an earlier refresh.
    nx="$(staged_record_path "$t")"
    if ! { tmp="$(mktemp "$nx.XXXXXX")" && cat "$_GATE_TMP/staged" > "$tmp" && mv -f "$tmp" "$nx"; }; then
      [ -z "$tmp" ] || rm -f "$tmp"
      warn "$2: the push landed, but the refresh time it was stamped with could not be written to its publish record, which keeps the earlier one."
    fi
  fi
  if ! published_record_commit "$t"; then
    warn "$2: the push landed, but the publish record staged at $(staged_record_path "$t") could not be put in place. The next push holds until  $(basename "$0") confirm $t , at a terminal, asks which plan the live site carries."
    return 0
  fi
  keep_published_page "$t" "$_PUSH_SRC" \
    || warn "$2: the push landed and is recorded, but a copy of the page it published could not be kept at $(published_page_copy_path "$t"). Until one is, a push that would carry the published page with a notice holds instead."
  return 0
}

# R-c's page: the page the site serves, as its viewers read it — decrypted under <passphrase> into <out>, or copied as it
# is where it is not encrypted. rc 0 with <out> written; non-zero, with nothing at <out>, where the key does not open it
# or StatiCrypt could not run. The key reaches StatiCrypt only through the prefix assignment, never argv, and the
# decrypted page is plaintext: <out> lies in the caller's private directory.
_live_page_plaintext() { # <page_file> <passphrase> <out>
  local lp_salt lp_dir lp_rc=0
  [ -f "$1" ] && [ -r "$1" ] || return 1
  if ! grep -q '"staticryptEncryptedMsgUniqueVariableName"' "$1"; then cp "$1" "$3"; return $?; fi
  [ -n "$2" ] || return 1
  lp_salt="$(sed -n 's/.*"staticryptSaltUniqueVariableName":[[:space:]]*"\([0-9a-f]\{32\}\)".*/\1/p' "$1")"
  IFS= read -r lp_salt <<<"$lp_salt" || :
  [ "${#lp_salt}" -eq 32 ] || return 1
  lp_dir="$(mktemp -d "$(dirname "$3")/dec.XXXXXX")" || return 1
  cp "$1" "$lp_dir/live.html" || { rm -rf "$lp_dir"; return 1; }
  ( cd "$lp_dir" && STATICRYPT_PASSWORD="$2" \
      npx --yes staticrypt@3.5.4 live.html --decrypt --config false --salt "$lp_salt" -d out </dev/null >/dev/null 2>&1 ) || lp_rc=$?
  if [ "$lp_rc" -eq 0 ] && [ -s "$lp_dir/out/live.html" ] && mv -f "$lp_dir/out/live.html" "$3"; then rm -rf "$lp_dir"; return 0; fi
  rm -rf "$lp_dir"; rm -f "$3"
  return 1
}

# ─────────────────────────────────────────────────────────────────────────────
# Subcommands
# ─────────────────────────────────────────────────────────────────────────────
cmd_publish() { # <trip_dir> [--plaintext] [--opaque]
  local trip_dir="${1:?usage: publish <trip-dir> [--plaintext] [--opaque]}"; shift || true
  local plaintext=0 opaque=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --plaintext) plaintext=1 ;;
      --opaque)    opaque=1 ;;
      *) die "unknown option for publish (not echoed, in case it holds a passphrase); try --plaintext or --opaque" ;;
    esac
    shift
  done
  trip_dir="$(resolve_trip_dir "$trip_dir")"
  [ -d "$trip_dir" ] || die "no such trip dir$(trip_dir_where) — check the first argument after the command, which names the trip; it is not repeated here, in case a passphrase was typed in its place."
  _take_trip_lock "$trip_dir" publish
  # Before anything else, and with no network call: two keys may not both speak. A --plaintext
  # publish uses no key, so it is not asked.
  [ "$plaintext" = "1" ] || require_passphrase_sources_agree "$trip_dir"
  preflight; resolve_noreply_identity

  # --opaque must run BEFORE slug resolution: it writes .publish-slug, which slug_for reads.
  [ "$opaque" = "1" ] && ensure_opaque_slug "$trip_dir"

  local site_html slug pub_dir owner ans
  # Every step below stops on its own failure, whatever errexit is (#1822): a caller reached through `if` or `||`
  # runs this body with -e off, and each step that used to lean on it ran on to "Published". Where a callee has
  # printed its own refusal the step exits; otherwise its message opens publish: and names the step.
  site_html="$(resolve_site_html "$trip_dir")" || exit 1   # the resolver has printed its refusal
  # THE GATE (design § 2.9), before the per-trip repository is probed, a key is made or anything is created: a first
  # publish goes out on a trip with no approvers as the organizer's own act, and on one that declares them only once the
  # declared number have approved this exact plan and the organizer has confirmed the page (row 16).
  _gate_run "$trip_dir" publish
  _push_choice "$trip_dir" publish "$_GATE_LINE" "$site_html"
  _push_staged_check "$trip_dir" publish
  # The group-only refusal (#2155; ADR-030 § 6 safeguard 2), first of the plaintext limb's content controls
  # and before the per-trip repository is probed, created or pushed, so ALLOW_PLAINTEXT, read only at the
  # confirmation below, reaches none of
  # them. On --plaintext the order is this refusal, the source check, the content guard, the typed
  # confirmation, and this refusal again on the staged copy. The encrypted limb never runs it (ADR-031 S4): the same page ships there.
  [ "$plaintext" != "1" ] || refuse_group_only_render "$site_html"
  # The source check (#2156; ADR-030 § 6 safeguard 6), on both limbs and before the per-trip repository is
  # probed, created or pushed — the same
  # check update and rotate run inside require_publish_guards.
  require_clean_build_sources "$trip_dir"
  slug="$(slug_for "$trip_dir")" || exit 1   # slug_for has printed its refusal
  pub_dir="$trip_dir/.publish"
  { owner="$(gh api user --jq '.login')" && [ -n "$owner" ]; } \
    || die "publish: could not read your GitHub user name, which names the per-trip repository and its site. Nothing was created or pushed. Check  gh auth status  and re-run publish."
  # Whether the per-trip repository exists is read from the HTTP status line the host answers, as unpublish reads it
  # (#2212): gh exits 1 for a 404 and a dropped connection alike, and reading every failure as "no repository" sent a
  # run the host could not answer down the create path, generating a key on the way (#1819 AC-4, Stage 8's QF-02).
  # Only a 404 takes the create path. Any other answer but a 200 stops here, before a passphrase can be generated.
  # A repository that exists takes this push only when the host says it is empty and public. What the host said
  # decides, never what a clone holds; an answer that is not exactly that is the repository holding something, which
  # is the refusal it always was, and a read that gets no answer at all stops the run rather than guessing.
  local into_empty=0 host="" seen
  seen="$(_host_answer "repos/${owner}/${slug}")"
  case "$seen" in
    absent)  ;;
    present)
      host="$(gh repo view "${owner}/${slug}" --json isEmpty,visibility --jq '"\(.isEmpty) \(.visibility)"' 2>/dev/null)" \
        || die "publish: GitHub reports that the per-trip repository ${owner}/${slug} exists, but could not say whether it is empty and public, the one kind of existing repository publish takes. Nothing was created or pushed, and no passphrase was generated. Check  gh auth status  and re-run publish when GitHub can be reached."
      case "$host" in
        "true PUBLIC") into_empty=1 ;;
        "true "*) die "per-trip repo ${owner}/${slug} is empty, but it is not public (${host#true }). This engine publishes to a public repository served by GitHub Pages, and only ever pushes ciphertext to it. Nothing was pushed, and no passphrase was generated. Make it public in its settings, or name another repository in ${trip_dir}/.publish-slug, and re-run publish." ;;
        *) die "per-trip repo ${owner}/${slug} already exists — use:  $(basename "$0") update ${trip_dir}  (or rotate)" ;;
      esac ;;
    *)       die "publish: could not ask GitHub whether the per-trip repository ${owner}/${slug} exists — the lookup got no answer it could read (a dropped connection, an outage, a rate limit, or a token that may not read the repository). Nothing was created or pushed, and no passphrase was generated. Check  gh auth status  and re-run publish when GitHub can be reached." ;;
  esac
  rm -rf "$pub_dir" || die "publish: could not clear $pub_dir before cloning into it. Nothing was created or pushed."
  if [ "$into_empty" = 1 ]; then
    gh repo clone "${owner}/${slug}" "$pub_dir" >/dev/null 2>&1 \
      || die "publish: could not clone the empty per-trip repository ${owner}/${slug}. Nothing was pushed, and no passphrase was generated. Re-run publish when it can be reached."
  else
    mkdir -p "$pub_dir" || die "publish: could not create $pub_dir. Nothing was created or pushed."
  fi

  # The record this push leaves is staged and the page stamped; a stop before the push withdraws the record. The
  # stamped page is the page both limbs check and carry.
  _push_stage "$trip_dir" publish
  if [ "$plaintext" = "1" ]; then
    warn "PLAINTEXT publish requested — the itinerary will be WORLD-READABLE, no passphrase."
    # The content guard is the third content control on this limb — the group-only refusal and the source
    # check ran above, before the repository was probed — and it runs BEFORE the human gate, not after: one insertion covers both
    # the interactive typed-PUBLISH limb and the ALLOW_PLAINTEXT non-interactive limb,
    # and asking someone to type PUBLISH and THEN refusing trains them to read the prompt
    # as noise. Nothing has been copied to the publish dir at this point.
    verify_publishable_content "$_GATE_TMP/page.html" "$trip_dir" \
      || die "GUARD ABORTED publish — the rendered site carries content that must not be published, or the render or its non-publishable class could not be determined. Nothing was pushed. Publish encrypted (drop --plaintext) or resolve the finding above."
    if [ -t 0 ]; then
      printf '  Type PUBLISH to confirm public, unencrypted publishing: '; read -r ans
      [ "${ans:-}" = "PUBLISH" ] || die "aborted — plaintext not confirmed."
    elif [ "${ALLOW_PLAINTEXT:-}" != "1" ]; then
      die "refusing non-interactive plaintext publish; re-run with ALLOW_PLAINTEXT=1 to override."
    fi
    cp "$_GATE_TMP/page.html" "$pub_dir/index.html" || die "publish: could not place the page in $pub_dir. Nothing was pushed."
    # The bytes this push carries are the bytes checked (#2155's review, F18): the refusal reads the staged
    # copy, so a render rebuilt since it first ran is refused rather than pushed, and the copy goes with it.
    refuse_group_only_render "$pub_dir/index.html" "$site_html" "$pub_dir/index.html"
  else
    local passphrase enc boiler
    # A trip's first key, made here and nowhere else outside rotate, on both of publish's arms: the
    # repository this run creates, and the empty one it was given (see the function).
    ensure_first_key "$trip_dir"
    passphrase="$(get_passphrase "$trip_dir")" || exit 1   # the resolver has printed its refusal
    info "Encrypting site (StatiCrypt — AES-256-CBC + HMAC, 600k PBKDF2)…"
    enc="$(encrypt_to_tmp "$_GATE_TMP/page.html" "$passphrase")" || die "publish: the encryption step failed. Nothing was pushed."
    info "Running pre-push verify guard…"
    boiler="$(make_boilerplate || true)"
    verify_ciphertext "$enc/index.html" "$_GATE_TMP/page.html" "${boiler:+$boiler/index.html}" \
      || { rm -rf "$enc" "$boiler"; die "GUARD ABORTED publish — output is not verified ciphertext. Nothing was pushed."; }
    rm -rf "$boiler"
    cp "$enc/index.html" "$pub_dir/index.html" \
      || { rm -rf "$enc"; die "publish: could not place the ciphertext in $pub_dir. Nothing was pushed."; }
    rm -rf "$enc"
    ok "Guard passed — only ciphertext will be pushed."
  fi

  if [ "$into_empty" = 1 ]; then info "Pushing to the empty per-trip repo…"; else info "Creating per-trip repo and pushing…"; fi
  # The commit first (#1468 D-6, CD-3 of the amendment-1 review), each of its steps a git -C call that
  # stops the command on its own failure (#1822): the record is then staged after the command's own
  # writes, as in update and rotate, and a commit that fails stops the command with nothing staged.
  # The push follows the stager.
  git -C "$pub_dir" init -q || die "publish: could not initialise $pub_dir. Nothing was pushed."
  git -C "$pub_dir" add index.html || die "publish: could not stage the page in $pub_dir. Nothing was pushed."
  commit_noreply "$pub_dir" "Publish trip site" \
    || die "publish: could not commit the page in $pub_dir (the git error above names the cause). Nothing was pushed."
  git -C "$pub_dir" branch -M main || die "publish: could not name the branch main in $pub_dir. Nothing was pushed."
  local own
  own="$(git -C "$pub_dir" rev-parse --verify -q HEAD)" \
    || die "publish: could not read back this run's commit in $pub_dir. Nothing was pushed."
  # From here the push may land, so the staged record stays whatever follows: publish run again finishes it, or it holds.
  _GATE_TWIN=""
  if [ "$into_empty" != 1 ]; then
    ( cd "$pub_dir" && gh repo create "$slug" --public --source=. --remote=origin --push >/dev/null ) \
      || die "publish: creating the per-trip repository ${owner}/${slug} and pushing to it failed (gh's message is above). The repository may now exist — empty, or holding this page — or not exist at all; nothing is known to be published. Re-run publish: it creates the repository, or takes it if it is empty. If it answers that the repository already exists, the push reached it: remove $pub_dir and run update. $(_push_staged_note "$trip_dir" 'that publish or update')"
  else
    # The clone's branch was renamed to main above, whatever the host's unborn HEAD gave it. The default
    # branch is set explicitly rather than left to what the host does with a first push, because the next
    # fresh clone checks out whatever it is, and update and rotate refuse anything but main. The push has
    # already happened by then, so this warns and does not refuse.
    push_trip_site "$pub_dir" "$own" publish \
      || read_back_first_push "$pub_dir" "$own" "${owner}/${slug}" "$trip_dir"
    gh api -X PATCH "repos/${owner}/${slug}" -f default_branch=main >/dev/null 2>&1 \
      || warn "could not set main as the default branch of ${owner}/${slug}. The push itself succeeded. If a later clone reports another branch, make main the default in the repository's settings."
  fi
  info "Enabling GitHub Pages…"
  # The push has landed, so what follows is recorded whatever the host says about Pages, and what is
  # printed says whether the site is served (see the function).
  local served=1 pages_src=""
  enable_pages "${owner}/${slug}" pages_src || served=0

  # The first publish records both keys it published (plan=, page=) and keeps the page's copy: every later push is
  # decided against them.
  _push_record "$trip_dir" publish

  if [ "$served" = 1 ]; then ok "Published: https://${owner}.github.io/${slug}/"; fi
  if [ "$plaintext" != "1" ]; then
    # The announcement carries the passphrase FILE, never the passphrase. The second
    # get_passphrase call this replaces was redundant as well — $passphrase is already
    # resolved above, in this function's own scope.
    announce_passphrase_file "Passphrase" "$trip_dir/.passphrase"
    printf '  To change it later: rotate %s\n\n' "$trip_dir"
  fi
  # Last, so it is the line the operator reads last: the page is pushed and recorded, and nothing is served.
  # Where the read-back found a Pages site built from elsewhere, the call that creates a site is no remedy, so
  # the repository's Pages settings are named, with the source the host reported; where no site could be read
  # back, the create call is named.
  [ "$served" = 1 ] || [ -z "$pages_src" ] \
    || die "publish: the page was pushed to ${owner}/${slug} and recorded, but GitHub Pages is not serving it: the repository already has a Pages site, which the host reports as \"${pages_src}\" (its build type, branch and folder), and this engine serves from the branch main at its root. Everything else is done, and update works as usual. To serve the site, open the repository's settings under Pages and set it to deploy from a branch: the branch main, folder / (root). It is then at https://${owner}.github.io/${slug}/"
  [ "$served" = 1 ] \
    || die "publish: the page was pushed to ${owner}/${slug} and recorded, but GitHub Pages is not serving it: the call that enables Pages failed, and the repository reports no Pages site built from main at its root. Everything else is done, and update works as usual. To serve the site, run  gh api -X POST repos/${owner}/${slug}/pages -f \"source[branch]=main\" -f \"source[path]=/\"  or, in the repository's settings under Pages, deploy from the branch main, folder / (root). It is then at https://${owner}.github.io/${slug}/"
}

ensure_pub_clone() { # <trip_dir> -> ensures <trip_dir>/.publish is the RIGHT per-trip repo
  local trip_dir="$1" pub_dir="$1/.publish" slug owner got
  slug="$(slug_for "$trip_dir")"; owner="$(gh api user --jq '.login')"
  if [ -d "$pub_dir/.git" ]; then
    # Reuse only if origin actually points at this trip's repo — never push to a
    # stale clone left over from a different trip.
    got="$(git -C "$pub_dir" remote get-url origin 2>/dev/null || true)"
    case "$got" in
      *"${owner}/${slug}"|*"${owner}/${slug}.git"|*":${slug}.git"|*"/${slug}.git") : ;;
      *) die "$pub_dir/origin is '$got', not ${owner}/${slug}. Remove $pub_dir and re-run." ;;
    esac
  else
    rm -rf "$pub_dir"
    gh repo clone "${owner}/${slug}" "$pub_dir" >/dev/null 2>&1 \
      || die "per-trip repo ${owner}/${slug} not found — run 'publish' first."
  fi
  printf '%s' "$pub_dir"
}

# THE SHARED LOWER HALF of update and rotate: encrypt, run the ciphertext guard, copy into the
# clone, add, commit — and stop there, so each caller decides what happens between the commit and
# the push. The key is a MANDATORY argument: it never falls back to the resolver, so no caller can
# reach the environment through an empty key. Every step fails closed ON ITS OWN. errexit is a
# property of the CALL SITE, not of this file: a caller spelled `… || die`, or any other condition
# context, switches -e off for this whole body — and with the commit left to errexit, a failed
# signed commit made the push a no-op that reported success, so a rotation read as done with the
# site still under the old key (GHSA-gmm2-v7rr-jq7r). git -C rather than cd, so a trip path the
# caller passes — relative, as operators type it — stays valid throughout.
#
# THE PATH INSIDE THE CLONE, and the commit message, come from one list keyed on the verb, and from nothing else:
# update and rotate write the root page, index.html, as "Update trip site"; preview writes
# preview/<N>/index.html, N a positive integer with no leading zero, as "Add preview". Any other
# verb or path stops the run before anything is encrypted, so no caller can place a page anywhere
# else in the per-trip repository. The path is the optional sixth argument and defaults to
# index.html, so update and rotate call this exactly as before; cmd_preview calls it with preview.
# After staging its own path it applies the preview rule (_preview_rule_stage, below): a preview commit
# keeps its own path and removes every other one under preview/; update removes them all save the one the optional
# seventh argument names, the open proposal's, which an update carrying the published page keeps; rotate removes them all.
encrypt_verify_commit() { # <pub_dir> <site_html> <passphrase> <verb> [<var-to-receive-this-run's-commit>] [<path in the clone>] [<preview path to keep>]
  local pub_dir="$1" site_html="$2" passphrase="$3" verb="$4" evc_path="${6:-index.html}" evc_msg evc_n enc boiler evc_blob evc_own
  [ "${#passphrase}" -ge 12 ] || die "$verb: no usable passphrase (need ≥12 characters). Nothing was pushed."
  case "$verb:$evc_path" in
    update:index.html|rotate:index.html) evc_msg='Update trip site' ;;
    preview:preview/*/index.html)
      evc_n="${evc_path#preview/}"; evc_n="${evc_n%/index.html}"
      case "$evc_n" in
        ''|0*|*[!0-9]*) die "$verb: refused to write '$evc_path' — a preview's path is preview/<N>/index.html, N a positive whole number. Nothing was encrypted or pushed." ;;
      esac
      evc_msg='Add preview' ;;
    *) die "$verb: refused to write '$evc_path' — update and rotate write index.html, and preview writes preview/<N>/index.html. Nothing was encrypted or pushed." ;;
  esac
  if [ "$verb" = rotate ]; then info "Re-encrypting under the new passphrase…"
  elif [ "$verb" = preview ]; then info "Encrypting the preview…"
  else info "Re-encrypting edited site…"; fi
  enc="$(encrypt_to_tmp "$site_html" "$passphrase")" || die "$verb: the encryption step failed. Nothing was pushed."
  info "Running pre-push verify guard…"
  boiler="$(make_boilerplate || true)"
  verify_ciphertext "$enc/index.html" "$site_html" "${boiler:+$boiler/index.html}" \
    || { rm -rf "$enc" "$boiler"; die "GUARD ABORTED $verb — output is not verified ciphertext. Nothing was pushed."; }
  rm -rf "$boiler"
  if [ "$evc_path" != index.html ]; then
    mkdir -p "$pub_dir/${evc_path%/index.html}" || { rm -rf "$enc"; die "$verb: could not make the directory for $evc_path in $pub_dir. Nothing was pushed."; }
  fi
  cp "$enc/index.html" "$pub_dir/$evc_path" || { rm -rf "$enc"; die "$verb: could not place the ciphertext in $pub_dir. Nothing was pushed."; }
  # The page's git blob id, from this run's own private copy — nonced ciphertext, so no other
  # command's commit carries the same page. It is how this run recognises its own commit below.
  evc_blob="$(git -C "$pub_dir" hash-object "$enc/index.html")" \
    || { rm -rf "$enc"; die "$verb: could not fingerprint the ciphertext. Nothing was pushed."; }
  rm -rf "$enc"
  ok "Guard passed."
  git -C "$pub_dir" add -- "$evc_path" || die "$verb: could not stage the ciphertext in $pub_dir. Nothing was pushed."
  # evc_n is set only for a preview path, so update and rotate keep nothing under preview/.
  _preview_rule_stage "$pub_dir" "$verb" "${evc_n:+$evc_path}${7:-}"
  commit_noreply "$pub_dir" "$evc_msg" \
    || die "$verb: could not commit the ciphertext in $pub_dir (the git error above names the cause). Nothing was pushed."
  # This run's own commit, read back at once and proved by its page. If another command moved the
  # clone in between, stop: nothing after this point may push, record or discard a commit that is
  # not this run's own. (The caller's variable must not share a name with a local here.)
  evc_own="$(git -C "$pub_dir" rev-parse --verify -q HEAD)" \
    && [ "$(git -C "$pub_dir" rev-parse --verify -q "${evc_own}:${evc_path}")" = "$evc_blob" ] \
    || die "$verb: another program, or a run from another machine sharing this data root, changed $pub_dir between this run's commit and its read-back. Nothing was pushed by this run; re-run."
  [ -z "${5:-}" ] || printf -v "$5" '%s' "$evc_own"
}

# THE PREVIEW RULE (design § 2.7 point 4), applied by every engine commit to the per-trip repository: the tree
# keeps a preview path only for the open proposal, and only while its record's keys equal the working copy's.
# A preview commit keeps the path it is writing. An update that publishes the working page keeps none: the proposal a
# preview showed is the one being published. An update that carries the published page with a notice keeps the open
# proposal's preview, because that proposal is still open (_push_choice). rotate keeps none: it revokes the key every
# preview at the tip is under. The rule reads the
# clone's own index — the tree the commit will hold — so a preview whose local record was lost is removed all the
# same. On an index with no path under preview/ it runs no command that writes, and the commit is exactly the one
# its caller makes without it.
# Sets _PREVIEW_RULE_REMOVED to the number of paths it removed from the index and the work tree.
_PREVIEW_RULE_REMOVED=0
_preview_rule_stage() { # <pub_dir> <verb> [<path to keep>]
  local pr_list pr_p pr_last="" pr_n=0
  _PREVIEW_RULE_REMOVED=0
  pr_list="$(mktemp)" || die "$2: could not make a temporary file to read the index of $1. Nothing was pushed."
  git -C "$1" ls-files -z --cached > "$pr_list" \
    || { rm -f "$pr_list"; die "$2: could not read the index of $1, so whether it holds a preview is not known. Nothing was pushed."; }
  while IFS= read -r -d '' pr_p; do
    case "$pr_p" in preview/*) ;; *) continue ;; esac
    [ "$pr_p" != "${3:-}" ] && [ "$pr_p" != "$pr_last" ] || continue
    pr_last="$pr_p"
    git -C "$1" --literal-pathspecs rm -q -f -- "$pr_p" >/dev/null \
      || { rm -f "$pr_list"; die "$2: could not remove $pr_p from $1. Nothing was pushed."; }
    pr_n=$((pr_n+1))
  done < "$pr_list"
  rm -f "$pr_list"
  _PREVIEW_RULE_REMOVED="$pr_n"
  return 0
}

# Every path under preview/ in a commit's tree, one per line. rc 1 where the tree cannot be read.
_preview_paths_at() { # <pub_dir> <commit>
  local pa_f pa_p
  pa_f="$(mktemp)" || return 1
  git -C "$1" ls-tree -r -z --name-only "$2" > "$pa_f" 2>/dev/null || { rm -f "$pa_f"; return 1; }
  while IFS= read -r -d '' pa_p; do
    case "$pa_p" in preview/*) printf '%s\n' "$pa_p" ;; esac
  done < "$pa_f"
  rm -f "$pa_f"
  return 0
}

# THE REMOVAL COMMIT, "Remove preview": the rule with nothing kept, committed and read back. It carries no
# ciphertext, so it resolves no key. Returns 1, having committed nothing, where the clone's tip holds no path under
# preview/: a path left only in the index — by a run whose commit was taken back — is unstaged and is not a removal.
preview_remove_commit() { # <pub_dir> <verb> <var-to-receive-this-run's-commit>
  local rc_own rc_left rc_d=0
  _preview_rule_stage "$1" "$2"
  [ "$_PREVIEW_RULE_REMOVED" -gt 0 ] || return 1
  git -C "$1" diff --cached --quiet HEAD -- preview/ || rc_d=$?
  case "$rc_d" in
    0) return 1 ;;
    1) ;;
    *) die "$2: could not compare the index of $1 with its tip, so whether a preview is hosted there is not known. Nothing was pushed." ;;
  esac
  commit_noreply "$1" 'Remove preview' \
    || die "$2: could not commit the removal of the preview in $1 (the git error above names the cause). Nothing was pushed."
  rc_own="$(git -C "$1" rev-parse --verify -q HEAD)" \
    || die "$2: could not read back this run's own commit in $1. Nothing was pushed by this run; re-run."
  rc_left="$(_preview_paths_at "$1" "$rc_own")" \
    || die "$2: could not read back the tree of this run's own commit in $1. Nothing was pushed by this run; re-run."
  [ -z "$rc_left" ] \
    || die "$2: another program, or a run from another machine sharing this data root, changed $1 between this run's commit and its read-back. Nothing was pushed by this run; re-run."
  printf -v "$3" '%s' "$rc_own"
}

# THE TREE ASSERTION, read before a preview push or a removal push from git's own diffs, renames off: this run's
# commit differs from its parent and from the site's fetched tip under preview/ only, and the root page's blob is
# the same in both trees. A host commit holds its own path; a removal commit holds no path under preview/. Prints
# what failed and returns 1; changes nothing.
_preview_tree_holds() { # <pub_dir> <lease> <own> <host | remove> [<this run's preview path>]
  local ta_f ta_p ta_base ta_a ta_b ta_left
  ta_f="$(mktemp)" || { printf 'could not be read: no temporary file could be made'; return 1; }
  for ta_base in "$3^" "$2"; do
    if ! git -C "$1" diff-tree -r -z --no-renames --name-only "$ta_base" "$3" > "$ta_f" 2>/dev/null; then
      rm -f "$ta_f"; printf 'could not be compared with %s' "$ta_base"; return 1
    fi
    while IFS= read -r -d '' ta_p; do
      case "$ta_p" in
        preview/*) ;;
        *) rm -f "$ta_f"; printf 'changes %s, outside preview/, against %s' "$ta_p" "$ta_base"; return 1 ;;
      esac
    done < "$ta_f"
  done
  rm -f "$ta_f"
  ta_a="$(git -C "$1" rev-parse --verify -q "$2:index.html" 2>/dev/null)" || ta_a=""
  ta_b="$(git -C "$1" rev-parse --verify -q "$3:index.html" 2>/dev/null)" || ta_b=""
  if [ -z "$ta_a" ] || [ "$ta_a" != "$ta_b" ]; then printf 'does not carry the root page the site serves now'; return 1; fi
  if [ "$4" = host ]; then
    git -C "$1" cat-file -e "$3:${5:-}" 2>/dev/null || { printf 'does not hold %s' "${5:-its preview}"; return 1; }
    return 0
  fi
  ta_left="$(_preview_paths_at "$1" "$3")" || { printf 'could not be read'; return 1; }
  [ -z "$ta_left" ] || { printf 'still holds a path under preview/'; return 1; }
  return 0
}

# One preview-removed line for each preview/<N>/index.html in <before> and not in <after>, with <after> as the
# removing commit. A path under preview/ of any other shape names no change and gets no line. A line that cannot
# be written is warned about; the push it records has already happened, so this never stops the command.
_preview_record_closed() { # <trip_dir> <pub_dir> <before> <after> <cause>
  local rcl_list rcl_p rcl_n
  rcl_list="$(_preview_paths_at "$2" "$3")" \
    || { warn "the preview record could not be updated: the tree the site served before this push could not be read in $2."; return 0; }
  while IFS= read -r rcl_p; do
    [ -n "$rcl_p" ] || continue
    rcl_n="${rcl_p#preview/}"; rcl_n="${rcl_n%/index.html}"
    [ "preview/$rcl_n/index.html" = "$rcl_p" ] || continue
    case "$rcl_n" in ''|0*|*[!0-9]*) continue ;; esac
    ! git -C "$2" cat-file -e "$4:$rcl_p" 2>/dev/null || continue
    preview_record_removed "$1" "$rcl_n" "$4" "$5" \
      || warn "the preview of proposed change $rcl_n was removed from the site, but the local preview record could not be written, so it still reads that preview as hosted."
  done <<< "$rcl_list"
  return 0
}

# A full unpublish deletes the repository, previews and history included: one preview-removed line, commit `-`,
# for each change the preview record still reads as hosted. An unreadable record is warned about and left as it is.
_preview_record_unpublished() { # <trip_dir>
  local ru_f ru_l ru_a ru_b ru_ns="" ru_n ru_re='^[1-9][0-9]*$'
  ru_f="$(preview_record_path "$1")"
  [ -e "$ru_f" ] || [ -L "$ru_f" ] || return 0
  if ! [ -f "$ru_f" ] || ! [ -r "$ru_f" ]; then
    warn "the preview record $ru_f is not a readable file, so it was not closed; it may still read a preview as hosted."
    return 0
  fi
  while IFS= read -r ru_l || [ -n "$ru_l" ]; do
    read -r ru_a ru_b _ <<< "$ru_l"
    [ "$ru_a" = preview ] || continue
    # Only a whole number joins the list, so the unquoted loop below never meets a glob character.
    if ! [[ "$ru_b" =~ $ru_re ]]; then
      warn "the preview record $ru_f has a line off its shape, so it was not closed; it may still read a preview as hosted."
      return 0
    fi
    case " $ru_ns " in *" $ru_b "*) ;; *) ru_ns="$ru_ns $ru_b" ;; esac
  done < "$ru_f"
  for ru_n in $ru_ns; do
    case "$(preview_record_status "$1" "$ru_n" - -)" in
      hosted|hosted-out-of-date)
        preview_record_removed "$1" "$ru_n" - unpublish \
          || warn "the preview record could not be closed for proposed change $ru_n; it still reads that preview as hosted." ;;
      undetermined*)
        warn "the preview record $ru_f has a line off its shape, so it was not closed; it may still read a preview as hosted."
        return 0 ;;
    esac
  done
  return 0
}

# A rotation publishes everything beneath its own commit. A page an earlier update or rotate
# committed but failed to push — a network failure, a killed run — is still in the reused clone,
# encrypted under the key this rotation is about to revoke: pushed now, it would publish content
# that was never live under that key to exactly the holders the rotation exists to cut off. So
# rotate refuses while the clone holds any commit its remote-tracking ref does not, or when that
# ref cannot be read. It refuses rather than resets: resetting a clone another command may be
# using can turn that command's push into a no-op that reports success. update does NOT come
# through here — carrying a rotation's unpushed page is exactly what the next update is for.
refuse_unpushed_residue() { # <pub_dir>
  local n
  n="$(git -C "$1" rev-list --count refs/remotes/origin/main..HEAD 2>/dev/null)" \
    || die "rotate refused — could not tell whether $1 holds pages the per-trip repository does not have. Remove $1 (it is cloned again from the published site, so nothing is lost) and re-run rotate. Nothing was changed."
  [ "$n" = 0 ] && return 0
  die "rotate refused — $1 holds a page that was committed but not yet pushed — by an earlier update or rotate that stopped at its push, or by one still running. A rotation would publish it too, under the passphrase you are revoking. Remove $1 (it is cloned again from the published site; every page is rebuilt from the trip, so nothing is lost) and re-run rotate — or run update first, if the current passphrase's holders should see that page. Nothing was changed."
}

# ROTATE'S READ OF THE SITE, BEFORE ANYTHING IS WRITTEN (#1613). update makes these reads after its
# commit, because its key check interleaves with them; rotate has no such constraint, so it makes them
# first, and a refusal here leaves .passphrase byte-identical and the clone with no new commit. The
# order is the order of the causes. No record: a rewind could not be detected. The fetch: the site
# could not be reached. A record that moved backwards: the site was rewound, and a push would publish
# the withdrawn pages again. A record that moved forwards: this clone's page is not the live one. Both
# put the record back where it was, so the same command, run again, refuses again rather than passing
# the comparison. And HEAD must hold the site's tip whichever way the record got there, because a
# leased push FORCES when its expectation holds: built on an older page it would rewind the site. The
# tip comes back in the named variable by printf -v, so call this as a bare command. A fetch that fails
# asks the host whether the repository is now empty before it says the site could not be reached.
require_current_site_record() { # <pub_dir> <var-to-receive-the-site's-tip> <owner/slug> <trip_dir>
  local rcs_prior rcs_tip
  printf -v "$2" '%s' ''
  rcs_prior="$(git -C "$1" rev-parse --verify -q refs/remotes/origin/main)" \
    || die "rotate refused — could not read the record of the remote in $1 (refs/remotes/origin/main), so a rewind of the site could not be detected. Nothing was changed. Remove $1 (it is cloned again from the published site, so nothing is lost) and re-run rotate."
  git -C "$1" fetch --quiet origin main \
    || { refuse_emptied_repository "$1" "$3" rotate "$4"; die "rotate refused — could not fetch the site's current state into $1, so this rotation could not be bound to it. Nothing was changed. Re-run rotate when the site can be reached."; }
  rcs_tip="$(git -C "$1" rev-parse --verify -q refs/remotes/origin/main)" \
    || die "rotate refused — could not read the record of the remote in $1 (refs/remotes/origin/main) after fetching it, so this rotation could not be bound to the site. Nothing was changed. Remove $1 (it is cloned again from the published site, so nothing is lost) and re-run rotate."
  git -C "$1" merge-base --is-ancestor "$rcs_prior" "$rcs_tip" \
    || { git -C "$1" update-ref refs/remotes/origin/main "$rcs_prior" "$rcs_tip"; die "rotate refused — the site's history was rewound after $1 last recorded it (pages withdrawn from another machine, say), and pushing now would publish them again. Nothing was changed. Remove $1 (it is cloned again from the published site) and re-run rotate."; }
  [ "$rcs_prior" = "$rcs_tip" ] \
    || { git -C "$1" update-ref refs/remotes/origin/main "$rcs_prior" "$rcs_tip"; die "rotate refused — the site moved after $1 last recorded it (another machine published, or a push from here reached the site without being recorded), so this rotation could be built on a page older than the live one. Nothing was changed. Remove $1 (it is cloned again from the published site) and re-run rotate."; }
  git -C "$1" merge-base --is-ancestor "$rcs_tip" HEAD \
    || die "rotate refused — $1 does not hold the site's current tip, so this rotation would be built on a page older than the live one. Nothing was changed. Remove $1 (it is cloned again from the published site) and re-run rotate."
  printf -v "$2" '%s' "$rcs_tip"
}

# Push exactly this run's own commit, never the branch. A commit another command stacked on top in
# the meantime is not this push's to publish; and when another command has already moved the remote
# past this commit, the push is a non-fast-forward and FAILS — so a run that lost a race says so,
# instead of reporting success with a page that is not the one live.
#
# The commit is validated first: an empty id would make the refspec ":refs/heads/main", a DELETION
# of the site's branch, and an id naming no commit is not a page this run made.
#
# With a fourth argument the push is LEASED: it succeeds only while the remote's main is still the
# tip the caller read. update and rotate pass one, because a fast-forward alone is not enough for
# either: a rotation can record its key and push between update's check and update's push, and
# update's page — a fast-forward on top of the rotation's commit — would then put the revoked key
# back as the live one; and a site rewound after rotate read it would take rotate's push as a
# fast-forward carrying the withdrawn pages back. Each caller has checked that its commit descends
# from that tip, so a leased push is still a fast-forward and the lease never forces anything. A
# first push into an empty repository has no tip to lease and passes none. A push that fails returns
# non-zero rather than dying, so the caller can say what it left behind. git's own advice after a
# rejected push is switched off: the caller's message names the remedy that fits.
push_trip_site() { # <pub_dir> <this-run's-own-commit> <verb> [<remote tip the caller's check saw>]
  git -C "$1" rev-parse --verify -q "$2^{commit}" >/dev/null \
    || die "$3: refused to push — '$2' is not a commit in $1, and an empty one would delete the site's branch. Nothing was pushed."
  if [ -n "${4:-}" ]; then
    git -C "$1" -c advice.pushUpdateRejected=false -c advice.pushNonFFCurrent=false \
      push --quiet --force-with-lease="refs/heads/main:$4" origin "$2:refs/heads/main"
    return
  fi
  git -C "$1" -c advice.pushUpdateRejected=false -c advice.pushNonFFCurrent=false \
    push --quiet origin "$2:refs/heads/main"
}

# An EMPTY per-trip repository takes its first push from publish, and refuses update and rotate, which
# hold no key-generating path and no first-push path of their own (#1616). Reached only where the clone
# has no record of the site, and that absence decides nothing: it sends the question to the host, and a
# rewound site whose clone lost its record reads as what it is. Every answer but exactly true returns, to
# the caller's own missing-record refusal, so an unreadable host still refuses, and writes nothing either way.
# Called ahead of require_publish_branch, because an empty repository's clone can stand on any unborn branch.
refuse_empty_repository() { # <pub_dir> <owner/slug> <verb> <trip_dir>
  git -C "$1" rev-parse --verify -q refs/remotes/origin/main >/dev/null && return 0
  host_reports_empty "$2" || return 0
  die "$3 refused — the per-trip repository $2 is empty, so there is no site to $3 yet. Nothing was committed or pushed, and no passphrase was written. Its first push belongs to publish:  $(basename "$0") publish $4"
}

# Whether the host reports the per-trip repository empty: its answer exactly true, and nothing else. A read
# that fails, prints nothing, or prints anything but true is not known to be empty, and every caller
# treats it so.
host_reports_empty() { # <owner/slug>
  [ "$(gh repo view "$1" --json isEmpty --jq '.isEmpty' 2>/dev/null)" = true ]
}

# What the host answers about one REST path, read from the HTTP status line gh prints with --include:
# present (200), absent (404), or unknown — no status line (the host could not be asked), or any other
# status (401, 403, a rate limit, a 5xx). gh exits 1 for a 404 and a dropped connection alike, so its exit
# status cannot carry this; the status line can. Only absent may be read as "there is none" (#2212).
_host_answer() { # <api-path> -> present | absent | unknown, on stdout
  local ha_out ha_line ha_code
  ha_out="$(gh api -i --silent "$1" 2>/dev/null)" || :
  IFS= read -r ha_line <<<"$ha_out" || :
  ha_line="${ha_line%$'\r'}"
  case "$ha_line" in HTTP/*' '*) ;; *) printf 'unknown'; return 0 ;; esac
  ha_code="${ha_line#* }"; ha_code="${ha_code%% *}"
  case "$ha_code" in 200) printf 'present' ;; 404) printf 'absent' ;; *) printf 'unknown' ;; esac
}

# A clone holding a record of a site the host now reports EMPTY: the repository was emptied or created
# again since this clone last read it (#1616, review FM-2). Asked only once a fetch has failed, because a
# missing main is not a network failure, and "re-run when the site can be reached" would loop: the site
# can be reached, and holds nothing. Exactly empty refuses, naming the clone's removal and publish; any
# other answer returns, to the caller's own fetch refusal. A commit this run has already made is taken back
# first, compare-and-swap, so the refusal leaves none in the clone: update's fetch comes after its commit.
refuse_emptied_repository() { # <pub_dir> <owner/slug> <verb> <trip_dir> [<this run's own commit>]
  local said="Nothing was changed."
  host_reports_empty "$2" || return 0
  if [ -n "${5:-}" ]; then
    if discard_own_commit "$1" "$5"; then
      said="Nothing was pushed, and this run took its own commit back out of $1."
    else
      said="Nothing was pushed by this run. Its own commit could not be taken back out of $1, and removing $1 as below discards it."
    fi
  fi
  die "$3 refused — the per-trip repository $2 is empty, though $1 holds a record of a site published there: the repository was emptied or created again since this clone last read it. $said Remove $1 (it records a site the repository no longer holds) and run publish, which takes an empty repository's first push:  $(basename "$0") publish $4"
}

# GitHub Pages for <owner/slug>, served from main at the root. The host's API takes the source as a nested
# object, so it goes as source[branch] and source[path], which gh sends as {"source":{"branch":…,"path":…}}.
# The flat form this call used to send, source.branch=main, reaches the host as two keys it refuses with
# HTTP 422, so it enabled nothing, and its answer was discarded behind a warning. A failed call is settled
# by reading the Pages site back rather than by parsing the refusal, because what this call is for is a site
# built from main at the root, however it came to exist: an HTTP 409 means Pages is already enabled, and the
# read says from where. gh prints the host's error body on stdout when a read fails, so only the exact answer
# passes. Returns non-zero when the host reports no such site; the caller says what that leaves, because the
# push has landed by then. A read-back that succeeds is passed, as the host reported it, to the variable named
# second: where it names another source, a Pages site exists, and the call above is the one that creates a site,
# which the host answered with HTTP 409 where Pages was already on (the scope lock's check), so the caller names
# the repository's Pages settings instead. A read-back that fails leaves that variable empty: gh exits 1 for a
# site that does not exist and for a host that cannot be read alike, so both are told as no site.
enable_pages() { # <owner/slug> [<variable receiving the Pages source the read-back found>]
  local ep_src ep_rc=0
  [ -z "${2:-}" ] || printf -v "$2" '%s' ''
  gh api -X POST "repos/$1/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 && return 0
  ep_src="$(gh api "repos/$1/pages" --jq '"\(.build_type) \(.source.branch) \(.source.path)"' 2>/dev/null)" || ep_rc=$?
  if [ "$ep_rc" -eq 0 ] && [ -n "$ep_src" ] && [ -n "${2:-}" ]; then printf -v "$2" '%s' "$ep_src"; fi
  [ "$ep_src" = "legacy main /" ] || return 1
  info "GitHub Pages was already enabled for $1, serving main at its root."
}

# A first push into an empty repository that reported failure may still have landed: a connection dropped
# after the server accepted a push reports failure too (review FM-1, CD-3). So the remote is read before
# anything is said. Its main is this run's own commit: the push landed, the record of the remote is set to
# it as a push reporting success would have set it, and publish carries on to the default branch, Pages and
# the record. It has no main: the push did not land, and publish run again takes the repository under the key
# this run recorded. Its main is another commit: another publish reached it first. It cannot be read: neither
# can be told, and the refusal names the route from each state to a served page.
read_back_first_push() { # <pub_dir> <this run's own commit> <owner/slug> <trip_dir>
  local rb_ref="" rb_rc=0
  rb_ref="$(git -C "$1" ls-remote --exit-code origin refs/heads/main 2>/dev/null)" || rb_rc=$?
  if [ "$rb_rc" -eq 0 ] && [ "${rb_ref%%[[:space:]]*}" = "$2" ]; then
    warn "the push to the empty per-trip repository reported failure, but $3's main holds this run's commit: it landed. Carrying on."
    git -C "$1" update-ref refs/remotes/origin/main "$2" \
      || warn "could not record $3's main in $1. The next update will ask for $1 to be removed, and that is all it needs."
    return 0
  fi
  [ "$rb_rc" -ne 2 ] \
    || die "publish: the push to the empty per-trip repository failed, and $3 still holds no main, so it did not land. Nothing was published. Re-run publish: it takes the repository under the passphrase this run recorded. $(_push_staged_note "$4" 'that publish')"
  [ "$rb_rc" -ne 0 ] \
    || die "publish: the push to the empty per-trip repository failed, and $3's main now holds a commit this run did not make: another publish reached it first. Nothing of this run's was published, and the repository is now a published site. The publish record this run staged is left at $(staged_record_path "$4") and does not describe that site, so run  $(basename "$0") confirm $4  at a terminal before anything else and answer which plan the live site carries. Then remove $1 (it is cloned again from the published site) before running update, and first make sure the passphrase this trip records is the one that site is under."
  die "publish: the push to the empty per-trip repository failed, and $3 could not be read back to tell whether it landed: a connection dropped after the server accepted a push reports failure here too. Re-run publish when GitHub can be reached. If the repository is still empty, publish takes it and nothing more is needed. If publish answers that the repository already exists, this push landed without its last two steps: run  gh api -X PATCH repos/$3 -f default_branch=main  and  gh api -X POST repos/$3/pages -f \"source[branch]=main\" -f \"source[path]=/\"  then remove $1; update then publishes to the served site as usual. $(_push_staged_note "$4" 'that publish or update')"
}

# The site is published from main. A reused clone on another branch — a pre-existing repository
# served from master, say, named in .publish-slug — would take this run's commit on that branch
# while every push here targets main, a branch nothing serves: the command reported success with
# the served page unchanged. Refuse before anything is committed, naming the branch.
require_publish_branch() { # <pub_dir> <verb>
  local b
  b="$(git -C "$1" symbolic-ref --short -q HEAD)" || b=""
  [ "$b" = main ] && return 0
  die "$2 refused — $1 is on branch '${b:-(detached)}', and this engine publishes the site from main. Nothing was changed. If the site is served from another branch, make main its default and publishing branch, then remove $1 (it is cloned again from the published site) and re-run."
}

# The per-trip lock (#1819). One command on a trip at a time: publish, update, rotate and unpublish take it at entry,
# confirm immediately before its first write, list never. mkdir is atomic, so exactly one taker succeeds. A second
# command refuses at once — it never waits for the holder — naming the holder, with its own exit status: 75 where the
# holder is running, 76 where it is not or its record cannot be read (review CD-3). The holder writes its record just
# after its mkdir, so a second command arriving in between finds the lock and no record yet; it reads the record again,
# TRIP_LOCK_REREADS times in all with TRIP_LOCK_REREAD_GAP seconds between, before it calls the record unreadable
# (review PR-3, Stage 8's QF-01). That window was measured under 10 ms on an idle machine; the bound, 0.45 s of pauses,
# leaves room for a holder slowed tens of times over on a loaded one, and keeps a refusal well under a second — still at
# once to an operator, and a negligible wait before 76 for a lock left with no record at all. Where its holder releases
# the lock meanwhile, as a command that refuses at once does within a few hundredths of a second, the trip is free: it
# takes the lock by the same take a first taker makes, and runs; where another command took it first, it reads that
# one's record on (Stage 7's F-18). It never breaks a lock that stands. Released on every exit of
# the shell that took it, a refusal included, and on INT, TERM and HUP; a SIGKILL, a crash or a power loss leaves it,
# and it is never broken automatically, because the data root may be shared with a machine where its holder still runs.
# A shell that already holds a trip's lock holds it still, so a second command in the same process does not refuse on
# its own lock. A mkdir that fails where no lock stands is the trip directory refusing the write, and is named as that
# (review FM-3).
TRIP_LOCK_HELD_RC=75
TRIP_LOCK_STALE_RC=76
TRIP_LOCK_REREADS=10
TRIP_LOCK_REREAD_GAP=0.05
trip_lock_path() { printf '%s' "$1/.publish-lock"; }
_TRIP_LOCK=""; _TRIP_LOCK_PID=""
_die_rc() { # <status> <message> — die, with the exit status the caller names
  local rc="$1"; shift
  printf '\033[1;31m✗ ERROR:\033[0m %s\n' "$*" >&2; exit "$rc"
}
# The take, written once: a command's first mkdir and its retake of a lock released while it read it both come here,
# so the two cannot drift (Stage 7's F-18). 0 once this shell holds the lock — its record in place and its traps set,
# so every exit releases it; 1 where the mkdir failed: another command holds the lock, or nothing can be made there.
_trip_lock_take() { # <lock> <verb> <own pid>
  local l="$1" h
  mkdir "$l" 2>/dev/null || return 1
  # The record is staged under a fixed name inside the lock directory, which this run alone owns, and renamed
  # into place, so a reader never sees half of it; no mktemp, whose failure is another step's to report.
  h="$l/.holder.new"
  { printf 'command=%s\npid=%s\nstarted=%s\n' "$2" "$3" "$(_iso_now)" > "$h" && mv -f "$h" "$l/holder"; } \
    || { rm -rf "$l"; die "$2: could not record the per-trip lock at $l. Nothing was changed. Re-run $2."; }
  _TRIP_LOCK="$l"; _TRIP_LOCK_PID="$3"
  trap '_release_trip_lock' EXIT; trap 'exit 130' INT; trap 'exit 143' TERM; trap 'exit 129' HUP
  return 0
}
_take_trip_lock() { # <trip_dir> <verb>
  local l own hc hp hs line alive reads=0
  if [ "$BASH_SUBSHELL" -eq 0 ] && [ "${BASH_SOURCE[0]}" != "$0" ]; then
    die "$2: refused to take the per-trip lock from the top level of a shell that sourced $(basename "${BASH_SOURCE[0]}") — its EXIT trap would replace that shell's own. Run the command in a subshell."
  fi
  l="$(trip_lock_path "$1")"
  own="$(exec sh -c 'printf "%s" "$PPID"')"
  if [ "$_TRIP_LOCK" = "$l" ] && [ "$_TRIP_LOCK_PID" = "$own" ]; then return 0; fi
  _trip_lock_take "$l" "$2" "$own" && return 0
  # The record is read again while it cannot be read, up to the bound (see above): a holder in its first instants has
  # made the directory and not yet renamed its record into place. Where the directory itself is gone on a read, its
  # holder has released it and the trip is free: it is taken by the same take, within the same bound, and where another
  # command took it first, that one's record is read on as any holder's. A take that fails where still no lock stands
  # is the trip directory refusing the write.
  while :; do
    hc=""; hp=""; hs=""; reads=$((reads+1))
    if [ -f "$l/holder" ] && [ -r "$l/holder" ]; then
      while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in command=*) hc="${line#command=}" ;; pid=*) hp="${line#pid=}" ;; started=*) hs="${line#started=}" ;; esac
      done < "$l/holder"
    fi
    case "$hp" in ''|*[!0-9]*) ;; *) break ;; esac
    if [ ! -d "$l" ]; then
      _trip_lock_take "$l" "$2" "$own" && return 0
      [ -d "$l" ] \
        || die "$2: could not create the per-trip lock at $l — the trip directory may be read-only or its volume full, or something other than a lock stands at that name. Nothing was changed. Make $1 writable and re-run $2."
    fi
    [ "$reads" -lt "$TRIP_LOCK_REREADS" ] || break
    sleep "$TRIP_LOCK_REREAD_GAP"
  done
  case "$hp" in ''|*[!0-9]*)
    _die_rc "$TRIP_LOCK_STALE_RC" "$2 refused — another publish command holds this trip's lock at $l, and its record cannot be read, so which command holds it is unknown. Nothing was changed. If no publish command is running on this trip — from this machine or another one sharing this data root — remove the lock (rm -r $l) and re-run $2." ;;
  esac
  if kill -0 "$hp" 2>/dev/null; then alive=1
  else case "$(kill -0 "$hp" 2>&1)" in *[Pp]ermission*|*[Nn]ot\ permitted*) alive=1 ;; *) alive=0 ;; esac
  fi
  [ "$alive" -eq 1 ] \
    && _die_rc "$TRIP_LOCK_HELD_RC" "$2 refused — '$hc' is running on this trip (process $hp, started $hs), and publish commands on one trip run one at a time. Nothing was changed. Re-run $2 when it has finished."
  _die_rc "$TRIP_LOCK_STALE_RC" "$2 refused — this trip's lock at $l was taken by '$hc' (process $hp, started $hs), which is not running on this machine: it was stopped before it could release the lock (killed, or the machine stopped). Nothing was changed. If no publish command is running on this trip from another machine sharing this data root, remove the lock (rm -r $l) and re-run $2."
}
_release_trip_lock() {
  _gate_cleanup
  _trip_lock_drop
}
# The lock alone, released where this process holds it. confirm calls it before each of its prompts, so an organizer at
# a prompt holds nothing; each primitive that writes takes the lock again and re-reads under it.
_trip_lock_drop() {
  [ -n "$_TRIP_LOCK" ] || return 0
  local line p=""
  if [ -r "$_TRIP_LOCK/holder" ]; then
    while IFS= read -r line || [ -n "$line" ]; do case "$line" in pid=*) p="${line#pid=}" ;; esac; done < "$_TRIP_LOCK/holder"
  fi
  [ "$p" = "$_TRIP_LOCK_PID" ] && rm -rf "$_TRIP_LOCK"
  _TRIP_LOCK=""
}

cmd_update() { # <trip_dir>
  local trip_dir="${1:?usage: update <trip-dir>}"
  trip_dir="$(resolve_trip_dir "$trip_dir")"
  [ -d "$trip_dir" ] || die "no such trip dir$(trip_dir_where) — check the first argument after the command, which names the trip; it is not repeated here, in case a passphrase was typed in its place."
  _take_trip_lock "$trip_dir" update
  # Before anything else, and with no network call: two keys may not both speak.
  require_passphrase_sources_agree "$trip_dir"
  preflight; resolve_noreply_identity

  local site_html pub_dir passphrase owner slug mine="" lease="" prior=""
  site_html="$(resolve_site_html "$trip_dir")"
  # THE GATE (design § 2.9), then the page this push serves, then the source check. Their position is exact and
  # load-bearing: after the render is resolved and BEFORE ensure_pub_clone, which performs network I/O and can remove
  # the publish dir. On a hold nothing has been cloned, encrypted, copied or pushed.
  _gate_run "$trip_dir" update
  _push_choice "$trip_dir" update "$_GATE_LINE" "$site_html"
  _push_staged_check "$trip_dir" update
  require_publish_guards "$trip_dir" "$site_html"
  pub_dir="$(ensure_pub_clone "$trip_dir")"
  owner="$(gh api user --jq '.login')"; slug="$(slug_for "$trip_dir")"
  refuse_empty_repository "$pub_dir" "${owner}/${slug}" update "$trip_dir"
  require_publish_branch "$pub_dir" update
  # A clone with no record of the site cannot tell a rewind from a first fetch, so it refuses, and it
  # refuses here, before a key is resolved or a commit made: a fresh clone always carries a record, so a
  # clone without one is removed anyway, and a commit left in it would be for nothing.
  prior="$(git -C "$pub_dir" rev-parse --verify -q refs/remotes/origin/main)" \
    || die "update: could not read the record of the remote in $pub_dir (refs/remotes/origin/main), so a rewind of the site could not be detected. Nothing was pushed. Remove $pub_dir (it is cloned again from the published site, so nothing is lost) and re-run update."
  require_key_for_update "$trip_dir"
  passphrase="$(get_passphrase "$trip_dir")"

  # The record this push leaves is staged and the page stamped; a stop before the push withdraws the record.
  _push_stage "$trip_dir" update
  # mine receives this run's own commit, read back and proved by its page (see the function).
  encrypt_verify_commit "$pub_dir" "$_GATE_TMP/page.html" "$passphrase" update mine "" "$_PUSH_KEEP"
  # The remote tip the key check below is made against, read BEFORE the check, and the lease the
  # push is bound to: a rotation that records its key and pushes after the check moves the remote
  # off this tip, so this run's push fails instead of fast-forwarding over it (see push_trip_site).
  # The record is refreshed first. A push the server applied but this clone never recorded — a
  # connection dropped after the server accepted it — would otherwise leave the lease behind for
  # good, and every later update would refuse. A rewind is refused rather than followed: the site's
  # history moving backwards means pages were withdrawn from elsewhere, and pushing on top of the
  # old record would publish them again. The fetch comes BEFORE the key check, so the argument that
  # closes the δ interleaving is unchanged: a rotation that pushes after it moves the remote off
  # the lease, and one that pushed before it recorded its key first.
  # The refusal puts the record back where it was: the fetch has already moved it to the rewound
  # tip, and a record left there would let the same command, run again, pass the comparison and
  # publish the withdrawn pages. And a fetch that fails runs the key check before it stops, as a
  # failed push does: this run's commit is already made, and if a rotation has recorded a new key
  # since, that commit is a page under the replaced key that the next push would carry. Then it asks the
  # host whether the repository is now empty, which takes that commit back out before it refuses.
  git -C "$pub_dir" fetch --quiet origin main \
    || { require_key_of_record "$trip_dir" "$passphrase" "$pub_dir" "$mine"; refuse_emptied_repository "$pub_dir" "${owner}/${slug}" update "$trip_dir" "$mine"; die "update: could not fetch the site's current state into $pub_dir, so its push could not be bound to it. Nothing was pushed; re-run update when the site can be reached."; }
  lease="$(git -C "$pub_dir" rev-parse --verify -q refs/remotes/origin/main)" \
    || die "update: could not read the record of the remote in $pub_dir (refs/remotes/origin/main), so its push could not be bound to what its key check saw. Nothing was pushed. Remove $pub_dir (it is cloned again from the published site, so nothing is lost) and re-run update."
  git -C "$pub_dir" merge-base --is-ancestor "$prior" "$lease" \
    || { git -C "$pub_dir" update-ref refs/remotes/origin/main "$prior" "$lease"; die "update refused — the site's history was rewound after $pub_dir last recorded it (pages withdrawn from another machine, say), and pushing now would publish them again. Nothing was pushed. Remove $pub_dir (it is cloned again from the published site) and re-run update."; }
  git -C "$pub_dir" merge-base --is-ancestor "$lease" "$mine" \
    || die "update: this run's commit does not descend from the site's current tip, so its push could not be a fast-forward — another command or machine moved the site, and may already have published this run's page beneath its own. Nothing was pushed by this run. Remove $pub_dir (it is cloned again from the published site, so nothing is lost) and re-run update."
  # THE KEY AGAINST THE LIVE SITE (#1820). The key this run encrypts under, whichever store supplied it, must open
  # the page the site serves now — the page at the lease, which is exactly what this push replaces. A key from a
  # store that is not the site's (a stale .passphrase, a variable left set, a key a failed first publish generated)
  # would re-encrypt the site under a key its viewers were never given. The one exception is a rotation whose push
  # failed: .rotation-pending records the key file it wrote and the page and commit it replaced, and while all three
  # still stand this update finishes that rotation, as it always has. Anything else refuses, and takes this run's
  # commit back out.
  local kv src
  if [ -n "${STATICRYPT_PASSWORD:-}" ]; then src="STATICRYPT_PASSWORD"; else src="$trip_dir/.passphrase"; fi
  kv="$(_key_opens_live_page "$pub_dir" "$lease" "$passphrase")"
  case "$kv" in
    opens) ;;
    does-not-open|not-encrypted)
      _pending_rotation_matches "$trip_dir" "$pub_dir" "$lease" \
        || refuse_key_not_live "$trip_dir" "$pub_dir" "$mine" "$kv" "$src" "$lease" "${owner}/${slug}" ;;
    *) refuse_key_not_live "$trip_dir" "$pub_dir" "$mine" undetermined "$src" "$lease" "${owner}/${slug}" ;;
  esac
  # The key of record, re-read immediately before the push: a rotation that committed in the
  # meantime has already recorded a new key, and pushing this run's ciphertext would put the
  # key it revoked back over it.
  require_key_of_record "$trip_dir" "$passphrase" "$pub_dir" "$mine"
  # From here the push may land, so the staged record stays whatever follows: a push that fails leaves it staged, and
  # the next push finishes it where its plan and page are that record's (_push_staged_check), or holds on it (row 12)
  # until confirm asks which plan the live site carries.
  _GATE_TWIN=""
  if ! push_trip_site "$pub_dir" "$mine" update "$lease"; then
    # The push reported failure: the remote moved after the check, or the network failed, and it may
    # still have landed. A rotation that recorded a new key meanwhile is caught here: this run takes its
    # own commit back out of the clone and says the push may still have reached the site, which would
    # leave its page under the replaced key live. The remedy it names is a fresh clone, not a bare re-run:
    # after a landed push the re-run's commit does not descend from the site's tip, and it stops at the
    # descent check above. Otherwise the refusal below says the same of the push alone.
    require_key_of_record "$trip_dir" "$passphrase" "$pub_dir" "$mine" "Its push reported failure, and it may still have reached the site: a connection dropped after the server accepted a push reports failure here too, so the live page may be this run's, under the replaced key. Remove $pub_dir (it is cloned again from the published site) and re-run update, which publishes under the key now recorded. $(_push_staged_note "$trip_dir" 'that update')"
    die "update: the push to the per-trip repository failed — the site changed after this run checked it, or the network did — and it may still have reached the site: a connection dropped after the server accepted a push reports failure here too. Re-run update: it re-reads the site first, and converges on whatever reached it. $(_push_staged_note "$trip_dir" 'that update')"
  fi
  # The push succeeded, so the staged record IS what is published now, and it is put in place here rather than earlier
  # for that reason: a record put in place before the push would claim a page a failed push never delivered.
  # Every preview this push removed is closed in the local record: published, or rotation-finished where the
  # pending-rotation exception admitted the key and the previews at the tip were under the key being revoked.
  local pv_cause=published
  [ "$kv" = opens ] || pv_cause=rotation-finished
  _preview_record_closed "$trip_dir" "$pub_dir" "$lease" "$mine" "$pv_cause"
  # A rotation this push finished is published now, so its marker goes (#1820).
  _clear_pending_rotation "$trip_dir"
  _push_record "$trip_dir" update
  ok "Updated: https://${owner}.github.io/${slug}/  (changes appear behind the passphrase prompt)"
}

# CONFIRM (design § 2.1, moments 5, 6, 8 and 10; RCA plan § 33, H1 and Q1). The organizer's terminal verb, in this order:
#   1. A staged publish record, where one stands: which plan the live site carries is asked here and nowhere else
#      (staged_record_resolve), so every other verb holds on it and names confirm.
#   2. Migration from the released scheme, then the decision function, as every push runs them (_gate_run).
#   3. The working version opened as a proposal (proposal.open), so the group's notice names its number.
#   4. On a trip that declares approvers, on every verdict that is not a hold and ahead of the "nothing to confirm"
#      refusals: the approval line to share, then a reply, an approval or a withdrawal, recorded as the organizer's
#      statement (approval.record, source organizer-stated), or nothing where the organizer presses Enter. On the plan
#      that is already published this is how a withdrawal after publication is recorded; it un-publishes nothing, and
#      the site's count follows at the next update. The decision function then runs again and the run ends by its new
#      verdict: unchanged, approvals short and a page already confirmed each end here, naming what comes next.
#   5. Then, wherever the page as built is not yet confirmed for this plan: the organizer's confirmation of the pair
#      (page.confirm). On a trip with no approvers that one confirmation covers the itinerary and the page, and the
#      "nothing to confirm" refusals stand: a plan and a page as published, a first publish, a page already confirmed.
# Everything it prints before the terminal check may be shared: the proposal's number, the plan's code and the count. Each
# primitive takes the per-trip lock in this process before it writes, and compares what it was shown with what it finds
# under the lock, so a confirmation never lands on a version nobody saw. There is deliberately no flag to skip the
# terminal: these records are the organizer's attestation.
cmd_confirm() { # <trip_dir>
  local trip_dir="${1:?usage: confirm <trip-dir>}"
  trip_dir="$(resolve_trip_dir "$trip_dir")"
  [ -d "$trip_dir" ] || die "no such trip dir$(trip_dir_where) — check the first argument after the command, which names the trip; it is not repeated here, in case a passphrase was typed in its place."
  require_perl
  local site_html nx line="" tok row why v i p pol k=0 th=0 s=0 n=none pending rec=no code
  site_html="$(resolve_site_html "$trip_dir")"
  _gate_tmp confirm
  nx="$(staged_record_path "$trip_dir")"
  if [ -e "$nx" ] || [ -L "$nx" ]; then _confirm_staged "$trip_dir"; fi
  _gate_run "$trip_dir" confirm
  read -r tok row why <<< "$_GATE_LINE"
  [ "$tok" != undetermined ] || _gate_check_hold confirm "$trip_dir" "$_GATE_LINE"
  # Step 4's branch: every verdict past the hold above, on a trip that declares approvers (rows 1-7 and 16).
  pol="$(_approval_policy "$trip_dir" 2>/dev/null)"
  if [ "$pol" = declared ]; then rec=yes; fi
  if [ "$rec" = no ]; then
    case "$row:$why" in
      1:unchanged) die "nothing to confirm for $trip_dir — the plan and the page are the ones the site publishes." ;;
      16u:first-publish) die "nothing to confirm for $trip_dir — it declares no approvers and has never been published, so its first publish is your own act:  $(basename "$0") publish $trip_dir" ;;
      *:page-confirmed) die "nothing to confirm for $trip_dir — the page as built is confirmed for this plan (publish.check: $tok, row $row). Run  $(basename "$0") update $trip_dir  to publish it." ;;
    esac
  fi
  v="$(itinerary_version_read "$trip_dir")"
  i="$(_iv_field "$v" itinerary)"; p="$(_iv_field "$v" page)"
  proposal_open "$trip_dir" > "$_GATE_TMP/proposal" || die "cannot confirm for $trip_dir — the proposal register could not be opened. Nothing was recorded."
  IFS= read -r line < "$_GATE_TMP/proposal" || :
  case "$line" in
    "proposal "*) read -r _ n _ <<< "$line" ;;
    nothing-proposed) n=none ;;
    *) die "cannot confirm for $trip_dir — the proposal register could not record this plan (${line:-no answer}). Rename .proposals aside, keeping it, if it cannot be read, and run confirm again. Nothing was recorded." ;;
  esac
  _trip_lock_drop
  pending="$(pending_change_path "$trip_dir")"
  printf '\n  Confirming for: %s\n' "$trip_dir"
  printf '  Site render     : %s\n' "$site_html"
  if [ -r "$pending" ]; then printf '  Change summary  : %s\n' "$pending"; fi
  printf '  Gate state      : %s (row %s, %s)\n' "$tok" "$row" "$why"
  if [ "$n" != none ]; then printf '  Proposed change : %s\n' "$n"
  elif [ "$row" = 1 ]; then printf '  Proposed change : none — the plan and the page are the published ones\n'
  else printf '  Proposed change : none — the plan is the published one; the page changed\n'; fi
  # One code for a carried plan's whole life: the code it was first shared under, which the pages state too.
  code="$(_carried_root "$trip_dir" "$i")"
  printf '  Code, for comparing by eye: %s\n' "$(_code_prefix "$code")"
  if [ "$rec" = yes ]; then
    read -r k th s <<< "$(_approval_tally_carried "$trip_dir" "$i")"
    printf '  Approval line — share it in the group'"'"'s thread with the change summary:\n'
    printf 'approve %s\n' "$code"
    printf '  Approvals recorded for this plan: %s\n' "$k"
    _confirm_has_terminal || die "recording an approval requires a terminal — it records your statement of a traveller's approval, and there is deliberately no flag to skip it. The approval line above can be shared now; run  $(basename "$0") confirm $trip_dir  yourself to record each reply."
    _confirm_approval "$trip_dir" "$i" || :
    _gate_run "$trip_dir" confirm
    read -r tok row why <<< "$_GATE_LINE"
    [ "$tok" != undetermined ] || _gate_check_hold confirm "$trip_dir" "$_GATE_LINE"
    read -r k th s <<< "$(_approval_tally_carried "$trip_dir" "$i")"
    case "$why" in
      unchanged) info "Nothing further to confirm for $trip_dir — the published plan and its page are unchanged, so nothing is published by this. Approvals recorded for the published plan: $k; the site's count follows at the next  $(basename "$0") update $trip_dir"; return 0 ;;
      approvals-short) info "Approvals for this plan: $k; $th needed — not yet met."; return 0 ;;
      page-confirmed)
        if [ "$tok" = confirmed ]; then
          ok "Approvals for this plan: $k; $th needed — met, and the page as built is confirmed for it. Run  $(basename "$0") update $trip_dir  to publish it."
        else
          ok "Approvals recorded for the published plan: $k. The page as built is confirmed for this plan (publish.check: $tok, row $row). Run  $(basename "$0") update $trip_dir  to publish it; the site's count follows there."
        fi
        return 0 ;;
    esac
    if [ "$tok" = confirmed ]; then ok "Approvals for this plan: $k; $th needed — met."; fi
  fi
  _confirm_has_terminal || die "confirm requires a terminal — it records a human decision, and there is deliberately no flag to skip it. Run it yourself:  $(basename "$0") confirm $trip_dir"
  _confirm_page "$trip_dir" "$i" "$p" "$pol" "$row"
}

# The terminal test of confirm's declared branch. A function rather than an inline test so that
# the publish-guard suite can drive the branch end to end with the test stubbed (S19a) — it is not
# a flag and not an override: a caller that RUNS this script cannot redefine it, because the script
# defines it after anything the environment could supply. Both of confirm's paths call it, and
# PP5 reads its literal as its scan's sensitivity arm.
_confirm_has_terminal() { [ -t 0 ]; }

# Step 1 of confirm: the staged record's question (staged_record_resolve), each answer worded with its exit.
_confirm_staged() { # <trip_dir>
  local t="$1" nx line=""
  nx="$(staged_record_path "$t")"
  staged_record_resolve "$t" > "$_GATE_TMP/staged" || die "cannot confirm for $t — the staged record could not be read. Nothing was written."
  IFS= read -r line < "$_GATE_TMP/staged" || :
  case "$line" in
    "resolved staged") ok "Recorded: the live site carries the staged plan, so that record is now the published one; the record it replaced is kept beside it." ;;
    "resolved published") ok "Recorded: the live site carries the published plan; the staged record is set aside beside it, kept." ;;
    nothing-staged) ;;
    "refused terminal-required")
      die "confirm requires a terminal — a staged publish record stands beside the published one, and which plan the live site carries is your answer to give, with no flag to skip it. Run it yourself:  $(basename "$0") confirm $t" ;;
    "refused staged-unreadable")
      die "cannot confirm for $t — the staged record $nx cannot be read. Rename it aside, keeping it (do not delete it), and run confirm again: the published record then stands, and if the live site carries a newer plan, the next push of a confirmed page records it. Nothing was written." ;;
    "refused record")
      die "cannot confirm for $t — the publish record $(published_itinerary_path "$t") cannot be read while a staged record stands beside it. If a file named .published-itinerary.replaced-… is in the trip folder, rename it back to .published-itinerary; otherwise rename .published-itinerary aside (do not delete it). Then run confirm again. Nothing was written." ;;
    declined) die "nothing was changed for $t — answer PUBLISHED or STAGED once you have looked at the live site; run confirm again." ;;
    changed-while-resolving) die "nothing was written for $t — a publish record changed while you were answering. Run confirm again." ;;
    *) die "cannot confirm for $t — the staged record could not be resolved (${line:-no answer}): a file could not be written. Make the trip folder writable and run confirm again; both records are as they were." ;;
  esac
  return 0
}
# Step 4 of confirm: one reply recorded as the organizer's statement. rc 0 with a record written or already present;
# rc 1 where the organizer recorded nothing (Enter at the prompt); dies, naming the cause, on every refusal.
_confirm_approval() { # <trip_dir> <itinerary key>
  local t="$1" i="$2" keys="" nk=0 line key sel j raw parsed verb code ans r=""
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in approver=*) keys="$keys ${line#approver=}"; nk=$((nk+1)) ;; esac
  done < "$(approver_declaration_path "$t")"
  printf '\n  Declared approvers (%s):\n' "$nk"
  j=0
  for key in $keys; do j=$((j+1)); printf '    %d) %s\n' "$j" "$key"; done
  printf '  Number of the approver whose reply you are recording, or Enter to record nothing: '
  read -r sel || sel=""
  if [ -z "$sel" ]; then info "Nothing recorded."; return 1; fi
  case "$sel" in *[!0123456789]*|?????*) die "not recorded — that is not the number of a declared approver. Nothing was written." ;; esac
  key=""; j=0
  for line in $keys; do j=$((j+1)); if [ "$j" -eq "$sel" ]; then key="$line"; fi; done
  [ -n "$key" ] || die "not recorded — $sel is not the number of a declared approver. Nothing was written."
  printf '  Paste the reply line from %s: ' "$key"
  read -r raw || raw=""
  parsed="$(_approval_line_parse "$raw")" || die "not recorded — that is not an approval line (the reason is above). Nothing was written."
  verb="${parsed%% *}"; code="${parsed#* }"
  printf '  Type CONFIRM to record this as %s'"'"'s %s, stated by you (organizer-stated): ' "$key" "$verb"
  read -r ans || ans=""
  [ "${ans:-}" = "CONFIRM" ] || die "aborted — nothing recorded."
  approval_record "$t" "$key" "$verb" organizer-stated "$code" > "$_GATE_TMP/approval" \
    || die "not recorded — the approval ledger could not be written. Nothing was written."
  IFS= read -r r < "$_GATE_TMP/approval" || :
  case "$r" in
    recorded) ok "Recorded as the organizer's statement: $key's $verb." ;;
    already-recorded) info "Already recorded: $key's latest record on this plan is already a $verb, so nothing was appended." ;;
    stale-version) die "not recorded — that line is for a different version of the plan (code $(_code_prefix "$code")); the current code is $(_code_prefix "$(_carried_root "$t" "$i")"). Ask for the current line. Nothing was written." ;;
    unknown-approver) die "not recorded — $key is not a declared approver of this trip ($(approver_declaration_path "$t")). Nothing was written." ;;
    source-not-permitted) die "not recorded — an approval stated by the organizer is not a permitted source here. Nothing was written." ;;
    "refused terminal-required") die "not recorded — recording an approval requires a terminal; run  $(basename "$0") confirm $t  yourself. Nothing was written." ;;
    "refused no-approvers") die "not recorded — this trip declares no approvers ($(approver_declaration_path "$t")), so the organizer's confirmation of the page is the approval. Nothing was written." ;;
    "refused sidecar") die "not recorded — the approver declaration or the approval ledger cannot be read. Repair the declaration with /trip-record, then run confirm again. Nothing was written." ;;
    "refused keys") die "not recorded — a file the plan is keyed on could not be read. Repair it, or rebuild the page with /trip site, and run confirm again. Nothing was written." ;;
    "refused malformed") die "not recorded — the reply line does not read as  approve <code>  or  withdraw <code>. Nothing was written." ;;
    *) die "not recorded — the approval ledger could not be written (${r:-no answer}). Make the trip folder writable and run confirm again; the ledger is as it was." ;;
  esac
  return 0
}
# Step 5 of confirm: the organizer's confirmation of the pair the page and the plan make, at a terminal.
_confirm_page() { # <trip_dir> <itinerary key> <page key> <approval policy> <row>
  local t="$1" ans r=""
  _trip_lock_drop
  printf '  Page, for comparing by eye: %s\n' "$(_code_prefix "$3")"
  case "$5" in 5|9) printf '  The page has not changed since the itinerary did.\n' ;; esac
  if [ "$4" = declared ]; then
    printf '  Type CONFIRM to confirm that the page as built renders this plan: '
  else
    printf '  Type CONFIRM to record the group'"'"'s approval of this itinerary, and that the page as built renders it: '
  fi
  read -r ans || ans=""
  [ "${ans:-}" = "CONFIRM" ] || die "aborted — nothing confirmed. The published plan is unchanged."
  page_confirm "$t" "$2" "$3" > "$_GATE_TMP/page" || die "nothing was recorded for $t — the confirmation could not be written."
  IFS= read -r r < "$_GATE_TMP/page" || :
  case "$r" in
    recorded) ok "Confirmed. The next  $(basename "$0") update $t  publishes this page for this plan; a further edit to either re-opens the gate." ;;
    changed-while-confirming) die "nothing was recorded for $t — the itinerary or the page changed while you were confirming, so they are no longer the pair shown above. Re-run confirm." ;;
    "refused terminal-required") die "confirm requires a terminal — it records a human decision, and there is deliberately no flag to skip it. Run it yourself:  $(basename "$0") confirm $t" ;;
    "refused no-page") die "nothing was recorded for $t — it has no site page to confirm. Build it with /trip site, then run confirm." ;;
    "refused keys") die "nothing was recorded for $t — a file the plan is keyed on, or the page, could not be read. Repair it, or rebuild the page with /trip site, then run confirm." ;;
    "refused record") die "nothing was recorded for $t — $(change_confirmation_path "$t") is not a readable file. Rename it aside, keeping it, and run confirm again." ;;
    *) die "nothing was recorded for $t — the confirmation could not be written (${r:-no answer}). Make the trip folder writable and run confirm again; the record is as it was." ;;
  esac
  return 0
}

# THE ERASURE STEPS (design § 2.11; RCA plan § 33, A4 Q2). /trip-record's erase verb rewrites the plan's files, so the
# plan's key changes and the group's approvals would be asked for again. erasure-prepare runs before it: every hosted
# preview is taken down (an erased name may stand in one) and a private snapshot of the files the plan is keyed on is
# made at <trip-dir>/.erasure-snapshot. erasure-finish runs after it: where the erase verb changed nothing but the
# erased person's name, the approvals are carried over to the erased plan (erasure_carry_over), and the snapshot, which
# still holds the name, is removed whatever the outcome. The erase verb's reach reports a snapshot left behind.
erasure_snapshot_path() { printf '%s/.erasure-snapshot' "$1"; }
cmd_erasure_prepare() { # <trip_dir>
  local trip_dir="${1:?usage: erasure-prepare <trip-dir>}" snap out=""
  trip_dir="$(resolve_trip_dir "$trip_dir")"
  [ -d "$trip_dir" ] || die "no such trip dir$(trip_dir_where) — check the first argument after the command, which names the trip; it is not repeated here, in case a passphrase was typed in its place."
  snap="$(erasure_snapshot_path "$trip_dir")"
  if [ -e "$snap" ] || [ -L "$snap" ]; then
    die "erasure-prepare refused — a snapshot from an earlier erasure-prepare stands at $snap, and it holds the plan as it was before an erasure. Run  $(basename "$0") erasure-finish $trip_dir  first (it removes the snapshot), then run erasure-prepare again. Nothing was changed."
  fi
  # The sweep takes the lock in its own process, so it runs before this command takes it.
  out="$(erasure_preview_sweep "$trip_dir")" \
    || { [ -z "$out" ] || printf '%s\n' "$out"; die "erasure-prepare: the hosted previews could not all be taken down (above), and an erased name may stand in one. No snapshot was made; run erasure-prepare again before the erase verb."; }
  if [ "$out" = nothing-published ]; then info "This trip has never been published, so no preview is hosted."
  elif [ -n "$out" ]; then printf '%s\n' "$out"; fi
  _take_trip_lock "$trip_dir" erasure-prepare
  mkdir -m 700 "$snap" || die "erasure-prepare: could not make the snapshot directory $snap. Nothing was kept; the previews are down."
  if ! erasure_snapshot "$trip_dir" "$snap"; then
    rm -rf "$snap"
    die "erasure-prepare: could not snapshot the plan's files into $snap, so approvals could not be carried over after the erasure. The partial snapshot was removed; the previews are down. Run erasure-prepare again."
  fi
  ok "Ready for the erasure: the previews are down and the plan is snapshotted at $snap (it holds the plan as it stands, names included). Run /trip-record's erase verb now, then  $(basename "$0") erasure-finish $trip_dir , which carries the approvals over and removes the snapshot."
}
cmd_erasure_finish() { # <trip_dir>
  local trip_dir="${1:?usage: erasure-finish <trip-dir>}" snap a="" b="" x k0 k1
  trip_dir="$(resolve_trip_dir "$trip_dir")"
  [ -d "$trip_dir" ] || die "no such trip dir$(trip_dir_where) — check the first argument after the command, which names the trip; it is not repeated here, in case a passphrase was typed in its place."
  snap="$(erasure_snapshot_path "$trip_dir")"
  [ -d "$snap" ] && [ ! -L "$snap" ] \
    || die "erasure-finish: no snapshot from erasure-prepare stands at $snap, so no approvals can be carried over: the group is asked again for the erased plan, and their replies are recorded with  $(basename "$0") confirm $trip_dir . Nothing was changed."
  _take_trip_lock "$trip_dir" erasure-finish
  _gate_tmp erasure-finish
  erasure_carry_over "$trip_dir" "$snap" > "$_GATE_TMP/carry" || :
  { IFS= read -r a || :; IFS= read -r b || :; } < "$_GATE_TMP/carry"
  rm -rf "$snap" || warn "erasure-finish: the snapshot at $snap could not be removed, and it holds the plan as it was before the erasure, names included. Remove it by hand."
  case "$a" in
    "carried "*)
      ok "The approvals recorded for the plan before the erasure now count for the erased plan, which differs from it only in the erased name."
      read -r x k0 k1 <<< "$b"
      if [ "$x $k0" != "page-copy none" ] && [ -n "$k1" ]; then
        info "The page as built still has to be confirmed for the erased plan: run  $(basename "$0") confirm $trip_dir  at a terminal, then  $(basename "$0") update $trip_dir  records and publishes it."
      fi ;;
    "no-carry unchanged") info "The erase verb did not change the files the plan is keyed on, so nothing needed carrying over." ;;
    "no-carry "*) warn "erasure-finish: the approvals could not be carried over (${a#no-carry }): the group is asked again for the erased plan, and their replies are recorded with  $(basename "$0") confirm $trip_dir ." ;;
    *) warn "erasure-finish: carrying the approvals over gave no answer it could read (${a:-nothing}): the group is asked again for the erased plan, and their replies are recorded with  $(basename "$0") confirm $trip_dir ." ;;
  esac
  [ ! -e "$snap" ] || return 1
  ok "Snapshot removed."
}

# THE PAGE A ROTATION SERVES (design § 2.9, `rotate`; RCA plan § 33, H2). As update's choice — a confirmed new page, or the
# published page with a fresh notice — and, where neither can be served, the published page by one of two further means,
# so that revoking a key is never harder than it was before this version:
#   as-published (R-a)  the working page, unstamped, where its page key is the record's page= — the page as published,
#                       built before this version and so without the placeholders a stamp needs
#   live (R-c)          the page the site serves now, decrypted under the key of record (or read as it is, where it is
#                       not encrypted) and re-encrypted under the new key; with that key lost, rotate holds, and unpublish
#                       still takes the site down
# The gate's other undetermined rows hold, as every push does.
_rotate_choice() { # <trip_dir> <site_html> <publish.check line>
  local t="$1" tok row why v i p pr page="" plan="" cp
  read -r tok row why <<< "$3"
  case "$tok $row $why" in
    "undetermined 12 placeholder") ;;
    undetermined\ *) _gate_check_hold rotate "$t" "$3" ;;
  esac
  _PUSH_KIND=""; _PUSH_SRC=""; _PUSH_PLAN=""; _PUSH_PAGE=""; _PUSH_KEEP=""
  v="$(itinerary_version_read "$t")"
  i="$(_iv_field "$v" itinerary)"; p="$(_iv_field "$v" page)"
  if [ "$tok" != undetermined ] && publish_check_admits_page "$tok" "$why"; then
    _PUSH_KIND=new; _PUSH_SRC="$2"; _PUSH_PLAN="$i"; _PUSH_PAGE="$p"
    return 0
  fi
  pr="$(published_record_read "$t")"
  case "$pr" in recorded\ *) read -r _ plan page _ <<< "$pr" ;; esac
  if [ -n "$page" ] && [ "$tok" != undetermined ]; then
    cp="$(published_page_for_key "$t" "$page")" || cp=""
    if [ -z "$cp" ] && [ "$p" = "$page" ]; then cp="$2"; fi
    if [ -n "$cp" ]; then
      _PUSH_KIND=carry; _PUSH_SRC="$cp"; _PUSH_PLAN="$plan"; _PUSH_PAGE="$page"
      return 0
    fi
  fi
  if [ -n "$page" ] && [ "$p" = "$page" ]; then _PUSH_KIND=as-published; _PUSH_SRC="$2"; return 0; fi
  _PUSH_KIND=live
  return 0
}

cmd_rotate() { # <trip_dir> [--passphrase <new>]
  local trip_dir="${1:?usage: rotate <trip-dir> [--passphrase <new>]}"; shift || true
  local newp="" supplied=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --passphrase) [ -n "${2:-}" ] || die "rotate --passphrase needs a value. Nothing was changed."
                    newp="$2"; supplied=1; shift ;;
      *) die "unknown option for rotate (not echoed, in case it holds a passphrase); the new passphrase goes as two words: --passphrase <new>. Nothing was changed." ;;
    esac
    shift
  done
  # Rooted before any path is built from it (#1563): .passphrase and the per-trip clone must be
  # this trip's own under --data-root, never a path under the working directory.
  trip_dir="$(resolve_trip_dir "$trip_dir")"
  [ -d "$trip_dir" ] || die "no such trip dir$(trip_dir_where) — check the first argument after the command, which names the trip; it is not repeated here, in case a passphrase was typed in its place."
  _take_trip_lock "$trip_dir" rotate
  local pf="$trip_dir/.passphrase" site_html pub_dir owner slug mine="" lease="" src oldp
  [ "$supplied" = "1" ] || newp="$(gen_passphrase)" \
    || die "rotate: the passphrase generator failed. Nothing was changed: $pf is exactly as it was."
  # These refusals come BEFORE anything is written: an aborted rotation must leave .passphrase
  # exactly as it was, and the clone without a commit of its own.
  [ "${#newp}" -ge 12 ] || die "rotate refused — the new passphrase is shorter than 12 characters. Nothing was changed: $pf is exactly as it was."
  passphrase_file_holds "$pf" "$newp" && die "rotate refused — the new passphrase is the one $pf already holds, so this rotation would revoke nothing. Nothing was changed."
  prove_key_path "$pf"
  preflight; resolve_noreply_identity
  site_html="$(resolve_site_html "$trip_dir")"
  # rotate meets the same gate as update (design § 2.9) and carries the published page under the new key unless a
  # confirmed pair is waiting (_rotate_choice). The gate and the source check run before anything is cloned or written,
  # so a hold leaves .passphrase exactly as it was.
  _gate_run "$trip_dir" rotate
  _rotate_choice "$trip_dir" "$site_html" "$_GATE_LINE"
  _push_staged_check "$trip_dir" rotate
  require_publish_guards "$trip_dir" "$site_html"
  pub_dir="$(ensure_pub_clone "$trip_dir")"
  owner="$(gh api user --jq '.login')"; slug="$(slug_for "$trip_dir")"
  refuse_empty_repository "$pub_dir" "${owner}/${slug}" rotate "$trip_dir"
  require_publish_branch "$pub_dir" rotate
  # The site as it stands now, read before anything is written (see the function). lease receives its
  # tip, which the push below is bound to.
  require_current_site_record "$pub_dir" lease "${owner}/${slug}" "$trip_dir"
  # A page an earlier update or rotate committed but did not push is still in the reused clone,
  # under the key this rotation is about to revoke. Refuse rather than push it (see the function).
  refuse_unpushed_residue "$pub_dir"
  # THE NEW KEY AGAINST THE LIVE SITE (#1820, decision 3). A new passphrase that already opens the page the site
  # serves now revokes nothing, whatever .passphrase holds — the store test above sees only the key of record, and a
  # stale one lets the live key through. Nothing is asked of the retiring key: rotate is the route for a lost key and
  # for a plaintext site. base receives the page the rotation's commit replaces, for the pending-rotation marker, which
  # records the lease too: the commit this rotation's push would replace.
  local base
  base="$(git -C "$pub_dir" rev-parse --verify -q "$lease:index.html" 2>/dev/null)" || base=""
  [ -n "$base" ] \
    || die "rotate refused — could not establish whether the new passphrase opens the page the site serves now (the page could not be read from $pub_dir). Nothing was changed: $pf is exactly as it was. Re-run rotate when it can."
  case "$(_key_opens_live_page "$pub_dir" "$lease" "$newp")" in
    opens)
      die "rotate refused — the new passphrase already opens the page the site serves now (${owner}/${slug} at $(git -C "$pub_dir" rev-parse --short "$lease")), so this rotation would revoke nothing. Nothing was changed: $pf is exactly as it was." ;;
    does-not-open|not-encrypted) ;;
    *)
      die "rotate refused — could not establish whether the new passphrase opens the page the site serves now (the page could not be read from $pub_dir, or StatiCrypt could not be run). Nothing was changed: $pf is exactly as it was. Re-run rotate when it can." ;;
  esac
  # The page this rotation serves (_rotate_choice): a confirmed new page, or the published page with a fresh notice, each
  # stamped with the record it leaves staged; the published page as built, unstamped, where it has no placeholders yet
  # (R-a); or the page the site serves now, read under the key of record (R-c). Every one is a page already published
  # or confirmed, so revoking a key never publishes a page nobody has confirmed.
  case "$_PUSH_KIND" in
    new|carry) _push_stage "$trip_dir" rotate; src="$_GATE_TMP/page.html" ;;
    as-published) src="$site_html" ;;
    *)
      oldp="$(unset STATICRYPT_PASSWORD; get_passphrase "$trip_dir" 2>/dev/null)" || oldp=""
      { git -C "$pub_dir" show "$lease:index.html" > "$_GATE_TMP/live.html" 2>/dev/null \
          && _live_page_plaintext "$_GATE_TMP/live.html" "$oldp" "$_GATE_TMP/live-page.html"; } \
        || die "rotate held — the page the site serves could not be read under the key of record ($pf does not open it, or StatiCrypt could not run), and rotate carries that page under the new key rather than publish a page nobody has confirmed. Nothing was changed: $pf is exactly as it was. To revoke access anyway, take the site down with  $(basename "$0") unpublish $trip_dir"
      src="$_GATE_TMP/live-page.html" ;;
  esac
  # The new key is handed down explicitly, so the environment is never read for it
  # (GHSA-gmm2-v7rr-jq7r) — a set STATICRYPT_PASSWORD can no longer take a rotation's place.
  encrypt_verify_commit "$pub_dir" "$src" "$newp" rotate mine
  # Checked here, before the key is recorded, because the push below is leased and a leased push forces:
  # another command moving this clone between the read above and this commit must stop this run, not
  # rewind the site.
  git -C "$pub_dir" merge-base --is-ancestor "$lease" "$mine" \
    || die "rotate refused — this run's commit does not descend from the site's current tip: another command moved $pub_dir while this run was under way. Nothing was pushed, and $pf is exactly as it was. Remove $pub_dir (it is cloned again from the published site, so nothing is lost) and re-run rotate."
  # THE COMMIT POINT: the new ciphertext is committed and not yet pushed. Recording the key here,
  # and not after the push, means no reachable state sends a later update back to the revoked
  # key — every abort before this line left .passphrase untouched, and a push that fails after it
  # leaves .passphrase naming the key the next update converges the site onto. The order here is the key, then the
  # pending-rotation marker, which records the file that write produced and the page and commit this rotation
  # replaces, then one flush of the directories holding them (review CD-4): each failure is then worded by the state
  # it leaves.
  write_passphrase_file "$pf" "$newp" defer-dir-flush
  _record_pending_rotation "$trip_dir" "$base" "$lease" \
    || die "rotate: the new passphrase is recorded in $pf, but the record that lets update finish this rotation could not be written beside it. Nothing was pushed, and the site is still under the previous passphrase. Remove $pub_dir (it is cloned again from the published site) and run rotate again; it sets and announces a new passphrase."
  local kdir
  kdir="$(dirname "$(resolve_key_path "$pf")")"
  { _flush_path "$kdir" && { [ "$kdir" = "$trip_dir" ] || _flush_path "$trip_dir"; }; } \
    || die "rotate: the new passphrase is recorded in $pf and the record that lets update finish this rotation is written beside it, but the directory holding them could not be flushed to disk, so a crash could still undo them. Nothing was pushed, and the site is still under the previous passphrase. Run update to finish the rotation: it publishes under the passphrase now recorded."
  # From here the push may land, so a staged record stays whatever follows: update finishes it, or it holds (row 12).
  _GATE_TWIN=""
  info "New passphrase recorded in the trip's .passphrase. Pushing — if the push fails, the message that follows says how to finish the rotation; until it succeeds, the previous passphrase may still open the site."
  if ! push_trip_site "$pub_dir" "$mine" rotate "$lease"; then
    local stg=""
    case "$_PUSH_KIND" in
      new|carry) stg=" $(_push_staged_note "$trip_dir" 'the update that finishes the rotation')" ;;
    esac
    die "rotate: the push to the per-trip repository failed — the site changed after this run read it, or the network did — and it may still have reached the site: a connection dropped after the server accepted a push reports failure here too. $pf already holds the new passphrase, recorded before the push.$stg Run update to finish the rotation: it re-reads the site first, and converges on whatever reached it under that passphrase. Until it succeeds, the previous passphrase may still open the site."
  fi
  _preview_record_closed "$trip_dir" "$pub_dir" "$lease" "$mine" rotate
  _clear_pending_rotation "$trip_dir"
  case "$_PUSH_KIND" in new|carry) _push_record "$trip_dir" rotate ;; esac
  ok "Updated: https://${owner}.github.io/${slug}/  (changes appear behind the passphrase prompt)"
  warn "Passphrase ROTATED — anyone you previously shared the site with must re-receive the new one. Earlier versions stay in the per-trip repository's history, readable to anyone holding an old passphrase; to withdraw them, unpublish (which deletes the repository) and publish again."
  warn_if_environment_differs "$newp"
  announce_passphrase_file "New passphrase" "$pf"
  printf '\n'
}

# ─────────────────────────────────────────────────────────────────────────────
# preview — host the open proposed change, encrypted under the trip's own passphrase, at preview/<N>/ in the
# per-trip repository (design § 2.7), or with --remove take every hosted preview down. Not reached from main()
# yet: it is built and graded here, and becomes a command when the gate is wired into the push path.
#
# Its own conditions are read before the clone, in this order, and the first that holds decides:
#   P7  the gate's answer is undetermined (rows 12, 12a and 11): held, cause named. First, because a state the gate
#       cannot read cannot be placed in any later row — a malformed declaration is itself a row-12 cause.
#   P4  no approvers declared: refused; the organizer is the only approver.
#   —   a rotation pending: refused. Before P2, because P2 can push, and a push would move the tip the rotation
#       record binds.
#   P2  the working itinerary is the published one (rows 1–3): any preview at the clone's tip is removed, then
#       refused, as nothing is proposed.
#   P3  the (itinerary, page) pair not confirmed: held on page.confirm. Before proposal.open, so it writes nothing.
# Then proposal.open (idempotent: the same content is the same proposal) names N, and the push path runs: the
# repository must exist and hold a site (P5); its root page at the recorded tip must carry StatiCrypt's payload,
# read before any key (P6); the key must open the page at the fetched tip, with no pending-rotation exception (P6).
# The commit may differ from its parent and from the fetched tip under preview/ only, with the root page's blob
# unchanged, read from the two trees before the push. Every refusal after the commit takes it back first.
# It calls no gate that refuses a pending change, stages and writes no published record, and writes no approval
# and no page confirmation. Its writes are the proposal register's entry, the preview record and the push.
# ─────────────────────────────────────────────────────────────────────────────
_PREVIEW_TMP=""
_preview_refuse_pending_rotation() { # <trip_dir>
  local f
  f="$(pending_rotation_path "$1")"
  if [ -e "$f" ] || [ -L "$f" ]; then
    die "preview refused — a rotation of this trip's passphrase has not finished: $f records it, and binds the site's current tip, which a preview push would move. Nothing was written, committed or pushed. Run update to finish the rotation first; it publishes under the passphrase now recorded."
  fi
  return 0
}

# A refusal after this run's commit: the commit is taken back first, and the message says whether it was.
_preview_refuse() { # <pub_dir> <this run's own commit> <message>
  if discard_own_commit "$1" "$2"; then
    die "$3 This run took its own commit back out of $1."
  fi
  die "$3 This run could not confirm its own commit in $1 and take it back — another command may have committed on top of it. Remove $1 (it is cloned again from the published site) before re-running preview."
}

# The push half every preview push shares: fetch, the rewind and descent checks, the tree assertion, and for a
# host push the key check and the key of record; then the leased push. Sets _PREVIEW_LEASE to the tip it bound.
_PREVIEW_LEASE=""
_preview_push() { # <trip_dir> <pub_dir> <owner/slug> <prior> <own> <host | remove> <own preview path | -> <passphrase | ->
  local lease why kv tip src
  _PREVIEW_LEASE=""
  if ! git -C "$2" fetch --quiet origin main; then
    [ "$8" = - ] || require_key_of_record "$1" "$8" "$2" "$5"
    refuse_emptied_repository "$2" "$3" preview "$1" "$5"
    _preview_refuse "$2" "$5" "preview: could not fetch the site's current state into $2, so its push could not be bound to it. Nothing was pushed; re-run preview when the site can be reached."
  fi
  lease="$(git -C "$2" rev-parse --verify -q refs/remotes/origin/main)" \
    || _preview_refuse "$2" "$5" "preview: could not read the record of the remote in $2 (refs/remotes/origin/main), so its push could not be bound to what its checks read. Nothing was pushed."
  if ! git -C "$2" merge-base --is-ancestor "$4" "$lease"; then
    git -C "$2" update-ref refs/remotes/origin/main "$4" "$lease"
    _preview_refuse "$2" "$5" "preview refused — the site's history was rewound after $2 last recorded it (pages withdrawn from another machine, say), and pushing now would publish them again. Nothing was pushed. Remove $2 (it is cloned again from the published site) and re-run preview."
  fi
  git -C "$2" merge-base --is-ancestor "$lease" "$5" \
    || _preview_refuse "$2" "$5" "preview: this run's commit does not descend from the site's current tip, so its push could not be a fast-forward — another command or machine moved the site. Nothing was pushed by this run. Remove $2 (it is cloned again from the published site, so nothing is lost) and re-run preview."
  why="$(_preview_tree_holds "$2" "$lease" "$5" "$6" "$7")" \
    || _preview_refuse "$2" "$5" "preview refused — this run's commit $why, and a preview push may change nothing but paths under preview/ and must leave the root page as the site serves it. Nothing was pushed."
  if [ "$6" = host ]; then
    if [ -n "${STATICRYPT_PASSWORD:-}" ]; then src="STATICRYPT_PASSWORD"; else src="$1/.passphrase"; fi
    tip="$(git -C "$2" rev-parse --short "$lease" 2>/dev/null)" || tip="$lease"
    kv="$(_key_opens_live_page "$2" "$lease" "$8")"
    case "$kv" in
      opens) ;;
      does-not-open)
        _preview_refuse "$2" "$5" "preview refused — the key this run would encrypt under, from $src, does not open the page the site serves now ($3 at ${tip}), so a preview under it could be read by no one who holds the site's passphrase. Nothing was pushed. If you hold the passphrase that opens the site, put it in $1/.passphrase (or set STATICRYPT_PASSWORD to it) and re-run preview; if it is lost, run rotate, which sets a new passphrase and announces it." ;;
      not-encrypted)
        _preview_refuse "$2" "$5" "preview refused — the page the site serves now ($3 at ${tip}) is not encrypted, and a trip published in the clear gets no hosted preview. Nothing was pushed." ;;
      *)
        _preview_refuse "$2" "$5" "preview refused — could not establish whether the key this run would encrypt under opens the page the site serves now (the page could not be read from $2, or StatiCrypt could not be run). Nothing was pushed. Re-run preview when it can." ;;
    esac
    require_key_of_record "$1" "$8" "$2" "$5"
  fi
  if ! push_trip_site "$2" "$5" preview "$lease"; then
    [ "$8" = - ] || require_key_of_record "$1" "$8" "$2" "$5" "Its push reported failure, and it may still have reached the site. Remove $2 (it is cloned again from the published site) and re-run preview."
    _preview_refuse "$2" "$5" "preview: the push to the per-trip repository failed — the site changed after this run checked it, or the network did — and it may still have reached the site: a connection dropped after the server accepted a push reports failure here too."
  fi
  _PREVIEW_LEASE="$lease"
  return 0
}

# Take every preview at the clone's tip down in one "Remove preview" commit, pushed with the lease; record each
# change it removed with <cause>. A tip with no path under preview/ is left as it is: nothing committed or pushed.
_preview_take_down() { # <trip_dir> <closed | remove>
  local pub_dir owner slug prior mine=""
  pub_dir="$(ensure_pub_clone "$1")"
  owner="$(gh api user --jq '.login')"; slug="$(slug_for "$1")"
  refuse_empty_repository "$pub_dir" "${owner}/${slug}" preview "$1"
  require_publish_branch "$pub_dir" preview
  prior="$(git -C "$pub_dir" rev-parse --verify -q refs/remotes/origin/main)" \
    || die "preview: could not read the record of the remote in $pub_dir (refs/remotes/origin/main), so a rewind of the site could not be detected. Nothing was pushed. Remove $pub_dir (it is cloned again from the published site, so nothing is lost) and re-run preview."
  if ! preview_remove_commit "$pub_dir" preview mine; then
    info "No preview is hosted at the site's recorded tip in $pub_dir; nothing was removed, committed or pushed."
    return 0
  fi
  _preview_push "$1" "$pub_dir" "${owner}/${slug}" "$prior" "$mine" remove - -
  _preview_record_closed "$1" "$pub_dir" "$_PREVIEW_LEASE" "$mine" "$2"
  ok "Preview removed from https://${owner}.github.io/${slug}/ — the root page is unchanged. Earlier previews stay in the repository's history, readable to anyone holding the passphrase they were encrypted under."
  return 0
}

cmd_preview() { # <trip_dir> [--remove]
  local trip_dir="${1:?usage: preview <trip-dir> [--remove]}"; shift || true
  local remove=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --remove) remove=1 ;;
      *) die "unknown option for preview (not echoed, in case it holds a passphrase); try --remove. Nothing was changed." ;;
    esac
    shift
  done
  trip_dir="$(resolve_trip_dir "$trip_dir")"
  [ -d "$trip_dir" ] || die "no such trip dir$(trip_dir_where) — check the first argument after the command, which names the trip; it is not repeated here, in case a passphrase was typed in its place."
  _take_trip_lock "$trip_dir" preview
  require_passphrase_sources_agree "$trip_dir"
  preflight; resolve_noreply_identity
  if [ "$remove" = 1 ]; then
    _preview_refuse_pending_rotation "$trip_dir"
    _preview_take_down "$trip_dir" remove
    return 0
  fi

  local site_html v i p pc tok row why pair line x n key sd st since ch pubd ref cnt src code
  local pub_dir owner slug prior mine="" passphrase
  site_html="$(resolve_site_html "$trip_dir")"
  # The gate every push that carries a page runs (a staged record holds, then migration, then publish.check), under this command's lock.
  _gate_run "$trip_dir" preview
  v="$(itinerary_version_read "$trip_dir")"
  i="$(_iv_field "$v" itinerary)"; p="$(_iv_field "$v" page)"
  require_clean_build_sources "$trip_dir"

  pc="$_GATE_LINE"
  read -r tok row why <<< "$pc"
  case "$tok" in
    confirmed|unconfirmed|stale|none-pending) ;;
    *) die "preview held — the approval state of this trip reads as undetermined, cause: ${why:-no answer}. Whether a change is proposed is not known, so nothing was written, committed or pushed. Repair what that cause names, then run preview again." ;;
  esac
  [ "${#i}" -eq 64 ] && [ "${#p}" -eq 64 ] \
    || die "preview held — the approval state of this trip reads as undetermined, cause: keys. Nothing was written, committed or pushed."
  [ "$(_approval_policy "$trip_dir")" = declared ] \
    || die "preview refused — this trip declares no approvers, so the organizer is its only approver and a confirmed change publishes with update; there is no one to preview it for. Nothing was written, committed or pushed."
  _preview_refuse_pending_rotation "$trip_dir"
  case "$row" in
    1|2|3)
      _preview_take_down "$trip_dir" closed
      die "preview refused — nothing is proposed: the working itinerary is the version the site publishes, so there is no change to preview." ;;
  esac
  pair="$(pair_confirmation_read "$trip_dir")"
  case "$pair" in
    "pair $i $p "*) ;;
    *) die "preview held on page.confirm — the organizer has not confirmed that the page as built renders this itinerary version, and a preview is hosted only for a confirmed (itinerary, page) pair. Nothing was written, committed or pushed." ;;
  esac

  _PREVIEW_TMP="$(mktemp -d)" || die "preview: could not make a private temporary directory. Nothing was written, committed or pushed."
  trap 'rm -rf "$_PREVIEW_TMP"; _release_trip_lock' EXIT
  # proposal.open takes the per-trip lock in its own process; called here, in this one, it is the lock this
  # command already holds. Its answer goes through a file, because a command substitution is another process.
  proposal_open "$trip_dir" > "$_PREVIEW_TMP/proposal" \
    || die "preview held — the proposal register could not be opened for this change. Nothing was committed or pushed."
  line=""; IFS= read -r line < "$_PREVIEW_TMP/proposal" || :
  case "$line" in
    "proposal "*) read -r x n key x <<< "$line" ;;
    "undetermined "*) die "preview held — the proposal register reads as undetermined, cause: ${line#undetermined }. Nothing was committed or pushed." ;;
    *) die "preview held — the proposal register and the approval state disagree about whether a change is proposed (the register answered: ${line:-nothing}). Nothing was committed or pushed." ;;
  esac
  [ "$key" = "$i" ] \
    || die "preview held — the itinerary changed while this run was reading it. Nothing was committed or pushed; run preview again."

  pub_dir="$(ensure_pub_clone "$trip_dir")"
  owner="$(gh api user --jq '.login')"; slug="$(slug_for "$trip_dir")"
  refuse_empty_repository "$pub_dir" "${owner}/${slug}" preview "$trip_dir"
  require_publish_branch "$pub_dir" preview
  prior="$(git -C "$pub_dir" rev-parse --verify -q refs/remotes/origin/main)" \
    || die "preview: could not read the record of the remote in $pub_dir (refs/remotes/origin/main), so a rewind of the site could not be detected. Nothing was pushed. Remove $pub_dir (it is cloned again from the published site, so nothing is lost) and re-run preview."
  git -C "$pub_dir" show "$prior:index.html" > "$_PREVIEW_TMP/live.html" 2>/dev/null \
    || die "preview refused — the page the site serves could not be read from $pub_dir at its recorded tip, so whether it is encrypted is not known. Nothing was encrypted, committed or pushed, and no key was read. Remove $pub_dir (it is cloned again from the published site) and re-run preview."
  grep -q '"staticryptEncryptedMsgUniqueVariableName"' "$_PREVIEW_TMP/live.html" \
    || die "preview refused — the page the site serves is not encrypted (this site was published --plaintext), and a trip published in the clear gets no hosted preview: an unencrypted one would put a plan the group has not approved in public, and an encrypted one would need a passphrase the group was never given. Nothing was encrypted, committed or pushed, and no key was read. The group reviews the change from the change summary."
  require_key_for_update "$trip_dir"
  passphrase="$(get_passphrase "$trip_dir")"

  sd="$(stamp_data "$trip_dir" preview)"
  read -r x st since ch pubd ref cnt src code <<< "$sd"
  [ "$x" = stamp ] && [ "$st" = preview ] && [ "$ch" = "$n" ] && [ "$code" = "$(_carried_root "$trip_dir" "$i")" ] \
    || die "preview held — the engine stamp for this preview could not be read (${sd:-no answer}). Nothing was encrypted, committed or pushed."
  cp "$site_html" "$_PREVIEW_TMP/source.html" \
    || die "preview: could not copy the page into a private temporary directory. Nothing was encrypted, committed or pushed."
  [ "$(page_key_of "$_PREVIEW_TMP/source.html")" = "$p" ] \
    || die "preview held — the page was rebuilt while this run was reading it, so the pair it confirmed is not the page it would encrypt. Nothing was encrypted, committed or pushed; run preview again."
  stamp_page "$_PREVIEW_TMP/source.html" "$_PREVIEW_TMP/preview.html" "$st" "$since" "$ch" "$pubd" "$ref" "$cnt" "$src" "$code" \
    || die "preview: the page could not be stamped as a preview. Nothing was encrypted, committed or pushed."

  encrypt_verify_commit "$pub_dir" "$_PREVIEW_TMP/preview.html" "$passphrase" preview mine "preview/$n/index.html"
  _preview_push "$trip_dir" "$pub_dir" "${owner}/${slug}" "$prior" "$mine" host "preview/$n/index.html" "$passphrase"
  _preview_record_closed "$trip_dir" "$pub_dir" "$_PREVIEW_LEASE" "$mine" replaced
  preview_record_hosted "$trip_dir" "$n" "$i" "$p" "$mine" \
    || warn "the preview is hosted, but the local preview record could not be written, so it does not read this preview as hosted."
  rm -rf "$_PREVIEW_TMP"; _PREVIEW_TMP=""
  trap '_release_trip_lock' EXIT
  ok "Preview of proposed change $n: https://${owner}.github.io/${slug}/preview/${n}/  (behind the site's passphrase; not approved, not published)"
}

# ─────────────────────────────────────────────────────────────────────────────
# Portable date helpers (BSD/macOS first, then GNU/Linux). Echo empty on failure.
# ─────────────────────────────────────────────────────────────────────────────
# mtime epoch, or empty. The two stat dialects do not merely differ, they COLLIDE: BSD
# stat spells mtime `-f %m`, while on GNU coreutils `-f` is --file-system, so
# `stat -f %m FILE` there reports the FILESYSTEM for FILE, fails only on the bogus `%m`
# operand, and still writes to stdout — a bare `||` chain then concatenates that output
# with the fallback and returns something no arithmetic test can compare. Both forms are
# tried, and a result is accepted only when it is a bare integer.
#
# This surfaced through the freshness gate (#123): the gate read a non-comparable epoch,
# `_is_stale` errored rather than fired, and a stale model published on Linux while
# passing on macOS. The pre-existing I1 case asserted only that the output was NON-EMPTY,
# which filesystem noise satisfies, so it never caught it — see I1b.
_epoch_of_file() { # <file> -> mtime epoch on stdout, or nothing
  local e
  e="$(stat -f %m "$1" 2>/dev/null | awk 'NR == 1')"
  case "$e" in ''|*[!0-9]*) e="$(stat -c %Y "$1" 2>/dev/null | awk 'NR == 1')" ;; esac
  case "$e" in ''|*[!0-9]*) return 0 ;; esac
  printf '%s' "$e"
}
_epoch_of_iso()  { date -j -u -f '%Y-%m-%dT%H:%M:%SZ' "$1" +%s 2>/dev/null || date -u -d "$1" +%s 2>/dev/null || true; }
# Now, in the same ISO-8601 UTC shape _epoch_of_iso parses back. One spelling that
# is identical on BSD and GNU date, so it does not join the dialect split above.
_iso_now()       { date -u +%Y-%m-%dT%H:%M:%SZ; }
_ymd_of_epoch()  { # <epoch> -> YYYY-MM-DD, or '-' when empty
  [ -n "${1:-}" ] || { printf '%s' '-'; return; }
  date -r "$1" +%Y-%m-%d 2>/dev/null || date -d "@$1" +%Y-%m-%d 2>/dev/null || printf '%s' '-'
}
# Orders two epochs: true when the first is strictly later. The guard's freshness gates read it (a
# profile, a person record or a render newer than the traveller model); list no longer does, since its
# build-to-published relation compares content rather than clocks (#2157).
_is_stale() { [ -n "${1:-}" ] && [ -n "${2:-}" ] && [ "$1" -gt "$2" ]; }

# THE RELATION build-to-published (#2157; ADR-035 § 1), one cell per trip: whether the page as last pushed
# is the newest local build, by content. Its declaration is skills/trip-publish/SKILL.md § list, and its
# registration reference/channel-and-engagement-model.md § 2. The derived side is the digest every push
# records in .published-itinerary (D-3), so no publish verb gains a write; the source side is
# newest_site_html, the render a push takes. The verdict is the first row that holds:
#   1  a staged twin .published-itinerary.next is present — a push's record is outstanding, and the record
#      may lag the page (F14 of the review: checked first, so a first publish whose record is still staged
#      is not reported as one never pushed)
#   2  the record is absent — no push recorded on this machine (a site published before the record
#      existed reads this until its next push)
#   3  the record is present and unusable
#   4  no local render
#   5  the render cannot be projected — no perl, an unreadable render, a projection that failed
#   6  the digests are equal: CURRENT
#   7  a legacy (pre-#719 CRC) record that differs reads UNDETERMINED, never BEHIND: that record was taken
#      under a projection that has since moved, so a difference proves nothing about the plan
#   8  a record that differs and names another reading than this engine's (#2286) reads UNDETERMINED, never
#      BEHIND, save where the render reads the same under both readings (_reading_agrees): the difference
#      may be the reading's and not the plan's, until the next push records one under this reading
#   9  otherwise BEHIND, naming the render
# Rows 1 to 5, 7 and 8 are UNDETERMINED, each naming the operand it could not read; a state no row names
# cannot arise, because row 9 is reached only with both tokens read. It reads only: _baseline_record, the
# staged twin's presence, newest_site_html, the two digests and the record's reading, and no gh. No
# publish verb calls it, and nothing may branch on it (reference/trip-resolution.md § Resolving a trip,
# G8: report-only). Blind spots, declared in the SKILL:
# a push from another machine; a takedown, since unpublish leaves the record; text outside the projection
# (the coordination band, the declaration block, and text a browser shows that the digest still drops, as
# the comment above strip_to_itinerary_text states).
build_to_published() { # <trip_dir> -> one cell
  local trip_dir="$1" bp_nx bp_twin=0 bp_rec bp_site bp_rel bp_dg bp_rr
  bp_nx="$(staged_record_path "$trip_dir")"
  if [ -e "$bp_nx" ] || [ -L "$bp_nx" ]; then bp_twin=1; fi
  if [ "$bp_twin" -eq 1 ]; then
    printf "UNDETERMINED: a push's record is outstanding"; return 0
  fi
  # A record in this version's shape names the page it published (page=): CURRENT where the newest build is that page.
  case "$(published_record_read "$trip_dir")" in
    recorded\ *)
      read -r _ _ bp_rec _ <<< "$(published_record_read "$trip_dir")"
      bp_site="$(newest_site_html "$trip_dir")"
      if [ -z "$bp_site" ]; then printf 'UNDETERMINED: no local render'; return 0; fi
      bp_rel="${bp_site#"$trip_dir"/}"
      bp_dg="$(page_key_of "$bp_site" 2>/dev/null)" || bp_dg=""
      if [ -z "$bp_dg" ]; then printf 'UNDETERMINED: %s cannot be keyed' "$bp_rel"; return 0; fi
      if [ "$bp_dg" = "$bp_rec" ]; then printf 'CURRENT'; else printf 'BEHIND: %s' "$bp_rel"; fi
      return 0 ;;
  esac
  bp_rec="$(_baseline_record "$(published_itinerary_path "$trip_dir")")"
  case "$bp_rec" in
    absent) printf 'UNDETERMINED: no push recorded'; return 0 ;;
    unusable|'') printf 'UNDETERMINED: the push record cannot be read'; return 0 ;;
  esac
  bp_site="$(newest_site_html "$trip_dir")"
  if [ -z "$bp_site" ]; then
    printf 'UNDETERMINED: no local render'; return 0
  fi
  bp_rel="${bp_site#"$trip_dir"/}"
  if [ "${#bp_rec}" -ne 64 ]; then
    bp_dg="$(_legacy_itinerary_digest "$bp_site")"
  else
    bp_dg="$(itinerary_digest "$bp_site")"
  fi
  if [ -z "$bp_dg" ]; then
    printf 'UNDETERMINED: %s cannot be projected' "$bp_rel"; return 0
  fi
  if [ "$bp_dg" = "$bp_rec" ]; then
    printf 'CURRENT'; return 0
  fi
  if [ "${#bp_rec}" -ne 64 ]; then
    printf 'UNDETERMINED: the push record predates the current digest; the next push records one'; return 0
  fi
  bp_rr="$(_record_reading "$(published_itinerary_path "$trip_dir")")"
  if [ "$bp_rr" != "$_ITINERARY_READING" ] && ! _reading_agrees "$bp_site" "$bp_rr"; then
    printf 'UNDETERMINED: the push record was taken under another reading of the page; the next push records one'; return 0
  fi
  printf 'BEHIND: %s' "$bp_rel"
  return 0
}

# ─────────────────────────────────────────────────────────────────────────────
# list — read-only inventory of every trip under ./trips/. Never writes/encrypts/pushes.
# ─────────────────────────────────────────────────────────────────────────────
cmd_list() { # (no args, beyond the shared --data-root seam main strips)
  [ -z "${1:-}" ] || die "list takes no arguments beyond --data-root — run it from the repo root, or pass --data-root <dir>; it scans <root>/trips/."
  # THE SCAN ROOT, and why the default is still the working directory. Without
  # --data-root this scans ./trips/ exactly as it always has, and dies loudly from a
  # directory that has none. It deliberately does NOT fall back to the engine root: the
  # engine ships trips/README.md tracked, so an engine-rooted scan finds a directory that
  # exists, lists zero trips, and reports that there are none — a clean, confident, wrong
  # answer, and a worse outcome than the die. A caller that knows the operator data home
  # passes it; a caller that does not is told where to stand.
  local _lroot="."
  [ "$_GUARD_DATA_ROOT_EXPLICIT" = "1" ] && _lroot="$_GUARD_DATA_ROOT"
  # Local first: scanning <root>/trips/ needs no GitHub. Only the publish-state columns do.
  [ -d "$_lroot/trips" ] || die "no trips/ directory under $_lroot — trips/ ships with the repo, so this is probably not the repo root. cd there and re-run, or pass --data-root <dir>."
  # Publish state (STATUS/PUBLISHED) needs gh; the local inventory and BUILD-TO-PUBLISHED do not.
  # Degrade instead of dying, so list still works on a fresh clone with no gh.
  local owner="" online=0
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    owner="$(gh api user --jq '.login' 2>/dev/null || true)"
    [ -n "$owner" ] && online=1
  fi
  [ "$online" = "1" ] || warn "gh unavailable or not authenticated — showing local trips only. STATUS and PUBLISHED need: gh auth login. BUILD-TO-PUBLISHED needs no network."

  printf '\n\033[1m%-22s %-24s %-14s %-12s %-12s %s\033[0m\n' \
    "TRIP" "REPO" "STATUS" "PUBLISHED" "EDITED" "BUILD-TO-PUBLISHED"
  local any=0 trip_dir base slug site edited_epoch pub_iso pub_epoch status
  for trip_dir in "$_lroot"/trips/*/; do
    [ -d "$trip_dir" ] || continue
    trip_dir="${trip_dir%/}"; base="$(basename "$trip_dir")"; any=1
    slug="$(slug_for "$trip_dir" 2>/dev/null || printf '?')"
    site="$(newest_site_html "$trip_dir")"
    edited_epoch=""; [ -n "$site" ] && edited_epoch="$(_epoch_of_file "$site")"
    status="-"; pub_epoch=""
    if [ "$online" = "1" ]; then
      if gh repo view "$owner/$slug" >/dev/null 2>&1; then
        status="live"
        # The newest commit that touched the root page: a preview push moves the repository's tip, never the site.
        pub_iso="$(gh api "repos/$owner/$slug/commits?path=index.html&per_page=1" --jq '.[0].commit.committer.date' 2>/dev/null || true)"
        pub_epoch="$(_epoch_of_iso "$pub_iso")"
      else
        status="not published"
      fi
    fi
    # The last column is the build-to-published relation, read locally and computed for every trip,
    # online or not (see build_to_published).
    printf '%-22s %-24s %-14s %-12s %-12s %s\n' \
      "$base" "$slug" "$status" "$(_ymd_of_epoch "$pub_epoch")" "$(_ymd_of_epoch "$edited_epoch")" "$(build_to_published "$trip_dir")"
    # The page built before this version has no place for the approval notice, so every push holds until it is rebuilt.
    case "$(migration_read "$trip_dir" 2>/dev/null)" in
      *"site needed"*) printf '  ↳ needs /trip site — its page was built before this version; rebuild it, then confirm the rebuilt page at a terminal\n' ;;
    esac
  done
  [ "$any" = "1" ] || info "No trips under $_lroot/trips/ — see trips/README.md to start one."
  [ "$any" != "1" ] || printf '%s\n' "build-to-published: the page as last pushed against the newest local build, compared by content; evaluated here, outside trip.freshness; report-only."
  printf '\n'
}

# ─────────────────────────────────────────────────────────────────────────────
# unpublish — take a published site down. Default DELETES the repo (IRREVERSIBLE);
# --disable-pages-only keeps the repo and just takes the site offline (reversible).
# Idempotent: a no-op (success) when the repo is already gone.
# ─────────────────────────────────────────────────────────────────────────────
cmd_unpublish() { # <trip_dir> [--disable-pages-only] [--yes]
  local trip_dir="${1:?usage: unpublish <trip-dir> [--disable-pages-only] [--yes]}"; shift || true
  local disable_only=0 assume_yes=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --disable-pages-only) disable_only=1 ;;
      --yes|-y)             assume_yes=1 ;;
      *) die "unknown option for unpublish (not echoed, in case it holds a passphrase); try --disable-pages-only or --yes" ;;
    esac
    shift
  done
  trip_dir="$(resolve_trip_dir "$trip_dir")"
  [ -d "$trip_dir" ] || die "no such trip dir$(trip_dir_where) — check the first argument after the command, which names the trip; it is not repeated here, in case a passphrase was typed in its place."
  _take_trip_lock "$trip_dir" unpublish
  preflight_ro
  local owner slug ans
  owner="$(gh api user --jq '.login')" || die "could not read GitHub user."
  slug="$(slug_for "$trip_dir")"

  # Idempotent: nothing to take down where the host says the repo is not there (#2212). Only a 404 says
  # that; a lookup that gets no answer it can read is not an absent repository, and reading it as one told
  # the operator a site was gone while it was still served. The absent line is kept byte-identical:
  # /trip-decommission's Defence 3 keys on it.
  local seen
  seen="$(_host_answer "repos/$owner/$slug")"
  case "$seen" in
    absent)  ok "unpublish: $owner/$slug does not exist — nothing to take down (no-op)."; return 0 ;;
    present) ;;
    *)       die "unpublish: could not ask GitHub whether $owner/$slug exists — the lookup got no answer it could read (a dropped connection, an outage, a rate limit, or a token that may not read the repository). Nothing was taken down, and the site may still be served at https://$owner.github.io/$slug/. Check  gh auth status  and re-run the same unpublish command when GitHub can be reached." ;;
  esac

  if [ "$disable_only" = "1" ]; then
    local del_out pages
    info "Disabling GitHub Pages for $owner/$slug (repo kept)…"
    if del_out="$(gh api -X DELETE "repos/$owner/$slug/pages" 2>&1)"; then
      ok "Pages disabled — https://$owner.github.io/$slug/ is now offline. Repo $owner/$slug retained."
    else
      # A DELETE that failed is settled by reading the Pages site back, as enable_pages settles its own
      # failure: what the operator asked is whether the site is still served, and only a 404 says it is not.
      pages="$(_host_answer "repos/$owner/$slug/pages")"
      case "$pages" in
        absent) ok "Pages was already disabled for $owner/$slug — nothing to do. Repo $owner/$slug retained." ;;
        present)
          warn "GitHub refused to disable Pages for $owner/$slug:"; sed 's/^/    /' <<<"$del_out" >&2
          die "unpublish: the takedown did not happen — GitHub refused to disable Pages for $owner/$slug, and the repository still has a Pages site, so https://$owner.github.io/$slug/ is still served. The refusal is above. Check that your token may change this repository's settings ( gh auth status ), then re-run  unpublish --disable-pages-only , or disable Pages in the repository's Settings → Pages." ;;
        *)
          warn "The call that disables Pages for $owner/$slug failed:"; sed 's/^/    /' <<<"$del_out" >&2
          die "unpublish: the takedown may not have happened — the call that disables Pages for $owner/$slug failed, and GitHub could not be asked afterwards whether a Pages site remains, so https://$owner.github.io/$slug/ may still be served. Re-run  unpublish --disable-pages-only  when GitHub can be reached; it reads the site back before it says anything." ;;
      esac
    fi
    warn "To restore: re-enable Pages in the repo Settings → Pages (branch main / root)."
    warn "The repo name '$slug' is still public, and content may persist in third-party caches/clones."
    return 0
  fi

  # Default: delete the whole public repo (IRREVERSIBLE). Requires the delete_repo OAuth scope.
  # Here-string, not a pipeline: `grep -q` exits on first match, which under the `pipefail`
  # set at the top of this file can promote the writer's SIGPIPE death to the pipeline's
  # status and refuse a token that DOES carry the scope. The failure is safe — it aborts
  # rather than deleting — but it is a refusal the operator cannot act on, since the remedy
  # it prints has already been applied. A failing `gh` still reaches the same branch: the
  # substitution yields its diagnostic, the scope is absent from it, and grep returns 1.
  if ! grep -q 'delete_repo' <<<"$(gh auth status 2>&1)"; then
    warn "Deleting a repo needs the 'delete_repo' OAuth scope, which isn't present on your gh token."
    warn "Grant it once with:   gh auth refresh -h github.com -s delete_repo"
    die "unpublish aborted — missing delete_repo scope (or use --disable-pages-only to keep the repo)."
  fi
  if [ "$assume_yes" != "1" ]; then
    if [ -t 0 ]; then
      printf '  This DELETES the public repo %s/%s and its live site — \033[1mIRREVERSIBLE\033[0m.\n' "$owner" "$slug"
      printf '  Type the repo name (%s) to confirm: ' "$slug"; read -r ans
      [ "${ans:-}" = "$slug" ] || die "aborted — confirmation did not match '$slug'."
    else
      die "refusing a non-interactive delete without --yes. Re-run with --yes to confirm deleting $owner/$slug."
    fi
  fi
  info "Deleting $owner/${slug}…"
  gh repo delete "$owner/$slug" --yes >/dev/null 2>&1 \
    || die "delete failed — check the delete_repo scope and that you own $owner/$slug."
  # Every hosted preview went with the repository; the local preview record says so.
  _preview_record_unpublished "$trip_dir"
  # The local mirror now points at a deleted repo; remove it so a later publish starts clean.
  rm -rf "$trip_dir/.publish" 2>/dev/null || true
  ok "Deleted $owner/$slug — the site and its public repo name are gone."
  warn "Content may persist in third-party caches/clones even after takedown."
}

# ─────────────────────────────────────────────────────────────────────────────
# Dispatch
# ─────────────────────────────────────────────────────────────────────────────
usage() {
  # Print the header comment block (line 3 → the line before 'set -'), stripped of '# '.
  sed -n '3,/^set -/p' "$0" | sed '/^set -/d; s/^# \{0,1\}//'
  exit "${1:-0}"
}

# --data-root is parsed HERE, once, for every subcommand, and it sits AFTER the
# subcommand in an invocation rather than before it. Both are forced by the grant
# surface: a verb's `allowed-tools` entry names `.../publish-trip-site.sh <sub>:*`, so
# the subcommand has to be the first word after the path or the invocation is not the
# one that was granted. Parsing centrally is what lets every arm that can reach the
# person-store walk honour the same seam without several parsers to drift apart.
#
# IT LIVES OUTSIDE main() DELIBERATELY. main()'s `case` is the dispatch table, and
# test-command-taxonomy.sh's staleness sentinel reads the first `case` inside main() as
# that table; a second one in there makes the real arms unreadable and the sentinel
# fires — correctly — on a surface it can no longer see. Measured, by putting it there
# first and watching E4 go red.
_GUARD_ARGV=()
parse_data_root() {  # <args…>  -> _GUARD_ARGV holds the args with --data-root removed
  _GUARD_ARGV=()
  while [ $# -gt 0 ]; do
    if [ "$1" = "--data-root" ]; then
      [ $# -ge 2 ] || die "--data-root needs a path (the directory holding trips/, people/ and groups/)."
      _GUARD_DATA_ROOT="$2"; _GUARD_DATA_ROOT_EXPLICIT=1; shift 2
    elif [ "${1#--data-root=}" != "$1" ]; then
      _GUARD_DATA_ROOT="${1#--data-root=}"; _GUARD_DATA_ROOT_EXPLICIT=1; shift
    else
      _GUARD_ARGV+=("$1"); shift
    fi
  done
  [ "$_GUARD_DATA_ROOT_EXPLICIT" = "1" ] || return 0
  # Validated once, loudly, at the seam - never silently fallen back from. A --data-root
  # that does not resolve is an operator error with a remedy; silently reverting to the
  # engine root would turn it into a record-free skeleton read, which is the failure
  # this seam exists to remove.
  [ -n "$_GUARD_DATA_ROOT" ] || die "--data-root was given an empty path."
  [ -d "$_GUARD_DATA_ROOT" ] && [ -r "$_GUARD_DATA_ROOT" ] \
    || die "--data-root is not a readable directory: $_GUARD_DATA_ROOT"
  _GUARD_DATA_ROOT="$(cd "$_GUARD_DATA_ROOT" && pwd)"
}

# THE SAME SEAM, ROOTING THE <trip-dir> ARGUMENT. --data-root names the directory holding
# trips/, people/ and groups/, yet it used to root only the person store and list's scan:
# every arm taking a <trip-dir> still resolved a relative one against the working directory.
# After an install that directory is arbitrary — whatever project the session has open — so
# the invocation the verbs make, a relative trips/<slug> beside an explicit --data-root, died
# "no such trip dir" from anywhere but the data root itself. Where the working directory
# happened to hold a trip of the same name it was worse: the arm acted on THAT trip, a
# takedown reported a no-op for the wrong repo, and the person store came from the other home.
#
# Three rules, each load-bearing:
#   • A relative <trip-dir> is rooted at $_GUARD_DATA_ROOT ONLY when --data-root was given.
#     Without the flag it resolves against the working directory exactly as it always has —
#     never against the variable's engine-root DEFAULT, whose trips/ is a record-free skeleton
#     after install. That is cmd_list's rule for its scan root, applied to the trip argument.
#   • With the flag there is NO fallback to the working directory. A trip absent under the
#     data root is "no such trip dir", naming the data root it looked under — never the
#     argument itself, which may be a passphrase typed in the trip's place (trip_dir_where):
#     trying the working directory next would find a different trip of the same name, which
#     is the defect above.
#   • An absolute <trip-dir> is used as given.
#
# It mirrors validate-artifacts.sh, whose --scope dir <path> is relative to --data-root.
#
# It prints the path and cannot fail, so each caller keeps its own `[ -d ] || die`. The split
# is deliberate: a die inside a command substitution exits only the subshell, and a caller
# reached through `if` or `||` — the guard suite drives every arm that way — does not inherit
# errexit, so a resolver that died would hand its caller an empty path to carry on with.
# Where a <trip-dir> that is not a directory was looked for, for its refusal — never the argument
# itself. With the trip left out, the first argument after the command is whatever came next, a
# passphrase typed with its flag forgotten, say, and repeating it put that value on stderr, where a
# captured log or transcript keeps it (GHSA-gmm2-v7rr-jq7r). The data root, when --data-root named
# it, is the part an operator needs; the argument is theirs to re-read.
trip_dir_where() { # -> " under <data-root>/" when --data-root was given, else nothing
  [ "$_GUARD_DATA_ROOT_EXPLICIT" = "1" ] && printf ' under %s/' "$_GUARD_DATA_ROOT"
  return 0
}

resolve_trip_dir() {  # <trip-dir> -> the directory the arm operates on
  case "$1" in
    /*) printf '%s' "$1" ;;
    *)  if [ "$_GUARD_DATA_ROOT_EXPLICIT" = "1" ]; then
          printf '%s/%s' "$_GUARD_DATA_ROOT" "$1"
        else
          printf '%s' "$1"
        fi ;;
  esac
}

main() {
  local sub="${1:-}"; shift || true
  parse_data_root "$@"
  set -- ${_GUARD_ARGV[@]+"${_GUARD_ARGV[@]}"}
  case "$sub" in
    publish)     cmd_publish   "$@" ;;
    update)      cmd_update    "$@" ;;
    confirm)     cmd_confirm   "$@" ;;
    rotate)      cmd_rotate    "$@" ;;
    preview)     cmd_preview   "$@" ;;
    erasure-prepare) cmd_erasure_prepare "$@" ;;
    erasure-finish)  cmd_erasure_finish  "$@" ;;
    list|status) cmd_list      "$@" ;;
    unpublish)   cmd_unpublish "$@" ;;
    -h|--help|help|"") usage 0 ;;
    *) die "unknown subcommand — it is not repeated here, in case a passphrase was typed in its place (try: publish | update | confirm | rotate | preview | erasure-prepare | erasure-finish | list | unpublish)" ;;
  esac
}

# Run only when executed directly; sourcing (e.g. for tests) exposes functions without dispatch.
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
  main "$@"
fi
