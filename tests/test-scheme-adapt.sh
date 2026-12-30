#!/bin/sh
# build-greeter.sh on a caelestia-shell 2.7 (no services/Colours.qml): our files are rewritten
# for the Caelestia.Scheme module; on a 2.6 (with it) they are left alone.
. "$(dirname "$0")/lib.sh"
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Our real files as the overlay
overlay=$tmp/overlay
mkdir -p "$overlay/modules"
cp -r "$root/modules/greeter" "$overlay/modules/greeter"
cp "$root/shell.qml" "$root/hyprland.lua" "$root/greetd/greeter-session.sh" "$root/session-launch.sh" "$overlay/"

# A minimal caelestia-shell; $1 = dir, $2 = "old" adds services/Colours.qml (2.6)
make_shell() {
    rm -rf "$1"
    mkdir -p "$1/modules/lock/center" "$1/services"
    printf 'property Pam pam\n' > "$1/modules/lock/Lock.qml"
    printf '    readonly property string stateMsg: {\n        return "x";\n    }\n' > "$1/modules/lock/center/StateMessage.qml"
    printf 'const w = centerWidth * 0.8;\nx: inputField.placeholderWidth\n' > "$1/modules/lock/center/PasswordInput.qml"
    if [ "$2" = old ]; then echo "pragma Singleton" > "$1/services/Colours.qml"; fi
}

echo "-- caelestia-shell 2.7"
make_shell "$tmp/new" new
sh "$root/build-greeter.sh" "$tmp/new" "$overlay" "$tmp/dst-new" 2> "$tmp/err"
g=$tmp/dst-new/modules/greeter
check "no m3 palette names are left" "0" "$(grep -c 'palette\.m3\|Palette\.m3' "$g"/*.qml | awk -F: '{s+=$2} END {print s+0}')"
check_contains "palette names are rewritten" "Colours.palette.onSurfaceVariant" "$(cat "$g/KeyboardLayout.qml")"
check_contains "tPalette names too" "Colours.tPalette.surfaceContainerHighest" "$(cat "$g/SessionSelector.qml")"
check_contains "the error colour" "Colours.palette.error" "$(cat "$g/PowerButtons.qml")"
check_contains "transparency comes from Tokens" "Tokens.transparency.enabled ? Tokens.transparency.base : 1" "$(cat "$g/GreeterSurface.qml")"
check_contains "the shadow uses black" 'Qt.alpha("black", 0.7)' "$(cat "$g/GreeterSurface.qml")"
for f in GreeterSurface GreeterCenter SessionSelector PowerButtons KeyboardLayout LockKeys UserSelector; do
    check_contains "$f imports Caelestia.Scheme" "import Caelestia.Scheme" "$(cat "$g/$f.qml")"
done
check "the import is added once" "1" "$(grep -c '^import Caelestia.Scheme' "$g/GreeterSurface.qml")"
check "files that need nothing are left alone" "0" "$(grep -c 'Caelestia.Scheme' "$g/GreetAuth.qml")"
check "our source files in the overlay are not touched" "0" "$(grep -c 'Caelestia.Scheme' "$overlay/modules/greeter/GreeterSurface.qml")"
check "braces still balance in GreeterSurface" "$(tr -cd '{' < "$g/GreeterSurface.qml" | wc -c)" "$(tr -cd '}' < "$g/GreeterSurface.qml" | wc -c)"

echo "-- the Caps/Num Lock text line is switched off"
check_contains "stateMsg is empty" 'stateMsg: ""' "$(cat "$tmp/dst-new/modules/lock/center/StateMessage.qml")"
make_shell "$tmp/old" old
check_contains "(also on 2.6)" 'stateMsg: ""' "$(sh "$root/build-greeter.sh" "$tmp/old" "$overlay" "$tmp/dst-x" 2>/dev/null; cat "$tmp/dst-x/modules/lock/center/StateMessage.qml")"
echo "-- running the adapter again (a refresh rebuilds from the installed copy)"
sh "$root/build-greeter.sh" "$tmp/new" "$tmp/dst-new" "$tmp/dst-again" 2>/dev/null
check "the result is the same" "" "$(diff -r "$tmp/dst-new/modules/greeter" "$tmp/dst-again/modules/greeter")"

echo "-- caelestia-shell 2.6"
make_shell "$tmp/old" old
sh "$root/build-greeter.sh" "$tmp/old" "$overlay" "$tmp/dst-old" 2>/dev/null
check "our files are installed unchanged" "" "$(diff -r "$root/modules/greeter" "$tmp/dst-old/modules/greeter")"

echo "-- an installed 2.6 copy updated to 2.7"
sh "$root/build-greeter.sh" "$tmp/new" "$tmp/dst-old" "$tmp/dst-up" 2>/dev/null
check "it is adapted like a fresh build" "" "$(diff -r "$tmp/dst-new/modules/greeter" "$tmp/dst-up/modules/greeter")"

finish
