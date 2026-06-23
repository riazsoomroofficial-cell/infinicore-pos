import { useState, useEffect } from 'react'
import axios from 'axios'
import { ArrowLeft, Plus, Trash2 } from 'lucide-react'

const API = 'http://localhost:5000/api'

function BranchManager({ token, onBack }) {
  const [branches, setBranches] = useState([])
  const [name, setName] = useState('')
  const [address, setAddress] = useState('')
  const [phone, setPhone] = useState('')

  const loadBranches = async () => {
    const res = await axios.get(`${API}/branches`, { headers: { Authorization: `Bearer ${token}` } })
    setBranches(res.data.branches)
  }

  useEffect(() => { loadBranches() }, [])

  const addBranch = async () => {
    if (!name) return alert('Name required!')
    await axios.post(`${API}/branches`, { name, address, phone }, { headers: { Authorization: `Bearer ${token}` } })
    setName(''); setAddress(''); setPhone('')
    loadBranches()
  }

  return (
    <div style={{ padding: '20px', background: '#f0f2f5', minHeight: '100vh' }}>
      <button onClick={onBack} style={{ background: '#667eea', color: 'white', border: 'none', padding: '10px 15px', borderRadius: '8px', cursor: 'pointer' }}><ArrowLeft size={18} /> Back</button>
      <h1>🏢 Branch Management</h1>
      
      <div style={{ background: 'white', padding: '20px', borderRadius: '12px', margin: '20px 0', display: 'flex', gap: '10px' }}>
        <input placeholder="Branch Name" value={name} onChange={e => setName(e.target.value)} style={{ flex: 1, padding: '10px', borderRadius: '6px', border: '1px solid #ddd' }} />
        <input placeholder="Address" value={address} onChange={e => setAddress(e.target.value)} style={{ flex: 1, padding: '10px', borderRadius: '6px', border: '1px solid #ddd' }} />
        <input placeholder="Phone" value={phone} onChange={e => setPhone(e.target.value)} style={{ width: '150px', padding: '10px', borderRadius: '6px', border: '1px solid #ddd' }} />
        <button onClick={addBranch} style={{ background: '#2ed573', color: 'white', border: 'none', padding: '10px 20px', borderRadius: '6px', cursor: 'pointer', fontWeight: 'bold' }}><Plus size={16} /> Add</button>
      </div>

      <table style={{ width: '100%', background: 'white', borderRadius: '12px', borderCollapse: 'collapse' }}>
        <thead><tr style={{ background: '#667eea', color: 'white' }}><th style={{ padding: '12px' }}>Name</th><th style={{ padding: '12px' }}>Address</th><th style={{ padding: '12px' }}>Phone</th></tr></thead>
        <tbody>
          {branches.map(b => (
            <tr key={b.id} style={{ borderBottom: '1px solid #eee' }}>
              <td style={{ padding: '10px', fontWeight: 'bold' }}>{b.name}</td>
              <td style={{ padding: '10px' }}>{b.address || '-'}</td>
              <td style={{ padding: '10px' }}>{b.phone || '-'}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

export default BranchManager