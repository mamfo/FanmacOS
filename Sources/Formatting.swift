import AppKit

enum TemperatureStyle {
    static func text(_ celsius: Double, unit: TemperatureUnit, decimals: Int, includeUnit: Bool = true) -> String {
        let value = unit.convert(celsius)
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = decimals
        formatter.maximumFractionDigits = decimals
        let number = formatter.string(from: NSNumber(value: value)) ?? String(format: "%.\(decimals)f", value)
        return includeUnit ? "\(number) \(unit.symbol)" : number
    }

    static func compact(_ celsius: Double, unit: TemperatureUnit) -> String {
        let value = unit.convert(celsius).rounded()
        return "\(Int(value))\(unit.symbol)"
    }

    static func statusColor(_ celsius: Double) -> NSColor {
        switch celsius {
        case ..<70: return .labelColor
        case ..<85: return .systemOrange
        default: return .systemRed
        }
    }

    static func capsuleColor(_ celsius: Double) -> NSColor {
        switch celsius {
        case ..<60:
            return NSColor(srgbRed: 0.05, green: 0.48, blue: 0.24, alpha: 1)
        case ..<80:
            return NSColor(srgbRed: 0.70, green: 0.33, blue: 0.02, alpha: 1)
        default:
            return NSColor(srgbRed: 0.73, green: 0.11, blue: 0.11, alpha: 1)
        }
    }

    static let capsuleFallback = NSColor(srgbRed: 0.32, green: 0.32, blue: 0.36, alpha: 1)

    static func dotColor(_ celsius: Double) -> NSColor {
        switch celsius {
        case ..<45: return .systemTeal
        case ..<60: return .systemGreen
        case ..<75: return .systemYellow
        case ..<90: return .systemOrange
        default: return .systemRed
        }
    }
}


enum RateFormatting {
    private static let units = ["B/s", "KB/s", "MB/s", "GB/s"]

    private static let plainFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    private static let decimalFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 1
        formatter.maximumFractionDigits = 1
        return formatter
    }()

    static func rate(_ bytesPerSecond: Double) -> String {
        var value = (bytesPerSecond.isFinite ? bytesPerSecond : 0)
        value = max(0, value)

        var unit = 0
        while value >= 1000, unit < units.count - 1 {
            value /= 1000
            unit += 1
        }

        let digits = (unit == 0 || value >= 100) ? 0 : 1
        let formatter = digits == 0 ? plainFormatter : decimalFormatter
        let number = formatter.string(from: NSNumber(value: value)) ?? String(format: "%.\(digits)f", value)
        return "\(number) \(units[unit])"
    }

    static func compact(_ bytesPerSecond: Double) -> String {
        var value = (bytesPerSecond.isFinite ? bytesPerSecond : 0)
        value = max(0, value)

        let compactUnits = ["B", "K", "M", "G"]
        var unit = 0
        while value >= 1000, unit < compactUnits.count - 1 {
            value /= 1000
            unit += 1
        }

        if unit == 0 {
            let rounded = Int(value.rounded())
            if rounded >= 1000 { return "1,0K" }
            return "\(rounded)B"
        }

        let digits = value >= 100 ? 0 : 1
        let formatter = digits == 0 ? plainFormatter : decimalFormatter
        let number = formatter.string(from: NSNumber(value: value)) ?? String(format: "%.\(digits)f", value)
        return "\(number)\(compactUnits[unit])"
    }
}

enum NetworkFormatting {
    static let downloadColor = NSColor(srgbRed: 0.00, green: 0.44, blue: 1.00, alpha: 1.0)
    static let uploadColor = NSColor(srgbRed: 0.72, green: 0.08, blue: 0.96, alpha: 1.0)

    static func rate(_ bytesPerSecond: Double) -> String {
        RateFormatting.rate(bytesPerSecond)
    }

    static func interfaceSummary(_ network: NetworkRate) -> String {
        "↓ \(rate(network.download))  ↑ \(rate(network.upload))"
    }

    static func coloredInterface(_ network: NetworkRate) -> NSAttributedString {
        let font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .right

        let value = NSMutableAttributedString(
            string: "↓ \(rate(network.download))",
            attributes: [
                .font: font,
                .foregroundColor: downloadColor,
                .paragraphStyle: paragraph
            ]
        )
        value.append(NSAttributedString(
            string: "  ↑ \(rate(network.upload))",
            attributes: [
                .font: font,
                .foregroundColor: uploadColor,
                .paragraphStyle: paragraph
            ]
        ))
        return value
    }
}

enum UsageStyle {
    static let cpuColor = NSColor(srgbRed: 0.30, green: 0.36, blue: 0.90, alpha: 1)
    static let ramColor = NSColor(srgbRed: 0.55, green: 0.20, blue: 0.80, alpha: 1)
    static let cpuSymbol = "cpu"
    static let ramSymbol = "memorychip"
}

