import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode.{type Decoder}
import mist

pub fn use_decode(
  state: state,
  payload: Dynamic,
  decoder: Decoder(payload),
  callback: fn(payload) -> mist.Next(state, user_message),
) {
  case decode.run(payload, decoder) {
    Ok(payload) -> callback(payload)
    _ -> mist.continue(state)
  }
}
