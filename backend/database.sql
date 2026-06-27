-- Create Database
CREATE DATABASE IF NOT EXISTS plant_mobile_app;
USE plant_mobile_app;

-- Users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  name VARCHAR(255) NOT NULL,
  is_admin BOOLEAN DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Plants table
CREATE TABLE IF NOT EXISTS plants (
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
CREATE TABLE IF NOT EXISTS plant_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  plant_name VARCHAR(255) NOT NULL,
  description TEXT,
  status VARCHAR(50) DEFAULT 'pending',
  user_id INT,
  request_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Reviews table
CREATE TABLE IF NOT EXISTS reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  plant_id INT NOT NULL,
  user_id INT NOT NULL,
  rating INT CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  review_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (plant_id) REFERENCES plants(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Insert sample users
INSERT INTO users (email, password, name, is_admin) VALUES
('user@example.com', '$2a$10$N9qo8uLOickgx2ZMRZoM2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW', 'John Doe', 0),
('admin@example.com', '$2a$10$N9qo8uLOickgx2ZMRZoM2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW', 'Admin User', 1);

-- Insert sample plants
INSERT INTO plants (name, species, description, watering_frequency, latitude, longitude) VALUES
('Rose', 'Rosa spp.', 'Beautiful flowering plant', 2, 37.7749, -122.4194),
('Tulip', 'Tulipa spp.', 'Spring-blooming flower', 3, 37.7749, -122.4294),
('Sunflower', 'Helianthus annuus', 'Large yellow flower', 5, 37.7849, -122.4194);

-- Insert sample requests
INSERT INTO plant_requests (plant_name, description, status, user_id) VALUES
('Orchid Plant', 'Need help caring for my orchid', 'pending', 1),
('Cactus Guide', 'Want to learn about cacti', 'approved', 1),
('Fern Care', 'How to care for ferns indoors', 'pending', 1);

-- Insert sample reviews
INSERT INTO reviews (plant_id, user_id, rating, comment) VALUES
(1, 1, 5, 'Beautiful and easy to grow!'),
(2, 1, 4, 'Very nice tulips'),
(3, 1, 5, 'Sunflowers brightened up my garden!');
