// アプリアイコン（Assets.xcassets/AppIcon.appiconset）の PNG を生成する。
// 使い方: swift macOS/Scripts/generate_app_icon.swift <Noto Sans JP のフォントファイル>
// フォントの入手先は CONTRIBUTING.md の「アプリアイコン」に書いている。
import AppKit
import CoreText
import CryptoKit

let iconSetDirectory = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .appendingPathComponent("../PunctuationToggle/Assets.xcassets/AppIcon.appiconset")
    .standardizedFileURL

/// ファイルを書き換えずに、エラーを表示して終わる（見た目の違うアイコンを黙って上書きしないため）
func exitWithError(_ message: String) -> Never {
    FileHandle.standardError.write(Data("エラー: \(message)ファイルは書き換えていません。\n".utf8))
    exit(1)
}

/// 句読点を描くフォント（Noto Sans JP の可変フォント）の SHA-256。
/// 版によって字形が変わることがあるので、CONTRIBUTING.md に書いた版だけを受け付ける。
/// OS に付属するフォントは、描いた画像を配布してよいかがはっきりしないので使わない（#377）。
let iconFontDigest = "c2f3b4d463500a2ddcd3849cded1fceeb9fd6d1c32e6cbecd568453ba50fc68f"
let iconFontSize: CGFloat = 300
/// 可変フォントの太さの軸 'wght' の識別子（OpenType の仕様の、4文字のタグを並べた値）
let weightAxisIdentifier = 0x7767_6874
/// 最も太い Black
let iconFontWeight = 900

func loadIconFont() -> CTFont {
    guard CommandLine.arguments.count == 2 else {
        exitWithError("Noto Sans JP のフォントファイルを1つ指定してください（入手先は CONTRIBUTING.md の「アプリアイコン」）。")
    }
    let fontPath = CommandLine.arguments[1]
    guard let fontData = FileManager.default.contents(atPath: fontPath) else {
        exitWithError("フォント \(fontPath) を読めません。")
    }
    let digest = SHA256.hash(data: fontData).map { String(format: "%02x", $0) }.joined()
    guard digest == iconFontDigest else {
        exitWithError("フォント \(fontPath) は、CONTRIBUTING.md に書いた版ではありません（SHA-256: \(digest)）。")
    }
    guard let descriptor = CTFontManagerCreateFontDescriptorFromData(fontData as CFData) else {
        exitWithError("フォント \(fontPath) を読み込めません。")
    }
    let weightedDescriptor = CTFontDescriptorCreateCopyWithVariation(
        descriptor, weightAxisIdentifier as CFNumber, CGFloat(iconFontWeight)
    )
    return CTFontCreateWithFontDescriptor(weightedDescriptor, iconFontSize, nil)
}

let iconFont = loadIconFont()

/// 上段・下段の句読点の、見える範囲の中心（1024pt のキャンバスの座標）。
/// ヒラギノ角ゴシック W7 で描いていた以前のアイコンの、句読点の輪郭の範囲を測った値
let upperSymbolsCenter = CGPoint(x: 487.7, y: 665.1)
let lowerSymbolsCenter = CGPoint(x: 458.9, y: 286.05)

/// 1024pt のキャンバスに描いたアイコンを、指定したピクセル数の PNG にする。
func renderIcon(pixelSize: Int) -> Data {
    let canvasSize: CGFloat = 1024
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixelSize, pixelsHigh: pixelSize,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    )!
    bitmap.size = NSSize(width: canvasSize, height: canvasSize)

    NSGraphicsContext.saveGraphicsState()
    let graphicsContext = NSGraphicsContext(bitmapImageRep: bitmap)!
    NSGraphicsContext.current = graphicsContext

    // macOS のアイコンの標準的な余白と角丸（1024pt に対して 824pt の角丸四角形）
    let tileRect = NSRect(x: 100, y: 100, width: 824, height: 824)
    let tilePath = NSBezierPath(roundedRect: tileRect, xRadius: 185, yRadius: 185)
    let gradient = NSGradient(
        starting: NSColor(calibratedRed: 0.20, green: 0.42, blue: 0.95, alpha: 1),
        ending: NSColor(calibratedRed: 0.11, green: 0.20, blue: 0.62, alpha: 1)
    )!
    gradient.draw(in: tilePath, angle: -90)

    // 上段に「、。」、下段に「，．」を描き、間に切り替えを表す両向きの矢印を置く
    func drawText(_ text: String, center: CGPoint, alpha: CGFloat) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: iconFont,
            .foregroundColor: NSColor.white.withAlphaComponent(alpha),
        ]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
        // 全角の句読点は字面の左下に寄っているので、文字の枠ではなく、見える範囲の中心で位置を合わせる
        let glyphBounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        graphicsContext.cgContext.textPosition = CGPoint(
            x: center.x - glyphBounds.midX, y: center.y - glyphBounds.midY
        )
        CTLineDraw(line, graphicsContext.cgContext)
    }
    drawText("、。", center: upperSymbolsCenter, alpha: 1)
    drawText("，．", center: lowerSymbolsCenter, alpha: 0.75)

    let arrow = NSBezierPath()
    arrow.lineWidth = 28
    arrow.lineCapStyle = .round
    arrow.lineJoinStyle = .round
    arrow.move(to: NSPoint(x: 512, y: 600))
    arrow.line(to: NSPoint(x: 512, y: 420))
    for (tipY, direction) in [(CGFloat(600), CGFloat(-1)), (CGFloat(420), CGFloat(1))] {
        arrow.move(to: NSPoint(x: 466, y: tipY + 46 * direction))
        arrow.line(to: NSPoint(x: 512, y: tipY))
        arrow.line(to: NSPoint(x: 558, y: tipY + 46 * direction))
    }
    NSColor.white.withAlphaComponent(0.9).setStroke()
    arrow.stroke()

    NSGraphicsContext.restoreGraphicsState()
    return bitmap.representation(using: .png, properties: [:])!
}

struct IconImage: Encodable {
    var idiom = "mac"
    let scale: String
    let size: String
    let filename: String
}

struct AssetCatalogContents: Encodable {
    struct Metadata: Encodable {
        var author = "xcode"
        var version = 1
    }

    let images: [IconImage]
    var info = Metadata()
}

var images: [IconImage] = []
for pointSize in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let filename = "icon_\(pointSize)x\(pointSize)@\(scale)x.png"
        try renderIcon(pixelSize: pointSize * scale).write(to: iconSetDirectory.appendingPathComponent(filename))
        images.append(IconImage(scale: "\(scale)x", size: "\(pointSize)x\(pointSize)", filename: filename))
    }
}

let encoder = JSONEncoder()
encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
try encoder.encode(AssetCatalogContents(images: images))
    .write(to: iconSetDirectory.appendingPathComponent("Contents.json"))
print("生成しました: \(iconSetDirectory.path)")
