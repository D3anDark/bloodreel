#!/bin/sh
# Links the IR in ir/windows-x64, emitted on Linux, into dist/ with libmpv. Runs in Git Bash.
# $NAME.exe opens no console; $NAME.com is the same program for terminals, as with mpv.
set -eu
mpv=libmpv-v0.42.0-x86_64-w64-mingw32-lgpl.zip
tmp=$(mktemp -d)
curl -fsSL --retry 3 -o "$tmp/mpv.zip" "https://github.com/mpv-player/mpv/releases/download/v0.42.0/$mpv"
echo "8e5f77430efc53ef175804ba6618527e3af0448a0dcabf04d3cc72659d1a6fce  $tmp/mpv.zip" | sha256sum -c -
mkdir "$tmp/mpv"
# Git Bash has no unzip, and its own tar cannot read zip files; the one in Windows can.
/c/Windows/System32/tar.exe -xf "$(cygpath -w "$tmp/mpv.zip")" -C "$(cygpath -w "$tmp/mpv")"
find "$tmp/mpv" -name libmpv.dll.a -exec cp {} "$tmp/mpv.lib" \;

mkdir "$tmp/obj"
cflags=$(sed -n 's/^cflags: //p' ir/windows-x64/MANIFEST.txt)
for f in ir/windows-x64/*.ll; do
    # shellcheck disable=SC2086
    clang -c $cflags "$f" -o "$tmp/obj/$(basename "$f" .ll).obj"
done
llvm-rc -no-preprocess -fo "$tmp/app.res" packaging/windows.rc

mkdir -p dist
link() {
    clang -fuse-ld=lld -o "$1" "$tmp"/obj/*.obj "$tmp/app.res" "$tmp/mpv.lib" \
        -lkernel32 -luser32 -lsynchronization -lbcrypt -lws2_32 -llegacy_stdio_definitions -lmsvcrt -lucrt -lvcruntime \
        -Wl,-subsystem:"$2",-entry:mainCRTStartup,-stack:8388608,-nodefaultlib:libcmt,-opt:ref,-manifest:no
}
link "dist/$NAME.exe" windows
link "$tmp/console.exe" console
cp "$tmp/console.exe" "dist/$NAME.com"
find "$tmp/mpv" \( -name libmpv-2.dll -o -name LICENSE.LGPL \) -exec cp {} dist/ \;
cp LICENSE packaging/NOTICE.txt dist/
rm -r "$tmp"
