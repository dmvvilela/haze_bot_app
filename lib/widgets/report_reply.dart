import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../i18n/strings.g.dart';

enum ReplyConcern { unsafe, language, unkind, other }

/// The protocol accepts an enum only. There is no text field, chat history,
/// device identifier, receipt, audio or photo in a report.
Future<bool> sendConcern(ReplyConcern concern) async {
  final client = HttpClient()
    ..userAgent = 'Haze'
    ..connectionTimeout = const Duration(seconds: 8);
  try {
    final request = await client.postUrl(
      Uri.https('danvilela.com', '/haze/report'),
    );
    request.followRedirects = false;
    request.headers.contentType = ContentType.json;
    final payload = utf8.encode(jsonEncode({'reason': concern.name}));
    request.contentLength = payload.length;
    request.add(payload);
    final response = await request.close().timeout(const Duration(seconds: 12));
    return response.statusCode == HttpStatus.noContent;
  } catch (_) {
    return false;
  } finally {
    client.close(force: true);
  }
}

Future<void> reportReply(
  BuildContext context, {
  Future<bool> Function(ReplyConcern) submit = sendConcern,
}) async {
  ReplyConcern? selected;
  var sending = false;
  var failed = false;
  final copy = t.planner;
  final sent = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => PopScope(
        canPop: !sending,
        child: AlertDialog(
          scrollable: true,
          title: Text(copy.report),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(copy.reportDetail),
              const SizedBox(height: 12),
              for (final reason in ReplyConcern.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(copy.reasons[reason.index]),
                  leading: Icon(
                    selected == reason
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  selected: selected == reason,
                  onTap: sending ? null : () => update(() => selected = reason),
                ),
              if (failed)
                Text(
                  copy.sendError,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.pop(context),
              child: Text(t.cards.cancel),
            ),
            FilledButton(
              onPressed: sending || selected == null
                  ? null
                  : () async {
                      update(() {
                        sending = true;
                        failed = false;
                      });
                      final ok = await submit(selected!);
                      if (!context.mounted) return;
                      if (ok) {
                        Navigator.pop(context, true);
                      } else {
                        update(() {
                          sending = false;
                          failed = true;
                        });
                      }
                    },
              child: Text(sending ? t.plus.working : copy.send),
            ),
          ],
        ),
      ),
    ),
  );
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(copy.sent)));
  }
}
