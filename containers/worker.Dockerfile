ARG BASE_IMAGE=python:3.11-slim-bookworm
FROM ${BASE_IMAGE}
USER root
RUN apt-get update && apt-get install -y --no-install-recommends build-essential bc dc libelf1 libnuma1 libx11-6 libxext6 libxt6 time && rm -rf /var/lib/apt/lists/*
WORKDIR /run
USER 65534:65534
ENV HOME=/tmp
ENV TMPDIR=/tmp
ENV VCS_TMPDIR=/tmp
CMD ["python3", "--version"]
