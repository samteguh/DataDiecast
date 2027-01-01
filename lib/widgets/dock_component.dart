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
              icon: Icons.home_outlined,
              isSelected: variant == 0,
              onTap: onTapHome,
              clipPosition: 'left',
            ),
          ),
          Expanded(
            child: _buildDockItem(
              icon: Icons.add_circle_outline,
              isSelected: variant == 1,
              onTap: onTapAdd,
              clipPosition: 'center',
            ),
          ),
          Expanded(
            child: _buildDockItem(
              icon: Icons.person_outline,
              isSelected: variant == 2,
              onTap: onTapProfile,
              clipPosition: 'right',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDockItem({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required String clipPosition,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 70,
        alignment: Alignment.center,
        child: isSelected
            ? ClipPath(
                clipper: _DockClipper(position: clipPosition),
                child: Container(
                  width: 130,
                  height: 60,
                  color: AppColors.primary,
                  alignment: Alignment.center,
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