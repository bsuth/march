import core/match
import core/ws_api/ws_match
import gleam/json
import gleam/option
import lib/websocket
import main/app.{type App}
import routes/match/message
import routes/match/model.{type Model, Model}
import rsvp

pub fn init(app: App, match_id: String) {
  #(
    Model(
      app:,
      engine: option.None,
      game_table_model: option.None,
      loading_match: True,
      match: option.None,
      match_id:,
    ),
    match.decoder()
      |> rsvp.expect_json(message.ApiMatchGetResponse)
      |> rsvp.get("/api/match/" <> match_id, _),
  )
}

pub fn deinit(model: Model) {
  ws_match.exit_json(model.match_id)
  |> json.to_string()
  |> websocket.send(model.app.ws, _)
}
