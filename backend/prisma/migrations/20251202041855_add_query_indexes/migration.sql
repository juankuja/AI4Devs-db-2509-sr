-- CreateIndex
CREATE INDEX "Application_positionId_status_idx" ON "Application"("positionId", "status");

-- CreateIndex
CREATE INDEX "Application_candidateId_status_idx" ON "Application"("candidateId", "status");

-- CreateIndex
CREATE INDEX "Education_candidateId_startDate_idx" ON "Education"("candidateId", "startDate");

-- CreateIndex
CREATE INDEX "Interview_employeeId_interviewDate_idx" ON "Interview"("employeeId", "interviewDate");

-- CreateIndex
CREATE INDEX "Position_companyId_status_isVisible_applicationDeadline_idx" ON "Position"("companyId", "status", "isVisible", "applicationDeadline");

-- CreateIndex
CREATE INDEX "Resume_candidateId_uploadDate_idx" ON "Resume"("candidateId", "uploadDate" DESC);

-- CreateIndex
CREATE INDEX "WorkExperience_candidateId_startDate_idx" ON "WorkExperience"("candidateId", "startDate");
