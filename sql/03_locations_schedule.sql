/*locations, Permits , Schedule (DDL) tables*/
CREATE TABLE location (
    location_id   INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    location_type VARCHAR(50)  NOT NULL,
    address       VARCHAR(255) NOT NULL,
    setting       ENUM('indoor','outdoor') NOT NULL
);

CREATE TABLE permit (
    permit_id         INT AUTO_INCREMENT PRIMARY KEY,
    location_id       INT NOT NULL,
    issuing_authority VARCHAR(100) NOT NULL,
    valid_from        DATE NOT NULL,
    valid_to          DATE NOT NULL,
    FOREIGN KEY (location_id) REFERENCES location(location_id),
    CHECK (valid_from <= valid_to)
);

CREATE TABLE shooting_day (
    day_id     INT AUTO_INCREMENT PRIMARY KEY,
    shoot_date DATE NOT NULL UNIQUE
);

CREATE TABLE call_sheet (
    call_sheet_id INT AUTO_INCREMENT PRIMARY KEY,
    day_id        INT NOT NULL UNIQUE,
    call_time     TIME NOT NULL,
    wrap_time     TIME NOT NULL,
    FOREIGN KEY (day_id) REFERENCES shooting_day(day_id),
    CHECK (call_time < wrap_time)
);

CREATE TABLE location_travel (
    travel_id        INT AUTO_INCREMENT PRIMARY KEY,
    from_location_id INT NOT NULL,
    to_location_id   INT NOT NULL,
    travel_minutes   SMALLINT UNSIGNED NOT NULL,
    FOREIGN KEY (from_location_id) REFERENCES location(location_id),
    FOREIGN KEY (to_location_id)   REFERENCES location(location_id),
    UNIQUE (from_location_id, to_location_id),
    CHECK (from_location_id <> to_location_id)
);

CREATE TABLE scene_schedule (
    schedule_id  INT AUTO_INCREMENT PRIMARY KEY,
    scene_id     INT NOT NULL,
    day_id       INT NOT NULL,
    location_id  INT NOT NULL,
    part_no      TINYINT UNSIGNED NOT NULL DEFAULT 1,
    shoot_order  TINYINT UNSIGNED NOT NULL,
    FOREIGN KEY (scene_id)    REFERENCES scene(scene_id),
    FOREIGN KEY (day_id)      REFERENCES shooting_day(day_id),
    FOREIGN KEY (location_id) REFERENCES location(location_id),
    UNIQUE (scene_id, part_no),
    UNIQUE (day_id, shoot_order)
);