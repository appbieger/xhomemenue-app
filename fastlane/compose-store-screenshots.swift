// Composes the App Store screenshots (2560 x 1600) from captures of the app.
// Usage: swift compose-store-screenshots.swift <captures> <menu bar icon> <output>
import AppKit
import SwiftUI

let captures = CommandLine.arguments[1]
let menuBarIcon = NSImage(contentsOfFile: CommandLine.arguments[2])!
let output = CommandLine.arguments[3]

struct Scene {
    let capture: String
    let radius: CGFloat
    let scale: CGFloat
    let title: [String: String]
    let subtitle: [String: String]
    let colors: (top: Color, middle: Color, bottom: Color, glow: Color)
}

func rgb(_ hex: Int) -> Color {
    Color(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
}

let scenes = [
    Scene(
        capture: "popover-light", radius: 14, scale: 1.18,
        title: ["de": "Dein Zuhause.\nEin Klick.", "en": "Your home.\nOne click."],
        subtitle: ["de": "Dein echtes Home-Assistant-Dashboard, direkt in der Menüleiste.",
                   "en": "Your real Home Assistant dashboard, right in the menu bar."],
        colors: (rgb(0x0A1A4F), rgb(0x3B3AA8), rgb(0x1B4FD8), rgb(0xFFB36B))),
    Scene(
        capture: "picker-light", radius: 14, scale: 1.18,
        title: ["de": "Alle Dashboards\ngriffbereit.", "en": "Every dashboard\nat hand."],
        subtitle: ["de": "Wechsle Ansichten direkt im Popover. Es öffnet sich dort, wo du zuletzt warst.",
                   "en": "Switch views in the popover. It opens where you left off."],
        colors: (rgb(0x05324A), rgb(0x0B7285), rgb(0x0B4F9E), rgb(0x7CF0C5))),
    Scene(
        capture: "setup-light", radius: 13, scale: 1,
        title: ["de": "Schnell\neingerichtet.", "en": "Set up\nquickly."],
        subtitle: ["de": "Die App findet Home Assistant in deinem Netzwerk.",
                   "en": "The app finds Home Assistant on your network."],
        colors: (rgb(0x3A0F5C), rgb(0x8A2E8E), rgb(0x4B2BC4), rgb(0xFF8FA3))),
    Scene(
        capture: "settings-light", radius: 13, scale: 1.12,
        title: ["de": "Zu Hause\nund unterwegs.", "en": "At home\nand away."],
        subtitle: ["de": "Wechselt automatisch zwischen lokaler und externer Adresse.",
                   "en": "Switches between your local and external address."],
        colors: (rgb(0x0B2F2A), rgb(0x1F7A4D), rgb(0x0B5A78), rgb(0xFFE08A))),
]

func capture(_ name: String, _ language: String) -> NSImage {
    let image = NSImage(contentsOfFile: "\(captures)/store-\(language)-\(name).png")!
    let pixels = image.representations[0]
    image.size = CGSize(width: pixels.pixelsWide / 2, height: pixels.pixelsHigh / 2)
    return image
}

struct AppWindow: View {
    let image: NSImage
    let radius: CGFloat
    let scale: CGFloat

    var body: some View {
        Image(nsImage: image)
            .resizable()
            .interpolation(.high)
            .frame(width: image.size.width * scale, height: image.size.height * scale)
            .clipShape(.rect(cornerRadius: radius * scale))
            .overlay { RoundedRectangle(cornerRadius: radius * scale).strokeBorder(.white.opacity(0.18)) }
            .shadow(color: .black.opacity(0.45), radius: 36, y: 22)
    }
}

struct DesktopScene: View {
    let scene: Scene
    let language: String

    var body: some View {
        let image = capture(scene.capture, language)
        let isPopover = scene.radius == 14
        ZStack(alignment: .topLeading) {
            LinearGradient(
                colors: [scene.colors.top, scene.colors.middle, scene.colors.bottom],
                startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(
                colors: [scene.colors.glow.opacity(0.85), .clear], center: .init(x: 0.86, y: 0.08),
                startRadius: 0, endRadius: 720)
            VStack(alignment: .leading, spacing: 26) {
                Text(scene.title[language]!)
                    .font(.system(size: 66, weight: .bold))
                    .tracking(-1.5)
                    .fixedSize()
                Text(scene.subtitle[language]!)
                    .font(.system(size: 24, weight: .medium))
                    .lineSpacing(5)
                    .opacity(0.88)
                    .frame(width: 440, alignment: .leading)
            }
            .foregroundStyle(.white)
            .frame(width: 560, height: 800, alignment: .leading)
            .offset(x: 72)
            AppWindow(image: image, radius: scene.radius, scale: scene.scale)
                .frame(width: 1280 - 64, height: isPopover ? 800 - 46 : 800 - 34,
                       alignment: isPopover ? .topTrailing : .trailing)
                .offset(y: isPopover ? 46 : 34)
            HStack(spacing: 18) {
                Spacer()
                Image(nsImage: menuBarIcon)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 20, height: 20)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(.white.opacity(isPopover ? 0.28 : 0), in: .rect(cornerRadius: 6))
                Text("9:41").font(.system(size: 15, weight: .medium))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 24)
            .frame(width: 1280, height: 34)
            .background(.black.opacity(0.22))
        }
    }
}

struct AppearanceScene: View {
    let language: String

    var body: some View {
        ZStack {
            rgb(0xEEF2F8)
            Path { path in
                path.move(to: CGPoint(x: 690, y: 0))
                path.addLine(to: CGPoint(x: 1280, y: 0))
                path.addLine(to: CGPoint(x: 1280, y: 800))
                path.addLine(to: CGPoint(x: 590, y: 800))
            }
            .fill(rgb(0x0B0F16))
            HStack(spacing: 0) {
                half(language == "de" ? "Hell." : "Light.", "popover-light", rgb(0x0B1220), -3)
                half(language == "de" ? "Dunkel." : "Dark.", "popover-dark", .white, 3)
            }
        }
    }

    private func half(_ title: String, _ name: String, _ color: Color, _ angle: Double) -> some View {
        VStack(spacing: 40) {
            Text(title).font(.system(size: 66, weight: .bold)).tracking(-1.5).foregroundStyle(color)
            AppWindow(image: capture(name, language), radius: 14, scale: 1.05)
                .rotationEffect(.degrees(angle))
        }
        .padding(.top, 48)
        .frame(width: 640, height: 800, alignment: .top)
    }
}

@MainActor
func render(_ view: some View, to path: String) throws {
    let renderer = ImageRenderer(content: view.frame(width: 1280, height: 800).clipped())
    renderer.scale = 2
    // JPEG has no transparency, which App Store Connect would reject.
    let data = NSBitmapImageRep(cgImage: renderer.cgImage!).representation(using: .jpeg, properties: [.compressionFactor: 0.92])!
    try data.write(to: URL(fileURLWithPath: path))
}

try MainActor.assumeIsolated {
    for (language, locale) in [("de", "de-DE"), ("en", "en-US")] {
        let directory = "\(output)/\(locale)"
        try FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
        for (index, scene) in scenes.enumerated() {
            try render(DesktopScene(scene: scene, language: language), to: "\(directory)/\(index + 1)-\(scene.capture).jpg")
        }
        try render(AppearanceScene(language: language), to: "\(directory)/5-appearance.jpg")
    }
}
