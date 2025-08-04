import 'package:flutter/material.dart';

class SliverSearchAppBar extends StatelessWidget {
  final TextEditingController searchController;
  final Function(String) onSubmitted;
  final Function() onClear;
  final Function() toSetting;
  final Color appBarColor;
  final bool isShowClearButton;

  const SliverSearchAppBar({
    super.key,
    required this.searchController,
    required this.onSubmitted,
    required this.onClear,
    required this.toSetting,
    required this.appBarColor,
    required this.isShowClearButton,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      floating: true,
      elevation: appBarColor == Colors.transparent ? 0 : 4,
      automaticallyImplyLeading: false,
      backgroundColor: appBarColor,
      shadowColor: Colors.black26,
      scrolledUnderElevation: 4.0,
      flexibleSpace: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: appBarColor,
      ),
      title: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: TextField(
          controller: searchController,
          autofocus: false,
          decoration: InputDecoration(
            hintText: 'Search for restaurants...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: isShowClearButton
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      searchController.clear();
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: BorderSide.none,
            ),
            filled: true,
            contentPadding: EdgeInsets.zero,
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: onSubmitted,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: toSetting,
          tooltip: 'Settings',
          color: appBarColor == Colors.transparent
              ? Theme.of(context).colorScheme.secondary
              : Theme.of(context).colorScheme.onPrimary,
        ),
      ],
    );
  }
}
