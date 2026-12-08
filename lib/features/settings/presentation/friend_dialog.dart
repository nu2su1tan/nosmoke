import 'package:flutter/cupertino.dart';

import '../../../core/services/contact_picker.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/utils/phone.dart';
import '../domain/friend.dart';
import '../../../l10n/tr.dart';

/// Нативный iOS-диалог ввода контакта друга. Возвращает null при отмене.
/// С [contacts] номер можно выбрать из адресной книги.
Future<Friend?> showFriendDialog(
  BuildContext context, {
  Friend? initial,
  ContactPicker? contacts,
}) {
  return showCupertinoDialog<Friend>(
    context: context,
    builder: (_) => _FriendDialog(initial: initial, contacts: contacts),
  );
}

class _FriendDialog extends StatefulWidget {
  const _FriendDialog({this.initial, this.contacts});

  final Friend? initial;
  final ContactPicker? contacts;

  @override
  State<_FriendDialog> createState() => _FriendDialogState();
}

class _FriendDialogState extends State<_FriendDialog> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _phone = TextEditingController(text: widget.initial?.phone ?? '');
  bool _showError = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  /// Подставляет имя и номер из выбранного контакта. Имя, которое человек
  /// уже ввёл сам, не перезаписывается.
  Future<void> _pickContact() async {
    final picked = await widget.contacts!.pickPhone();
    if (picked == null || !mounted) return;
    setState(() {
      if (_name.text.trim().isEmpty) _name.text = picked.name;
      _phone.text = picked.phone;
      _showError = !isValidPhone(picked.phone);
    });
  }

  void _save() {
    if (!isValidPhone(_phone.text)) {
      setState(() => _showError = true);
      return;
    }
    Navigator.pop(
      context,
      Friend(name: _name.text.trim(), phone: normalizePhone(_phone.text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return CupertinoAlertDialog(
      title: Text(tr.friendTitle),
      content: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          children: [
            CupertinoTextField(
              key: const Key('friend-name'),
              controller: _name,
              placeholder: tr.friendName,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 8),
            CupertinoTextField(
              key: const Key('friend-phone'),
              controller: _phone,
              placeholder: tr.friendPhone,
              keyboardType: TextInputType.phone,
            ),
            if (widget.contacts != null)
              CupertinoButton(
                key: const Key('friend-from-contacts'),
                padding: const EdgeInsets.only(top: 10),
                minimumSize: Size.zero,
                onPressed: _pickContact,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.person_crop_circle,
                      size: 18,
                      color: c.ink,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        tr.friendFromContacts,
                        style: t.callout.copyWith(color: c.ink),
                      ),
                    ),
                  ],
                ),
              ),
            if (_showError) ...[
              const SizedBox(height: 8),
              Text(
                tr.friendBadPhone,
                style: t.caption.copyWith(color: c.accent),
              ),
            ],
          ],
        ),
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context),
          child: Text(tr.cancel),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: _save,
          child: Text(tr.save),
        ),
      ],
    );
  }
}
