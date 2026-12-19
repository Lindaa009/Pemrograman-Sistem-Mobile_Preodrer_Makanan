import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/phone_utils.dart';

class WhatsAppService {
  Future<bool> openChat(String phone, String message) async {
    if (!isValidPhoneNumber(phone)) return false;
    final number = normalizePhoneNumber(phone);
    final uri = Uri.https('wa.me', '/$number', {'text': message});
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> shareText(String text) async {
    await Share.share(text);
  }
}
