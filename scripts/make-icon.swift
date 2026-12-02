// Renders the app icon. Usage: swift scripts/make-icon.swift  (writes Resources/AppIcon.icns + docs/icon.png)
import AppKit

func render(size: CGFloat) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = size / 1024

    // Squircle body on Apple's icon grid (824pt content in a 1024 canvas).
    let body = NSRect(x: 100 * s, y: 100 * s, width: 824 * s, height: 824 * s)
    let path = NSBezierPath(roundedRect: body, xRadius: 185 * s, yRadius: 185 * s)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
    shadow.shadowOffset = NSSize(width: 0, height: -10 * s)
    shadow.shadowBlurRadius = 24 * s
    NSGraphicsContext.saveGraphicsState()
    shadow.set()
    NSColor.black.setFill(); path.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGradient(starting: NSColor(red: 1.00, green: 0.42, blue: 0.36, alpha: 1),
               ending: NSColor(red: 0.85, green: 0.14, blue: 0.42, alpha: 1))!.draw(in: path, angle: -90)

    func symbol(_ name: String, pointSize: CGFloat, center: NSPoint, color: NSColor) {
        let config = NSImage.SymbolConfiguration(pointSize: pointSize, weight: .semibold)
            .applying(.init(paletteColors: [color]))
        let img = NSImage(systemSymbolName: name, accessibilityDescription: nil)!.withSymbolConfiguration(config)!
        img.draw(in: NSRect(x: center.x - img.size.width / 2, y: center.y - img.size.height / 2,
                            width: img.size.width, height: img.size.height))
    }
    symbol("mic.fill", pointSize: 400 * s, center: NSPoint(x: 470 * s, y: 530 * s), color: .white)
    // Lock badge
    let badge = NSRect(x: 590 * s, y: 170 * s, width: 270 * s, height: 270 * s)
    NSColor.white.setFill(); NSBezierPath(ovalIn: badge).fill()
    symbol("lock.fill", pointSize: 130 * s, center: NSPoint(x: badge.midX, y: badge.midY),
           color: NSColor(red: 0.88, green: 0.20, blue: 0.40, alpha: 1))

    NSGraphicsContext.restoreGraphicsState()
    return rep
}

let fm = FileManager.default
let iconset = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("AppIcon.iconset")
try? fm.removeItem(at: iconset)
try! fm.createDirectory(at: iconset, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = scale == 1 ? "icon_\(base)x\(base).png" : "icon_\(base)x\(base)@2x.png"
        let png = render(size: CGFloat(base * scale)).representation(using: .png, properties: [:])!
        try! png.write(to: iconset.appendingPathComponent(name))
    }
}
try! fm.createDirectory(atPath: "docs", withIntermediateDirectories: true)
try! render(size: 512).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "docs/icon.png"))

let p = Process()
p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
p.arguments = ["-c", "icns", iconset.path, "-o", "Resources/AppIcon.icns"]
try! p.run(); p.waitUntilExit()
print("Wrote Resources/AppIcon.icns and docs/icon.png")
