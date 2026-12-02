//// Convert each shape into a list of points called a RenderPath.

import gleam/float
import gleam/int
import shape.{
  type Path, type Point, Arc, Circle, ColorArc, ColorCircle, ColorLine,
  ColorPolyline, ColorTriangle, Line, Point, Polyline, Triangle,
}

/// One path as canvas.mjs setDrawing consumes it (field by field): the
/// polyline, stroke colour/width, and the start and end times (in tenths of a second)
/// between which the reveal runs — so the renderer's clock needs no shape
/// knowledge.
pub type RenderPath {
  RenderPath(
    points: List(Point),
    thickness: Float,
    color: String,
    start: Float,
    end: Float,
  )
}

// ── The canvas (canvas.mjs) ───────────────────────────────────────────────────

/// Replace the drawing being animated in the page's
/// `<canvas id="animation-canvas">` element. If that element doesn't appear within
/// about 10 seconds, this logs an error to the browser console. This keeps the
/// current time, so a drawing that replaces a finished one appears complete. To
/// animate it from the start, also call reset_clock.
@external(javascript, "./canvas.mjs", "setDrawing")
pub fn set_drawing(paths: List(RenderPath)) -> Nil

/// Set the animation's speed, as a multiple of its normal speed: 1.0 is normal and
/// is where it starts, 0.0 pauses, and a negative rate plays it backward.
/// Time stops at the start of the drawing and when its last path finishes, so
/// playing a finished drawing again takes a call to reset_clock.
@external(javascript, "./canvas.mjs", "setSpeed")
pub fn set_speed(rate: Float) -> Nil

/// Jump the animation back to its start, where the canvas is empty.
@external(javascript, "./canvas.mjs", "resetClock")
pub fn reset_clock() -> Nil

@external(javascript, "./math_ffi.mjs", "cos")
fn cos(radians: Float) -> Float

@external(javascript, "./math_ffi.mjs", "sin")
fn sin(radians: Float) -> Float

pub fn render_path(path: Path, default_color: String) -> RenderPath {
  case path.shape {
    Line(a, b) ->
      RenderPath([a, b], path.thickness, default_color, path.start, path.end)
    ColorLine(a, b, color) ->
      RenderPath([a, b], path.thickness, color, path.start, path.end)
    Circle(center, radius) ->
      RenderPath(
        circle_points(center, radius),
        path.thickness,
        default_color,
        path.start,
        path.end,
      )
    ColorCircle(center, radius, color) ->
      RenderPath(
        circle_points(center, radius),
        path.thickness,
        color,
        path.start,
        path.end,
      )
    Triangle(a, b, c) ->
      RenderPath(
        [a, b, c, a],
        path.thickness,
        default_color,
        path.start,
        path.end,
      )
    ColorTriangle(a, b, c, color) ->
      RenderPath([a, b, c, a], path.thickness, color, path.start, path.end)
    Polyline(points) ->
      RenderPath(points, path.thickness, default_color, path.start, path.end)
    ColorPolyline(points, color) ->
      RenderPath(points, path.thickness, color, path.start, path.end)
    Arc(center, radius, start_angle, end_angle) ->
      RenderPath(
        arc_points(center, radius, start_angle, end_angle),
        path.thickness,
        default_color,
        path.start,
        path.end,
      )
    ColorArc(center, radius, start_angle, end_angle, color) ->
      RenderPath(
        arc_points(center, radius, start_angle, end_angle),
        path.thickness,
        color,
        path.start,
        path.end,
      )
  }
}

fn circle_points(center: Point, radius: Float) -> List(Point) {
  arc_points(center, radius, 0.0, 360.0)
}

fn arc_points(
  center: Point,
  radius: Float,
  start_angle: Float,
  end_angle: Float,
) -> List(Point) {
  let span = end_angle -. start_angle
  let steps = int.max(8, float.round(float.absolute_value(span) /. 6.0))
  let step = span /. int.to_float(steps)
  sample_arc(center, radius, start_angle, step, 0, steps, [])
}

fn sample_arc(
  center: Point,
  radius: Float,
  start_angle: Float,
  step: Float,
  i: Int,
  steps: Int,
  acc: List(Point),
) -> List(Point) {
  case i > steps {
    True -> list_reverse(acc)
    False -> {
      let deg = start_angle +. step *. int.to_float(i)
      let rad = deg *. 3.141592653589793 /. 180.0
      let point =
        Point(
          center.x +. radius *. cos(rad),
          center.y +. radius *. sin(rad),
        )
      sample_arc(center, radius, start_angle, step, i + 1, steps, [
        point,
        ..acc
      ])
    }
  }
}

fn list_reverse(xs: List(Point)) -> List(Point) {
  reverse_loop(xs, [])
}

fn reverse_loop(xs: List(Point), acc: List(Point)) -> List(Point) {
  case xs {
    [] -> acc
    [x, ..rest] -> reverse_loop(rest, [x, ..acc])
  }
}
