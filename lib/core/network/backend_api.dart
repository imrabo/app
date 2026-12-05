import 'package:dio/dio.dart';

/// Typed endpoint facade for the customer-facing API routes currently exposed
/// by the ImRabo backend. Administrator-only routes are intentionally omitted.
class BackendApi {
  BackendApi(this._dio);
  final Dio _dio;

  void _ensureConfigured() {
    if (_dio.options.baseUrl.contains('api.invalid')) {
      throw StateError(
        'ImRabo API URL is not configured. Set IMRABO_API_BASE_URL at build time.',
      );
    }
  }

  dynamic _unwrap(dynamic body) {
    if (body is Map && body.containsKey('success')) {
      if (body['success'] == false) {
        throw DioException(
          requestOptions: RequestOptions(path: ''),
          message: body['message']?.toString() ?? 'The API request failed.',
        );
      }
      return body['data'];
    }
    return body;
  }

  Future<T> _get<T>(String path, [Map<String, dynamic>? query]) async {
    _ensureConfigured();
    return _unwrap((await _dio.get<dynamic>(path, queryParameters: query)).data)
        as T;
  }

  Future<T> _post<T>(
    String path, [
    Object? data,
    Map<String, dynamic>? query,
  ]) async {
    _ensureConfigured();
    return _unwrap(
          (await _dio.post<dynamic>(
            path,
            data: data,
            queryParameters: query,
          )).data,
        )
        as T;
  }

  Future<T> _patch<T>(String path, Object data) async {
    _ensureConfigured();
    return _unwrap((await _dio.patch<dynamic>(path, data: data)).data) as T;
  }

  Future<void> _delete(String path) async {
    _ensureConfigured();
    await _dio.delete<dynamic>(path);
  }

  // Teams and workspace membership
  Future<List<dynamic>> teams() async => await _get<List<dynamic>>('/teams');
  Future<Map<String, dynamic>> team(String id) async =>
      await _get<Map<String, dynamic>>('/teams/$id');
  Future<Map<String, dynamic>> createTeam(Map<String, dynamic> data) =>
      _post('/teams', data);
  Future<Map<String, dynamic>> updateTeam(
    String id,
    Map<String, dynamic> data,
  ) => _patch('/teams/$id', data);
  Future<void> deleteTeam(String id) => _delete('/teams/$id');
  Future<List<dynamic>> teamMembers(String id) async =>
      await _get<List<dynamic>>('/teams/$id/members');
  Future<Map<String, dynamic>> inviteToTeam(
    String id, {
    required String email,
    String role = 'member',
  }) => _post('/teams/$id/invitations', {'email': email, 'role': role});
  Future<Map<String, dynamic>> acceptInvitation(String token) =>
      _post('/teams/invitations/accept', null, {'token': token});
  Future<void> removeTeamMember(String id, int userId) =>
      _delete('/teams/$id/members/$userId');

  // Administrator-created customer user records (protected admin endpoints are omitted).

  // Agents and sub-agent catalog records
  Future<List<dynamic>> agents() async => await _get<List<dynamic>>('/agents');
  Future<Map<String, dynamic>> agent(String id) => _get('/agents/$id');
  Future<Map<String, dynamic>> createAgent(Map<String, dynamic> data) =>
      _post('/agents', data);
  Future<Map<String, dynamic>> updateAgent(
    String id,
    Map<String, dynamic> data,
  ) => _patch('/agents/$id', data);
  Future<void> deleteAgent(String id) => _delete('/agents/$id');
  Future<List<dynamic>> subAgents() async =>
      await _get<List<dynamic>>('/sub-agents/agents');
  Future<Map<String, dynamic>> subAgent(String id) =>
      _get('/sub-agents/agents/$id');
  Future<Map<String, dynamic>> createSubAgent(Map<String, dynamic> data) =>
      _post('/sub-agents/agents', data);
  Future<Map<String, dynamic>> updateSubAgent(
    String id,
    Map<String, dynamic> data,
  ) => _patch('/sub-agents/agents/$id', data);
  Future<void> deleteSubAgent(String id) => _delete('/sub-agents/agents/$id');

  // Conversations and messages
  Future<List<dynamic>> conversations() async =>
      await _get<List<dynamic>>('/conversations');
  Future<Map<String, dynamic>> conversation(String id) =>
      _get('/conversations/$id');
  Future<Map<String, dynamic>> createConversation(Map<String, dynamic> data) =>
      _post('/conversations', data);
  Future<Map<String, dynamic>> updateConversation(
    String id,
    Map<String, dynamic> data,
  ) => _patch('/conversations/$id', data);
  Future<void> deleteConversation(String id) => _delete('/conversations/$id');
  Future<List<dynamic>> messages([Map<String, dynamic>? filters]) async =>
      await _get<List<dynamic>>('/messages', filters);
  Future<Map<String, dynamic>> message(String id) => _get('/messages/$id');
  Future<Map<String, dynamic>> createMessage(Map<String, dynamic> data) =>
      _post('/messages', data);
  Future<Map<String, dynamic>> updateMessage(
    String id,
    Map<String, dynamic> data,
  ) => _patch('/messages/$id', data);
  Future<void> deleteMessage(String id) => _delete('/messages/$id');

  // Registered devices and subscriptions
  Future<List<dynamic>> devices() async =>
      await _get<List<dynamic>>('/devices');
  Future<Map<String, dynamic>> device(String id) => _get('/devices/$id');
  Future<Map<String, dynamic>> registerDevice(Map<String, dynamic> data) =>
      _post('/devices', data);
  Future<Map<String, dynamic>> updateDevice(
    String id,
    Map<String, dynamic> data,
  ) => _patch('/devices/$id', data);
  Future<void> revokeDevice(String id) => _delete('/devices/$id');
  Future<List<dynamic>> subscriptionPlans() async =>
      await _get<List<dynamic>>('/subscriptions/plans');
  Future<Map<String, dynamic>> checkoutSubscription(
    Map<String, dynamic> data,
  ) => _post('/subscriptions/checkout', data);
  Future<Map<String, dynamic>> verifySubscriptionPayment(
    Map<String, dynamic> data,
  ) => _post('/subscriptions/verify', data);
  Future<Map<String, dynamic>> currentSubscription() =>
      _get('/subscriptions/me');
}
