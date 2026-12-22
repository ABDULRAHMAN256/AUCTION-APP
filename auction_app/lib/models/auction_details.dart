import 'auction.dart';

class AuctionImage {
  final int imageId;
  final int assetId;
  final String filePath;
  final bool isPrimary;

  AuctionImage({
    required this.imageId,
    required this.assetId,
    required this.filePath,
    required this.isPrimary,
  });

  factory AuctionImage.fromJson(Map<String, dynamic> json) {
    return AuctionImage(
      imageId: json['image_id'] ?? 0,
      assetId: json['asset_id'] ?? 0,
      filePath: json['file_path'] ?? '',
      isPrimary: json['is_primary'] ?? false,
    );
  }
}

class AuctionDetails {
  final Auction auction;
  final List<AuctionImage> images;

  AuctionDetails({required this.auction, required this.images});

  factory AuctionDetails.fromJson(Map<String, dynamic> json) {
    // Accept both shapes:
    //   { "asset": {...}, "images": [...] }   (wrapped)
    //   { "asset_id": 1, "title": "...", ... } (plain asset)
    final assetJson = json['asset'] != null
        ? Map<String, dynamic>.from(json['asset'] as Map<String, dynamic>)
        : Map<String, dynamic>.from(json);

    final imageList = json['images'] as List? ?? [];

    // If the asset has image_url and no images list, keep it as one image
    if (imageList.isEmpty &&
        assetJson['image_url'] is String &&
        (assetJson['image_url'] as String).isNotEmpty) {
      return AuctionDetails(
        auction: Auction.fromJson(assetJson),
        images: [
          AuctionImage(
            imageId: 0,
            assetId: (assetJson['asset_id'] ?? 0) as int,
            filePath: assetJson['image_url'] as String,
            isPrimary: true,
          ),
        ],
      );
    }

    return AuctionDetails(
      auction: Auction.fromJson(assetJson),
      images: imageList
          .map(
            (image) => AuctionImage.fromJson(Map<String, dynamic>.from(image)),
          )
          .toList(),
    );
  }
}
