import aoc_2026
import gleam/dict.{type Dict}
import gleam/int
import gleam/list.{Continue, Stop}
import gleam/option.{type Option, None, Some}
import gleam/regexp.{Match}
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(7)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> #(Int, Int) {
  let locations = input |> parse
  let assert #(_, Some(loc)) = find(locations, "SHOVEL")
  loc
}

pub fn part2(input: String) -> #(Int, Int) {
  let locations = input |> parse
  let assert #(_, Some(loc)) = find(locations, "X")
  loc
}

type Location {
  Exact(Int, Int)
  Relative(List(Relation))
}

type Relation {
  From(Int, Int, String)
  Between(String, String)
  Across(String, String)
}

fn parse(input: String) -> Dict(String, Location) {
  let assert Ok(re_type) = regexp.from_string("(at|from|between)")
  let assert Ok(re_at) = regexp.from_string("(\\w+) is at (\\d+),(\\d+)")
  let assert Ok(re_from) =
    regexp.from_string("(\\w+) is (.?\\d+),(.?\\d+) from (\\w+)")
  let assert Ok(re_between) =
    regexp.from_string("(\\w+) is between (\\w+) and (\\w+)")

  let parse_line = fn(line) -> List(#(String, Location)) {
    case regexp.scan(re_type, line) |> list.first |> aoc_2026.unwrap_panic {
      Match(content: "at", submatches: _) ->
        case regexp.scan(re_at, line) |> list.first |> aoc_2026.unwrap_panic {
          Match(content: _, submatches: [Some(id), Some(x), Some(y), ..]) -> [
            #(
              id,
              Exact(
                int.parse(x) |> aoc_2026.unwrap_panic,
                int.parse(y) |> aoc_2026.unwrap_panic,
              ),
            ),
          ]
          _ -> panic
        }
      Match(content: "from", submatches: _) ->
        case regexp.scan(re_from, line) |> list.first |> aoc_2026.unwrap_panic {
          Match(
            content: _,
            submatches: [Some(id), Some(dx), Some(dy), Some(from), ..],
          ) -> [
            #(
              id,
              Relative([
                From(
                  int.parse(dx) |> aoc_2026.unwrap_panic,
                  int.parse(dy) |> aoc_2026.unwrap_panic,
                  from,
                ),
              ]),
            ),

            #(
              from,
              Relative([
                From(
                  -{ int.parse(dx) |> aoc_2026.unwrap_panic },
                  -{ int.parse(dy) |> aoc_2026.unwrap_panic },
                  id,
                ),
              ]),
            ),
          ]
          _ -> panic
        }
      Match(content: "between", submatches: _) ->
        case
          regexp.scan(re_between, line) |> list.first |> aoc_2026.unwrap_panic
        {
          Match(content: _, submatches: [Some(id), Some(p1), Some(p2), ..]) -> [
            #(id, Relative([Between(p1, p2)])),
            #(p1, Relative([Across(id, p2)])),
            #(p2, Relative([Across(id, p1)])),
          ]
          _ -> panic
        }
      _ -> panic
    }
  }

  let lines =
    input
    |> string.split("\n")

  use acc, line <- list.fold(lines, dict.new())
  use acc, location <- list.fold(parse_line(line), acc)
  let #(key, loc) = location
  use existing_loc <- dict.upsert(acc, key)
  case loc {
    Exact(..) as e -> e
    Relative(r) -> {
      case existing_loc {
        Some(Exact(..) as e) -> e
        Some(Relative(existing_r)) -> Relative(list.append(r, existing_r))
        None -> loc
      }
    }
  }
}

fn find(
  locations: Dict(String, Location),
  target: String,
) -> #(Dict(String, Location), Option(#(Int, Int))) {
  case locations |> dict.get(target) {
    Ok(Exact(x, y)) -> #(locations, Some(#(x, y)))
    Ok(Relative(relations)) -> {
      use acc, rel <- list.fold_until(relations, #(locations, None))
      let #(locations, _) = acc
      let #(locations, loc) = case rel {
        From(dx, dy, other) -> {
          let #(locations, other_loc) = find(locations, other)
          #(
            locations,
            other_loc
              |> option.map(fn(other_loc) {
                #(other_loc.0 + dx, other_loc.1 + dy)
              }),
          )
        }
        Between(p1, p2) -> {
          let #(locations, p1) = find(locations, p1)
          let #(locations, p2) = find(locations, p2)
          let loc = case p1, p2 {
            Some(#(x1, y1)), Some(#(x2, y2)) ->
              Some(#({ x1 + x2 } / 2, { y1 + y2 } / 2))
            _, _ -> None
          }
          #(locations, loc)
        }
        Across(p1, p2) -> {
          let #(locations, p1) = find(locations, p1)
          let #(locations, p2) = find(locations, p2)
          let loc = case p1, p2 {
            Some(#(x1, y1)), Some(#(x2, y2)) ->
              Some(#(2 * x1 - x2, 2 * y1 - y2))
            _, _ -> None
          }
          #(locations, loc)
        }
      }
      case loc {
        Some(#(x, y)) as loc ->
          Stop(#(locations |> dict.insert(target, Exact(x, y)), loc))
        None -> Continue(#(locations, None))
      }
    }
    Error(_) -> panic as { "Unknown target: " <> target }
  }
}

fn resolve_all(locations: Dict(String, Location)) -> Dict(String, Location) {
  locations
  |> dict.values
  |> list.all(fn(loc) {
    case loc {
      Exact(_, _) -> True
      Relative(_) -> False
    }
  })

  let locations = {
    use key, loc <- dict.map_values(locations)
    case loc {
      Exact(_, _) as e -> e
      Relative(relations) -> {
        use acc, relation <- list.fold_until(relations, [])
        case try_resolve(locations, relation) {
          
        }
      }
    }
  }

  resolve_all(locations)
}

fn try_resolve(
  locations: Dict(String, Location),
  relation: Relation,
) -> Option(Location) {
  case relation {
    From(dx, dy, other) -> {
      let assert Ok(other) = locations |> dict.get(other)
      case other {
        Exact(x, y) -> Some(Exact(x + dx, y + dy))
        Relative(_) -> None
      }
    }
    Between(_, _) -> todo
    Across(_, _) -> todo
  }
}
