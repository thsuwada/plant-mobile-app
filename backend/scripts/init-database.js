const bcrypt = require('bcryptjs');
const pool = require('../db');

async function tableExists(connection, tableName) {
  const [rows] = await connection.query(
    `SELECT COUNT(*) AS count
     FROM information_schema.tables
     WHERE table_schema = DATABASE() AND table_name = ?`,
    [tableName]
  );
  return rows[0].count > 0;
}

async function initDatabase() {
  const connection = await pool.getConnection();

  try {
    await connection.query(`
      CREATE TABLE IF NOT EXISTS users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        email VARCHAR(255) UNIQUE NOT NULL,
        password VARCHAR(255) NOT NULL,
        name VARCHAR(255) NOT NULL,
        is_admin BOOLEAN DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    await connection.query(`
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
      )
    `);

    await connection.query(`
      CREATE TABLE IF NOT EXISTS plant_requests (
        id INT AUTO_INCREMENT PRIMARY KEY,
        plant_name VARCHAR(255) NOT NULL,
        description TEXT,
        status VARCHAR(50) DEFAULT 'pending',
        user_id INT,
        request_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    `);

    await connection.query(`
      CREATE TABLE IF NOT EXISTS reviews (
        id INT AUTO_INCREMENT PRIMARY KEY,
        plant_id INT NOT NULL,
        user_id INT NOT NULL,
        rating INT CHECK (rating >= 1 AND rating <= 5),
        comment TEXT,
        review_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (plant_id) REFERENCES plants(id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    `);

    const [userCountRows] = await connection.query('SELECT COUNT(*) AS count FROM users');
    if (userCountRows[0].count === 0) {
      const defaultPassword = await bcrypt.hash('password123', 10);

      await connection.query(
        'INSERT INTO users (email, password, name, is_admin) VALUES (?, ?, ?, ?)',
        ['user@example.com', defaultPassword, 'John Doe', 0]
      );

      await connection.query(
        'INSERT INTO users (email, password, name, is_admin) VALUES (?, ?, ?, ?)',
        ['admin@example.com', defaultPassword, 'Admin User', 1]
      );

      console.log('Seeded default users (password: password123)');
    }

    const [plantCountRows] = await connection.query('SELECT COUNT(*) AS count FROM plants');
    if (plantCountRows[0].count === 0) {
      await connection.query(`
        INSERT INTO plants (name, species, description, watering_frequency, latitude, longitude, image_url) VALUES
        ('Rose', 'Rosa spp.', 'Beautiful flowering plant. Water every 2 days.', 2, 37.7749, -122.4194, 'https://images.unsplash.com/photo-1518709594023-6eab9a7a962a?w=800'),
        ('Tulip', 'Tulipa spp.', 'Spring-blooming flower. Water every 3 days.', 3, 37.7749, -122.4294, 'https://images.unsplash.com/photo-1520763185295-f68887157361?w=800'),
        ('Sunflower', 'Helianthus annuus', 'Large yellow flower. Needs lots of sun.', 5, 37.7849, -122.4194, 'https://images.unsplash.com/photo-1597848212624-a19eb35e2651?w=800'),
        ('Cactus', 'Cactaceae', 'Desert plant. Water sparingly.', 14, 37.7949, -122.4094, 'https://images.unsplash.com/photo-1459411552885-d0cc0c977de2?w=800'),
        ('Fern', 'Polystichum', 'Shade-loving plant. Keep soil moist.', 3, 37.7649, -122.4294, 'https://images.unsplash.com/photo-1614594895304-fe7116ac3abf?w=800')
      `);
      console.log('Seeded sample plants');
    }

    const hasRequests = await tableExists(connection, 'plant_requests');
    if (hasRequests) {
      const [requestCountRows] = await connection.query(
        'SELECT COUNT(*) AS count FROM plant_requests'
      );
      if (requestCountRows[0].count === 0) {
        await connection.query(`
          INSERT INTO plant_requests (plant_name, description, status, user_id) VALUES
          ('Orchid Plant', 'Need help caring for my orchid', 'pending', 1),
          ('Cactus Guide', 'Want to learn about cacti', 'approved', 1)
        `);
        console.log('Seeded sample requests');
      }
    }

    console.log('Database initialized successfully');
  } finally {
    connection.release();
  }
}

if (require.main === module) {
  initDatabase()
    .then(() => process.exit(0))
    .catch((error) => {
      console.error('Database initialization failed:', error.message);
      process.exit(1);
    });
}

module.exports = initDatabase;
