import 'dart:convert';
import 'package:http/http.dart' as http;

class CryptoService {
  Future<List<dynamic>> getLivePrices() async {
    // API CoinGecko pour les prix en temps réel
    final response = await http.get(Uri.parse(
        'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&ids=bitcoin,ethereum,binancecoin,solana&order=market_cap_desc'));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Erreur lors du chargement des prix');
    }
  }
}