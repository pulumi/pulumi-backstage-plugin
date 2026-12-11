#!/usr/bin/env bash
# Builds and publishes the plugin in the current directory to npm.
#
# Authentication uses npm trusted publishing (OIDC) from GitHub Actions, so no
# npm token is needed: https://docs.npmjs.com/trusted-publishers
# Yarn cannot publish with trusted publishing, so yarn builds and packs the
# plugin (`yarn pack` also resolves `workspace:` dependencies) and the npm CLI
# (>= 11.5.1) publishes the resulting tarball.

set -euo pipefail
set -x

# e.g.
# v0.6.0 for a tag
# v0.6.0-1-gf0a2b3c for some non-tagged commit
NEW_VERSION=$(git describe --always --tags --match "v*")

# npm requires that leading v to be stripped to be "valid semver"
# e.g. 0.6.0
STRIPPED_NEW_VERSION=$(echo "$NEW_VERSION" | sed -e 's/^v//')

jq --arg new_version "$STRIPPED_NEW_VERSION" '.version = $new_version' package.json > tmp.json && mv tmp.json package.json

yarn clean
yarn tsc
yarn build

yarn pack --out package.tgz

npm publish ./package.tgz --tag latest --access public
