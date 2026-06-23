import { useState, useEffect } from 'react'
import axios from 'axios'

const API = 'http://localhost:5000/api'

function DeveloperPanel() {
  const [token, setToken] = useState('')
  const [username, setUsername] = useState('developer')
  const [password, setPassword] = useState('dev123')
  const [loggedIn, setLoggedIn] = useState(false)
  const [businesses, setBusinesses] = useState([])
  const [plans, setPlans] = useState([])
  const [stats, setStats] = useState(null)
  const [tab, setTab] = useState('businesses')

  const handleLogin = async () => {
    try {
      const res = await axios.post(`${API}/developer/login`, { username, password })
      setToken(res.data.token); setLoggedIn(true); loadAll(res.data.token)
    } catch (err) { alert('Login failed!') }
  }

  const loadAll = async (tok) => {
    const t = tok || token
    const [biz, pl, st] = await Promise.all([
      axios.get(`${API}/developer/businesses`, { headers: { Authorization: `Bearer ${t}` } }),
      axios.get(`${API}/developer/plans`, { headers: { Authorization: `Bearer ${t}` } }),
      axios.get(`${API}/developer/database-stats`, { headers: { Authorization: `Bearer ${t}` } })
    ])
    setBusinesses(biz.data.businesses)
    setPlans(pl.data.plans)
    setStats(st.data.stats)
  }

  const updatePlan = async (businessId, planId) => {
    await axios.put(`${API}/developer/business/plan`, { businessId, planId }, { headers: { Authorization: `Bearer ${token}` } })
    loadAll()
  }

  const loginAsBusiness = async (businessId) => {
    const res = await axios.post(`${API}/developer/login-as-business`, { businessId }, { headers: { Authorization: `Bearer ${token}` } })
    localStorage.setItem('token', res.data.token)
    window.location.reload()
  }

  if (!loggedIn) {
    return (
      <div style={{ padding: '50px', textAlign: 'center', background: '#0a0a0a', minHeight: '100vh', color: 'white' }}>
        <h1>🛡️ DEVELOPER MASTER</h1>
        <input value={username} onChange={e=>setUsername(e.target.value)} style={{padding:'10px',margin:'10px',width:'250px',background:'#222',color:'white',border:'1px solid #444'}} placeholder="Username"/>
        <input type="password" value={password} onChange={e=>setPassword(e.target.value)} style={{padding:'10px',margin:'10px',width:'250px',background:'#222',color:'white',border:'1px solid #444'}} placeholder="Password"/>
        <br/><button onClick={handleLogin} style={{padding:'15px 40px',background:'#e74c3c',color:'white',border:'none',borderRadius:'8px',fontSize:'18px',cursor:'pointer',marginTop:'20px'}}>LOGIN</button>
      </div>
    )
  }

  return (
    <div style={{ padding: '20px', background: '#0a0a0a', minHeight: '100vh', color: 'white' }}>
      <h1 style={{ color: '#e74c3c' }}>🛡️ DEVELOPER MASTER PANEL</h1>
      {stats && (
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(5,1fr)', gap: '10px', margin: '20px 0' }}>
          <StatCard label="Businesses" value={stats.businesses} color="#e74c3c" />
          <StatCard label="Users" value={stats.users} color="#3498db" />
          <StatCard label="Orders" value={stats.orders} color="#2ecc71" />
          <StatCard label="Products" value={stats.products} color="#f39c12" />
          <StatCard label="DB Size" value={`${stats.dbSizeMB} MB`} color="#9b59b6" />
        </div>
      )}
      <div style={{ display: 'flex', gap: '10px', marginBottom: '20px' }}>
        {['businesses','plans'].map(t => (
          <button key={t} onClick={()=>setTab(t)} style={{ padding: '10px 20px', background: tab===t?'#e74c3c':'#222', color: 'white', border: 'none', borderRadius: '6px', cursor: 'pointer', textTransform: 'uppercase' }}>{t}</button>
        ))}
      </div>
      {tab === 'businesses' && (
        <table style={{ width: '100%', borderCollapse: 'collapse' }}>
          <thead><tr style={{ background: '#222' }}><th style={{ padding: '12px', textAlign: 'left', color: '#e74c3c' }}>Business</th><th style={{ padding: '12px', textAlign: 'left', color: '#e74c3c' }}>Plan</th><th style={{ padding: '12px', textAlign: 'left', color: '#e74c3c' }}>License</th><th style={{ padding: '12px', textAlign: 'left', color: '#e74c3c' }}>Status</th><th style={{ padding: '12px', textAlign: 'left', color: '#e74c3c' }}>Actions</th></tr></thead>
          <tbody>
            {businesses.map(b => (
              <tr key={b.id} style={{ borderBottom: '1px solid #333' }}>
                <td style={{ padding: '10px' }}>{b.name}</td>
                <td style={{ padding: '10px' }}><select value={b.plan_id || ''} onChange={e=>updatePlan(b.id, e.target.value)} style={{ background: '#222', color: 'white', padding: '5px', border: '1px solid #444', borderRadius: '4px' }}><option value="">No Plan</option>{plans.map(p => <option key={p.id} value={p.id}>{p.name}</option>)}</select></td>
                <td style={{ padding: '10px', fontSize: '11px' }}>{b.license_key || 'N/A'} {b.license_expiry ? `(${new Date(b.license_expiry).toLocaleDateString()})` : ''}</td>
                <td style={{ padding: '10px' }}><span style={{ color: b.is_active ? '#2ecc71' : '#e74c3c' }}>{b.is_active ? 'Active' : 'Inactive'}</span></td>
                <td style={{ padding: '10px' }}><button onClick={()=>loginAsBusiness(b.id)} style={{ padding: '5px 10px', background: '#3498db', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer', fontSize: '11px' }}>🔑 Login As</button></td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
      {tab === 'plans' && (
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: '20px' }}>
          {plans.map(p => (
            <div key={p.id} style={{ background: '#111', padding: '20px', borderRadius: '12px', border: '1px solid #333' }}>
              <h3>{p.name}</h3>
              <p>Branches: {p.max_branches === 999 ? 'Unlimited' : p.max_branches}</p>
              <p>Users: {p.max_users === 999 ? 'Unlimited' : p.max_users}</p>
              <p>Products: {p.max_products === 99999 ? 'Unlimited' : p.max_products}</p>
              <p>API: {p.has_api_access ? '✅' : '❌'}</p>
              <p>AI: {p.has_ai_reports ? '✅' : '❌'}</p>
              <p>WhatsApp: {p.has_whatsapp ? '✅' : '❌'}</p>
              <h4>Rs.{p.price_monthly}/mo | Rs.{p.price_yearly}/yr</h4>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

function StatCard({ label, value, color }) {
  return <div style={{ background: '#111', padding: '15px', borderRadius: '8px', textAlign: 'center', border: `2px solid ${color}` }}>
    <h3 style={{ color }}>{value}</h3>
    <small>{label}</small>
  </div>
}

export default DeveloperPanel