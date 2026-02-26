# GraphQL Endpoint

## URL

```
http://localhost:8080/otp/gtfs/v1
```

> When deployed this will change to the hosted server URL.
> Only the base URL changes — everything else stays the same.

---

## How to Make a Request

All GraphQL queries use a single endpoint and are always sent as a **POST** request with a JSON body.

### Required Headers

```
Content-Type: application/json
```

### Request Body Format

Wrap your query in a JSON object with a `query` key:

```json
{
  "query": "{ your graphql query here }"
}
```

If your query uses variables (the `$variable` syntax), add a `variables` key:

```json
{
  "query": "query PlanConnection($originLat: Float! ...) { ... }",
  "variables": {
    "originLat": 29.890191,
    "originLon": -97.941246,
    "destLat": 29.890971,
    "destLon": -97.952682,
    "first": 5
  }
}
```

---

## Copy-Paste curl Examples

**planConnection:**
```bash
curl -X POST http://localhost:8080/otp/gtfs/v1 \
  -H "Content-Type: application/json" \
  -d '{
    "query": "query PlanConnection($originLat: Float!, $originLon: Float!, $destLat: Float!, $destLon: Float!, $first: Int!) { planConnection( origin: { location: { coordinate: { latitude: $originLat, longitude: $originLon } } } destination: { location: { coordinate: { latitude: $destLat, longitude: $destLon } } } first: $first searchWindow: \"PT2H\" ) { edges { node { start end numberOfTransfers walkDistance legs { mode from { name lat lon } to { name lat lon } route { shortName longName color } } } } } }",
    "variables": {
      "originLat": 29.890191,
      "originLon": -97.941246,
      "destLat": 29.890971,
      "destLon": -97.952682,
      "first": 5
    }
  }'
```

**nearestStops:**
```bash
curl -X POST http://localhost:8080/otp/gtfs/v1 \
  -H "Content-Type: application/json" \
  -d '{
    "query": "query NearestStops($lat: Float!, $lon: Float!, $radiusNear: Int!, $radiusFar: Int!) { nearby: stopsByRadius(lat: $lat, lon: $lon, radius: $radiusNear) { edges { node { stop { gtfsId name lat lon } distance } } } expanded: stopsByRadius(lat: $lat, lon: $lon, radius: $radiusFar) { edges { node { stop { gtfsId name lat lon } distance } } } }",
    "variables": {
      "lat": 29.890191,
      "lon": -97.941246,
      "radiusNear": 300,
      "radiusFar": 800
    }
  }'
```

**allRoutes:**
```bash
curl -X POST http://localhost:8080/otp/gtfs/v1 \
  -H "Content-Type: application/json" \
  -d '{
    "query": "query AllRoutes { routes { gtfsId shortName longName color textColor mode stops { gtfsId name lat lon } } }"
  }'
```

---

## Apollo iOS Usage

Apollo generates Swift code from the `.graphql` files automatically.
You do not need to manually build the JSON body — Apollo handles that.

```swift
// planConnection
let query = PlanConnectionQuery(
    originLat: 29.890191,
    originLon: -97.941246,
    destLat: 29.890971,
    destLon: -97.952682,
    first: 5
)

Network.shared.apollo.fetch(query: query) { result in
    // handle result
}

// nearestStops
let query = NearestStopsQuery(
    lat: 29.890191,
    lon: -97.941246,
    radiusNear: 300,
    radiusFar: 800
)

// allRoutes (no variables)
let query = AllRoutesQuery()
```

---

## Notes

- There is only one endpoint — all queries go to the same URL
- Always POST, never GET
- Always include `Content-Type: application/json`
- The GraphQL server returns a 200 even on errors — check the `errors` key in the response body
- Test queries interactively at `http://localhost:8080/graphiql` before using in Swift
