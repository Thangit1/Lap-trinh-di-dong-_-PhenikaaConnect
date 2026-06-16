class Post {
  final String id;
  final String author;
  final String major;
  final String avatar;
  final String time;
  final String content;
  final String? imageBase64; // Lưu ảnh dạng base64
  final int likes;
  final int comments;
  final int shares;
  final bool liked;
  final List<Reaction> reactions; // Danh sách reactions
  final List<Comment> commentList; // Danh sách comments

  const Post({
    required this.id,
    required this.author,
    required this.major,
    required this.avatar,
    required this.time,
    required this.content,
    this.imageBase64,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.liked,
    this.reactions = const [],
    this.commentList = const [],
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] ?? '',
      author: json['author'] ?? '',
      major: json['major'] ?? '',
      avatar: json['avatar'] ?? '',
      time: json['time'] ?? '',
      content: json['content'] ?? '',
      imageBase64: json['imageBase64'],
      likes: json['likes'] ?? 0,
      comments: json['comments'] ?? 0,
      shares: json['shares'] ?? 0,
      liked: json['liked'] ?? false,
      reactions: (json['reactions'] as List<dynamic>?)
          ?.map((r) => Reaction.fromJson(r))
          .toList() ?? [],
      commentList: (json['commentList'] as List<dynamic>?)
          ?.map((c) => Comment.fromJson(c))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author': author,
      'major': major,
      'avatar': avatar,
      'time': time,
      'content': content,
      'imageBase64': imageBase64,
      'likes': likes,
      'comments': comments,
      'shares': shares,
      'liked': liked,
      'reactions': reactions.map((r) => r.toJson()).toList(),
      'commentList': commentList.map((c) => c.toJson()).toList(),
    };
  }

  Post copyWith({
    String? id,
    String? author,
    String? major,
    String? avatar,
    String? time,
    String? content,
    String? imageBase64,
    int? likes,
    int? comments,
    int? shares,
    bool? liked,
    List<Reaction>? reactions,
    List<Comment>? commentList,
  }) {
    return Post(
      id: id ?? this.id,
      author: author ?? this.author,
      major: major ?? this.major,
      avatar: avatar ?? this.avatar,
      time: time ?? this.time,
      content: content ?? this.content,
      imageBase64: imageBase64 ?? this.imageBase64,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      liked: liked ?? this.liked,
      reactions: reactions ?? this.reactions,
      commentList: commentList ?? this.commentList,
    );
  }
}

// Model cho Reaction
class Reaction {
  final String id;
  final String userId;
  final String userName;
  final String type; // 'like', 'love', 'haha', 'wow', 'sad', 'angry'

  const Reaction({
    required this.id,
    required this.userId,
    required this.userName,
    required this.type,
  });

  factory Reaction.fromJson(Map<String, dynamic> json) {
    return Reaction(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      type: json['type'] ?? 'like',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'type': type,
    };
  }
}

// Model cho Comment
class Comment {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String content;
  final String time;
  final int likes;
  final bool liked;

  const Comment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.content,
    required this.time,
    required this.likes,
    required this.liked,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userAvatar: json['userAvatar'] ?? '',
      content: json['content'] ?? '',
      time: json['time'] ?? '',
      likes: json['likes'] ?? 0,
      liked: json['liked'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'content': content,
      'time': time,
      'likes': likes,
      'liked': liked,
    };
  }

  Comment copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userAvatar,
    String? content,
    String? time,
    int? likes,
    bool? liked,
  }) {
    return Comment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      content: content ?? this.content,
      time: time ?? this.time,
      likes: likes ?? this.likes,
      liked: liked ?? this.liked,
    );
  }
}

class Question {
  final String id;
  final String course;
  final String title;
  final String author;
  final int replies;
  final String time;
  final bool solved;

  const Question({
    required this.id,
    required this.course,
    required this.title,
    required this.author,
    required this.replies,
    required this.time,
    required this.solved,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] ?? '',
      course: json['course'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      replies: json['replies'] ?? 0,
      time: json['time'] ?? '',
      solved: json['solved'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course': course,
      'title': title,
      'author': author,
      'replies': replies,
      'time': time,
      'solved': solved,
    };
  }
}

class StudyGroup {
  final String id;
  final String course;
  final String name;
  final int members;
  final String meetTime;
  final String location;

  const StudyGroup({
    required this.id,
    required this.course,
    required this.name,
    required this.members,
    required this.meetTime,
    required this.location,
  });

  factory StudyGroup.fromJson(Map<String, dynamic> json) {
    return StudyGroup(
      id: json['id'] ?? '',
      course: json['course'] ?? '',
      name: json['name'] ?? '',
      members: json['members'] ?? 0,
      meetTime: json['meetTime'] ?? '',
      location: json['location'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course': course,
      'name': name,
      'members': members,
      'meetTime': meetTime,
      'location': location,
    };
  }
}
