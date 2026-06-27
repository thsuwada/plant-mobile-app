#!/usr/bin/env python3
"""Generate sample plant images"""

from PIL import Image, ImageDraw, ImageFont
import os

# Create images folder
images_folder = 'backend/images'
os.makedirs(images_folder, exist_ok=True)

# Plant data with colors
plants = [
    {'name': 'Rose', 'color': '#FF69B4', 'accent': '#FF1493'},
    {'name': 'Tulip', 'color': '#FFD700', 'accent': '#FFA500'},
    {'name': 'Sunflower', 'color': '#FFD700', 'accent': '#FF8C00'},
    {'name': 'Cactus', 'color': '#90EE90', 'accent': '#228B22'},
    {'name': 'Fern', 'color': '#00AA00', 'accent': '#006600'},
]

print("Generating sample plant images...")

for plant in plants:
    # Create image
    img = Image.new('RGB', (300, 300), color='white')
    draw = ImageDraw.Draw(img)
    
    # Draw plant shape (simplified)
    # Draw stems
    stem_x = 150
    stem_base = 250
    
    # Draw main stem
    draw.line([(stem_x, stem_base), (stem_x, 80)], fill=plant['accent'], width=8)
    
    # Draw leaves
    for i in range(3):
        leaf_y = 120 + (i * 40)
        draw.ellipse([stem_x - 40, leaf_y - 20, stem_x - 5, leaf_y + 30], 
                     fill=plant['accent'], outline=plant['accent'])
        draw.ellipse([stem_x + 5, leaf_y - 20, stem_x + 40, leaf_y + 30], 
                     fill=plant['accent'], outline=plant['accent'])
    
    # Draw flower/bloom at top
    flower_center = (stem_x, 60)
    # Draw petals
    for angle in range(0, 360, 45):
        import math
        x = flower_center[0] + 30 * math.cos(math.radians(angle))
        y = flower_center[1] + 30 * math.sin(math.radians(angle))
        draw.ellipse([x - 15, y - 15, x + 15, y + 15], 
                     fill=plant['color'], outline=plant['color'])
    
    # Draw flower center
    draw.ellipse([flower_center[0] - 10, flower_center[1] - 10, 
                  flower_center[0] + 10, flower_center[1] + 10], 
                 fill='#FFD700', outline='#FFD700')
    
    # Draw pot
    pot_width = 100
    pot_x = stem_x - pot_width // 2
    draw.rectangle([pot_x, stem_base, pot_x + pot_width, stem_base + 40], 
                   fill='#8B4513', outline='#654321', width=2)
    # Pot rim
    draw.line([(pot_x - 5, stem_base), (pot_x + pot_width + 5, stem_base)], 
              fill='#654321', width=3)
    
    # Add text
    try:
        # Try to use a nicer font, fall back to default
        font = ImageFont.truetype("arial.ttf", 24)
    except:
        font = ImageFont.load_default()
    
    text_bbox = draw.textbbox((0, 0), plant['name'], font=font)
    text_width = text_bbox[2] - text_bbox[0]
    text_x = (300 - text_width) // 2
    draw.text((text_x, 280), plant['name'], fill='#333333', font=font)
    
    # Save image
    filename = f"{plant['name'].lower()}.png"
    filepath = os.path.join(images_folder, filename)
    img.save(filepath)
    print(f"✓ Generated: {filename}")

print("\nAll plant images generated successfully!")
print(f"Images saved to: {os.path.abspath(images_folder)}")
