import AppKit
import CryptoKit
import Foundation
import LocalAuthentication
import SQLite3

/// `Saldo --mcp`: a Model Context Protocol server on stdin/stdout, so Claude can read the ledger.
/// One JSON-RPC message per line. Every call reads the saved file afresh. Only `set_category`
/// writes, and only while the app is closed.
struct MCPServer {
    private static let maxRows = 500
    private static let protocolVersions = ["2025-11-25", "2025-06-18", "2025-03-26", "2024-11-05"]

    private var lastUse: Date?

    static func run() {
        var server = MCPServer()
        while let line = readLine() {
            guard !line.isEmpty, let reply = server.reply(to: line),
                let data = try? JSONSerialization.data(
                    withJSONObject: reply, options: [.sortedKeys, .withoutEscapingSlashes])
            else { continue }
            FileHandle.standardOutput.write(data + Data("\n".utf8))
        }
    }

    private mutating func reply(to line: String) -> [String: Any]? {
        guard let message = try? JSONSerialization.jsonObject(with: Data(line.utf8)) as? [String: Any]
        else { return Self.failure(id: NSNull(), code: -32700, "Parse error") }
        // Notifications have no id and get no answer.
        guard let id = message["id"] else { return nil }
        let params = message["params"] as? [String: Any] ?? [:]
        let result: [String: Any]
        switch message["method"] as? String {
        case "initialize":
            let asked = params["protocolVersion"] as? String ?? ""
            result = [
                "protocolVersion": Self.protocolVersions.contains(asked)
                    ? asked : Self.protocolVersions[0],
                "capabilities": ["tools": [String: Any]()],
                "serverInfo": [
                    "name": "saldo",
                    "version": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
                        ?? "dev",
                ],
            ]
        case "ping": result = [:]
        case "tools/list": result = ["tools": Self.tools]
        case "tools/call":
            let arguments = params["arguments"] as? [String: Any] ?? [:]
            do {
                let output: [String: Any]
                switch params["name"] as? String {
                case "get_overview": output = Self.overview(of: try openStore())
                case "query_ledger":
                    guard let sql = arguments["sql"] as? String else {
                        throw StoreError.message("Pass the query as a string in `sql`.")
                    }
                    output = try Self.rows(of: sql, in: try openStore())
                case "set_category": output = try setCategory(arguments)
                default: return Self.failure(id: id, code: -32602, "Unknown tool")
                }
                result = Self.content(try Self.json(output), isError: false)
            } catch {
                result = Self.content(error.localizedDescription, isError: true)
            }
        default: return Self.failure(id: id, code: -32601, "Method not found")
        }
        return ["jsonrpc": "2.0", "id": id, "result": result]
    }

    private static func failure(id: Any, code: Int, _ message: String) -> [String: Any] {
        ["jsonrpc": "2.0", "id": id, "error": ["code": code, "message": message]]
    }

    private static func content(_ text: String, isError: Bool) -> [String: Any] {
        ["content": [["type": "text", "text": text]], "isError": isError]
    }

    private static func json(_ value: [String: Any]) throws -> String {
        String(
            decoding: try JSONSerialization.data(
                withJSONObject: value, options: [.sortedKeys, .withoutEscapingSlashes]),
            as: UTF8.self)
    }

    // MARK: - Access

    private mutating func openStore() throws -> LedgerStore {
        let store = LedgerStore()
        // With auto-lock off the app still locks on sleep, which this process does not see.
        let minutes = store.settings.autoLockMinutes > 0 ? store.settings.autoLockMinutes : 5
        if lastUse.map({ abs($0.timeIntervalSinceNow) >= Double(minutes) * 60 }) ?? true {
            lastUse = nil
            try Self.authenticate()
        }
        // Only test data is ever created here; it fills an empty folder with samples.
        if TestDataMode.isActive, !store.hasExistingDatabase {
            if let message = store.open(using: LAContext()) { throw StoreError.message(message) }
            _ = store.close()
        }
        try store.openReadOnly()
        lastUse = .now
        return store
    }

