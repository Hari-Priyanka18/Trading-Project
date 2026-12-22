import 'package:shared_preferences/shared_preferences.dart';
import 'env_config.dart';

class ApiConfig {
  static const String _customBaseUrlKey = 'custom_api_base_url';

  // Loaded from `.env` (API_BASE_URL) or `--dart-define=API_BASE_URL=...`
  static String get defaultBaseUrl => EnvConfig.apiBaseUrl;

  static String _baseUrl = '';

  static String get baseUrl {
    if (_baseUrl.isNotEmpty) return _baseUrl;
    return defaultBaseUrl;
  }

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_customBaseUrlKey);
    if (saved != null && saved.trim().isNotEmpty) {
      _baseUrl = saved.trim();
    } else {
      _baseUrl = defaultBaseUrl;
    }
  }

  static Future<void> setBaseUrl(String url) async {
    final clean = url.trim();
    _baseUrl = clean;
    final prefs = await SharedPreferences.getInstance();
    if (clean.isEmpty) {
      await prefs.remove(_customBaseUrlKey);
    } else {
      await prefs.setString(_customBaseUrlKey, clean);
    }
  }

  // =========================================================================
  // 1. Mobile Authentication & App Endpoints (Swagger Mobile UI)
  // =========================================================================
  static const String mobileProfile = '/api/v1/auth/mobile/profile';
  static const String registerIndividual = '/api/v1/auth/mobile/register/individual';
  static const String registerCorporate = '/api/v1/auth/mobile/register/corporate';
  static const String refreshToken = '/api/v1/auth/mobile/refresh-token';
  static const String mobileLogin = '/api/v1/auth/mobile/login';
  static const String forgotPasswordMobile = '/api/v1/auth/mobile/forgot-password';
  static const String sendOtp = '/api/v1/auth/mobile/otp/send';
  static const String verifyOtp = '/api/v1/auth/mobile/otp/verify';

  // Dedicated Mobile Biometric Endpoints (Swagger UI)
  static const String biometricStatus = '/api/v1/auth/mobile/biometric/status';
  static const String biometricEnroll = '/api/v1/auth/mobile/biometric/enroll';
  static const String biometricInitiate = '/api/v1/auth/mobile/biometric/initiate';
  static const String biometricVerify = '/api/v1/auth/mobile/biometric/verify';
  static const String biometricDeactivate = '/api/v1/auth/mobile/biometric/deactivate';
  static const String biometricLogin = '/api/v1/auth/mobile/biometric/verify';

  // Dedicated Mobile App Endpoints (Mobile Portfolio, Transactions, Actions, Notifications)
  static const String mobileDashboard = '/api/v1/dashboard/mobile';
  static const String mobilePortfolio = '/api/v1/portfolio/mobile';
  static const String mobilePnlReport = '/api/v1/portfolio/mobile/pnl-report';
  static const String mobileTradeHistory = '/api/v1/portfolio/mobile/trade-history';
  static const String portfolioTradeHistory = '/api/v1/portfolio/trade-history';
  static String mobileTradeDetails(dynamic tradeId) => '/api/v1/portfolio/mobile/trades/$tradeId';
  static String portfolioTradeDetails(dynamic tradeId) => '/api/v1/portfolio/trades/$tradeId';
  static const String mobileTradeHistoryDownload = '/api/v1/portfolio/mobile/download/trade-history';
  static const String portfolioTradeHistoryDownload = '/api/v1/portfolio/download/trade-history';
  static String mobileTradeReceiptDownload(dynamic tradeId) =>
      '/api/v1/portfolio/mobile/download/trade-receipt/$tradeId';
  static String portfolioTradeReceiptDownload(dynamic tradeId) =>
      '/api/v1/portfolio/download/trade-receipt/$tradeId';
  static const String mobileTransactions = '/api/v1/transactions/mobile';
  static const String memberTransactions = '/api/v1/portfolio/member-transactions';
  static const String mobileActions = '/api/v1/actions/mobile';
  static const String mobileNotifications = '/api/v1/notifications/mobile';
  static const String mobileNotificationsMarkAllRead = '/api/v1/notifications/mobile/mark-all-read';
  static String mobileNotificationMarkRead(dynamic id) => '/api/v1/notifications/mobile/$id/read';

  // Dedicated Mobile Market Endpoints (Figma 03 — Internal Market)
  static const String mobileMarketOverview = '/api/v1/market/mobile/overview';
  static const String mobileMarketCompanies = '/api/v1/market/mobile/companies';
  static String mobileMarketCompanyDetails(String identifier) => '/api/v1/market/mobile/companies/$identifier';
  static String mobileMarketPriceHistory(String identifier, {String interval = 'DAY'}) =>
      '/api/v1/market/mobile/companies/$identifier/price-history?interval=$interval';
  static String mobileMarketOrderBook(String identifier) => '/api/v1/market/mobile/companies/$identifier/orderbook';
  static String mobileMarketFundamentals(String identifier) => '/api/v1/market/mobile/companies/$identifier/fundamentals';
  static String mobileMarketCompanyDocuments(String identifier, {String? category}) =>
      category != null && category.isNotEmpty
          ? '/api/v1/market/mobile/companies/$identifier/documents?category=${Uri.encodeComponent(category)}'
          : '/api/v1/market/mobile/companies/$identifier/documents';
  static String mobileMarketDocuments({String? category, String? search}) {
    final query = <String>[];
    if (category != null && category.isNotEmpty) query.add('category=${Uri.encodeComponent(category)}');
    if (search != null && search.isNotEmpty) query.add('search=${Uri.encodeComponent(search)}');
    return query.isEmpty ? '/api/v1/market/mobile/documents' : '/api/v1/market/mobile/documents?${query.join('&')}';
  }
  static String mobileMarketDocumentDownload(int documentId) => '/api/v1/market/mobile/documents/$documentId/download';
  static const String mobileMarketSectors = '/api/v1/market/mobile/sectors';
  static String mobileMarketRecentTrades({int? companyId, int limit = 20}) =>
      companyId != null
          ? '/api/v1/market/mobile/trades/recent?companyId=$companyId&limit=$limit'
          : '/api/v1/market/mobile/trades/recent?limit=$limit';
  static const String mobileMarketActivitySummary = '/api/v1/market/mobile/activity-summary';

  // Dedicated Mobile Trade Endpoints
  static String mobileTradeTerminal([String? symbol]) =>
      symbol != null && symbol.isNotEmpty
          ? '/api/v1/trade/mobile/terminal/${Uri.encodeComponent(symbol)}'
          : '/api/v1/trade/mobile/terminal';
  static String mobileTradeBuy(String symbol) =>
      '/api/v1/trade/mobile/buy/${Uri.encodeComponent(symbol)}';
  static String mobileTradeSell(String symbol) =>
      '/api/v1/trade/mobile/sell/${Uri.encodeComponent(symbol)}';
  static const String mobileTradePreview = '/api/v1/trade/mobile/preview';
  static const String mobileTradeReview = '/api/v1/trade/mobile/review';
  static const String mobileTradeOrders = '/api/v1/trade/mobile/orders';
  static const String tradeOrders = '/api/v1/trade/orders';
  static const String mobileMyOrders = '/api/v1/trade/mobile/my-orders';
  static String mobileOrderLifecycle(dynamic orderId) =>
      '/api/v1/trade/mobile/orders/$orderId/lifecycle';
  static String mobileOrderStatusByNoLifecycle(String orderNo) =>
      '/api/v1/trade/mobile/orders/status-by-no/${Uri.encodeComponent(orderNo)}/lifecycle';
  static String mobileOrderStatus(dynamic orderId) =>
      '/api/v1/trade/mobile/orders/$orderId/status';
  static String mobileOrderStatusByNo(String orderNo) =>
      '/api/v1/trade/mobile/orders/status-by-no/${Uri.encodeComponent(orderNo)}/status';
  static String mobileOrderDetail(dynamic orderId) =>
      '/api/v1/trade/mobile/orders/$orderId/details';
  static String mobileOrderStatusByNoDetail(String orderNo) =>
      '/api/v1/trade/mobile/orders/status-by-no/${Uri.encodeComponent(orderNo)}/details';

  // =========================================================================
  // Dedicated Mobile Negotiation Endpoints (Module 1 & Module 2)
  // =========================================================================
  static String mobileNegotiationDashboard({String status = 'ALL'}) =>
      '/api/v1/negotiations/mobile/dashboard?status=${Uri.encodeComponent(status)}';
  static String mobileNegotiationDetails(dynamic negotiationId) =>
      '/api/v1/negotiations/mobile/$negotiationId/details';
  static String mobileNegotiationCounterOfferForm(dynamic negotiationId) =>
      '/api/v1/negotiations/mobile/$negotiationId/counter-offer-form';
  static String mobileNegotiationCounterOffer(dynamic negotiationId) =>
      '/api/v1/negotiations/mobile/$negotiationId/counter-offer';
  static String mobileNegotiationHistory(dynamic negotiationId) =>
      '/api/v1/negotiations/mobile/$negotiationId/history';
  static String mobileNegotiationTradeAgreement(dynamic negotiationId) =>
      '/api/v1/negotiations/mobile/$negotiationId/trade-agreement';
  static String mobileNegotiationTradeAgreementConfirm(dynamic negotiationId) =>
      '/api/v1/negotiations/mobile/$negotiationId/trade-agreement/confirm';
  static const String mobileNegotiationNotifications =
      '/api/v1/negotiations/mobile/notifications';
  static String mobileNegotiationNotificationMarkRead(dynamic notificationId) =>
      '/api/v1/negotiations/mobile/notifications/$notificationId/read';

  // =========================================================================
  // Mobile Profile & Settings API (Swagger Tailored for Flutter Screens 1-6)
  // =========================================================================
  // Profile Overview / Screen Data
  static const String profileMobileOverview = '/api/v1/profile/mobile/overview';
  static const String mobileProfileOverviewAlt = '/api/v1/mobile/profile/overview';
  static const String profileMobile = '/api/v1/profile/mobile';
  static const String mobileProfileAlt = '/api/v1/mobile/profile';

  // KYC Verification
  static const String profileMobileKyc = '/api/v1/profile/mobile/kyc';
  static const String mobileKycAlt = '/api/v1/mobile/profile/kyc';

  // Screen 1: Bank & Settlements Screen
  static const String profileMobileBankAccounts = '/api/v1/profile/mobile/bank-accounts';
  static const String mobileProfileBankAccountsAlt = '/api/v1/mobile/profile/bank-accounts';
  static String profileMobileBankAccountPrimary(dynamic accountId) =>
      '/api/v1/profile/mobile/bank-accounts/$accountId/primary';
  static String mobileProfileBankAccountPrimaryAlt(dynamic accountId) =>
      '/api/v1/mobile/profile/bank-accounts/$accountId/primary';

  // Screen 2: Security Screen
  static const String profileMobileSecurity = '/api/v1/profile/mobile/security';
  static const String mobileProfileSecurityAlt = '/api/v1/mobile/profile/security';
  static const String profileMobileSecuritySignOutAll = '/api/v1/profile/mobile/security/sign-out-all';
  static const String mobileProfileSecuritySignOutAllAlt = '/api/v1/mobile/profile/security/sign-out-all';
  static const String profileMobileSecurityLoginAlerts = '/api/v1/profile/mobile/security/login-alerts';
  static const String mobileProfileSecurityLoginAlertsAlt = '/api/v1/mobile/profile/security/login-alerts';
  static const String profileMobileSecurity2fa = '/api/v1/profile/mobile/security/2fa';
  static const String mobileProfileSecurity2faAlt = '/api/v1/mobile/profile/security/2fa';

  // Screen 3: Active Devices Screen
  static const String profileMobileDevices = '/api/v1/profile/mobile/devices';
  static const String mobileProfileDevicesAlt = '/api/v1/mobile/profile/devices';
  static String profileMobileDeviceDelete(dynamic deviceId) =>
      '/api/v1/profile/mobile/devices/$deviceId';
  static String mobileProfileDeviceDeleteAlt(dynamic deviceId) =>
      '/api/v1/mobile/profile/devices/$deviceId';
  static const String profileMobileDevicesSignOutAll = '/api/v1/profile/mobile/devices/sign-out-all';
  static const String mobileProfileDevicesSignOutAllAlt = '/api/v1/mobile/profile/devices/sign-out-all';

  // Screen 4: Notifications Center Screen
  static const String profileMobileNotifications = '/api/v1/profile/mobile/notifications';
  static const String mobileProfileNotificationsAlt = '/api/v1/mobile/profile/notifications';
  static String profileMobileNotificationRead(dynamic id) =>
      '/api/v1/profile/mobile/notifications/$id/read';
  static String mobileProfileNotificationReadAlt(dynamic id) =>
      '/api/v1/mobile/profile/notifications/$id/read';
  static const String profileMobileNotificationsMarkAllRead = '/api/v1/profile/mobile/notifications/mark-all-read';
  static const String mobileProfileNotificationsMarkAllReadAlt = '/api/v1/mobile/profile/notifications/mark-all-read';

  // Screen 5: Documents Screen
  static const String profileMobileDocuments = '/api/v1/profile/mobile/documents';
  static const String mobileProfileDocumentsAlt = '/api/v1/mobile/profile/documents';

  // Screen 6: App Settings Screen
  static const String profileMobileSettings = '/api/v1/profile/mobile/settings';
  static const String mobileProfileSettingsAlt = '/api/v1/mobile/profile/settings';

  // =========================================================================
  // Dedicated Mobile Escrow & Settlement Endpoints (Module 5)
  // =========================================================================
  static const String escrowDashboard = '/api/v1/escrow/dashboard';
  static const String mobileEscrowDashboard = '/api/v1/escrow/mobile/dashboard';
  static const String mobileEscrowDashboardAlt = '/api/v1/mobile/escrow/dashboard';

  static String mobileEscrowDetails(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/details';
  static String mobileEscrowDetailsAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/details';

  static String mobileEscrowFundForm(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/fund-form';
  static String mobileEscrowFundFormAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/fund-form';

  static String mobileEscrowProceedPayment(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/proceed-payment';
  static String mobileEscrowProceedPaymentAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/proceed-payment';

  static String mobileEscrowShareLockStatus(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/share-lock-status';
  static String mobileEscrowShareLockStatusAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/share-lock-status';

  static String mobileEscrowShareTransferDetails(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/share-transfer-details';
  static String mobileEscrowShareTransferDetailsAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/share-transfer-details';

  static String mobileEscrowTransferStatus(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/transfer-status';
  static String mobileEscrowTransferStatusAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/transfer-status';

  static String mobileEscrowSettlementScreen(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/settlement-screen';
  static String mobileEscrowSettlementScreenAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/settlement-screen';

  static String mobileEscrowSettlementCompleted(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/settlement-completed';
  static String mobileEscrowSettlementCompletedAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/settlement-completed';

  static String mobileEscrowStatus(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/status';
  static String mobileEscrowStatusAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/status';

  static String mobileEscrowStatusView(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/status-view';
  static String mobileEscrowStatusViewAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/status-view';

  static String mobileEscrowSettlementConfirmation(String escrowId) =>
      '/api/v1/escrow/mobile/$escrowId/settlement-confirmation';
  static String mobileEscrowSettlementConfirmationAlt(String escrowId) =>
      '/api/v1/mobile/escrow/$escrowId/settlement-confirmation';
  static String mobileEscrowSettlementConfirmationById(String settlementId) =>
      '/api/v1/escrow/mobile/settlement/confirmation?settlementId=${Uri.encodeComponent(settlementId)}';

  // =========================================================================
  // 2. Authentication & Account Management Endpoints (Core Swagger UI)
  // =========================================================================
  static const String authMe = '/api/v1/auth/me';
  static const String resetPassword = '/api/v1/auth/reset-password';
  static const String coreRegisterIndividual = '/api/v1/auth/register/individual';
  static const String coreRegisterCorporate = '/api/v1/auth/register/corporate';
  static const String coreRefreshToken = '/api/v1/auth/refresh-token';
  static const String coreLogin = '/api/v1/auth/login';
  static const String coreKyc = '/api/v1/auth/kyc';
  static const String coreForgotPasswordMobile = '/api/v1/auth/forgot-password/mobile';
  static const String coreForgotPasswordEmail = '/api/v1/auth/forgot-password/email';
  static const String coreDocuments = '/api/v1/auth/documents';
  static const String coreBankDetails = '/api/v1/auth/bank-details';
}


