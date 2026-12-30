# Official Prometheus image, pinned by digest. It already runs as "nobody".
FROM quay.io/prometheus/node-exporter:v1.13.1@sha256:011e2d12c5bff759b90804bda642664775d7b4b127bf5148539bb82d3f590bb7

# The Supervisor bind-mounts the app's /data from the host's data partition, so
# its free space is the host's. Every other mount belongs to the container.
CMD ["--collector.filesystem.mount-points-include=^/data$"]
