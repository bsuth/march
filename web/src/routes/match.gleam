import lib/server_event.{type ServerEvent}
import lustre/effect
import lustre/element
import main/app.{type App}
import main/message as main_message
import main/model as main_model
import routes/match/init
import routes/match/message.{type Message as RouteMessage}
import routes/match/model.{type Model as RouteModel, Model as RouteModel}
import routes/match/on_server_event
import routes/match/update
import routes/match/view

pub fn init(app: App, id: String) {
  let #(route_model, route_effect) = init.init(app, id)

  #(main_model.Match(route_model), effect.map(route_effect, main_message.Match))
}

pub fn deinit(route_model: RouteModel) {
  init.deinit(route_model)
}

pub fn update(route_model: RouteModel, route_message: RouteMessage) {
  let #(route_model, route_effect) = update.update(route_model, route_message)

  #(main_model.Match(route_model), effect.map(route_effect, main_message.Match))
}

pub fn on_server_event(route_model: RouteModel, server_event: ServerEvent) {
  let #(route_model, route_effect) =
    on_server_event.on_server_event(route_model, server_event)

  #(main_model.Match(route_model), effect.map(route_effect, main_message.Match))
}

pub fn update_app(route_model: RouteModel, app: App) {
  RouteModel(..route_model, app:)
}

pub fn view(route_model: RouteModel) {
  element.map(view.view(route_model), main_message.Match)
}
