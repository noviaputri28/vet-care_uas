import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/pet_provider.dart';
import '../theme/app_colors.dart';
import 'vaccine_banner.dart';

/// Carousel kartu pengingat vaksin dengan indikator titik dan auto-scroll.
class VaccineReminderCarousel extends StatefulWidget {
  const VaccineReminderCarousel({super.key, required this.reminders});

  final List<VaccineReminder> reminders;

  @override
  State<VaccineReminderCarousel> createState() =>
      _VaccineReminderCarouselState();
}

class _VaccineReminderCarouselState extends State<VaccineReminderCarousel> {
  static const double _cardWidth = 292;
  static const double _gap = 12;
  static const double _itemExtent = _cardWidth + _gap;
  static const Duration _autoScrollDelay = Duration(seconds: 4);
  static const Duration _animationDuration = Duration(milliseconds: 450);

  final ScrollController _controller = ScrollController();
  Timer? _autoScrollTimer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleScroll);
    _restartAutoScroll();
  }

  @override
  void didUpdateWidget(covariant VaccineReminderCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reminders.length != widget.reminders.length) {
      _currentIndex = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) {
          _controller.jumpTo(0);
        }
      });
      _restartAutoScroll();
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _controller.removeListener(_handleScroll);
    _controller.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_controller.hasClients || widget.reminders.isEmpty) {
      return;
    }
    final int index = (_controller.offset / _itemExtent).round().clamp(
      0,
      widget.reminders.length - 1,
    );
    if (index != _currentIndex) {
      setState(() => _currentIndex = index);
    }
  }

  void _restartAutoScroll() {
    _autoScrollTimer?.cancel();
    if (widget.reminders.length < 2) {
      return;
    }
    _autoScrollTimer = Timer(_autoScrollDelay, _advance);
  }

  void _advance() {
    if (!mounted || !_controller.hasClients) {
      return;
    }
    if (_controller.position.maxScrollExtent <= 0) {
      return;
    }
    final int nextIndex = (_currentIndex + 1) % widget.reminders.length;
    _scrollTo(nextIndex);
  }

  void _scrollTo(int index) {
    if (!_controller.hasClients) {
      return;
    }
    final double target = (index * _itemExtent).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );
    _controller.animateTo(
      target,
      duration: _animationDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _handleDotTap(int index) {
    _restartAutoScroll();
    _scrollTo(index);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.horizontal) {
      return false;
    }
    if (notification is ScrollStartNotification) {
      _autoScrollTimer?.cancel();
      _autoScrollTimer = null;
    } else if (notification is ScrollEndNotification) {
      _restartAutoScroll();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final List<VaccineReminder> reminders = widget.reminders;
    if (reminders.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: 112,
          child: NotificationListener<ScrollNotification>(
            onNotification: _handleScrollNotification,
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              itemCount: reminders.length,
              separatorBuilder: (_, _) => const SizedBox(width: _gap),
              itemBuilder: (BuildContext context, int index) {
                final VaccineReminder reminder = reminders[index];
                return SizedBox(
                  width: _cardWidth,
                  child: VaccineReminderCard(
                    pet: reminder.pet,
                    next: reminder.next,
                    onTap: () => context.push('/pets/${reminder.pet.id}'),
                  ),
                );
              },
            ),
          ),
        ),
        if (reminders.length > 1) ...<Widget>[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(reminders.length, (int index) {
              final bool active = index == _currentIndex;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _handleDotTap(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 5,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    width: active ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.primary
                          : AppColors.primarySoft.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
