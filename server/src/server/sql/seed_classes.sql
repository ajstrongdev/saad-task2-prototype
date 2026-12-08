WITH weekly_classes (module_name, class_type, first_meeting, last_meeting, duration) AS (
    VALUES
        ('Applied Statistics', 'Lecture',
         TIMESTAMP '2026-09-07 09:00', DATE '2026-12-14', INTERVAL '1 hour'),
        ('Applied Statistics', 'Lecture',
         TIMESTAMP '2026-09-10 10:00', DATE '2026-12-17', INTERVAL '1 hour'),
        ('Applied Statistics', 'Seminar',
         TIMESTAMP '2026-09-08 13:00', DATE '2026-12-15', INTERVAL '2 hours'),
        ('Applied Statistics', 'Seminar',
         TIMESTAMP '2026-09-11 14:00', DATE '2026-12-18', INTERVAL '2 hours'),
        ('Software Architecture and Design', 'Lecture',
         TIMESTAMP '2026-09-08 09:00', DATE '2026-12-15', INTERVAL '1 hour'),
        ('Software Architecture and Design', 'Lecture',
         TIMESTAMP '2026-09-10 15:00', DATE '2026-12-17', INTERVAL '1 hour'),
        ('Software Architecture and Design', 'Seminar',
         TIMESTAMP '2026-09-07 13:00', DATE '2026-12-14', INTERVAL '2 hours'),
        ('Software Architecture and Design', 'Seminar',
         TIMESTAMP '2026-09-09 11:00', DATE '2026-12-16', INTERVAL '2 hours'),
        ('Databases and Systems Modelling', 'Lecture',
         TIMESTAMP '2026-09-09 09:00', DATE '2026-12-16', INTERVAL '1 hour'),
        ('Databases and Systems Modelling', 'Lecture',
         TIMESTAMP '2026-09-11 10:00', DATE '2026-12-18', INTERVAL '1 hour'),
        ('Databases and Systems Modelling', 'Seminar',
         TIMESTAMP '2026-09-08 15:00', DATE '2026-12-15', INTERVAL '2 hours'),
        ('Databases and Systems Modelling', 'Seminar',
         TIMESTAMP '2026-09-10 13:00', DATE '2026-12-17', INTERVAL '2 hours')
)
INSERT INTO classes (module_id, class_type, start_time, end_time)
SELECT
    module.id,
    weekly_class.class_type,
    meeting.start_time,
    meeting.start_time + weekly_class.duration
FROM weekly_classes AS weekly_class
JOIN modules AS module ON module.name = weekly_class.module_name
CROSS JOIN LATERAL generate_series(
    weekly_class.first_meeting,
    weekly_class.last_meeting::timestamp,
    INTERVAL '7 days'
) AS meeting(start_time);
