#!/bin/sh
# Packs ./$NAME, built on Ubuntu 24.04, into dist/$NAME-x86_64.AppImage.
set -eu
tools=$(mktemp -d)
fetch() {
    curl -fsSL --retry 3 -o "$tools/$1" "https://github.com/$2/$1"
    echo "$3  $tools/$1" | sha256sum -c -
    chmod +x "$tools/$1"
}
fetch linuxdeploy-x86_64.AppImage linuxdeploy/linuxdeploy/releases/download/1-alpha-20251107-1 c20cd71e3a4e3b80c3483cef793cda3f4e990aca14014d23c544ca3ce1270b4d
fetch runtime-x86_64 AppImage/type2-runtime/releases/download/20251108 2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d

cat > "$tools/$NAME.desktop" <<END
[Desktop Entry]
Type=Application
Name=Bloodreel
Comment=Play videos
Exec=$NAME %U
Icon=$NAME
Categories=AudioVideo;Video;Player;
MimeType=video/mp4;video/x-matroska;video/webm;video/quicktime;video/x-msvideo;video/mpeg;video/mp2t;video/ogg;
END

mkdir -p dist "$tools/app/usr/share/doc/$NAME"
cp LICENSE packaging/NOTICE.txt "$tools/app/usr/share/doc/$NAME/"
# linuxdeploy leaves these libraries to the system, but not every desktop has them. Its strip is too
# old for the program's .relr.dyn section, and Ubuntu's libraries are stripped already.
lib=/usr/lib/x86_64-linux-gnu
NO_STRIP=1 APPIMAGE_EXTRACT_AND_RUN=1 LDAI_RUNTIME_FILE="$tools/runtime-x86_64" LDAI_OUTPUT="dist/$NAME-x86_64.AppImage" \
    "$tools/linuxdeploy-x86_64.AppImage" --appdir "$tools/app" --executable "$NAME" \
    --desktop-file "$tools/$NAME.desktop" --icon-file packaging/icon-512.png --icon-filename "$NAME" \
    --library "$lib/libjack.so.0" --library "$lib/libpipewire-0.3.so.0" \
    --library "$lib/libusb-1.0.so.0" --output appimage
rm -r "$tools"
