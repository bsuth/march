import components/icon_button
import lib/theme
import lustre/attribute
import lustre/element/html
import lustre/event
import main/message
import main/model.{type Model}
import phosphor
import routes

pub fn view(model: Model) {
  let app = model.get_app(model)

  html.div([attribute.class("h-dvh flex flex-col")], [
    html.nav(
      [
        attribute.class("px-16 py-2"),
        attribute.class("flex justify-between items-center gap-2"),
      ],
      [
        html.ul([attribute.class("flex")], [
          navbar_item_view("Home", "/"),
          navbar_item_view("Play", "/play"),
          navbar_item_view("Learn", "/learn"),
          navbar_item_view("About", "/about"),
          navbar_item_view("Playground [TMP]", "/playground"),
        ]),
        icon_button.view([event.on_click(message.ToggleTheme)], [
          case app.theme {
            theme.Light -> phosphor.sun_fill([attribute.class("size-6")])
            theme.Dark -> phosphor.moon_fill([attribute.class("size-6")])
          },
        ]),
      ],
    ),
    routes.view(model),
  ])
}

fn navbar_item_view(label: String, href: String) {
  html.li([], [
    html.a(
      [
        attribute.class("p-4 block"),
        attribute.class("hover:text-(--march-primary)"),
        attribute.href(href),
      ],
      [html.text(label)],
    ),
  ])
}
