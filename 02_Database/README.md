# Database

PostgreSQL with the pgvector extension, managed by Prisma.

**These are generated copies, to read or to restore from.** The source of truth
is `01_Source_Code/backend/prisma/`. Make every change there, not here.

**On a live database, run only `npx prisma migrate deploy`** (or
`npm run db:migrate:deploy`, the same command). **Never run
`prisma migrate dev` or `prisma db push` against it:** they can drop tables,
columns and data. Use `migrate dev` only on a local, throwaway database, to
write a new migration.

| File | What |
| --- | --- |
| `schema.prisma` | The structure as Prisma models: 16 tables, 9 enums |
| `migrations/` | 20 migrations, `20260909152333_init` to `20261220120000_add_idempotency_key_to_activities_and_reports`, applied in order |
| `schema.sql` | The same migrations in one SQL file, to read or to load without Node.js |
| `tarabaymais_demo.sql` | A full copy (structure, Prisma history and fictional demo data) of a fresh database after the migrations and `npm run demo:seed` |

## Recreating the database

**Recommended: with Prisma.** From `01_Source_Code/backend/`, with
`DATABASE_URL` set to an empty database:

```sh
npm ci
npm run db:migrate:deploy
```

The Docker demo does this by itself (`docker compose up --build` in
`01_Source_Code/`), and loads the demo data too.

**Without Node.js:** run `schema.sql` with `psql` on an empty database. To
use Prisma on that database later, first mark every migration as applied, in
order: `npx prisma migrate resolve --applied <migration folder name>`.

**With the demo data:** `tarabaymais_demo.sql` restores a complete demo
database, Prisma history included:

```sh
createdb tarabaymais_demo
psql -d tarabaymais_demo -f tarabaymais_demo.sql
```

It was made with `pg_dump` 17.12 (plain format, no owners or grants), so it
needs PostgreSQL 17 or newer with pgvector, and `psql` 17.6 or newer. All
names and phone numbers in it are fictional.

## Before changing the live database

1. Back it up (`01_Source_Code/docs/Database.md`, section 5).
2. Read "Production database drift (M7)" in the System Technical Overview,
   section 10. The team's production database differs from `schema.prisma` in
   harmless ways, and a new migration has to allow for that.
3. Test the migration on a copy, then apply it with
   `npx prisma migrate deploy`.
