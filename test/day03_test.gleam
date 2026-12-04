import day03
import gleam/list
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

// gleeunit test functions end in `_test`
pub fn part1_1_test() {
  let inputs = [
    "#...#
.....
.....
.....
#...#",
    ".#..#
.....
.....
.#..#
.....",
    "#.###
.##.#
##.##
.#.#.
.##.#",
  ]

  inputs
  |> list.each(fn(i) {
    assert day03.part1(i) == 1 as { "_Tree_\n" <> i }
  })
}

pub fn part1_2_test() {
  let inputs = [
    "#..#
.##.
.##.
#..#",
    "#...#
.....
..#.#
.....
#.#.#",
    "#...#..
.......
..#...#
.......
#...#..
.......
..#...#",
    ".##..
.##.#
.....
#.##.
..##.",
  ]

  inputs
  |> list.each(fn(i) {
    assert day03.part1(i) == 2 as { "_Tree_\n" <> i }
  })
}

pub fn part1_5_test() {
  let inputs = [
    "#.#.#
.....
#.#.#
.....
#.#.#",
  ]

  inputs
  |> list.each(fn(i) {
    assert day03.part1(i) == 5 as { "_Tree_\n" <> i }
  })
}

pub fn part1_30_test() {
  let inputs = [
    "#####
#####
#####
#####
#####",
  ]

  inputs
  |> list.each(fn(i) {
    assert day03.part1(i) == 30 as { "_Tree_\n" <> i }
  })
}

pub fn part2_1_test() {
  let inputs = [
    "#...#
.....
.....
.....
#...#",
    ".#...
....#
.....
#....
...#.",
    "..#..
.....
#...#
.....
..#..",
    "....#..
.......
#......
.......
......#
.......
..#....",
  ]

  inputs
  |> list.each(fn(i) {
    assert day03.part2(i) == 1 as { "_Tree_\n" <> i }
  })
}

pub fn part2_5_test() {
  let inputs = [
    "#.###
.##.#
##.##
.#.#.
.##.#",
  ]

  inputs
  |> list.each(fn(i) {
    assert day03.part2(i) == 5 as { "_Tree_\n" <> i }
  })
}

pub fn part2_6_test() {
  let inputs = [
    "#..#..#
.......
.......
#..#..#
.......
.......
#..#..#",
    "..#....
....#..
.#....#
...#...
#....#.
..#....
....#..",
  ]

  inputs
  |> list.each(fn(i) {
    assert day03.part2(i) == 6 as { "_Tree_\n" <> i }
  })
}

pub fn part2_196_test() {
  let inputs = [
    "#######
#######
#######
#######
#######
#######
#######",
  ]

  inputs
  |> list.each(fn(i) {
    assert day03.part2(i) == 196 as { "_Tree_\n" <> i }
  })
}
