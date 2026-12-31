import 'package:flutter/material.dart';
import '../utils/colors.dart';

class DockComponent extends StatelessWidget {
  final int variant; // 0 = Kiri, 1 = Tengah, 2 = Kanan
  final VoidCallback onTapHome;
  final VoidCallback onTapAdd;
  final VoidCallback onTapProfile;

  const DockComponent({
    super.key,
    required this.variant,
    required this.onTapHome,
    required this.onTapAdd,
    required this.onTapProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      color: AppColors.surface,
      child: Row(
        children: [
          Expanded(
            child: _buildDockItem(
              index: 0,
              icon: Icons.home_outlined,
              isSelected: variant == 0,
              onTap: onTapHome,
              alignment: Alignment.centerLeft,
              clipPosition: 'left',
            ),
          ),
          Expanded(
            child: _buildDockItem(
              index: 1,
              icon: Icons.add_circle_outline,
              isSelected: variant == 1,
              onTap: onTapAdd,
              alignment: Alignment.center,
              clipPosition: 'center',
            ),
          ),
          Expanded(
            child: _buildDockItem(
              index: 2,
              icon: Icons.person_outline,
              isSelected: variant == 2,
              onTap: onTapProfile,
              alignment: Alignment.centerRight,
              clipPosition: 'right',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDockItem({
    required int index,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Alignment alignment,
    required String clipPosition,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 70,
        alignment: alignment,
        child: isSelected
            ? ClipPath(
                clipper: _DockClipper(position: clipPosition),
                child: Container(
                  width: 130,
                  height: 60,
                  color: AppColors.primary,
                  alignment: alignment,
                  padding: EdgeInsets.only(
                    left: clipPosition == 'left' ? 24.0 : 0,
                    right: clipPosition == 'right' ? 24.0 : 0,
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 28,
                ),
              ),
      ),
    );
  }
}

class _DockClipper extends CustomClipper<Path> {
  final String position; // 'left', 'center', 'right'

  _DockClipper({required this.position});

  @override
  Path getClip(Size size) {
    final Path path = Path();
    const double radius = 30.0;

    if (position == 'left') {
      path.moveTo(0, 0);
      path.lineTo(size.width - radius, 0);
      path.arcToPoint(
        Offset(size.width - radius, size.height),
        radius: const Radius.circular(radius),
        clockwise: true,
      );
      path.lineTo(0, size.height);
      path.close();
    } else if (position == 'right') {
      path.moveTo(size.width, 0);
      path.lineTo(radius, 0);
      path.arcToPoint(
        Offset(radius, size.height),
        radius: const Radius.circular(radius),
        clockwise: false,
      );
      path.lineTo(size.width, size.height);
      path.close();
    } else {
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(radius),
        ),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}