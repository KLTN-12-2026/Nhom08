import 'package:hive/hive.dart';
import 'place.dart';
import 'media_item.dart';

class SpinHistoryAdapter extends TypeAdapter<SpinHistory> {
  @override
  final int typeId = 0;

  @override
  SpinHistory read(BinaryReader reader) {
    final hasDescription = reader.readBool();
    return SpinHistory(
      placeId: reader.readString(),
      placeName: reader.readString(),
      placeAddress: reader.readString(),
      latitude: reader.readDouble(),
      longitude: reader.readDouble(),
      spinTime: DateTime.parse(reader.readString()),
      placeDescription: hasDescription ? reader.readString() : null,
      images: List<String>.from(reader.readList()),
      rating: reader.readDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, SpinHistory obj) {
    writer.writeBool(obj.placeDescription != null);
    writer.writeString(obj.placeId);
    writer.writeString(obj.placeName);
    writer.writeString(obj.placeAddress);
    writer.writeDouble(obj.latitude);
    writer.writeDouble(obj.longitude);
    writer.writeString(obj.spinTime.toIso8601String());
    if (obj.placeDescription != null) {
      writer.writeString(obj.placeDescription!);
    }
    writer.writeList(obj.images);
    writer.writeDouble(obj.rating);
  }
}

class SpinHistory extends HiveObject {
  final String placeId;
  final String placeName;
  final String placeAddress;
  final double latitude;
  final double longitude;
  final DateTime spinTime;
  final String? placeDescription;
  final List<String> images;
  final double rating;

  SpinHistory({
    required this.placeId,
    required this.placeName,
    required this.placeAddress,
    required this.latitude,
    required this.longitude,
    required this.spinTime,
    this.placeDescription,
    this.images = const [],
    this.rating = 0.0,
  });

  factory SpinHistory.fromPlace(Place place) {
    return SpinHistory(
      placeId: place.id,
      placeName: place.name,
      placeAddress: place.address,
      latitude: place.latitude,
      longitude: place.longitude,
      spinTime: DateTime.now(),
      placeDescription: place.description,
      images: place.images.map((item) => item.getAbsoluteUrl()).toList(),
      rating: place.rating,
    );
  }

  Place toPlace() {
    return Place(
      id: placeId,
      name: placeName,
      description: placeDescription ?? '',
      address: placeAddress,
      latitude: latitude,
      longitude: longitude,
      rating: rating,
      images: images
          .asMap()
          .entries
          .map((entry) => MediaItem(id: entry.key, url: entry.value))
          .toList(),
      createdAt: spinTime,
      createdBy: null,
      isFavorited: false,
    );
  }
}
