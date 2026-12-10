import core/user.{User}
import gleam/result
import gleam/uri
import lib/theme
import lib/websocket
import lustre/effect
import main/app.{App}
import main/message
import main/model.{Model}
import modem
import routes
import rsvp

pub fn init(_) {
  let uri = modem.initial_uri() |> result.unwrap(uri.empty)

  let #(ws, ws_effect) =
    websocket.init(
      // TODO: Read this from env variables.
      // In particular, needs to be different when running inside docker.
      // "ws://" <> js.window_location_host() <> "/ws",
      "ws://localhost:8000/ws",
      fn() { message.WebsocketOpen },
      message.WebsocketMessage,
      fn() { message.WebsocketClose },
      fn() { message.WebsocketError },
    )

  let app =
    App(
      show_mobile_menu: False,
      theme: theme.init(),
      user: User("", "", True),
      ws:,
    )

  let #(model, routes_effect) = routes.init(Model(app), uri)

  #(
    model,
    effect.batch([
      modem.init(message.RouterChangedUri),
      ws_effect,
      routes_effect,
      user.decoder()
        |> rsvp.expect_json(message.ApiInitGetResponse)
        |> rsvp.get("/api/init", _),
    ]),
  )
}
