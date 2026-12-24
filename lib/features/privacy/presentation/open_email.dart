import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/widgets/app_snack.dart';

Future<void> openEmail(BuildContext context, String address) async {
  if (await _launch(Uri(scheme: 'mailto', path: address))) return;
  await Clipboard.setData(ClipboardData(text: address));
  if (context.mounted) showAppSnack(context, S.of(context).emailCopied);
}

Future<bool> _launch(Uri uri) async {
  try {
    return await launchUrl(uri);
  } on Exception {
    return false;
  }
}
