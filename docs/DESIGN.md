# Saldo design system

Saldo should feel like a precise instrument: calm, quick and trustworthy. Complex money
information should be effortless to read and act on.

**Ink, glass and one red.** The interface is black, white and grey. Controls are glass.
One red marks what is live. Any other colour means something: green is money in, and
account and category colours are the ones the person chose.

The components live in their own package, [`Packages/SaldoUI`](../Packages/SaldoUI), one file
each. It knows nothing about ledgers or accounts. **[COMPONENTS.md](COMPONENTS.md) lists and
shows all of them**; this document is about how to use them. Views use `DS.*` and the
components, and never hard-code colours, sizes or radii.

| Where | Holds |
|---|---|
| [`Tokens/DS.swift`](../Packages/SaldoUI/Sources/SaldoUI/Tokens/DS.swift) | Colour, type, spacing, radius and motion |
| `Materials/` | Page, surface and glass |
| The other folders | Components by purpose: `Buttons`, `Choices`, `Fields`, `Lists`, ... |
| `Sources/Saldo` | Screens, and what ties a component to the ledger |

## Contents

- [Principles](#principles)
- [Colour](#colour-dspalette)
- [Materials](#materials)
- [Typography](#typography-dstypeface)
- [Spacing and radius](#spacing-dsspace)
- [Motion](#motion-dsmotion)
- [Components](#components)
- [Layout](#layout)
- [Sheets](#sheets), [Tooltips](#tooltips), [Menus](#menus), [System surfaces](#system-surfaces)
- [Charts](#charts)
- [Accessibility](#accessibility)
- [Adding UI](#adding-ui) and [checking it](#checking-a-change)

## Principles

- **Figures lead.** Balances and totals are the largest thing on a screen. Size carries
  them, not weight, and their decimals step back.
- **Solid ink means chosen.** The selected segment, an active filter, a ticked bill, a
  switch that is on and the main action are all filled with ink.
- **Red means live.** The page you are on, the point you are reading, the caret, the icon
  of the main action. It is a small mark, never a fill or a paragraph.
- **Group, don't box.** Put related content on one surface instead of a card per item.
- **One way to do each thing.** The same action looks the same on every screen.
- **Light and dark are both first-class.** Dark mode is designed, not inverted.

Avoid gradients, decorative illustration, coloured glows, extra accent colours, uppercase
labels and bold figures.

**No separator glyphs.** Never join text with a middle dot (·), a vertical bar (|), or an
en or em dash (– —). Put related facts side by side with `DetailLine`, which separates
them with space and tone. Use words ("Net across 24 entries", "Since 3 May"), parentheses
("−€421,49 (0,8%)"), or "n/a" for a missing value.

## Colour (`DS.Palette`)

| Token | Light | Dark | Use |
|---|---|---|---|
| `background` | `#FFFFFF` | `#111111` | Pages and sheets |
| `surface` | `#F5F5F5` | `#1C1C1C` | Cards and grouped areas |
| `surfaceSubtle` | `#F7F7F7` | `#191919` | Sidebar panel, where there is no Liquid Glass |
| `surfaceRaised` | `#FFFFFF` | `#333335` | Chart tooltips, where there is no Liquid Glass |
| `border` | `#E4E4E4` | `#2E2E2E` | Dividers, chart gridlines |
| `textPrimary` | `#141414` | `#FAFAFA` | Ink: main content, figures, native control tint |
| `textSecondary` | `#5A5A5A` | `#A8A8A8` | Labels, supporting text |
| `textMuted` | `#6E6E6E` | `#8A8A8A` | Metadata, axis labels |
| `accent` | `#DB2E1C` | `#FF4B36` | The live mark |
| `success` | `#1B7F46` | `#5FD07A` | Money in, growth |
| `warning` | `#A85B00` | `#FFA63D` | Scheduled items, missing data |
| `danger` | `#B9151B` | `#FF7A6E` | Negative balances, errors, deletion |
| `inverse` / `onInverse` | `#141414` / white | `#FAFAFA` / `#141414` | Solid ink fills and what sits on them |

Rules:
- Incoming money is `success` with a `+` sign. Outgoing money stays `textPrimary` with a `−`.
- `accent` and `danger` are both red, so context keeps them apart. `accent` is only a mark:
  an icon, a dot, a caret, the bar under Left this month, the squares of spending by day.
  `danger` is only words and figures, and always comes with a minus
  sign, a message or a "Delete" label. Never use `accent` for a figure or a message.
- Never put `accent` on 12 pt text over glass; it does not have the contrast. Use solid ink.
- Settings, Accent replaces Saldo's red with one of the `PaletteColor` presets
  (`DS.customAccent`). `accent` is a single dynamic colour that reads it at draw time.
  Never turn it into a computed property.
- Native controls are tinted with ink (`.tint` in `AppRootView`), so a form is not a column
  of red. Give a field the accent caret by hand when it is the point of the screen.
- Account and category colours come from the user's choice (`PaletteColor`). Show them only
  on the glyph of an `IconTile`, in a progress bar or as a chart series.
- New accounts and categories never start identical: an account takes its type's icon
  (`AccountType.defaultIcon`), a category takes an icon guessed from its name
  (`CategoryIcon.suggested(for:)`) and the next unused colour. The user can change both.

## Materials

Three levels. Do not stack glass on glass.

| Level | How | Use |
|---|---|---|
| Page | `.pageBackground()`, `.pageList()` | Section roots, pinned headers, sheets |
| Surface | `.surface()` (`CardBackground`) | Cards. Flat `surface` with a hairline that is brightest along the top. No shadow |
| Glass | `.glassFill(_:radius:interactive:)` | Controls and floating panels: secondary buttons, segments, search, the sidebar |

`glassFill` is Liquid Glass on macOS 26 and a flat fill with a hairline on macOS 14 and 15
(`DS.usesLiquidGlass`). Both have to look right. The system handles Reduce Transparency.

- The colour you pass is the flat fill. On glass it only tints `interactive` controls, which
  is how hover shows, so keep it translucent there. An opaque tint turns glass into a slab.
- Panels (`interactive: false`) are untinted glass.

## Typography (`DS.Typeface`)

San Francisco, the system font. All money uses tabular figures; `FigureText` and `MoneyText`
do this for you.

| Token | Size / weight | Use |
|---|---|---|
| `display` | 48 regular | The one hero figure per screen or sheet |
| `pageTitle` | 28 regular, tracking −0.5 | `PageHeader` title |
| `figure` | 28 regular, tracking −0.5 | Key figures in a stats strip, ledger net |
| `title1` | 22 regular | Detail headings (a debt's name) |
| `title2` | 17 medium | Rarely; prefer `title3` |
| `title3` | 15 medium | Card titles, account balances |
| `body` / `bodyStrong` | 13 regular / medium | Rows, buttons |
| `small` | 12 regular | Secondary lines, search, segments |
| `caption` / `micro` | 10 regular | Metadata, captions, badges, axis details |

Sizes are macOS points at the Standard text size. Settings, Text size multiplies all of
them (`Typeface.scale`), so size anything that must fit text with `Typeface.size(_:)`.

## Spacing (`DS.Space`)

4-point scale: `xxs` 4, `xs` 8, `s` 12, `m` 16, `l` 24, `xl` 32, `xxl` 48.
Page content uses `xl` side margins. Sections are `l` to `xl` apart.

## Radius (`DS.Radius`)

| Token | Size | Use |
|---|---|---|
| `small` | 10 | Compact buttons, segments, icon buttons, tooltips, row hover |
| `control` | 13 | Buttons, search, sidebar rows |
| `card` | 24 | Surfaces, account cards, the sidebar panel |

Corners are always `.continuous`. Controls are rounded rectangles, not capsules; only
switches, checks, progress bars and avatars are fully round.

## Motion (`DS.Motion`)

| Token | Curve | Use |
|---|---|---|
| `quick` | 180 ms ease-out | Hover and focus |
| `flow` | Spring, 0.38 s, damping 0.82 | Things that travel: rolling figures, checks, the sidebar highlight, a bill changing group |
| `leadingEdge` | Spring, 0.26 s, damping 0.86 | The front edge of a thumb, button press |
| `trailingEdge` | Spring, 0.46 s, damping 0.8 | The back edge of a thumb |

A thumb (segments, the switch) moves its two edges separately, so it stretches towards the
new choice and gathers in. Motion explains a change; nothing loops or plays on its own.

Take every animation from `DS.Motion`. It turns the springs into `quick` when Reduce Motion
is on, so views never have to check.

## Components

All of them are in [COMPONENTS.md](COMPONENTS.md). These are the rules for choosing one.

| For | Use | Not |
|---|---|---|
| The main action | One `.pill(.primary)` per screen or sheet, with an icon | Two primaries side by side |
| Other actions | `.pill(.secondary)`; `.pill(.tertiary)` when it is optional | A link |
| Row actions | `.icon` buttons, 28 pt, with a `.help` tooltip | Text buttons in rows |
| Two to five short options | `SegmentedPicker` | A menu |
| Filters, long or many options | `PillPicker`. It turns solid ink while it filters | The system pop-up button outside a form |
| On and off | `.toggleStyle(.ink)`; `.toggleStyle(.check)` inside a row. A `Form` resets the style, so set it on each `Toggle` | The system switch |
| A control in a form | `FormRow`, when the control is taller than its label | `LabeledContent` |
| A date | `DayPicker` | The system date field |
| A colour | `ColorSwatches` | The system colour panel |
| An amount in `display` or `figure` | `FigureText` | `Text` with a currency format |
| A figure with its name and meaning | `KeyFigure`, several to a surface | A card per figure |
| An amount in a row | `MoneyText` | |
| Amounts over time | `HistoryChart`; `Sparkline` beside a figure | A chart built in the view |
| Parts of a whole | `BreakdownRing` | Bars of unequal things |
| Several facts in one line | `DetailLine` | Separator glyphs |
| A folding section | `FoldHeader` | A chevron of your own |
| Nothing to show | `EmptyState`, with the action that fixes it | `ContentUnavailableView` |
| Something that needs attention | `Notice`, which opens where it is fixed | Coloured text |
| Something just deleted | `UndoToast` | A confirmation, when undo is possible |
| Something that cannot be undone | A confirmation dialog; `HoldButton` when it destroys everything | A plain click |
| What a search matched | Set `.environment(\.searchTerm, ...)` around the list; rows mark it themselves | |

Icons are SF Symbols in their outline form. `IconTile` drops a stored `.fill` suffix
when an outline version exists (`Symbol.outline`).

Most components are not in Saldo yet. Having one is not a reason to use it: add it to a screen
when it makes something easier to understand or quicker to do.

## Layout

- **Window.** Opens filling the screen as a normal window (not a full-screen Space), so
  the close, minimise and zoom buttons stay visible top left. Hidden title bar, the
  sidebar panel on the left, content on `background`. There is no window toolbar. Actions
  live in each page's `PageHeader`.
- **Top inset.** Every page title starts `DS.Layout.chromeTop` (44 pt) from the top, in a
  window and in full screen alike. The sidebar panel starts 12 pt above that, under the
  window buttons, which puts its brand on the title's line.
- **Controls sit next to what they change.** A filter or time range goes beside the chart
  or list it affects, not in the page header. The net worth card's time range and what it
  shows are two menus in its top corner.
- **Charts start where the history does.** A range longer than the history shows only the
  days there is something for, never the opening balance repeated back.
- **Sidebar.** A narrow floating glass rail, 76 pt wide and 8 pt from the window's edges. The
  Saldo mark on top, then each page as an icon with its name under it, a short rule and
  Settings. Lock is a round button at the bottom, above the owner's picture. The selected
  page's icon sits on a 10 % ink tile that slides between pages, in `accent` with its name in
  `textPrimary`; others are `textSecondary`.
- **What you see leads to its entries.** Clicking a category, a day, a month's bar or an
  account opens the Ledger on exactly the entries behind it (`router.openLedger(_:)`), and
  they add up to the figure that was clicked.
- **Dashboard.** The greeting is the title, with the actions beside it. On a wide window the
  first row is split in quarters: net worth and its history across two, then spending by day
  and today's key figures in one each. Then the accounts, then cash flow, spending by category
  and recent activity in thirds. Narrower, net worth keeps the key figures at its side, and the
  other cards go two to a row. Cards in a row share one height and stack when it gets narrow.
- **Accounts page.** Key figures for the open accounts (the total, how it moved in 30 days,
  the largest account and its share) and a ring of account types, then open accounts, debts and closed accounts in one list. Each account shows its
  last 90 days, each debt how much is paid. Clicking an account opens its entries, clicking a
  debt opens its details in a sheet. There is no separate Debts page.
- **Categories.** Managed from the Ledger (More, then Categories), next to the entries
  that use them, in a sheet listing each category with its entry count. Not in Settings.
- **Bills page.** A monthly checklist, not ledger entries. A summary surface shows
  Available cash, Still to pay and Left this month, with a progress bar of bills handled.
  Bills are split into "Still to pay" and "Paid or skipped"; clicking a row ticks it, in
  `accent`, and it travels to the other group. Ticks stay until Start a new month unticks
  them all, never on a date. The last row adds a bill: "Internet 35" is enough.
- **Left edge.** Every page's content starts on the page title's left edge. Settings is the
  exception: its form is capped at 720 pt and centred, with its title moved over it.
- **First list header.** A `List` draws its first section header's line past the rows on
  both sides. Make that header the section's first row instead (as on the Accounts page).
- **Lists.** Rows are `TransactionRow` or close to it: amounts right-aligned, subtle
  separators. Rows start on the same left edge as the page title. The ledger groups
  entries by day (`dayTitle`: "Today", "Yesterday", "Friday, 6 November") with the day's
  net on the right when the day has more than one row.
- **Ledger page.** Top to bottom: net, money in and money out for what is listed, one row of
  filters (range, type, account, category), money waiting to come back and scheduled payments,
  spending by category as a ring with its categories in a grid, folded when the page opens (click one to
  list only it), then the days. Everything scrolls together. While a filter or a
  search is on, the waiting and scheduled card steps aside and Clear appears. The type filter
  counts income and expenses the way the charts do: no value updates, and no transfers unless
  one account is in view.
- **A split expense shows your share.** The full amount is a detail ("Paid €50,00"), and a
  `warning` badge says what is still to come back. The money received is its own row, with no
  sign or colour, because it is not income.
- **Transfers are one row** wherever every account is in view (the Ledger with no account
  or activity filter, Recent activity): "Everyday to Rainy day", amount with no sign or
  colour. Filtering to one account shows that account's side with its sign.
- **An entry reads the same everywhere.** The title comes from `store.title(for:)`
  (category, debt or transfer accounts); the description is a detail.
- **Clicking a row opens it.** Ledger rows, Recent activity rows and debts open on one
  click and show a hover fill. A Dashboard account card opens the Ledger filtered to it.
- **Lock and welcome.** One card in the middle of a `DotField`. Nowhere else has a backdrop.
- **Sheets.** See below.

## Sheets

- Native grouped `Form` on the page background (`.pageList()`, which colours the sheet's
  title and button bars too), 440 pt wide. Cancel is a secondary pill, the confirm button a primary pill.
- One sheet both adds and edits (`AccountSheet`, `DebtSheet`, `BillSheet`). The title and
  confirm button change ("New account" with Add, "Edit account" with Save).
- Field order: what it is (name, type, direction), then currency, then the amount, then
  Description, then the date. Appearance (icon, colour) and Options (toggles) go in their
  own sections below.
- The one amount a sheet is about (a new entry, a transfer, a debt payment, a bill, an
  account's current value) is a large centred figure: `AmountField(isProminent: true)`. The
  currency comes first and a faint 0 holds the place, with the caret after it, until a digit
  replaces it. One per sheet. Other amounts are rows.
- A choice of two or three short options is a `SegmentedPicker` in a `FormRow`; anything
  longer is a `Picker`. Dates are a `DayPicker` in a `FormRow`.
- Offer the likely answer in one click: the four usual categories as chips, everything left of
  a debt, a bill shared evenly between a number of people.
- The free-text field is always "Description". Amount labels always name the currency:
  "Opening balance (EUR)".
- Explain a field with `.formHint()` under it. Don't repeat the same text as a tooltip.
- Creating something a picker lacks is the last item of that picker ("New category…"),
  not a separate button. The new item is selected when its sheet closes.
- New entry has "Add another" (⌘Return): it saves and keeps the account, category and date.
- Cancel or Escape asks before discarding an amount or description that was typed.
- Pickers where the balance decides the choice show it: "Everyday (€1 200,00)". A new
  transfer starts from the accounts of the last one.
- Show the consequence before it happens: the gain or loss an update creates, what is left
  on a debt, the converted amount of a transfer.

## Tooltips

Every action outside a sheet has a `.help` tooltip: buttons, icon buttons, menus, pickers
and clickable rows. Say what happens in plain words and add the shortcut when there is
one: "Record income or an expense (⌘N)". Sheet Cancel and confirm buttons need none.

## Menus

Menus show a header (the picker's title), a checkmark on the current choice, and the item's
outline icon when it has one (accounts, categories). Pickers inside sheets show the same
icons. Put "All …" first, above a divider.

## System surfaces

Menus, alerts, confirmation dialogs and `.help` tooltips stay native, tinted with ink.
Saldo does not imitate them. Its own chart tooltips are solid `surfaceRaised` with a
hairline and a soft shadow at `Radius.small`, not glass, so they read over any chart; the
colour picker sits in a native popover.

Confirm before anything that cannot be undone (deleting an account, a debt, a bill or a
category, restoring a backup, deleting all data). Deleting entries needs no confirmation:
`UndoToast` and ⌘Z bring them back.

## Charts

- The net worth line is `accent`, 2 pt with round caps, with a dotted line where the period
  started and an `accent` dot: today, or the day under the pointer. It is the one line that
  speaks for the whole app; lines for accounts and types use their own colours.
- Balances use step lines (`.stepEnd`): money holds its value until the next entry.
- Every line has a fill below it in its own colour, fading to nothing: from 16% for a single
  line, from 10% for several, so where they overlap the lines still read. It is the one
  gradient in the app. The legend gives each line's amount today.
- Pointing anywhere over the history reads that day's balance on a rule, with a glass
  tooltip (`ChartTooltip`). With several lines it reads the nearest one.
- Keep the pointer's state inside the chart's own view, so a hover never rebuilds the data.
- Cash flow is ink for income and `accent` for expenses, the same red as spending by day.
- The Dashboard's spending ring uses shades of `accent`, strongest for the biggest category,
  with Other in `textMuted`. The Ledger's ring keeps the categories' own colours, since it
  lists every one of them. Pointing at a slice, or at its row,
  lifts that slice, dims the others and shows its amount and share in the middle.
- Spending by day is a `DayHeatmap` in the accent, read in a tooltip. Its shades are quarters of the days with spending, so one
  big day does not wash out the rest.
- A chart ends on the figure it belongs to. The net worth line counts debts and money owed
  back, like the figure above it.
- Account cards show only the icon, name and balance. The net worth chart is the one place for
  history on the Dashboard.
- Account types use `AccountType.chartColor`. Breakdowns are optional groupings.
- Dashed gridlines on the y axis only (`quietYAxis()`), muted labels, no area fills.
- Closed accounts never appear on a chart. Their balance still counts in totals.

## Accessibility

Contrast against `background` and `surface`:

| Token | Light | Dark |
|---|---|---|
| `textPrimary` | 18.4, 16.9 | 18.1, 16.3 |
| `textSecondary` | 6.9, 6.3 | 7.9, 7.2 |
| `textMuted` | 5.1, 4.7 | 5.5, 4.9 |
| `accent` (marks only) | 4.8, 4.4 | 5.7, 5.1 |
| `success` | 5.0, 4.6 | 9.7, 8.8 |
| `warning` | 5.0, 4.6 | 9.7, 8.7 |
| `danger` | 6.6, 6.0 | 7.4, 6.7 |

- Text needs 4.5, marks and large figures 3. Check a new pair before adding it.
- Icon-only buttons always have a text label (`Button("Edit", systemImage:)` with
  `.icon`) and a `.help` tooltip.
- Custom controls stand in for a native one with `.accessibilityRepresentation`, so
  VoiceOver announces a picker, a switch or a checkbox.
- Colour is never the only signal: income also gets a `+`, scheduled items get a badge, a
  chosen option gets a filled thumb.

## Adding UI

1. Reach for an existing component first.
2. If you need a new value, add a token to `DS` instead of a literal in the view.
3. If a pattern repeats on two screens, make it a component in `SaldoUI`. Keep anything about
   accounts, entries or the store in `Sources/Saldo`. See
   [Adding a component](COMPONENTS.md#adding-a-component).

## Checking a change

Take snapshots of every page and sheet, light and dark, and compare them with `main`:

```bash
SALDO_TEST_DATA_DIR=/tmp/saldo-test SALDO_SNAPSHOT_DIR=/tmp/saldo-snapshots .build/debug/Saldo
```

When a component changes, look at its page in the gallery too
(`swift run --package-path Packages/SaldoUI Gallery`).

AppKit cannot draw Liquid Glass offscreen, so snapshots show the flat material that macOS 14
and 15 use. On macOS 26, look at the glass in a real window as well:

```bash
SALDO_TEST_DATA_DIR=/tmp/saldo-test SALDO_TEST_THEME=Dark .build/debug/Saldo
```
