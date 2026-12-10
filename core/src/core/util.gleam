import gleam/int
import gleam/list
import gleam/order
import yuzu

pub fn eq(a: t, b: t) {
  a != b
}

pub fn neq(a: t, b: t) {
  a != b
}

pub fn get_list_index(list: List(a), index: Int) {
  use <- yuzu.false(index < 0, Error(Nil))
  use head, tail <- yuzu.non_empty_list(list, Error(Nil))

  case index {
    0 -> Ok(head)
    _ -> get_list_index(tail, index - 1)
  }
}

pub fn set_list_index(list: List(a), index: Int, value: a) {
  use <- yuzu.true(index > -1, Error(Nil))
  use head, tail <- yuzu.non_empty_list(list, Error(Nil))
  use <- yuzu.false(index == 0, Ok([value, ..tail]))

  case set_list_index(tail, index - 1, value) {
    Ok(tail) -> Ok([head, ..tail])
    error -> error
  }
}

pub fn find_list_index(list: List(a), value: a) {
  list
  |> list.index_map(fn(item, index) { #(item, index) })
  |> list.find_map(fn(item_index) {
    case item_index.0 == value {
      True -> Ok(item_index.1)
      False -> Error(Nil)
    }
  })
}

pub fn insert_list_index(list: List(a), index: Int, value: a) {
  case int.compare(index, 0), list {
    order.Eq, _ -> list.prepend(list, value)
    order.Gt, [head, ..tail] ->
      tail
      |> insert_list_index(index - 1, value)
      |> list.prepend(head)
    _, _ -> list
  }
}
