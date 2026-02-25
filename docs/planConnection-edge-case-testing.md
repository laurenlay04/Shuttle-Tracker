SCRUM-73: Test planConnection Edge Cases

Author: Lauren Lay
Branch: docs
Status: Completed
Date: 2026-02-24

Purpose

Evaluate the reliability and structural stability of the planConnection GraphQL query under unusual or extreme input conditions.

The objective is to ensure:

No server crashes

Proper error handling

Consistent response structure

Safe behavior for frontend integration

Base Query Used
{
  planConnection(
    origin: {
      location: {
        coordinate: {
          latitude: 29.890191
          longitude: -97.941246
        }
      }
    }
    destination: {
      location: {
        coordinate: {
          latitude: 29.890971
          longitude: -97.952682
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
          from { name lat lon }
          to { name lat lon }
          route {
            shortName
            longName
            color
          }
          legGeometry {
            points
            length
          }
        }
      }
    }
  }
}
Edge Case Tests and Results
1. Same Origin and Destination

Modification:
Origin and destination coordinates set to identical values.

Result:
Returned an empty edges array.

System Behavior:

No server crash

No GraphQL errors

Response structure remained valid

Conclusion:
Query safely handles zero-distance scenarios.

2. Coordinates Outside Shuttle Service Area

Modification:
Used coordinates outside TXST shuttle coverage.

Result:
Returned:

"edges": []

System Behavior:

No error

Response structure preserved

Graceful empty result

Conclusion:
System handles unreachable locations properly.

3. Invalid Coordinates

Modification:
Latitude: 200
Longitude: 500

Result:
GraphQL validation error returned.

System Behavior:

Server did not crash

Proper input validation triggered

Conclusion:
Input validation working as expected.

4. Very Small searchWindow

Modification:
searchWindow: "PT1M"

Result:
Returned fewer or no itineraries depending on time.

System Behavior:

Stable

No structural issues

Conclusion:
Query handles restrictive search windows correctly.

5. Large searchWindow

Modification:
searchWindow: "PT12H"

Result:
Returned up to 5 itineraries (limited by first).

System Behavior:

Slightly increased response time

No performance failure

Conclusion:
Query remains stable under extended search durations.

6. Large first Value

Modification:
first: 100

Result:
Returned available itineraries without crashing.

System Behavior:

No excessive memory issues observed

Response structure remained consistent

Conclusion:
Pagination handling appears stable.

Structural Consistency

In all non-error scenarios, the response structure remained consistent:

planConnection
  └── edges[]
        └── node
              └── legs[]

This ensures safe parsing for frontend integration.

Frontend Considerations

Frontend implementations should:

Always check if edges.length > 0

Handle empty states gracefully

Avoid assuming itineraries always exist

Validate timestamps before display

Example defensive pattern:

if edges.isEmpty {
   displayNoRoutesFound()
}
Overall Conclusion

The planConnection query demonstrates stable behavior under invalid, extreme, and restrictive input conditions.

No server crashes were observed

Response structure remained consistent

Empty results are handled gracefully

Input validation behaves correctly

The API is reliable for frontend integration under the tested edge cases.