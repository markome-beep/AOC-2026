import gleam/int
import gleam/io
import gleam/list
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

  simplifile.read(from: filepath)
}

pub fn echo_ints(numbers: List(Int)) -> List(Int) {
  let formatted =
    numbers
    |> list.map(int.to_string)
    |> string.join(", ")

  io.println("[" <> formatted <> "]")
  numbers
}
