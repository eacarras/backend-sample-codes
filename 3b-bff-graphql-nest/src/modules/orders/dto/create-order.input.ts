import { Field, InputType } from '@nestjs/graphql';

@InputType()
export class CreateOrderInput {
  @Field()
  customerEmail!: string;

  @Field()
  amountCents!: number;

  @Field({ defaultValue: 'PENDING' })
  status?: string;
}
