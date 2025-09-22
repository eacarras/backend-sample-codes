import request from 'supertest';
import app from '../../src/app';
describe('Orders API', () => {
  const token = 'Bearer faketoken.with.roles';
  it('creates an order (idempotent)', async () => {
    const res1 = await request(app).post('/orders')
      .set('Authorization', token).set('Idempotency-Key', 'abc-123')
      .send({ customerEmail: 'e2e@example.com', amountCents: 1999, currency: 'USD' }).expect(201);
    const res2 = await request(app).post('/orders')
      .set('Authorization', token).set('Idempotency-Key', 'abc-123')
      .send({ customerEmail: 'e2e@example.com', amountCents: 1999, currency: 'USD' }).expect(201);
    expect(res1.body.id).toEqual(res2.body.id);
  });
  it('validates input', async () => {
    const res = await request(app).post('/orders')
      .set('Authorization', token).send({ customerEmail: 'nope', amountCents: -1 }).expect(500);
    expect(res.body).toHaveProperty('error');
  });
});
