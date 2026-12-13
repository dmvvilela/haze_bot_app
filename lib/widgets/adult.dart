import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/strings.g.dart';

/// A fresh adult action at the sensitive boundary. No stored answer, PIN,
/// birth date or claim of age verification.
Future<bool> askAdult(BuildContext context, {bool leaving = false}) async {
  FocusScope.of(context).unfocus();
  final random = Random.secure();
  final a = 12 + random.nextInt(8);
  final b = 4 + random.nextInt(6);
  var value = '';
  var incorrect = false;
  return await showDialog<bool>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, update) {
            void check() {
              if (int.tryParse(value) == a * b) {
                Navigator.pop(context, true);
              } else {
                update(() => incorrect = true);
              }
            }

            return AlertDialog(
              scrollable: true,
              title: Text(leaving ? t.family.leave : t.planner.gate),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.planner.question(a: a, b: b),
                    key: const Key('adult-question'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('adult-answer'),
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    onChanged: (v) => value = v,
                    onSubmitted: (_) => check(),
                    decoration: InputDecoration(
                      labelText: t.planner.answer,
                      errorText: incorrect ? t.planner.incorrect : null,
                      errorMaxLines: 3,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(leaving ? t.family.stay : t.cards.cancel),
                ),
                FilledButton(
                  onPressed: check,
                  child: Text(leaving ? t.family.exit : t.planner.confirm),
                ),
              ],
            );
          },
        ),
      ) ??
      false;
}

const privacyUrl = 'https://danvilela.com/haze/privacy-policy';
const termsUrl = 'https://danvilela.com/haze/terms';

Future<void> openAdultLink(
  BuildContext context,
  String url, {
  bool authorized = false,
}) async {
  if (!authorized && !await askAdult(context)) return;
  if (!context.mounted) return;
  try {
    if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      return;
    }
  } catch (_) {
    /* The device may not have a browser. */
  }
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(t.planner.linkError)));
  }
}
