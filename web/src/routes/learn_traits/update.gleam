import lustre/effect
import routes/learn_traits/message.{type Message}
import routes/learn_traits/model.{type Model}

pub fn update(model: Model, _message: Message) {
  #(model, effect.none())
}
