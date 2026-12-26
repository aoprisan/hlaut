#!/bin/sh
# What `blood check` must refuse, and what it must say. A bad file can't live in the workspace, so the
# cases are checked one after the other in a copy of it.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

variants() { seq -s, 1 "$1" | sed 's/[0-9][0-9]*/V&/g'; }

blood check > "$tmp/said" 2>&1 || { cat "$tmp/said"; exit 1; }
cp -R "$root"/*.blood "$root/package.lock" "$root/.blood" "$root/examples" "$tmp"  # .blood is what makes it fast
cd "$tmp"
failed=0

# expect NAME TEXT < CODE: the check must say TEXT; "ok: check" if the code is fine.
expect() {
    { echo "namespace triage"; cat; } > examples/case.blood
    blood check > said 2>&1 || :
    grep -qF -- "$2" said && return
    echo "refusals: $1: expected: $2"
    cat said
    failed=1
}

# question TYPE COUNT: a rubric with one question, about an enum with COUNT variants.
question() {
    cat <<CODE
@derive(std.Json, hlaut.Options) enum Many { $(variants "$2") }
@derive(std.Json, hlaut.Rubric) struct Case {
    /// Which?
    which: $1<Many>
}
CODE
}

question hlaut.Score 10 > case; expect ten-levels 'ok: check' < case
question hlaut.Score 11 > case; expect eleven-levels 'which: `Many` has 11 variants, but the API takes at most 10 levels' < case
question hlaut.Choice 255 > case; expect most-options 'ok: check' < case
question hlaut.Choice 256 > case; expect too-many-options 'which: `Many` has 256 variants, but the API takes at most 255 options' < case
expect no-question 'which: write the question as a doc comment above the field' <<'CODE'
@derive(std.Json, hlaut.Rubric) struct Case { which: hlaut.Yes }
CODE
expect no-fields 'a rubric needs at least one question' <<'CODE'
@derive(std.Json, hlaut.Rubric) struct Case { }
CODE
expect option-with-fields "A: an option can't have fields" <<'CODE'
@derive(std.Json, hlaut.Options) enum Many { A { x: u64 }, B }
CODE
expect not-a-question 'no impl of `hlaut.Question` for `str`' <<'CODE'
@derive(std.Json, hlaut.Rubric) struct Case {
    /// Which?
    which: str
}
CODE
expect renames-that-differ "which: \`@std.Json(flatten: ..)\` isn't supported in a rubric" <<'CODE'
@derive(std.Json, hlaut.Rubric) struct Case {
    /// Which?
    @std.Json(flatten) which: hlaut.Yes
}
CODE
expect a-default "which: a question can't have a default value" <<'CODE'
@derive(std.Json, hlaut.Rubric) struct Case {
    /// Which?
    which: hlaut.Yes = hlaut.Yes { probability: 1.0 }
}
CODE

[ "$failed" = 0 ] || exit 1
echo "refusals: ok"
