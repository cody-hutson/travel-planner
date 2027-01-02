# ADR-071: The trip command may write, and each verb says whether it does, superseding ADR-007 § 1 in part

- **Status:** Accepted (2027-01-01)
- **Deciders:** repo maintainer
- **Driving work:** #1788, in the *Accepted decision records read true* milestone.
- **What this record is.** It writes down as a decision what the operator chose on 2026-08-25, which the
  first release with commands shipped on 2026-08-28. It builds nothing, and no command, grant or verb
  changes with it.

## Context

`ADR-007` § 1 chose the shape of the command surface: `/trip` as the single entry point, with one discrete
command beside it for each privileged function. It called the entry point "a read-only command" that
"mutates nothing", and it gave that as the reason two aims do not pull against each other. One is having one
thing to remember. The other is one authorization per function.

On 2026-08-25 (UTC), three days after `ADR-007` was accepted and before any release had commands, the
operator chose another layout. The plan for it is the comment of that day on #252, which calls the layout
settled and asks for approval to build. Its table gives `/trip <verb>` "review + every planning procedure".
Those procedures write files, so the entry point could no longer be read-only. The plan did not say so. It
said that § 1 and § 2 "carry over unchanged", called the change an amendment, and still spoke of a "read-only
review path" kept apart by file. The first release that had commands shipped `/trip` with verbs that plan,
research and build a site, on 2026-08-28. In the same release, an amendment of `ADR-007` said that the chosen
shape "has been narrowed: the dispatcher is not read-only".

The choice changed what was decided, and an amendment may not do that. On the day that amendment was
written, `reference/adr/README.md` § *Convention* said that an Accepted record is immutable and that a
changed decision is a new record. The amendment rule that came the next day lets an amendment correct a
claim, and never reverse, narrow or re-open a decision. So the decision in force since 2026-08-28 had no
record of its own until this one.

## Decision drivers

- **A reader of the decision records finds the rule in force,** and finds it in a decision.
- **Nothing a person types, sees or has approved changes.**
- **The safety of the surface rests on something that holds.** A property `/trip` does not have cannot be
  what keeps its privileges small.

## Options considered

1. **Leave the amendment as the only account.** Rejected: it narrows a decision, which an amendment may not
   do, and a reader of § 1's own sentences still meets a read-only `/trip`.
2. **Say the amendment narrowed a description only.** Rejected: "read-only" stands in the text of the
   decision, in the name of the option it chose, and in the reason it gives for the shape being safe. Two
   things speak for this option. The amendment rule lets an amendment narrow a scope statement, and it named
   `ADR-007` as its example of a dated amendment. And the plan of 2026-08-25 said that § 1 carried over
   unchanged, and still spoke of a read-only review path. Neither reaches the words of a decision.
3. **Make `/trip` read-only, and move its writing verbs to commands of their own.** Rejected: it changes what
   people type, to restore a property no release has had.
4. **Record what has been in force.** Chosen.

## Decision

1. **`/trip`, the entry point `ADR-007` § 1 chose, may write.** Its grant holds what its own verbs need in
   order to write and to start an agent.
2. **Read-only is a property of a verb, and the verb's own section states it.** Which verbs are read-only is
   found by reading those sections. This record lists none, because the set grows.
3. **A read-only entry point is not what keeps privilege small.** `ADR-007`'s discrete privileged commands
   and § 2's bounds do that, as `ADR-064` § *Decision* 10 leaves them.
4. **What this supersedes, in part.** `ADR-007` § 1, as far as its text makes the entry point read-only: "a
   read-only command", "and mutates nothing", and the sentence that the two aims "are not in tension once the
   dispatcher is read-only". Every other part stands as `ADR-007` and `ADR-064` § *Decision* 10 leave it.
   `ADR-007`'s text is kept as decided, the name of its chosen option included, with a marker, and its
   `Status:` line records the supersession in the change that accepts this record.

**Beside `ADR-064`.** Its § *Decision* 10 changes other text of `ADR-007` § 1: two passages of the amendment
of 2026-09-18, and how far "one discrete command per privileged function" reaches once its front door ships.
This record changes none of that, nor when it takes effect.

## Consequences

- **For the person using the planner, nothing changes.** No release has had a read-only `/trip`.
- **A later change to what `/trip` may write** is measured against this record and against `ADR-007` § 2's
  bounds, and not against a read-only entry point.
- **`/trip` carries the first of `ADR-007`'s two objections to a single command with modes, and part of the
  second:** its verbs are read from the words typed after it, and they share one grant. That grant does not
  reach publishing, which is the case `ADR-007` gave when it ruled the option out for its union of privileges.
- **The cost is one more record,** and a reader of `ADR-007` § 1 follows one more pointer.

## References

- `ADR-007` — § *Options considered*; § 1, with its amendment of 2026-08-28; § 2, the bounds.
- `ADR-042` — what an amendment of an Accepted record may add.
- `ADR-064` — § *Decision* 10, which supersedes other parts of `ADR-007` § 1.
- `reference/adr/README.md` — § *Convention*, *Superseding one decision, or part of one*.
- `skills/trip/SKILL.md` — the grant, and each verb's own section.
- #252, the plan of 2026-08-25 — comment `5404281971` —
  <https://github.com/cody-hutson/travel-planner/issues/252#issuecomment-5404281971> —
  2026-08-25T02:28:51Z, never edited — sha256 of its body as the host returns it
  `364cb8128c930f8eb38c8fed0cceaa9971071b59a3cb3893631904eddc1a993b`. The operator's choice of the layout and
  approval of this plan were given in conversation that day, and no public page recorded them before this
  record. The operator confirmed them by accepting it.
