import day06
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn part1_test() {
  assert day06.part1(
      "7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3",
    )
    == 6
}
