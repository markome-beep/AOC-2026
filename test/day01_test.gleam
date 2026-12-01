import day01
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

// gleeunit test functions end in `_test`
pub fn part1_test() {
  let input =
    "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
"
  assert day01.part1(input) == 186_276
}

pub fn part2_test() {
  let input =
    "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
"
  assert day01.part2(input) == 193_050
}
