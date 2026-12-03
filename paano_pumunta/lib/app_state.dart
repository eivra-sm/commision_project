import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RideStep {
  final String startPoint;
  final String dropOffPoint;
  final int modeIndex;
  final String? trainLine;
  final String? stationFrom;
  final String? stationTo;
  final String? signboard;
  final double fare;
  final String travelTime;
  final List<Uint8List> images;

  RideStep({
    required this.startPoint,
    required this.dropOffPoint,
    required this.modeIndex,
    this.trainLine,
    this.stationFrom,
    this.stationTo,
    this.signboard,
    required this.fare,
    required this.travelTime,
    this.images = const [],
  });

  Map<String, dynamic> toJson() => {
    'startPoint': startPoint,
    'dropOffPoint': dropOffPoint,
    'modeIndex': modeIndex,
    'trainLine': trainLine,
    'stationFrom': stationFrom,
    'stationTo': stationTo,
    'signboard': signboard,
    'fare': fare,
    'travelTime': travelTime,
    'images': images.map((b) => base64Encode(b)).toList(),
  };

  factory RideStep.fromJson(Map<String, dynamic> j) => RideStep(
    startPoint: j['startPoint'] ?? '',
    dropOffPoint: j['dropOffPoint'] ?? '',
    modeIndex: j['modeIndex'] ?? 1,
    trainLine: j['trainLine'],
    stationFrom: j['stationFrom'],
    stationTo: j['stationTo'],
    signboard: j['signboard'],
    fare: (j['fare'] as num?)?.toDouble() ?? 0.0,
    travelTime: j['travelTime'] ?? '00:15',
    images: (j['images'] as List<dynamic>? ?? [])
        .map((s) => base64Decode(s as String))
        .toList(),
  );
}

extension RideStepHelpers on RideStep {
  bool get isTrain => modeIndex == 0;
}

class CommuteRoute {
  final String id;
  final String ownerUsername;
  final String from;
  final String to;
  final List<RideStep> rides;
  final List<LatLng> routePoints;
  int likes;
  bool liked;
  int sharedCount;

  CommuteRoute({
    required this.id,
    required this.ownerUsername,
    required this.from,
    required this.to,
    required this.rides,
    required this.routePoints,
    this.likes = 1,
    this.liked = false,
    this.sharedCount = 1,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'ownerUsername': ownerUsername,
    'from': from,
    'to': to,
    'rides': rides.map((r) => r.toJson()).toList(),
    'routePoints': routePoints
        .map((p) => {'lat': p.latitude, 'lng': p.longitude})
        .toList(),
    'likes': likes,
    'liked': liked,
    'sharedCount': sharedCount,
  };

  factory CommuteRoute.fromJson(Map<String, dynamic> j) => CommuteRoute(
    id: j['id'] ?? '',
    ownerUsername: j['ownerUsername'] ?? 'admin',
    from: j['from'] ?? '',
    to: j['to'] ?? '',
    rides: (j['rides'] as List<dynamic>? ?? [])
        .map((r) => RideStep.fromJson(r as Map<String, dynamic>))
        .toList(),
    routePoints: (j['routePoints'] as List<dynamic>? ?? [])
        .map(
          (p) => LatLng(
            (p['lat'] as num).toDouble(),
            (p['lng'] as num).toDouble(),
          ),
        )
        .toList(),
    likes: j['likes'] ?? 1,
    liked: j['liked'] ?? false,
    sharedCount: j['sharedCount'] ?? 1,
  );

  double get totalFare => rides.fold(0.0, (sum, r) => sum + r.fare);

  String get summaryModes {
    const names = ['TRAIN', 'JEEPNEY', 'BUS', 'UV EXPRESS', 'TRICYCLE', 'WALK'];
    return rides.map((r) => names[r.modeIndex]).toSet().join(', ');
  }

  String get signboardsSummary {
    final boards = rides
        .map(
          (r) => r.isTrain
              ? '${r.trainLine ?? ''} (${r.stationFrom} - ${r.stationTo})'
              : (r.signboard ?? ''),
        )
        .where((s) => s.trim().isNotEmpty)
        .toList();
    return boards.isEmpty ? 'Standard Route' : boards.join(' • ');
  }

  String get totalDurationLabel {
    if (rides.isEmpty) return '0m';
    int totalMinutes = 0;
    for (final r in rides) {
      final parts = r.travelTime
          .split(':')
          .map((e) => int.tryParse(e) ?? 0)
          .toList();
      if (parts.length >= 2) {
        totalMinutes += parts[0] * 60 + parts[1];
      }
    }
    if (totalMinutes <= 0) return rides.first.travelTime;
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (h > 0 && m > 0) return '${h}h ${m}m';
    if (h > 0) return '${h}h';
    return '${m}m';
  }

  List<Uint8List> get allPhotos => rides.expand((r) => r.images).toList();
}

class CommentReply {
  final String id;
  final String user;
  final String text;
  final String time;
  final String? sharedRouteId;
  int likes;
  bool liked;