    /// Recategorises entries in the saved file. The open app keeps its own copy in memory and
    /// would save over the change, so this waits until it is closed.
    private mutating func setCategory(_ arguments: [String: Any]) throws -> [String: Any] {
        guard let ids = arguments["ids"] as? [String], !ids.isEmpty, ids.count <= Self.maxRows,
            let name = arguments["category"] as? String
        else {
            throw StoreError.message(
                "Pass up to \(Self.maxRows) entry ids in `ids` and a category name in `category`.")
        }
        let appIsOpen = NSRunningApplication.runningApplications(
            withBundleIdentifier: "local.saldo.app"
        ).contains { $0.processIdentifier != getpid() }
        if appIsOpen, !TestDataMode.isActive {
            throw StoreError.message("Quit Saldo first, or it will save over this change.")
        }
        // Checked on a read-only copy, so a refused call leaves the file as it was.
        let current = try openStore()
        guard
            let category = current.categories.first(where: {
                $0.name.caseInsensitiveCompare(name) == .orderedSame
            })?.name
        else { throw StoreError.message("There is no category named \(name). Add it in Saldo first.") }
        let targets = try ids.map { id -> LedgerEntry in
            guard let entry = current.entries.first(where: { $0.id == UUID(uuidString: id) }) else {
                throw StoreError.message("No entry has the id \(id).")
            }
            guard !entry.isTransfer, entry.reimbursesID == nil, entry.source != .reconciliation
            else {
                throw StoreError.message(
                    "\(id) is a transfer, a reimbursement or a value update, which keep their category.")
            }
            return entry
        }
        let store = LedgerStore()
        if let message = store.open(using: LAContext()) { throw StoreError.message(message) }
        defer { _ = store.close() }
        // Set when the saved file was unreadable and a backup was loaded: leave that to the app.
        if let note = store.saveError { throw StoreError.message(note) }
        store.execute("BEGIN IMMEDIATE TRANSACTION")
        for entry in targets {
            store.execute(
                "UPDATE entries SET category = ? WHERE id = ?",
                bindings: [.text(category), .text(entry.id.uuidString)])
        }
        store.execute("COMMIT")
        if let saveError = store.saveError ?? store.close() { throw StoreError.message(saveError) }
        return ["updated": targets.count, "category": category]
    }

    /// The same Touch ID or Mac password check as the app's lock screen.
    private static func authenticate() throws {
        guard !TestDataMode.isActive else { return }
        let done = DispatchSemaphore(value: 0)
        // Written before `signal` and read after `wait`, so never at the same time.
        nonisolated(unsafe) var failure: String?
        LAContext().evaluatePolicy(
            .deviceOwnerAuthentication, localizedReason: "share your financial data with Claude"
        ) { success, error in
            if !success { failure = error?.localizedDescription ?? "Authentication failed." }
            done.signal()
        }
        done.wait()
        if let failure { throw StoreError.message("Saldo is locked. \(failure)") }
    }

    // MARK: - Tools

