# Security Policy

## Supported Versions

Only the latest commit on `main` is supported. Tagged releases are historical reference only — fixes ship to `main`.

## Reporting a Vulnerability

If you believe you have found a security vulnerability in this repository, please report it privately. **Do not open a public issue, PR, or discussion for security reports.**

- **Preferred:** [open a private security advisory](https://github.com/cody-hutson/travel-planner/security/advisories/new) (GitHub Private Vulnerability Reporting).
- **Email (alternate):** chutson.git@gmail.com — subject `[travel-planner security] <short description>`.
- **Include:** affected file(s) or commit, steps to reproduce, expected vs. actual behavior, and any proof-of-concept.

## Response Expectations

This is a personal project maintained by a single operator. Response targets are best-effort:

| Severity | Acknowledgement | Initial Response |
|----------|-----------------|------------------|
| Critical (RCE, credential exposure, data loss) | Within 1 business day | Within 3 business days |
| High (privilege escalation, secrets leakage) | Within 3 business days | Within 7 business days |
| Medium / Low | Within 7 business days | Best-effort |

You will receive an acknowledgement, an initial assessment, and a remediation plan or rationale for non-action.

## Scope

**In scope:**
- Agent prompts in `agents/` (markdown agent definitions consumed by Claude Code)
- Worked example artifacts in `examples/` (sanitized end-to-end trip walkthroughs)
- Reference architecture in `reference/` (site-layout spec and other design notes)
- Template files in `templates/` (trip-context templates)
- Scripts in `scripts/` — the publish script (StatiCrypt encryption, passphrase handling, the pre-push guards) and its test suites
- The map code in `assets/site-map/` — the pinned copy of MapLibre GL every trip site carries, checked against its recorded hash at each build, and the script that draws the maps
- The command surface in `skills/` — the `/trip-*` verbs, including the publish command's passphrase precondition
- Top-level governance: `CLAUDE.md`, `README.md`
- GitHub Actions workflows in `.github/workflows/`
- Repository configuration (Dependabot, branch settings, issue templates, PR template)

**Out of scope:**
- Operator-local configuration (`~/.gitconfig`, IDE plugins, OS settings)
- Travel data the operator creates locally that does NOT land in `examples/` (operator-managed; never committed)
- Third-party services referenced by agent prompts (Google Maps, Tabelog, Yelp, etc. — report to the upstream service)

## Defenses Currently in Place

| Control | Status |
|---------|--------|
| Dependabot vulnerability alerts | Enabled (auto on visibility flip to public) |
| Dependabot security updates (auto-PR) | Enabled |
| Dependabot version updates (scheduled) | See `.github/dependabot.yml` (github-actions ecosystem only — the repo has no package manifest; its one runtime dependency, StatiCrypt, is pinned by exact version in the publish script) |
| Workflow YAML SAST (actionlint) | See `.github/workflows/security.yml` |
| Markdown link integrity (markdown-link-check) | See `.github/workflows/security.yml` |
| Secret scanning (gitleaks, full history) | See `.github/workflows/security.yml` |
| Native GitHub Secret Scanning | Auto-enables on visibility flip to public |
| Native GitHub Push Protection | Auto-enables on visibility flip to public |
| Branch protection on `main` | Enabled (force-push blocked, deletions blocked, required status checks, stale-review dismissal, required conversation resolution) — see *Branch Protection Posture* below for the administrator exemption |
| Tag ruleset on `refs/tags/v*` (`protect-version-tags`) | Enabled (deletions blocked, force-push blocked, no bypass actors). It runs no content check: the release-tag check runs in `scripts/push-release-tag.sh`, which `CONTRIBUTING.md`, *Cutting a release*, step 6 pushes through, and the ruleset complements it |

## Branch Protection Posture

`main` runs with **`enforce_admins: false`**. That is a deliberate choice, recorded
here rather than left implicit, because it decides whether any of the protections
above bind the person most likely to touch the branch.

| Setting | Value | What it means |
|---------|-------|---------------|
| Require a pull request before merging | On | A non-administrator cannot push to `main` at all. |
| Required status checks | 10 — Workflow SAST (actionlint), Markdown link integrity (markdown-link-check), Secret scanning (gitleaks), Personal-data gate, Publish guard suite (test-publish-guard.sh), Artifact schema suite (test-artifact-schema.sh), Command taxonomy suite (test-command-taxonomy.sh), Trip resolution contract suite (test-trip-resolution-contract.sh), Corpus hygiene suite (test-corpus-hygiene.sh), Shell script lint (shellcheck) | A merge is blocked until each of them passes. Each is pinned to the GitHub Actions app, so only that app's check runs satisfy it. |
| Required approving reviews | 0 | Single-maintainer repository; there is no second reviewer to require. |
| Include administrators (`enforce_admins`) | **false** | The maintainer can push directly to `main`, bypassing the pull-request requirement and every required check in one step. |

**Every required check is app-pinned.** Each required context is bound to the GitHub Actions
app, so only a check run produced by that app satisfies it; a check run of the same
name from any other integration does not count. `Personal-data gate` was the one
exception until it was pinned — a weaker binding on one required check, never a
known bypass, and no evidence it was exercised.

**Every `uses:` line in a required check's job is pinned to a commit.** Each `uses:` line in a
job that carries a required check names its action by the full commit digest its release
resolves to, with that release named in a comment on the same line, as
`actions/checkout@<commit> # vX.Y.Z`, so a later change to what the action's publisher serves
under a tag cannot replace the action that line names unseen. The registration census in
`Workflow SAST (actionlint)` reads each such line and fails a required job whose `uses:` line
names its action any other way, a `docker://` image included, since Dependabot does not follow
one; a local action, written `./`, is this repository's own tree and is admitted. The pin holds
the line and nothing behind it: what the named action itself runs, another action or an image,
is not pinned by it, and whether a digest is the commit its comment names is not checked, since
the census makes no network call. Dependabot keeps the digests current: its weekly
`github-actions` updates, configured in `.github/dependabot.yml`, rewrite a commit and its
same-line version comment together. A pin moved by hand takes the commit `git ls-remote` gives
for the new release's tag, with its comment, and names only a commit a release tag names, since
Dependabot moves a pin on an untagged commit to the action's latest commit rather than to its
latest release.

**The consequence, stated plainly.** With `enforce_admins: false` the required
checks are a *merge* gate, not a *branch* gate. An administrator pushing directly to
`main` does not fail them — they are simply never required, so the result reads as a
clean `main` rather than as a bypass. GitHub reports the bypass in the response to
that one push and nowhere the repository surfaces afterwards. This has happened once:
the `0.9.0` CHANGELOG commit reached `main` without a pull request, and the
personal-data gate is absent from the four checks recorded against it.

**The argument for keeping it.** A single maintainer with no second reviewer has no
one to unblock the repository if a required check itself becomes impossible to pass —
a bad workflow edit, or an outage in an action the check depends on.

**The argument against, which is the stronger one.** That break-glass path already
exists without the exemption: an administrator can turn `enforce_admins` off, push,
and turn it back on. Those are the same two clicks, but they leave an explicit,
timestamped settings change instead of a silent per-push bypass. `enforce_admins:
false` therefore buys convenience rather than capability, and it costs the only
automated guarantee this public repository has that nothing reaches `main` unscanned.

**The decision, and its mitigation.** The setting stays `false` for now. Every
workflow that carries a required check — `.github/workflows/security.yml`,
`depersonalization.yml`, `publish-guard.yml`, `artifact-schema.yml`,
`command-taxonomy.yml`, `trip-resolution-contract.yml`, `corpus-hygiene.yml` and
`shell-lint.yml` — triggers on pushes to `main` as well as on pull requests, so every
required check *runs*
against a direct push and a failure is recorded against the commit. **Running is
not blocking.** The residual risk is therefore detection after the fact, not
prevention: a direct push that carries personal data still lands on `main`, and
the gate reports it afterwards rather than refusing it. Nothing here makes a
direct push impossible; only `enforce_admins: true` would do that.

**What should reopen this.** A second direct push to `main` outside a genuine
break-glass event, or any direct push whose personal-data gate run fails. Either one
means the mitigation is carrying weight the setting should be carrying instead.

## Group approval — what an approval count proves

A trip can require named travellers' approvals before a changed plan republishes. This section states what that adds and what it can and cannot prove. The decision records behind it are [`reference/adr/ADR-029-group-approval-return-and-threshold.md`](reference/adr/ADR-029-group-approval-return-and-threshold.md) and [`reference/adr/ADR-059-the-declared-approvers-approve-the-plan-only.md`](reference/adr/ADR-059-the-declared-approvers-approve-the-plan-only.md), which settles what an approval binds.

**What it adds.** No server, account, key or service — the no-standing-server decision in [`reference/adr/ADR-002-living-site-refresh.md`](reference/adr/ADR-002-living-site-refresh.md) is upheld. On the organizer's machine, in the trip's directory under their data root ([`reference/trip-resolution.md`](reference/trip-resolution.md) § *Resolving a trip*): `.approvers`, the declared approvers and how many of them must approve; `.approvals`, one line for each approval or withdrawal the organizer records; `.proposals`, an append-only register of each proposed version of the plan, by number, with its key, the key it would replace, when it was opened and the key of each file the plan is keyed on; `.change-confirmed`, the organizer's confirmation of one page for one version of the plan, which is not an approval; and `.previews`, an append-only record of each preview hosted and taken down, with its keys, its time and its commit. On the group's own messaging service: a fixed-form approval line — the word `approve` and a 64-character code — which the service sees along with its usual metadata, such as who is in the group and when messages are sent. In the trip's public repository: the pages the publish script pushes, which are the site's `index.html` and, while a change is previewed, its preview at `preview/<n>/index.html`. The site carries an approval count and the code of the plan it publishes, a preview carries the code of the plan it proposes, and neither the count nor a code names anybody.

**What it proves, and what it does not.** Every approval is the organizer's statement, marked `organizer-stated`; a traveller cannot sign their own. `confirm` records an approval only from a terminal, refuses a command run without one, and is no barrier against software on the operator's own machine. So the organizer can record an approval nobody gave, and can republish without the gate by not running it. What the feature delivers is **detectability**. An approval recorded for a traveller who did not give one is counted in the published count, which anyone can hold against the replies in the group's thread. An approver can compare the code they approved with the code on the site. The code is a SHA-256 digest of the plan's sources — the files the site is built from, less the parts `ADR-059` leaves out, such as what each person shares about themselves — so a change to any part it keeps gives the plan a new code. The one exception is an erasure on a trip prepared for it: where the plan changed only by what the erasure rewrote, the approvals carry over to the erased plan, and the site goes on showing the code the group approved. The approvers approve the sources and not the page: whether the page says what the plan says is the organizer's confirmation to give, and nothing compares the two. Each reply sits in the group's thread under the sender's own account, where the organizer cannot write for anyone else. The site shows the code's first eight characters grouped for comparison by eye, and a comparison by eye is bounded by that prefix: it catches an honest mistake, not a forgery.

**The trade-off against the no-server decision.** A service that collected approvals itself could count them without the organizer's hand, but this project rejects a standing server on merit rather than on cost, and even a signed approval would still reach the engine through the organizer's word about whose it is. The feature keeps the server-less model and pays for it in ceremony: the organizer transcribes each approval once, at a terminal. The change summary the organizer shares with the approval line is the same summary the group already received before this feature existed; how much of it the messaging service can read depends on whether the thread is end-to-end encrypted.

## Automated Security PRs — Pipeline Exemption

Dependabot version-update PRs and Dependabot security-update PRs are tagged with the `dependabot` label and bypass the standard issue triage flow. Dependency bumps are self-contained, reversible, and CI-validated; subjecting each to full proposal review would create overhead disproportionate to risk.

The `cluster: security` label is retained on these PRs so they remain discoverable in security audits.
