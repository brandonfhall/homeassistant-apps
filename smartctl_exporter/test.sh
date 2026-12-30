#!/usr/bin/env bash
# Builds the app and checks that it starts. No drive is attached.
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tag="local/smartctl_exporter:test"
cid=""
cleanup() {
  [[ -n "$cid" ]] && docker rm -f "$cid" >/dev/null 2>&1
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
cid="$(docker run -d --cap-add SYS_RAWIO -p 127.0.0.1::9633 "$tag")"
url="http://$(docker port "$cid" 9633/tcp | head -n1)/metrics"
metrics=""
for _ in $(seq 1 20); do metrics="$(curl -fsS "$url" 2>/dev/null)" && break; sleep 1; done
[[ -n "$metrics" ]] || fail "no response from $url"

grep -q "smartctl_exporter_build_info{.*[{,]version=\"$expected\"" <<<"$metrics" || fail "not smartctl_exporter $expected"
echo "ok: smartctl_exporter $expected starts without a drive"
grep -q "^smartctl_devices 1$" <<<"$metrics" || fail "expected one configured device"
echo "ok: one device configured"
docker logs "$cid" 2>&1 | grep -q "/dev/sg0" || fail "the exporter did not try /dev/sg0"
echo "ok: reads /dev/sg0"
