// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'simulation_scenarios.dart';
import 'simulation_ui_components.dart';
import './services/ai_scenario_generator.dart';

class SimulationScreen extends ConsumerStatefulWidget {
  const SimulationScreen({super.key});

  @override
  ConsumerState<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends ConsumerState<SimulationScreen>
    with SingleTickerProviderStateMixin {
  // Константы цветов
  final Color _primaryColor = const Color(0xFF8B5CF6);
  final Color _secondaryColor = const Color(0xFFF5F3FF);
  final Color _greenColor = const Color(0xFF4ADE80);
  final Color _blueColor = const Color(0xFF60A5FA);
  final Color _pinkColor = const Color(0xFFF472B6);
  final Color _redColor = const Color(0xFFEF4444);
  final Color _orangeColor = const Color(0xFFFBBF24);

  // Состояние
  int _currentStep = 0;
  bool _isLoading = false;
  final TextEditingController _questionController = TextEditingController();
  int? _selectedScenarioIndex;
  int _resultTabIndex = 1;

  // Данные
  final List<String> _exampleQuestions = [
    "Что если я буду работать 20 часов в неделю?",
    "Что если я уйду в Data Science?",
    "Что если я перевестись в другой вуз?",
    "Что если я сменю город?",
  ];

  List<Scenario> _scenarios = [];
  final AIScenarioGenerator _aiGenerator = AIScenarioGenerator();

  @override
  void initState() {
    super.initState();
  }

  Future<void> _generateScenarios() async {
    if (_questionController.text.isEmpty) {
      _questionController.text = "Что если я уйду в Data Science?";
    }

    setState(() => _isLoading = true);

    try {
      // Генерируем сценарии через AI
      final scenarios = await _aiGenerator.generateScenarios(
        userQuestion: _questionController.text,
        primaryColor: _primaryColor,
        redColor: _redColor,
        greenColor: _greenColor,
        orangeColor: _orangeColor,
      );

      if (mounted) {
        setState(() {
          _scenarios = scenarios;
          _isLoading = false;
          _currentStep = 1;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ошибка генерации сценариев. Попробуйте еще раз.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showResults() {
    if (_selectedScenarioIndex == null) return;
    setState(() => _isLoading = true);
    Timer(const Duration(milliseconds: 800), () {
      setState(() {
        _isLoading = false;
        _currentStep = 2;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    void handleBack() {
      if (_currentStep == 2) {
        setState(() => _currentStep = 1);
      } else if (_currentStep == 1) {
        setState(() {
          _currentStep = 0;
          _selectedScenarioIndex = null;
        });
      } else {
        Navigator.pop(context);
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: handleBack,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _currentStep == 2
                  ? "Результаты симуляции"
                  : "Симуляция сценариев",
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            if (_currentStep == 2)
              const Text(
                "Сравнение траекторий",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              )
            else
              Text(
                _currentStep == 0
                    ? "Исследуйте альтернативные пути"
                    : "🤖 Сгенерировано AI",
                style: TextStyle(
                  color: _currentStep == 1 ? _primaryColor : Colors.grey,
                  fontSize: 12,
                  fontWeight: _currentStep == 1
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
          ],
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: _primaryColor),
                    const SizedBox(height: 16),
                    Text(
                      _currentStep == 0
                          ? "AI генерирует сценарии..."
                          : "Загрузка...",
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                    if (_currentStep == 0) ...[
                      const SizedBox(height: 8),
                      Text(
                        "Анализируем ваш вопрос",
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                    ],
                  ],
                ),
              )
            : _buildBody(),
      ),
      bottomNavigationBar: _currentStep == 1 && _selectedScenarioIndex != null
          ? SimulationUIComponents.buildActionButton(
              onPressed: _showResults,
              primaryColor: _primaryColor,
            )
          : null,
    );
  }

  Widget _buildBody() {
    switch (_currentStep) {
      case 0:
        return _buildInputStep();
      case 1:
        return _buildSelectionStep();
      case 2:
        return _buildResultsStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildInputStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SimulationUIComponents.buildInfoCard(
            primaryColor: _primaryColor,
            secondaryColor: _secondaryColor,
          ),
          const SizedBox(height: 24),
          SimulationUIComponents.buildQuestionInput(
            controller: _questionController,
            primaryColor: _primaryColor,
          ),
          const SizedBox(height: 24),
          SimulationUIComponents.buildGenerateButton(
            onPressed: _generateScenarios,
            primaryColor: _primaryColor,
          ),
          const SizedBox(height: 32),
          SimulationUIComponents.buildExampleQuestions(
            examples: _exampleQuestions,
            onExampleTap: (question) {
              setState(() {
                _questionController.text = question;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _secondaryColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _primaryColor.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome, color: _primaryColor, size: 16),
                const SizedBox(width: 8),
                Text(
                  "Сценарии созданы AI",
                  style: TextStyle(
                    color: _primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SimulationUIComponents.buildQuestionReview(
            question: _questionController.text,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Выберите сценарий",
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _currentStep = 0),
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text("Новые сценарии"),
                style: TextButton.styleFrom(foregroundColor: _primaryColor),
              ),
            ],
          ),
          if (_scenarios.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  "Сценарии не загружены",
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _scenarios.length,
              itemBuilder: (context, index) {
                final scenario = _scenarios[index];
                final isSelected = _selectedScenarioIndex == index;

                return SimulationUIComponents.buildScenarioCard(
                  scenario: scenario,
                  isSelected: isSelected,
                  primaryColor: _primaryColor,
                  onTap: () {
                    setState(() => _selectedScenarioIndex = index);
                  },
                );
              },
            ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildResultsStep() {
    if (_selectedScenarioIndex == null || _scenarios.isEmpty) {
      return const Center(child: Text("Сценарий не выбран"));
    }

    final scenario = _scenarios[_selectedScenarioIndex!];

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _secondaryColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.auto_awesome, color: _primaryColor, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Ваш вопрос",
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      _questionController.text,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SimulationUIComponents.buildTabSelector(
            currentIndex: _resultTabIndex,
            primaryColor: _primaryColor,
            onTabChanged: (index) {
              setState(() => _resultTabIndex = index);
            },
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_resultTabIndex != 0) ...[
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          scenario.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_resultTabIndex == 1)
                        Icon(Icons.keyboard_arrow_up, color: Colors.grey[400]),
                    ],
                  ),
                  if (_resultTabIndex == 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 16),
                      child: Text(
                        scenario.subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                          height: 1.3,
                        ),
                      ),
                    ),
                ],
                if (_resultTabIndex == 0) _buildTrajectoryTabContent(),
                if (_resultTabIndex == 1) _buildComparisonTabContent(scenario),
                if (_resultTabIndex == 2) _buildDynamicsTabContent(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        SimulationUIComponents.buildBottomButtons(
          primaryColor: _primaryColor,
          onNewQuestion: () {
            setState(() {
              _currentStep = 0;
              _questionController.clear();
              _selectedScenarioIndex = null;
              _scenarios = [];
            });
          },
        ),
      ],
    );
  }

  Widget _buildTrajectoryTabContent() {
    return Column(
      children: [
        const SizedBox(height: 16),
        SimulationUIComponents.buildChartCard(
          title: "Траектория энергии",
          icon: Icons.bolt_outlined,
          color: _primaryColor,
          dataPoints: [50, 48, 46, 44, 42, 41, 40],
        ),
        const SizedBox(height: 16),
        SimulationUIComponents.buildChartCard(
          title: "Психологическое состояние",
          icon: Icons.favorite_border,
          color: _primaryColor.withOpacity(0.7),
          dataPoints: [55, 54, 53, 52, 51, 50, 49],
        ),
        const SizedBox(height: 16),
        SimulationUIComponents.buildChartCard(
          title: "Финансовая динамика",
          icon: Icons.attach_money,
          color: _primaryColor.withOpacity(0.5),
          dataPoints: [45, 45, 46, 46, 47, 47, 48],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _primaryColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _scenarios[_selectedScenarioIndex!].title,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildComparisonTabContent(Scenario scenario) {
    final m = scenario.metrics;
    return Column(
      children: [
        SimulationUIComponents.buildProgressBar(
          label: "Энергия",
          value: m['energy']!.value,
          color: m['energy']!.color,
        ),
        SimulationUIComponents.buildProgressBar(
          label: "Финансы",
          value: m['finance']!.value,
          color: m['finance']!.color,
        ),
        SimulationUIComponents.buildProgressBar(
          label: "Время",
          value: m['time']!.value,
          color: _blueColor,
        ),
        SimulationUIComponents.buildProgressBar(
          label: "Психология",
          value: m['psych']!.value,
          color: _pinkColor,
        ),
        SimulationUIComponents.buildProgressBar(
          label: "Риск выгорания",
          value: m['risk']!.value,
          color: _redColor,
        ),
        const SizedBox(height: 24),
        SimulationUIComponents.buildAIAnalysisCard(
          primaryColor: _primaryColor,
          secondaryColor: _secondaryColor,
        ),
      ],
    );
  }

  Widget _buildDynamicsTabContent() {
    return Column(
      children: [
        const SizedBox(height: 8),
        SimulationUIComponents.buildDynamicCard(
          title: "Адаптация",
          subtitle: "Месяц 1-2",
          energy: 38,
          stress: 55,
          satisfaction: 50,
          items: [
            'Начало работы в кафе',
            'Первые смены (16-20ч)',
            'Корректировка расписания учёбы',
          ],
          primaryColor: _primaryColor,
        ),
        const SizedBox(height: 12),
        SimulationUIComponents.buildDynamicCard(
          title: "Формирование ритма",
          subtitle: "Месяц 3-4",
          energy: 43,
          stress: 45,
          satisfaction: 65,
          items: [
            'Привыкание к нагрузке',
            'Первая зарплата',
            'Усталость накапливается',
          ],
          primaryColor: _primaryColor,
        ),
        const SizedBox(height: 12),
        SimulationUIComponents.buildDynamicCard(
          title: "Устойчивое состояние",
          subtitle: "Месяц 5-6",
          energy: 48,
          stress: 65,
          satisfaction: 55,
          items: [
            'Рутина установилась',
            'Финансовая стабильность',
            'Мало времени на хобби',
          ],
          primaryColor: _primaryColor,
        ),
      ],
    );
  }
}
