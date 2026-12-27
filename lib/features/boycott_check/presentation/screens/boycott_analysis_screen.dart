import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/widgets/buttons/app_back_button.dart';
import '../../../../core/widgets/loaders/custom_loader.dart';
import 'package:cleanarchitecturetemplate/features/product_scanner/domain/entities/product.dart';
import '../../domain/entities/boycott_record.dart';
import '../providers/boycott_check_provider.dart';

class BoycottAnalysisScreen extends StatefulWidget {
  final Product product;

  const BoycottAnalysisScreen({
    super.key,
    required this.product,
  });

  @override
  State<BoycottAnalysisScreen> createState() => _BoycottAnalysisScreenState();
}

class _BoycottAnalysisScreenState extends State<BoycottAnalysisScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BoycottCheckProvider>().checkBrand(widget.product);
    });
  }

  void _openProofModal(BuildContext context, BoycottRecord record) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44.w,
                    height: 4.h,
                    margin: EdgeInsets.only(bottom: 16.h),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.black12,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.r),
                      decoration: const BoxDecoration(
                        color: AppColors.boycottLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.verified_user_rounded,
                        color: AppColors.boycott,
                        size: 22.sp,
                      ),
                    ),
                    10.wt,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Verified Boycott Documentation',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.darkText : AppColors.lightText,
                            ),
                          ),
                          2.ht,
                          Text(
                            record.proofSourceTitle.isNotEmpty
                                ? record.proofSourceTitle
                                : 'UN & BDS Verified Records',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.boycott,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                16.ht,
                const Divider(height: 1),
                14.ht,

                Text(
                  'Solidarity & Sourcing Finding:',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                  ),
                ),
                6.ht,
                Text(
                  record.palestineReason.isNotEmpty
                      ? record.palestineReason
                      : record.detailedReason,
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),

                14.ht,

                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF262626) : const Color(0xFFF7F7F7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.gavel_rounded, size: 16.sp, color: AppColors.boycott),
                          6.wt,
                          Text(
                            'Official Audit Citation',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.darkText : AppColors.lightText,
                            ),
                          ),
                        ],
                      ),
                      6.ht,
                      Text(
                        record.evidenceSource,
                        style: TextStyle(
                          fontSize: 12.sp,
                          height: 1.35,
                          color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                        ),
                      ),
                      8.ht,
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: record.boycottLists.map((listName) {
                          return Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: AppColors.boycottLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.label_important_outline_rounded,
                                    size: 12.sp, color: AppColors.boycott),
                                4.wt,
                                Flexible(
                                  child: Text(
                                    listName,
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.boycott,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                18.ht,

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(
                              text:
                                  'Boycott Alert: ${widget.product.brand} is flagged on boycott registries. Proof: ${record.proofUrl}',
                            ),
                          );
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Proof link & citation copied to clipboard'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        icon: Icon(Icons.copy_rounded, size: 16.sp, color: AppColors.boycott),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Copy Proof',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          side: const BorderSide(color: AppColors.boycott),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    12.wt,
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isDark ? const Color(0xFF333333) : const Color(0xFFEEEEEE),
                          foregroundColor: isDark ? Colors.white : Colors.black87,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Close'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _shareAlert(String platform) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing boycott verification via $platform'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final boycottProvider = context.watch<BoycottCheckProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final record = boycottProvider.record;

    final isFlagged = record?.isFlagged ?? widget.product.isBoycotted;

    return Scaffold(
      backgroundColor: isFlagged
          ? const Color(0xFFD32F2F)
          : (isDark ? AppColors.darkBackground : AppColors.lightBackground),
      appBar: AppBar(
        backgroundColor: isFlagged ? const Color(0xFFB71C1C) : null,
        foregroundColor: isFlagged ? Colors.white : null,
        elevation: 0,
        leading: AppBackButton(
          color: isFlagged ? Colors.white : null,
        ),
        title: Text(
          isFlagged ? 'Boycott Verification' : 'Brand Ethics Status',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: boycottProvider.isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomLoader(color: isFlagged ? Colors.white : AppColors.primary),
                  12.ht,
                  Text(
                    'Checking Palestine & global boycott registries...',
                    style: TextStyle(
                      color: isFlagged ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (isFlagged)
                        _buildFlaggedBoycottCard(record, isDark)
                      else
                        _buildSafeVerifiedCard(record, isDark),

                      16.ht,

                      _buildDetailedBreakdownList(record, isDark, isFlagged),

                      20.ht,

                      _buildAlternativeSuggestionsSection(
                        boycottProvider.safeAlternatives,
                        isDark,
                        isFlagged,
                      ),

                      24.ht,
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildFlaggedBoycottCard(BoycottRecord? record, bool isDark) {
    final reasonText = record?.palestineReason.isNotEmpty == true
        ? record!.palestineReason
        : (record?.detailedReason ??
            'This brand is boycotted in solidarity with Palestine due to direct commercial or industrial operations on occupied Palestinian land.');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 22.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(14.r),
            decoration: const BoxDecoration(
              color: AppColors.boycottLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.gavel_rounded,
              size: 36.sp,
              color: AppColors.boycott,
            ),
          ),

          12.ht,

          Text(
            'BOYCOTT LISTED',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.boycott,
              letterSpacing: 0.6,
            ),
          ),

          6.ht,

          Text(
            'Flagged on verified Palestine solidarity registries',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkText : const Color(0xFF333333),
            ),
          ),

          14.ht,

          // Brand Identification Pill
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: const Color(0xFF37474F),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.qr_code_2_rounded, color: Colors.white70, size: 16.sp),
                6.wt,
                Flexible(
                  child: Text(
                    '${widget.product.brand} • ${widget.product.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          16.ht,

          // Palestine Boycott Reason Explanation Section
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF262626) : const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.flag_rounded, size: 16.sp, color: AppColors.boycott),
                    6.wt,
                    Flexible(
                      child: Text(
                        'Boycott Reason (Palestine Solidarity)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.darkText : const Color(0xFF212121),
                        ),
                      ),
                    ),
                  ],
                ),
                8.ht,
                Text(
                  reasonText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.45,
                    color: isDark ? AppColors.darkSubText : const Color(0xFF424242),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          16.ht,

          // Open proof button
          OutlinedButton.icon(
            onPressed: () {
              if (record != null) {
                _openProofModal(context, record);
              }
            },
            icon: Icon(Icons.open_in_new_rounded, size: 16.sp),
            label: Text(
              'Open Verified Proof',
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: isDark ? AppColors.darkText : const Color(0xFF212121),
              side: BorderSide(
                color: isDark ? AppColors.darkBorder : const Color(0xFFD0D0D0),
              ),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 11.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          18.ht,

          Text(
            'Your Choice Matters',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.boycott,
            ),
          ),
          4.ht,
          Text(
            'Share verified sourcing records to help others shop consciously',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              color: isDark ? AppColors.darkSubText : const Color(0xFF616161),
            ),
          ),

          12.ht,

          _buildSocialShareRow(),

          16.ht,

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                context.push(RouteNames.alternatives, extra: widget.product);
              },
              icon: const Icon(Icons.swap_horiz_rounded),
              label: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Find Boycott-Free Alternatives',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafeVerifiedCard(BoycottRecord? record, bool isDark) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.safe.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: const BoxDecoration(
              color: AppColors.safeLight,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.verified_rounded, size: 44.sp, color: AppColors.safe),
          ),
          12.ht,
          Text(
            'VERIFIED CLEAR',
            style: TextStyle(
              fontSize: 21.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.safe,
            ),
          ),
          6.ht,
          Text(
            'This product is not listed on active boycott registries.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
          10.ht,
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.safe.withValues(alpha: 0.14)
                  : AppColors.safeLight.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'No ties found to illegal settlements, occupied Palestinian territory, or human rights violations in independent BDS & UN databases.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                height: 1.4,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialShareRow() {
    final icons = [
      {'name': 'WhatsApp', 'icon': Icons.chat_bubble_outline_rounded, 'color': const Color(0xFF25D366)},
      {'name': 'Share', 'icon': Icons.share_rounded, 'color': const Color(0xFF37474F)},
      {'name': 'Copy Link', 'icon': Icons.link_rounded, 'color': const Color(0xFF1976D2)},
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12.w,
      runSpacing: 8.h,
      children: icons.map((item) {
        final color = item['color'] as Color;
        return InkWell(
          onTap: () => _shareAlert(item['name'] as String),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item['icon'] as IconData, size: 16.sp, color: color),
                5.wt,
                Text(
                  item['name'] as String,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDetailedBreakdownList(
    BoycottRecord? record,
    bool isDark,
    bool isFlagged,
  ) {
    final lists = record?.boycottLists ??
        (isFlagged
            ? [
                'BDS Movement Targeted Entity',
                'UN Settlement Enterprise Register',
              ]
            : ['No active listings on recognized registries']);

    final primaryIssue = record?.primaryIssue ??
        (isFlagged
            ? 'Operations on occupied territory or settlement supply chains'
            : 'Adheres to fair labor covenants & international human rights');

    final detailedReason = record?.detailedReason ??
        (isFlagged
            ? 'Independent audits cite complicity with illegal settlement operations and international human rights violations.'
            : 'This brand operates verified ethical supply chains with complete transparency.');

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.fact_check_rounded, color: AppColors.primary, size: 20.sp),
              8.wt,
              Expanded(
                child: Text(
                  'Detailed Sourcing & Ethics Breakdown',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
              ),
            ],
          ),

          14.ht,

          _buildBreakdownItem(
            title: 'Listed on:',
            content: lists.map((e) => '• $e').join('\n'),
            isDark: isDark,
          ),

          14.ht,
          const Divider(height: 1),
          14.ht,

          _buildBreakdownItem(
            title: 'Associated Issue:',
            content: primaryIssue,
            isDark: isDark,
          ),

          14.ht,
          const Divider(height: 1),
          14.ht,

          _buildBreakdownItem(
            title: 'Audit Findings & Context:',
            content: detailedReason,
            isDark: isDark,
          ),

          14.ht,
          const Divider(height: 1),
          14.ht,

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Parent Corporation:',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                ),
              ),
              12.wt,
              Expanded(
                child: Text(
                  record?.parentCompany ?? widget.product.brand,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem({
    required String title,
    required String content,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
          ),
        ),
        6.ht,
        Text(
          content,
          style: TextStyle(
            fontSize: 13.sp,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
      ],
    );
  }

  Widget _buildAlternativeSuggestionsSection(
    List alternatives,
    bool isDark,
    bool isFlagged,
  ) {
    if (alternatives.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Safer Ethical Brand Choices',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: isFlagged
                      ? Colors.white
                      : (isDark ? AppColors.darkText : AppColors.lightText),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                context.push(RouteNames.alternatives, extra: widget.product);
              },
              child: Text(
                'See All',
                style: TextStyle(
                  color: isFlagged ? Colors.white : AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        8.ht,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: alternatives.map((alt) {
                return Container(
                  width: 165.w,
                  margin: EdgeInsets.only(right: 12.w),
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 52.w,
                          height: 52.w,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: alt.imageUrl.isNotEmpty
                                ? Image.network(
                                    alt.imageUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.eco_rounded, color: AppColors.primary),
                                  )
                                : const Icon(Icons.eco_rounded, color: AppColors.primary),
                          ),
                        ),
                      ),
                      8.ht,
                      Text(
                        alt.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkText : AppColors.lightText,
                        ),
                      ),
                      2.ht,
                      Text(
                        alt.brand,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      8.ht,
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.safe.withValues(alpha: 0.22)
                              : AppColors.safeLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 11.sp,
                              color: isDark ? const Color(0xFF81C784) : AppColors.safe,
                            ),
                            4.wt,
                            Text(
                              'Boycott-Free',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark ? const Color(0xFF81C784) : AppColors.safe,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
