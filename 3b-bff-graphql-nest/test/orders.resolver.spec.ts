import 'reflect-metadata';
import { Test } from '@nestjs/testing';
import { OrdersResolver } from '../src/modules/orders/orders.resolver';
import { OrdersService } from '../src/modules/orders/orders.service';

describe('OrdersResolver', () => {
  it('creates and fetches an order', async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [OrdersResolver, OrdersService],
    }).compile();
    const resolver = moduleRef.get(OrdersResolver);
    const created = await resolver.createOrder({ customerEmail: 'test@example.com', amountCents: 5000 });
    expect(created.id).toBeDefined();
    const found = await resolver.order(created.id);
    expect(found?.id).toEqual(created.id);
  });
});
