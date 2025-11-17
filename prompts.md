# 🧩 Guía paso a paso: de ERD a Base de Datos (PostgreSQL + Prisma)

---

## 🧩 ETAPA 1 – Interpretar el ERD
**Objetivo:** entender la estructura y entidades antes de generar código.  
**Prompt:**

> Actuá como un experto en bases de datos y Prisma.  
>  
> Analizá este diagrama ERD en formato mermaid y explicame con lenguaje simple qué tablas existen, qué relaciones tienen entre sí y cuál es su propósito general dentro de un sistema de reclutamiento:  
>  
> ERD:
```mermaid
erDiagram
    COMPANY {
        int id PK
        string name
    }
    EMPLOYEE {
        int id PK
        int company_id FK
        string name
        string email
        string role
        boolean is_active
    }
    POSITION {
        int id PK
        int company_id FK
        int interview_flow_id FK
        string title
        text description
        string status
        boolean is_visible
        string location
        text job_description
        text requirements
        text responsibilities
        numeric salary_min
        numeric salary_max
        string employment_type
        text benefits
        text company_description
        date application_deadline
        string contact_info
    }
    INTERVIEW_FLOW {
        int id PK
        string description
    }
    INTERVIEW_STEP {
        int id PK
        int interview_flow_id FK
        int interview_type_id FK
        string name
        int order_index
    }
    INTERVIEW_TYPE {
        int id PK
        string name
        text description
    }
    CANDIDATE {
        int id PK
        string firstName
        string lastName
        string email
        string phone
        string address
    }
    APPLICATION {
        int id PK
        int position_id FK
        int candidate_id FK
        date application_date
        string status
        text notes
    }
    INTERVIEW {
        int id PK
        int application_id FK
        int interview_step_id FK
        int employee_id FK
        date interview_date
        string result
        int score
        text notes
    }

    COMPANY ||--o{ EMPLOYEE : employs
    COMPANY ||--o{ POSITION : offers
    POSITION ||--|| INTERVIEW_FLOW : assigns
    INTERVIEW_FLOW ||--o{ INTERVIEW_STEP : contains
    INTERVIEW_STEP ||--|| INTERVIEW_TYPE : uses
    POSITION ||--o{ APPLICATION : receives
    CANDIDATE ||--o{ APPLICATION : submits
    APPLICATION ||--o{ INTERVIEW : has
    INTERVIEW ||--|| INTERVIEW_STEP : consists_of
    EMPLOYEE ||--o{ INTERVIEW : conducts
```  
>  
> No quiero SQL todavía. Solo quiero entender qué representa cada tabla y cómo se conectan entre sí.

---

## 🏗️ ETAPA 2 – Generar el script SQL base
**Objetivo:** crear la base de datos PostgreSQL inicial a partir del ERD.  
**Prompt:**

> Generá un script SQL completo (CREATE TABLE ...) basado en el siguiente ERD, aplicando buenas prácticas:
> - Claves primarias (`PRIMARY KEY`)
> - Claves foráneas (`FOREIGN KEY`)
> - Tipos de datos apropiados para PostgreSQL
> - Índices para búsquedas comunes (por ejemplo: email, company_id)
> - Normalización y consistencia de nombres  
>
> El objetivo es tener un script que pueda ejecutarse en pgAdmin sin errores.  
>
> ERD:
```mermaid
erDiagram
    COMPANY {
        int id PK
        string name
    }
    EMPLOYEE {
        int id PK
        int company_id FK
        string name
        string email
        string role
        boolean is_active
    }
    POSITION {
        int id PK
        int company_id FK
        int interview_flow_id FK
        string title
        text description
        string status
        boolean is_visible
        string location
        text job_description
        text requirements
        text responsibilities
        numeric salary_min
        numeric salary_max
        string employment_type
        text benefits
        text company_description
        date application_deadline
        string contact_info
    }
    INTERVIEW_FLOW {
        int id PK
        string description
    }
    INTERVIEW_STEP {
        int id PK
        int interview_flow_id FK
        int interview_type_id FK
        string name
        int order_index
    }
    INTERVIEW_TYPE {
        int id PK
        string name
        text description
    }
    CANDIDATE {
        int id PK
        string firstName
        string lastName
        string email
        string phone
        string address
    }
    APPLICATION {
        int id PK
        int position_id FK
        int candidate_id FK
        date application_date
        string status
        text notes
    }
    INTERVIEW {
        int id PK
        int application_id FK
        int interview_step_id FK
        int employee_id FK
        date interview_date
        string result
        int score
        text notes
    }

    COMPANY ||--o{ EMPLOYEE : employs
    COMPANY ||--o{ POSITION : offers
    POSITION ||--|| INTERVIEW_FLOW : assigns
    INTERVIEW_FLOW ||--o{ INTERVIEW_STEP : contains
    INTERVIEW_STEP ||--|| INTERVIEW_TYPE : uses
    POSITION ||--o{ APPLICATION : receives
    CANDIDATE ||--o{ APPLICATION : submits
    APPLICATION ||--o{ INTERVIEW : has
    INTERVIEW ||--|| INTERVIEW_STEP : consists_of
    EMPLOYEE ||--o{ INTERVIEW : conducts
```

