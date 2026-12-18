// Run with swift Tools/StoreGallery.swift <xcresult-attachments-directory>.
// Composes an App Store product page from untouched device screenshots and vector typography.
import AppKit

struct Slide {
  let file: String
  let colors: [Int]
  let english: (String, String)
  let japanese: (String, String)
}

let slides: [Slide] = [
  Slide(
    file: "01-single", colors: [0xC0FFE2, 0x78ECC3],
    english: ("Learn Hi-Lo", "One card at a time"),
    japanese: ("Hi-Loを覚える", "まずは1枚、値を選ぶだけ")),
  Slide(
    file: "02-pair", colors: [0xFFE7CE, 0xFFB696],
    english: ("Read two at once", "Spot the pairs that cancel out"),
    japanese: ("2枚をひと目で", "＋1と−1がそろえば、合計は0")),
  Slide(
    file: "03-breakdown", colors: [0xE1F1FF, 0xA7CFFF],
    english: ("Keep the count", "Check every step after you answer"),
    japanese: ("連続で暗算", "答えたあとに途中の合計も確認")),
  Slide(
    file: "04-guide", colors: [0xFFF1C8, 0xFCD07C],
    english: ("See how it works", "Tap through a three-card example"),
    japanese: ("迷ったら早見表", "3枚の例をタップして確かめよう")),
  Slide(
    file: "05-retry", colors: [0xFFE1E6, 0xF9A7AE],
    english: ("Try again", "Repeat just the questions you missed"),
    japanese: ("間違いだけ復習", "苦手な組み合わせを解き直せる")),
  Slide(
    file: "06-progress", colors: [0xBFF7ED, 0x73D9CA],
    english: ("Track your practice", "Follow your accuracy and best streak"),
    japanese: ("上達を記録", "正答率と連続正解をひと目で")),
]

func color(_ hex: Int) -> NSColor {
  NSColor(
    srgbRed: CGFloat(hex >> 16) / 255, green: CGFloat((hex >> 8) & 255) / 255,
    blue: CGFloat(hex & 255) / 255, alpha: 1)
}

func center(_ text: String, at y: CGFloat, size: CGFloat, bold: Bool, ja: Bool) {
  let text = NSString(string: text)
  var size = size
  while size > 25 {
    let base = NSFont.systemFont(ofSize: size, weight: bold ? .heavy : .semibold)
    let font: NSFont
    if ja {
      font = NSFont(name: bold ? "HiraginoSans-W8" : "HiraginoSans-W6", size: size) ?? base
    } else {
      font =
        base.fontDescriptor.withDesign(.rounded).flatMap { NSFont(descriptor: $0, size: size) }
        ?? base
    }
    let style: [NSAttributedString.Key: Any] = [
      .font: font, .foregroundColor: color(bold ? 0x072524 : 0x1B4543),
      .kern: bold ? -size * (ja ? 0.035 : 0.04) : -size * 0.01,
    ]
    let bounds = text.size(withAttributes: style)
    if bounds.width < 1160 {
      text.draw(
        at: NSPoint(x: (1320 - bounds.width) / 2, y: y - bounds.height / 2), withAttributes: style)
      return
    }
    size -= 1
  }
}

func gleam(x: CGFloat, y: CGFloat, size: CGFloat) {
  let path = NSBezierPath()
  path.move(to: NSPoint(x: x, y: y + size))
  let center = NSPoint(x: x, y: y)
  for corner in [
    NSPoint(x: x + size * 0.8, y: y), NSPoint(x: x, y: y - size), NSPoint(x: x - size * 0.8, y: y),
    NSPoint(x: x, y: y + size),
  ] {
    path.curve(to: corner, controlPoint1: center, controlPoint2: center)
  }
  color(0x0A3A34).setFill()
  path.fill()
}

func render(_ slide: Slide, ja: Bool, screenshot: URL, target: URL) throws {
  let context = CGContext(
    data: nil, width: 1320, height: 2868, bitsPerComponent: 8, bytesPerRow: 0,
    space: CGColorSpace(name: CGColorSpace.sRGB)!,
    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
  NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
  let page = NSRect(x: 0, y: 0, width: 1320, height: 2868)
  NSGradient(colors: slide.colors.map(color))!.draw(in: page, angle: -65)
  for index in 0..<7 {
    let ring = NSBezierPath(
      ovalIn: NSRect(x: -720, y: -840, width: 2760, height: 2800)
        .insetBy(dx: CGFloat(index * 60), dy: CGFloat(index * 60)))
    NSColor.white.withAlphaComponent(0.32).setStroke()
    ring.lineWidth = 3
    ring.stroke()
  }
  let text = ja ? slide.japanese : slide.english
  center(text.0, at: 2678, size: ja ? 140 : 151, bold: true, ja: ja)
  center(text.1, at: 2512, size: ja ? 59 : 64, bold: false, ja: ja)
  let screen = NSRect(x: 145, y: 115, width: 1030, height: 1030 * 2868 / 1320)
  let back = NSBezierPath(roundedRect: screen.insetBy(dx: -25, dy: -25), xRadius: 153, yRadius: 153)
  context.saveGState()
  context.setShadow(
    offset: CGSize(width: 0, height: -24), blur: 57,
    color: color(0x062626).withAlphaComponent(0.37).cgColor)
  color(0x122521).setFill()
  back.fill()
  context.restoreGState()
  NSGradient(colors: [0xF9FFFD, 0xA6BCB8, 0x596866, 0xFAFAFA, 0x65807A].map(color))!.draw(
    in: back, angle: -31)
  color(0x091312).setFill()
  NSBezierPath(roundedRect: screen.insetBy(dx: -18, dy: -18), xRadius: 146, yRadius: 146).fill()
  context.saveGState()
  NSBezierPath(roundedRect: screen, xRadius: 128, yRadius: 128).addClip()
  context.interpolationQuality = .high
  let image = try NSBitmapImageRep(data: Data(contentsOf: screenshot))!
  precondition(image.pixelsWide == 1320 && image.pixelsHigh == 2868)
  context.draw(image.cgImage!, in: screen)
  context.restoreGState()
  gleam(x: 107, y: 2333, size: 52)
  gleam(x: 53, y: 2270, size: 21)
  gleam(x: 1210, y: 156, size: 56)
  try NSBitmapImageRep(cgImage: context.makeImage()!).representation(using: .png, properties: [:])!
    .write(to: target)
}
let directory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let files = try FileManager.default.contentsOfDirectory(
  at: directory, includingPropertiesForKeys: nil)
for locale in ["en-US", "ja"] {
  let folder = URL(fileURLWithPath: "Store/\(locale)/screenshots", isDirectory: true)
  try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
  for slide in slides {
    let subject = slide.file == "01-single" ? "king" : slide.file
    let key = (locale == "ja" ? "ja" : "en") + "-" + subject
    guard let source = files.first(where: { $0.lastPathComponent == key + ".png" }) else {
      fatalError("Missing \(key).png attachment")
    }
    try render(
      slide, ja: locale == "ja", screenshot: source,
      target: folder.appendingPathComponent(slide.file + ".png"))
  }
}
