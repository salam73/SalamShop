// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 0;

  @override
  Product read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Product(
      number: fields[9] as int,
      name: fields[1] as String,
      categories: fields[2] as String,
      sizes: (fields[3] as List).cast<String>(),
      colors: (fields[4] as List).cast<String>(),
      description: fields[5] as String,
      images: (fields[6] as List).cast<String>(),
      price: (fields[7] as List).cast<String>(),
      video: fields[8] as String,
      id: fields[0] as String,
      shopname: fields[10] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.categories)
      ..writeByte(3)
      ..write(obj.sizes)
      ..writeByte(4)
      ..write(obj.colors)
      ..writeByte(5)
      ..write(obj.description)
      ..writeByte(6)
      ..write(obj.images)
      ..writeByte(7)
      ..write(obj.price)
      ..writeByte(8)
      ..write(obj.video)
      ..writeByte(9)
      ..write(obj.number)
      ..writeByte(10)
      ..write(obj.shopname);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
