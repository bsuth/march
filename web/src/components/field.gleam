import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

pub fn view(
  label: Element(message),
  attrs: List(Attribute(message)),
  children: List(Element(message)),
) {
  html.div([attribute.class("flex flex-col gap-1"), ..attrs], [
    html.label([attribute.class("text-nowrap")], [label]),
    ..children
  ])
}
