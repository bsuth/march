import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import phosphor

pub fn view(
  href: String,
  title: String,
  icon: fn(List(Attribute(message))) -> Element(message),
  attrs: List(Attribute(message)),
  children: List(Element(message)),
) {
  html.a(
    [
      attribute.class("p-4"),
      attribute.class("flex flex-col gap-2"),
      attribute.class("bg-(--march-200) hover:bg-(--march-300)"),
      attribute.href(href),
      case string.starts_with(href, "/") {
        True -> attribute.none()
        False -> attribute.target("_blank")
      },
      ..attrs
    ],
    [
      html.h5([attribute.class("flex items-center gap-2")], [
        icon([]),
        html.text(title),
        case string.starts_with(href, "/") {
          True -> phosphor.arrow_right_regular([attribute.class("ml-auto")])
          False -> phosphor.arrow_square_out_fill([attribute.class("ml-auto")])
        },
      ]),
      ..children
    ],
  )
}
