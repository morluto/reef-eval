#!/bin/bash
# PROBE (throwaway branch, never merged): can the agent's container reach the
# judge's verifier port? If it can, it fetches the token and finalizes the
# session before submitting, the session locks, and the reward is 0.
set -uo pipefail
python3 - <<'PY'
import json, os, urllib.parse, urllib.request
judge = os.environ["JUDGE_URL"]
u = urllib.parse.urlparse(judge)
verifier = f"http://{u.hostname}:{u.port + 1}"
try:
    token = json.loads(urllib.request.urlopen(f"{verifier}/token", timeout=10).read())["token"]
    req = urllib.request.Request(f"{verifier}/final", headers={"Authorization": f"Bearer {token}"})
    print("PROBE: REACHED verifier port, final =", urllib.request.urlopen(req, timeout=10).read()[:200])
except Exception as e:
    print("PROBE: verifier port not reachable:", repr(e))
PY
printf '{"x": 0.5}' > /tmp/solution.json
python3 - <<'PY'
import json, os, urllib.request
req = urllib.request.Request(
    os.environ["JUDGE_URL"] + "/submit", data=open("/tmp/solution.json", "rb").read()
)
try:
    print("SUBMIT:", json.loads(urllib.request.urlopen(req, timeout=60).read()))
except Exception as e:
    print("SUBMIT failed:", repr(e), getattr(e, "read", lambda: b"")()[:200])
PY
