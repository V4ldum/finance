import 'package:finance/shared/constants/app_padding.dart';
import 'package:material_ui/material_ui.dart';

class DefaultLoadingWidget extends StatelessWidget {
  const DefaultLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppPadding.xxl, vertical: AppPadding.l),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
