import React, { useState, useEffect } from 'react'
import { db } from '../services/firebase'
import { collection, query, where, getDocs, Timestamp } from 'firebase/firestore'
import { TrendingUp, Store, ShoppingBag, DollarSign } from 'lucide-react'

const Dashboard = () => {
  const [stats, setStats] = useState({
    totalStores: 0,
    activeStores: 0,
    totalOrders: 0,
    totalRevenue: 0,
    todayOrders: 0,
    todayRevenue: 0,
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    loadStats()
  }, [])

  const loadStats = async () => {
    try {
      // Stores
      const storesSnapshot = await getDocs(collection(db, 'stores'))
      const stores = storesSnapshot.docs.map(doc => doc.data())
      const activeStores = stores.filter(s => s.active).length

      // Orders
      const ordersSnapshot = await getDocs(collection(db, 'orders'))
      const orders = ordersSnapshot.docs.map(doc => doc.data())
      
      const paidOrders = orders.filter(o => o.status === 'paid' || o.status === 'picked_up')
      const totalRevenue = paidOrders.reduce((sum, o) => sum + (o.amount || 0), 0)

      // Today's stats
      const today = new Date()
      today.setHours(0, 0, 0, 0)
      const todayTimestamp = Timestamp.fromDate(today)

      const todayOrders = paidOrders.filter(o => 
        o.paidAt && o.paidAt.toMillis() >= todayTimestamp.toMillis()
      )
      const todayRevenue = todayOrders.reduce((sum, o) => sum + (o.amount || 0), 0)

      setStats({
        totalStores: stores.length,
        activeStores,
        totalOrders: paidOrders.length,
        totalRevenue,
        todayOrders: todayOrders.length,
        todayRevenue,
      })

      setLoading(false)
    } catch (error) {
      console.error('Error loading stats:', error)
      setLoading(false)
    }
  }

  const StatCard = ({ title, value, icon: Icon, color, subtitle }) => (
    <div className="card" style={{ flex: 1, minWidth: '250px' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
        <div>
          <p style={{ color: '#6c757d', fontSize: '14px', marginBottom: '8px' }}>{title}</p>
          <h2 style={{ fontSize: '32px', marginBottom: '4px', color }}>{value}</h2>
          {subtitle && <p style={{ color: '#6c757d', fontSize: '12px' }}>{subtitle}</p>}
        </div>
        <div style={{ 
          padding: '12px', 
          borderRadius: '12px', 
          backgroundColor: `${color}20` 
        }}>
          <Icon size={24} color={color} />
        </div>
      </div>
    </div>
  )

  if (loading) {
    return <div>Cargando estadísticas...</div>
  }

  return (
    <div>
      <h1 style={{ marginBottom: '30px' }}>Dashboard</h1>

      {/* Stats de hoy */}
      <div style={{ marginBottom: '20px' }}>
        <h3 style={{ marginBottom: '15px', color: '#6c757d' }}>Estadísticas de Hoy</h3>
        <div style={{ display: 'flex', gap: '20px', flexWrap: 'wrap' }}>
          <StatCard
            title="Pedidos Hoy"
            value={stats.todayOrders}
            icon={ShoppingBag}
            color="#00A651"
          />
          <StatCard
            title="Ingresos Hoy"
            value={`$${stats.todayRevenue.toFixed(2)}`}
            icon={DollarSign}
            color="#00A651"
          />
        </div>
      </div>

      {/* Stats generales */}
      <div style={{ marginBottom: '20px' }}>
        <h3 style={{ marginBottom: '15px', color: '#6c757d' }}>Estadísticas Generales</h3>
        <div style={{ display: 'flex', gap: '20px', flexWrap: 'wrap' }}>
          <StatCard
            title="Total Tiendas"
            value={stats.totalStores}
            icon={Store}
            color="#3498db"
            subtitle={`${stats.activeStores} activas`}
          />
          <StatCard
            title="Total Pedidos"
            value={stats.totalOrders}
            icon={ShoppingBag}
            color="#9b59b6"
          />
          <StatCard
            title="Ingresos Totales"
            value={`$${stats.totalRevenue.toFixed(2)}`}
            icon={TrendingUp}
            color="#e74c3c"
          />
        </div>
      </div>

      {/* Actividad reciente */}
      <div className="card">
        <h3 style={{ marginBottom: '15px' }}>Actividad Reciente</h3>
        <p style={{ color: '#6c757d' }}>
          El sistema está funcionando correctamente. Monitorea las transacciones y tiendas desde sus respectivas secciones.
        </p>
      </div>
    </div>
  )
}

export default Dashboard

