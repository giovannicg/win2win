# Guía de Instalación y Configuración - Win2Win Ecuador

## 📋 Requisitos Previos

### Software Necesario
- **Flutter SDK** 3.0+ (https://flutter.dev/docs/get-started/install)
- **Node.js** 18+ (https://nodejs.org/)
- **Firebase CLI** (https://firebase.google.com/docs/cli)
- **Git**
- **Android Studio** o **Xcode** (para desarrollo móvil)

### Cuentas Necesarias
- Cuenta de Firebase (https://firebase.google.com/)
- Cuenta de Payphone Ecuador (https://payphone.app/)
- Cuenta de Google Cloud Platform para Google Maps API

---

## 🔥 Configuración de Firebase

### 1. Crear Proyecto Firebase

1. Ve a [Firebase Console](https://console.firebase.google.com/)
2. Crea un nuevo proyecto llamado "win2win-ecuador"
3. Habilita Google Analytics (opcional)

### 2. Configurar Firestore Database

1. En Firebase Console, ve a **Firestore Database**
2. Crea una base de datos en modo **producción**
3. Selecciona la región más cercana a Ecuador (us-east1 o southamerica-east1)
4. Copia las reglas de seguridad desde `firestore.rules`

### 3. Configurar Authentication

1. Ve a **Authentication** > **Sign-in method**
2. Habilita los siguientes proveedores:
   - Email/Password
   - Google Sign-In
3. Configura el dominio autorizado

### 4. Configurar Storage

1. Ve a **Storage**
2. Activa Firebase Storage
3. Configura las reglas de seguridad:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /store_photos/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    match /bag_photos/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    match /user_photos/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == resource.metadata.ownerId;
    }
  }
}
```

### 5. Obtener Credenciales

#### Para Android:
1. Ve a **Project Settings** > **General**
2. Añade una app Android con package name: `com.win2win.ecuador`
3. Descarga `google-services.json`
4. Coloca el archivo en `mobile_app/android/app/`

#### Para iOS:
1. Añade una app iOS con bundle ID: `com.win2win.ecuador`
2. Descarga `GoogleService-Info.plist`
3. Coloca el archivo en `mobile_app/ios/Runner/`

#### Para Web/Admin Panel:
1. En **Project Settings** > **General** > **Your apps**
2. Copia la configuración web
3. Actualiza `admin_panel/src/services/firebase.js` con tus credenciales

---

## 📱 Configuración de la App Móvil Flutter

### 1. Instalar Dependencias

```bash
cd mobile_app
flutter pub get
```

### 2. Configurar Firebase

Actualiza `mobile_app/lib/config/firebase_config.dart` con tus credenciales:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'TU_ANDROID_API_KEY',
  appId: 'TU_ANDROID_APP_ID',
  messagingSenderId: 'TU_SENDER_ID',
  projectId: 'win2win-ecuador',
  storageBucket: 'win2win-ecuador.appspot.com',
);

// Similar para iOS y Web
```

### 3. Configurar Google Maps API

1. Ve a [Google Cloud Console](https://console.cloud.google.com/)
2. Habilita las siguientes APIs:
   - Maps SDK for Android
   - Maps SDK for iOS
   - Geocoding API
3. Crea una API Key

**Para Android:**
Actualiza `mobile_app/android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="TU_GOOGLE_MAPS_API_KEY"/>
```

**Para iOS:**
Actualiza `mobile_app/ios/Runner/AppDelegate.swift`:

```swift
GMSServices.provideAPIKey("TU_GOOGLE_MAPS_API_KEY")
```

### 4. Configurar Payphone

Actualiza `mobile_app/lib/config/payphone_config.dart`:

```dart
static const String token = 'TU_PAYPHONE_TOKEN';
static const String storeCode = 'TU_STORE_CODE';
```

### 5. Ejecutar la App

```bash
# Para Android
flutter run

# Para iOS
flutter run --release

# Para emulador específico
flutter devices
flutter run -d <device_id>
```

---

## ☁️ Configuración de Cloud Functions

### 1. Instalar Firebase CLI

```bash
npm install -g firebase-tools
firebase login
```

### 2. Inicializar Firebase en el Proyecto

```bash
cd functions
npm install
```

### 3. Configurar Variables de Entorno

```bash
firebase functions:config:set payphone.token="TU_PAYPHONE_TOKEN"
firebase functions:config:set payphone.store_code="TU_STORE_CODE"
```

### 4. Compilar TypeScript

```bash
npm run build
```

### 5. Desplegar Functions

```bash
cd ..
firebase deploy --only functions
```

### 6. Configurar Webhook de Payphone

1. Ve a tu dashboard de Payphone
2. Configura el webhook URL:
   ```
   https://YOUR_PROJECT_ID.cloudfunctions.net/payphoneWebhook
   ```

---

## 🌐 Configuración del Panel de Administración Web

### 1. Instalar Dependencias

```bash
cd admin_panel
npm install
```

### 2. Configurar Firebase

Actualiza `admin_panel/src/services/firebase.js` con tus credenciales web de Firebase.

### 3. Ejecutar en Desarrollo

```bash
npm run dev
```

La app estará disponible en `http://localhost:3000`

### 4. Compilar para Producción

```bash
npm run build
```

### 5. Desplegar a Firebase Hosting

```bash
firebase deploy --only hosting
```

---

## 👤 Crear Usuario Administrador

Para acceder al panel de administración, necesitas crear un usuario con rol 'admin':

### Opción 1: Desde Firebase Console

1. Ve a **Firestore Database**
2. Crea un documento en la colección `users` con:
   ```json
   {
     "uid": "UID_DEL_USUARIO_FIREBASE_AUTH",
     "email": "admin@win2win.com",
     "name": "Administrador",
     "phone": "0999999999",
     "role": "admin",
     "createdAt": "TIMESTAMP",
     "active": true
   }
   ```

### Opción 2: Desde la App

1. Registra un usuario normal desde la app móvil
2. Ve a Firestore Console
3. Cambia el campo `role` de ese usuario a `"admin"`

---

## 🧪 Pruebas

### Probar el Flujo Completo

1. **Registrar Restaurante:**
   - Abre la app móvil
   - Regístrate como "Restaurante"
   - Completa el perfil de tu tienda

2. **Verificar Tienda (Admin):**
   - Inicia sesión en el panel admin
   - Ve a "Gestión de Tiendas"
   - Verifica la tienda creada

3. **Crear Bolsas Sorpresa:**
   - En la app, ve a la pestaña "Bolsas"
   - Crea plantillas de bolsas sorpresa

4. **Activar Stock Diario:**
   - Ve a "Stock Hoy"
   - Activa bolsas con cantidad disponible

5. **Comprar como Cliente:**
   - Cierra sesión y regístrate como "Cliente"
   - Busca tiendas cercanas en el mapa
   - Compra una bolsa sorpresa

6. **Monitorear Transacciones:**
   - En el panel admin, ve a "Transacciones"
   - Verifica que aparezca la compra

---

## 🐛 Solución de Problemas Comunes

### Error: "Google Maps API Key inválida"
- Verifica que la API Key esté correctamente configurada
- Asegúrate de haber habilitado las APIs necesarias en Google Cloud Console

### Error: "Firestore permission denied"
- Verifica que las reglas de Firestore estén correctamente configuradas
- Asegúrate de que el usuario esté autenticado

### Error: "Payphone webhook no responde"
- Verifica que la URL del webhook esté correctamente configurada en Payphone
- Revisa los logs de Cloud Functions: `firebase functions:log`

### Error de compilación en Flutter
```bash
# Limpiar caché
flutter clean
flutter pub get

# Regenerar archivos
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 📊 Monitoreo y Mantenimiento

### Ver Logs de Cloud Functions
```bash
firebase functions:log
```

### Monitorear Firestore
1. Ve a Firebase Console > Firestore
2. Revisa el uso y las operaciones

### Backup de Firestore
Configura backups automáticos en Firebase Console > Firestore > Backups

---

## 🚀 Próximos Pasos

1. **Personalizar Branding:**
   - Cambia colores y logos en la app
   - Personaliza el nombre de la aplicación

2. **Configurar Notificaciones Push:**
   - Habilita Firebase Cloud Messaging
   - Implementa notificaciones para pedidos nuevos

3. **Añadir Analytics:**
   - Configura eventos personalizados
   - Monitorea el comportamiento de usuarios

4. **Optimizar Performance:**
   - Implementa índices compuestos en Firestore
   - Optimiza las queries de geolocalización

---

## 📞 Soporte

Para problemas o preguntas:
- Revisa la documentación de Firebase: https://firebase.google.com/docs
- Documentación de Flutter: https://flutter.dev/docs
- Documentación de Payphone: https://payphone.app/docs

---

## 📝 Licencia

Proyecto privado - Win2Win Ecuador © 2025

