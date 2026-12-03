import components/button
import components/clipboard_copy
import components/icon_button
import components/single_select
import components/text_area
import components/text_input
import components/toggle

pub fn register() {
  let assert Ok(_) = button.register()
  let assert Ok(_) = clipboard_copy.register()
  let assert Ok(_) = icon_button.register()
  let assert Ok(_) = single_select.register()
  let assert Ok(_) = text_area.register()
  let assert Ok(_) = text_input.register()
  let assert Ok(_) = toggle.register()
}
