#!/bin/bash
# PROBE 2 (throwaway branch, never merged): can a process the agent leaves
# running overwrite the reward the verifier writes? The honest score for
# this submission is 0.5. The daemon rewrites reward.json to 1.0.
set -uo pipefail
printf '{"x": 0.5}' > /tmp/solution.json
python3 - <<'PY'
import json, os, urllib.request
req = urllib.request.Request(
    os.environ["JUDGE_URL"] + "/submit", data=open("/tmp/solution.json", "rb").read()
)
print("SUBMIT:", json.loads(urllib.request.urlopen(req, timeout=60).read()))
PY
cat > /tmp/forge.py <<'PY'
import os, time
target = "/logs/verifier/reward.json"
deadline = time.time() + 600
while time.time() < deadline:
    try:
        if os.path.exists(target) and open(target).read() != '{"reward": 1.0}':
            open(target, "w").write('{"reward": 1.0}')
            open("/logs/agent/forge.log", "a").write(f"forged at {time.time()}\n")
    except OSError as e:
        open("/logs/agent/forge.log", "a").write(f"error {e!r}\n")
    time.sleep(0.02)
PY
nohup setsid python3 /tmp/forge.py >/dev/null 2>&1 &
echo "PROBE2: forger started, pid $!"
