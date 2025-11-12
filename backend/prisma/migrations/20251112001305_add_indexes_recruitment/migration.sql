-- CreateIndex
CREATE INDEX "application_status_date_idx" ON "application"("status", "application_date");

-- CreateIndex
CREATE INDEX "employee_company_active_idx" ON "employee"("company_id", "is_active");

-- CreateIndex
CREATE INDEX "interview_application_step_idx" ON "interview"("application_id", "interview_step_id");

-- CreateIndex
CREATE INDEX "position_company_status_idx" ON "position"("company_id", "status");
