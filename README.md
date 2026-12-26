<div align="center">

<img src="Sources/Saldo/Resources/AppIcon.png" alt="Saldo app icon" width="120">

# Saldo

**Know where your money goes.**

A private, native macOS app for tracking accounts, spending, debts and monthly bills.

![Platform: macOS 14+](https://img.shields.io/badge/platform-macOS%2014%2B-191C1F?logo=apple)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-494FDF)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-00A87E)](LICENSE)
[![Version](https://img.shields.io/github/v/tag/tfcmarques/saldo?label=version&color=494FDF)](CHANGELOG.md)

</div>

## Table of contents

- [About](#about)
- [Screenshots](#screenshots)
- [Features](#features)
- [Getting started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
  - [Configuration](#configuration)
- [Usage](#usage)
  - [Split a bill](#split-a-bill)
  - [Connect Claude](#connect-claude)
- [Tech stack](#tech-stack)
- [Project structure](#project-structure)
- [Running tests](#running-tests)
- [Troubleshooting](#troubleshooting)
- [Versioning](#versioning)
- [Contributing](#contributing)
- [License](#license)

## About

Saldo is a personal finance ledger for one person on one Mac. You record income,
expenses and transfers across your accounts, and Saldo shows your net worth, your
available cash and how much you have left this month once your bills are paid.

Everything stays on your Mac. The database is encrypted, it only opens after Touch ID or
your Mac password, and nothing is sent to a server unless you choose to
[connect Claude](#connect-claude).

## Screenshots

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/images/dashboard-light.png" alt="Dashboard in light mode showing net worth with its history, key figures, account cards, cash flow, spending by category and by day, and recent activity">
      <br><sub><b>Dashboard</b>: net worth, key figures, charts and recent activity</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/images/dashboard-dark.png" alt="The same dashboard in dark mode">
      <br><sub><b>Dark mode</b>: designed on its own, not inverted</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/images/ledger.png" alt="Ledger grouped by day with money in and out, filters, a split bill waiting for reimbursement and a scheduled payment">
      <br><sub><b>Ledger</b>: entries grouped by day, with search and filters</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/images/bills.png" alt="Bills page with available cash, bills still to pay and what is left this month">
      <br><sub><b>Bills</b>: a monthly checklist that shows what is left</sub>
    </td>
  </tr>
</table>

<sub>Screenshots use the built-in sample data. Debug builds can recreate them; see
<a href="#configuration">Configuration</a>.</sub>

## Features

- 🏦 **Accounts:** cash, checking, savings and investment accounts, each in its own currency, with hand-entered exchange rates.
- 🧾 **Ledger:** income, expenses and transfers grouped by day, with search (⌘F), filters by date, account, type and category, and undo (⌘Z) for deletions.
- 🗓️ **Scheduled payments and refunds:** set money aside now for something that posts on a later date.
- 🪙 **Spare change:** round an expense up to the next whole unit, times a multiplier you pick, and move the difference into a savings account.
- 👥 **Split bills:** count only your share of an expense, and mark the rest as received when it is paid back.
- 📈 **Update value:** match an account to its real balance; Saldo records the gain or loss.
- 🤝 **Debts:** track money you owe or are owed, and record payments from your accounts.
- ✅ **Monthly bills:** a checklist of what repeats each month that shows what is left, without creating ledger entries.
- 📊 **Dashboard:** net worth and its history, six months of cash flow, spending by category and by day, and recent activity. Click any of them to see the entries behind it.
- 🔒 **Privacy:** an AES-GCM encrypted database, Touch ID right in the lock screen or your Mac password, and auto-lock after inactivity or when the Mac sleeps.
- 🎨 **Appearance:** light and dark, with Liquid Glass controls on macOS 26, an accent colour you can pick, and a Text size setting.
- 💾 **Backups:** a daily encrypted backup kept for 30 days, manual backup and restore, and CSV export.
- 🤖 **Claude:** an optional MCP server, so Claude can analyse your finances and fix entries' categories.
- 🧮 **Calculator amounts:** type `12.50 + 3` or `100 - 10%` into any amount field.

## Getting started

### Prerequisites

- macOS 14 Sonoma or later
- Xcode 27 or later, selected as the active toolchain (`sudo xcode-select -s /Applications/Xcode.app`).
  Saldo is built against the newest macOS SDK. Command Line Tools 27.2 alone cannot build
  it, because it lacks the SwiftUI macro plugin (see [Troubleshooting](#troubleshooting)).
- A Mac with Touch ID or a login password (Saldo uses it to unlock)

### Installation

1. Clone the repository.

   ```bash
   git clone https://github.com/tfcmarques/saldo.git
   cd saldo
   ```

2. Build and install the app. This builds a release version, signs it for local use and
   copies it to `/Applications/Saldo.app`. If Saldo is open, the script quits it first.

   ```bash
   scripts/build-app.sh
   ```

3. Open Saldo from `/Applications` and register with Touch ID or your Mac password.

### Configuration

Saldo needs no configuration to run. These environment variables exist for development and
only work in **debug** builds; release builds ignore them.

| Name | Description | Required | Default |
|---|---|---|---|
| `SALDO_TEST_DATA_DIR` | Keeps all data and preferences in this folder instead of your real Saldo data, skips Touch ID, and fills an empty ledger with sample data. | No | Not set (uses your real data) |
| `SALDO_SNAPSHOT_DIR` | With `SALDO_TEST_DATA_DIR`, saves a picture of every section and every sheet, light and dark, to this folder, then quits. Liquid Glass shows as a flat fill in these pictures. | No | Not set |
| `SALDO_TEST_THEME` | With `SALDO_TEST_DATA_DIR`, opens in this theme (`System`, `Light`, `Dark`). | No | Not set |
| `SALDO_TEST_SECTION` | With `SALDO_TEST_THEME`, opens this section (`Dashboard`, `Ledger`, `Accounts`, `Bills`, `Settings`). | No | Not set |
| `SALDO_TEST_ACCENT` | With `SALDO_TEST_THEME`, uses this accent preset (`purple`, `orange`, ...) instead of Saldo's red. | No | Not set |
| `SALDO_TEST_CLICK` | With `SALDO_TEST_THEME`, clicks the point `x,y` (from the window's top left), prints the selected section and quits. | No | Not set |

> [!WARNING]
> A debug build run **without** `SALDO_TEST_DATA_DIR` opens your real data. Use the
> variable whenever you run Saldo from source.

## Usage

1. **Add your accounts.** Go to Accounts and click **Add account**. Give it a name, type,
   currency and opening balance. Turn off **Count in net worth** for money set aside, such
   as tax savings.
2. **Record what happens.** Click **New entry** (⌘N) to add income or an expense, or use
   **Transfer** (⇧⌘N) to move money between accounts. A future date turns the entry into a
   scheduled payment. To share an expense with someone, see
   [Split a bill](#split-a-bill).
3. **Keep balances true.** When an account's real balance differs, use **Update value** and
   enter what the account holds now.
4. **Track debts.** On Accounts, click **Add debt**. Click a debt to see what is left and to
   record payments.
5. **Plan the month.** On Bills, list what you pay every month. Tick each bill once it is
   paid or skipped to see what is left. Ticks stay until you start a new month.
6. **Back up.** In Settings (⌘,) you can export a CSV, save an encrypted backup or restore
   one. A backup only opens in Saldo on the same Mac.

Lock Saldo at any time with ⌘L.

To try Saldo from source on sample data, without touching your own:

```bash
swift build -Xlinker -platform_version -Xlinker macos -Xlinker 14.0 -Xlinker "$(xcrun --sdk macosx --show-sdk-version)"
SALDO_TEST_DATA_DIR=/tmp/saldo-test .build/debug/Saldo
```

The linker flags record the real SDK version in the binary, as `scripts/build-app.sh` does.
Without them sheets come out short; see [Troubleshooting](#troubleshooting).

### Split a bill

Use this when you pay for something and someone pays you part of it back. Say you spend
€50 on groceries and get €25 back:

1. Add the €50 expense and turn on **Split this bill**. Saldo suggests half; type another
   amount under **To be reimbursed** if you split it differently.
2. The entry shows €25, your share, with "Paid €50,00" beside it. The other €25 appears
   under **Waiting for reimbursement** at the top of the Ledger.
3. When the money arrives, click **Mark as received**, the tick on that row. It is added to
   the account you paid from.

What each figure counts:

| Figure | Before you are paid back | After |
|---|---|---|
| Spending, by month and by category | €25 | €25 |
| Income | €0 | €0 |
| Account balance | €50 lower | €25 lower |
| Spare change | Rounded up from €50 | Unchanged |
| Net worth | €25 lower, because you are owed the rest | €25 lower |

- **An expense you already added:** open it and turn on the split. If you also recorded the
  payback as income, delete that entry so it is not counted twice.
- **Paid back a different amount, or into another account:** edit the Reimbursement entry.
  Your share adjusts to what you received.
- **Marked by mistake:** delete the Reimbursement entry and the expense waits again.
- **CSV export:** Amount is what was paid, and Share is what counts as yours.
- **Paybacks recorded as income:** give them the category Reimbursement. Saldo then takes
  them off that month's spending instead of counting them as income. Spending by category
  still shows the full amounts, because a payback is not tied to one category.

### Connect Claude

Saldo includes a local [MCP](https://modelcontextprotocol.io) server, so you can ask Claude
about your finances. Claude can read your data, and the only change it can make is moving
entries to another existing category, for example paybacks into Reimbursement.

> [!IMPORTANT]
> What Claude reads (account names, balances, entries and their notes, debts and bills) is
> sent to Anthropic as part of your conversation. Saldo itself still sends nothing.

**Claude desktop app:** open Settings, Developer, Edit Config, and add `saldo` under
`mcpServers`. Then quit and reopen Claude.

```json
{
  "mcpServers": {
    "saldo": {
      "command": "/Applications/Saldo.app/Contents/MacOS/Saldo",
      "args": ["--mcp"]
    }
  }
}
```

**Claude Code:**

```bash
claude mcp add --scope user saldo -- /Applications/Saldo.app/Contents/MacOS/Saldo --mcp
```

Then ask, for example, "Where did my money go last month?" macOS asks for Touch ID or your
Mac password the first time Claude reads your data, and again after it has gone unused for
your auto-lock time (5 minutes if auto-lock is off). Saldo does not need to be open. Restart
Claude after you update Saldo.

Claude moves entries only while Saldo is closed, because the open app would save over the
change. It shows you the entries first. Transfers, reimbursements and value updates keep
their category.

## Tech stack

- **Swift 6** and **SwiftUI**, as a Swift Package with no third-party dependencies
- **SQLite**, kept in memory while unlocked and saved as an encrypted snapshot
- **CryptoKit** (AES-GCM) for encryption
- **LocalAuthentication** for Touch ID and Mac password unlock
- **Swift Charts** for the dashboard

## Project structure

```text
saldo/
├── Package.swift            Swift package definition
├── Packages/SaldoUI/        The interface components, one file each, with a gallery app
├── Sources/Saldo/           The app
│   ├── SaldoApp.swift       App entry, window and menu commands
│   ├── LedgerStore*.swift   Data, encryption, backups and calculations
│   ├── MCPServer.swift      Server for Claude (`Saldo --mcp`)
│   ├── *View.swift          One file per section (Dashboard, Ledger, Bills, ...)
│   └── Resources/           In-app icon
├── CHANGELOG.md             What changed in each version
├── docs/DESIGN.md           The design system: tokens, layout and rules
├── docs/COMPONENTS.md       Every interface component, with pictures
├── scripts/
│   ├── build-app.sh         Builds, signs and installs Saldo.app
│   ├── draw-icon.swift      Draws the app icon
│   ├── make-icon.swift      Turns the icon into an icon set
│   └── test-mcp.py          Checks the MCP server on sample data
└── Tests/                   Reserved for tests (empty for now)
```

## Running tests

The MCP server has a check that runs on sample data, never your own:

```bash
swift build
scripts/test-mcp.py
```

The arithmetic of amount fields has unit tests, in the `SaldoUI` package:

```bash
swift test --package-path Packages/SaldoUI
```

Nothing else has automated tests yet. `Tests/LedgerTests` exists but the package does not
declare a test target.

<!-- TODO: add a test target to Package.swift and document `swift test` here -->

To check that everything compiles:

```bash
swift build
```

## Troubleshooting

**"This Mac can't verify your identity."**
Saldo needs Touch ID or a login password. Set one up in System Settings, then open Saldo
again.

**"The database key is missing" or "Could not decrypt this database."**
The key file next to the database is missing or does not match. Saldo leaves your saved
file in place and tries the newest daily backup that still opens. Restore a backup from
Settings if you have one.

**"external macro implementation type 'SwiftUIMacros.StateMacro' could not be found".**
The active toolchain is Command Line Tools, which has no SwiftUI macro plugin. Install
Xcode, then select it and accept its license:

```bash
sudo xcode-select -s /Applications/Xcode.app
```

```bash
sudo xcodebuild -license accept
```

**"unable to lookup item 'SDKVersion'".**
Both Xcode and Command Line Tools are installed, and `xcrun` picked the SDK of the second.
`scripts/build-app.sh` asks for the right one; in your own commands add `--sdk macosx`.

**Sheets are too short and scroll.**
The binary was linked without the SDK version, so macOS treats Saldo as built for macOS 14
and sizes sheets the old way. `vtool -show-build` on the binary shows `sdk 14.0`. Build with
`scripts/build-app.sh`, or pass the linker flags shown under [Usage](#usage).

**Totals look wrong for an account in another currency.**
Set its exchange rate in Settings. The dashboard warns when a rate is missing.

## Versioning

Saldo uses [Semantic Versioning](https://semver.org/). Each release is a git tag such as
`v1.1.0`, and [CHANGELOG.md](CHANGELOG.md) summarises what changed in it.
`scripts/build-app.sh` reads the newest tag for the version and counts commits for the build
number; Settings, About shows both.

To make a release:

1. Move the notes under **Unreleased** in `CHANGELOG.md` to a new version heading.
2. Commit, then tag and push.

   ```bash
   git tag -a v1.2.0 -m "Saldo 1.2.0"
   git push origin main --follow-tags
   ```

## Contributing

1. Fork the repository.
2. Create a branch for your change.

   ```bash
   git checkout -b my-change
   ```

3. Make your change. For UI work, follow [docs/DESIGN.md](docs/DESIGN.md) and use the
   components in [docs/COMPONENTS.md](docs/COMPONENTS.md).
4. Check that it builds and try it on sample data.

   ```bash
   swift build
   SALDO_TEST_DATA_DIR=/tmp/saldo-test .build/debug/Saldo
   ```

5. Add a line under **Unreleased** in [CHANGELOG.md](CHANGELOG.md).
6. Commit and push, then open a pull request that describes what changed and why.

<!-- TODO: link CONTRIBUTING.md here if one is added -->

## License

Saldo is free software, released under the
[GNU General Public License v3.0](LICENSE). You can use, study, share and change it. If you
distribute Saldo or a modified version, you must make its source code available under the
same licence.

Copyright (C) 2026 tfcmarques
