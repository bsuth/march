import components/icon_button
import gleam/list
import lib/theme
import lustre/attribute
import lustre/element
import lustre/element/html
import lustre/event
import main/app.{type App}
import main/message
import main/model.{type Model}
import phosphor
import routes
import yuzu

pub fn view(model: Model) {
  let app = model.get_app(model)

  html.div([attribute.class("h-dvh flex flex-col")], [
    navbar_view(app),
    routes.view(model),
    case app.show_mobile_menu {
      True ->
        html.div(
          [
            attribute.class("fixed inset-0"),
            attribute.class("bg-(--march-100)/80"),
            attribute.class("backdrop-blur-[2px]"),
            event.on_click(message.ToggleMobileMenu),
          ],
          [],
        )
      False -> element.none()
    },
  ])
}

pub fn navbar_view(app: App) {
  let navbar_links = [
    #("Home", "/"),
    #("Play", "/play"),
    #("Learn", "/learn"),
    #("About", "/about"),
  ]

  let desktop_navbar_links =
    html.ul(
      [attribute.class("flex mr-auto max-md:hidden")],
      list.map(navbar_links, fn(navbar_link) {
        html.li([], [
          html.a(
            [
              attribute.class("p-4 block"),
              attribute.class("hover:text-(--march-primary)"),
              attribute.href(navbar_link.1),
            ],
            [html.text(navbar_link.0)],
          ),
        ])
      }),
    )

  let mobile_navbar_links = {
    use <- yuzu.true(app.show_mobile_menu, element.none())

    html.div(
      [
        attribute.class("max-md:pb-4 max-sm:pb-2"),
        attribute.class("absolute top-full left-0 right-0"),
        attribute.class("flex flex-col"),
        attribute.class("bg-(--march-100)"),
        attribute.class("border-b border-(--march-950)"),
      ],
      [
        html.ul(
          [event.on_click(message.ToggleMobileMenu)],
          list.map(navbar_links, fn(navbar_link) {
            html.li([], [
              html.a(
                [
                  attribute.class("py-4 block"),
                  attribute.class("max-md:px-8 max-sm:px-4"),
                  attribute.class("hover:text-(--march-primary)"),
                  attribute.href(navbar_link.1),
                ],
                [html.text(navbar_link.0)],
              ),
            ])
          }),
        ),
      ],
    )
  }

  html.nav(
    [
      attribute.class("px-16 py-2"),
      attribute.class("relative z-10"),
      attribute.class("flex flex-col gap-2"),
      attribute.class("max-md:px-8 max-sm:px-4"),
      attribute.class("max-md:py-4 max-sm:py-2"),
    ],
    [
      html.div([attribute.class("flex items-center gap-2")], [
        icon_button.view(
          [
            attribute.class("mr-auto md:hidden"),
            event.on_click(message.ToggleMobileMenu),
          ],
          [phosphor.list_regular([attribute.class("size-6")])],
        ),
        desktop_navbar_links,
        icon_button.view([event.on_click(message.ToggleTheme)], [
          case app.theme {
            theme.Light -> phosphor.sun_fill([attribute.class("size-6")])
            theme.Dark -> phosphor.moon_fill([attribute.class("size-6")])
          },
        ]),
        // TODO: user page (including guest)
        icon_button.view([], [
          phosphor.user_circle_regular([attribute.class("size-6")]),
        ]),
      ]),
      mobile_navbar_links,
    ],
  )
}
