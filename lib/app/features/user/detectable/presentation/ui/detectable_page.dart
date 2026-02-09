// ignore_for_file: use_build_context_synchronously, deprecated_member_use
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:ripeness_detection_app/app/components/button/search_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/components/toast/toast_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/presentation/bloc/detectable_bloc.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/presentation/ui/detectable_view_page.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/presentation/ui/detectable_search_delegate_page.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/presentation/widgets/detectable_tile_widget.dart';
import 'package:toastification/toastification.dart';

class UserDetectablePage extends StatefulWidget {
  const UserDetectablePage({super.key});

  @override
  State<UserDetectablePage> createState() => _UserDetectablePageState();
}

class _UserDetectablePageState extends State<UserDetectablePage> {
  final ScrollController _scrollController = ScrollController();
  final RefreshController _refreshController = RefreshController();
  String? _selectedYearLevelUid;

  @override
  void initState() {
    super.initState();
    context.read<UserDetectableBloc>().add(UserLoadDetectableEvent());
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    init();
    _refreshController.refreshCompleted();
  }

  Future<void> init() async {
    context.read<UserDetectableBloc>().add(UserLoadDetectableEvent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstant.EDGE_GAP,
            ),
            child: Row(
              children: [
                Text('Detectables'),
                const XGap(gap: AppConstant.GAP_SMALL),
                Expanded(
                  child: XSearchButton(
                    label: 'Search',
                    icon: CupertinoIcons.search,
                    color: Theme.of(context).colorScheme.onPrimary,
                    onTap: () {
                      showSearch(
                        context: context,
                        delegate: UserSearchDelegate(),
                      ).then((selectedDetectable) {
                        if (!mounted || selectedDetectable == null) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UserViewDetectablePage(detectable: selectedDetectable),
                          ),
                        );
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        body: BlocConsumer<UserDetectableBloc, UserDetectableState>(
          listenWhen: (previous, current) => current is UserDetectableActionState,
          buildWhen: (context, current) => current is! UserDetectableActionState,
          listener: (context, state) {
            if (state is NavigateToViewDetectableState) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UserViewDetectablePage(
                    detectable: state.detectable,
                  ),
                ),
              );
            } else if (state is UserErrorActionState) {
              XToast.show(
                context: context,
                message: state.message,
                toastType: ToastificationType.error,
                color: Theme.of(context).colorScheme.onError,
              );
            }
          },
          builder: (context, state) {
            if (state is UserDetectableLoadingState) {
              return const Center(child: XLoadingIndicator());
            } else if (state is UserDetectableLoadedState) {
              if (state.detectables.isEmpty) {
                return Center(
                  child: Text(
                    'No detectable yet.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              }
              return Column(
                children: [
                  // Filter button
                  Padding(
                    padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Showing all detectables (${state.detectables.length})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: state.detectables.isEmpty
                        ? Center(
                            child: Text(
                              _selectedYearLevelUid == null
                                  ? 'No detectable yet.'
                                  : 'No detectables found for this year level.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          )
                        : SmartRefresher(
                            controller: _refreshController,
                            onRefresh: _onRefresh,
                            header: ClassicHeader(
                              textStyle: Theme.of(context).textTheme.bodySmall!,
                              refreshingIcon: CupertinoActivityIndicator(
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                              refreshStyle: RefreshStyle.Follow,
                              refreshingText: '',
                              releaseText: '',
                              completeText: '',
                              failedText: '',
                              completeIcon: null,
                            ),
                            child: CustomScrollView(
                              slivers: [
                                SliverPadding(
                                  padding: const EdgeInsets.all(
                                    AppConstant.EDGE_GAP,
                                  ),
                                  sliver: SliverGrid(
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          crossAxisSpacing:
                                              AppConstant.EDGE_GAP,
                                          mainAxisSpacing: AppConstant.EDGE_GAP,
                                          childAspectRatio: 0.65,
                                        ),
                                    delegate: SliverChildBuilderDelegate((
                                      context,
                                      index,
                                    ) {
                                      final book = state.detectables[index];
                                      return SizedBox(
                                        width: 150,
                                        child: XBookCardWidget(
                                          key: ValueKey(book.uid),
                                          isToggleLikeFavorite: false,
                                          detectable: book,
                                          currentUserId: FirebaseAuth
                                              .instance
                                              .currentUser!
                                              .uid,
                                          onTap: () {
                                            context.read<UserDetectableBloc>().add(
                                              NavigateToViewDetectableEvent(
                                                detectable: book,
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    }, childCount: state.detectables.length),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              );
            } else if (state is UserDetectableErrorState) {
              return Center(child: Text(state.message));
            }
            return Center(child: XLoadingIndicator());
          },
        ),
        // Center(child: Text('Numbers Content')),
      ),
    );
  }
}
