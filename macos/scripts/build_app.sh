#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ARCH="$(uname -m)"
TARGET_ARCH="${ARCH}-apple-macosx14.0"
APP_NAME="Retro-Gotchi"
APP_BUNDLE="$PROJECT_DIR/${APP_NAME}.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS/MacOS"
RES_DIR="$CONTENTS/Resources"

cd "$PROJECT_DIR"

echo "Building Retro-Gotchi release binary with swiftc..."
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR" "$RES_DIR" "$PROJECT_DIR/.build"

swiftc -O -parse-as-library \
    -target "$TARGET_ARCH" \
    -framework AppKit \
    -framework SwiftUI \
    -framework AVFoundation \
    -framework Combine \
    -framework UserNotifications \
    -framework UniformTypeIdentifiers \
    "$PROJECT_DIR/Sources/RetroGotchi/Models/PetModels.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Models/TowerRPGModels.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Models/CustomizationCatalog.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Models/SpriteLibrary.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Audio/ChiptuneSoundEngine.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Engine/GameEngine.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Views/PixelCanvasView.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Views/LCDScreenView.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Views/GlossaryWindowView.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Views/SpecialMasksView.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Views/CustomizationStudioView.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/Views/ShellView.swift" \
    "$PROJECT_DIR/Sources/RetroGotchi/RetroGotchiApp.swift" \
    -o "$MACOS_DIR/$APP_NAME"
chmod +x "$MACOS_DIR/$APP_NAME"

cat > "$CONTENTS/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>es</string>
    <key>CFBundleExecutable</key>
    <string>Retro-Gotchi</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.retrogotchi.desktop</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Retro-Gotchi</string>
    <key>CFBundleDisplayName</key>
    <string>Retro-Gotchi</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>6.0</string>
    <key>CFBundleVersion</key>
    <string>8</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

# Generate crisp macOS AppIcon.icns directly
ICON_TOOL="$PROJECT_DIR/.build/gen_icon"
cat > "$PROJECT_DIR/.build/gen_icon.swift" << 'SWIFT_EOF'
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let outIcnsPath = CommandLine.arguments[1]
let entries: [(String, Int)] = [
    ("icp4", 16), ("icp5", 32), ("icp6", 64),
    ("ic07", 128), ("ic08", 256), ("ic09", 512), ("ic10", 1024)
]

let cs = CGColorSpaceCreateDeviceRGB()
var bodyData = Data()

func appendBE32(_ data: inout Data, _ val: UInt32) {
    var be = val.bigEndian
    withUnsafeBytes(of: &be) { data.append(contentsOf: $0) }
}

