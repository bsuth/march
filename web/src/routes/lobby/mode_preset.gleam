import core/engine/mode.{type Mode}
import yuzu

pub type ModePreset {
  Classic
  Standard
  Custom
}

// -----------------------------------------------------------------------------
// Encoding / Decoding
// -----------------------------------------------------------------------------

pub fn to_string(mode_preset: ModePreset) {
  case mode_preset {
    Classic -> "classic"
    Standard -> "standard"
    Custom -> "custom"
  }
}

pub fn from_string(mode_preset_string: String) {
  case mode_preset_string {
    "classic" -> Ok(Classic)
    "standard" -> Ok(Standard)
    "custom" -> Ok(Custom)
    _ -> Error(Nil)
  }
}

// -----------------------------------------------------------------------------
// Lib
// -----------------------------------------------------------------------------

pub fn from_mode(mode: Mode) {
  use <- yuzu.false(mode == mode.classic(), Classic)
  use <- yuzu.false(mode == mode.standard(), Standard)
  Custom
}

pub fn label(mode_preset: ModePreset) {
  case mode_preset {
    Classic -> "Classic"
    Standard -> "Standard"
    Custom -> "Custom"
  }
}
