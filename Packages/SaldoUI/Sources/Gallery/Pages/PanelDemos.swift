import SaldoUI
import SwiftUI

struct PanelDemos: View {
    @State private var notices: [NoticePile.Item] = [
        .init(
            title: "Rent is due", message: "€950,00 from Everyday", systemImage: "house",
            date: .now.addingTimeInterval(-120)),
        .init(
            title: "Salary arrived", message: "€2 850,00 into Everyday", systemImage: "briefcase",
            date: .now.addingTimeInterval(-7200)),
        .init(
            title: "Backup saved", message: "The daily encrypted copy", systemImage: "externaldrive",
            date: .now.addingTimeInterval(-86400)),
    ]
    @State private var step = 0
    @State private var tour: Int? = 0
    @State private var isClosed = false

    var body: some View {
        Demo("ConfirmCard") {
            ConfirmCard(
                title: "Delete Wallet?", message: "Its 12 entries go with it",
                systemImage: "trash", confirmTitle: "Delete", isDestructive: true, confirm: {},
                cancel: {})
        }
        Demo("NoticePile, click it") { NoticePile(items: $notices) }
        Demo("PermissionCard") {
            PermissionCard(
                title: "Know before it is due", message: "Saldo can tell you the day before",
                examples: ["Rent is due tomorrow", "Phone is due on Friday", "Gym was paid"],
                systemImage: "bell", request: { true }, later: {})
        }
        Demo("StepPanel") {
            StepPanel(
                titles: ["Send", "Review", "Done"], buttonTitles: ["Review", "Send", "Close"],
                step: $step, finish: { step = 0 }
            ) { step in
                VStack(alignment: .leading, spacing: DS.Space.xs) {
                    if step == 0 { FigureText(amount: 40, currencyCode: "EUR") }
                    if step == 1 {
                        LabeledContent("To", value: "Rainy day")
                        LabeledContent("Amount", value: "€40,00")
                    }
                    if step == 2 { Text("€40,00 is on its way") }
                }
            }
        }
        Demo("guidedTour") {
            VStack(alignment: .leading, spacing: DS.Space.l) {
                Button("Add entry", systemImage: "plus") {}.buttonStyle(.pill(.primary)).tourStop(0)
                Button("Transfer") {}.buttonStyle(.pill(.secondary)).tourStop(1)
                Button("Start again") { tour = 0 }.buttonStyle(.pill(.tertiary, compact: true))
            }
            .frame(maxWidth: .infinity, minHeight: 230, alignment: .topLeading)
            .padding(DS.Space.xs)
            .guidedTour(
                ["Record what you spend or earn", "Move money between accounts"], current: $tour)
        }
        Demo("tossToClose, drag it away") {
            ZStack {
                Button("Bring it back") { isClosed = false }.buttonStyle(.pill(.tertiary))
                if !isClosed { Text("Drag me").surface().background(DS.Palette.background).tossToClose { isClosed = true } }
            }
        }
    }
}
