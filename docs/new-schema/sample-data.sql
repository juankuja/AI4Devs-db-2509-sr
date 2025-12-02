BEGIN;

INSERT INTO "Candidate" ("firstName", "lastName", "email", "phone", "address") VALUES
  ('John', 'Doe', 'john.doe@example.com', '555-0101', '123 Main St, Springfield'),
  ('Jane', 'Smith', 'jane.smith@example.com', '555-0202', '987 Oak Ave, Metropolis');

INSERT INTO "Education" ("institution", "title", "startDate", "endDate", "candidateId") VALUES
  ('MIT', 'BSc Computer Science', '2015-09-01 00:00:00', '2019-06-01 00:00:00', (SELECT "id" FROM "Candidate" WHERE "email" = 'john.doe@example.com')),
  ('Stanford', 'MBA', '2016-09-01 00:00:00', '2018-06-01 00:00:00', (SELECT "id" FROM "Candidate" WHERE "email" = 'jane.smith@example.com'));

INSERT INTO "WorkExperience" ("company", "position", "description", "startDate", "endDate", "candidateId") VALUES
  ('TechCorp', 'Backend Engineer', 'Worked on API platform', '2019-07-01 00:00:00', '2023-02-01 00:00:00', (SELECT "id" FROM "Candidate" WHERE "email" = 'john.doe@example.com')),
  ('InnovateX', 'Product Manager', 'Lead product strategy', '2018-07-01 00:00:00', NULL, (SELECT "id" FROM "Candidate" WHERE "email" = 'jane.smith@example.com'));

INSERT INTO "Resume" ("filePath", "fileType", "uploadDate", "candidateId") VALUES
  ('/resumes/john-doe.pdf', 'PDF', '2024-10-01 10:30:00', (SELECT "id" FROM "Candidate" WHERE "email" = 'john.doe@example.com')),
  ('/resumes/jane-smith.pdf', 'PDF', '2024-10-05 08:20:00', (SELECT "id" FROM "Candidate" WHERE "email" = 'jane.smith@example.com'));

INSERT INTO "Company" ("name", "companyDescription", "contactInfo") VALUES
  ('Acme Corp', 'Enterprise software vendor', 'talent@acme.com'),
  ('Globex Inc', 'Global logistics platform', 'careers@globex.com');

INSERT INTO "Employee" ("companyId", "name", "email", "role", "isActive") VALUES
  ((SELECT "id" FROM "Company" WHERE "name" = 'Acme Corp'), 'Alice Recruiter', 'alice.recruiter@acme.com', 'Recruiter', TRUE),
  ((SELECT "id" FROM "Company" WHERE "name" = 'Globex Inc'), 'Bob Interviewer', 'bob.interviewer@globex.com', 'Engineering Manager', TRUE);

INSERT INTO "InterviewFlow" ("description") VALUES
  ('Software Engineering Flow'),
  ('Product Leadership Flow');

INSERT INTO "InterviewType" ("name", "description") VALUES
  ('Phone Screen', '30-minute phone interview'),
  ('Technical Interview', 'Deep technical dive'),
  ('Hiring Manager', 'Manager conversation');

INSERT INTO "InterviewStep" ("interviewFlowId", "interviewTypeId", "name", "orderIndex") VALUES
  ((SELECT "id" FROM "InterviewFlow" WHERE "description" = 'Software Engineering Flow'), (SELECT "id" FROM "InterviewType" WHERE "name" = 'Phone Screen'), 'Screening Call', 1),
  ((SELECT "id" FROM "InterviewFlow" WHERE "description" = 'Software Engineering Flow'), (SELECT "id" FROM "InterviewType" WHERE "name" = 'Technical Interview'), 'Technical Deep Dive', 2),
  ((SELECT "id" FROM "InterviewFlow" WHERE "description" = 'Product Leadership Flow'), (SELECT "id" FROM "InterviewType" WHERE "name" = 'Hiring Manager'), 'Leadership Conversation', 1),
  ((SELECT "id" FROM "InterviewFlow" WHERE "description" = 'Product Leadership Flow'), (SELECT "id" FROM "InterviewType" WHERE "name" = 'Technical Interview'), 'Case Review', 2);

