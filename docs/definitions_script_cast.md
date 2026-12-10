# Scene 42 — Script \& Cast Modelling



## Member 2 — Entity and Relationship Definitions



**Project:** Scene 42 — Film Production Schedule



**DBMS:** Microsoft SQL Server 2022



**Database Schema:** `scene42`



**Design Status:** Technically tested; pending final team approval.



---



## 1. Entity Definitions



### 1.1 Script



**Definition:** A script represents a specific version of the written screenplay used in the film production.



**What makes something an instance:** A written screenplay with an identifiable title and version.



**What makes one instance different from another:** Each script has a unique `script_id`. The combination of title and version label must also be unique.



### 1.2 Scene



**Definition:** A scene represents a numbered unit of action within a particular script.



**What makes something an instance:** A scene defined in a screenplay, with a scene number, heading, setting type, time of day and estimated duration.



**What makes one instance different from another:** Each scene has a unique `scene_id`. Its scene number must be unique within its script.



A scene describes the written content, while its actual shooting date and filming location are managed by the scheduling entities.



### 1.3 Character



**Definition:** A character represents a fictional person or role defined within a script.



**What makes something an instance:** An identifiable role appearing in the screenplay.



**What makes one instance different from another:** Each character has a unique `character_id`. Character names are assumed to be unique within each script.



Different age versions of the same fictional person are represented through cast assignments rather than separate character records.



### 1.4 Actor



**Definition:** An actor represents a real person who may perform one or more characters in the production.



**What makes something an instance:** An individual available for consideration or assignment to an acting role.



**What makes one instance different from another:** Each actor has a unique `actor_id`.



Actor names are not required to be unique because different individuals may share the same name.



### 1.5 Cast Assignment



**Definition:** A cast assignment represents the assignment of a specific actor to a specific character and character version or performance type.



**What makes something an instance:** An association between an existing actor, an existing character and a version label.



**What makes one instance different from another:** Each assignment has a unique `cast_assignment_id`. The combination of `character_id`, `actor_id` and `version_label` must also be unique.



Supported version labels are MAIN, YOUNG, OLD and DOUBLE.



This entity resolves the many-to-many relationship between actors and characters.



### 1.6 Scene Character



**Definition:** A scene character represents the appearance of a specifically cast character within a particular scene.



**What makes something an instance:** An association between an existing scene and an existing cast assignment, including whether the appearance involves speaking.



**What makes one instance different from another:** Each appearance is uniquely identified by the combination of `scene_id` and `cast_assignment_id`.



This entity identifies the specific actor required for the scene rather than all actors associated with a character.



---



## 2. Relationship Definitions



### 2.1 Script — Scene



- Each Script MAY contain one or more Scenes.

- Each Scene MUST belong to one and only one Script.



Cardinality: One-to-Many (1:N).



### 2.2 Script — Character



- Each Script MAY define one or more Characters.

- Each Character MUST belong to one and only one Script.



Cardinality: One-to-Many (1:N).



### 2.3 Actor — Cast Assignment



- Each Actor MAY have one or more Cast Assignments.

- Each Cast Assignment MUST reference one and only one Actor.



Cardinality: One-to-Many (1:N).



### 2.4 Character — Cast Assignment



- Each Character MUST have one or more Cast Assignments in a valid completed dataset.

- Each Cast Assignment MUST reference one and only one Character.



Cardinality: One-to-Many (1:N).



The minimum participation requirement is checked through a validation query rather than a foreign key alone.



### 2.5 Scene — Scene Character



- Each Scene MAY have one or more Scene Character records.

- Each Scene Character record MUST reference one and only one Scene.



Cardinality: One-to-Many (1:N).



### 2.6 Cast Assignment — Scene Character



- Each Cast Assignment MAY appear in one or more Scene Character records.

- Each Scene Character record MUST reference one and only one Cast Assignment.



Cardinality: One-to-Many (1:N).



---



## 3. Cardinality and Optionality Summary



| Relationship | Parent Participation | Child Participation |

|---|---|---|

| Script — Scene | Zero or many | Exactly one |

| Script — Character | Zero or many | Exactly one |

| Actor — Cast Assignment | Zero or many | Exactly one |

| Character — Cast Assignment | One or many in valid completed data | Exactly one |

| Scene — Scene Character | Zero or many | Exactly one |

| Cast Assignment — Scene Character | Zero or many | Exactly one |



The Actor–Character and Scene–Cast Assignment many-to-many relationships are resolved through associative entities.



## 4. Business Rules



| Rule | Description | Enforcement |

|---|---|---|

| BR-01 | Every scene belongs to exactly one script. | NOT NULL and Foreign Key |

| BR-02 | Every character must have at least one cast assignment. | Validation query |

| M2-R01 | Scene numbers must be unique within each script. | UNIQUE |

| M2-R02 | Character names must be unique within each script. | UNIQUE |

| M2-R03 | Duplicate cast assignments are prohibited. | UNIQUE |

| M2-R04 | Scene duration must be greater than zero. | CHECK |

| M2-R05 | Scene setting and time of day must use valid domain values. | CHECK |

| M2-R06 | A cast assignment may appear only once in the same scene. | Composite Primary Key |

| M2-R07 | A scene and its associated characters should belong to the same script. | Proposed validation query |

| M2-R08 | Cast assignment version labels must use the supported domain values. | CHECK |



Rules M2-R01 through M2-R08 are Member 2 design rules and are subject to team review.



---



## 5. Design Assumptions



1\. A script may have multiple versions, represented by separate script records.

