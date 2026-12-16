# PROGRESS

## Modules done
- Module 1 (files delivered; live setup not yet confirmed)

## Current module
Module 1: testing setup

## Next module
Module 2: Login, sessions, logout (includes creating the first admin)

## Migrations applied to live database
- 001_init.sql: NOT CONFIRMED (change to APPLIED after running it)

## Cloudflare setup (update to Yes when done)
- GitHub repo: No
- D1 created: No
- Pages deployed: No
- DB binding: No
- Secrets set: No
- ENCRYPTION_KEY backed up: No
- Access added (production + previews): No
- Cron: not used (by decision)

## Decisions
- Currencies PKR/USD/USDT, stored as minor units; manual exchange rate
- sales.login_given encrypted
- Soft delete; admin-only restore/permanent delete
- No cron worker for now
- Cloudflare Access email code; no TOTP
- replaces_account_id for warranty replacements
- Bindings and secrets set in dashboard (no wrangler.toml)

## Known bugs
- None known
