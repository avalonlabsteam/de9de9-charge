import 'package:de9de9_scanner/core/session/session_tokens.dart';
import 'package:de9de9_scanner/core/utils/json_read.dart';
import 'package:de9de9_scanner/features/auth/data/models/agent_model.dart';

/// `POST /auth/login` → `{ token, refreshToken, accessTokenExpiry, agent }`.
class LoginResponseModel {
  const LoginResponseModel({required this.tokens, required this.agent});

  final SessionTokens tokens;
  final AgentModel agent;

  /// [receivedAt]: when the login left the phone (the access token's expiry
  /// is measured from it, on this phone's clock).
  factory LoginResponseModel.fromJson(
    Map<String, dynamic> json, {
    DateTime? receivedAt,
  }) {
    final token = json.stringOrNull('token');
    final refreshToken = json.stringOrNull('refreshToken');
    final agentJson = json.object('agent');
    if (token == null || refreshToken == null || agentJson == null) {
      throw const FormatException('Login answer is missing tokens or agent');
    }
    final agent = AgentModel.fromJson(agentJson);
    return LoginResponseModel(
      agent: agent,
      tokens: SessionTokens(
        accessToken: token,
        refreshToken: refreshToken,
        agentId: agent.id,
        accessTokenExpiry:
            SessionTokens.localExpiryOf(
              token,
              receivedAt: receivedAt ?? DateTime.now(),
            ) ??
            json.instant('accessTokenExpiry'),
      ),
    );
  }
}
