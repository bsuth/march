import blocks/tutorial
import core/engine/card.{type Card}
import core/engine/turn

pub type Message {
  Deploy(Card)
  OnTutorialMessage(tutorial.Message)
  OnUpdateTurnRequest(turn.Request)
  ResetTurnRequest
  ShuffleCards
}
