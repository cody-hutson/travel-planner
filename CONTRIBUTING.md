# Contributing

Thanks for your interest in the travel-planner engine. It's a set of markdown agent
prompts driven by Claude Code — there's no build step and no application code.

## Contribution model

This is a personal, single-maintainer project. Write access is limited to invited
collaborators, and unsolicited external pull requests generally won't be merged. If
you'd like to contribute, open an issue to ask about collaborator access — it's granted
by invitation only.

## Ground rules

- **Commit with a GitHub no-reply email, not a personal one.** Turn on
  *Settings → Emails → Keep my email address private*, then set your repo identity to the
  `…@users.noreply.github.com` address (`git config user.email`);
  `scripts/check-identity-form.sh <address>` exits 0 for an address in that form. A CI gate
  (`.github/workflows/depersonalization.yml`) blocks personal email addresses and OS
  user-home paths from entering the repo — in the lines and the file paths a commit adds, in
  commit messages, and in commit author/committer identity. It reads every commit, not the net
  change, so a later commit that takes a value out does not clear it: rewrite the commit that
  holds it. An address in an example belongs on a reserved domain, such as `example.org`.
  Its check 4 refuses any commit whose author or committer
  address is outside the form, with one exception, the committer `noreply@github.com`, exactly,
  which the host writes on what it merges, on web-interface commits and on Dependabot's commits.
  Check 4 cannot see history before its first run, a commit that reaches neither a pull request nor a push to `main`, a
  committer set by hand to the host's address, a merge the host makes until it has landed, or
  whose address it is. Nor can it see a pull request that edits the rule it applies, a commit on
  a pushed branch, which is public before the gate reads it, an identity in a commit trailer
  such as `Co-authored-by`, which no check reads but check 3, for a private address alone,
  or the identity a commit's signing key is bound to, which only a verifier's own mapping supplies.
- **No personal data in examples.** The worked examples under `examples/` are sanitized and
  illustrative (fixture names, representative bookings). Keep your own trip data in your data
  folder — the one `~/.travel-planner/data-root` names (`reference/trip-resolution.md` § *Resolving a trip*) — and
  never in the engine's own `trips/`; it is never published.
- **Keep links valid.** A CI gate checks markdown links; broken local links fail the build.

## Making a change

1. Branch from `main`.
2. Make the change. If it changes agent behavior, exercise it in Claude Code and sanity-check the output.
3. Open a PR and fill in the template. Put any `Closes #N` **only** in the *Issue References* block at the bottom of the PR body (the auto-close parser is lexical).
4. CI must be green — the required status checks are listed in [SECURITY.md](SECURITY.md), *Branch Protection Posture*.

**Adding or renaming a workflow job** meets the required-check registration census, a step
of the `Workflow SAST (actionlint)` job that reads every workflow through a YAML parser on
each pull request into `main` and fails it unless each job declares whether it binds, with
exactly one `# gate-efficacy: posture=required` or `# gate-efficacy: posture=advisory` line
as the first line of the comment block directly above its key and at the key's indentation,
and unless each job claiming `required` reports a literal name (its `name:`, or its key
where it has none) that no other job reports, carries no job-level `if:`, needs only jobs
that also claim `required`, sits in a workflow that `pull_request` triggers with no
`paths:` or `paths-ignore:` filter, no `branches:` list without a literal `main` or with an
entry that opens with `!`, no `branches-ignore:` list that names `main` or carries a pattern,
and no `types:` list that leaves out `synchronize`, names each action on its `uses:` lines by
the full commit its release resolves to, with that release in a comment on the same line, and
is listed both in `CONTEXT_ORDER` in
`scripts/pin-required-checks.py` and in [SECURITY.md](SECURITY.md), *Branch Protection
Posture*. Once the change that adds a required job merges, the operator registers its
context with `scripts/pin-required-checks.py --register`. A renamed or retired job's old
context leaves the branch's required checks first, by
`scripts/pin-required-checks.py --deregister`, before the change that drops it can merge,
because that change's own head no longer reports it; a renamed job's new context is then
registered with `--register`.

### Locale posture of the guard suites

A suite's verdicts are not meant to depend on the locale your shell exports. Each suite either
exports `LC_ALL=C` at its top, or leaves the locale unpinned and sets `LC_ALL=C` only on the calls
that need byte semantics — and the unpinned ones differ in what they assert about the rest. When
you move between suites, read the row for the one you are running rather than carrying the last
one's habit across.

