# ADR-077: The page check, not the validator, reads an event's card, superseding ADR-005 Decision 3 and ADR-031 § 2 in part

- **Status:** Proposed
- **Deciders:** repo maintainer
- **Driving work:** #2620.

## Context

`ADR-005` Decision 3 has the validator confirm that an event resolves to a link and that its card shows
it. The validator runs before any page is built and opens none, so it could only report the card as
unchecked, or as a Critical about a page that did not exist.

## Decision drivers

- A missing link still has to stop a trip.
- A check reads only what is there when it runs.

## Options considered

1. **The validator reads the page.** Rejected: most runs have none.
2. **An amendment of `ADR-005`.** Rejected: it would narrow a decision.
3. **Each check reads its own side.** Chosen.

## Decision

1. The validator reads the plan side alone: an event with no entry in `outputs/links-reference.md` is a
   **Critical**. `scripts/check-round-trip.sh` reads the card side, and a card with no map link fails the
   page. This supersedes the card half of `ADR-005` Decision 3. The rest of that record stands.
2. The carve-out for a concealed event in `ADR-031` § 2 is owed by the page check, and no longer by the
   validator, whose check names no card. This supersedes that clause. The rest of that record stands.

## Consequences

- Between a plan and its first page nobody reports on cards, and nobody has to.
- The page check does not read a day's *Alternatives*, and it passes an event that the page names outside
  any card. Until it reads both, those links are unchecked. They were before, because the validator
  opened no page.
- The page check needs the carve-out before a page conceals an event.

## References

- [ADR-005](ADR-005-location-invariant.md) Decision 3; [ADR-031](ADR-031-site-phase-model.md) § 2.
- `agents/06-validator.md` § *Location-link completeness*; `scripts/check-round-trip.sh`, findings `RT3`
  and `RT5`.
