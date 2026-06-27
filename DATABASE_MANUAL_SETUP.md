# Database Setup Instructions

## Step 1: Open MySQL Workbench or Command Line

Option A - Using MySQL Command Line:
```bash
Open Command Prompt or PowerShell
mysql -u root
(Press Enter - no password)
```

Option B - Using MySQL Workbench:
- Open MySQL Workbench
- Click your local connection
- Open a new query tab

## Step 2: Copy and Paste ALL of this:

```sql
CREATE DATABASE IF NOT EXISTS plant_mobile_app;
USE plant_mobile_app;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  name VARCHAR(255) NOT NULL,
  is_admin BOOLEAN DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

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

CREATE TABLE IF NOT EXISTS plant_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  plant_name VARCHAR(255) NOT NULL,
  description TEXT,
  status VARCHAR(50) DEFAULT 'pending',
  user_id INT,
  request_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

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

INSERT INTO users (email, password, name, is_admin) VALUES
('user@example.com', 'password123', 'John Doe', 0),
('admin@example.com', 'admin123', 'Admin User', 1);

INSERT INTO plants (name, species, description, watering_frequency, latitude, longitude) VALUES
('Rose', 'Rosa spp.', 'Beautiful flowering plant. Water every 2 days.', 2, 37.7749, -122.4194),
('Tulip', 'Tulipa spp.', 'Spring-blooming flower. Water every 3 days.', 3, 37.7749, -122.4294),
('Sunflower', 'Helianthus annuus', 'Large yellow flower. Needs lots of sun and water.', 5, 37.7849, -122.4194),
('Cactus', 'Cactaceae', 'Desert plant. Water sparingly.', 14, 37.7949, -122.4094),
('Fern', 'Polystichum', 'Shade-loving plant. Keep soil moist.', 3, 37.7649, -122.4294);

INSERT INTO plant_requests (plant_name, description, status, user_id) VALUES
('Orchid', 'Need help with my orchid care', 'pending', 1),
('Cactus', 'How often should I water my cactus?', 'approved', 1),
('Fern', 'My fern is browning at edges', 'pending', 1);

INSERT INTO reviews (plant_id, user_id, rating, comment) VALUES
(1, 1, 5, 'Beautiful and easy to grow!'),
(2, 1, 4, 'Very nice spring flowers'),
(3, 1, 5, 'Sunflowers brightened up my garden!'),
(4, 1, 3, 'Cactus requires minimal care'),
(5, 1, 4, 'Ferns add a tropical feel');
```

## Step 3: Verify Database Created

```sql
SHOW DATABASES;
USE plant_mobile_app;
SHOW TABLES;
SELECT * FROM plants;
```

## Step 4: Then tell me DONE and I'll update the Flutter app!
