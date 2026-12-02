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

/// Loudly-crying face (😭): squinted eyes, open mouth, big tear streams.
pub fn cry(cx: Int, cy: Int, size: Int) -> Value {
  let s = int.max(40, size)
  let eye_x = s * 36 / 100
  let eye_y = 0 - s / 5
  let eye_r = s / 5
  let mouth_y = cy + s / 5
  let mouth_r = s * 28 / 100
  let tear_mid = cy + s / 8
  let tear_end = cy + s * 7 / 10
  let left_tear_x = cx - eye_x
  let right_tear_x = cx + eye_x
  VList([
    // Yellow face
    path(color_circle(cx, cy, s, 0), 0, 10, 6),
    // Squinted closed eyes (∪ arcs)
    path(color_arc(cx - eye_x, cy + eye_y, eye_r, 200, 340, 4), 10, 16, 7),
    path(color_arc(cx + eye_x, cy + eye_y, eye_r, 200, 340, 4), 10, 16, 7),
    // Wide open mouth
    path(color_circle(cx, mouth_y, mouth_r, 4), 16, 24, 6),
    // Thick blue tear streams from each eye
    path(
      color_polyline(
        [
          #(left_tear_x, cy + eye_y + eye_r / 3),
          #(left_tear_x - s / 25, tear_mid),
          #(left_tear_x - s / 18, tear_end),
        ],
        1,
      ),
      24,
      38,
      10,
    ),
    path(
      color_polyline(
        [
          #(right_tear_x, cy + eye_y + eye_r / 3),
          #(right_tear_x + s / 25, tear_mid),
          #(right_tear_x + s / 18, tear_end),
        ],
        1,
      ),
      24,
      38,
      10,
    ),
    // Teardrop blobs at the ends
    path(
      color_circle(left_tear_x - s / 18, tear_end + s / 14, s / 11, 1),
      38,
      46,
      5,
    ),
    path(
      color_circle(right_tear_x + s / 18, tear_end + s / 14, s / 11, 1),
      38,
      46,
      5,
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

/// Front-view NA Miata face (like the classic pop-up smile).
/// `popup` 0–100 raises both headlight pods.
pub fn miata(cx: Int, cy: Int, size: Int, popup: Int) -> Value {
  let s = int.max(90, size)
  let raise = int.min(100, int.max(0, popup))
  let half = s * 95 / 100
  // Layout matched to a head-on NA: wide bumper, hood, twin pop-ups.
  let hood_y = cy - s / 14
  let bumper_top = cy + s / 8
  let bumper_bot = cy + s * 52 / 100
  let smile_y = cy + s * 38 / 100
  let wheel_y = bumper_bot + s / 18
  let wheel_r = s / 7
  // Farther apart horizontally so the twin pop-ups sit nearer the fenders
  let light_x = s * 58 / 100
  let base_y = hood_y - s / 40
  let pod_h = s / 9 + raise * s / 220
  let pod_top = base_y - pod_h
  let lens_r = s / 11 + raise / 18
  let lens_y = base_y - pod_h * 48 / 100
  let signal_y = hood_y + s / 9
  VList([
    // Red body / bumper silhouette (rounded smile-face outline)
    path(
      color_polyline(
        [
          #(cx - half, bumper_top),
          #(cx - half + s / 18, hood_y - s / 10),
          #(cx - s / 2, hood_y - s / 7),
          #(cx - s / 4, hood_y - s / 6),
          #(cx, hood_y - s / 5),
          #(cx + s / 4, hood_y - s / 6),
          #(cx + s / 2, hood_y - s / 7),
          #(cx + half - s / 18, hood_y - s / 10),
          #(cx + half, bumper_top),
          #(cx + half - s / 30, bumper_bot),
          #(cx - half + s / 30, bumper_bot),
          #(cx - half, bumper_top),
        ],
        2,
      ),
      0,
      14,
      7,
    ),
    // Hood center crease
    path(color_line(cx, hood_y - s / 5, cx, bumper_top, 2), 8, 16, 3),
    // Smaller blue glass, then a slightly bigger red body-colored outline on top.
    path(
      color_polyline(
        [
          #(cx - half + s / 12, hood_y - s / 6),
          #(cx - s * 42 / 100, hood_y - s * 52 / 100),
          #(cx + s * 42 / 100, hood_y - s * 52 / 100),
          #(cx + half - s / 12, hood_y - s / 6),
          #(cx - half + s / 12, hood_y - s / 6),
        ],
        1,
      ),
      10,
      20,
      4,
    ),
    path(
      color_polyline(
        [
          #(cx - half + s / 12 - s / 22, hood_y - s / 6 + s / 30),
          #(cx - s * 42 / 100 - s / 22, hood_y - s * 52 / 100 - s / 22),
          #(cx + s * 42 / 100 + s / 22, hood_y - s * 52 / 100 - s / 22),
          #(cx + half - s / 12 + s / 22, hood_y - s / 6 + s / 30),
          #(cx - half + s / 12 - s / 22, hood_y - s / 6 + s / 30),
        ],
        2,
      ),
      14,
      24,
      5,
    ),
    // Wide smiling mouth / lower intake (longer grille)
    path(
      color_polyline(
        [
          #(cx - s * 48 / 100, smile_y - s / 35),
          #(cx - s / 5, smile_y + s / 16),
          #(cx, smile_y + s / 12),
          #(cx + s / 5, smile_y + s / 16),
          #(cx + s * 48 / 100, smile_y - s / 35),
          #(cx + s / 4, smile_y - s / 11),
          #(cx - s / 4, smile_y - s / 11),
          #(cx - s * 48 / 100, smile_y - s / 35),
        ],
        4,
      ),
      22,
      34,
      5,
    ),
    // Amber turn-signal ovals under each eye
    path(
      color_polyline(
        [
          #(cx - light_x - s / 9, signal_y),
          #(cx - light_x + s / 9, signal_y),
          #(cx - light_x + s / 11, signal_y + s / 22),
          #(cx - light_x - s / 11, signal_y + s / 22),
          #(cx - light_x - s / 9, signal_y),
        ],
        7,
      ),
      34,
      44,
      4,
    ),
    path(
      color_polyline(
        [
          #(cx + light_x - s / 9, signal_y),
          #(cx + light_x + s / 9, signal_y),
          #(cx + light_x + s / 11, signal_y + s / 22),
          #(cx + light_x - s / 11, signal_y + s / 22),
          #(cx + light_x - s / 9, signal_y),
        ],
        7,
      ),
      34,
      44,
      4,
    ),
    // Front tires as rectangles (front-on)
    path(
      color_polyline(
        [
          #(cx - half, wheel_y - wheel_r),
          #(cx - half + s / 7, wheel_y - wheel_r),
          #(cx - half + s / 7, wheel_y + wheel_r),
          #(cx - half, wheel_y + wheel_r),
          #(cx - half, wheel_y - wheel_r),
        ],
        8,
      ),
      38,
      50,
      5,
    ),
    path(
      color_polyline(
        [
          #(cx + half - s / 7, wheel_y - wheel_r),
          #(cx + half, wheel_y - wheel_r),
          #(cx + half, wheel_y + wheel_r),
          #(cx + half - s / 7, wheel_y + wheel_r),
          #(cx + half - s / 7, wheel_y - wheel_r),
        ],
        8,
      ),
      38,
      50,
      5,
    ),
    // Left black pop-up housing
    path(
      color_polyline(
        [
          #(cx - light_x - s / 8, base_y),
          #(cx - light_x - s / 9, pod_top),
          #(cx - light_x + s / 9, pod_top),
          #(cx - light_x + s / 8, base_y),
          #(cx - light_x - s / 8, base_y),
        ],
        8,
      ),
      50,
      60,
      6,
    ),
    // Right black pop-up housing
    path(
      color_polyline(
        [
          #(cx + light_x - s / 8, base_y),
          #(cx + light_x - s / 9, pod_top),
          #(cx + light_x + s / 9, pod_top),
          #(cx + light_x + s / 8, base_y),
          #(cx + light_x - s / 8, base_y),
        ],
        8,
      ),
      50,
      60,
      6,
    ),
    // Big round "eye" lenses
    path(color_circle(cx - light_x, lens_y, lens_r, 0), 56, 68, 6),
    path(color_circle(cx + light_x, lens_y, lens_r, 0), 56, 68, 6),
    // Inner lamp rings
    path(color_circle(cx - light_x, lens_y, lens_r * 2 / 3, 8), 62, 70, 3),
    path(color_circle(cx + light_x, lens_y, lens_r * 2 / 3, 8), 62, 70, 3),
  ])
}

/// Riftcrown — a stacked geometric war-sigil: nested stars, hexagram,
/// orbital rings, radial spines, and fang triangles. `twist` (0–100) flares it.
pub fn riftcrown(cx: Int, cy: Int, size: Int, twist: Int) -> Value {
  let s = int.max(90, size)
  let tw = int.min(100, int.max(0, twist))
  let r = s + tw / 4
  let r2 = r * 78 / 100
  let r3 = r * 55 / 100
  let r4 = r * 32 / 100
  let diag = r * 71 / 100
  let diag2 = r2 * 71 / 100
  let fang = r / 5 + tw / 8
  VList([
    // Outer orbital ring
    path(color_circle(cx, cy, r, 6), 0, 10, 4),
    path(color_circle(cx, cy, r2, 1), 4, 14, 3),
    path(color_circle(cx, cy, r3, 5), 8, 18, 3),
    path(color_circle(cx, cy, r4, 0), 12, 22, 4),
    // Cardinal spines
    path(color_line(cx, cy - r, cx, cy + r, 8), 10, 22, 3),
    path(color_line(cx - r, cy, cx + r, cy, 8), 10, 22, 3),
    path(color_line(cx - diag, cy - diag, cx + diag, cy + diag, 2), 14, 26, 3),
    path(color_line(cx + diag, cy - diag, cx - diag, cy + diag, 2), 14, 26, 3),
    // Outer octagon
    path(
      color_polyline(
        [
          #(cx, cy - r),
          #(cx + diag, cy - diag),
          #(cx + r, cy),
          #(cx + diag, cy + diag),
          #(cx, cy + r),
          #(cx - diag, cy + diag),
          #(cx - r, cy),
          #(cx - diag, cy - diag),
          #(cx, cy - r),
        ],
        6,
      ),
      18,
      34,
      4,
    ),
    // Mid octagon
    path(
      color_polyline(
        [
          #(cx, cy - r2),
          #(cx + diag2, cy - diag2),
          #(cx + r2, cy),
          #(cx + diag2, cy + diag2),
          #(cx, cy + r2),
          #(cx - diag2, cy + diag2),
          #(cx - r2, cy),
          #(cx - diag2, cy - diag2),
          #(cx, cy - r2),
        ],
        9,
      ),
      24,
      40,
      3,
    ),
    // Upright triangle
    path(
      color_triangle(cx, cy - r2, cx - r3, cy + r3 / 2, cx + r3, cy + r3 / 2, 2),
      28,
      44,
      5,
    ),
    // Inverted triangle (hexagram lock)
    path(
      color_triangle(cx, cy + r2, cx - r3, cy - r3 / 2, cx + r3, cy - r3 / 2, 1),
      32,
      48,
      5,
    ),
    // Inner diamond
    path(
      color_polyline(
        [
          #(cx, cy - r4),
          #(cx + r4, cy),
          #(cx, cy + r4),
          #(cx - r4, cy),
          #(cx, cy - r4),
        ],
        0,
      ),
      40,
      54,
      4,
    ),
    // Four corner fangs
    path(
      color_triangle(
        cx - diag2,
        cy - diag2,
        cx - diag2 - fang,
        cy - diag2 + fang / 2,
        cx - diag2 + fang / 2,
        cy - diag2 - fang,
        7,
      ),
      46,
      58,
      4,
    ),
    path(
      color_triangle(
        cx + diag2,
        cy - diag2,
        cx + diag2 + fang,
        cy - diag2 + fang / 2,
        cx + diag2 - fang / 2,
        cy - diag2 - fang,
        7,
      ),
      48,
      60,
      4,
    ),
    path(
      color_triangle(
        cx - diag2,
        cy + diag2,
        cx - diag2 - fang,
        cy + diag2 - fang / 2,
        cx - diag2 + fang / 2,
        cy + diag2 + fang,
        7,
      ),
      50,
      62,
      4,
    ),
    path(
      color_triangle(
        cx + diag2,
        cy + diag2,
        cx + diag2 + fang,
        cy + diag2 - fang / 2,
        cx + diag2 - fang / 2,
        cy + diag2 + fang,
        7,
      ),
      52,
      64,
      4,
    ),
    // Orbit beads on the outer ring
    path(color_circle(cx, cy - r, r / 14, 0), 56, 66, 3),
    path(color_circle(cx + r, cy, r / 14, 5), 58, 68, 3),
    path(color_circle(cx, cy + r, r / 14, 0), 60, 70, 3),
    path(color_circle(cx - r, cy, r / 14, 5), 62, 72, 3),
    path(color_circle(cx + diag, cy - diag, r / 16, 2), 64, 74, 3),
    path(color_circle(cx - diag, cy - diag, r / 16, 2), 66, 76, 3),
    path(color_circle(cx + diag, cy + diag, r / 16, 2), 68, 78, 3),
    path(color_circle(cx - diag, cy + diag, r / 16, 2), 70, 80, 3),
    // Inner arc flourishes
    path(color_arc(cx, cy, r3, 10 + tw / 2, 110 + tw / 2, 6), 72, 84, 4),
    path(color_arc(cx, cy, r3, 190 + tw / 2, 290 + tw / 2, 6), 74, 86, 4),
    // Core spark
    path(color_circle(cx, cy, r / 18 + tw / 30, 8), 80, 90, 5),
    path(color_circle(cx, cy, r / 30, 0), 84, 94, 3),
    // Cross-guard bars near core
    path(
      color_polyline(
        [
          #(cx - r4, cy - r4 / 3),
          #(cx - r4 / 3, cy - r4),
          #(cx + r4 / 3, cy - r4),
          #(cx + r4, cy - r4 / 3),
        ],
        3,
      ),
      78,
      88,
      3,
    ),
    path(
      color_polyline(
        [
          #(cx - r4, cy + r4 / 3),
          #(cx - r4 / 3, cy + r4),
          #(cx + r4 / 3, cy + r4),
          #(cx + r4, cy + r4 / 3),
        ],
        3,
      ),
      80,
      90,
      3,
    ),
  ])
}

/// Five-point star outline (point up), connecting every second pentagon vertex.
fn star_poly(cx: Int, cy: Int, r: Int, color: Int) -> Value {
  let p0 = #(cx, cy - r)
  let p1 = #(cx + r * 95 / 100, cy - r * 31 / 100)
  let p2 = #(cx + r * 59 / 100, cy + r * 81 / 100)
  let p3 = #(cx - r * 59 / 100, cy + r * 81 / 100)
  let p4 = #(cx - r * 95 / 100, cy - r * 31 / 100)
  color_polyline([p0, p2, p4, p1, p3, p0], color)
}

/// Starry — a star inside a star inside a star… (many nested pentagrams).
pub fn starry(cx: Int, cy: Int, size: Int) -> Value {
  let s = int.max(60, size)
  // 12 nested stars, each ~86% of the last, cycling palette colors.
  let r0 = s
  let r1 = r0 * 86 / 100
  let r2 = r1 * 86 / 100
  let r3 = r2 * 86 / 100
  let r4 = r3 * 86 / 100
  let r5 = r4 * 86 / 100
  let r6 = r5 * 86 / 100
  let r7 = r6 * 86 / 100
  let r8 = r7 * 86 / 100
  let r9 = r8 * 86 / 100
  let r10 = r9 * 86 / 100
  let r11 = r10 * 86 / 100
  let r12 = r11 * 86 / 100
  let r13 = r12 * 86 / 100
  let r14 = r13 * 86 / 100
  VList([
    path(star_poly(cx, cy, r0, 0), 0, 8, 5),
    path(star_poly(cx, cy, r1, 7), 4, 12, 5),
    path(star_poly(cx, cy, r2, 2), 8, 16, 4),
    path(star_poly(cx, cy, r3, 6), 12, 20, 4),
    path(star_poly(cx, cy, r4, 1), 16, 24, 4),
    path(star_poly(cx, cy, r5, 5), 20, 28, 4),
    path(star_poly(cx, cy, r6, 3), 24, 32, 4),
    path(star_poly(cx, cy, r7, 9), 28, 36, 3),
    path(star_poly(cx, cy, r8, 0), 32, 40, 3),
    path(star_poly(cx, cy, r9, 7), 36, 44, 3),
    path(star_poly(cx, cy, r10, 2), 40, 48, 3),
    path(star_poly(cx, cy, r11, 6), 44, 52, 3),
    path(star_poly(cx, cy, r12, 1), 48, 56, 3),
    path(star_poly(cx, cy, r13, 5), 52, 60, 3),
    path(star_poly(cx, cy, r14, 8), 56, 66, 3),
    // Tiny core spark
    path(color_circle(cx, cy, int.max(3, s / 40), 0), 60, 70, 3),
  ])
}

/// Pentagon tip positions for a point-up star of radius `r` (indices 0..4).
fn tip(cx: Int, cy: Int, r: Int, i: Int) -> #(Int, Int) {
  case i % 5 {
    0 -> #(cx, cy - r)
    1 -> #(cx + r * 95 / 100, cy - r * 31 / 100)
    2 -> #(cx + r * 59 / 100, cy + r * 81 / 100)
    3 -> #(cx - r * 59 / 100, cy + r * 81 / 100)
    _ -> #(cx - r * 95 / 100, cy - r * 31 / 100)
  }
}

fn mid(a: #(Int, Int), b: #(Int, Int)) -> #(Int, Int) {
  #({ a.0 + b.0 } / 2, { a.1 + b.1 } / 2)
}

fn third(a: #(Int, Int), b: #(Int, Int), n: Int) -> #(Int, Int) {
  // n=1 → 1/3 of the way from a to b; n=2 → 2/3
  #({ a.0 * { 3 - n } + b.0 * n } / 3, { a.1 * { 3 - n } + b.1 * n } / 3)
}

/// Starred — a big star built by connecting many smaller stars (not nested).
pub fn starred(cx: Int, cy: Int, size: Int) -> Value {
  let s = int.max(80, size)
  let big = s
  // Tips in pentagram order (every 2nd vertex): 0,2,4,1,3,0
  let t0 = tip(cx, cy, big, 0)
  let t1 = tip(cx, cy, big, 1)
  let t2 = tip(cx, cy, big, 2)
  let t3 = tip(cx, cy, big, 3)
  let t4 = tip(cx, cy, big, 4)
  let small = s / 7
  let tiny = s / 11
  // Edge midpoints / thirds along the pentagram connections
  let e02a = third(t0, t2, 1)
  let e02b = mid(t0, t2)
  let e02c = third(t0, t2, 2)
  let e24a = third(t2, t4, 1)
  let e24b = mid(t2, t4)
  let e24c = third(t2, t4, 2)
  let e41a = third(t4, t1, 1)
  let e41b = mid(t4, t1)
  let e41c = third(t4, t1, 2)
  let e13a = third(t1, t3, 1)
  let e13b = mid(t1, t3)
  let e13c = third(t1, t3, 2)
  let e30a = third(t3, t0, 1)
  let e30b = mid(t3, t0)
  let e30c = third(t3, t0, 2)
  VList([
    // Connecting skeleton of the big star
    path(
      color_polyline([t0, t2, t4, t1, t3, t0], 8),
      0,
      14,
      3,
    ),
    // Stars at the five tips
    path(star_poly(t0.0, t0.1, small, 0), 8, 20, 4),
    path(star_poly(t2.0, t2.1, small, 0), 10, 22, 4),
    path(star_poly(t4.0, t4.1, small, 0), 12, 24, 4),
    path(star_poly(t1.0, t1.1, small, 0), 14, 26, 4),
    path(star_poly(t3.0, t3.1, small, 0), 16, 28, 4),
    // Stars along each edge (thirds + midpoint)
    path(star_poly(e02a.0, e02a.1, tiny, 7), 18, 30, 3),
    path(star_poly(e02b.0, e02b.1, tiny, 2), 20, 32, 3),
    path(star_poly(e02c.0, e02c.1, tiny, 7), 22, 34, 3),
    path(star_poly(e24a.0, e24a.1, tiny, 7), 24, 36, 3),
    path(star_poly(e24b.0, e24b.1, tiny, 2), 26, 38, 3),
    path(star_poly(e24c.0, e24c.1, tiny, 7), 28, 40, 3),
    path(star_poly(e41a.0, e41a.1, tiny, 7), 30, 42, 3),
    path(star_poly(e41b.0, e41b.1, tiny, 2), 32, 44, 3),
    path(star_poly(e41c.0, e41c.1, tiny, 7), 34, 46, 3),
    path(star_poly(e13a.0, e13a.1, tiny, 7), 36, 48, 3),
    path(star_poly(e13b.0, e13b.1, tiny, 2), 38, 50, 3),
    path(star_poly(e13c.0, e13c.1, tiny, 7), 40, 52, 3),
    path(star_poly(e30a.0, e30a.1, tiny, 7), 42, 54, 3),
    path(star_poly(e30b.0, e30b.1, tiny, 2), 44, 56, 3),
    path(star_poly(e30c.0, e30c.1, tiny, 7), 46, 58, 3),
    // Center star tying it together
    path(star_poly(cx, cy, small + tiny, 5), 50, 66, 5),
  ])
}
