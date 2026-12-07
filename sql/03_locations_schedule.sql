-- Member 3: Creates the locations, permits and schedule tables.
-- Project: Scene 42 - Film Production Schedule
-- Member 3: Locations, Permits & Schedule (DDL)

/*locations, Permits , Schedule (DDL) tables*/
CREATE TABLE scene42.location (
    location_id   INT IDENTITY(1,1) PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    location_type VARCHAR(50)  NOT NULL,
    address       VARCHAR(255) NOT NULL,
    setting       VARCHAR(10)  NOT NULL CHECK (setting IN ('indoor','outdoor'))
);

CREATE TABLE scene42.permit (
    permit_id         INT IDENTITY(1,1) PRIMARY KEY,
    location_id       INT NOT NULL,
    issuing_authority VARCHAR(100) NOT NULL,
    valid_from        DATE NOT NULL,
    valid_to          DATE NOT NULL,
    FOREIGN KEY (location_id) REFERENCES scene42.location(location_id),
    CHECK (valid_from <= valid_to)
);

CREATE TABLE scene42.shooting_day (
    day_id     INT IDENTITY(1,1) PRIMARY KEY,
    shoot_date DATE NOT NULL UNIQUE
);

CREATE TABLE scene42.call_sheet (
    call_sheet_id INT IDENTITY(1,1) PRIMARY KEY,
    day_id        INT NOT NULL UNIQUE,
    call_time     TIME NOT NULL,
    wrap_time     TIME NOT NULL,
    FOREIGN KEY (day_id) REFERENCES scene42.shooting_day(day_id),
    CHECK (call_time < wrap_time)
);

CREATE TABLE scene42.location_travel (
    travel_id        INT IDENTITY(1,1) PRIMARY KEY,
    from_location_id INT NOT NULL,
    to_location_id   INT NOT NULL,
    travel_minutes   SMALLINT NOT NULL CHECK (travel_minutes > 0),
    FOREIGN KEY (from_location_id) REFERENCES scene42.location(location_id),
    FOREIGN KEY (to_location_id)   REFERENCES scene42.location(location_id),
    UNIQUE (from_location_id, to_location_id),
    CHECK (from_location_id <> to_location_id)
);

CREATE TABLE scene42.scene_schedule (
    schedule_id  INT IDENTITY(1,1) PRIMARY KEY,
    scene_id     INT NOT NULL,
    day_id       INT NOT NULL,
    location_id  INT NOT NULL,
    part_no      TINYINT NOT NULL DEFAULT 1,
    shoot_order  TINYINT NOT NULL,
    FOREIGN KEY (scene_id)    REFERENCES scene42.scene(scene_id),
    FOREIGN KEY (day_id)      REFERENCES scene42.shooting_day(day_id),
    FOREIGN KEY (location_id) REFERENCES scene42.location(location_id),
    UNIQUE (scene_id, part_no),
    UNIQUE (day_id, shoot_order)
);