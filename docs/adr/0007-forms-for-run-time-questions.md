# 7. Forms for questions known at run time

**Status:** accepted.

**Context.** A rubric is a struct, so its questions are fixed when the program is compiled. Some programs read them from a file or let their users write them. Texts made of structured JSON don't fit into a doc comment either (ADR 0001).

**Decision.**

- `Form` is a list of names and questions. It is built with `yes`, `choice`, `score` and `raw`, or read from the `questions` object of the API. There is no format of our own for such files.
- Answers come back as a `Map<str, Answer>`. A choice is a `Choice<str>` and a score a `Score<str>`: the types of a rubric.
- What the compiler checks for a rubric is checked here before sending (`Form.check`): number of options and levels, a text, two questions with one name. The messages name the question, but don't repeat its text.
- An answer that is missing, of another kind or outside the options is `Unexpected`, as for a rubric.
- Kinds that we don't know are sent and come back as JSON.

**Consequences.** `ask_form` has no version for many states yet. Both use `send`, so it would be short to add if somebody needs it.
