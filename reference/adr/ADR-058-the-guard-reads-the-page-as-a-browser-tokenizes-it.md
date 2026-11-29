# ADR-058: The guard reads the page as a browser tokenizes it — the visible and joined readings over the browser-read copy, and the joined reading over it with the elements its Decision 5 names written out, kept beside the six, read and credited after them, and named by a seventh, an eighth and a ninth projection value, superseding ADR-052 Decisions 1, 2 and 3 in part

- **Status:** Accepted (2026-11-28)
- **Deciders:** repo maintainer
- **Driving work:** #2285, in the *Every edit a reader can see counts as a change to the plan, and
  the gate says when only the reading changed* milestone. Its design gave the itinerary digest a
  pre-pass that reads a page as a browser tokenizes it, for three rules, and gave the plaintext
  content guard the same copy to read, in readings of its own beside the six it had, with further
  rules a browser applies read in them, and one reading of that copy with the elements Decision 5
  names written out. It chose that over a change to the readings in place. This record states that
  decision.
- **What this record is.** A decision about **which projections of the published file the
  plaintext content guard matches, what the ones it adds read, in what order they are read and
  credited, and how a hit or a refusal on each is named.** It is addressed to whoever edits
  `verify_publishable_content`, `_browser_read_markup`, or any projection the guard reads in
  `scripts/publish-trip-site.sh`.
- **What this record is not.** It changes no class membership, no match rule and no return code of
  [ADR-008](ADR-008-publish-content-guard.md), and it decides nothing about the itinerary digest:
  the pre-pass's digest copy, and what the digest reads through it, are #2285's digest change and
  stay as they are.

## Context

A browser shows a page as it tokenizes it. Three of its rules decide what text it shows where a
reading by pattern can read the page another way: a `<script>` or `<style>` opener begins a body only
where it is a real start tag in the page's text; a `<` before anything but an ASCII letter, `/`, `!`
or `?` is text; and the text of some attributes is painted in the element's own box — an input's
value and placeholder, an image's alt, an option's label. `_browser_read_markup` writes a page back
with those three rules applied, and the itinerary digest reads it through that one pre-pass.

The plaintext guard is the check that reads the published page for a protected value, and it
answers for what a reader of that page can see. Its six readings ([ADR-008](ADR-008-publish-content-guard.md),
[ADR-050](ADR-050-reading-by-shape-as-a-fourth-arm.md),
[ADR-052](ADR-052-a-body-ends-where-the-browser-ends-it.md)) read the file as it is written, the fifth
and sixth with each script and style body ended at the first end tag of its name, in any letter case,
followed by white space, `/` or `>`. This record gives the guard
the digest's copy of the page, with the differences Decisions 4 and 5 state, in readings of its own.

Further rules bear on a word read whole. A tag ends at the first `>` outside a quoted attribute
value, so a `>` inside a quote does not end it. A comment ends at its own closer, so a `<` or a `>`
inside it does not end it. A tag may span lines. A character a browser does not draw — a soft hyphen,
a zero-width character, a variation selector, and in Chromium the control characters U+0008, U+001D
and U+007F — draws nothing between two letters, whether it is written raw or as a reference. And a numeric character reference is read as the character it names
in each form HTML accepts: written without its semicolon, with a capital `X`, or with leading zeros.

A browser also draws nothing of some text a page carries. A `<template>`'s content is not rendered
unless the template declares a shadow root; a `<noscript>`'s content is not rendered while script
runs, as a browser runs it by default; and an element carrying the `hidden` attribute is not rendered
unless the attribute's value is `until-found`. HTML's own style sheet hides a `<title>` in the body, an
`<rp>`, a `<noembed>`, a `<noframes>` and an `<audio>` with no `controls` attribute. Text written there
sits between the words around it in the file, and draws nothing between them on the page. The page shapes this record's readings read are
built and graded in `scripts/test-publish-guard.sh`, group M, arm M10a.

