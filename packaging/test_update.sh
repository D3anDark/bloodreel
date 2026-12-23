#!/bin/sh
# Updates PROGRAM to PACKAGE, called v9.9.9, in a home of its own: test_update.sh PROGRAM PACKAGE
set -eu
program=$1
home=$(mktemp -d)
native() { if command -v cygpath >/dev/null; then cygpath -m "$1"; else echo "$1"; fi; }
HOME=$(native "$home") XDG_DATA_HOME=$(native "$home") LOCALAPPDATA=$(native "$home")
BLOODREEL_FEED="file:///$(native "$home/feed.json" | sed 's|^/||')"
export HOME XDG_DATA_HOME LOCALAPPDATA BLOODREEL_FEED
store="$home/bloodreel"
staged="$store/v9.9.9/$(basename "$program")"
if [ "$(uname)" = Darwin ]; then
    store="$home/Library/Application Support/bloodreel"
    staged="$store/v9.9.9/Bloodreel.app/Contents/MacOS/bloodreel"
fi

feed() {
    printf '[{"tag_name":"v9.9.9","draft":false,"assets":[{"name":"%s","digest":"sha256:%s","browser_download_url":"file:///%s"}]}]' \
        "$(basename "$1")" "$2" "$(native "$(cd "$(dirname "$1")" && pwd)/$(basename "$1")" | sed 's|^/||')" > "$home/feed.json"
}
# expect TEXT ARG...: the program says TEXT.
expect() {
    want=$1
    shift
    said=$("$program" "$@" 2>&1 | tr -d '\r') || true
    case $said in *"$want"*) echo "ok: $want" ;; *) echo "expected '$want', got '$said'"; exit 1 ;; esac
}
# The name of the file has to survive the hand-over too.
film="$home/a ą.y4m"
{ printf 'YUV4MPEG2 W16 H16 F25:1 C420jpeg\nFRAME\n'; head -c 384 /dev/zero; } > "$film"
play() { "$program" --no-config --vo=null --ao=null "$(native "$film")"; }
started() { perl -e '$t = time - shift; utime $t, $t, @ARGV or die $!' "$1" "$store/v9.9.9/starting"; }

expect "Bloodreel $VERSION" --version
play
expect "no update: " --update
feed "$2" 0000
expect "its checksum is wrong" --update
test ! -e "$store/v9.9.9"
# Git for Windows has no shasum on its path.
sum=$(if command -v sha256sum >/dev/null; then sha256sum "$2"; else shasum -a 256 "$2"; fi)
feed "$2" "${sum%% *}"
expect "v9.9.9 is ready for the next start" --update
expect "v9.9.9 is the newest version" --update
play
test ! -e "$store/v9.9.9/starting"

# Something else in the place of the new version shows that it is the one that runs.
rm "$staged"
if [ "$(uname -o 2>/dev/null)" = Msys ]; then
    cp /c/Windows/System32/curl.exe "$staged"
    other=libcurl
else
    printf '#!/bin/sh\necho "another program $1"\n' > "$staged"
    chmod 755 "$staged"
    other="another program --version"
fi
expect "$other" --version
started 60
expect "Bloodreel $VERSION" --version
started 90000
expect "$other" --version
rm -r "$home"
