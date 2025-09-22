import { Router, Request, Response, NextFunction } from 'express';
import { auth } from '../middleware/auth';
import { CreateOrderSchema } from '../schemas/order';
import { createOrder, getOrder } from '../services/order.service';
const router = Router();
router.post('/', auth('writer'), async (req: Request, res: Response, next: NextFunction) => {
  try {
    const idempotencyKey = req.header('Idempotency-Key') || undefined;
    const parsed = CreateOrderSchema.parse(req.body);
    const order = await createOrder(parsed, idempotencyKey);
    res.status(201).json(order);
  } catch (err) { next(err); }
});
router.get('/:id', auth(), async (req, res, next) => {
  try {
    const order = await getOrder(req.params.id);
    if (!order) return res.status(404).json({ error: 'not_found' });
    res.json(order);
  } catch (err) { next(err); }
});
export default router;
