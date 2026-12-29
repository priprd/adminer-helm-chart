#!/usr/bin/env bash
set -euo pipefail

: "${CHART_VERSION:?CHART_VERSION must be set by semantic-release}"
: "${GITHUB_REPOSITORY_OWNER:?GITHUB_REPOSITORY_OWNER must be set by GitHub Actions}"

package=".cr-release-packages/adminer-${CHART_VERSION}.tgz"
mkdir -p .cr-release-packages
helm package . --destination .cr-release-packages
helm push "$package" "oci://ghcr.io/${GITHUB_REPOSITORY_OWNER,,}/charts"
