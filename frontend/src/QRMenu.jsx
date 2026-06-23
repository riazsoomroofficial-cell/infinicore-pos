import { QRCodeSVG } from 'qrcode.react'
import { useState, useEffect } from 'react'

function QRMenu() {
  const [tables, setTables] = useState([])
  const [selectedTable, setSelectedTable] = useState(null)

  const SERVER_IP = '10.148.150.137'
  const PORT = '5173'

  useEffect(() => {
    const stored = localStorage.getItem('qrTables')
    if (stored) {
      setTables(JSON.parse(stored))
    } else {
      const defaultTables = []
      for (let i = 1; i <= 20; i++) {
        defaultTables.push({ 
          id: i, 
          name: `Table ${i}`, 
          qrData: `http://${SERVER_IP}:${PORT}/?table=${i}&menu=true` 
        })
      }
      localStorage.setItem('qrTables', JSON.stringify(defaultTables))
      setTables(defaultTables)
    }
  }, [])

  const printQR = () => { window.print() }

  return (
    <div style={{ padding: '20px', background: '#1a1a2e', minHeight: '100vh', color: 'white' }}>
      <h1>📱 QR Code Menu</h1>
      <p>Print QR codes for tables — customers scan to order!</p>
      <p style={{ color: '#ffa502', fontSize: '18px' }}>🌐 Server: {SERVER_IP}:{PORT}</p>
      <p style={{ color: '#2ed573' }}>✅ Make sure mobile is on SAME WiFi network</p>
      
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(180px, 1fr))', gap: '15px', margin: '20px 0' }}>
        {tables.map(table => (
          <div key={table.id} 
            onClick={() => setSelectedTable(table)}
            style={{ 
              background: selectedTable?.id === table.id ? '#0f3460' : '#16213e', 
              padding: '20px', 
              borderRadius: '12px', 
              textAlign: 'center',
              cursor: 'pointer',
              border: selectedTable?.id === table.id ? '2px solid #2ed573' : '1px solid #333'
            }}>
            <QRCodeSVG value={table.qrData} size={120} bgColor="#ffffff" fgColor="#000000" level="M" />
            <p style={{ marginTop: '10px', fontWeight: 'bold', fontSize: '14px' }}>{table.name}</p>
            <small style={{ color: '#999', fontSize: '10px', wordBreak: 'break-all' }}>{table.qrData}</small>
          </div>
        ))}
      </div>

      {selectedTable && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.9)', display: 'flex', alignItems: 'center', justifyContent: 'center', zIndex: 1000 }}>
          <div style={{ background: 'white', padding: '40px', borderRadius: '20px', textAlign: 'center', color: 'black', maxWidth: '400px' }}>
            <h2 style={{ fontSize: '28px', marginBottom: '20px' }}>🍽️ {selectedTable.name}</h2>
            <QRCodeSVG value={selectedTable.qrData} size={280} bgColor="#ffffff" fgColor="#000000" level="M" />
            <p style={{ marginTop: '20px', fontSize: '13px', color: '#666', wordBreak: 'break-all' }}>{selectedTable.qrData}</p>
            <p style={{ color: '#e74c3c', fontWeight: 'bold', marginTop: '10px' }}>📱 Scan with phone camera to order!</p>
            <div style={{ display: 'flex', gap: '15px', marginTop: '25px' }}>
              <button onClick={() => setSelectedTable(null)} 
                style={{ flex: 1, padding: '15px', background: '#667eea', color: 'white', border: 'none', borderRadius: '10px', cursor: 'pointer', fontSize: '16px', fontWeight: 'bold' }}>
                ← Back
              </button>
              <button onClick={printQR} 
                style={{ flex: 1, padding: '15px', background: '#2ed573', color: 'white', border: 'none', borderRadius: '10px', cursor: 'pointer', fontSize: '16px', fontWeight: 'bold' }}>
                🖨️ Print QR
              </button>
            </div>
          </div>
        </div>
      )}

      <div style={{ marginTop: '30px', padding: '15px', background: '#0f3460', borderRadius: '10px' }}>
        <h3>📋 How to Use:</h3>
        <ol style={{ lineHeight: '2' }}>
          <li>Connect mobile & computer to <strong>SAME WiFi</strong></li>
          <li>Click on any table QR code</li>
          <li>Click <strong>🖨️ Print QR</strong> to print</li>
          <li>Stick QR on the table</li>
          <li>Customer scans QR → Menu opens → Places order!</li>
        </ol>
      </div>
    </div>
  )
}

export default QRMenu