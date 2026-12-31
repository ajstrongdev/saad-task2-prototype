INSERT INTO attendance (class_id, user_id, present, recorded_at)
SELECT classes.id, enrollments.user_id,
    (ROW_NUMBER() OVER (PARTITION BY enrollments.user_id ORDER BY classes.start_time) % 10) <> 0,
    classes.start_time
FROM enrollments
JOIN courses ON courses.id = enrollments.course_id
JOIN modules ON modules.course_id = courses.id
JOIN classes ON classes.module_id = modules.id
WHERE classes.start_time <= CURRENT_TIMESTAMP
ON CONFLICT DO NOTHING;
