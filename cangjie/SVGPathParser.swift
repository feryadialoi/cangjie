//
//  SVGPathParser.swift
//  cangjie
//
//  Parses makemeahanzi SVG path strings into SwiftUI Path.
//  makemeahanzi coordinate system: 1024×1024, origin bottom-left (y increases upward).
//  Characters are centered in roughly 128–900 of the Y range.
//  We add padding and scale to fit the canvas without clipping.
//

import SwiftUI

struct SVGPathParser {
    static let viewBox: CGFloat = 1024
    // makemeahanzi characters sit in roughly this Y range (bottom=128, top=900)
    // We pad the full viewBox by 10% on each side to prevent clipping
    static let padding: CGFloat = 0.08

    /// Parse an SVG path string into a SwiftUI Path scaled to `canvasSize`.
    static func path(from svgPath: String, canvasSize: CGFloat) -> Path {
        let inset = canvasSize * padding
        let drawSize = canvasSize - inset * 2
        let scale = drawSize / viewBox
        var path = Path()
        let tokens = tokenize(svgPath)
        var i = 0

        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            // Flip Y and offset by inset
            CGPoint(x: x * scale + inset, y: (viewBox - y) * scale + inset)
        }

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

    /// Parse median JSON "[[x,y],[x,y],...]" into scaled CGPoints for direction arrow.
    static func median(from json: String, canvasSize: CGFloat) -> [CGPoint] {
        let inset = canvasSize * padding
        let drawSize = canvasSize - inset * 2
        let scale = drawSize / viewBox
        guard let data = json.data(using: .utf8),
              let arr = try? JSONSerialization.jsonObject(with: data) as? [[Double]]
        else { return [] }
        return arr.map { pt in
            CGPoint(x: CGFloat(pt[0]) * scale + inset,
                    y: (viewBox - CGFloat(pt[1])) * scale + inset)
        }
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
