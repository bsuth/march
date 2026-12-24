import lustre/attribute.{type Attribute}
import phosphor

pub fn view(value: Bool, attrs: List(Attribute(message))) {
  case value {
    True ->
      phosphor.check_square_regular([
        attribute.class("size-10 text-(--march-success)"),
        ..attrs
      ])

    False ->
      phosphor.x_square_regular([
        attribute.class("size-10 text-(--march-danger)"),
        ..attrs
      ])
  }
}
