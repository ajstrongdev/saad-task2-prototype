//// This module contains the code to run the sql queries defined in
//// `./src/server/sql`.
//// > 🐿️ This module was generated automatically using v4.7.0 of
//// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
////

import gleam/dynamic/decode
import pog

/// A row you get from running the `create_session` query
/// defined in `./src/server/sql/create_session.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type CreateSessionRow {
  CreateSessionRow(id: Int)
}

/// Runs the `create_session` query
/// defined in `./src/server/sql/create_session.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn create_session(
  db: pog.Connection,
  arg_1: Int,
  arg_2: String,
) -> Result(pog.Returned(CreateSessionRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, decode.int)
    decode.success(CreateSessionRow(id:))
  }

  "INSERT INTO sessions (user_id, token_hash, expires) VALUES ($1, $2, CURRENT_TIMESTAMP + INTERVAL '3 days') RETURNING id;"
  |> pog.query
  |> pog.parameter(pog.int(arg_1))
  |> pog.parameter(pog.text(arg_2))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// A row you get from running the `create_user` query
/// defined in `./src/server/sql/create_user.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type CreateUserRow {
  CreateUserRow(id: Int)
}

/// Runs the `create_user` query
/// defined in `./src/server/sql/create_user.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn create_user(
  db: pog.Connection,
  arg_1: String,
  arg_2: String,
) -> Result(pog.Returned(CreateUserRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, decode.int)
    decode.success(CreateUserRow(id:))
  }

  "INSERT INTO users (email, password_hash, created_at) VALUES ($1, $2, CURRENT_TIMESTAMP) ON CONFLICT DO NOTHING RETURNING id;"
  |> pog.query
  |> pog.parameter(pog.text(arg_1))
  |> pog.parameter(pog.text(arg_2))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// A row you get from running the `delete_session` query
/// defined in `./src/server/sql/delete_session.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type DeleteSessionRow {
  DeleteSessionRow(id: Int)
}

/// Runs the `delete_session` query
/// defined in `./src/server/sql/delete_session.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn delete_session(
  db: pog.Connection,
  token_hash: String,
) -> Result(pog.Returned(DeleteSessionRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, decode.int)
    decode.success(DeleteSessionRow(id:))
  }

  "DELETE FROM sessions WHERE token_hash = $1 RETURNING id;
"
  |> pog.query
  |> pog.parameter(pog.text(token_hash))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// A row you get from running the `get_current_user` query
/// defined in `./src/server/sql/get_current_user.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type GetCurrentUserRow {
  GetCurrentUserRow(id: Int, email: String)
}

/// Runs the `get_current_user` query
/// defined in `./src/server/sql/get_current_user.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn get_current_user(
  db: pog.Connection,
  sessions_token_hash: String,
) -> Result(pog.Returned(GetCurrentUserRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, decode.int)
    use email <- decode.field(1, decode.string)
    decode.success(GetCurrentUserRow(id:, email:))
  }

  "SELECT users.id, users.email
FROM sessions
JOIN users ON users.id = sessions.user_id
WHERE sessions.token_hash = $1 AND sessions.expires > CURRENT_TIMESTAMP
LIMIT 1;
"
  |> pog.query
  |> pog.parameter(pog.text(sessions_token_hash))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

pub type GetStudentAttendanceRow {
  GetStudentAttendanceRow(
    id: Int,
    module: String,
    class_type: String,
    start_time: String,
    end_time: String,
    present: Bool,
  )
}

pub fn get_student_attendance(
  db: pog.Connection,
  user_id: Int,
) -> Result(pog.Returned(GetStudentAttendanceRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, decode.int)
    use module <- decode.field(1, decode.string)
    use class_type <- decode.field(2, decode.string)
    use start_time <- decode.field(3, decode.string)
    use end_time <- decode.field(4, decode.string)
    use present <- decode.field(5, decode.bool)
    decode.success(GetStudentAttendanceRow(id:, module:, class_type:, start_time:, end_time:, present:))
  }

  "SELECT classes.id, modules.name, classes.class_type,
    to_char(classes.start_time, 'YYYY-MM-DD HH24:MI'),
    to_char(classes.end_time, 'YYYY-MM-DD HH24:MI'),
    COALESCE(attendance.present, FALSE)
  FROM enrollments
  JOIN courses ON courses.id = enrollments.course_id
  JOIN modules ON modules.course_id = courses.id
  JOIN classes ON classes.module_id = modules.id
  LEFT JOIN attendance ON attendance.class_id = classes.id AND attendance.user_id = enrollments.user_id
  WHERE enrollments.user_id = $1 AND classes.end_time <= CURRENT_TIMESTAMP
  ORDER BY classes.start_time DESC;"
  |> pog.query
  |> pog.parameter(pog.int(user_id))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

pub type GetNextClassRow {
  GetNextClassRow(
    id: Int,
    module: String,
    class_type: String,
    start_time: String,
    end_time: String,
  )
}

pub fn get_next_class(
  db: pog.Connection,
  user_id: Int,
) -> Result(pog.Returned(GetNextClassRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, decode.int)
    use module <- decode.field(1, decode.string)
    use class_type <- decode.field(2, decode.string)
    use start_time <- decode.field(3, decode.string)
    use end_time <- decode.field(4, decode.string)
    decode.success(GetNextClassRow(id:, module:, class_type:, start_time:, end_time:))
  }

  "SELECT classes.id, modules.name, classes.class_type,
    to_char(classes.start_time, 'YYYY-MM-DD HH24:MI'),
    to_char(classes.end_time, 'YYYY-MM-DD HH24:MI')
  FROM enrollments
  JOIN modules ON modules.course_id = enrollments.course_id
  JOIN classes ON classes.module_id = modules.id
  WHERE enrollments.user_id = $1 AND classes.start_time > CURRENT_TIMESTAMP
  ORDER BY classes.start_time ASC
  LIMIT 1;"
  |> pog.query
  |> pog.parameter(pog.int(user_id))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// A row you get from running the `get_user_by_email` query
