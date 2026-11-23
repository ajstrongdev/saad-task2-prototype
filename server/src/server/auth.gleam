import gleam/bit_array
import gleam/crypto
import pog
import server/sql
import wisp

pub type User {
  User(id: Int, email: String)
}

pub type AuthError {
  Unauthorized
  DatabaseError
}

pub fn hash_token(token: String) -> String {
  crypto.hash(crypto.Sha256, <<token:utf8>>)
  |> bit_array.base64_url_encode(False)
}

pub fn current_user(
  req: wisp.Request,
  db: pog.Connection,
) -> Result(User, AuthError) {
  case wisp.get_cookie(req, "session", wisp.PlainText) {
    Error(_) -> Error(Unauthorized)
    Ok(token) -> {
      case sql.get_current_user(db, hash_token(token)) {
        Error(_) -> Error(DatabaseError)
        Ok(pog.Returned(_, [])) -> Error(Unauthorized)
        Ok(pog.Returned(_, [user, ..])) ->
          Ok(User(id: user.id, email: user.email))
      }
    }
  }
}

pub fn clear_session(
  req: wisp.Request,
  db: pog.Connection,
) -> Result(Nil, AuthError) {
  case wisp.get_cookie(req, "session", wisp.PlainText) {
    Error(_) -> Ok(Nil)
    Ok(token) -> {
      case sql.delete_session(db, hash_token(token)) {
        Error(_) -> Error(DatabaseError)
        Ok(_) -> Ok(Nil)
      }
    }
  }
}