    private static var tools: [[String: Any]] {
        [
            [
                "name": "get_overview",
                "title": "Financial overview",
                "description": """
                    Current state of the user's finances in Saldo, as the app shows it: net worth, \
                    available cash, what is left this month after bills, every account with its \
                    balance, debts, monthly bills, exchange rates, and income and expenses for the \
                    last 12 months. Start here. Totals are in base_currency; account balances and \
                    debts are in their own currency. If currencies_missing_rate is not empty, those \
                    currencies are counted 1:1 and totals are unreliable. Bills are a checklist and \
                    are not ledger entries.
                    """,
                "inputSchema": ["type": "object", "properties": [String: Any]()],
                "annotations": ["readOnlyHint": true, "openWorldHint": false],
            ],
            [
                "name": "query_ledger",
                "title": "Query the ledger",
                "description": """
                    Runs one read-only SQLite SELECT over the view `ledger`, one row per entry: \
                    id, date (YYYY-MM-DD), kind ('Income' or 'Expense'), category, note, amount (always \
                    positive, in currency), currency, base_amount (amount in the base currency), \
                    account, account_type ('Cash', 'Checking', 'Savings', 'Investment'), debt (name \
                    of the debt this pays, or null), and the 0/1 flags is_transfer, is_scheduled \
                    (dated in the future) and is_value_update (a gain or loss recorded to match an \
                    account's real balance). For spending or income, filter is_transfer = 0 AND \
                    is_scheduled = 0 AND is_value_update = 0, as Saldo does. When the user splits a \
                    bill, amount and base_amount are only their own share and paid_amount is what \
                    left the account; is_waiting means the rest has not been paid back yet. The \
                    money paid back is its own row with is_reimbursement = 1, amount 0 and the sum \
                    received in paid_amount. Income in category 'Reimbursement' with is_reimbursement = 0 \
                    is money paid back before splits existed: Saldo subtracts it from spending and \
                    leaves it out of income. Use paid_amount only for account movements. A transfer \
                    is an Expense row in one account and an Income row in the other. Sum \
                    base_amount, not amount, across accounts. Returns at most \(maxRows) rows, so aggregate in SQL \
                    where you can. Recursive queries are not allowed.
                    """,
                "inputSchema": [
                    "type": "object",
                    "properties": [
                        "sql": [
                            "type": "string",
                            "description":
                                "For example: SELECT category, ROUND(SUM(base_amount), 2) AS spent FROM ledger WHERE kind = 'Expense' AND is_transfer = 0 AND is_scheduled = 0 AND is_value_update = 0 AND date >= '2026-01-01' GROUP BY category ORDER BY spent DESC",
                        ]
                    ],
                    "required": ["sql"],
                ],
                "annotations": ["readOnlyHint": true, "openWorldHint": false],
            ],
            [
                "name": "set_category",
                "title": "Recategorise entries",
                "description": """
                    Moves income or expense entries to another category that already exists in \
                    Saldo, for example paybacks recorded as income into 'Reimbursement'. Take ids \
                    from the id column of query_ledger, and show the user the entries before \
                    changing them. Transfers, reimbursements and value updates are refused, and \
                    so is any call while the Saldo app is open: ask the user to quit it first. \
                    Nothing else about an entry changes.
                    """,
                "inputSchema": [
                    "type": "object",
                    "properties": [
                        "ids": [
                            "type": "array", "items": ["type": "string"],
                            "description": "Entry ids from the id column of query_ledger.",
                        ],
                        "category": [
                            "type": "string", "description": "Name of an existing category.",
                        ],
                    ],
                    "required": ["ids", "category"],
                ],
                "annotations": [
                    "readOnlyHint": false, "destructiveHint": false, "idempotentHint": true,
                    "openWorldHint": false,
                ],
            ],
        ]
    }

    private static func overview(of store: LedgerStore) -> [String: Any] {
        func money(_ value: Double) -> Decimal {
            Decimal(string: String(format: "%.2f", value)) ?? 0
        }
        func day(_ date: Date) -> String {
            date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
        }
        return [
            "today": day(.now),
            "base_currency": store.settings.currencyCode,
            "net_worth": money(store.netWorth),
            "available_cash": money(store.availableCash),
            "bills_still_due": money(store.billsStillDueTotal),
            "left_this_month": money(store.leftThisMonth),
            "exchange_rates": store.exchangeRates.mapValues { Decimal(string: "\($0)") ?? 0 },
            "currencies_missing_rate": store.currenciesMissingRate,
            "accounts": store.accounts.map { account -> [String: Any] in
                [
                    "name": account.name, "type": account.type.rawValue,
                    "currency": store.currencyCode(for: account),
                    "balance": money(store.balance(for: account)),
                    "counts_in_net_worth": account.countsInNetWorth, "closed": account.isClosed,
                ]
            },
            "debts": store.debts.map { debt -> [String: Any] in
                [
                    "name": debt.name, "direction": debt.direction.rawValue, "note": debt.note,
                    "currency": store.currencyCode(for: debt), "principal": money(debt.principal),
                    "remaining": money(store.remaining(for: debt)), "started": day(debt.startedAt),
                ]
            },
            "bills": store.bills.map { bill -> [String: Any] in
                [
                    "name": bill.name, "amount": money(bill.amount),
                    "due_this_month": store.isBillStillDue(bill),
                ]
            },
            "waiting_for_reimbursement": money(store.waitingReimbursementTotal),
            "months": store.monthlyFlows(months: 12).map { flow -> [String: Any] in
                [
                    "month": LedgerStore.billMonthKey(for: flow.month),
                    "income": money(flow.income), "expenses": money(flow.expenses),
                ]
            },
        ]
    }

