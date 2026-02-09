
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/domain/entities/detectable.dart';
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class UserSearchDelegate extends SearchDelegate<UserDetectable?> {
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
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('detectables')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        final results = docs
            .where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final name = (data['name'] ?? '').toString().toLowerCase();
              final appearance = (data['appearance'] ?? '').toString().toLowerCase();
              final q = query.toLowerCase();

              return name.contains(q) || appearance.contains(q);
            })
            .map((doc) {
              final json = doc.data() as Map<String, dynamic>;
              return UserDetectable(
                uid: doc.id,
                userId: json['userId'] as String?,
                name: json['name'] as String? ?? '',
                scientificName: json['scientificName'] as String? ?? '',
                description: json['description'] as String? ?? '',
                appearance: json['appearance'] as String?,
                thumbnailUrl: json['thumbnailUrl'] as String?,
                imageUrls: (json['imageUrls'] as List<dynamic>? ?? [])
                    .map((e) => e.toString())
                    .toList(),
                likes: (json['likes'] as List<dynamic>? ?? [])
                    .map((e) => e.toString())
                    .toList(),
                views: (json['views'] as List<dynamic>? ?? [])
                    .map((e) => e.toString())
                    .toList(),
                dayFrom: (json['dayFrom'] as num?)?.toInt() ?? 0,
                dayTo: (json['dayTo'] as num?)?.toInt() ?? 0,
                daysToRot: json['daysToRot'] == null
                    ? null
                    : (json['daysToRot'] as num).toInt(),
                createdAt: json['createdAt'] != null
                    ? DateTime.tryParse(json['createdAt'].toString()) ??
                          DateTime.now()
                    : DateTime.now(),
              );
            })
            .toList();

        if (results.isEmpty) {
          return const Center(child: Text("No detectables found"));
        }

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final user = results[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppConstant.GAP_SMALL,
              ),
              title: Text(
                user.name,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
              ),
              onTap: () => close(context, user),
            );
          },
        );
      },
    );
  }
}
