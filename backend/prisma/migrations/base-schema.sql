generator client {
  provider      = "prisma-client-js"
  binaryTargets = ["native", "debian-openssl-3.0.x"]
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model Candidate {
  id              Int               @id @default(autoincrement())
  firstName       String            @db.VarChar(100)
  lastName        String            @db.VarChar(100)
  email           String            @unique @db.VarChar(255)
  phone           String?           @db.VarChar(15)
  address         String?           @db.VarChar(100)
  educations      Education[]
  workExperiences WorkExperience[]
  resumes         Resume[]
  applications    Application[]

  @@map("candidate")
  @@index([lastName, firstName], map: "candidate_name_idx")
}

model Education {
  id          Int       @id @default(autoincrement())
  institution String    @db.VarChar(100)
  title       String    @db.VarChar(250)
  startDate   DateTime
  endDate     DateTime?
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id], onDelete: Cascade)

  @@map("education")
}

model WorkExperience {
  id          Int       @id @default(autoincrement())
  company     String    @db.VarChar(100)
  position    String    @db.VarChar(100)
  description String?   @db.VarChar(200)
  startDate   DateTime
  endDate     DateTime?
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id], onDelete: Cascade)

  @@map("work_experience")
}

model Resume {
  id          Int       @id @default(autoincrement())
  filePath    String    @db.VarChar(500)
  fileType    String    @db.VarChar(50)
  uploadDate  DateTime
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id], onDelete: Cascade)

  @@map("resume")
}

model Company {
  id        Int        @id @default(autoincrement())
  name      String     @db.VarChar(255)
  employees Employee[]
  positions Position[]
  createdAt DateTime   @default(now()) @map("created_at")
  updatedAt DateTime   @default(now()) @updatedAt @map("updated_at")

  @@map("company")
  @@index([name], map: "company_name_idx")
}

model Employee {
  id        Int       @id @default(autoincrement())
  companyId Int       @map("company_id")
  name      String    @db.VarChar(255)
  email     String    @db.VarChar(255)
  role      String    @db.VarChar(100)
  isActive  Boolean   @default(true) @map("is_active")
  createdAt DateTime  @default(now()) @map("created_at")
  updatedAt DateTime  @default(now()) @updatedAt @map("updated_at")
  company   Company   @relation(fields: [companyId], references: [id], onDelete: Cascade)
  interviews Interview[]

  @@map("employee")
  @@unique([email], map: "employee_email_key")
  @@index([companyId], map: "employee_company_id_idx")
  @@index([companyId, isActive], map: "employee_company_active_idx")
}

model InterviewFlow {
  id          Int             @id @default(autoincrement())
  description String          @db.Text
  createdAt   DateTime        @default(now()) @map("created_at")
  updatedAt   DateTime        @default(now()) @updatedAt @map("updated_at")
  steps       InterviewStep[]
  positions   Position[]

  @@map("interview_flow")
}

model InterviewType {
  id          Int             @id @default(autoincrement())
  name        String          @db.VarChar(100)
  description String?         @db.Text
  createdAt   DateTime        @default(now()) @map("created_at")
  updatedAt   DateTime        @default(now()) @updatedAt @map("updated_at")
  steps       InterviewStep[]

  @@map("interview_type")
  @@unique([name], map: "interview_type_name_key")
}

model InterviewStep {
  id              Int             @id @default(autoincrement())
  interviewFlowId Int             @map("interview_flow_id")
  interviewTypeId Int             @map("interview_type_id")
  name            String          @db.VarChar(100)
  orderIndex      Int             @map("order_index")
  createdAt       DateTime        @default(now()) @map("created_at")
  updatedAt       DateTime        @default(now()) @updatedAt @map("updated_at")
  interviewFlow   InterviewFlow   @relation(fields: [interviewFlowId], references: [id], onDelete: Cascade)
  interviewType   InterviewType   @relation(fields: [interviewTypeId], references: [id], onDelete: Restrict)
  interviews      Interview[]

  @@map("interview_step")
  @@unique([interviewFlowId, orderIndex], map: "interview_step_interview_flow_id_order_index_key")
  @@index([interviewFlowId], map: "interview_step_flow_idx")
  @@index([interviewTypeId], map: "interview_step_type_idx")
}

