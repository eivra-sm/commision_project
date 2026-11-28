import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'common.dart';
import 'route_screens.dart';

class Post {
  final String user;
  final String time;
  final String text;
  int likes;
  int comments;
  bool liked = false;
  Post(this.user, this.time, this.text, this.likes, this.comments);
}

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onLike;
  final VoidCallback? onComment;
  const PostCard(
      {super.key, required this.post, required this.onLike, this.onComment});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: C.card,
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
                  Text(post.user,
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                  Text(post.time,
                      style:
                          GoogleFonts.poppins(color: Colors.white54, fontSize: 9)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(post.text,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 12.5)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: onLike,
                child: Row(children: [
                  Icon(Icons.thumb_up_alt,
                      size: 18, color: post.liked ? C.lime : C.cyan),
                  const SizedBox(width: 4),
                  Text('${post.likes}',
                      style: GoogleFonts.poppins(color: C.cyan, fontSize: 10)),
                ]),
              ),
              const SizedBox(width: 16),
              InkWell(
                onTap: onComment,
                child: Row(children: [
                  const Icon(Icons.chat_bubble, size: 18, color: C.lime),
                  const SizedBox(width: 4),
                  Text('${post.comments}',
                      style: GoogleFonts.poppins(color: C.lime, fontSize: 10)),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Slide 6 - Community tab
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final List<Post> _posts = [
    Post('Commuter_1001', '5h ago',
        'Paano pumunta from FEU Manila to SM Fairview?', 30, 5),
    Post('Commuter_1002', '6h ago',
        'hello po! paano makapunta from España to BGC Uptown Mall? tyia ++ BGC Uptown to SM Fairview',
        3, 5),
    Post('Commuter_1003', '8h ago',
        'hello po. paano po pumunta from pureza to sm manila? alternative po sana sa LRT commute. thanks',
        8, 5),
    Post('Commuter_1004', '9h ago',
        'paano pumunta sa PLM if nasa lrt 1 monumento? saang station po bababa and ano na po gagawin after makababa? saan po gawi yung PLM sa intra? hindi ko mahanap huhu tyia po!',
        5, 3),
  ];

  void _like(Post p) => setState(() {
        p.liked = !p.liked;
        p.likes += p.liked ? 1 : -1;
      });

  void _openComments(Post p) {
    // -> Opened comments
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => CommentsScreen(post: p)))
        .then((_) => setState(() {}));
  }

  Future<void> _newPost() async {
    final c = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.card,
        title: const Text('Ask the community'),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Paano pumunta...?'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('Post')),
        ],
      ),
    );
    c.dispose();
    if (text != null && text.isNotEmpty) {
      setState(() => _posts.insert(0, Post('Commuter1001', 'Just now', text, 0, 0)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _newPost,
        backgroundColor: C.field,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.add, size: 32),
      ),
      body: Column(
        children: [
          const TopBar(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 90),
              itemCount: _posts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 2),
              itemBuilder: (_, i) => PostCard(
                post: _posts[i],
                onLike: () => _like(_posts[i]),
                onComment: () => _openComments(_posts[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Comment {
  final String user;
  final String text;
  int likes;
  final bool hasRoute;
  bool liked = false;
  Comment(this.user, this.text, this.likes, {this.hasRoute = false});
}

/// Slide 6 - Opened comments
class CommentsScreen extends StatefulWidget {
  final Post post;
  const CommentsScreen({super.key, required this.post});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final _input = TextEditingController();
  final List<Comment> _comments = [
    Comment('Commuter_1020', 'Check this route po if it works for you.', 17,
        hasRoute: true),
    Comment('Commuter_1021', 'Sakay po kayo sa Lerma banda either bus, UV, or jeep.', 2),
  ];

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final t = _input.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _comments.add(Comment('Commuter1001', t, 0));
      widget.post.comments++;
      _input.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    return Scaffold(
      body: Column(
        children: [
          const TopBar(),
          PostCard(
            post: p,
            onLike: () => setState(() {
              p.liked = !p.liked;
              p.likes += p.liked ? 1 : -1;
            }),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 6),
              decoration: const BoxDecoration(
                color: C.card,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                itemCount: _comments.length,
                itemBuilder: (_, i) => _commentTile(_comments[i]),
              ),
            ),
          ),
          // "Add own comment" bar is static, not scrollable
          Container(
            color: C.card,
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 10),
            child: Row(
              children: [
                const Avatar(size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: PillField(controller: _input, hint: 'Add comment'),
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
  }

  Widget _commentTile(Comment c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Avatar(size: 32),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(
                      text: c.user,
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11)),
                  if (c.hasRoute)
                    TextSpan(
                        text: '  shared a route!',
                        style: GoogleFonts.poppins(
                            color: C.lime,
                            fontWeight: FontWeight.w700,
                            fontSize: 10)),
                ])),
              ),
              InkWell(
                onTap: () => setState(() {
                  c.liked = !c.liked;
                  c.likes += c.liked ? 1 : -1;
                }),
                child: Row(children: [
                  Icon(Icons.thumb_up_alt,
                      size: 14, color: c.liked ? C.lime : C.cyan),
                  const SizedBox(width: 3),
                  Text('${c.likes}',
                      style: GoogleFonts.poppins(color: C.cyan, fontSize: 10)),
                ]),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: () => setState(() => _input.text = '@${c.user} '),
                child: Text('Reply',
                    style: GoogleFonts.poppins(color: Colors.white70, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(c.text,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
          if (c.hasRoute) ...[
            const SizedBox(height: 8),
            const SharedRouteCard(),
          ],
        ],
      ),
    );
  }
}

class SharedRouteCard extends StatelessWidget {
  const SharedRouteCard({super.key});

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
                  Text(label,
                      style:
                          GoogleFonts.poppins(color: Colors.white70, fontSize: 8)),
                  Text(value,
                      style: GoogleFonts.poppins(
                          color: C.lime,
                          fontWeight: FontWeight.w800,
                          fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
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
              const Expanded(
                child: RouteHeading(color: Colors.white, size: 13),
              ),
              const Icon(Icons.thumb_up_alt, color: C.cyan, size: 12),
              const SizedBox(width: 3),
              Text('30 Approved!',
                  style: GoogleFonts.poppins(color: C.cyan, fontSize: 8)),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, color: C.pink, size: 14),
              Text('3', style: GoogleFonts.poppins(color: C.pink, fontSize: 8)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _info(Icons.directions_bus, 'Transportation Modes', 'BUS'),
                    _info(Icons.payments_outlined, 'Fare', '45.00'),
                    _info(Icons.schedule, 'Travel Time', '1h 30 m'),
                    _info(Icons.groups, 'Signboards',
                        'SM Fairview, Palmera Tungko'),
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
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const StepGuideScreen())),
                    ),
                    const SizedBox(height: 8),
                    PillButton(
                      label: 'Start Travel',
                      color: C.pink,
                      textColor: Colors.white,
                      height: 30,
                      fontSize: 9,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const LiveMapScreen())),
                    ),
                    const SizedBox(height: 8),
                    PillButton(
                      label: 'Share',
                      color: C.lime,
                      height: 30,
                      fontSize: 9,
                      onTap: () => comingSoon(context, 'Route shared!'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Expanded(child: CommuterStats()),
              GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const RouteDetailsScreen())),
                child: const CircleAvatar(
                  radius: 11,
                  backgroundColor: C.lime,
                  child: Icon(Icons.arrow_forward, size: 13, color: Colors.black),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
