import lustre/attribute.{type Attribute}
import lustre/element/html

pub fn view(attrs: List(Attribute(message))) {
  html.input([
    attribute.class("w-full p-2"),
    attribute.class("ring"),
    attribute.class("outline-none"),
    attribute.class("focus:ring-2"),
    ..attrs
  ])
}
