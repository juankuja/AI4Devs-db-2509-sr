## Unified ATS Schema Normalization Report

### 1. Existing Prisma Schema (baseline)
- **Candidate / Education / WorkExperience / Resume**: previously validated in BCNF because every non-trivial functional dependency (FD) is driven by the primary key (`id`) or the declared alternate key (`email`). Each dependent attribute (e.g., `candidateId` in the child tables) references the parent key directly, so there are no partial or transitive dependencies. This structure already satisfies multi-valued information (education history, work history, resumes) without repeating groups.

### 2. Proposed ERD assessment
- The proposed ATS ERD is largely in 3NF but not yet BCNF. `POSITION` embeds `company_description`, which depends on `company_id` rather than the position identifier—this is a transitive FD that violates BCNF. Likewise, interview sequencing implies an FD `(interview_flow_id, order_index) → {name, interview_type_id}`, meaning the determinant is not declared as a superkey. Ensuring BCNF therefore requires moving company-level attributes back to `COMPANY` and declaring composite keys or unique constraints for the sequencing logic.
- Other relations (e.g., `APPLICATION`, `INTERVIEW`) behave as intersection tables between existing keys but need explicit mention of candidate keys such as `(candidate_id, position_id)` to avoid duplicate business records.

### 3. BCNF design decisions in the unified ERD
- **Company**: retains `id`, `name`, and now owns `companyDescription` plus `contactInfo`. Because both attributes depend solely on the company, relocating them removes the FD that previously violated BCNF inside `Position`.
- **Employee**: inherits `companyId`, identity, contact fields, and status. Declaring `email` unique ensures any FD (email → employee) uses a candidate key, preserving BCNF.
- **InterviewFlow / InterviewStep / InterviewType**: the ERD requires `InterviewFlow` as the parent of ordered `InterviewStep` rows, while types remain reusable. BCNF is met by enforcing the primary key on `InterviewStep.id` and a uniqueness constraint on `(interviewFlowId, orderIndex)`, which reflects the business rule that a flow cannot contain two steps in the same slot.
- **Position**: now strictly position-scoped content (title, salary ranges, location, etc.). All attributes depend on `id` alone, so once company-specific fields are removed the table conforms to BCNF.
- **Application**: includes `id`, but BCNF also demands the natural key `(candidateId, positionId)` because one candidate should submit at most one application per position. Declaring that composite key (as a unique constraint) ensures every determinant is a superkey.
- **Interview**: uses `id` as surrogate PK and references `applicationId`, `interviewStepId`, and `employeeId`. Because no non-key attribute determines another (scores, notes, result depend on the interview instance), BCNF remains satisfied.
- **Candidate-centric tables** (Education, WorkExperience, Resume): unchanged from the Prisma baseline; still BCNF-compliant and now linked to the broader ATS flow via `Application`.

### 4. Relationship and constraint summary
- **Candidate ↔ Application**: `Application` references both `candidateId` and `positionId`, with a composite uniqueness constraint to prevent duplicate submissions.
- **Company ↔ Position / Employee**: company attributes live exclusively in `Company`, removing redundant storage and reinforcing BCNF.
- **InterviewFlow hierarchy**: `InterviewFlow` contains many `InterviewStep` records; `InterviewStep` rows are further typed by `InterviewType`. The unique `(interviewFlowId, orderIndex)` determinant retains BCNF while preserving ordered pipelines.
- **Interview scheduling**: each `Interview` references the relevant `Application`, the `InterviewStep` instance being executed, and the `Employee` conducting it. This separation prevents cross-relational dependencies such as “step determines interviewer.”
- **Candidate supporting data**: `Education`, `WorkExperience`, and `Resume` remain one-to-many extensions of `Candidate`, ensuring ATS reviewers can view detailed profiles without embedding repeating groups inside `Candidate`.

### 5. Outcome
- The unified Mermaid ERD saved in `docs/new-schema/new-proposed-erd.mmd` merges the legacy Prisma structures with the ATS operational entities, applies the BCNF-driven adjustments (attribute relocation and required uniqueness constraints), and documents every FK relationship explicitly. Implementing this ERD in Prisma will allow multi-position operations while preserving the normalization guarantees already present in the existing schema.

### 6. FNBC uniqueness requirements
- **Candidate**: `id` is the surrogate PK; `email` must remain unique to keep `email → candidate` as a superkey FD.
- **Education / WorkExperience / Resume**: `id` primary keys already determine their rows; optional business uniqueness (e.g., `(candidateId, institution, title, startDate)` for Education) should be enforced only if the ATS later requires it.
- **Company**: `id` is the PK; if companies are ingested from a third-party source, add a unique constraint on that external identifier so its determinant is also a superkey.
- **Employee**: enforce uniqueness on both `id` (PK) and `email` to prevent `email → {name, role, companyId}` from violating BCNF.
- **InterviewFlow**: PK `id` suffices; if business logic ties flows to titles, add a unique constraint on `(companyId, description)` once that attribute exists.
- **InterviewStep**: declare `id` as PK and add a unique constraint on `(interviewFlowId, orderIndex)` so the determinant for step ordering is a superkey.
- **InterviewType**: PK `id`; optionally enforce unique `name` if types must be referenced by name without ambiguity.
- **Position**: PK `id`; if requisition codes exist, treat them as alternate keys so that `code → Position` uses a superkey.
- **Application**: PK `id` plus a unique constraint on `(candidateId, positionId)` (and optionally `(candidateId, positionId, status)` when historical duplicates are allowed) to keep candidate-position submissions in BCNF.
- **Interview**: PK `id`; optionally enforce uniqueness on `(applicationId, interviewStepId)` to ensure a step only runs once per application unless repeats are part of the flow.
