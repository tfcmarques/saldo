#!/usr/bin/env python3
"""Checks the MCP server of the debug build against sample data. Run `swift build` first."""
import hashlib
import json
import os
import pathlib
import subprocess
import tempfile

binary = pathlib.Path(__file__).resolve().parent.parent / ".build/debug/Saldo"

with tempfile.TemporaryDirectory() as folder:
    server = subprocess.Popen(
        [binary, "--mcp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True,
        env={**os.environ, "SALDO_TEST_DATA_DIR": folder})

    def send(method, **params):
        server.stdin.write(
            json.dumps({"jsonrpc": "2.0", "id": 1, "method": method, "params": params}) + "\n")
        server.stdin.flush()
        return json.loads(server.stdout.readline())

    def call(name, **arguments):
        result = send("tools/call", name=name, arguments=arguments)["result"]
        return result["isError"], result["content"][0]["text"]

    def query(sql):
        failed, text = call("query_ledger", sql=sql)
        assert not failed, text
        return json.loads(text)

    started = send("initialize", protocolVersion="2025-06-18", capabilities={})["result"]
    assert started["protocolVersion"] == "2025-06-18"
    # A notification gets no reply; the next answer must belong to tools/list.
    server.stdin.write('{"jsonrpc":"2.0","method":"notifications/initialized"}\n')
    assert [t["name"] for t in send("tools/list")["result"]["tools"]] == [
        "get_overview", "query_ledger", "set_category"]
    assert send("nope")["error"]["code"] == -32601

    failed, text = call("get_overview")
    assert not failed, text
    overview = json.loads(text)
    assert len(overview["accounts"]) == 5 and len(overview["months"]) == 12

    saved = pathlib.Path(folder) / "Saldo/saldo.sealed"
    before = hashlib.sha256(saved.read_bytes()).hexdigest()

    # The view must agree with the app's own monthly totals.
    # Paybacks recorded as income lower spending instead.
    real = "is_transfer = 0 AND is_scheduled = 0 AND is_value_update = 0"
    payback = "kind = 'Income' AND lower(category) = 'reimbursement' AND is_reimbursement = 0"

    def check_months(overview):
        for field, total in [
            ("income", f"SUM(CASE WHEN kind = 'Income' AND NOT ({payback}) THEN base_amount END)"),
            ("expenses", f"SUM(CASE WHEN kind = 'Expense' THEN base_amount "
                         f"WHEN {payback} THEN -base_amount END)"),
        ]:
            found = dict(query(
                f"SELECT substr(date, 1, 7), ROUND(COALESCE({total}, 0), 2) FROM ledger "
                f"WHERE {real} GROUP BY 1")["rows"])
            for month in overview["months"]:
                assert abs(found.get(month["month"], 0) - month[field]) < 0.011, (month, found)

    check_months(overview)
    assert query(f"SELECT COUNT(*) FROM ledger WHERE {payback}")["rows"] == [[1]]

    assert query("SELECT COUNT(*) FROM ledger WHERE is_scheduled")["rows"] == [[1]]
    # A split counts only the user's share, and the money paid back is not income.
    assert query("SELECT amount, paid_amount, is_waiting FROM ledger WHERE paid_amount <> amount "
                 "ORDER BY paid_amount")["rows"] == [[0, 25, 0], [25, 50, 0], [32, 64, 1]]
    assert overview["waiting_for_reimbursement"] == 32
    many = query("SELECT a.date FROM ledger a, ledger b")
    assert many["truncated"] and len(many["rows"]) == 500

    outside = pathlib.Path(folder) / "outside.db"
    for sql in [
        "DELETE FROM entries", "DROP VIEW ledger", f"ATTACH '{outside}' AS x",
        f"VACUUM INTO '{outside}'", "SELECT * FROM settings", "PRAGMA writable_schema = 1",
        "WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i FROM n) SELECT COUNT(*) FROM n",
        "SELECT nope", "",
    ]:
        failed, text = call("query_ledger", sql=sql)
        assert failed, f"should be refused: {sql}"
    assert not outside.exists()

    assert hashlib.sha256(saved.read_bytes()).hexdigest() == before, "reading changed the file"

    # set_category moves an income into Reimbursement and nothing else changes.
    salary = query(f"SELECT id, substr(date, 1, 7), base_amount, note FROM ledger "
                   f"WHERE kind = 'Income' AND {real} AND is_reimbursement = 0 AND NOT ({payback}) "
                   "ORDER BY date DESC LIMIT 1")["rows"][0]
    transfer = query("SELECT id FROM ledger WHERE is_transfer LIMIT 1")["rows"][0][0]
    for ids, category in [([salary[0]], "Nope"), ([transfer], "Reimbursement"),
                          (["not-an-id"], "Reimbursement"), ([], "Reimbursement")]:
        failed, text = call("set_category", ids=ids, category=category)
        assert failed, f"should be refused: {ids} {category}"
    assert hashlib.sha256(saved.read_bytes()).hexdigest() == before, "a refusal changed the file"
    failed, text = call("set_category", ids=[salary[0].lower()], category="reimbursement")
    assert not failed, text
    assert json.loads(text) == {"updated": 1, "category": "Reimbursement"}
    assert query(f"SELECT category, note FROM ledger WHERE id = '{salary[0]}'")["rows"] == [
        ["Reimbursement", salary[3]]]
    after = json.loads(call("get_overview")[1])
    check_months(after)
    month = lambda o: next(m for m in o["months"] if m["month"] == salary[1])
    assert abs(month(overview)["income"] - salary[2] - month(after)["income"]) < 0.011
    assert after["net_worth"] == overview["net_worth"]

    server.stdin.close()
    assert server.wait(timeout=5) == 0

print("MCP server OK")
