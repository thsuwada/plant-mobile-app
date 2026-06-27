const express = require('express');
const pool = require('../db');

const router = express.Router();

// Get all requests
router.get('/', async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [requests] = await connection.query('SELECT * FROM plant_requests');
    connection.release();
    res.json(requests);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get request by ID
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const connection = await pool.getConnection();
    const [requests] = await connection.query('SELECT * FROM plant_requests WHERE id = ?', [id]);
    connection.release();

    if (requests.length === 0) {
      return res.status(404).json({ message: 'Request not found' });
    }

    res.json(requests[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Create request
router.post('/', async (req, res) => {
  try {
    const { plantName, description, status, userId } = req.body;
    const connection = await pool.getConnection();

    const [result] = await connection.query(
      'INSERT INTO plant_requests (plant_name, description, status, user_id, request_date) VALUES (?, ?, ?, ?, NOW())',
      [plantName, description, status || 'pending', userId]
    );

    connection.release();
    res.status(201).json({ id: result.insertId, message: 'Request created successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Update request
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { plantName, description, status } = req.body;
    const connection = await pool.getConnection();

    await connection.query(
      'UPDATE plant_requests SET plant_name = ?, description = ?, status = ? WHERE id = ?',
      [plantName, description, status, id]
    );

    connection.release();
    res.json({ message: 'Request updated successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Delete request
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const connection = await pool.getConnection();
    await connection.query('DELETE FROM plant_requests WHERE id = ?', [id]);
    connection.release();
    res.json({ message: 'Request deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
