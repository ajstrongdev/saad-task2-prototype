SELECT classes.id, modules.name, classes.class_type,
    to_char(classes.start_time, 'YYYY-MM-DD HH24:MI'),
    to_char(classes.end_time, 'YYYY-MM-DD HH24:MI')
FROM enrollments
JOIN modules ON modules.course_id = enrollments.course_id
JOIN classes ON classes.module_id = modules.id
WHERE enrollments.user_id = $1 AND classes.start_time > CURRENT_TIMESTAMP
ORDER BY classes.start_time ASC
LIMIT 1;
