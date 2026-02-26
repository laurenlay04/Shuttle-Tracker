Plans transit itineraries between two coordinates using the TXST GTFS schedule.
Returns up to 5 itinerary options, each broken into legs (walk and bus segments).

Endpoint
POST http://localhost:8080/otp/gtfs/v1
Content-Type: application/json
Refer to stops.json in otp-server/data for a easier page that holds all the stops lat/lon and name/stop ID
Full Query
graphql{
  planConnection(
    origin: {
      location: {
        coordinate: {
          latitude: ORIGIN_LAT
          longitude: ORIGIN_LON
        }
      }
    }
    destination: {
      location: {
        coordinate: {
          latitude: DEST_LAT
          longitude: DEST_LON
        }
      }
    }
    first: 5
    searchWindow: "PT2H"
  ) {
    edges {
      node {
        start
        end
        numberOfTransfers
        walkDistance
        legs {
          mode
          duration
          from { name lat lon }
          to { name lat lon }
          route { shortName longName color }
          legGeometry { points length }
        }
      }
    }
    pageInfo {
      hasNextPage
    }
  }
}

Parameters
ParameterRequiredDescriptionorigin latitude/longitudeyesStarting coordinatesdestination latitude/longitudeyesEnding coordinatesfirstyesMax itineraries to return (use 3-5)searchWindowyesHow far ahead to search. "PT2H" = 2 hours

Example Request
Quad Bus Loop to Speck Garage:
bashcurl -X POST http://localhost:8080/otp/gtfs/v1 \
  -H "Content-Type: application/json" \
  -d '{
    "query": "{ planConnection( origin: { location: { coordinate: { latitude: 29.890191, longitude: -97.941246 } } } destination: { location: { coordinate: { latitude: 29.890971, longitude: -97.952682 } } } first: 3 searchWindow: \"PT2H\" ) { edges { node { start end numberOfTransfers walkDistance legs { mode duration from { name lat lon } to { name lat lon } route { shortName longName color } legGeometry { points length } } } } pageInfo { hasNextPage } } }"
  }'

Example Response
json{
  "data": {
    "planConnection": {
      "edges": [
        {
          "node": {
            "start": "2026-02-24T16:12:00-06:00",
            "end": "2026-02-24T16:27:00-06:00",
            "numberOfTransfers": 0,
            "walkDistance": 142.3,
            "legs": [
              {
                "mode": "WALK",
                "duration": 120,
                "from": { "name": "Origin", "lat": 29.890191, "lon": -97.941246 },
                "to": { "name": "LBJ Student Center Bus Loop", "lat": 29.889499, "lon": -97.944899 },
                "route": null,
                "legGeometry": { "points": "_zm}D~|lpQ...", "length": 12 }
              },
              {
                "mode": "BUS",
                "duration": 540,
                "from": { "name": "LBJ Student Center Bus Loop", "lat": 29.889499, "lon": -97.944899 },
                "to": { "name": "Speck Garage", "lat": 29.890971, "lon": -97.952682 },
                "route": { "shortName": "15", "longName": "West Loop", "color": "0070C0" },
                "legGeometry": { "points": "wym}Dv}lpQ...", "length": 24 }
              }
            ]
          }
        }
      ],
      "pageInfo": { "hasNextPage": true }
    }
  }
}

          Field Reference
Itinerary:
Field                     Nullable               Description
start                         no             Departure time (ISO 8601)
end                           no              Arrival time (ISO 8601)
numberOfTransfers             no          Bus transfers required. 0 = direct
walkDistance                  no         Total walking distance in meters  
legs                          no         Ordered list of walk and bus segments

Leg:
Field                   Nullable                 Description
mode                      no                     WALK or BUS
duration                  no           Duration of this leg in seconds
from.name                 no     Stop name, or "Origin" for the first walk leg
to.name                   no    Stop name, or "Destination" for the last walk leg
route                    yes        Null on WALK legs, present on BUS legs\
route.shortName          yes                 Route number e.g. "15"
route.longName           yes            Route name e.g. "West Loop"
route.color              yes              Hex color without #. May be empty string, use a fallback
legGeometry.points       yes         Encoded polyline for drawing the path on a map

Notes: 

-route is always null on WALK legs — check before accessing in Swift
-route.color can be an empty string even when not null — always provide a fallback color
-legGeometry.points is Google Polyline encoded — needs a decoder to use with MapKit
-Departure times are schedule-based only, real-time delays are not reflected
-Returns no results outside TXST service hours or service area