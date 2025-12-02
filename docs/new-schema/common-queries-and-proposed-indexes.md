## Common Queries & Proposed Indexes

### 1. Frequently executed queries
- **Fetch candidate profile with supporting documents**  
  Natural language: “Given `candidate.email`, load the candidate plus education, work experience, and the latest resume.”  
  SQL snippet:  
  ```sql
  SELECT c.*, e.*, w.*, r.*
  FROM "Candidate" c
  LEFT JOIN "Education" e ON e."candidateId" = c."id"
  LEFT JOIN "WorkExperience" w ON w."candidateId" = c."id"
  LEFT JOIN "Resume" r ON r."candidateId" = c."id"
  WHERE c."email" = $1
  ORDER BY r."uploadDate" DESC;
  ```

- **List open positions per company (by status/visibility)**  
  Natural language: “For a given company, list all visible, active positions with salary range and deadlines.”  
  SQL snippet:  
  ```sql
  SELECT p.*
  FROM "Position" p
  WHERE p."companyId" = $1
    AND p."status" = 'OPEN'
    AND p."isVisible" = TRUE
  ORDER BY p."applicationDeadline" NULLS LAST;
  ```

- **Find applications awaiting interviews in a specific step**  
  Natural language: “Show all applications that have not completed interview step N in flow M.”  
  SQL snippet:  
  ```sql
  SELECT a.*
  FROM "Application" a
  JOIN "Position" p ON p."id" = a."positionId"
  JOIN "InterviewFlow" f ON f."id" = p."interviewFlowId"
  JOIN "InterviewStep" s ON s."interviewFlowId" = f."id" AND s."orderIndex" = $2
  LEFT JOIN "Interview" i ON i."applicationId" = a."id" AND i."interviewStepId" = s."id"
  WHERE f."id" = $1 AND i."id" IS NULL;
  ```

- **Retrieve interview schedule for a recruiter**  
  Natural language: “List all upcoming interviews for `employeeId` grouped by day/position.”  
  SQL snippet:  
  ```sql
  SELECT i."interviewDate", i."applicationId", a."candidateId", p."title"
  FROM "Interview" i
  JOIN "Application" a ON a."id" = i."applicationId"
  JOIN "Position" p ON p."id" = a."positionId"
  WHERE i."employeeId" = $1
    AND i."interviewDate" >= CURRENT_DATE
  ORDER BY i."interviewDate", p."title";
  ```

- **Search candidates who applied to a given position**  
  Natural language: “For position X, find candidates and their latest application status.”  
  SQL snippet:  
  ```sql
  SELECT c."firstName", c."lastName", a."status", a."applicationDate"
  FROM "Application" a
  JOIN "Candidate" c ON c."id" = a."candidateId"
  WHERE a."positionId" = $1
  ORDER BY a."applicationDate" DESC;
  ```

### 2. Proposed indexes (not yet created)
- **`Candidate(email)`**  
  Already enforced via the existing unique index; vital for user profile lookups. No action needed.

- **`Resume(candidateId, uploadDate DESC)`**  
  Rationale: retrieving latest resumes per candidate requires sorting by `uploadDate`. A composite index accelerates the `ORDER BY uploadDate DESC` pattern when filtering on `candidateId`.

- **`Position(companyId, status, isVisible, applicationDeadline)`**  
  Rationale: dashboards filter by company plus visibility/state; combining these columns reduces scans and supports ordering by deadline.

- **`Application(positionId, status)` and `Application(candidateId, status)` (non-unique)**  
  Rationale: operations often filter applications by position or candidate and current status; indexes on these combinations avoid scanning the entire application table.

- **`Interview(employeeId, interviewDate)`**  
  Rationale: recruiters load upcoming interviews via `employeeId` and date range. This composite index supports range queries and date ordering.

- **`InterviewStep(interviewFlowId, orderIndex)`**  
  Already implemented as a unique constraint; doubles as an index for step sequencing queries.

- **`Interview(applicationId, interviewStepId)`**  
  Existing unique index prevents duplicate step executions and accelerates lookups when verifying if a step has been completed.

- **`Education(candidateId, startDate)` / `WorkExperience(candidateId, startDate)`**  
  Optional but helpful when displaying chronological timelines per candidate.

These indexes are recommendations based on observed query patterns; implement selectively after measuring actual workload characteristics.


