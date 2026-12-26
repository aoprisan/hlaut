# 1. A rubric is a struct, its doc comments are the questions

**Status:** accepted for the seed. Change it before `v0.1.0` or not at all.

**Context.** In zig-jev the texts live in a separate `jev_meta` declaration, because Zig can't read doc comments at compile time. Blood can: a derive sees the doc comment of every field and variant.

**Decision.** `@derive(hlaut.Rubric)` on a struct, `@derive(hlaut.Options)` on the enums. The doc comment of a field becomes `instructions`; that of a variant becomes its description. Levels of a `Score` are the variants in order, lowest first. The answers are read by `@derive(std.Json)` into the same struct, so a rubric needs both derives.

**Consequences.**

- The question stands next to the field, and can't be forgotten: a field without a doc comment is refused.
- Editing a comment changes what the model is asked. That is easy to miss in a review, so the README says it.
- An option without a doc comment is sent as `null`, and the API reads it by its name. A level without one is sent as its name.
- Instructions made of structured JSON can't be written this way. That is left to milestone 6.
