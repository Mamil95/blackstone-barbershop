import 'package:flutter/material.dart';
import '../config/theme.dart';

class ResponsiveScaffold extends StatelessWidget {
  final int currentIndex;
  final Function(int) onNavigationChanged;
  final List<ResponsiveNavItem> navItems;
  final Widget body;
  final Widget? floatingActionButton;
  final String title;

  const ResponsiveScaffold({
    super.key,
    required this.currentIndex,
    required this.onNavigationChanged,
    required this.navItems,
    required this.body,
    this.floatingActionButton,
    this.title = 'Blackstone Barbershop',
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktopOrTablet = constraints.maxWidth >= 720;

        if (isDesktopOrTablet) {
          // TABLET & DESKTOP LAYOUT (Side Rail / Sidebar)
          return Scaffold(
            backgroundColor: BlackstoneTheme.background,
            floatingActionButton: floatingActionButton,
            body: Row(
              children: [
                // Left Luxury Sidebar
                Container(
                  width: constraints.maxWidth >= 1024 ? 260 : 88,
                  decoration: const BoxDecoration(
                    color: BlackstoneTheme.surface,
                    border: Border(
                      right: BorderSide(
                          color: BlackstoneTheme.borderSubtle, width: 1),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      // Brand Logo & Title
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: constraints.maxWidth >= 1024
                              ? MainAxisAlignment.start
                              : MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: BlackstoneTheme.primaryGold,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.content_cut,
                                  color: Colors.black, size: 22),
                            ),
                            if (constraints.maxWidth >= 1024) ...[
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'BLACKSTONE',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.0,
                                        color: BlackstoneTheme.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'BARBERSHOP',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.5,
                                        color: BlackstoneTheme.primaryGold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 36),

                      // Navigation Items
                      Expanded(
                        child: ListView.builder(
                          itemCount: navItems.length,
                          itemBuilder: (context, index) {
                            final item = navItems[index];
                            final isSelected = currentIndex == index;

                            if (constraints.maxWidth >= 1024) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 4),
                                child: InkWell(
                                  onTap: () => onNavigationChanged(index),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? BlackstoneTheme.primaryGold
                                              .withValues(alpha: 0.15)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(14),
                                      border: isSelected
                                          ? Border.all(
                                              color:
                                                  BlackstoneTheme.primaryGold,
                                              width: 1)
                                          : null,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          item.icon,
                                          color: isSelected
                                              ? BlackstoneTheme.primaryGold
                                              : BlackstoneTheme.textMuted,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 14),
                                        Text(
                                          item.label,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isSelected
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: isSelected
                                                ? BlackstoneTheme.primaryGold
                                                : BlackstoneTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            } else {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Center(
                                  child: IconButton(
                                    icon: Icon(item.icon),
                                    color: isSelected
                                        ? BlackstoneTheme.primaryGold
                                        : BlackstoneTheme.textMuted,
                                    onPressed: () => onNavigationChanged(index),
                                    tooltip: item.label,
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Right Main Content Area
                Expanded(
                  child: SafeArea(
                    child: body,
                  ),
                ),
              ],
            ),
          );
        } else {
          // MOBILE LAYOUT (with bottom navigation bar)
          return Scaffold(
            backgroundColor: BlackstoneTheme.background,
            floatingActionButton: floatingActionButton,
            body: SafeArea(
              bottom: false,
              child: body,
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                color: BlackstoneTheme.surface,
                border: Border(
                    top: BorderSide(color: BlackstoneTheme.borderSubtle)),
              ),
              child: SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(navItems.length, (index) {
                      final item = navItems[index];
                      final isSelected = currentIndex == index;

                      if (item.isCenterAction) {
                        return GestureDetector(
                          onTap: () => onNavigationChanged(index),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: BlackstoneTheme.primaryGold,
                              shape: BoxShape.circle,
                            ),
                            child:
                                Icon(item.icon, color: Colors.black, size: 24),
                          ),
                        );
                      }

                      return GestureDetector(
                        onTap: () => onNavigationChanged(index),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                item.icon,
                                color: isSelected
                                    ? BlackstoneTheme.primaryGold
                                    : BlackstoneTheme.textMuted,
                                size: 22,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? BlackstoneTheme.primaryGold
                                      : BlackstoneTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          );
        }
      },
    );
  }
}

class ResponsiveNavItem {
  final IconData icon;
  final String label;
  final bool isCenterAction;

  // Ditambahkan kata kunci 'const' di konstruktor ini:
  const ResponsiveNavItem({
    required this.icon,
    required this.label,
    this.isCenterAction = false,
  });
}