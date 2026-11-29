import lustre/effect
import routes/home/bindings
import routes/home/message.{type Message}
import routes/home/model.{type Model, Model}

pub fn update(model: Model, message: Message) {
  case message {
    message.HeroEngineResolveTimeout -> hero_engine_resolve_timeout(model)

    message.HeroEngineSetTimeout(hero_engine_timeout) -> #(
      Model(..model, hero_engine_timeout:),
      effect.none(),
    )
  }
}

fn hero_engine_resolve_timeout(model: Model) {
  // TODO: advance the game
  #(
    model,
    effect.from(fn(dispatch) {
      fn() { dispatch(message.HeroEngineResolveTimeout) }
      |> bindings.set_timeout(1000)
      |> message.HeroEngineSetTimeout()
      |> dispatch
    }),
  )
}
