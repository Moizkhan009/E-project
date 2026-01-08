class Product {
  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final String imageUrl;
  final List<String> certifications;
  final double carbonSaved;
  final bool isAvailable;
  final String link;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.certifications,
    required this.carbonSaved,
    this.isAvailable = true,
    required this.link,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'imageUrl': imageUrl,
      'certifications': certifications,
      'carbonSaved': carbonSaved,
      'isAvailable': isAvailable,
      'link': link,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      certifications: List<String>.from(map['certifications'] ?? []),
      carbonSaved: (map['carbonSaved'] ?? 0).toDouble(),
      isAvailable: map['isAvailable'] ?? true,
      link: map['link'] ?? '',
    );
  }
}

// Product Categories
class ProductCategory {
  static const String reusable = 'Reusable';
  static const String organic = 'Organic';
  static const String energyEfficient = 'Energy Efficient';
  static const String zeroWaste = 'Zero Waste';
  static const String recycled = 'Recycled';
  
  static List<String> get all => [
    reusable,
    organic,
    energyEfficient,
    zeroWaste,
    recycled,
  ];
}

// Sample products for demo
class SampleProducts {
  static List<Product> get products => [
    Product(
      id: '1',
      name: 'Reusable Water Bottle',
      description: 'Stainless steel, BPA-free, keeps drinks cold for 24 hours',
      category: ProductCategory.reusable,
      price: 25.99,
      imageUrl: 'https://via.placeholder.com/300x300/2ECC71/FFFFFF?text=Water+Bottle',
      certifications: ['BPA-Free', 'Food Safe'],
      carbonSaved: 2.5,
      link: 'https://example.com/water-bottle',
    ),
    Product(
      id: '2',
      name: 'Bamboo Toothbrush Set',
      description: 'Biodegradable, compostable handle, soft bristles',
      category: ProductCategory.zeroWaste,
      price: 12.99,
      imageUrl: 'https://via.placeholder.com/300x300/27AE60/FFFFFF?text=Toothbrush',
      certifications: ['Biodegradable', 'Vegan'],
      carbonSaved: 0.5,
      link: 'https://example.com/toothbrush',
    ),
    Product(
      id: '3',
      name: 'LED Light Bulbs Pack',
      description: 'Energy efficient, lasts 25,000 hours, saves 80% energy',
      category: ProductCategory.energyEfficient,
      price: 19.99,
      imageUrl: 'https://via.placeholder.com/300x300/3498DB/FFFFFF?text=LED+Bulbs',
      certifications: ['Energy Star', 'CE Certified'],
      carbonSaved: 10.0,
      link: 'https://example.com/led-bulbs',
    ),
    Product(
      id: '4',
      name: 'Organic Cotton Tote Bag',
      description: 'Fair trade, reusable, machine washable',
      category: ProductCategory.organic,
      price: 15.99,
      imageUrl: 'https://via.placeholder.com/300x300/F39C12/FFFFFF?text=Tote+Bag',
      certifications: ['Organic', 'Fair Trade'],
      carbonSaved: 1.0,
      link: 'https://example.com/tote-bag',
    ),
    Product(
      id: '5',
      name: 'Solar Phone Charger',
      description: 'Portable, weather-resistant, charges 2 devices',
      category: ProductCategory.energyEfficient,
      price: 39.99,
      imageUrl: 'https://via.placeholder.com/300x300/E74C3C/FFFFFF?text=Solar+Charger',
      certifications: ['CE', 'RoHS'],
      carbonSaved: 5.0,
      link: 'https://example.com/solar-charger',
    ),
    Product(
      id: '6',
      name: 'Beeswax Food Wraps',
      description: 'Replace plastic wrap, washable, reusable up to 1 year',
      category: ProductCategory.zeroWaste,
      price: 18.99,
      imageUrl: 'https://via.placeholder.com/300x300/9B59B6/FFFFFF?text=Food+Wraps',
      certifications: ['Organic', 'Compostable'],
      carbonSaved: 1.5,
      link: 'https://example.com/food-wraps',
    ),
  ];
}