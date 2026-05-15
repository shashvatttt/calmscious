import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'api_config.dart';

class ApiProvider {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
  ));

  final GetStorage storage = GetStorage();

  ApiProvider() {
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
    
    // Add auth interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = storage.read('accessToken');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ));
  }

  // --- Auth ---
  Future<Response> sendOtp(dynamic dataOrPhone) {
    if (dataOrPhone is String) {
      return _dio.post(ApiConfig.sendOtp, data: {'phone': dataOrPhone});
    }
    return _dio.post(ApiConfig.sendOtp, data: dataOrPhone);
  }
  
  Future<Response> verifyOtp(dynamic dataOrPhone, [String? otp]) {
    if (otp != null && dataOrPhone is String) {
      return _dio.post(ApiConfig.verifyOtp, data: {'phone': dataOrPhone, 'otp': otp});
    } else {
      return _dio.post(ApiConfig.verifyOtp, data: dataOrPhone);
    }
  }

  Future<Response> login(dynamic dataOrEmail, [String? password]) {
    if (password != null && dataOrEmail is String) {
      return _dio.post(ApiConfig.login, data: {'email': dataOrEmail, 'password': password});
    } else {
      return _dio.post(ApiConfig.login, data: dataOrEmail);
    }
  }

  Future<Response> register(dynamic data) => _dio.post(ApiConfig.register, data: data);
  Future<Response> getProfile() => _dio.get(ApiConfig.profile);
  
  Future<Response> googleLogin(dynamic dataOrToken, [String? role]) {
    if (dataOrToken is String) {
      return _dio.post(ApiConfig.googleLogin, data: {'idToken': dataOrToken});
    } else {
      return _dio.post(ApiConfig.googleLogin, data: dataOrToken);
    }
  }

  Future<Response> getGoogleLinkUrl() => _dio.get(ApiConfig.googleLinkUrl);

  // --- Patient ---
  Future<Response> getPatientGoals() => _dio.get(ApiConfig.patientGoals);
  Future<Response> updateGoals(dynamic data) => _dio.post(ApiConfig.patientGoals, data: data);
  Future<Response> getPatientProfile() => _dio.get(ApiConfig.patientProfile);
  Future<Response> updateProfile(dynamic data) => _dio.put(ApiConfig.patientProfile, data: data);
  Future<Response> getDoctors() => _dio.get(ApiConfig.doctors);

  // --- Courses ---
  Future<Response> getCourses() => _dio.get(ApiConfig.courses);
  Future<Response> getCourseDetails(String id) => _dio.get(ApiConfig.courseDetails(id));
  Future<Response> getCourseContent(String id) => _dio.get(ApiConfig.courseContent(id));
  Future<Response> getMyCourses() => _dio.get(ApiConfig.myCourses);
  Future<Response> createCourse(dynamic data) => _dio.post(ApiConfig.createCourse, data: data);
  Future<Response> createSection(String courseId, dynamic data) => _dio.post(ApiConfig.createSection(courseId), data: data);
  Future<Response> addLecture(String courseId, String sectionId, dynamic data) => _dio.post(ApiConfig.addLecture(courseId, sectionId), data: data);

  // --- Books ---
  Future<Response> getBooks() => _dio.get(ApiConfig.books);
  Future<Response> getBookDetails(String id) => _dio.get(ApiConfig.bookDetails(id));
  Future<Response> getMyBooks() => _dio.get(ApiConfig.myBooks);
  Future<Response> getBookContent(String id) => _dio.get(ApiConfig.bookContent(id));
  Future<Response> getBookDownloadUrl(String id) => _dio.get(ApiConfig.bookContent(id));
  Future<Response> initBookPurchase(String id, [dynamic data]) {
    if (data != null) {
      return _dio.post(ApiConfig.initPurchase(id), data: data);
    } else {
      return _dio.post(ApiConfig.initPurchase(id));
    }
  }
  Future<Response> verifyBookPayment(dynamic data) => _dio.post(ApiConfig.verifyBookPayment, data: data);
  Future<Response> updateBookDelivery(String id, dynamic data) => _dio.put(ApiConfig.updateDelivery(id), data: data);

  // --- Appointments & Sessions ---
  Future<Response> getPricing() => _dio.get(ApiConfig.pricing);
  Future<Response> getSlots([dynamic paramsOrDoctorId, String? date]) {
    if (date != null && paramsOrDoctorId is String) {
      return _dio.get(ApiConfig.slots, queryParameters: {'doctorId': paramsOrDoctorId, 'date': date});
    }
    if (paramsOrDoctorId is String) {
      return _dio.get(ApiConfig.slots, queryParameters: {'doctorId': paramsOrDoctorId});
    }
    return _dio.get(ApiConfig.slots, queryParameters: paramsOrDoctorId);
  }
  Future<Response> getAppointments() => _dio.get(ApiConfig.appointments);
  Future<Response> getPatientAppointments({String? type}) => _dio.get(ApiConfig.patientAppointments, queryParameters: type != null ? {'type': type} : null);
  Future<Response> createAppointment(dynamic data) => _dio.post(ApiConfig.appointments, data: data);
  Future<Response> getAppointmentDetails(String id) => _dio.get(ApiConfig.appointmentDetails(id));
  Future<Response> confirmAppointment(String id, [dynamic data]) => _dio.post(ApiConfig.confirmAppointment(id), data: data);
  Future<Response> cancelAppointment(String id) => _dio.patch(ApiConfig.cancelAppointment(id));
  Future<Response> getAppointmentReceipt(String id) => _dio.get(ApiConfig.appointmentReceipt(id));

  // --- Doctor Flow ---
  Future<Response> getDoctorAppointments() => _dio.get(ApiConfig.doctorAppointments);
  Future<Response> getTranscription(String id) => _dio.get(ApiConfig.transcriptions(id));
  Future<Response> getPrescription(String id) => _dio.get(ApiConfig.prescriptions(id));
  Future<Response> updatePrescription(String id, dynamic data) => _dio.put(ApiConfig.prescriptions(id), data: data);
  Future<Response> finalizePrescription(String id) => _dio.post(ApiConfig.finalizePrescription(id));
  Future<Response> restartPrescription(String id) => _dio.post(ApiConfig.restartPrescription(id));

  // --- Slot Management ---
  Future<Response> getDoctorFixtures() => _dio.get(ApiConfig.doctorFixtures);
  Future<Response> updateFixtures(dynamic data) => _dio.post(ApiConfig.updateFixtures, data: data);
  Future<Response> getSchedule() => _dio.get(ApiConfig.schedule);
  Future<Response> toggleSchedule(String id) => _dio.patch(ApiConfig.toggleSchedule(id));
  Future<Response> addSlotOverride(dynamic data) => _dio.post(ApiConfig.slotOverride, data: data);
  Future<Response> createOverride(dynamic data) => _dio.post(ApiConfig.slotOverride, data: data);
  Future<Response> deleteOverride(String id) => _dio.delete(ApiConfig.deleteOverride(id));
  Future<Response> toggleManualBlock(dynamic data) => _dio.post(ApiConfig.toggleManualBlock, data: data);

  // --- Financial Account ---
  Future<Response> getAccount() => _dio.get(ApiConfig.account);
  Future<Response> saveAccount(dynamic data) => _dio.post(ApiConfig.account, data: data);

  // --- Journal Module ---
  Future<Response> getJournals() => _dio.get(ApiConfig.journals);
  Future<Response> createJournal(dynamic data) => _dio.post(ApiConfig.journals, data: data);
  Future<Response> updateJournal(String id, dynamic data) => _dio.put(ApiConfig.journalDetails(id), data: data);
  Future<Response> deleteJournal(String id) => _dio.delete(ApiConfig.journalDetails(id));
  Future<Response> getJournalStreak() => _dio.get(ApiConfig.journalStreak);
  Future<Response> getJournalLogs() => _dio.get(ApiConfig.journalLogs);

  // --- Music Module ---
  Future<Response> getMusic() => _dio.get(ApiConfig.music);
  Future<Response> getMusicDetails(String id) => _dio.get(ApiConfig.musicDetails(id));
  Future<Response> getMySharedMusic() => _dio.get(ApiConfig.mySharedMusic);

  // --- E-commerce Categories ---
  Future<Response> getCategories() => _dio.get(ApiConfig.categories);

  // --- E-commerce Products ---
  Future<Response> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    String? gender,
    String? stockStatus,
  }) {
    final Map<String, dynamic> query = {
      'page': page,
      'limit': limit,
    };
    if (search != null) query['search'] = search;
    if (categoryId != null) query['categoryId'] = categoryId;
    if (gender != null) query['gender'] = gender;
    if (stockStatus != null) query['stockStatus'] = stockStatus;

    return _dio.get(ApiConfig.products, queryParameters: query);
  }

  Future<Response> getProductDetails(String id) => _dio.get(ApiConfig.productDetails(id));

  // --- E-commerce Cart (Cloud-Synced) ---
  Future<Response> getCart() => _dio.get(ApiConfig.cart);

  Future<Response> addToCart({required String productId, int quantity = 1, String? variant}) =>
      _dio.post(ApiConfig.cartAdd, data: {
        'productId': productId,
        'quantity': quantity,
        '?variant': variant,
      });

  Future<Response> updateCartItem({required String productId, required int quantity, String? variant}) =>
      _dio.patch(ApiConfig.cartUpdate, data: {
        'productId': productId,
        'quantity': quantity,
        '?variant': variant,
      });

  Future<Response> removeFromCart({required String productId, String? variant}) =>
      _dio.delete(ApiConfig.cartRemove, data: {
        'productId': productId,
        '?variant': variant,
      });

  Future<Response> clearCart() => _dio.delete(ApiConfig.cartClear);

  // --- E-commerce Orders ---
  Future<Response> getMyOrders({int page = 1, int limit = 10, String? type}) {
    final Map<String, dynamic> query = {
      'page': page,
      'limit': limit,
    };
    if (type != null) query['type'] = type;
    return _dio.get(ApiConfig.myOrders, queryParameters: query);
  }

  Future<Response> checkout(dynamic data) => _dio.post(ApiConfig.orders, data: data);
  Future<Response> createOrder(dynamic data) => _dio.post(ApiConfig.orders, data: data);
  Future<Response> cancelOrder(String id) => _dio.patch(ApiConfig.cancelOrder(id));
  Future<Response> getOrderReceipt(String id) => _dio.get(ApiConfig.orderReceipt(id));
  Future<Response> initiateRefund(String id, String reason, {String requestType = 'REFUND'}) =>
      _dio.patch(ApiConfig.initiateRefund(id), data: {
        'reason': reason,
        'requestType': requestType,
      });


  // --- E-commerce Returns ---
  Future<Response> requestReturn({required String orderId, String? reason, String? details, List<String>? images}) {
    return _dio.post(ApiConfig.createReturn(orderId), data: {
      'reason': reason ?? details ?? '',
      '?images': images,
    });
  }

  // --- E-commerce Reviews ---
  Future<Response> checkReview(String productId) => _dio.get(ApiConfig.checkReview(productId));

  Future<Response> getProductReviews(String productId, {int? page}) {
    final Map<String, dynamic> query = {};
    if (page != null) query['page'] = page;
    return _dio.get(ApiConfig.productReviews(productId), queryParameters: query.isNotEmpty ? query : null);
  }
  
  Future<Response> createReview({
    required String productId,
    required dynamic rating,
    required String comment,
  }) {
    return _dio.post(ApiConfig.reviews, data: {
      'productId': productId,
      'rating': rating,
      'comment': comment,
    });
  }

  Future<Response> markReviewHelpful(String id) => _dio.patch(ApiConfig.markReviewHelpful(id));
}
