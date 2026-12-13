import lustre/effect
import routes/learn_marching/message.{type Message}
import routes/learn_marching/model.{type Model}

pub fn update(model: Model, _message: Message) {
  #(model, effect.none())
}
