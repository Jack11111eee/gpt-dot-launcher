#!/bin/sh
set -eu

project_dir=$(CDPATH='' cd "$(dirname "$0")/.." && pwd -P)
test_dir=$(mktemp -d)
test_dir=$(CDPATH='' cd "$test_dir" && pwd -P)
normal_profile="$test_dir/normal profile"
dot_root="$test_dir/independent Dot state"
dot_profile="$dot_root/profile"
normal_job=''
dot_job=''

cleanup() {
    # Release only our fixture processes. Never signal a GUI process.
    [ ! -d "$normal_profile" ] || : > "$normal_profile/release"
    [ ! -d "$dot_profile" ] || : > "$dot_profile/release"
    [ -z "$normal_job" ] || wait "$normal_job" || :
    [ -z "$dot_job" ] || wait "$dot_job" || :
    rm -rf "$test_dir"
}
trap cleanup 0

mkdir "$test_dir/bin" "$test_dir/fixture-home" "$normal_profile"
ln -s "$project_dir/bin/gpt-dot" "$test_dir/bin/gpt-dot"
ln -s /usr/bin/uname "$test_dir/bin/uname"
printf '%s\n' 'original normal settings' > "$normal_profile/settings"

cat > "$test_dir/bin/open" <<'FIXTURE'
#!/bin/sh
set -eu
[ "$#" -eq 3 ]
[ "$1" = '-g' ] && [ "$2" = '-a' ] && [ "$3" = '/Applications/ChatGPT.app' ]
[ "${GPT_DOT_ADAPTER+x}${GPT_DOT_STATE_DIR+x}" = '' ]
exec "$TEST_WORKER" "$TEST_NORMAL_PROFILE" normal
FIXTURE

cat > "$test_dir/instance-worker" <<'FIXTURE'
#!/bin/sh
set -eu
profile=$1
case "$2" in
    normal)
        [ "$NORMAL_SENTINEL" = 'normal launch environment' ]
        [ "$(/bin/cat "$profile/settings")" = 'original normal settings' ]
        ;;
    background)
        [ "${NORMAL_SENTINEL+x}${TEST_NORMAL_PROFILE+x}${TEST_WORKER+x}" = '' ]
        [ -z "$(/bin/ls -A "$profile")" ]
        printf '%s\n' 'new Dot settings' > "$profile/settings"
        ;;
    *) exit 99 ;;
esac

printf '%s\n' "$$" > "$profile/ready"
attempt=0
while [ ! -e "$profile/release" ] && [ "$attempt" -lt 100 ]; do
    /bin/sleep 0.1
    attempt=$((attempt + 1))
done
[ -e "$profile/release" ]
FIXTURE

chmod +x "$test_dir/bin/open" "$test_dir/instance-worker"

launch() {
    env -i PATH="$test_dir/bin" HOME="$test_dir/fixture-home" \
        GPT_DOT_ADAPTER="$test_dir/instance-worker" GPT_DOT_STATE_DIR="$dot_root" \
        NORMAL_SENTINEL='normal launch environment' TEST_NORMAL_PROFILE="$normal_profile" \
        TEST_WORKER="$test_dir/instance-worker" gpt-dot "$@"
}

launch normal &
normal_job=$!
launch start &
dot_job=$!

attempt=0
while [ "$attempt" -lt 50 ]; do
    if [ -s "$normal_profile/ready" ] && [ -s "$dot_profile/ready" ]; then
        break
    fi
    sleep 0.1
    attempt=$((attempt + 1))
done

normal_pid=$(cat "$normal_profile/ready")
dot_pid=$(cat "$dot_profile/ready")
[ "$normal_pid" != "$dot_pid" ]
/bin/ps -p "$normal_pid" -o pid= >/dev/null
/bin/ps -p "$dot_pid" -o pid= >/dev/null
[ "$(cat "$normal_profile/settings")" = 'original normal settings' ]
[ "$(cat "$dot_profile/settings")" = 'new Dot settings' ]
[ "$(/usr/bin/stat -f %Lp "$dot_profile")" = 700 ]

: > "$normal_profile/release"
: > "$dot_profile/release"
wait "$normal_job"
normal_job=''
wait "$dot_job"
dot_job=''
printf '%s\n' 'PASS concurrent macOS processes with distinct state, clean Dot environment, and preserved normal settings'
