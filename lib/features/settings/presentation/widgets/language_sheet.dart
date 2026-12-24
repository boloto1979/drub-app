import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/providers/locale_provider.dart';
import '../../../../shared/widgets/app_sheet.dart';

Future<void> showLanguageSheet(BuildContext context) => showAppSheet<void>(
      context,
      title: S.of(context).language,
      children: (_) => const [_LanguageOptions()],
    );

class _LanguageOptions extends ConsumerWidget {
  const _LanguageOptions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final chosen = ref.watch(localeNotifierProvider);
    final notifier = ref.read(localeNotifierProvider.notifier);
    final phone = basicLocaleListResolution(
      View.of(context).platformDispatcher.locales,
      S.supportedLocales,
    );

    void select(Future<void> Function() change) {
      Navigator.pop(context);
      change();
    }

    return Column(
      children: [
        _LanguageOption(
          title: s.sameAsPhone,
          subtitle: s.phoneLanguage(lookupS(phone).languageName),
          selected: chosen == null,
          onTap: () => select(notifier.followPhone),
        ),
        for (final locale in S.supportedLocales) ...[
          const Divider(height: 1, color: AppColors.lightDivider),
          _LanguageOption(
            title: lookupS(locale).languageName,
            selected: chosen == locale,
            onTap: () => select(() => notifier.choose(locale)),
          ),
        ],
      ],
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: selected
                              ? AppText.row(
                                  color: AppColors.maroon,
                                  weight: FontWeight.w600,
                                )
                              : AppText.row(),
                        ),
                        if (subtitle != null)
                          Text(subtitle!, style: AppText.caption()),
                      ],
                    ),
                  ),
                  if (selected)
                    const Icon(Icons.check, color: AppColors.maroon, size: 22),
                ],
              ),
            ),
          ),
        ),
      );
}
