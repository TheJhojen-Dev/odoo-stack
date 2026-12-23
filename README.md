# Odoo 18 Stack - Testing Environment

Lightweight stack to quickly launch Odoo 18 in lab and testing environments (for example, Killercoda or similar). Not intended for production.

## What it includes

- **nginx:alpine** as reverse proxy on port 80.
- **odoo:18.0** as main application.
- **postgres:18-alpine** as database.
- Persistent volumes for Odoo and Postgres data.
- `addons/` folder for mounting external modules as independent Git repositories.

## How to launch the stack

1. Clone this repository.
2. Run the setup script:

```bash
./setup.sh
```

3. The script will ask for addon repository URLs to clone into `addons/`. Leave blank if you don't want to clone any yet.
4. When finished, access Odoo at `http://localhost:8069` (or the port exposed by your lab environment).
5. Create the database from the Odoo web interface.

## How to add modules

Each module is cloned as an independent Git repository inside `addons/`. This allows:

- Keeping separate history for each module.
- Not uploading personal or private code to the main repository.
- Adding or removing modules without affecting the rest of the stack.

In `setup.sh`, you will be prompted for the repo URL and it will be automatically cloned into `addons/`.

## Environment variables

This stack does not use a `.env` file. Database credentials are defined directly in `docker-compose.yml`:

- User: `odoo`
- Password: `odoo`
- Database: `odoo`

## Security warning

**Do not upload private code, enterprise modules, or confidential information to this repository or to public lab platforms like Killercoda.**

- Lab environments are temporary and shared. Anything you upload may be accessible to other users.
- This stack is intended to experiment with Odoo and test public or non-sensitive own modules.
- For enterprise modules or private code, use your own machine or private server.

## Folder structure

```
odoo-stack/
├── addons/           # External modules (content ignored in Git, only .gitkeep is uploaded)
├── config/           # odoo.conf local (not uploaded to the repository by .gitignore)
├── nginx/            # nginx configuration
├── docker-compose.yml
├── setup.sh
├── .gitignore
└── README.md
```

## Requirements

- Docker and Docker Compose (or the `docker compose` plugin).
- Git for cloning external addons.