  CommentReply({
    required this.id,
    required this.user,
    required this.text,
    required this.time,
    this.sharedRouteId,
    this.likes = 0,
    this.liked = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user': user,
    'text': text,
    'time': time,
    'sharedRouteId': sharedRouteId,
    'likes': likes,
    'liked': liked,
  };

  factory CommentReply.fromJson(Map<String, dynamic> j) => CommentReply(
    id: j['id'] ?? '',
    user: j['user'] ?? '',
    text: j['text'] ?? '',
    time: j['time'] ?? '',
    sharedRouteId: j['sharedRouteId'],
    likes: j['likes'] ?? 0,
    liked: j['liked'] ?? false,
  );
}

class CommunityComment {
  final String id;
  final String postId;
  final String user;
  final String text;
  final String time;
  final String? sharedRouteId;
  int likes;
  bool liked;
  final List<CommentReply> replies;

  CommunityComment({
    required this.id,
    required this.postId,
    required this.user,
    required this.text,
    required this.time,
    this.sharedRouteId,
    this.likes = 0,
    this.liked = false,
    List<CommentReply>? replies,
  }) : replies = replies ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'postId': postId,
    'user': user,
    'text': text,
    'time': time,
    'sharedRouteId': sharedRouteId,
    'likes': likes,
    'liked': liked,
    'replies': replies.map((r) => r.toJson()).toList(),
  };

  factory CommunityComment.fromJson(Map<String, dynamic> j) => CommunityComment(
    id: j['id'] ?? '',
    postId: j['postId'] ?? '',
    user: j['user'] ?? '',
    text: j['text'] ?? '',
    time: j['time'] ?? '',
    sharedRouteId: j['sharedRouteId'],
    likes: j['likes'] ?? 0,
    liked: j['liked'] ?? false,
    replies: (j['replies'] as List<dynamic>? ?? [])
        .map((r) => CommentReply.fromJson(r as Map<String, dynamic>))
        .toList(),
  );
}

class CommunityPost {
  final String id;
  final String user;
  final String time;
  final String text;
  int likes;
  bool liked;
  final List<CommunityComment> comments;

  CommunityPost({
    required this.id,
    required this.user,
    required this.time,
    required this.text,
    this.likes = 0,
    this.liked = false,
    List<CommunityComment>? comments,
  }) : comments = comments ?? [];

  int get totalCommentCount =>
      comments.length + comments.fold(0, (s, c) => s + c.replies.length);

  Map<String, dynamic> toJson() => {
    'id': id,
    'user': user,
    'time': time,
    'text': text,
    'likes': likes,
    'liked': liked,
    'comments': comments.map((c) => c.toJson()).toList(),
  };

  factory CommunityPost.fromJson(Map<String, dynamic> j) => CommunityPost(
    id: j['id'] ?? '',
    user: j['user'] ?? '',
    time: j['time'] ?? '',
    text: j['text'] ?? '',
    likes: j['likes'] ?? 0,
    liked: j['liked'] ?? false,
    comments: (j['comments'] as List<dynamic>? ?? [])
        .map((c) => CommunityComment.fromJson(c as Map<String, dynamic>))
        .toList(),
  );
}

class AppState extends ChangeNotifier {
  static final AppState instance = AppState._();
  AppState._() {
    _seedInitialData();
    _loadFromDisk();
  }

  String currentUsername = 'admin';
  String displayName = 'Commuter1001';
  Uint8List? profileImageBytes;
  bool isPremium = false;

  ThemeMode themeMode = ThemeMode.dark;
  bool notificationsEnabled = true;

  final List<CommuteRoute> allRoutes = [];
  final Set<String> savedRouteIds = {};
  final List<CommuteRoute> commuteHistory = [];
  final List<CommunityPost> posts = [];

