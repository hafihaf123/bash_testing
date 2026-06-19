#!/usr/bin/env bash

set -euo pipefail

compare() {
    local output="$1"
    local expected="$2"

    if [[ "$output" == *"$expected"* ]]; then
        return 0
    else
        return 1
    fi
}
