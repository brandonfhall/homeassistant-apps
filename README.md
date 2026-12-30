# homeassistant-apps

Home Assistant apps I maintain for my own setup. Each one is a thin wrapper
around an official image, with as little access as it can work with.

- [Prometheus Node Exporter](prometheus_node_exporter/): host CPU, memory, disk
  and network metrics
- [SMART Exporter](smartctl_exporter/): drive health, including a SATA boot drive

## Install

[![Add this repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fbrandonfhall%2Fhomeassistant-apps)

Or by hand: in Home Assistant, open the app store, choose **Repositories** from the menu and
add `https://github.com/brandonfhall/homeassistant-apps`.