INSERT INTO "Position" ("companyId", "interviewFlowId", "title", "description", "status", "isVisible", "location", "jobDescription", "requirements", "responsibilities", "salaryMin", "salaryMax", "employmentType", "benefits", "applicationDeadline", "contactInfo") VALUES
  (
    (SELECT "id" FROM "Company" WHERE "name" = 'Acme Corp'),
    (SELECT "id" FROM "InterviewFlow" WHERE "description" = 'Software Engineering Flow'),
    'Senior Backend Engineer',
    'Help design and build scalable services.',
    'OPEN',
    TRUE,
    'Remote - US',
    'Own service design and implementation.',
    '7+ years backend experience, Node/TS expertise.',
    'Lead a small team, mentor engineers.',
    90000.00,
    130000.00,
    'Full-time',
    'Medical, 401k, remote stipend.',
    '2025-01-31',
    'jobs@acme.com'
  ),
  (
    (SELECT "id" FROM "Company" WHERE "name" = 'Globex Inc'),
    (SELECT "id" FROM "InterviewFlow" WHERE "description" = 'Product Leadership Flow'),
    'Product Lead',
    'Drive roadmap for logistics platform.',
    'OPEN',
    TRUE,
    'New York, NY',
    'Define product strategy and OKRs.',
    '5+ years product leadership, logistics domain nice-to-have.',
    'Coordinate cross-functional squads.',
    110000.00,
    150000.00,
    'Full-time',
    'Bonus, equity, commuter benefits.',
    '2025-02-15',
    'jobs@globex.com'
  );

INSERT INTO "Application" ("positionId", "candidateId", "applicationDate", "status", "notes") VALUES
  (
    (SELECT "id" FROM "Position" WHERE "title" = 'Senior Backend Engineer'),
    (SELECT "id" FROM "Candidate" WHERE "email" = 'john.doe@example.com'),
    '2024-11-01',
    'IN_REVIEW',
    'Awaiting technical interview scheduling.'
  ),
  (
    (SELECT "id" FROM "Position" WHERE "title" = 'Senior Backend Engineer'),
    (SELECT "id" FROM "Candidate" WHERE "email" = 'jane.smith@example.com'),
    '2024-11-02',
    'SCREENING',
    'Phone screening scheduled.'
  ),
  (
    (SELECT "id" FROM "Position" WHERE "title" = 'Product Lead'),
    (SELECT "id" FROM "Candidate" WHERE "email" = 'jane.smith@example.com'),
    '2024-11-05',
    'IN_PROCESS',
    'Pending leadership interview.'
  );

INSERT INTO "Interview" ("applicationId", "interviewStepId", "employeeId", "interviewDate", "result", "score", "notes") VALUES
  (
    (SELECT a."id" FROM "Application" a JOIN "Candidate" c ON c."id" = a."candidateId" WHERE c."email" = 'john.doe@example.com' AND a."positionId" = (SELECT "id" FROM "Position" WHERE "title" = 'Senior Backend Engineer')),
    (SELECT s."id" FROM "InterviewStep" s JOIN "InterviewFlow" f ON f."id" = s."interviewFlowId" WHERE f."description" = 'Software Engineering Flow' AND s."orderIndex" = 1),
    (SELECT "id" FROM "Employee" WHERE "email" = 'alice.recruiter@acme.com'),
    '2024-11-03',
    'PASSED',
    4,
    'Great communication.'
  ),
  (
    (SELECT a."id" FROM "Application" a JOIN "Candidate" c ON c."id" = a."candidateId" WHERE c."email" = 'jane.smith@example.com' AND a."positionId" = (SELECT "id" FROM "Position" WHERE "title" = 'Product Lead')),
    (SELECT s."id" FROM "InterviewStep" s JOIN "InterviewFlow" f ON f."id" = s."interviewFlowId" WHERE f."description" = 'Product Leadership Flow' AND s."orderIndex" = 1),
    (SELECT "id" FROM "Employee" WHERE "email" = 'bob.interviewer@globex.com'),
    '2024-11-10',
    NULL,
    NULL,
    'Upcoming leadership conversation.'
  );

COMMIT;


