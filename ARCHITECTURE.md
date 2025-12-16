# Arquitectura del Sistema - Win2Win Ecuador

## 📐 Visión General

Win2Win es una plataforma de marketplace de dos lados (Two-Sided Marketplace) que conecta restaurantes con clientes para reducir el desperdicio de alimentos en Ecuador.

```mermaid
graph TB
    subgraph client [Cliente App]
        C1[Buscar Ofertas]
        C2[Comprar Bolsas]
        C3[Ver Pedidos]
    end
    
    subgraph store [Restaurante App]
        S1[Gestionar Perfil]
        S2[Crear Bolsas]
        S3[Stock Diario]
        S4[Ver Pedidos]
    end
    
    subgraph admin [Panel Admin]
        A1[Dashboard]
        A2[Gestión Tiendas]
        A3[Transacciones]
    end
    
    subgraph backend [Firebase Backend]
        FB1[Firestore DB]
        FB2[Authentication]
        FB3[Storage]
        FB4[Cloud Functions]
    end
    
    subgraph external [Servicios Externos]
        E1[Google Maps]
        E2[Payphone]
    end
    
    client --> backend
    store --> backend
    admin --> backend
    backend --> external
```

## 🏗️ Componentes Principales

### 1. Mobile App (Flutter)

#### Arquitectura de la App

```
mobile_app/
├── lib/
│   ├── main.dart                 # Punto de entrada
│   ├── models/                   # Modelos de datos
│   │   ├── user_model.dart
│   │   ├── store_model.dart
│   │   ├── mystery_bag_model.dart
│   │   ├── daily_stock_model.dart
│   │   └── order_model.dart
│   ├── services/                 # Lógica de negocio
│   │   ├── auth_service.dart
│   │   ├── firebase_service.dart
│   │   ├── store_service.dart
│   │   ├── mystery_bag_service.dart
│   │   ├── daily_stock_service.dart
│   │   ├── order_service.dart
│   │   ├── geolocation_service.dart
│   │   └── payphone_service.dart
│   ├── screens/                  # Pantallas UI
│   │   ├── auth/                 # Autenticación
│   │   ├── client/               # Vistas de cliente
│   │   ├── store/                # Vistas de restaurante
│   │   └── common/               # Vistas compartidas
│   ├── widgets/                  # Componentes reutilizables
│   ├── utils/                    # Utilidades
│   └── config/                   # Configuración
```

#### Flujo de Navegación

**Cliente:**
```
Login/Register → Client Home (Mapa) → Store Detail → Checkout → Payment → Order Success
                     ↓                                                          ↓
                 My Orders ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ← ←
```

**Restaurante:**
```
Login/Register → Store Profile Setup → Store Home (Tabs)
                                          ├─ Daily Stock
                                          ├─ Mystery Bags
                                          ├─ Orders
                                          └─ Profile
```

### 2. Backend (Firebase)

#### Estructura de Firestore

```
firestore/
├── users/                        # Colección de usuarios
│   └── {userId}
│       ├── uid: string
│       ├── email: string
│       ├── name: string
│       ├── phone: string
│       ├── role: string          # 'client' | 'store' | 'admin'
│       ├── photoUrl: string?
│       ├── createdAt: timestamp
│       └── active: boolean
│
├── stores/                       # Colección de tiendas
│   └── {storeId}
│       ├── ownerId: string       # FK -> users
│       ├── name: string
│       ├── description: string
│       ├── address: string
│       ├── location: GeoPoint
│       ├── geohash: string       # Para búsqueda geoespacial
│       ├── photos: string[]
│       ├── phone: string
│       ├── category: string
│       ├── schedule: map
│       ├── pickupWindow: string
│       ├── active: boolean
│       ├── verified: boolean
│       ├── createdAt: timestamp
│       └── updatedAt: timestamp?
│
├── mystery_bags/                 # Plantillas de bolsas
│   └── {bagId}
│       ├── storeId: string       # FK -> stores
│       ├── name: string
│       ├── description: string
│       ├── category: string
│       ├── originalPrice: number
│       ├── salePrice: number
│       ├── photoUrl: string?
│       ├── active: boolean
│       ├── createdAt: timestamp
│       └── updatedAt: timestamp?
│
├── daily_stock/                  # Stock diario
│   └── {stockId}
│       ├── bagId: string         # FK -> mystery_bags
│       ├── storeId: string       # FK -> stores
│       ├── date: timestamp
│       ├── totalQuantity: number
│       ├── availableQuantity: number
│       ├── pickupWindow: string
│       ├── active: boolean
│       ├── createdAt: timestamp
│       └── updatedAt: timestamp?
│
└── orders/                       # Pedidos
    └── {orderId}
        ├── userId: string        # FK -> users
        ├── storeId: string       # FK -> stores
        ├── stockId: string       # FK -> daily_stock
        ├── bagId: string         # FK -> mystery_bags
        ├── amount: number
        ├── status: string        # 'reserved' | 'paid' | 'picked_up' | 'cancelled' | 'expired'
        ├── pickupCode: string    # Código único de 6 caracteres
        ├── pickupWindow: string
        ├── paymentId: string?
        ├── paymentMethod: string?
        ├── createdAt: timestamp
        ├── reservedAt: timestamp?
        ├── paidAt: timestamp?
        ├── pickedUpAt: timestamp?
        ├── cancelledAt: timestamp?
        └── cancellationReason: string?
```

#### Cloud Functions

