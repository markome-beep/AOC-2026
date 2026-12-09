import aoc_2026
import gleam/int
import gleam/io
import gleam/list
import gleam/set.{type Set}
import gleam/string
import glearray.{type Array}

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(9)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> Int {
  let pcb =
    input
    |> parse
    |> debug_pcb
    |> aoc_2026.until_stable(force)
  0
}

pub fn part2(input: String) -> Int {
  todo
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

type Direction {
  Up
  Down
  Left
  Right
}

fn compatibility(trace: Trace, direction: Direction) -> Int {
  case trace, direction {
    Vertical, Up | TopLeft, Up | TopRight, Up -> 0b0000
    Horizontal, _ -> todo
    TopLeft, _ -> todo
    TopRight, _ -> todo
    BottomLeft, _ -> todo
    BottomRight, _ -> todo
    Broken, _ -> todo
    Blocked, _ -> todo
    Vertical, Down -> todo
    Vertical, Left -> todo
    Vertical, Right -> todo
  }
}

type PCB {
  PCB(width: Int, height: Int, data: Array(Trace))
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
    |> glearray.from_list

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
      |> glearray.get(r * pcb.width + c)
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
  pcb
}
