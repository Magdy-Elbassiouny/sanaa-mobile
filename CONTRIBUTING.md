# Contributing to SANAA Mobile

## Branches

- `main`: stable, demo-ready. Only updated through pull requests.
- `develop`: optional integration branch for ongoing work.
- Work branches:
  - `feature/<short-name>` for new functionality (e.g. `feature/qr-scanner`)
  - `fix/<short-name>` for bug fixes (e.g. `fix/negative-stock`)
  - `docs/<short-name>` for documentation-only changes

## Commit messages

Follow the style already used in this repository (Conventional Commits):

```
feat(scope): add something new
fix(scope): correct a bug
docs: update documentation
test: add or update tests
chore: tooling, dependencies, config
```

Examples from the history: `feat(prefs): persist theme mode and locale with shared_preferences`, `fix(data): replace fixed seed data with realistic Damietta dataset and enforce foreign keys`.

Keep the subject line under ~72 characters and written in the imperative ("add", not "added").

## Pull requests

1. Open PRs into **`main`**. (`develop` can be used to batch work before merging into `main`.)
2. Before opening a PR, run and make sure both pass:
   ```bash
   flutter analyze
   flutter test
   ```
3. Describe what changed and how you tested it. Add screenshots for UI changes (light and dark, Arabic and English).
4. If you change an entity, enum or repository method, update [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md) in the same PR.
5. If you change the SQLite schema, bump the schema version and add an `onUpgrade` step. Never edit an existing migration.

## Never commit

Keystores (`*.jks`, `*.keystore`), `key.properties`, `local.properties`, `.env*` files, local database files (`*.db`, `*.sqlite`), API keys or tokens. These are covered by `.gitignore`. If you commit one by mistake, tell the team immediately: removing it from history is required.
