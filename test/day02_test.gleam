import day02
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

// gleeunit test functions end in `_test`
pub fn part1_1_test() {
  assert day02.part1("roygbv") == 11
}

pub fn part1_2_test() {
  assert day02.part1("vbgyor") == 30
}

pub fn part1_3_test() {
  assert day02.part1("vvvvvv") == 35
}

pub fn part2_1_test() {
  assert day02.part2("vrvbvg") == 33
}

pub fn part2_2_test() {
  assert day02.part2("groovyyoyo") == 55
}

pub fn part2_3_test() {
  assert day02.part2("roygbvroygbvroygbv") == 103
}

pub fn part2_extra_greedy_1_test() {
  assert day02.part2_extra_greedy("vrvbvg") == 33
}

pub fn part2_extra_greedy_2_test() {
  assert day02.part2_extra_greedy("groovyyoyo") == 55
}

pub fn part2_extra_greedy_3_test() {
  assert day02.part2_extra_greedy("roygbvroygbvroygbv") == 103
}