2\. Scene numbers may contain letters, such as 42A.

3\. Estimated scene duration is measured in whole minutes of screen time.

4\. Character names are unique within a script.

5\. Different actors may share the same full name.

6\. An actor may perform multiple characters.

7\. A character may be performed by multiple actors.

8\. A character must have a cast assignment before its appearance can be recorded.

9\. A scene may have no cast appearances, such as an establishing shot.

10\. For the proposed baseline model, all cast assignments associated with a scene are assumed to be required for every scheduled shooting part of that scene.

11\. Actual filming dates and locations are managed by Member 3.

12\. The DOUBLE label identifies a performance type but does not identify the specific actor being doubled.



These assumptions must be reviewed against the final client requirements and team decisions.



---



## 6. Design Decisions and Rejected Alternatives



### 6.1 Separate Actor and Character Entities



**Selected approach:** Store actors and characters independently and connect them through Cast Assignment.



**Rejected alternative:** Store actor information directly in Character.



**Reason:** The Actor–Character relationship is many-to-many. A direct actor attribute would not support multiple actors performing the same character correctly.



### 6.2 Scene-Level Cast Selection



**Selected approach:** Scene Character references a specific Cast Assignment.



**Rejected alternative:** Scene Character references only Character.



**Reason:** The original join path could retrieve every actor associated with a character, including actors not required for the scene.



### 6.3 Cast Assignment Identifier



**Selected approach:** Use a surrogate primary key with a separate composite UNIQUE constraint.



**Rejected alternative:** Use character, actor and version as the primary key referenced by Scene Character.



**Reason:** A single identifier simplifies foreign key references while the UNIQUE constraint preserves the business identity of the assignment.



### 6.4 Composite Primary Key for Scene Character



**Selected approach:** Use `(scene_id, cast_assignment_id)`.



**Rejected alternative:** Use a surrogate identifier without enforcing uniqueness of the association.



**Reason:** The combination naturally identifies each appearance and prevents duplicate relationships.



### 6.5 Avoid Redundant Character References



**Selected approach:** Obtain the character through Cast Assignment.



**Rejected alternative:** Store both `character_id` and `cast_assignment_id` in Scene Character.



**Reason:** The cast assignment already determines the character. Storing both would introduce redundancy and possible inconsistency.



### 6.6 Table Naming



**Selected approach:** Use `cast_assignment` rather than `cast`.



**Reason:** The selected name describes the relationship more clearly and improves naming compatibility.



Both `cast` and `character` were successfully tested as unquoted table names on the local SQL Server 2022 instance.



### 6.7 Multi-Day Casting



**Selected approach:** Record casting at scene level for the baseline model.



**Alternative:** Introduce a schedule-level casting entity.



**Reason:** The baseline remains simpler. If different actors are required for different scheduled parts of a scene, an additional scheduling relationship will be necessary.



---



## 7. Integration Contracts



| Shared Identifier | Source Table | Data Type | Consumers |

|---|---|---|---|

| scene_id | scene42.scene | INT | Members 3, 5 and 6 |

| actor_id | scene42.actor | INT | Members 4 and 6 |

| character_id | scene42.character | INT | Members 5 and 6, where required |



Member 3 integration:



- `scene42.scene_schedule.schedule_id`

- `scene42.scene_schedule.scene_id`

- `scene42.scene_schedule.day_id`

- `scene42.scene_schedule.location_id`

- `scene42.scene_schedule.part_no`

- `scene42.shooting_day.day_id`

- `scene42.shooting_day.shoot_date`



These scheduling column names were inspected in Member 3's updated SQL script.



---



## 8. Testing Evidence



**Testing environment:** Microsoft SQL Server 2022 Developer.



**Test date:** 7 December 2026.



| Test Group | Observed Result |

|---|---|

| Complete six-table build | Passed |

| Script and Scene constraints | 5/5 passed |

| Character and Casting constraints | 10/10 passed |

| Business rule detection | 2/2 passed |

| Original casting join simulation | 4 rows, including 2 incorrect associations |

| Proposed casting join | 2 correct rows |

| Test transaction rollback | Successful |



A total of 17 numbered tests passed without failures.



The casting comparison and build verification were performed separately from the 17 numbered tests.



Test scripts are stored in `tests/member-2/`.



## 9. Known Limitations and Pending Work



- BR-02 is detected through validation rather than automatically prevented.

- Cross-script casting inconsistencies can currently be inserted and detected through validation.

- Scene-level casting cannot distinguish actor requirements between different shooting parts of the same scene.

- The DOUBLE label does not identify a specific actor being doubled.

- The sample dataset and integrated scheduling queries
were successfully tested on Microsoft SQL Server 2022.

The updated Member 2 dataset contains 119 records,
including 17 actors. All 28 numbered tests passed.
Validation queries V1 and V2 returned zero violations.

- The casting design change requires final team approval.

- Independent GLM review has been completed.
Final Codex repository review remains pending.



## 10. References and AI Assistance



- Information-Modelling-Project.docx — official project requirements.

- Scene42_Team_Work_Plan.pdf — team responsibilities and integration contracts.

- Repository client interview and design decisions.

- Gemini — Member 2 requirements audit.

- Claude — Database architecture and conceptual modelling review.

- ChatGPT — design coordination, SQL development, documentation and test preparation.

- Local SQL Server execution — implementation and observed test results.



AI-generated recommendations were reviewed and selected design decisions were tested locally. Untested assumptions and pending team decisions are identified explicitly in this document.

