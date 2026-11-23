import argus
import gleam/bit_array
import gleam/crypto
import gleam/dynamic/decode
import gleam/http
import gleam/json
import gleam/string
import pog
import server/sql
import wisp

type RegisterInput {
  RegisterInput(email: String, password: String)
}

type LoginInput {
  LoginInput(email: String, password: String)
}

fn register_user(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  use body <- wisp.require_json(req)

  let decoder = {
    use email <- decode.field("email", decode.string)
    use password <- decode.field("password", decode.string)
    decode.success(RegisterInput(email, password))
  }

  case decode.run(body, decoder) {
    Error(_) -> wisp.bad_request("Invalid request body")
    Ok(input) -> {
      let email = string.trim(input.email)
      case string.is_empty(email) || string.is_empty(input.password) {
        True -> wisp.bad_request("email or password cannot be empty.")
        False -> {
          case argus.hasher() |> argus.hash(input.password) {
            Error(_) -> wisp.internal_server_error()
            Ok(argus.HashOutput(_, encoded_hash)) -> {
              case sql.create_user(db, email, encoded_hash) {
                Ok(pog.Returned(_, [user, ..])) -> {
                  wisp.json_response(
                    json.object([
                      #("id", json.int(user.id)),
                      #("email", json.string(email)),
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

fn authenticate_user(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  use body <- wisp.require_json(req)
  let decoder = {
    use email <- decode.field("email", decode.string)
    use password <- decode.field("password", decode.string)
    decode.success(LoginInput(email, password))
  }

  case decode.run(body, decoder) {
    Error(_) -> wisp.bad_request("Invalid request body")
    Ok(input) -> {
      let email = string.trim(input.email)
      case string.is_empty(email) || string.is_empty(input.password) {
        True -> wisp.bad_request("Email or password cannot be empty.")
        False -> {
          case sql.get_user_by_email(db, email) {
            Error(_) -> wisp.internal_server_error()
            Ok(pog.Returned(_, [])) -> invalid_credentials()
            Ok(pog.Returned(_, [user, ..])) -> {
              case argus.verify(user.password_hash, input.password) {
                Ok(True) -> create_login_session(req, db, user.id, email)
                Ok(False) -> invalid_credentials()
                Error(_) -> wisp.internal_server_error()
              }
            }
          }
        }
      }
    }
  }
}

fn invalid_credentials() -> wisp.Response {
  wisp.json_response("{\"error\":\"Invalid email or password\"}", 401)
}

fn create_login_session(
  req: wisp.Request,
  db: pog.Connection,
  user_id: Int,
  email: String,
) -> wisp.Response {
  let token = wisp.random_string(43)
  let token_hash =
    crypto.hash(crypto.Sha256, <<token:utf8>>)
    |> bit_array.base64_url_encode(False)

  case sql.create_session(db, user_id, token_hash) {
    Error(_) -> wisp.internal_server_error()
    Ok(pog.Returned(_, [])) -> wisp.internal_server_error()
    Ok(pog.Returned(_, [_session, ..])) -> {
      wisp.json_response(
        json.object([#("id", json.int(user_id)), #("email", json.string(email))])
          |> json.to_string,
        200,
      )
      |> wisp.set_cookie(
        req,
        "session",
        token,
        wisp.PlainText,
        3 * 24 * 60 * 60,
      )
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

pub fn login_handler(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  case req.method {
    http.Post -> authenticate_user(req, db)
    _ -> wisp.method_not_allowed([http.Post])
  }
}

pub fn user_handler(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  todo
}

pub fn logout_handler(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  todo
}
