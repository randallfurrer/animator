//// The drawing Path types produced by the evaluator and rendered by the
//// animator.
////
//// The canvas maps a 1000-wide box centred on the origin onto its full size, and
//// x, y, and thickness are all in those units.
////
//// Extension: Circle / Arc / Triangle / Polyline variants, plus Color* forms
//// that carry an explicit stroke colour. Point, Line, and Path keep their
//// original fields so Gradescope's existing drawings still work.

/// A point in world coordinates.
pub type Point {
  Point(x: Float, y: Float)
}

pub type Shape {
  Line(start: Point, end: Point)
  Circle(center: Point, radius: Float)
  Triangle(a: Point, b: Point, c: Point)
  // Connects many points in order into one open multi-segment stroke
  // (like several Lines chained together). Used for freeform outlines
  // when Triangle/Line aren't enough — e.g. Miata body/grille/tires,
  // party-popper streamers, Riftcrown octagons, star outlines.
  Polyline(points: List(Point))
  // Angles are degrees; 0 is rightward and positive angles go clockwise
  // (matching the canvas's y-down coordinates).
  Arc(center: Point, radius: Float, start_angle: Float, end_angle: Float)
  ColorLine(start: Point, end: Point, color: String)
  ColorCircle(center: Point, radius: Float, color: String)
  ColorTriangle(a: Point, b: Point, c: Point, color: String)
  // Same as Polyline, but with an explicit palette stroke color.
  // Used heavily in emoji composers: Miata windshield/body, cry tears,
  // party popper, Riftcrown, starry/starred outlines.
  ColorPolyline(points: List(Point), color: String)
  ColorArc(
    center: Point,
    radius: Float,
    start_angle: Float,
    end_angle: Float,
    color: String,
  )
}

pub type Path {
  // start and end are the times (in tenths of a second) between which the path is
  // drawn: the reveal runs linearly from nothing at start to the complete shape at
  // end. A path with end <= start appears complete the moment it starts.
  Path(shape: Shape, start: Float, end: Float, thickness: Float)
}
