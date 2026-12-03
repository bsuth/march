import blocks/tutorial
import core/engine/turn

pub type Message {
  OnTutorialMessage(tutorial.Message)
  OnUpdateTurnRequest(turn.Request)
  ResetTurnRequest
}
