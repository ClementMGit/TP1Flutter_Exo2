import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? extraActions;

  const UserAppBar({
    required this.title,
    this.extraActions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return AppBar(
      title: Text(title),
      actions: [
        if (user != null)
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage:
                (user.photoURL != null && user.photoURL!.isNotEmpty)
                    ? NetworkImage(user.photoURL!)
                    : null,
                child: (user.photoURL == null || user.photoURL!.isEmpty)
                    ? const Icon(Icons.person)
                    : null,
              ),
              const SizedBox(width: 8),
              Text(user.email ?? ''),
              const SizedBox(width: 12),
            ],
          ),
        if (extraActions != null) ...extraActions!,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
