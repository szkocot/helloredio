// Run from the project root: swift -module-cache-path /private/tmp/helloredio-swift-cache tools/render.swift
import AppKit

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let output = root.appendingPathComponent("THEMES/helloredio")
func color(_ hex: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 255) / 255,
            green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: 1)
}
func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ hex: UInt32) {
    color(hex).setFill()
    NSBezierPath(rect: NSRect(x: x, y: y, width: w, height: h)).fill()
}
func polygon(_ points: [(CGFloat, CGFloat)], _ hex: UInt32) {
    let path = NSBezierPath()
    path.move(to: NSPoint(x: points[0].0, y: points[0].1))
    for (x, y) in points.dropFirst() { path.line(to: NSPoint(x: x, y: y)) }
    path.close()
    color(hex).setFill()
    path.fill()
}
func text(_ value: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat,
          _ hex: UInt32 = 0xF2F5FF, _ weight: NSFont.Weight = .regular) {
    (value as NSString).draw(at: NSPoint(x: x, y: y), withAttributes: [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color(hex)
    ])
}
func png(_ name: String, _ w: Int, _ h: Int, draw: () -> Void) throws {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let context = NSGraphicsContext.current!.cgContext
    context.translateBy(x: 0, y: CGFloat(h))
    context.scaleBy(x: 1, y: -1)
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: true)
    draw()
    NSGraphicsContext.restoreGraphicsState()
    let data = bitmap.representation(using: .png, properties: [:])!
    try data.write(to: URL(fileURLWithPath: name))
    let decoded = NSBitmapImageRep(data: data)!
    precondition(decoded.pixelsWide == w && decoded.pixelsHigh == h)
}

func background() {
    rect(0, 0, 320, 240, 0x101B30)
    // Keep the center quiet for user-selected widgets; color stays at the edges.
    polygon([(0, 0), (82, 0), (22, 240), (0, 240)], 0x142542)
    polygon([(0, 0), (39, 0), (0, 156)], 0x1C3865)
    polygon([(320, 73), (320, 240), (275, 240)], 0x291E36)
    polygon([(320, 170), (320, 240), (302, 240)], 0x482039)
    rect(0, 0, 176, 3, 0x4168BF)
    rect(178, 0, 142, 3, 0xBE254A)
}
try png(output.appendingPathComponent("background_320x240.png").path, 320, 240) { background() }
try png(output.appendingPathComponent("logo.png").path, 320, 240) {
    background()
    text("V12 / BLUE + RED", 30, 45, 11, 0x91B4FF, .semibold)
    text("hello", 29, 86, 38, 0xF2F5FF, .bold)
    text("redio", 118, 86, 38, 0xEE5570, .bold)
    rect(32, 146, 123, 4, 0x4168BF)
    rect(159, 146, 123, 4, 0xBE254A)
    text("EDGETX 3.0", 31, 169, 11, 0x8B9AB7, .medium)
}

// Illustration only: EdgeTX controls and widget positions are set by firmware and the user.
try png(root.appendingPathComponent("preview.png").path, 1000, 720) {
    rect(0, 0, 1000, 650, 0x0B1222)
    text("helloredio", 48, 36, 44, 0xF2F5FF, .bold)
    text("COBALT SHELL. CNC RED.", 50, 95, 14, 0x91B4FF, .semibold)
    text("HelloRadio V12  /  EdgeTX 3.0 RC1  /  320 × 240", 50, 122, 15, 0x8B9AB7)
    let context = NSGraphicsContext.current!.cgContext
    context.saveGState()
    context.translateBy(x: 50, y: 180)
    context.scaleBy(x: 2, y: 2)
    background()
    rect(0, 3, 320, 26, 0x7EA4F4)
    rect(0, 3, 33, 26, 0xEE5570)
    text("≡", 10, 5, 17, 0x0B1222, .bold)
    text("V12", 43, 9, 12, 0x0B1222, .bold)
    text("8.1 V", 270, 9, 12, 0x0B1222, .semibold)
    text("FREESTYLE", 16, 44, 17, 0xF2F5FF, .bold)
    text("ILLUSTRATIVE WIDGETS", 17, 69, 8, 0x8B9AB7, .medium)
    rect(16, 92, 178, 94, 0x1C2C49)
    rect(16, 92, 3, 94, 0x4168BF)
    text("TIMER 1", 29, 102, 9, 0x91B4FF, .semibold)
    text("03:42", 27, 119, 36, 0xF2F5FF, .medium)
    rect(204, 92, 100, 94, 0x1C2C49)
    text("LINK QUALITY", 214, 103, 8, 0x91B4FF, .semibold)
    text("100", 212, 125, 29, 0xF2F5FF, .medium)
    rect(16, 198, 288, 25, 0xEE5570)
    text("SELECTED CONTROL", 66, 203, 11, 0x0B1222, .bold)
    context.restoreGState()
    text("THE PALETTE", 737, 183, 12, 0x8B9AB7, .semibold)
    let swatches: [(String, UInt32)] = [
        ("Cobalt / shell", 0x4168BF), ("CNC red", 0xBE254A),
        ("Focus / red", 0xEE5570), ("Header / blue", 0x7EA4F4),
        ("Warning / amber", 0xFFCE73), ("Text / frost", 0xF2F5FF)
    ]
    for (i, swatch) in swatches.enumerated() {
        let y = CGFloat(216 + i * 58)
        rect(738, y, 34, 34, swatch.1)
        text(swatch.0, 784, y + 1, 13)
        text(String(format: "#%06X", swatch.1), 784, y + 19, 11, 0x8B9AB7)
    }
    text("CONCEPT PREVIEW · Layout and sample values are illustrative; this pack changes colors and background.",
         50, 688, 12, 0x8B9AB7)
}
print("Rendered background, logo and concept preview; PNG dimensions verified.")
