#!/bin/sh
# Packs ./$NAME into dist/$NAME-arm64.dmg, with the libmpv of Homebrew and all it needs.
# Needs: brew install mpv dylibbundler
set -eu
brew=$(brew --prefix)
tmp=$(mktemp -d)
app="$tmp/dmg/Bloodreel.app/Contents"
mkdir -p dist "$app/MacOS" "$app/Resources/vulkan/icd.d" "$app/Frameworks"
cp "$NAME" "$app/MacOS/$NAME"
cp LICENSE packaging/NOTICE.txt "$app/Resources/"
icons=$(mktemp -d)/icon.iconset
mkdir "$icons"
for size in 16 32 128 256 512; do
    sips -z $size $size packaging/icon.png --out "$icons/icon_${size}x$size.png" >/dev/null
    sips -z $((size * 2)) $((size * 2)) packaging/icon.png --out "$icons/icon_${size}x$size@2x.png" >/dev/null
done
iconutil -c icns "$icons" -o "$app/Resources/icon.icns"
cat > "$app/Info.plist" <<END
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>$NAME</string>
    <key>CFBundleIconFile</key><string>icon</string>
    <key>CFBundleIdentifier</key><string>io.github.D3anDark.$NAME</string>
    <key>CFBundleName</key><string>Bloodreel</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>${VERSION#v}</string>
    <key>CFBundleVersion</key><string>1</string>
    <!-- Tells mpv to leave the icon of the bundle alone. -->
    <key>LSEnvironment</key><dict><key>MPVBUNDLE</key><string>true</string></dict>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
END

# The Vulkan loader opens MoltenVK by itself, through the .json in the bundle.
cp "$brew/lib/libMoltenVK.dylib" "$app/Frameworks/"
chmod u+w "$app/Frameworks/libMoltenVK.dylib"
install_name_tool -id @executable_path/../Frameworks/libMoltenVK.dylib "$app/Frameworks/libMoltenVK.dylib"
sed 's|"library_path" *: *"[^"]*"|"library_path": "../../../Frameworks/libMoltenVK.dylib"|' \
    "$brew/etc/vulkan/icd.d/MoltenVK_icd.json" > "$app/Resources/vulkan/icd.d/MoltenVK_icd.json"
dylibbundler -b -x "$app/MacOS/$NAME" -x "$app/Frameworks/libMoltenVK.dylib" -s "$brew/lib" \
    -d "$app/Frameworks" -p @executable_path/../Frameworks/ </dev/null

# dylibbundler gives a library the same rpath more than once, and dyld refuses that. None is
# needed: all install names are full paths by now.
for lib in "$app"/Frameworks/*; do
    while install_name_tool -delete_rpath @executable_path/../Frameworks/ "$lib" 2>/dev/null; do :; done
done
if otool -L "$app/MacOS/$NAME" "$app"/Frameworks/* | grep "^[[:space:]]*@rpath"; then exit 1; fi

# Nothing in the bundle may still point into Homebrew.
if otool -L "$app/MacOS/$NAME" "$app"/Frameworks/* | grep "^[[:space:]].*$brew"; then exit 1; fi
codesign --force --sign - "$app"/Frameworks/*
codesign --force --sign - "$tmp/dmg/Bloodreel.app"
codesign --verify --deep --strict "$tmp/dmg/Bloodreel.app"
ln -s /Applications "$tmp/dmg/Applications"
hdiutil create -quiet -volname Bloodreel -srcfolder "$tmp/dmg" -format UDZO -ov "dist/$NAME-arm64.dmg"
rm -r "$tmp"
