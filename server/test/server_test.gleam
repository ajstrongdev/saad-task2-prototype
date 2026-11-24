import gleam/erlang/process
import gleam/http
import gleam/http/response
import gleam/json
import gleam/string
import gleeunit
import pog
import server/handler/auth
import server/handler/health
import server/router
import wisp/simulate

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn hello_world_test() {
  let name = "Joe"
  let greeting = "Hello, " <> name <> "!"

  assert greeting == "Hello, Joe!"
}

pub fn get_health_test() {
  let response = health.handler(simulate.request(http.Get, "/health"))
  assert response.status == 200
  assert simulate.read_body(response) == "{\"status\": \"ok\"}"
}

fn test_db() -> pog.Connection {
  pog.named_connection(process.new_name("auth_test_pool"))
}

pub fn login_requires_post_test() {
  let response =
    auth.login_handler(simulate.request(http.Get, "/auth/login"), test_db())
  assert response.status == 405
}

pub fn register_requires_post_test() {
  let response =
    auth.register_handler(
      simulate.request(http.Get, "/auth/register"),
      test_db(),
    )
  assert response.status == 405
}

pub fn register_rejects_short_password_test() {
  let request =
    simulate.request(http.Post, "/auth/register")
    |> simulate.json_body(
      json.object([
        #("email", json.string("test@example.com")),
        #("password", json.string("short")),
      ]),
    )
  let response = auth.register_handler(request, test_db())
  assert response.status == 400
  assert string.contains(simulate.read_body(response), "at least 8 characters")
}

pub fn cors_preflight_test() {
  let request = simulate.request(http.Options, "/auth/register")
  let context = router.Context(test_db(), "http://localhost:3000")
  let response = router.handle_request(request, context)
  assert response.status == 204
  assert response.get_header(response, "access-control-allow-origin")
    == Ok("http://localhost:3000")
  assert response.get_header(response, "access-control-allow-credentials")
    == Ok("true")
}

pub fn login_rejects_missing_password_test() {
  let request =
    simulate.request(http.Post, "/auth/login")
    |> simulate.json_body(
      json.object([#("email", json.string("test@example.com"))]),
    )
  let response = auth.login_handler(request, test_db())
  assert response.status == 400
}

pub fn login_rejects_empty_credentials_test() {
  let request =
    simulate.request(http.Post, "/auth/login")
    |> simulate.json_body(
      json.object([
        #("email", json.string("  ")),
        #("password", json.string("")),
      ]),
    )
  let response = auth.login_handler(request, test_db())
  assert response.status == 400
}

pub fn me_requires_get_test() {
  let response =
    auth.user_handler(simulate.request(http.Post, "/auth/me"), test_db())
  assert response.status == 405
}

pub fn me_requires_session_cookie_test() {
  let response =
    auth.user_handler(simulate.request(http.Get, "/auth/me"), test_db())
  assert response.status == 401
}

pub fn me_rejects_malformed_session_cookie_test() {
  let request =
    simulate.request(http.Get, "/auth/me")
    |> simulate.header("cookie", "session=not-base64!!")
  let response = auth.user_handler(request, test_db())
  assert response.status == 401
}

pub fn logout_requires_post_test() {
  let response =
    auth.logout_handler(simulate.request(http.Get, "/auth/logout"), test_db())
  assert response.status == 405
}

pub fn logout_without_session_clears_cookie_test() {
  let response =
    auth.logout_handler(simulate.request(http.Post, "/auth/logout"), test_db())
  assert response.status == 204
  let assert Ok(cookie) = response.get_header(response, "set-cookie")
  assert string.contains(cookie, "session=")
  assert string.contains(cookie, "Max-Age=0")
}

pub fn logout_with_malformed_cookie_clears_cookie_test() {
  let request =
    simulate.request(http.Post, "/auth/logout")
    |> simulate.header("cookie", "session=not-base64!!")
  let response = auth.logout_handler(request, test_db())
  assert response.status == 204
}
