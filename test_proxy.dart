import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final response = await http.post(
    Uri.parse('https://thingproxy.freeboard.io/fetch/https://api.otp.dev/v1/verifications'),
    headers: {
      'X-OTP-Key': '17e2eccda1660d075b5b522881ba0e94',
      'accept': 'application/json',
      'content-type': 'application/json',
    },
    body: jsonEncode({
      "data": {
        "channel": "sms",
        "sender": "51eae26d-4cfa-4ee8-b1c7-539c8ab684b3",
        "phone": "917666168147",
        "template": "3aa086b4-d3f4-4eaf-b0ab-dc629d4957c2",
        "code_length": 4
      }
    }),
  );
  print('Status: ${response.statusCode}');
  print('Body: ${response.body}');
}
