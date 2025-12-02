-- Current date: 2025-12-02
-- Inserts upcoming interviews for recruiter schedules (late 2025 and early 2026)
BEGIN;

INSERT INTO "Interview" ("applicationId", "interviewStepId", "employeeId", "interviewDate", "result", "score", "notes") VALUES
(
  (SELECT a."id"
   FROM "Application" a
   JOIN "Candidate" c ON c."id" = a."candidateId"
   WHERE c."email" = 'jane.smith@example.com'
     AND a."positionId" = (SELECT "id" FROM "Position" WHERE "title" = 'Senior Backend Engineer')
  ),
  (SELECT s."id"
   FROM "InterviewStep" s
   JOIN "InterviewFlow" f ON f."id" = s."interviewFlowId"
   WHERE f."description" = 'Software Engineering Flow'
     AND s."orderIndex" = 1
  ),
  (SELECT "id" FROM "Employee" WHERE "email" = 'alice.recruiter@acme.com'),
  '2025-12-20',
  NULL,
  NULL,
  'Holiday-season phone screen.'
),
(
  (SELECT a."id"
   FROM "Application" a
   JOIN "Candidate" c ON c."id" = a."candidateId"
   WHERE c."email" = 'john.doe@example.com'
     AND a."positionId" = (SELECT "id" FROM "Position" WHERE "title" = 'Senior Backend Engineer')
  ),
  (SELECT s."id"
   FROM "InterviewStep" s
   JOIN "InterviewFlow" f ON f."id" = s."interviewFlowId"
   WHERE f."description" = 'Software Engineering Flow'
     AND s."orderIndex" = 2
  ),
  (SELECT "id" FROM "Employee" WHERE "email" = 'alice.recruiter@acme.com'),
  '2026-01-10',
  NULL,
  NULL,
  'New-year technical deep dive.'
);

COMMIT;


