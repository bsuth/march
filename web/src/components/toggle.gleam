import lustre/attribute.{type Attribute}
import lustre/element/html
import phosphor

pub type Props(message) {
  Props(mode: Mode, value: Bool)
}

pub type Mode {
  Read
  Write
  Disabled
}

pub fn view(props: Props(message), attrs: List(Attribute(message))) {
  let icon_attributes = [
    attribute.class("size-10"),
    attribute.class("text-(--march-50)"),
    attribute.class("select-none"),
  ]

  html.div(
    [
      attribute.class("w-fit flex"),
      case props.mode {
        Write -> attribute.class("cursor-pointer")
        _ -> attribute.none()
      },
      ..attrs
    ],
    [
      phosphor.x_circle_regular([
        attribute.class("bg-(--march-danger)"),
        case props.mode, props.value {
          Read, True -> attribute.class("hidden")
          Write, True -> attribute.class("opacity-50")
          Disabled, _ -> attribute.class("opacity-50")
          _, _ -> attribute.none()
        },
        ..icon_attributes
      ]),
      phosphor.check_circle_regular([
        attribute.class("bg-(--march-success)"),
        case props.mode, props.value {
          Read, False -> attribute.class("hidden")
          Write, False -> attribute.class("opacity-50")
          Disabled, _ -> attribute.class("opacity-50")
          _, _ -> attribute.none()
        },
        ..icon_attributes
      ]),
    ],
  )
}
