import 'package:flutter/material.dart';

// Модели данных для симуляции сценариев

class Metric {
  final String name;
  final int value;
  final Color color;

  Metric(this.name, this.value, this.color);
}

class Scenario {
  final String title;
  final String subtitle;
  final Map<String, Metric> metrics;
  final List<String> bullets;
  final bool isRecommended;

  Scenario({
    required this.title,
    required this.subtitle,
    required this.metrics,
    required this.bullets,
    this.isRecommended = false,
  });
}

class SimulationScenarios {
  static List<Scenario> generateScenarios({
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
        isRecommended: true,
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
        isRecommended: false,
      ),
    ];
  }
}
