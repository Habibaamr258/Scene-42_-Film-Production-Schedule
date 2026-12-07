/*enter data for location table*/
INSERT INTO scene42.location (name, location_type, address, setting)
VALUES 
('Cairo Tower Rooftop', 'rooftop', 'Gezira, Zamalek, Cairo', 'outdoor'),
('Nile Corniche Bridge', 'bridge', 'Corniche El Nil, Cairo', 'outdoor'),
('Maadi Villa', 'villa', 'Road 9, Maadi, Cairo', 'indoor'),
('Abdeen Palace', 'historic place', 'Abdeen, Cairo', 'indoor'),
('Giza Desert Road', 'desert road', 'Pyramids Road, Giza', 'outdoor'),
('Studio Misr', 'studio', 'Al Haram St, Giza', 'indoor'),
('Ramses Train Station', 'train station', 'Ramses Square, Cairo', 'indoor'),
('Garden City Street', 'street', 'Garden City, Cairo', 'outdoor');

/*enter data for permit table*/
INSERT INTO scene42.permit (location_id, issuing_authority, valid_from, valid_to)
VALUES
(1, 'Cairo Governorate',                   '2026-12-01', '2026-12-31'),  -- Cairo Tower Rooftop (valid)
(1, 'Cairo Governorate',                   '2026-10-01', '2026-11-15'),  -- Cairo Tower Rooftop (second permit, expired)
(2, 'Ministry of Interior',                '2026-11-20', '2027-01-15'),  -- Nile Corniche Bridge (not yet valid)
(3, 'Maadi District Authority',            '2026-11-01', '2027-02-28'),  -- Maadi Villa (valid)
(4, 'Ministry of Tourism and Antiquities', '2027-01-05', '2027-01-20'),  -- Abdeen Palace (not yet valid)
(5, 'Giza Governorate',                    '2026-11-25', '2026-12-20'),  -- Giza Desert Road (valid)
(5, 'Giza Governorate',                    '2026-12-21', '2027-01-10'),  -- Giza Desert Road (second permit, not yet valid)
(6, 'Studio Misr Administration',          '2026-11-01', '2027-03-31'),  -- Studio Misr (valid)
(7, 'Egyptian National Railways',          '2026-10-15', '2026-11-10'),  -- Ramses Train Station (expired)
(8, 'Cairo Governorate',                   '2026-12-05', '2026-12-18');  -- Garden City Street (not yet valid)

/*enter data for shooting day table*/
INSERT INTO scene42.shooting_day (shoot_date) VALUES
('2026-12-10'),('2026-12-11'), ('2026-12-12'), ('2026-12-13'), ('2026-12-14'),
('2026-12-15'), ('2026-12-16'), ('2026-12-17'), ('2026-12-18'),
('2026-12-19'), ('2026-12-20'), ('2026-12-21'), ('2026-12-22'),
('2026-12-23'), ('2026-12-24');

/*enter data for call sheet table*/
INSERT INTO scene42.call_sheet (day_id, call_time, wrap_time)
VALUES
(1,  '06:00:00', '18:00:00'),
(2,  '07:00:00', '19:00:00'),
(3,  '06:30:00', '17:30:00'),
(4,  '08:00:00', '20:00:00'),
(5,  '06:00:00', '16:00:00'),
(6,  '07:30:00', '18:30:00'),
(7,  '06:00:00', '18:00:00'),
(8,  '06:00:00', '18:00:00'),
(9, '06:00:00', '17:00:00'),
(10, '07:00:00', '19:00:00');

/*enter data for location travel*/
INSERT INTO scene42.location_travel (from_location_id, to_location_id, travel_minutes)
VALUES
(6, 1, 45),  -- Studio Misr -> Cairo Tower
(1, 6, 45),  -- Cairo Tower -> Studio Misr
(6, 5, 20),  -- Studio Misr -> Giza Desert Road
(5, 6, 20),  -- Giza Desert Road -> Studio Misr
(1, 2, 10),  -- Cairo Tower -> Nile Corniche
(2, 1, 10),  -- Nile Corniche -> Cairo Tower
(3, 6, 40),  -- Maadi Villa -> Studio Misr
(7, 8, 15),  -- Ramses Station -> Garden City
(8, 7, 15),  -- Garden City -> Ramses Station
(4, 7, 25);  -- Abdeen Palace -> Ramses Station

/*enter data for scene schedule table*/
INSERT INTO scene42.scene_schedule (scene_id, day_id, location_id, part_no, shoot_order)
VALUES
(1,  1,  1, 1, 1),  -- 10 Dec, Cairo Tower
(2,  1,  1, 1, 2),  -- 10 Dec, Cairo Tower
(3,  1,  6, 1, 3),  -- 10 Dec, Studio Misr 
(4,  2,  6, 1, 1),  -- 11 Dec, Studio Misr
(5,  2,  6, 1, 2),  -- 11 Dec, Studio Misr
(6,  3,  3, 1, 1),  -- 12 Dec, Maadi Villa
(7,  3,  3, 1, 2),  -- 12 Dec, Maadi Villa
(8,  4,  2, 1, 1),  -- 13 Dec, Nile Corniche
(9,  4,  1, 1, 2),  -- 13 Dec, Cairo Tower
(10, 5,  6, 1, 1),  -- 14 Dec, Studio Misr
(11, 5,  5, 1, 2),  -- 14 Dec, Giza Desert Road
(12, 6,  5, 1, 1),  -- 15 Dec, Giza Desert Road
(13, 7,  3, 1, 1),  -- Scene 13 part 1 (16 Dec, Maadi Villa)
(13, 8,  3, 2, 1),  -- Scene 13 part 2 (17 Dec, Maadi Villa)
(16, 9,  8, 1, 1),  -- 18 Dec, Garden City (permit still valid)
(17, 10, 8, 1, 1),  -- 19 Dec, Garden City (permit expired (18 Dec))
(14, 11, 4, 1, 1);  -- 20 Dec, Abdeen Palace (permit not yet valid)