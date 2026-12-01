import aoc_2026
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/order.{type Order}
import gleam/result
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(1)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> Int {
  input
  |> string.split(on: "\n")
  |> list.map(int.parse)
  |> result.values
  |> count
  |> top_n(3, fn(a, b) { int.compare(b, a) })
  |> list.fold(1, fn(a, b) { a * b })
}

pub fn part2(input: String) -> Int {
  input
  |> string.split(on: "\n")
  |> list.map(int.parse)
  |> result.values
  |> count
  |> top_n(3, int.compare)
  |> list.fold(1, fn(a, b) { a * b })
}

pub fn count(values: List(key)) -> dict.Dict(key, Int) {
  count_loop(dict.new(), values)
}

fn count_loop(
  acc: dict.Dict(key, Int),
  values: List(key),
) -> dict.Dict(key, Int) {
  let increment = fn(x) {
    case x {
      Some(i) -> i + 1
      None -> 0
    }
  }

  case values {
    [] -> acc
    [first, ..rest] -> {
      dict.upsert(acc, first, increment)
      |> count_loop(rest)
    }
  }
}

pub fn top_n(
  values: dict.Dict(key, Int),
  n: Int,
  comp: fn(Int, Int) -> Order,
) -> List(key) {
  values
  |> dict.to_list
  |> list.sort(by: fn(a, b) { comp(a.1, b.1) })
  |> list.take(up_to: n)
  |> list.map(fn(pair) { pair.0 })
}
