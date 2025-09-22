import { Injectable } from '@nestjs/common';
import { CreateOrderInput } from './dto/create-order.input';
import { createOrderLoader } from './dataloader';

@Injectable()
export class OrdersService {
  private loader = createOrderLoader();

  async findById(id: string) {
    return this.loader.load(id);
  }

  async create(input: CreateOrderInput) {
    // In real life, persist to DB and enforce idempotency keys
    const id = 'o' + Math.random().toString(36).slice(2, 8);
    const row = { id, customerEmail: input.customerEmail, status: input.status ?? 'PENDING', amountCents: input.amountCents, createdAt: new Date() };
    // naive: prime the loader cache
    (this.loader as any).clear(id).prime(id, row);
    return row;
  }
}
