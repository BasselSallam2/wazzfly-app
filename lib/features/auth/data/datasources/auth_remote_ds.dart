import 'package:dio/dio.dart';

import '../../../../core/constants/api_paths.dart';
import '../../../../shared/models/user.dart';
import '../dtos/auth_dtos.dart';

class AuthResponse {
  AuthResponse({required this.token, required this.user});
  final String token;
  final UserDto user;

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
        token: (j['token'] ?? '').toString(),
        user: UserDto.fromJson((j['user'] as Map).cast<String, dynamic>()),
      );
}

class RegisterPendingResponse {
  RegisterPendingResponse({required this.userId, required this.email});
  final String userId;
  final String email;

  factory RegisterPendingResponse.fromJson(Map<String, dynamic> j) =>
      RegisterPendingResponse(
        userId: (j['userId'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
      );
}

class AuthRemoteDs {
  AuthRemoteDs(this._dio);
  final Dio _dio;

  Future<AuthResponse> login(LoginRequest body) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.authLogin,
      data: body.toJson(),
    );
    final data = (res.data?['data'] as Map).cast<String, dynamic>();
    return AuthResponse.fromJson(data);
  }

  Future<RegisterPendingResponse> registerClient(RegisterClientRequest body) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.authRegister,
      data: body.toJson(),
    );
    final data = (res.data?['data'] as Map).cast<String, dynamic>();
    return RegisterPendingResponse.fromJson(data);
  }

  Future<RegisterPendingResponse> registerFreelancer(
    RegisterFreelancerRequest body,
  ) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.authRegister,
      data: body.toJson(),
    );
    final data = (res.data?['data'] as Map).cast<String, dynamic>();
    return RegisterPendingResponse.fromJson(data);
  }

  Future<AuthResponse> verifySignup({
    required String userId,
    required String otp,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.authVerifySignup(userId),
      data: {'otp': otp},
    );
    final data = (res.data?['data'] as Map).cast<String, dynamic>();
    return AuthResponse.fromJson(data);
  }

  Future<void> resendOtp(String userId) async {
    await _dio.post<dynamic>(ApiPaths.authResendOtp(userId));
  }

  Future<void> logout() async {
    await _dio.post<dynamic>(ApiPaths.authLogout);
  }

  Future<void> updatePassword(UpdatePasswordRequest body) async {
    await _dio.post<dynamic>(
      ApiPaths.authResetPassword,
      data: body.toJson(),
    );
  }

  Future<UserDto> me() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiPaths.userMe);
    final data = (res.data?['data'] as Map).cast<String, dynamic>();
    return UserDto.fromJson(data);
  }
}
