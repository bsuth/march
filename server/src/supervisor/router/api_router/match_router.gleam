import core/match
import gleam/erlang/process
import gleam/http/request.{type Request}
import ipc
import mist
import names.{type Names}
import supervisor/router/middleware
import supervisor/router/router_utils

pub fn get(names: Names, req: Request(mist.Connection), match_id: String) {
  use user <- middleware.ensure_user(req)

  let match_subject =
    names.match_manager
    |> process.named_subject()
    |> process.call(100, fn(reply_subject) {
      ipc.MatchManagerGet(match_id:, reply_subject:)
    })

  case match_subject {
    Ok(match_subject) ->
      match_subject
      |> process.call(100, fn(reply_subject) { ipc.MatchGet(reply_subject:) })
      |> match.mask(user)
      |> match.json()
      |> router_utils.json_response()

    _ -> router_utils.not_found_response()
  }
}
