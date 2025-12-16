# Win2Win - Marketplace Anti-Desperdicio Ecuador

Plataforma móvil que conecta restaurantes con clientes para reducir el desperdicio de alimentos en Ecuador, inspirada en Too Good To Go.

## 🎯 Características

- 📱 App móvil Flutter (iOS y Android)
- 🔥 Backend Firebase (Firestore, Auth, Storage, Functions)
- 🗺️ Geolocalización en tiempo real
- 💳 Integración de pagos con Payphone
- 👨‍💼 Panel de administración web
- 🏪 Dashboard para restaurantes
- 🛍️ Búsqueda de ofertas cercanas para clientes

## 📂 Estructura del Proyecto

```
Win2Win/
├── mobile_app/          # Aplicación Flutter
├── functions/           # Cloud Functions (Node.js/TypeScript)
├── admin_panel/         # Panel Web Admin (React + Vite)
└── firestore.rules      # Reglas de seguridad Firestore
```

## 🚀 Configuración

### Requisitos Previos

- Flutter SDK 3.0+
- Node.js 18+
- Firebase CLI
- Cuenta Firebase
- Credenciales Payphone

### Mobile App (Flutter)

```bash
cd mobile_app
flutter pub get
flutter run
```

### Cloud Functions

```bash
cd functions
npm install
npm run build
firebase deploy --only functions
```

### Admin Panel

```bash
cd admin_panel
npm install
npm run dev
```

## 🔑 Variables de Entorno

### Firebase Config (mobile_app/lib/config/firebase_config.dart)
```dart
// Configurar con tus credenciales de Firebase Console
```

### Payphone Config (mobile_app/lib/config/payphone_config.dart)
```dart
// Configurar con tus credenciales de Payphone
```

## 📱 Funcionalidades Principales

### Para Clientes
- Buscar restaurantes cercanos con ofertas
- Ver bolsas sorpresa disponibles
- Realizar pedidos y pagos
- Código de retiro digital
- Historial de pedidos

### Para Restaurantes
- Crear perfil del negocio
- Gestionar bolsas sorpresa (plantillas)
- Activar stock diario
- Recibir y validar pedidos
- Ver estadísticas de ventas

### Panel Admin
- Gestión de usuarios y tiendas
- Aprobación de nuevos restaurantes
- Vista de transacciones
- Cálculo de comisiones
- Métricas y reportes

## 🛠️ Stack Tecnológico

- **Frontend Mobile**: Flutter + Dart
- **Backend**: Firebase (Firestore, Auth, Storage, Functions)
- **Pagos**: Payphone API
- **Maps**: Google Maps SDK
- **Admin Panel**: React + Vite
- **Cloud Functions**: Node.js + TypeScript

## 📄 Licencia

Proyecto privado - Win2Win Ecuador © 2025

