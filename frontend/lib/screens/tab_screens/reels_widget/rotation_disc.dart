import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/routes_config/go_router.dart';

class RotatingDisc extends ConsumerStatefulWidget {
  final String imageUrl;
  final String propertyId;
  final VoidCallback action;

  const RotatingDisc({
    super.key,
    required this.imageUrl,
    required this.propertyId,
    required this.action,
  });

  @override
  ConsumerState<RotatingDisc> createState() => _RotatingDiscState();
}

class _RotatingDiscState extends ConsumerState<RotatingDisc>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(goRouterProvider);

    return RotationTransition(
      turns: _animation,
      child: InkWell(
        onTap: () {
          widget.action();
          router.push("/property/${widget.propertyId}");
        },
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: NetworkImage(widget.imageUrl),
              fit: BoxFit.cover,
            ),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
