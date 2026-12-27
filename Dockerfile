FROM otel/opentelemetry-collector-contrib:latest AS collector

FROM public.ecr.aws/docker/library/alpine:3.25 AS debug
# snyk-fix(20-Dec-2026): pinned busybox, busybox-binsh and ssl_client to >=1.38.0-r13 for SNYK-ALPINE325-BUSYBOX-24543456, SNYK-ALPINE325-BUSYBOX-24543454, SNYK-ALPINE325-BUSYBOX-24543455, SNYK-ALPINE325-BUSYBOX-24443779 — alpine:3.25.1 shipped 1.38.0-r9.
# snyk-fix TODO: remove this pin only once the base image ships busybox >= 1.38.0-r13 and every build pulls a fresh base (e.g. --pull in build-and-push.sh); re-scan alone won't show it.
RUN apk add --no-cache coreutils curl 'busybox>=1.38.0-r13' 'busybox-binsh>=1.38.0-r13' 'ssl_client>=1.38.0-r13'
COPY --from=collector /otelcol-contrib /otelcol-contrib

# Copy our configuration
COPY otelcol-config.yaml /etc/otelcol-config.yaml

# Expose the gRPC port
EXPOSE 4317

# Start the collector with our configuration
CMD ["/otelcol-contrib", "--config", "/etc/otelcol-config.yaml"]