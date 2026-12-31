import argus
import envoy
import gleam/http
import gleam/http/request
import pog
import server/sql
import wisp

fn seed_db(db: pog.Connection) -> wisp.Response {
  case argus.hasher() |> argus.hash("password") {
    Error(_) -> wisp.internal_server_error()
    Ok(argus.HashOutput(_, encoded_hash)) -> {
      case sql.seed_users(db, encoded_hash) {
        Error(_) -> wisp.internal_server_error()
        Ok(_) ->
          case sql.seed_courses(db) {
            Error(_) -> wisp.internal_server_error()
            Ok(_) ->
              case sql.seed_modules(db) {
                Error(_) -> wisp.internal_server_error()
                Ok(_) ->
                  case sql.seed_classes(db) {
                    Error(_) -> wisp.internal_server_error()
                    Ok(_) ->
                      case sql.seed_enrollments(db) {
                        Error(_) -> wisp.internal_server_error()
                        Ok(_) -> case sql.seed_attendance(db) {
                          Error(_) -> wisp.internal_server_error()
                          Ok(_) -> wisp.json_response(
                            "{\"message\":\"Database seeded successfully\"}",
                            200,
                          )
                        }
                      }
                  }
              }
          }
      }
    }
  }
}

pub fn handler(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  case req.method {
    http.Post -> {
      case envoy.get("SEED_API_KEY") {
        Ok(key) if key != "" -> {
          case request.get_header(req, "authorization") {
            Ok(value) if value == "Bearer " <> key -> seed_db(db)
            _ -> wisp.json_response("{\"error\":\"Unauthorized\"}", 401)
          }
        }
        _ -> wisp.internal_server_error()
      }
    }
    _ -> wisp.method_not_allowed([http.Post])
  }
}
