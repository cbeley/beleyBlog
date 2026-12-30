FROM node:24-bookworm-slim AS builder

WORKDIR /build
ENV NODE_ENV=production

COPY package.json yarn.lock .yarnrc.yml ./
COPY .yarn .yarn
RUN yarn install --immutable

# Block-lists are problematic. Ensure good use of layers
# and no problems running yarn docker:extractBuildCache by
# explicitly including only what we need.
# ordered to be optimistic about what layers may already
# be cached on the remote deployed server.

COPY src src
COPY gatsby-config.js gatsby-config.js
COPY gatsby-node.js gatsby-node.js
COPY static static
COPY content content
COPY .cache .cache
COPY public public

RUN yarn gatsby build

FROM ghcr.io/static-web-server/static-web-server:2

COPY --from=builder --chown=65534:65534 /build/public /public
COPY --chown=65534:65534 sws.toml /etc/sws.toml

USER 65534:65534
EXPOSE 8080

CMD ["--config-file", "/etc/sws.toml"]
