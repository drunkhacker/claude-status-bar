import AppKit

// SVG path from ClaudeLogo.svg (viewBox="0 0 40 40")
private let claudeLogoSVGPath = "m7.75 26.27 7.77-4.36.13-.38-.13-.21h-.38l-1.3-.08-4.44-.12-3.85-.16-3.73-.2-.94-.2L0 19.4l.09-.58.79-.53 1.13.1 2.5.17 3.75.26 2.72.16 4.03.42h.64l.09-.26-.22-.16-.17-.16-3.88-2.63-4.2-2.78-2.2-1.6L3.88 11l-.6-.76-.26-1.66L4.1 7.39l1.45.1.37.1 1.47 1.13 3.14 2.43 4.1 3.02.6.5.24-.17.03-.12-.27-.45L13 9.9l-2.38-4.1-1.06-1.7-.28-1.02c-.1-.42-.17-.77-.17-1.2L10.34.21l.68-.22 1.64.22.69.6 1.02 2.33 1.65 3.67 2.56 4.99.75 1.48.4 1.37.15.42h.26v-.24l.21-2.81.39-3.45.38-4.44.13-1.25.62-1.5L23.1.57l.96.46.79 1.13-.11.73-.47 3.05-.92 4.78-.6 3.2h.35l.4-.4 1.62-2.15 2.72-3.4 1.2-1.35 1.4-1.49.9-.71h1.7l1.25 1.86-.56 1.92-1.75 2.22-1.45 1.88-2.08 2.8-1.3 2.24.12.18.31-.03 4.7-1 2.54-.46 3.03-.52 1.37.64.15.65-.54 1.33-3.24.8-3.8.76-5.66 1.34-.07.05.08.1 2.55.24 1.09.06h2.67l4.97.37 1.3.86.78 1.05-.13.8-2 1.02-2.7-.64-6.3-1.5-2.16-.54h-.3v.18l1.8 1.76 3.3 2.98 4.13 3.84.21.95-.53.75-.56-.08-3.63-2.73-1.4-1.23-3.17-2.67h-.21v.28l.73 1.07 3.86 5.8.2 1.78-.28.58-1 .35-1.1-.2L26 33.14l-2.33-3.57-1.88-3.2-.23.13-1.11 11.95-.52.61-1.2.46-1-.76-.53-1.23.53-2.43.64-3.17.52-2.52.47-3.13.28-1.04-.02-.07-.23.03-2.36 3.24-3.59 4.85-2.84 3.04-.68.27-1.18-.61.11-1.09.66-.97 3.93-5 2.37-3.1 1.53-1.79-.01-.26h-.09L6.8 30.56l-1.86.24-.8-.75.1-1.23.38-.4 3.14-2.16Z"

enum MenuBarIconProvider {
    static func makeIcon(status: AppStatus) -> NSImage {
        let color: NSColor
        switch status {
        case .operational:
            color = NSColor(red: 0xD9/255.0, green: 0x77/255.0, blue: 0x57/255.0, alpha: 1.0)
        case .degraded:
            color = NSColor(red: 0xC0/255.0, green: 0x39/255.0, blue: 0x2B/255.0, alpha: 1.0)
        case .loading, .error:
            color = .gray
        }
        return drawLogoImage(color: color)
    }

    private static func drawLogoImage(color: NSColor) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size)
        image.isTemplate = false

        image.lockFocus()
        defer { image.unlockFocus() }

        guard let ctx = NSGraphicsContext.current?.cgContext else { return image }

        let cgPath = parseSVGPath(claudeLogoSVGPath)

        // SVG viewBox is 0 0 40 40, target is 18x18
        let scale = 18.0 / 40.0

        ctx.saveGState()
        // Flip y-axis: macOS origin is bottom-left, SVG is top-left
        ctx.translateBy(x: 0, y: 18)
        ctx.scaleBy(x: scale, y: -scale)
        ctx.addPath(cgPath)
        ctx.setFillColor(color.cgColor)
        ctx.fillPath()
        ctx.restoreGState()

        return image
    }
}

// MARK: - SVG Path Parser

