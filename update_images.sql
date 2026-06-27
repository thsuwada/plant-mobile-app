UPDATE plants SET image_url = 'http://localhost:3000/api/images/rose.png' WHERE name = 'Rose';
UPDATE plants SET image_url = 'http://localhost:3000/api/images/tulip.png' WHERE name = 'Tulip';
UPDATE plants SET image_url = 'http://localhost:3000/api/images/sunflower.png' WHERE name = 'Sunflower';
UPDATE plants SET image_url = 'http://localhost:3000/api/images/cactus.png' WHERE name = 'Cactus';
UPDATE plants SET image_url = 'http://localhost:3000/api/images/fern.png' WHERE name = 'Fern';
SELECT id, name, image_url FROM plants;
