import 'package:hive/hive.dart';

part 'product.g.dart'; // generated file

@HiveType(typeId: 0)
class Product extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String categories;

  @HiveField(3)
  final List<String> sizes;

  @HiveField(4)
  final List<String> colors;

  @HiveField(5)
  final String description;

  @HiveField(6)
  final List<String> images;

  @HiveField(7)
  final List<String> price;

  @HiveField(8)
  final String video;
  @HiveField(9)
  final int number;

  @HiveField(10)
  final String shopname;

  Product({
    required this.number,
    required this.name,
    required this.categories,
    required this.sizes,
    required this.colors,
    required this.description,
    required this.images,
    required this.price,
    required this.video,
    required this.id,
    required this.shopname,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      number: json["Number"] is String
          ? int.tryParse(json["Number"]) ?? 0
          : json["Number"] ?? 0,
      name: json["Name"]?.toString() ?? "",
      categories: json["Categories"]?.toString() ?? "",
      sizes: json["Size"]
          .toString()
          .split(",")
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      colors: json["Color"]
          .toString()
          .split(",")
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty)
          .toList(),
      description: json["Discerption"]?.toString() ?? "",
      images: json["Image"]
          .toString()
          .split("\n")
          .map((url) => url.trim())
          .where((url) => url.isNotEmpty)
          .toList(),
      price: json["Price"]
          .toString()
          .split(",")
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty)
          .toList(),

      video: json["Video"]?.toString() ?? "",
      id: json["ProductId"]?.toString() ?? "", 
      shopname: json["shopname"]?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Number': number,
      'Name': name,
      'Categories': categories,
      'Size': sizes.join(', '),
      'Color': colors.join(', '),
      'Discerption': description,
      'Image': images.join('\n'),
      'Price': price.join(', '),
      'Video': video,
      'ProductId': id,
      'ShopName': shopname,
    };
  }
}
