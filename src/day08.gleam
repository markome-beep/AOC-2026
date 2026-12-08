import aoc_2026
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
  solve(seed, start + 100_000_000_000_000, len, 0)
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
