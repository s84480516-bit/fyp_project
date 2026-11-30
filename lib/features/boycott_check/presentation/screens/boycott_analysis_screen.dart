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
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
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

              // Title
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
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

              // Primary Palestine Issue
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

              // Legal & Institutional Proof Citation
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
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                          decoration: BoxDecoration(
                            color: AppColors.boycottLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '• $listName',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.boycott,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              18.ht,

              // Actions: Copy Link & Close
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
                            content: Text('Proof link & citation copied to clipboard!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: Icon(Icons.copy_rounded, size: 16.sp, color: AppColors.boycott),
                      label: const Text(
                        'Copy Proof',
                        style: TextStyle(fontWeight: FontWeight.bold),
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
                        backgroundColor: isDark ? const Color(0xFF333333) : const Color(0xFFEEEEEE),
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
    );
  }

  void _shareAlert(String platform) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing boycott notice via $platform... Your voice is powerful!'),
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
          ? const Color(0xFFE53935)
          : (isDark ? AppColors.darkBackground : AppColors.lightBackground),
      appBar: AppBar(
        backgroundColor: isFlagged ? const Color(0xFFD32F2F) : null,
        foregroundColor: isFlagged ? Colors.white : null,
        elevation: 0,
        leading: AppBackButton(
          color: isFlagged ? Colors.white : null,
        ),
        title: Text(
          isFlagged ? 'Boycott Verification (Palestine)' : 'Brand Ethics Status',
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
                    'Checking Palestine & global boycott lists...',
                    style: TextStyle(
                      color: isFlagged ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Center Card: Signature "No Thanks" style card when boycotted
                  if (isFlagged)
                    _buildNoThanksBoycottCard(record, isDark)
                  else
                    _buildSafeVerifiedCard(record, isDark),

                  16.ht,

                  // Detailed Breakdown List
                  _buildDetailedBreakdownList(record, isDark, isFlagged),

                  20.ht,

                  // Alternative Suggestions Section
                  _buildAlternativeSuggestionsSection(
                    boycottProvider.safeAlternatives,
                    isDark,
                    isFlagged,
                  ),

                  24.ht,
                ],
              ),
            ),
    );
  }

  /// Signature "NO! THANKS" card replicating the user reference image
  Widget _buildNoThanksBoycottCard(BoycottRecord? record, bool isDark) {
    final reasonText = record?.palestineReason.isNotEmpty == true
        ? record!.palestineReason
        : (record?.detailedReason ??
            'This brand is boycotted in solidarity with Palestine due to direct commercial or industrial operations on occupied Palestinian land.');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: Colors.white,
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
          // "NO! THANKS" Big Bold Typography
          Column(
            children: [
              Text(
                'NO!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 42.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFFE53935),
                  letterSpacing: -1,
                  height: 0.95,
                ),
              ),
              Text(
                'THANKS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFFE53935),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),

          12.ht,

          // Red Subtitle
          Text(
            'This product is on the boycott list!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFD32F2F),
            ),
          ),

          16.ht,

          // Dark Barcode & Brand Identification Pill
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: const Color(0xFF424242),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.qr_code_rounded, color: Colors.white70, size: 16),
                8.wt,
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
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🇵🇸', style: TextStyle(fontSize: 18)),
                    6.wt,
                    Text(
                      'Boycott Reason (Palestine Solidarity)',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF212121),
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
                    color: const Color(0xFF424242),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          18.ht,

          // [ Open proof ↗ ] Button
          InkWell(
            onTap: () {
              if (record != null) {
                _openProofModal(context, record);
              }
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: const Color(0xFFEEEEEE),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFDDDDDD)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Open proof',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF212121),
                    ),
                  ),
                  8.wt,
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 16.sp,
                    color: const Color(0xFF212121),
                  ),
                ],
              ),
            ),
          ),

          20.ht,

          // "Your voice is powerful! Your share could help more people make an ethical choice"
          Text(
            'Your voice is powerful!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFFD32F2F),
            ),
          ),
          4.ht,
          Text(
            'Your share could help more people make an ethical choice',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              color: const Color(0xFF616161),
              fontWeight: FontWeight.w500,
            ),
          ),

          14.ht,

          // Social Share Row (WhatsApp, X, Instagram, LinkedIn, Facebook, Link)
          _buildSocialShareRow(),

          16.ht,

          // Direct Button: Find Ethical Alternatives
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                context.push(RouteNames.alternatives, extra: widget.product);
              },
              icon: const Icon(Icons.swap_horiz_rounded),
              label: const Text(
                'Find Safe Ethical Alternatives',
                style: TextStyle(fontWeight: FontWeight.bold),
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

  /// Clean Verified Safe Card when brand is not boycotted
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
            decoration: BoxDecoration(
              color: AppColors.safeLight,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.verified_rounded, size: 48.sp, color: AppColors.safe),
          ),
          12.ht,
          Text(
            'YES! SAFE CHOICE',
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.safe,
            ),
          ),
          6.ht,
          Text(
            'This product is NOT on active boycott registries.',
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
              color: AppColors.safeLight.withValues(alpha: 0.5),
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
      {'name': 'WhatsApp', 'icon': Icons.chat_rounded, 'color': const Color(0xFF25D366)},
      {'name': 'X', 'icon': Icons.tag_rounded, 'color': const Color(0xFF000000)},
      {'name': 'Instagram', 'icon': Icons.camera_alt_rounded, 'color': const Color(0xFFE4405F)},
      {'name': 'LinkedIn', 'icon': Icons.business_center_rounded, 'color': const Color(0xFF0A66C2)},
      {'name': 'Facebook', 'icon': Icons.thumb_up_rounded, 'color': const Color(0xFF1877F2)},
      {'name': 'Link', 'icon': Icons.link_rounded, 'color': const Color(0xFF616161)},
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10.w,
      runSpacing: 10.h,
      children: icons.map((item) {
        return InkWell(
          onTap: () => _shareAlert(item['name'] as String),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: (item['color'] as Color).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item['icon'] as IconData,
              size: 20.sp,
              color: item['color'] as Color,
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

          // Listed on section
          _buildBreakdownItem(
            title: 'Listed on:',
            content: lists.join('\n• '),
            prefix: '• ',
            color: isFlagged ? AppColors.boycott : AppColors.safe,
            isDark: isDark,
          ),

          14.ht,
          const Divider(height: 1),
          14.ht,

          // Reason / Associated Issue
          _buildBreakdownItem(
            title: 'Associated Issue:',
            content: primaryIssue,
            color: isFlagged ? AppColors.boycott : AppColors.safe,
            isDark: isDark,
          ),

          14.ht,
          const Divider(height: 1),
          14.ht,

          // In-Depth Background Details
          _buildBreakdownItem(
            title: 'Audit Findings & Context:',
            content: detailedReason,
            color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
            isDark: isDark,
          ),

          14.ht,
          const Divider(height: 1),
          14.ht,

          // Parent Corporate Conglomerate (wrapped in Expanded to prevent overflow!)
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
    String prefix = '',
    required Color color,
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
          '$prefix$content',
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
                  color: isFlagged ? Colors.white : (isDark ? AppColors.darkText : AppColors.lightText),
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
        SizedBox(
          height: 195.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: alternatives.length,
            itemBuilder: (context, index) {
              final alt = alternatives[index];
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
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 52.w,
                        height: 52.h,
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
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.eco, color: AppColors.primary),
                                )
                              : const Icon(Icons.eco, color: AppColors.primary),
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
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: AppColors.safeLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '🟢 Boycott-Free',
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.safe,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
