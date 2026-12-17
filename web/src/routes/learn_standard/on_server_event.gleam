import lib/server_event.{type ServerEvent}
import lustre/effect
import routes/learn_standard/model.{type Model}

pub fn on_server_event(model: Model, _server_event: ServerEvent) {
  #(model, effect.none())
}