## Decision drivers

- **Monotone in catches.** A change aimed at what the guard reads must not open another gap; under an
  OR composition an added arm cannot let a stopped page through: a hit on it is a hit, and a page on
  which it fails or finds no words is refused.
- **A page keeps its name.** A page another arm catches keeps the name and the line it carried before
  this record, as [ADR-050](ADR-050-reading-by-shape-as-a-fourth-arm.md) and
  [ADR-052](ADR-052-a-body-ends-where-the-browser-ends-it.md) keep them, save one holding a NUL byte,
  or one on which an added reading fails or finds no words, each refused as undetermined (Decisions 6
  and 2).
- **One definition.** The pre-pass is shared with the digest, so the guard and the digest read one
  copy; and each class of characters the added readings drop has one definition, the two Unicode
  classes shared with the build-source check.
- **An undetermined result is a failure, never a clean pass.** An arm the guard could not read is
  refused, whatever the class holds.
- **Linear time.** A reading that slows on a long run is a guard that gets worked around.
- **Line-count preservation.** A reading that moves a line moves every locator after it.

## Options considered

1. **(A) Added arms: the visible and the joined projection over the pre-pass's copy of the page,
   kept beside the readings the guard has.** **Chosen — see below.** Those readings keep reading what
   they read, so a page they catch keeps its name unless it is refused first, as Decisions 2 and 6 say.
2. **(B) The visible and joined readings consume the pre-pass in place.** **Rejected, measured.**
   *Kill-reason: it renames pages the guard catches.* A value the published reading alone named before
   is named for the visible reading after, which breaks the driver that a page keeps its name; group
   M's arm M10b builds this design and measures the renaming as its sensitivity limb.
3. **(C) One added arm, the joined reading alone.** **Rejected.** *Kill-reason: the joined fusion
   cannot carry the verdict alone*, for the reason [ADR-008](ADR-008-publish-content-guard.md)
   § *Decision* 3 gives: adjacent inline elements fuse there, so it is kept as an added arm beside a
   visible one.
4. **(D) State it as a limit.** **Rejected.** *Kill-reason: the guard would answer for a page other
   than the one a reader sees.* The operator's standing rule is that what follow-up work on an
   advisory finds is fixed in that work, and #2285 is such work under #1612.
5. **(E) The visible reading over the render copy as well, beside the joined one.** **Rejected,
   measured.** *Kill-reason: it adds no catch.* Over a page of each kind of text in a `<template>`, a
   `<noscript>` and an element carrying `hidden`, written inside a word and across a block between a
   value's words, the visible reading of
   the render copy caught only pages the joined reading of it caught, and none of the pages with the
   text inside a word, which the joined reading caught. A visible reading of the same page already
   stands beside the joined one: the seventh, which reads that text where the file carries it.

## Decision

**1. The guard matches nine projections.** Beside the six of
[ADR-052](ADR-052-a-body-ends-where-the-browser-ends-it.md) § *Decision* 1,
`verify_publishable_content` matches `strip_to_text_blocks_at_browser_read` and
`strip_to_joined_text_at_browser_read`, the visible and the joined projection, each run over the
pre-pass's guard copy of the page with each script and style body then ended at the first end tag of
its name, in any letter case, followed by white space, `/` or `>`, by `_browser_end_tags`; and `strip_to_joined_text_at_browser_render`, the joined projection run
the same way over the pre-pass's render copy (Decision 5). This supersedes the part of ADR-052
§ *Decision* 1 that sets the projection count at six; the rest of that decision stands.

**2. They are read after the two browser-ended readings and credited after them, the visible
reading of the guard copy first, then its joined reading, then the joined reading of the render
copy.** Each runs through the same arm helper and the same word count as every other arm, and each
refuses a pipeline that failed or a stream that came back empty, with no word floor. In the combine,
a hit on any is a hit; on a non-hit, its code is read after the browser-ended readings', in the same
order. In the attribution, each is named only when no earlier arm hit. This supersedes the part of
ADR-052 § *Decision* 2 that reads and credits the browser-ended readings last; the rest of that
decision stands.

