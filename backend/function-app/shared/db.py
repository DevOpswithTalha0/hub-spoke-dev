from __future__ import annotations

from typing import Any


def probe_sql(connection_string: str, timeout_seconds: int = 15) -> dict[str, Any]:
    """
    Execute a lightweight connectivity probe against Azure SQL.

    Returns a structured result dict. Raises on import/driver failure;
    connection failures are returned as structured error payloads by the caller.
    """
    import pyodbc

    with pyodbc.connect(connection_string, timeout=timeout_seconds) as conn:
        cursor = conn.cursor()
        cursor.execute("SELECT 1 AS ok, SYSUTCDATETIME() AS utc_now")
        row = cursor.fetchone()
        ok_value = int(row[0]) if row else 0
        utc_now = str(row[1]) if row and len(row) > 1 else None

    return {
        "status": "ok",
        "connected": True,
        "message": "Azure SQL connectivity verified",
        "probe": ok_value,
        "serverUtc": utc_now,
    }
