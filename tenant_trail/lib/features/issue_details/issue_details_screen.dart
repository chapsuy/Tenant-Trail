import 'package:material_ui/material_ui.dart';
import 'models/issue_detail.dart';
import 'models/trail_step.dart';
import '../../core/theme/issue_details_colors.dart';
import 'widgets/notes_tab.dart';
import 'widgets/photos_tab.dart';
import 'widgets/schedule_card.dart';
import 'widgets/status_pill.dart';
import 'widgets/status_trail.dart';

/// Issue Details for both roles.
/// - status == reported  -> short layout (photo, info, short trail)
/// - any later status    -> tabbed layout (History / Photos / Notes)
/// The landlord's bottom button moves the status forward; the label and the
/// trail update automatically.
class IssueDetailsScreen extends StatefulWidget {
  const IssueDetailsScreen({
    super.key,
    required this.role,
    required this.detail,
    this.onChanged,
  });

  final DetailRole role;
  final IssueDetail detail;

  /// Called whenever the issue changes (status, schedule, notes).
  /// The caller can use it to refresh the timeline or save to the backend.
  final ValueChanged<IssueDetail>? onChanged;

  @override
  State<IssueDetailsScreen> createState() => _IssueDetailsScreenState();
}

class _Action {
  const _Action(this.label, this.icon, this.next);
  final String label;
  final IconData icon;
  final DetailStatus next;
}

class _IssueDetailsScreenState extends State<IssueDetailsScreen> {
  static const _label = TextStyle(
    fontSize: 10,
    letterSpacing: 0.6,
    fontWeight: FontWeight.w600,
    color: DetailColors.tertiary,
  );
  static const _tabLabels = ['History', 'Photos', 'Notes'];

  late IssueDetail _d;
  int _tab = 0;

  bool get _isLandlord => widget.role == DetailRole.landlord;

  @override
  void initState() {
    super.initState();
    _d = widget.detail;
  }

  // ---- State changes ----

  void _update(IssueDetail next) {
    setState(() => _d = next);
    widget.onChanged?.call(next);
  }

  /// The landlord's main button for the current status.
  _Action? get _action {
    if (!_isLandlord) return null;
    switch (_d.status) {
      case DetailStatus.reported:
        return const _Action('Acknowledge',
            Icons.assignment_turned_in_outlined, DetailStatus.acknowledged);
      case DetailStatus.acknowledged:
        return const _Action(
            'Mark In Progress', Icons.build_outlined, DetailStatus.inProgress);
      case DetailStatus.inProgress:
        return const _Action('Mark as Resolved',
            Icons.check_circle_outline, DetailStatus.resolved);
      case DetailStatus.resolved:
        return null;
    }
  }

  void _advance(_Action action) {
    var next = _d.moveTo(action.next);
    // Placeholder: propose a slot when acknowledging.
    // TODO: replace with a date/time picker.
    if (action.next == DetailStatus.acknowledged && next.schedule == null) {
      final day = DateTime.now().add(const Duration(days: 1));
      next = next.copyWith(
        schedule: IssueSchedule(
          start: DateTime(day.year, day.month, day.day, 9),
          end: DateTime(day.year, day.month, day.day, 11),
        ),
      );
    }
    _update(next);
  }

  void _confirmSchedule() {
    final s = _d.schedule;
    if (s == null) return;
    _update(_d.copyWith(schedule: s.confirm()));
  }

