#!/usr/bin/env bash
set -e
MIRROR=https://www.stunnel.org/downloads
# releases other than the current one are moved here
ARCHIVE=https://www.stunnel.org/archive/5.x

fetch() {
    curl -fsSL --proto '=https' --tlsv1.2 "$1"
}

dl() {
    local -r ver=$1
    local -r file=stunnel-${ver}.tar.gz
    local url=$MIRROR/${file}.sha256
    local sums
    if ! sums=$(fetch "$url" 2>/dev/null); then
        url=$ARCHIVE/${file}.sha256
        if ! sums=$(fetch "$url" 2>/dev/null); then
            echo "ERROR: no checksum file for ${file} in ${MIRROR} or ${ARCHIVE}" >&2
            exit 1
        fi
    fi
    local hash
    hash=$(printf '%s\n' "$sums" | awk -v f="$file" '$2 == f || $2 == "*" f { print $1 }')
    if [[ ! $hash =~ ^[0-9a-f]{64}$ ]]; then
        echo "ERROR: no valid sha256 for ${file} at ${url}" >&2
        exit 1
    fi
    printf "  # %s\n" "$url"
    printf "  '%s': sha256:%s\n" "$ver" "$hash"
}

for v in "${@:-5.82}"; do
    dl "$v"
done
