// lib/models/banner_model.dart

class BannerModel {
  final int id;
  final String title;
  final String imageUrl;
  final String? linkUrl;

  BannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.linkUrl,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'],
      title: json['title'],
      imageUrl: json['image'],
      linkUrl: json['link_url'],
    );
  }
}
