const express = require('express');
const cors = require('cors');
require('dotenv').config();
const initDatabase = require('./scripts/init-database');

const app = express();

app.use(cors());
app.use(express.json());

const authRoutes = require('./routes/auth');
const plantRoutes = require('./routes/plants');
const requestRoutes = require('./routes/requests');
const reviewRoutes = require('./routes/reviews');

app.use('/api/auth', authRoutes);
app.use('/api/plants', plantRoutes);
app.use('/api/requests', requestRoutes);
app.use('/api/reviews', reviewRoutes);

app.get('/api/health', (req, res) => {
  res.json({ status: 'Server is running' });
});

app.get('/', (req, res) => {
  res.json({
    name: 'Plant Care App API',
    health: '/api/health',
    docs: 'See RAILWAY_DEPLOYMENT.md in the project repository',
  });
});

const PORT = process.env.PORT || 3000;

async function startServer() {
  try {
    await initDatabase();
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`Server running on port ${PORT}`);
      console.log('MySQL database ready');
    });
  } catch (error) {
    console.error('Failed to start server:', error.message);
    process.exit(1);
  }
}

startServer();

module.exports = app;
