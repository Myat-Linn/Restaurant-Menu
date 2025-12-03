class MenuItem {
  final int? id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  MenuItem({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    // Robust parsing logic remains for data safety
    final rawPrice = json['price'];
    double parsedPrice;
    
    if (rawPrice is String) {
        parsedPrice = double.tryParse(rawPrice) ?? 0.0;
    } else if (rawPrice is num) {
        parsedPrice = rawPrice.toDouble();
    } else {
        parsedPrice = 0.0;
    }
  
    return MenuItem(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? 'No description provided.',
      price: parsedPrice,
      imageUrl: json['image_url'] ?? 'https://placehold.co/100',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'price': price,
    'image_url': imageUrl,
  };
}