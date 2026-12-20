import SaldoUI
import SwiftUI

struct ChoiceDemos: View {
    @State private var level = 2
    @State private var grid = true
    @State private var sort = "Newest"
    @State private var plan: Set<String> = ["Monthly"]
    @State private var extras: Set<String> = ["Bills"]
    @State private var chips: Set<String> = ["Groceries", "Travel"]
    @State private var slot: String? = "10:30"
    @State private var mode: String?
    @State private var zoom = 1.0

    var body: some View {
        Demo("LevelSlider") {
            LevelSlider("Detail", levels: ["Off", "Low", "Medium", "High"], level: $level)
        }
        Demo("LayoutToggle") { LayoutToggle(showsGrid: $grid) }
        Demo("InlineSelect") {
            InlineSelect(
                title: "Sort by", selection: $sort,
                options: ["Newest", "Oldest", "Largest"].map { PillOption(value: $0, label: $0) })
        }
        Demo("ChoiceList, one answer") {
            ChoiceList(
                options: [
                    .init(value: "Monthly", title: "Monthly", detail: "Renews on the 1st"),
                    .init(value: "Yearly", title: "Yearly", detail: "Two months free"),
                ], selection: $plan)
        }
        Demo("ChoiceList, several answers") {
            ChoiceList(
                options: ["Bills", "Debts", "Accounts"].map { .init(value: $0, title: $0) },
                selection: $extras, allowsSeveral: true)
        }
        Demo("ChipGroup, up to three") {
            ChipGroup(
                chips: [("Groceries", 16), ("Travel", 4), ("Coffee", 9), ("Health", 7), ("Home", 2)]
                    .map { .init(value: $0.0, title: $0.0, count: $0.1) },
                selection: $chips, limit: 3)
        }
        Demo("SlotGrid") {
            SlotGrid(
                slots: ["9:00", "9:30", "10:00", "10:30", "11:00", "11:30"].map {
                    .init(title: $0, isAvailable: $0 != "9:30" && $0 != "11:00")
                }, selection: $slot)
        }
        Demo("ModeBar") {
            ModeBar(
                modes: [
                    .init(title: "Note", systemImage: "pencil"),
                    .init(title: "Photo", systemImage: "photo"),
                    .init(title: "Voice", systemImage: "waveform"),
                ], selection: $mode
            ) { Text("\($0) tools").formHint() }
        }
        Demo("ZoomStops") { ZoomStops(stops: [0.5, 1, 2, 5], value: $zoom) }
    }
}
