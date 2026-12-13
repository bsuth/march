import lustre/effect
import routes/learn_capturing/message.{type Message}
import routes/learn_capturing/model.{type Model}

pub fn update(model: Model, _message: Message) {
  #(model, effect.none())
}
