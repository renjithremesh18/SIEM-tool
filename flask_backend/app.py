from flask import Flask, request, jsonify
from flask_jwt_extended import (
    JWTManager, create_access_token,
    jwt_required, get_jwt_identity
)
from datetime import timedelta

app = Flask(__name__)

# 🔐 Configuration for JWT
app.config["JWT_SECRET_KEY"] = "super-secret-key"  # Replace with a secure env var in production
app.config["JWT_ACCESS_TOKEN_EXPIRES"] = timedelta(hours=1)

jwt = JWTManager(app)

# 🧑 Dummy user data (can be extended later with a database)
users = {
    "admin": "password123"
}

# 🔐 LOGIN endpoint to get access token
@app.route("/login", methods=["POST"])
def login():
    username = request.json.get("username")
    password = request.json.get("password")
    if username in users and users[username] == password:
        access_token = create_access_token(identity=username)
        return jsonify(access_token=access_token), 200
    return jsonify({"msg": "Invalid credentials"}), 401

# 🔒 PROTECTED route: /api/logs
@app.route("/api/logs", methods=["GET"])
@jwt_required()
def get_logs():
    current_user = get_jwt_identity()
    logs = [
        {"id": 1, "event": "SSH login detected"},
        {"id": 2, "event": "Potential port scan"}
    ]
    return jsonify(user=current_user, logs=logs)

# ✅ Health check or open route
@app.route("/", methods=["GET"])
def index():
    return "Flask API with JWT Authentication is running"

if __name__ == '__main__':
    app.run(debug=True)
