import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/game_provider.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        title: const Text("Mağaza"),
        backgroundColor: const Color(0xFF2D2D44),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // REKLAMLARI KALDIR
          if (!game.isNoAdsPurchased)
            _buildShopItem(
              title: "Reklamları Kaldır",
              desc: "Zorunlu reklam yok + Ödülleri direkt al!",
              price: "₺59.99",
              icon: Icons.ad_units_outlined,
              color: Colors.redAccent,
              onBuy: () {
                // Burada gerçek InAppPurchase tetiklenmeli
                game.purchaseNoAds();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Reklamlar Kaldırıldı! Teşekkürler."),
                  ),
                );
              },
            ),

          // BAŞLANGIÇ PAKETİ
          _buildShopItem(
            title: "Başlangıç Paketi",
            // DÜZELTME BURADA YAPILDI: $ işareti \$ olarak yazıldı
            desc: "50.000\$ + 10 Yetenek Puanı + Pasif Gelir Bonusu",
            price: "₺29.99",
            icon: Icons.rocket_launch,
            color: Colors.purpleAccent,
            onBuy: () {
              game.purchaseStarterPack();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Başlangıç paketi alındı!")),
              );
            },
          ),

          // YETENEK PUANI
          _buildShopItem(
            title: "Yetenek Yığını",
            desc: "10 Yetenek Puanı",
            price: "₺19.99",
            icon: Icons.stars,
            color: Colors.amber,
            onBuy: () {
              game.purchaseSkillPoints();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Yetenek puanları eklendi!")),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildShopItem({
    required String title,
    required String desc,
    required String price,
    required IconData icon,
    required Color color,
    required VoidCallback onBuy,
  }) {
    return Card(
      color: const Color(0xFF2D2D44),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    desc,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white10),
              onPressed: onBuy,
              child: Text(
                price,
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
