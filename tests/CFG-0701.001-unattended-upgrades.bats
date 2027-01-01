#!/usr/bin/env bats

SCRIPT="${BATS_TEST_DIRNAME}/../bin/CFG-0701.001-unattended-upgrades.sh"

setup() {
    TEST_TMP="$(mktemp -d)"
    SHIM_BIN="${TEST_TMP}/bin"
    mkdir -p "${SHIM_BIN}"
    export CALLS_LOG="${TEST_TMP}/calls.log"
    : > "${CALLS_LOG}"

    cat <<'SHIM' > "${SHIM_BIN}/logger"
#!/usr/bin/env bash
printf 'logger %s
' "$*" >> "${CALLS_LOG}"
exit 0
SHIM
    chmod +x "${SHIM_BIN}/logger"

    export LOG_FILE="${TEST_TMP}/logs/automation.log"
    export STATE_DIR="${TEST_TMP}/state"
}

teardown() {
    rm -rf "${TEST_TMP}"
}

@test "script exists, is executable, and passes bash syntax check" {
    [ -f "${SCRIPT}" ]
    [ -x "${SCRIPT}" ]
    run bash -n "${SCRIPT}"
    [ "${status}" -eq 0 ]
}

@test "--help prints usage and exits 0" {
    run "${SCRIPT}" --help
    [ "${status}" -eq 0 ]
    [[ "${output}" == *"Usage:"* ]]
}

@test "unknown option exits non-zero with error message" {
    run "${SCRIPT}" --unknown-flag
    [ "${status}" -ne 0 ]
    [[ "${output}" == *"Unknown option"* ]]
}

@test "non-root execution is rejected with exit code 1" {
    if [[ "${EUID}" -eq 0 ]]; then
        skip "test runner is already root"
    fi
    run "${SCRIPT}" --dry-run
    [ "${status}" -eq 1 ]
    [[ "${output}" == *"must run as root"* ]]
}

@test "--dry-run succeeds without installing apt drop-in or creating state" {
    cat <<'SHIM' > "${SHIM_BIN}/install"
#!/usr/bin/env bash
printf 'install %s
' "$*" >> "${CALLS_LOG}"
exit 0
SHIM
    chmod +x "${SHIM_BIN}/install"

    run env PATH="${SHIM_BIN}:${PATH}" fakeroot "${SCRIPT}" --dry-run
    [ "${status}" -eq 0 ]
    [ ! -d "${STATE_DIR}" ]
    [ ! -f "${LOG_FILE}" ]
    ! grep -q "^install " "${CALLS_LOG}"
}

@test "apply path installs unattended-upgrades apt drop-in" {
    cat <<'SHIM' > "${SHIM_BIN}/install"
#!/usr/bin/env bash
printf 'install %s
' "$*" >> "${CALLS_LOG}"
if [[ "$1" == "-d" ]]; then
    shift 3
    mkdir -p "$@"
fi
exit 0
SHIM
    chmod +x "${SHIM_BIN}/install"

    run env PATH="${SHIM_BIN}:${PATH}" fakeroot "${SCRIPT}"
    [ "${status}" -eq 0 ]
    grep -q "install -m 0644 .* /etc/apt/apt.conf.d/52baseline-unattended-upgrades" "${CALLS_LOG}"
}