  Future<void> _loadFromDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedTheme = prefs.getString('themeMode');
      if (savedTheme != null) {
        themeMode = ThemeMode.values.firstWhere(
          (m) => m.name == savedTheme,
          orElse: () => ThemeMode.dark,
        );
      }

      notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
      isPremium = prefs.getBool('isPremium') ?? false;
      displayName = prefs.getString('displayName') ?? displayName;

      final savedAvatar = prefs.getString('profileImageBytes');
      if (savedAvatar != null && savedAvatar.isNotEmpty) {
        profileImageBytes = base64Decode(savedAvatar);
      }

      final routesJson = prefs.getString('allRoutes');
      if (routesJson != null) {
        final decoded = jsonDecode(routesJson) as List<dynamic>;
        allRoutes
          ..clear()
          ..addAll(
            decoded.map(
              (e) => CommuteRoute.fromJson(e as Map<String, dynamic>),
            ),
          );
      }

      final savedIds = prefs.getStringList('savedRouteIds');
      if (savedIds != null) {
        savedRouteIds
          ..clear()
          ..addAll(savedIds);
      }

      final historyIds = prefs.getStringList('commuteHistoryIds');
      if (historyIds != null) {
        commuteHistory.clear();
        for (final id in historyIds) {
          final found = getRouteById(id);
          if (found != null) commuteHistory.add(found);
        }
      }

