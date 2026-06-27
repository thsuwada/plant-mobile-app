#!/usr/bin/env python3
"""
Simple Flask backend for Plant Mobile App
Connects to MySQL and provides REST API endpoints
"""

from flask import Flask, request, jsonify, send_file
from flask_cors import CORS
import mysql.connector
import json
from datetime import datetime
import os
from werkzeug.utils import secure_filename

app = Flask(__name__)
CORS(app)

# Image upload configuration
UPLOAD_FOLDER = 'images'
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif', 'webp'}
MAX_FILE_SIZE = 5 * 1024 * 1024  # 5MB

os.makedirs(UPLOAD_FOLDER, exist_ok=True)
app.config['UPLOAD_FOLDER'] = UPLOAD_FOLDER
app.config['MAX_CONTENT_LENGTH'] = MAX_FILE_SIZE

# MySQL connection config
db_config = {
    'host': 'localhost',
    'user': 'root',
    'password': '',
    'database': 'plant_mobile_app'
}

def get_db_connection():
    """Create a new database connection"""
    return mysql.connector.connect(**db_config)

def allowed_file(filename):
    """Check if file has allowed extension"""
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

# ==================== AUTH ROUTES ====================

@app.route('/api/auth/login', methods=['POST'])
def login():
    """Login endpoint"""
    try:
        data = request.json
        email = data.get('email')
        password = data.get('password')
        
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute('SELECT id, email, password, name, is_admin FROM users WHERE email = %s', (email,))
        user = cursor.fetchone()
        cursor.close()
        conn.close()
        
        if not user or user['password'] != password:
            return jsonify({'error': 'Invalid credentials'}), 401
        
        # Don't return password
        del user['password']
        return jsonify(user), 200
    
    except Exception as e:
        print(f'Login error: {e}')
        return jsonify({'error': str(e)}), 500

@app.route('/api/auth/register', methods=['POST'])
def register():
    """Register endpoint"""
    try:
        data = request.json
        email = data.get('email')
        password = data.get('password')
        name = data.get('name')
        
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute(
            'INSERT INTO users (email, password, name, is_admin) VALUES (%s, %s, %s, %s)',
            (email, password, name, 0)
        )
        conn.commit()
        cursor.close()
        conn.close()
        
        return jsonify({'id': cursor.lastrowid, 'email': email, 'name': name}), 201
    
    except mysql.connector.Error as err:
        if err.errno == 1062:  # Duplicate entry
            return jsonify({'error': 'Email already exists'}), 409
        return jsonify({'error': str(err)}), 500
    except Exception as e:
        print(f'Register error: {e}')
        return jsonify({'error': str(e)}), 500

# ==================== PLANTS ROUTES ====================

@app.route('/api/plants', methods=['GET'])
def get_plants():
    """Get all plants"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute('SELECT id, name, species, description, watering_frequency, latitude, longitude, image_url FROM plants')
        plants = cursor.fetchall()
        cursor.close()
        conn.close()
        
        return jsonify(plants), 200
    
    except Exception as e:
        print(f'Get plants error: {e}')
        return jsonify({'error': str(e)}), 500

@app.route('/api/plants/<int:plant_id>', methods=['GET'])
def get_plant(plant_id):
    """Get plant by ID"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute('SELECT * FROM plants WHERE id = %s', (plant_id,))
        plant = cursor.fetchone()
        cursor.close()
        conn.close()
        
        if not plant:
            return jsonify({'error': 'Plant not found'}), 404
        
        return jsonify(plant), 200
    
    except Exception as e:
        print(f'Get plant error: {e}')
        return jsonify({'error': str(e)}), 500

@app.route('/api/plants/<int:plant_id>/reviews', methods=['GET'])
def get_plant_reviews(plant_id):
    """Get reviews for a plant"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute(
            'SELECT r.id, r.rating, r.comment, r.review_date, u.name FROM reviews r JOIN users u ON r.user_id = u.id WHERE r.plant_id = %s',
            (plant_id,)
        )
        reviews = cursor.fetchall()
        cursor.close()
        conn.close()
        
        return jsonify(reviews), 200
    
    except Exception as e:
        print(f'Get reviews error: {e}')
        return jsonify({'error': str(e)}), 500

# ==================== REQUESTS ROUTES ====================

@app.route('/api/requests', methods=['GET'])
def get_requests():
    """Get all requests"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute('SELECT id, plant_name, description, status, user_id, request_date FROM plant_requests ORDER BY request_date DESC')
        requests_list = cursor.fetchall()
        cursor.close()
        conn.close()
        
        return jsonify(requests_list), 200
    
    except Exception as e:
        print(f'Get requests error: {e}')
        return jsonify({'error': str(e)}), 500

