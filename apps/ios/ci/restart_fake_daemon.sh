#!/usr/bin/env bash
set -euo pipefail

host=${1:-100.64.0.2}
port=${2:-7517}
pid_file=${RUNNER_TEMP:?RUNNER_TEMP is required}/fake_daemon.pid
log_file=$RUNNER_TEMP/fake_daemon.log
health_url="http://$host:$port/v1/health"

if [[ -s "$pid_file" ]]; then
  kill "$(cat "$pid_file")" 2>/dev/null || true
  for _ in $(seq 1 10); do
    if ! curl -fsS --max-time 2 "$health_url" >/dev/null 2>&1; then break; fi
    sleep 1
  done
  if curl -fsS --max-time 2 "$health_url" >/dev/null 2>&1; then
    echo '::error::The previous fake daemon did not stop'
    exit 1
  fi
fi

python3 apps/ios/ci/fake_daemon.py --host "$host" --port "$port" >> "$log_file" 2>&1 &
echo $! > "$pid_file"
for _ in $(seq 1 20); do
  if curl -fsS --max-time 2 "$health_url" >/dev/null 2>&1; then
    curl -fsS --max-time 2 "$health_url"
    exit 0
  fi
  sleep 1
done
echo '::error::The fake daemon did not become healthy'
exit 1
