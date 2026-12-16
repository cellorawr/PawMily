import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_data.dart';
import '../../../core/data/pet_records.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../adoption/data/adoption_application.dart';
import '../data/notification_store.dart';
import '../../adoption/screens/adoption_certificate_screen.dart';
import '../../adoption/screens/adoption_tracking_screen.dart';
import '../../payment/screens/payment_screen.dart';
import '../../payment/screens/pickup_information_screen.dart';
import '../../adoption/screens/follow_up_report_screen.dart';
import '../../profile/widgets/settings_widgets.dart';
import '../../records/screens/adoption_cost_screen.dart';
import '../../records/screens/health_document_screen.dart';

class _Notif {
  _Notif({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.time,
    required this.onOpen,
    this.unread = false,
  });

  final String id;
  final NotifCategory category;
  final String title;
  final String body;
  final String time;
  final void Function(BuildContext context) onOpen;
  bool unread;
}

/// Notification center: daftar notifikasi dengan filter All / Application /
/// Document / Follow-up. Dibuka dari ikon lonceng di Home.
/// TODO(API): ganti dengan GET /api/notifications. Sekarang notifikasi
/// aplikasi dibuat dari aplikasi nyata di sesi ini, sisanya contoh.
class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  static void open(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NotificationCenterScreen()));
  }

  @override
  State<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  @override
  void initState() {
    super.initState();
    NotificationStore.syncFromServer().then((_) {
      if (mounted) setState(() {});
    });
  }

  static const List<String> _filters = ['All', 'Application', 'Document', 'Follow-up'];
  static const List<double> _lefts = [23, 88.5, 194.5, 298];
  static const List<double> _widths = [51.5, 92.5, 90, 91];

  static const Color _brown = Color(0xFF6D4C41);
  static const Color _chipActive = Color(0xFF866A5A);

  int _filter = 0;
  // Dibuat static supaya status "sudah dibaca" bertahan saat halaman dibuka lagi.
  static Set<String> get _read => NotificationStore.read;
  late final List<_Notif> _items = _build();

  static String _timeOf(DateTime t) {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final sameDay = t.year == now.year && t.month == now.month && t.day == now.day;
    return sameDay ? 'Today, ${two(t.hour)}:${two(t.minute)}' : '${t.day}/${t.month}/${t.year}';
  }

  /// Buka tujuan notifikasi aktivitas.
  void _openStored(BuildContext c, StoredNotif n) {
    final pet = PetData.byId(n.petId);
    if (pet == null) return;
    AdoptionApplication? app;
    for (final a in AdoptionApplication.history) {
      if (a.reference == n.reference) app = a;
    }
    if (n.target == NotifTarget.followUp) {
      FollowUpReportScreen.open(c, pet, day: n.day ?? 7);
      return;
    }
    if (app == null) return;
    final a = app;
    switch (n.target) {
      case NotifTarget.payment:
        PaymentScreen.open(c, pet, a);
        break;
      case NotifTarget.pickup:
        PickupInformationScreen.open(c, pet, a);
        break;
      case NotifTarget.certificate:
        if (a.isCompleted) {
          AdoptionCertificateScreen.open(c, pet, a);
        } else {
          _tracking(c, pet, a);
        }
        break;
      default:
        _tracking(c, pet, a);
    }
  }

  void _tracking(BuildContext c, Pet pet, AdoptionApplication a) {
    Navigator.of(c).push(
      MaterialPageRoute<void>(
        builder: (_) => AdoptionTrackingScreen(pet: pet, application: a, popToHome: false),
      ),
    );
  }

  List<_Notif> _build() {
    final list = <_Notif>[];

    // Aktivitas nyata: kirim aplikasi, pembayaran, penolakan, follow-up.
    for (final n in NotificationStore.items) {
      list.add(_Notif(
        id: n.id,
        category: n.category,
        title: n.title,
        body: n.body,
        time: _timeOf(n.at),
        unread: true,
        onOpen: (c) => _openStored(c, n),
      ));
    }

    // Contoh notifikasi (isi kreasi).
    final all = PetData.all;
    final p1 = all.isNotEmpty ? all[0] : null;
    final p2 = all.length > 3 ? all[3] : p1;
    final p3 = all.length > 6 ? all[6] : p1;
    if (p1 != null) {
      list.add(_Notif(
        id: 'doc-vacc',
        category: NotifCategory.document,
        title: 'Vaccination certificate added',
        body: 'The vaccination certificate for ${p1.name} was reviewed by PawMily and is ready to view.',
        time: 'Yesterday',
        unread: true,
        onOpen: (c) => HealthDocumentScreen.open(c, p1, PetRecords.documentsFor(p1).first),
      ));
    }
    if (p2 != null) {
      list.add(_Notif(
        id: 'doc-cost',
        category: NotifCategory.document,
        title: 'Care cost breakdown updated',
        body: 'The care cost for ${p2.name} was updated. Check the new breakdown and proof of payment.',
        time: '2 days ago',
        onOpen: (c) => AdoptionCostScreen.open(c, p2),
      ));
      list.add(_Notif(
        id: 'doc-checkup',
        category: NotifCategory.document,
        title: 'Vet check-up report added',
        body: 'A new check-up report for ${p2.name} is available in the health record.',
        time: '3 days ago',
        onOpen: (c) => HealthDocumentScreen.open(c, p2, PetRecords.documentsFor(p2).last),
      ));
    }
    if (p3 != null) {
      list.add(_Notif(
        id: 'app-tip',
        category: NotifCategory.application,
        title: 'Tip: keep your WhatsApp open',
        body: 'Shelters often reach out on WhatsApp for a short interview while your application is under review.',
        time: '1 week ago',
        onOpen: (c) => pawSnack(c, 'Shelters usually reply within 1–2 days.'),
      ));
    }
    return list;
  }

  bool _isUnread(_Notif n) => n.unread && !_read.contains(n.id);

  bool _matches(_Notif n) {
    switch (_filter) {
      case 1:
        return n.category == NotifCategory.application;
      case 2:
        return n.category == NotifCategory.document;
      case 3:
        return n.category == NotifCategory.followUp;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final visible = _items.where(_matches).toList();
    final unreadCount = visible.where(_isUnread).length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
            Positioned(left: d(24), top: d(57), child: const PawBackButton()),
            Positioned(
              left: 0,
              right: 0,
              top: d(68),
              child: Center(
                child: Text(
                  'Notifications',
                  style: AppText.inter(context, 19.6, weight: FontWeight.w600, height: 1.3),
                ),
              ),
            ),
            for (var i = 0; i < _filters.length; i++)
              Positioned(
                left: d(_lefts[i]),
                top: d(122.5),
                width: d(_widths[i]),
                height: d(31.5),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _filter = i),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == _filter ? _chipActive : Colors.white,
                      borderRadius: BorderRadius.circular(d(16)),
                      boxShadow: i == _filter
                          ? null
                          : const [BoxShadow(color: Color(0x26000000), blurRadius: 3, offset: Offset(0, 1))],
                    ),
                    child: Text(
                      _filters[i],
                      style: AppText.inter(
                        context,
                        11.4,
                        weight: FontWeight.w500,
                        color: i == _filter ? Colors.white : _brown,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              top: d(172),
              bottom: 0,
              child: visible.isEmpty
                  ? const SingleChildScrollView(
                      child: EmptyState(
                        icon: 'pf_bell',
                        title: 'No notifications yet',
                        message: 'Updates about your applications, documents and follow-ups will show up here.',
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.only(bottom: d(30) + bottomInset),
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: d(24), right: d(24), bottom: d(10)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  unreadCount == 0 ? 'You are all caught up' : '$unreadCount new',
                                  style: AppText.inter(context, 12, weight: FontWeight.w600, color: AppColors.muted),
                                ),
                              ),
                              if (unreadCount > 0)
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => setState(() {
                                    NotificationStore.markRead([for (final n in visible) n.id]);
                                  }),
                                  child: Text(
                                    'Mark all as read',
                                    style: AppText.inter(context, 12, weight: FontWeight.w600, color: _brown),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        for (final n in visible) ...[
                          _NotifCard(
                            notif: n,
                            unread: _isUnread(n),
                            onTap: () {
                              setState(() => NotificationStore.markRead([n.id]));
                              n.onOpen(context);
                            },
                          ),
                          SizedBox(height: d(10)),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  const _NotifCard({required this.notif, required this.unread, required this.onTap});

  final _Notif notif;
  final bool unread;
  final VoidCallback onTap;

  static const Color _brown = Color(0xFF6D4C41);

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final String icon;
    final Color tint;
    switch (notif.category) {
      case NotifCategory.application:
        icon = 'pf_checklist';
        tint = const Color(0xFFF3E7DE);
        break;
      case NotifCategory.document:
        icon = 'pf_doc';
        tint = const Color(0xFFF3E7DE);
        break;
      case NotifCategory.followUp:
        icon = 'pf_paw';
        tint = const Color(0xFFF3E7DE);
        break;
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: d(20)),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(d(18)),
            border: Border.all(color: const Color(0xFFEAE5E2), width: 1),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))],
          ),
          padding: EdgeInsets.fromLTRB(d(12), d(12), d(14), d(12)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: d(40),
                height: d(40),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: AssetIcon(icon, width: 20, height: 20, color: _brown),
              ),
              SizedBox(width: d(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notif.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.inter(context, 13, weight: FontWeight.w700, color: _brown, height: 1.3),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: d(8),
                            height: d(8),
                            margin: EdgeInsets.only(left: d(8)),
                            decoration: const BoxDecoration(color: _brown, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    SizedBox(height: d(3)),
                    Text(
                      notif.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.inter(context, 11.5, color: Colors.black, height: 1.4),
                    ),
                    SizedBox(height: d(6)),
                    Text(
                      notif.time,
                      style: AppText.inter(context, 10.5, color: const Color(0xFF8C8C8A), height: 1.2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
