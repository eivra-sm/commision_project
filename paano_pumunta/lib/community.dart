import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_state.dart';
import 'common.dart';
import 'route_screens.dart';

class PostCard extends StatelessWidget {
  final CommunityPost post;
  final VoidCallback onLike;
  final VoidCallback? onComment;
  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    this.onComment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ThemeColors.card(context),
      padding: const EdgeInsets.fromLTRB(24, 18, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Avatar(size: 38),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.user,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    post.time,
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            post.text,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 12.5),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: onLike,
                child: Row(
                  children: [
                    Icon(
                      Icons.thumb_up_alt,
                      size: 18,
                      color: post.liked ? C.lime : C.cyan,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${post.likes}',
                      style: GoogleFonts.poppins(color: C.cyan, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              InkWell(
                onTap: onComment,
                child: Row(
                  children: [
                    const Icon(Icons.chat_bubble, size: 18, color: C.lime),
                    const SizedBox(width: 4),
                    Text(
                      '${post.totalCommentCount}',
                      style: GoogleFonts.poppins(color: C.lime, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  Future<void> _newPost() async {
    final c = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.card,
        title: Text(
          'Ask the community',
          style: GoogleFonts.poppins(
            color: C.lime,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLines: 3,
          style: GoogleFonts.poppins(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Paano pumunta...?',
            hintStyle: TextStyle(color: Colors.white54),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Post'),
          ),
        ],
      ),
    );
    if (text != null && text.isNotEmpty) {
      AppState.instance.addPost(text);
    }
    Future.delayed(const Duration(milliseconds: 350), c.dispose);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final posts = AppState.instance.posts;
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: _newPost,
            backgroundColor: C.field,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.add, size: 32),
          ),
          body: Column(
            children: [
              const TopBar(),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.only(bottom: 90),
                  itemCount: posts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 2),
                  itemBuilder: (_, i) => PostCard(
                    post: posts[i],
                    onLike: () => AppState.instance.toggleLikePost(posts[i]),
                    onComment: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CommentsScreen(post: posts[i]),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class CommentsScreen extends StatefulWidget {
  final CommunityPost post;
  const CommentsScreen({super.key, required this.post});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final _input = TextEditingController();
  CommunityComment? _replyingTo;
  CommuteRoute? _attachedRoute;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _pickRouteToAttach() async {
    final routes = AppState.instance.allRoutes;
    final picked = await showModalBottomSheet<CommuteRoute>(
      context: context,
      backgroundColor: C.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Attach a Shared Route',
              style: GoogleFonts.poppins(
                color: C.lime,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: routes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final r = routes[i];
                  return InkWell(
                    onTap: () => Navigator.pop(ctx, r),
                    child: DarkCard(
                      color: C.card2,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.route, color: C.cyan),
                          const SizedBox(width: 10),
                          Expanded(
                            child: RouteHeading(
                              from: r.from,
                              to: r.to,
                              color: Colors.white,
                              size: 13,
                            ),
                          ),
                          Text(
                            '₱${r.totalFare.toStringAsFixed(0)}',
                            style: GoogleFonts.poppins(
                              color: C.lime,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (picked != null) {
      setState(() => _attachedRoute = picked);
    }
  }

  void _send() {
    final t = _input.text.trim();
    if (t.isEmpty && _attachedRoute == null) return;

    final body = t.isEmpty ? 'Check out this route!' : t;

    if (_replyingTo != null) {
      AppState.instance.addReply(
        _replyingTo!,
        body,
        sharedRouteId: _attachedRoute?.id,
      );
    } else {
      AppState.instance.addComment(
        widget.post,
        body,
        sharedRouteId: _attachedRoute?.id,
      );
    }

    setState(() {
      _input.clear();
      _replyingTo = null;
      _attachedRoute = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        return Scaffold(
          body: Column(
            children: [
              const TopBar(),
              PostCard(
                post: p,
                onLike: () => AppState.instance.toggleLikePost(p),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 6),
                  decoration: const BoxDecoration(
                    color: C.card,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    itemCount: p.comments.length,
                    itemBuilder: (_, i) => _commentTile(p.comments[i]),
                  ),
                ),
              ),
              if (_replyingTo != null || _attachedRoute != null)
                Container(
                  color: C.card2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      if (_replyingTo != null)
                        Expanded(
                          child: Text(
                            'Replying to @${_replyingTo!.user}',
                            style: GoogleFonts.poppins(
                              color: C.cyan,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      if (_attachedRoute != null)
                        Expanded(
                          child: Text(
                            'Attached: ${_attachedRoute!.from} ⇄ ${_attachedRoute!.to}',
                            style: GoogleFonts.poppins(
                              color: C.lime,
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.white70,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => setState(() {
                          _replyingTo = null;
                          _attachedRoute = null;
                        }),
                      ),
                    ],
                  ),
                ),
              Container(
                color: C.card,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: Row(
                  children: [
                    Avatar(
                      size: 36,
                      imageBytes: AppState.instance.profileImageBytes,
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Attach a route',
                      onPressed: _pickRouteToAttach,
                      icon: const Icon(Icons.add_location_alt, color: C.lime),
                    ),
                    Expanded(
                      child: PillField(
                        controller: _input,
                        hint: _replyingTo != null
                            ? 'Write a reply...'
                            : 'Add comment...',
                      ),
                    ),
                    IconButton(
                      onPressed: _send,
                      icon: const Icon(Icons.send, color: C.pink),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _commentTile(CommunityComment c) {
    final attachedRoute = AppState.instance.getRouteById(c.sharedRouteId);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Avatar(size: 32),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: c.user,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                      if (attachedRoute != null)
                        TextSpan(
                          text: '  shared a route!',
                          style: GoogleFonts.poppins(
                            color: C.lime,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: () => AppState.instance.toggleLikeComment(c),
                child: Row(
                  children: [
                    Icon(
                      Icons.thumb_up_alt,
                      size: 14,
                      color: c.liked ? C.lime : C.cyan,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${c.likes}',
                      style: GoogleFonts.poppins(color: C.cyan, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: () => setState(() => _replyingTo = c),
                child: Text(
                  'Reply',
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            c.text,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
          ),
          if (attachedRoute != null) ...[
            const SizedBox(height: 8),
            SharedRouteCard(route: attachedRoute),
          ],
          if (c.replies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 24, top: 10),
              child: Column(
                children: [for (final r in c.replies) _replyTile(r)],
              ),
            ),
        ],
      ),
    );
  }

  Widget _replyTile(CommentReply r) {
    final replyRoute = AppState.instance.getRouteById(r.sharedRouteId);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: C.card2.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
        border: const Border(left: BorderSide(color: C.cyan, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Avatar(size: 24),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  r.user,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                ),
              ),
              InkWell(
                onTap: () => AppState.instance.toggleLikeReply(r),
                child: Row(
                  children: [
                    Icon(
                      Icons.thumb_up_alt,
                      size: 13,
                      color: r.liked ? C.lime : C.cyan,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${r.likes}',
                      style: GoogleFonts.poppins(color: C.cyan, fontSize: 9.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            r.text,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 11.5),
          ),
          if (replyRoute != null) ...[
            const SizedBox(height: 8),
            SharedRouteCard(route: replyRoute),
          ],
        ],
      ),
    );
  }
}

class SharedRouteCard extends StatelessWidget {
  final CommuteRoute route;
  const SharedRouteCard({super.key, required this.route});

  Widget _info(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 8),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  color: C.lime,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isSaved = AppState.instance.isRouteSaved(route.id);
    return DarkCard(
      color: C.card2,
      radius: 18,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: C.pink, size: 20),
              const SizedBox(width: 4),
              Expanded(
                child: RouteHeading(
                  from: route.from,
                  to: route.to,
                  color: Colors.white,
                  size: 13,
                ),
              ),
              const Icon(Icons.thumb_up_alt, color: C.cyan, size: 12),
              const SizedBox(width: 3),
              Text(
                '${route.likes} Approved!',
                style: GoogleFonts.poppins(color: C.cyan, fontSize: 8),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _info(
                      Icons.directions_bus,
                      'Transportation Modes',
                      route.summaryModes,
                    ),
                    _info(
                      Icons.payments_outlined,
                      'Fare',
                      '₱${route.totalFare.toStringAsFixed(2)}',
                    ),
                    _info(
                      Icons.schedule,
                      'Travel Time',
                      route.totalDurationLabel,
                    ),
                    _info(Icons.groups, 'Signboards', route.signboardsSummary),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 112,
                child: Column(
                  children: [
                    PillButton(
                      label: 'Step-by-step guide',
                      color: C.cyan,
                      height: 30,
                      fontSize: 9,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => StepGuideScreen(route: route),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    PillButton(
                      label: 'Start Travel',
                      color: C.pink,
                      textColor: Colors.white,
                      height: 30,
                      fontSize: 9,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LiveMapScreen(
                            routePoints: route.routePoints,
                            destination: route.routePoints.last,
                            durationLabel: route.totalDurationLabel,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    PillButton(
                      label: isSaved ? 'Saved ✓' : 'Save Route',
                      color: isSaved ? C.cyan : C.lime,
                      height: 30,
                      fontSize: 9,
                      onTap: () {
                        AppState.instance.toggleSaveRoute(route);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppState.instance.isRouteSaved(route.id)
                                  ? 'Route bookmarked!'
                                  : 'Removed from Saved Routes.',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: CommuterStats(
                  sharedCount: route.sharedCount,
                  approvedCount: route.likes,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RouteDetailsScreen(route: route),
                  ),
                ),
                child: const CircleAvatar(
                  radius: 11,
                  backgroundColor: C.lime,
                  child: Icon(
                    Icons.arrow_forward,
                    size: 13,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
