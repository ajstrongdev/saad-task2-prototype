INSERT INTO users (email, password_hash, first_name, last_name, year, created_at)
VALUES
    ('student_1@example.com', $1, 'Johannes', 'Smith', 1, CURRENT_TIMESTAMP),
    ('student_2@example.com', $1, 'Jordan', 'Smeeth', 1, CURRENT_TIMESTAMP),
    ('student_3@example.com', $1, 'Roberto', 'Sneeth', 4, CURRENT_TIMESTAMP),
    ('tutor_1@example.com', $1, 'Leena', 'Sceeth', NULL, CURRENT_TIMESTAMP),
    ('tutor_2@example.com', $1, 'Micheal', 'Smiith', NULL, CURRENT_TIMESTAMP),
    ('tutor_3@example.com', $1, 'Tonderai', 'Smits', NULL, CURRENT_TIMESTAMP),
    ('tutor_4@example.com', $1, 'Tonderai', 'Siths', NULL, CURRENT_TIMESTAMP);