#!/bin/sh
# Builds the examples and runs them against fake_jev.py: once answered, once refused, and
# once refused at first and answered on the retry. Then reviews a battery plan, looks at a picture, and sorts 64 messages at once,
# of which the first three have to be asked again. Last, it lists the models.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
pids=""
trap 'kill $pids 2>/dev/null || :; rm -rf "$tmp"' EXIT
python3 tools/fake_jev.py 8097 & pids="$!"
python3 tools/fake_jev.py 8096 429 & pids="$pids $!"
python3 tools/fake_jev.py 8095 529 1 & pids="$pids $!"
python3 tools/fake_jev.py 8094 529 3 0.2 & pids="$pids $!"
blood build triage.main -o "$tmp/example"
blood build many.main -o "$tmp/many"
blood build battery.main -o "$tmp/battery"
blood build models.main -o "$tmp/models"
blood build photo.main -o "$tmp/photo"
sleep 1
export NO_PROXY=127.0.0.1 TYPESAFE_API_KEY=test
TYPESAFE_BASE_URL=http://127.0.0.1:8097 "$tmp/example" > "$tmp/out"
cat "$tmp/out"
grep -q 'send to billing' "$tmp/out"
if TYPESAFE_BASE_URL=http://127.0.0.1:8096 "$tmp/example" 2> "$tmp/err"; then echo "the error was not reported"; exit 1; fi
grep -q 'status: .*429' "$tmp/err"
TYPESAFE_BASE_URL=http://127.0.0.1:8095 "$tmp/example" > "$tmp/out"
grep -q 'send to billing' "$tmp/out"
TYPESAFE_BASE_URL=http://127.0.0.1:8097 "$tmp/battery" > "$tmp/out"
cat "$tmp/out"
grep -q 'plausible: 1.5 of 3' "$tmp/out"
grep -q 'main issue: Issue.Nothing' "$tmp/out"
# The start of a PNG is enough for the fake server.
printf '\211PNG\r\n\032\n' > "$tmp/picture.png"
TYPESAFE_BASE_URL=http://127.0.0.1:8097 "$tmp/photo" "$tmp/picture.png" > "$tmp/out"
cat "$tmp/out"
grep -q 'subject: from 0.19, 0.2 to 0.68, 0.66' "$tmp/out"
if TYPESAFE_BASE_URL=http://127.0.0.1:8097 "$tmp/photo" justfile 2> "$tmp/err"; then echo "a text went as an image"; exit 1; fi
grep -q 'not a PNG or a JPEG' "$tmp/err"
seq 64 > "$tmp/messages"
TYPESAFE_BASE_URL=http://127.0.0.1:8094 "$tmp/many" "$tmp/messages" > "$tmp/out" 2> "$tmp/err"
cat "$tmp/err"
[ "$(grep -c 'complaint' "$tmp/out")" = 64 ]
# 200 ms for each answer: one after the other they would take 13 s, and 16 at a time about 1.5 s.
ms=$(sed 's/.* in \([0-9]*\) ms.*/\1/' "$tmp/err")
if [ "$ms" -gt 6000 ]; then echo "the messages went one after the other"; exit 1; fi
TYPESAFE_BASE_URL=http://127.0.0.1:8097 "$tmp/models" | grep -q 'fake: A stand-in'
echo "e2e: ok"
