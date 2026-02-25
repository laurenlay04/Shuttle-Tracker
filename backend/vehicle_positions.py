"""
vehicle_positions.py
fetches live bus positions from passiogo and prints them
txst bobcat shuttle app

HOW TO RUN:
    1. install dependency:
       pip install requests

    2. run the script:
       python vehicle_positions.py

    3. you should see a table of all active buses with their
       route, coordinates, heading, and passenger load

HOW IT WORKS:
    - hits the passiogo REST API (mapGetData) with a POST request
    - parses the response and builds a list of vehicle objects
    - filters out any buses marked as out of service
    - prints a formatted table to the terminal

PASSIOGO API:
    - base url:  https://passiogo.com
    - endpoint:  POST /mapGetData.php?getBuses=2&deviceId=123455
    - body:      {"s0": "5078", "sA": 1}
    - system id 5078 is TXST bobcat shuttle

FIELDS RETURNED PER BUS:
    vehicle_id     unique bus identifier
    vehicle_name   bus number (e.g. "504")
    route_id       passiogo internal route id
    route_name     human readable route name (e.g. "West Loop")
    latitude       current latitude
    longitude      current longitude
    heading        direction of travel in degrees (0=N, 90=E, 180=S, 270=W)
    passenger_load number of passengers on board (0 if not tracked by TXST)
    trip_id        passiogo trip id (changes daily, not used for OTP matching)
    status         IN_SERVICE or OUT_OF_SERVICE
    timestamp      time of last position update from passiogo
    color          route color as hex string

    NOTE:
    the trip_id field here is a passiogo internal ID that changes every day.
    it cannot be used to match against OTP's GTFS trip IDs.
    for trip planning use the OTP GraphQL API (planConnection) instead.
"""

import requests
from datetime import datetime

# passiogo api config
BASE_URL  = "https://passiogo.com"
SYSTEM_ID = "5078"
DEVICE_ID = "123455"


def get_vehicles():
    """
    hits the passiogo api and returns all active buses
    """
    try:
        response = requests.post(
            f"{BASE_URL}/mapGetData.php?getBuses=2&deviceId={DEVICE_ID}",
            json={"s0": SYSTEM_ID, "sA": 1},
            timeout=10
        )
        response.raise_for_status()
        data = response.json()
    except requests.RequestException as e:
        print(f"[ERROR] could not fetch buses: {e}")
        return []

    vehicles = []

    for device_id, bus_list in data.get("buses", {}).items():
        for bus in bus_list:
            vehicles.append({
                "vehicle_id":     str(bus.get("busId", device_id)),
                "vehicle_name":   bus.get("busName") or bus.get("bus", "Unknown"),
                "route_id":       bus.get("routeId", ""),
                "route_name":     bus.get("route", "Unknown"),
                "latitude":       float(bus.get("latitude", 0)),
                "longitude":      float(bus.get("longitude", 0)),
                "heading":        float(bus.get("calculatedCourse", 0)),
                "passenger_load": int(bus.get("paxLoad", 0)),
                "trip_id":        bus.get("tripId", ""),
                "status":         "OUT_OF_SERVICE" if bus.get("outOfService") else "IN_SERVICE",
                "timestamp":      bus.get("created", ""),
                "color":          bus.get("color", "000000"),
            })

    return vehicles


def get_active_vehicles():
    """
    returns only in-service buses
    """
    return [v for v in get_vehicles() if v["status"] == "IN_SERVICE"]


def print_vehicles(vehicles):
    if not vehicles:
        print("no active vehicles right now")
        return

    print(f"\n  {'Bus':<6} {'Route':<22} {'Lat':<12} {'Lng':<12} {'Heading':<9} {'Pax'}")
    print(f"  {'-'*5:<6} {'-'*21:<22} {'-'*11:<12} {'-'*11:<12} {'-'*8:<9} {'-'*4}")

    for v in sorted(vehicles, key=lambda x: x["route_name"]):
        print(f"  {v['vehicle_name']:<6} {v['route_name']:<22} "
              f"{v['latitude']:<12.6f} {v['longitude']:<12.6f} "
              f"{v['heading']:<9.1f} {v['passenger_load']}")

    print(f"\n  fetched at: {datetime.now().strftime('%H:%M:%S')}")
    print(f"  total active buses: {len(vehicles)}")


if __name__ == "__main__":
    vehicles = get_active_vehicles()
    print_vehicles(vehicles)