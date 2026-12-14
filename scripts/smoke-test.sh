#!/usr/bin/env bash
# Opens the site in headless Chrome without WebGL and checks that the content
# renders. Guards against the blank page of portfolio3d#8.
#
# The container runs with the same restrictions as the cluster.
# Usage: scripts/smoke-test.sh <image>
# Environment: CHROME, the browser command (default: first one found)
set -euo pipefail

image="${1:?usage: smoke-test.sh <image>}"
chrome="${CHROME:-$(command -v google-chrome chromium chromium-browser | head -n 1 || true)}"
[[ -n "$chrome" ]] || { echo "error: Chrome or Chromium is required" >&2; exit 1; }

# Under $HOME because a snap-packaged Chromium cannot write to /tmp.
work="$(mktemp -d "$HOME/portfolio3d-smoke.XXXXXX")"
container="$(docker run -d --user 101 --cap-drop ALL --read-only --tmpfs /tmp -p 127.0.0.1::80 "$image")"
trap 'docker rm -f "$container" > /dev/null; rm -rf "$work"' EXIT

url="http://$(docker port "$container" 80/tcp)"
curl --silent --show-error --fail --retry 10 --retry-delay 1 --retry-all-errors --output /dev/null "$url"

timeout 90 "$chrome" --headless=new --no-first-run --user-data-dir="$work/profile" \
  --use-gl=disabled --virtual-time-budget=15000 --dump-dom "$url" \
  > "$work/dom.html" 2> "$work/chrome.log" || { tail -n 20 "$work/chrome.log" >&2; exit 1; }

failed=0
for expected in 'Alexsandro</span>' 'id="about"' 'id="projects"' 'alt="HTML 5"'; do
  if grep -qF "$expected" "$work/dom.html"; then
    echo "ok: $expected"
  else
    echo "missing: $expected" >&2
    failed=1
  fi
done
# The plain icon above only renders when WebGL is really unavailable.
[[ "$failed" == 0 ]] && echo "smoke test passed: content renders without WebGL"
exit "$failed"
