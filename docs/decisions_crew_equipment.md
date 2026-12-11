# Scene 42 — Member 4 Decision Register

|ID|Decision|Rationale|Status|
|-|-|-|-|
|M4-D01|Seven tables, separate actor and crew unavailable periods|Real foreign keys, distinct person identity domains|Implemented and tested; team approval pending|
|M4-D02|Use schedule\_id in assignments and bookings|Scene-part grain, supports multi-day scenes, derives day/location|Implemented; team approval pending|
|M4-D03|Role belongs to assignment|One crew member can perform different or multiple roles|Implemented and tested; team approval pending|
|M4-D04|Vehicles are equipment category|Same individual asset booking semantics|Implemented; confirm with team|
|M4-D05|Inclusive unavailable dates, overlaps allowed, exact duplicate periods rejected|Simple day-level model; preserve distinct reports|Tested|
|M4-D06|Draft schedule violations detected rather than prohibited|Supports what-if and correction workflows|Implemented; team approval pending|
|M4-D07|Report same-day multi-part usage and travel-record coverage|No scene-part time intervals; cannot prove overlap|Tested; revised BR-07 pending|
|M4-D08|Preserve literal BR-07 finding separately|Maintain traceability to team plan|V-BR07 tested; not automatically enforced|
|M4-D09|Q4 uses hypothetical actor/date parameters|Distinguishes what-if from persisted absence validation|Executed and regression-tested|
|M4-D10|Explicit fixture IDs and upstream guard|Reproducible integration with Member 2 and 3|Loaded successfully|
|M4-D11|Non-destructive transactional DDL in standalone session|Protect upstream tables and transaction ownership|Successful build verified; failure path pending|
|M4-D12|Separate result sets or pre-aggregation for Q9|Avoid cast × crew × equipment fan-out|Proposed to Member 6|

## Problems-log handoff to Member 1

* BR-07 prevention/detection conflict: UNIQUE(equipment\_id, day\_id) prevents the very draft violations Q6 is intended to detect. Keep a literal validation report and agree a draft/approval policy. No change to BR-07 is claimed without approval.
* Missing temporal information: shoot\_order and travel duration cannot establish actual overlap or feasible travel. Q6 labels usage patterns, not proven conflicts. Add time intervals only if a confirmed requirement warrants upstream changes.
* Polymorphic availability references: one untyped person FK cannot refer to both actor and crew tables. Separate unavailable-period tables preserve referential integrity.
* Join multiplication: joining cast, crew and equipment detail together can inflate counts; use separate sets or pre-aggregation.

## Evidence and remaining work

Gemini and Claude reviews informed design; Claude's SQLite prototype is not T-SQL execution. Actual SQL Server results: 7 tables, 7 FKs, 130 records, 28/28 numbered tests, Q4 20 rows, Q6 15 rows, validation 14/12/8. Raw AI reports are advisory. GLM audit pending. No claim of complete database recovery or full-project verification. The instructor's manual diagram requirement remains in force. Team must confirm BR-07, scene-part grain, multiple roles and assumed availability semantics before final acceptance.
## Final Post-Audit Verification



Verification date: 11 December 2026

SQL Server version: 16.0.1230.4



\- Original integrity and regression tests: 28/28 passed.

\- Post-GLM production-script checks: 16/16 passed.

\- Guard and recovery checks: 7/7 passed.

\- Total Member 4 tests: 51/51 passed.

\- Combined Member 2 and Member 4 tests: 79/79 passed.

\- Integrated baseline: 19 tables and 319 records.

\- GLM verdict: APPROVE WITH CORRECTIONS.

\- Selected post-audit corrections verified on SQL Server.

\- BR-07 policy approval remains pending.

\- Full-project integration and Codex audit remain pending.



Execution evidence: results/member-4/
