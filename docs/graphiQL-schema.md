# SCRUM-71
Make sure OTP2 is running locally

OTP2 provides a GraphQL API if it’s configured with the GraphQL module.

Start OTP2 using your local build or Docker image

By default, OTP2 serves at:

http://localhost:8080/otp/routers/default/graphql


Note: routers/default may vary depending on your config. (Worked for me)

| Query / Feature        | GTFS File Source         |
|------------------------|-------------------------|
| routes                 | routes.txt, agency.txt  |
| stops                  | stops.txt, stop_times.txt |
| trips                  | trips.txt, calendar.txt |
| stopTimes              | stop_times.txt          |
| shapes                 | shapes.txt              |
| agency                 | agency.txt, feed_info.txt |

# A schema in GraphQL is a blueprint of all the data your API can provide and how you can interact with it.

It defines:

Types (objects, like Route, Stop, Trip)

Queries (what you can read, e.g., routes, stops)

Mutations (what you can write or change, e.g., addFavorite)

Relationships between objects (e.g., a Trip has many StopTimes)

# Why it matters

Without a schema, a client (your app) doesn’t know what data exists or what’s required.

GraphiQL uses the schema to show:

All available queries/mutations

Required fields (!)

Types of each field (String, Int, Boolean, or objects)
The schema tells you everything your app can ask the GraphQL API.

All Schema Types to choose from:
AbsoluteDirection
AccessibilityPreferencesInput
Agency
AgencyAlertType
Alert
AlertCauseType
AlertEffectType
AlertEntity
AlertSeverityLevelType
AlightPreferencesInput
ArrivalDepartureTime
BicycleParkingPreferencesInput
BicyclePreferencesInput
BicycleRentalPreferencesInput
BicycleWalkPreferencesCostInput
BicycleWalkPreferencesInput
BikePark
BikeRentalStation
BikeRentalStationUris
BikesAllowed
BoardPreferencesInput
BookingInfo
BookingTime
Boolean
CallRealTime
CallSchedule
CallScheduledTime
CallStopLocation
CanceledTripsFilterInput
CanceledTripsFilterSelectInput
CarPark
CarParkingPreferencesInput
CarPreferencesInput
CarRentalPreferencesInput
CarsAllowed
Cluster
ContactInfo
Coordinate
CoordinateValue
Coordinates
Cost
Currency
CyclingOptimizationInput
CyclingOptimizationType
DefaultFareProduct
DepartureRow
DependentFareProduct
DependentFareProductFilter
DestinationBicyclePolicyInput
DestinationScooterPolicyInput
Duration
ElevatorUse
Emissions
Entrance
EscalatorUse
EstimatedTime
FareMedium
FareProduct
FareProductUse
Feed
FeedAlertType
FeedPublisher
FilterPlaceType
FlexRequest
Float
FormFactor
GeoJson
Geometry
Grams
ID
InputBanned
InputCoordinates
InputField
InputFilters
InputModeWeight
InputPreferred
InputTriangle
InputUnpreferred
Int
Itinerary
ItineraryFilterDebugProfile
Leg
LegTime
Level
LocalDate
LocalDateRangeInput
LocalTimeSpan
LocalTimeSpanDate
Locale
Location
LocationGroup
LocationType
Long
Mode
Money
Node
OccupancyStatus
OffsetDateTime
OpeningHours
OptimizeType
PageInfo
ParkingFilter
ParkingFilterOperation
Pattern
PatternAlertType
PickupDropoffType
Place
PlaceInterface
Plan
PlanAccessMode
PlanConnection
PlanCoordinateInput
PlanDateTimeInput
PlanDirectMode
PlanEdge
PlanEgressMode
PlanItineraryFilterInput
PlanLabeledLocationInput
PlanLocationInput
PlanModesInput
PlanPageInfo
PlanPassThroughViaLocationInput
PlanPreferencesInput
PlanStopLocationInput
PlanStreetPreferencesInput
PlanTransferMode
PlanTransitModePreferenceInput
PlanTransitModesInput
PlanViaLocationInput
PlanVisitViaLocationInput
Polyline
PositionAtStop
PositionBetweenStops
PropulsionType
Qualifier
Ratio
RealTimeEstimate
RealtimeState
RelativeDirection
Reluctance
RentalPlace
RentalVehicle
RentalVehicleEntityCounts
RentalVehicleFuel
RentalVehicleType
RentalVehicleTypeCount
ReplacedByRelation
ReplacementForRelation
RideHailingEstimate
RideHailingProvider
RiderCategory
Route
RouteAlertType
RouteType
RoutingError
RoutingErrorCode
ScooterOptimizationInput
ScooterOptimizationType
ScooterPreferencesInput
ScooterRentalPreferencesInput
Speed
StairsUse
StepFeature
Stop
StopAlertType
StopCall
StopGeometries
StopOnRoute
StopOnTrip
StopPosition
StopRelationship
StopType
Stoptime
StoptimesInPattern
String
SystemNotice
TicketType
TimeWindow
TimetablePreferencesInput
TransferPreferencesInput
TransitFilterInput
TransitFilterSelectInput
TransitMode
TransitModePreferenceCostInput
TransitPreferencesInput
TranslatedString
TransportMode
TriangleCyclingFactorsInput
TriangleScooterFactorsInput
Trip
TripAlertType
TripOccupancy
TripOnServiceDate
TripOnServiceDateConnection
TripOnServiceDateEdge
Unknown
VehicleParking
VehicleParkingInput
VehicleParkingSpaces
VehicleParkingState
VehiclePosition
VehicleRentalNetwork
VehicleRentalStation
VehicleRentalUris
VehicleStopStatus
VertexType
VerticalDirection
ViaLocationType
WalkPreferencesInput
WheelchairBoarding
WheelchairPreferencesInput
debugOutput
elevationProfileComponent
fare
fareComponent
placeAtDistance
placeAtDistanceConnection
placeAtDistanceEdge
serviceTimeRange
step
stopAtDistance
stopAtDistanceConnection
stopAtDistanceEdge