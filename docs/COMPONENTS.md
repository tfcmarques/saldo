# SaldoUI components

Every component of [`Packages/SaldoUI`](../Packages/SaldoUI), one Swift file each. The package
knows nothing about ledgers or accounts, so it works in any macOS 14 app. The rules for using
the components are in [DESIGN.md](DESIGN.md).

See them all working:

```bash
swift run --package-path Packages/SaldoUI Gallery
```

## Using the package

Saldo depends on it by path in `Package.swift`. In another app, do the same:

```swift
dependencies: [.package(path: "Packages/SaldoUI")],
targets: [.executableTarget(name: "MyApp", dependencies: ["SaldoUI"])]
```

```swift
import SaldoUI
import SwiftUI

struct Example: View {
    @State private var range = "Month"

    var body: some View {
        VStack {
            FigureText(amount: 25_428.92, currencyCode: "EUR", font: DS.Typeface.display)
            SegmentedPicker(
                "Range", selection: $range,
                options: ["Week", "Month", "Year"].map { PillOption(value: $0, label: $0) })
            Button("Add entry", systemImage: "plus") {}
                .buttonStyle(.pill(.primary))
        }
        .surface()
    }
}
```

The app can set three things, then rebuild its window (`.id(...)` on the root view):

| Setting | What it does |
|---|---|
| `DS.customAccent` | Replaces the red accent. `nil` keeps it |
| `DS.Typeface.scale` | Multiplies every text size |
| `DS.drawsFlat` | Draws glass as flat fills, for offscreen pictures |

Nothing here uses the network, the microphone or location. `LinkCard`, `RecordButton`,
`LevelBars` and `PinPlacer` take that content from the app.

## Contents

