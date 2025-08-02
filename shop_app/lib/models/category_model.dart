class Category {
  final int id;
  final String name;
  final String? imageUrl; // <--- تغییر ۱: این فیلد را Nullable کردیم
  final int? parentId;
  final List<Category> children;

  Category({
    required this.id,
    required this.name,
    this.imageUrl, // <--- تغییر ۲: دیگر Required نیست
    this.parentId,
    required this.children,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    final childrenData = json['children'] as List<dynamic>?;

    final List<Category> childrenList =
        childrenData != null
            ? childrenData
                .map((childJson) => Category.fromJson(childJson))
                .toList()
            : [];

    return Category(
      id: json['id'],
      name: json['name'],
      imageUrl:
          json['image'], // <--- تغییر ۳: حالا به درستی مقدار null را می‌پذیرد
      parentId: json['parent'],
      children: childrenList,
    );
  }
}
