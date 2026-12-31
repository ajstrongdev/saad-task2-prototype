import gleam/http
import gleam/json
import gleam/list
import pog
import server/auth as session_auth
import server/sql
import wisp

fn get_user_attendance(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  case session_auth.current_user(req, db) {
    Error(session_auth.Unauthorized) ->
      wisp.json_response("{\"error\":\"Unauthorized\"}", 401)
    Error(session_auth.DatabaseError) -> wisp.internal_server_error()
    Ok(user) -> {
      case sql.get_student_attendance(db, user.id) {
        Error(_) -> wisp.internal_server_error()
        Ok(pog.Returned(_, rows)) -> {
          let records =
            rows
            |> list.map(fn(row) {
              json.object([
                #("id", json.int(row.id)),
                #("module", json.string(row.module)),
                #("classType", json.string(row.class_type)),
                #("startTime", json.string(row.start_time)),
                #("endTime", json.string(row.end_time)),
                #("present", json.bool(row.present)),
              ])
            })
          wisp.json_response(
            json.array(records, of: fn(value) { value }) |> json.to_string,
            200,
          )
        }
      }
    }
  }
}

fn get_next_class(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  case session_auth.current_user(req, db) {
    Error(session_auth.Unauthorized) ->
      wisp.json_response("{\"error\":\"Unauthorized\"}", 401)
    Error(session_auth.DatabaseError) -> wisp.internal_server_error()
    Ok(user) -> {
      case sql.get_next_class(db, user.id) {
        Error(_) -> wisp.internal_server_error()
        Ok(pog.Returned(_, rows)) -> {
          let classes =
            rows
            |> list.map(fn(row) {
              json.object([
                #("id", json.int(row.id)),
                #("module", json.string(row.module)),
                #("classType", json.string(row.class_type)),
                #("startTime", json.string(row.start_time)),
                #("endTime", json.string(row.end_time)),
              ])
            })
          wisp.json_response(
            json.array(classes, of: fn(value) { value }) |> json.to_string,
            200,
          )
        }
      }
    }
  }
}

pub fn handler(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  case req.method {
    http.Get -> get_user_attendance(req, db)
    _ -> wisp.method_not_allowed([http.Get])
  }
}

pub fn next_class_handler(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  case req.method {
    http.Get -> get_next_class(req, db)
    _ -> wisp.method_not_allowed([http.Get])
  }
}