---

## ⚙️ ETAPA 3 – Convertir a modelo Prisma
**Objetivo:** transformar el SQL en esquema `schema.prisma`.  
**Prompt:**

> Convertí este script SQL en un esquema Prisma completo compatible con PostgreSQL.  
> Usá las relaciones (`@relation`) y tipos de datos correctos de Prisma.  
> Incluí todas las entidades y relaciones del ERD.  
>
> Además, mantené el formato y estilo del esquema actual que ya tengo (te lo paso abajo):  
```prisma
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
}

model Education {
  id          Int       @id @default(autoincrement())
  institution String    @db.VarChar(100)
  title       String    @db.VarChar(250)
  startDate   DateTime
  endDate     DateTime?
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id])
}

model WorkExperience {
  id          Int       @id @default(autoincrement())
  company     String    @db.VarChar(100)
  position    String    @db.VarChar(100)
  description String?   @db.VarChar(200)
  startDate   DateTime
  endDate     DateTime?
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id])
}

model Resume {
  id          Int       @id @default(autoincrement())
  filePath    String    @db.VarChar(500)
  fileType    String    @db.VarChar(50)
  uploadDate  DateTime
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id])
}
```
>
> Quiero que al final tenga las nuevas tablas y relaciones integradas a este esquema, sin romper lo que ya existe.

---

## 🚀 ETAPA 4 – Crear migraciones en Prisma
**Objetivo:** aplicar los cambios a tu base de datos local o remota.  
**Prompt:**

> Mostrame los pasos exactos para:
> 1. Guardar el nuevo `schema.prisma`.
> 2. Generar una migración con Prisma (`npx prisma migrate dev --name add_recruitment_entities`).
> 3. Verificar desde PGAdmin que las tablas se crearon correctamente.
>
> Explicame cómo puedo probar una inserción y una consulta sencilla (por ejemplo: crear una empresa, un puesto y un candidato).

---

## 🧠 ETAPA 5 – Validación y buenas prácticas
**Objetivo:** garantizar que la base esté optimizada y mantenible.  
**Prompt:**

> Revisá el siguiente `schema.prisma` (te lo paso completo) y decime:
> - Si hay redundancia o columnas que deberían normalizarse.  
> - Qué índices adicionales conviene agregar.  
> - Cómo podría optimizarse para escalabilidad y consultas frecuentes (por ejemplo: búsqueda de posiciones por empresa o estado).  
>  
> Luego sugerime las migraciones necesarias para aplicar esas mejoras.

---

## 💡 BONUS – Automatizar y visualizar
**Prompt extra:**

> Qué herramientas visuales gratuitas o simples puedo usar para:
> - Ver el diagrama ERD de mi base creada con Prisma.  
> - Probar queries visualmente (SELECT, JOIN, etc.) sin salir de VSCode o Cursor.  
>  
> Recomendame opciones compatibles con PostgreSQL y Prisma.
