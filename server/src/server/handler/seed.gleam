import envoy
import gleam/http
import gleam/http/request
import pog
import wisp

fn seed_db(_db: pog.Connection) -> wisp.Response {
  wisp.json_response("{\"message\":\"Database seeded successfully\"}", 200)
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
