import os
from flask import Flask, request, jsonify
from flask_cors import CORS  # Added for 3-tier connectivity
import psycopg2

app = Flask(__name__)
CORS(app) # Allows the frontend to communicate with this API

# Database connection details from Environment Variables
DB_PASS = os.getenv('DB_PASSWORD')
DB_URL = f"host=db-service.database.svc.cluster.local dbname=postgres user=postgres password={DB_PASS}"

@app.route('/login', methods=['POST'])
def login():
    user = request.json.get('username')
    try:
        conn = psycopg2.connect(DB_URL)
        cur = conn.cursor()
        cur.execute("INSERT INTO users (username) VALUES (%s) ON CONFLICT DO NOTHING", (user,))
        conn.commit()
        cur.close()
        conn.close()
        return jsonify({"message": f"Success! {user} is now in the DB."})
    except Exception as e:
        return jsonify({"message": f"DB Connection Failed: {str(e)}"}), 500

if __name__ == '__main__':
    # '0.0.0.0' is required to work inside a container
    app.run(host='0.0.0.0', port=8080)