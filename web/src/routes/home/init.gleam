import components/multi_select
import components/single_select
import core/engine
import core/engine/settings as engine_settings
import lib/mode_preset
import lustre/effect
import main/app.{type App}
import routes/home/bindings
import routes/home/create_lobby
import routes/home/message
import routes/home/model.{type Model, Model}

pub fn init(app: App) {
  let hero_engine =
    engine_settings.classic()
    |> engine.new_kernel()
    |> engine.new()

  #(
    Model(
      app:,
      create_lobby_loading: False,
      create_lobby_modal_visible: False,
      create_lobby_model: create_lobby.Model(
        board_size_select_model: single_select.Model(open: False),
        engine_settings: engine_settings.standard(),
        mode_preset: mode_preset.Standard,
        hand_size_select_model: single_select.Model(open: False),
        mode_preset_select_model: single_select.Model(open: False),
        mode_jack_select_model: multi_select.Model(open: False),
        mode_queen_select_model: multi_select.Model(open: False),
        mode_king_select_model: multi_select.Model(open: False),
        mode_ace_select_model: multi_select.Model(open: False),
        name: "",
      ),
      hero_engine:,
      hero_engine_timeout: 0,
      post_lobby_request_loading: False,
    ),
    effect.from(fn(dispatch) {
      fn() { dispatch(message.HeroEngineResolveTimeout) }
      |> bindings.set_timeout(1000)
      |> message.HeroEngineSetTimeout()
      |> dispatch
    }),
  )
}

pub fn deinit(model: Model) {
  bindings.clear_timeout(model.hero_engine_timeout)
}
