from __future__ import annotations

import os
from dataclasses import dataclass


@dataclass(frozen=True)
class Settings:
    """Runtime configuration loaded from environment (12-factor style)."""

    app_name: str
    resource_group: str
    sql_connection_string: str
    functions_extension: str

    @classmethod
    def from_env(cls) -> "Settings":
        return cls(
            app_name=os.environ.get("APP_NAME", "func-hubspoke-backend"),
            resource_group=os.environ.get("RESOURCE_GROUP", "unknown"),
            sql_connection_string=os.environ.get("SQL_CONNECTION_STRING", "").strip(),
            functions_extension=os.environ.get("FUNCTIONS_EXTENSION_VERSION", "~4"),
        )


settings = Settings.from_env()
