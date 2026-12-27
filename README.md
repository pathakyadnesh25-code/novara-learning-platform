# NOVARA — Independent Knowledge Platform

NOVARA is a reading-first knowledge universe for curious people of all ages. It is a separate product and database from EDUVORA and all exam-preparation projects.

## Stack
- React 18, TypeScript and Vite
- React Router and Lucide icons
- Supabase Auth, Postgres and Row Level Security
- Responsive editorial interface with a distinct indigo / electric-lime identity

## Run the frontend locally
1. Install Node.js 20+.
2. Clone this repository and open its folder.
3. Run `npm install`.
4. Copy `.env.example` to `.env.local`.
5. Add your NOVARA Supabase publishable key to `VITE_SUPABASE_PUBLISHABLE_KEY`. The project URL is already in the template.
6. Run `npm run dev` and open the local URL printed by Vite.

Never commit `.env.local`, private keys, or service-role credentials. The browser app must use only the publishable key. Do not expose a service-role key in frontend code or GitHub.

## Complete the Supabase backend
1. Open the NOVARA Supabase SQL Editor.
2. Run `supabase/migrations/002_safe_backend_completion.sql`. It is designed to finish a partially applied first migration and does not drop tables or delete existing records.
3. Confirm the migration succeeds.
4. In Supabase Authentication, enable the sign-in providers you intend to offer and configure the site URL plus redirect URLs for local and production domains.
5. Create your own account through NOVARA. To enable the editorial Studio for that account, run this SQL from the Supabase SQL Editor after replacing the email:

```sql
update public.profiles
set role = 'admin'
where id = (select id from auth.users where email = 'YOUR-EMAIL@example.com');
```

Only a trusted project owner should grant editor/admin roles. Never expose service-role credentials.

## Routes included
- `/` home and knowledge-domain overview
- `/discover` all knowledge domains
- `/library` published reading library with filtering
- `/search` search results
- `/category/:slug` domain pages
- `/article/:slug` reading view, bookmarks, private notes and progress tracking
- `/paths` curated reading-path concepts
- `/sign-in`, `/create-account`, `/account`
- `/saved`, `/history`
- `/studio` editorial draft creation for authorized editors
- `/about`, `/privacy`, `/terms`

## Deployment
The repository includes a GitHub Actions production-build check and SPA rewrites for common static hosts. Configure the two Vite environment variables in your hosting provider before deploying. The project URL is public configuration; the publishable key is intended for browser use but access must still be secured by RLS.

## Current implementation boundaries
The new frontend and route system are committed. Supabase Auth, published-content reads, bookmarks, private notes, reading progress and draft creation are wired to the schema. The live backend is not considered connected until the migration has run successfully and local/host environment variables are set. Production article writing, moderation workflow, full-text search, analytics, legal policy review and deployment-domain verification remain release tasks.

## Brand
NOVARA is a working brand name. Complete trademark and domain clearance before public commercial launch.
