import { useState, useEffect } from 'react'
import axios from 'axios'
import { ArrowLeft, UserPlus } from 'lucide-react'

const API = 'http://localhost:5000/api'

function UserManager({ token, onBack }) {
  const [users, setUsers] = useState([])
  const [form, setForm] = useState({ username: '', password: '', fullName: '', role: 'cashier', email: '' })

  const loadUsers = async () => {
    const res = await axios.get(`${API}/users`, { headers: { Authorization: `Bearer ${token}` } })
    setUsers(res.data.users)
  }

  useEffect(() => { loadUsers() }, [])

  const createUser = async () => {
    await axios.post(`${API}/users`, form, { headers: { Authorization: `Bearer ${token}` } })
    setForm({ username: '', password: '', fullName: '', role: 'cashier', email: '' })
    loadUsers()
  }

  const toggleUser = async (id) => {
    await axios.put(`${API}/users/${id}/toggle`, {}, { headers: { Authorization: `Bearer ${token}` } })
    loadUsers()
  }

  return (
    <div style={{ padding: '20px', background: '#f0f2f5', minHeight: '100vh' }}>
      <button onClick={onBack} style={{ background: '#667eea', color: 'white', border: 'none', padding: '10px 15px', borderRadius: '8px', cursor: 'pointer', display: 'flex', alignItems: 'center', gap: '5px', marginBottom: '20px' }}><ArrowLeft size={18} /> Back</button>
      <h1>👥 User Management</h1>

      <div style={{ background: 'white', padding: '20px', borderRadius: '12px', margin: '20px 0', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '10px' }}>
        <input placeholder="Username" value={form.username} onChange={e => setForm({...form, username: e.target.value})} style={{ padding: '10px', borderRadius: '6px', border: '1px solid #ddd' }} />
        <input placeholder="Password" type="password" value={form.password} onChange={e => setForm({...form, password: e.target.value})} style={{ padding: '10px', borderRadius: '6px', border: '1px solid #ddd' }} />
        <input placeholder="Full Name" value={form.fullName} onChange={e => setForm({...form, fullName: e.target.value})} style={{ padding: '10px', borderRadius: '6px', border: '1px solid #ddd' }} />
        <select value={form.role} onChange={e => setForm({...form, role: e.target.value})} style={{ padding: '10px', borderRadius: '6px', border: '1px solid #ddd' }}>
          <option value="cashier">Cashier</option>
          <option value="manager">Manager</option>
          <option value="accountant">Accountant</option>
          <option value="storekeeper">Store Keeper</option>
        </select>
        <button onClick={createUser} style={{ padding: '10px', background: '#2ed573', color: 'white', border: 'none', borderRadius: '6px', cursor: 'pointer', fontWeight: 'bold' }}><UserPlus size={16} /> Create User</button>
      </div>

      <table style={{ width: '100%', background: 'white', borderRadius: '12px', borderCollapse: 'collapse' }}>
        <thead><tr style={{ background: '#667eea', color: 'white' }}><th style={{ padding: '12px', textAlign: 'left' }}>User</th><th style={{ padding: '12px' }}>Role</th><th style={{ padding: '12px' }}>Status</th><th style={{ padding: '12px' }}>Last Login</th><th style={{ padding: '12px' }}>Actions</th></tr></thead>
        <tbody>
          {users.map(u => (
            <tr key={u.id} style={{ borderBottom: '1px solid #eee' }}>
              <td style={{ padding: '10px' }}><strong>{u.full_name}</strong><br/><small>{u.username}</small></td>
              <td style={{ padding: '10px' }}><span style={{ background: '#667eea', color: 'white', padding: '3px 10px', borderRadius: '10px', fontSize: '12px' }}>{u.role}</span></td>
              <td style={{ padding: '10px' }}><span style={{ color: u.is_active ? '#2ed573' : '#ff4757' }}>{u.is_active ? 'Active' : 'Inactive'}</span></td>
              <td style={{ padding: '10px', fontSize: '12px' }}>{u.last_login ? new Date(u.last_login).toLocaleString() : 'Never'}</td>
              <td style={{ padding: '10px' }}>
                <button onClick={() => toggleUser(u.id)} style={{ padding: '5px 12px', background: u.is_active ? '#ff4757' : '#2ed573', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer', fontSize: '11px' }}>{u.is_active ? 'Deactivate' : 'Activate'}</button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

export default UserManager