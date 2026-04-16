import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; 
import '../models/crypto_model.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<Crypto>> _cryptoFuture;

  @override
  void initState() {
    super.initState();
    _cryptoFuture = ApiService().getMarketData();
  }

  Future<void> _refreshData() async {
    setState(() {
      _cryptoFuture = ApiService().getMarketData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505), 
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Salut, Philippe", 
                      style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.w500)),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.blueAccent.withValues(alpha: 0.5), 
                        width: 2
                      ),
                    ),
                    child: const CircleAvatar(
                        backgroundColor: Color(0xFF1A1A1A), 
                        child: Icon(Icons.person, color: Colors.blueAccent)),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // --- CARTE SOLDE ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.blueAccent, Color(0xFF0052D4)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blueAccent.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("Solde Total", style: TextStyle(color: Colors.white70, letterSpacing: 1)),
                    SizedBox(height: 10),
                    Text("\$12,450.00", 
                        style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(height: 35),

              const Text("Marché en direct", 
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 15),

              // --- LISTE ---
              Expanded(
                child: FutureBuilder<List<Crypto>>(
                  future: _cryptoFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
                    } else if (snapshot.hasError) {
                      return Center(child: Text("Erreur: ${snapshot.error}", style: const TextStyle(color: Colors.red)));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text("Aucune donnée", style: TextStyle(color: Colors.white)));
                    } else {
                      final cryptos = snapshot.data!;
                      return RefreshIndicator(
                        backgroundColor: const Color(0xFF1A1A1A),
                        color: Colors.blueAccent,
                        onRefresh: _refreshData,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: cryptos.length,
                          itemBuilder: (context, index) {
                            final coin = cryptos[index];
                            return TweenAnimationBuilder(
                              duration: Duration(milliseconds: 500 + (index * 100)),
                              tween: Tween<double>(begin: 0, end: 1),
                              builder: (context, double value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 30 * (1 - value)),
                                    child: _buildCryptoCard(coin),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET POUR CHAQUE LIGNE DE CRYPTO ---
  Widget _buildCryptoCard(Crypto coin) {
    bool isPositive = coin.change >= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: ListTile(
        // C'est ici qu'on gère le clic vers la page de détails
        onTap: () {
          // Navigator.push(context, MaterialPageRoute(builder: (context) => CryptoDetailScreen(coin: coin)));
          print("Navigation vers ${coin.name}");
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Image.network(
            coin.imageUrl, 
            width: 32, 
            height: 32, 
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.currency_bitcoin, color: Colors.white),
          ),
        ),
        title: Text(coin.name, 
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
        subtitle: Text(coin.symbol, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        
        trailing: SizedBox(
          width: 160, 
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Petit Graphique (Sparkline)
              Expanded(
                child: SizedBox(
                  height: 35,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: coin.sparkline.asMap().entries.map((e) {
                            return FlSpot(e.key.toDouble(), e.value);
                          }).toList(),
                          isCurved: true,
                          dotData: const FlDotData(show: false),
                          color: isPositive ? Colors.greenAccent : Colors.redAccent,
                          barWidth: 2,
                          belowBarData: BarAreaData(
                            show: true,
                            color: (isPositive ? Colors.greenAccent : Colors.redAccent).withValues(alpha: 0.1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Prix et Pourcentage
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("\$${coin.price.toStringAsFixed(2)}", 
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(
                    "${isPositive ? '+' : ''}${coin.change.toStringAsFixed(2)}%",
                    style: TextStyle(
                      color: isPositive ? Colors.greenAccent : Colors.redAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}