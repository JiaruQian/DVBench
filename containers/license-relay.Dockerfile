ARG BASE_IMAGE=debian:bookworm-slim
FROM ${BASE_IMAGE}
USER root
RUN apt-get update && apt-get install -y --no-install-recommends socat python3 && rm -rf /var/lib/apt/lists/*
COPY containers/license-relay.py /relay.py
USER 65534:65534
ENTRYPOINT ["python3", "-B", "/relay.py"]
