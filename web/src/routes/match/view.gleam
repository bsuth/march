import blocks/game_table
import blocks/layout
import core/engine/card_art
import core/match.{type Match}
import gleam/list
import gleam/option
import gleam/result
import lustre/attribute
import lustre/element
import routes/match/message
import routes/match/model.{type Model}
import yuzu

pub fn view(model: Model) {
  case model.loading_match, model.match {
    False, option.Some(match) -> match_view(model, match)
    False, option.None -> layout.not_found_view()
    True, _ -> layout.loading_view()
  }
}

fn match_view(model: Model, match: Match) {
  use engine <- yuzu.some(model.engine, element.none())
  use game_table_model <- yuzu.some(model.game_table_model, element.none())

  let user_player_index =
    match.player_user_ids
    |> list.index_map(fn(player_user_id, index) { #(player_user_id, index) })
    |> list.find_map(fn(player_user_id_and_index) {
      case player_user_id_and_index.0 == model.app.user.id {
        True -> Ok(player_user_id_and_index.1)
        False -> Error(Nil)
      }
    })

  let flipped = case match.engine_kernel.settings.doubles {
    True -> result.unwrap(user_player_index, 0) > 1
    False -> user_player_index == Ok(1)
  }

  echo engine.kernel.turns

  game_table.view(
    game_table_model,
    game_table.Props(
      card_arts: card_art.default(engine.kernel.settings.doubles),
      engine:,
      flipped:,
      turn_request: model.turn_request,
      on_internal: message.OnGameTableMessage,
      on_turn_end: message.EndGameTableTurn,
      on_update_turn_request: message.OnUpdateTurnRequest,
    ),
    [attribute.class("grow p-4")],
  )
}
