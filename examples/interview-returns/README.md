# Interview returns

Synthetic texts of what a person sends back after an interview on the card: the form's block, with
the return's tagged section below its end-of-profile heading, and the rating as its own tagged line
after the block (`reference/adr/ADR-046-interview-rating-and-engagement-record.md` D3). Each is one
case of the declared outcome of D3 item 9, and group `CF` reads each against the row below that
names it: `CF-IR` the return's grammar and its outcome, and `CF-IP` that the profile read from the
block is the same with the return and without it.

**Provenance.** Every name and answer here is invented for the suite. No real profile, person or
message is an input to any file in this directory, and none may become one.

**The form's lines are an excerpt.** A return is found by its tag wherever it sits, never by its
position (D3 item 4), so each text carries only the form lines its case needs. `found.txt` is the
return of `examples/interview-conversations/rt-person-pooled.txt`, and its entry as kept, pooled, is
`examples/people-library-demo/people/.psn-3c7e.interviews`.

```interview-return-fixture
# <text> <the record's outcome> <the rating's outcome>
found                             found     5
absent                            absent    absent
damaged-record-sound-rating       damaged   3
two-differing-parts               conflict  4
fence-lost-merged                 found     2
rating-backticked                 found     4
rating-backticked-skip            found     skip
rating-backtick-unbalanced-open   found     damaged
rating-backtick-unbalanced-close  found     damaged
rating-backtick-double            found     damaged
rating-backticked-off-scale       found     damaged
rating-mid-sentence               found     absent
```

The record's outcome is `found`, `absent`, `damaged` (a line fails its check, so the record is not
kept) or `conflict` (two parts that differ, so neither is kept). The rating's is its number, `skip`,
`absent`, `damaged` or `conflict`, read apart from the record's (D3 item 8).

A tagged line wrapped whole in one pair of backticks is found, and read as the line inside. Any other
backtick shape around a tagged line is damaged, never absent: a rating's line damages the rating, any
other line the record. A tag in the middle of a sentence opens no line, so it is not a tagged line.
