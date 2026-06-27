const express = require('express');
const pool = require('../db');

const router = express.Router();

// Get all plants
router.get('/', async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [plants] = await connection.query('SELECT * FROM plants');
    connection.release();
    res.json(plants);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get plant by ID
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const connection = await pool.getConnection();
    const [plants] = await connection.query('SELECT * FROM plants WHERE id = ?', [id]);
    connection.release();

    if (plants.length === 0) {
      return res.status(404).json({ message: 'Plant not found' });
    }

    res.json(plants[0]);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Create plant
router.post('/', async (req, res) => {
  try {
    const { name, species, description, wateringFrequency, latitude, longitude, imageUrl } = req.body;
    const connection = await pool.getConnection();

    const [result] = await connection.query(
      'INSERT INTO plants (name, species, description, watering_frequency, latitude, longitude, image_url) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [name, species, description, wateringFrequency, latitude, longitude, imageUrl]
    );

    connection.release();
    res.status(201).json({ id: result.insertId, message: 'Plant created successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Update plant
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { name, species, description, wateringFrequency, latitude, longitude, imageUrl } = req.body;
    const connection = await pool.getConnection();

    await connection.query(
      'UPDATE plants SET name = ?, species = ?, description = ?, watering_frequency = ?, latitude = ?, longitude = ?, image_url = ? WHERE id = ?',
      [name, species, description, wateringFrequency, latitude, longitude, imageUrl, id]
    );

    connection.release();
    res.json({ message: 'Plant updated successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Delete plant
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const connection = await pool.getConnection();
    await connection.query('DELETE FROM plants WHERE id = ?', [id]);
    connection.release();
    res.json({ message: 'Plant deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
