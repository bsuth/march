import core/engine/turn
import core/match
import gleam/option
import lib/wsapi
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
      turn_request: turn.Request(option.None, [], option.None),
    ),
    match.decoder()
      |> rsvp.expect_json(message.ApiMatchGetResponse)
      |> rsvp.get("/api/match/" <> match_id, _),
  )
}

pub fn deinit(model: Model) {
  wsapi.match_exit(model.app.ws, model.match_id)
}
