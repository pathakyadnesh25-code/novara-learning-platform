# NOVARA — Independent Learning Platform

NOVARA is a reading-first knowledge and lifelong-learning platform for a broad audience. This repository is fully independent from EDUVORA and any exam-preparation project.

## Stack
- React + TypeScript + Vite
- React Router and Lucide icons
- Supabase client integration scaffold
- PostgreSQL schema and Row Level Security migration

## Local development
1. Install Node.js 20 or newer.
2. Clone this repository.
3. Run `npm install`.
4. Copy `.env.example` to `.env.local`.
5. Add credentials from a **new NOVARA Supabase project**.
6. Run `npm run dev`.

## Database
Run `supabase/migrations/001_initial_schema.sql` only in the new NOVARA Supabase project. Never use EDUVORA credentials or its database.

## Current status
The initial reading-first frontend, route structure, category catalogue and database foundation are committed. Authentication, production content publishing, admin tooling, progress tracking, search indexing, automated tests and deployment still need implementation and verification.

## Brand
NOVARA is a working brand name. Complete trademark and domain clearance before public commercial launch.
