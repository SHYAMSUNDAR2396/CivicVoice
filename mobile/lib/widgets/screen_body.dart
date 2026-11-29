import 'package:flutter/material.dart';

/// Scrollable screen with [bottom] pushed to the bottom when there is room.
class ScreenBody extends StatelessWidget {
  const ScreenBody({
    super.key,
    required this.top,
    this.bottom = const [],
    this.padding = const EdgeInsets.all(20),
  });

  final List<Widget> top, bottom;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    Widget column(List<Widget> items) =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 16, children: items);
    return SafeArea(
      child: LayoutBuilder(
        builder: (_, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight, minWidth: constraints.maxWidth),
            child: Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 16,
                children: [column(top), if (bottom.isNotEmpty) column(bottom)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
