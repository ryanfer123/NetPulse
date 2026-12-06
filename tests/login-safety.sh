#!/usr/bin/env bash
set -euo pipefail
cli=${1:-"$(cd "$(dirname "$0")/.." && pwd)/netpulse.sh"}
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
export HOME="$scratch/home" TERM=dumb
export TEST_TRACE="$scratch/trace" TEST_ACTIVE="$scratch/active"
export PATH="$scratch/bin:$PATH"
mkdir -p "$HOME/Desktop" "$scratch/bin"
touch "$TEST_TRACE"

for cmd in curl uname nmcli ip ifconfig security systemctl launchctl sleep tput bc notify-send; do
    ln -s mock "$scratch/bin/$cmd"
done
cat >"$scratch/bin/mock" <<'MOCK'
#!/usr/bin/env bash
cmd=${0##*/}
case "$cmd" in
    curl)
        # Only pretend to answer the existing anonymous connectivity probes.
        printf 'curl %s\n' "$*" >> "$TEST_TRACE"
        case "$*" in
            *gstatic.com/generate_204*) printf 200 ;;
            *captive.apple.com/hotspot-detect.html*) printf '<html>Campus portal</html>' ;;
            *https://1.1.1.1*) exit 1 ;;
            *) printf 'UNEXPECTED CURL\n' >> "$TEST_TRACE"; exit 1 ;;
        esac ;;
    uname) printf '%s\n' "${TEST_OS:-Linux}" ;;
    nmcli)
        [[ "$*" == *ACTIVE,SSID* ]] && printf 'yes:T-VIT\n'
        [[ "$*" == *DEVICE,TYPE* ]] && printf 'wlan0:wifi\n'
        exit 0 ;;
    ip|ifconfig|tput|notify-send) exit 0 ;;
    bc) cat >/dev/null; printf '0\n' ;;
    security)
        printf 'security %s\n' "$*" >> "$TEST_TRACE"
        [[ "$*" == *' -a wifi-data-limit '* ]] && exit 0
        printf 'UNEXPECTED KEYCHAIN\n' >> "$TEST_TRACE"; exit 1 ;;
    systemctl|launchctl)
        case "$*" in
            *is-active*|list*) test -f "$TEST_ACTIVE" ;;
            *disable*|unload*)
                [[ "${TEST_REFUSE_STOP:-0}" == 0 ]] || exit 1
                rm -f "$TEST_ACTIVE" ;;
            *enable*|load*) touch "$TEST_ACTIVE" ;;
        esac ;;
    sleep) kill -TERM "$PPID" ;;
esac
MOCK
chmod +x "$scratch/bin/mock"

printf 'wifi-username=fictional-user\nwifi-password=fictional-secret\nwifi-data-limit=500\n' > "$HOME/.netpulse-credentials"
for os in Linux Darwin; do
    export TEST_OS=$os
    for action in login --login -l logout --logout; do
        : > "$TEST_TRACE"
        if "$cli" "$action" >"$scratch/out" 2>&1; then
            echo "$action reported a successful portal operation" >&2; exit 1
        fi
        grep -q 'official Wi-Fi sign-in' "$scratch/out"
        ! grep -q '^curl ' "$TEST_TRACE" || exit 1
        ! grep -q 'UNEXPECTED' "$TEST_TRACE" || exit 1
    done
    "$cli" install >/dev/null
    test -f "$TEST_ACTIVE"
    if TEST_REFUSE_STOP=1 "$cli" uninstall >/dev/null 2>&1; then
        echo "uninstall did not report a service stop failure" >&2; exit 1
    fi
    test -f "$TEST_ACTIVE"
    "$cli" uninstall >/dev/null
    test ! -e "$TEST_ACTIVE"
    echo "PASS $os: login/logout and service install/removal with OS commands stubbed"
done
export TEST_OS=Linux
if printf '9999999999\n' | "$cli" setup >/dev/null 2>&1; then exit 1; fi
printf '500\n' | "$cli" setup | grep -q 'No campus password is needed'
grep -qx 500 "$HOME/.netpulse-data-limit"
printf '\n' | "$cli" setup >/dev/null
grep -qx '' "$HOME/.netpulse-data-limit"
printf '2026-11-12 1023\n' > "$HOME/.netpulse-history.dat"
"$cli" export >/dev/null
grep -q '2026-11-12,1023' "$HOME/Desktop/NetPulse_Usage_Report.csv"
"$cli" status >"$scratch/status"
grep -q 'Network Status' "$scratch/status"
"$cli" menubar >"$scratch/menubar"
grep -q 'Open Dashboard' "$scratch/menubar"
! grep -q 'param1=login' "$scratch/menubar" || exit 1
"$cli" dashboard >"$scratch/dashboard"
grep -q 'NETWORK MONITOR' "$scratch/dashboard"
grep -q 'official Wi-Fi sign-in' "$scratch/dashboard"
! grep -q UNEXPECTED "$TEST_TRACE" || exit 1
: > "$TEST_TRACE"
rc=0
"$cli" daemon >"$scratch/daemon" 2>&1 || rc=$?
[[ "$rc" == 143 ]]

! grep -Eq 'UNEXPECTED|^curl ' "$TEST_TRACE" || exit 1
! grep -q 'fictional-secret' "$scratch/"{out,status,dashboard,menubar,daemon} || exit 1
grep -q 'wifi-password=fictional-secret' "$HOME/.netpulse-credentials"
echo 'PASS setup, usage export, status, dashboard, menubar and one daemon iteration'
