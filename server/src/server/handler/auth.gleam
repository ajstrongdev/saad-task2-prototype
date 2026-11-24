import argus
import gleam/dynamic/decode
import gleam/http
import gleam/json
import gleam/string
import pog
import server/auth as session_auth
import server/sql
import wisp

type RegisterInput {
  RegisterInput(email: String, password: String)
}

type LoginInput {
  LoginInput(email: String, password: String)
}

fn invalid_credentials() -> wisp.Response {
  wisp.json_response("{\"error\":\"Invalid email or password\"}", 401)
}

fn unauthorized() -> wisp.Response {
  wisp.json_response("{\"error\":\"Unauthorized\"}", 401)
}

fn error_response(message: String, status: Int) -> wisp.Response {
  wisp.json_response(
    json.object([#("error", json.string(message))]) |> json.to_string,
    status,
  )
}

fn register_user(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  use body <- wisp.require_json(req)

  let decoder = {
    use email <- decode.field("email", decode.string)
    use password <- decode.field("password", decode.string)
    decode.success(RegisterInput(email, password))
  }

  case decode.run(body, decoder) {
    Error(_) -> error_response("Invalid request body", 400)
    Ok(input) -> {
      let email = input.email |> string.trim |> string.lowercase
      case
        string.is_empty(email) || string.is_empty(input.password),
        string.contains(email, "@"),
        string.length(input.password) >= 8
      {
        True, _, _ -> error_response("Email or password cannot be empty", 400)
        _, False, _ -> error_response("Enter a valid email", 400)
        _, _, False ->
          error_response("Password must be at least 8 characters", 400)
        False, True, True -> {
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
                Ok(pog.Returned(_, [])) ->
                  error_response(
                    "An account with this email already exists",
                    409,
                  )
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
      let email = input.email |> string.trim |> string.lowercase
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

fn create_login_session(
  req: wisp.Request,
  db: pog.Connection,
  user_id: Int,
  email: String,
) -> wisp.Response {
  let token = wisp.random_string(43)
  let token_hash = session_auth.hash_token(token)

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
  case req.method {
    http.Get -> {
      case session_auth.current_user(req, db) {
        Error(session_auth.Unauthorized) -> unauthorized()
        Error(session_auth.DatabaseError) -> wisp.internal_server_error()
        Ok(user) -> {
          wisp.json_response(
            json.object([
              #("id", json.int(user.id)),
              #("email", json.string(user.email)),
            ])
              |> json.to_string,
            200,
          )
        }
      }
    }
    _ -> wisp.method_not_allowed([http.Get])
  }
}

pub fn logout_handler(req: wisp.Request, db: pog.Connection) -> wisp.Response {
  case req.method {
    http.Post -> {
      case session_auth.clear_session(req, db) {
        Error(_) -> wisp.internal_server_error()
        Ok(_) ->
          wisp.no_content()
          |> wisp.set_cookie(req, "session", "", wisp.PlainText, 0)
      }
    }
    _ -> wisp.method_not_allowed([http.Post])
  }
}
