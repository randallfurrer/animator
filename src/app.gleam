//// Animator -- an application for program-generated drawings.

import builtins
import data
import drawing
import editor
import errors
import examples
import gleam/dynamic/decode
import gleam/float
import gleam/int
import gleam/json
import gleam/list
import gleam/result
import gleam/string
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import parser
import render
import shape.{type Path}

const path_color = "#cfe3ff"

const default_shape = 10

const default_speed = 1.0

const library_key = "animator.library"

const new_drawing_value = "__new__"

/// Your app's public address, once you've deployed it in Problem 13, such as
/// "https://your-username.github.io/animator/".
pub const public_url = "https://randallfurrer.github.io/animator/"

/// Set to True if you would like your app's URL included in the course gallery.
pub const include_app_in_gallery = False

/// A link to your video from Problem 14, which anyone with the link can watch.
pub const video_url = "https://drive.google.com/file/d/1qWaVDGDSzvMhPGsoQ7bbvUenNG6rt_KW/view?usp=sharing"

/// Set to True if you would like your video included in the course gallery.
pub const include_video_in_gallery = False

const default_code = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n"

// ── Model ──────────────────────────────────────────────────────────────────────

pub type Model {
  Model(
    // The code in the editor.
    source: String,
    // Whether the code editor is shown.
    code_open: Bool,
    // Value passed to draw as shape_slider, in [0, 100].
    shape_slider: Int,
    // Animation rate: 1.0 normal, negative plays backward.
    speed: Float,
    // Named drawings available in the drop-down.
    drawings: List(#(String, String)),
    // Currently selected drawing name.
    current: String,
    output: String,
  )
}

pub type Msg {
  SetCode(String)
  SetShapeSlider(String)
  SetSpeed(String)
  SelectDrawing(String)
  CreateDrawing(String)

  // Layout controls
  ToggleCode
}

// ── Drawing library (localStorage) ─────────────────────────────────────────────

fn encode_library(current: String, drawings: List(#(String, String))) -> String {
  json.object([
    #("current", json.string(current)),
    #(
      "drawings",
      json.array(drawings, fn(pair) {
        let #(name, source) = pair
        json.object([
          #("name", json.string(name)),
          #("source", json.string(source)),
        ])
      }),
    ),
  ])
  |> json.to_string
}

fn decode_library(
  raw: String,
) -> Result(#(String, List(#(String, String))), Nil) {
  let drawing_decoder = {
    use name <- decode.field("name", decode.string)
    use source <- decode.field("source", decode.string)
    decode.success(#(name, source))
  }
  let decoder = {
    use current <- decode.field("current", decode.string)
    use drawings <- decode.field("drawings", decode.list(drawing_decoder))
    decode.success(#(current, drawings))
  }
  json.parse(raw, decoder)
  |> result.replace_error(Nil)
}

fn save_library(current: String, drawings: List(#(String, String))) -> Nil {
  data.storage_set(library_key, encode_library(current, drawings))
}

fn load_library() -> #(String, List(#(String, String)), String) {
  case data.storage_get(library_key) {
    Ok(raw) ->
      case decode_library(raw) {
        Ok(#(current, drawings)) if drawings != [] -> {
          let drawings = merge_examples(drawings)
          let #(current, source) = case list.key_find(drawings, current) {
            Ok(source) -> #(current, source)
            Error(_) -> {
              let assert [#(name, source), ..] = drawings
              #(name, source)
            }
          }
          #(current, drawings, source)
        }
        _ -> default_library()
      }
    Error(_) -> default_library()
  }
}

fn default_library() -> #(String, List(#(String, String)), String) {
  let drawings = examples.all
  let assert [#(name, source), ..] = drawings
  #(name, drawings, source)
}

/// Add any example drawings that are missing from a saved library, without
/// overwriting drawings the user already customized.
fn merge_examples(
  drawings: List(#(String, String)),
) -> List(#(String, String)) {
  list.fold(examples.all, drawings, fn(acc, pair) {
    let #(name, source) = pair
    case list.key_find(acc, name) {
      Ok(_) -> acc
      Error(_) -> list.append(acc, [#(name, source)])
    }
  })
}

fn set_drawing_source(
  drawings: List(#(String, String)),
  name: String,
  source: String,
) -> List(#(String, String)) {
  case list.key_find(drawings, name) {
    Ok(_) ->
      list.map(drawings, fn(pair) {
        case pair {
          #(n, _) if n == name -> #(n, source)
          other -> other
        }
      })
    Error(_) -> list.append(drawings, [#(name, source)])
  }
}

fn load_drawing(model: Model, name: String, source: String) -> #(Model, Effect(Msg)) {
  let drawings = set_drawing_source(model.drawings, name, source)
  save_library(name, drawings)
  let next =
    Model(..model, current: name, drawings: drawings, source: source, output: "")
  #(
    next,
    effect.batch([
      editor.mount(source, SetCode),
      effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
    ]),
  )
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let #(current, drawings, source) = load_library()
  #(
    Model(
      source: source,
      code_open: True,
      shape_slider: default_shape,
      speed: default_speed,
      drawings: drawings,
      current: current,
      output: "",
    ),
    // Effects that happen automatically at the start go here.
    effect.batch([
      editor.mount(source, SetCode),
      effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
    ]),
  )
}

fn to_render_paths(paths: List(Path)) -> List(render.RenderPath) {
  list.map(paths, fn(path) { render.render_path(path, path_color) })
}

/// Push paths to the canvas and restart the animation from time 0.
fn animate(paths: List(Path)) -> Effect(Msg) {
  effect.from(fn(_dispatch) {
    render.set_drawing(to_render_paths(paths))
    render.reset_clock()
  })
}

/// Replace the drawing but keep the current clock (used when the shape slider moves).
fn refresh_drawing(paths: List(Path)) -> Effect(Msg) {
  effect.from(fn(_dispatch) { render.set_drawing(to_render_paths(paths)) })
}

fn apply_speed(rate: Float) -> Effect(Msg) {
  effect.from(fn(_dispatch) { render.set_speed(rate) })
}

/// HTML range inputs often report whole numbers as "3" / "-3", but Gleam's
/// float.parse only accepts a decimal point. Accept both forms.
fn parse_rate(raw: String, fallback: Float) -> Float {
  case float.parse(raw) {
    Ok(n) -> n
    Error(_) ->
      case int.parse(raw) {
        Ok(n) -> int.to_float(n)
        Error(_) -> fallback
      }
  }
}

// Parse and evaluate a draw function at the given shape-slider value, returning
// the rendered paths on success, or a human-readable message on failure.
fn run_source(shape_slider: Int, source: String) -> Result(List(Path), String) {
  case parser.parse_program(source, builtins.global_frame()) {
    Error(msg) -> Error(msg)
    Ok(program) ->
      drawing.try_draw(shape_slider, program)
      // Convert Error(EvalError) to Error(String) with a useful error message.
      |> result.map_error(errors.error_message)
  }
}

// ── Update ─────────────────────────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    // After each keystroke in the editor, evaluate user code and animate.
    SetCode(text) -> {
      let drawings = set_drawing_source(model.drawings, model.current, text)
      save_library(model.current, drawings)
      let next = Model(..model, source: text, drawings: drawings)
      case run_source(model.shape_slider, text) {
        // Parsed and evaluated: animate the paths from the start.
        Ok(paths) -> #(Model(..next, output: ""), animate(paths))
        // Broken (parse or evaluation): show the error; leave the last drawing.
        Error(err) -> #(Model(..next, output: err), effect.none())
      }
    }

    SelectDrawing(name) ->
      case name == new_drawing_value {
        True -> #(
          model,
          effect.from(fn(dispatch) {
            dispatch(CreateDrawing(data.prompt_drawing_name()))
          }),
        )
        False ->
          case list.key_find(model.drawings, name) {
            Ok(source) -> load_drawing(model, name, source)
            Error(_) -> #(model, effect.none())
          }
      }

    CreateDrawing(raw_name) -> {
      let name = string.trim(raw_name)
      case name {
        "" -> #(model, effect.none())
        _ ->
          case list.key_find(model.drawings, name) {
            Ok(source) -> load_drawing(model, name, source)
            Error(_) -> load_drawing(model, name, default_code)
          }
      }
    }

    SetShapeSlider(raw) -> {
      let shape = case int.parse(raw) {
        Ok(n) -> n
        Error(_) -> model.shape_slider
      }
      let next = Model(..model, shape_slider: shape)
      case run_source(shape, model.source) {
        Ok(paths) -> #(Model(..next, output: ""), refresh_drawing(paths))
        Error(err) -> #(Model(..next, output: err), effect.none())
      }
    }

    SetSpeed(raw) -> {
      let rate = parse_rate(raw, model.speed)
      #(Model(..model, speed: rate), apply_speed(rate))
    }
  }
}

// ── View ──────────────────────────────────────────────────────────────────
//
// Two side-by-side panes: the code editor on the left and its rendered output on
// the right. The code column can be hidden to expand the right pane.

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.code_open {
    True -> "app"
    False -> "app code-hidden"
  }
  // The code column still exists even when hidden (CSS collapses it) so the
  // mounted CodeMirror editor keeps its state across show/hide.
  html.div([attr.class(app_class)], [
    html.div([attr.class("code-col")], [
      editor.view_panel(ToggleCode),
    ]),
    view_anim(model),
  ])
}

fn view_anim(model: Model) -> Element(Msg) {
  html.div([attr.class("canvas-area")], [
    view_reveal_code(model),
    html.canvas([attr.id("animation-canvas"), attr.class("canvas")]),
    view_controls(model),
    view_output(model),
  ])
}

fn view_controls(model: Model) -> Element(Msg) {
  html.div([attr.class("controls")], [
    view_drawing_select(model),
    view_slider(
      "shape",
      "shape-slider",
      int.to_string(model.shape_slider),
      "0",
      "100",
      "1",
      SetShapeSlider,
    ),
    view_slider(
      "speed",
      "speed-slider",
      float.to_string(model.speed),
      // Gradescope: left end must be negative, right end must be > 1.
      "-2",
      "2",
      "0.1",
      SetSpeed,
    ),
  ])
}

fn view_drawing_select(model: Model) -> Element(Msg) {
  let options =
    list.map(model.drawings, fn(pair) {
      let #(name, _) = pair
      html.option(
        [
          attr.value(name),
          attr.selected(name == model.current),
        ],
        name,
      )
    })
  html.label([attr.class("control drawing-control")], [
    html.span([attr.class("control-label")], [html.text("drawing")]),
    html.select(
      [
        attr.attribute("data-test-id", "drawing-select"),
        attr.value(model.current),
        event.on_change(SelectDrawing),
      ],
      list.append(options, [
        html.option([attr.value(new_drawing_value)], "New drawing…"),
      ]),
    ),
  ])
}

fn view_slider(
  label: String,
  test_id: String,
  value: String,
  min: String,
  max: String,
  step: String,
  on_input: fn(String) -> Msg,
) -> Element(Msg) {
  html.label([attr.class("control")], [
    html.span([attr.class("control-label")], [html.text(label)]),
    html.input([
      attr.type_("range"),
      attr.attribute("data-test-id", test_id),
      attr.min(min),
      attr.max(max),
      attr.step(step),
      attr.value(value),
      event.on_input(on_input),
    ]),
    html.span([attr.class("control-value")], [html.text(value)]),
  ])
}

fn view_output(model: Model) -> Element(Msg) {
  case model.output {
    "" -> element.none()
    msg ->
      html.pre([attr.class("output error")], [
        html.text("Error:\n" <> msg),
      ])
  }
}

// The button that brings the code column back, overlaid on the top-left of the
// right pane. Nothing is rendered while the column is already showing (its own
// header holds the button that hides it).
fn view_reveal_code(model: Model) -> Element(Msg) {
  case model.code_open {
    True -> element.none()
    False ->
      html.button(
        [
          attr.class("icon-btn reveal-code"),
          attr.attribute("title", "Show code"),
          event.on_click(ToggleCode),
        ],
        [html.text("⟩")],
      )
  }
}

// ── Main ───────────────────────────────────────────────────────────────────────

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
