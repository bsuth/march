import components/copy_button
import core/engine/board.{type Board}
import core/engine/mode.{type Mode}
import core/lobby.{type Lobby}
import gleam/option.{type Option}
import routes/lobby/mode_preset.{type ModePreset}
import rsvp

pub type Message {
  ApiLobbyGetResponse(Result(Lobby, rsvp.Error(String)))
  OnUrlCopyButtonMessage(copy_button.Message(Message))
  SetBoard(Board)
  SetHandSize(Int)
  SetMode(Mode)
  SetModePreset(ModePreset)
  SetPlayerReady(String, Bool)
  SetPlayerUserId(Int, Option(String))
  StartGame
  TerminateLobby
  ToggleDoubles
}
