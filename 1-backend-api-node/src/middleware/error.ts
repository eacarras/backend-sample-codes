import type { Request, Response, NextFunction } from 'express';
export function errorMiddleware(err: any, _req: Request, res: Response, _next: NextFunction) {
  const status = Number(err?.statusCode || err?.status || 500);
  const code = err?.code || 'internal_error';
  const message = status < 500 ? err?.message || 'request_failed' : 'internal_error';
  res.status(status).json({ error: code, message });
}
