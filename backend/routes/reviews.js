const express = require('express');
const pool = require('../db');

const router = express.Router();

// Get reviews for a plant
router.get('/plant/:plantId', async (req, res) => {
  try {
    const { plantId } = req.params;
    const connection = await pool.getConnection();
    const [reviews] = await connection.query('SELECT * FROM reviews WHERE plant_id = ?', [plantId]);
    connection.release();
    res.json(reviews);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get all reviews
router.get('/', async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [reviews] = await connection.query('SELECT * FROM reviews');
    connection.release();
    res.json(reviews);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Create review
router.post('/', async (req, res) => {
  try {
    const { plantId, userId, rating, comment } = req.body;
    const connection = await pool.getConnection();

    const [result] = await connection.query(
      'INSERT INTO reviews (plant_id, user_id, rating, comment, review_date) VALUES (?, ?, ?, ?, NOW())',
      [plantId, userId, rating, comment]
    );

    connection.release();
    res.status(201).json({ id: result.insertId, message: 'Review created successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Update review
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { rating, comment } = req.body;
    const connection = await pool.getConnection();

    await connection.query(
      'UPDATE reviews SET rating = ?, comment = ? WHERE id = ?',
      [rating, comment, id]
    );

    connection.release();
    res.json({ message: 'Review updated successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Delete review
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const connection = await pool.getConnection();
    await connection.query('DELETE FROM reviews WHERE id = ?', [id]);
    connection.release();
    res.json({ message: 'Review deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
