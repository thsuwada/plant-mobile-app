const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');

const setupScript = `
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
('Cactus', 'How often should I water my cactus?', 'approved', 1);

INSERT INTO reviews (plant_id, user_id, rating, comment) VALUES
(1, 1, 5, 'Beautiful and easy to grow!'),
(2, 1, 4, 'Very nice spring flowers'),
(3, 1, 5, 'Sunflowers brightened up my garden!');
`;

async function setupDatabase() {
  try {
    console.log('🌱 Plant Mobile App - Automatic Database Setup');
    console.log('═══════════════════════════════════════════════════════\n');

    // Connect to MySQL
    console.log('📡 Connecting to MySQL...');
    const connection = await mysql.createConnection({
      host: 'localhost',
      user: 'root',
      password: '',
      multipleStatements: true,
    });

    console.log('✓ Connected to MySQL\n');

    // Execute setup script
    console.log('🗄️  Creating database and tables...');
    await connection.query(setupScript);
    console.log('✓ Database created successfully\n');

    // Verify database
    console.log('✅ Verifying database...');
    const [databases] = await connection.query('SHOW DATABASES LIKE "plant_mobile_app"');
    if (databases.length > 0) {
      console.log('✓ Database exists\n');
    }

    // Verify tables
    const [tables] = await connection.query('SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = "plant_mobile_app"');
    console.log('✓ Tables created:');
    tables.forEach(t => console.log(`  • ${t.TABLE_NAME}`));
    console.log();

    // Verify data
    const [users] = await connection.query('SELECT COUNT(*) as count FROM plant_mobile_app.users');
    const [plants] = await connection.query('SELECT COUNT(*) as count FROM plant_mobile_app.plants');
    console.log('✓ Sample data inserted:');
    console.log(`  • ${users[0].count} users`);
    console.log(`  • ${plants[0].count} plants\n`);

    await connection.end();

    console.log('═══════════════════════════════════════════════════════');
    console.log('✅ DATABASE SETUP COMPLETE!\n');
    console.log('🔐 Test Credentials:');
    console.log('  Email: user@example.com');
    console.log('  Password: password123\n');
    console.log('═══════════════════════════════════════════════════════');

    return true;
  } catch (error) {
    console.error('❌ Error:', error.message);
    return false;
  }
}

// Run setup
setupDatabase().then(success => {
  process.exit(success ? 0 : 1);
});