model Position {
  id                  Int             @id @default(autoincrement())
  companyId           Int             @map("company_id")
  interviewFlowId     Int             @map("interview_flow_id")
  title               String          @db.VarChar(255)
  description         String?         @db.Text
  status              String          @default("open") @db.VarChar(50)
  isVisible           Boolean         @default(true) @map("is_visible")
  location            String?         @db.VarChar(255)
  jobDescription      String?         @db.Text @map("job_description")
  requirements        String?         @db.Text
  responsibilities    String?         @db.Text
  salaryMin           Decimal?        @db.Decimal(12, 2) @map("salary_min")
  salaryMax           Decimal?        @db.Decimal(12, 2) @map("salary_max")
  employmentType      String?         @db.VarChar(50) @map("employment_type")
  benefits            String?         @db.Text
  companyDescription  String?         @db.Text @map("company_description")
  applicationDeadline DateTime?       @map("application_deadline")
  contactInfo         String?         @db.VarChar(255) @map("contact_info")
  createdAt           DateTime        @default(now()) @map("created_at")
  updatedAt           DateTime        @default(now()) @updatedAt @map("updated_at")
  company             Company         @relation(fields: [companyId], references: [id], onDelete: Cascade)
  interviewFlow       InterviewFlow   @relation(fields: [interviewFlowId], references: [id], onDelete: Restrict)
  applications        Application[]

  @@map("position")
  @@index([companyId], map: "position_company_id_idx")
  @@index([status], map: "position_status_idx")
  @@index([interviewFlowId], map: "position_interview_flow_id_idx")
  @@index([companyId, status], map: "position_company_status_idx")
}

model Application {
  id              Int         @id @default(autoincrement())
  positionId      Int         @map("position_id")
  candidateId     Int         @map("candidate_id")
  applicationDate DateTime    @default(now()) @map("application_date")
  status          String      @default("submitted") @db.VarChar(50)
  notes           String?     @db.Text
  createdAt       DateTime    @default(now()) @map("created_at")
  updatedAt       DateTime    @default(now()) @updatedAt @map("updated_at")
  position        Position    @relation(fields: [positionId], references: [id], onDelete: Cascade)
  candidate       Candidate   @relation(fields: [candidateId], references: [id], onDelete: Cascade)
  interviews      Interview[]

  @@map("application")
  @@unique([positionId, candidateId], map: "application_position_id_candidate_id_key")
  @@index([positionId], map: "application_position_id_idx")
  @@index([candidateId], map: "application_candidate_id_idx")
  @@index([status], map: "application_status_idx")
  @@index([status, applicationDate], map: "application_status_date_idx")
}

model Interview {
  id              Int           @id @default(autoincrement())
  applicationId   Int           @map("application_id")
  interviewStepId Int           @map("interview_step_id")
  employeeId      Int?          @map("employee_id")
  interviewDate   DateTime      @map("interview_date")
  result          String?       @db.VarChar(50)
  score           Int?
  notes           String?       @db.Text
  createdAt       DateTime      @default(now()) @map("created_at")
  updatedAt       DateTime      @default(now()) @updatedAt @map("updated_at")
  application     Application   @relation(fields: [applicationId], references: [id], onDelete: Cascade)
  interviewStep   InterviewStep @relation(fields: [interviewStepId], references: [id], onDelete: Restrict)
  employee        Employee?     @relation(fields: [employeeId], references: [id], onDelete: SetNull)

  @@map("interview")
  @@index([applicationId], map: "interview_application_id_idx")
  @@index([interviewStepId], map: "interview_step_id_idx")
  @@index([employeeId], map: "interview_employee_id_idx")
  @@index([interviewDate], map: "interview_date_idx")
  @@index([applicationId, interviewStepId], map: "interview_application_step_idx")
}

