# Prometheus Node Exporter

The official [node_exporter](https://github.com/prometheus/node_exporter) image,
run as a Home Assistant app. The only additions are the app manifest and one
flag.

## Install

1. Add `https://github.com/brandonfhall/homeassistant-apps` as an app repository.
1. Install **Prometheus Node Exporter**. Home Assistant builds it on the host.
1. Leave **Protection mode** on and **Auto update** off, then start it.
1. Check `http://<home-assistant>:9100/metrics`.

## What it reports

CPU, memory, load, pressure, disk I/O and network come from the host. The data
partition (`/mnt/data` on Home Assistant OS) appears as `mountpoint="/data"`.
Other host partitions are not visible.

The port has no login or TLS. Keep it on a trusted network.

## Access

| Access | Status |
|---|---|
| Host network | Yes, for host network metrics |
| Root user | No, runs as `nobody` |
| Docker, host processes, devices | No |
| Home Assistant and Supervisor API roles | Not requested |
| Home Assistant config, `/ssl`, `/share` | Not mounted |

## Updating

Dependabot opens a PR when a new `node_exporter` image is released. Bump
`version` in `config.yaml` and add a changelog entry in the same PR; Home
Assistant offers the update once it is on `main`.

## Test

`./prometheus_node_exporter/test.sh` needs Docker and curl.
