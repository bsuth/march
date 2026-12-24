import lustre/attribute
import lustre/element/html
import phosphor

pub fn not_found_view() {
  html.div(
    [
      attribute.class("h-full"),
      attribute.class("flex flex-col items-center justify-center gap-4"),
    ],
    [
      phosphor.empty_regular([attribute.class("size-12")]),
      html.text("Not Found"),
    ],
  )
}

pub fn loading_view() {
  html.div(
    [
      attribute.class("h-full"),
      attribute.class("flex flex-col items-center justify-center gap-4"),
    ],
    [phosphor.circle_notch_regular([attribute.class("size-12 animate-spin")])],
  )
}
