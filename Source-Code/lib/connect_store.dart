import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class ConnectStore extends ChangeNotifier {
  ConnectStore._(this._preferences, this._data);

  static const _storageKey = 'connect.application.v1';
  static final _passwordAlgorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 120000,
    bits: 256,
  );

  final SharedPreferences _preferences;
  ConnectData _data;

  static Future<ConnectStore> load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_storageKey);
    final data = saved == null ? ConnectData() : ConnectData.decode(saved);
    if (data.currentUserId != null &&
        !data.users.any((user) => user.id == data.currentUserId)) {
      data.currentUserId = null;
    }
    return ConnectStore._(preferences, data);
  }

  ConnectUser? get currentUser {
    final id = _data.currentUserId;
    if (id == null) return null;
    for (final user in _data.users) {
      if (user.id == id) return user;
    }
    return null;
  }

  ConnectUser? userById(String id) {
    for (final user in _data.users) {
      if (user.id == id) return user;
    }
    return null;
  }

  List<ConnectUser> get users => List.unmodifiable(_data.users);
  List<Produce> get produce => List.unmodifiable(_data.produce);
  List<BuyerEnquiry> get enquiries => List.unmodifiable(_data.enquiries);
  List<ConnectNotification> get notifications =>
      List.unmodifiable(_data.notifications);
  bool get onboardingComplete => _data.onboardingComplete;
  bool get darkMode => _data.darkMode;

  Future<T> _update<T>(T Function() action) async {
    final previous = _data.encode();
    try {
      final result = action();
      final saved = await _preferences.setString(_storageKey, _data.encode());
      if (!saved) throw StateError('Could not save application data.');
      notifyListeners();
      return result;
    } catch (_) {
      _data = ConnectData.decode(previous);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> completeOnboarding() =>
      _update(() => _data.onboardingComplete = true);

  Future<void> setDarkMode(bool enabled) =>
      _update(() => _data.darkMode = enabled);

  Future<ConnectUser> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
    required String village,
    required String district,
    required String pickupLocation,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_data.users.any((user) => user.email == normalizedEmail)) {
      throw StateError('An account with this email already exists.');
    }
    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final saltText = base64UrlEncode(salt);
    final passwordHash = await _hashPassword(password, salt);
    final user = ConnectUser(
      id: _id(),
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      role: role,
      village: village.trim(),
      district: district.trim(),
      pickupLocation: pickupLocation.trim(),
      passwordSalt: saltText,
      passwordHash: passwordHash,
    );
    return _update(() {
      if (_data.users.any((existing) => existing.email == normalizedEmail)) {
        throw StateError('An account with this email already exists.');
      }
      _data.users.add(user);
      _data.currentUserId = user.id;
      return user;
    });
  }

  Future<ConnectUser> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    ConnectUser? user;
    for (final candidate in _data.users) {
      if (candidate.email == normalizedEmail) user = candidate;
    }
    if (user == null ||
        user.role != role ||
        !_constantTimeEquals(
          await _hashPassword(password, base64Url.decode(user.passwordSalt)),
          user.passwordHash,
        )) {
      throw StateError('Email or password is incorrect.');
    }
    final authenticated = user;
    return _update(() {
      _data.currentUserId = authenticated.id;
      return authenticated;
    });
  }

  Future<void> logout() => _update(() => _data.currentUserId = null);

  Future<ConnectUser> updateProfile({
    required String name,
    required String phone,
    required String village,
    required String district,
    required String pickupLocation,
  }) => _update(() {
    final user = currentUser;
    if (user == null) throw StateError('Sign in before editing your profile.');
    final updated = user.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      village: village.trim(),
      district: district.trim(),
      pickupLocation: pickupLocation.trim(),
    );
    _data.users[_data.users.indexWhere((item) => item.id == user.id)] = updated;
    return updated;
  });

  Future<Produce> saveProduce({
    String? id,
    required String name,
    required String category,
    required String description,
    required double price,
    required double quantity,
    required String unit,
    required String village,
    required String district,
    required String pickupLocation,
    String? imageData,
    bool clearImage = false,
  }) => _update(() {
    if (!price.isFinite || price <= 0) {
      throw StateError('Price must be a finite number greater than zero.');
    }
    if (!quantity.isFinite || quantity <= 0) {
      throw StateError(
        'Produce quantity must be a finite number greater than zero.',
      );
    }
    final farmer = currentUser;
    if (farmer == null || farmer.role != UserRole.farmer) {
      throw StateError('Only farmers can manage produce.');
    }
    final existingIndex = id == null
        ? -1
        : _data.produce.indexWhere((item) => item.id == id);
    if (id != null &&
        (existingIndex < 0 ||
            _data.produce[existingIndex].farmerId != farmer.id)) {
      throw StateError('This produce listing is not available to edit.');
    }
    final previous = existingIndex < 0 ? null : _data.produce[existingIndex];
    final item = Produce(
      id: previous?.id ?? _id(),
      farmerId: farmer.id,
      name: name.trim(),
      category: category,
      description: description.trim(),
      price: price,
      quantity: quantity,
      unit: unit,
      village: village.trim(),
      district: district.trim(),
      pickupLocation: pickupLocation.trim(),
      imageData: clearImage ? null : imageData ?? previous?.imageData,
      updatedAt: DateTime.now(),
    );
    if (existingIndex < 0) {
      _data.produce.insert(0, item);
    } else {
      _data.produce[existingIndex] = item;
    }
    return item;
  });

  Future<void> updateQuantity(String produceId, double quantity) => _update(() {
    if (!quantity.isFinite || quantity < 0) {
      throw StateError('Quantity must be a finite number of zero or more.');
    }
    final farmer = currentUser;
    final index = _data.produce.indexWhere((item) => item.id == produceId);
    if (farmer == null ||
        farmer.role != UserRole.farmer ||
        index < 0 ||
        _data.produce[index].farmerId != farmer.id) {
      throw StateError('This produce listing is not available to update.');
    }
    _data.produce[index] = _data.produce[index].copyWith(
      quantity: quantity,
      updatedAt: DateTime.now(),
    );
  });

  Future<void> deleteProduce(String produceId) => _update(() {
    final farmer = currentUser;
    final index = _data.produce.indexWhere((item) => item.id == produceId);
    if (farmer == null ||
        farmer.role != UserRole.farmer ||
        index < 0 ||
        _data.produce[index].farmerId != farmer.id) {
      throw StateError('This produce listing is not available to delete.');
    }
    _data.produce.removeAt(index);
  });

  Future<BuyerEnquiry> createEnquiry({
    required Produce item,
    required double quantity,
    required String message,
  }) => _update(() {
    if (!quantity.isFinite || quantity <= 0) {
      throw StateError(
        'Enquiry quantity must be a finite number greater than zero.',
      );
    }
    final buyer = currentUser;
    if (buyer == null || buyer.role != UserRole.buyer) {
      throw StateError('Only buyers can send enquiries.');
    }
    final current = _data.produce.where((entry) => entry.id == item.id);
    if (current.isEmpty || current.first.quantity < quantity) {
      throw StateError('The requested quantity is no longer available.');
    }
    if (current.first.farmerId == buyer.id) {
      throw StateError('You cannot enquire about your own listing.');
    }
    final enquiry = BuyerEnquiry(
      id: _id(),
      produceId: item.id,
      produceName: item.name,
      farmerId: current.first.farmerId,
      buyerId: buyer.id,
      quantity: quantity,
      message: message.trim(),
      status: 'pending',
      createdAt: DateTime.now(),
    );
    _data.enquiries.insert(0, enquiry);
    _data.notifications.insert(
      0,
      ConnectNotification(
        id: _id(),
        recipientId: enquiry.farmerId,
        title: 'New enquiry for ${item.name}',
        body: '${buyer.name} is asking for ${_formatQuantity(quantity)}.',
        createdAt: DateTime.now(),
        isRead: false,
      ),
    );
    return enquiry;
  });

  Future<void> respondToEnquiry(String enquiryId, {required bool accept}) =>
      _update(() {
        final farmer = currentUser;
        final index = _data.enquiries.indexWhere(
          (item) => item.id == enquiryId,
        );
        if (farmer == null ||
            farmer.role != UserRole.farmer ||
            index < 0 ||
            _data.enquiries[index].farmerId != farmer.id) {
          throw StateError('This enquiry is not available to respond to.');
        }
        final enquiry = _data.enquiries[index];
        if (enquiry.status != 'pending') {
          throw StateError('This enquiry has already been answered.');
        }
        if (accept) {
          final productIndex = _data.produce.indexWhere(
            (item) => item.id == enquiry.produceId,
          );
          if (productIndex < 0 ||
              _data.produce[productIndex].quantity < enquiry.quantity) {
            throw StateError(
              'There is not enough produce left to accept this enquiry.',
            );
          }
          final item = _data.produce[productIndex];
          _data.produce[productIndex] = item.copyWith(
            quantity: item.quantity - enquiry.quantity,
            updatedAt: DateTime.now(),
          );
        }
        final status = accept ? 'accepted' : 'rejected';
        _data.enquiries[index] = enquiry.copyWith(status: status);
        _data.notifications.insert(
          0,
          ConnectNotification(
            id: _id(),
            recipientId: enquiry.buyerId,
            title: 'Enquiry $status',
            body: 'Your request for ${enquiry.produceName} was $status.',
            createdAt: DateTime.now(),
            isRead: false,
          ),
        );
      });

  Future<void> markNotificationsRead() => _update(() {
    final user = currentUser;
    if (user == null) return;
    for (var index = 0; index < _data.notifications.length; index++) {
      final notification = _data.notifications[index];
      if (notification.recipientId == user.id && !notification.isRead) {
        _data.notifications[index] = notification.copyWith(isRead: true);
      }
    }
  });

  Future<String> _hashPassword(String password, List<int> salt) async {
    final secret = await _passwordAlgorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    return base64UrlEncode(await secret.extractBytes());
  }

  bool _constantTimeEquals(String first, String second) {
    if (first.length != second.length) return false;
    var difference = 0;
    for (var index = 0; index < first.length; index++) {
      difference |= first.codeUnitAt(index) ^ second.codeUnitAt(index);
    }
    return difference == 0;
  }

  String _id() =>
      '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(0x7fffffff)}';

  String _formatQuantity(double value) =>
      '${value == value.roundToDouble() ? value.toInt() : value}';
}
