import { useState, useEffect, useCallback } from 'react'
import axios from 'axios'
import { Toaster, toast } from 'react-hot-toast'
import { Search, ShoppingCart, Trash2, CreditCard, Banknote, Plus, Minus, UserPlus, Users, Pause, Play } from 'lucide-react'
import Dashboard from './Dashboard'
import Inventory from './Inventory'
import SuperAdmin from './SuperAdmin'
import BranchManager from './BranchManager'
import CustomerDisplay from './CustomerDisplay'
import OnlineMenu from './OnlineMenu'
import QRMenu from './QRMenu'
import DeveloperPanel from './DeveloperPanel'
import UserManager from './UserManager'
import AboutPage from './AboutPage'
import './App.css'

const API = 'http://localhost:5000/api'

function App() {
  const [token, setToken] = useState('')
  const [username, setUsername] = useState('admin')
  const [password, setPassword] = useState('admin123')
  const [loggedIn, setLoggedIn] = useState(false)
  const [user, setUser] = useState(null)
  
  const [products, setProducts] = useState([])
  const [searchTerm, setSearchTerm] = useState('')
  const [cart, setCart] = useState([])
  const [showDashboard, setShowDashboard] = useState(false)
  const [showInventory, setShowInventory] = useState(false)
  const [showBranches, setShowBranches] = useState(false)
  const [showUsers, setShowUsers] = useState(false)
  const [showAbout, setShowAbout] = useState(false)

  const [customers, setCustomers] = useState([])
  const [selectedCustomer, setSelectedCustomer] = useState(null)
  const [showCustomerPanel, setShowCustomerPanel] = useState(false)
  const [customerSearch, setCustomerSearch] = useState('')
  const [newCustomer, setNewCustomer] = useState({ firstName: '', lastName: '', phone: '' })

  const [discountType, setDiscountType] = useState('none')
  const [discountValue, setDiscountValue] = useState(0)

  const [showReceipt, setShowReceipt] = useState(false)
  const [lastOrder, setLastOrder] = useState(null)

  const [parkedOrders, setParkedOrders] = useState([])
  const [showParked, setShowParked] = useState(false)

  const [selectedTable, setSelectedTable] = useState(null)
  const [tables, setTables] = useState([])

  const [showKOT, setShowKOT] = useState(false)
  const [kotData, setKotData] = useState(null)

  const [branches, setBranches] = useState([])
  const [selectedBranch, setSelectedBranch] = useState(null)

  const [orderType, setOrderType] = useState('dine-in')

  const isAdmin = user?.role === 'admin'
  const isManager = user?.role === 'manager'
  const canViewReports = isAdmin || isManager
  const canGiveDiscount = isAdmin || isManager

  const updateCustomerDisplay = (cartData, totalAmt, saleData) => {
    localStorage.setItem('customerDisplay', JSON.stringify({
      cart: cartData?.map(item => ({ name: item.name || item.productName, quantity: item.quantity, price: parseFloat(item.selling_price || item.price) || 0 })) || [],
      total: totalAmt || 0,
      businessName: user?.businessName || 'InfiniCore',
      lastSale: saleData || null
    }))
  }

  const shareOnWhatsApp = (data) => {
    let text = `*${user?.businessName || 'InfiniCore'}*\nInvoice: ${data.orderNumber}\nDate: ${data.date}\n`
    if (selectedBranch) text += `Branch: ${selectedBranch.name}\n`
    text += `------------------------------\n`
    data.items.forEach(item => { text += `${item.name} x${item.quantity} = Rs.${(item.selling_price * item.quantity).toFixed(0)}\n` })
    text += `------------------------------\nSubtotal: Rs.${data.subtotal.toFixed(0)}\n`
    if (data.discountAmount > 0) text += `Discount: -Rs.${data.discountAmount.toFixed(0)}\n`
    text += `Tax: Rs.${data.taxAmount.toFixed(0)}\n*TOTAL: Rs.${data.total.toFixed(0)}*\nPayment: ${data.paymentMethod?.toUpperCase()}\nThank You!`
    const encoded = encodeURIComponent(text)
    const phone = selectedCustomer?.phone || ''
    const url = phone ? `https://wa.me/${phone}?text=${encoded}` : `https://wa.me/?text=${encoded}`
    window.open(url, '_blank')
  }

  const handleLogin = async () => {
    try {
      const res = await axios.post(`${API}/auth/login`, { username, password })
      setToken(res.data.token); setUser(res.data.user); setLoggedIn(true)
      localStorage.setItem('token', res.data.token); toast.success('Login successful!')
    } catch (err) { toast.error('Login failed!') }
  }

  const handleLogout = () => {
    setToken(''); setUser(null); setLoggedIn(false); localStorage.removeItem('token'); toast.success('Logged out!')
  }

  const searchProducts = async (term) => {
    if (!term || term.trim() === '') {
      try { const res = await axios.get(`${API}/products`, { headers: { Authorization: `Bearer ${token}` } }); setProducts(res.data.products) }
      catch (err) { if (err.response?.data?.code === 'LICENSE_EXPIRED') { toast.error('License Expired!'); handleLogout(); return } }
      return
    }
    try { const res = await axios.get(`${API}/products/search?q=${term}`, { headers: { Authorization: `Bearer ${token}` } }); setProducts(res.data.products) }
    catch (err) { if (err.response?.data?.code === 'LICENSE_EXPIRED') { toast.error('License Expired!'); handleLogout() } }
  }

  const loadTables = async () => { try { const res = await axios.get(`${API}/tables`, { headers: { Authorization: `Bearer ${token}` } }); setTables(res.data.tables) } catch (err) { console.error(err) } }
  const loadBranches = async () => { try { const res = await axios.get(`${API}/branches`, { headers: { Authorization: `Bearer ${token}` } }); setBranches(res.data.branches); if (res.data.branches.length > 0 && !selectedBranch) setSelectedBranch(res.data.branches[0]) } catch (err) { console.error(err) } }

  const addToCart = (product) => {
    setCart(prev => {
      const existing = prev.find(item => item.id === product.id)
      let newCart = existing ? prev.map(item => item.id === product.id ? { ...item, quantity: item.quantity + 1 } : item) : [...prev, { ...product, quantity: 1 }]
      updateCustomerDisplay(newCart, grandTotal); return newCart
    })
    toast.success(`${product.name} added!`)
  }

  const removeFromCart = (productId) => { setCart(prev => { const nc = prev.filter(item => item.id !== productId); updateCustomerDisplay(nc, grandTotal); return nc }) }
  const updateQuantity = (productId, delta) => { setCart(prev => { const nc = prev.map(item => item.id === productId ? { ...item, quantity: Math.max(0, item.quantity + delta) } : item); updateCustomerDisplay(nc, grandTotal); return nc }) }
  const setQuantity = (productId, q) => { const nq = parseInt(q) || 1; setCart(prev => { const nc = prev.map(item => item.id === productId ? { ...item, quantity: Math.max(1, Math.min(999, nq)) } : item); updateCustomerDisplay(nc, grandTotal); return nc }) }

  const subtotal = cart.reduce((s, i) => s + (i.selling_price * i.quantity), 0)
  let discountAmount = 0
  if (canGiveDiscount && discountType === 'percent') discountAmount = subtotal * (discountValue / 100)
  else if (canGiveDiscount && discountType === 'fixed') discountAmount = parseFloat(discountValue) || 0
  const afterDiscount = subtotal - discountAmount
  const taxAmount = afterDiscount * 0.18
  const grandTotal = afterDiscount + taxAmount

  const handlePrint = (type) => {
    const data = type === 'kot' ? kotData : lastOrder; if (!data) return
    const now = new Date(), time = now.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit', hour12: true })
    let html = `<html><head><style>@page{size:80mm auto;margin:0}body{width:72mm;font-family:monospace;font-size:9px;padding:2mm;margin:0}.c{text-align:center}.b{font-weight:bold}.s{border-top:1px solid #000;margin:3px 0}table{width:100%}td,th{padding:2px 3px;font-size:9px}</style></head><body>`
    if (type === 'kot') {
      html += `<div class="c b">KITCHEN ORDER</div><div class="s"></div>KOT:${data.kotNumber}<br>Table:${data.tableNumber||'N/A'}<br>${data.date}<div class="s"></div><table>`
      if (data.items) data.items.forEach(i => { html += `<tr><td>${(i.name||'').substring(0,20)}</td><td>x${i.quantity||1}</td></tr>` })
      html += `</table><div class="s"></div><div class="c b">ORDER PLEASE!</div>`
    } else {
      html += `<div class="c b">${user?.businessName||'InfiniCore'}</div><div class="c">Shop #12, Main Market</div>`
      if (selectedBranch) html += `<div class="c">Branch: ${selectedBranch.name}</div>`
      html += `<div class="s"></div>Bill:${data.orderNumber}<br>${data.date} ${time}<div class="s"></div><table>`
      if (data.items) data.items.forEach(i => { html += `<tr><td>${(i.name||'').substring(0,14)}</td><td>${i.quantity||1}</td><td>${((i.selling_price||0)*(i.quantity||1)).toFixed(0)}</td></tr>` })
      html += `</table><div class="s"></div>Sub:${(data.subtotal||0).toFixed(0)}<br>`
      if (data.discountAmount>0) html += `Disc:-${(data.discountAmount||0).toFixed(0)}<br>`
      html += `Tax:${(data.taxAmount||0).toFixed(0)}<br><div class="s"></div><div class="b">TOTAL:${(data.total||0).toFixed(0)}</div>`
      html += `<div class="s"></div><div class="c">${(data.paymentMethod||'CASH').toUpperCase()}</div><div class="c">Thank You!</div>`
    }
    html += `<script>setTimeout(function(){window.print();setTimeout(function(){window.close();},500);},300);</script></body></html>`
    const win = window.open('', '_blank', 'width=300,height=400'); win.document.write(html); win.document.close()
  }

  const handleDayEnd = async () => {
    if (!window.confirm('Close day?')) return
    try { const r = await axios.get(`${API}/shift/summary`, { headers: { Authorization: `Bearer ${token}` } }); const d = r.data.summary, pb = r.data.paymentBreakdown; let t = 'DAY END\n========\n'; if (selectedBranch) t += 'Branch: '+selectedBranch.name+'\n'; t += 'Orders: '+d.total_orders+'\nSales: Rs.'+d.total_sales+'\nDisc: Rs.'+d.total_discount+'\nTax: Rs.'+d.total_tax+'\n========\n'; if(pb) pb.forEach(p=>{t+=p.payment_method+': Rs.'+p.total+'\n'}); t += '========\n'+user.fullName+'\n'+new Date().toLocaleString()+'\n'; const w=window.open('','_blank','width=300,height=400'); w.document.write(`<pre>${t}</pre><script>setTimeout(function(){window.print();},500);</script>`); w.document.close(); toast.success('Day End!') } catch (err) { toast.error('Failed!') }
  }

  const processSale = async (method) => {
    if (cart.length === 0) { toast.error('Cart is empty!'); return }
    try {
      const items = cart.map(i => ({ productId: i.id, quantity: i.quantity }))
      const od = { items, paymentMethod: method, amountPaid: grandTotal, discountType: discountType !== 'none' ? discountType : null, discountValue, taxRate: 18, orderType }
      if (selectedCustomer) od.customerId = selectedCustomer.id
      if (selectedBranch) od.branchId = selectedBranch.id
      const res = await axios.post(`${API}/orders`, od, { headers: { Authorization: `Bearer ${token}` } })
      toast.success('Sale completed! 🎉')
      updateCustomerDisplay([], 0, { total: grandTotal.toFixed(0), payment: method, change: 0 })
      if (orderType === 'dine-in' && selectedTable) await axios.put(`${API}/tables/${selectedTable.id}`, { status: 'available', orderId: null }, { headers: { Authorization: `Bearer ${token}` } })
      if (selectedTable) { try { const kr = await axios.post(`${API}/kot`, { orderId: res.data.order?.id, items: cart, tableNumber: selectedTable?.table_number }, { headers: { Authorization: `Bearer ${token}` } }); setKotData({ kotNumber: kr.data.kot?.id?.substring(0,8)||'KOT-001', tableNumber: selectedTable?.table_number, items: cart, date: new Date().toLocaleString() }); setShowKOT(true) } catch (err) {} }
      setLastOrder({ items: cart, subtotal, discountAmount, discountType, discountValue, taxAmount, total: grandTotal, paymentMethod: method, orderNumber: res.data.order?.order_number||'N/A', tableNumber: selectedTable?.table_number, branchName: selectedBranch?.name, orderType, date: new Date().toLocaleString() })
      setShowReceipt(true)
      setCart([]); setDiscountType('none'); setDiscountValue(0); setSelectedCustomer(null); setSelectedTable(null)
      loadTables(); searchProducts(searchTerm)
    } catch (err) { if (err.response?.data?.code === 'LICENSE_EXPIRED') { toast.error('License Expired!'); handleLogout(); return } toast.error(err.response?.data?.error || 'Sale failed!') }
  }

  const parkOrder = async () => { if (!cart.length) return; try { await axios.post(`${API}/park`, { label: `Park ${new Date().toLocaleTimeString()}`, cartData: { items: cart, discountType, discountValue, selectedCustomer, selectedTable } }, { headers: { Authorization: `Bearer ${token}` } }); toast.success('Parked! 📌'); setCart([]); setDiscountType('none'); setDiscountValue(0); setSelectedCustomer(null); updateCustomerDisplay([], 0, null) } catch (err) { toast.error('Failed') } }
  const loadParkedOrders = async () => { try { const r = await axios.get(`${API}/park`, { headers: { Authorization: `Bearer ${token}` } }); setParkedOrders(r.data.orders); setShowParked(true) } catch (err) {} }
  const resumeOrder = async (id) => { try { const r = await axios.get(`${API}/park/${id}/resume`, { headers: { Authorization: `Bearer ${token}` } }); const d = r.data.order; setCart(d.items||[]); if(d.discountType)setDiscountType(d.discountType); if(d.discountValue)setDiscountValue(d.discountValue); if(d.selectedCustomer)setSelectedCustomer(d.selectedCustomer); if(d.selectedTable)setSelectedTable(d.selectedTable); updateCustomerDisplay(d.items||[], grandTotal); setShowParked(false); toast.success('Resumed!') } catch (err) { toast.error('Failed') } }
  const deleteParked = async (id) => { try { await axios.delete(`${API}/park/${id}`, { headers: { Authorization: `Bearer ${token}` } }); loadParkedOrders() } catch (err) {} }
  const searchCustomers = async (t) => { if(!t){setCustomers([]);return}; try { const r = await axios.get(`${API}/customers?search=${t}`, { headers: { Authorization: `Bearer ${token}` } }); setCustomers(r.data.customers) } catch (err) {} }
  const createCustomer = async () => { if(!newCustomer.firstName||!newCustomer.phone){toast.error('Name & Phone required!');return}; try { const r = await axios.post(`${API}/customers`, newCustomer, { headers: { Authorization: `Bearer ${token}` } }); setSelectedCustomer(r.data.customer); setNewCustomer({firstName:'',lastName:'',phone:''}); setShowCustomerPanel(false); toast.success('Customer added!') } catch (err) { toast.error(err.response?.data?.error||'Failed!') } }
  const selectCustomer = (c) => { setSelectedCustomer(c); setCustomerSearch(''); setCustomers([]); toast.success(`Customer: ${c.first_name}`) }

  const handleBarcode = async (e) => { if(e.key==='Enter'){ if(!searchTerm||!searchTerm.trim()){searchProducts('');return}; try{const r=await axios.get(`${API}/products/barcode/${searchTerm}`,{headers:{Authorization:`Bearer ${token}`}});addToCart(r.data.product);setSearchTerm('')}catch(err){searchProducts(searchTerm)} } }

  useEffect(() => { const t = localStorage.getItem('token'); if(t){setToken(t);setLoggedIn(true)} }, [])
  useEffect(() => { if (token && loggedIn) { searchProducts(''); loadTables(); loadBranches() } }, [token, loggedIn])

  const handleKeyDown = useCallback((e) => { if(e.key==='Escape'){setShowReceipt(false);setLastOrder(null);setShowParked(false);setShowKOT(false);setKotData(null)} if(e.ctrlKey&&e.key==='z')setCart(p=>p.slice(0,-1)) }, [])
  useEffect(() => { window.addEventListener('keydown',handleKeyDown); return ()=>window.removeEventListener('keydown',handleKeyDown) }, [handleKeyDown])

  if (username === 'display') return <CustomerDisplay />
  if (username === 'menu') return <OnlineMenu />
  if (username === 'qr') return <QRMenu />
  if (username === 'dev') return <DeveloperPanel />
  if (username === 'superadmin') return <SuperAdmin />

  if (!loggedIn) {
    return (<div className="login-screen"><Toaster position="top-center" /><div className="login-box"><h1>🛒 InfiniCore</h1><input type="text" placeholder="Username" value={username} onChange={e=>setUsername(e.target.value)} /><input type="password" placeholder="Password" value={password} onChange={e=>setPassword(e.target.value)} onKeyDown={e=>e.key==='Enter'&&handleLogin()} /><button onClick={handleLogin}>LOGIN</button></div></div>)
  }

  if (showDashboard) return <Dashboard token={token} onBack={()=>setShowDashboard(false)} />
  if (showInventory) return <Inventory token={token} onBack={()=>setShowInventory(false)} />
  if (showBranches) return <BranchManager token={token} onBack={()=>setShowBranches(false)} />
  if (showUsers) return <UserManager token={token} onBack={()=>setShowUsers(false)} />
  if (showAbout) return <AboutPage onBack={()=>setShowAbout(false)} />

  return (
    <div className="pos-container"><Toaster position="top-center" />
      <header className="pos-header">
        <div className="header-left"><h1>🛒 InfiniCore</h1><span>{user?.businessName||'Store'}</span></div>
        <div className="header-center"><input type="text" placeholder="🔍 Search or Scan Barcode..." value={searchTerm} onChange={e=>{setSearchTerm(e.target.value);searchProducts(e.target.value)}} onKeyDown={handleBarcode} autoFocus className="search-input" /></div>
        <div className="header-right">
          {branches.length>0&&<select value={selectedBranch?.id||''} onChange={e=>{const b=branches.find(br=>br.id===e.target.value);setSelectedBranch(b)}} style={{padding:'6px',borderRadius:'6px',border:'1px solid #667eea',background:'white',fontWeight:'bold',fontSize:'12px'}}>{branches.map(b=><option key={b.id} value={b.id}>{b.name}</option>)}</select>}
          <span style={{background:isAdmin?'#2ed573':isManager?'#1e90ff':'#ffa502',color:'white',padding:'3px 8px',borderRadius:'10px',fontSize:'11px'}}>{user?.role?.toUpperCase()}</span>
          <span>👤 {user?.fullName||username}</span>
          <span className="cart-count">🛒 {cart.length} items</span>
          {isAdmin && <button onClick={()=>setShowUsers(true)} style={{background:'#a55eea',color:'white',border:'none',padding:'8px 14px',borderRadius:'8px',cursor:'pointer',fontWeight:'bold',fontSize:'13px'}}>👥 Users</button>}
          {isAdmin && <button onClick={()=>setShowBranches(true)} style={{background:'#a55eea',color:'white',border:'none',padding:'8px 14px',borderRadius:'8px',cursor:'pointer',fontWeight:'bold',fontSize:'13px'}}>🏢 Branches</button>}
          {isAdmin && <button onClick={()=>setShowInventory(true)} style={{background:'#ffa502',color:'white',border:'none',padding:'8px 14px',borderRadius:'8px',cursor:'pointer',fontWeight:'bold',fontSize:'13px'}}>📦 Stock</button>}
          {canViewReports && <button onClick={()=>setShowDashboard(true)} style={{background:'#1e90ff',color:'white',border:'none',padding:'8px 14px',borderRadius:'8px',cursor:'pointer',fontWeight:'bold',fontSize:'13px'}}>📊 Reports</button>}
          <button onClick={()=>setShowAbout(true)} style={{background:'#ffa502',color:'white',border:'none',padding:'8px 14px',borderRadius:'8px',cursor:'pointer',fontWeight:'bold',fontSize:'13px'}}>ℹ️ About</button>
          <button onClick={handleDayEnd} style={{background:'#2ed573',color:'white',border:'none',padding:'8px 14px',borderRadius:'8px',cursor:'pointer',fontWeight:'bold',fontSize:'13px'}}>🔒 Day End</button>
          <button onClick={handleLogout} style={{background:'#ff4757',color:'white',border:'none',padding:'8px 12px',borderRadius:'8px',cursor:'pointer',fontSize:'12px'}}>🚪 Logout</button>
        </div>
      </header>
      <div className="pos-main">
        <div className="products-panel"><div className="products-grid">{products.map(p=><div key={p.id} className="product-card" onClick={()=>addToCart(p)}><div className="product-name">{p.name}</div><div className="product-price">Rs.{parseFloat(p.selling_price).toFixed(0)}</div><div className="product-stock">Stock: {p.stock_quantity}</div></div>)}</div></div>
        <div className="cart-panel"><h2><ShoppingCart size={20} /> Current Sale</h2>
          {selectedBranch&&<div style={{background:'#e8f5e9',padding:'8px',borderRadius:'6px',marginBottom:'8px',textAlign:'center'}}>🏢 {selectedBranch.name}</div>}
          <div style={{display:'flex',gap:'6px',marginBottom:'10px'}}>
            <button onClick={()=>setOrderType('dine-in')} style={{flex:1,padding:'8px',borderRadius:'6px',border:orderType==='dine-in'?'2px solid #2ed573':'1px solid #ddd',background:orderType==='dine-in'?'#e8f5e9':'white',fontWeight:'bold',cursor:'pointer',fontSize:'11px'}}>🍽️ Dine-In</button>
            <button onClick={()=>setOrderType('takeaway')} style={{flex:1,padding:'8px',borderRadius:'6px',border:orderType==='takeaway'?'2px solid #ffa502':'1px solid #ddd',background:orderType==='takeaway'?'#fff8e1':'white',fontWeight:'bold',cursor:'pointer',fontSize:'11px'}}>🛍️ Takeaway</button>
            <button onClick={()=>setOrderType('delivery')} style={{flex:1,padding:'8px',borderRadius:'6px',border:orderType==='delivery'?'2px solid #1e90ff':'1px solid #ddd',background:orderType==='delivery'?'#e3f2fd':'white',fontWeight:'bold',cursor:'pointer',fontSize:'11px'}}>🛵 Delivery</button>
          </div>
          {orderType==='dine-in'&&<div style={{background:'#e3f2fd',padding:'10px',borderRadius:'8px',marginBottom:'10px'}}><div style={{display:'flex',justifyContent:'space-between',alignItems:'center'}}><h3>🍽️ Table</h3>{selectedTable&&<button onClick={()=>setSelectedTable(null)}>✕</button>}</div>{selectedTable?<div style={{marginTop:'8px',background:'#c8e6c9',padding:'8px',borderRadius:'6px',textAlign:'center'}}><strong>{selectedTable.table_number}</strong></div>:<div style={{display:'grid',gridTemplateColumns:'repeat(5,1fr)',gap:'5px',marginTop:'8px'}}>{tables.map(t=><button key={t.id} onClick={()=>setSelectedTable(t)} style={{padding:'8px',borderRadius:'6px',border:'2px solid #667eea',background:t.status==='available'?'white':'#ffcdd2',cursor:'pointer',fontSize:'11px',fontWeight:'bold',color:t.status==='available'?'#333':'#d32f2f'}}>{t.table_number.replace('Table ','T')}</button>)}</div>}</div>}
          {orderType==='delivery'&&<div style={{background:'#e3f2fd',padding:'10px',borderRadius:'8px',marginBottom:'10px'}}><input placeholder="Address" style={{width:'100%',padding:'8px'}} /><input placeholder="Phone" style={{width:'100%',padding:'8px',marginTop:'5px'}} /></div>}
          <div className="customer-section"><div style={{display:'flex',justifyContent:'space-between'}}><h3><Users size={16}/> Customer</h3><button onClick={()=>setShowCustomerPanel(!showCustomerPanel)}>{showCustomerPanel?'Close':'+ Add'}</button></div>{selectedCustomer?<div style={{background:'#e8f5e9',padding:'8px',borderRadius:'8px',marginTop:'8px'}}><strong>{selectedCustomer.first_name} {selectedCustomer.last_name}</strong><br/>{selectedCustomer.phone}</div>:<p>No customer selected</p>}{showCustomerPanel&&<div style={{marginTop:'10px',padding:'8px',background:'#f9f9f9',borderRadius:'8px'}}><input placeholder="Search..." value={customerSearch} onChange={e=>{setCustomerSearch(e.target.value);searchCustomers(e.target.value)}} style={{width:'100%',padding:'7px',marginBottom:'8px'}} />{customers.map(c=><div key={c.id} onClick={()=>selectCustomer(c)} style={{padding:'7px',cursor:'pointer',borderBottom:'1px solid #eee'}}><strong>{c.first_name} {c.last_name}</strong> — {c.phone}</div>)}<div style={{borderTop:'2px solid #667eea',paddingTop:'8px'}}><small>+ New Customer</small><input placeholder="First Name" value={newCustomer.firstName} onChange={e=>setNewCustomer({...newCustomer,firstName:e.target.value})} style={{width:'100%',padding:'6px',marginTop:'5px'}} /><input placeholder="Last Name" value={newCustomer.lastName} onChange={e=>setNewCustomer({...newCustomer,lastName:e.target.value})} style={{width:'100%',padding:'6px',marginTop:'5px'}} /><input placeholder="Phone" value={newCustomer.phone} onChange={e=>setNewCustomer({...newCustomer,phone:e.target.value})} style={{width:'100%',padding:'6px',marginTop:'5px'}} /><button onClick={createCustomer} style={{width:'100%',marginTop:'8px',padding:'7px',background:'#2ed573',color:'white',border:'none',borderRadius:'6px'}}>Add Customer</button></div></div>}</div>
          <div className="cart-items" style={{marginTop:'10px'}}>{cart.length===0?<p className="empty-cart">Cart is empty</p>:cart.map((item,idx)=><div key={idx} className="cart-item"><div className="cart-item-info"><strong>{item.name}</strong><span>Rs.{parseFloat(item.selling_price).toFixed(0)} x {item.quantity}</span></div><div className="cart-item-actions"><button onClick={()=>updateQuantity(item.id,-1)}><Minus size={14}/></button><input type="number" className="qty-input" value={item.quantity} onChange={e=>setQuantity(item.id,e.target.value)} /><button onClick={()=>updateQuantity(item.id,1)}><Plus size={14}/></button><span className="item-total">Rs.{(item.selling_price*item.quantity).toFixed(0)}</span><button className="remove-btn" onClick={()=>removeFromCart(item.id)}><Trash2 size={14}/></button></div></div>)}</div>
          {cart.length>0&&canGiveDiscount&&<div style={{background:'#fff8e1',padding:'10px',borderRadius:'8px',marginTop:'10px'}}><select value={discountType} onChange={e=>setDiscountType(e.target.value)} style={{padding:'8px',width:'100%',marginBottom:'5px'}}><option value="none">No Discount</option><option value="percent">%</option><option value="fixed">Fixed Rs.</option></select>{discountType!=='none'&&<input type="number" placeholder={discountType==='percent'?'%':'Rs.'} value={discountValue} onChange={e=>setDiscountValue(e.target.value)} style={{width:'100%',padding:'8px'}} />}</div>}
          <div className="totals-section"><div className="total-row"><span>Subtotal</span><span>Rs.{subtotal.toFixed(0)}</span></div>{discountAmount>0&&<div className="total-row" style={{color:'#ff4757'}}><span>Discount</span><span>-Rs.{discountAmount.toFixed(0)}</span></div>}<div className="total-row"><span>Tax</span><span>Rs.{taxAmount.toFixed(0)}</span></div><div className="total-row grand-total"><span>TOTAL</span><span>Rs.{grandTotal.toFixed(0)}</span></div></div>
          <div className="payment-buttons"><button className="btn-cash" onClick={()=>processSale('cash')} disabled={!cart.length}><Banknote size={20}/> CASH</button><button className="btn-card" onClick={()=>processSale('card')} disabled={!cart.length}><CreditCard size={20}/> CARD</button></div>
          <div className="quick-actions"><button onClick={()=>{setCart([]);setDiscountType('none');setDiscountValue(0)}}>Clear</button><button onClick={()=>setCart(p=>p.slice(0,-1))}>Undo</button><button onClick={parkOrder} style={{background:'#ffa502',color:'white',border:'none'}}>📌 Hold</button><button onClick={loadParkedOrders} style={{background:'#a55eea',color:'white',border:'none'}}>📋 Parked</button></div>
        </div>
      </div>
      {showKOT&&kotData&&<div style={{position:'fixed',top:0,left:0,right:0,bottom:0,background:'rgba(0,0,0,0.7)',display:'flex',alignItems:'center',justifyContent:'center',zIndex:1000}}><div style={{background:'#fff9c4',padding:'15px',borderRadius:'8px',width:'320px'}}><div style={{textAlign:'center'}}><h2>KITCHEN ORDER</h2><strong>KOT: {kotData.kotNumber}</strong><br/>Table: {kotData.tableNumber}<br/>{kotData.date}</div><table style={{width:'100%',marginTop:'10px'}}>{kotData.items.map((i,idx)=><tr key={idx}><td>{i.name}</td><td>x{i.quantity}</td></tr>)}</table><div style={{textAlign:'center',marginTop:'10px'}}><strong>ORDER PLEASE!</strong></div><div style={{display:'flex',gap:'8px',marginTop:'10px'}}><button onClick={()=>{setShowKOT(false);setKotData(null)}} style={{flex:1,padding:'10px',background:'#ff6f00',color:'white',border:'none',borderRadius:'4px'}}>Close</button><button onClick={()=>handlePrint('kot')} style={{flex:1,padding:'10px',background:'#d32f2f',color:'white',border:'none',borderRadius:'4px'}}>🖨️ Print</button></div></div></div>}
      {showParked&&<div style={{position:'fixed',top:0,left:0,right:0,bottom:0,background:'rgba(0,0,0,0.7)',display:'flex',alignItems:'center',justifyContent:'center',zIndex:1000}}><div style={{background:'white',padding:'25px',borderRadius:'12px',width:'450px',maxHeight:'70vh',overflow:'auto'}}><div style={{display:'flex',justifyContent:'space-between',marginBottom:'15px'}}><h3>📋 Parked</h3><button onClick={()=>setShowParked(false)}>✕</button></div>{parkedOrders.length===0?<p>No parked orders</p>:parkedOrders.map(po=>{const d=typeof po.order_data==='string'?JSON.parse(po.order_data):po.order_data;return(<div key={po.id} style={{display:'flex',justifyContent:'space-between',padding:'12px',background:'#f9f9f9',borderRadius:'8px',marginBottom:'8px'}}><div><strong>{po.park_label}</strong><br/>{d.items?.length||0} items</div><div style={{display:'flex',gap:'6px'}}><button onClick={()=>resumeOrder(po.id)} style={{background:'#2ed573',color:'white',border:'none',padding:'8px 12px',borderRadius:'6px'}}><Play size={14}/></button><button onClick={()=>deleteParked(po.id)} style={{background:'#ff4757',color:'white',border:'none',padding:'8px 12px',borderRadius:'6px'}}><Trash2 size={14}/></button></div></div>)})}</div></div>}
      {showReceipt&&lastOrder&&<div style={{position:'fixed',top:0,left:0,right:0,bottom:0,background:'rgba(0,0,0,0.7)',display:'flex',alignItems:'center',justifyContent:'center',zIndex:1000}}><div style={{background:'white',padding:'15px',borderRadius:'8px',width:'340px',fontFamily:'monospace'}}><div style={{textAlign:'center',borderBottom:'1px dashed #000',paddingBottom:'8px',marginBottom:'8px'}}><h2>{user?.businessName||'InfiniCore'}</h2><small>{lastOrder.date}</small><br/><strong>Invoice: {lastOrder.orderNumber}</strong>{lastOrder.tableNumber&&<><br/>Table: {lastOrder.tableNumber}</>}{lastOrder.branchName&&<><br/>Branch: {lastOrder.branchName}</>}{lastOrder.orderType&&<><br/>Type: {lastOrder.orderType}</>}</div><table style={{width:'100%'}}><thead><tr><th>Item</th><th>Qty</th><th>Amt</th></tr></thead><tbody>{lastOrder.items.map((i,idx)=><tr key={idx}><td>{i.name}</td><td>x{i.quantity}</td><td>Rs.{(i.selling_price*i.quantity).toFixed(0)}</td></tr>)}</tbody></table><div style={{borderTop:'1px solid #000',marginTop:'8px',paddingTop:'5px'}}>{lastOrder.discountAmount>0&&<div style={{display:'flex',justifyContent:'space-between'}}><span>Discount:</span><span>-Rs.{lastOrder.discountAmount.toFixed(0)}</span></div>}<div style={{display:'flex',justifyContent:'space-between'}}><span>Tax:</span><span>Rs.{lastOrder.taxAmount.toFixed(0)}</span></div><div style={{display:'flex',justifyContent:'space-between',fontWeight:'bold',fontSize:'14px'}}><span>TOTAL:</span><span>Rs.{lastOrder.total.toFixed(0)}</span></div><small>Payment: {lastOrder.paymentMethod?.toUpperCase()}</small></div><div style={{textAlign:'center',marginTop:'10px',borderTop:'1px dashed #000',paddingTop:'8px'}}><small>Thank You!</small></div><div style={{display:'flex',gap:'5px',marginTop:'10px'}}><button onClick={()=>{setShowReceipt(false);setLastOrder(null)}} style={{flex:1,padding:'8px',background:'#667eea',color:'white',border:'none',borderRadius:'4px',fontSize:'11px'}}>Close</button><button onClick={()=>handlePrint('receipt')} style={{flex:1,padding:'8px',background:'#2ed573',color:'white',border:'none',borderRadius:'4px',fontSize:'11px'}}>🖨️</button><button onClick={()=>shareOnWhatsApp(lastOrder)} style={{flex:1,padding:'8px',background:'#25D366',color:'white',border:'none',borderRadius:'4px',fontSize:'11px'}}>📱 WhatsApp</button></div></div></div>}
    </div>
  )
}

export default App