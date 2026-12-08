import aoc_2026
import gleam/dict.{type Dict}
import gleam/int
import gleam/list.{Continue, Stop}
import gleam/option.{type Option, None, Some}
import gleam/order.{Eq, Gt, Lt}
import gleam/regexp.{Match}
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(7)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> #(Int, Int) {
  let locations = input |> parse
  let assert Exact(x, y) = resolve_location(locations, "SHOVEL")
  #(x, y)
}

pub fn part2(input: String) -> #(Int, Int) {
  let locations = input |> parse |> match_inbetween
  let assert Exact(x, y) = resolve_location(locations, "X")
  #(x, y)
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

fn match_inbetween(
  locations: Dict(String, Location),
) -> Dict(String, Location) {
  let midpoint_groups: Dict(#(String, String), List(String)) = {
    use acc, key, location <- dict.fold(locations, dict.new())
    case location {
      Exact(_, _) -> acc
      Relative(relations) -> {
        use acc, relation <- list.fold(relations, acc)
        case relation {
          Between(p1, p2) -> {
            case string.compare(p1, p2) {
              Lt -> {
                use points <- dict.upsert(acc, #(p1, p2))
                case points {
                  Some(r) -> [key, ..r]
                  None -> [key]
                }
              }
              Gt -> {
                use points <- dict.upsert(acc, #(p2, p1))
                case points {
                  Some(r) -> [key, ..r]
                  None -> [key]
                }
              }
              Eq -> panic as "This should not happen"
            }
          }
          _ -> acc
        }
      }
    }
  }

  use acc, same <- list.fold(midpoint_groups |> dict.values, locations)
  use acc, p1 <- list.fold(same, acc)
  use acc, p2 <- list.fold(same, acc)
  case p1 == p2 {
    True -> acc
    False -> {
      use location <- dict.upsert(acc, p1)
      let assert Some(Relative(relations)) = location
      Relative([From(0, 0, p2), ..relations])
    }
  }
}

fn resolve_location(
  locations: Dict(String, Location),
  target: String,
) -> Location {
  let loc = locations |> dict.get(target) |> aoc_2026.unwrap_panic

  case loc {
    Exact(..) as e -> e
    Relative(_) -> {
      let locations = {
        use _key, loc <- dict.map_values(locations)
        case loc {
          Exact(_, _) as e -> e
          Relative(relations) as relative -> {
            use _acc, relation <- list.fold_until(relations, Relative([]))
            case try_resolve(locations, relation) {
              Some(e) -> Stop(e)
              None -> Continue(relative)
            }
          }
        }
      }

      resolve_location(locations, target)
    }
  }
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
    Between(p1, p2) -> {
      let assert Ok(p1) = locations |> dict.get(p1)
      let assert Ok(p2) = locations |> dict.get(p2)
      case p1, p2 {
        Exact(x1, y1), Exact(x2, y2) ->
          Some(Exact({ x1 + x2 } / 2, { y1 + y2 } / 2))
        _, _ -> None
      }
    }
    Across(p1, p2) -> {
      let assert Ok(p1) = locations |> dict.get(p1)
      let assert Ok(p2) = locations |> dict.get(p2)
      case p1, p2 {
        Exact(x1, y1), Exact(x2, y2) -> Some(Exact(2 * x1 - x2, 2 * y1 - y2))
        _, _ -> None
      }
    }
  }
}
