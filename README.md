# 🏗️ BuildTrack – Construction Contractor Management Portal

A web portal for small and mid-size construction contractors to manage sites, workers, vehicles/machinery, expenses, billing and profit — replacing diaries, calls and WhatsApp.

## Modules
1. Site Management
2. Worker Management (attendance, advances, wages, wage slips)
3. Vehicle & Machinery Management (documents, expiry reminders)
4. Vehicle Usage & Income (trips / engine hours)
5. Expense Tracking (diesel, repairs, parts, tyres, site expenses with bill photos)
6. Maintenance (service by km / engine hours)
7. Billing & Payments (invoices, client ledger)
8. Reports (site/vehicle P&L, labour cost, fuel efficiency)

## Repository layout
```
BuildTrack/
├── backend/
│   ├── BuildTrack.slnx
│   └── BuildTrack.API/        ASP.NET Core (.NET 10) Web API
│       ├── Controllers/       thin HTTP endpoints
│       ├── Repositories/      I*Repository + implementation (EF Core -> stored procedures)
│       ├── Services/          token, file storage, PDF, etc.
│       ├── Models/Requests|Responses/
│       ├── Data/              BuildTrackDbContext
│       ├── Middleware/        error handling, Swagger basic auth
│       ├── Configuration/     strongly typed settings
│       └── Helpers/
├── BuildTrackDB/              SQL Server scripts (Tables, Procedures, Functions, SampleData, Scripts)
├── BuildTrack/                .sqlproj (database project)
├── DOCS/
├── docker-compose.yml
└── .github/workflows/deploy.yml
```

## Run locally
```bash
cd backend/BuildTrack.API
cp appsettings.json.example appsettings.json
cp appsettings.Development.json.example appsettings.Development.json   # edit connection string
dotnet run            # http://localhost:5040  ·  Swagger at /swagger  ·  health at /api/health
```

## Deployment
Push to `main` → GitHub Actions builds the API image to GHCR and deploys via `docker-compose.yml`
(set `SERVER_HOST`, `SERVER_USER`, `SERVER_SSH_KEY`, `SERVER_DEPLOY_PATH` secrets; copy `.env.example` to `.env` on the server).
