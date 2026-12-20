# دليل مناقشة Member 1 (عربي + English) — Scene 42

- **الدور (Role):** Member 1 — Project Lead & Solution Document
- **الفكرة (Idea):** Idea 9 — Scene 42: A Film Production Schedule
- **قاعدة البيانات (Database):** 21 جدولاً في `3NF` داخل `scene42` schema على SQL Server

---

## 1. Business Case — ماذا تقول في أول دقيقتين؟ (Opening Script)

> **بالعربي (للفهم والشرح السلس):**
> *"مشروعنا هو Scene 42: جدول إنتاج فيلم. عندنا منتج عايز يصور 120 مشهد في 40 يوم، والمشاهد بتتصور مش بالترتيب حسب تفرغ الممثلين، صلاحية تصاريح المواقع، توفر الطاقم والمعدات، وتتابع الـ Props والملابس (Continuity).*
>
> *قبل ما نصمم أي جدول، بدأنا بـ Client Interview من 12 سؤال عشان نحسم قواعد العمل والافتراضات. بناءً عليها، صممنا 21 جدول في 3NF متمركزين حول جدول `scene` كقلب الموديل، ومتقسمين 4 أجزاء:*
> 1. *Script & Cast (M2): السكربت فيه مشاهد، والمشهد فيه شخصيات، والممثلين مربوطين بالشخصيات عبر `cast_assignment` (عشان ممثل يلعب دورين أو شخصية يلعبها ممثل صغير وكبير أو دوبلير).*
> 2. *Locations, Permits & Schedule (M3): جدولة المشاهد في `scene_schedule` في يوم تصوير (`shooting_day`) وموقع (`location`) له تصاريح بمدة صلاحية (`permit`) ووقت سفر (`location_travel`)، ولو مشهد طويل بيتقسم على يومين بـ `part_no`.*
> 3. *Crew, Equipment & Availability (M4): تعيين الطاقم (`crew_assignment`) وحجز المعدات (`equipment_booking` ممنوع تتكرر لنفس المشهد/اليوم)، وتسجيل فترات عدم تفرغ الممثلين والطاقم.*
> 4. *Continuity (M5): تتبع الـ Props والـ Costumes في `scene_item_use` مع `state_note` (زي broken glass) عشان التتابع يفضل سليم حتى لو المشاهد اتصورت في أيام مختلفة.*
>
> *وعشان نثبت إن الداتابيز بتجاوب على البيزنس صح، عملنا 9 Queries (`Q1`–`Q9`) واختبرنا رفض البيانات الغلط (`30_constraint_demo.sql`). وفي البونص (5 درجات)، صممنا المعمارية الكاملة كـ 5 Microservices تملك الـ 21 جدول بالكامل."*

> **In English (Key Terms for the TA):**
> *"Our project is Idea 9: Scene 42 — A Film Production Schedule (120 scenes in 40 days, shot out of sequence). We started with a 12-question Client Interview, then modeled 21 tables in 3NF centered on `scene` across 4 domains: Script & Cast (`cast_assignment` M:N), Locations & Permits (`scene_schedule` with `part_no` and time-bounded `permit`s), Crew/Equipment & Availability (unavailability windows + no double-booking), and Continuity (`scene_item_use` with `state_note`). We verified everything with 9 SQL queries (`Q1`–`Q9`) and a 5-service Bonus architecture."*

---

## 2. أسئلة المعيد المتوقعة لـ Member 1 (عربي + English)

