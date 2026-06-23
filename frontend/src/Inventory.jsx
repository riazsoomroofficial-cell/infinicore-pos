import { useState, useEffect } from 'react'
import axios from 'axios'
import { ArrowLeft, Plus, Minus, Package } from 'lucide-react'

const API = 'http://localhost:5000/api'

function Inventory({ token, onBack }) {
  const [products, setProducts] = useState([])
  const [searchTerm, setSearchTerm] = useState('')
  const [selectedProduct, setSelectedProduct] = useState(null)
  const [quantity, setQuantity] = useState(1)
  const [mode, setMode] = useState('add') // add, remove, adjust
  const [notes, setNotes] = useState('')

  const searchProducts = async (term) => {
    if (!term) { setProducts([]); return }
    const res = await axios.get(`${API}/products/search?q=${term}`, { headers: { Authorization: `Bearer ${token}` } })
    setProducts(res.data.products)
  }

  const handleStockAction = async () => {
    if (!selectedProduct || quantity <= 0) return
    try {
      if (mode === 'add') {
        await axios.post(`${API}/inventory/add`, { productId: selectedProduct.id, quantity, notes }, { headers: { Authorization: `Bearer ${token}` } })
      } else if (mode === 'remove') {
        await axios.post(`${API}/inventory/remove`, { productId: selectedProduct.id, quantity, notes, type: 'stock_out' }, { headers: { Authorization: `Bearer ${token}` } })
      } else {
        await axios.post(`${API}/inventory/adjust`, { productId: selectedProduct.id, newQuantity: quantity, notes }, { headers: { Authorization: `Bearer ${token}` } })
      }
      alert('Stock updated!')
      setSelectedProduct(null)
      setQuantity(1)
      setNotes('')
    } catch (err) {
      alert(err.response?.data?.error || 'Failed!')
    }
  }

  return (
    <div style={{ padding: '20px', background: '#f0f2f5', minHeight: '100vh' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: '15px', marginBottom: '20px' }}>
        <button onClick={onBack} style={{ background: '#667eea', color: 'white', border: 'none', padding: '10px 15px', borderRadius: '8px', cursor: 'pointer', display: 'flex', alignItems: 'center', gap: '5px' }}><ArrowLeft size={18} /> Back</button>
        <h1>📦 Inventory Management</h1>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '20px' }}>
        <div style={{ background: 'white', padding: '20px', borderRadius: '12px' }}>
          <h3>Search Product</h3>
          <input type="text" placeholder="Search product..." value={searchTerm} onChange={(e) => { setSearchTerm(e.target.value); searchProducts(e.target.value) }} style={{ width: '100%', padding: '10px', borderRadius: '8px', border: '1px solid #ddd', marginBottom: '10px' }} />
          {products.map(p => (
            <div key={p.id} onClick={() => setSelectedProduct(p)} style={{ padding: '10px', cursor: 'pointer', background: selectedProduct?.id === p.id ? '#e3f2fd' : '#f9f9f9', borderRadius: '6px', marginBottom: '5px', border: selectedProduct?.id === p.id ? '2px solid #667eea' : '1px solid #eee' }}>
              <strong>{p.name}</strong> — Stock: <span style={{ color: p.stock_quantity <= p.low_stock_alert ? '#ff4757' : '#2ed573', fontWeight: 'bold' }}>{p.stock_quantity}</span>
            </div>
          ))}
        </div>

        {selectedProduct && (
          <div style={{ background: 'white', padding: '20px', borderRadius: '12px' }}>
            <h3>Update: {selectedProduct.name}</h3>
            <p>Current Stock: <strong>{selectedProduct.stock_quantity}</strong></p>
            
            <div style={{ display: 'flex', gap: '10px', margin: '15px 0' }}>
              <button onClick={() => setMode('add')} style={{ flex: 1, padding: '10px', background: mode === 'add' ? '#2ed573' : '#f0f0f0', color: mode === 'add' ? 'white' : '#333', border: 'none', borderRadius: '6px', cursor: 'pointer', fontWeight: 'bold' }}><Plus size={16} /> Add</button>
              <button onClick={() => setMode('remove')} style={{ flex: 1, padding: '10px', background: mode === 'remove' ? '#ff4757' : '#f0f0f0', color: mode === 'remove' ? 'white' : '#333', border: 'none', borderRadius: '6px', cursor: 'pointer', fontWeight: 'bold' }}><Minus size={16} /> Remove</button>
              <button onClick={() => setMode('adjust')} style={{ flex: 1, padding: '10px', background: mode === 'adjust' ? '#1e90ff' : '#f0f0f0', color: mode === 'adjust' ? 'white' : '#333', border: 'none', borderRadius: '6px', cursor: 'pointer', fontWeight: 'bold' }}><Package size={16} /> Adjust</button>
            </div>

            <input type="number" placeholder={mode === 'adjust' ? 'New Quantity' : 'Quantity'} value={quantity} onChange={(e) => setQuantity(parseInt(e.target.value) || 0)} style={{ width: '100%', padding: '10px', borderRadius: '8px', border: '1px solid #ddd', marginBottom: '10px', fontSize: '16px' }} min="1" />
            <input type="text" placeholder="Notes (optional)" value={notes} onChange={(e) => setNotes(e.target.value)} style={{ width: '100%', padding: '10px', borderRadius: '8px', border: '1px solid #ddd', marginBottom: '10px' }} />
            <button onClick={handleStockAction} style={{ width: '100%', padding: '12px', background: '#667eea', color: 'white', border: 'none', borderRadius: '8px', cursor: 'pointer', fontWeight: 'bold', fontSize: '16px' }}>Update Stock</button>
          </div>
        )}
      </div>
    </div>
  )
}

export default Inventory