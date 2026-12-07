import lustre/attribute.{type Attribute}
import lustre/element/html
import lustre/event

pub type Props(message) {
  Props(disabled: Bool, on_update: fn(Bool) -> message, value: Bool)
}

pub fn view(props: Props(message), attrs: List(Attribute(message))) {
  html.div(
    [
      attribute.class("w-12 h-6"),
      attribute.class("flex items-center"),
      attribute.class("rounded-full"),
      attribute.class("relative"),
      attribute.class("cursor-pointer"),
      attribute.class("select-none"),
      attribute.class("transition-all"),
      case props.value {
        True -> attribute.class("bg-(--march-800)")
        False -> attribute.class("bg-(--march-400)")
      },
      event.on_click(props.on_update(!props.value)),
      ..attrs
    ],
    [
      html.div(
        [
          attribute.class("size-4"),
          attribute.class("absolute top-1/2 -translate-y-1/2"),
          attribute.class("bg-(--march-50)"),
          attribute.class("rounded-full"),
          attribute.class("transition-all"),
          case props.value {
            True -> attribute.class("left-7")
            False -> attribute.class("left-1")
          },
        ],
        [],
      ),
    ],
  )
}
