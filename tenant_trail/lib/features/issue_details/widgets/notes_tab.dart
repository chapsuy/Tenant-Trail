import 'package:material_ui/material_ui.dart';

import '../../../backend/models/issue_note.dart';
import '../../../core/theme/issue_details_colors.dart';
import '../utils/detail_format.dart';

class NotesTab extends StatefulWidget {
  const NotesTab({super.key, required this.notes, required this.onAdd});

  final List<IssueNote> notes;

  /// Returns true when the note was saved, so the field is cleared only then.
  final Future<bool> Function(String text) onAdd;

  @override
  State<NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<NotesTab> {
  final _controller = TextEditingController();
  bool _sending = false;

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final saved = await widget.onAdd(text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (saved) _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.notes.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 26),
            child: Center(
              child: Column(
                children: [
                  Text(
                    'No notes yet',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: DetailColors.neutral,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Share updates about this repair here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.5,
                      color: DetailColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          for (final note in widget.notes) _NoteBubble(note: note),
          const SizedBox(height: 8),
        ],
        Container(
          decoration: BoxDecoration(
            color: DetailColors.card,
            borderRadius: BorderRadius.circular(99),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _send(),
                  style: const TextStyle(
                    fontSize: 15.5,
                    color: DetailColors.neutral,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Write a message...',
                    hintStyle: TextStyle(
                      fontSize: 15.5,
                      color: DetailColors.tertiary,
                    ),
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Material(
                  color: DetailColors.primary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _sending ? null : _send,
                    child: SizedBox(
                      width: 42,
                      height: 42,
                      child: Center(
                        child: _sending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.arrow_upward_rounded,
                                size: 20,
                                color: Colors.white,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NoteBubble extends StatelessWidget {
  const _NoteBubble({required this.note});

  final IssueNote note;

  @override
  Widget build(BuildContext context) {
    final isLandlord = note.byLandlord;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isLandlord ? DetailColors.primarySoft : DetailColors.card,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isLandlord ? 18 : 6),
          bottomRight: Radius.circular(isLandlord ? 6 : 18),
        ),
        border: Border.all(
          color: isLandlord ? DetailColors.primaryBorder : DetailColors.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                note.authorName ?? 'Unknown',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: DetailColors.neutral,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isLandlord
                      ? DetailColors.primary.withValues(alpha: 0.12)
                      : DetailColors.inProgressBg,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  isLandlord ? 'Landlord' : 'Tenant',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isLandlord
                        ? DetailColors.primary
                        : DetailColors.inProgress,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${fmtDate(note.createdAt)}, ${fmtTime(note.createdAt)}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: DetailColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            note.body,
            style: const TextStyle(
              fontSize: 15.5,
              height: 1.5,
              color: DetailColors.neutral,
            ),
          ),
        ],
      ),
    );
  }
}
