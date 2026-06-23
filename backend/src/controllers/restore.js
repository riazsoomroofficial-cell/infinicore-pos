const { exec } = require('child_process');
const path = require('path');
const fs = require('fs');

const backupFile = process.argv[2];
if (!backupFile) {
  console.log('Usage: node restore.js <backup-file>');
  process.exit(1);
}

const filepath = path.join(__dirname, 'backups', backupFile);
if (!fs.existsSync(filepath)) {
  console.error('File not found:', filepath);
  process.exit(1);
}

const command = `"C:\\Program Files\\PostgreSQL\\18\\bin\\psql" -U postgres -d pos_professional -f "${filepath}"`;

exec(command, { env: { ...process.env, PGPASSWORD: 'admin123' } }, (error) => {
  if (error) {
    console.error('Restore Failed:', error.message);
  } else {
    console.log('✅ Database Restored!');
  }
});