import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

pub fn view(attrs: List(Attribute(message)), child: Element(message)) {
  html.div(
    [
      attribute.class("flex justify-center items-center gap-4"),
      attribute.class("text-nowrap"),
      ..attrs
    ],
    [
      html.hr([attribute.class("grow opacity-40")]),
      child,
      html.hr([attribute.class("grow opacity-40")]),
    ],
  )
}
