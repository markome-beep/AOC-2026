import day05
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn part1_test() {
  assert day05.part1("[9] [*9] [/2] [1->9] [oct] [bksp]") == 4268
}

pub fn part2_test() {
  assert day05.part2("[9] [*9] [/2] [1->9] [oct] [bksp]") == 35_332_647
}
