FROM jenkins/inbound-agent:latest-jdk21
USER root
RUN apt-get update && apt-get install -y awscli && rm -rf /var/lib/apt/lists/*
COPY --from=docker:cli /usr/local/bin/docker /usr/local/bin/docker
COPY --from=node:22-bookworm-slim /usr/local/ /usr/local/
