// PolylineDecoder.swift
// TXST Bobcat Shuttle App
//
// SETUP:
//   Add the Polyline package to your Xcode project:
//   File → Add Package Dependencies
//   URL: https://github.com/raphaelmor/Polyline
// The decoder uses a third party library called Polyline to do the heavy lifting.
//
// USAGE:
//   call decodePolyline(points) with legGeometry.points from planConnection
//   returns [CLLocationCoordinate2D] ready to draw on the map

//import CoreLocation
//import Polyline

//func decodePolyline(_ encoded: String) -> [CLLocationCoordinate2D] {
   // let polyline = Polyline(encodedPolyline: encoded)
   // return polyline.coordinates ?? []
//}
