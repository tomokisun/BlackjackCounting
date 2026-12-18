import CountingCore
import SwiftUI

func localized(_ key: String.LocalizationValue) -> String { String(localized: key) }
func signed(_ number: Int) -> String {
  if number == 0 { return "0" }
  return number > 0 ? "+\(number)" : "−\(-number)"
}

extension Color {
  init(rgb value: Int) {
    self.init(
      red: Double(value >> 16) / 255, green: Double((value >> 8) & 255) / 255,
      blue: Double(value & 255) / 255)
  }
}

enum Ink {
  static let base = Color(rgb: 0x061C1D)
  static let panel = Color(rgb: 0x102D2E)
  static let raised = Color(rgb: 0x1A3D3C)
  static let line = Color.white.opacity(0.11)
  static let text = Color(rgb: 0xF4FBF5)
  static let secondary = Color(rgb: 0xACCAC5)
  static let mint = Color(rgb: 0x80F3C7)
  static let rose = Color(rgb: 0xFF9C91)
  static let ice = Color(rgb: 0xC1DBFF)
  static let gold = Color(rgb: 0xFFCF7E)

  static func color(_ number: Int) -> Color {
    number < 0 ? rose : (number == 0 ? ice : mint)
  }
}

extension Mode {
  var title: String {
    switch self {
    case .single: localized("Single")
    case .pair: localized("Pairs")
    case .sequence: localized("Sequence")
    }
  }

  var icon: String {
    switch self {
    case .single: "rectangle.portrait.fill"
    case .pair: "rectangle.portrait.on.rectangle.portrait.angled.fill"
    case .sequence: "rectangle.stack.fill"
    }
  }
}

struct Felt: View {
  var body: some View {
    ZStack {
      Ink.base
      RadialGradient(
        colors: [Color(rgb: 0x17584F), Color(rgb: 0x0D3835), Ink.base],
        center: .init(x: 0.5, y: 0.45), startRadius: 0, endRadius: 410)
    }
    .ignoresSafeArea()
    .accessibilityHidden(true)
  }
}

struct Brand: View {
  var body: some View {
    HStack(spacing: 11) {
      ZStack {
        RoundedRectangle(cornerRadius: 4).fill(Ink.mint)
          .frame(width: 19, height: 26).rotationEffect(.degrees(-16)).offset(x: -5, y: -1)
        RoundedRectangle(cornerRadius: 4).fill(Ink.text)
          .frame(width: 19, height: 26)
          .overlay(
            Image(systemName: "suit.diamond.fill").font(.system(size: 13)).foregroundStyle(
              Color(rgb: 0xE14351))
          )
          .shadow(color: .black.opacity(0.22), radius: 2, x: -2)
          .rotationEffect(.degrees(11)).offset(x: 5, y: 1)
      }
      .frame(width: 32, height: 36)
      Text(verbatim: "Counting")
        .font(.system(size: 28, weight: .heavy, design: .rounded)).tracking(-1.1).lineLimit(1)
        .minimumScaleFactor(0.7)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text(verbatim: "Blackjack Counting"))
  }
}

struct TapStyle: ButtonStyle {
  @Environment(\.accessibilityReduceMotion) private var reduced
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .opacity(configuration.isPressed ? 0.76 : 1)
      .scaleEffect(configuration.isPressed && !reduced ? 0.96 : 1)
      .animation(reduced ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
  }
}

struct IconButton: View {
  let icon: String
  let title: LocalizedStringKey
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      Image(systemName: icon)
        .font(.system(size: 18, weight: .semibold)).foregroundStyle(Ink.text)
        .frame(width: 42, height: 42)
        .background(.white.opacity(0.075), in: Circle())
        .overlay(Circle().strokeBorder(Ink.line))
        .frame(width: 44, height: 44)
        .contentShape(Circle())
    }
    .buttonStyle(TapStyle())
    .accessibilityLabel(Text(title))
  }
}

struct Primary: View {
  let title: String
  let icon: String
  var color = Ink.mint
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      HStack(spacing: 10) {
        Text(title).multilineTextAlignment(.center)
        Image(systemName: icon).font(.body.bold()).accessibilityHidden(true)
      }
      .font(.system(.headline, design: .rounded).weight(.bold))
      .foregroundStyle(Ink.base)
      .padding(.horizontal, 10)
      .padding(.vertical, 12)
      .frame(maxWidth: .infinity, minHeight: 56)
      .background(color.gradient, in: RoundedRectangle(cornerRadius: 19, style: .continuous))
    }
    .buttonStyle(TapStyle())
  }
}

extension View {
  func panel(padding: CGFloat = 18) -> some View {
    self.padding(padding)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(Ink.panel, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
      .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Ink.line))
  }

  func captionLabel() -> some View {
    self.font(.system(.caption, design: .rounded).weight(.bold))
      .foregroundStyle(Ink.secondary).tracking(1.4).textCase(.uppercase)
  }
}

struct Gleam: Shape {
  func path(in rect: CGRect) -> Path {
    var path = Path()
    let center = CGPoint(x: rect.midX, y: rect.midY)
    path.move(to: CGPoint(x: rect.midX, y: rect.minY))
    for end in [
      CGPoint(x: rect.maxX, y: rect.midY), CGPoint(x: rect.midX, y: rect.maxY),
      CGPoint(x: rect.minX, y: rect.midY), CGPoint(x: rect.midX, y: rect.minY),
    ] {
      path.addQuadCurve(to: end, control: center)
    }
    return path
  }
}
