import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;
import 'package:words625/core/varnamala_art.dart';

class Maya extends StatefulWidget {
  const Maya(this.action, {super.key, required this.size});
  final String action;
  final double size;

  static String trail(String mood) => switch (mood) {
    'excited' => 'biceps',
    'angry' => 'fire',
    'wave' => 'wave',
    'asking' || 'doubtful' => 'glasses',
    'lusty' => 'triceps',
    _ => 'idle',
  };

  @override
  State<Maya> createState() => _MayaState();
}

class _MayaState extends State<Maya> {
  rive.RiveWidgetController? _controller;
  rive.ViewModelInstance? _model;

  Timer? _pause;

  // Let a reaction finish, then keep the last frame without ticking forever.
  void _play() {
    if (_model == null) return;
    _pause?.cancel();
    _model!.enumerator('action')!.value = widget.action;
    _controller!.active = true;
    _pause = Timer(const Duration(seconds: 3), () {
      _controller?.active = false;
    });
  }

  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) &&
        !_loading &&
        _controller == null) {
      _load();
    }
  }

  Future<void> _load() async {
    _loading = true;
    try {
      final file = await VarnamalaArt.load();
      if (!mounted) return;
      final controller = rive.RiveWidgetController(
        file,
        artboardSelector: rive.ArtboardSelector.byName('Maya'),
      );
      _controller = controller;
      _model = controller.dataBind(rive.DataBind.auto());
      _play();
      setState(() {});
    } catch (error) {
      debugPrint('Maya unavailable: $error');
    } finally {
      _loading = false;
    }
  }

  @override
  void didUpdateWidget(Maya oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.action != widget.action) {
      _play();
    }
  }

  @override
  void dispose() {
    _pause?.cancel();
    _controller?.dispose();
    _model?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      dimension: widget.size,
      child: IgnorePointer(
        child: _model == null || still
            ? Image.asset(
                'assets/images/maya_welcome.png',
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              )
            : RepaintBoundary(
                child: rive.RiveWidget(
                  controller: _controller!,
                  fit: rive.Fit.contain,
                ),
              ),
      ),
    );
  }
}
