import DataLoader from 'dataloader';

type OrderRow = {
  id: string; customerEmail: string; status: string; amountCents: number; createdAt: Date;
};

// Simulated repository
const MOCK_DB: Record<string, OrderRow> = {
  'o1': { id: 'o1', customerEmail: 'alice@example.com', status: 'PAID', amountCents: 2998, createdAt: new Date('2025-09-05T11:05:00Z') },
  'o2': { id: 'o2', customerEmail: 'alice@example.com', status: 'PENDING', amountCents: 1499, createdAt: new Date('2025-09-15T15:00:00Z') },
};

export function createOrderLoader() {
  return new DataLoader<string, OrderRow | null>(async (ids) => {
    // In real code, fetch via SQL/Prisma and preserve order
    return ids.map(id => MOCK_DB[id] ?? null);
  });
}
