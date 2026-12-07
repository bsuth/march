import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

pub fn view(attrs: List(Attribute(message)), children: List(Element(message))) {
  html.button(
    [
      attribute.class("p-2"),
      attribute.class("flex justify-center items-center"),
      attribute.class("rounded-full"),
      attribute.class("text-(--march-950)"),
      attribute.class("not-disabled:cursor-pointer"),
      attribute.class("not-disabled:hover:bg-(--march-200)"),
      attribute.class("not-disabled:active:bg-(--march-300)"),
      attribute.type_("button"),
      ..attrs
    ],
    children,
  )
}
