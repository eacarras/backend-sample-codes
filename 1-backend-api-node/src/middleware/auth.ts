import type { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
export function auth(requiredRole?: string) {
  return (req: Request, res: Response, next: NextFunction) => {
    const header = req.header('Authorization') || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;
    if (!token) return res.status(401).json({ error: 'missing_token' });
    try {
      const decoded: any = jwt.decode(token) || {};
      (req as any).user = { sub: decoded.sub ?? 'demo', roles: decoded.roles ?? [] };
      if (requiredRole && !(decoded.roles || []).includes(requiredRole)) {
        return res.status(403).json({ error: 'forbidden' });
      }
      next();
    } catch { return res.status(401).json({ error: 'invalid_token' }); }
  };
}
