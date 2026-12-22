export function focus_left_container(event) {
  return (
    !event.relatedTarget ||
    !event.currentTarget.contains(event.relatedTarget)
  );
}

export function navigator_clipboard_write_text(text) {
  return navigator.clipboard.writeText(text);
}

export function window_location_href() {
  return window.location.href
}

export function window_location_host() {
  return window.location.host
}

export function window_location_pathname() {
  return window.location.pathname
}
