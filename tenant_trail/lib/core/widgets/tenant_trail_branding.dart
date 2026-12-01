import 'package:material_ui/material_ui.dart';

class TenantTrailBranding extends StatelessWidget {
  final double logoSize;
  final bool showTitle;
  final bool showTagline;
  final bool horizontal;

  const TenantTrailBranding({
    super.key,
    this.logoSize = 128,
    this.showTitle = true,
    this.showTagline = true,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    final logo = Container(
      width: logoSize,
      height: logoSize,
      padding: EdgeInsets.all(logoSize * (16 / 128)),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(horizontal ? 12 : 24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/app_icon.png',
        fit: BoxFit.contain,
      ),
    );

    final brandingText = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          horizontal ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        if (showTitle)
          Text(
            'Tenant Trail',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontWeight: FontWeight.w800,
              fontSize: horizontal ? 18 : 32,
              height: 1.2,
              color: const Color(0xFF236138),
            ),
          ),
        if (showTagline) ...[
          SizedBox(height: horizontal ? 4 : 8),
          const Text(
            'A shared record. A fair outcome.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontWeight: FontWeight.w400,
              fontSize: 13,
              height: 1.625,
              color: Color(0xFF404941),
            ),
          ),
        ],
      ],
    );

    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          logo,
          if (showTitle || showTagline) ...[
            const SizedBox(width: 12),
            brandingText,
          ],
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        if (showTitle || showTagline) ...[
          const SizedBox(height: 12),
          brandingText,
        ],
      ],
    );
  }
}