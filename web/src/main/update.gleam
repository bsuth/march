import core/user.{type User}
import lib/theme
import lib/websocket
import lustre/effect
import main/app.{type App, App}
import main/message.{type Message}
import main/model.{type Model, Model}
import main/on_server_event.{on_server_event}
import routes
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
import rsvp

pub fn update(model: Model, message: Message) {
  case model, message {
    model.Home(route_model), message.Home(route_message) ->
      home.update(route_model, route_message)

    model.Learn(route_model), message.Learn(route_message) ->
      learn.update(route_model, route_message)

    model.LearnCapturing(route_model), message.LearnCapturing(route_message) ->
      learn_capturing.update(route_model, route_message)

    model.LearnClassic(route_model), message.LearnClassic(route_message) ->
      learn_classic.update(route_model, route_message)

    model.LearnDeploying(route_model), message.LearnDeploying(route_message) ->
      learn_deploying.update(route_model, route_message)

    model.LearnDoubles(route_model), message.LearnDoubles(route_message) ->
      learn_doubles.update(route_model, route_message)

    model.LearnLeading(route_model), message.LearnLeading(route_message) ->
      learn_leading.update(route_model, route_message)

    model.LearnMarching(route_model), message.LearnMarching(route_message) ->
      learn_marching.update(route_model, route_message)

    model.LearnStandard(route_model), message.LearnStandard(route_message) ->
      learn_standard.update(route_model, route_message)

    model.LearnTraits(route_model), message.LearnTraits(route_message) ->
      learn_traits.update(route_model, route_message)

    model.Lobby(route_model), message.Lobby(route_message) ->
      lobby.update(route_model, route_message)

    model.Match(route_model), message.Match(route_message) ->
      match.update(route_model, route_message)

    model.Play(route_model), message.Play(route_message) ->
      play.update(route_model, route_message)

    model.Playground(route_model), message.Playground(route_message) ->
      playground.update(route_model, route_message)

    _, message.ApiInitGetResponse(result) ->
      api_init_get_response(model, result)
    _, message.RouterChangedUri(uri) -> routes.init(model, uri)
    _, message.ToggleMobileMenu -> toggle_mobile_menu(model)
    _, message.ToggleTheme -> toggle_theme(model)
    _, message.WebsocketClose -> websocket_close(model)
    _, message.WebsocketError -> websocket_error(model)
    _, message.WebsocketOpen -> websocket_open(model)
    _, message.WebsocketMessage(ws_message) ->
      on_server_event(model, ws_message)

    _, _ -> {
      // TODO: log error
      #(model, effect.none())
    }
  }
}

fn update_app(model: Model, app: App) {
  case model {
    Model(_) -> Model(app)
    model.About(_) -> model.About(app)
    model.Home(route) -> model.Home(home.update_app(route, app))
    model.Learn(route) -> model.Learn(learn.update_app(route, app))
    model.LearnCapturing(route) ->
      model.LearnCapturing(learn_capturing.update_app(route, app))
    model.LearnClassic(route) ->
      model.LearnClassic(learn_classic.update_app(route, app))
    model.LearnDeploying(route) ->
      model.LearnDeploying(learn_deploying.update_app(route, app))
    model.LearnDoubles(route) ->
      model.LearnDoubles(learn_doubles.update_app(route, app))
    model.LearnLeading(route) ->
      model.LearnLeading(learn_leading.update_app(route, app))
    model.LearnMarching(route) ->
      model.LearnMarching(learn_marching.update_app(route, app))
    model.LearnStandard(route) ->
      model.LearnStandard(learn_standard.update_app(route, app))
    model.LearnTraits(route) ->
      model.LearnTraits(learn_traits.update_app(route, app))
    model.Lobby(route) -> model.Lobby(lobby.update_app(route, app))
    model.Match(route) -> model.Match(match.update_app(route, app))
    model.Play(route) -> model.Play(play.update_app(route, app))
    model.Playground(route) ->
      model.Playground(playground.update_app(route, app))
  }
}

fn api_init_get_response(
  model: Model,
  result: Result(User, rsvp.Error(String)),
) {
  case result {
    Ok(user) -> {
      let app = model.get_app(model)
      websocket.connect(app.ws)
      #(update_app(model, App(..app, user:)), effect.none())
    }

    // TODO: handle error
    Error(_) -> #(model, effect.none())
  }
}

fn toggle_mobile_menu(model: Model) {
  let app = model.get_app(model)

  #(
    update_app(model, App(..app, show_mobile_menu: !app.show_mobile_menu)),
    effect.none(),
  )
}

fn toggle_theme(model: Model) {
  let app = model.get_app(model)

  let theme = case app.theme {
    theme.Light -> theme.Dark
    theme.Dark -> theme.Light
  }

  theme.apply(theme)
  theme.save(theme)

  #(update_app(model, App(..app, theme:)), effect.none())
}

fn websocket_close(model: Model) {
  // TODO: notify user
  #(model, effect.none())
}

fn websocket_error(model: Model) {
  // TODO: notify user
  #(model, effect.none())
}

fn websocket_open(model: Model) {
  // TODO: reinit page
  #(model, effect.none())
}
