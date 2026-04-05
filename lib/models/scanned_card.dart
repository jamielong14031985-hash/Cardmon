class ScannedCard {
  final String id;
  final String name;
  final String setName;
  final String cardNumber;
  final String imageUrl;
  final double rawMarketPrice;

  ScannedCard({
    required this.id,
    required this.name,
    required this.setName,
    required this.cardNumber,
    required this.imageUrl,
    required this.rawMarketPrice,
  });
}