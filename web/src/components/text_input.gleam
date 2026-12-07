import lustre/attribute.{type Attribute}
import lustre/element/html

pub fn view(attrs: List(Attribute(message))) {
  html.input([
    attribute.class("w-full px-2 py-1"),
    attribute.class("ring"),
    attribute.class("outline-none"),
    attribute.class("focus:ring-2"),
    ..attrs
  ])
}
