import React, { useState, useEffect } from 'react'
import { db } from '../services/firebase'
import { collection, getDocs } from 'firebase/firestore'
import { User, Store, Shield } from 'lucide-react'

const UsersManagement = () => {
  const [users, setUsers] = useState([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState('all') // all, client, store, admin

  useEffect(() => {
    loadUsers()
  }, [])

  const loadUsers = async () => {
    try {
      const snapshot = await getDocs(collection(db, 'users'))
      const usersData = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      }))
      setUsers(usersData)
      setLoading(false)
    } catch (error) {
      console.error('Error loading users:', error)
      setLoading(false)
    }
  }

  const getRoleIcon = (role) => {
    switch (role) {
      case 'client': return <User size={20} color="#3498db" />
      case 'store': return <Store size={20} color="#00A651" />
      case 'admin': return <Shield size={20} color="#e74c3c" />
      default: return <User size={20} color="#6c757d" />
    }
  }

  const getRoleLabel = (role) => {
    switch (role) {
      case 'client': return 'Cliente'
      case 'store': return 'Restaurante'
      case 'admin': return 'Administrador'
      default: return role
    }
  }

  const filteredUsers = users.filter(user => {
    if (filter === 'all') return true
    return user.role === filter
  })

  const stats = {
    total: users.length,
    clients: users.filter(u => u.role === 'client').length,
    stores: users.filter(u => u.role === 'store').length,
    admins: users.filter(u => u.role === 'admin').length,
  }

  if (loading) {
    return <div>Cargando usuarios...</div>
  }

  return (
    <div>
      <h1 style={{ marginBottom: '30px' }}>Gestión de Usuarios</h1>

      {/* Estadísticas */}
      <div style={{ display: 'flex', gap: '20px', marginBottom: '30px', flexWrap: 'wrap' }}>
        <div className="card" style={{ flex: 1, minWidth: '150px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <User size={24} color="#3498db" />
            <div>
              <p style={{ color: '#6c757d', fontSize: '12px' }}>Clientes</p>
              <h3>{stats.clients}</h3>
            </div>
          </div>
        </div>
        <div className="card" style={{ flex: 1, minWidth: '150px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <Store size={24} color="#00A651" />
            <div>
              <p style={{ color: '#6c757d', fontSize: '12px' }}>Restaurantes</p>
              <h3>{stats.stores}</h3>
            </div>
          </div>
        </div>
        <div className="card" style={{ flex: 1, minWidth: '150px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <Shield size={24} color="#e74c3c" />
            <div>
              <p style={{ color: '#6c757d', fontSize: '12px' }}>Admins</p>
              <h3>{stats.admins}</h3>
            </div>
          </div>
        </div>
      </div>

      {/* Filtros */}
      <div style={{ marginBottom: '20px' }}>
        <select value={filter} onChange={(e) => setFilter(e.target.value)} style={{ width: 'auto' }}>
          <option value="all">Todos ({stats.total})</option>
          <option value="client">Clientes ({stats.clients})</option>
          <option value="store">Restaurantes ({stats.stores})</option>
          <option value="admin">Administradores ({stats.admins})</option>
        </select>
      </div>

      {/* Tabla de usuarios */}
      <div className="card">
        {filteredUsers.length === 0 ? (
          <p style={{ textAlign: 'center', color: '#6c757d', padding: '40px' }}>
            No hay usuarios
          </p>
        ) : (
          <table>
            <thead>
              <tr>
                <th>Nombre</th>
                <th>Email</th>
                <th>Teléfono</th>
                <th>Rol</th>
                <th>Fecha Registro</th>
                <th>Estado</th>
              </tr>
            </thead>
            <tbody>
              {filteredUsers.map(user => (
                <tr key={user.id}>
                  <td>
                    <strong>{user.name}</strong>
                  </td>
                  <td>{user.email}</td>
                  <td>{user.phone || 'N/A'}</td>
                  <td>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                      {getRoleIcon(user.role)}
                      {getRoleLabel(user.role)}
                    </div>
                  </td>
                  <td>
                    <small>
                      {user.createdAt?.toDate ? 
                        user.createdAt.toDate().toLocaleDateString('es-ES') : 
                        'N/A'
                      }
                    </small>
                  </td>
                  <td>
                    <span className={`status-badge ${user.active !== false ? 'status-active' : 'status-inactive'}`}>
                      {user.active !== false ? 'Activo' : 'Inactivo'}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>
    </div>
  )
}

export default UsersManagement

