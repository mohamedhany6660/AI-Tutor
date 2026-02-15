import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import '../../features/conversation/presentation/bloc/conversation_cubit.dart';
import '../../features/conversation/domain/usecases/send_message.dart';
import '../../features/conversation/domain/repositories/conversation_repository.dart';
import '../../features/conversation/data/repositories/conversation_repository_impl.dart';
import '../../features/conversation/data/datasources/openai_service.dart';
import '../../core/network/api_client.dart';
import '../../core/services/voice_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Features - Conversation
  // Bloc
  sl.registerFactory(
    () => ConversationCubit(sendMessageUseCase: sl(), voiceService: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => SendMessage(sl()));

  // Repository
  sl.registerLazySingleton<ConversationRepository>(
    () => ConversationRepositoryImpl(openAIService: sl()),
  );

  // Data sources
  sl.registerLazySingleton(
    () => OpenAIService(
      apiClient: sl(),
      apiKey: '', // In real app, load from SecureStorage
    ),
  );

  //! Core
  // Network
  sl.registerLazySingleton(
    () => ApiClient(baseUrl: 'https://api.openai.com/v1'),
  );

  // Services
  sl.registerLazySingleton(() => VoiceService());
}
