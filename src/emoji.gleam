//// Built-in emoji composers: they return List(Path) values ready for draw.

import evaluator.{type Value, VData, VInt, VList}
import gleam/int
import gleam/list

fn point(x: Int, y: Int) -> Value {
  VData("Point", [VInt(x), VInt(y)])
}

fn path(shape: Value, start: Int, end: Int, thickness: Int) -> Value {
  VData("Path", [shape, VInt(start), VInt(end), VInt(thickness)])
}

fn color_circle(cx: Int, cy: Int, radius: Int, color: Int) -> Value {
  VData("ColorCircle", [point(cx, cy), VInt(radius), VInt(color)])
}

fn color_line(x1: Int, y1: Int, x2: Int, y2: Int, color: Int) -> Value {
  VData("ColorLine", [point(x1, y1), point(x2, y2), VInt(color)])
}

fn color_triangle(
  x1: Int,
  y1: Int,
  x2: Int,
  y2: Int,
  x3: Int,
  y3: Int,
  color: Int,
) -> Value {
  VData("ColorTriangle", [
    point(x1, y1),
    point(x2, y2),
    point(x3, y3),
    VInt(color),
  ])
}

fn color_arc(
  cx: Int,
  cy: Int,
  radius: Int,
  start_angle: Int,
  end_angle: Int,
  color: Int,
) -> Value {
  VData("ColorArc", [
    point(cx, cy),
    VInt(radius),
    VInt(start_angle),
    VInt(end_angle),
    VInt(color),
  ])
}

