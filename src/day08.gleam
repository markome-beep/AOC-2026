import aoc_2026
import gleam/float
import gleam/int
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(8)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> String {
  let #(seed, start, len) = input |> parse
  solve(seed, start, len, 0)
}

pub fn part2(input: String) -> String {
  let #(seed, start, len) = input |> parse
  solve_backwards(seed, start + 100_000_000_000_000, len)
}

fn parse(input: String) -> #(String, Int, Int) {
  let assert [seed, start, len, ..] = input |> string.split("\n")
  let seed = seed |> string.remove_prefix("Seed: ")
  let start =
    start
    |> string.remove_prefix("Password start: ")
    |> int.parse
    |> aoc_2026.unwrap_panic
  let len =
    len
    |> string.remove_prefix("Password length: ")
    |> int.parse
    |> aoc_2026.unwrap_panic

  #(seed, start, len)
}

fn solve(pass: String, start: Int, len: Int, n: Int) -> String {
  case n + string.length(pass) {
    a if a > start + len ->
      pass |> string.slice(at_index: start - n - 1, length: len)
    _ -> step(n, pass) |> solve(start, len, n + 1)
  }
}

fn step(n: Int, pass: String) -> String {
  let addition =
    pass |> string.slice(at_index: 0, length: n + 1) |> string.reverse
  let pass = pass |> string.drop_start(1)
  let pass = string.concat([pass, addition])
  pass
}

fn solve_backwards(pass: String, start: Int, len: Int) -> String {
  let pass_len = pass |> string.length
  use acc, i <- int.range(from: start - 1, to: len + start - 1, with: "")
  string.concat([
    acc,
    pass |> string.slice(at_index: step_backward(i, pass_len), length: 1),
  ])
}

fn step_backward(i: Int, pass_len: Int) -> Int {
  case i {
    i if i < pass_len -> i
    i -> step_backward(prev(i, pass_len), pass_len)
  }
}

fn prev(i: Int, pass_len: Int) -> Int {
  let n =
    { 8 * { i - pass_len } + 1 }
    |> int.square_root
    |> aoc_2026.unwrap_panic
    |> float.truncate
    |> int.add(1)
    |> int.divide(2)
    |> aoc_2026.unwrap_panic
  let k = i - pass_len - n * { n - 1 } / 2
  { 2 * n } - 2 - k
}