enum PowerStyle {
    static let symbolName = "bolt.fill"
    static let color = NSColor(srgbRed: 0.70, green: 0.33, blue: 0.02, alpha: 1)

    static func text(_ watts: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = watts < 100 ? 1 : 0
        formatter.maximumFractionDigits = watts < 100 ? 1 : 0
        let number = formatter.string(from: NSNumber(value: watts)) ?? String(format: "%.1f", watts)
        return "\(number) W"
    }
}

enum BatteryStyle {
    static func symbolName(percentage: Int, charging: Bool) -> String {
        _ = charging
        switch percentage {
        case ...10: return "battery.0"
        case ...35: return "battery.25"
        case ...60: return "battery.50"
        case ...85: return "battery.75"
        default: return "battery.100"
        }
    }

    static func color(percentage: Int, charging: Bool) -> NSColor {
        if charging {
            return NSColor(srgbRed: 0.05, green: 0.48, blue: 0.24, alpha: 1)
        }
        switch percentage {
        case 50...:
            return NSColor(srgbRed: 0.05, green: 0.48, blue: 0.24, alpha: 1)
        case 20..<50:
            return NSColor(srgbRed: 0.70, green: 0.33, blue: 0.02, alpha: 1)
        default:
            return NSColor(srgbRed: 0.73, green: 0.11, blue: 0.11, alpha: 1)
        }
    }
}

enum DiskFormatting {
    static let readColor = NSColor(srgbRed: 0.04, green: 0.44, blue: 0.52, alpha: 1.0)
    static let writeColor = NSColor(srgbRed: 0.70, green: 0.33, blue: 0.02, alpha: 1.0)

    static func summary(read: Double, write: Double) -> String {
        "R \(RateFormatting.rate(read))  W \(RateFormatting.rate(write))"
    }

    static func coloredSummary(read: Double, write: Double) -> NSAttributedString {
        let font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .right

        let value = NSMutableAttributedString(
            string: "R \(RateFormatting.rate(read))",
            attributes: [
                .font: font,
                .foregroundColor: readColor,
                .paragraphStyle: paragraph
            ]
        )
        value.append(NSAttributedString(
            string: "  W \(RateFormatting.rate(write))",
            attributes: [
                .font: font,
                .foregroundColor: writeColor,
                .paragraphStyle: paragraph
            ]
        ))
        return value
    }
}

extension DiskKind {
    var dotColor: NSColor {
        switch self {
        case .internalDisk: return .secondaryLabelColor
        case .sdCard: return .systemTeal
        case .usb: return .systemOrange
        case .external: return .systemBlue
        }
    }
}

struct CapsuleSegment {
    let text: String
    let color: NSColor
    let symbolName: String?
    let fixedTextWidth: CGFloat?
    let fixedSymbolWidth: CGFloat?

    init(
        text: String,
        color: NSColor,
        symbolName: String? = nil,
        fixedTextWidth: CGFloat? = nil,
        fixedSymbolWidth: CGFloat? = nil
    ) {
        self.text = text
        self.color = color
        self.symbolName = symbolName
        self.fixedTextWidth = fixedTextWidth
        self.fixedSymbolWidth = fixedSymbolWidth
    }
}

enum StatusCapsuleImage {
    private static let capsuleFont = NSFont.monospacedDigitSystemFont(ofSize: 10.5, weight: .semibold)

    static let networkTextWidth = measuredWidth([
        "↓ 999,9 MB/s",
        "↑ 999,9 MB/s",
        "↓ 999,9 KB/s",
        "↑ 999,9 KB/s"
    ])
    static let diskTextWidth = measuredWidth([
        "R 999,9 MB/s",
        "W 999,9 MB/s",
        "R 999,9 KB/s",
        "W 999,9 KB/s"
    ])
    static let temperatureTextWidth = measuredWidth([
        "212°F",
        "100°C",
        "-10°C"
    ])
    static let networkCompactTextWidth = measuredWidth([
        "↓ 999,9M",
        "↑ 999,9M"
    ])
    static let diskCompactTextWidth = measuredWidth([
        "R 999,9M",
        "W 999,9M"
    ])
    static let batteryTextWidth = measuredWidth([
        "100%",
        "8%"
    ])
    static let powerTextWidth = measuredWidth([
        "999,9 W",
        "100 W"
    ])
    static let usageTextWidth = measuredWidth([
        "100%",
        "8%"
    ])

