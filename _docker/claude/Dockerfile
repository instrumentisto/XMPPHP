FROM debian:stable

RUN apt-get update && apt-get install -y curl git

ENV PATH="/root/.local/bin:${PATH}"

RUN curl -fsSL https://claude.ai/install.sh | bash
