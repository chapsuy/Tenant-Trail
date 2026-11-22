// Personal preview entry. Runs only the timeline, without login or the real shell:
//   flutter run -t lib/dev/main_timeline.dart
//
// The bottom nav here is a PLACEHOLDER for previewing only.
// The real nav bar belongs to the shell owner (core/widgets).
import 'package:flutter/material.dart';
import '../features/timeline/timeline.dart';
 
void main() => runApp(const _Preview());
 
class _Preview extends StatefulWidget {
  const _Preview();
 
  @override
  State<_Preview> createState() => _PreviewState();
}
 
class _PreviewState extends State<_Preview> {
  bool _landlord = true;
 
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(
        // Small bar only for switching roles while previewing.
        appBar: AppBar(
          toolbarHeight: 40,
          title: Text(
            _landlord ? 'Preview: landlord' : 'Preview: tenant',
            style: const TextStyle(fontSize: 13),
          ),
          actions: [
            Switch(
              value: _landlord,
              onChanged: (v) => setState(() => _landlord = v),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: _landlord
                  ? LandlordTimelineScreen(
                      onIssueTap: (i) => debugPrint('tapped ${i.title}'),
                    )
                  : TenantTimelineScreen(
                      onIssueTap: (i) => debugPrint('tapped ${i.title}'),
                    ),
            ),
            const Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: SafeArea(
                top: false,
                child: _PreviewBottomNav(selected: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 
/// Floating bottom nav: Home, Timeline, centre Log Issue, Profile.
class _PreviewBottomNav extends StatelessWidget {
  const _PreviewBottomNav({required this.selected});
 
  /// 0 = Home, 1 = Timeline, 3 = Profile
  final int selected;
 
  static const _active = Color(0xFFB5541C);
  static const _inactive = Color(0xFF2D302E);
  static const _green = Color(0xFF0F5C3A);
 
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          _item(Icons.home_outlined, 'Home', 0),
          _item(Icons.show_chart, 'Timeline', 1),
          _logIssue(),
          _item(Icons.person_outline, 'Profile', 3),
        ],
      ),
    );
  }
 
  Widget _item(IconData icon, String label, int index) {
    final on = selected == index;
    final color = on ? _active : _inactive;
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: on ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          if (on)
            Container(
              width: 4,
              height: 4,
              margin: const EdgeInsets.only(top: 3),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
 
  // Centre button, raised above the bar.
  Widget _logIssue() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.translate(
            offset: const Offset(0, -12),
            child: Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: _green,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 30),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -8),
            child: const Text(
              'Log Issue',
              style: TextStyle(fontSize: 10, color: _inactive),
            ),
          ),
        ],
      ),
    );
  }
}
 