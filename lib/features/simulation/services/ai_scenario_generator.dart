// lib/features/simulation/services/ai_scenario_generator.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:yauctor_ai/core/utils/logger_service.dart';
import '../simulation_scenarios.dart';
import 'package:flutter/material.dart';

class AIScenarioGenerator {
  static const String _apiUrl = 'https://openrouter.ai/api/v1/chat/completions';
  static const String defaultModel = 'openrouter/free';
  static const List<String> fallbackModels = [
    'openrouter/free',
    'arcee-ai/trinity-large-preview:free',
    'upstage/solar-pro-3:free',
    'liquid/lfm-2.5-1.2b-instruct:free',
  ];

  String get _apiKey => dotenv.env['OPENROUTER_API_KEY'] ?? '';

  /// Генерирует 3 сценария на основе вопроса пользователя
  Future<List<Scenario>> generateScenarios({
    required String userQuestion,
    required Color primaryColor,
    required Color redColor,
    required Color greenColor,
    required Color orangeColor,
  }) async {
    if (_apiKey.isEmpty) {
      Log.w('OpenRouter API key not found, using mock scenarios');
      return _getMockScenarios(
        primaryColor: primaryColor,
        redColor: redColor,
        greenColor: greenColor,
        orangeColor: orangeColor,
      );
    }

    try {
      final systemPrompt = _buildSystemPrompt();
      final userPrompt = _buildUserPrompt(userQuestion);

      final messages = [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userPrompt},
      ];

      // Пробуем основную модель
      String? response = await _tryModel(defaultModel, messages);

      // Если не сработала, пробуем альтернативные
      if (response == null) {
        for (final model in fallbackModels) {
          Log.i('Trying fallback model: $model');
          response = await _tryModel(model, messages);
          if (response != null) break;
        }
      }

      if (response != null) {
        return _parseAIResponse(
          response,
          primaryColor: primaryColor,
          redColor: redColor,
          greenColor: greenColor,
          orangeColor: orangeColor,
        );
      }
    } catch (e) {
      Log.e('AI scenario generation failed', error: e);
    }

