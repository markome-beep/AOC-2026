import aoc_2026
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/order
import gleam/pair
import gleam/result
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(2)
  echo part1(data)
  echo part2(data)
  echo part2_extra_greedy(data)
}

pub fn part1(input: String) -> Int {
  input
  |> parse_input
  |> walk
}

pub fn part2(input: String) -> Int {
  input
  |> parse_input
  |> list.sort(by: fn(a, b) {
    case a, b {
      0, 0 -> order.Eq
      0, _ -> order.Lt
      _, 0 -> order.Gt
      _, _ -> int.compare(b, a)
    }
  })
  |> walk
}

pub fn part2_extra_greedy(input: String) -> Int {
  let steps =
    input
    |> parse_input

  let end_color =
    steps
    |> list.filter(fn(n) { n != 0 })
    |> list.reduce(int.min)
    |> result.unwrap(6)

  steps
  |> list.length
  |> fn(l) { l * 6 - 6 + end_color }
}

const pattern = "roygbv"

fn parse_map() -> Dict(String, Int) {
  pattern
  |> string.to_graphemes
  |> list.index_fold(dict.new(), fn(acc, char, idx) {
    acc |> dict.insert(char, idx)
  })
}

fn parse_input(input: String) -> List(Int) {
  let loc_map = parse_map()

  input
  |> string.trim
  |> string.to_graphemes
  |> list.filter_map(dict.get(loc_map, _))
}

fn walk(prog: List(Int)) -> Int {
  prog
  |> list.fold(#(0, 0), fn(acc, v) { #(v, acc.1 + { v - acc.0 + 5 } % 6 + 1) })
  |> pair.second
}