| Suite | Posture | When you run it |
|---|---|---|
| `scripts/test-corpus-hygiene.sh`, `scripts/test-adr-conformance.sh` | export `LC_ALL=C` at the top of the file | your shell's locale never reaches them |
| `scripts/test-artifact-schema.sh` | unpinned; `LC_ALL=C` on the individual calls that need byte semantics, and group `LC` sets each member's locale inside the arm that compares under it | Group `LC` asserts on every run that `va_type_ok`'s slug predicate and `ca_delta`'s range parse answer the same under C and under a UTF-8 locale the host lists, and fails the run if none loads. The rest of the suite reads your locale: its verdict set was measured identical under `LC_ALL=C` and a UTF-8 default when this row was written, and that is not asserted. On an awk that answers the same in every locale, the `ca_delta` half of group `LC` skips instead, and `CA10` grades the engine by name, running `ca_delta` under mawk and gawk. `WD7` and `CF7` assert that the word engine and the conversation reader answer the same under every locale group `LC` derives. |
| `scripts/test-command-taxonomy.sh` | unpinned; `LC_ALL=C` on the calls that need byte semantics, group `W`'s awk program and the command-order sort, and its locale arms set each member's locale inside the subshell that reads under it | Its edge trims read no locale: `trim` and group J's `rj_trimv` strip one fixed set, ASCII whitespace and U+00A0; its readers of a verb's frontmatter strip ASCII whitespace alone, so a frontmatter edge carrying U+00A0 is kept and reported, and the guided-entry carrier's two flag readers take `trim`'s set, because there the flag's presence is the defect, so a flag key led by U+00A0 is reported whichever way the runtime reads it. Arms `GQL`, `GJU` and `GQF` assert this on every run under C and under a UTF-8 locale the host lists, and fail the run if none loads. The rest of the suite reads your locale — every POSIX character class and bracket range it matches with, `collapse`, `lower`, the delimiter-row test and group J's class-row match among them, and every awk program and sort not pinned to C: its verdict set was measured identical under `LC_ALL=C` and a UTF-8 locale when this row was written, and that is not asserted. |
| `scripts/test-publish-guard.sh`, `scripts/test-trip-resolution-contract.sh` | unpinned; `LC_ALL=C` on the individual calls that need byte semantics | your shell's locale reaches everything except those calls |

A suite that reads differently with `LC_ALL=C` set than without it has a defect in the suite.
Report it against the suite rather than reading it as a failure of your change.

## Cutting a release

A release is a change like any other: it follows *Making a change* above, start to
finish. The one part worth writing down is where the CHANGELOG entry goes, because
the obvious alternatives to the release branch both fail — for different reasons, and
only one of them is about the gates.

**A commit pushed straight to `main` after the release merges is not gate-covered.**
The required checks are a *merge* gate, not a *branch* gate — see
[SECURITY.md](SECURITY.md), *Branch Protection Posture* — so a direct push does not
fail them; they are simply never required, and the result reads as a clean `main`
rather than as a bypass. That argument rules out the direct push, and only the direct
push. A follow-up pull request that carries the entry is gate-covered like any other
pull request, so this reason does not rule that one out — step 6 gives the reason that
does.

**The `## [X.Y.Z]` CHANGELOG entry is a release-branch artifact.** Write it on the
release branch so it lands through the release PR with everything else. The entry
carries no merge SHA and no tag, so nothing in it has to wait for the merge.

1. Branch from `main` — `release/<short-slug>`, with no version in the name. The
   version is claimed when the release merges, so a branch cut days earlier cannot hold
   one: a name that asserts a version goes stale on its way to the merge.
2. Do the work of the release on that branch.
   **A decision record's number is taken on `main` before the record is written under it.**
   Releases that each pick the next free `ADR-NNN` race as releases that each pick the next
   version do, and the race ends differently. A version lost to another release is restamped,
   as step 3 says, and nothing published has to change. A record number is never reused or
   renumbered once it is published, so a collision that reaches `main` cannot be repaired by
   renaming either record. A release that authors a decision record therefore takes the
   record's number first, in a pull request of its own that merges before the record's file is
   named: `reference/adr/README.md` § *Number declarations* states how a number is taken and
   what holds it.
