#!/usr/bin/env python3
"""A stand-in for api.typesafe.ai on this machine: checks the request, answers with made-up numbers.

python3 tools/fake_jev.py [PORT] [STATUS]    STATUS other than 200 answers with that error.
"""
import json, sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8099
STATUS = int(sys.argv[2]) if len(sys.argv) > 2 else 200


def answer(q):
    if q["type"] == "noul":
        assert q["instructions"]
        return {"type": "noul", "noul": 0.93}
    names = list(q["criteria"]) if q["type"] == "choice" else [str(i) for i in range(len(q["criteria"]))]
    assert names
    share = {n: round(1 / len(names), 3) for n in names}
    if q["type"] == "choice":
        return {"type": "choice", "choice": names[0], "confidence": 0.5, "probabilities": share}
    return {"type": "score", "score": 1.5, "confidence": 0.5, "legend": dict(zip(names, q["criteria"])), "probabilities": share}


class Fake(BaseHTTPRequestHandler):
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        assert self.path == "/v1/systemone", self.path
        assert self.headers["Authorization"].startswith("Bearer ")
        assert set(body) == {"model", "state", "questions"}
        out = {"model": "fake", "answers": {k: answer(q) for k, q in body["questions"].items()}, "usage": {"input_tokens": 1, "output_tokens": 1}}
        if STATUS != 200:
            out = {"detail": "made-up error"}
        data = json.dumps(out).encode()
        self.send_response(STATUS)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("x-typesafe-request-id", "fake-1")
        if STATUS == 429:
            self.send_header("retry-after", "2")
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass


HTTPServer(("127.0.0.1", PORT), Fake).serve_forever()
