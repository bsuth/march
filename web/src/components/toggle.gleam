import components/bool_display
import lustre/attribute.{type Attribute}
import lustre/element/html

pub type Props {
  Props(value: Bool, disabled: Bool)
}

pub fn view(props: Props, attrs: List(Attribute(message))) {
  html.div(
    [
      attribute.class("w-fit flex select-none"),
      case props.disabled {
        True -> attribute.class("opacity-80 cursor-not-allowed")
        False -> attribute.class("cursor-pointer")
      },
      ..attrs
    ],
    [
      bool_display.view(False, [
        case props.value {
          True -> attribute.class("opacity-50")
          False -> attribute.none()
        },
      ]),
      bool_display.view(True, [
        case props.value {
          True -> attribute.none()
          False -> attribute.class("opacity-50")
        },
      ]),
    ],
  )
}
