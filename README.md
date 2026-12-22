# TeamTarabayMais: TarabayMais turnover package

TarabayMais, a corn-farming assistant for Cagayan, handed over to PA-ISD.
Built on 2026-12-22 from commit
`c7e38b3937ba615309d47def530660c3d41c33c7`.

| Folder | What |
| --- | --- |
| `01_Source_Code/` | All source code, with the Docker files and `.env.example`. Its `README.md` is the full guide: installation, configuration, demo logins, troubleshooting. `docs/` in it has the API and database guides. |
| `02_Database/` | Database structure (Prisma schema, migrations, one SQL file) and a demo database copy; see its `README.md` |
| `03_Documentation/` | `System_Technical_Overview.pdf` (architecture, database, workflows, services, limitations) and `System_Turnover_Form.pdf` (the official certification form, signed by hand at the handover) |

## Try it

With Docker installed:

```sh
cd 01_Source_Code
cp .env.example .env    # optional
docker compose up --build
```

Then open <http://localhost:8080>. The demo logins, and how to read the
one-time code, are in `01_Source_Code/README.md`, section 2.

Not included on purpose: `.env` files and other secrets, `node_modules`,
builds, logs, uploads and the git history. Real service keys are not part of
the package; `01_Source_Code/README.md` (section 3) lists what each one turns
on.
