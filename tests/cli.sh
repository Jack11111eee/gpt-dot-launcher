#!/bin/sh
set -eu

project_dir=$(CDPATH='' cd "$(dirname "$0")/.." && pwd -P)
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' 0
test_dir=$(CDPATH='' cd "$test_dir" && pwd -P)
mkdir "$test_dir/bin" "$test_dir/fixture-home"
mkdir -p "$test_dir/fixture-home/Library/Application Support"
ln -s "$project_dir/bin/gpt-dot" "$test_dir/bin/gpt-dot"

cat > "$test_dir/bin/uname" <<'MOCK'
#!/bin/sh
[ "$#" -eq 1 ] && [ "$1" = "-s" ] || exit 99
printf '%s\n' "$TEST_PLATFORM"
MOCK

cat > "$test_dir/bin/open" <<'MOCK'
#!/bin/sh
[ "${GPT_DOT_ADAPTER+x}${GPT_DOT_STATE_DIR+x}" = '' ] || exit 98
[ "$NORMAL_SENTINEL" = 'normal config' ] || exit 97
printf '%s\n' "$@" >> "$TEST_OPEN_LOG"
exit "$TEST_OPEN_STATUS"
MOCK

cat > "$test_dir/local adapter" <<'FIXTURE'
#!/bin/sh
set -eu
[ "$#" -eq 2 ] && [ "$PWD" = "$1" ]
[ "${NORMAL_SENTINEL+x}${NORMAL_CONFIG_SENTINEL+x}${GPT_DOT_ADAPTER+x}${GPT_DOT_STATE_DIR+x}" = '' ]
[ -z "$(/bin/ls -A "$1")" ] || [ -f "$1/settings" ]
printf '%s\n' "$2" > "$1/last-mode"
if [ ! -e "$1/settings" ]; then
    printf '%s\n' 'new Dot configuration' > "$1/settings"
fi
printf '%s\n' 'Dot adapter invoked'
FIXTURE

cat > "$test_dir/failing adapter" <<'FIXTURE'
#!/bin/sh
printf '%s\n' 'adapter refused to open'
exit 17
FIXTURE

chmod +x "$test_dir/bin/uname" "$test_dir/bin/open" \
    "$test_dir/local adapter" "$test_dir/failing adapter"

run_isolated() {
    env -i PATH="$test_dir/bin" HOME="$test_dir/fixture-home" \
        TEST_PLATFORM="${platform:-Darwin}" \
        TEST_OPEN_STATUS="${open_status:-0}" TEST_OPEN_LOG="$test_dir/open.log" \
        NORMAL_SENTINEL='normal config' NORMAL_CONFIG_SENTINEL='synthetic normal configuration' \
        GPT_DOT_ADAPTER="$adapter" GPT_DOT_STATE_DIR="$state" \
        gpt-dot "$@"
}

check() {
    label=$1
    expected_status=$2
    expected_text=$3
    expected_args=$4
    shift 4

    : > "$test_dir/open.log"
    actual_status=0
    output=$(run_isolated "$@" 2>&1) || actual_status=$?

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
adapter=''
state="$test_dir/Dot state"
check 'no adapter has no normal-app fallback' 69 'Set GPT_DOT_ADAPTER' ''
check 'status requires an adapter' 69 'Set GPT_DOT_ADAPTER' '' status
check 'normal can run without an adapter' 0 '' "$background_args" normal
[ ! -e "$state" ]
adapter="$test_dir/local adapter"
check 'normal strips Dot settings and keeps normal environment' 0 '' "$foreground_args" normal --foreground
check 'status before first start is read-only' 0 'will be created' '' status
[ ! -e "$state" ]
check 'default launch uses a blank Dot profile' 0 'Dot adapter invoked' ''
[ "$(cat "$state/profile/last-mode")" = 'background' ]
[ "$(/usr/bin/stat -f %Lp "$state/profile")" = '700' ]
printf '%s\n' 'independent Dot preferences' > "$state/profile/settings"
check 'foreground start reuses the same Dot profile' 0 'Dot adapter invoked' '' start --foreground
[ "$(cat "$state/profile/last-mode")" = 'foreground' ]
[ "$(cat "$state/profile/settings")" = 'independent Dot preferences' ]
check 'status after start reports a profile' 0 'profile is ready' '' status
managed_state=$state

state="$test_dir/normal settings"
mkdir "$state"
printf '%s\n' 'existing normal state' > "$state/preferences"
check 'existing unmanaged state is rejected' 69 'could not be verified' '' start
[ "$(cat "$state/preferences")" = 'existing normal state' ]
[ ! -e "$state/profile" ]
state="$test_dir/managed alias"
ln -s "$managed_state" "$state"
check 'symlink to a managed root is rejected' 69 'could not be verified' '' start
state="$test_dir/unset parent/state"
check 'missing state parent is rejected' 69 'Create a parent directory' '' start
state='relative'
check 'relative profile path is rejected' 69 'Set GPT_DOT_STATE_DIR' '' start
state=''
check 'default state path is separate under the fixture home' 0 'Dot adapter invoked' '' start
[ -f "$test_dir/fixture-home/Library/Application Support/GPT Dot Launcher/profile/settings" ]

adapter="$test_dir/failing adapter"
check 'adapter reports its own failure without falling back' 17 'adapter refused to open' '' start
adapter='relative-adapter'
check 'relative adapter path is rejected' 69 'Set GPT_DOT_ADAPTER' '' start
check 'long help' 0 'Usage:' '' --help
check 'short help' 0 'Usage:' '' -h
check 'help command' 0 'Examples:' '' help
check 'start help' 0 'Usage:' '' start --help
check 'normal help' 0 'Usage:' '' normal --help
check 'unknown command' 64 'Unknown command' '' unknown
check 'unknown start option' 64 'Unknown launch option' '' start --other
check 'extra start arguments' 64 'Launch accepts one option' '' start --foreground extra
check 'extra help arguments' 64 'Help takes no arguments' '' --help extra
check 'extra status arguments' 64 'Status takes no arguments' '' status extra
check 'legacy stop' 69 'quit the Dot instance' '' stop
check 'legacy restart' 69 'gpt-dot start' '' restart
check 'extra legacy arguments' 64 'Unexpected arguments' '' stop extra
platform=Linux
check 'non-macOS launch' 69 'requires macOS' '' normal
check 'non-macOS help' 0 'Usage:' '' --help
unset platform
open_status=7
check 'normal launch failure' 1 'Could not open /Applications/ChatGPT.app.' "$background_args" normal
