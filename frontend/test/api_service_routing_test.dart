import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaounde_trip/services/api_service.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  test('destinations use the configured gateway', () async {
    final requestedUris = <Uri>[];
    await ApiService().saveToken(
      'header.'
      'eyJzdWIiOiJhbGljZSIsImV4cCI6OTk5OTk5OTk5OX0.'
      'sig',
    );
    await http.runWithClient(() async {
      final destinations = await ApiService().getDestinations();
      expect(destinations, isEmpty);
    }, () => MockClient((request) async {
      requestedUris.add(request.url);
      return http.Response('[]', 200);
    }));

    expect(requestedUris, [
      Uri.parse('https://yaoundeglobe.duckdns.org/api/destinations'),
    ]);
  });

  test('destination search uses the gateway destinations contract', () async {
    final requestedUris = <Uri>[];
    await http.runWithClient(() async {
      final results = await ApiService().searchDestinations(
        'Mefou',
        limit: 12,
      );
      expect(results, isEmpty);
    }, () => MockClient((request) async {
      requestedUris.add(request.url);
      return http.Response('[]', 200);
    }));

    expect(requestedUris, [
      Uri.parse(
        'https://yaoundeglobe.duckdns.org/api/destinations?q=Mefou&limit=12',
      ),
    ]);
  });
}
