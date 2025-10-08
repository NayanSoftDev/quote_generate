class QuoteModel {
  final String id;
  final String content;
  final String author;
  final List<String> tags;

  QuoteModel({
    required this.id,
    required this.content,
    required this.author,
    required this.tags,
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    return QuoteModel(
      id: json['_id'] ?? '',
      content: json['content'] ?? '',
      author: json['author'] ?? 'Unknown',
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'content': content,
      'author': author,
      'tags': tags,
    };
  }

  QuoteModel copyWith({
    String? id,
    String? content,
    String? author,
    List<String>? tags,
  }) {
    return QuoteModel(
      id: id ?? this.id,
      content: content ?? this.content,
      author: author ?? this.author,
      tags: tags ?? this.tags,
    );
  }
}