**3. Their names are a seventh, an eighth and a ninth value of the projection enum:** `visible text,
the page read as a browser tokenizes it`, `joined markup, the page read as a browser tokenizes it` and
`joined markup, the page read as a browser tokenizes it, text it never renders dropped`. A hit
attributed to any of these arms is named with its value, and a refusal of one names it, from the same
closed enum. This supersedes the part of ADR-052 § *Decision* 3 that closes the enum at six values;
the rest of that decision stands.

**4. What the seventh and eighth read.** The guard copy, `_browser_read_markup <file> guard`, is the digest's copy
with three differences: a `>` inside a quoted attribute value of a tag the pre-pass bounded, a script or style start tag aside, is written
`&gt;`, so a reading of it ends each such tag where a browser ends it; each `<` and `>` inside a comment is
written `&lt;` and `&gt;`, and a comment the file ends inside is ended by a `>` after the file's last
byte, so a reading of it ends each comment where a browser ends it — at `<!-->` or `<!--->`, else at
the first `-->` or `--!>`, else at the end of the file; and raw `\001` bytes are dropped. The eighth
reading removes each inline tag that spans lines, keeping its line breaks until the word the tag sat
in ends (`_guard_join_spanning_tags`), so the word is read whole and the line count is kept. Both drop
the characters of the two classes the build-source check drops — Unicode 17.0's category Cf and
property Default_Ignorable_Code_Point, a code point a later version adds to either being outside them
— whether written raw or as a numeric or named reference, from one definition shared with that check,
and the three code points of category Cc that Chromium 156 draws nothing for between two letters,
U+0008, U+001D and U+007F, raw or as a numeric reference, from a definition of their own; and both read a numeric reference as HTML's tokenizer reads it, in decimal or in hexadecimal after `x`
or `X`, with or without its semicolon, with leading zeros, and with the code point mapped as HTML maps
it, writing it back in the form the decoder reads (`_guard_fold_invisible`).

**5. What the ninth reads.** The render copy, `_browser_read_markup <file> render`, is the guard copy
with these elements written out: a `<template>` with no `shadowrootmode` attribute; a
`<noscript>`; an element whose `hidden` attribute has any value but `until-found`, in any letter case;
a `<noembed>` and a `<noframes>`; an `<rp>`, and an `<audio>` with no `controls` attribute, whose own
end tag follows its start tag with no other `<` between them (M10a, M10t, M10u);
and a `<title>` once the body has begun, that is after a start tag HTML does not place in a head,
`<body>` among them, or after text other than white space outside a tag, a comment and the body of an
element the pre-pass reads whole, such as a `<style>` (a byte-order mark opening the file is not such
text). Each such element, from its start tag to the end of its own end
tag, nested elements of its name counted, a void or raw-text one taken whole and one never ended
running to the end of the file, is written as one empty inline tag carrying the element's line
breaks. The ninth reading reads that copy with the eighth's steps, so the text on either side of that
tag is read joined, as the eighth reads the text on either side of an inline tag. The seventh and eighth read the guard copy and never the render
copy (M10p), so the render copy changes nothing they read, and text written inside such an element is
read as text by each other reading.

**6. A render holding a NUL byte is refused before any reading runs.** `verify_publishable_content`
refuses it as undetermined, naming the byte, before any of the nine readings runs, as the build-source
check refuses a bound file holding one (M10q, M10s).

## Consequences

**Positive**

- Each shape of page the design found is read by one of the added readings, and a value written in
  it stops a plaintext publish, as a hit named for the first arm in the guard's order that finds it
  (Decision 2), unless the guard refuses the page as undetermined first; group M, arm M10a, grades
  each shape.
