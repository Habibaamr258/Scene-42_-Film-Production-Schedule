# Scene 42 — Logical Model and Normalization



## Member 2 — Script \& Cast Modelling



**DBMS:** Microsoft SQL Server 2022



**Schema:** scene42



**Status:** Implemented and tested; final team approval pending.



## 1. Relational Schema



### SCRIPT



SCRIPT(script_id, title, version_label)



- PK: script_id

- Alternate Key: (title, version_label)



### SCENE



SCENE(scene_id, script_id, scene_number, heading, setting_type, time_of_day, estimated_length_minutes)



- PK: scene_id

- FK: script_id → SCRIPT(script_id)

- Alternate Key: (script_id, scene_number)



### CHARACTER



CHARACTER(character_id, script_id, character_name)



- PK: character_id

- FK: script_id → SCRIPT(script_id)

- Alternate Key: (script_id, character_name)



### ACTOR



ACTOR(actor_id, full_name)



- PK: actor_id



### CAST_ASSIGNMENT



CAST_ASSIGNMENT(cast_assignment_id, character_id, actor_id, version_label)



- PK: cast_assignment_id

- FK: character_id → CHARACTER(character_id)

- FK: actor_id → ACTOR(actor_id)

- Alternate Key: (character_id, actor_id, version_label)



### SCENE_CHARACTER



SCENE_CHARACTER(scene_id, cast_assignment_id, is_speaking)



- Composite PK: (scene_id, cast_assignment_id)

- FK: scene_id → SCENE(scene_id)

- FK: cast_assignment_id → CAST_ASSIGNMENT(cast_assignment_id)



## 2. Functional Dependencies



| Relation | Determinant | Dependent Attributes |

|---|---|---|

| SCRIPT | script_id | title, version_label |

| SCRIPT | title, version_label | script_id |

| SCENE | scene_id | All remaining scene attributes |

| SCENE | script_id, scene_number | All remaining scene attributes |

| CHARACTER | character_id | script_id, character_name |

| CHARACTER | script_id, character_name | character_id |

| ACTOR | actor_id | full_name |

| CAST_ASSIGNMENT | cast_assignment_id | character_id, actor_id, version_label |

| CAST_ASSIGNMENT | character_id, actor_id, version_label | cast_assignment_id |

| SCENE_CHARACTER | scene_id, cast_assignment_id | is_speaking |



Actor names are not assumed to be unique.



Neither scene_id nor cast_assignment_id alone determines is_speaking.



## 3. Normalization Case 1 — Script Breakdown



### Unnormalized Form (UNF)



A raw screenplay breakdown may contain repeating scenes and character appearances.



SCRIPT_BREAKDOWN(

ScriptID,

ScriptTitle,

ScriptVersion,

{SceneID, SceneNumber, Heading, SettingType, TimeOfDay, Duration,

{CharacterID, CharacterName}}

)



### First Normal Form (1NF)



Remove repeating groups and represent each scene-character association as a separate row containing atomic values.



An intermediate candidate key is (SceneID, CharacterID), assuming each character is recorded once per scene at this stage.



This intermediate relation requires additional handling for scenes without characters.



### Second Normal Form (2NF)



Remove partial dependencies:



- Scene information depends on SceneID.

- Character information depends on CharacterID.

- The appearance association is identified by both identifiers.



Separate scene and character information into individual relations.



### Third Normal Form (3NF)



Remove transitive dependencies involving ScriptID.



Script title and version are stored in SCRIPT rather than repeated in scene or character records.



The resulting SCRIPT, SCENE and CHARACTER relations are integrated with the casting model below.



## 4. Normalization Case 2 — Casting and Scene Appearances



### Unnormalized Form (UNF)



A raw casting sheet may contain multiple actors for each character and multiple scene appearances for each casting assignment.



CASTING_SHEET(

CharacterID,

CharacterName,

{ActorID, ActorName, VersionLabel,

{SceneID, IsSpeaking}}

)



### First Normal Form (1NF)



Remove repeating groups.



Each row represents one specific actor-character-version appearance in a scene.



Candidate key:



(SceneID, CharacterID, ActorID, VersionLabel)



### Second Normal Form (2NF)



Remove partial dependencies:



- CharacterID determines CharacterName.

- ActorID determines ActorName.

- The combination of CharacterID, ActorID and VersionLabel identifies a casting assignment.

