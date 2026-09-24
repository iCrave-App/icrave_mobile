class InboundLikesResponse {
  final bool isVip;
  final int totalCount;
  final int page;
  final int limit;
  final List<InboundLike> likes;

  InboundLikesResponse({
    required this.isVip,
    required this.totalCount,
    required this.page,
    required this.limit,
    required this.likes,
  });

  factory InboundLikesResponse.fromJson(Map<String, dynamic> json) {
    return InboundLikesResponse(
      isVip: json['isVip'] ?? false,
      totalCount: json['totalCount'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      likes: (json['likes'] as List<dynamic>?)
              ?.map((e) => InboundLike.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class InboundLike {
  final String id;
  final String userId;
  final String name;
  final String? lastName;
  final int? age;
  final bool isVerified;
  final String? photo;
  final List<String> photos;
  final String? bio;
  final String? address;
  final String? gender;
  final bool isBlurred;
  final String interactionType;
  final bool hasNote;
  final String? comment;
  final String? voiceBioUrl;
  final int voiceBioDuration;
  final DateTime? likedAt;

  InboundLike({
    required this.id,
    required this.userId,
    required this.name,
    this.lastName,
    this.age,
    required this.isVerified,
    this.photo,
    this.photos = const [],
    this.bio,
    this.address,
    this.gender,
    required this.isBlurred,
    required this.interactionType,
    required this.hasNote,
    this.comment,
    this.voiceBioUrl,
    this.voiceBioDuration = 0,
    this.likedAt,
  });

  factory InboundLike.fromJson(Map<String, dynamic> json) {
    return InboundLike(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Someone',
      lastName: json['lastName']?.toString(),
      age: json['age'] as int?,
      isVerified: json['isVerified'] ?? false,
      photo: json['photo']?.toString(),
      photos: (json['photos'] as List<dynamic>?)?.map((p) => p.toString()).toList() ?? [],
      bio: json['bio']?.toString(),
      address: json['address']?.toString(),
      gender: json['gender']?.toString(),
      isBlurred: json['isBlurred'] ?? false,
      interactionType: json['interactionType']?.toString() ?? 'like',
      hasNote: json['hasNote'] ?? false,
      comment: json['comment']?.toString(),
      voiceBioUrl: json['voiceBioUrl']?.toString(),
      voiceBioDuration: (json['voiceBioDuration'] as num?)?.toInt() ?? 0,
      likedAt: json['likedAt'] != null ? DateTime.tryParse(json['likedAt'].toString()) : null,
    );
  }
}
