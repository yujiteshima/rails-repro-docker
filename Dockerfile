# rails-repro-docker / Dockerfile
# Debian slim is chosen over Alpine to avoid musl-related build surprises.
FROM ruby:3.3-slim

ENV APP_HOME=/workspace     BUNDLE_PATH=/bundle     BUNDLE_APP_CONFIG=/bundle     BUNDLE_BIN=/bundle/bin     PATH=/bundle/bin:$PATH

# Install OS deps (build tools, git, curl, tzdata); Node is optional (we skip JS by default)
RUN apt-get update -y && apt-get install -y --no-install-recommends \
      build-essential git curl ca-certificates tzdata \
      libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Preinstall bundler & rails for fast scaffolding
RUN gem install bundler:2.5.13 rails:7.2.1

WORKDIR $APP_HOME
# Create mount points for app and bundle cache
VOLUME ["/workspace", "/bundle"]

# Entrypoint keeps container alive and provides a helper shell
COPY scripts/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash"]
