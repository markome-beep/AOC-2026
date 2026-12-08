import aoc_2026
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

pub fn main() {
  let assert Ok(data) = aoc_2026.read_day(6)
  echo part1(data)
  echo part2(data)
}

pub fn part1(input: String) -> Int {
  let map = input |> parse
  echo map |> dict.size
  find_center(map, corners(map))
}

pub fn part2(_input: String) -> Int {
  0
}

type Id =
  Int

type Map =
  Dict(Id, List(Id))

fn parse(input: String) -> Map {
  input
  |> string.split("\n")
  |> list.map(fn(s) {
    let assert Ok(#(id, conn)) = string.split_once(s, on: "-")
    let id = id |> int.parse |> aoc_2026.unwrap_panic
    let connections = conn |> string.split(",") |> list.filter_map(int.parse)
    #(id, connections)
  })
  |> list.fold(dict.new(), fn(acc, instr) {
    let #(id, connections) = instr
    let acc = {
      use acc, id2 <- list.fold(connections, acc)
      use elem <- dict.upsert(acc, id2)
      case elem {
        Some(l) -> [id, ..l] |> list.unique
        None -> [id]
      }
    }
    use elem <- dict.upsert(acc, id)
    case elem {
      Some(l) -> list.append(l, connections) |> list.unique
      None -> connections
    }
  })
}

fn corners(map: Map) -> List(Id) {
  map
  |> dict.filter(fn(_, conn) { list.length(conn) == 2 })
  |> dict.keys
}

fn find_center(map: Map, marked: List(Id)) -> Id {
  case dict.size(map) {
    0 -> panic
    1 -> map |> dict.keys |> list.first |> aoc_2026.unwrap_panic
    _ -> {
      let next_marked =
        marked
        |> list.flat_map(fn(id) { map |> dict.get(id) |> result.unwrap([]) })
        |> list.unique
      let map =
        marked
        |> dict.drop(map, _)
        |> dict.map_values(fn(_id, neighbours) {
          use n <- list.filter(neighbours)
          !list.contains(marked, n)
        })
      find_center(map, next_marked)
    }
  }
}
// fn update_distances(map: Map, from: Id) -> Dict(Id, List(Int)) {
//   let distances = dict.from_list([#(from, [0])])
//   let update = map |> dict.get(from) |> aoc_2026.unwrap_panic
//   let current_dist = 1
//   distances
// }
//
// fn distance_loop(
//   map: Map,
//   current_dist: Int,
//   update: List(Id),
//   distances: Dict(Id, Int),
// ) -> Dict(Id, Int) {
//   case update {
//     [] -> distances
//     _ -> {
//       let distances = {
//         use dist_update, update <- list.fold(update, #(distances, []))
//         let #(distances, next_update) = dist_update
//         case distances |> dict.get(update) {
//           Ok(_) -> todo
//           _ -> #(
//             dict.insert(distances, update, current_dist),
//             list.append(
//               map |> dict.get(update) |> aoc_2026.unwrap_panic,
//               dist_update.1,
//             ),
//           )
//         }
//       }
//     }
//   }
// }
