import core/ws_api
import gleam/json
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

pub fn update_ws(model: Model, message: String) {
  // TODO: log on unknown error
  use ws_message <- yuzu.ok(json.parse(message, ws_api.decoder()), #(
    model,
    effect.none(),
  ))

  case model {
    model.Home(route_model) -> home.update_ws(route_model, ws_message)
    model.Learn(route_model) -> learn.update_ws(route_model, ws_message)
    model.LearnCapturing(route_model) ->
      learn_capturing.update_ws(route_model, ws_message)
    model.LearnClassic(route_model) ->
      learn_classic.update_ws(route_model, ws_message)
    model.LearnDeploying(route_model) ->
      learn_deploying.update_ws(route_model, ws_message)
    model.LearnDoubles(route_model) ->
      learn_doubles.update_ws(route_model, ws_message)
    model.LearnLeading(route_model) ->
      learn_leading.update_ws(route_model, ws_message)
    model.LearnMarching(route_model) ->
      learn_marching.update_ws(route_model, ws_message)
    model.LearnStandard(route_model) ->
      learn_standard.update_ws(route_model, ws_message)
    model.LearnTraits(route_model) ->
      learn_traits.update_ws(route_model, ws_message)
    model.Lobby(route_model) -> lobby.update_ws(route_model, ws_message)
    model.Match(route_model) -> match.update_ws(route_model, ws_message)
    model.Play(route_model) -> play.update_ws(route_model, ws_message)
    model.Playground(route_model) ->
      playground.update_ws(route_model, ws_message)
    _ -> #(model, effect.none())
  }
}
