#!/bin/sh
set -eu
cd "$(dirname "$0")"
app="build/SwiftPet.app"
mkdir -p "$app/Contents/MacOS"
swiftc -O -module-cache-path /private/tmp/swiftpet-module-cache -framework AppKit -framework ImageIO Sources/SwiftPet/*.swift -o "$app/Contents/MacOS/SwiftPet"
mkdir -p "$app/Contents/Resources"
swiftc -O -module-cache-path /private/tmp/swiftpet-module-cache -framework AppKit Sources/SwiftPet/StatusIcon.swift Tools/AppIcon.swift -o build/create-app-icon
build/create-app-icon build/SwiftPet.iconset
iconutil -c icns build/SwiftPet.iconset -o "$app/Contents/Resources/SwiftPet.icns"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.swiftpet</string>
<key>CFBundleName</key><string>SwiftPet</string>
<key>CFBundleExecutable</key><string>SwiftPet</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>SwiftPet</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