for (tag, dim) in entries {
    let s = CGFloat(dim)
    guard let ctx = CGContext(
        data: nil, width: dim, height: dim,
        bitsPerComponent: 8, bytesPerRow: dim * 4,
        space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { continue }

    ctx.clear(CGRect(x: 0, y: 0, width: s, height: s))

    let eggPath = CGMutablePath()
    eggPath.move(to: CGPoint(x: s * 0.50, y: s * 0.94))
    eggPath.addCurve(to: CGPoint(x: s * 0.88, y: s * 0.42), control1: CGPoint(x: s * 0.74, y: s * 0.94), control2: CGPoint(x: s * 0.90, y: s * 0.68))
    eggPath.addCurve(to: CGPoint(x: s * 0.50, y: s * 0.06), control1: CGPoint(x: s * 0.86, y: s * 0.18), control2: CGPoint(x: s * 0.72, y: s * 0.06))
    eggPath.addCurve(to: CGPoint(x: s * 0.12, y: s * 0.42), control1: CGPoint(x: s * 0.28, y: s * 0.06), control2: CGPoint(x: s * 0.14, y: s * 0.18))
    eggPath.addCurve(to: CGPoint(x: s * 0.50, y: s * 0.94), control1: CGPoint(x: s * 0.10, y: s * 0.68), control2: CGPoint(x: s * 0.26, y: s * 0.94))
    eggPath.closeSubpath()

    ctx.saveGState()
    ctx.addPath(eggPath)
    ctx.clip()
    let c1 = CGColor(colorSpace: cs, components: [0.96, 0.26, 0.20, 1.0])!
    let c2 = CGColor(colorSpace: cs, components: [0.68, 0.08, 0.14, 1.0])!
    let grad = CGGradient(colorsSpace: cs, colors: [c1, c2] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(grad, start: CGPoint(x: s * 0.2, y: s * 0.95), end: CGPoint(x: s * 0.8, y: s * 0.05), options: [])
    ctx.restoreGState()

    // Golden bezel
    let bezelRect = CGRect(x: s * 0.24, y: s * 0.34, width: s * 0.52, height: s * 0.40)
    ctx.setFillColor(red: 1.0, green: 0.84, blue: 0.20, alpha: 1.0)
    ctx.addPath(CGPath(roundedRect: bezelRect, cornerWidth: s * 0.08, cornerHeight: s * 0.08, transform: nil))
    ctx.fillPath()

    // Classic DMG LCD
    let lcdRect = CGRect(x: s * 0.29, y: s * 0.39, width: s * 0.42, height: s * 0.30)
    ctx.setFillColor(red: 0.61, green: 0.74, blue: 0.06, alpha: 1.0)
    ctx.addPath(CGPath(roundedRect: lcdRect, cornerWidth: s * 0.05, cornerHeight: s * 0.05, transform: nil))
    ctx.fillPath()

    // Pixel mascot silhouette
    ctx.setFillColor(red: 0.06, green: 0.22, blue: 0.06, alpha: 1.0)
    ctx.fill(CGRect(x: s * 0.41, y: s * 0.45, width: s * 0.18, height: s * 0.15))
    ctx.fill(CGRect(x: s * 0.44, y: s * 0.60, width: s * 0.12, height: s * 0.04))

    // 3 tactile buttons
    ctx.setFillColor(red: 1.0, green: 0.82, blue: 0.18, alpha: 1.0)
    let btnR = s * 0.048
    for c in [CGPoint(x: s * 0.34, y: s * 0.24), CGPoint(x: s * 0.50, y: s * 0.19), CGPoint(x: s * 0.66, y: s * 0.24)] {
        ctx.fillEllipse(in: CGRect(x: c.x - btnR, y: c.y - btnR, width: btnR * 2, height: btnR * 2))
    }

    if let cgImg = ctx.makeImage() {
        let pngData = NSMutableData()
        if let dest = CGImageDestinationCreateWithData(pngData as CFMutableData, UTType.png.identifier as CFString, 1, nil) {
            CGImageDestinationAddImage(dest, cgImg, nil)
            if CGImageDestinationFinalize(dest) {
                let bytes = pngData as Data
                bodyData.append(tag.data(using: .ascii)!)
                appendBE32(&bodyData, UInt32(8 + bytes.count))
                bodyData.append(bytes)
            }
        }
    }
}

var icnsData = Data()
icnsData.append("icns".data(using: .ascii)!)
appendBE32(&icnsData, UInt32(8 + bodyData.count))
icnsData.append(bodyData)
try icnsData.write(to: URL(fileURLWithPath: outIcnsPath))
SWIFT_EOF

swiftc -O "$PROJECT_DIR/.build/gen_icon.swift" -framework CoreGraphics -framework ImageIO -framework UniformTypeIdentifiers -o "$ICON_TOOL"
"$ICON_TOOL" "$RES_DIR/AppIcon.icns"
rm -rf "$ICON_TOOL" "$PROJECT_DIR/.build/gen_icon.swift"

echo "Built $APP_BUNDLE successfully!"
if [[ "${1:-}" == "--install" ]]; then
    ditto "$APP_BUNDLE" "/Applications/${APP_NAME}.app"
    echo "Installed into /Applications/${APP_NAME}.app!"
fi
