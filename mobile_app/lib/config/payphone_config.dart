class PayphoneConfig {
  // Credenciales de Payphone (obtener de https://payphone.app)
  static const String token = 'YOUR_PAYPHONE_TOKEN';
  static const String storeCode = 'YOUR_STORE_CODE';
  
  // URLs de la API
  static const String baseUrl = 'https://pay.payphonetodoesposible.com';
  static const String createPaymentUrl = '$baseUrl/api/button/Prepare';
  static const String confirmPaymentUrl = '$baseUrl/api/button/Confirm';
  
  // Configuración de la tienda
  static const String currency = 'USD';
  static const String country = 'EC';
  
  // URL de retorno (debe configurarse en el dashboard de Payphone)
  static const String responseUrl = 'https://win2win-ecuador.web.app/payment-response';
  static const String cancellationUrl = 'https://win2win-ecuador.web.app/payment-cancelled';
  
  // Comisión de la plataforma (%)
  static const double platformCommission = 15.0; // 15% para Win2Win
}

