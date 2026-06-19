#!/usr/bin/env bash

set -euo pipefail

compare() {
    local expected="$2"
    local return_status="$3"

    if [[ $return_status -eq $expected ]]; then
        return 0
    else
        return 1
    fi
}
