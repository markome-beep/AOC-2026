import aoc_2026
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/order.{type Order}
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(1)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> Int {
  solve(input, order.negate)
}

pub fn part2(input: String) -> Int {
  solve(input, fn(a) { a })
}

fn solve(input: String, order: fn(Order) -> Order) -> Int {
  input
  |> parse
  |> frequencies
  |> list.sort(by: fn(a, b) { int.compare(a.1, b.1) |> order })
  |> list.take(up_to: 3)
  |> list.fold(1, fn(a, b) { a * b.0 })
}

fn parse(input: String) -> List(Int) {
  input
  |> string.split(on: "\n")
  |> list.filter_map(fn(line) { line |> string.trim |> int.parse })
}

fn frequencies(values: List(key)) -> List(#(key, Int)) {
  values
  |> list.fold(dict.new(), fn(acc, v) {
    fn(v) {
      case v {
        Some(i) -> i + 1
        None -> 1
      }
    }
    |> dict.upsert(acc, v, _)
  })
  |> dict.to_list
}
