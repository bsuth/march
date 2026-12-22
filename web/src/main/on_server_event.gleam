import gleam/dynamic/decode
import gleam/json
import lib/server_event
import lustre/effect
import main/model.{type Model}
import routes/home
import routes/learn
import routes/learn_capturing
import routes/learn_classic
import routes/learn_deploying
import routes/learn_doubles
import routes/learn_leading
import routes/learn_marching
import routes/learn_standard
import routes/learn_traits
import routes/lobby
import routes/match
import routes/play
import routes/playground
import yuzu

pub fn on_server_event(model: Model, message: String) {
  use #(path, payload) <- yuzu.ok(
    json.parse(message, {
      use path <- decode.field("path", decode.string)
      use payload <- decode.field("payload", decode.dynamic)
      decode.success(#(path, payload))
    }),
    #(model, effect.none()),
  )

  use server_event <- yuzu.ok(
    case path {
      "lobby.entered" -> server_event.lobby_entered(payload)
      "lobby.exited" -> server_event.lobby_exited(payload)
      "lobby.started" -> server_event.lobby_started(payload)
      "lobby.terminated" -> server_event.lobby_terminated(payload)
      "lobby.updated_board" -> server_event.lobby_updated_board(payload)
      "lobby.updated_doubles" -> server_event.lobby_updated_doubles(payload)
      "lobby.updated_hand_size" -> server_event.lobby_updated_hand_size(payload)
      "lobby.updated_mode" -> server_event.lobby_updated_mode(payload)
      "lobby.updated_name" -> server_event.lobby_updated_name(payload)
      "lobby.updated_player_ready" ->
        server_event.lobby_updated_player_ready(payload)
      "lobby.updated_player_user_id" ->
        server_event.lobby_updated_player_user_id(payload)

      "match.turn_ended" -> server_event.match_turn_ended(payload)

      _ -> Error([])
    },
    #(model, effect.none()),
  )

  case model {
    model.Home(route_model) -> home.on_server_event(route_model, server_event)
    model.Learn(route_model) -> learn.on_server_event(route_model, server_event)
    model.LearnCapturing(route_model) ->
      learn_capturing.on_server_event(route_model, server_event)
    model.LearnClassic(route_model) ->
      learn_classic.on_server_event(route_model, server_event)
    model.LearnDeploying(route_model) ->
      learn_deploying.on_server_event(route_model, server_event)
    model.LearnDoubles(route_model) ->
      learn_doubles.on_server_event(route_model, server_event)
    model.LearnLeading(route_model) ->
      learn_leading.on_server_event(route_model, server_event)
    model.LearnMarching(route_model) ->
      learn_marching.on_server_event(route_model, server_event)
    model.LearnStandard(route_model) ->
      learn_standard.on_server_event(route_model, server_event)
    model.LearnTraits(route_model) ->
      learn_traits.on_server_event(route_model, server_event)
    model.Lobby(route_model) -> lobby.on_server_event(route_model, server_event)
    model.Match(route_model) -> match.on_server_event(route_model, server_event)
    model.Play(route_model) -> play.on_server_event(route_model, server_event)
    model.Playground(route_model) ->
      playground.on_server_event(route_model, server_event)
    _ -> #(model, effect.none())
  }
}
