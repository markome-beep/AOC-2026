import day08
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn part1_test() {
  assert day08.part1(
      "Seed: abcde
Password start: 60
Password length: 8",
    )
    == "dceacbed"
}

pub fn part2_test() {
  assert day08.part2(
      "Seed: abcde
Password start: 60
Password length: 8",
    )
    == "edebcaac"
}
