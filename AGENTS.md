# AGENTS.md – Project Rules (Concise)

## Core Commands
- `dotnet restore` – restore NuGet packages.
- `dotnet build -c Release` – compile the solution.
- `dotnet run --project LavaFacil.Web` – start the web API (exposes REST + GraphQL).
- `dotnet ef database update` – apply EF Core migrations.
- `dotnet test` – run unit/integration tests (if present).
- `git commit` + `git push` – after every finished change, always commit **and** push to `origin/Ramses` (rama de trabajo); luego promover a `dev` y a `main`.

## Style & Architecture
- **Arquitectura real:** SPA estática (`wwwroot/`) → minimal API (`*Routes.cs`) → `Database.Call(proc)` → procedimientos almacenados. No hay controllers, services ni repositories: no los introduzcas sin necesidad.
- **La lógica de negocio vive en SQL Server** (`app_*`); la autorización se valida dentro de cada SP (`app_Autorizar`, `app_ExigirAdministrador`). El código C# es passthrough delgado.
- **Contratos tipados** solo donde la interfaz los consume (ej. `ReporteDtos.cs`); respeta los nombres de columna con `JsonPropertyName`.
- Use **Dependency Injection** for all services.
- All configuration via **IOptions** bound to `appsettings.*.json` and environment variables.
- Write **async** code for I/O operations.
- Prefix private fields with `_` and use PascalCase for public members.

## Context Reading Policy
- **Read only files that are directly relevant** to the task (e.g., `Program.cs`, route files, DB models).
- Avoid loading large generated folders (`bin/`, `obj/`, `wwwroot/` assets) unless required.
- Keep token usage low – summarize large files instead of full dump.

## Build & Test Workflow
1. **Setup** – ensure `.env` present; run `dotnet restore`.
2. **Build** – `dotnet build -c Release`.
3. **Migrate** – `dotnet ef database update`.
4. **Run** – `dotnet run --project LavaFacil.Web`.
5. **Verify** – open `http://localhost:5000` and test endpoints.
6. **Test** – `dotnet test` (optional).

## Git Branching Workflow
- **`Ramses`** (trabajo): todo cambio se commitea y se pushea a `origin/Ramses`.
- **`dev`** (integración): `git push origin Ramses:dev` o `git checkout dev && git merge --no-ff Ramses && git push origin dev`.
- **`main`** (entrega): solo si compila y las pruebas pasan → `git checkout main && git pull origin main && git merge --no-ff dev && git push origin main`.
- `main` nunca recibe commits directos de trabajo; siempre entra por merge desde `dev`.
- No hay script de promoción: se usan los comandos de arriba.

## Security Checklist (run before committing)
- [ ] No secrets in source (`.env`, `secrets.json` are .gitignore).
- [ ] Controllers protected with `[Authorize]` where needed.
- [ ] Input sanitization for email bodies.
- [ ] Rate‑limit email sending (`LimitesCorreo`).

## Context‑Clear Protocol
- After completing a feature/task, **run `/clear`** (or issue the clear command) to reset the conversation context and avoid re‑reading historic files.
- Respond *concisely*: no salutations, no redundant introductions, only the requested information.
- When proposing changes, output **only diffs** or the specific block to edit; never dump whole files.
- Limit reading to the exact files mentioned in the task description.

---
*Keep this file < 100 lines.*