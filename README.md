# 🎬 Scene 42 — A Film Production Schedule

<p align="center">
  <img src="docs/scene42-banner.png.png" alt="Scene 42 - A Film Production Schedule" width="100%">
</p>

<p align="center">
  <strong>Designing a Database System for Film Production Planning, Scheduling, and Resource Management</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Project-Database%20Design-blue?style=for-the-badge" alt="Database Design">
  <img src="https://img.shields.io/badge/Domain-Film%20Production-purple?style=for-the-badge" alt="Film Production">
  <img src="https://img.shields.io/badge/Database-Relational-green?style=for-the-badge" alt="Relational Database">
  <img src="https://img.shields.io/badge/Team-6%20Members-orange?style=for-the-badge" alt="Team Members">
  <img src="https://img.shields.io/badge/Status-In%20Progress-yellow?style=for-the-badge" alt="In Progress">
</p>

---

## 📖 Table of Contents

- [Project Overview](#-project-overview)
- [The Problem](#-the-problem)
- [Project Objectives](#-project-objectives)
- [System Scope & Components](#-system-scope--components)
- [Database Design Methodology](#-database-design-methodology)
- [Core Database Concepts](#-core-database-concepts)
- [Business Rules & Constraints](#-business-rules--constraints)
- [Key Database Queries](#-key-database-queries)
- [Technologies & Tools](#-technologies--tools)
- [Repository Structure](#-repository-structure)
- [Team Collaboration](#-team-collaboration)
- [Project Workflow](#-project-workflow)
- [Project Status](#-project-status)

---

## 📌 Project Overview

**Scene 42: A Film Production Schedule** is a relational database design project focused on organizing and managing the complex scheduling operations of film production.

Producing a film involves coordinating multiple interconnected elements, including scripts, scenes, actors, filming locations, shooting days, production crew, equipment, and continuity requirements.

Managing these elements independently can lead to scheduling conflicts, duplicated information, resource availability issues, and difficulties tracking production changes.

Scene 42 addresses these challenges by designing a structured database system that brings production-related information together, maintains relationships between different entities, and supports efficient data retrieval and management.

The project applies database design principles to represent real-world film production requirements through a well-organized relational data model.

## 🎯 The Problem

Film production requires careful coordination between different departments and resources. Without a centralized and structured system, several problems may occur:

- **Scheduling Conflicts:** Actors or crew members may be assigned to overlapping shooting schedules.
- **Resource Management Issues:** Equipment and production resources may not be available when required.
- **Location Restrictions:** Filming activities may be affected by location permits and their validity periods.
- **Continuity Problems:** Props and costumes may need to remain consistent across scenes filmed on different days.
- **Data Duplication:** Production information may be stored in multiple places without proper relationships.
- **Difficult Information Retrieval:** Finding all the information related to a particular scene, actor, location, or shooting day can become complicated.

The proposed database design aims to address these challenges through structured data organization, relational integrity, and meaningful SQL queries.

## 🎯 Project Objectives

The main objectives of Scene 42 are to:

1. Organize film scripts and their associated scenes.
2. Manage characters, actors, and casting assignments.
3. Maintain filming location information and permit records.
4. Plan and organize shooting days and production schedules.
5. Coordinate crew members and their assigned production responsibilities.
6. Track equipment requirements and resource availability.
7. Maintain continuity information for props and costumes.
8. Establish relationships between production entities using primary and foreign keys.
9. Reduce data redundancy through normalization.
10. Support production-related decisions through SQL queries and data retrieval.

---

## 🗂️ System Scope & Components

The system is organized into interconnected components, each representing an important part of the film production process.

| Component | Description |
|---|---|
| Scripts & Scenes | Stores script information, scene descriptions, scene numbers, and related production details. |
| Characters & Actors | Manages fictional characters, actor information, and casting assignments. |
| Locations & Permits | Stores filming locations, location details, and permit information. |
| Shooting Schedule | Organizes shooting days and connects scenes with their scheduled production dates. |
| Crew Management | Maintains crew member information and production responsibilities. |
| Equipment Management | Tracks equipment and its availability for production activities. |
| Continuity Management | Records props and costumes required to maintain consistency between scenes. |

### 🔗 Component Relationships

These components are not independent. They are connected through relationships that represent the actual workflow of film production.

For example:

- A script contains multiple scenes.
- Scenes may require different characters and actors.
- Scenes are assigned to shooting days.
- A shooting day may involve multiple scenes and production resources.
- Locations require valid permits for filming activities.
- Crew members and equipment are assigned according to production requirements.
- Props and costumes are tracked to maintain continuity across scenes.

The database model represents these relationships while maintaining data consistency.

---

## 🏗️ Database Design Methodology

The project follows a structured database development lifecycle, starting with requirements analysis and progressing toward implementation and validation.

### 1. Requirements Analysis

Identify the system's functional requirements, main entities, relationships, and business rules based on film production scenarios.

### 2. Conceptual Design

Develop an Entity-Relationship Diagram (ERD) to represent the main entities, attributes, relationships, and cardinalities.

### 3. Logical Design

Transform the conceptual model into relational tables, identifying:

- Primary Keys (PK)
- Foreign Keys (FK)
- Relationships
- Attributes
- Constraints

### 4. Normalization

Apply database normalization principles to minimize redundancy and prevent insertion, update, and deletion anomalies.

The target is **Third Normal Form (3NF)**.

### 5. Database Implementation

Translate the logical database model into SQL scripts, including:

- Table creation (DDL).
- Primary and foreign key definitions.
- Integrity constraints.
- Data insertion and manipulation (DML).
- SQL queries.

### 6. Testing & Validation

Test the database using sample data and SQL queries to verify:

- Referential integrity.
- Data consistency.
- Relationship correctness.
- Query accuracy.
- Constraint enforcement.

---

## 🧩 Core Database Concepts

The project demonstrates the practical application of several fundamental database concepts:

| Concept | Application in Scene 42 |
|---|---|
| Entity-Relationship Modeling | Representing production entities and their relationships. |
| Primary Keys | Uniquely identifying database records. |
| Foreign Keys | Connecting related tables and maintaining referential integrity. |
| Cardinality | Defining one-to-one, one-to-many, and many-to-many relationships. |
| Associative Entities | Handling many-to-many relationships between production components. |
| Normalization | Reducing redundancy and improving data consistency. |
| Integrity Constraints | Enforcing valid and consistent data. |
| SQL Queries | Retrieving and analyzing production information. |

## 📋 Business Rules & Constraints

The database design considers production-related rules to ensure that the stored information represents realistic film production operations.

Examples of business rules include:

- Each scene must be associated with a script.
- Each shooting schedule entry must reference a valid scene and shooting day.
- Casting assignments must connect valid actors and characters.
- Filming locations must have the required permit information.
- Production assignments must reference valid crew members and resources.
- Continuity records must be associated with the relevant production scenes or requirements.

These rules guide the database structure and help determine the appropriate relationships and constraints.

*Final business rules and their implementation will follow the approved database model.*

---

## 🔍 Key Database Queries

The database is designed to support practical questions that may arise during film production.

Examples include:

**1. Actor Scheduling**

Find all scenes that require a specific actor on a particular shooting day.

**2. Location Permit Monitoring**

Identify shooting days affected by expired or invalid location permits.

**3. Continuity Tracking**

Find props used in scenes filmed on different shooting days to help maintain continuity.

**4. Production Crew Assignments**

Retrieve crew members assigned to specific shooting days or production activities.

**5. Equipment Availability**

Identify the equipment required for a particular scene and check its availability.

**6. Shooting Schedule Overview**

Retrieve all scenes planned for a specific shooting day, including their related production information.

**7. Scene Requirements**

Display the actors, characters, location, props, costumes, and equipment associated with a selected scene.

These queries demonstrate how relational database systems can support production planning and information retrieval.

---

## 🛠️ Technologies & Tools

The project uses database design and development tools to build, organize, and validate the system.

| Technology / Tool | Purpose |
|---|---|
| SQL | Database creation, manipulation, constraints, and querying. |
| Relational DBMS | Managing and storing structured production data. |
| Git | Tracking changes and maintaining version history. |
| GitHub | Team collaboration, repository management, and code review. |
| ERD Tools | Designing conceptual and logical database diagrams. |
| Markdown | Project documentation and technical notes. |

*The specific Database Management System (DBMS) will be documented once finalized.*

---

## 📁 Repository Structure

The repository follows a modular structure to keep database scripts, documentation, diagrams, data, and outputs organized.

```text
Scene-42_-Film-Production-Schedule/
│
├── sql/
│   ├── schema/
│   │   └── create_tables.sql
│   ├── data/
│   │   └── insert_data.sql
│   └── queries/
│       └── production_queries.sql
│
├── data/
│   └── sample_data/
│
├── docs/
│   ├── scene42-banner.png.png
│   ├── requirements.md
│   ├── business_rules.md
│   └── database_documentation.md
│
├── er/
│   ├── conceptual_er.png
│   └── logical_model.png
│
├── outputs/
│   └── query_results/
│
├── logs/
│   └── execution_logs.log
│
├── README.md
└── .gitignore
```

### Folder Descriptions

- **sql/** — Contains SQL scripts for database creation, data insertion, and querying.
- **data/** — Stores sample data used for database testing.
- **docs/** — Contains project documentation and requirements.
- **er/** — Stores conceptual and logical database diagrams.
- **outputs/** — Contains generated query results and relevant outputs.
- **logs/** — Stores execution logs and recorded issues.

The repository structure may evolve as the project progresses.

---

## 📊 Database Diagrams

Visual database models are used to illustrate the system structure and relationships between its components.

### Conceptual ER Diagram

Represents the main entities, their attributes, and the relationships between them at a high level.

![Conceptual ER Diagram](er/conceptual_er.png)

### Logical Database Model

Represents the relational database structure, including tables, primary keys, foreign keys, and relationships.

![Logical Database Model](er/logical_model.png)

*Final diagrams will be maintained in the `er/` directory as the database design is completed.*

---

## 👥 Team Collaboration

Scene 42 is developed collaboratively by a team of six members.

The work is divided into different responsibilities to ensure that each part of the database design and implementation is handled systematically.

The team follows a shared GitHub workflow to maintain organized development and avoid conflicts.

### Collaboration Guidelines

- Each member works on a dedicated Git branch.
- Changes are committed regularly with clear commit messages.
- Files are added to their designated repository folders.
- Pull Requests are used to review changes before merging into the main branch.
- The `main` branch serves as the stable version of the project.
- Documentation is maintained and updated throughout development.

This workflow supports version control, accountability, and coordinated teamwork.

---

## 🔄 Project Workflow

The project progresses through the following stages:

```text
Requirements Analysis
        |
        v
Conceptual Database Design
        |
        v
Logical Database Design
        |
        v
Database Normalization
        |
        v
SQL Implementation
        |
        v
Sample Data Preparation
        |
        v
Query Development
        |
        v
Testing & Validation
        |
        v
Final Documentation
```

Each stage builds on the previous one to ensure that the final database structure meets the identified system requirements.

---

## 📌 Project Status

**Current Status: In Progress**

The project is being developed incrementally through database analysis, modeling, implementation, and testing.

| Development Stage | Status |
|---|---|
| Project Requirements | In Progress |
| Conceptual Database Design | In Progress |
| Logical Database Design | In Progress |
| Normalization | Planned / In Progress |
| SQL Implementation | Planned / In Progress |
| Sample Data Preparation | Planned / In Progress |
| Query Development | Planned / In Progress |
| Testing & Validation | Planned |
| Final Documentation | In Progress |

*The status of each stage will be updated as the corresponding work is completed.*

---

## 🎬 Final Note

Scene 42 demonstrates how database design principles can be applied to a real-world production environment.

By transforming complex film production requirements into a structured relational database, the project aims to provide a reliable foundation for organizing production information, managing resources, and supporting scheduling operations.

<p align="center">
  <strong>Scene 42 — Turning Film Production Requirements into a Structured Database.</strong>
</p>

<p align="center">
  Built with teamwork, database design, and SQL.
</p>
