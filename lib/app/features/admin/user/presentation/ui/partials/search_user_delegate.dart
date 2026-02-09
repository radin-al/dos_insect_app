import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class AdminUserSearchDelegate extends SearchDelegate<AppUser?> {
  @override
  ThemeData appBarTheme(BuildContext context) {
    final theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: AppBarTheme(
        iconTheme: IconThemeData(color: theme.colorScheme.onPrimary),
        titleTextStyle: theme.textTheme.bodySmall,
        toolbarTextStyle: theme.textTheme.bodySmall,
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: theme.textTheme.bodySmall,
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        onPressed: () => query = '',
        icon: Icon(
          Icons.clear,
          size: AppConstant.ICON_SIZE,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, null),
      icon: const Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults();

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults();

  Widget _buildSearchResults() {
    // if (query.isEmpty) {
    //   return const Center(child: Text("Search users by name or email..."));
    // }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isNotEqualTo: 'admin')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        // 🔎 filter locally by name OR email
        final results = docs
            .where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final name = (data['name'] ?? '').toString().toLowerCase();
              final email = (data['email'] ?? '').toString().toLowerCase();
              final q = query.toLowerCase();

              return name.contains(q) || email.contains(q);
            })
            .map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return AppUser(
                uid: doc.id,
                email: data['email'] ?? '',
                name: data['name'] ?? '',
                profilePhoto: data['profilePhoto'] ?? '',
              );
            })
            .toList();

        if (results.isEmpty) {
          return const Center(child: Text("No users found"));
        }

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final user = results[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppConstant.GAP_SMALL,
              ),
              leading: CircleAvatar(
                child: CachedNetworkImage(
                  imageUrl: user.profilePhoto!,
                  imageBuilder: (context, imageProvider) =>
                      CircleAvatar(backgroundImage: imageProvider),
                  placeholder: (context, url) => XLoadingIndicator(),
                  errorWidget: (context, url, error) => Image.asset(
                    'lib/app/core/assets/images/default_profile.png',
                  ),
                ),
              ),
              title: Text(
                user.name!,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                user.email,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              onTap: () => close(context, user),
            );
          },
        );
      },
    );
  }
}
