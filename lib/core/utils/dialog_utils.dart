import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:flutter/material.dart';

class DialogUtils {
  static Future<void> showLoadingDialog(
    BuildContext context, {
    String message = "Loading ...",
    bool barrierDismissible = false,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            16.horizontalSpacing,
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  static void hideDialog(BuildContext context) {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  static Future<void> showActionDialog(
    BuildContext context, {
    String? message,
    String? title,
    String? postActionTitle,
    Future<void> Function()? postAction,
    String? negativeActionTitle,
    Future<void> Function()? negativeAction,
    bool barrierDismissible = false,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => AlertDialog(
        title: title != null ? Text(title) : null,
        content: message != null ? Text(message) : null,
        actions: [
          if (negativeActionTitle != null)
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                if (negativeAction != null) {
                  await negativeAction();
                }
              },
              child: Text(negativeActionTitle),
            ),
          if (postActionTitle != null)
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                if (postAction != null) {
                  await postAction();
                }
              },
              child: Text(postActionTitle),
            ),
        ],
      ),
    );
  }
}
