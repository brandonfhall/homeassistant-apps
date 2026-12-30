#!/usr/bin/env bash
# Builds the app and checks it under the restrictions Home Assistant applies.
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tag="local/prometheus_node_exporter:test"
cid=""
vol="node-exporter-test-$$"
cleanup() {
  [[ -n "$cid" ]] && docker rm -f "$cid" >/dev/null 2>&1
  docker volume rm "$vol" >/dev/null 2>&1
  docker rmi "$tag" >/dev/null 2>&1
  true
}
trap cleanup EXIT
fail() { echo "FAIL: $1" >&2; [[ -n "$cid" ]] && docker logs "$cid" >&2; exit 1; }

expected="$(sed -n 's/^FROM .*:v\([0-9.]*\)@sha256:.*/\1/p' "$dir/Dockerfile")"
[[ -n "$expected" ]] || fail "base image is not pinned as :vX.Y.Z@sha256"

for platform in linux/amd64 linux/arm64; do
  docker buildx build --quiet --pull --platform "$platform" --load -t "$tag" "$dir" >/dev/null
  echo "ok: builds for $platform"
done

# Run the native architecture; the flags do not depend on it
docker buildx build --quiet --load -t "$tag" "$dir" >/dev/null
docker volume create "$vol" >/dev/null
cid="$(docker run -d --security-opt no-new-privileges -p 127.0.0.1::9100 -v "$vol:/data" "$tag")"
url="http://$(docker port "$cid" 9100/tcp | head -n1)/metrics"
metrics=""
for _ in $(seq 1 20); do metrics="$(curl -fsS "$url" 2>/dev/null)" && break; sleep 1; done
[[ -n "$metrics" ]] || fail "no response from $url"

grep -q "node_exporter_build_info{.*[{,]version=\"$expected\"" <<<"$metrics" || fail "not node_exporter $expected"
echo "ok: node_exporter $expected"
for m in node_cpu_seconds_total node_memory_MemAvailable_bytes node_load1 node_network_receive_bytes_total node_disk_io_time_seconds_total; do
  grep -q "^$m" <<<"$metrics" || fail "missing $m"
done
echo "ok: CPU, memory, load, network and disk I/O metrics"
mounts="$(sed -n 's/^node_filesystem_avail_bytes{.*mountpoint="\([^"]*\)".*/\1/p' <<<"$metrics")"
[[ "$mounts" == "/data" ]] || fail "expected only /data, got: $mounts"
echo "ok: only the data partition is reported"
[[ "$(docker inspect -f '{{.Config.User}}' "$tag")" == "nobody" ]] || fail "does not run as nobody"
echo "ok: runs as nobody"