/// defined in `./src/server/sql/get_user_by_email.sql`.
///
/// > 🐿️ This type definition was generated automatically using v4.7.0 of the
/// > [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub type GetUserByEmailRow {
  GetUserByEmailRow(id: Int, email: String, password_hash: String)
}

/// Runs the `get_user_by_email` query
/// defined in `./src/server/sql/get_user_by_email.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn get_user_by_email(
  db: pog.Connection,
  arg_1: String,
) -> Result(pog.Returned(GetUserByEmailRow), pog.QueryError) {
  let decoder = {
    use id <- decode.field(0, decode.int)
    use email <- decode.field(1, decode.string)
    use password_hash <- decode.field(2, decode.string)
    decode.success(GetUserByEmailRow(id:, email:, password_hash:))
  }

  "SELECT id, email, password_hash FROM users WHERE email = $1;"
  |> pog.query
  |> pog.parameter(pog.text(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `seed_attendance` query
/// defined in `./src/server/sql/seed_attendance.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn seed_attendance(
  db: pog.Connection,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "INSERT INTO attendance (class_id, user_id, present, recorded_at)
SELECT classes.id, enrollments.user_id,
    (ROW_NUMBER() OVER (PARTITION BY enrollments.user_id ORDER BY classes.start_time) % 10) <> 0,
    classes.start_time
FROM enrollments
JOIN courses ON courses.id = enrollments.course_id
JOIN modules ON modules.course_id = courses.id
JOIN classes ON classes.module_id = modules.id
WHERE classes.start_time <= CURRENT_TIMESTAMP
ON CONFLICT DO NOTHING;
"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `seed_classes` query
/// defined in `./src/server/sql/seed_classes.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn seed_classes(
  db: pog.Connection,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "WITH weekly_classes (module_name, class_type, first_meeting, last_meeting, duration) AS (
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
"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `seed_courses` query
/// defined in `./src/server/sql/seed_courses.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn seed_courses(
  db: pog.Connection,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "INSERT INTO courses (name, description, course_leader, created_at) VALUES
    ('Mathematics', 'A course on mathematical concepts and techniques', (SELECT id FROM users WHERE email = 'tutor_1@example.com'), CURRENT_TIMESTAMP),
    ('Software Engineering', 'A course on software development methodologies and practices', (SELECT id FROM users WHERE email = 'tutor_2@example.com'), CURRENT_TIMESTAMP);"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `seed_enrollments` query
/// defined in `./src/server/sql/seed_enrollments.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn seed_enrollments(
  db: pog.Connection,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "INSERT INTO enrollments (user_id, course_id, enrolled_at) VALUES
    ((SELECT id FROM users WHERE email = 'student_1@example.com'), (SELECT id FROM courses WHERE name = 'Mathematics'), NOW()),
    ((SELECT id FROM users WHERE email = 'student_2@example.com'), (SELECT id FROM courses WHERE name = 'Software Engineering'), NOW()),
    ((SELECT id FROM users WHERE email = 'student_3@example.com'), (SELECT id FROM courses WHERE name = 'Software Engineering'), NOW());
"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `seed_modules` query
/// defined in `./src/server/sql/seed_modules.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn seed_modules(
  db: pog.Connection,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "INSERT INTO modules (course_id, name, description, year, module_leader, created_at) VALUES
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
)"
  |> pog.query
  |> pog.returning(decoder)
  |> pog.execute(db)
}

/// Runs the `seed_users` query
/// defined in `./src/server/sql/seed_users.sql`.
///
/// > 🐿️ This function was generated automatically using v4.7.0 of
/// > the [squirrel package](https://github.com/giacomocavalieri/squirrel).
///
pub fn seed_users(
  db: pog.Connection,
  arg_1: String,
) -> Result(pog.Returned(Nil), pog.QueryError) {
  let decoder = decode.map(decode.dynamic, fn(_) { Nil })

  "INSERT INTO users (email, password_hash, first_name, last_name, year, created_at)
VALUES
    ('student_1@example.com', $1, 'Johannes', 'Smith', 1, CURRENT_TIMESTAMP),
    ('student_2@example.com', $1, 'Jordan', 'Smeeth', 1, CURRENT_TIMESTAMP),
    ('student_3@example.com', $1, 'Roberto', 'Sneeth', 4, CURRENT_TIMESTAMP),
    ('tutor_1@example.com', $1, 'Leena', 'Sceeth', NULL, CURRENT_TIMESTAMP),
    ('tutor_2@example.com', $1, 'Micheal', 'Smiith', NULL, CURRENT_TIMESTAMP),
    ('tutor_3@example.com', $1, 'Tonderai', 'Smits', NULL, CURRENT_TIMESTAMP),
    ('tutor_4@example.com', $1, 'Tonderai', 'Siths', NULL, CURRENT_TIMESTAMP);"
  |> pog.query
  |> pog.parameter(pog.text(arg_1))
  |> pog.returning(decoder)
  |> pog.execute(db)
}
