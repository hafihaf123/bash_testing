#!/usr/bin/env bash

set -euo pipefail

readonly GREEN='\033[0;32m'
export GREEN
readonly RED='\033[0;31m'
export RED
readonly NC='\033[0m' # No Color
export NC

DEFAULT_DIR="$(cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly FRAMEWORK_DIR="${BASH_TESTING_DIR:-$DEFAULT_DIR}"
export FRAMEWORK_DIR

RUNNER=""
MATCHER=""
LOGGER=""
BINARY=""
passed=0
total=0

_load_module() {
    local module_name="$1"
    local dir_name="$2"
    local new_val="$3"

    if [[ "${!module_name}" == "$new_val" ]]; then
        return 0
    fi

    if [[ ! -f "${FRAMEWORK_DIR}/${dir_name}/${new_val}.sh" ]]; then
        echo -e "${RED}Error: ${module_name} '${new_val}': module not found${NC}"
        echo "Available ${dir_name}:"
        if [[ -d "${FRAMEWORK_DIR}/${dir_name}" ]]; then
            for file in "${FRAMEWORK_DIR}/${dir_name}"/*.sh; do
                filename=$(basename "$file" .sh)
                echo "  ${filename}"
            done
        else
            echo "  (directory ${dir_name} not found)"
        fi
        exit 1
    fi

    printf -v "$module_name" "%s" "$new_val"
    # shellcheck source=/dev/null
    source "${FRAMEWORK_DIR}/${dir_name}/${new_val}.sh"
}

set_binary() {
    local binary="$1"
    if [[ ! -x "$binary" ]]; then
        echo -e "${RED}Error: BINARY '${binary}' is not executable or not found.${NC}\n"
        exit 1
    fi
    BINARY="$binary"
}

set_runner() {
    _load_module "RUNNER" "runners" "${1-}"
}

set_matcher() {
    _load_module "MATCHER" "matchers" "${1:-}"
}

set_logger() {
    _load_module "LOGGER" "loggers" "${1:-}"
}

_check_module() {
    local module_name="$1"
    local module_value="$2"

    if [[ -z "$module_value" ]]; then
        echo -e "${RED}Error: no value specified for module: ${module_name}${NC}"
        echo "You can specify the module using 'set_${module_name,,}'"
        exit 1
    fi
}

run_test() {
    local input="$1"
    local expected="$2"
    local description="${3:-No description}"

    _check_module "RUNNER" "$RUNNER"
    _check_module "MATCHER" "$MATCHER"
    _check_module "LOGGER" "$LOGGER"

    total=$((total + 1))

    local output
    local return_status

    if declare -F setup >/dev/null; then setup; fi

    set +e
    output=$(test_runner "$BINARY" "$input")
    return_status=$?
    set -e

    if declare -F teardown >/dev/null; then teardown; fi

    if compare "$output" "$expected" $return_status; then
        log_success "$description"
        passed=$((passed + 1))
    else
        log_failed "$description" "$input" "$expected" "$output" "$return_status"
    fi
}

report_results() {
    log_results $passed $total
}
