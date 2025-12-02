# LTI Platform Architecture

## 1. System Overview
- **Goal**: Capture recruiter workflows for creating candidates, attaching CVs, and persisting structured profile data for later ATS processing.
- **Top-level structure**: Monorepo with `backend/` (Express + Prisma + PostgreSQL), `frontend/` (React + Bootstrap), and infrastructure helpers (root `docker-compose.yml` for Postgres).
- **Integration style**: Frontend communicates with backend over HTTP (`/candidates`, `/upload`) using JSON/Multipart. Backend persists via Prisma ORM to PostgreSQL.

```
React SPA (Browser) ──HTTP──> Express API ──Prisma──> PostgreSQL
                             │
                             └─Multer uploads─> filesystem (../uploads)
```

## 2. Backend Architecture

### 2.1 Layering
- **Presentation (`src/presentation`)**: Express controllers (e.g., `candidateController.ts`) translate HTTP payloads to service calls and format HTTP responses.
- **Application (`src/application`)**: Stateless services such as `candidateService.ts` orchestrate validation (`validator.ts`), domain model instantiation, and persistence. A separate `fileUploadService.ts` isolates Multer configuration/rules.
- **Domain (`src/domain/models`)**: Thin Active Record–style wrappers (`Candidate`, `Education`, `WorkExperience`, `Resume`) encapsulate Prisma persistence logic and relationships, keeping Prisma queries centralized.
- **Infrastructure glue (`src/index.ts`, `routes/`)**: Bootstraps Express, injects a process-wide Prisma client via middleware, configures JSON parsing, CORS, routing, error logging, and port binding (`3010`).

### 2.2 Request Lifecycle
1. `POST /candidates` enters `candidateRoutes.ts`, which proxies to `addCandidate` (re-exported from the controller).
2. `candidateController` delegates to `candidateService.addCandidate`, isolating business validation from HTTP concerns.
3. `candidateService`
   - Validates input via `validateCandidateData` (length, regex, nesting).
   - Creates aggregate root `Candidate`, persists via `Candidate.save()`, then iterates through nested `Education`, `WorkExperience`, `Resume` models to persist child records (ensuring foreign keys are set).
   - Handles Prisma constraint errors (`P2002` for duplicate email) and propagates meaningful messages upward.
4. Controller formats success (`201` + payload) or maps thrown errors to `400/500`.

### 2.3 Validation & Business Rules
- Names must match `NAME_REGEX` and be 2–100 chars; emails must match RFC-lean regex; phone numbers restricted to Spanish formats (`^(6|7|9)\d{8}$`).
- Education/work entries enforce max lengths, ISO date strings (`YYYY-MM-DD`), and optional end dates.
- Address capped at 100 chars; CV payload must include `filePath` and `fileType`.
- File uploads use Multer disk storage with a timestamped filename, size capped at 10 MB, and MIME whitelist `application/pdf` & `application/vnd.openxmlformats-officedocument.wordprocessingml.document`. Invalid MIME returns `400`.

### 2.4 Error Handling
- Global Express error handler logs stack traces and returns plain-text `500`.
- Service layer normalizes Prisma errors (duplicate email, missing records) into human-readable messages.
- Frontend expects `400` for validation failures and `500` for server issues, surfacing translated alerts.

## 3. Data Model

| Entity | Key Fields | Relationships/Notes |
| --- | --- | --- |
| `Candidate` | `firstName`, `lastName`, `email` (unique), optional `phone`, `address` | Owns `Education[]`, `WorkExperience[]`, `Resume[]`. Autoincrement `id`. |
| `Education` | `institution`, `title`, `startDate`, `endDate?` | `candidateId` FK → `Candidate`. At least institution/title required. |
| `WorkExperience` | `company`, `position`, `description?`, `startDate`, `endDate?` | `candidateId` FK. Description limited to 200 chars. |
| `Resume` | `filePath`, `fileType`, `uploadDate`, `candidateId` | Immutable once stored; `uploadDate` set server-side. |

Prisma enforces referential integrity; cascade operations are orchestrated manually in services when adding aggregates.

## 4. Frontend Architecture
- **Framework**: React (CRA scaffold) with React Router for routing and React Bootstrap for UI.
- **Composition**:
  - `App.js` defines routes: `/` → `RecruiterDashboard`, `/add-candidate` → `AddCandidateForm`.
  - `RecruiterDashboard` is a lightweight navigation hub showing LTI branding and action cards.
  - `AddCandidateForm` manages nested form state (candidate + dynamic education/work arrays + CV metadata) using `useState`. Handles dynamic section additions/removals, date inputs via `react-datepicker`, and form submission via `fetch`.
  - `FileUploader` encapsulates file selection and upload, calling backend `/upload` and returning `filePath`/`fileType`.
  - `services/candidateService.js` provides axios helpers (`uploadCV`, `sendCandidateData`); UI currently uses `fetch` directly but services exist for reuse/testing.
- **State & Validation**: Minimal client-side validation (HTML `required`, not mirroring backend regex) keeps rules centralized server-side.

## 5. Key Flows

### Candidate Creation
1. Recruiter visits `/add-candidate`, fills personal info, adds variable educations/work experiences, uploads CV (optional but validated server-side).
2. File uploader posts multipart data; backend stores file on disk and returns metadata consumed by the form state.
3. When submitting, the form normalizes dates to `YYYY-MM-DD`, includes CV metadata, and POSTs JSON to `/candidates`.
4. Backend validates, persists aggregate graph, and returns `201`. UI surfaces success/error alerts.

### CV Upload
1. `FileUploader` triggers `upload.single('file')`.
2. Multer writes to `../uploads/` with timestamp prefix.
3. Backend responds with `filePath` (relative path) and MIME `fileType`.
4. Form stores metadata for later association during candidate creation.

## 6. Infrastructure & Environment
- `docker-compose.yml` spins up Postgres with env-driven credentials, exposing `${DB_PORT}`. Prisma uses `DATABASE_URL` (loaded via `dotenv`) to connect.
- `backend/src/index.ts` mounts CORS for `http://localhost:3000` (frontend dev server) and listens on `3010`.
- Prisma client is injected into every request (`req.prisma`) for flexibility, though domain models currently instantiate their own clients (potential future consolidation).

## 7. Testing & Quality
- Unit tests exist for services and controllers (e.g., `candidateService.test.ts`, `validator.test.ts`, `candidateController.test.ts`), validating business rules without hitting real infrastructure.
- Frontend currently lacks automated tests; emphasis is on manual verification through the form.

## 8. Extension Guidelines
- Keep validation logic centralized in `application/validator.ts`; frontend should avoid duplicating complex rules beyond basic UX assistance.
- When adding new aggregate data, extend Prisma schema, regenerate the client, and augment domain models + service orchestration to maintain the one-stop `addCandidate` flow.
- Prefer reusing `services/` wrappers for HTTP interactions to keep networking logic consistent (consider aligning UI to use axios helpers).
- Maintain MIME and size constraints in `fileUploadService` to prevent storage misuse; if moving to object storage, encapsulate logic behind the same service boundary.

This document provides the reference baseline for continuing the ATS build-out (new dashboards, search, scoring, integrations) while preserving existing layering, validation rules, and data integrity guarantees.


