import { prisma } from '../lib/prisma';
import type { CreateOrderInput } from '../schemas/order';
export async function createOrder(input: CreateOrderInput, idempotencyKey?: string) {
  if (idempotencyKey) {
    const existing = await prisma.order.findUnique({ where: { idempotencyKey } });
    if (existing) return existing;
  }
  const order = await prisma.order.create({
    data: { ...input, idempotencyKey },
    select: { id: true, customerEmail: true, amountCents: true, currency: true, status: true, createdAt: true },
  });
  return order;
}
export async function getOrder(id: string) {
  return prisma.order.findUnique({
    where: { id },
    select: { id: true, customerEmail: true, amountCents: true, currency: true, status: true, createdAt: true },
  });
}
