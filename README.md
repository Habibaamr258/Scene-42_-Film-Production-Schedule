# 🎬 Scene 42 — A Film Production Schedule

<p align="center">
<p align="center">
  <img src="docs/scene42-banner.png.png"
       alt="Scene 42 - A Film Production Schedule"
       width="100%">
</p></p>

<p align="center">
  **A Database System for Organizing and Managing Film Production Schedules**
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Project-Database%20Design-blue?style=for-the-badge" alt="Database Design"/>
  <img src="https://img.shields.io/badge/Domain-Film%20Production-purple?style=for-the-badge" alt="Film Production"/>
  <img src="https://img.shields.io/badge/Database-Relational-green?style=for-the-badge" alt="Relational Database"/>
  <img src="https://img.shields.io/badge/Status-In%20Progress-orange?style=for-the-badge" alt="In Progress"/>
</p>

---

## 📌 Project Overview

**Scene 42: A Film Production Schedule** is a database project designed to organize and manage the scheduling process of a film production.

The system focuses on managing the information and relationships involved in planning film scenes, coordinating production resources, and handling scheduling changes.

###  Project Objectives

- Organize scripts and their associated scenes.
- Manage characters, actors, and casting assignments.
- Store filming locations and their permits.
- Coordinate shooting days and production schedules.
- Track crew members, equipment, and resource availability.
- Maintain continuity information for props and costumes.

## 🗂️ Main System Components

| Component | Description |
|---|---|
| Scripts & Scenes | Store script details and scene information. |
| Characters & Actors | Manage characters, actors, and casting relationships. |
| Locations & Permits | Track filming locations and permit validity. |
| Shooting Schedule | Organize scenes across shooting days. |
| Crew & Equipment | Manage production staff and required equipment. |
| Continuity | Track props and costumes used across scenes. |

## Database Design

The project follows a structured database design process:

1. **Requirements Analysis** — Identify business rules and system requirements.
2. **Conceptual Design** — Develop the Entity-Relationship Diagram (ERD).
3. **Logical Design** — Transform the conceptual model into relational tables.
4. **Normalization** — Organize data to achieve Third Normal Form (3NF).
5. **Database Implementation** — Create tables, primary keys, foreign keys, and constraints.
6. **Testing & Validation** — Insert sample data and execute SQL queries.

<!-- Add the final ER diagrams here when available. -->

##  Database Diagrams

**Conceptual ER Diagram**

![Conceptual ER Diagram](er/conceptual_er.png)

**Logical Database Model**

![Logical Database Model](er/logical_model.png)

##  Key Database Queries

The database will support practical production-related queries, such as:

- Finding all scenes that require a specific actor on a particular shooting day.
- Identifying shooting days affected by an expired location permit.
- Finding props used in scenes filmed on different days.
- Retrieving scheduling and production resource information.

##  Technologies & Tools

- **Database Management System:** To be confirmed
- **SQL:** Database definition, constraints, data manipulation, and queries
- **Git & GitHub:** Version control and team collaboration
- **ERD Tools:** Database modeling and diagram design

## 📁 Repository Structure

```text
team_XX_scene42_schedule/
│
├── sql/          # Database scripts and SQL queries
├── data/         # Sample data
├── docs/         # Project documentation
├── er/           # Database diagrams
├── outputs/      # Query results
├── logs/         # Execution and problem logs
│
├── README.md
└── .gitignore
```

## 👥 Team Members & Responsibilities

The project is developed collaboratively by a team of six members, with responsibilities distributed across requirements analysis, database modeling, normalization, implementation, testing, and documentation.

## 📌 Project Status

This project is currently under development. Database design, implementation, sample data preparation, and query testing are completed progressively throughout the project phases.

---

<p align="center">
  **Scene 42 — Turning Film Production Requirements into a Structured Database.**
</p>