    private static func rows(of sql: String, in store: LedgerStore) throws -> [String: Any] {
        store.createLedgerView()
        // The copy in memory is disposable, but ATTACH could reach other files, so only allow reads.
        sqlite3_set_authorizer(
            store.database,
            { _, action, table, _, _, _ in
                switch action {
                case SQLITE_SELECT, SQLITE_FUNCTION: SQLITE_OK
                case SQLITE_READ:
                    table.map { String(cString: $0) } == "settings" ? SQLITE_DENY : SQLITE_OK
                default: SQLITE_DENY
                }
            }, nil)
        func sqlError() -> StoreError {
            .message("SQL error: \(String(cString: sqlite3_errmsg(store.database)))")
        }
        var statement: OpaquePointer?
        defer { sqlite3_finalize(statement) }
        guard sqlite3_prepare_v2(store.database, sql, -1, &statement, nil) == SQLITE_OK else {
            throw sqlError()
        }
        guard let statement else { throw StoreError.message("The query is empty.") }
        let columns = 0..<sqlite3_column_count(statement)
        var rows: [[Any]] = []
        var step = sqlite3_step(statement)
        while step == SQLITE_ROW, rows.count < maxRows {
            rows.append(
                columns.map { index -> Any in
                    switch sqlite3_column_type(statement, index) {
                    case SQLITE_NULL: NSNull()
                    case SQLITE_INTEGER: sqlite3_column_int64(statement, index)
                    // SQLite's own text form keeps 64.3 from becoming 64.299999999999997. It
                    // also covers infinity, which JSON numbers cannot hold.
                    case SQLITE_FLOAT:
                        Decimal(string: store.text(at: index, from: statement))
                            ?? store.text(at: index, from: statement)
                    default: store.text(at: index, from: statement)
                    }
                })
            step = sqlite3_step(statement)
        }
        guard step == SQLITE_ROW || step == SQLITE_DONE else { throw sqlError() }
        return [
            "columns": columns.map { String(cString: sqlite3_column_name(statement, $0)) },
            "rows": rows,
            "truncated": step == SQLITE_ROW,
        ]
    }
}

extension LedgerStore {
    /// Loads the saved file without ever setting `databaseKey`, so `persist()` cannot overwrite
    /// what the open app has saved since.
    func openReadOnly() throws {
        guard FileManager.default.fileExists(atPath: sealedURL.path) else {
            throw StoreError.message("Saldo has no saved data yet. Open the app first.")
        }
        let key = try DatabaseKeystore.loadOrCreate(
            createIfMissing: false, directory: sealedURL.deletingLastPathComponent())
        try openMemoryDatabase()
        try installSnapshot(try DatabaseSeal.open(try Data(contentsOf: sealedURL), using: key))
        createTables()
        reload()
        // A failed statement only sets `saveError`; stop rather than report wrong totals.
        if let saveError { throw StoreError.message(saveError) }
    }

    /// Entries with names and flags filled in. `is_scheduled` matches `isPending`, and
    /// `base_amount` matches `toBase`. `amount` is `countedAmount`; `paid_amount` is the full one.
    func createLedgerView() {
        let base = settings.currencyCode.replacingOccurrences(of: "'", with: "''")
        execute(
            """
            CREATE TEMP VIEW ledger AS
            SELECT e.id, date(e.date, 'unixepoch', 'localtime') AS date, e.kind, e.category, e.note,
                e.counted AS amount, COALESCE(NULLIF(a.currency, ''), '\(base)') AS currency,
                e.paid_amount, e.counted * CASE WHEN COALESCE(NULLIF(a.currency, ''), '\(base)') = '\(base)'
                    THEN 1 ELSE COALESCE(r.rate, 1) END AS base_amount,
                a.name AS account, a.type AS account_type, d.name AS debt,
                e.transfer_id <> '' AS is_transfer,
                e.transfer_id = '' AND e.date > \(startOfDay(.now).timeIntervalSince1970)
                    AS is_scheduled,
                e.source = 'reconciliation' AS is_value_update,
                e.reimburses_id <> '' AS is_reimbursement,
                e.split_amount > 0 AND e.date <= \(startOfDay(.now).timeIntervalSince1970)
                    AND e.id NOT IN (SELECT reimburses_id FROM entries) AS is_waiting
            FROM (
                SELECT *, amount AS paid_amount,
                    CASE WHEN reimburses_id = '' THEN amount - split_amount ELSE 0 END AS counted
                FROM entries
            ) e
            LEFT JOIN accounts a ON a.id = e.account_id
            LEFT JOIN debts d ON d.id = e.debt_id
            LEFT JOIN exchange_rates r ON r.code = a.currency
            """)
    }
}
