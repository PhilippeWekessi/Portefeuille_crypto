class Crypto {
  final String name;
  final String symbol;
  final double price;
  final double change;
  final String imageUrl;
  final List<double> sparkline;

  Crypto({
    required this.name,
    required this.symbol,
    required this.price,
    required this.change,
    required this.imageUrl,
    required this.sparkline,
  });

  factory Crypto.fromJson(Map<String, dynamic> json) {
    // Sécurité : on vérifie si sparkline existe, sinon on met une liste vide
    var sparklineData = (json['sparkline_in_7d'] != null && json['sparkline_in_7d']['price'] != null)
        ? json['sparkline_in_7d']['price'] as List
        : [];

    return Crypto(
      name: json['name'] ?? 'Inconnu',
      symbol: (json['symbol'] ?? '').toUpperCase(),
      price: (json['current_price'] ?? 0).toDouble(),
      change: (json['price_change_percentage_24h'] ?? 0).toDouble(),
      imageUrl: json['image'] ?? '',
      // La ligne magique corrigée :
      sparkline: sparklineData.map((e) => (e as num).toDouble()).toList(),
    );
  }
}