import lustre
import lustre/portal
import main/init.{init}
import main/update.{update}
import main/view.{view}

pub fn main() {
  let assert Ok(_) = portal.register()

  let assert Ok(_) =
    lustre.application(init, update, view) |> lustre.start("#app", Nil)
}
