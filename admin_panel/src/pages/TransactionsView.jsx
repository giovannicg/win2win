import React, { useState, useEffect } from 'react'
import { db } from '../services/firebase'
import { collection, getDocs, query, orderBy, limit } from 'firebase/firestore'
import { format } from 'date-fns'

const TransactionsView = () => {
  const [orders, setOrders] = useState([])
  const [stores, setStores] = useState({})
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState('all') // all, paid, picked_up

  useEffect(() => {
    loadData()
  }, [])

  const loadData = async () => {
    try {
      // Cargar tiendas
      const storesSnapshot = await getDocs(collection(db, 'stores'))
      const storesMap = {}
      storesSnapshot.docs.forEach(doc => {
        storesMap[doc.id] = doc.data()
      })
      setStores(storesMap)

      // Cargar órdenes
      const ordersQuery = query(
        collection(db, 'orders'),
        orderBy('createdAt', 'desc'),
        limit(100)
      )
      const ordersSnapshot = await getDocs(ordersQuery)
      const ordersData = ordersSnapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      }))
      setOrders(ordersData)
      setLoading(false)
    } catch (error) {
      console.error('Error loading data:', error)
      setLoading(false)
    }
  }

  const getStatusColor = (status) => {
    switch (status) {
      case 'paid': return '#28a745'
      case 'picked_up': return '#17a2b8'
      case 'cancelled': return '#dc3545'
      case 'reserved': return '#ffc107'
      case 'expired': return '#6c757d'
      default: return '#6c757d'
    }
  }

  const getStatusLabel = (status) => {
    switch (status) {
      case 'paid': return 'Pagado'
      case 'picked_up': return 'Entregado'
      case 'cancelled': return 'Cancelado'
      case 'reserved': return 'Reservado'
      case 'expired': return 'Expirado'
      default: return status
    }
  }

  const filteredOrders = orders.filter(order => {
    if (filter === 'paid') return order.status === 'paid'
    if (filter === 'picked_up') return order.status === 'picked_up'
    return true
  })

  const paidOrders = filteredOrders.filter(o => o.status === 'paid' || o.status === 'picked_up')
  const totalRevenue = paidOrders.reduce((sum, o) => sum + (o.amount || 0), 0)
  const platformCommission = totalRevenue * 0.15
  const restaurantTotal = totalRevenue - platformCommission

  if (loading) {
    return <div>Cargando transacciones...</div>
  }

  return (
    <div>
      <h1 style={{ marginBottom: '30px' }}>Transacciones</h1>

      {/* Resumen financiero */}
      <div style={{ display: 'flex', gap: '20px', marginBottom: '30px', flexWrap: 'wrap' }}>
        <div className="card" style={{ flex: 1, minWidth: '200px' }}>
          <p style={{ color: '#6c757d', marginBottom: '8px' }}>Ingresos Totales</p>
          <h2 style={{ color: '#00A651' }}>${totalRevenue.toFixed(2)}</h2>
        </div>
        <div className="card" style={{ flex: 1, minWidth: '200px' }}>
          <p style={{ color: '#6c757d', marginBottom: '8px' }}>Comisión Win2Win (15%)</p>
          <h2 style={{ color: '#e74c3c' }}>${platformCommission.toFixed(2)}</h2>
        </div>
        <div className="card" style={{ flex: 1, minWidth: '200px' }}>
          <p style={{ color: '#6c757d', marginBottom: '8px' }}>Total Restaurantes</p>
          <h2 style={{ color: '#3498db' }}>${restaurantTotal.toFixed(2)}</h2>
        </div>
      </div>

      {/* Filtros */}
      <div style={{ marginBottom: '20px' }}>
        <select value={filter} onChange={(e) => setFilter(e.target.value)} style={{ width: 'auto' }}>
          <option value="all">Todas ({orders.length})</option>
          <option value="paid">Pagadas ({orders.filter(o => o.status === 'paid').length})</option>
          <option value="picked_up">Entregadas ({orders.filter(o => o.status === 'picked_up').length})</option>
        </select>
      </div>

      {/* Tabla de transacciones */}
      <div className="card">
        {filteredOrders.length === 0 ? (
          <p style={{ textAlign: 'center', color: '#6c757d', padding: '40px' }}>
            No hay transacciones
          </p>
        ) : (
          <table>
            <thead>
              <tr>
                <th>Fecha</th>
                <th>Código</th>
                <th>Tienda</th>
                <th>Monto</th>
                <th>Estado</th>
                <th>Comisión</th>
                <th>Neto Tienda</th>
              </tr>
            </thead>
            <tbody>
              {filteredOrders.map(order => {
                const store = stores[order.storeId]
                const commission = (order.amount || 0) * 0.15
                const netAmount = (order.amount || 0) - commission

                return (
                  <tr key={order.id}>
                    <td>
                      <small>
                        {order.createdAt?.toDate ? 
                          format(order.createdAt.toDate(), 'dd/MM/yyyy HH:mm') : 
                          'N/A'
                        }
                      </small>
                    </td>
                    <td>
                      <strong>{order.pickupCode}</strong>
                    </td>
                    <td>{store?.name || 'N/A'}</td>
                    <td>
                      <strong style={{ color: '#00A651' }}>
                        ${(order.amount || 0).toFixed(2)}
                      </strong>
                    </td>
                    <td>
                      <span style={{
                        padding: '4px 12px',
                        borderRadius: '12px',
                        fontSize: '12px',
                        fontWeight: '600',
                        backgroundColor: `${getStatusColor(order.status)}20`,
                        color: getStatusColor(order.status)
                      }}>
                        {getStatusLabel(order.status)}
                      </span>
                    </td>
                    <td>
                      <small style={{ color: '#e74c3c' }}>
                        ${commission.toFixed(2)}
                      </small>
                    </td>
                    <td>
                      <small style={{ color: '#3498db' }}>
                        ${netAmount.toFixed(2)}
                      </small>
                    </td>
                  </tr>
                )
              })}
            </tbody>
          </table>
        )}
      </div>
    </div>
  )
}

export default TransactionsView

