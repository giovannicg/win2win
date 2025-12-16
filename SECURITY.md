# 🔐 Guía de Seguridad - Win2Win Ecuador

## Variables de Entorno por Componente

### Admin Panel (React/Vite)

**Archivo:** `admin_panel/.env`

```env
VITE_FIREBASE_API_KEY=xxx
VITE_FIREBASE_AUTH_DOMAIN=xxx
VITE_FIREBASE_PROJECT_ID=xxx
VITE_FIREBASE_STORAGE_BUCKET=xxx
VITE_FIREBASE_MESSAGING_SENDER_ID=xxx
VITE_FIREBASE_APP_ID=xxx
VITE_FIREBASE_MEASUREMENT_ID=xxx
```

**Deploy:**
```bash
cd admin_panel
npm run build
firebase deploy --only hosting
```

### Cloud Functions

**Configurar variables:**
```bash
firebase functions:config:set payphone.token="YOUR_TOKEN"
firebase functions:config:set payphone.store_code="YOUR_CODE"
firebase functions:config:set platform.commission="15"
```

**Ver configuración actual:**
```bash
firebase functions:config:get
```

**Deploy:**
```bash
cd functions
npm run build
firebase deploy --only functions
```

### Mobile App (Flutter)

**Opción 1: Dart Define**
```bash
flutter build apk --dart-define=FIREBASE_API_KEY=xxx --dart-define=GOOGLE_MAPS_API_KEY=xxx
```

**Opción 2: flutter_dotenv**
```yaml
# pubspec.yaml
dependencies:
  flutter_dotenv: ^5.1.0

# .env
FIREBASE_API_KEY=xxx
GOOGLE_MAPS_API_KEY=xxx
```

## Restricciones de API Keys

### Google Maps API Key

1. **Google Cloud Console** → APIs & Services → Credentials
2. Editar API Key
3. Application restrictions:
   - Android: Agregar `com.win2win.ecuador` + SHA-1
   - iOS: Agregar `com.win2win.ecuador`
   - Web: Agregar `win2win-ecuador-9a148.web.app`, `localhost:3000`

### Firebase API Keys

Las Firebase API Keys son públicas pero protegidas por:

1. **Firestore Security Rules** (`firestore.rules`)
2. **Storage Rules**
3. **App Check** (recomendado para producción)

## Habilitar App Check (Producción)

### Para Web:
```javascript
// admin_panel/src/main.jsx
import { initializeAppCheck, ReCaptchaV3Provider } from 'firebase/app-check'

const appCheck = initializeAppCheck(app, {
  provider: new ReCaptchaV3Provider('YOUR_RECAPTCHA_SITE_KEY'),
  isTokenAutoRefreshEnabled: true
})
```

### Para Android/iOS:
```bash
# Firebase Console → Project Settings → App Check
# Register your apps
```

## Secrets Nunca en Git

Asegúrate que `.gitignore` incluye:
```
.env
.env.local
.env.*.local
*.env
*secrets.json
*service-account*.json
```

## Checklist de Seguridad para Producción

- [ ] Variables de entorno en Cloud Functions configuradas
- [ ] Google Maps API Key restringida por dominio/app
- [ ] Firebase Rules actualizadas y testeadas
- [ ] App Check habilitado
- [ ] Archivos .env en .gitignore
- [ ] Service account keys nunca en el código
- [ ] HTTPS obligatorio (Firebase Hosting lo hace automático)
- [ ] Webhooks de Payphone usan HTTPS
- [ ] Monitoreo de Cloud Functions activo
- [ ] Backup de Firestore configurado

## Rotación de Claves

### Si una clave se expone:

**Google Maps:**
1. Google Cloud Console → Regenerar API Key
2. Actualizar en Android/iOS/Web
3. Rebuild y redeploy

**Firebase:**
1. No se puede regenerar (son públicas por diseño)
2. Reforzar Firestore Rules
3. Habilitar App Check

**Payphone:**
1. Contactar soporte de Payphone
2. Actualizar en Firebase Functions Config
3. Redeploy functions

## Monitoreo

### Cloud Functions Logs:
```bash
firebase functions:log
```

### Firestore Usage:
```
Firebase Console → Firestore → Usage
```

### Alertas:
```
Firebase Console → Quality → Performance
```

## Contacto de Seguridad

Si encuentras una vulnerabilidad, contacta a: security@win2win.ec

