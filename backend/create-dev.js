const bcrypt = require('bcryptjs');
const { pool } = require('./src/config/database');

async function main() {
  const salt = await bcrypt.genSalt(10);
  const hash = await bcrypt.hash('dev123', salt);
  
  await pool.query(
    'INSERT INTO developer_master (username, password_hash, full_name) VALUES ($1, $2, $3) ON CONFLICT (username) DO UPDATE SET password_hash = $2',
    ['developer', hash, 'Master Developer']
  );
  
  console.log('Developer Created! username: developer, password: dev123');
  process.exit();
}

main();