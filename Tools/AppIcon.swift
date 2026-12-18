// Run from the project root with swift Tools/AppIcon.swift.
import AppKit

let canvas = CGContext(
  data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0,
  space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
NSGraphicsContext.current = NSGraphicsContext(cgContext: canvas, flipped: false)

func ink(_ hex: Int) -> NSColor {
  NSColor(
    srgbRed: CGFloat(hex >> 16) / 255, green: CGFloat((hex >> 8) & 255) / 255,
    blue: CGFloat(hex & 255) / 255, alpha: 1)
}

func polygon(_ points: [NSPoint], _ colors: [Int]) {
  let shape = NSBezierPath()
  for (i, point) in points.enumerated() {
    if i == 0 { shape.move(to: point) } else { shape.line(to: point) }
  }
  shape.close()
  NSGradient(colors: colors.map(ink))!.draw(in: shape, angle: -70)
}

let area = NSRect(x: 0, y: 0, width: 1024, height: 1024)
NSGradient(colors: [0x22665D, 0x073331, 0x051C1E].map(ink))!.draw(in: area, angle: -65)

func card(x: CGFloat, y: CGFloat, angle: CGFloat, front: Bool) {
  canvas.saveGState()
  defer { canvas.restoreGState() }
  canvas.translateBy(x: x, y: y)
  canvas.rotate(by: angle * .pi / 180)
  let frame = NSRect(x: -209, y: -291, width: 418, height: 582)
  let shape = NSBezierPath(roundedRect: frame, xRadius: 59, yRadius: 59)
  canvas.saveGState()
  canvas.setShadow(
    offset: .init(width: -15, height: -22), blur: 46,
    color: ink(0x001411).withAlphaComponent(0.63).cgColor)
  ink(front ? 0xFDF9F0 : 0x70EAC4).setFill()
  shape.fill()
  canvas.restoreGState()
  let colors = front ? [0xFFFFFF, 0xFFF7ED] : [0xB1FFE0, 0x44D29F]
  NSGradient(colors: colors.map(ink))!.draw(in: shape, angle: -70)
  if front {
    let a = NSPoint(x: 0, y: 199)
    let b = NSPoint(x: 137, y: 0)
    let c = NSPoint(x: 0, y: -199)
    let d = NSPoint(x: -137, y: 0)
    let center = NSPoint(x: 0, y: 0)
    polygon([a, b, c, d], [0xFE5C63, 0xCC213D])
    polygon([a, d, center], [0xFF8476, 0xFF484F])
    polygon([b, c, center], [0xE13046, 0xC71E37])
  } else {
    let border = NSBezierPath(roundedRect: frame.insetBy(dx: 24, dy: 24), xRadius: 39, yRadius: 39)
    border.lineWidth = 6
    ink(0x176753).withAlphaComponent(0.49).setStroke()
    border.stroke()
  }
}

func star(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
  let path = NSBezierPath()
  let origin = NSPoint(x: x, y: y)
  path.move(to: .init(x: x, y: y + r))
  for target in [
    NSPoint(x: x + r * 0.81, y: y), .init(x: x, y: y - r),
    .init(x: x - r * 0.81, y: y), .init(x: x, y: y + r),
  ] {
    path.curve(to: target, controlPoint1: origin, controlPoint2: origin)
  }
  ink(0xFFDA91).setFill()
  path.fill()
}
card(x: 384, y: 548, angle: 16, front: false)
card(x: 606, y: 470, angle: -11, front: true)
star(796, 836, 69)
star(206, 217, 47)

let path = "Multiplatform/Assets.xcassets/AppIcon.appiconset/Counting.png"
try NSBitmapImageRep(cgImage: canvas.makeImage()!).representation(using: .png, properties: [:])!
  .write(to: URL(fileURLWithPath: path))