- [Buttons](#buttons)
- [Choices](#choices)
- [Sliders](#sliders)
- [Fields](#fields)
- [Dates](#dates)
- [Figures](#figures)
- [Status](#status)
- [Lists](#lists)
- [Navigation](#navigation)
- [Text](#text)
- [Media](#media)
- [Backgrounds](#backgrounds)
- [Materials](#materials)
- [Support](#support)

### Essentials

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Core-dark.png">
  <img src="images/components/Core-light.png" alt="Buttons, segments, switches, fields, rows and figures of SaldoUI">
</picture>

## Buttons

Things you press to make something happen.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Actions-dark.png">
  <img src="images/components/Actions-light.png" alt="The buttons components">
</picture>

| Component | What it is |
|---|---|
| [`HoldButton`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/HoldButton.swift) | For what cannot be undone: hold it until it fills. A plain click, the keyboard and VoiceOver call `onClick` instead, which should ask first. |
| [`.buttonStyle(.icon)`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/IconButtonStyle.swift) | Small icon-only button for row actions like edit and delete. |
| [`.buttonStyle(.pill)`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/PillButtonStyle.swift) | The text button: solid ink for the main action, glass for the others, clear for the quiet ones. `compact` is for cards and forms. |

## Choices

Picking from options that are known.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Choices-dark.png">
  <img src="images/components/Choices-light.png" alt="The choices components">
</picture>

| Component | What it is |
|---|---|
| [`CheckMark`](../Packages/SaldoUI/Sources/SaldoUI/Choices/CheckMark.swift) | A ring that fills with ink while a tick draws itself. |
| [`.toggleStyle(.check)`](../Packages/SaldoUI/Sources/SaldoUI/Choices/CheckToggleStyle.swift) | A small check beside its label, for a toggle inside a row. |
| [`ChipGroup`](../Packages/SaldoUI/Sources/SaldoUI/Choices/ChipGroup.swift) | Wrapping chips. One choice filters a list, several describe something. With a limit, the rest dim once it is reached and refuse with a shake. |
| [`ColorSwatches`](../Packages/SaldoUI/Sources/SaldoUI/Choices/ColorSwatches.swift) | Named colours to pick one of. The ring travels to the one you click. |
| [`.toggleStyle(.ink)`](../Packages/SaldoUI/Sources/SaldoUI/Choices/InkToggleStyle.swift) | An on and off switch whose thumb stretches across and gathers in. Ink when on. A `Form` resets the toggle style, so set it on each `Toggle`. |
| [`PillOption`](../Packages/SaldoUI/Sources/SaldoUI/Choices/PillOption.swift) | One choice of a `PillPicker`, `SegmentedPicker` or `InlineSelect`. |
| [`PillPicker`](../Packages/SaldoUI/Sources/SaldoUI/Choices/PillPicker.swift) | A choice shown as a pill that opens a native menu with checkmarks, icons and a header. `allOption` ("All accounts") sits first, above a divider; any other choice is a filter in effect, so the button turns to ink. |
| [`SegmentedPicker`](../Packages/SaldoUI/Sources/SaldoUI/Choices/SegmentedPicker.swift) | A choice between a few short options, all visible. Click, drag across, or use the arrow keys. For more than five options or long names use `PillPicker`. |

## Sliders

Setting a number by moving something.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Sliders-dark.png">
  <img src="images/components/Sliders-light.png" alt="The sliders components">
</picture>

| Component | What it is |
|---|---|
| [`NumberScrubber`](../Packages/SaldoUI/Sources/SaldoUI/Sliders/NumberScrubber.swift) | Minus, a number and plus. Hold a button to keep going, or drag the number sideways. |

## Fields

Typing.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Fields-dark.png">
  <img src="images/components/Fields-light.png" alt="The fields components">
</picture>

| Component | What it is |
|---|---|
| [`AmountExpression`](../Packages/SaldoUI/Sources/SaldoUI/Fields/AmountExpression.swift) | Evaluates the arithmetic typed into a money field.  A trailing `%` on the right side of `+` or `-` is that percent of the other side, so `100 + 10%` is 110 and `80 - 10%` is 72. Anywhere else, `%` divides that number by 100, so `200 * 15%` is 30. |
| [`AmountField`](../Packages/SaldoUI/Sources/SaldoUI/Fields/AmountField.swift) | A money field that accepts arithmetic. A finished calculation shows its result at the trailing edge of the same row, or below the figure when it is prominent. |
| [`InlineAddRow`](../Packages/SaldoUI/Sources/SaldoUI/Fields/InlineAddRow.swift) | The last row of a list, which becomes a field when clicked. Return adds and keeps going; Return on nothing, or Escape, puts it away. |
| [`SearchField`](../Packages/SaldoUI/Sources/SaldoUI/Fields/SearchField.swift) | Search field with a magnifying glass, a clear button and an ink focus ring. |

## Dates

Days, weeks and moments.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Dates-dark.png">
  <img src="images/components/Dates-light.png" alt="The dates components">
</picture>

| Component | What it is |
|---|---|
| [`DayPicker`](../Packages/SaldoUI/Sources/SaldoUI/Dates/DayPicker.swift) | A date in a button that opens a month. |
| [`dayTitle`](../Packages/SaldoUI/Sources/SaldoUI/Dates/DayTitle.swift) | "Today", "Yesterday", then the weekday and date. The year only shows when it is not this one. |
| [`MonthGrid`](../Packages/SaldoUI/Sources/SaldoUI/Dates/MonthGrid.swift) | The days of one month in weeks, following the Mac's calendar. The date pickers below share it. |

## Figures

Amounts, and the charts that show them.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Data-dark.png">
  <img src="images/components/Data-light.png" alt="The figures components">
</picture>

| Component | What it is |
|---|---|
| [`BreakdownRing`](../Packages/SaldoUI/Sources/SaldoUI/Figures/BreakdownRing.swift) | Parts of a whole as a ring with its list. Pointing at a part, or its row, lifts it and shows its amount and share in the middle. |
| [`ChartTooltip`](../Packages/SaldoUI/Sources/SaldoUI/Figures/ChartTooltip.swift) | The flag that rides a chart's reading. |
| [`chartTooltipPosition`](../Packages/SaldoUI/Sources/SaldoUI/Figures/ChartTooltip.swift) | Above the anchor, kept inside the chart. |
| [`DayHeatmap`](../Packages/SaldoUI/Sources/SaldoUI/Figures/DayHeatmap.swift) | A day per cell and a week per column, in the accent, stronger where more happened. It shows as many weeks as fit, ending today. Pointing at a day reads it in a tooltip. |
| [`FigureText`](../Packages/SaldoUI/Sources/SaldoUI/Figures/FigureText.swift) | A key figure. The decimals step back so the whole amount reads first, and the digits roll when the amount changes. |
| [`HistoryChart`](../Packages/SaldoUI/Sources/SaldoUI/Figures/HistoryChart.swift) | Amounts over time as step lines, a single line with a fill fading out below it. Pointing anywhere reads that day. The pointer's state lives here, so moving it never rebuilds the data. |
| [`KeyFigure`](../Packages/SaldoUI/Sources/SaldoUI/Figures/KeyFigure.swift) | A figure with its name above and what it means below. Put several in a row or a column of one surface, with a `Divider` between them. |
| [`MoneyText`](../Packages/SaldoUI/Sources/SaldoUI/Figures/MoneyText.swift) | An amount in tabular figures. Money coming in is green with a plus sign. |
| [`ProgressBar`](../Packages/SaldoUI/Sources/SaldoUI/Figures/ProgressBar.swift) | Thin progress track. Unlike the system's bar it draws nothing at zero. |
| [`Sparkline`](../Packages/SaldoUI/Sources/SaldoUI/Figures/Sparkline.swift) | A tiny balance line with no axis, for the shape of a change beside its figure. |

## Status

What is happening, what happened, and what is missing.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Status-dark.png">
  <img src="images/components/Status-light.png" alt="The status components">
</picture>

| Component | What it is |
|---|---|
| [`EmptyState`](../Packages/SaldoUI/Sources/SaldoUI/Status/EmptyState.swift) | Nothing to show yet, or nothing that matches: what this is, and what to do about it. |
| [`Notice`](../Packages/SaldoUI/Sources/SaldoUI/Status/Notice.swift) | Something on this page needs attention. Clicking it goes to where it is fixed. |
| [`StatusBadge`](../Packages/SaldoUI/Sources/SaldoUI/Status/StatusBadge.swift) | Compact chip for statuses like "Scheduled" or a change in value. The text carries the tone; the chip itself stays neutral. |
| [`UndoToast`](../Packages/SaldoUI/Sources/SaldoUI/Status/UndoToast.swift) | Offers to bring back what was just deleted. A ring shows the time left, and it waits while the pointer is on it. |

## Lists

Rows, and lists that change.

| Component | What it is |
|---|---|
| [`DetailLine`](../Packages/SaldoUI/Sources/SaldoUI/Lists/DetailLine.swift) | Secondary facts side by side, told apart by space and tone. Saldo never joins text with separator glyphs (dots, bars, dashes). |
| [`FoldHeader`](../Packages/SaldoUI/Sources/SaldoUI/Lists/FoldHeader.swift) | A section title that folds its rows away. The chevron points at the rows when they show. |
| [`IconTile`](../Packages/SaldoUI/Sources/SaldoUI/Lists/IconTile.swift) | Neutral tile with an outline symbol, used for accounts, categories and transfers. The symbol carries the colour the person chose. |
| [`SectionLabel`](../Packages/SaldoUI/Sources/SaldoUI/Lists/SectionLabel.swift) | Small grey heading above a group of rows. |
| [`TransactionRow`](../Packages/SaldoUI/Sources/SaldoUI/Lists/TransactionRow.swift) | One ledger line: icon tile, title over detail, signed amount on the right. |

## Navigation

Where you are and where you can go.

| Component | What it is |
|---|---|
| [`PageHeader`](../Packages/SaldoUI/Sources/SaldoUI/Navigation/PageHeader.swift) | Title row at the top of every section, with that section's actions as pills. |

## Text

Text that does more than sit there.

| Component | What it is |
|---|---|
| [`HighlightedText`](../Packages/SaldoUI/Sources/SaldoUI/Text/HighlightedText.swift) | Text that marks where it matches the current search, so a result shows why it is there. |

## Media

Pictures, sound, files and people.

| Component | What it is |
|---|---|
| [`Avatar`](../Packages/SaldoUI/Sources/SaldoUI/Media/Avatar.swift) | A person: their picture, or their initials. Ink is for the owner, grey for everyone else. |

## Backgrounds

Behind a title. Use sparingly: at most one on a screen.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Backgrounds-dark.png">
  <img src="images/components/Backgrounds-light.png" alt="The backgrounds components">
</picture>

| Component | What it is |
|---|---|
| [`DotField`](../Packages/SaldoUI/Sources/SaldoUI/Backgrounds/DotField.swift) | A field of dots that swell and warm around the pointer. |

## Materials

The surfaces everything else is made of.

| Component | What it is |
|---|---|
| [`.formHint()`](../Packages/SaldoUI/Sources/SaldoUI/Materials/FormHint.swift) | Explanation under a form field: small, secondary, never the main message. |
| [`.glassFill()`](../Packages/SaldoUI/Sources/SaldoUI/Materials/Glass.swift) | The material of controls and floating panels: Liquid Glass where it exists, otherwise a flat fill with a hairline. |
| [`.glassFill()`](../Packages/SaldoUI/Sources/SaldoUI/Materials/Glass.swift) | The same material in another shape, like a capsule. |
| [`.pageBackground()`](../Packages/SaldoUI/Sources/SaldoUI/Materials/Page.swift) | Page background for a section's root view, and behind a pinned `PageHeader` so scrolled content does not show through the title. |
| [`.pageList()`](../Packages/SaldoUI/Sources/SaldoUI/Materials/Page.swift) | Lists drawn on the page background instead of the system's grouped grey. |
| [`CardBackground`](../Packages/SaldoUI/Sources/SaldoUI/Materials/Surface.swift) | A card: flat fill with a hairline that is brightest along the top edge. |
| [`.surface()`](../Packages/SaldoUI/Sources/SaldoUI/Materials/Surface.swift) | A grouped area on the page background. |

## Support

Small parts the others share.

| Component | What it is |
|---|---|
| [`FlowLayout`](../Packages/SaldoUI/Sources/SaldoUI/Support/FlowLayout.swift) | Lays views out in lines, starting a new one when the width runs out. |
| [`FormRow`](../Packages/SaldoUI/Sources/SaldoUI/Support/FormRow.swift) | A row of a `Form` with a control that is taller than its label, centred on it. `LabeledContent` lines the two up by the top instead. |
| [`quietYAxis`](../Packages/SaldoUI/Sources/SaldoUI/Support/QuietAxis.swift) | Y axis with faint dashed gridlines and muted labels. |
| [`Shake`](../Packages/SaldoUI/Sources/SaldoUI/Support/Shake.swift) | A short sideways shake for "no". Add one to `animatableData` to play it. |
| [`Symbol`](../Packages/SaldoUI/Sources/SaldoUI/Support/Symbol.swift) | Saldo stores some SF Symbols in their filled form; the UI draws the outline family. |
| [`Tone`](../Packages/SaldoUI/Sources/SaldoUI/Support/Tone.swift) | What a badge or notice means, and the colour that says so. |

## Adding a component

1. Put it in its own file under the folder it belongs to, with a `///` comment that says what it
   is. Make the type, its `init` and `body` public.
2. Build it from `DS` tokens and the materials. Take animations from `DS.Motion`.
3. Give custom controls an `.accessibilityRepresentation` or a label, value and action.
4. Add a `Demo` to its gallery page, look at it in light and dark, then add it here.

To refresh the pictures:

```bash
mkdir -p /tmp/gallery
GALLERY_SNAPSHOT_DIR=/tmp/gallery swift run --package-path Packages/SaldoUI Gallery
```
