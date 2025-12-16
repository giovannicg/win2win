import React from 'react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
import { signOut } from 'firebase/auth'
import { auth } from '../services/firebase'
import { 
  LayoutDashboard, 
  Store, 
  Receipt, 
  Users, 
  LogOut 
} from 'lucide-react'

const Layout = ({ children, user }) => {
  const location = useLocation()
  const navigate = useNavigate()

  const handleLogout = async () => {
    try {
      await signOut(auth)
      navigate('/login')
    } catch (error) {
      console.error('Error signing out:', error)
    }
  }

  const menuItems = [
    { path: '/', label: 'Dashboard', icon: LayoutDashboard },
    { path: '/stores', label: 'Tiendas', icon: Store },
    { path: '/transactions', label: 'Transacciones', icon: Receipt },
    { path: '/users', label: 'Usuarios', icon: Users },
  ]

  return (
    <div style={{ display: 'flex', minHeight: '100vh' }}>
      {/* Sidebar */}
      <div style={{ 
        width: '250px', 
        background: '#2c3e50', 
        color: 'white',
        padding: '20px',
        display: 'flex',
        flexDirection: 'column'
      }}>
        <div style={{ marginBottom: '40px' }}>
          <h2 style={{ margin: 0, fontSize: '24px' }}>Win2Win Admin</h2>
          <p style={{ margin: '5px 0 0 0', fontSize: '12px', opacity: 0.7 }}>
            {user?.email}
          </p>
        </div>

        <nav style={{ flex: 1 }}>
          {menuItems.map((item) => {
            const Icon = item.icon
            const isActive = location.pathname === item.path
            return (
              <Link
                key={item.path}
                to={item.path}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  padding: '12px 16px',
                  marginBottom: '8px',
                  borderRadius: '6px',
                  textDecoration: 'none',
                  color: 'white',
                  backgroundColor: isActive ? '#00A651' : 'transparent',
                  transition: 'background-color 0.2s'
                }}
              >
                <Icon size={20} style={{ marginRight: '12px' }} />
                {item.label}
              </Link>
            )
          })}
        </nav>

        <button
          onClick={handleLogout}
          style={{
            display: 'flex',
            alignItems: 'center',
            padding: '12px 16px',
            border: 'none',
            borderRadius: '6px',
            background: '#e74c3c',
            color: 'white',
            cursor: 'pointer',
            fontSize: '14px',
            fontWeight: '600'
          }}
        >
          <LogOut size={20} style={{ marginRight: '12px' }} />
          Cerrar Sesión
        </button>
      </div>

      {/* Main Content */}
      <div style={{ flex: 1, padding: '20px', overflowY: 'auto' }}>
        {children}
      </div>
    </div>
  )
}

export default Layout

