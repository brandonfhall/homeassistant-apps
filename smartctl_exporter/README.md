# SMART Exporter

The official
[smartctl_exporter](https://github.com/prometheus-community/smartctl_exporter)
image, run as a Home Assistant app. It reports the health of the first SATA
drive, including the one Home Assistant boots from.

## Install

1. Add `https://github.com/brandonfhall/homeassistant-apps` as an app repository.
1. In **Settings > System > Hardware > All hardware**, check that `/dev/sg0` is
   listed.
1. Install **SMART Exporter** and start it. Home Assistant builds it on the host.
1. Check that `http://<home-assistant>:9633/metrics` has a `smartctl_device` line
   with your drive's model.

The port has no login or TLS, and the metrics include the drive's serial number.
Keep it on a trusted network.

## Why `/dev/sg0`

Home Assistant never gives an app the storage device of its boot drive.
`/dev/sg0` is the same drive's control channel, which takes commands instead of
file reads, and `smartctl` needs only that.

NVMe drives are not supported: they use `/dev/nvme0` and need `SYS_ADMIN`.

## Access

| Access | Status |
|---|---|
| Drive control channel (`/dev/sg0`) | Yes |
| Raw drive commands (`SYS_RAWIO`) | Yes. Linux has no health-only version: this also permits commands that write or erase |
| Root user | Yes, required for both of the above |
| Protection mode | Always on, so Home Assistant shows no switch for it |
| Docker, host processes, host network | No |
| Home Assistant config, `/ssl`, `/share` | Not mounted |

## Updating

Dependabot opens a PR when a new `smartctl_exporter` image is released. Bump
`version` in `config.yaml` and add a changelog entry in the same PR; Home
Assistant offers the update once it is on `main`.

## Test

`./smartctl_exporter/test.sh` needs Docker and curl. It has no drive to read, so
it covers the build and startup only.
