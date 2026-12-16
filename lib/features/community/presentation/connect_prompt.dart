import 'package:flutter/cupertino.dart';

import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_type.dart';
import '../../account/presentation/account_controller.dart';
import '../../account/presentation/server_dialog.dart';
import '../../../l10n/tr.dart';

/// Заглушка для разделов, которым нужен сервер.
class ConnectPrompt extends StatelessWidget {
  const ConnectPrompt({
    super.key,
    required this.account,
    required this.title,
    required this.body,
  });

  final AccountController account;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.headline),
          const SizedBox(height: 8),
          Text(body, style: t.callout),
          const SizedBox(height: 16),
          AppButton(
            key: const Key('connect-server'),
            label: tr.cmConnectServer,
            style: AppButtonStyle.outlined,
            compact: true,
            expand: false,
            onPressed: () => showServerDialog(context, account),
          ),
        ],
      ),
    );
  }
}
