import { useState, useEffect } from 'react'
import axios from 'axios'
import { ArrowLeft } from 'lucide-react'

const API = 'http://localhost:5000/api'

function AboutPage({ onBack }) {
  const [about, setAbout] = useState(null)

  useEffect(() => {
    axios.get(`${API}/about`).then(r => setAbout(r.data.about))
  }, [])

  if (!about) return <div style={{ padding: '50px', textAlign: 'center' }}>Loading...</div>

  return (
    <div style={{ padding: '20px', background: '#f0f2f5', minHeight: '100vh' }}>
      <button onClick={onBack} style={{ background: '#667eea', color: 'white', border: 'none', padding: '10px 15px', borderRadius: '8px', cursor: 'pointer', display: 'flex', alignItems: 'center', gap: '5px', marginBottom: '20px' }}><ArrowLeft size={18} /> Back</button>
      
      <div style={{ maxWidth: '600px', margin: '0 auto', background: 'white', padding: '30px', borderRadius: '15px', boxShadow: '0 4px 15px rgba(0,0,0,0.1)' }}>
        <h1 style={{ textAlign: 'center', color: '#667eea' }}>🛒 {about.software}</h1>
        <p style={{ textAlign: 'center', color: '#999' }}>Version {about.version}</p>
        
        <div style={{ background: '#f0f2f5', padding: '20px', borderRadius: '10px', margin: '20px 0' }}>
          <h3>👨‍💻 Developer</h3>
          <p><strong>{about.developer}</strong></p>
          <p>📧 {about.email}</p>
          <p>📱 {about.phone}</p>
        </div>

        <div style={{ background: '#e8f5e9', padding: '20px', borderRadius: '10px', margin: '20px 0' }}>
          <h3>💳 Payment Details</h3>
          <p><strong>Bank:</strong> {about.payment.bank}</p>
          <p><strong>Account:</strong> {about.payment.account}</p>
          <p><strong>JazzCash:</strong> {about.payment.jazzcash}</p>
          <p><strong>Easypaisa:</strong> {about.payment.easypaisa}</p>
        </div>

        <div style={{ background: '#e3f2fd', padding: '20px', borderRadius: '10px', margin: '20px 0' }}>
          <h3>✨ Features</h3>
          <ul style={{ lineHeight: '2' }}>
            {about.features.map((f, i) => <li key={i}>{f}</li>)}
          </ul>
        </div>
      </div>
    </div>
  )
}

export default AboutPage