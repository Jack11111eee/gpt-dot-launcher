#!/bin/sh
set -eu

project_dir=$(CDPATH='' cd "$(dirname "$0")/.." && pwd -P)
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' 0
mkdir "$test_dir/bin"
ln -s "$project_dir/bin/gpt-dot" "$test_dir/bin/gpt-dot"

cat > "$test_dir/bin/uname" <<'MOCK'
#!/bin/sh
[ "$#" -eq 1 ] && [ "$1" = "-s" ] || exit 99
printf '%s\n' "$TEST_PLATFORM"
MOCK

cat > "$test_dir/bin/open" <<'MOCK'
#!/bin/sh
printf '%s\n' "$@" >> "$TEST_OPEN_LOG"
if [ "$TEST_OPEN_STATUS" -ne 0 ]; then
    printf '%s\n' 'simulated Launch Services error' >&2
fi
exit "$TEST_OPEN_STATUS"
MOCK
chmod +x "$test_dir/bin/uname" "$test_dir/bin/open"

check() {
    label=$1
    expected_status=$2
    expected_text=$3
    expected_args=$4
    shift 4

    : > "$test_dir/open.log"
    actual_status=0
    output=$(env -i PATH="$test_dir/bin" TEST_PLATFORM="${platform:-Darwin}" \
        TEST_OPEN_STATUS="${open_status:-0}" TEST_OPEN_LOG="$test_dir/open.log" \
        gpt-dot "$@" 2>&1) || actual_status=$?

    if [ "$actual_status" -ne "$expected_status" ]; then
        printf 'FAIL %s: expected exit %s, got %s\n%s\n' \
            "$label" "$expected_status" "$actual_status" "$output" >&2
        exit 1
    fi
    case "$output" in
        *"$expected_text"*) ;;
        *) printf 'FAIL %s: expected output to contain %s\n' "$label" "$expected_text" >&2; exit 1 ;;
    esac
    if [ "$(cat "$test_dir/open.log")" != "$expected_args" ]; then
        printf 'FAIL %s: unexpected open arguments\n' "$label" >&2
        exit 1
    fi
    printf 'PASS %s\n' "$label"
}

background_args=$(printf '%s\n' -g -a /Applications/ChatGPT.app)
foreground_args=$(printf '%s\n' -a /Applications/ChatGPT.app)
check 'default launch' 0 '' "$background_args"
check 'explicit start' 0 '' "$background_args" start
check 'foreground launch' 0 '' "$foreground_args" start --foreground
check 'long help' 0 'Usage:' '' --help
check 'short help' 0 'Usage:' '' -h
check 'help command' 0 'Examples:' '' help
check 'start help' 0 'Usage:' '' start --help
check 'unknown command' 64 'Unknown command' '' unknown
check 'unknown start option' 64 'Unknown start option' '' start --other
check 'extra start arguments' 64 'Start accepts one option' '' start --foreground extra
check 'extra help arguments' 64 'Help takes no arguments' '' --help extra
check 'legacy status' 69 'Check Computers' '' status
check 'legacy stop' 69 'Quit ChatGPT' '' stop
check 'legacy restart' 69 'gpt-dot start' '' restart
check 'extra legacy arguments' 64 'Unexpected arguments' '' stop extra
platform=Linux
check 'non-macOS launch' 69 'macOS desktop session' ''
check 'non-macOS help' 0 'Usage:' '' --help
unset platform
open_status=7
check 'launch failure' 1 'Could not open /Applications/ChatGPT.app.' "$background_args" start
