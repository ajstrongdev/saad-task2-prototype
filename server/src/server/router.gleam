import pog
import server/handler/auth
import server/handler/health
import wisp.{type Request, type Response}

pub type Context {
  Context(db: pog.Connection)
}

pub fn handle_request(req: Request, ctx: Context) -> Response {
  case wisp.path_segments(req) {
    ["health"] -> health.handler(req)
    ["auth", "register"] -> auth.register_handler(req, ctx.db)
    ["auth", "login"] -> auth.login_handler(req, ctx.db)
    ["auth", "me"] -> auth.user_handler(req, ctx.db)
    ["auth", "logout"] -> auth.logout_handler(req, ctx.db)
    _ -> wisp.not_found()
  }
}