    static let batterySymbolWidth: CGFloat = {
        let configuration = NSImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        let names = [
            "battery.0",
            "battery.25",
            "battery.50",
            "battery.75",
            "battery.100"
        ]
        let widths = names.compactMap {
            NSImage(systemSymbolName: $0, accessibilityDescription: nil)?
                .withSymbolConfiguration(configuration)?.size.width
        }
        return ceil(widths.max() ?? 14)
    }()

    static func make(_ segments: [CapsuleSegment], leadingPadding: CGFloat = 0, trailingPadding: CGFloat = 4) -> NSImage? {
        guard !segments.isEmpty else { return nil }

        let textAttributes: [NSAttributedString.Key: Any] = [
            .font: capsuleFont,
            .foregroundColor: NSColor.white
        ]
        let barThickness = NSStatusBar.system.thickness > 0 ? NSStatusBar.system.thickness : 22
        let capsuleHeight = max(20, min(24, barThickness - 2))
        let imageHeight = capsuleHeight
        let padding: CGFloat = 6
        let gap: CGFloat = 4

        struct Prepared {
            let text: String
            let color: NSColor
            let symbol: NSImage?
            let textSize: NSSize
            let symbolSlotWidth: CGFloat
            let contentWidth: CGFloat
            let actualContentWidth: CGFloat
        }

        let prepared: [Prepared] = segments.map { segment in
            let textSize = (segment.text as NSString).size(withAttributes: textAttributes)
            let symbol = segment.symbolName.flatMap { tintedSymbol(named: $0) }
            let symbolSlotWidth = max(symbol?.size.width ?? 0, segment.fixedSymbolWidth ?? 0)
            let symbolPartWidth = symbol != nil ? symbolSlotWidth + 3 : 0
            let textWidth = max(textSize.width, segment.fixedTextWidth ?? 0)
            return Prepared(
                text: segment.text,
                color: segment.color,
                symbol: symbol,
                textSize: textSize,
                symbolSlotWidth: symbolSlotWidth,
                contentWidth: symbolPartWidth + textWidth,
                actualContentWidth: symbolPartWidth + textSize.width
            )
        }

        let capsulesWidth = prepared.reduce(0) { $0 + $1.contentWidth + padding * 2 }
        let width = ceil(leadingPadding + capsulesWidth + gap * CGFloat(max(0, prepared.count - 1)) + trailingPadding)
        let scale: CGFloat = 2

        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(ceil(width * scale)),
            pixelsHigh: Int(ceil(imageHeight * scale)),
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return nil }

        rep.size = NSSize(width: width, height: imageHeight)

        NSGraphicsContext.saveGraphicsState()
        guard let context = NSGraphicsContext(bitmapImageRep: rep) else {
            NSGraphicsContext.restoreGraphicsState()
            return nil
        }
        NSGraphicsContext.current = context

        var x: CGFloat = leadingPadding
        for item in prepared {
            let rect = NSRect(
                x: x,
                y: (imageHeight - capsuleHeight) / 2,
                width: padding * 2 + item.contentWidth,
                height: capsuleHeight
            )
            item.color.setFill()
            NSBezierPath(roundedRect: rect, xRadius: capsuleHeight / 2, yRadius: capsuleHeight / 2).fill()

            let inset = max(0, (item.contentWidth - item.actualContentWidth) / 2)
            var contentX = rect.minX + padding + inset
            if let symbol = item.symbol {
                let symbolX = contentX + (item.symbolSlotWidth - symbol.size.width) / 2
                symbol.draw(in: NSRect(
                    x: symbolX,
                    y: rect.midY - symbol.size.height / 2,
                    width: symbol.size.width,
                    height: symbol.size.height
                ))
                contentX += item.symbolSlotWidth + 3
            }

            (item.text as NSString).draw(
                at: NSPoint(x: contentX, y: rect.midY - item.textSize.height / 2),
                withAttributes: textAttributes
            )

            x = rect.maxX + gap
        }

        NSGraphicsContext.restoreGraphicsState()

        let image = NSImage(size: NSSize(width: width, height: imageHeight))
        image.addRepresentation(rep)
        image.isTemplate = false
        return image
    }

    private static func measuredWidth(_ strings: [String]) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [.font: capsuleFont]
        let maximum = strings
            .map { ($0 as NSString).size(withAttributes: attributes).width }
            .max() ?? 0
        return ceil(maximum) + 4
    }

    private static func tintedSymbol(named name: String) -> NSImage? {
        let configuration = NSImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        guard let symbol = NSImage(systemSymbolName: name, accessibilityDescription: nil)?
            .withSymbolConfiguration(configuration) else {
            return nil
        }

        let size = symbol.size
        let image = NSImage(size: size, flipped: false) { rect in
            symbol.draw(in: rect)
            NSColor.white.set()
            rect.fill(using: .sourceAtop)
            return true
        }
        image.isTemplate = false
        return image
    }
}
