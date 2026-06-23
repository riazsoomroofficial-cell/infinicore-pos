require('dotenv').config();
const fs = require('fs');
const path = require('path');
const { pool } = require('./src/config/database');

async function importProducts() {
  try {
    const csvPath = path.join(__dirname, '..', 'database', 'products.csv');
    
    if (!fs.existsSync(csvPath)) {
      console.error('❌ CSV file not found at:', csvPath);
      process.exit(1);
    }

    const data = fs.readFileSync(csvPath, 'utf8');
    const lines = data.split('\n').filter(l => l.trim());
    const products = lines.slice(1);
    
    console.log(`📦 Found ${products.length} products to import...`);

    const biz = await pool.query("SELECT id FROM businesses LIMIT 1");
    const businessId = biz.rows[0].id;
    console.log('Business ID:', businessId);

    // Insert categories
    const categories = [...new Set(products.map(p => {
      const parts = p.split(',');
      return parts.length >= 4 ? parts[3].trim() : null;
    }).filter(Boolean))];
    
    for (const cat of categories) {
      await pool.query(
        `INSERT INTO categories (business_id, name) VALUES ($1, $2) ON CONFLICT DO NOTHING`,
        [businessId, cat]
      );
    }
    console.log(`✅ ${categories.length} categories inserted`);

    // Get category IDs
    const catResult = await pool.query(
      'SELECT id, name FROM categories WHERE business_id = $1',
      [businessId]
    );
    const catMap = {};
    catResult.rows.forEach(c => { catMap[c.name] = c.id; });

    // Insert products
    let count = 0;
    for (const line of products) {
      const parts = line.split(',');
      if (parts.length < 4) continue;
      
      const seq = parts[0].trim();
      const name = parts[1].trim();
      const price = parseFloat(parts[2].trim());
      const category = parts[3].trim();
      const categoryId = catMap[category];

      if (!categoryId) {
        console.log(`⚠️ Category not found: "${category}" for "${name}"`);
        continue;
      }

      try {
        await pool.query(
          `INSERT INTO products (business_id, category_id, sku, name, selling_price, stock_quantity)
           VALUES ($1, $2, $3, $4, $5, 999)
           ON CONFLICT (business_id, sku) DO NOTHING`,
          [businessId, categoryId, `SKU-${seq}`, name, price]
        );
        count++;
      } catch (err) {
        console.log(`❌ Error on ${name}:`, err.message);
      }
    }

    console.log(`🎉 ${count} products imported successfully!`);

  } catch (err) {
    console.error('❌ Fatal Error:', err.message);
  } finally {
    await pool.end();
  }
}

importProducts();