- A page an earlier arm catches keeps the name and the line it carried (M10b, M10c), save one
  holding a NUL byte, or one on which an added reading fails or finds no words, each refused as
  undetermined (Decisions 6 and 2); and the seventh and eighth read what they read without the render
  copy (M10p).
- One pre-pass serves the digest and the guard (M10g), the guard copy differing from the digest's
  copy only as Decision 4 states (M10i); each class of characters the added readings drop has one
  definition, the two Unicode classes read by the render guard and the build-source check (M10h), the
  control characters by the render guard (M10r).

**Costs, and what holds them**

- **Three more streams per plaintext publish**, read from the same file through the same helper, and a
  pre-pass run for each. A guard run on a render of about 2 MB takes a little more than half as long
  again.
- **This record states what the added readings read, and no more.** It does not say that no other
  shape of page carries a value past the guard: a shape found later is read by a later change, and
  the guard's coverage boundary is [ADR-008](ADR-008-publish-content-guard.md)'s. The copy's own
  stated limits — the text the comment above `strip_to_itinerary_text` names as still read otherwise,
  SVG and MathML among it — hold for each of them: an SVG `<desc>` and a MathML annotation are read as
  text, and so is an SVG `<title>`, save in the ninth, which drops a `<title>` once the body has
  begun. None of them applies a style sheet: text a rule in the page's own styles keeps from
  rendering, such as an element styled `display: none`, is read as the file carries it.
- **A page whose ordinary words carry characters of these classes is read with them dropped,** and no
  clean page the suite renders gains an abort (M10d).
- **Line counts are graded, not assumed:** each reading's steps keep the page's line count, and a hit
  reports the line the value is on (M10f).

**What this decision makes false or necessary elsewhere**

- [ADR-052](ADR-052-a-body-ends-where-the-browser-ends-it.md) records the partial supersession of
  § *Decision* 1, 2 and 3 in its `Status:` line, retains the superseded text as decided, and carries
  an inline marker at each of the three, at the consequence that counts the guard's arms, and at the
  residual on an opener that only looks like a script or style one, which the added readings read as a
  browser does.
- [ADR-008](ADR-008-publish-content-guard.md) § *Coverage boundary*, residual 5, says what the guard
  reads of the two mechanical transform classes and where that is recorded, rather than that they are
  closed; residual 1 says that no reading applies a style sheet.
- Every statement in `scripts/publish-trip-site.sh` and `scripts/test-publish-guard.sh` that counts
  the guard's arms counts nine.

## References

- The decisions this partly supersedes, and the arms, order and enum they leave standing:
  [ADR-052](ADR-052-a-body-ends-where-the-browser-ends-it.md) § *Decision* 1, 2 and 3.
- The class, rules, codes and coverage boundary it leaves unchanged:
  [ADR-008](ADR-008-publish-content-guard.md) § *Decision* 3 and 4, and its *Coverage boundary*; the
  shape arm's order: [ADR-050](ADR-050-reading-by-shape-as-a-fourth-arm.md).
- The rule every verdict guard in the suite that grades these arms meets:
  [ADR-048](ADR-048-guard-arm-falsifiability-rule.md).
- The card and the epic: #2285; #1612.
- Implementation: `_browser_read_markup`, `_guard_join_spanning_tags`, `_guard_fold_invisible`,
  `_GUARD_CF_OCTAL`, `_GUARD_DI_OCTAL` and `_GUARD_CC_OCTAL`, `strip_to_text_blocks_at_browser_read`,
  `strip_to_joined_text_at_browser_read`, `strip_to_joined_text_at_browser_render`, `_guard_holds_nul` and
  `verify_publishable_content` in `scripts/publish-trip-site.sh`. Regression coverage:
  `scripts/test-publish-guard.sh` group M, arms M10a–M10u, with M5d and M8a–M8b for the line map and the time; and group L's L19y-shy and its
  class sweeps for the classes the build-source check shares.
