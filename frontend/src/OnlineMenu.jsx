import { useState, useEffect } from 'react'
import axios from 'axios'

const API = 'http://localhost:5000/api'

function OnlineMenu() {
  const [categories, setCategories] = useState([])
  const [products, setProducts] = useState([])
  const [cart, setCart] = useState([])
  const [selectedCat, setSelectedCat] = useState(null)
  const [showCart, setShowCart] = useState(false)
  const [name, setName] = useState('')
  const [phone, setPhone] = useState('')
  const [orderType, setOrderType] = useState('takeaway')

  useEffect(() => {
    axios.get(`${API}/menu/categories`).then(r => setCategories(r.data.categories))
    axios.get(`${API}/menu/products`).then(r => setProducts(r.data.products))
  }, [])

  const filterByCategory = async (catId) => {
    setSelectedCat(catId)
    const res = await axios.get(`${API}/menu/products?categoryId=${catId || ''}`)
    setProducts(res.data.products)
  }

  const addToCart = (product) => {
    setCart(prev => {
      const exists = prev.find(i => i.id === product.id)
      if (exists) return prev.map(i => i.id === product.id ? {...i, quantity: i.quantity + 1} : i)
      return [...prev, {...product, quantity: 1}]
    })
  }

  const total = cart.reduce((sum, i) => sum + (i.selling_price * i.quantity), 0)

  const placeOrder = async () => {
    if (!name || !phone) return alert('Name & Phone required!')
    await axios.post(`${API}/menu/order`, {
      items: cart.map(i => ({ productId: i.id, quantity: i.quantity })),
      customerName: name, customerPhone: phone, orderType
    })
    alert('Order Placed! We will contact you.')
    setCart([]); setShowCart(false)
  }

  return (
    <div style={{ maxWidth: '480px', margin: '0 auto', background: '#f5f5f5', minHeight: '100vh', fontFamily: 'Arial' }}>
      <div style={{ background: '#e74c3c', color: 'white', padding: '15px', textAlign: 'center', position: 'sticky', top: 0, zIndex: 10 }}>
        <h1>🍕 SUPER POS</h1>
        <p>Online Ordering</p>
      </div>
      <div style={{ display: 'flex', overflowX: 'auto', padding: '10px', gap: '8px', background: 'white' }}>
        <button onClick={() => filterByCategory(null)} style={{ padding: '8px 16px', borderRadius: '20px', border: '1px solid #e74c3c', background: selectedCat === null ? '#e74c3c' : 'white', color: selectedCat === null ? 'white' : '#e74c3c', cursor: 'pointer', whiteSpace: 'nowrap', fontSize: '13px', fontWeight: 'bold' }}>All</button>
        {categories.map(c => <button key={c.id} onClick={() => filterByCategory(c.id)} style={{ padding: '8px 16px', borderRadius: '20px', border: '1px solid #e74c3c', background: selectedCat === c.id ? '#e74c3c' : 'white', color: selectedCat === c.id ? 'white' : '#e74c3c', cursor: 'pointer', whiteSpace: 'nowrap', fontSize: '13px', fontWeight: 'bold' }}>{c.name}</button>)}
      </div>
      <div style={{ padding: '10px' }}>
        {products.map(p => (
          <div key={p.id} onClick={() => addToCart(p)} style={{ background: 'white', padding: '15px', marginBottom: '8px', borderRadius: '8px', display: 'flex', justifyContent: 'space-between', cursor: 'pointer', boxShadow: '0 1px 3px rgba(0,0,0,0.1)' }}>
            <div><strong>{p.name}</strong><br/><small style={{ color: '#666' }}>{p.description}</small></div>
            <div style={{ fontWeight: 'bold', color: '#e74c3c', fontSize: '18px' }}>Rs.{p.selling_price}</div>
          </div>
        ))}
      </div>
      <button onClick={() => setShowCart(true)} style={{ position: 'fixed', bottom: '20px', right: '20px', background: '#e74c3c', color: 'white', border: 'none', borderRadius: '50px', padding: '15px 25px', fontSize: '18px', boxShadow: '0 4px 15px rgba(0,0,0,0.3)', cursor: 'pointer' }}>🛒 {cart.length} | Rs.{total}</button>
      {showCart && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'white', zIndex: 20, padding: '20px', overflow: 'auto' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '20px' }}><h2>Your Order</h2><button onClick={() => setShowCart(false)} style={{ background: 'none', border: 'none', fontSize: '24px', cursor: 'pointer' }}>✕</button></div>
          {cart.map((i, idx) => <div key={idx} style={{ padding: '10px', borderBottom: '1px solid #eee', display: 'flex', justifyContent: 'space-between' }}><span>{i.name} x{i.quantity}</span><span>Rs.{i.selling_price * i.quantity}</span></div>)}
          <h2 style={{ marginTop: '20px' }}>Total: Rs.{total}</h2>
          <input placeholder="Your Name" value={name} onChange={e => setName(e.target.value)} style={{ width: '100%', padding: '10px', margin: '5px 0', borderRadius: '6px', border: '1px solid #ddd' }} />
          <input placeholder="Phone Number" value={phone} onChange={e => setPhone(e.target.value)} style={{ width: '100%', padding: '10px', margin: '5px 0', borderRadius: '6px', border: '1px solid #ddd' }} />
          <select value={orderType} onChange={e => setOrderType(e.target.value)} style={{ width: '100%', padding: '10px', margin: '5px 0', borderRadius: '6px', border: '1px solid #ddd' }}>
            <option value="takeaway">Takeaway</option>
            <option value="delivery">Delivery</option>
          </select>
          <button onClick={placeOrder} style={{ width: '100%', padding: '15px', background: '#2ed573', color: 'white', border: 'none', borderRadius: '8px', fontSize: '18px', fontWeight: 'bold', cursor: 'pointer', marginTop: '10px' }}>Place Order ✅</button>
        </div>
      )}
    </div>
  )
}

export default OnlineMenu