import lib/server_event.{type ServerEvent}
import lustre/effect
import lustre/element
import main/app.{type App}
import main/message as main_message
import main/model as main_model
import routes/learn_deploying/init
import routes/learn_deploying/message.{type Message as RouteMessage}
import routes/learn_deploying/model.{
  type Model as RouteModel, Model as RouteModel,
}
import routes/learn_deploying/on_server_event
import routes/learn_deploying/update
import routes/learn_deploying/view

pub fn init(app: App) {
  let #(route_model, route_effect) = init.init(app)

  #(
    main_model.LearnDeploying(route_model),
    effect.map(route_effect, main_message.LearnDeploying),
  )
}

pub fn deinit(route_model: RouteModel) {
  init.deinit(route_model)
}

pub fn update(route_model: RouteModel, route_message: RouteMessage) {
  let #(route_model, route_effect) = update.update(route_model, route_message)

  #(
    main_model.LearnDeploying(route_model),
    effect.map(route_effect, main_message.LearnDeploying),
  )
}

pub fn on_server_event(route_model: RouteModel, server_event: ServerEvent) {
  let #(route_model, route_effect) =
    on_server_event.on_server_event(route_model, server_event)

  #(
    main_model.LearnDeploying(route_model),
    effect.map(route_effect, main_message.LearnDeploying),
  )
}

pub fn update_app(_route_model: RouteModel, app: App) {
  RouteModel(app:)
}

pub fn view(route_model: RouteModel) {
  element.map(view.view(route_model), main_message.LearnDeploying)
}
