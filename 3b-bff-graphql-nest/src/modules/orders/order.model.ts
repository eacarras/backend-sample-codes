import { Field, ID, ObjectType } from '@nestjs/graphql';

@ObjectType()
export class Order {
  @Field(() => ID)
  id!: string;

  @Field()
  customerEmail!: string;

  @Field()
  status!: string;

  @Field()
  amountCents!: number;

  @Field()
  createdAt!: Date;
}
