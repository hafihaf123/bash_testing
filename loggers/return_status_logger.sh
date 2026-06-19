#!/usr/bin/env bash

set -euo pipefail

# shellcheck source=/home/passwd/Templates/bash_testing/loggers/common
source "${FRAMEWORK_DIR}/loggers/common"

log_failed() {
    local description="$1"
    local input="$2"
    local expected="$3"
    local return_status="$5"

    _log_description "$description"

    echo -e "${RED}FAIL${NC}"
    echo "  Input:"
    echo "    ${input//$'\n'/$'\n'    }"
    echo -e "  Expected exit code ${GREEN}${expected}${NC}, got ${RED}${return_status}${NC}"
}

log_success() {
    _log_description "$1"
    echo -e "${GREEN}PASS${NC}"
}

log_results() {
    local passed="$1"
    local total="$2"

    local failed
    failed=$((total - passed))

    echo
    echo -e "All tests completed. Passed ${GREEN}${passed}${NC}/${total} (${RED}${failed}${NC} failed)"
}
