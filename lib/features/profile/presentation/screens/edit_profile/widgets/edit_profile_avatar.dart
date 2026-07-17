import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';

class EditProfileAvatar extends StatelessWidget {
  const EditProfileAvatar({
    super.key,
    required this.avatarUrl,
    required this.onPickAvatar,
  });

  final String? avatarUrl;
  final VoidCallback onPickAvatar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.surfaceContainerHigh,
            backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                ? NetworkImage(avatarUrl!)
                : null,
            child: (avatarUrl?.isEmpty ?? true)
                ? const Icon(
                    Icons.person,
                    size: 44,
                    color: AppColors.onSurfaceVariant,
                  )
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Material(
              color: AppColors.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPickAvatar,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
