import core/ws_api
import lustre/effect
import routes/learn_traits/model.{type Model}

pub fn update_ws(model: Model, _ws_message: ws_api.Message) {
  #(model, effect.none())
}