| السؤال المتوقع (Question) | الإجابة الجاهزة (بالعربي + English) |
| :--- | :--- |
| **1. إيه الافتراضات اللي حطيتوها لما العميل ماجاوبش؟**<br>*(What assumptions did you make?)* | **بالعربي:** افترضنا 12 نقطة في `client_interview.pdf` أهمها: (1) العلاقة بين Actor و Character هي M:N عبر `cast_assignment`، (2) التصريح المنتهي **بيظهر في تقرير Q2** ومش بيتمنع وقت الإدخال عشان المنتج يقدر يعمل مسودة جدول، (3) المشهد ينفع يتصور على أكتر من يوم بـ `part_no`، (4) التفرغ بيتسجل كفترات **عدم تفرغ** (`unavailable_from`..`to`).<br>**English:** M:N `cast_assignment`; expired permits are flagged by `Q2` rather than hard-blocked (`BR-06`); multi-day scenes use `part_no`; availability stores **unavailable** date windows. |
| **2. إيه البديل التصميمي اللي رفضتوه وليه؟**<br>*(Which design alternative did you reject, and why?)* | **بالعربي:** (1) رفضنا ربط `actor` مباشرة بـ `scene` عشان الأدوار المزدوجة ونسخ young/old والدوبلير لازم تمر بـ `character` و `cast_assignment`؛ (2) رفضنا تخزين التفرغ يوم بيوم على 40 يوم عشان تكرار الصفوف؛ (3) رفضنا 1:1 في `scene_schedule` عشان المشاهد اللي بتتقسم على يومين أو تتعاد.<br>**English:** Rejected direct `Actor–Scene` link (breaks young/old/double); rejected daily free-slot rows (row explosion); rejected 1:1 `SceneSchedule` (cannot model reshoots/multi-day scenes). |
| **3. اقرأ علاقة بصيغة الجملتين ووريها لي في الداتابيز.**<br>*(Read one relationship as 2 sentences & show it in SQL.)* | **المثال:** *"Each `location` **may** hold **one or more** `permit`s over time. Each `permit` **must** belong to **exactly one** `location`."*<br>**في الداتابيز:** `location_id INT NOT NULL REFERENCES scene42.location(location_id)` في جدول `scene42.permit` + `CHECK (valid_from <= valid_to)`. |
| **4. لو ضفنا قاعدة عمل مفاجئة دلوقتي إيه اللي هيتغير؟**<br>*(Surprise Change Request)* | **القاعدة:** نقول ما يتغير **كلامياً قبل لمس الـ SQL**: مثلاً *"One permit covers several locations"* ← العلاقة بين `Permit` و `Location` تصبح M:N، نحذف `location_id` من `permit`، نضيف جدول `permit_location(permit_id, location_id)`، ونعدل `Q2`. |
| **5. Backup لـ M5: إزاي عملتوا Normalization للـ 2 Raw Forms؟**<br>*(How did you normalize to 3NF?)* | **بالعربي:** **1NF** فصلنا القيم المتكررة في كل صف؛ **2NF** فصلنا الأعمدة اللي بتعتمد على جزء من المفتاح المركب؛ **3NF** فصلنا الاعتماد المتعدي (مثلاً عنوان الموقع يعتمد على `location_id` وليس `schedule_id`).<br>**English:** 1NF removed repeating groups; 2NF removed partial dependencies; 3NF removed transitive dependencies. |

---

## 3. الـ 12 سؤال (`Q01`–`Q12`) وعلاقتهم المباشرة بالـ 9 Queries (`Q1`–`Q9`)

- **الـ 12 سؤال (`Client Interview`):** أسئلة **تحليل قبل التصميم** حددت شكل الجداول والعلاقات والقيود.
- **الـ 9 Queries (`SQL`):** استعلامات **تشغيل بعد البناء** تثبت أن الداتابيز تجيب على أسئلة البيزنس.

