const { exec } = require('child_process');
const path = require('path');
const fs = require('fs');

const backupDir = path.join(__dirname, 'backups');
if (!fs.existsSync(backupDir)) fs.mkdirSync(backupDir);

const date = new Date().toISOString().replace(/[:.]/g, '-').substring(0, 19);
const filename = `backup-${date}.sql`;
const filepath = path.join(backupDir, filename);

const command = `"C:\\Program Files\\PostgreSQL\\18\\bin\\pg_dump" -U postgres -d pos_professional -f "${filepath}"`;

exec(command, { env: { ...process.env, PGPASSWORD: 'admin123' } }, (error) => {
  if (error) {
    console.error('Backup Failed:', error.message);
  } else {
    console.log(`✅ Backup saved: ${filename}`);
  }
});