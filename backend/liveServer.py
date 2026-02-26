"""
liveServer.py
flask api for the txst bobcat shuttle app
Check if shuttle is active:
http://127.0.0.1:5001/
Get all shuttle positions:
http://127.0.0.1:5001/vehicles/active
"""

from flask import Flask, jsonify
from vehicle_positions import get_vehicles
from datetime import datetime

app = Flask(__name__)

@app.route('/')
def index():
    return jsonify({
        "service": "TXST Bobcat Shuttle API",
        "status": "running",
        "endpoints": [
            "/vehicles",
            "/vehicles/active"
        ]
    })

@app.route('/vehicles')
def vehicles():
    try:
        data = get_vehicles()
        return jsonify({
            "vehicles": data,
            "count": len(data),
            "lastUpdated": datetime.now().strftime("%H:%M:%S")
        })
    except RuntimeError as e:
        return jsonify({"error": str(e)}), 503

@app.route('/vehicles/active')
def vehicles_active():
    try:
        data = get_vehicles(active_only=True)
        return jsonify({
            "vehicles": data,
            "count": len(data),
            "lastUpdated": datetime.now().strftime("%H:%M:%S")
        })
    except RuntimeError as e:
        return jsonify({"error": str(e)}), 503
 
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001, debug=True)