import aoc_2026
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import glearray.{type Array}

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(3)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> Int {
  let forest = input |> parse
  let max_square = int.min(forest.height, forest.width)

  int.range(1, max_square, 0, fn(acc, square) {
    acc
    + {
      all_coord_range(#(forest.width - square, forest.height - square))
      |> list.filter(fn(p) { get(forest, p) |> aoc_2026.unwrap_panic })
      |> list.fold(0, fn(acc, p) {
        acc + { check(forest, p, square) |> aoc_2026.bool_to_int }
      })
    }
  })
}

pub fn part2(input: String) -> Int {
  let forest = input |> parse

  all_coord_range(#(forest.width, forest.height))
  |> list.filter(fn(p) { get(forest, p) |> aoc_2026.unwrap_panic })
  // |> echo
  |> list.fold(0, fn(acc, tree) {
    // echo "Starting " <> string.inspect(tree)
    acc
    + {
      coord_range(from: #(tree.0 + 1, tree.1), to: #(
        forest.width,
        tree.1 + tree.0 + 1,
      ))
      // |> echo
      |> list.count(fn(tree2) {
        // echo "Checking " <> string.inspect(tree2)
        check_skew(forest, tree, tree2.0 - tree.0, tree2.1 - tree.1)
      })
    }
  })
}

type Forest {
  Forest(width: Int, height: Int, trees: Array(Bool))
}

fn parse(input: String) -> Forest {
  let lines = input |> string.split("\n")

  let height = lines |> list.length
  let width = lines |> list.first |> aoc_2026.unwrap_panic |> string.length
  let trees =
    input
    |> string.to_graphemes
    |> list.filter_map(fn(c) {
      case c {
        "\n" -> Error(Nil)
        "#" -> Ok(True)
        "." -> Ok(False)
        _ -> panic
      }
    })
    |> glearray.from_list
  let forest = Forest(width, height, trees)
  forest
}

fn get(forest: Forest, p: #(Int, Int)) -> Result(Bool, Nil) {
  let #(col, row) = p
  case col, row {
    col, row if col < 0 || row < 0 -> Error(Nil)
    col, row -> forest.trees |> glearray.get(forest.width * row + col)
  }
}

fn check(forest: Forest, p: #(Int, Int), square_size: Int) -> Bool {
  let #(col, row) = p
  forest
  |> get(#(col + square_size, row + square_size))
  |> aoc_2026.unwrap_panic
  && forest |> get(#(col, row + square_size)) |> aoc_2026.unwrap_panic
  && forest |> get(#(col + square_size, row)) |> aoc_2026.unwrap_panic
}

fn check_skew(
  forest: Forest,
  p: #(Int, Int),
  square_size: Int,
  skew: Int,
) -> Bool {
  let #(col, row) = p
  case col {
    col if col - skew < 0 -> {
      panic
    }
    _ -> Nil
  }

  forest
  |> get(#(col + square_size - skew, row + square_size + skew))
  |> result.unwrap(False)
  && forest |> get(#(col - skew, row + square_size)) |> result.unwrap(False)
  && forest |> get(#(col + square_size, row + skew)) |> result.unwrap(False)
}

pub fn coord_range(
  from start: #(Int, Int),
  to end: #(Int, Int),
) -> List(#(Int, Int)) {
  let #(x1, y1) = start
  let #(x2, y2) = end

  int.range(from: x1, to: x2, with: [], run: fn(acc, x) {
    int.range(from: y1, to: y2, with: acc, run: fn(inner_acc, y) {
      [#(x, y), ..inner_acc]
    })
  })
}

fn all_coord_range(to end: #(Int, Int)) {
  coord_range(from: #(0, 0), to: end)
}
