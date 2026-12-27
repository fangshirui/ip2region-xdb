#!/usr/bin/env bash
# Resolve the public GeoLite release once; stdout contains only the tag.
set -euo pipefail

tag="${1:-}"
if [[ -z "$tag" || "$tag" == null ]]; then
    latest_url="https://github.com/P3TERX/GeoLite.mmdb/releases/latest"
    if ! result="$(curl --head --location --fail --silent --show-error \
        --retry 2 --connect-timeout 10 --max-time 60 \
        --output /dev/null --write-out '%{http_code} %{url_effective}' \
        "$latest_url")"; then
        printf 'Failed to resolve GeoLite release: %s\n' "$result" >&2
        exit 1
    fi
    if [[ "$result" =~ ^200\ https://github\.com/P3TERX/GeoLite\.mmdb/releases/tag/([0-9]{4}\.[0-9]{2}\.[0-9]{2})$ ]]; then
        tag="${BASH_REMATCH[1]}"
    else
        printf 'Unexpected GeoLite release response: %s\n' "$result" >&2
        exit 1
    fi
fi

if [[ ! "$tag" =~ ^[0-9]{4}\.[0-9]{2}\.[0-9]{2}$ ]]; then
    printf 'Invalid GeoLite release tag: %s\n' "$tag" >&2
    exit 1
fi
printf '%s\n' "$tag"
