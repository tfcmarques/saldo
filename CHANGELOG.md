# Changelog

What changed in each version of Saldo. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow
[Semantic Versioning](https://semver.org/): a new feature bumps the middle number, a fix
bumps the last one.

## [Unreleased]

### Added

- Settings, Accent: choose the accent colour from the same presets as accounts and
  categories, or keep Saldo's red.
- Point anywhere on Balance history to read that day's balance.
- Point at a slice or a row in Spending by category to see its share.
- Deleting an entry shows Undo for a few seconds. ⌘Z still works.
- Ledger search marks where each result matched.
- Spending by day on the Dashboard, with the daily average and the biggest day. Point at a day
  to read it.
- Net worth counts up when you unlock Saldo.
- Claude can move entries to another existing category, while Saldo is closed.
- Click a category, a day, a month in Cash flow or an account to open the entries behind it.
- The Ledger shows money in and money out, and Clear removes every filter. Its spending by
  category is a ring, and clicking a category lists only its entries.
- Accounts shows the total, how it moved in the last 30 days, the largest account and the
  split by type, and each account's and debt's progress.
- Bills: type "Internet 35" in the last row to add a bill. Ticks no longer clear on the 1st:
  they stay until you press Start a new month. Ticks from this month carry over.
- New entry: your four usual categories are one click away, and a split can be shared between
  any number of people.
- Connect Claude to Saldo with an MCP server (`Saldo --mcp`). It asks for Touch ID
  or your Mac password before sharing anything. See the README to set it up.
- Split a bill: say how much of an expense others will pay back. Only your share counts as
  spending, spare change still follows the full amount paid, and the rest waits in the Ledger
  until you mark it as received. Money paid back never counts as income.
- The CSV export has a Share column: your part of each amount, and 0 for money paid back.

### Changed

- A new look across the app: ink, glass and one red, with large light figures. Controls and
  the sidebar are Liquid Glass on macOS 26 and flat on earlier versions.
- New segments for the time range, entry type, debt direction, theme and text size, and new
  switches and checks.
- New entry, transfers, debt payments, bills and Update value show the amount as one large
  figure, with its currency and a faint 0 until you type.
- The sidebar is a narrow rail: each page is an icon with its name under it.
- The Ledger's filters are all menus of one size: range, type, account and category.
- On a wide window the Dashboard puts spending by day beside net worth, and cash flow,
  spending by category and recent activity in one row.
- The Dashboard always opens on net worth, drawn in the accent colour, with the time range
  in a menu beside it. Its lines
  have a soft fill under them, and the legend shows each account's amount.
- Spending by day, cash flow expenses, the Dashboard's spending ring, bill ticks and the bars
  under Left this month and on Bills use the accent colour.
- Chart tooltips have a solid background, so they read over anything.
- The Dashboard starts with net worth and its history in one card. Account types moved to
  Accounts.
- The Ledger's Income and Expense filters leave out value updates and transfers between your
  accounts, like the Dashboard does. The waiting and scheduled card hides while you filter.
- Expenses in Cash flow are black or white instead of red.
- An active Ledger filter is filled in, so you can see what is narrowing the list.
- Animations follow the Reduce Motion setting.
- Dates in sheets open a month to click, and read "Today" or "Yesterday".
- Delete all data: hold the button to go straight to Touch ID, or click it to be asked first.
- The interface components are a separate package, `Packages/SaldoUI`, with its own gallery.
- Saldo now builds against the macOS 27.2 SDK with Xcode 27.
- Hints, empty states and other one-sentence captions no longer end with a period.
- Settings starts on the page title's edge instead of sitting centred in the window.

### Removed

- The Ambient and Glass themes. A ledger that used Glass opens in Dark, and one that used
  Ambient follows the system.

### Fixed

- Touch ID was not asked for on its own when Saldo locked while it was in front, or when you
  came back to your Mac. Now it is, and the button is only needed to try again.
- The Year and All time charts drew a flat line back to before your first entry.
- The net worth chart left out debts and money owed back, so it ended on a different number
  than the net worth figure.
- The change under net worth could say it fell while the chart rose: it started from the opening
  balances, before debts and money moved on the first day. It now starts where the line does.
- Pointing at a bar in Cash flow could name the wrong bar.
- `scripts/build-app.sh` failed when Command Line Tools were installed next to Xcode.
- Entries dated the 1st were also counted in the previous month's cash flow on the Dashboard.
- Sheets were short and scrolled when Saldo was built with Command Line Tools 27.2.
- The Accounts header line no longer runs past the list on both sides.
- Add bill sits at the same height as other pages' header buttons.
- Paybacks recorded as income before splits existed made both income and spending look
  larger. Income in the Reimbursement category now lowers spending instead.

## [1.1.0] - 2026-11-16

### Added

- Ambient and Glass themes (Settings, Theme). Glass needs macOS 26.
- Spare change settings: a default savings account to round up into and a multiplier.
- New entry: Add another (⌘Return), and a New category item in the category picker.
- Clicking a row in the Ledger or Recent activity opens it. Clicking an account card on the
  Dashboard opens the Ledger filtered to that account.
- The app version shows in Settings, About.

### Changed

- Touch ID is asked for inside the lock and welcome screens instead of a system popup,
  with a Use Password button.
- Transfers show as one row ("Everyday to Rainy day") when every account is in view, and
  spare change shows on its expense.
- New categories get an icon guessed from their name and a colour of their own. New
  accounts start with their type's icon.
- New transfers start from the accounts of the last one, and the pickers show balances.
- Cancel asks before discarding an amount or description you typed.
- The Dashboard puts key figures beside net worth when there is room, and its chart range
  fits your history until you pick one.

## [1.0.0] - 2026-11-08

First release: accounts, ledger, scheduled payments, spare change, debts, monthly bills,
dashboard, encrypted database with Touch ID unlock, backups and CSV export.

[Unreleased]: https://github.com/tfcmarques/saldo/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/tfcmarques/saldo/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/tfcmarques/saldo/releases/tag/v1.0.0
