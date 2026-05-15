class MusicModel {
  final String? id;
  final String title;
  final String? artist;
  final String url;
  final String? thumbnail;
  final String? category;
  final int? duration;

  MusicModel({
    this.id,
    required this.title,
    this.artist,
    required this.url,
    this.thumbnail,
    this.category,
    this.duration,
  });

  factory MusicModel.fromJson(Map<String, dynamic> json) {
    return MusicModel(
      id: json['_id'],
      title: json['title'] ?? 'Unknown Title',
      artist: json['artist'],
      url: json['url'] ?? '',
      thumbnail: json['thumbnail'],
      category: json['category'],
      duration: json['duration'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'artist': artist,
      'url': url,
      'thumbnail': thumbnail,
      'category': category,
      'duration': duration,
    };
  }
}
