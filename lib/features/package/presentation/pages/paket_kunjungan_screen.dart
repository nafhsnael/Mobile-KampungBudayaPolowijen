import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/config/theme.dart';
import '../../../../core/utils/url_helper.dart';
import '../../domain/entities/package_entities.dart';
import '../controller/package_controller.dart';

class PaketKunjunganScreen extends StatefulWidget {
  const PaketKunjunganScreen({super.key});

  @override
  State<PaketKunjunganScreen> createState() => _PaketKunjunganScreenState();
}

class _PaketKunjunganScreenState extends State<PaketKunjunganScreen> {
  static const _cream = Color(0xFFFFF7EA);
  static const _cardBrown = Color(0xFF4B291F);
  static const _terracotta = Color(0xFFA44132);

  final _controller = PackageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final package = _controller.selectedPackage;
        final activity = _controller.selectedActivity;
        if (activity != null) {
          return Scaffold(
            backgroundColor: _cream,
            body: SafeArea(child: _buildActivityDetail(activity)),
          );
        }
        return Scaffold(
          backgroundColor: _cream,
          appBar: AppBar(
            backgroundColor: _cream,
            leading: package == null
                ? null
                : IconButton(
                    tooltip: 'Kembali ke paket',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _controller.closePackage,
                  ),
            title: Text(package == null ? 'Paket Kunjungan' : 'Detail Paket'),
          ),
          body: package == null
              ? _buildPackageList()
              : _buildPackageDetail(package),
        );
      },
    );
  }

  Widget _buildPackageList() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        _buildHero(),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: _buildTabs(),
        ),
        if (_controller.isPackageTab) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Pilih pengalaman budaya untuk kunjunganmu',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: _cardBrown,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: GridView.builder(
              itemCount: _controller.packages.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (context, index) =>
                  _buildPackageCard(_controller.packages[index]),
            ),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
            child: _buildRoutineCards(),
          ),
      ],
    );
  }

  Widget _buildHero() {
    return SizedBox(
      height: 190,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/login.jpg', fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xCC20100C)],
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 20,
            bottom: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _controller.heroTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _controller.heroSubtitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _BannerDot(active: true),
                SizedBox(width: 5),
                _BannerDot(active: false),
                SizedBox(width: 5),
                _BannerDot(active: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _cream,
        border: Border.all(color: _cardBrown, width: 1),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          _buildTabButton('Paket Kunjungan', 0),
          _buildTabButton('Jadwal Rutin', 1),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int tabIndex) {
    final isSelected = _controller.selectedTab == tabIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () => _controller.selectTab(tabIndex),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? _cardBrown : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : _cardBrown,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPackageCard(VisitPackage package) {
    return Material(
      color: _cardBrown,
      borderRadius: BorderRadius.circular(13),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _controller.openPackage(package),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.asset(
                package.imageAsset ?? 'assets/images/login.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 9, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    package.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_controller.formatPrice(package.pricePerPerson)} / orang',
                    style: const TextStyle(
                      color: Color(0xFFEAC47B),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutineCards() {
    return Column(
      children: [
        for (final activity in _controller.activities) ...[
          _buildRoutineCard(activity),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildRoutineCard(RoutineActivity activity) {
    return Material(
      color: _cardBrown,
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _controller.openActivity(activity),
        child: SizedBox(
          height: 94,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(7),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    activity.imageAsset,
                    width: 72,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(2, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        activity.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFEAC47B),
                          fontSize: 13,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        activity.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 9,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _terracotta,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${activity.day} · ${activity.time}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Icon(
                  Icons.chevron_right,
                  color: Colors.white70,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPackageDetail(VisitPackage package) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: 210,
          width: double.infinity,
          child: Image.asset(
            package.imageAsset ?? 'assets/images/login.jpg',
            fit: BoxFit.cover,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                package.name,
                style: const TextStyle(
                  color: _cardBrown,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_controller.formatPrice(package.pricePerPerson)} / orang · '
                '${package.duration}',
                style: const TextStyle(color: _cardBrown, fontSize: 13),
              ),
              const Divider(height: 24),
              const Text(
                'Apa yang akan didapatkan?',
                style: TextStyle(
                  color: _cardBrown,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              for (final facility in package.facilities) _buildBullet(facility),
              _buildBullet('Bebas dokumentasi'),
              _buildBullet('Pengalaman budaya bersama warga'),
              const Divider(height: 24),
              const Text(
                'Opsi Tambahan',
                style: TextStyle(
                  color: _cardBrown,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 5),
              _buildOption('Tambahan sesi edukasi', true),
              _buildOption('Dokumentasi foto kegiatan', true),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _orderViaWhatsApp(package),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFA64032),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('Pesan via WhatsApp'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _orderViaWhatsApp(VisitPackage package) async {
    try {
      final launched = await UrlHelper.openWhatsApp(
        PackageController.whatsappNumber,
        message: _controller.orderMessage(package),
      );
      if (!launched && mounted) {
        UrlHelper.showLaunchError(
          context,
          'WhatsApp tidak dapat dibuka. Silakan coba lagi.',
        );
      }
    } on PlatformException catch (error) {
      debugPrint('Gagal membuka WhatsApp: $error');
      if (mounted) {
        UrlHelper.showLaunchError(
          context,
          'Terjadi kendala saat membuka WhatsApp. Silakan coba lagi.',
        );
      }
    }
  }

  Widget _buildBullet(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 3, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(color: _cardBrown, fontSize: 13)),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: _cardBrown, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(String label, bool included) {
    return Row(
      children: [
        Icon(
          included ? Icons.check_box : Icons.check_box_outline_blank,
          color: included ? AppTheme.maroon : _cardBrown,
          size: 19,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: _cardBrown, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildActivityDetail(RoutineActivity activity) {
    return Column(
      children: [
        SizedBox(
          height: 225,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(activity.imageAsset, fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x44000000),
                      Colors.transparent,
                      _cream,
                    ],
                    stops: [0, 0.55, 1],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                top: 10,
                child: Material(
                  color: _cream.withValues(alpha: 0.95),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Kembali ke jadwal rutin',
                    onPressed: _controller.closeActivity,
                    icon: const Icon(Icons.arrow_back, color: _cardBrown),
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 10,
                child: Text(
                  activity.name,
                  style: const TextStyle(
                    color: _cardBrown,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
            children: [
              const Text(
                'Kegiatan rutin Kampung Budaya Polowijen.',
                style: TextStyle(color: Color(0xFF75665B), fontSize: 11),
              ),
              const SizedBox(height: 28),
              const Text(
                'Tentang Kegiatan',
                style: TextStyle(
                  color: _cardBrown,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                activity.description,
                style: const TextStyle(
                  color: Color(0xFF75665B),
                  fontSize: 11,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${activity.day} · ${activity.time} WIB',
                      style: const TextStyle(
                        color: Color(0xFF75665B),
                        fontSize: 10,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Petunjuk lokasi',
                    visualDensity: VisualDensity.compact,
                    onPressed: _openLocation,
                    icon: const Icon(Icons.map_outlined, color: _cardBrown),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildActivityInfo(activity),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityInfo(RoutineActivity activity) {
    const gold = Color(0xFFC99B45);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: _cardBrown,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Jadwal', style: TextStyle(color: gold, fontSize: 9)),
          Text(
            'Setiap ${activity.day}',
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
          const SizedBox(height: 10),
          const Text('Biaya', style: TextStyle(color: gold, fontSize: 9)),
          const Text(
            'Gratis dan terbuka untuk umum',
            style: TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Future<void> _openLocation() async {
    final launched =
        await UrlHelper.openMaps('Kampung Budaya Polowijen, Malang');
    if (!launched && mounted) {
      UrlHelper.showLaunchError(context, 'Peta tidak dapat dibuka.');
    }
  }
}

class _BannerDot extends StatelessWidget {
  const _BannerDot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: active ? 7 : 5,
      height: active ? 7 : 5,
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.white60,
        shape: BoxShape.circle,
      ),
    );
  }
}