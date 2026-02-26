# PolylineDecoder — Setup & Usage Guide

## What is this?

When you call `planConnection` to plan a trip, each leg of the journey
comes back with a `legGeometry.points` field. This is a compressed string
that represents the GPS path of that leg — every turn, every street.

`PolylineDecoder.swift` converts that string into a list of coordinates
you can draw as a line on the map.

---

## Step 1 — Add the Polyline package to Xcode

The decoder uses a third party library called Polyline to do the heavy lifting.

1. Open your project in Xcode
2. Click your project name at the top of the left sidebar (the blue icon)
3. Click your app target under **TARGETS**
4. Go to the **Package Dependencies** tab at the top
5. Click the **+** button at the bottom left
6. In the search bar paste this URL:
   ```
   https://github.com/raphaelmor/Polyline
   ```
7. Click **Add Package**
8. Click **Add Package** again on the confirmation screen

---

## Step 2 — Add PolylineDecoder.swift to your project

1. In the left sidebar right click on the `bus-tracker` folder
2. Select **Add Files to "bus-tracker"**
3. Select `PolylineDecoder.swift`
4. Make sure **Add to targets: bus-tracker** is checked
5. Click **Add**

---

## Step 3 — Using it in your code

Wherever you have a leg from a `planConnection` response, call:

```swift
let coordinates = decodePolyline(leg.legGeometry.points)
```

This gives you a `[CLLocationCoordinate2D]` array — a list of GPS points
that form the path of that leg.

---

## Step 4 — Drawing it on the map

Once you have the coordinates, draw them as a line overlay on MapKit:

```swift
// create the polyline overlay
let polyline = MKPolyline(coordinates: coordinates, count: coordinates.count)

// add it to the map
mapView.addOverlay(polyline)
```

To style the line (color, width) you need a renderer in your map delegate:

```swift
func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
    let renderer = MKPolylineRenderer(overlay: overlay)
    renderer.strokeColor = .blue
    renderer.lineWidth = 3
    return renderer
}
```

---

## Important Notes

- Only call `decodePolyline` on BUS legs — WALK legs have geometry too
  but you may want to style them differently (dashed line vs solid)
- Always check `leg.mode` before deciding how to style the line:
  ```swift
  if leg.mode == "WALK" {
      renderer.strokeColor = .gray
      renderer.lineDashPattern = [4, 4]
  } else {
      renderer.strokeColor = UIColor(hex: leg.route.color)
      renderer.lineWidth = 4
  }
  ```
- The route color comes from `leg.route.color` as a hex string without `#`
  add the `#` yourself: `"#" + leg.route.color`
- `legGeometry` can be null — always unwrap safely before calling decodePolyline

---

## Quick Reference

| What you have | What you call | What you get |
|---|---|---|
| `leg.legGeometry.points` (String) | `decodePolyline(points)` | `[CLLocationCoordinate2D]` |
| `[CLLocationCoordinate2D]` | `MKPolyline(coordinates:count:)` | Map overlay ready to draw |
