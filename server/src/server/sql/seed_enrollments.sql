INSERT INTO enrollments (user_id, course_id, enrolled_at) VALUES
    ((SELECT id FROM users WHERE email = 'student_1@example.com'), (SELECT id FROM courses WHERE name = 'Mathematics'), NOW()),
    ((SELECT id FROM users WHERE email = 'student_2@example.com'), (SELECT id FROM courses WHERE name = 'Software Engineering'), NOW()),
    ((SELECT id FROM users WHERE email = 'student_3@example.com'), (SELECT id FROM courses WHERE name = 'Software Engineering'), NOW());
