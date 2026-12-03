import gleam/list
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import phosphor

pub fn view(
  href: String,
  attrs: List(Attribute(message)),
  children: List(Element(message)),
) {
  html.a(
    [
      attribute.class("inline-flex items-center gap-1"),
      attribute.class("text-(--march-primary)"),
      attribute.href(href),
      case string.starts_with(href, "/") {
        True -> attribute.none()
        False -> attribute.target("_blank")
      },
      ..attrs
    ],
    list.append(children, [
      case string.starts_with(href, "/") {
        True -> element.none()
        False -> phosphor.arrow_square_out_fill([])
      },
    ]),
  )
}