@app.route('/api/requests', methods=['POST'])
def create_request():
    """Create new request"""
    try:
        data = request.json
        plant_name = data.get('plantName')
        description = data.get('description')
        status = data.get('status', 'pending')
        user_id = data.get('user_id', 1)
        
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute(
            'INSERT INTO plant_requests (plant_name, description, status, user_id) VALUES (%s, %s, %s, %s)',
            (plant_name, description, status, user_id)
        )
        conn.commit()
        request_id = cursor.lastrowid
        cursor.close()
        conn.close()
        
        return jsonify({'id': request_id, 'plant_name': plant_name}), 201
    
    except Exception as e:
        print(f'Create request error: {e}')
        return jsonify({'error': str(e)}), 500

# ==================== REVIEWS ROUTES ====================

@app.route('/api/reviews', methods=['GET'])
def get_reviews():
    """Get all reviews"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute(
            'SELECT r.id, r.plant_id, r.rating, r.comment, r.review_date, u.name FROM reviews r JOIN users u ON r.user_id = u.id ORDER BY r.review_date DESC'
        )
        reviews = cursor.fetchall()
        cursor.close()
        conn.close()
        
        return jsonify(reviews), 200
    
    except Exception as e:
        print(f'Get reviews error: {e}')
        return jsonify({'error': str(e)}), 500

@app.route('/api/reviews', methods=['POST'])
def create_review():
    """Create new review"""
    try:
        data = request.json
        plant_id = data.get('plant_id')
        user_id = data.get('user_id', 1)
        rating = data.get('rating')
        comment = data.get('comment')
        
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute(
            'INSERT INTO reviews (plant_id, user_id, rating, comment) VALUES (%s, %s, %s, %s)',
            (plant_id, user_id, rating, comment)
        )
        conn.commit()
        review_id = cursor.lastrowid
        cursor.close()
        conn.close()
        
        return jsonify({'id': review_id, 'plant_id': plant_id}), 201
    
    except Exception as e:
        print(f'Create review error: {e}')
        return jsonify({'error': str(e)}), 500

# ==================== IMAGE ROUTES ====================

@app.route('/api/images/<filename>', methods=['GET'])
def serve_image(filename):
    """Serve plant image files"""
    try:
        filename = secure_filename(filename)
        filepath = os.path.join(app.config['UPLOAD_FOLDER'], filename)
        
        if not os.path.exists(filepath):
            return jsonify({'error': 'Image not found'}), 404
        
        return send_file(filepath)
    
    except Exception as e:
        print(f'Serve image error: {e}')
        return jsonify({'error': str(e)}), 500

@app.route('/api/images/upload', methods=['POST'])
def upload_image():
    """Upload plant image"""
    try:
        if 'file' not in request.files:
            return jsonify({'error': 'No file provided'}), 400
        
        file = request.files['file']
        if file.filename == '':
            return jsonify({'error': 'No file selected'}), 400
        
        if not allowed_file(file.filename):
            return jsonify({'error': 'Invalid file type. Allowed: PNG, JPG, JPEG, GIF, WebP'}), 400
        
        filename = secure_filename(file.filename)
        timestamp = datetime.now().strftime('%Y%m%d_%H%M%S_')
        filename = timestamp + filename
        
        filepath = os.path.join(app.config['UPLOAD_FOLDER'], filename)
        file.save(filepath)
        
        # Return URL for accessing the image
        image_url = f'http://localhost:3000/api/images/{filename}'
        return jsonify({'image_url': image_url, 'filename': filename}), 200
    
    except Exception as e:
        print(f'Upload image error: {e}')
        return jsonify({'error': str(e)}), 500

@app.route('/api/plants/<int:plant_id>/image', methods=['POST'])
def update_plant_image(plant_id):
    """Update plant image in database"""
    try:
        data = request.json
        image_url = data.get('image_url')
        
        if not image_url:
            return jsonify({'error': 'No image URL provided'}), 400
        
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute(
            'UPDATE plants SET image_url = %s WHERE id = %s',
            (image_url, plant_id)
        )
        conn.commit()
        cursor.close()
        conn.close()
        
        return jsonify({'id': plant_id, 'image_url': image_url}), 200
    
    except Exception as e:
        print(f'Update plant image error: {e}')
        return jsonify({'error': str(e)}), 500

# ==================== HEALTH CHECK ====================

@app.route('/api/health', methods=['GET'])
def health():
    """Health check endpoint"""
    return jsonify({'status': 'Server is running'}), 200

# ==================== MAIN ====================

if __name__ == '__main__':
    print("Starting Plant Mobile App Backend...")
    print("Connecting to MySQL database: plant_mobile_app")
    print("Server running on http://localhost:3000")
    print(f"Images folder: {os.path.abspath(app.config['UPLOAD_FOLDER'])}")
    print("")
    
    app.run(debug=True, host='localhost', port=3000, use_reloader=False)
