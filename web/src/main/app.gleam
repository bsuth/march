import core/user.{type User}
import lib/theme.{type Theme}
import lib/websocket.{type Websocket}

pub type App {
  App(show_mobile_menu: Bool, theme: Theme, user: User, ws: Websocket)
}
