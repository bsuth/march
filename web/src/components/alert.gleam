import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import phosphor

pub type Variant {
  Danger
  Info
  Success
  Tip
  Warning
}

pub fn view(
  variant: Variant,
  attrs: List(Attribute(message)),
  children: List(Element(message)),
) {
  let icon = case variant {
    Danger -> phosphor.warning_regular
    Info -> phosphor.info_regular
    Success -> phosphor.check_circle_regular
    Tip -> phosphor.lightbulb_regular
    Warning -> phosphor.warning_circle_regular
  }

  html.div(
    [
      attribute.class("p-2"),
      attribute.class("flex items-center gap-2"),
      attribute.class("border"),
      attribute.class(case variant {
        Danger ->
          "text-(--march-danger) bg-(--march-danger)/10 border-(--march-danger)"
        Info -> "text-(--march-info) bg-(--march-info)/10 border-(--march-info)"
        Success ->
          "text-(--march-success) bg-(--march-success)/10 border-(--march-success)"
        Tip ->
          "text-(--march-primary) bg-(--march-primary)/10 border-(--march-primary)"
        Warning ->
          "text-(--march-warning) bg-(--march-warning)/10 border-(--march-warning)"
      }),
      ..attrs
    ],
    [icon([attribute.class("size-6")]), ..children],
  )
}
