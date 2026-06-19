#!/usr/bin/env bash

set -euo pipefail

test_runner() {
    local cmd="$1"
    local input="$2"

    $cmd <<<"$input" 2>&1
    return $?
}
