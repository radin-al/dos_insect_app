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
import 'package:ripeness_detection_app/app/features/admin/detectable/presentation/bloc/detectable_bloc.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/presentation/ui/detectable_create_page.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/presentation/ui/detectable_edit_page.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/presentation/ui/detectable_search_delegate_page.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/presentation/widgets/detectable_tile_widget.dart';
import 'package:toastification/toastification.dart';

class AdminDetectablePage extends StatefulWidget {
  const AdminDetectablePage({super.key});

  @override
  State<AdminDetectablePage> createState() => _AdminDetectablePageState();
}

class _AdminDetectablePageState extends State<AdminDetectablePage> {
  final ScrollController _scrollController = ScrollController();
  final RefreshController _refreshController = RefreshController();
  String? _selectedYearLevelUid;

  @override
  void initState() {
    super.initState();
    context.read<AdminDetectableBloc>().add(AdminLoadDetectables());
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    init();
    _refreshController.refreshCompleted();
  }

  Future<void> init() async {
    context.read<AdminDetectableBloc>().add(AdminLoadDetectables());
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
                        delegate: AdminTestSearchDelegate(),
                      ).then((selectedDetectable) {
                        if (!mounted || selectedDetectable == null) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AdminEditDetectablePage(detectable: selectedDetectable),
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
        body: BlocConsumer<AdminDetectableBloc, AdminDetectableState>(
          listenWhen: (previous, current) => current is AdminBookActionState,
          buildWhen: (context, current) => current is! AdminBookActionState,
          listener: (context, state) {
            if (state is NavigateToEditBookPageState) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminEditDetectablePage(
                    detectable: state.detectable,
                  ),
                ),
              );
            } else if (state is NavigateToCreateBookPageState) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminCreateDetectablePage(),
                ),
              );
            } else if (state is BookDeletedState) {
              XToast.show(
                context: context,
                message: 'Detectable deleted.',
                toastType: ToastificationType.success,
                color: Theme.of(context).colorScheme.primary,
              );
            } else if (state is BookErrorActionState) {
              XToast.show(
                context: context,
                message: state.message,
                toastType: ToastificationType.error,
                color: Theme.of(context).colorScheme.onError,
              );
            }
          },
          builder: (context, state) {
            if (state is AdminBookLoading) {
              return const Center(child: XLoadingIndicator());
            } else if (state is AdminBookLoaded) {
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
                                            context.read<AdminDetectableBloc>().add(
                                              NavigateToEditAdminDetectablePageEvent(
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
            } else if (state is AdminBookError) {
              return Center(child: Text(state.message));
            }
            return Center(child: XLoadingIndicator());
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            context.read<AdminDetectableBloc>().add(NavigateToCreateDetectablePageEvent());
          },
          child: const Icon(
            Icons.add,
            size: AppConstant.ICON_SIZE,
            color: AppConstant.COLOR_WHITE,
          ),
        ),
        // Center(child: Text('Numbers Content')),
      ),
    );
  }
}
