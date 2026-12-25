import 'dart:async';

import 'package:finance/_l10n/_generated/l10n.dart';
import 'package:finance/features/assets/data/dtos/period_dto.dart';
import 'package:finance/features/assets/domain/models/asset_category_model.dart';
import 'package:finance/features/assets/domain/models/finary_assets_model.dart';
import 'package:finance/features/dashboard/presentation/pages/accounts_dashboard_page.dart';
import 'package:finance/features/dashboard/presentation/pages/distribution_dashboard_page.dart';
import 'package:finance/features/dashboard/presentation/pages/precious_metals_dashboard_page.dart';
import 'package:finance/features/dashboard/presentation/pages/stocks_dashboard_page.dart';
import 'package:finance/features/dashboard/presentation/widgets/last_sync_text.dart';
import 'package:finance/shared/constants/app_padding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part '_generated/providers.g.dart';

@riverpod
class SelectedChartSegmentController extends _$SelectedChartSegmentController {
  @override
  int? build() => null;

  void onSelectedSegmentChanged(int index) {
    if (index < 0) {
      return;
    }

    if (index == state) {
      state = null;
      return;
    }

    state = index;
  }

  void resetState() {
    state = null;
  }
}

@riverpod
class ShowPreciousMetalWeightController extends _$ShowPreciousMetalWeightController {
  @override
  bool build() => false;

  void swap() {
    state = !state;
  }
}

@riverpod
class DashboardTabController extends _$DashboardTabController {
  @override
  int build() {
    return 0;
  }

  void onTabSelected(int value) {
    if (value != state) {
      ref.read(selectedChartSegmentControllerProvider.notifier).resetState();
      state = value;
    }
  }

  TabInformation getCurrentPage(AsyncValue<FinaryAssetsModel> assetsResult) {
    return switch (state) {
      0 => TabInformation(
        title: S.current.stocks,
        body: StocksDashboardPage(
          assetsResult: assetsResult,
          category: AssetCategoryModel.speculative,
        ),
        actions: [
          assetsResult.maybeWhen(
            data:
                (assets) =>
                    assets.lastSyncFinary !=
                            null //
                        ? LastSyncText(sync: assets.lastSyncFinary!)
                        : const SizedBox(),
            orElse: () => const SizedBox(),
          ),
          const SizedBox(width: AppPadding.s),
        ],
      ),
      1 => TabInformation(
        title: S.current.stocks,
        body: StocksDashboardPage(
          assetsResult: assetsResult,
          category: AssetCategoryModel.investment,
        ),
        actions: [
          assetsResult.maybeWhen(
            data:
                (assets) =>
                    assets.lastSyncFinary !=
                            null //
                        ? LastSyncText(sync: assets.lastSyncFinary!)
                        : const SizedBox(),
            orElse: () => const SizedBox(),
          ),
          const SizedBox(width: AppPadding.s),
        ],
      ),
      2 => TabInformation(
        title: S.current.accounts,
        body: AccountsDashboardPage(assetsResult: assetsResult),
        actions: [
          assetsResult.maybeWhen(
            data:
                (assets) =>
                    assets.lastSyncFinary !=
                            null //
                        ? LastSyncText(sync: assets.lastSyncFinary!)
                        : const SizedBox(),
            orElse: () => const SizedBox(),
          ),
          const SizedBox(width: AppPadding.s),
        ],
      ),
      3 => TabInformation(
        title: S.current.preciousMetals,
        body: const PreciousMetalsDashboardPage(),
        actions: [
          Consumer(
            builder: (context, ref, child) {
              return IconButton(
                onPressed: ref.read(showPreciousMetalWeightControllerProvider.notifier).swap,
                icon:
                    ref.watch(showPreciousMetalWeightControllerProvider)
                        ? const Icon(LucideIcons.circleDollarSign)
                        : const Icon(LucideIcons.weight),
              );
            },
          ),
        ],
      ),
      4 => TabInformation(
        title: S.current.distribution,
        body: DistributionDashboardPage(assetsResult: assetsResult),
        actions: [
          assetsResult.maybeWhen(
            data:
                (assets) =>
                    assets.lastSyncFinary !=
                            null //
                        ? LastSyncText(sync: assets.lastSyncFinary!)
                        : const SizedBox(),
            orElse: () => const SizedBox(),
          ),
          const SizedBox(width: AppPadding.s),
        ],
      ),
      _ => throw UnimplementedError('There are no page n°$state'),
    };
  }
}

class TabInformation {
  const TabInformation({required this.title, required this.body, required this.actions});

  final String title;
  final Widget body;
  final List<Widget> actions;
}

@riverpod
class SelectedPeriodController extends _$SelectedPeriodController {
  // Key used to programmatically call the refresh indicator when changing the period
  // ignore: avoid_public_notifier_properties
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

  @override
  PeriodDto build() {
    return PeriodDto.ytd;
  }

  Future<void> onSelected(PeriodDto value) async {
    if (value != state) {
      unawaited(refreshIndicatorKey.currentState?.show());
      state = value;
    }
  }
}
