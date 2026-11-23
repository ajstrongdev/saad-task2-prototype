import argus
import gleam/dynamic/decode
import gleam/http
import gleam/json
import gleam/string
import pog
import server/sql
import wisp

type RegisterInput {
  RegisterInput(username: String, password: String)
}

fn register_user(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  use body <- wisp.require_json(req)

  let decoder = {
    use username <- decode.field("username", decode.string)
    use password <- decode.field("password", decode.string)
    decode.success(RegisterInput(username, password))
  }

  case decode.run(body, decoder) {
    Error(_) -> wisp.bad_request("Invalid request body")
    Ok(input) -> {
      let username = string.trim(input.username)
      case string.is_empty(username) || string.is_empty(input.password) {
        True -> wisp.bad_request("Username or password cannot be empty.")
        False -> {
          case argus.hasher() |> argus.hash(input.password) {
            Error(_) -> wisp.internal_server_error()
            Ok(argus.HashOutput(_, encoded_hash)) -> {
              case sql.create_user(db, username, encoded_hash) {
                Ok(pog.Returned(_, [user, ..])) -> {
                  wisp.json_response(
                    json.object([
                      #("id", json.int(user.id)),
                      #("username", json.string(username)),
                    ])
                      |> json.to_string,
                    201,
                  )
                }
                Ok(pog.Returned(_, [])) -> wisp.internal_server_error()
                Error(_) -> wisp.internal_server_error()
              }
            }
          }
        }
      }
    }
  }
}

pub fn register_handler(
  req: wisp.Request,
  db: pog.Connection,
) -> wisp.Response {
  case req.method {
    http.Post -> register_user(req, db)
    _ -> wisp.method_not_allowed([http.Post])
  }
}

pub fn login_handler(_req: wisp.Request, _db: pog.Connection) -> wisp.Response {
  // Implement the login logic here
  wisp.not_found()
}
