import argus
import gleam/io

pub fn main() {
  case argus.hasher() |> argus.hash("demo-password") {
    Ok(argus.HashOutput(_, encoded_hash)) -> io.println(encoded_hash)
    Error(_) -> panic
  }
}
