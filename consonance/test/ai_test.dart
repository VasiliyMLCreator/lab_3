import 'package:consonance/ai.dart';
import 'package:consonance/demo.dart';
import 'package:consonance/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('story uses selected values, feelings and needs', () {
    final story = composeStory(
      name: 'Аня',
      values: const ['Честность', 'Близость'],
      feelings: const ['Тревога', 'Нежность'],
      needs: const ['Ясность', 'Поддержка'],
      feelingsNote: 'я замыкаюсь',
      needsNote: 'мне важно слышать',
      experience: 'раньше я молчала',
    );
    expect(story, contains('Аня'));
    expect(story, contains('честность, близость'));
    expect(story, contains('тревогу, нежность'));
    expect(story, contains('ясность, поддержка'));
    expect(story, contains('я замыкаюсь.'));
  });

  test('enrichment adds detected tags and keeps story', () {
    const p = Profile(name: 'Максим', story: 'Моя история.', values: ['Свобода'], needs: ['Пространство']);
    final next = enrichProfile(p, 'Мне важна ясность и поддержка, когда я устаю.');
    expect(next.story, contains('Новое, что я замечаю о себе'));
    expect(next.needs, contains('Ясность'));
    expect(next.needs, contains('Поддержка'));
    expect(next.feelings, contains('Усталость'));
  });

  test('demo analysis is complete and grounded in both profiles', () {
    final d = demoData();
    final topic = d.activeTopic!;
    final analysis = topic.analysis!;
    expect(topic.stage, TopicStage.analysis);
    expect(topic.timeConfirmed, isTrue);
    expect(topic.reflectionsDone, isTrue);
    expect(analysis.harmony, inInclusiveRange(60, 96));
    expect(analysis.common, isNotEmpty);
    expect(analysis.causes.length, 3);
    expect(analysis.solutions.length, 3);
    expect(analysis.questions.length, 4);
    expect(analysis.sources, contains('Рефлексии обоих'));
    expect(analysis.sources.any((s) => s.startsWith('Прошлые обсуждения')), isTrue);
    expect(analysis.summary, contains('Аня'));
    expect(analysis.summary, contains('Максим'));
    expect(isAnalysisStale(topic, d), isFalse);
  });

  test('reflection draft and topic suggestion are generated', () {
    final d = demoData();
    final topic = d.activeTopic!;
    final draft = suggestReflection(topic, d.a, d.b);
    expect(draft.resonate, isNotEmpty);
    expect(draft.clarify, contains('Максим'));
    expect(draft.insight, contains('опора'));
    final s = suggestTopicFor(d.a, d.b);
    expect(s.title, isNotEmpty);
    expect(categories, contains(s.category));
  });

  test('knowledge search filters articles', () {
    expect(searchKnowledge('границ').single.title, 'Личные границы');
    expect(searchKnowledge('').length, knowledgeBase.length);
    expect(searchKnowledge('несуществующий запрос'), isEmpty);
  });
}
