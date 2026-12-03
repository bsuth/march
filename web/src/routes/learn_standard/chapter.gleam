import core/engine
import core/engine/player
import core/engine/settings as engine_settings
import core/engine/turn
import core/util
import gleam/list
import gleam/option

pub type Chapter {
  Introduction
  Conclusion
}

pub const list = [
  Introduction,
  Conclusion,
]

pub fn to_string(chapter: Chapter) {
  case chapter {
    Introduction -> "introduction"
    Conclusion -> "conclusion"
  }
}

pub fn from_string(chapter_string: String) {
  case chapter_string {
    "introduction" -> Ok(Introduction)
    "conclusion" -> Ok(Conclusion)
    _ -> Error(Nil)
  }
}

pub fn title(chapter: Chapter) {
  case chapter {
    Introduction -> "Introduction"
    Conclusion -> "Conclusion"
  }
}

pub fn url(chapter: Chapter) {
  "/learn/standard/" <> to_string(chapter)
}

pub fn engine(chapter: Chapter) {
  let engine =
    engine_settings.standard()
    |> engine.new_kernel()
    |> engine.new()

  let engine_turns = case chapter {
    _ -> [
      #(option.None, []),
      #(option.None, []),
    ]
  }

  list.fold(engine_turns, engine, fn(engine, engine_turn) {
    let assert Ok(player.Managed(_, _, hand: [deploy_card, ..], ..)) =
      util.get_list_index(engine.players, engine.active_player_index)

    let assert Ok(engine) =
      engine.commit_turn_request(
        engine,
        turn.Request(engine_turn.0, engine_turn.1, option.Some(deploy_card)),
      )

    engine
  })
}
