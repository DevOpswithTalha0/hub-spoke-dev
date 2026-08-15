"""
Azure Hub-Spoke backend — Python Azure Functions v2 (professional layout).

HTTP routes:
  GET /api/health
  GET /api/database
  GET /api/appinfo
  GET /api/time
"""

from __future__ import annotations

import logging
import os
from datetime import datetime, timezone

import azure.functions as func

from shared import error_response, json_response, probe_sql, settings

app = func.FunctionApp(http_auth_level=func.AuthLevel.ANONYMOUS)
logger = logging.getLogger("hubspoke.backend")


@app.function_name(name="health")
@app.route(route="health", methods=["GET"])
def health(req: func.HttpRequest) -> func.HttpResponse:
    """Liveness probe for the Function App runtime."""
    logger.info("health check requested")
    return json_response(
        {
            "status": "Function App Running",
            "service": "Azure Backend API",
            "timestamp": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S"),
        }
    )


@app.function_name(name="time")
@app.route(route="time", methods=["GET"])
def get_time(req: func.HttpRequest) -> func.HttpResponse:
    """UTC clock from the Function host."""
    now = datetime.now(timezone.utc)
    return json_response(
        {
            "utc": now.strftime("%Y-%m-%d %H:%M:%S"),
            "iso8601": now.isoformat(),
            "epoch": int(now.timestamp()),
        }
    )


@app.function_name(name="appinfo")
@app.route(route="appinfo", methods=["GET"])
def appinfo(req: func.HttpRequest) -> func.HttpResponse:
    """Application metadata for the operations dashboard."""
    return json_response(
        {
            "applicationName": settings.app_name,
            "resourceGroup": settings.resource_group,
            "runtime": "python",
            "functionsExtension": settings.functions_extension,
            "regionHint": os.environ.get(
                "REGION_NAME", os.environ.get("WEBSITE_SITE_NAME", "")
            ),
        }
    )


@app.function_name(name="database")
@app.route(route="database", methods=["GET"])
def database(req: func.HttpRequest) -> func.HttpResponse:
    """Azure SQL connectivity probe (SELECT 1)."""
    if not settings.sql_connection_string:
        return error_response(
            "SQL_CONNECTION_STRING is not configured",
            status=500,
            extra={"connected": False},
        )

    try:
        result = probe_sql(settings.sql_connection_string)
        return json_response(result)
    except ImportError as exc:
        return error_response(
            "pyodbc is not available on this host",
            status=500,
            detail=str(exc),
            extra={"connected": False},
        )
    except Exception as exc:  # noqa: BLE001 — map driver errors to API payload
        logger.exception("database connectivity check failed")
        return error_response(
            "Failed to connect to Azure SQL",
            status=503,
            detail=str(exc),
            extra={"connected": False},
        )
