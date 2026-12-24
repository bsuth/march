import gleam/list
import gleam/option
import yuzu

// -----------------------------------------------------------------------------
// Lib
// -----------------------------------------------------------------------------

pub fn get_up_index(board_size: Int, index: Int) {
  case index > board_size - 1 {
    True -> option.Some(index - board_size)
    False -> option.None
  }
}

pub fn get_down_index(board_size: Int, index: Int) {
  case index < board_size * { board_size - 1 } {
    True -> option.Some(index + board_size)
    False -> option.None
  }
}

pub fn get_left_index(board_size: Int, index: Int) {
  case index % board_size != 0 {
    True -> option.Some(index - 1)
    False -> option.None
  }
}

pub fn get_right_index(board_size: Int, index: Int) {
  case index % board_size != board_size - 1 {
    True -> option.Some(index + 1)
    False -> option.None
  }
}

pub fn get_all_up_indices(board_size: Int, index: Int) {
  use up_index <- yuzu.some(get_up_index(board_size, index), [])
  get_all_up_indices(board_size, up_index) |> list.prepend(up_index)
}

pub fn get_all_down_indices(board_size: Int, index: Int) {
  use down_index <- yuzu.some(get_down_index(board_size, index), [])
  get_all_down_indices(board_size, down_index) |> list.prepend(down_index)
}

pub fn get_all_left_indices(board_size: Int, index: Int) {
  use left_index <- yuzu.some(get_left_index(board_size, index), [])
  get_all_left_indices(board_size, left_index) |> list.prepend(left_index)
}

pub fn get_all_right_indices(board_size: Int, index: Int) {
  use right_index <- yuzu.some(get_right_index(board_size, index), [])
  get_all_right_indices(board_size, right_index) |> list.prepend(right_index)
}

pub fn get_adjacent_indices(board_size: Int, index: Int) {
  use <- yuzu.true(-1 < index && index < board_size * board_size, [])

  list.flatten([
    case get_up_index(board_size, index) {
      option.Some(up_index) -> [up_index]
      option.None -> []
    },
    case get_down_index(board_size, index) {
      option.Some(down_index) -> [down_index]
      option.None -> []
    },
    case get_left_index(board_size, index) {
      option.Some(left_index) -> [left_index]
      option.None -> []
    },
    case get_right_index(board_size, index) {
      option.Some(right_index) -> [right_index]
      option.None -> []
    },
  ])
}

pub fn get_diagonal_indices(board_size: Int, index: Int) {
  let index_upper_bound = board_size * board_size

  use <- yuzu.true(-1 < index && index < index_upper_bound, [])

  let column_index = index % board_size

  let can_move_up = index > board_size - 1
  let can_move_down = index < index_upper_bound - board_size
  let can_move_left = column_index != 0
  let can_move_right = column_index != board_size - 1

  list.flatten([
    case can_move_up && can_move_left {
      True -> [index - 1 - board_size]
      False -> []
    },
    case can_move_up && can_move_right {
      True -> [index + 1 - board_size]
      False -> []
    },
    case can_move_down && can_move_left {
      True -> [index - 1 + board_size]
      False -> []
    },
    case can_move_down && can_move_right {
      True -> [index + 1 + board_size]
      False -> []
    },
  ])
}

pub fn get_jump_up_index(board_size: Int, index: Int) {
  case index > 2 * board_size - 1 {
    True -> option.Some(index - 2 * board_size)
    False -> option.None
  }
}

pub fn get_jump_down_index(board_size: Int, index: Int) {
  case index < board_size * { board_size - 2 } {
    True -> option.Some(index + 2 * board_size)
    False -> option.None
  }
}

pub fn get_jump_left_index(board_size: Int, index: Int) {
  case index % board_size > 1 {
    True -> option.Some(index - 2)
    False -> option.None
  }
}

pub fn get_jump_right_index(board_size: Int, index: Int) {
  case index % board_size < board_size - 2 {
    True -> option.Some(index + 2)
    False -> option.None
  }
}

pub fn get_jump_indices(board_size: Int, index: Int) {
  use <- yuzu.true(-1 < index && index < board_size * board_size, [])

  list.flatten([
    case get_jump_up_index(board_size, index) {
      option.Some(up_index) -> [up_index]
      option.None -> []
    },
    case get_jump_down_index(board_size, index) {
      option.Some(down_index) -> [down_index]
      option.None -> []
    },
    case get_jump_left_index(board_size, index) {
      option.Some(left_index) -> [left_index]
      option.None -> []
    },
    case get_jump_right_index(board_size, index) {
      option.Some(right_index) -> [right_index]
      option.None -> []
    },
  ])
}

pub fn get_mobius_up_index(board_size: Int, index: Int) {
  case index < board_size {
    True -> option.Some(board_size * { board_size - 1 } + index)
    False -> option.None
  }
}

pub fn get_mobius_down_index(board_size: Int, index: Int) {
  case index > board_size * { board_size - 1 } - 1 {
    True -> option.Some(index % board_size)
    False -> option.None
  }
}

pub fn get_mobius_left_index(board_size: Int, index: Int) {
  case index % board_size == 0 {
    True -> option.Some(index + board_size - 1)
    False -> option.None
  }
}

pub fn get_mobius_right_index(board_size: Int, index: Int) {
  case index % board_size == board_size - 1 {
    True -> option.Some(index - board_size + 1)
    False -> option.None
  }
}

pub fn get_mobius_indices(board_size: Int, index: Int) {
  use <- yuzu.true(-1 < index && index < board_size * board_size, [])

  list.flatten([
    case get_mobius_up_index(board_size, index) {
      option.Some(up_index) -> [up_index]
      option.None -> []
    },
    case get_mobius_down_index(board_size, index) {
      option.Some(down_index) -> [down_index]
      option.None -> []
    },
    case get_mobius_left_index(board_size, index) {
      option.Some(left_index) -> [left_index]
      option.None -> []
    },
    case get_mobius_right_index(board_size, index) {
      option.Some(right_index) -> [right_index]
      option.None -> []
    },
  ])
}
