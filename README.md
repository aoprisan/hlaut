# hlaut

Typed decisions from [TypeSafe](https://typesafe.ai)'s Jev, for [Blood](https://blood-lang.org).

You write the questions as a struct. The doc comments are what the model reads, and the answers come back in the same struct.

```blood
@derive(std.Json, hlaut.Options, Copy, Eq, Show)
enum Team {
    /// Payments, refunds and invoices
    Billing,
    /// Bugs or integration problems
    Technical,
    Other,
}

@derive(std.Json, hlaut.Rubric, Eq, Show)
struct Triage {
    /// The customer needs action within 24 hours
    urgent: hlaut.Yes
    /// What is the ticket about?
    team: hlaut.Choice<Team>
}

let reply = hlaut.Jev.from_env()?.ask<Triage>(.Text { text: "I was charged twice." })?
if reply.answers.urgent.is_yes(0.8) && reply.answers.team.value == Team.Billing { .. }
```

[`examples/triage.blood`](examples/triage.blood) is a whole program. [`examples/battery.blood`](examples/battery.blood) asks about JSON: is this plan for a battery fit for the market?

> **Early.** The tests run against a fake server. With the real API, `just models`, `just example` and `just battery` have worked once each. Images, forms and many questions at once haven't been tried there.
> Blood is pre-alpha, and **its TLS is unaudited**. Your API key travels over it, so use one you can afford to lose.
>
> Unofficial. Not affiliated with TypeSafe AI.

| Field | Question | Answer |
|---|---|---|
| `hlaut.Yes` | yes or no (`noul` in the API) | `probability`, `is_yes(threshold)` |
| `hlaut.Choice<E>` | one of the variants of `E` | `value`, `confidence`, `probabilities` |
| `hlaut.Score<L>` | a scale; the variants of `L` are its levels, lowest first | `value` from 0, `confidence`, `probabilities` |

A missing answer, an option you didn't offer or a number outside its range is an error, never a value.

Errors that can pass are tried again: twice, after about 0.5 s and 1 s or when the server says, and all within 30 s. `jev.retry` and `jev.timeout` change that: `jev.timeout = std.time.seconds(5)`.

`jev.model = "jev-1.16.0"` fixes the version. Do that once you have chosen thresholds, since `jev-latest` moves and the numbers move with it. `jev.models()` lists the names. `jev.headers` takes the headers that a gateway wants, and `jev.long_context = true` makes room for 262k tokens instead of 64k, which TypeSafe calls experimental.

`jev.ask_all<Triage>(states, 16)` asks about many states, 16 at a time, and gives a result for each in their order. `ask_form_all` does the same for a `Form`. Provide `http.Client.Live` for it: `http.ClientFetch` sends one after the other. [`examples/many.blood`](examples/many.blood) sorts a file this way.

Questions from a file, or written by your users, go in a `Form`. It checks at run time what the compiler checks for a struct:

```blood
let form = hlaut.Form.from_json(text)?  // {"spam": {"type": "noul", "instructions": "Is this spam?"}}
let reply = jev.ask_form(form, state)?
if reply.answers.get("spam")? is .Yes { answer } && answer.is_yes(0.9) { .. }
```

Images are **experimental** at TypeSafe, and untried here. The model sees one wherever its name stands:

```blood
let photo = hlaut.Image.new("office", bytes)?  // PNG or JPEG
let state = hlaut.State.Pictured { json: r#"{"photo": "office"}"#, images: [photo] }
```

A field of type `hlaut.Region` asks where something is in an image. [`examples/photo.blood`](examples/photo.blood) does both.

For tests, or to run something again for free, keep the answers in files:

```blood
provide { tls.Unaudited, http.Client.Live, hlaut.Record("answers") } { .. }  // asks, and keeps what comes back
provide { hlaut.Replay("answers") } { .. }                                   // never touches the network
```

The files never hold your key or the state, and only answers from Jev that fit their questions are kept. A text has the same file name in [the Rust client](https://github.com/aoprisan/typesafe-ai-rust-sdk). JSON has it only if you write it without spaces and with its keys in alphabetical order, since that client sorts them and this one sends what you wrote.

A doc comment is part of the program here: change it, and you ask a different question.

## Install

`package.blood` of your program, then `blood pkg lock`:

```blood
Package {
    name: "app"
    toolchain: "0.0.28"
    deps: [
        Dep { name: "hlaut", source: .Git { url: "https://github.com/aoprisan/hlaut.git", tag: "v0.1.0" }, caps: [.Clock, .Env, .Fs, .Net, .Process, .Random, .Scheduler] }
        Dep { name: "http", source: .Blood, caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler] }
        Dep { name: "tls", source: .Blood, caps: [.Fs] }
    ]
    grants: [
        Grant { source: .Blood, via: ["hlaut", "http", "schedule"], caps: [.Clock] }
        Grant { source: .Blood, via: ["hlaut", "http", "tls.io"], caps: [.Fs, .Net] }
    ]
}
```

Since 0.0.27 you choose the TLS: provide `tls.Unaudited`, Blood's own, next to `http.ClientFetch` or `http.Client.Live`, as in [`examples/`](examples).

## Work on it

In a new clone, run `just setup` first. `just ci` checks and tests, also that bad rubrics are refused. `just e2e` runs the examples against a fake server on your machine. `just models`, `just example "some text"`, `just battery` and `just photo picture.jpg` ask the real API and need `TYPESAFE_API_KEY`. GitHub runs `just ci`, `just lint` and `just e2e` on every push. The plan is in [PLAN.md](PLAN.md).

*Hlaut* is Old Norse for the blood of a sacrifice, which was sprinkled with twigs and may have been read for omens.

## Licence

[MIT](LICENSE)
