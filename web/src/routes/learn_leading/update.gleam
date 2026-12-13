import lustre/effect
import routes/learn_leading/message.{type Message}
import routes/learn_leading/model.{type Model}

pub fn update(model: Model, _message: Message) {
  #(model, effect.none())
}
