import core/engine
import core/engine/turn.{type Turn}
import core/match.{Match}
import gleam/list
import gleam/option
import lib/server_event.{type ServerEvent}
import lustre/effect
import routes/match/model.{type Model, Model}
import yuzu

pub fn on_server_event(model: Model, server_event: ServerEvent) {
  case server_event {
    server_event.MatchTurnEnded(match_id:, turn:) ->
      match_turn_ended(model, match_id, turn)
    _ -> #(model, effect.none())
  }
}

fn match_turn_ended(model: Model, match_id: String, turn: Turn) {
  use engine <- yuzu.some(model.engine, #(model, effect.none()))
  let engine = engine.commit_turn(engine, turn)

  use match <- yuzu.some(model.match, #(model, effect.none()))
  use <- yuzu.true(match.id == match_id, #(model, effect.none()))

  let match =
    match.engine_kernel.turns
    |> list.prepend(turn)
    |> fn(turns) { engine.Kernel(..match.engine_kernel, turns:) }
    |> fn(engine_kernel) { Match(..match, engine_kernel:) }

  #(
    Model(
      ..model,
      engine: option.Some(engine),
      match: option.Some(match),
      turn_request: turn.Request(option.None, [], option.None),
    ),
    effect.none(),
  )
}