1. **payphoneWebhook**
   - Recibe confirmaciones de pago de Payphone
   - Actualiza el estado de la orden a "paid"
   - Se ejecuta vía HTTP POST

2. **cleanExpiredReservations**
   - Se ejecuta cada 5 minutos
   - Cancela reservas expiradas (>5 minutos sin pago)
   - Devuelve el stock a disponible

3. **generateDailyStats**
   - Se ejecuta diariamente a las 23:59 (hora Ecuador)
   - Genera estadísticas del día
   - Almacena en colección `daily_stats`

4. **notifyStoreNewOrder**
   - Trigger en creación de orden pagada
   - Notifica al restaurante (preparado para push notifications)

### 3. Admin Panel (React + Vite)

#### Estructura

```
admin_panel/
├── src/
│   ├── main.jsx                  # Punto de entrada
│   ├── App.jsx                   # Router principal
│   ├── components/
│   │   └── Layout.jsx            # Layout con sidebar
│   ├── pages/
│   │   ├── Login.jsx             # Login admin
│   │   ├── Dashboard.jsx         # Métricas generales
│   │   ├── StoresManagement.jsx # Gestión de tiendas
│   │   ├── TransactionsView.jsx # Vista de transacciones
│   │   └── UsersManagement.jsx  # Gestión de usuarios
│   └── services/
│       └── firebase.js           # Configuración Firebase
```

## 🔄 Flujos de Datos Principales

### Flujo de Compra

```mermaid
sequenceDiagram
    participant C as Cliente
    participant A as App
    participant F as Firestore
    participant CF as Cloud Function
    participant P as Payphone
    
    C->>A: Seleccionar bolsa
    A->>F: Verificar stock disponible
    F-->>A: Stock OK
    A->>F: Crear orden (status: reserved)
    A->>F: Decrementar stock (transaction)
    A->>P: Iniciar pago
    P-->>C: Pantalla de pago
    C->>P: Completar pago
    P->>CF: Webhook confirmación
    CF->>F: Actualizar orden (status: paid)
    CF->>F: Generar código de retiro
    F-->>A: Notificación actualización
    A-->>C: Mostrar código de retiro
```

### Flujo de Geolocalización

```mermaid
sequenceDiagram
    participant C as Cliente
    participant A as App
    participant G as GPS
    participant F as Firestore
    participant M as Google Maps
    
    C->>A: Abrir mapa
    A->>G: Solicitar ubicación
    G-->>A: Coordenadas (lat, lng)
    A->>F: Query geoespacial (geohash)
    F-->>A: Tiendas cercanas
    A->>M: Renderizar mapa
    M-->>C: Mostrar tiendas en mapa
```

### Flujo de Gestión de Stock Diario

```mermaid
sequenceDiagram
    participant R as Restaurante
    participant A as App
    participant F as Firestore
    
    R->>A: Activar bolsa para hoy
    R->>A: Definir cantidad (ej: 5)
    A->>F: Buscar stock de hoy
    alt Stock ya existe
        A->>F: Actualizar cantidad
    else Stock nuevo
        A->>F: Crear daily_stock
    end
    F-->>A: Stock activado
    A-->>R: Confirmación
```

## 🔒 Seguridad

### Reglas de Firestore

Las reglas de seguridad garantizan que:
- Los usuarios solo pueden leer/editar sus propios datos
- Los restaurantes solo pueden gestionar sus propias tiendas y bolsas
- Los clientes solo pueden crear pedidos para sí mismos
- Solo los admins pueden modificar verificaciones y estados críticos

### Autenticación

- Firebase Authentication maneja toda la autenticación
- Tokens JWT automáticos
- Roles almacenados en Firestore
- Verificación de roles en cada operación sensible

## 📊 Escalabilidad

### Optimizaciones Implementadas

1. **Geohashing:** Búsqueda eficiente de tiendas cercanas sin calcular distancias en tiempo real
2. **Transacciones:** Prevención de overselling usando transacciones atómicas de Firestore
3. **Índices:** Índices compuestos para queries complejas
4. **Caché:** Offline persistence de Firestore para mejor UX
5. **Cloud Functions:** Lógica pesada ejecutada en el servidor

### Consideraciones Futuras

- **CDN:** Para imágenes de tiendas y productos
- **Algolia:** Para búsqueda más avanzada
- **Firebase Cloud Messaging:** Para notificaciones push
- **BigQuery:** Para analytics avanzado
- **Cloud Scheduler:** Para tareas programadas más complejas

## 🌍 Particularidades para Ecuador

1. **Moneda:** USD hardcoded (dolarización)
2. **Formato de teléfono:** Validación para números ecuatorianos (09XXXXXXXX)
3. **Payphone:** Pasarela de pagos local
4. **Timezone:** America/Guayaquil (GMT-5)
5. **Ubicación por defecto:** Quito (-0.1807, -78.4678)

## 📈 Métricas y Monitoreo

### KPIs Principales

1. **Operacionales:**
   - Número de tiendas activas
   - Bolsas publicadas diariamente
   - Tasa de ocupación de bolsas
   - Tiempo promedio de venta

2. **Financieros:**
   - Ingresos totales
   - Comisión de plataforma (15%)
   - Pagos a restaurantes

3. **Usuario:**
   - DAU/MAU (usuarios activos)
   - Tasa de conversión (vista → compra)
   - Pedidos por usuario

### Herramientas de Monitoreo

- Firebase Console para métricas básicas
- Cloud Functions logs para debugging
- Google Analytics para comportamiento de usuarios

