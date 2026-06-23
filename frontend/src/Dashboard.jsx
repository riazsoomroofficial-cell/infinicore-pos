import { useState, useEffect } from 'react'
import axios from 'axios'
import { ArrowLeft, TrendingUp, Package, Users, AlertTriangle, DollarSign } from 'lucide-react'

const API = 'http://localhost:5000/api'

function Dashboard({ token, onBack }) {
  const [dashboard, setDashboard] = useState(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    loadDashboard()
  }, [])

  const loadDashboard = async () => {
    try {
      const res = await axios.get(`${API}/reports/dashboard`, {
        headers: { Authorization: `Bearer ${token}` }
      })
      setDashboard(res.data.dashboard)
    } catch (err) {
      console.error(err)
    } finally {
      setLoading(false)
    }
  }

  if (loading) return <div style={{ padding: '40px', textAlign: 'center', color: '#667eea', fontSize: '18px' }}>Loading Dashboard...</div>

  if (!dashboard) return <div style={{ padding: '40px', textAlign: 'center', color: '#999' }}>No data available</div>

  const { todaySales, paymentBreakdown, lowStockCount, totalProducts, totalCustomers, topProducts } = dashboard

  return (
    <div style={{ padding: '20px', background: '#f0f2f5', minHeight: '100vh' }}>
      {/* Header */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '15px', marginBottom: '25px' }}>
        <button onClick={onBack} style={{ background: '#667eea', color: 'white', border: 'none', padding: '10px 15px', borderRadius: '8px', cursor: 'pointer', display: 'flex', alignItems: 'center', gap: '5px' }}>
          <ArrowLeft size={18} /> Back to POS
        </button>
        <h1 style={{ color: '#333', fontSize: '24px' }}>📊 Dashboard</h1>
      </div>

      {/* Stats Cards */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '15px', marginBottom: '25px' }}>
        <StatCard icon={<DollarSign size={24} />} title="Today's Sales" value={`Rs.${parseFloat(todaySales?.total_sales || 0).toFixed(0)}`} color="#2ed573" />
        <StatCard icon={<TrendingUp size={24} />} title="Total Orders" value={todaySales?.total_orders || 0} color="#1e90ff" />
        <StatCard icon={<Package size={24} />} title="Total Products" value={totalProducts || 0} color="#ffa502" />
        <StatCard icon={<Users size={24} />} title="Total Customers" value={totalCustomers || 0} color="#a55eea" />
        <StatCard icon={<AlertTriangle size={24} />} title="Low Stock Items" value={lowStockCount || 0} color="#ff4757" />
        <StatCard icon={<DollarSign size={24} />} title="Avg Order Value" value={`Rs.${parseFloat(todaySales?.avg_order_value || 0).toFixed(0)}`} color="#2ed573" />
      </div>

      {/* Two Columns */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '20px' }}>
        
        {/* Payment Breakdown */}
        <div style={{ background: 'white', padding: '20px', borderRadius: '12px', boxShadow: '0 2px 10px rgba(0,0,0,0.05)' }}>
          <h3 style={{ marginBottom: '15px', color: '#333' }}>💳 Payment Methods</h3>
          {paymentBreakdown && paymentBreakdown.length > 0 ? (
            paymentBreakdown.map((p, i) => (
              <div key={i} style={{ display: 'flex', justifyContent: 'space-between', padding: '10px 0', borderBottom: '1px solid #f0f0f0' }}>
                <span style={{ textTransform: 'capitalize', fontWeight: 'bold' }}>{p.payment_method}</span>
                <span style={{ color: '#667eea' }}>Rs.{parseFloat(p.total).toFixed(0)} ({p.count} orders)</span>
              </div>
            ))
          ) : (
            <p style={{ color: '#999' }}>No payments today</p>
          )}
        </div>

        {/* Top Products */}
        <div style={{ background: 'white', padding: '20px', borderRadius: '12px', boxShadow: '0 2px 10px rgba(0,0,0,0.05)' }}>
          <h3 style={{ marginBottom: '15px', color: '#333' }}>🔥 Top Selling Products</h3>
          {topProducts && topProducts.length > 0 ? (
            topProducts.map((p, i) => (
              <div key={i} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '10px 0', borderBottom: '1px solid #f0f0f0' }}>
                <div>
                  <span style={{ background: '#667eea', color: 'white', borderRadius: '50%', width: '24px', height: '24px', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', marginRight: '10px', fontSize: '12px' }}>{i + 1}</span>
                  <strong>{p.product_name}</strong>
                </div>
                <div style={{ textAlign: 'right' }}>
                  <div style={{ fontWeight: 'bold', color: '#2ed573' }}>Rs.{parseFloat(p.total_sales).toFixed(0)}</div>
                  <small style={{ color: '#999' }}>Qty: {p.total_qty}</small>
                </div>
              </div>
            ))
          ) : (
            <p style={{ color: '#999' }}>No sales today</p>
          )}
        </div>
      </div>
    </div>
  )
}

// Stat Card Component
function StatCard({ icon, title, value, color }) {
  return (
    <div style={{ background: 'white', padding: '20px', borderRadius: '12px', boxShadow: '0 2px 10px rgba(0,0,0,0.05)', display: 'flex', alignItems: 'center', gap: '15px' }}>
      <div style={{ background: color + '20', color: color, padding: '12px', borderRadius: '10px', display: 'flex' }}>
        {icon}
      </div>
      <div>
        <p style={{ color: '#999', fontSize: '13px', margin: '0' }}>{title}</p>
        <h2 style={{ color: '#333', margin: '5px 0 0 0', fontSize: '22px' }}>{value}</h2>
      </div>
    </div>
  )
}

export default Dashboard