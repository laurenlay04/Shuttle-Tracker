"""
liveServer.py
flask api for the txst bobcat shuttle app
"""

from flask import Flask, jsonify
from vehicle_positions import get_vehicles, get_active_vehicles
from datetime import datetime

app = Flask(__name__)