private func parseSVGPath(_ d: String) -> CGPath {
    let path = CGMutablePath()
    let tokens = tokenize(d)
    var i = 0
    var cx: CGFloat = 0, cy: CGFloat = 0
    var sx: CGFloat = 0, sy: CGFloat = 0 // subpath start

    func num() -> CGFloat? {
        guard i < tokens.count, case .number(let v) = tokens[i] else { return nil }
        i += 1
        return v
    }
    func hasNum() -> Bool {
        guard i < tokens.count, case .number = tokens[i] else { return false }
        return true
    }

    while i < tokens.count {
        guard case .command(let cmd) = tokens[i] else { i += 1; continue }
        i += 1

        switch cmd {
        case "M":
            var first = true
            while hasNum(), let x = num(), let y = num() {
                cx = x; cy = y
                if first { path.move(to: CGPoint(x: cx, y: cy)); sx = cx; sy = cy; first = false }
                else { path.addLine(to: CGPoint(x: cx, y: cy)) }
            }
        case "m":
            var first = true
            while hasNum(), let dx = num(), let dy = num() {
                if first && path.isEmpty { cx = dx; cy = dy }
                else { cx += dx; cy += dy }
                if first { path.move(to: CGPoint(x: cx, y: cy)); sx = cx; sy = cy; first = false }
                else { path.addLine(to: CGPoint(x: cx, y: cy)) }
            }
        case "L":
            while hasNum(), let x = num(), let y = num() {
                cx = x; cy = y
                path.addLine(to: CGPoint(x: cx, y: cy))
            }
        case "l":
            while hasNum(), let dx = num(), let dy = num() {
                cx += dx; cy += dy
                path.addLine(to: CGPoint(x: cx, y: cy))
            }
        case "H":
            while hasNum(), let x = num() {
                cx = x
                path.addLine(to: CGPoint(x: cx, y: cy))
            }
        case "h":
            while hasNum(), let dx = num() {
                cx += dx
                path.addLine(to: CGPoint(x: cx, y: cy))
            }
        case "V":
            while hasNum(), let y = num() {
                cy = y
                path.addLine(to: CGPoint(x: cx, y: cy))
            }
        case "v":
            while hasNum(), let dy = num() {
                cy += dy
                path.addLine(to: CGPoint(x: cx, y: cy))
            }
        case "C":
            while hasNum(), let x1 = num(), let y1 = num(), let x2 = num(), let y2 = num(), let x = num(), let y = num() {
                path.addCurve(to: CGPoint(x: x, y: y),
                              control1: CGPoint(x: x1, y: y1),
                              control2: CGPoint(x: x2, y: y2))
                cx = x; cy = y
            }
        case "c":
            while hasNum(), let dx1 = num(), let dy1 = num(), let dx2 = num(), let dy2 = num(), let dx = num(), let dy = num() {
                path.addCurve(to: CGPoint(x: cx + dx, y: cy + dy),
                              control1: CGPoint(x: cx + dx1, y: cy + dy1),
                              control2: CGPoint(x: cx + dx2, y: cy + dy2))
                cx += dx; cy += dy
            }
        case "Z", "z":
            path.closeSubpath()
            cx = sx; cy = sy
        default:
            break
        }
    }

    return path
}

private enum Token {
    case command(Character)
    case number(CGFloat)
}

private func tokenize(_ d: String) -> [Token] {
    var tokens: [Token] = []
    let chars = Array(d)
    var i = 0

    let cmdSet: Set<Character> = ["M","m","L","l","H","h","V","v","C","c","Q","q","S","s","A","a","Z","z"]

    while i < chars.count {
        let c = chars[i]
        if c.isWhitespace || c == "," {
            i += 1
        } else if cmdSet.contains(c) {
            tokens.append(.command(c))
            i += 1
        } else if c == "-" || c == "+" || c.isNumber || c == "." {
            // Parse a number (possibly starting with sign, possibly having one decimal point)
            var numStr = ""
            // optional sign
            if c == "-" || c == "+" {
                numStr.append(c)
                i += 1
            }
            // integer part
            while i < chars.count && chars[i].isNumber {
                numStr.append(chars[i])
                i += 1
            }
            // decimal part
            if i < chars.count && chars[i] == "." {
                numStr.append(".")
                i += 1
                while i < chars.count && chars[i].isNumber {
                    numStr.append(chars[i])
                    i += 1
                }
            }
            if let v = Double(numStr) {
                tokens.append(.number(CGFloat(v)))
            }
        } else {
            i += 1
        }
    }

    return tokens
}