fn color_polyline(points: List(#(Int, Int)), color: Int) -> Value {
  let pts = list.map(points, fn(p) { point(p.0, p.1) })
  VData("ColorPolyline", [VList(pts), VInt(color)])
}

/// Classic yellow happy face. `size` is roughly the face radius.
pub fn happy(cx: Int, cy: Int, size: Int) -> Value {
  let s = int.max(40, size)
  let eye = s / 8
  let eye_x = s * 35 / 100
  let eye_y = 0 - s / 5
  VList([
    path(color_circle(cx, cy, s, 0), 0, 12, 6),
    path(color_circle(cx - eye_x, cy + eye_y, eye, 4), 12, 18, 4),
    path(color_circle(cx + eye_x, cy + eye_y, eye, 4), 12, 18, 4),
    path(color_arc(cx, cy + s / 10, s / 2, 20, 160, 4), 18, 30, 5),
  ])
}

/// Cry / sad face with tear drops.
pub fn cry(cx: Int, cy: Int, size: Int) -> Value {
  let s = int.max(40, size)
  let eye = s / 9
  let eye_x = s * 32 / 100
  let eye_y = 0 - s / 6
  let tear = s / 5
  VList([
    path(color_circle(cx, cy, s, 0), 0, 10, 6),
    path(color_circle(cx - eye_x, cy + eye_y, eye, 4), 10, 16, 4),
    path(color_circle(cx + eye_x, cy + eye_y, eye, 4), 10, 16, 4),
    path(color_arc(cx, cy + s / 3, s / 2, 200, 340, 4), 16, 24, 5),
    path(color_circle(cx - eye_x, cy + eye_y + tear, tear / 2, 1), 24, 32, 3),
    path(color_circle(cx + eye_x, cy + eye_y + tear + 4, tear / 2, 1), 26, 34, 3),
    path(
      color_line(
        cx - eye_x,
        cy + eye_y + eye,
        cx - eye_x,
        cy + eye_y + tear,
        1,
      ),
      24,
      30,
      3,
    ),
    path(
      color_line(
        cx + eye_x,
        cy + eye_y + eye,
        cx + eye_x,
        cy + eye_y + tear + 4,
        1,
      ),
      26,
      32,
      3,
    ),
  ])
}

/// Layered Christmas tree with trunk and ornaments. `size` scales the tree.
pub fn christmas_tree(cx: Int, cy: Int, size: Int) -> Value {
  let s = int.max(60, size)
  let top = cy - s
  let mid = cy - s / 5
  let base = cy + s / 2
  let trunk_top = base
  let trunk_bot = base + s / 3
  let half = s * 3 / 4
  VList([
    path(
      color_triangle(cx, top, cx - half / 2, mid, cx + half / 2, mid, 3),
      0,
      10,
      5,
    ),
    path(
      color_triangle(
        cx,
        top + s / 4,
        cx - half * 3 / 4,
        base - s / 8,
        cx + half * 3 / 4,
        base - s / 8,
        3,
      ),
      8,
      18,
      5,
    ),
    path(
      color_triangle(cx, mid - s / 10, cx - half, base, cx + half, base, 3),
      16,
      26,
      5,
    ),
    path(
      color_polyline(
        [
          #(cx - s / 10, trunk_top),
          #(cx + s / 10, trunk_top),
          #(cx + s / 10, trunk_bot),
          #(cx - s / 10, trunk_bot),
          #(cx - s / 10, trunk_top),
        ],
        4,
      ),
      26,
      34,
      5,
    ),
    path(color_circle(cx - s / 3, mid, s / 14, 2), 34, 40, 4),
    path(color_circle(cx + s / 4, mid + s / 10, s / 14, 0), 36, 42, 4),
    path(color_circle(cx - s / 5, base - s / 6, s / 14, 6), 38, 44, 4),
    path(color_circle(cx + s / 3, base - s / 5, s / 14, 7), 40, 46, 4),
    path(color_circle(cx, top + s / 12, s / 12, 0), 44, 52, 5),
  ])
}

/// Party popper: angled cone with burst streamers and confetti dots.
pub fn party_popper(cx: Int, cy: Int, size: Int) -> Value {
  let s = int.max(50, size)
  let tip_x = cx - s / 2
  let tip_y = cy + s / 3
  let mouth_x = cx + s / 8
  let mouth_y = cy - s / 4
  let burst_x = mouth_x + s / 5
  let burst_y = mouth_y - s / 5
  VList([
    path(
      color_triangle(
        tip_x,
        tip_y,
        mouth_x - s / 8,
        mouth_y - s / 6,
        mouth_x + s / 10,
        mouth_y + s / 5,
        2,
      ),
      0,
      14,
      5,
    ),
    path(
      color_polyline(
        [
          #(mouth_x, mouth_y),
          #(burst_x, burst_y - s / 8),
          #(burst_x + s / 4, burst_y - s / 3),
        ],
        0,
      ),
      14,
      24,
      4,
    ),
    path(
      color_polyline(
        [
          #(mouth_x, mouth_y),
          #(burst_x + s / 10, burst_y),
          #(burst_x + s / 2, burst_y - s / 10),
        ],
        5,
      ),
      16,
      26,
      4,
    ),
    path(
      color_polyline(
        [
          #(mouth_x, mouth_y),
          #(burst_x + s / 8, burst_y + s / 8),
          #(burst_x + s / 3, burst_y + s / 4),
        ],
        6,
      ),
      18,
      28,
      4,
    ),
    path(
      color_polyline(
        [
          #(mouth_x, mouth_y),
          #(burst_x - s / 20, burst_y + s / 5),
          #(burst_x + s / 6, burst_y + s / 2),
        ],
        7,
      ),
      20,
      30,
      4,
    ),
    path(color_circle(burst_x + s / 3, burst_y - s / 4, s / 16, 0), 28, 36, 3),
    path(color_circle(burst_x + s / 2, burst_y, s / 18, 5), 30, 38, 3),
    path(color_circle(burst_x + s / 4, burst_y + s / 3, s / 16, 1), 32, 40, 3),
    path(color_circle(burst_x + s / 5, burst_y - s / 6, s / 20, 6), 34, 42, 3),
    path(color_arc(tip_x + s / 6, tip_y - s / 8, s / 5, 200, 320, 8), 8, 18, 3),
  ])
}
