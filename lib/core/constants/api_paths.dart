/// All endpoint paths from postman-collection.json. Single source of truth so
/// the rest of the codebase never builds URL strings inline.
class ApiPaths {
  ApiPaths._();

  // ── auth
  static const authRegister = '/auth/register';
  static const authLogin = '/auth/login';
  static const authLogout = '/auth/logout';
  static const authResetPassword = '/auth/reset-password';
  static String authVerifySignup(String id) => '/auth/verify-signup/$id';
  static String authResendOtp(String id) => '/auth/resend-otp/$id';

  // ── user
  static const userMe = '/user/me';
  static String userById(String id) => '/user/$id';
  static const userBase = '/user';
  static String userAddConnect(String userId) => '/user/add-connect/$userId';
  static String userRemoveConnect(String userId) =>
      '/user/remove-connect/$userId';

  // ── projects
  static const projectBase = '/project';
  static String projectById(String id) => '/project/$id';
  static const projectAssign = '/project/assign-freelancer';
  static const projectAccept = '/project/accept-assignment';
  static const projectReject = '/project/reject-assignment';
  static const projectCancel = '/project/cancel';
  static const projectDeliverMilestone = '/project/deliver-milestone';
  static const projectApproveMilestone = '/project/approve-milestone';
  static const projectRejectMilestone = '/project/reject-milestone';

  // ── reviews
  static const reviewBase = '/reviews';
  static String reviewById(String id) => '/reviews/$id';

  // ── chat
  static const chatBase = '/chat';
  static String chatById(String id) => '/chat/$id';
  static String chatMessage(String id) => '/chat/$id/message';

  // ── notification
  static const notificationBase = '/notification';
  static String notificationById(String id) => '/notification/$id';
  static String notificationRead(String id) => '/notification/$id/read';
  static const notificationMarkAllRead = '/notification/mark-all-read';

  // ── tickets
  static const ticketBase = '/tickets';
  static String ticketById(String id) => '/tickets/$id';
  static const ticketAddMessage = '/tickets/add-message';

  // ── transactions (postman: singular `/transaction`)
  static const transactionsBase = '/transaction';
  static String transactionById(String id) => '/transaction/$id';

  // ── payment
  static const paymentBase = '/payment';
  static String paymentById(String id) => '/payment/$id';
  static const paymentChargeWallet = '/payment/charge-wallet';
  static const paymentChargeWalletConfirm = '/payment/charge-wallet/confirm';
  static const paymentWithdraw = '/payment/withdraw';

  // ── bank
  static const bankBase = '/bank';
  static String bankById(String id) => '/bank/$id';

  // ── upload
  static const upload = '/upload';

  // ── platform settings (GET `/setting` — matches backend `router.use("/setting", …)`)
  static const settings = '/setting';
}
