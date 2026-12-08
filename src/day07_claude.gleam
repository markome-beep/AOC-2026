//// Day 7, solved as a system of linear equations.
////
//// Every line is a linear equation over point coordinates:
////
////   A is at x,y              ->  A          = (x, y)
////   A is dx,dy from B        ->  A - B      = (dx, dy)
////   A is between B and C     ->  2A - B - C = (0, 0)
////
//// The x and y axes never interact, so both share the same coefficients and
//// each row simply carries two constants. The system is solved with an
//// incremental, fraction-free Gauss-Jordan elimination over sparse rows.

import aoc_2026
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{Some}
import gleam/regexp.{Match}
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(7)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> #(Int, Int) {
  solve(input, "SHOVEL")
}

pub fn part2(input: String) -> #(Int, Int) {
  solve(input, "X")
}

/// `sum(coefficient * point) = (kx, ky)`
type Row {
  Row(terms: Dict(String, Int), kx: Int, ky: Int)
}

/// `pivots` maps each solved-for point to its row. Rows are kept fully
/// reduced: besides its own pivot, a row only mentions free points.
/// `uses` maps a free point to the pivots whose rows mention it, so we can
/// find the rows to update without scanning all of them.
type System {
  System(pivots: Dict(String, Row), uses: Dict(String, Set(String)))
}

fn solve(input: String, target: String) -> #(Int, Int) {
  let system =
    parse(input)
    // Simple equations first keeps the rows small while eliminating.
    |> list.sort(fn(a, b) {
      int.compare(dict.size(a.terms), dict.size(b.terms))
    })
    |> list.fold(System(dict.new(), dict.new()), add_equation)

  case dict.get(system.pivots, target) {
    Error(_) -> panic as { target <> " is not constrained by the input" }
    Ok(Row(terms:, kx:, ky:)) ->
      case dict.to_list(terms) {
        [#(_, c)] ->
          case kx % c, ky % c {
            0, 0 -> #(kx / c, ky / c)
            _, _ -> panic as { target <> " is not on integer coordinates" }
          }
        _ -> panic as { target <> " depends on unconstrained points" }
      }
  }
}

fn parse(input: String) -> List(Row) {
  let assert Ok(re_at) =
    regexp.from_string("^(\\w+) is at ([+-]?\\d+),([+-]?\\d+)$")
  let assert Ok(re_from) =
    regexp.from_string("^(\\w+) is ([+-]?\\d+),([+-]?\\d+) from (\\w+)$")
  let assert Ok(re_between) =
    regexp.from_string("^(\\w+) is between (\\w+) and (\\w+)$")

  use line <- list.map(string.split(input, "\n"))
  case
    regexp.scan(re_at, line),
    regexp.scan(re_from, line),
    regexp.scan(re_between, line)
  {
    [Match(submatches: [Some(a), Some(x), Some(y)], ..)], _, _ ->
      make_row([#(a, 1)], to_int(x), to_int(y))
    _, [Match(submatches: [Some(a), Some(dx), Some(dy), Some(b)], ..)], _ ->
      make_row([#(a, 1), #(b, -1)], to_int(dx), to_int(dy))
    _, _, [Match(submatches: [Some(a), Some(b), Some(c)], ..)] ->
      make_row([#(a, 2), #(b, -1), #(c, -1)], 0, 0)
    _, _, _ -> panic as { "Unparseable line: " <> line }
  }
}

fn to_int(s: String) -> Int {
  s |> string.replace("+", "") |> int.parse |> aoc_2026.unwrap_panic
}

/// Builds a row, summing repeated points (e.g. "A is between A and B").
fn make_row(terms: List(#(String, Int)), kx: Int, ky: Int) -> Row {
  let terms = {
    use acc, #(point, c) <- list.fold(terms, dict.new())
    use existing <- dict.upsert(acc, point)
    option.unwrap(existing, 0) + c
  }
  normalize(Row(dict.filter(terms, fn(_, c) { c != 0 }), kx, ky))
}

fn add_equation(system: System, row: Row) -> System {
  // Substitute every already-solved point, leaving only free points.
  let row = {
    use row, point, _ <- dict.fold(row.terms, row)
    case dict.get(system.pivots, point) {
      Ok(pivot_row) -> eliminate(row, pivot_row, point)
      Error(_) -> row
    }
  }

  case dict.is_empty(row.terms), row.kx, row.ky {
    // Redundant: already implied by earlier equations.
    True, 0, 0 -> system
    True, _, _ -> panic as "Inconsistent input"
    False, _, _ -> {
      let pivot = choose_pivot(system, row)
      // Remove the new pivot from every row that mentions it.
      let system = {
        let users = dict.get(system.uses, pivot) |> result.unwrap(set.new())
        use system, other <- set.fold(users, system)
        let assert Ok(other_row) = dict.get(system.pivots, other)
        set_row(system, other, eliminate(other_row, row, pivot))
      }
      set_row(system, pivot, row)
    }
  }
}

/// Picks the point that appears in the fewest rows, to minimise updates.
fn choose_pivot(system: System, row: Row) -> String {
  let assert Ok(pivot) =
    row.terms
    |> dict.keys
    |> list.max(fn(a, b) {
      int.compare(use_count(system, b), use_count(system, a))
    })
  pivot
}

fn use_count(system: System, point: String) -> Int {
  dict.get(system.uses, point) |> result.map(set.size) |> result.unwrap(0)
}

/// Stores `row` as the row for `pivot`, keeping the `uses` index in sync.
fn set_row(system: System, pivot: String, row: Row) -> System {
  let old_points = case dict.get(system.pivots, pivot) {
    Ok(old) -> dict.keys(old.terms)
    Error(_) -> []
  }
  let uses = {
    use uses, point <- list.fold(old_points, system.uses)
    use users <- dict.upsert(uses, point)
    users |> option.unwrap(set.new()) |> set.delete(pivot)
  }
  let uses = {
    use uses, point <- list.fold(dict.keys(row.terms), uses)
    case point == pivot {
      True -> uses
      False -> {
        use users <- dict.upsert(uses, point)
        users |> option.unwrap(set.new()) |> set.insert(pivot)
      }
    }
  }
  System(pivots: dict.insert(system.pivots, pivot, row), uses:)
}

/// Combines `row` and `with` so that `point` cancels out of `row`,
/// using only integer arithmetic.
fn eliminate(row: Row, with: Row, point: String) -> Row {
  let assert Ok(a) = dict.get(row.terms, point)
  let assert Ok(b) = dict.get(with.terms, point)
  let terms =
    dict.combine(scale(row.terms, b), scale(with.terms, -a), int.add)
    |> dict.filter(fn(_, c) { c != 0 })
  normalize(Row(terms, b * row.kx - a * with.kx, b * row.ky - a * with.ky))
}

fn scale(terms: Dict(String, Int), k: Int) -> Dict(String, Int) {
  dict.map_values(terms, fn(_, c) { c * k })
}

/// Divides a row by the gcd of all its numbers to keep coefficients small.
fn normalize(row: Row) -> Row {
  let g =
    row.terms
    |> dict.values
    |> list.fold(gcd(row.kx, row.ky), gcd)
  case g {
    0 | 1 -> row
    _ ->
      Row(
        terms: dict.map_values(row.terms, fn(_, c) { c / g }),
        kx: row.kx / g,
        ky: row.ky / g,
      )
  }
}

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> int.absolute_value(a)
    _ -> gcd(b, a % b)
  }
}
