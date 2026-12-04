import 'package:polowijen_mobile/features/event/data/event_repository.dart';
import 'package:polowijen_mobile/features/event/domain/entities/cultural_event.dart';
import 'package:polowijen_mobile/features/package/data/package_repository.dart';
import 'package:polowijen_mobile/features/package/domain/entities/package_entities.dart';
import 'package:polowijen_mobile/features/profile/data/profile_repository.dart';
import 'package:polowijen_mobile/features/profile/domain/entities/app_user.dart';
import 'package:polowijen_mobile/features/umkm/data/umkm_repository.dart';
import 'package:polowijen_mobile/features/umkm/domain/entities/umkm_product.dart';

class FixtureEventRepository extends EventRepository {
  @override
  Future<List<CulturalEvent>> getEvents() async => [
        for (final (name, description, image, date) in [
          (
            'Tari Topeng',
            'Warisan tari topeng khas Malang.',
            'assets/images/taritopeng.png',
            DateTime(2030, 10, 25),
          ),
          (
            'Festival Batik Polowijen',
            'Ragam batik dan cerita budaya lokal.',
            'assets/images/mbatik.png',
            DateTime(2030, 11, 8),
          ),
          (
            'Megengan & Nyadran',
            'Tradisi syukur dan kebersamaan warga.',
            'assets/images/nyadran.png',
            DateTime(2031, 3, 20),
          ),
        ])
          CulturalEvent(
            name: name,
            subtitle: description,
            shortDescription: description,
            description: description,
            imagePath: image,
            date: date,
            location: 'Kampung Budaya Polowijen, Malang',
            time: '15.00 WIB',
            quota: 120,
            price: 50000,
          ),
      ];
}

class FixturePackageRepository extends PackageRepository {
  @override
  Future<List<VisitPackage>> getPackages() async => const [
        VisitPackage(
          name: 'Paket Sambang Kampung',
          description: 'Jelajahi budaya dan keseharian warga Polowijen.',
          pricePerPerson: 50000,
          duration: '3 jam',
          facilities: ['Pemandu lokal'],
        ),
      ];

  @override
  Future<List<RoutineActivity>> getActivities() async => const [
        RoutineActivity(
          name: 'Sarasehan Budaya Malang',
          day: 'Jumat',
          time: '19.00–21.00',
          description: 'Berbagi pengalaman dan melestarikan budaya.',
          imageAsset: 'assets/images/nyadran.png',
        ),
      ];
}

class FixtureUmkmRepository extends UmkmRepository {
  @override
  Future<List<UmkmProduct>> getProducts() async => const [
        UmkmProduct(
          id: 'product-1',
          name: 'Topeng Malang Panji Asmoro Bangun',
          description: 'Topeng kayu buatan tangan dengan karakter Panji.',
          price: 350000,
          category: 'Kerajinan',
          whatsappNumber: '6281234567890',
          imageUrl: 'assets/images/images.png',
        ),
        UmkmProduct(
          id: 'product-2',
          name: 'Topeng Malang Dewi Sekartaji',
          description: 'Topeng kayu ukir dengan detail khas Dewi Sekartaji.',
          price: 375000,
          category: 'Kerajinan',
          whatsappNumber: '6281234567890',
          imageUrl: 'assets/images/topeng.jpg',
        ),
        UmkmProduct(
          id: 'product-3',
          name: 'Jajanan Tradisional',
          description: 'Jajanan khas Polowijen.',
          price: 15000,
          category: 'Jajanan',
          whatsappNumber: '6281234567890',
          imageUrl: 'assets/images/masak.webp',
        ),
      ];
}

class FixtureProfileRepository extends ProfileRepository {
  @override
  Future<bool> isLoggedIn() async => true;

  @override
  Future<AppUser> getProfile() async => const AppUser(
        name: 'Tester',
        email: 'tester@polowijen.test',
      );
}
