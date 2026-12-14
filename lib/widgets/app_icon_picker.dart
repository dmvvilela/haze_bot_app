import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../i18n/strings.g.dart';

/// The launcher owns this preference, independently of Haze's face.
class AppIconPicker extends StatefulWidget {
  const AppIconPicker({super.key});

  @override
  State<AppIconPicker> createState() => _AppIconPickerState();
}

class _AppIconPickerState extends State<AppIconPicker> {
  static const _channel = MethodChannel('haze/app_icon');
  String? _current;
  String? _pending;
  bool _failed = false;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.android)) {
      _request();
      if (defaultTargetPlatform == TargetPlatform.android) {
        _lifecycle = AppLifecycleListener(
          onResume: () {
            if (_current != null) _request();
          },
        );
      }
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  Future<void> _request([String? icon]) async {
    if (_pending != null || (icon != null && icon == _current)) return;
    if (icon != null || _failed) {
      setState(() {
        _pending = icon;
        _failed = false;
      });
    }
    String? current = _current;
    bool failed = false;
    try {
      current = await _channel.invokeMethod<String>(
        icon == null ? 'current' : 'select',
        icon,
      );
      final expected = icon ?? _current;
      failed = expected != null && current != expected;
    } on MissingPluginException {
      current = null;
    } on PlatformException {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _current = current;
      _failed = failed;
      _pending = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_current == null && !_failed) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final copy = t.ui;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(copy.appIcon, style: theme.textTheme.titleMedium),
        const SizedBox(height: 2),
        Text(
          defaultTargetPlatform == TargetPlatform.android
              ? copy.appIconAndroidHint
              : copy.appIconHint,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        if (_current != null)
          Row(
            children: [
              _choice('Mint', copy.mintIcon),
              const SizedBox(width: 12),
              _choice('Midnight', copy.midnightIcon),
            ],
          ),
        if (_failed) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              copy.iconError,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
          if (_current == null)
            TextButton(onPressed: _request, child: Text(copy.iconRetry)),
        ],
        const Divider(height: 32),
      ],
    );
  }

  Widget _choice(String icon, String label) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = icon == _current;
    final choose = selected || _pending != null ? null : () => _request(icon);
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        enabled: choose != null,
        child: OutlinedButton(
          onPressed: choose,
          style: OutlinedButton.styleFrom(
            backgroundColor: selected
                ? colors.primary.withValues(alpha: .09)
                : Colors.transparent,
            side: BorderSide(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 2 : 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(3),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/${icon.toLowerCase()}.webp',
                        width: 68,
                        height: 68,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  if (selected || _pending == icon)
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      child: selected
                          ? const Icon(Icons.check_rounded, size: 18)
                          : SizedBox.square(
                              dimension: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.onPrimary,
                              ),
                            ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
