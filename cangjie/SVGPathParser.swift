//
//  SVGPathParser.swift
//  cangjie
//
//  Parses makemeahanzi SVG path strings into SwiftUI Path.
//  makemeahanzi coordinate system: 1024×1024, origin bottom-left (y increases upward).
//  Characters don't fill the full viewport — we compute their actual bounds and center them.
//

import SwiftUI

struct SVGPathParser {
    static let viewBox: CGFloat = 1024
    static let padding: CGFloat = 0.08  // 8% inset on each side

    /// Parse all stroke paths for a character, centered and scaled to canvasSize.
    /// Call this once per character to get properly centered paths.
    static func paths(from svgPaths: [String], canvasSize: CGFloat) -> [Path] {
        guard !svgPaths.isEmpty else { return [] }

        // First pass: parse at raw scale to find combined bounding box
        let rawScale: CGFloat = 1.0
        var rawPaths = svgPaths.map { rawPath(from: $0, scale: rawScale) }

        // Compute combined bounding rect across all strokes
        let combined = rawPaths.reduce(CGRect.null) { $0.union($1.boundingRect) }
        guard combined != .null, combined.width > 0, combined.height > 0 else {
            // Fallback: simple scale with padding
            return svgPaths.map { path(from: $0, canvasSize: canvasSize) }
        }

        // Compute scale to fit combined bounds into canvas with padding
        let inset = canvasSize * padding
        let available = canvasSize - inset * 2
        let scaleX = available / combined.width
        let scaleY = available / combined.height
        let scale = min(scaleX, scaleY)

        // Offset to center within canvas
        let scaledW = combined.width * scale
        let scaledH = combined.height * scale
        let offsetX = inset + (available - scaledW) / 2 - combined.minX * scale
        let offsetY = inset + (available - scaledH) / 2 - combined.minY * scale

        return svgPaths.map { centeredPath(from: $0, scale: scale, offsetX: offsetX, offsetY: offsetY) }
    }

    /// Parse a single SVG path — used when paths() isn't available.
    static func path(from svgPath: String, canvasSize: CGFloat) -> Path {
        let inset = canvasSize * padding
        let drawSize = canvasSize - inset * 2
        let scale = drawSize / viewBox
        return parse(svgPath) { x, y in
            CGPoint(x: x * scale + inset, y: (viewBox - y) * scale + inset)
        }
    }

    /// Parse median points with same centering as paths().
    static func medianPoints(from json: String, allPaths: [String], canvasSize: CGFloat) -> [CGPoint] {
        guard !allPaths.isEmpty else { return [] }
        let rawPaths = allPaths.map { rawPath(from: $0, scale: 1.0) }
        let combined = rawPaths.reduce(CGRect.null) { $0.union($1.boundingRect) }
        guard combined != .null, combined.width > 0, combined.height > 0 else { return [] }

        let inset = canvasSize * padding
        let available = canvasSize - inset * 2
        let scale = min(available / combined.width, available / combined.height)
        let scaledW = combined.width * scale
        let scaledH = combined.height * scale
        let offsetX = inset + (available - scaledW) / 2 - combined.minX * scale
        let offsetY = inset + (available - scaledH) / 2 - combined.minY * scale

        guard let data = json.data(using: .utf8),
              let arr = try? JSONSerialization.jsonObject(with: data) as? [[Double]]
        else { return [] }

        return arr.map { pt in
            let x = CGFloat(pt[0])
            let y = CGFloat(pt[1])
            // Flip Y (makemeahanzi is bottom-left origin) then apply centering
            return CGPoint(x: x * scale + offsetX,
                           y: (viewBox - y) * scale + offsetY)
        }
    }

    // MARK: - Internal helpers

    private static func rawPath(from svgPath: String, scale: CGFloat) -> Path {
        parse(svgPath) { x, y in
            CGPoint(x: x * scale, y: (viewBox - y) * scale)
        }
    }

    private static func centeredPath(from svgPath: String, scale: CGFloat, offsetX: CGFloat, offsetY: CGFloat) -> Path {
        parse(svgPath) { x, y in
            CGPoint(x: x * scale + offsetX, y: (viewBox - y) * scale + offsetY)
        }
    }

    private static func parse(_ svgPath: String, transform: (CGFloat, CGFloat) -> CGPoint) -> Path {
        var path = Path()
        let tokens = tokenize(svgPath)
        var i = 0

        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { transform(x, y) }

        while i < tokens.count {
            let cmd = tokens[i]; i += 1
            switch cmd {
            case "M":
                let x = CGFloat(Double(tokens[i]) ?? 0); i += 1
                let y = CGFloat(Double(tokens[i]) ?? 0); i += 1
                path.move(to: pt(x, y))
            case "L":
                let x = CGFloat(Double(tokens[i]) ?? 0); i += 1
                let y = CGFloat(Double(tokens[i]) ?? 0); i += 1
                path.addLine(to: pt(x, y))
            case "C":
                let cx1 = CGFloat(Double(tokens[i]) ?? 0); i += 1
                let cy1 = CGFloat(Double(tokens[i]) ?? 0); i += 1
                let cx2 = CGFloat(Double(tokens[i]) ?? 0); i += 1
                let cy2 = CGFloat(Double(tokens[i]) ?? 0); i += 1
                let x   = CGFloat(Double(tokens[i]) ?? 0); i += 1
                let y   = CGFloat(Double(tokens[i]) ?? 0); i += 1
                path.addCurve(to: pt(x, y), control1: pt(cx1, cy1), control2: pt(cx2, cy2))
            case "Q":
                let cx = CGFloat(Double(tokens[i]) ?? 0); i += 1
                let cy = CGFloat(Double(tokens[i]) ?? 0); i += 1
                let x  = CGFloat(Double(tokens[i]) ?? 0); i += 1
                let y  = CGFloat(Double(tokens[i]) ?? 0); i += 1
                path.addQuadCurve(to: pt(x, y), control: pt(cx, cy))
            case "Z", "z":
                path.closeSubpath()
            default:
                break
            }
        }
        return path
    }

    // MARK: - Tokenizer

    private static func tokenize(_ s: String) -> [String] {
        var tokens: [String] = []
        var current = ""
        for ch in s {
            if ch.isLetter && ch != "e" && ch != "E" {
                if !current.isEmpty { tokens.append(current); current = "" }
                tokens.append(String(ch))
            } else if ch == "-" || ch == "," || ch == " " {
                if !current.isEmpty { tokens.append(current); current = "" }
                if ch == "-" { current = "-" }
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty { tokens.append(current) }
        return tokens.filter { !$0.isEmpty && $0 != "-" || $0 == "-" }
    }
}
