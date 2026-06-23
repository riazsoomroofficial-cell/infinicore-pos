import { useState, useEffect } from 'react'
import axios from 'axios'

const API = 'http://localhost:5000/api'

function SuperAdmin() {
  const [token, setToken] = useState('')
  const [username, setUsername] = useState('superadmin')
  const [password, setPassword] = useState('admin123')
  const [loggedIn, setLoggedIn] = useState(false)
  const [businesses, setBusinesses] = useState([])
  const [dashboard, setDashboard] = useState(null)
  const [backups, setBackups] = useState([])

  const handleLogin = async () => {
    try {
      const res = await axios.post(`${API}/super/login`, { username, password })
      setToken(res.data.token)
      setLoggedIn(true)
      loadData(res.data.token)
    } catch (err) { alert('Login failed!') }
  }

  const loadData = async (tok) => {
    try {
      const t = tok || token
      const [biz, dash, bkp] = await Promise.all([
        axios.get(`${API}/super/businesses`, { headers: { Authorization: `Bearer ${t}` } }),
        axios.get(`${API}/super/dashboard`, { headers: { Authorization: `Bearer ${t}` } }),
        axios.get(`${API}/backup/list`, { headers: { Authorization: `Bearer ${t}` } })
      ])
      setBusinesses(biz.data.businesses || [])
      setDashboard(dash.data)
      setBackups(bkp.data.backups || [])
    } catch (err) { console.error(err) }
  }

  const createLicense = async (businessId) => {
    const plan = prompt('Plan (monthly/yearly):', 'monthly')
    const days = prompt('Duration (days):', '30')
    if (!plan || !days) return
    await axios.post(`${API}/super/license`, { businessId, planType: plan, durationDays: parseInt(days) }, { headers: { Authorization: `Bearer ${token}` } })
    loadData(token)
  }

  const toggleBusiness = async (id) => {
    await axios.put(`${API}/super/business/${id}/toggle`, {}, { headers: { Authorization: `Bearer ${token}` } })
    loadData(token)
  }

  const createBackup = async () => {
    await axios.post(`${API}/backup/create`, {}, { headers: { Authorization: `Bearer ${token}` } })
    loadData(token)
    alert('Backup Created!')
  }

  if (!loggedIn) {
    return (
      <div style={{ padding: '50px', textAlign: 'center', background: '#1a1a2e', minHeight: '100vh', color: 'white' }}>
        <h1>🛡️ SUPER ADMIN</h1>
        <input value={username} onChange={e=>setUsername(e.target.value)} style={{padding:'10px',margin:'10px',width:'250px'}} placeholder="Username"/>
        <input type="password" value={password} onChange={e=>setPassword(e.target.value)} style={{padding:'10px',margin:'10px',width:'250px'}} placeholder="Password"/>
        <br/><button onClick={handleLogin} style={{padding:'15px 40px',background:'#667eea',color:'white',border:'none',borderRadius:'8px',fontSize:'18px',cursor:'pointer'}}>LOGIN</button>
      </div>
    )
  }

  return (
    <div style={{ padding: '20px', background: '#1a1a2e', minHeight: '100vh', color: 'white' }}>
      <h1>🛡️ SUPER ADMIN PANEL</h1>
      {dashboard && (
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: '15px', margin: '20px 0' }}>
          <div style={{ background: '#0f3460', padding: '20px', borderRadius: '10px', textAlign: 'center' }}><h3>Businesses</h3><h2>{dashboard.totalBusinesses}</h2></div>
          <div style={{ background: '#0f3460', padding: '20px', borderRadius: '10px', textAlign: 'center' }}><h3>Active Licenses</h3><h2>{dashboard.activeLicenses}</h2></div>
          <div style={{ background: '#0f3460', padding: '20px', borderRadius: '10px', textAlign: 'center' }}><h3>Expired</h3><h2>{dashboard.expiredLicenses}</h2></div>
          <div style={{ background: '#0f3460', padding: '20px', borderRadius: '10px', textAlign: 'center' }}><h3>Backups</h3><h2>{backups.length}</h2></div>
        </div>
      )}
      
      {/* Backup Section */}
      <div style={{ background: '#0f3460', padding: '15px', borderRadius: '10px', marginBottom: '20px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <h3>💾 Database Backups ({backups.length})</h3>
        <button onClick={createBackup} style={{ padding: '10px 20px', background: '#2ed573', color: 'white', border: 'none', borderRadius: '6px', cursor: 'pointer', fontWeight: 'bold' }}>+ Create Backup</button>
      </div>
      
      {backups.length > 0 && (
        <div style={{ background: '#16213e', padding: '10px', borderRadius: '10px', marginBottom: '20px', maxHeight: '200px', overflow: 'auto' }}>
          {backups.map((b, i) => (
            <div key={i} style={{ padding: '8px', borderBottom: '1px solid #333', fontSize: '13px' }}>💾 {b}</div>
          ))}
        </div>
      )}

      <h2>All Businesses</h2>
      <table style={{ width: '100%', borderCollapse: 'collapse', background: '#16213e', borderRadius: '10px' }}>
        <thead><tr style={{ background: '#0f3460' }}><th style={{ padding: '12px', textAlign: 'left' }}>Business</th><th style={{ padding: '12px', textAlign: 'left' }}>License</th><th style={{ padding: '12px', textAlign: 'left' }}>Plan</th><th style={{ padding: '12px', textAlign: 'left' }}>Expiry</th><th style={{ padding: '12px', textAlign: 'left' }}>Status</th><th style={{ padding: '12px', textAlign: 'left' }}>Actions</th></tr></thead>
        <tbody>
          {businesses.length === 0 ? (
            <tr><td colSpan="6" style={{ padding: '20px', textAlign: 'center' }}>No businesses</td></tr>
          ) : (
            businesses.map(b => (
              <tr key={b.id} style={{ borderBottom: '1px solid #333' }}>
                <td style={{ padding: '10px' }}>{b.name}</td>
                <td style={{ padding: '10px', fontSize: '11px' }}>{b.license_key || '-'}</td>
                <td style={{ padding: '10px' }}>{b.plan_type || '-'}</td>
                <td style={{ padding: '10px' }}>{b.end_date ? new Date(b.end_date).toLocaleDateString() : '-'}</td>
                <td style={{ padding: '10px' }}><span style={{ color: b.is_active ? '#2ed573' : '#ff4757', fontWeight: 'bold' }}>{b.is_active ? 'Active' : 'Inactive'}</span></td>
                <td style={{ padding: '10px' }}>
                  <button onClick={() => createLicense(b.id)} style={{ padding: '6px 12px', margin: '2px', background: '#667eea', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer', fontSize: '11px' }}>🔑 License</button>
                  <button onClick={() => toggleBusiness(b.id)} style={{ padding: '6px 12px', margin: '2px', background: b.is_active ? '#ff4757' : '#2ed573', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer', fontSize: '11px' }}>{b.is_active ? 'Deactivate' : 'Activate'}</button>
                </td>
              </tr>
            ))
          )}
        </tbody>
      </table>
    </div>
  )
}

export default SuperAdmin