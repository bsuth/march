import lustre/effect
import routes/learn_deploying/message.{type Message}
import routes/learn_deploying/model.{type Model}

pub fn update(model: Model, _message: Message) {
  #(model, effect.none())
}
