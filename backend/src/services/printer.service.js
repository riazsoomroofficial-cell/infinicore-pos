const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');

exports.printText = (text) => {
  return new Promise((resolve, reject) => {
    const filePath = path.join(__dirname, '..', '..', 'print.txt');
    
    fs.writeFileSync(filePath, text, 'utf8');
    
    const command = `notepad /pt "${filePath}" "Black Copper BC-85AC"`;
    
    exec(command, (error) => {
      if (error) {
        reject(error);
      } else {
        setTimeout(() => {
          try { fs.unlinkSync(filePath); } catch(e) {}
        }, 3000);
        resolve(true);
      }
    });
  });
};