import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import phosphor

pub type Props(message) {
  Props(
    title: String,
    href: String,
    icon: fn(List(Attribute(message))) -> Element(message),
  )
}

pub fn view(
  props: Props(message),
  attrs: List(Attribute(message)),
  children: List(Element(message)),
) {
  html.a(
    [
      attribute.class("p-4"),
      attribute.class("flex flex-col gap-2"),
      attribute.class("bg-(--march-200) hover:bg-(--march-300)"),
      attribute.class("border"),
      attribute.href(props.href),
      case string.starts_with(props.href, "/") {
        True -> attribute.none()
        False -> attribute.target("_blank")
      },
      ..attrs
    ],
    [
      html.h5([attribute.class("flex items-center gap-2")], [
        props.icon([]),
        html.text(props.title),
        case string.starts_with(props.href, "/") {
          True -> phosphor.arrow_right_regular([attribute.class("ml-auto")])
          False -> phosphor.arrow_square_out_fill([attribute.class("ml-auto")])
        },
      ]),
      ..children
    ],
  )
}
