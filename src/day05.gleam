import aoc_2026
import gleam/int
import gleam/list
import gleam/option.{Some}
import gleam/regexp.{Match}
import gleam/set.{type Set}
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(5)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> Int {
  let commands = input |> parse

  set.from_list([0])
  |> step(commands)
  |> step(commands)
  |> step(commands)
  |> set.to_list
  |> list.reduce(int.add)
  |> aoc_2026.unwrap_panic
}

pub fn part2(input: String) -> Int {
  let commands = input |> parse

  set.from_list([0])
  |> until_stable(fn(times) {
    step(times, commands) |> set.filter(fn(time) { time <= 9999 })
  })
  |> set.to_list
  |> list.reduce(int.add)
  |> aoc_2026.unwrap_panic
}

type Command {
  Num(Int)
  Mul(Int)
  Div(Int)
  Change(String, String)
  Oct
  Bksp
}

fn parse(input: String) -> List(Command) {
  let assert Ok(re) =
    regexp.from_string(
      "\\[(\\d+)\\]"
      <> "|"
      <> "\\[\\*(\\d+)\\]"
      <> "|"
      <> "\\[/(\\d+)\\]"
      <> "|"
      <> "\\[(\\d+)->(\\d+)\\]"
      <> "|"
      <> "\\[(oct)\\]"
      <> "|"
      <> "\\[(bksp)\\]",
    )
  re
  |> regexp.scan(input)
  |> list.map(fn(match) {
    case match {
      Match(content: _, submatches: [Some(n)]) ->
        Num(n |> int.parse |> aoc_2026.unwrap_panic)

      Match(content: _, submatches: [_, Some(n)]) ->
        Mul(n |> int.parse |> aoc_2026.unwrap_panic)

      Match(content: _, submatches: [_, _, Some(n)]) ->
        Div(n |> int.parse |> aoc_2026.unwrap_panic)

      Match(content: _, submatches: [_, _, _, Some(from), Some(to)]) ->
        Change(from, to)

      Match(content: "[oct]", submatches: _) -> Oct

      Match(content: "[bksp]", submatches: _) -> Bksp

      a -> {
        panic as { "Unknown Parse" <> a |> string.inspect }
      }
    }
  })
}

fn press(curr: Int, btn: Command) -> Int {
  case btn {
    Num(n) -> curr * 10 + n
    Mul(n) -> curr * n
    Div(n) -> curr / n
    Change(from, to) ->
      curr
      |> int.to_string
      |> string.replace(each: from, with: to)
      |> int.parse
      |> aoc_2026.unwrap_panic
    Oct ->
      curr
      |> int.to_base8
      |> int.parse
      |> aoc_2026.unwrap_panic
    Bksp -> curr / 10
  }
}

fn step(times: Set(Int), btns: List(Command)) -> Set(Int) {
  use acc, x <- set.fold(times, set.new())
  use acc, y <- list.fold(btns, acc)
  set.insert(acc, press(x, y))
}

fn until_stable(x: a, f: fn(a) -> a) -> a {
  let next = f(x)
  case next == x {
    True -> x
    False -> until_stable(next, f)
  }
}
