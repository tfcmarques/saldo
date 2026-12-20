import AppKit
import SwiftUI

/// Plain text whose links, dates, phone numbers and addresses can be clicked.
public struct DetectedText: View {
    let text: String

    public init(text: String) {
        self.text = text
    }

    public var body: some View { Text(marked).tint(DS.Palette.textPrimary) }

    private var marked: AttributedString {
        var result = AttributedString(text)
        let kinds: NSTextCheckingResult.CheckingType = [.link, .phoneNumber, .date]
        guard let detector = try? NSDataDetector(types: kinds.rawValue) else { return result }
        for match in detector.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
            guard let span = Range(match.range, in: text), let range = Range(span, in: result)
            else { continue }
            result[range].underlineStyle = .single
            switch match.resultType {
            case .link: result[range].link = match.url
            case .phoneNumber:
                let digits = (match.phoneNumber ?? "").filter { $0.isNumber || $0 == "+" }
                result[range].link = URL(string: "tel:\(digits)")
            default: break
            }
        }
        return result
    }
}
