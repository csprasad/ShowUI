//
//
//  CodeBlock.swift
//  ShowUI
//
/// Created by `C S Prasad` on `19/03/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - Code Block
struct codeBlock: View {
    let code: String

    @ScaledMetric(relativeTo: .body) private var codeFontSize: CGFloat = 12

    private var codeLineHeight: CGFloat { max(20, codeFontSize * 1.7) }

    private var lines: [String] {
        code.components(separatedBy: "\n")
    }

    var body: some View {
        VStack(spacing: 0) {

            // Title bar
            HStack(spacing: 6) {
                Circle().fill(Color(hex: "#FF5F57")).frame(width: 10, height: 10)
                Circle().fill(Color(hex: "#FFBD2E")).frame(width: 10, height: 10)
                Circle().fill(Color(hex: "#28CA41")).frame(width: 10, height: 10)
                Spacer()
                Text("swift")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(Color(.tertiaryLabel))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.tertiarySystemBackground))

            Divider()
                .opacity(0.5)

            // Code area
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 0) {

                    // Line numbers
                    VStack(alignment: .trailing, spacing: 0) {
                        ForEach(lines.indices, id: \.self) { i in
                            Text("\(i + 1)")
                                .font(.system(size: codeFontSize, design: .monospaced))
                                .foregroundStyle(Color(.tertiaryLabel))
                                .frame(height: codeLineHeight)
                        }
                    }
                    .padding(.leading, 12)
                    .padding(.trailing, 10)
                    .padding(.vertical, 12)

                    // Divider between line numbers and code
                    Rectangle()
                        .fill(Color(.separator).opacity(0.3))
                        .frame(width: 0.5)
                        .padding(.vertical, 8)

                    // Code text
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(lines.indices, id: \.self) { i in
                            Text(attributedLine(lines[i]))
                                .font(.system(size: codeFontSize, design: .monospaced))
                                .frame(height: codeLineHeight, alignment: .leading)
                        }
                    }
                    .padding(.leading, 12)
                    .padding(.trailing, 16)
                    .padding(.vertical, 12)
                }
            }
            .background(Color(.secondarySystemBackground))
        }
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color(.separator).opacity(0.3), lineWidth: 0.5)
        )
    }

    private static let stringPattern = try! NSRegularExpression(pattern: #""[^"]*""#)
    private static let typePattern = try! NSRegularExpression(pattern: "\\b[A-Z][a-zA-Z0-9]*\\b")
    private static let dotPattern = try! NSRegularExpression(pattern: #"\.[a-zA-Z][a-zA-Z0-9]*"#)
    private static let keywordPattern: NSRegularExpression = {
          let keywords = ["let", "var", "func", "struct", "class", "actor", "enum",
                          "if", "else", "guard", "return", "for", "in", "try", "await",
                          "async", "throws", "private", "public", "static", "import",
                          "true", "false", "nil", "self", "some", "any"]
          let pattern = "\\b(" + keywords.joined(separator: "|") + ")\\b"
          return try! NSRegularExpression(pattern: pattern)
      }()

    // Basic Swift syntax colouring
    private func attributedLine(_ line: String) -> AttributedString {
        var result = AttributedString(line)
        result.foregroundColor = UIColor.label

        applyColor(.systemOrange, using: Self.stringPattern, to: &result, line: line)
        applyColor(.systemPurple, using: Self.keywordPattern, to: &result, line: line)
        applyColor(.systemBlue, using: Self.typePattern, to: &result, line: line)
        applyColor(.systemTeal, using: Self.dotPattern, to: &result, line: line)

        // Apply comments last so syntax matches inside comments don't override them.
        if let commentRange = line.range(of: "//") {
            let nsStart = line.distance(from: line.startIndex, to: commentRange.lowerBound)
            if let attrRange = Range(NSRange(location: nsStart, length: line.count - nsStart), in: result) {
                result[attrRange].foregroundColor = UIColor.secondaryLabel
            }
        }

        return result
    }

    private func applyColor(_ color: UIColor, using regex: NSRegularExpression,
        to result: inout AttributedString, line: String) {
        let range = NSRange(line.startIndex..., in: line)

        regex.enumerateMatches(in: line, range: range) { match, _, _ in
            guard let match,
                  let attrRange = Range(match.range, in: result) else {
                return
            }

            result[attrRange].foregroundColor = color
        }
    }
}

// MARK: - Plain Code Block
struct PlainCodeBlock: View {
    let fgColor: Color
    let bgColor: Color
    let code: String

    var body: some View {
        Text(code)
            .font(.system(.callout, design: .monospaced))
            .foregroundStyle(fgColor)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding().background(bgColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
