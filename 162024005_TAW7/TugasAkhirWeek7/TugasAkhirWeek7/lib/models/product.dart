import 'package:json_annotation/json_annotation.dart';

part 'product.g.dart';

/// Model produk yang mengikuti struktur respons DummyJSON.
@JsonSerializable()
class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String thumbnail;
  @JsonKey(defaultValue: 'general')
  final String category;
  @JsonKey(defaultValue: 4.5)
  final double rating;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.thumbnail,
    this.category = 'general',
    this.rating = 4.5,
  });

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);

  Map<String, dynamic> toJson() => _$ProductToJson(this);

  Product copyWith({
    int? id,
    String? title,
    double? price,
    String? description,
    String? thumbnail,
    String? category,
    double? rating,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      description: description ?? this.description,
      thumbnail: thumbnail ?? this.thumbnail,
      category: category ?? this.category,
      rating: rating ?? this.rating,
    );
  }

  // Getter kompatibilitas agar komponen katalog dan keranjang lama tetap bisa digunakan.
  String get name => title;
  String get imageUrl => thumbnail;
}
