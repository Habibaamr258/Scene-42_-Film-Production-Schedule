# **Definitions: Locations, Permits \& Schedule (Role 3)**



#### ***Entities***



##### **1. Location**

Definition: A location is a physical place where one or more scenes can be filmed, such as Cairo Tower Rooftop or Studio Misr



What makes something an instance: A real place that the production may use for filming, whether or not it has a valid permit.



What makes one instance different from another: Each location has a unique `location\_id`. Locations may also differ in name, address, and type.



#### **2. Permit**



Definition: A permit is an official approval that allows filming at a location during a specific period.



What makes something an instance: An official filming permit issued by an authority with a validity period.



What makes one instance different from another: Each permit has a unique `permit\_id` and may differ in issuing authority and validity dates.



#### **3. ShootingDay**



Definition: A shooting day represents a specific calendar date planned for filming scenes.



What makes something an instance: A date assigned for filming in the production schedule.



What makes one instance different from another: Each shooting day has a unique `day\_id` and a unique `shoot\_date`.



#### **4. SceneSchedule**



Definition: A scene schedule records when and where a specific scene or part of a scene will be filmed.



What makes something an instance: A scheduled scene assigned to a shooting day, a location, and a shooting order.



What makes one instance different from another: Each schedule entry has a unique `schedule\_id`. The `scene\_id` and `part\_no` identify the scheduled part of a scene.



#### **5. CallSheet**



Definition: A call sheet contains the daily filming times, including the call time and wrap time.



What makes something an instance: A daily filming schedule that specifies when the production team should start and finish work.



What makes one instance different from another: Each call sheet has a unique `call\_sheet\_id` and belongs to one shooting day.



#### **6. LocationTravel**



Definition: Location travel records the estimated travel time between two filming locations.



What makes something an instance: A recorded travel route from one location to another with a travel duration.



What makes one instance different from another: Each travel record has a unique `travel\_id` and represents a specific direction between two locations.



\-----------------------------------------------------------------------------------------

### ***Relationships***

### 

##### **1. Location – Permit**

\- Each Location MAY have one or more Permits over time

\- Each Permit MUST belong to one and only one Location



##### **2. Location – SceneSchedule**

\- Each Location MAY be used by one or more SceneSchedule records

\- Each SceneSchedule MUST take place at one and only one Location



##### **3. ShootingDay – SceneSchedule**

\- Each ShootingDay MAY have one or more SceneSchedule records

\- Each SceneSchedule MUST belong to one and only one ShootingDay



##### **4. Scene – SceneSchedule**

\- Each Scene MAY have one or more SceneSchedule records (none while unscheduled, several when filmed in parts)

\- Each SceneSchedule MUST belong to one and only one Scene



##### **5. ShootingDay – CallSheet**

\- Each ShootingDay MAY have one CallSheet

\- Each CallSheet MUST belong to one and only one ShootingDay



##### **6. Location – LocationTravel (from)**

\- Each Location MAY be the starting point of one or more LocationTravel records

\- Each LocationTravel record MUST start at one and only one Location



##### **7. Location – LocationTravel (to)**

\- Each Location MAY be the destination of one or more LocationTravel records

\- Each LocationTravel record MUST end at one and only one Location

