# Blood compiler + Clang, so nothing has to be installed on the host.
FROM debian:trixie-slim AS toolchain
ARG BLOOD_VERSION=0.0.26
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl clang lld git libc6-dev \
 && rm -rf /var/lib/apt/lists/*
RUN set -eu; base="https://github.com/anomalyco/blood/releases/download/v${BLOOD_VERSION}"; \
    a="blood-${BLOOD_VERSION}-linux-x86_64.tar.gz"; cd /tmp; \
    curl -fsSLO "$base/$a"; curl -fsSLO "$base/SHA256SUMS.txt"; \
    grep "  $a\$" SHA256SUMS.txt | sha256sum -c -; \
    mkdir -p /opt/blood; tar -xzf "$a" -C /opt/blood; rm -f "$a" SHA256SUMS.txt
ENV PATH=/opt/blood:$PATH BLOOD_TOOLCHAIN=local
RUN blood --version && clang --version

FROM toolchain AS build
WORKDIR /app
COPY workspace.blood package.lock ./
COPY wire ./wire
COPY server ./server
COPY page ./page
RUN blood pkg fetch \
 && blood build vein.main -o /vein \
 && blood build page.root -o /page.wasm --emit cdylib --target wasm32-unknown-unknown --opt z

FROM debian:trixie-slim
COPY --from=build /vein /usr/local/bin/vein
COPY static /srv/vein
COPY --from=build /page.wasm /srv/vein/page.wasm
ENV WEB_DIR=/srv/vein PORT=8080 MQTT_HOST=mosquitto
USER nobody
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/vein"]
