export type HealthResponse = {
  status: string;
  service: string;
  timestamp: string;
};

export type DatabaseResponse = {
  status: string;
  connected: boolean;
  message: string;
  probe?: number;
  serverUtc?: string;
  detail?: string;
};

export type AppInfoResponse = {
  applicationName: string;
  resourceGroup: string;
  runtime: string;
  functionsExtension: string;
  regionHint?: string;
};

export type TimeResponse = {
  utc: string;
  iso8601: string;
  epoch: number;
};

export type ApiResult<T> =
  | { ok: true; data: T }
  | { ok: false; error: string; status?: number };
