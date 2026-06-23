const bcrypt = require('bcryptjs');
const { pool } = require('./src/config/database');

async function main() {
  const salt = await bcrypt.genSalt(10);
  const hash = await bcrypt.hash('admin123', salt);
  
  await pool.query(
    'INSERT INTO super_admins (username, password_hash, full_name) VALUES ($1, $2, $3) ON CONFLICT (username) DO UPDATE SET password_hash = $2',
    ['superadmin', hash, 'Super Admin']
  );
  
  console.log('Super Admin Created! Username: superadmin, Password: admin123');
  process.exit();
}

main();