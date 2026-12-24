import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import phosphor

pub type Props {
  Props(loading: Bool)
}

pub fn view(
  props: Props,
  attrs: List(Attribute(message)),
  children: List(Element(message)),
) {
  html.button(
    [
      attribute.class("px-4 py-2"),
      attribute.class("flex justify-center items-center gap-2"),
      attribute.class("bg-(--march-800)"),
      attribute.class("text-(--march-50)"),
      attribute.class("cursor-pointer"),
      attribute.class("not-disabled:hover:bg-(--march-700)"),
      attribute.class("not-disabled:active:bg-(--march-600)"),
      attribute.class("disabled:cursor-not-allowed disabled:opacity-70"),
      case props.loading {
        True -> attribute.disabled(True)
        False -> attribute.none()
      },
      attribute.type_("button"),
      ..attrs
    ],
    [
      case props.loading {
        True -> phosphor.circle_notch_regular([attribute.class("animate-spin")])
        False -> element.none()
      },
      ..children
    ],
  )
}
