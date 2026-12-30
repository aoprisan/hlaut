# First prompt

Open Claude Code in this folder and paste:

```text
Read CLAUDE.md, PLAN.md, docs/adr/0001 and docs/wire.md, then rubric.blood and its tests. Run `just setup` if `blood --version` is not 0.0.28, then `just ci` and `just e2e`, and confirm both pass before you change anything.

Start with milestone 1. First find out what the derive can see of a field's type argument, and show me the smallest file that proves it. Then show me the error messages a user will get.

Stop after the milestone for my review. If the compiler refuses the design, show me the smallest example that fails instead of working around it.
```
