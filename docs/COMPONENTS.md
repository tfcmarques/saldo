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
- [Cards](#cards)
- [Navigation](#navigation)
- [Panels](#panels)
- [Text](#text)
- [Assistant](#assistant)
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
| [`ActionFan`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/ActionFan.swift) | One round button whose actions fan out above it, each with its name. |
| [`AsyncButton`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/AsyncButton.swift) | A button for work that takes a moment. It shows the work in its own label, then the result, and goes back to its title so a failure can be tried again. |
| [`HoldButton`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/HoldButton.swift) | For what cannot be undone: hold it until it fills. A plain click, the keyboard and VoiceOver call `onClick` instead, which should ask first. |
| [`.buttonStyle(.icon)`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/IconButtonStyle.swift) | Small icon-only button for row actions like edit and delete. |
| [`PauseControl`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/PauseControl.swift) | Pause for something that is running. Pausing splits it into Resume and Finish. |
| [`.buttonStyle(.pill)`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/PillButtonStyle.swift) | The text button: solid ink for the main action, glass for the others, clear for the quiet ones. `compact` is for cards and forms. |
| [`ReactionButton`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/ReactionButton.swift) | Like or keep something. The count rolls and the symbol fills. |
| [`RecordButton`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/RecordButton.swift) | Press and hold to record; letting go finishes it. The app does the recording and feeds the levels (0 to 1) back, so this never touches the microphone. |
| [`SlideToConfirm`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/SlideToConfirm.swift) | Drag the handle all the way across to confirm. For moments when a click is too easy. VoiceOver and the keyboard get a plain button. |
| [`SnapshotButton`](../Packages/SaldoUI/Sources/SaldoUI/Buttons/SnapshotButton.swift) | Takes a picture of a view: a flash, then the picture as a small print to drag out. |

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
| [`ChoiceList`](../Packages/SaldoUI/Sources/SaldoUI/Choices/ChoiceList.swift) | One or several answers from a short list, each with room for an explanation. |
| [`ColorSwatches`](../Packages/SaldoUI/Sources/SaldoUI/Choices/ColorSwatches.swift) | Named colours to pick one of. The ring travels to the one you click. |
| [`.toggleStyle(.ink)`](../Packages/SaldoUI/Sources/SaldoUI/Choices/InkToggleStyle.swift) | An on and off switch whose thumb stretches across and gathers in. Ink when on. A `Form` resets the toggle style, so set it on each `Toggle`. |
| [`InlineSelect`](../Packages/SaldoUI/Sources/SaldoUI/Choices/InlineSelect.swift) | Shows the choice, and opens in place into the list of options. |
| [`LayoutToggle`](../Packages/SaldoUI/Sources/SaldoUI/Choices/LayoutToggle.swift) | Switches a collection between rows and tiles. Give items a `matchedGeometryEffect` and they travel from one layout to the other. |
| [`LevelSlider`](../Packages/SaldoUI/Sources/SaldoUI/Choices/LevelSlider.swift) | A few named stops on a track, like Off, Low and High. Click a stop or drag. |
| [`ModeBar`](../Packages/SaldoUI/Sources/SaldoUI/Choices/ModeBar.swift) | A row of capsule modes. Picking one folds the others away and shows that mode's controls. |
| [`PillOption`](../Packages/SaldoUI/Sources/SaldoUI/Choices/PillOption.swift) | One choice of a `PillPicker`, `SegmentedPicker` or `InlineSelect`. |
| [`PillPicker`](../Packages/SaldoUI/Sources/SaldoUI/Choices/PillPicker.swift) | A choice shown as a pill that opens a native menu with checkmarks, icons and a header. `allOption` ("All accounts") sits first, above a divider; any other choice is a filter in effect, so the button turns to ink. |
| [`SegmentedPicker`](../Packages/SaldoUI/Sources/SaldoUI/Choices/SegmentedPicker.swift) | A choice between a few short options, all visible. Click, drag across, or use the arrow keys. For more than five options or long names use `PillPicker`. |
| [`SlotGrid`](../Packages/SaldoUI/Sources/SaldoUI/Choices/SlotGrid.swift) | A grid of things to pick one of, like times or sizes, where some are taken. |
| [`ZoomStops`](../Packages/SaldoUI/Sources/SaldoUI/Choices/ZoomStops.swift) | Preset values in a row. Drag across for anything in between. |

## Sliders

Setting a number by moving something.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Sliders-dark.png">
  <img src="images/components/Sliders-light.png" alt="The sliders components">
</picture>

| Component | What it is |
|---|---|
| [`DialTimer`](../Packages/SaldoUI/Sources/SaldoUI/Sliders/DialTimer.swift) | A countdown set by turning a handle around a ring. A full turn is `limit` seconds. |
| [`NumberScrubber`](../Packages/SaldoUI/Sources/SaldoUI/Sliders/NumberScrubber.swift) | Minus, a number and plus. Hold a button to keep going, or drag the number sideways. |
| [`ShareSplitter`](../Packages/SaldoUI/Sources/SaldoUI/Sliders/ShareSplitter.swift) | Splits an amount between people: what each one pays, and a dot per person. |
| [`SpanSlider`](../Packages/SaldoUI/Sources/SaldoUI/Sliders/SpanSlider.swift) | Picks a low and a high value on one line, like an amount from 20 to 80. |
| [`StarRating`](../Packages/SaldoUI/Sources/SaldoUI/Sliders/StarRating.swift) | One to five stars, clicked or dragged across. |
| [`SwellSlider`](../Packages/SaldoUI/Sources/SaldoUI/Sliders/SwellSlider.swift) | A thin bar that grows under the pointer, with its value above while it is held. |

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
| [`CountPanel`](../Packages/SaldoUI/Sources/SaldoUI/Fields/CountPanel.swift) | Counts of a few kinds in one button, like two adults and one child. |
| [`FloatingField`](../Packages/SaldoUI/Sources/SaldoUI/Fields/FloatingField.swift) | A text field whose label moves up out of the way once it is used. Problems only show after leaving the field, so nobody is corrected mid-word. |
| [`InlineAddRow`](../Packages/SaldoUI/Sources/SaldoUI/Fields/InlineAddRow.swift) | The last row of a list, which becomes a field when clicked. Return adds and keeps going; Return on nothing, or Escape, puts it away. |
| [`MentionField`](../Packages/SaldoUI/Sources/SaldoUI/Fields/MentionField.swift) | A message field that offers people after an @. |
| [`PasswordField`](../Packages/SaldoUI/Sources/SaldoUI/Fields/PasswordField.swift) | A password with a button to show it, and its rules ticking off as they are met. |
| [`QuickCapture`](../Packages/SaldoUI/Sources/SaldoUI/Fields/QuickCapture.swift) | A pill that grows into a small form for capturing one thing, with optional chips. |
| [`RevealingSearch`](../Packages/SaldoUI/Sources/SaldoUI/Fields/RevealingSearch.swift) | Search that stays out of the way until it is asked for. |
| [`SearchField`](../Packages/SaldoUI/Sources/SaldoUI/Fields/SearchField.swift) | Search field with a magnifying glass, a clear button and an ink focus ring. |
| [`SignatureField`](../Packages/SaldoUI/Sources/SaldoUI/Fields/SignatureField.swift) | A sheet of paper to sign with the pointer. Slow strokes are thicker, like a pen. |
| [`SuggestField`](../Packages/SaldoUI/Sources/SaldoUI/Fields/SuggestField.swift) | A field that suggests as you type. Arrow keys move, Return picks. |
| [`TagField`](../Packages/SaldoUI/Sources/SaldoUI/Fields/TagField.swift) | Words that become chips on Return or a comma. Backspace in the empty field takes the last. |

## Dates

Days, weeks and moments.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Dates-dark.png">
  <img src="images/components/Dates-light.png" alt="The dates components">
</picture>

| Component | What it is |
|---|---|
| [`AgoText`](../Packages/SaldoUI/Sources/SaldoUI/Dates/AgoText.swift) | How long ago something happened, kept current. Click for the exact time. |
| [`DayPicker`](../Packages/SaldoUI/Sources/SaldoUI/Dates/DayPicker.swift) | A date in a button that opens a month. |
| [`DayRangePicker`](../Packages/SaldoUI/Sources/SaldoUI/Dates/DayRangePicker.swift) | Two clicks on a month: the first day, then the last. A third starts again. |
| [`DaySchedule`](../Packages/SaldoUI/Sources/SaldoUI/Dates/DaySchedule.swift) | A day with events that move by dragging, in quarter hours. |
| [`dayTitle`](../Packages/SaldoUI/Sources/SaldoUI/Dates/DayTitle.swift) | "Today", "Yesterday", then the weekday and date. The year only shows when it is not this one. |
| [`MonthGrid`](../Packages/SaldoUI/Sources/SaldoUI/Dates/MonthGrid.swift) | The days of one month in weeks, following the Mac's calendar. The date pickers below share it. |
| [`WeekStrip`](../Packages/SaldoUI/Sources/SaldoUI/Dates/WeekStrip.swift) | One week in a row, with arrows to the weeks around it. |
| [`WhenPicker`](../Packages/SaldoUI/Sources/SaldoUI/Dates/WhenPicker.swift) | When to be reminded: the moments people pick, without a calendar. |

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
| [`ConvertedValue`](../Packages/SaldoUI/Sources/SaldoUI/Figures/ConvertedValue.swift) | An amount shown in one currency or unit, with a switch to the other. |
| [`DayHeatmap`](../Packages/SaldoUI/Sources/SaldoUI/Figures/DayHeatmap.swift) | A day per cell and a week per column, stronger where more happened. It shows as many weeks as fit, ending today. |
| [`FigureText`](../Packages/SaldoUI/Sources/SaldoUI/Figures/FigureText.swift) | A key figure. The decimals step back so the whole amount reads first, and the digits roll when the amount changes. |
| [`HistoryChart`](../Packages/SaldoUI/Sources/SaldoUI/Figures/HistoryChart.swift) | Amounts over time as step lines. Pointing anywhere reads that day. The pointer's state lives here, so moving it never rebuilds the data. |
| [`KeyFigure`](../Packages/SaldoUI/Sources/SaldoUI/Figures/KeyFigure.swift) | A figure with its name above and what it means below. Put several in a row or a column of one surface, with a `Divider` between them. |
| [`MoneyText`](../Packages/SaldoUI/Sources/SaldoUI/Figures/MoneyText.swift) | An amount in tabular figures. Money coming in is green with a plus sign. |
| [`ProgressBar`](../Packages/SaldoUI/Sources/SaldoUI/Figures/ProgressBar.swift) | Thin progress track. Unlike the system's bar it draws nothing at zero. |
| [`Sparkline`](../Packages/SaldoUI/Sources/SaldoUI/Figures/Sparkline.swift) | A tiny balance line with no axis, for the shape of a change beside its figure. |
| [`StatTile`](../Packages/SaldoUI/Sources/SaldoUI/Figures/StatTile.swift) | A key figure with its change and a small line. Point at the line to read an earlier value. |
| [`WindowedBars`](../Packages/SaldoUI/Sources/SaldoUI/Figures/WindowedBars.swift) | A long series with a window on it: bars for the window, and the whole series underneath to drag the window along. |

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
| [`OutcomeView`](../Packages/SaldoUI/Sources/SaldoUI/Status/OutcomeView.swift) | How something ended, filling the space it had: the ring, what happened and the next step. |
| [`ProgressTimeline`](../Packages/SaldoUI/Sources/SaldoUI/Status/ProgressTimeline.swift) | Stages in order, with what is happening now. Earlier ones are ticked. |
| [`.skeleton()`](../Packages/SaldoUI/Sources/SaldoUI/Status/Skeleton.swift) | Shows this view's shape as grey blocks with a sweep of light until its content is ready. |
| [`StatusBadge`](../Packages/SaldoUI/Sources/SaldoUI/Status/StatusBadge.swift) | Compact chip for statuses like "Scheduled" or a change in value. The text carries the tone; the chip itself stays neutral. |
| [`StatusRing`](../Packages/SaldoUI/Sources/SaldoUI/Status/StatusRing.swift) | One stroke for the whole story: it turns while something works, closes into a ring, and fills with a tick or a cross. |
| [`UndoToast`](../Packages/SaldoUI/Sources/SaldoUI/Status/UndoToast.swift) | Offers to bring back what was just deleted. A ring shows the time left, and it waits while the pointer is on it. |
| [`WorkingIndicator`](../Packages/SaldoUI/Sources/SaldoUI/Status/WorkingIndicator.swift) | Something is being worked out: dots while it starts, bars where text will land, or a label. |

## Lists

Rows, and lists that change.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Lists-dark.png">
  <img src="images/components/Lists-light.png" alt="The lists components">
</picture>

| Component | What it is |
|---|---|
| [`CheckRow`](../Packages/SaldoUI/Sources/SaldoUI/Lists/CheckRow.swift) | Something to do: a check, a title that strikes through, and an optional label. |
| [`DetailLine`](../Packages/SaldoUI/Sources/SaldoUI/Lists/DetailLine.swift) | Secondary facts side by side, told apart by space and tone. Saldo never joins text with separator glyphs (dots, bars, dashes). |
| [`FlowingList`](../Packages/SaldoUI/Sources/SaldoUI/Lists/FlowingList.swift) | Rows in titled groups that travel to their new place when the groups change. Filter, sort, regroup, pin or finish items by passing new groups; the rows do not reload. |
| [`FoldHeader`](../Packages/SaldoUI/Sources/SaldoUI/Lists/FoldHeader.swift) | A section title that folds its rows away. The chevron points at the rows when they show. |
| [`FoldStack`](../Packages/SaldoUI/Sources/SaldoUI/Lists/FoldStack.swift) | A section that folds into a small pile of cards showing how many it holds. |
| [`IconTile`](../Packages/SaldoUI/Sources/SaldoUI/Lists/IconTile.swift) | Neutral tile with an outline symbol, used for accounts, categories and transfers. The symbol carries the colour the person chose. |
| [`LiveFeed`](../Packages/SaldoUI/Sources/SaldoUI/Lists/LiveFeed.swift) | Newest at the bottom. It stays there while the reader is, and otherwise counts what arrived. |
| [`LoadMoreList`](../Packages/SaldoUI/Sources/SaldoUI/Lists/LoadMoreList.swift) | Loads the next page as the end comes near. One load at a time, with a way to retry. |
| [`PaintSelectGrid`](../Packages/SaldoUI/Sources/SaldoUI/Lists/PaintSelectGrid.swift) | Tiles selected by dragging across them. Starting on a selected tile removes instead. |
| [`ReorderStack`](../Packages/SaldoUI/Sources/SaldoUI/Lists/ReorderStack.swift) | Rows that are put in order by dragging their grip. |
| [`SectionLabel`](../Packages/SaldoUI/Sources/SaldoUI/Lists/SectionLabel.swift) | Small grey heading above a group of rows. |
| [`SwipeRow`](../Packages/SaldoUI/Sources/SaldoUI/Lists/SwipeRow.swift) | A row that slides aside to show its actions. They are in the context menu too. |
| [`TransactionRow`](../Packages/SaldoUI/Sources/SaldoUI/Lists/TransactionRow.swift) | One ledger line: icon tile, title over detail, signed amount on the right. |

## Cards

Content that stands on its own.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Cards-dark.png">
  <img src="images/components/Cards-light.png" alt="The cards components">
</picture>

| Component | What it is |
|---|---|
| [`DepthPager`](../Packages/SaldoUI/Sources/SaldoUI/Cards/DepthPager.swift) | Cards side by side that fall back as they leave the centre. |
| [`DriftCard`](../Packages/SaldoUI/Sources/SaldoUI/Cards/DriftCard.swift) | A picture that drifts slower than the page, under a caption. Use it inside a scroll view. |
| [`ExpandingCard`](../Packages/SaldoUI/Sources/SaldoUI/Cards/ExpandingCard.swift) | A small picture beside its text that opens into a large one, with actions. |
| [`PassStack`](../Packages/SaldoUI/Sources/SaldoUI/Cards/PassStack.swift) | Passes stacked so each header shows. Clicking one brings it out whole. |
| [`SortDeck`](../Packages/SaldoUI/Sources/SaldoUI/Cards/SortDeck.swift) | One card at a time, sent left or right. The arrow keys work too. |
| [`TiltCard`](../Packages/SaldoUI/Sources/SaldoUI/Cards/TiltCard.swift) | A card that leans towards the pointer, with light that moves across it. |
| [`TwoSidedCard`](../Packages/SaldoUI/Sources/SaldoUI/Cards/TwoSidedCard.swift) | Two faces of one card. Click it, or turn it by dragging sideways. |

## Navigation

Where you are and where you can go.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Navigation-dark.png">
  <img src="images/components/Navigation-light.png" alt="The navigation components">
</picture>

| Component | What it is |
|---|---|
| [`CollapsingHeader`](../Packages/SaldoUI/Sources/SaldoUI/Navigation/CollapsingHeader.swift) | A large title that shrinks into a bar as the page scrolls under it. |
| [`Dock`](../Packages/SaldoUI/Sources/SaldoUI/Navigation/Dock.swift) | Round buttons side by side, with the name of the one under the pointer above it. |
| [`LetterRail`](../Packages/SaldoUI/Sources/SaldoUI/Navigation/LetterRail.swift) | Letters down the side of a long list. Click or drag to jump. |
| [`PageHeader`](../Packages/SaldoUI/Sources/SaldoUI/Navigation/PageHeader.swift) | Title row at the top of every section, with that section's actions as pills. |
| [`PageMarks`](../Packages/SaldoUI/Sources/SaldoUI/Navigation/PageMarks.swift) | Where you are in a few pages. Click or drag along it. |
| [`PagedTabs`](../Packages/SaldoUI/Sources/SaldoUI/Navigation/PagedTabs.swift) | Tabs whose underline travels, over pages that slide the same way. |
| [`ReadingIsland`](../Packages/SaldoUI/Sources/SaldoUI/Navigation/ReadingIsland.swift) | Names the part of a long page being read and how far along it is, with a way back up. |
| [`StepBar`](../Packages/SaldoUI/Sources/SaldoUI/Navigation/StepBar.swift) | The steps of a task across the top, with the current one named. |

## Panels

Small surfaces that ask, tell or guide.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Panels-dark.png">
  <img src="images/components/Panels-light.png" alt="The panels components">
</picture>

| Component | What it is |
|---|---|
| [`ConfirmCard`](../Packages/SaldoUI/Sources/SaldoUI/Panels/ConfirmCard.swift) | A question that has to be answered, as a card in the page. |
| [`.tourStop()`](../Packages/SaldoUI/Sources/SaldoUI/Panels/GuidedTour.swift) | Marks this view as a stop of the `guidedTour` around it. |
| [`.guidedTour()`](../Packages/SaldoUI/Sources/SaldoUI/Panels/GuidedTour.swift) | Walks through the marked views, dimming the rest. `current` is nil when it is over. |
| [`NoticePile`](../Packages/SaldoUI/Sources/SaldoUI/Panels/NoticePile.swift) | Several notices as one pile. Click it to read them all. |
| [`PermissionCard`](../Packages/SaldoUI/Sources/SaldoUI/Panels/PermissionCard.swift) | Explains a permission with examples of what it brings, before macOS asks for it. |
| [`StepPanel`](../Packages/SaldoUI/Sources/SaldoUI/Panels/StepPanel.swift) | A short flow in one panel that resizes between steps. The button keeps its place. |
| [`.tossToClose()`](../Packages/SaldoUI/Sources/SaldoUI/Panels/TossToClose.swift) | Lets this view be dragged away to close it. It shrinks with the distance. |

## Text

Text that does more than sit there.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Text-dark.png">
  <img src="images/components/Text-light.png" alt="The text components">
</picture>

| Component | What it is |
|---|---|
| [`ClampedText`](../Packages/SaldoUI/Sources/SaldoUI/Text/ClampedText.swift) | A paragraph cut to a few lines, with a button only when there is more to read. |
| [`CollageHeadline`](../Packages/SaldoUI/Sources/SaldoUI/Text/CollageHeadline.swift) | A headline with small tilted pictures between its words. |
| [`DetectedText`](../Packages/SaldoUI/Sources/SaldoUI/Text/DetectedText.swift) | Plain text whose links, dates, phone numbers and addresses can be clicked. |
| [`DiffText`](../Packages/SaldoUI/Sources/SaldoUI/Text/DiffText.swift) | What changed between two texts, word by word. |
| [`FlipClock`](../Packages/SaldoUI/Sources/SaldoUI/Text/FlipClock.swift) | Time left until a date, on cards that flip. |
| [`FollowText`](../Packages/SaldoUI/Sources/SaldoUI/Text/FollowText.swift) | Text that follows a recording. The word being said sits on ink. |
| [`FrostedText`](../Packages/SaldoUI/Sources/SaldoUI/Text/FrostedText.swift) | Large words cut out of frosted glass, for a title over a picture. |
| [`HighlightedText`](../Packages/SaldoUI/Sources/SaldoUI/Text/HighlightedText.swift) | Text that marks where it matches the current search, so a result shows why it is there. |
| [`RisingText`](../Packages/SaldoUI/Sources/SaldoUI/Text/RisingText.swift) | A headline that rises into place word by word, with ink behind the phrase that matters. |
| [`SwapText`](../Packages/SaldoUI/Sources/SaldoUI/Text/SwapText.swift) | Text with another version, like a translation, that the words blur into. |

## Assistant

Talking to something that thinks.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Assistant-dark.png">
  <img src="images/components/Assistant-light.png" alt="The assistant components">
</picture>

| Component | What it is |
|---|---|
| [`ChatBubble`](../Packages/SaldoUI/Sources/SaldoUI/Assistant/ChatBubble.swift) | One side of a conversation: ink for the person, plain for the answer. |
| [`OrbStatus`](../Packages/SaldoUI/Sources/SaldoUI/Assistant/OrbStatus.swift) | The orb at text size beside what is going on. |
| [`PulseOrb`](../Packages/SaldoUI/Sources/SaldoUI/Assistant/PulseOrb.swift) | A dark glass ball with a wave inside, for something that is listening or thinking. |
| [`ReferenceStack`](../Packages/SaldoUI/Sources/SaldoUI/Assistant/ReferenceStack.swift) | Where an answer came from: one button that opens into numbered sources. |
| [`SuggestionChips`](../Packages/SaldoUI/Sources/SaldoUI/Assistant/SuggestionChips.swift) | Things to ask, arriving one after another. Picking one clears the rest. |
| [`TypedText`](../Packages/SaldoUI/Sources/SaldoUI/Assistant/TypedText.swift) | Text arriving as it is written, with each new word fading in and a caret at the end. |

## Media

Pictures, sound, files and people.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Media-dark.png">
  <img src="images/components/Media-light.png" alt="The media components">
</picture>

| Component | What it is |
|---|---|
| [`Avatar`](../Packages/SaldoUI/Sources/SaldoUI/Media/Avatar.swift) | A person: their picture, or their initials. Ink is for the owner, grey for everyone else. |
| [`AvatarFan`](../Packages/SaldoUI/Sources/SaldoUI/Media/AvatarFan.swift) | Overlapping avatars that spread apart under the pointer, with how many more there are. |
| [`FileTray`](../Packages/SaldoUI/Sources/SaldoUI/Media/FileTray.swift) | Files added to something, as tiles. Drop them in, or click the plus. |
| [`ImageCropper`](../Packages/SaldoUI/Sources/SaldoUI/Media/ImageCropper.swift) | Fits a picture into a frame by dragging and zooming. It always covers the frame. |
| [`ImageViewer`](../Packages/SaldoUI/Sources/SaldoUI/Media/ImageViewer.swift) | Looks closely at a picture: pinch or double-click to zoom, drag to move around. |
| [`LinkCard`](../Packages/SaldoUI/Sources/SaldoUI/Media/LinkCard.swift) | A link with its title and picture. The app supplies both; this never loads anything. |
| [`PinPlacer`](../Packages/SaldoUI/Sources/SaldoUI/Media/PinPlacer.swift) | Marks a spot on a picture, like a plan or a map the app already has: the picture moves under a pin that stays still. |
| [`PlayerBar`](../Packages/SaldoUI/Sources/SaldoUI/Media/PlayerBar.swift) | What is playing, in one bar that opens into the full controls. |
| [`QRCode`](../Packages/SaldoUI/Sources/SaldoUI/Media/QRCode.swift) | A QR code drawn as round dots, with room for a symbol in the middle. |
| [`StoryBars`](../Packages/SaldoUI/Sources/SaldoUI/Media/StoryBars.swift) | Parts of a story that move on by themselves. Hold to pause, click a side to go back or on. |
| [`WaveformScrubber`](../Packages/SaldoUI/Sources/SaldoUI/Media/WaveformScrubber.swift) | A recording as bars. Click or drag anywhere on it to move. |

## Backgrounds

Behind a title. Use sparingly: at most one on a screen.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/components/Backgrounds-dark.png">
  <img src="images/components/Backgrounds-light.png" alt="The backgrounds components">
</picture>

| Component | What it is |
|---|---|
| [`DotField`](../Packages/SaldoUI/Sources/SaldoUI/Backgrounds/DotField.swift) | A field of dots that swell and warm around the pointer. |
| [`WaveBackdrop`](../Packages/SaldoUI/Sources/SaldoUI/Backgrounds/WaveBackdrop.swift) | Slow folds of colour, for behind a title. It holds still when motion is reduced. |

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
| [`LevelBars`](../Packages/SaldoUI/Sources/SaldoUI/Support/LevelBars.swift) | Centred bars for sound levels from 0 to 1, resampled to the width they get. |
| [`quietYAxis`](../Packages/SaldoUI/Sources/SaldoUI/Support/QuietAxis.swift) | Y axis with faint dashed gridlines and muted labels. |
| [`Shake`](../Packages/SaldoUI/Sources/SaldoUI/Support/Shake.swift) | A short sideways shake for "no". Add one to `animatableData` to play it. |
| [`Symbol`](../Packages/SaldoUI/Sources/SaldoUI/Support/Symbol.swift) | Saldo stores some SF Symbols in their filled form; the UI draws the outline family. |
| [`Tone`](../Packages/SaldoUI/Sources/SaldoUI/Support/Tone.swift) | What a badge or notice means, and the colour that says so. |
| [`ValueFlag`](../Packages/SaldoUI/Sources/SaldoUI/Support/ValueFlag.swift) | The small solid label that rides a slider or a chart. |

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
