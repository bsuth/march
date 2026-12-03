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
  let #(title, icon) = case variant {
    Danger -> #("Danger", phosphor.warning_regular)
    Info -> #("Info", phosphor.info_regular)
    Success -> #("Success", phosphor.check_circle_regular)
    Tip -> #("Tip", phosphor.lightbulb_regular)
    Warning -> #("Warning", phosphor.warning_circle_regular)
  }

  html.div(
    [
      attribute.class("p-3"),
      attribute.class("flex flex-col gap-2"),
      attribute.class("border-l-8"),
      attribute.class(case variant {
        Danger -> "bg-(--march-danger)/10 border-(--march-danger)"
        Info -> "bg-(--march-info)/10 border-(--march-info)"
        Success -> "bg-(--march-success)/10 border-(--march-success)"
        Tip -> "bg-(--march-primary)/10 border-(--march-primary)"
        Warning -> "bg-(--march-warning)/10 border-(--march-warning)"
      }),
      ..attrs
    ],
    [
      html.div(
        [
          attribute.class("flex items-center gap-2"),
          attribute.class(case variant {
            Danger -> "text-(--march-danger)"
            Info -> "text-(--march-info)"
            Success -> "text-(--march-success)"
            Tip -> "text-(--march-primary)"
            Warning -> "text-(--march-warning)"
          }),
        ],
        [
          icon([attribute.class("size-6")]),
          html.h6([], [html.text(title)]),
        ],
      ),
      ..children
    ],
  )
}
