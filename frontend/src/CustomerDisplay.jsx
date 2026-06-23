import { useState, useEffect } from 'react'

function CustomerDisplay() {
  const [cart, setCart] = useState([])
  const [total, setTotal] = useState(0)
  const [businessName, setBusinessName] = useState('SUPER POS')
  const [lastSale, setLastSale] = useState(null)

  useEffect(() => {
    const interval = setInterval(() => {
      const data = JSON.parse(localStorage.getItem('customerDisplay') || '{}')
      if (data.cart) setCart(data.cart)
      if (data.total !== undefined) setTotal(data.total)
      if (data.businessName) setBusinessName(data.businessName)
      if (data.lastSale) {
        setLastSale(data.lastSale)
        setTimeout(() => {
          localStorage.removeItem('customerDisplay')
          setLastSale(null)
        }, 5000)
      }
    }, 500)

    return () => clearInterval(interval)
  }, [])

  if (lastSale) {
    return (
      <div style={{ height: '100vh', background: '#1a1a2e', color: 'white', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', fontFamily: 'Arial' }}>
        <h1 style={{ fontSize: '60px', color: '#2ed573' }}>✅ THANK YOU!</h1>
        <h2 style={{ fontSize: '40px', color: '#667eea' }}>Total: Rs.{lastSale.total}</h2>
        <h3 style={{ fontSize: '30px', color: '#ffa502' }}>Payment: {lastSale.payment?.toUpperCase()}</h3>
        {lastSale.change > 0 && <h3 style={{ fontSize: '30px', color: '#2ed573' }}>Change: Rs.{lastSale.change}</h3>}
        <p style={{ fontSize: '20px', marginTop: '30px', color: '#999' }}>Visit Again!</p>
      </div>
    )
  }

  return (
    <div style={{ height: '100vh', background: '#1a1a2e', color: 'white', padding: '30px', fontFamily: 'Arial' }}>
      <div style={{ textAlign: 'center', borderBottom: '2px solid #667eea', paddingBottom: '15px', marginBottom: '20px' }}>
        <h1 style={{ fontSize: '40px', margin: 0 }}>🛒 {businessName}</h1>
        <p style={{ color: '#999', fontSize: '16px' }}>Welcome!</p>
      </div>

      <div style={{ flex: 1, overflow: 'auto', fontSize: '22px' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse' }}>
          <thead>
            <tr style={{ borderBottom: '1px solid #444', color: '#667eea' }}>
              <th style={{ textAlign: 'left', padding: '10px' }}>Item</th>
              <th style={{ padding: '10px' }}>Qty</th>
              <th style={{ textAlign: 'right', padding: '10px' }}>Price</th>
            </tr>
          </thead>
          <tbody>
            {cart.length === 0 ? (
              <tr><td colSpan="3" style={{ textAlign: 'center', padding: '50px', color: '#555' }}>Waiting for order...</td></tr>
            ) : (
              cart.map((item, i) => (
                <tr key={i} style={{ borderBottom: '1px solid #333' }}>
                  <td style={{ padding: '10px' }}>{item.name}</td>
                  <td style={{ textAlign: 'center', padding: '10px' }}>{item.quantity}</td>
                  <td style={{ textAlign: 'right', padding: '10px' }}>Rs.{item.price * item.quantity}</td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {total > 0 && (
        <div style={{ borderTop: '2px solid #667eea', paddingTop: '15px', textAlign: 'center', marginTop: '20px' }}>
          <h2 style={{ fontSize: '50px', color: '#2ed573', margin: 0 }}>Rs.{total}</h2>
          <p style={{ color: '#999', fontSize: '14px' }}>TOTAL AMOUNT</p>
        </div>
      )}
    </div>
  )
}

export default CustomerDisplay