import aoc_2026
import gleam/int
import gleam/list
import gleam/option.{Some}
import gleam/regexp.{Match}
import gleam/set
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(5)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> Int {
  let commands = input |> parse

  let possible_times =
    commands
    |> list.fold(set.new(), fn(acc, button) {
      acc |> set.insert(press(0, button))
    })

  let possible_times =
    commands
    |> tuples(2)
    |> list.fold(possible_times, fn(acc, buttons) {
      acc |> set.insert(run(buttons))
    })

  let possible_times =
    commands
    |> tuples(3)
    |> list.fold(possible_times, fn(acc, buttons) {
      acc |> set.insert(run(buttons))
    })

  possible_times
  |> set.to_list
  |> list.reduce(int.add)
  |> aoc_2026.unwrap_panic
}

pub fn part2(_input: String) -> Int {
  0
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

fn run(buttons: List(Command)) -> Int {
  buttons
  |> list.fold(0, fn(acc, button) { press(acc, button) })
}

fn press(curr: Int, button: Command) -> Int {
  case button {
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

pub fn tuples(items: List(a), k: Int) -> List(List(a)) {
  case k {
    k if k <= 0 -> [[]]
    _ -> {
      use x <- list.flat_map(items)
      use rest <- list.map(tuples(items, k - 1))
      [x, ..rest]
    }
  }
}
