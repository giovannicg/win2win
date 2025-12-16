import React, { useState, useEffect } from 'react'
import { db } from '../services/firebase'
import { collection, getDocs, doc, updateDoc } from 'firebase/firestore'
import { CheckCircle, XCircle } from 'lucide-react'

const StoresManagement = () => {
  const [stores, setStores] = useState([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState('all') // all, verified, pending

  useEffect(() => {
    loadStores()
  }, [])

  const loadStores = async () => {
    try {
      const snapshot = await getDocs(collection(db, 'stores'))
      const storesData = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      }))
      setStores(storesData)
      setLoading(false)
    } catch (error) {
      console.error('Error loading stores:', error)
      setLoading(false)
    }
  }

  const handleVerifyStore = async (storeId, verified) => {
    try {
      await updateDoc(doc(db, 'stores', storeId), {
        verified: verified
      })
      loadStores()
    } catch (error) {
      console.error('Error updating store:', error)
    }
  }

  const handleToggleActive = async (storeId, active) => {
    try {
      await updateDoc(doc(db, 'stores', storeId), {
        active: !active
      })
      loadStores()
    } catch (error) {
      console.error('Error updating store:', error)
    }
  }

  const filteredStores = stores.filter(store => {
    if (filter === 'verified') return store.verified
    if (filter === 'pending') return !store.verified
    return true
  })

  if (loading) {
    return <div>Cargando tiendas...</div>
  }

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '30px' }}>
        <h1>Gestión de Tiendas</h1>
        <div>
          <select value={filter} onChange={(e) => setFilter(e.target.value)} style={{ width: 'auto' }}>
            <option value="all">Todas ({stores.length})</option>
            <option value="verified">Verificadas ({stores.filter(s => s.verified).length})</option>
            <option value="pending">Pendientes ({stores.filter(s => !s.verified).length})</option>
          </select>
        </div>
      </div>

      <div className="card">
        {filteredStores.length === 0 ? (
          <p style={{ textAlign: 'center', color: '#6c757d', padding: '40px' }}>
            No hay tiendas {filter === 'verified' ? 'verificadas' : filter === 'pending' ? 'pendientes' : ''}
          </p>
        ) : (
          <table>
            <thead>
              <tr>
                <th>Nombre</th>
                <th>Categoría</th>
                <th>Dirección</th>
                <th>Estado</th>
                <th>Verificada</th>
                <th>Acciones</th>
              </tr>
            </thead>
            <tbody>
              {filteredStores.map(store => (
                <tr key={store.id}>
                  <td>
                    <strong>{store.name}</strong>
                    <br />
                    <small style={{ color: '#6c757d' }}>{store.phone}</small>
                  </td>
                  <td>{store.category}</td>
                  <td style={{ maxWidth: '200px' }}>
                    <small>{store.address}</small>
                  </td>
                  <td>
                    <span className={`status-badge ${store.active ? 'status-active' : 'status-inactive'}`}>
                      {store.active ? 'Activa' : 'Inactiva'}
                    </span>
                  </td>
                  <td>
                    {store.verified ? (
                      <CheckCircle size={20} color="#28a745" />
                    ) : (
                      <XCircle size={20} color="#dc3545" />
                    )}
                  </td>
                  <td>
                    <div style={{ display: 'flex', gap: '8px' }}>
                      {!store.verified && (
                        <button
                          className="btn btn-primary"
                          style={{ padding: '6px 12px', fontSize: '12px' }}
                          onClick={() => handleVerifyStore(store.id, true)}
                        >
                          Verificar
                        </button>
                      )}
                      {store.verified && (
                        <button
                          className="btn btn-danger"
                          style={{ padding: '6px 12px', fontSize: '12px' }}
                          onClick={() => handleVerifyStore(store.id, false)}
                        >
                          Desverificar
                        </button>
                      )}
                      <button
                        className="btn btn-secondary"
                        style={{ padding: '6px 12px', fontSize: '12px' }}
                        onClick={() => handleToggleActive(store.id, store.active)}
                      >
                        {store.active ? 'Desactivar' : 'Activar'}
                      </button>
                    </div>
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

export default StoresManagement

