# AgentStack backend

Rails API for AgentStack — accounts, projects, and logs. The Vue app and SDK talk to this.

## Local setup

You'll need Ruby 3.4+, PostgreSQL (we use Supabase), and optionally Redis for async log ingest.

```bash
bundle install
cp .env.example .env   # then fill in your values
bin/rails db:migrate
bin/rails server
```

API runs at `http://127.0.0.1:3000`.

If you're using Redis for ingest, run the job worker in another terminal:

```bash
bin/jobs
```

Without Redis, logs still work — they just get written straight to the database on each request.

## What lives where

- `config/routes.rb` — API map
- `app/controllers/` — account, projects, logs
- `app/models/` — Account, Project, Log
- `app/jobs/` — drains the Redis ingest queue when enabled

API docs for agents are on the frontend at `/docs`, or use the SDK.
