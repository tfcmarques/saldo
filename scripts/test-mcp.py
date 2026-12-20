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
        "get_overview", "query_ledger"]
    assert send("nope")["error"]["code"] == -32601

    failed, text = call("get_overview")
    assert not failed, text
    overview = json.loads(text)
    assert len(overview["accounts"]) == 5 and len(overview["months"]) == 12

    saved = pathlib.Path(folder) / "Saldo/saldo.sealed"
    before = hashlib.sha256(saved.read_bytes()).hexdigest()

    # The view must agree with the app's own monthly totals.
    real = "is_transfer = 0 AND is_scheduled = 0 AND is_value_update = 0"
    for kind, field in [("Income", "income"), ("Expense", "expenses")]:
        found = dict(query(
            "SELECT substr(date, 1, 7), ROUND(SUM(base_amount), 2) FROM ledger "
            f"WHERE kind = '{kind}' AND {real} GROUP BY 1")["rows"])
        for month in overview["months"]:
            assert abs(found.get(month["month"], 0) - month[field]) < 0.011, (month, found)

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

    server.stdin.close()
    assert server.wait(timeout=5) == 0
    assert hashlib.sha256(saved.read_bytes()).hexdigest() == before, "the saved file changed"

print("MCP server OK")
