#!/usr/bin/env bash

set -euo pipefail

test_runner() {
    local cmd="$1"
    local args="$2"

    eval "$cmd $args" 2>&1
    return $?
}
