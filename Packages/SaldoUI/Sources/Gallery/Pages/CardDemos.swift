import SaldoUI
import SwiftUI

struct CardDemos: View {
    @State private var showsBack = false
    @State private var deck = ["Coffee, €4,20", "Cinema, €9,00", "Taxi, €12,50"].map(Named.init)
    @State private var page: String? = "Wallet"

    private let accounts = ["Wallet", "Everyday", "Rainy day", "Index fund"].map(Named.init)

    var body: some View {
        Demo("TwoSidedCard, click or drag") {
            TwoSidedCard(showsBack: $showsBack) {
                VStack(alignment: .leading) {
                    Text("Net worth").formHint()
                    FigureText(amount: 25_428.92, currencyCode: "EUR")
                }
            } back: {
                Text("Everything you own, less what you owe")
            }
        }
        Demo("TiltCard, point at it") {
            TiltCard {
                VStack(alignment: .leading, spacing: DS.Space.l) {
                    Image(systemName: "creditcard").font(DS.Typeface.title1)
                    FigureText(amount: 10_317, currencyCode: "EUR")
                }
            }
        }
        Demo("DriftCard") {
            DriftCard(title: "Lisbon", detail: "Saved for May", height: 170) {
                LinearGradient(
                    colors: [.orange, .pink, .indigo], startPoint: .top, endPoint: .bottom)
            }
        }
        Demo("SortDeck, drag or use the arrow keys") {
            SortDeck(items: $deck, leftTitle: "Personal", rightTitle: "Shared") { _, _ in
            } card: { item in
                Text(item.id).font(DS.Typeface.title3).frame(height: 70).surface()
            }
            .frame(height: 160)
        }
        Demo("PassStack, click one") {
            PassStack(items: accounts) {
                switch $0.id {
                case "Wallet": Color(light: 0x1F3A5F, dark: 0x1F3A5F)
                case "Everyday": Color(light: 0x7A2E2E, dark: 0x7A2E2E)
                case "Rainy day": Color(light: 0x2E5B46, dark: 0x2E5B46)
                default: Color(light: 0x2B2B2B, dark: 0x2B2B2B)
                }
            } header: { item in
                HStack {
                    Text(item.id).font(DS.Typeface.bodyStrong)
                    Spacer()
                    Text("EUR").font(DS.Typeface.caption)
                }
            } details: { _ in
                Text("€1 240,00").font(DS.Typeface.figure)
            }
        }
        Demo("DepthPager") {
            DepthPager(items: accounts, current: $page) { item in
                Text(item.id).font(DS.Typeface.title3).frame(height: 80).surface()
            }
        }
        Demo("ExpandingCard, click it") {
            ExpandingCard(title: "Porto", detail: "Weekend trip") {
                LinearGradient(colors: [.teal, .blue], startPoint: .top, endPoint: .bottom)
            } actions: {
                Button("Open") {}.buttonStyle(.pill(.primary, compact: true))
            }
        }
    }
}
