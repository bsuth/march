import gleam/dynamic.{type Dynamic}
import gleam/javascript/promise.{type Promise}

@external(javascript, "./js.js", "focus_left_container")
pub fn focus_left_container(event: Dynamic) -> Bool

@external(javascript, "./js.js", "navigator_clipboard_write_text")
pub fn navigator_clipboard_write_text(text: String) -> Promise(Nil)

@external(javascript, "./js.js", "window_location_host")
pub fn window_location_host() -> String

@external(javascript, "./js.js", "window_location_href")
pub fn window_location_href() -> String

@external(javascript, "./js.js", "window_location_pathname")
pub fn window_location_pathname() -> String
