import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart' as app_models;
import '../models/post.dart';
import '../models/event.dart';
import '../models/chat.dart';
import '../constants/app_constants.dart';
import 'mock_data_service.dart';

class LocalService {
  static SharedPreferences? _prefs;

  // Initialize SharedPreferences
  static Future<void> _initPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }
  // Initialize data from mock if not already initialized
  static Future<void> _initializeDataIfNeeded() async {
    await _initPrefs();
    final isInitialized = _prefs!.getBool(AppConstants.isInitializedKey) ?? false;
    
    if (!isInitialized) {
      // Initialize with mock data
      await _savePosts(MockDataService.posts);
      await _saveEvents(MockDataService.events);
      await _saveQuestions(MockDataService.questions);
      await _saveStudyGroups(MockDataService.studyGroups);
      await _saveClubs(MockDataService.clubs);
      await _saveAnnouncements(MockDataService.announcements);
      await _saveLocations(MockDataService.locations);
      await _saveChats(MockDataService.chats);
      await _saveCarpools(MockDataService.carpools);
      await _saveLostFound(MockDataService.lostFound);
      await _saveUser(MockDataService.currentUser);
      await _prefs!.setBool(AppConstants.isInitializedKey, true);
    }
  }

  // Return current user
  static Future<app_models.User?> getCurrentUser() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    
    final userJson = _prefs!.getString(AppConstants.userKey);
    if (userJson != null) {
      return app_models.User.fromJson(json.decode(userJson));
    }
    return MockDataService.currentUser;
  }

  // Save user
  static Future<void> _saveUser(app_models.User user) async {
    await _initPrefs();
    await _prefs!.setString(AppConstants.userKey, json.encode(user.toJson()));
  }

  static Future<List<app_models.User>> getUsers() async {
    await _initPrefs();
    // Return empty list for now, can be extended later
    return Future.value([]);
  }

  static Future<app_models.User?> createUser(app_models.User user) async {
    await _initPrefs();
    await _saveUser(user);
    return user;
  }

  static Future<app_models.User?> updateUser(String userId, Map<String, dynamic> updates) async {
    await _initPrefs();
    final currentUser = await getCurrentUser();
    if (currentUser == null) return null;
    
    final updatedUser = currentUser.copyWith(
      name: updates['name'],
      email: updates['email'],
      phone: updates['phone'],
      major: updates['major'],
      year: updates['year'],
      interests: updates['interests'] != null ? List<String>.from(updates['interests']) : null,
    );
    
    await _saveUser(updatedUser);
    return updatedUser;
  }

  static Future<bool> testConnection() async {
    await _initPrefs();
    return _prefs != null;
  }

  static Future<void> testTables() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
  }

  // Helper methods to save/load data
  static Future<void> _savePosts(List<Post> posts) async {
    await _initPrefs();
    final postsJson = posts.map((p) => p.toJson()).toList();
    await _prefs!.setString(AppConstants.postsKey, json.encode(postsJson));
  }

  static Future<List<Post>> _loadPosts() async {
    await _initPrefs();
    final postsJson = _prefs!.getString(AppConstants.postsKey);
    if (postsJson != null) {
      final List<dynamic> decoded = json.decode(postsJson);
      return decoded.map((json) => Post.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> _saveEvents(List<Event> events) async {
    await _initPrefs();
    final eventsJson = events.map((e) => e.toJson()).toList();
    await _prefs!.setString(AppConstants.eventsKey, json.encode(eventsJson));
  }

  static Future<List<Event>> _loadEvents() async {
    await _initPrefs();
    final eventsJson = _prefs!.getString(AppConstants.eventsKey);
    if (eventsJson != null) {
      final List<dynamic> decoded = json.decode(eventsJson);
      return decoded.map((json) => Event.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> _saveQuestions(List<Question> questions) async {
    await _initPrefs();
    final questionsJson = questions.map((q) => q.toJson()).toList();
    await _prefs!.setString(AppConstants.questionsKey, json.encode(questionsJson));
  }

  static Future<List<Question>> _loadQuestions() async {
    await _initPrefs();
    final questionsJson = _prefs!.getString(AppConstants.questionsKey);
    if (questionsJson != null) {
      final List<dynamic> decoded = json.decode(questionsJson);
      return decoded.map((json) => Question.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> _saveStudyGroups(List<StudyGroup> groups) async {
    await _initPrefs();
    final groupsJson = groups.map((g) => g.toJson()).toList();
    await _prefs!.setString(AppConstants.studyGroupsKey, json.encode(groupsJson));
  }

  static Future<List<StudyGroup>> _loadStudyGroups() async {
    await _initPrefs();
    final groupsJson = _prefs!.getString(AppConstants.studyGroupsKey);
    if (groupsJson != null) {
      final List<dynamic> decoded = json.decode(groupsJson);
      return decoded.map((json) => StudyGroup.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> _saveClubs(List<Club> clubs) async {
    await _initPrefs();
    final clubsJson = clubs.map((c) => c.toJson()).toList();
    await _prefs!.setString(AppConstants.clubsKey, json.encode(clubsJson));
  }

  static Future<List<Club>> _loadClubs() async {
    await _initPrefs();
    final clubsJson = _prefs!.getString(AppConstants.clubsKey);
    if (clubsJson != null) {
      final List<dynamic> decoded = json.decode(clubsJson);
      return decoded.map((json) => Club.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> _saveAnnouncements(List<Announcement> announcements) async {
    await _initPrefs();
    final announcementsJson = announcements.map((a) => a.toJson()).toList();
    await _prefs!.setString(AppConstants.announcementsKey, json.encode(announcementsJson));
  }

  static Future<List<Announcement>> _loadAnnouncements() async {
    await _initPrefs();
    final announcementsJson = _prefs!.getString(AppConstants.announcementsKey);
    if (announcementsJson != null) {
      final List<dynamic> decoded = json.decode(announcementsJson);
      return decoded.map((json) => Announcement.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> _saveLocations(List<Location> locations) async {
    await _initPrefs();
    final locationsJson = locations.map((l) => l.toJson()).toList();
    await _prefs!.setString(AppConstants.locationsKey, json.encode(locationsJson));
  }

  static Future<List<Location>> _loadLocations() async {
    await _initPrefs();
    final locationsJson = _prefs!.getString(AppConstants.locationsKey);
    if (locationsJson != null) {
      final List<dynamic> decoded = json.decode(locationsJson);
      return decoded.map((json) => Location.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> _saveChats(List<Chat> chats) async {
    await _initPrefs();
    final chatsJson = chats.map((c) => c.toJson()).toList();
    await _prefs!.setString(AppConstants.chatsKey, json.encode(chatsJson));
  }

  static Future<List<Chat>> _loadChats() async {
    await _initPrefs();
    final chatsJson = _prefs!.getString(AppConstants.chatsKey);
    if (chatsJson != null) {
      final List<dynamic> decoded = json.decode(chatsJson);
      return decoded.map((json) => Chat.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> _saveCarpools(List<Carpool> carpools) async {
    await _initPrefs();
    final carpoolsJson = carpools.map((c) => c.toJson()).toList();
    await _prefs!.setString(AppConstants.carpoolsKey, json.encode(carpoolsJson));
  }

  static Future<List<Carpool>> _loadCarpools() async {
    await _initPrefs();
    final carpoolsJson = _prefs!.getString(AppConstants.carpoolsKey);
    if (carpoolsJson != null) {
      final List<dynamic> decoded = json.decode(carpoolsJson);
      return decoded.map((json) => Carpool.fromJson(json)).toList();
    }
    return [];
  }

  static Future<void> _saveLostFound(List<LostFound> items) async {
    await _initPrefs();
    final itemsJson = items.map((i) => i.toJson()).toList();
    await _prefs!.setString(AppConstants.lostFoundKey, json.encode(itemsJson));
  }

  static Future<List<LostFound>> _loadLostFound() async {
    await _initPrefs();
    final itemsJson = _prefs!.getString(AppConstants.lostFoundKey);
    if (itemsJson != null) {
      final List<dynamic> decoded = json.decode(itemsJson);
      return decoded.map((json) => LostFound.fromJson(json)).toList();
    }
    return [];
  }

  // Posts
  static Future<List<Post>> getPosts() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    return await _loadPosts();
  }

  static Future<Post?> createPost(String content, {String? imageBase64}) async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    
    final user = await getCurrentUser();
    if (user == null) return null;
    
    final newPost = Post(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      author: user.name,
      major: user.major,
      avatar: user.name.length >= 2 ? user.name.substring(0, 2).toUpperCase() : user.name.toUpperCase(),
      time: 'Vừa xong',
      content: content,
      imageBase64: imageBase64,
      likes: 0,
      comments: 0,
      shares: 0,
      liked: false,
      reactions: [],
      commentList: [],
    );
    
    final posts = await _loadPosts();
    posts.insert(0, newPost);
    await _savePosts(posts);
    return newPost;
  }

  static Future<bool> togglePostLike(String postId) async {
    await _initPrefs();
    final posts = await _loadPosts();
    final index = posts.indexWhere((p) => p.id == postId);
    
    if (index != -1) {
      final post = posts[index];
      final newLiked = !post.liked;
      final newLikes = newLiked 
          ? post.likes + 1 
          : (post.likes > 0 ? post.likes - 1 : 0);
      
      final updatedPost = post.copyWith(
        liked: newLiked,
        likes: newLikes,
      );
      posts[index] = updatedPost;
      await _savePosts(posts);
      return true;
    }
    return false;
  }

  // Add reaction to post
  static Future<bool> addReaction(String postId, String reactionType) async {
    await _initPrefs();
    final posts = await _loadPosts();
    final index = posts.indexWhere((p) => p.id == postId);
    
    if (index != -1) {
      final post = posts[index];
      final user = await getCurrentUser();
      if (user == null) return false;
      
      // Remove existing reaction from this user if any
      final updatedReactions = post.reactions.where((r) => r.userId != user.id).toList();
      
      // Add new reaction
      updatedReactions.add(Reaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: user.id,
        userName: user.name,
        type: reactionType,
      ));
      
      final updatedPost = post.copyWith(
        reactions: updatedReactions,
        likes: reactionType == 'like' ? post.likes + 1 : post.likes,
        liked: reactionType == 'like',
      );
      posts[index] = updatedPost;
      await _savePosts(posts);
      return true;
    }
    return false;
  }

  // Add comment to post
  static Future<Comment?> addComment(String postId, String content) async {
    await _initPrefs();
    final posts = await _loadPosts();
    final index = posts.indexWhere((p) => p.id == postId);
    
    if (index != -1) {
      final post = posts[index];
      final user = await getCurrentUser();
      if (user == null) return null;
      
      final newComment = Comment(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: user.id,
        userName: user.name,
        userAvatar: user.name.length >= 2 ? user.name.substring(0, 2).toUpperCase() : user.name.toUpperCase(),
        content: content,
        time: 'Vừa xong',
        likes: 0,
        liked: false,
      );
      
      final updatedComments = [...post.commentList, newComment];
      final updatedPost = post.copyWith(
        commentList: updatedComments,
        comments: updatedComments.length,
      );
      posts[index] = updatedPost;
      await _savePosts(posts);
      return newComment;
    }
    return null;
  }

  // Clubs, announcements, locations
  static Future<List<Map<String, dynamic>>> getClubs() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    final clubs = await _loadClubs();
    return clubs.map((c) => {
      'id': c.id,
      'name': c.name,
      'members': c.members,
      'category': c.category,
      'description': c.description,
      'active': c.active,
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getAnnouncements() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    final announcements = await _loadAnnouncements();
    return announcements.map((a) => {
      'id': a.id,
      'title': a.title,
      'department': a.department,
      'date': a.date,
      'priority': a.priority.index,
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getLocations() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    final locations = await _loadLocations();
    return locations.map((l) => {
      'id': l.id,
      'name': l.name,
      'type': l.type,
      'building': l.building,
      'floor': l.floor,
      'popular': l.popular,
    }).toList();
  }

  // Events
  static Future<List<Event>> getEvents() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    return await _loadEvents();
  }

  static Future<Event?> createEvent(Map<String, dynamic> eventData) async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    
    final user = await getCurrentUser();
    if (user == null) return null;
    
    final newEvent = Event(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: eventData['title'] ?? '',
      date: eventData['date'] ?? '',
      time: eventData['time'] ?? '',
      location: eventData['location'] ?? '',
      organizer: user.name,
      attendees: 0,
      category: eventData['category'] ?? '',
      image: eventData['image'] ?? '',
    );
    
    final events = await _loadEvents();
    events.insert(0, newEvent);
    await _saveEvents(events);
    return newEvent;
  }

  static Future<bool> joinEvent(String eventId) async {
    await _initPrefs();
    final events = await _loadEvents();
    final index = events.indexWhere((e) => e.id == eventId);
    
    if (index != -1) {
      final event = events[index];
      final updatedEvent = Event(
        id: event.id,
        title: event.title,
        date: event.date,
        time: event.time,
        location: event.location,
        organizer: event.organizer,
        attendees: event.attendees + 1,
        category: event.category,
        image: event.image,
      );
      events[index] = updatedEvent;
      await _saveEvents(events);
      return true;
    }
    return false;
  }

  static Future<bool> leaveEvent(String eventId) async {
    await _initPrefs();
    final events = await _loadEvents();
    final index = events.indexWhere((e) => e.id == eventId);
    
    if (index != -1) {
      final event = events[index];
      final updatedEvent = Event(
        id: event.id,
        title: event.title,
        date: event.date,
        time: event.time,
        location: event.location,
        organizer: event.organizer,
        attendees: event.attendees > 0 ? event.attendees - 1 : 0,
        category: event.category,
        image: event.image,
      );
      events[index] = updatedEvent;
      await _saveEvents(events);
      return true;
    }
    return false;
  }

  // Questions & StudyGroups
  static Future<List<Question>> getQuestions() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    return await _loadQuestions();
  }

  static Future<Question?> createQuestion(Map<String, dynamic> questionData) async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    
    final user = await getCurrentUser();
    if (user == null) return null;
    
    final newQuestion = Question(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      course: questionData['course'] ?? '',
      title: questionData['title'] ?? '',
      author: user.name,
      replies: 0,
      time: 'Vừa xong',
      solved: false,
    );
    
    final questions = await _loadQuestions();
    questions.insert(0, newQuestion);
    await _saveQuestions(questions);
    return newQuestion;
  }

  static Future<List<StudyGroup>> getStudyGroups() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    return await _loadStudyGroups();
  }

  static Future<StudyGroup?> createStudyGroup(Map<String, dynamic> groupData) async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    
    final newGroup = StudyGroup(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      course: groupData['course'] ?? '',
      name: groupData['name'] ?? '',
      members: 1,
      meetTime: groupData['meetTime'] ?? '',
      location: groupData['location'] ?? '',
    );
    
    final groups = await _loadStudyGroups();
    groups.insert(0, newGroup);
    await _saveStudyGroups(groups);
    return newGroup;
  }

  // Auth stubs
  static Future<bool> signUp(String email, String password, Map<String, dynamic> userData) async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    
    // Create new user from userData
    final newUser = app_models.User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: userData['name'] ?? '',
      studentId: userData['studentId'] ?? '',
      major: userData['major'] ?? '',
      year: userData['year'] ?? '',
      email: email,
      phone: userData['phone'] ?? '',
      interests: userData['interests'] != null ? List<String>.from(userData['interests']) : [],
      mutualFriends: 0,
    );
    
    await _saveUser(newUser);
    return true;
  }

  static Future<bool> signIn(String email, String password) async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    
    // For demo, check if user exists or create default
    final currentUser = await getCurrentUser();
    if (currentUser == null) {
      await _saveUser(MockDataService.currentUser);
    }
    
    return true;
  }

  static Future<void> signOut() async {
    await _initPrefs();
    // Don't clear data, just mark as logged out
    // In a real app, you might want to clear sensitive data
  }

  // Additional helper methods
  static Future<List<Chat>> getChats() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    return await _loadChats();
  }

  static Future<List<Carpool>> getCarpools() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    return await _loadCarpools();
  }

  static Future<List<LostFound>> getLostFound() async {
    await _initPrefs();
    await _initializeDataIfNeeded();
    return await _loadLostFound();
  }

  // Clear all data (useful for testing or reset)
  static Future<void> clearAllData() async {
    await _initPrefs();
    await _prefs!.clear();
  }
}
