SELECT classes.id, modules.name, classes.class_type,
    to_char(classes.start_time, 'YYYY-MM-DD HH24:MI'),
    to_char(classes.end_time, 'YYYY-MM-DD HH24:MI'),
    COALESCE(attendance.present, FALSE)
FROM enrollments
JOIN courses ON courses.id = enrollments.course_id
JOIN modules ON modules.course_id = courses.id
JOIN classes ON classes.module_id = modules.id
LEFT JOIN attendance ON attendance.class_id = classes.id AND attendance.user_id = enrollments.user_id
WHERE enrollments.user_id = $1 AND classes.end_time <= CURRENT_TIMESTAMP
ORDER BY classes.start_time DESC;
