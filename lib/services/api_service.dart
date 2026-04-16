import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/crypto_model.dart';

// lib/services/api_service.dart

class ApiService {
  Future<List<Crypto>> getMarketData() async {
    // Changement : sparkline=true à la fin
    const url = "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=10&page=1&sparkline=true";
    
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((item) => Crypto.fromJson(item)).toList();
    } else {
      throw Exception("Erreur réseau");
    }
  }
}