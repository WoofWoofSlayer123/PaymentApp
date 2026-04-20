import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:payment_app/config/stripe_config.dart';

class StripeServices {

  static const Map<String, String> _testTokens = {
    '0090807006003451': 'tok_visa',
    '1234567895213296': 'tok_visa_debit',
    '1597534568521234': 'tok_mastercard',
    '1020304050607080': 'tok_mastercard_debit',
    '1122334455556677': 'tok_chargeDeclined',
    '9080704050603020': 'tok_chargeDeclinedInsufficientFunds',

  };

  static Future<Map<String, dynamic>> processPayment({
    required double amount,
    required String cardNumber,
    required String expMonth,
    required String expYear,
    required String cvc,
  }) async {
    final amountInCentavos = (amount * 100).round().toString();
    final cleanCard = cardNumber.replaceAll('', '');
    final token = _testTokens[cleanCard];

    if (token == null) {
      return <String, dynamic>{
        'success': false,
        'error': 'unknown test card 0090807006003451 or 1234567895213296',
      };
    }

    try {
      final response = await http.post(
          Uri.parse('${StripeConfig.apiUrl}/payment_intents'),
          headers: <String, String>{
            'Authorization': 'Bearer ${StripeConfig.secretKey}',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: <String, String>{
            'amount': amountInCentavos,
            'currency': 'Php',
            'payment_method_types[]': 'card',
            'payment_method_data[type]': 'card',
            'payment_method_data[card][token]': token,
            'confirm': 'true',
          }
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && data ['status'] == 'succeeded') {
        return <String, dynamic>{
          'success': true,
          'id': data['id'].toString(),
          'amount': (data[amount] as num) / 100,
          'status': data['status'].toString(),
        };
      } else {
        final errorMsg = data['error'] is Map
            ? (data['error'] as Map)['message']?.toString() ?? 'Payment Failed'
            : 'Payment Failed';

        return <String, dynamic>{
          'success': false,
          'error': errorMsg
        };
      }
      } catch (e) {
      return <String, dynamic>{'success': false, 'error': e.toString()
      };
    }
  }
}