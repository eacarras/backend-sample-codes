import express from 'express';
import pinoHttp from 'pino-http';
import ordersRouter from './routes/orders';
import { errorMiddleware } from './middleware/error';

const app = express();
app.use(express.json());
app.use(pinoHttp());
app.get('/healthz', (_req, res) => res.status(200).json({ ok: true }));
app.use('/orders', ordersRouter);
app.use(errorMiddleware);
export default app;
