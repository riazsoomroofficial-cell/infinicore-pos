const express = require('express');
const router = express.Router();
const { exec } = require('child_process');
const path = require('path');
const fs = require('fs');
const { authenticate } = require('../middleware/auth');

router.post('/create', authenticate, (req, res) => {
  const backupDir = path.join(__dirname, '..', '..', 'backups');
  if (!fs.existsSync(backupDir)) fs.mkdirSync(backupDir);
  const date = new Date().toISOString().replace(/[:.]/g, '-').substring(0, 19);
  const filename = `backup-${date}.sql`;
  const filepath = path.join(backupDir, filename);

  const cmd = `powershell -Command "$env:PGPASSWORD='1995'; & 'C:\\Program Files\\PostgreSQL\\18\\bin\\pg_dump' -U postgres -d pos_professional -f '${filepath}'"`;

  exec(cmd, (error) => {
    if (error) { res.status(500).json({ error: error.message }); }
    else { res.json({ success: true, filename }); }
  });
});

router.get('/list', authenticate, (req, res) => {
  const backupDir = path.join(__dirname, '..', '..', 'backups');
  if (!fs.existsSync(backupDir)) return res.json({ backups: [] });
  const files = fs.readdirSync(backupDir).filter(f => f.endsWith('.sql')).reverse();
  res.json({ backups: files });
});

module.exports = router;