import { Args, ID, Mutation, Query, Resolver } from '@nestjs/graphql';
import { Order } from './order.model';
import { OrdersService } from './orders.service';
import { CreateOrderInput } from './dto/create-order.input';

@Resolver(() => Order)
export class OrdersResolver {
  constructor(private readonly svc: OrdersService) {}

  @Query(() => Order, { nullable: true })
  async order(@Args('id', { type: () => ID }) id: string) {
    return this.svc.findById(id);
  }

  @Mutation(() => Order)
  async createOrder(@Args('input') input: CreateOrderInput) {
    return this.svc.create(input);
  }
}
