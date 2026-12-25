import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:connect_app/connect_store.dart';
import 'package:connect_app/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'persists accounts and listings and prevents duplicate stock deductions',
    () async {
      SharedPreferences.setMockInitialValues({});
      var store = await ConnectStore.load();
      final farmer = await store.register(
        name: 'Asha Farmer',
        email: 'farmer@example.test',
        password: 'safe-password-1',
        phone: '9000000001',
        role: UserRole.farmer,
        village: 'Greenfield',
        district: 'North District',
        pickupLocation: 'Farm gate',
      );
      final firstBuyer = await store.register(
        name: 'Buyer One',
        email: 'buyer1@example.test',
        password: 'safe-password-2',
        phone: '9000000002',
        role: UserRole.buyer,
        village: 'Town',
        district: 'North District',
        pickupLocation: 'Town square',
      );
      await store.login(
        email: farmer.email,
        password: 'safe-password-1',
        role: UserRole.farmer,
      );
      final listing = await store.saveProduce(
        name: 'Tomatoes',
        category: 'Vegetables',
        description: '',
        price: 40,
        quantity: 5,
        unit: 'kg',
        village: farmer.village,
        district: farmer.district,
        pickupLocation: farmer.pickupLocation,
      );
      await expectLater(
        store.saveProduce(
          id: listing.id,
          name: listing.name,
          category: listing.category,
          description: listing.description,
          price: double.infinity,
          quantity: listing.quantity,
          unit: listing.unit,
          village: listing.village,
          district: listing.district,
          pickupLocation: listing.pickupLocation,
        ),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        store.updateQuantity(listing.id, double.nan),
        throwsA(isA<StateError>()),
      );
      await store.login(
        email: firstBuyer.email,
        password: 'safe-password-2',
        role: UserRole.buyer,
      );
      await expectLater(
        store.createEnquiry(
          item: listing,
          quantity: double.infinity,
          message: '',
        ),
        throwsA(isA<StateError>()),
      );
      final firstEnquiry = await store.createEnquiry(
        item: listing,
        quantity: 4,
        message: 'Please keep them fresh.',
      );
      expect(store.notifications, hasLength(1));
      expect(store.notifications.single.recipientId, farmer.id);

      await store.logout();
      final secondBuyer = await store.register(
        name: 'Buyer Two',
        email: 'buyer2@example.test',
        password: 'safe-password-3',
        phone: '9000000003',
        role: UserRole.buyer,
        village: 'Town',
        district: 'North District',
        pickupLocation: 'Town square',
      );
      final secondEnquiry = await store.createEnquiry(
        item: listing,
        quantity: 4,
        message: '',
      );
      expect(secondBuyer.role, UserRole.buyer);

      await store.login(
        email: farmer.email,
        password: 'safe-password-1',
        role: UserRole.farmer,
      );
      await store.respondToEnquiry(firstEnquiry.id, accept: true);
      expect(store.produce.single.quantity, 1);
      await expectLater(
        store.respondToEnquiry(firstEnquiry.id, accept: true),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        store.respondToEnquiry(secondEnquiry.id, accept: true),
        throwsA(isA<StateError>()),
      );
      expect(store.produce.single.quantity, 1);
      await store.respondToEnquiry(secondEnquiry.id, accept: false);

      store = await ConnectStore.load();
      expect(store.currentUser?.id, farmer.id);
      expect(store.produce.single.quantity, 1);
      expect(
        store.enquiries.map((item) => item.status),
        containsAll(['accepted', 'rejected']),
      );
      expect(
        store.notifications.where((item) => item.recipientId == secondBuyer.id),
        hasLength(1),
      );
      await expectLater(
        store.login(
          email: farmer.email,
          password: 'incorrect-password',
          role: UserRole.farmer,
        ),
        throwsA(isA<StateError>()),
      );
    },
  );
}
