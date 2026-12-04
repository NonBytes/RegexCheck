import SwiftUI
import AppKit

enum RegexSyntaxHighlighter {
    static func nsAttributedString(
        for pattern: String,
        isDark: Bool,
        fontSize: CGFloat = 13,
        weight: NSFont.Weight = .medium
    ) -> NSAttributedString {
        let font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: weight)
        let defaultColor = isDark
            ? NSColor(srgbRed: 0.94, green: 0.96, blue: 0.98, alpha: 1.0)
            : NSColor(srgbRed: 0.06, green: 0.09, blue: 0.16, alpha: 1.0)

        let result = NSMutableAttributedString(
            string: pattern,
            attributes: [.font: font, .foregroundColor: defaultColor]
        )

        let groupColor = isDark
            ? NSColor(srgbRed: 0.29, green: 0.87, blue: 0.50, alpha: 1.0)
            : NSColor(srgbRed: 0.08, green: 0.50, blue: 0.24, alpha: 1.0)
        let classColor = isDark
            ? NSColor(srgbRed: 0.38, green: 0.65, blue: 0.98, alpha: 1.0)
            : NSColor(srgbRed: 0.15, green: 0.39, blue: 0.92, alpha: 1.0)
        let quantColor = isDark
            ? NSColor(srgbRed: 0.98, green: 0.75, blue: 0.14, alpha: 1.0)
            : NSColor(srgbRed: 0.71, green: 0.33, blue: 0.04, alpha: 1.0)
        let anchorColor = isDark
            ? NSColor(srgbRed: 0.75, green: 0.52, blue: 0.99, alpha: 1.0)
            : NSColor(srgbRed: 0.49, green: 0.13, blue: 0.81, alpha: 1.0)
        let altColor = isDark
            ? NSColor(srgbRed: 0.97, green: 0.44, blue: 0.44, alpha: 1.0)
            : NSColor(srgbRed: 0.86, green: 0.15, blue: 0.15, alpha: 1.0)
        let escapeColor = isDark
            ? NSColor(srgbRed: 0.18, green: 0.83, blue: 0.75, alpha: 1.0)
            : NSColor(srgbRed: 0.06, green: 0.46, blue: 0.43, alpha: 1.0)

        let chars = Array(pattern.utf16)
        var i = 0

        func colorRange(_ start: Int, _ end: Int, _ color: NSColor) {
            guard start < end, end <= chars.count else { return }
            result.addAttribute(.foregroundColor, value: color, range: NSRange(location: start, length: end - start))
        }

        while i < chars.count {
            let u = chars[i]
            let ch = UnicodeScalar(u)

            // Backslash escape
            if ch == "\\" {
                if i + 1 < chars.count {
                    let next = UnicodeScalar(chars[i + 1])
                    if next == "d" || next == "D" || next == "w" || next == "W" || next == "s" || next == "S" {
                        colorRange(i, i + 2, classColor)
                    } else if next == "b" || next == "B" || next == "A" || next == "Z" || next == "z" {
                        colorRange(i, i + 2, anchorColor)
                    } else {
                        colorRange(i, i + 2, escapeColor)
                    }
                    i += 2
                } else {
                    colorRange(i, i + 1, altColor)
                    i += 1
                }
                continue
            }

            // Character class [...]
            if ch == "[" {
                var j = i + 1
                if j < chars.count && UnicodeScalar(chars[j]) == "^" { j += 1 }
                if j < chars.count && UnicodeScalar(chars[j]) == "]" { j += 1 }
                while j < chars.count {
                    if UnicodeScalar(chars[j]) == "\\" && j + 1 < chars.count {
                        j += 2
                        continue
                    }
                    if UnicodeScalar(chars[j]) == "]" {
                        j += 1
                        break
                    }
                    j += 1
                }
                colorRange(i, j, classColor)
                i = j
                continue
            }

            // Groups & Lookarounds
            if ch == "(" {
                if i + 1 < chars.count && UnicodeScalar(chars[i + 1]) == "?" {
                    if i + 2 < chars.count && UnicodeScalar(chars[i + 2]) == "<" {
                        // Lookbehind (?<=, (?<!) or named group (?<name>)
                        if i + 3 < chars.count && (UnicodeScalar(chars[i + 3]) == "=" || UnicodeScalar(chars[i + 3]) == "!") {
                            colorRange(i, i + 4, altColor)
                            i += 4
                        } else {
                            var j = i + 3
                            while j < chars.count && UnicodeScalar(chars[j]) != ">" { j += 1 }
                            let endIdx = min(j + 1, chars.count)
                            colorRange(i, endIdx, groupColor)
                            i = endIdx
                        }
                        continue
                    } else if i + 2 < chars.count && (UnicodeScalar(chars[i + 2]) == "=" || UnicodeScalar(chars[i + 2]) == "!") {
                        colorRange(i, i + 3, altColor)
                        i += 3
                        continue
                    } else if i + 2 < chars.count && UnicodeScalar(chars[i + 2]) == ":" {
                        colorRange(i, i + 3, groupColor)
                        i += 3
                        continue
                    }
                }
                colorRange(i, i + 1, groupColor)
                i += 1
                continue
            }

            if ch == ")" {
                colorRange(i, i + 1, groupColor)
                i += 1
                continue
            }

            // Quantifiers {n,m}
            if ch == "{" {
                var j = i + 1
                while j < chars.count && UnicodeScalar(chars[j]) != "}" { j += 1 }
                if j < chars.count {
                    var endIdx = j + 1
                    if endIdx < chars.count && (UnicodeScalar(chars[endIdx]) == "?" || UnicodeScalar(chars[endIdx]) == "+") {
                        endIdx += 1
                    }
                    colorRange(i, endIdx, quantColor)
                    i = endIdx
                    continue
                }
            }

            if ch == "*" || ch == "+" || ch == "?" {
                var endIdx = i + 1
                if endIdx < chars.count && (UnicodeScalar(chars[endIdx]) == "?" || UnicodeScalar(chars[endIdx]) == "+") {
                    endIdx += 1
                }
                colorRange(i, endIdx, quantColor)
                i = endIdx
                continue
            }

            if ch == "^" || ch == "$" {
                colorRange(i, i + 1, anchorColor)
                i += 1
                continue
            }

            if ch == "." {
                colorRange(i, i + 1, classColor)
                i += 1
                continue
            }

            if ch == "|" {
                colorRange(i, i + 1, altColor)
                i += 1
                continue
            }

            i += 1
        }

