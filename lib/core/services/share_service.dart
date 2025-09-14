import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import '../app_export.dart';

class ShareService {
  static String _formatQuote(String quote, String author) {
    return '"$quote"\n\n— $author\n\nShared from QuoteVibe';
  }

  static Future<void> shareQuote(String quote, String author) async {
    final text = _formatQuote(quote, author);
    await Share.share(text);
  }

  static Future<void> shareToWhatsApp(String quote, String author) async {
    final text = _formatQuote(quote, author);

    try {
      if (Platform.isAndroid) {
        // Try WhatsApp URL scheme first
        final whatsappUrl = 'whatsapp://send?text=${Uri.encodeComponent(text)}';
        if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
          await launchUrl(Uri.parse(whatsappUrl), mode: LaunchMode.externalApplication);
          return;
        }

        // Try web WhatsApp
        final webUrl = 'https://wa.me/?text=${Uri.encodeComponent(text)}';
        if (await canLaunchUrl(Uri.parse(webUrl))) {
          await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
          return;
        }
      } else if (Platform.isIOS) {
        // iOS WhatsApp URL scheme
        final whatsappUrl = 'whatsapp://send?text=${Uri.encodeComponent(text)}';
        if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
          await launchUrl(Uri.parse(whatsappUrl), mode: LaunchMode.externalApplication);
          return;
        }
      }
    } catch (e) {
      // Error launching, fall back to share
    }

    // Fallback to regular share
    await Share.share(text);
  }

  static Future<void> shareToFacebook(String quote, String author) async {
    final text = _formatQuote(quote, author);

    try {
      if (Platform.isAndroid) {
        // Try Facebook app URL scheme
        final fbUrl = 'fb://facewebmodal/f?href=https://www.facebook.com/sharer.php?quote=${Uri.encodeComponent(text)}';
        if (await canLaunchUrl(Uri.parse(fbUrl))) {
          await launchUrl(Uri.parse(fbUrl), mode: LaunchMode.externalApplication);
          return;
        }
      }

      // Web Facebook sharer
      final webUrl = 'https://www.facebook.com/sharer/sharer.php?quote=${Uri.encodeComponent(text)}';
      if (await canLaunchUrl(Uri.parse(webUrl))) {
        await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
        return;
      }
    } catch (e) {
      // Error launching, fall back to share
    }

    // Fallback to regular share
    await Share.share(text);
  }

  static Future<void> shareToInstagram(String quote, String author) async {
    final text = _formatQuote(quote, author);

    try {
      if (Platform.isAndroid) {
        // Try Instagram URL scheme
        const instagramUrl = 'instagram://camera';
        if (await canLaunchUrl(Uri.parse(instagramUrl))) {
          // Instagram doesn't support direct text sharing, so we'll use regular share
          // which will show Instagram as an option
          await Share.share(text);
          return;
        }
      } else if (Platform.isIOS) {
        const instagramUrl = 'instagram://camera';
        if (await canLaunchUrl(Uri.parse(instagramUrl))) {
          await Share.share(text);
          return;
        }
      }
    } catch (e) {
      // Error launching, fall back to share
    }

    // Fallback to regular share
    await Share.share(text);
  }

  static Future<void> shareViaSMS(String quote, String author) async {
    final text = _formatQuote(quote, author);

    try {
      final smsUrl = Platform.isIOS
          ? 'sms:&body=${Uri.encodeComponent(text)}'
          : 'sms:?body=${Uri.encodeComponent(text)}';

      if (await canLaunchUrl(Uri.parse(smsUrl))) {
        await launchUrl(Uri.parse(smsUrl));
        return;
      }
    } catch (e) {
      // Error launching, fall back to share
    }

    // Fallback to regular share
    await Share.share(text);
  }

  static Future<void> shareViaGmail(String quote, String author) async {
    final text = _formatQuote(quote, author);
    final subject = 'Inspirational Quote from QuoteVibe';

    try {
      // Try Gmail app first
      if (Platform.isAndroid) {
        final gmailUrl = 'googlegmail://co?to=&su=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(text)}';
        if (await canLaunchUrl(Uri.parse(gmailUrl))) {
          await launchUrl(Uri.parse(gmailUrl), mode: LaunchMode.externalApplication);
          return;
        }
      }

      // Try general mailto
      final mailtoUrl = 'mailto:?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(text)}';
      if (await canLaunchUrl(Uri.parse(mailtoUrl))) {
        await launchUrl(Uri.parse(mailtoUrl));
        return;
      }
    } catch (e) {
      // Error launching, fall back to share
    }

    // Fallback to regular share
    await Share.share(text);
  }

  static void showShareOptions(BuildContext context, String quote, String author) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ShareOptionsBottomSheet(quote: quote, author: author),
    );
  }
}

class ShareOptionsBottomSheet extends StatelessWidget {
  final String quote;
  final String author;

  const ShareOptionsBottomSheet({
    super.key,
    required this.quote,
    required this.author,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.all(4.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 3.h),

          // Title
          Text(
            'Share Quote',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF2D3748),
            ),
          ),
          SizedBox(height: 3.h),

          // Share options grid
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 3.h,
            crossAxisSpacing: 4.w,
            childAspectRatio: 1,
            children: [
              _buildShareOption(
                context,
                'WhatsApp',
                Icons.chat,
                const Color(0xFF25D366),
                () => ShareService.shareToWhatsApp(quote, author),
              ),
              _buildShareOption(
                context,
                'Instagram',
                Icons.camera_alt,
                const Color(0xFFE4405F),
                () => ShareService.shareToInstagram(quote, author),
              ),
              _buildShareOption(
                context,
                'Facebook',
                Icons.facebook,
                const Color(0xFF1877F2),
                () => ShareService.shareToFacebook(quote, author),
              ),
              _buildShareOption(
                context,
                'SMS',
                Icons.message,
                const Color(0xFF34D399),
                () => ShareService.shareViaSMS(quote, author),
              ),
              _buildShareOption(
                context,
                'Gmail',
                Icons.email,
                const Color(0xFFEA4335),
                () => ShareService.shareViaGmail(quote, author),
              ),
              _buildShareOption(
                context,
                'More',
                Icons.more_horiz,
                const Color(0xFF667EEA),
                () => ShareService.shareQuote(quote, author),
              ),
            ],
          ),
          SizedBox(height: 4.h),
        ],
      ),
    );
  }

  Widget _buildShareOption(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Column(
        children: [
          Container(
            width: 15.w,
            height: 15.w,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: const Color(0xFF718096),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}