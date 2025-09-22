import { z } from 'zod';
export const CreateOrderSchema = z.object({
  customerEmail: z.string().email(),
  amountCents: z.number().int().positive().max(10_000_000),
  currency: z.string().min(3).max(3).default('USD'),
});
export type CreateOrderInput = z.infer<typeof CreateOrderSchema>;
