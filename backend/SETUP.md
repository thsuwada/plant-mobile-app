# Plant Mobile App - MySQL Database Setup Guide

## Prerequisites
1. **Node.js** - Download from https://nodejs.org/
2. **MySQL Server** - Download from https://www.mysql.com/downloads/
3. **MySQL Workbench or CLI** - for database management

## Backend Setup Instructions

### Step 1: Install Node.js
- Download from https://nodejs.org/ (LTS version recommended)
- Install it on your system
- Verify installation: `node --version` and `npm --version`

### Step 2: Install MySQL
- Download MySQL Community Server from https://www.mysql.com/downloads/
- Install it with default settings
- Default credentials: 
  - Username: `root`
  - Password: (usually empty or set during installation)

### Step 3: Create Database
Open MySQL Command Line or MySQL Workbench and run:

```sql
CREATE DATABASE plant_mobile_app;
USE plant_mobile_app;

-- Users table
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  name VARCHAR(255) NOT NULL,
  is_admin BOOLEAN DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Plants table
CREATE TABLE plants (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  species VARCHAR(255),
  description TEXT,
  watering_frequency INT,
  latitude DOUBLE,
  longitude DOUBLE,
  image_url VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Plant Requests table
CREATE TABLE plant_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  plant_name VARCHAR(255) NOT NULL,
  description TEXT,
  status VARCHAR(50) DEFAULT 'pending',
  user_id INT,
  request_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Reviews table
CREATE TABLE reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  plant_id INT NOT NULL,
  user_id INT NOT NULL,
  rating INT CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  review_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (plant_id) REFERENCES plants(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Sample data
INSERT INTO users (email, password, name, is_admin) VALUES
('user@example.com', 'password123', 'John Doe', 0),
('admin@example.com', 'admin123', 'Admin User', 1);

INSERT INTO plants (name, species, description, watering_frequency, latitude, longitude) VALUES
('Rose', 'Rosa spp.', 'Beautiful flowering plant', 2, 37.7749, -122.4194),
('Tulip', 'Tulipa spp.', 'Spring-blooming flower', 3, 37.7749, -122.4294),
('Sunflower', 'Helianthus annuus', 'Large yellow flower', 5, 37.7849, -122.4194);
```

### Step 4: Install Backend Dependencies
```bash
cd backend
npm install
```

### Step 5: Configure Database Connection
Edit `.env` file in backend folder:
```
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=(your mysql password - leave blank if no password)
DB_NAME=plant_mobile_app
JWT_SECRET=your_jwt_secret_key_here
PORT=3000
```

### Step 6: Start Backend Server
```bash
npm start
# Server will run on http://localhost:3000
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user
- `GET /api/auth/me` - Get current user

### Plants
- `GET /api/plants` - Get all plants
- `GET /api/plants/:id` - Get plant by ID
- `POST /api/plants` - Create new plant
- `PUT /api/plants/:id` - Update plant
- `DELETE /api/plants/:id` - Delete plant

### Requests
- `GET /api/requests` - Get all requests
- `GET /api/requests/:id` - Get request by ID
- `POST /api/requests` - Create request
- `PUT /api/requests/:id` - Update request
- `DELETE /api/requests/:id` - Delete request

### Reviews
- `GET /api/reviews` - Get all reviews
- `GET /api/reviews/plant/:plantId` - Get reviews for plant
- `POST /api/reviews` - Create review
- `PUT /api/reviews/:id` - Update review
- `DELETE /api/reviews/:id` - Delete review

## Flutter App Configuration
Update `lib/main.dart` to use API endpoints:
- Change `http://localhost:3000/api` to your server address
- For local testing on emulator: use `http://10.0.2.2:3000/api`
- For web: use `http://localhost:3000/api`

## Test API
Use Postman or curl:
```bash
# Health check
curl http://localhost:3000/api/health

# Get all plants
curl http://localhost:3000/api/plants
```

## Troubleshooting

**"Cannot connect to database"**
- Check MySQL is running
- Verify credentials in .env file
- Check database exists: `SHOW DATABASES;`

**"Module not found"**
- Run `npm install` in backend folder
- Check Node.js is installed: `node --version`

**Port 3000 already in use**
- Change PORT in .env file
- Or kill process: `lsof -ti :3000 | xargs kill -9`

## Next Steps
1. Install Node.js and MySQL
2. Create database and tables (use database.sql file)
3. Update .env with your database credentials
4. Run `npm install` then `npm start`
5. Flutter app will connect automatically to http://localhost:3000/api

Happy coding! 🌱
