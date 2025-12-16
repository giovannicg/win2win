import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/payphone_config.dart';

class PayphoneService {
  // Crear transacción de pago
  Future<Map<String, dynamic>?> createPayment({
    required String orderId,
    required double amount,
    required String clientTransactionId,
    String? email,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(PayphoneConfig.createPaymentUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'token': PayphoneConfig.token,
          'storeCode': PayphoneConfig.storeCode,
          'amount': amount,
          'currency': PayphoneConfig.currency,
          'clientTransactionId': clientTransactionId,
          'reference': orderId,
          'email': email ?? '',
          'responseUrl': PayphoneConfig.responseUrl,
          'cancellationUrl': PayphoneConfig.cancellationUrl,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        print('Error creating payment: ${response.statusCode}');
        print('Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception creating payment: $e');
      return null;
    }
  }

  // Confirmar estado de transacción
  Future<Map<String, dynamic>?> confirmPayment({
    required String transactionId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(PayphoneConfig.confirmPaymentUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'token': PayphoneConfig.token,
          'transactionId': transactionId,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        print('Error confirming payment: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Exception confirming payment: $e');
      return null;
    }
  }

  // Calcular comisión de la plataforma
  double calculatePlatformCommission(double amount) {
    return amount * (PayphoneConfig.platformCommission / 100);
  }

  // Calcular monto neto para el restaurante
  double calculateRestaurantAmount(double amount) {
    return amount - calculatePlatformCommission(amount);
  }

  // Generar ID de transacción del cliente
  String generateClientTransactionId(String orderId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'W2W-$orderId-$timestamp';
  }
}