        return result
    }
}

struct RegexPatternText: View {
    let pattern: String
    var fontSize: CGFloat = 13
    var weight: NSFont.Weight = .medium
    var lineLimit: Int? = nil
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let nsAttr = RegexSyntaxHighlighter.nsAttributedString(
            for: pattern,
            isDark: colorScheme == .dark,
            fontSize: fontSize,
            weight: weight
        )
        if let attr = try? AttributedString(nsAttr, including: \.appKit) {
            Text(attr)
                .lineLimit(lineLimit)
                .textSelection(.enabled)
        } else {
            Text(pattern)
                .font(.system(size: fontSize, weight: .medium, design: .monospaced))
                .lineLimit(lineLimit)
                .textSelection(.enabled)
        }
    }
}

struct RegexPatternField: NSViewRepresentable {
    @Binding var text: String
    var placeholder: String = "Enter regular expression..."
    var fontSize: CGFloat = 13.5
    let isDark: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = false
        scrollView.hasHorizontalScroller = false
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder

        let textView = SingleLineRegexTextView(frame: NSRect(x: 0, y: 0, width: 500, height: 22))
        textView.delegate = context.coordinator
        textView.isEditable = true
        textView.isSelectable = true
        textView.isRichText = false
        textView.allowsUndo = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.drawsBackground = false
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainerInset = NSSize(width: 0, height: 2)
        textView.textContainer?.lineFragmentPadding = 0
        textView.textContainer?.widthTracksTextView = true
        textView.string = text

        scrollView.documentView = textView
        applyHighlight(to: textView)
        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? NSTextView else { return }
        context.coordinator.parent = self
        if textView.string != text {
            let selected = textView.selectedRanges
            textView.string = text
            textView.selectedRanges = selected
        }
        applyHighlight(to: textView)
    }

    private func applyHighlight(to textView: NSTextView) {
        guard let storage = textView.textStorage else { return }
        let highlighted = RegexSyntaxHighlighter.nsAttributedString(
            for: textView.string,
            isDark: isDark,
            fontSize: fontSize,
            weight: .medium
        )
        let selected = textView.selectedRanges
        storage.beginEditing()
        storage.setAttributedString(highlighted)
        storage.endEditing()
        textView.selectedRanges = selected
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: RegexPatternField

        init(_ parent: RegexPatternField) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            let cleaned = textView.string.replacingOccurrences(of: "\n", with: "")
            if cleaned != textView.string {
                textView.string = cleaned
            }
            if parent.text != cleaned {
                parent.text = cleaned
            }
        }

        func textView(_ textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
            if commandSelector == #selector(NSResponder.insertNewline(_:)) {
                return true
            }
            return false
        }
    }
}

private final class SingleLineRegexTextView: NSTextView {
    override var intrinsicContentSize: NSSize {
        NSSize(width: NSView.noIntrinsicMetric, height: 22)
    }
}
