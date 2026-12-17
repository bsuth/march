import gleam/list
import lustre/attribute.{type Attribute}
import lustre/element/html
import lustre/event

pub type Props(message) {
  Props(
    value: String,
    options: List(#(String, String)),
    on_tab: fn(String) -> message,
  )
}

pub fn view(props: Props(message), attrs: List(Attribute(message))) {
  html.ul(
    [attribute.class("flex"), attribute.class("bg-(--march-300)"), ..attrs],
    list.map(props.options, fn(option) {
      html.li(
        [
          attribute.class("flex-1 p-4 text-center cursor-pointer"),
          case option.0 == props.value {
            True -> attribute.class("text-(--march-primary) bg-(--march-200)")
            False -> attribute.none()
          },
          event.on_click(props.on_tab(option.0)),
        ],
        [html.text(option.1)],
      )
    }),
  )
}
