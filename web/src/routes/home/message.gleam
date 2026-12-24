import routes/home/create_lobby
import rsvp

pub type Message {
  ApiLobbyPostResponse(Result(String, rsvp.Error(String)))
  HeroEngineResolveTimeout
  HeroEngineSetTimeout(Int)
  OnCreateLobbyMessage(create_lobby.Message(Message))
  SetCreateLobbyModalVisible(Bool)
  SubmitLobbyPostRequest
}
