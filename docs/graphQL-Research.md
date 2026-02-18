# SCRUM-69: Study OTP2 GraphQL Documentation

How OTP2, GraphQL, and Xcode Work Together
1) OTP2: Your Backend Engine

OpenTripPlanner (OTP2) is the “engine” that calculates trips.

It uses GTFS data (your txst_gtfs.zip) to know shuttle stops, routes, and schedules.

When running locally, OTP2 exposes a GraphQL API

This API is what frontend apps talk to to get trip information.

2) GraphQL: The Bridge Between Backend and Frontend

GraphQL is a query language for APIs. Instead of multiple endpoints like REST, you ask exactly what you need.

OTP2 uses GraphQL to let your app ask, for example:

“Give me all itineraries from Copper Beech to LBJ Bay 1”

“Give me each leg’s mode, start/end stop, route, and duration”

The response has a nested structure:
Plan
 └── itineraries[]
        └── legs[]

3) Xcode/Swift: The Frontend

Your iOS frontend (Swift/Xcode) doesn’t care how OTP2 computes trips.

It just sends GraphQL queries to the local OTP2 server (or later the production server).

Example: Swift can use a GraphQL client (like Apollo iOS) to:

let query = """
query {
  plan(
    from: {lat:29.900152, lon:-97.913223},
    to: {lat:29.889521, lon:-97.944948}
  ) {
    itineraries {
      duration
      legs {
        mode
        from { name }
        to { name }
      }
    }
  }
}
"""
4) How It All Flows Together

Frontend (Xcode/Swift) → sends GraphQL query

GraphQL server (OTP2) → computes trips based on GTFS data

Server responds → JSON with Plan → Itineraries → Legs

Frontend parses → shows step-by-step directions in the app

5) Key Benefits

Frontend only asks for what it needs → less data, simpler parsing

Backend only provides data → no UI logic

Local testing → you can run OTP2 locally, test queries, and make sure frontend works before production
The server returns JSON that the app parses and displays in the UI.