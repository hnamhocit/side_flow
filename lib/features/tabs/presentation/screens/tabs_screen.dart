import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:side_flow/app/theme/app_theme.dart';
import 'package:side_flow/features/auth/domain/entities/app_user.dart';
import 'package:side_flow/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:side_flow/features/auth/presentation/bloc/auth_state.dart';

class TabsScreen extends StatelessWidget {
  const TabsScreen({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  static const _tabs = [
    _TabConfig(
      title: 'Trang chủ',
      iconAsset: 'assets/icons/home.png',
      path: '/',
    ),
    _TabConfig(
      title: 'Kế hoạch',
      iconAsset: 'assets/icons/planner.png',
      path: '/planner',
    ),
    _TabConfig(
      title: 'Tập trung',
      iconAsset: 'assets/icons/focus.png',
      path: '/focus',
    ),
    _TabConfig(
      title: 'Phân tích',
      iconAsset: 'assets/icons/insights.png',
      path: '/insights',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final activeTab = _activeTabForLocation(location);
    final showsBackButton = _showsBackButton(location);

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.message != current.message && current.message != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.message!)));
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final user = state.user;
          final isLoading = state.status == AuthStatus.loading;

          return Scaffold(
            endDrawer: _UserDrawer(user: user, isLoading: isLoading),
            appBar: AppBar(
              leading: showsBackButton
                  ? IconButton(
                      onPressed: () {
                        final router = GoRouter.of(context);
                        if (router.canPop()) {
                          router.pop();
                          return;
                        }

                        context.go(activeTab.path);
                      },
                      icon: const Icon(Icons.chevron_left_rounded),
                    )
                  : null,
              titleSpacing: 20,
              title: showsBackButton
                  ? null
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppColors.navy900,
                                  fontWeight: FontWeight.w800,
                                  height: 1,
                                ),
                            children: const [
                              TextSpan(text: 'Side'),
                              TextSpan(
                                text: 'Flow',
                                style: TextStyle(color: AppColors.blue500),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          activeTab.title,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.slate400,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                        ),
                      ],
                    ),
              actions: [
                Builder(
                  builder: (context) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: Center(
                        child: _UserMenuButton(
                          user: user,
                          radius: 22,
                          borderColor: AppColors.slate100,
                          shadowColor: AppColors.navy900.withValues(
                            alpha: 0.08,
                          ),
                          onTap: () => Scaffold.of(context).openEndDrawer(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            body: child,
            bottomNavigationBar: _TabsBar(
              tabs: _tabs,
              activePath: activeTab.path,
            ),
          );
        },
      ),
    );
  }

  _TabConfig _activeTabForLocation(String currentLocation) {
    if (currentLocation == '/' ||
        currentLocation == '/community' ||
        currentLocation == '/calendar' ||
        currentLocation == '/notes-space' ||
        currentLocation == '/todos') {
      return _tabs.first;
    }

    return _tabs.firstWhere(
      (tab) => tab.path == currentLocation,
      orElse: () => _tabs.first,
    );
  }

  bool _showsBackButton(String currentLocation) {
    return !_tabs.any((tab) => tab.path == currentLocation);
  }
}

class _TabsBar extends StatelessWidget {
  const _TabsBar({required this.tabs, required this.activePath});

  final List<_TabConfig> tabs;
  final String activePath;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadii.standard),
          border: Border.all(color: AppColors.slate100),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy900.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: tabs.map((tab) {
            final isActive = tab.path == activePath;

            return Expanded(
              child: _TabBarItem(
                label: tab.title,
                iconAsset: tab.iconAsset,
                isActive: isActive,
                onTap: () {
                  if (!isActive) {
                    context.go(tab.path);
                  }
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _TabBarItem extends StatelessWidget {
  const _TabBarItem({
    required this.label,
    required this.iconAsset,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.blue500.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadii.standard),
              ),
              child: Center(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: isActive ? 1 : 0.52,
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 180),
                    scale: isActive ? 1.5 : 1.32,
                    child: OverflowBox(
                      minWidth: 0,
                      minHeight: 0,
                      maxWidth: 44,
                      maxHeight: 44,
                      alignment: Alignment.center,
                      child: SizedBox.square(
                        dimension: 30,
                        child: Image.asset(iconAsset, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  style:
                      Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isActive
                            ? Theme.of(context).colorScheme.primary
                            : AppColors.slate400,
                        fontWeight: isActive
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ) ??
                      const TextStyle(),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabConfig {
  const _TabConfig({
    required this.title,
    required this.iconAsset,
    required this.path,
  });

  final String title;
  final String iconAsset;
  final String path;
}

class _UserDrawer extends StatelessWidget {
  const _UserDrawer({required this.user, required this.isLoading});

  final AppUser? user;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 320,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(AppRadii.standard),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Tài khoản',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy900,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadii.standard),
                  border: Border.all(color: AppColors.slate100),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy900.withValues(alpha: 0.06),
                      blurRadius: 22,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _UserAvatar(user: user, radius: 30),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.displayName ?? 'Side Flow User',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy900,
                                ),
                          ),
                          if (user?.email?.isNotEmpty ?? false) ...[
                            const SizedBox(height: 4),
                            Text(
                              user!.email!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.slate700),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _DrawerActionTile(
                icon: Icons.logout_rounded,
                label: 'Đăng xuất',
                accent: AppColors.danger,
                loading: isLoading,
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.read<AuthCubit>().signOut();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerActionTile extends StatelessWidget {
  const _DrawerActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.accent,
    this.loading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color accent;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadii.standard),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadii.standard),
            border: Border.all(color: accent.withValues(alpha: 0.18)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.standard),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.navy900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.slate700,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserMenuButton extends StatelessWidget {
  const _UserMenuButton({
    required this.user,
    required this.onTap,
    this.radius = 28,
    this.borderColor,
    this.shadowColor,
  });

  final AppUser? user;
  final VoidCallback onTap;
  final double radius;
  final Color? borderColor;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: borderColor ?? Colors.white.withValues(alpha: 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: shadowColor ?? Colors.black.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: _UserAvatar(user: user, radius: radius),
        ),
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({required this.user, this.radius = 24});

  final AppUser? user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final photoUrl = user?.photoURL;
    final initials = _initialsFrom(user?.displayName);

    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        backgroundImage: NetworkImage(photoUrl),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFDBEAFE),
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.navy900,
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

String _initialsFrom(String? name) {
  if (name == null || name.trim().isEmpty) {
    return 'U';
  }

  final parts = name.trim().split(RegExp(r'\s+'));
  final first = parts.first.substring(0, 1).toUpperCase();
  final second = parts.length > 1
      ? parts.last.substring(0, 1).toUpperCase()
      : '';

  return '$first$second';
}
