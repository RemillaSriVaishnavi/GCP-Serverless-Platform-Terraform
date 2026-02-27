import json
from flask import Flask, jsonify
from google.cloud import trace_v1

app = Flask(__name__)

@app.route('/items', methods=['GET'])
def get_items():

    log = {
        "severity": "INFO",
        "message": "Fetched items",
        "service_context": {"service": "cloudrun-service"}
    }

    print(json.dumps(log))

    return jsonify([]), 200

app.run(host='0.0.0.0', port=8080)