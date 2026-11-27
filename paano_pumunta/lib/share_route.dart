import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'common.dart';
import 'shell.dart';

/// Slide 2 - Share a Route (3 variants: normal, train, walk)
class ShareRouteScreen extends StatefulWidget {
  const ShareRouteScreen({super.key});

  @override
  State<ShareRouteScreen> createState() => _ShareRouteScreenState();
}

class _ShareRouteScreenState extends State<ShareRouteScreen> {
  int _mode = 1; // Jeepney is pre-selected in the slide
  int _line = -1;
  final List<TextEditingController> _mid = [];
  int _images = 0;

  bool get _isTrain => _mode == 0;
  bool get _isWalk => _mode == 5;

  @override
  void dispose() {
    for (final c in _mid) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _label(String t) => SectionLabel(t);

  Widget _fareAndTime() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (!_isWalk) ...[
        _label('Fare'),
        const PillField(hint: '0.00', keyboardType: TextInputType.number),
      ],
      _label('Travel Time'),
      const PillField(hint: '00:00:00', keyboardType: TextInputType.datetime),
    ],
  );

  Widget _attach() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label('Attach Images'),
      Text(
        'Share images that make your route easier to follow.',
        style: GoogleFonts.poppins(color: C.lime, fontSize: 9),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < _images; i++) _imgBox(Icons.image, false),
          _imgBox(Icons.add, true),
        ],
      ),
    ],
  );

  Widget _imgBox(IconData icon, bool isAdd) => GestureDetector(
    onTap: isAdd ? () => setState(() => _images++) : null,
    child: Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: C.grey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Colors.black54),
    ),
  );

  Widget _trainSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 14),
      Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _line = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _line == i ? C.lime : C.card2,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _line == i ? C.lime : Colors.white30,
                    ),
                  ),
                  child: Text(
                    const ['LRT-1', 'LRT-2', 'MRT-3'][i],
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: _line == i ? Colors.black : Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 12),
      const PillField(
        hint: 'Station from',
        fill: C.card2,
        textColor: Colors.white,
        hintColor: Colors.white54,
        prefix: Icon(
          Icons.location_on_outlined,
          color: Colors.white54,
          size: 18,
        ),
      ),
      const SizedBox(height: 10),
      const PillField(
        hint: 'Station to',
        fill: C.card2,
        textColor: Colors.white,
        hintColor: Colors.white54,
        prefix: Icon(
          Icons.location_on_outlined,
          color: Colors.white54,
          size: 18,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: C.grey,
      body: Stack(
        children: [
          Positioned.fill(child: Container(color: C.grey)),


          Positioned(
            top: top + 8,
            left: 12,
            child: CircleAvatar(
              backgroundColor: C.bg,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),

          // Persistent draggable bottom sheet.
          DraggableScrollableSheet(
            initialChildSize: 0.78,
            minChildSize: 0.65,
            maxChildSize: 0.96,
            snap: true,
            snapSizes: const [0.78, 0.96],
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: C.bg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // Bottom sheet handle.
                    Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        children: [
                          _label('Route'),

                          const PillField(
                            hint: 'Coming from?',
                            prefix: Icon(
                              Icons.radio_button_unchecked,
                              color: Colors.grey,
                              size: 18,
                            ),
                          ),

                          for (var i = 0; i < _mid.length; i++) ...[
                            const SizedBox(height: 10),
                            PillField(
                              controller: _mid[i],
                              hint: 'Mid location ${i + 1}',
                              prefix: const Icon(
                                Icons.adjust,
                                color: Colors.grey,
                                size: 18,
                              ),
                              suffix: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                                onPressed: () => setState(() {
                                  _mid.removeAt(i).dispose();
                                }),
                              ),
                            ),
                          ],

                          const SizedBox(height: 10),

                          const PillField(
                            hint: 'Going to?',
                            prefix: Icon(
                              Icons.location_on_outlined,
                              color: Colors.grey,
                              size: 18,
                            ),
                          ),

                          const SizedBox(height: 16),

                          DarkCard(
                            radius: 28,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Transportation Mode',
                                  style: GoogleFonts.poppins(
                                    color: C.lime,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                // Horizontally scrollable transportation modes.
                                SizedBox(
                                  height: 108,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: kModes.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(width: 12),
                                    itemBuilder: (_, i) => ModeTile(
                                      mode: kModes[i],
                                      selected: i == _mode,
                                      onTap: () {
                                        setState(() => _mode = i);
                                      },
                                    ),
                                  ),
                                ),

                                if (_isTrain) _trainSection(),

                                if (!_isTrain && !_isWalk) ...[
                                  _label('Vehicle Signboards'),
                                  const PillField(hint: 'Type Here'),
                                ],

                                _fareAndTime(),
                                _attach(),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Buttons are also inside the scrollable sheet.
                          Row(
                            children: [
                              Expanded(
                                child: PillButton(
                                  label: '+ Add mid location',
                                  color: C.pink,
                                  textColor: Colors.white,
                                  fontSize: 12,
                                  onTap: () {
                                    setState(() {
                                      _mid.add(TextEditingController());
                                    });
                                  },
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: PillButton(
                                  label: 'Share Route!',
                                  color: C.cyan,
                                  fontSize: 12,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ShareSuccessScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),

                          SizedBox(
                            height: MediaQuery.of(context).padding.bottom + 16,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Slide 3 - You successfully shared a route!

class ShareSuccessScreen extends StatelessWidget {
  const ShareSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 40, 30, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Thank you for\nsharing a route!',
                style: GoogleFonts.poppins(
                  color: C.lime,
                  fontSize: 28,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Your contribution makes every kapwa commuters travel possible!',
                style: GoogleFonts.poppins(color: C.lime, fontSize: 10),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: C.grey,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    children: [
                      // Image above the gray box.
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Image.asset(
                          'assets/route_success.png',
                          height: 150,
                          fit: BoxFit.contain,
                        ),
                      ),

                      // Plain gray area, without map lines or circles.
                      const Expanded(child: SizedBox.expand()),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: PillButton(
                  label: 'Go to Home',
                  color: C.pink,
                  textColor: Colors.white,
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const MainShell()),
                      (r) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