    // Возвращаем моки в случае ошибки
    return _getMockScenarios(
      primaryColor: primaryColor,
      redColor: redColor,
      greenColor: greenColor,
      orangeColor: orangeColor,
    );
  }

  Future<String?> _tryModel(
    String model,
    List<Map<String, dynamic>> messages,
  ) async {
    try {
      Log.d('Sending scenario generation request to model: $model');
      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
              'HTTP-Referer': 'https://yauctor.ai',
              'X-Title': 'Yauctor AI Scenario Generator',
            },
            body: json.encode({
              'model': model,
              'messages': messages,
              'max_tokens': 2000,
              'temperature': 0.8,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final aiResponse = jsonResponse['choices'][0]['message']['content'];
        Log.i('✅ Scenarios generated successfully from model: $model');
        return aiResponse;
      } else if (response.statusCode == 429) {
        Log.w('Model $model rate limited (429)');
        return null;
      } else {
        Log.w('Model $model failed with status: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      Log.w('Model $model error: $e');
      return null;
    }
  }

  String _buildSystemPrompt() {
    return '''
Ты эксперт по созданию жизненных сценариев для симуляции принятия решений.

ЗАДАЧА: Создай 3 альтернативных сценария для вопроса пользователя.

ФОРМАТ ОТВЕТА - СТРОГО JSON:
{
  "scenarios": [
    {
      "title": "Короткое название (3-5 слов)",
      "subtitle": "Описание сути сценария (10-15 слов)",
      "bullets": [
        "Ключевой фактор 1",
        "Ключевой фактор 2",
        "Ключевой фактор 3"
      ],
      "metrics": {
        "energy": 0-100,
        "finance": 0-100,
        "time": 0-100,
        "psychology": 0-100,
        "risk": 0-100
      },
      "isRecommended": true/false
    }
  ]
}

МЕТРИКИ (0-100):
- energy: Уровень физической и ментальной энергии
- finance: Финансовая стабильность
- time: Наличие свободного времени
- psychology: Психологический комфорт
- risk: Уровень риска выгорания/неудачи

ПРАВИЛА:
1. Первый сценарий - радикальное изменение (средний риск)
2. Второй сценарий - сохранение статус-кво (низкий риск)
3. Третий сценарий - гибридный подход (оптимальный баланс, РЕКОМЕНДУЕМЫЙ)
4. Bullets должны быть конкретными и понятными
5. Метрики должны реалистично отражать последствия
6. Только один сценарий может быть isRecommended: true
7. ВЕРНИ ТОЛЬКО JSON, БЕЗ ДОПОЛНИТЕЛЬНОГО ТЕКСТА
''';
  }

  String _buildUserPrompt(String userQuestion) {
    return '''
Вопрос пользователя: "$userQuestion"

Создай 3 сценария, которые помогут пользователю принять решение.
Учитывай реальные жизненные факторы: деньги, время, энергия, психология, риски.
ВЕРНИ ТОЛЬКО JSON.
''';
  }

  List<Scenario> _parseAIResponse(
    String response, {
    required Color primaryColor,
    required Color redColor,
    required Color greenColor,
    required Color orangeColor,
  }) {
    try {
      // Удаляем markdown код блоки если есть
      String cleanResponse = response
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final jsonData = json.decode(cleanResponse);
      final scenariosJson = jsonData['scenarios'] as List;

      return scenariosJson.map((scenarioData) {
        final metrics = scenarioData['metrics'] as Map<String, dynamic>;

        return Scenario(
          title: scenarioData['title'] as String,
          subtitle: scenarioData['subtitle'] as String,
          bullets: (scenarioData['bullets'] as List)
              .map((e) => e.toString())
              .toList(),
          isRecommended: scenarioData['isRecommended'] as bool? ?? false,
          metrics: {
            'energy': Metric(
              'Энергия',
              (metrics['energy'] as num).toInt(),
              _getMetricColor(
                metrics['energy'] as num,
                greenColor,
                orangeColor,
                redColor,
              ),
            ),
            'finance': Metric(
              'Финансы',
              (metrics['finance'] as num).toInt(),
              _getMetricColor(
                metrics['finance'] as num,
                greenColor,
                orangeColor,
                redColor,
              ),
            ),
            'time': Metric(
              'Время',
              (metrics['time'] as num).toInt(),
              _getMetricColor(
                metrics['time'] as num,
                greenColor,
                orangeColor,
                redColor,
              ),
            ),
            'psych': Metric(
              'Психология',
              (metrics['psychology'] as num).toInt(),
              _getMetricColor(
                metrics['psychology'] as num,
                greenColor,
                orangeColor,
                redColor,
              ),
            ),
            'risk': Metric(
              'Риск',
              (metrics['risk'] as num).toInt(),
              _getRiskColor(
                metrics['risk'] as num,
                greenColor,
                orangeColor,
                redColor,
              ),
            ),
          },
        );
      }).toList();
    } catch (e) {
      Log.e('Failed to parse AI response', error: e);
      Log.d('Response was: $response');

      // Возвращаем моки при ошибке парсинга
      return _getMockScenarios(
        primaryColor: primaryColor,
        redColor: redColor,
        greenColor: greenColor,
        orangeColor: orangeColor,
      );
    }
  }

  Color _getMetricColor(num value, Color green, Color orange, Color red) {
    if (value >= 70) return green;
    if (value >= 40) return orange;
    return red;
  }

  Color _getRiskColor(num value, Color green, Color orange, Color red) {
    if (value <= 30) return green;
    if (value <= 60) return orange;
    return red;
  }

  List<Scenario> _getMockScenarios({
    required Color primaryColor,
    required Color redColor,
    required Color greenColor,
    required Color orangeColor,
  }) {
    return [
      Scenario(
        title: 'Полный переход в Data Science',
        subtitle:
            'Переобучение на Data Science через курсы, полный переход через 12-18 месяцев',
        metrics: {
          'energy': Metric('Энергия', 48, primaryColor),
          'finance': Metric('Финансы', 45, redColor),
          'time': Metric('Время', 35, redColor),
          'psych': Metric('Психология', 55, orangeColor),
          'risk': Metric('Риск', 65, redColor),
        },
        bullets: [
          'Зарплата ↓40% (2 года)',
          'Импостер-синдром 6 мес',
          'Риск выгорания 65%',
        ],
        isRecommended: false,
      ),
      Scenario(
        title: 'Остаться в маркетинге',
        subtitle:
            'Сменить роль внутри маркетинга (переход в marketing analytics)',
        metrics: {
          'energy': Metric('Энергия', 72, greenColor),
          'finance': Metric('Финансы', 85, greenColor),
          'time': Metric('Время', 78, greenColor),
          'psych': Metric('Психология', 75, greenColor),
          'risk': Metric('Риск', 35, orangeColor),
        },
        bullets: [
          'Зарплата +25% через год',
          'Текущие навыки ценны',
          'Потолок роста меньше',
        ],
        isRecommended: false,
      ),
      Scenario(
        title: 'Гибридный путь',
        subtitle: 'Marketing analytics + курсы Python/SQL (5-10ч/нед)',
        metrics: {
          'energy': Metric('Энергия', 78, greenColor),
          'finance': Metric('Финансы', 92, greenColor),
          'time': Metric('Время', 72, greenColor),
          'psych': Metric('Психология', 82, greenColor),
          'risk': Metric('Риск', 22, greenColor),
        },
        bullets: [
          'Финансы стабильны',
          'Постепенный переход',
          'Стресс минимален',
        ],
        isRecommended: true,
      ),
    ];
  }
}