3. Add the `## [X.Y.Z]` CHANGELOG entry **on the same branch**, at any point before the PR merges — including after step 4, when a draft PR is opened early and extended.
   **Date the entry the day you write it** — not the merge day, not the tag day: the entry is
   authored before the merge, so the merge date isn't knowable without guessing at a future one,
   and re-dating at merge time would put back the post-merge touch this section exists to remove.
   An entry's date can therefore be a day or two earlier than its tag; entries before `0.12.0`
   predate this rule.
   **The entry also says what moved in the size fence this release**, read from what
   `CH_EMIT=growth ./scripts/test-corpus-hygiene.sh` prints before the entry's prose is final,
   and the decision taken on it — a row re-pinned, and why, or a section relocating, with its
   issue filed and linked — or it says that nothing moved worth naming; at the release that
   seeds `reference/size-fence.md` every row is new, so nothing moved against an earlier fence,
   and the entry says so.
   **Stamp the version last.** Draft the entry's prose whenever it suits the work, but write
   the `## [X.Y.Z]` heading itself in the last commit before the merge, with the version
   checked unclaimed at that moment. Until the merge the entry is an ordinary branch
   artifact: if another release claims that version first, edit the heading and push again.
   Nothing is tagged yet, so nothing that would have to be undone has happened.
4. Open the release PR and fill in the template, per *Making a change* step 3.
5. Wait for CI, per *Making a change* step 4. The personal-data gate reads every
   commit the PR brings, its added lines, its message and its identities — so the
   CHANGELOG entry is covered by it only if the entry is in the PR.
6. Merge the PR. Tag `vX.Y.Z` on the resulting merge commit, locally and annotated (`git tag -a`),
   with its tagger in the same `…@users.noreply.github.com` form the ground rules require for
   commits: a tag takes its tagger from `user.email`, and check 4's exception for the host binds
   commits alone. Sign it with a key your verifier's mapping binds to that same no-reply address; no
   check here reads that mapping. Of the tag's identity, the check reads the tagger line only.
   Push it with `scripts/push-release-tag.sh vX.Y.Z` from a checkout at that commit, then publish the
   release from that tag. The pusher compares its release scripts with the tagged commit's, then
   runs `scripts/check-release-tag.sh`, and pushes the one tag, create-only, only when the check
   exits 0. The check reads the tag and its tree and refuses
   the tag unless its `CHANGELOG.md` carries `## [X.Y.Z]` as the newest version heading and its
   tagger is in the form; it changes nothing. The tag then carries its own changelog entry, which it
   does not if the entry lands afterwards. The tag is also the step that cannot be taken back —
   which is why every mutable part of this procedure, the branch name and the prose and the
   version heading alike, is ordered before it, and why the check runs before the push.
   That is why the path is a script, as the publish script's pre-push guard is: a tracked hook is a
   per-clone setting nothing records, and a host ruleset on tags runs no check.
   The host does hold one, `protect-version-tags` ([SECURITY.md](SECURITY.md)): it refuses deleting or
   force-pushing a `v*` tag, and complements the pusher rather than replacing it. Read it with
   `gh api repos/:owner/:repo/rulesets`, which names it, and `gh api repos/:owner/:repo/rulesets/<id>`,
   which lists its rules.
   **If the check refuses the tag (exit 1), nothing was pushed.** A `tagger:` refusal is mended on
   the same commit: set `user.email` to your no-reply address (`GIT_COMMITTER_EMAIL`, when set,
   overrides `user.email`: unset it, or give it the same address), delete the tag locally
   (`git tag -d vX.Y.Z`), and tag the same commit again with `git tag -a`. A `changelog:` refusal
   is not: delete the tag locally, land the missing or corrected heading through a pull request, and
   tag that pull request's merge commit instead. A version that moved after its heading was stamped is
   refused the same way: if another release claimed the version first and the heading was not
   restamped, the version this tag names is not the newest entry in its own tree.
   **If the pusher exits 2, nothing was evaluated, and nothing was pushed:** the check measured
   nothing, or the pusher stopped first, on a tag that names no commit or a copy that differs. Act on
   the cause it prints, then run the pusher again.
   **What this path cannot see:** a raw `git push` of the tag, a tag made on the host (a Release
   published on a new tag name, or one made in the web interface), and whether the tagged commit is
   on `main`. The same check runs over every existing tag on every push and pull request, in
   `scripts/test-corpus-hygiene.sh` group **G**. A tag pushed without its entry or its tagger turns
   that required check red until it is declared under *Why earlier tags look different* below — a
   pushed tag is not rewritten, so the declaration is the remedy left.
7. After the release, ratify any decision record it landed as `Proposed`: a pull request of its
   own into `main`. `reference/adr/README.md` § *Convention* states the practice and what the
   ratifying change sets, under *What an amendment may add*.

**The release PR body is a summary plus links, not a second copy of the work.**
Each stage of a release records its own detail durably, in a comment on that
stage's sub-task, so the body's job is to say what the release does and point at
those records. Write it when the PR opens and leave it that way: a later slice, a
remediation round or a re-review belongs where the rest of its stage's detail
already lives, or in a comment on the PR — not appended to the body. Appending
makes the body a moving target for whoever is reviewing it, and stores a second
copy of something that was never at risk of being lost. The only additions the body
takes after the PR opens are the sections that `.github/workflows/integration-note.yml`'s
two jobs ask for — an integration note and a conduct suite result — because those checks
read the body and nothing else; each is written as plain lines.

