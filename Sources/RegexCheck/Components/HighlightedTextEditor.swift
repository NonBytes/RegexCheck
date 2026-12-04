import SwiftUI
import AppKit

struct HighlightedTextEditor: NSViewRepresentable {
    @Binding var text: String
    let matches: [RegexMatchResult]
    let isDark: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder

        let textView = NSTextView()
        textView.delegate = context.coordinator
        textView.isEditable = true
        textView.isSelectable = true
        textView.isRichText = false
        textView.allowsUndo = true
        textView.usesFindBar = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        textView.textContainerInset = NSSize(width: 10, height: 10)
        textView.drawsBackground = false
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.string = text

        scrollView.documentView = textView
        applyHighlights(to: textView)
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
        applyHighlights(to: textView)
    }

    private func applyHighlights(to textView: NSTextView) {
        guard let storage = textView.textStorage else { return }
        let fullRange = NSRange(location: 0, length: storage.length)
        let baseTextColor = isDark ? NSColor(srgbRed: 0.94, green: 0.96, blue: 0.98, alpha: 1.0) : NSColor(srgbRed: 0.06, green: 0.09, blue: 0.16, alpha: 1.0)
        let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)

        storage.beginEditing()
        storage.setAttributes([
            .font: font,
            .foregroundColor: baseTextColor
        ], range: fullRange)

        let evenBg = isDark ? NSColor(srgbRed: 0.15, green: 0.39, blue: 0.92, alpha: 0.35) : NSColor(srgbRed: 0.86, green: 0.92, blue: 1.0, alpha: 1.0)
        let oddBg = isDark ? NSColor(srgbRed: 0.08, green: 0.50, blue: 0.35, alpha: 0.35) : NSColor(srgbRed: 0.86, green: 0.98, blue: 0.91, alpha: 1.0)

        for (index, match) in matches.enumerated() {
            let range = NSRange(location: match.rangeLocation, length: match.rangeLength)
            guard range.location != NSNotFound,
                  range.location + range.length <= storage.length,
                  range.length > 0 else { continue }
            let bg = index % 2 == 0 ? evenBg : oddBg
            storage.addAttribute(.backgroundColor, value: bg, range: range)
        }
        storage.endEditing()
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: HighlightedTextEditor

        init(_ parent: HighlightedTextEditor) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            let updated = textView.string
            if parent.text != updated {
                parent.text = updated
            }
        }
    }
}
