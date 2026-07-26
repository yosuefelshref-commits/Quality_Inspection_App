// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../../core/theme/app_dimens.dart';
// import '../../../core/theme/app_text_styles.dart';
// import '../providers/trends_provider.dart';
// import '../widgets/trend_chart.dart';

// class TrendsScreen extends StatelessWidget {
//   const TrendsScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (_) => TrendsProvider(),
//       child: const _TrendsBody(),
//     );
//   }
// }

// class _TrendsBody extends StatelessWidget {
//   const _TrendsBody();

//   @override
//   Widget build(BuildContext context) {
//     final provider = context.watch<TrendsProvider>();

//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(title: const Text('Defect Trends')),
//       body: RefreshIndicator(
//         onRefresh: provider.refresh,
//         color: AppColors.actionBlue,
//         child: provider.isLoading
//             ? ListView(
//                 children: const [
//                   SizedBox(height: 160),
//                   Center(
//                     child: CircularProgressIndicator(
//                       color: AppColors.actionBlue,
//                     ),
//                   ),
//                 ],
//               )
//             : provider.error != null
//             ? ListView(
//                 children: [
//                   const SizedBox(height: 120),
//                   Center(
//                     child: Text(
//                       'Something went wrong: ${provider.error}',
//                       style: AppTextStyles.bodyMd,
//                       textAlign: TextAlign.center,
//                     ),
//                   ),
//                 ],
//               )
//             : ListView(
//                 padding: const EdgeInsets.all(AppDimens.marginPage),
//                 children: [
//                   Text('DEFECTS — LAST 30 DAYS', style: AppTextStyles.labelMd),
//                   const SizedBox(height: AppDimens.stackGap),
//                   Container(
//                     padding: const EdgeInsets.all(AppDimens.paddingElement),
//                     decoration: BoxDecoration(
//                       color: AppColors.surfaceContainerLowest,
//                       borderRadius: BorderRadius.circular(AppDimens.radiusLg),
//                       border: Border.all(color: AppColors.cardBorder),
//                     ),
//                     child: TrendChart(trend: provider.trend),
//                   ),
//                 ],
//               ),
//       ),
//     );
//   }
// }