**Before a release merges, read the `conduct-suite` job's summary.** A `regrade: pending`
outcome is cleared by the regrade, after which the section names the fresh grade record; it
is never merged over.

**Nothing in a release is committed to `main` directly** — not the CHANGELOG, not
anything else. A direct push to `main` skips the pull-request requirement and every
required check in a single step; see [SECURITY.md](SECURITY.md), *Branch
Protection Posture*, for why that is possible and what it costs. The personal-data
gate also runs on pushes to `main`, so such a push is scanned and reported — but
after it has landed, not before.

### Why earlier tags look different

A reader comparing recent tags will find shapes this section does not describe. Both
came from the same cause: the `## [X.Y.Z]` entry was written *after* the release
merged, in a separate `chore` close-out pull request, rather than on the release
branch. What differed between them was only where the tag went.

- **`0.17.0` through `0.22.0` — tagged on the close-out merge.** The entry had landed by
  the time the tag was cut, so those tags do carry their own entry. The outcome this
  section wants was reached by a different route.
- **`0.24.0` through `0.31.0` — tagged on the release merge.** By then the release merge
  was where the version got claimed, but the entry was still written afterwards, so each
  of these tags points at a tree carrying no entry for its own version — the tree
  describes the release before it. That is the outcome step 6 exists to prevent, and it
  is why step 6's reason survives while the gate argument above was re-aimed.

`0.23.0` and `0.32.0` were cut the way this section describes. `0.32.0` executed it end
to end: the entry landed on the release branch shortly before the merge, the tag went on
the merge commit, and the entry in the tagged tree was what the published release used
as its body.

The branch name has the same root. A version chosen when the branch is cut is a guess; a
version claimed when the branch merges is a fact — which is why step 1 leaves the version
out of the name and step 3 stamps it last. Practice reached that answer first: no release
branch cut since `0.23.0` has carried a version in its name.

`0.9.0` through `0.11.0` and `0.34.0` also point at trees carrying no entry for their own
version. Each of the first group's entries first appears in the next release's tagged tree;
`0.34.0`, the first release cut after this section was written, was tagged on its release merge
before its entry landed. `0.1.0` predates the CHANGELOG itself.

`0.1.0` through `0.6.0`, `0.16.0` and `0.17.0` are lightweight tags, which carry no tagger at all.
A lightweight tag gains one only by being rewritten, so each stays declared, and `0.1.0` holds a row
for each limb it fails.

The fence below declares every tag that lacks what step 6 requires: its own entry, or a tagger in
the form, or a name the release check grades.
`scripts/check-release-tag.sh --all` grades every tag, and `scripts/test-corpus-hygiene.sh`
group **G** holds its failures against this declaration in both directions: a tag that fails
and is not declared here fails the suite, and so does a row naming a tag that no longer fails
for the reason given. The host refuses deleting or force-pushing a `v*` tag (step 6), but a clone's
own tags have no such guard, and a declaration must not outlive the failure it excepts. Two columns,
both required, whitespace-separated, as in
`reference/adr/README.md` § *Number declarations*: the tag, and one token naming the check's
limb and the reason it gives. A line whose first non-blank character is `#` is a comment.

```release-tag-declaration
# tag     limb:reason
v0.1.0    changelog:no-changelog
v0.1.0    tagger:no-tagger
v0.2.0    tagger:no-tagger
v0.3.0    tagger:no-tagger
v0.4.0    tagger:no-tagger
v0.5.0    tagger:no-tagger
v0.6.0    tagger:no-tagger
v0.9.0    changelog:no-entry
v0.9.1    changelog:no-entry
v0.10.0   changelog:no-entry
v0.11.0   changelog:no-entry
v0.16.0   tagger:no-tagger
v0.17.0   tagger:no-tagger
v0.24.0   changelog:no-entry
v0.25.0   changelog:no-entry
v0.26.0   changelog:no-entry
v0.27.0   changelog:no-entry
v0.28.0   changelog:no-entry
v0.29.0   changelog:no-entry
v0.30.0   changelog:no-entry
v0.31.0   changelog:no-entry
v0.34.0   changelog:no-entry
```

## Reporting security issues

Please report vulnerabilities privately — see [SECURITY.md](SECURITY.md). Do not open a public issue, PR, or discussion.