- The complete appearance key determines IsSpeaking.



Separate CHARACTER and ACTOR information from scene appearances.



### Third Normal Form (3NF)



Maintain casting assignments as independent records and avoid repeating actor and character descriptions.



Introduce CastAssignmentID as a surrogate primary key while preserving the natural candidate key through a UNIQUE constraint.



SCENE_CHARACTER references the selected CastAssignmentID instead of storing redundant actor and character identifiers.



Final appearance key:



(SceneID, CastAssignmentID)



The resulting relations support casting assignments that have not yet been associated with any scene.



## 5. Final Normal Form Assessment



| Relation | 1NF | 2NF | 3NF |

|---|---|---|---|

| SCRIPT | Yes | Yes | Yes |

| SCENE | Yes | Yes | Yes |

| CHARACTER | Yes | Yes | Yes |

| ACTOR | Yes | Yes | Yes |

| CAST_ASSIGNMENT | Yes | Yes | Yes |

| SCENE_CHARACTER | Yes | Yes | Yes |



### 1NF Justification



All attributes contain atomic values within their defined domains. Repeating groups are represented through separate relations.



### 2NF Justification



No non-prime attribute depends on a proper subset of a candidate key under the documented functional dependencies.



In SCENE_CHARACTER, is_speaking depends on the complete composite key.



### 3NF Justification



Every documented non-trivial functional dependency has a superkey as its determinant.



Non-key descriptive attributes are not stored redundantly through transitive dependencies.



Under the documented functional dependency assumptions, the six final relations also satisfy BCNF.



## 6. Anomalies Addressed



### Insertion Anomaly



Actors, scripts and characters can be recorded independently of scene appearances, subject to the completed dataset business rules.



### Update Anomaly



An actor's name can be updated once in ACTOR rather than in every scene appearance.



### Deletion Anomaly



Deleting a scene appearance does not require deleting its actor, character or casting assignment.



### Casting Ambiguity



A scene appearance references a specific casting assignment rather than every actor associated with a character.



The original join simulation returned four rows, including two incorrect associations.



The selected design returned two correct rows in the local SQL Server test.



## 7. Remaining Business Rule Limitations



Normalization does not automatically enforce every business rule.



The following require separate validation or modelling decisions:



- Every character must have at least one casting assignment in a completed dataset.

- A scene and its associated character must belong to the same script.

- Scene-level casting assumes that selected actors are required for every scheduled part of the scene.



The first two violations were successfully detected during tests T16 and T17.



## 8. Verification



- All six tables were successfully created in SQL Server 2022.

- All 28 numbered integrity, regression and recovery tests passed.

- The physical table relationships were visually verified using SSMS Database Diagrams.

- The casting comparison test demonstrated the incorrect associations produced by the original join approach.

- Test scripts are maintained in tests/member-2/.



## 9. Diagram References



- er/excalidraw/part_script_cast_reference.excalidraw

- er/png/part_script_cast_reference.png

- er/excalidraw/mapping_script_cast_reference.excalidraw

- er/png/mapping_script_cast_reference.png

- er/png/ssms_script_cast.jpg



The AI-assisted reference diagrams are not substitutes for manually prepared submission diagrams.



## 10. Final Verification Status



**Last verification date:** 11 December 2026



**SQL Server version:** 16.0.1230.4



- All six Member 2 tables were successfully implemented.

- All 28 numbered tests passed.

- The updated dataset contains 119 records, including 17 actors.

- Integration with Member 3 was successfully tested.

- Q1, Q8a and Q8b were executed successfully.

- Duplicate actor names and zero-day actors were verified.

- V1 and V2 returned zero violations.

- Gemini, Claude and GLM independent reviews were completed.

- Selected GLM audit corrections were implemented and tested.



## 11. Assumptions and Remaining Limitations



- The normalization examples are illustrative examples, not original client-supplied documents.

- The normalization assessment depends on the documented functional dependencies.

- Minimum casting participation and cross-script consistency are validated rather than automatically enforced.

- Scene-level casting applies to all scheduled parts, pending team approval.

- Recovery tests verify row counts and failed transaction recovery, not complete database equivalence.

- DDL failure recovery and full-project rebuild verification remain pending.

- Final manual diagrams, Member 4 integration, team approval and Codex review remain pending.



Execution evidence is available in `results/member-2/`.

