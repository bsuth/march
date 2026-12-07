import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

pub fn view(attrs: List(Attribute(message)), children: List(Element(message))) {
  html.select(
    [
      attribute.class("w-full p-2"),
      attribute.class("border"),
      attribute.class("cursor-pointer outline-none"),
      attribute.class("disabled:opacity-70 disabled:cursor-not-allowed"),
      ..attrs
    ],
    children,
  )
}
