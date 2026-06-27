const mysql = require('mysql2/promise');
require('dotenv').config();

function getDbConfig() {
  // Railway MySQL plugin variables (preferred when linked)
  if (process.env.MYSQL_URL) {
    return process.env.MYSQL_URL;
  }

  if (process.env.MYSQLHOST) {
    return {
      host: process.env.MYSQLHOST,
      port: Number(process.env.MYSQLPORT || 3306),
      user: process.env.MYSQLUSER,
      password: process.env.MYSQLPASSWORD || '',
      database: process.env.MYSQLDATABASE,
      waitForConnections: true,
      connectionLimit: 10,
      queueLimit: 0,
    };
  }

  // Generic / local .env variables
  return {
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'plant_mobile_app',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
  };
}

const config = getDbConfig();
const pool =
  typeof config === 'string'
    ? mysql.createPool(config)
    : mysql.createPool(config);

module.exports = pool;
