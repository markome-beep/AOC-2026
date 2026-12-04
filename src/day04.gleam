import aoc_2026
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(4)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> Int {
  input
  |> string.split("\n")
  |> list.map(solve)
  |> list.reduce(int.add)
  |> aoc_2026.unwrap_panic
}

pub fn part2(input: String) -> Int {
  input |> string.replace(each: "\n", with: "") |> solve
}

fn solve(barcode: String) -> Int {
  let barcode = barcode |> string.to_graphemes
  int.range(from: 1, to: list.length(barcode) + 1, with: None, run: fn(acc, n) {
    case acc {
      Some(_) -> acc
      None -> {
        case check_n(n, barcode) {
          True -> Some(n)
          False -> None
        }
      }
    }
  })
  |> option.lazy_unwrap(fn() { panic as string.inspect(barcode) })
}

fn check_n(n: Int, barcode: List(String)) -> Bool {
  barcode
  |> list.index_map(fn(c, i) { #(i % n, c) })
  |> list.group(fn(p) { p.0 })
  |> dict.map_values(fn(_key, pairs) { list.map(pairs, fn(pair) { pair.1 }) })
  |> dict.fold(True, fn(acc, _key, colors) { acc && same(colors) })
}

fn same(colors: List(String)) -> Bool {
  case colors {
    [] -> True
    ["?", ..rest] -> same(rest)
    [c, ..rest] -> same_target(rest, c)
  }
}

fn same_target(colors: List(String), target: String) -> Bool {
  case colors {
    [] -> True
    ["?", ..rest] -> same_target(rest, target)
    [c, ..rest] -> {
      case c == target {
        True -> same_target(rest, target)
        False -> False
      }
    }
  }
}
