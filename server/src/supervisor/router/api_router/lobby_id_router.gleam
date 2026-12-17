import core/lobby
import gleam/erlang/process
import gleam/http/request.{type Request}
import ipc
import mist
import names.{type Names}
import supervisor/router/router_utils

pub fn get(names: Names, _req: Request(mist.Connection), lobby_id: String) {
  let lobby_subject =
    names.lobby_manager
    |> process.named_subject()
    |> process.call(100, fn(reply_subject) {
      ipc.LobbyManagerGet(lobby_id:, reply_subject:)
    })

  case lobby_subject {
    Ok(lobby_subject) ->
      lobby_subject
      |> process.call(100, fn(reply_subject) { ipc.LobbyGet(reply_subject:) })
      |> lobby.json()
      |> router_utils.json_response()

    _ -> router_utils.not_found_response()
  }
}
