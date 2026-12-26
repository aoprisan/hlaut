#!/usr/bin/env python3
"""A stand-in for api.typesafe.ai on this machine: checks the request, answers with made-up numbers.

python3 tools/fake_jev.py [PORT] [STATUS] [TIMES] [DELAY]

STATUS other than 200 answers with that error, the first TIMES requests or else always.
Every answer takes DELAY seconds, however many come at once.
"""
import base64, json, sys, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8099
STATUS = int(sys.argv[2]) if len(sys.argv) > 2 else 200
TIMES = int(sys.argv[3]) if len(sys.argv) > 3 else None
DELAY = float(sys.argv[4]) if len(sys.argv) > 4 else 0
seen = 0


def answer(q):
    if q["type"] == "noul":
        assert q["instructions"]
        return {"type": "noul", "noul": 0.93}
    if q["type"] == "box":
        return {"type": "box", "box": {"top": 0.2, "bottom": 0.66, "left": 0.19, "right": 0.68}, "confidence": None}
    names = list(q["criteria"]) if q["type"] == "choice" else [str(i) for i in range(len(q["criteria"]))]
    assert names
    share = {n: round(1 / len(names), 3) for n in names}
    if q["type"] == "choice":
        return {"type": "choice", "choice": names[0], "confidence": 0.5, "probabilities": share}
    return {"type": "score", "score": 1.5, "confidence": 0.5, "legend": dict(zip(names, q["criteria"])), "probabilities": share}


class Fake(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    # Otherwise the last piece of each answer waits for the client's acknowledgement, 40 ms.
    disable_nagle_algorithm = True

    def do_GET(self):
        assert self.path == "/v1/models", self.path
        assert self.headers["Authorization"].startswith("Bearer ")
        self.reply(200, {"models": [{"name": "fake", "description": "A stand-in", "release_date": "2026-01-01T00:00:00+00:00"}]})

    def do_POST(self):
        global seen
        seen += 1
        status = STATUS if TIMES is None or seen <= TIMES else 200
        time.sleep(DELAY)
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        assert self.path == "/v1/systemone", self.path
        assert self.headers["Authorization"].startswith("Bearer ")
        assets = body.pop("assets", {})
        for asset in assets.values():
            assert asset["type"] == "image" and asset["format"] in ("png", "jpeg"), asset
            assert base64.b64decode(asset["data_base64"], validate=True)
        if assets or any(q["type"] == "box" for q in body["questions"].values()):
            assert self.headers["TypeSafe-Danger-Zone-Images"] == "true"
        assert set(body) == {"model", "state", "questions"}
        out = {"model": "fake", "answers": {k: answer(q) for k, q in body["questions"].items()}, "usage": {"input_tokens": 1, "output_tokens": 1}}
        if status != 200:
            out = {"detail": "made-up error"}
        self.reply(status, out)

    def reply(self, status, out):
        data = json.dumps(out).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("x-typesafe-request-id", "fake-1")
        if status == 429:
            self.send_header("retry-after", "1")
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass


ThreadingHTTPServer(("127.0.0.1", PORT), Fake).serve_forever()
