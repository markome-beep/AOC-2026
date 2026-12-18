import aoc_2026
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(9)
  echo part1(data)
  echo part2(data)
}

pub fn pcb_cost(input: String) -> Int {
  input
  |> parse
  // |> debug_pcb
  |> print_time
}

pub fn part1(input: String) -> Int {
  input
  |> parse
  // |> debug_pcb
  |> aoc_2026.until_stable(force)
  // |> debug_pcb
  |> print_time
}

pub fn part2(_input: String) -> Int {
  0
}

type Trace {
  Vertical
  Horizontal
  BottomLeft
  BottomRight
  Broken
  Blocked
  TopRight
  TopLeft
}

type PCB {
  PCB(width: Int, height: Int, data: Dict(#(Int, Int), Trace))
}

// 0 4 1 ╭─╮ F-7
// 5   5 │ │ | |
// 2 4 3 ╰─╯ L-J
// 6 7  . #

fn parse(input: String) -> PCB {
  let width =
    input
    |> string.split("\n")
    |> list.first
    |> aoc_2026.unwrap_panic
    |> string.length
  let height = input |> string.split("\n") |> list.length
  let data =
    input
    |> string.to_graphemes
    |> list.filter_map(fn(s) {
      case s {
        "." -> Ok(Broken)
        "#" -> Ok(Blocked)
        "F" -> Ok(TopLeft)
        "7" -> Ok(TopRight)
        "L" -> Ok(BottomLeft)
        "J" -> Ok(BottomRight)
        "-" -> Ok(Horizontal)
        "|" -> Ok(Vertical)
        "\n" -> Error(Nil)
        a -> panic as { "Unknown char: " <> a }
      }
    })
    |> list.index_fold(dict.new(), fn(acc, elem, i) {
      acc |> dict.insert(#(i / width, i % width), elem)
    })

  PCB(width, height, data)
}

fn debug_pcb(pcb: PCB) -> PCB {
  {
    use acc, r <- int.range(0, pcb.height, "")
    let acc = acc <> "\n"
    use acc, c <- int.range(0, pcb.width, acc)
    acc
    <> case
      pcb.data
      |> dict.get(#(r, c))
      |> aoc_2026.unwrap_panic_msg("Out of Bounds")
    {
      Vertical -> "│"
      Horizontal -> "─"
      TopLeft -> "╭"
      TopRight -> "╮"
      BottomLeft -> "╰"
      BottomRight -> "╯"
      Broken -> "."
      Blocked -> "#"
    }
  }
  |> io.println
  pcb
}

fn force(pcb: PCB) -> PCB {
  force_loop(pcb, 0) |> aoc_2026.unwrap_panic_msg("Overconstrained Somewhere")
}

fn force_loop(pcb: PCB, i: Int) -> Result(PCB, Nil) {
  case i >= pcb.height * pcb.width {
    True -> Ok(pcb)
    False -> {
      let r = i / pcb.width
      let c = i % pcb.width

      let assert Ok(elem) = pcb.data |> dict.get(#(r, c))
        as "Row and Column were not found unexpectedly"

      case elem {
        Broken -> {
          let new_trace = get_neighbors(pcb, r, c) |> force_tile
          case new_trace {
            Ok(t) ->
              force_loop(
                PCB(..pcb, data: pcb.data |> dict.insert(#(r, c), t)),
                i + 1,
              )

            Error(Overconstrained) -> {
              #(r, c) |> echo
              get_neighbors(pcb, r, c) |> echo
              pcb |> debug_pcb
              Error(Nil)
            }

            Error(Underconstrained) -> force_loop(pcb, i + 1)
          }
        }
        _ -> force_loop(pcb, i + 1)
      }
    }
  }
}

type Tool {
  TCon
  FCon
  Maybe
}

fn get_neighbors(pcb: PCB, row: Int, col: Int) -> #(Tool, Tool, Tool, Tool) {
  let up = pcb.data |> dict.get(#(row - 1, col)) |> result.unwrap(Blocked)
  let up = case up {
    Blocked -> FCon
    Vertical | TopRight | TopLeft -> TCon
    Horizontal | BottomLeft | BottomRight -> FCon
    Broken -> Maybe
  }

  let down = pcb.data |> dict.get(#(row + 1, col)) |> result.unwrap(Blocked)
  let down = case down {
    Blocked -> FCon
    Vertical | BottomLeft | BottomRight -> TCon
    Horizontal | TopLeft | TopRight -> FCon
    Broken -> Maybe
  }

  let left = pcb.data |> dict.get(#(row, col - 1)) |> result.unwrap(Blocked)
  let left = case left {
    Blocked -> FCon
    Horizontal | TopLeft | BottomLeft -> TCon
    Vertical | TopRight | BottomRight -> FCon
    Broken -> Maybe
  }

  let right = pcb.data |> dict.get(#(row, col + 1)) |> result.unwrap(Blocked)
  let right = case right {
    Blocked -> FCon
    Horizontal | TopRight | BottomRight -> TCon
    Vertical | TopLeft | BottomLeft -> FCon
    Broken -> Maybe
  }

  #(up, down, left, right)
}

type ForceError {
  Underconstrained
  Overconstrained
}

fn force_tile(
  neighbors: #(Tool, Tool, Tool, Tool),
) -> Result(Trace, ForceError) {
  case neighbors {
    #(TCon, TCon, TCon, _)
    | #(TCon, TCon, _, TCon)
    | #(TCon, _, TCon, TCon)
    | #(_, TCon, TCon, TCon) -> Error(Overconstrained)

    #(FCon, FCon, FCon, _)
    | #(FCon, FCon, _, FCon)
    | #(FCon, _, FCon, FCon)
    | #(_, FCon, FCon, FCon) -> Error(Overconstrained)

    #(TCon, TCon, _, _) | #(_, _, FCon, FCon) -> Ok(Vertical)
    #(TCon, _, TCon, _) | #(_, FCon, _, FCon) -> Ok(BottomRight)
    #(TCon, _, _, TCon) | #(_, FCon, FCon, _) -> Ok(BottomLeft)
    #(_, TCon, TCon, _) | #(FCon, _, _, FCon) -> Ok(TopRight)
    #(_, TCon, _, TCon) | #(FCon, _, FCon, _) -> Ok(TopLeft)
    #(_, _, TCon, TCon) | #(FCon, FCon, _, _) -> Ok(Horizontal)

    _ -> Error(Underconstrained)
  }
}

fn print_time(pcb: PCB) -> Int {
  use acc, #(row, col), trace <- dict.fold(pcb.data, 0)
  let cost = case trace {
    Vertical -> 2
    Horizontal -> 3
    TopLeft -> 5
    TopRight -> 7
    BottomLeft -> 11
    BottomRight -> 13
    Broken -> 0
    Blocked -> 0
  }

  acc + cost * { 1 + row + col * 1000 }
}
