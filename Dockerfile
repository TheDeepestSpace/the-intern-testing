# CI image (minimal, used to run automated checks)
FROM ubuntu:22.04 AS ci
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
    ca-certificates curl xz-utils git sudo dumb-init && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home dev && \
    usermod --append --groups sudo dev && \
    echo '%sudo ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

ARG NODE_VERSION=22.14.0
ARG NODE_STANDALONE_NAME=node-v${NODE_VERSION}-linux-x64.tar.xz
RUN cd /tmp && \
    curl -fsSLO https://nodejs.org/dist/v${NODE_VERSION}/${NODE_STANDALONE_NAME} && \
    curl -fsSLO https://nodejs.org/dist/v${NODE_VERSION}/SHASUMS256.txt && \
    grep " ${NODE_STANDALONE_NAME}\$" SHASUMS256.txt | sha256sum -c - && \
    tar -xJf ${NODE_STANDALONE_NAME} -C /usr/local --strip-components=1 --no-same-owner && \
    chmod -R a+rX /usr/local/bin /usr/local/lib/node_modules /usr/local/include /usr/local/share && \
    rm ${NODE_STANDALONE_NAME} SHASUMS256.txt

ENTRYPOINT ["/usr/bin/dumb-init", "--"]

USER dev
WORKDIR /workspace

# Devcontainer image (adds developer conveniences on top of the CI image)
FROM ci AS dev

USER root
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    zsh vim less man && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

USER dev
