# Scene 42 — Member 2 Design and Audit Decisions



## Decision Register



| ID | Decision | Rationale | Status |

|---|---|---|---|

| M2-D01 | Use cast_assignment instead of cast | Clearer table semantics | Implemented |

| M2-D02 | Reference specific casting assignments from scene_character | Prevent incorrect actor associations | Implemented; team approval pending |

| M2-D03 | Use a composite primary key for scene_character | Prevent duplicate appearances | Implemented |

| M2-D04 | Allow duplicate actor names | Actor identity is determined by actor_id | Tested |

| M2-D05 | Validate minimum casting participation through V1 | Supports incremental data entry | Team approval pending |

| M2-D06 | Validate cross-script consistency through V2 | Avoid redundant attributes and preserve normalization | Team approval pending |

| M2-D07 | Apply scene-level casting to all scheduled parts | Supports the current scheduling model without additional tables | Team approval pending |

| M2-D08 | Count distinct shooting dates | Prevent inflated actor workload counts | Tested |

| M2-D09 | Retain actors with zero shooting days | Provide complete actor workload reporting | Tested |

| M2-D10 | Use explicit sample-data identifiers | Ensure reproducible integration with other members | Tested |

| M2-D11 | Keep destructive rebuild operations outside production DDL | Protect integrated databases | Implemented |

| M2-D12 | Use transactional DDL | Reduce partial schema creation risk | Implemented; successful build tested |

| M2-D13 | Preserve independent AI audit evidence | Maintain traceability of technical recommendations | Implemented |



## Rejected or Deferred Alternatives



- Direct character-based casting joins: rejected because they produce incorrect actor associations.

- Destructive rebuild tests on integrated databases: rejected for operational safety.

- Redundant script identifiers for composite foreign-key enforcement: deferred pending team agreement and normalization analysis.

- Mandatory casting triggers: deferred because they complicate incremental data entry.

- Part-level casting: deferred until explicitly required.

- Additional performance indexes: deferred until integration and workload requirements justify them.



## Independent Review Outcome



GLM recommendation: ACCEPT WITH MODIFICATIONS.



The core schema and query logic were independently verified through static analysis, Python derivation and SQLite simulation. Selected audit findings were subsequently addressed and tested locally on Microsoft SQL Server 2022.



The complete project has not yet undergone its final integration audit.



## Submission Policy



AI-assisted diagrams are reference materials only. Final submission drawings must comply with the teaching assistant's manual drawing requirement.

