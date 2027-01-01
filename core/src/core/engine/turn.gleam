import core/engine/card.{type Card}
import gleam/dynamic/decode
import gleam/json
import gleam/option.{type Option}

pub type Turn {
  Controlled(
    player_index: Int,
    lead: Option(#(Int, Int)),
    marches: List(Int),
    deploy: Option(Card),
    draw: Option(Card),
  )
  Observed(
    player_index: Int,
    lead: Option(#(Int, Int)),
    marches: List(Int),
    deploy: Option(Card),
    draw: Bool,
  )
}

pub type Request {
  Request(lead: Option(#(Int, Int)), marches: List(Int), deploy: Option(Card))
}

pub const empty_request =
  Request(lead: option.None, marches: [], deploy: option.None)

// -----------------------------------------------------------------------------
// Encoding / Decoding
// -----------------------------------------------------------------------------

pub fn json(turn: Turn) {
  json.object([
    #("player_index", json.int(turn.player_index)),
    #(
      "lead",
      json.nullable(turn.lead, fn(lead) {
        json.object([
          #("source", json.int(lead.0)),
          #("dest", json.int(lead.1)),
        ])
      }),
    ),
    #("marches", json.array(turn.marches, json.int)),
    #("deploy", json.nullable(turn.deploy, card.json)),
    #("draw", case turn {
      Controlled(_, _, _, _, draw) -> json.nullable(draw, card.json)
      Observed(_, _, _, _, draw) -> json.bool(draw)
    }),
  ])
}

pub fn decoder() {
  use player_index <- decode.field("player_index", decode.int)

  use lead <- decode.field(
    "lead",
    decode.optional({
      use source <- decode.field("source", decode.int)
      use dest <- decode.field("dest", decode.int)
      decode.success(#(source, dest))
    }),
  )

  use marches <- decode.field("marches", decode.list(decode.int))
  use deploy <- decode.field("deploy", decode.optional(card.decoder()))

  let controlled_decoder = {
    use draw <- decode.field("draw", decode.optional(card.decoder()))
    decode.success(Controlled(player_index:, lead:, marches:, deploy:, draw:))
  }

  let observed_decoder = {
    use draw <- decode.field("draw", decode.bool)
    decode.success(Observed(player_index:, lead:, marches:, deploy:, draw:))
  }

  decode.one_of(controlled_decoder, [observed_decoder])
}

pub fn request_json(request: Request) {
  json.object([
    #(
      "lead",
      json.nullable(request.lead, fn(lead) {
        json.object([
          #("source", json.int(lead.0)),
          #("dest", json.int(lead.1)),
        ])
      }),
    ),
    #("marches", json.array(request.marches, json.int)),
    #("deploy", json.nullable(request.deploy, card.json)),
  ])
}

pub fn request_decoder() {
  use lead <- decode.field(
    "lead",
    decode.optional({
      use source <- decode.field("source", decode.int)
      use dest <- decode.field("dest", decode.int)
      decode.success(#(source, dest))
    }),
  )

  use marches <- decode.field("marches", decode.list(decode.int))
  use deploy <- decode.field("deploy", decode.optional(card.decoder()))

  decode.success(Request(lead:, marches:, deploy:))
}

// -----------------------------------------------------------------------------
// Lib
// -----------------------------------------------------------------------------

pub fn to_observed(turn: Turn) {
  case turn {
    Controlled(player_index, lead, marches, deploy, draw) ->
      Observed(player_index, lead, marches, deploy, option.is_some(draw))
    Observed(..) -> turn
  }
}

pub fn is_yield(turn: Turn) {
  option.is_none(turn.lead) && option.is_none(turn.deploy)
}

pub fn undo(request: Request) {
  case request {
    Request(lead, marches, option.Some(_)) ->
      Request(lead, marches, option.None)
    Request(lead, [_, ..marches], _) -> Request(lead, marches, option.None)
    _ -> Request(option.None, [], option.None)
  }
}
