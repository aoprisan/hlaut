# 3. `Yes` has no described outcomes

**Status:** accepted for `v0.1.0`.

**Context.** A `noul` can carry `criteria`: a text for `true`, one for `false`, or both. They are optional when there are instructions, and a rubric always has those (ADR 0001).

**Decision.** `Yes` sends only its question. What counts as yes or no goes in the doc comment: "The message is spam: unsolicited advertising, not a complaint about advertising."

Considered and left out:

- An attribute, `@hlaut.Rubric(yes: "..", no: "..")`. The text the model reads would then be in two places, and the derives read only `@std.Json` attributes.
- A marker in the doc comment, such as a line that starts with "Yes:". An ordinary sentence could then change the request.

**Consequences.**

- There is one place to look for what the model is asked.
- We can't tell yet whether criteria give better answers than the same words in the question. If the live check (milestone 2) shows that they do, add a type next to `Yes` that takes an enum with two documented variants, as `Choice` does. That breaks no rubric.
