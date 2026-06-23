const express = require('express');
const router = express.Router();
const { authenticate } = require('../middleware/auth');

router.use(authenticate);

router.post('/receipt', async (req, res) => {
  try {
    const d = req.body;
    const now = new Date();
    const time = now.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit', hour12: true });
    
    let html = `<!DOCTYPE html><html><head><style>
      @page { size: 80mm auto; margin: 0mm; }
      body { width: 72mm; font-family: 'Courier New', monospace; font-size: 10px; padding: 2mm; margin: 0; }
      .center { text-align: center; }
      .right { text-align: right; }
      .line { border-top: 1px dashed #000; margin: 3px 0; }
      .solid { border-top: 1px solid #000; margin: 3px 0; }
      .bold { font-weight: bold; }
      table { width: 100%; border-collapse: collapse; }
      td, th { padding: 2px; font-size: 10px; }
    </style></head><body>
    <div class="center"><strong>${d.businessName || 'SUPER POS'}</strong><br>Business Tagline<br>Shop #12, Main Market<br>+92 XXX XXXXXXX</div>
    <div class="solid"></div>
    Receipt: ${d.orderNumber}<br>Date: ${d.date}<br>Time: ${time}<br>Cashier: Admin
    <div class="solid"></div>
    <table><tr><th>Item</th><th>Qty</th><th class="right">Rate</th><th class="right">Total</th></tr>`;
    
    let itemCount = 0;
    if (d.items && Array.isArray(d.items)) {
      d.items.forEach(i => {
        let n = (i.name || 'Item').substring(0, 16);
        let q = i.quantity || 1;
        let r = i.selling_price || 0;
        let tot = (i.selling_price || 0) * (i.quantity || 1);
        html += `<tr><td>${n}</td><td>${q}</td><td class="right">${r}</td><td class="right">${tot}</td></tr>`;
        itemCount += parseInt(q);
      });
    }
    
    html += `</table>
    <div class="solid"></div>
    Items: ${itemCount}<br>
    Subtotal: PKR ${(d.subtotal || 0).toFixed(0)}<br>`;
    if (d.discountAmount > 0) html += `Discount: -PKR ${(d.discountAmount || 0).toFixed(0)}<br>`;
    html += `Tax: PKR ${(d.taxAmount || 0).toFixed(0)}
    <div class="solid"></div>
    <div class="bold">GRAND TOTAL: PKR ${(d.total || 0).toFixed(0)}</div>
    Cash: PKR ${(d.total || 0).toFixed(0)}<br>Change: PKR 0
    <div class="solid"></div>
    <div class="center">Payment: ${(d.paymentMethod || 'Cash').toUpperCase()}<br>Thank You! Visit Again!<br>Powered by SUPER POS</div>
    <script>window.onload=function(){window.print();setTimeout(function(){window.close();},1000);}</script>
    </body></html>`;

    res.send(html);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

router.post('/kot', async (req, res) => {
  try {
    const d = req.body;
    
    let html = `<!DOCTYPE html><html><head><style>
      @page { size: 80mm auto; margin: 0mm; }
      body { width: 72mm; font-family: 'Courier New', monospace; font-size: 10px; padding: 2mm; margin: 0; }
      .center { text-align: center; }
      .bold { font-weight: bold; }
      .solid { border-top: 1px solid #000; margin: 3px 0; }
      table { width: 100%; border-collapse: collapse; }
      td, th { padding: 2px; font-size: 10px; }
    </style></head><body>
    <div class="center bold">KITCHEN ORDER</div>
    <div class="solid"></div>
    KOT: ${d.kotNumber || 'N/A'}<br>Table: ${d.tableNumber || 'N/A'}<br>Date: ${d.date || ''}
    <div class="solid"></div>
    <table><tr><th>Item</th><th>Qty</th></tr>`;
    
    if (d.items && Array.isArray(d.items)) {
      d.items.forEach(i => {
        html += `<tr><td>${(i.name || 'Item').substring(0, 22)}</td><td>x${i.quantity || 1}</td></tr>`;
      });
    }
    
    html += `</table>
    <div class="solid"></div>
    <div class="center bold">ORDER PLEASE!</div>
    <script>window.onload=function(){window.print();setTimeout(function(){window.close();},1000);}</script>
    </body></html>`;

    res.send(html);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;