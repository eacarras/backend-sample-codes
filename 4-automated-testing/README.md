# 4) Automated Testing – Strategy & Examples

- Unit vs Integration vs Contract tests.
- Example Jest + Supertest tests live in `../1-backend-api-node/tests`.
- Sample CI workflow (GitHub Actions):
```yaml
name: ci
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version: '20' }
      - run: npm ci
      - run: npm test
```
