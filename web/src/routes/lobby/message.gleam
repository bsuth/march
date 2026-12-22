import components/copy_button
import components/multi_select
import components/single_select
import core/engine/board.{type Board}
import core/engine/mode.{type Mode}
import core/engine/trait.{type Trait}
import core/lobby.{type Lobby}
import gleam/option.{type Option}
import routes/lobby/mode_preset.{type ModePreset}
import rsvp

pub type Message {
  ApiLobbyGetResponse(Result(Lobby, rsvp.Error(String)))
  EditNameCancel
  EditNameConfirm
  EditNameKeypress(String)
  EditNameSet(String)
  EditNameStart
  OnBoardHeightSelectMessage(single_select.Message(Message, Int))
  OnBoardWidthSelectMessage(single_select.Message(Message, Int))
  OnHandSizeSelectMessage(single_select.Message(Message, Int))
  OnModePresetSelectMessage(single_select.Message(Message, ModePreset))
  OnModeJackSelectMessage(multi_select.Message(Message, Trait))
  OnModeQueenSelectMessage(multi_select.Message(Message, Trait))
  OnModeKingSelectMessage(multi_select.Message(Message, Trait))
  OnModeAceSelectMessage(multi_select.Message(Message, Trait))
  OnP1SelectMessage(single_select.Message(Message, Option(String)))
  OnP2SelectMessage(single_select.Message(Message, Option(String)))
  OnP3SelectMessage(single_select.Message(Message, Option(String)))
  OnP4SelectMessage(single_select.Message(Message, Option(String)))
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
