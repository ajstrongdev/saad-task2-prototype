import gleam/http
import gleam/http/response
import pog
import server/handler/auth
import server/handler/health
import server/handler/attendance
import server/handler/seed
import wisp.{type Request, type Response}

pub type Context {
  Context(db: pog.Connection, client_origin: String)
}

pub fn handle_request(req: Request, ctx: Context) -> Response {
  let result = case req.method {
    http.Options -> wisp.no_content()
    _ ->
      case wisp.path_segments(req) {
        ["health"] -> health.handler(req)
        ["seed"] -> seed.handler(req, ctx.db)
        ["auth", "register"] -> auth.register_handler(req, ctx.db)
        ["auth", "login"] -> auth.login_handler(req, ctx.db)
        ["auth", "me"] -> auth.user_handler(req, ctx.db)
        ["auth", "logout"] -> auth.logout_handler(req, ctx.db)
        ["attendance"] -> attendance.handler(req, ctx.db)
        ["attendance", "next"] -> attendance.next_class_handler(req, ctx.db)
        _ -> wisp.not_found()
      }
  }

  result
  |> response.set_header("access-control-allow-origin", ctx.client_origin)
  |> response.set_header("access-control-allow-credentials", "true")
  |> response.set_header("access-control-allow-headers", "content-type")
  |> response.set_header("access-control-allow-methods", "GET, POST, OPTIONS")
  |> response.set_header("vary", "Origin")
}
