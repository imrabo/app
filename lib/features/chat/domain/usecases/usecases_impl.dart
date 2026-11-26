import '../entities/chat_message.dart';
import '../entities/tool_execution.dart';
import '../repositories/chat_repository.dart';
import 'usecases.dart';

class ChatUseCasesImpl implements ChatUseCases {
  final ChatRepository repository;

  ChatUseCasesImpl(this.repository);

  @override
  Future<List<ChatMessage>> getMessages(String conversationId) =>
      repository.getMessages(conversationId);

  @override
  Future<List<ToolExecution>> getToolExecutions(String conversationId) =>
      repository.getToolExecutions(conversationId);

  @override
  Future<ChatMessage> sendMessage({required ChatMessage message}) {
    return repository.sendMessage(message: message);
  }

  @override
  Future<void> saveMessage(ChatMessage message) {
    return repository.saveMessage(message);
  }

  @override
  Future<void> saveToolExecution(ToolExecution execution) {
    return repository.saveToolExecution(execution);
  }
}
