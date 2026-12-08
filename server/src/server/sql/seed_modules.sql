INSERT INTO modules (course_id, name, description, year, module_leader, created_at) VALUES
(
    (SELECT id FROM courses WHERE name = 'Mathematics'),
    'Applied Statistics',
    'A module on statistical methods and their applications',
    1,
    (SELECT id FROM users WHERE email = 'tutor_3@example.com'),
    CURRENT_TIMESTAMP
),
(
    (SELECT id FROM courses WHERE name = 'Software Engineering'),
    'Software Architecture and Design',
    'A module on software design principles and architectural patterns',
    4,
    (SELECT id FROM users WHERE email = 'tutor_4@example.com'),
    CURRENT_TIMESTAMP
),
(
    (SELECT id FROM courses WHERE name = 'Software Engineering'),
    'Databases and Systems Modelling',
    'A module on database design and system modeling techniques',
    1,
    (SELECT id FROM users WHERE email = 'tutor_2@example.com'),
    CURRENT_TIMESTAMP
)