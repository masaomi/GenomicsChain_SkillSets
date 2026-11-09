# The container T is built in (design §6.3, O-5): the official Ruby 3.4.10 image pinned by
# digest, plus the Codex CLI at the operator's version. No credentials in any layer; auth.json
# is mounted read-only at run time and copied into a tmpfs, which docker commit does not keep.
FROM ruby:3.4.10@sha256:ce3b7a999d9e430e59e1a12456c631fbea3dd18948c89cf8a913c3566c77b2ae
RUN apt-get update \
 && apt-get install -y --no-install-recommends nodejs npm \
 && npm install -g @openai/codex@0.160.0 \
 && rm -rf /var/lib/apt/lists/* /root/.npm
WORKDIR /build
