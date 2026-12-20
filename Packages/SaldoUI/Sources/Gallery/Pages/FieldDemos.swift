import SaldoUI
import SwiftUI

struct FieldDemos: View {
    @State private var empty = ""
    @State private var email = "alex@example.com"
    @State private var password = "saldo2026"
    @State private var place = ""
    @State private var tags = ["Home", "Shared"]
    @State private var message = ""
    @State private var items = [Named("Oat milk"), Named("Lemons")]
    @State private var strokes: [[CGPoint]] = [
        (0..<60).map { CGPoint(x: 40 + Double($0) * 3.2, y: 74 + sin(Double($0) * 0.34) * 24) }
    ]
    @State private var counts = ["Adults": 2, "Children": 1]

    var body: some View {
        Demo("FloatingField") {
            VStack(spacing: DS.Space.s) {
                FloatingField(title: "Name", text: $empty, hint: "As it is on the account")
                FloatingField(
                    title: "Email", text: $email, systemImage: "envelope", limit: 40,
                    problem: { $0.contains("@") ? nil : "This needs an @" })
            }
        }
        Demo("PasswordField") {
            PasswordField(
                title: "Password", text: $password,
                rules: [
                    .init(title: "At least 8 characters") { $0.count >= 8 },
                    .init(title: "A number") { $0.contains(where: \.isNumber) },
                    .init(title: "A capital letter") { $0.contains(where: \.isUppercase) },
                ])
        }
        Demo("SuggestField, try \"li\"") {
            SuggestField(title: "City", text: $place) { typed in
                ["Lisbon", "Lille", "Dublin", "Berlin", "Porto"].filter {
                    $0.localizedCaseInsensitiveContains(typed)
                }
            }
        }
        Demo("TagField") { TagField(title: "Add a tag", tags: $tags) }
        Demo("MentionField, type @") {
            MentionField(
                title: "Message", text: $message, people: ["Ana Reis", "Sam Cole", "Li Wei"])
        }
        Demo("InlineAddRow") {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(items) { Text($0.id).frame(height: 30) }
                InlineAddRow(title: "New item") { items.append(Named($0)) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        Demo("QuickCapture") {
            QuickCapture(
                title: "Quick add", prompt: "What is it?", chips: ["Today", "Tomorrow", "Shared"]
            ) { _, _ in }
        }
        Demo("SignatureField") { SignatureField(strokes: $strokes) }
        Demo("ConvertedValue") {
            ConvertedValue(
                value: 120,
                units: [
                    .init(title: "EUR", rate: 1) { $0.formatted(.currency(code: "EUR")) },
                    .init(title: "USD", rate: 1.08) { $0.formatted(.currency(code: "USD")) },
                ])
        }
        Demo("CountPanel") {
            CountPanel(
                kinds: [
                    .init(title: "Adults", range: 1...9),
                    .init(title: "Children", detail: "Under 12"),
                ], counts: $counts
            ) { "\($0.values.reduce(0, +)) people" }
        }
    }
}
