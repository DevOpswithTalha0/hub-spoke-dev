from __future__ import annotations

import json
import logging
from typing import Any

import azure.functions as func

logger = logging.getLogger("hubspoke.backend")


def json_response(payload: dict[str, Any], status: int = 200) -> func.HttpResponse:
    """Standard JSON HTTP response with secure default headers."""
    return func.HttpResponse(
        body=json.dumps(payload, default=str),
        status_code=status,
        mimetype="application/json",
        headers={
            "Cache-Control": "no-store",
            "X-Content-Type-Options": "nosniff",
        },
    )


def error_response(
    message: str,
    *,
    status: int = 500,
    detail: str | None = None,
    extra: dict[str, Any] | None = None,
) -> func.HttpResponse:
    body: dict[str, Any] = {
        "status": "error",
        "message": message,
    }
    if detail:
        body["detail"] = detail
    if extra:
        body.update(extra)
    logger.error("%s | detail=%s", message, detail)
    return json_response(body, status=status)