| سؤال العميل | القرار / الجدول الناتج | الـ Query المبنية عليه | العلاقة المباشرة (عربي + English) |
| :--- | :--- | :--- | :--- |
| **Q01** (Actor M:N Character?) | `cast_assignment` + `version_label` | **Q1, Q4, Q8** | يدعم الأدوار المزدوجة ونسخ young/old/double داخل Q1 و Q4 و Q8. |
| **Q02** (Scene asks Character or Actor?) | `scene_character` → `cast_assignment` → `actor` | **Q1, Q4, Q8, Q9** | يحدد مسار الـ JOIN من `scene` إلى `actor` (مع `is_speaking`). |
| **Q03** (One shooting script?) | `script_id NOT NULL` FK في `scene` | *(BR-01)* | يضمن أن كل مشهد يتبع سكربت واحد بدون مشاهد يتيمة. |
| **Q04** (Multiple permits per location?) | `location` `1:N` `permit` (`valid_from`..`to`) | **Q2, Q9** | يسمح لـ Q2 و Q9 بفحص تاريخ التصوير داخل فترة صلاحية التصريح. |
| **Q05** (Block or flag expired permit?) | السماح بالمسودة + التبليغ عبر Query (`BR-06`) | **Q2, Q9** | **Q2 مبنية حرفياً على Q05** لكشف التصاريح المنتهية أو غير الصالحة. |
| **Q06** (Scene across multiple days?) | `scene_schedule` يقبل عدة صفوف عبر `part_no` | **Q3, Q4, Q5, Q7, Q8, Q9** | سبب استخدام `COUNT(DISTINCT shoot_date)` في Q3 و Q8 وحالة `BLOCKED_PARTIALLY` في Q4. |
| **Q07** (Travel time between locations?) | `location_travel(from_location_id, to_location_id, travel_minutes)` | **Q6** | تستخدمه Q6 لكشف تنقل الطاقم/المعدات بين موقعين في نفس اليوم بدون سجل سفر. |
| **Q08** (Unique date & Call Sheet?) | `UNIQUE(shoot_date)` + `CHECK(call_time < wrap_time)` | **Q7, Q9** | يضمن دقة التجميع اليومي في Q7 وصحة أوقات `call_sheet` في Q9. |
| **Q09** (Free vs Unavailable periods?) | `actor_availability` & `crew_availability` (عدم تفرغ) | **Q4, Q9** | **Q4** تختبر غياب الممثل (Anti-join)، و **Q9** تعرض حالة التفرغ (`OK` / `UNAVAILABLE`). |
| **Q10** (Equipment double-booking?) | `UNIQUE(equipment_id, schedule_id)` | **Q6, Q9** | **Q6** تكشف استخدام المعدة في أكثر من مشهد بنفس اليوم، و **Q9** تعرض معدات اليوم. |
| **Q11** (Crew role per day?) | `crew_assignment(crew_member_id, crew_role_id, schedule_id)` | **Q6, Q9** | يسمح بتغيير الدور يومياً مع فحص تعدد المشاهد لنفس الشخص في Q6. |
| **Q12** (Prop/Costume state across scenes?) | `item` + `scene_item_use(scene_id, item_id, state_note)` | **Q3, Q9** | **Q3 مبنية حرفياً على Q12** (تتبع العناصر عبر أيام مختلفة) و **Q9** تطبع `state_note`. |

---

## 4. شرح الـ ERD (21 جدولاً) والبونص (5 درجات)

### أ) الـ ERD (من المركز `scene` إلى الأجزاء الأربعة):
1. **Script & Cast (6 tables):** `script` ← `scene` ← `scene_character` ← `cast_assignment` (بين `character` و `actor`).
2. **Locations & Schedule (6 tables):** `scene` ← `scene_schedule` (`part_no`) ← `shooting_day` ↔ `call_sheet` + `location` ← `permit` + `location_travel`.
3. **Crew, Equipment & Availability (7 tables):** `scene_schedule` ← `crew_assignment` (`crew_member`, `crew_role`) + `equipment_booking` (`equipment`) + `actor_availability` + `crew_availability`.
4. **Continuity (2 tables):** `scene` ← `scene_item_use` (`state_note`) → `item`.

### ب) البونص — 5 Microservices تملك الـ 21 جدولاً (`bonus_system_design.pdf`):
- **5 Services:** `Script & Cast (6)`, `Locations & Permits (3)`, `Scheduling & Call Sheet (3)`, `Resources & Availability (7)`, `Continuity (2)` = **21/21 جدولاً**.
- **Cross-Service Q1 & Q9:** `Q1` تستخدم **Sync REST** بين `Scheduling` و `Script & Cast`؛ و `Q9` تعتمد أيضاً على **Async Event (`CastUpdated`)** للسرعة عند تعطل الخدمات.
- **5 Design Patterns:** `API Gateway`, `Database per Service + Pub/Sub` (Architectural) + `Strategy`, `Observer`, `State` (OOP).
- **Critical Flow:** الممثل يسجل عدم التفرغ ← `Resources` تنشر `ActorUnavailable` ← `Scheduling` تسأل `Script & Cast` وتعلم المشاهد `AT_RISK` وتمسح كاش Redis وتنشر `CallSheetUpdated` ← `Notification` تنبه المنتج و1st AD (ولو `Script & Cast` وقعت، يعمل الـ Circuit Breaker على النسخة المحلية أو Retry/DLQ).
- **Security (RBAC):** 6 أدوار (`Producer`, `1st AD`, `Location Manager`, `Casting Director`, `Continuity Supervisor`, `Actor/Crew`) تُفحص عند الـ API Gateway (JWT) وعند الخدمة نفسها.