      final postsJson = prefs.getString('posts');
      if (postsJson != null) {
        final decoded = jsonDecode(postsJson) as List<dynamic>;
        posts
          ..clear()
          ..addAll(
            decoded.map(
              (e) => CommunityPost.fromJson(e as Map<String, dynamic>),
            ),
          );
      }

      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveToDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeMode', themeMode.name);
      await prefs.setBool('notificationsEnabled', notificationsEnabled);
      await prefs.setBool('isPremium', isPremium);
      await prefs.setString('displayName', displayName);
      if (profileImageBytes != null) {
        await prefs.setString(
          'profileImageBytes',
          base64Encode(profileImageBytes!),
        );
      }
      await prefs.setString(
        'allRoutes',
        jsonEncode(allRoutes.map((r) => r.toJson()).toList()),
      );
      await prefs.setStringList('savedRouteIds', savedRouteIds.toList());
      await prefs.setStringList(
        'commuteHistoryIds',
        commuteHistory.map((r) => r.id).toList(),
      );
      await prefs.setString(
        'posts',
        jsonEncode(posts.map((p) => p.toJson()).toList()),
      );
    } catch (_) {}
  }

  void _seedInitialData() {
    final defaultRoute = CommuteRoute(
      id: 'route_default_1',
      ownerUsername: 'admin',
      from: 'FEU Manila',
      to: 'SM Fairview',
      likes: 50,
      sharedCount: 5,
      routePoints: const [
        LatLng(14.6038, 120.9896),
        LatLng(14.6349, 121.0298),
        LatLng(14.7344, 121.0586),
      ],
      rides: [
        RideStep(
          startPoint: 'Nicanor Reyes St., Sampaloc',
          dropOffPoint: 'España Ave. Bus Stop',
          modeIndex: 5,
          fare: 0,
          travelTime: '00:05',
        ),
        RideStep(
          startPoint: 'España Ave.',
          dropOffPoint: 'SM Fairview',
          modeIndex: 2,
          signboard: 'SM Fairview, Palmera Tungko',
          fare: 45.0,
          travelTime: '01:25',
        ),
      ],
    );

    final bgcRoute = CommuteRoute(
      id: 'route_default_2',
      ownerUsername: 'Commuter_1020',
      from: 'España',
      to: 'BGC Uptown Mall',
      likes: 32,
      sharedCount: 8,
      routePoints: const [
        LatLng(14.6085, 120.9922),
        LatLng(14.5794, 121.0359),
        LatLng(14.5565, 121.0544),
      ],
      rides: [
        RideStep(
          startPoint: 'España Blvd.',
          dropOffPoint: 'MRT-3 Quezon Ave. Station',
          modeIndex: 3,
          signboard: 'SM North / Quezon Ave',
          fare: 20.0,
          travelTime: '00:25',
        ),
        RideStep(
          startPoint: 'Quezon Ave. Station',
          dropOffPoint: 'Guadalupe Station',
          modeIndex: 0,
          trainLine: 'MRT-3',
          stationFrom: 'Quezon Avenue',
          stationTo: 'Guadalupe',
          fare: 24.0,
          travelTime: '00:25',
        ),
        RideStep(
          startPoint: 'Guadalupe Jeep Terminal',
          dropOffPoint: 'Uptown Mall BGC',
          modeIndex: 1,
          signboard: 'Gate 3 / Fort Bonifacio',
          fare: 15.0,
          travelTime: '00:15',
        ),
      ],
    );

    allRoutes.addAll([defaultRoute, bgcRoute]);

    posts.addAll([
      CommunityPost(
        id: 'post_1',
        user: 'Commuter_1001',
        time: '5h ago',
        text: 'Paano pumunta from FEU Manila to SM Fairview?',
        likes: 30,
        comments: [
          CommunityComment(
            id: 'c_1',
            postId: 'post_1',
            user: 'Commuter_1020',
            text: 'Check this route po if it works for you.',
            time: '4h ago',
            sharedRouteId: 'route_default_1',
            likes: 17,
          ),
          CommunityComment(
            id: 'c_2',
            postId: 'post_1',
            user: 'Commuter_1021',
            text: 'Sakay po kayo sa Lerma banda either bus, UV, or jeep.',
            time: '3h ago',
            likes: 2,
          ),
        ],
      ),
      CommunityPost(
        id: 'post_2',
        user: 'Commuter_1002',
        time: '6h ago',
        text: 'hello po! paano makapunta from España to BGC Uptown Mall? tyia ++ BGC Uptown to SM Fairview',
        likes: 3,
      ),
      CommunityPost(
        id: 'post_3',
        user: 'Commuter_1003',
        time: '8h ago',
        text: 'hello po. paano po pumunta from pureza to sm manila? alternative po sana sa LRT commute. thanks',
        likes: 8,
      ),
    ]);
  }

  void loginUser(String username, {String? customDisplayName}) {
    currentUsername = username;
    displayName = customDisplayName ?? username;
    _saveToDisk();
    notifyListeners();
  }

  void updateProfile({String? newDisplayName, Uint8List? newAvatarBytes}) {
    if (newDisplayName != null && newDisplayName.trim().isNotEmpty) {
      displayName = newDisplayName.trim();
    }
    if (newAvatarBytes != null) {
      profileImageBytes = newAvatarBytes;
    }
    _saveToDisk();
    notifyListeners();
  }

  void activatePremium() {
    isPremium = true;
    _saveToDisk();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    _saveToDisk();
    notifyListeners();
  }

  void toggleNotifications(bool enabled) {
    notificationsEnabled = enabled;
    _saveToDisk();
    notifyListeners();
  }

  CommuteRoute? getRouteById(String? id) {
    if (id == null) return null;
    for (final r in allRoutes) {
      if (r.id == id) return r;
    }
    return null;
  }

  List<CommuteRoute> get mySharedRoutes =>
      allRoutes.where((r) => r.ownerUsername == currentUsername).toList();

  List<CommuteRoute> get savedRoutes =>
      allRoutes.where((r) => savedRouteIds.contains(r.id)).toList();

  bool isRouteSaved(String routeId) => savedRouteIds.contains(routeId);

  void toggleSaveRoute(CommuteRoute route) {
    if (savedRouteIds.contains(route.id)) {
      savedRouteIds.remove(route.id);
    } else {
      savedRouteIds.add(route.id);
      recordHistory(route);
    }
    _saveToDisk();
    notifyListeners();
  }

  void toggleLikeRoute(CommuteRoute route) {
    route.liked = !route.liked;
    route.likes += route.liked ? 1 : -1;
    _saveToDisk();
    notifyListeners();
  }

  void recordHistory(CommuteRoute route) {
    commuteHistory.removeWhere((r) => r.id == route.id);
    commuteHistory.insert(0, route);
    _saveToDisk();
    notifyListeners();
  }

  void saveOrUpdateSharedRoute(CommuteRoute route) {
    final idx = allRoutes.indexWhere((r) => r.id == route.id);
    if (idx >= 0) {
      allRoutes[idx] = route;
    } else {
      allRoutes.insert(0, route);
    }
    _saveToDisk();
    notifyListeners();
  }

  // List<CommuteRoute> searchRoutes(String from, String to) {
  //   final f = from.trim().toLowerCase();
  //   final t = to.trim().toLowerCase();

  //   if (f.isEmpty && t.isEmpty) {
  //     return List.unmodifiable(allRoutes);
  //   }

  //   return allRoutes.where((r) {
  //     final routeFrom = r.from.toLowerCase();
  //     final routeTo = r.to.toLowerCase();
  //     final matchFrom =
  //         f.isEmpty || routeFrom.contains(f) || f.contains(routeFrom);
  //     final matchTo = t.isEmpty || routeTo.contains(t) || t.contains(routeTo);
  //     return matchFrom && matchTo;
  //   }).toList();
  // }
  List<CommuteRoute> searchRoutes(String from, String to) {
    final f = from.trim().toLowerCase();
    final t = to.trim().toLowerCase();

    if (f.isEmpty && t.isEmpty) {
      return List.unmodifiable(allRoutes);
    }

    String cleanQuery(String q) =>
        q.replaceAll(RegExp(r'\([^)]*\)'), '').trim();

    final cf = cleanQuery(f);
    final ct = cleanQuery(t);

    return allRoutes.where((r) {
      final searchablePlaces = <String>[
        r.from.toLowerCase(),
        r.to.toLowerCase(),
        for (final ride in r.rides) ...[
          ride.startPoint.toLowerCase(),
          ride.dropOffPoint.toLowerCase(),
          if (ride.stationFrom != null) ride.stationFrom!.toLowerCase(),
          if (ride.stationTo != null) ride.stationTo!.toLowerCase(),
          if (ride.signboard != null) ride.signboard!.toLowerCase(),
        ],
      ].where((s) => s.isNotEmpty).toList();

      final routeFrom = r.from.toLowerCase();
      final routeTo = r.to.toLowerCase();

      final matchFrom =
          cf.isEmpty ||
          routeFrom.contains(cf) ||
          cf.contains(routeFrom) ||
          searchablePlaces.any((p) => p.contains(cf) || cf.contains(p));
      final matchTo =
          ct.isEmpty ||
          routeTo.contains(ct) ||
          ct.contains(routeTo) ||
          searchablePlaces.any((p) => p.contains(ct) || ct.contains(p));

      return matchFrom && matchTo;
    }).toList();
  }

  void addPost(String text) {
    posts.insert(
      0,
      CommunityPost(
        id: 'post_${DateTime.now().millisecondsSinceEpoch}',
        user: displayName,
        time: 'Just now',
        text: text,
      ),
    );
    _saveToDisk();
    notifyListeners();
  }

  void toggleLikePost(CommunityPost post) {
    post.liked = !post.liked;
    post.likes += post.liked ? 1 : -1;
    _saveToDisk();
    notifyListeners();
  }

  void addComment(CommunityPost post, String text, {String? sharedRouteId}) {
    post.comments.add(
      CommunityComment(
        id: 'comment_${DateTime.now().millisecondsSinceEpoch}',
        postId: post.id,
        user: displayName,
        text: text,
        time: 'Just now',
        sharedRouteId: sharedRouteId,
      ),
    );
    _saveToDisk();
    notifyListeners();
  }

  void addReply(
    CommunityComment comment,
    String text, {
    String? sharedRouteId,
  }) {
    comment.replies.add(
      CommentReply(
        id: 'reply_${DateTime.now().millisecondsSinceEpoch}',
        user: displayName,
        text: text,
        time: 'Just now',
        sharedRouteId: sharedRouteId,
      ),
    );
    _saveToDisk();
    notifyListeners();
  }

  void toggleLikeComment(CommunityComment comment) {
    comment.liked = !comment.liked;
    comment.likes += comment.liked ? 1 : -1;
    _saveToDisk();
    notifyListeners();
  }

  void toggleLikeReply(CommentReply reply) {
    reply.liked = !reply.liked;
    reply.likes += reply.liked ? 1 : -1;
    _saveToDisk();
    notifyListeners();
  }

  List<CommunityPost> get myPosts => posts
      .where((p) => p.user == displayName || p.user == currentUsername)
      .toList();

  List<CommunityComment> get myComments {
    final result = <CommunityComment>[];
    for (final p in posts) {
      for (final c in p.comments) {
        if (c.user == displayName || c.user == currentUsername) {
          result.add(c);
        }
      }
    }
    return result;
  }
}
