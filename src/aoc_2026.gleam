import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile.{type FileError}

pub fn main() -> Nil {
  io.println("Hello from aoc_2026!")
}

pub fn read_day(day: Int) -> Result(String, FileError) {
  let day =
    day
    |> int.to_string
    |> string.pad_start(to: 2, with: "0")

  let filepath = "./input/day" <> day <> ".input"
  echo filepath

  simplifile.read(from: filepath) |> result.map(fn(s) { s |> string.trim })
}

pub fn echo_ints(numbers: List(Int)) -> List(Int) {
  let formatted =
    numbers
    |> list.map(int.to_string)
    |> string.join(", ")

  io.println("[" <> formatted <> "]")
  numbers
}

pub fn unwrap_panic_msg(result: Result(ok, err), msg: a) -> ok {
  result
  |> result.lazy_unwrap(fn() {
    echo msg
    panic
  })
}

pub fn unwrap_panic(result: Result(ok, err)) -> ok {
  result
  |> result.lazy_unwrap(fn() { panic })
}

pub fn bool_to_int(b: Bool) -> Int {
  case b {
    True -> 1
    False -> 0
  }
}

pub fn until_stable(x: a, f: fn(a) -> a) -> a {
  let next = f(x)
  case next == x {
    True -> x
    False -> until_stable(next, f)
  }
}
