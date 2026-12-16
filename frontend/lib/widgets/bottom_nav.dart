import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class PekaBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTapTab;
  final VoidCallback onAddPressed;

  const PekaBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTapTab,
    required this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 82,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 4 kolom sama lebar: [Beranda] [Pola] [Ruang +] [Profil]
          // Titik tengah kolom ke-3 berada di 62.5% lebar layar
          final plusLeft = constraints.maxWidth * 0.625 - 28;
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 66,
                color: PekaColors.cokelat,
                child: Row(
                  children: [
                    Expanded(
                      child: _NavItem(
                        icon: Icons.article_outlined,
                        label: 'Beranda',
                        active: currentIndex == 0,
                        onTap: () => onTapTab(0),
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        icon: Icons.autorenew_rounded,
                        label: 'Pola',
                        active: currentIndex == 1,
                        onTap: () => onTapTab(1),
                      ),
                    ),
                    const Expanded(child: SizedBox.shrink()),
                    Expanded(
                      child: _NavItem(
                        icon: Icons.person_outline,
                        label: 'Profil',
                        active: currentIndex == 2,
                        onTap: () => onTapTab(2),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                left: plusLeft,
                child: GestureDetector(
                  onTap: onAddPressed,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: PekaColors.cokelat,
                      shape: BoxShape.circle,
                      border: Border.all(color: PekaColors.krim, width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add,
                      color: PekaColors.krim,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? PekaColors.krim : const Color(0xFFC7BAA8);
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              decoration: active
                  ? TextDecoration.underline
                  : TextDecoration.none,
              decorationColor: color,
            ),
          ),
        ],
      ),
    );
  }
}
