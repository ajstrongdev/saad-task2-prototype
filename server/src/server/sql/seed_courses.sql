INSERT INTO courses (name, description, course_leader, created_at) VALUES
    ('Mathematics', 'A course on mathematical concepts and techniques', (SELECT id FROM users WHERE email = 'tutor_1@example.com'), CURRENT_TIMESTAMP),
    ('Software Engineering', 'A course on software development methodologies and practices', (SELECT id FROM users WHERE email = 'tutor_2@example.com'), CURRENT_TIMESTAMP);