  void _requestReschedule() {
    // TODO: open a screen to propose another time.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reschedule requested')),
    );
  }

  void _addPhoto() {
    // TODO: needs the image_picker package (ask the team before editing pubspec).
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Photo picker not connected yet')),
    );
  }

  void _addNote(String text) {
    _update(_d.copyWith(notes: [
      ..._d.notes,
      IssueNote(
        author: _isLandlord ? 'Landlord' : _d.reporterName,
        byLandlord: _isLandlord,
        createdAt: DateTime.now(),
        text: text,
      ),
    ]));
  }

  // ---- UI ----

  @override
  Widget build(BuildContext context) {
    final action = _action;

    return Scaffold(
      backgroundColor: DetailColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFDDE7DD),
              Color(0xFFF4F1EA),
              Color(0xFFF8E8DF),
            ],
            stops: [0.0, 0.3, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _appBar(),
              Expanded(
                child: _d.status == DetailStatus.reported
                    ? _reportedBody()
                    : _tabbedBody(),
              ),
              if (action != null) _actionBar(action),
            ],
          ),
        ),
      ),
    );
  }

  Widget _appBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: DetailColors.primaryDark),
          ),
          const Expanded(
            child: Text(
              'Issue Details',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: DetailColors.primaryDark,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert, color: DetailColors.neutral),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DetailColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _urgency() {
    final u = _d.urgency;
    final high = u == DetailUrgency.high;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          high ? Icons.warning_amber_rounded : Icons.circle,
          size: high ? 14 : 8,
          color: u.color,
        ),
        const SizedBox(width: 4),
        Text(
          u.label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: u.color,
          ),
        ),
      ],
    );
  }

  // Layout 1: status == reported
  Widget _reportedBody() {
    final firstPhoto = _d.photoUrls.isEmpty ? '' : _d.photoUrls.first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 1.35,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PhotoBox(firstPhoto),
                Positioned(
                  top: 12,
                  left: 12,
                  child: StatusPill(_d.status, onPhoto: true),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _d.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: DetailColors.neutral,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Reported on ${fmtDateYear(_d.createdAt)} • ${_d.unit}',
                style: const TextStyle(
                  fontSize: 12,
                  color: DetailColors.tertiary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _d.description,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: DetailColors.neutral,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('DATE LOGGED', style: _label),
                  const SizedBox(height: 4),
                  Text(
                    fmtDateYear(_d.createdAt),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('URGENCY', style: _label),
                  const SizedBox(height: 4),
                  _urgency(),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('STATUS TRAIL', style: _label),
              const SizedBox(height: 14),
              StatusTrail(steps: shortTrail(_d)),
            ],
          ),
        ),
      ],
    );
  }

  // Layout 2: acknowledged, in progress, resolved
  Widget _tabbedBody() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                _d.title,
                style: const TextStyle(
                  fontSize: 24,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: DetailColors.primaryDark,
                ),
              ),
            ),
            const SizedBox(width: 8),
            StatusPill(_d.status),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Ticket #${_d.ticketNo} • Reported ${fmtAgo(_d.createdAt)}',
          style: const TextStyle(fontSize: 12, color: DetailColors.tertiary),
        ),
        const SizedBox(height: 16),
        _tabs(),
        const SizedBox(height: 12),
        _card(child: _tabContent()),
        const SizedBox(height: 12),
        if (_d.schedule != null)
          ScheduleCard(
            schedule: _d.schedule!,
            canRespond: _d.status != DetailStatus.resolved,
            onConfirm: _confirmSchedule,
            onReschedule: _requestReschedule,
          ),
        const SizedBox(height: 16),
        _footer(),
      ],
    );
  }

  Widget _tabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9E5DC),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _tabLabels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _tab == i
                        ? DetailColors.primaryDark
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _tabLabels[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _tab == i ? Colors.white : DetailColors.neutral,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tabContent() {
    switch (_tab) {
      case 1:
        return PhotosTab(photoUrls: _d.photoUrls, onAddPhoto: _addPhoto);
      case 2:
        return NotesTab(notes: _d.notes, onAdd: _addNote);
      default:
        return StatusTrail(steps: fullTrail(_d));
    }
  }

  Widget _footer() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 14, color: DetailColors.tertiary),
            const SizedBox(width: 6),
            const Text(
              'Date Logged: ',
              style: TextStyle(fontSize: 12, color: DetailColors.tertiary),
            ),
            Text(
              fmtDate(_d.createdAt),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: DetailColors.neutral,
              ),
            ),
          ],
        ),
        Row(
          children: [
            const Text(
              'Urgency: ',
              style: TextStyle(fontSize: 12, color: DetailColors.tertiary),
            ),
            _urgency(),
          ],
        ),
      ],
    );
  }

  Widget _actionBar(_Action action) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.icon(
          onPressed: () => _advance(action),
          icon: Icon(action.icon),
          label: Text(action.label),
          style: FilledButton.styleFrom(
            backgroundColor: DetailColors.primaryDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
