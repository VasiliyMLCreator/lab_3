import 'models.dart';

const valuePool = ['Честность', 'Близость', 'Свобода', 'Стабильность', 'Развитие', 'Уважение', 'Забота', 'Семья', 'Спонтанность', 'Границы'];
const feelingPool = ['Тепло', 'Нежность', 'Тревога', 'Усталость', 'Вдохновение', 'Одиночество', 'Радость', 'Растерянность'];
const needPool = ['Ясность', 'Поддержка', 'Пространство', 'Признание', 'Безопасность', 'Равный вклад', 'Забота', 'Доверие', 'Спонтанность', 'Тишина'];
const categories = ['Быт', 'Близость', 'Планы', 'Деньги', 'Границы', 'Коммуникация', 'Другое'];

class InterviewStep {
  const InterviewStep(this.title, this.question, this.hint, this.options, {this.noteHint = ''});
  final String title;
  final String question;
  final String hint;
  final List<String> options;
  final String noteHint;
}

const interviewSteps = [
  InterviewStep('Ценности', 'Что для тебя важно в отношениях?', 'Выбери главное.', valuePool, noteHint: 'Свои ценности'),
  InterviewStep('Чувства', 'Что ты чувствуешь при напряжении?', 'Отметь и опиши.', feelingPool, noteHint: 'Как это проявляется'),
  InterviewStep('Потребности', 'Что тебе нужно рядом?', 'Выбери главное.', needPool, noteHint: 'Что для тебя важно'),
  InterviewStep('Опыт', 'Что хочется сделать иначе?', 'Коротко.', [], noteHint: 'Твой опыт'),
];

String _sentence(String text) {
  final t = text.trim();
  if (t.isEmpty) return '';
  final s = t[0].toUpperCase() + t.substring(1);
  return RegExp(r'[.!?…]$').hasMatch(s) ? s : '$s.';
}

String _lower(List<String> items) => items.map(lowerFirst).join(', ');

const _feelAcc = {'Тревога': 'тревогу', 'Радость': 'радость', 'Усталость': 'усталость', 'Нежность': 'нежность', 'Тепло': 'тепло', 'Вдохновение': 'вдохновение', 'Одиночество': 'одиночество', 'Растерянность': 'растерянность'};

String _feelingsAcc(List<String> items) => items.map((e) => _feelAcc[e] ?? lowerFirst(e)).join(', ');

String composeStory({required String name, required List<String> values, required List<String> feelings, required List<String> needs, String feelingsNote = '', String needsNote = '', String experience = ''}) {
  final v = values.take(4).toList();
  final f = feelings.take(4).toList();
  final n = needs.take(4).toList();
  final p1 = v.isEmpty
      ? 'Меня зовут $name. Я всё ещё узнаю, что для меня важно в отношениях, и хочу делать это бережно — без давления и готовых ответов.'
      : 'Меня зовут $name. В отношениях мне особенно важно: ${_lower(v)}. Это моя опора, на которую я смотрю, когда нужно понять, что для меня правильно.';
  final p2 = f.isEmpty
      ? 'Когда между нами напряжение, мне бывает непросто сразу понять, что я чувствую. Я могу замолчать, хотя внутри продолжается целый диалог.'
      : 'Когда между нами напряжение, я чаще всего чувствую ${_feelingsAcc(f)}. ${feelingsNote.trim().isNotEmpty ? 'Обычно это выглядит так: ${lowerFirst(_sentence(feelingsNote))}' : 'Мне бывает непросто сразу сказать, что происходит, и я могу уйти в себя или начать всё анализировать.'}';
  final p3 = n.isEmpty
      ? 'В такие моменты мне важно, чтобы мы не торопились и не обесценивали то, что происходит с каждым.'
      : 'В такие моменты на первый план выходят мои потребности: ${_lower(n)}. ${needsNote.trim().isNotEmpty ? 'Для меня это значит: ${lowerFirst(_sentence(needsNote))}' : 'Мне важно, чтобы это замечали и учитывали без лишних напоминаний.'}';
  final p4 = '${experience.trim().isNotEmpty ? _sentence(experience) : 'Я знаю, что разговоры о важном даются не всегда легко, но именно они делают нас ближе.'} Я хочу замечать свои чувства раньше, чем они станут претензией.';
  return '$p1\n\n$p2\n\n$p3\n\n$p4\n\nЯ не жду, что партнёр будет читать мысли. Я хочу, чтобы мы спрашивали и слышали друг друга.';
}

String deepenStory(Profile p) {
  final v = p.values.isEmpty ? 'честность' : lowerFirst(p.values.first);
  final n = p.needs.isEmpty ? 'ясность' : lowerFirst(p.needs.first);
  final f = p.feelings.isEmpty ? 'тепло' : (_feelAcc[p.feelings.first] ?? lowerFirst(p.feelings.first));
  return '${p.story.trim()}\n\nЕсли посмотреть глубже, моя потребность «$n» связана с ценностью «$v». Мне легче открываться, когда я чувствую $f и знаю, что меня не осудят. Я хочу чаще говорить об этом прямо — спокойно и вовремя.';
}

bool _mentions(String text, String tag) {
  final t = text.toLowerCase();
  final l = tag.toLowerCase();
  final stem = l.length > 4 ? l.substring(0, 4) : l;
  return t.contains(l) || t.contains(stem);
}

Profile enrichProfile(Profile p, String insight) {
  final text = insight.trim();
  final values = [...p.values];
  final feelings = [...p.feelings];
  final needs = [...p.needs];
  for (final t in valuePool) {
    if (_mentions(text, t) && !values.contains(t)) values.add(t);
  }
  for (final t in feelingPool) {
    if (_mentions(text, t) && !feelings.contains(t)) feelings.add(t);
  }
  for (final t in needPool) {
    if (_mentions(text, t) && !needs.contains(t)) needs.add(t);
  }
  final addition = text.isEmpty
      ? 'Я всё чаще замечаю, что мне важно говорить о своих чувствах до того, как они станут претензией. Я хочу просить о поддержке прямо и слышать партнёра без защиты.'
      : 'Новое, что я замечаю о себе: ${_sentence(text)}';
  return p.copyWith(values: values, feelings: feelings, needs: needs, story: '${p.story.trim()}\n\n$addition', updatedAt: DateTime.now());
}

Reflection suggestReflection(Topic topic, Profile me, Profile partner) {
  final pv = partner.values.take(2).toList();
  final myNeed = me.needs.isEmpty ? 'ясность' : me.needs.first;
  final partnerNeed = partner.needs.isEmpty ? 'пространство' : partner.needs.first;
  final resonate = pv.isEmpty
      ? 'В истории ${partner.name} мне откликается желание быть услышанным без давления. Кажется, мы по-разному показываем это в обычной жизни.'
      : 'Мне близко, что ${partner.name} ценит ${_lower(pv)}. Кажется, мы по-разному показываем это в обычной жизни — и в этом легко ошибиться.';
  final clarify = 'Хочу прояснить, как ${partner.name} видит тему «${topic.title}». Мне важно понять, что стоит за словами «$partnerNeed», — и как мы можем учесть и это, и мою потребность «$myNeed».';
  final insight = 'Я замечаю, что в этой теме мне особенно нужна опора на «$myNeed». Когда я не говорю об этом прямо, я начинаю ждать, что партнёр догадается сам. Я хочу просить яснее и при этом оставлять место для другого.';
  return Reflection(resonate: resonate, clarify: clarify, insight: insight);
}

class TopicSuggestion {
  const TopicSuggestion(this.title, this.note, this.category);
  final String title;
  final String note;
  final String category;
}

TopicSuggestion suggestTopicFor(Profile a, Profile b) {
  final allNeeds = {...a.needs, ...b.needs};
  final allValues = {...a.values, ...b.values};
  if (allNeeds.contains('Равный вклад')) {
    return const TopicSuggestion('Как делить быт и не терять лёгкость', 'Хочу обсудить, как распределять домашние дела, чтобы никто не чувствовал себя в долгу и у каждого оставалось время на себя.', 'Быт');
  }
  if (allNeeds.contains('Пространство') || allValues.contains('Границы')) {
    return const TopicSuggestion('Как быть близкими и оставлять друг другу воздух', 'Хочу поговорить о личном пространстве и о том, как сохранять близость, не растворяясь друг в друге.', 'Границы');
  }
  if (allNeeds.contains('Безопасность') || allValues.contains('Стабильность')) {
    return const TopicSuggestion('Как строить общие планы, не торопя друг друга', 'Хочу сверить ожидания от ближайшего будущего: что для каждого значит надёжность и куда мы движемся вместе.', 'Планы');
  }
  if (allValues.contains('Свобода') || allNeeds.contains('Спонтанность')) {
    return const TopicSuggestion('Как совмещать планы и спонтанность', 'Хочу найти баланс между предсказуемостью и свободой, чтобы обоим было достаточно воздуха.', 'Планы');
  }
  return const TopicSuggestion('Что помогает нам чувствовать близость в обычные дни', 'Хочу обсудить, какие маленькие ритуалы и слова помогают каждому из нас чувствовать тепло и интерес друг к другу.', 'Близость');
}

class _Tension {
  const _Tension({required this.leftNeed, required this.rightNeed, required this.leftTags, required this.rightTags, required this.causeTitle, required this.cause, required this.solutionTitle, required this.solution});
  final String leftNeed;
  final String rightNeed;
  final List<String> leftTags;
  final List<String> rightTags;
  final String causeTitle;
  final String cause;
  final String solutionTitle;
  final String solution;
}

const _tensions = <String, _Tension>{
  'Быт': _Tension(
    leftNeed: 'равный вклад',
    rightNeed: 'свобода и отдых',
    leftTags: ['Равный вклад', 'Ясность', 'Уважение', 'Стабильность'],
    rightTags: ['Спонтанность', 'Свобода', 'Пространство', 'Доверие'],
    causeTitle: 'Одинаковая забота — разная валюта',
    cause: '{a} называет заботой включённость и предсказуемость: «{leftNeed}». {b} — свободу и возможность не отчитываться: «{rightNeed}». Когда один ждёт шагов, а другой — воздуха, оба могут чувствовать, что партнёр не старается.',
    solutionTitle: 'Зоны ответственности + 15 минут на неделю',
    solution: 'Разделите быт на зоны, где каждый сам решает, как и когда делать. Раз в неделю проводите 15 минут за планированием: что важно успеть и где нужна помощь. {a} получает ясность и вклад, {b} — свободу внутри своей зоны.',
  ),
  'Близость': _Tension(
    leftNeed: 'эмоциональная близость',
    rightNeed: 'личное пространство',
    leftTags: ['Близость', 'Нежность', 'Забота', 'Ясность'],
    rightTags: ['Пространство', 'Свобода', 'Границы', 'Доверие'],
    causeTitle: 'Близость и воздух — не противоположности',
    cause: 'Когда {a} хочет больше тепла и включённости, это не контроль, а потребность в «{leftNeed}». Когда {b} берёт паузу, это не отдаление, а потребность в «{rightNeed}». В напряжении каждый видит в поведении другого худший из возможных смыслов.',
    solutionTitle: 'Ритуал близости и право на паузу',
    solution: 'Договоритесь о коротком ежедневном ритуале — 15 минут без телефонов — и о фразе-паузе: «Мне нужно 20 минут, я вернусь к разговору». {a} получает регулярное тепло, {b} — пространство без чувства вины.',
  ),
  'Планы': _Tension(
    leftNeed: 'определённость',
    rightNeed: 'гибкость',
    leftTags: ['Стабильность', 'Безопасность', 'Ясность', 'Семья'],
    rightTags: ['Свобода', 'Спонтанность', 'Развитие', 'Доверие'],
    causeTitle: 'Разный горизонт планирования',
    cause: '{a} опирается на ясные планы — это способ чувствовать себя в безопасности: «{leftNeed}». {b} воспринимает слишком подробный план как клетку, а спонтанность — как «{rightNeed}». Спор о датах часто на самом деле идёт о доверии и свободе.',
    solutionTitle: 'Каркас планов и свободные окна',
    solution: 'Зафиксируйте только общий каркас — крупные даты и бюджет, — а внутри оставьте свободные окна, которые {b} может заполнять сам. {a} получает предсказуемость, {b} — манёвр. Сверяйтесь раз в две недели.',
  ),
  'Деньги': _Tension(
    leftNeed: 'безопасность',
    rightNeed: 'свобода распоряжаться',
    leftTags: ['Безопасность', 'Стабильность', 'Семья', 'Уважение'],
    rightTags: ['Свобода', 'Спонтанность', 'Развитие', 'Доверие'],
    causeTitle: 'Деньги как язык безопасности и свободы',
    cause: '{a} связывает деньги с «{leftNeed}» и уверенностью в завтрашнем дне. {b} — с «{rightNeed}» и возможностью выбирать. Когда речь заходит о тратах, вы можете защищать не бюджет, а базовое чувство опоры.',
    solutionTitle: 'Три кошелька и общая цель',
    solution: 'Определите обязательные общие расходы, личные суммы без отчёта и общую цель накоплений. {a} видит устойчивость, {b} сохраняет свободу. Раз в месяц — короткая сверка без обвинений.',
  ),
  'Границы': _Tension(
    leftNeed: 'открытость',
    rightNeed: 'автономия',
    leftTags: ['Близость', 'Честность', 'Забота', 'Ясность'],
    rightTags: ['Границы', 'Пространство', 'Свобода', 'Уважение'],
    causeTitle: 'Где заканчивается «мы» и начинается «я»',
    cause: '{a} понимает близость как много общего: «{leftNeed}». {b} понимает уважение как право на личное пространство: «{rightNeed}». Без обсуждения границ один чувствует холод, другой — давление.',
    solutionTitle: 'Список «моё / наше / твоё»',
    solution: 'Выпишите, что каждый хочет оставить только своим, что готов делить и где нужны общие правила. {a} получает больше предсказуемости в контакте, {b} — гарантированное пространство. Договоритесь пересматривать список раз в месяц.',
  ),
  'Коммуникация': _Tension(
    leftNeed: 'прямота и ясность',
    rightNeed: 'бережность и пауза',
    leftTags: ['Честность', 'Ясность', 'Уважение', 'Развитие'],
    rightTags: ['Пространство', 'Доверие', 'Тишина', 'Забота'],
    causeTitle: 'Разная скорость обработки чувств',
    cause: 'Когда {a} хочет обсудить всё сразу, это попытка вернуть контакт через «{leftNeed}». Когда {b} берёт паузу, это способ не наговорить лишнего и сохранить «{rightNeed}». В спешке пауза читается как безразличие, а напор — как давление.',
    solutionTitle: 'Правило 20 минут и «я-сообщения»',
    solution: 'Тот, кому нужна пауза, называет время возвращения: «20 минут — и я вернусь». Тот, кому нужна ясность, говорит от себя: «Когда..., я чувствую..., мне важно...». {a} получает ответ, {b} — время.',
  ),
  'Другое': _Tension(
    leftNeed: 'ясность',
    rightNeed: 'свобода',
    leftTags: ['Ясность', 'Честность', 'Стабильность', 'Уважение'],
    rightTags: ['Свобода', 'Спонтанность', 'Пространство', 'Доверие'],
    causeTitle: 'Разные потребности за одной темой',
    cause: 'В теме «{title}» {a} опирается на «{leftNeed}», а {b} — на «{rightNeed}». Пока эти потребности не названы, вы можете спорить о деталях, не замечая главного.',
    solutionTitle: 'Один эксперимент на неделю',
    solution: 'Выберите одно маленькое изменение, которое учитывает обе потребности, и проверьте его 7 дней. {a} получает опору в «{leftNeed}», {b} — в «{rightNeed}». Через неделю обсудите, что сработало.',
  ),
};

int _score(Profile p, List<String> tags) {
  var s = 0;
  for (final t in tags) {
    if (p.values.contains(t) || p.needs.contains(t) || p.feelings.contains(t)) s++;
  }
  final text = '${p.story} ${p.experience}'.toLowerCase();
  for (final t in tags) {
    if (text.contains(t.toLowerCase())) s++;
  }
  return s;
}

String _fill(String t, Map<String, String> v) => v.entries.fold(t, (s, e) => s.replaceAll('{${e.key}}', e.value));

List<String> _intersect(List<String> x, List<String> y) => x.where(y.contains).toList();

int quickHarmony(Profile a, Profile b) {
  final cv = _intersect(a.values, b.values).length;
  final cn = _intersect(a.needs, b.needs).length;
  final cf = _intersect(a.feelings, b.feelings).length;
  return (48 + cv * 7 + cn * 7 + cf * 3 + (a.ready && b.ready ? 4 : 0)).clamp(40, 96);
}

Analysis analyzeTopic(Topic topic, Profile a, Profile b, List<Agreement> history, {DateTime? at}) {
  final commonValues = _intersect(a.values, b.values);
  final commonNeeds = _intersect(a.needs, b.needs);
  final commonFeelings = _intersect(a.feelings, b.feelings);
  final uniqueA = a.needs.where((e) => !b.needs.contains(e)).toList();
  final uniqueB = b.needs.where((e) => !a.needs.contains(e)).toList();
  final harmony = (48 + commonValues.length * 7 + commonNeeds.length * 7 + commonFeelings.length * 3 + (topic.reflectionsDone ? 4 : 0) + (history.isNotEmpty ? 4 : 0) + (a.ready && b.ready ? 4 : 0)).clamp(45, 96);
  final base = _tensions[topic.category] ?? _tensions['Другое']!;
  final swap = _score(a, base.rightTags) + _score(b, base.leftTags) > _score(a, base.leftTags) + _score(b, base.rightTags);
  final left = swap ? base.rightNeed : base.leftNeed;
  final right = swap ? base.leftNeed : base.rightNeed;
  final vars = {'a': a.name, 'b': b.name, 'leftNeed': left, 'rightNeed': right, 'title': topic.title};
  final aNeed = uniqueA.isEmpty ? (a.needs.isEmpty ? 'ясность' : a.needs.first) : uniqueA.first;
  final bNeed = uniqueB.isEmpty ? (b.needs.isEmpty ? 'пространство' : b.needs.first) : uniqueB.first;
  final common = <String>[
    if (commonValues.isNotEmpty) 'Общие ценности: ${_lower(commonValues)}. Это фундамент, на который можно опираться, когда в разговоре станет жарко.',
    if (commonNeeds.isNotEmpty) 'Общая потребность: ${_lower(commonNeeds)}. Вы оба хотите, чтобы в отношениях было больше опоры и меньше догадок.',
    if (commonFeelings.isNotEmpty) 'Вы оба знакомы с чувствами: ${_lower(commonFeelings)}. Это помогает не обесценивать друг друга, даже когда вы реагируете по-разному.',
    if (history.isNotEmpty) 'У вас уже есть опыт договорённостей: «${history.first.decision}». Это ресурс, на который можно опереться в новом разговоре.',
    if (commonValues.isEmpty && commonNeeds.isEmpty) 'Вы оба готовы говорить о важном — это уже точка соприкосновения. Ваши потребности различаются, и их можно услышать, не отказываясь от своих.',
  ];
  final clarA = topic.reflection(Partner.a).clarify.trim();
  final clarB = topic.reflection(Partner.b).clarify.trim();
  final cause3 = clarA.isNotEmpty || clarB.isNotEmpty
      ? 'В рефлексиях звучат вопросы, которые пока не заданы вслух: ${[if (clarA.isNotEmpty) '«$clarA»', if (clarB.isNotEmpty) '«$clarB»'].join(' и ')}. Пока они остаются внутри, включается догадка — и она почти всегда окрашена тревогой или усталостью.'
      : (a.experience.trim().isNotEmpty || b.experience.trim().isNotEmpty)
          ? 'Опыт подсказывает: ${[if (a.experience.trim().isNotEmpty) '«${excerpt(a.experience, 90)}»', if (b.experience.trim().isNotEmpty) '«${excerpt(b.experience, 90)}»'].join(' и ')}. В новой ситуации старый сценарий может включаться быстрее, чем вы успеваете его заметить.'
          : 'Когда накапливаются ${a.feelings.isEmpty ? 'усталость' : _lower(a.feelings.take(2).toList())} и ${b.feelings.isEmpty ? 'напряжение' : _lower(b.feelings.take(2).toList())}, разговор легко превращается в спор о фактах вместо разговора о чувствах.';
  final causes = [
    Cause(base.causeTitle, _fill(base.cause, vars)),
    Cause('Разные языки заботы', 'Когда ${a.name} проявляет заботу через «$aNeed», ${b.name} может не считывать это как заботу, потому что ждёт «$bNeed». В напряжении каждый делает то, что помогает ему, и удивляется, что партнёр не отвечает взаимностью.'),
    Cause('Что остаётся неозвученным', cause3),
  ];
  final solutions = [
    Solution(base.solutionTitle, _fill(base.solution, vars), 'Опора на «$left» и понятные договорённости.', 'Свобода и уважение к «$right».'),
    Solution('Я-сообщение и пауза по договорённости', 'В напряжённый момент каждый может взять паузу, но называет время возвращения. Затем говорит от себя: «Когда..., я чувствую..., мне важно...». ${a.name} получает ясность, ${b.name} — пространство, а оба — шанс услышать, а не защищаться.', 'Больше ясности и меньше догадок.', 'Больше воздуха и меньше давления.'),
    const Solution('Эксперимент на 7 дней с точкой сверки', 'Выберите один маленький шаг, который учитывает обе потребности, и проверьте его неделю. Через 7 дней ответьте на три вопроса: что сработало, что мешало, что меняем. Так договорённость остаётся живой, а не превращается в обещание, которое страшно нарушить.', 'Видимый результат и вклад.', 'Свобода пробовать без жёстких обязательств.'),
  ];
  final questions = [
    'Что для тебя самое важное в теме «${topic.title}» — что ты хочешь сохранить?',
    'Что тебе нужно от партнёра, ${a.name}, чтобы чувствовать «$aNeed»? А что нужно тебе, ${b.name}, чтобы чувствовать «$bNeed»?',
    'Какой маленький эксперимент мы готовы попробовать на этой неделе — и как поймём, что он работает?',
    history.isNotEmpty ? 'Что из прошлой договорённости «${history.first.decision}» нам помогает, а что стоит изменить?' : 'Что каждый из нас может сделать уже завтра, чтобы другому стало на 10% легче?',
  ];
  final summary = '${commonValues.isNotEmpty ? 'У вас есть общая опора — ${_lower(commonValues.take(2).toList())}${commonNeeds.isNotEmpty ? ', и общая потребность «${lowerFirst(commonNeeds.first)}»' : ''}.' : 'У вас разные опоры, и это нормально.'} Но тема «${topic.title}» проявляет разницу акцентов: ${a.name} ищет «$left», а ${b.name} — «$right». Это не спор о том, кто прав, а приглашение услышать, что стоит за каждым поведением.';
  return Analysis(
    harmony: harmony,
    summary: summary,
    common: common,
    causes: causes,
    solutions: solutions,
    questions: questions,
    sources: ['История: ${a.name}', 'История: ${b.name}', 'Тема', topic.reflectionsDone ? 'Рефлексии обоих' : 'Рефлексия (частично)', if (history.isNotEmpty) 'Прошлые обсуждения: ${history.length}'],
    createdAt: at ?? DateTime.now(),
  );
}

bool isAnalysisStale(Topic topic, AppData data) {
  final a = topic.analysis;
  if (a == null) return true;
  final times = [data.a.updatedAt, data.b.updatedAt, topic.reflection(Partner.a).updatedAt, topic.reflection(Partner.b).updatedAt].whereType<DateTime>();
  return times.any((t) => t.isAfter(a.createdAt));
}

class Article {
  const Article(this.title, this.category, this.summary, this.body, this.takeaway);
  final String title;
  final String category;
  final String summary;
  final String body;
  final String takeaway;
}

const knowledgeBase = [
  Article('Я-сообщения', 'Коммуникация', 'Как говорить о чувствах без обвинений и защит.', 'Начните с факта, а не с оценки: «Когда ты отвечаешь не сразу...» вместо «Ты меня игнорируешь». Затем назовите чувство и потребность: «...я чувствую тревогу, мне важно понимать, что происходит». Это не делает вас уязвимее — это делает разговор точнее.', 'Когда..., я чувствую..., мне важно...'),
  Article('Ненасильственное общение', 'Коммуникация', 'Четыре шага: наблюдение, чувство, потребность, просьба.', 'Отделите наблюдение от интерпретации. Скажите, что заметили, что почувствовали и что вам нужно. Завершите конкретной просьбой, которую можно выполнить: «Можешь сегодня в 20:00 обсудить со мной план на неделю?»', 'Просьба вместо требования: «Мне важно... Ты можешь...?»'),
  Article('Потребности под конфликтом', 'Психология', 'За любым спором часто стоят базовые потребности.', 'В конфликте о посуде или деньгах редко идёт речь о посуде или деньгах. Чаще это потребность в уважении, безопасности, признании или свободе. Назовите свою потребность и попробуйте услышать потребность партнёра, не оценивая способ, которым он её защищает.', 'Какая моя потребность сейчас не удовлетворена?'),
  Article('Личные границы', 'Отношения', 'Границы — это не стена, а инструкция по бережному обращению.', 'Граница отвечает на вопрос «что со мной можно, а что нет» и не требует наказания другого. Её формулируют от первого лица: «Мне нужно 20 минут тишины после работы». Важно не только назвать границу, но и предложить альтернативу контакта.', 'Мне нужно..., и я вернусь к тебе...'),
  Article('Языки заботы', 'Отношения', 'Люди по-разному показывают и считывают любовь.', 'Слова поддержки, время, подарки, помощь и прикосновения — разные языки. Партнёр может заботиться так, как привык, а вы не замечать этого. Спросите прямо: «Что для тебя выглядит как забота?» — и расскажите о своём языке.', 'Что для меня сейчас выглядит как забота?'),
  Article('Пауза в напряжённом разговоре', 'Регуляция', 'Как взять перерыв, не превращая его в наказание молчанием.', 'Пауза работает, когда у неё есть время возвращения. Скажите: «Я чувствую, что закипаю. Мне нужно 20 минут, и я вернусь к этому разговору». В это время не прокручивайте спор, а верните телу опору: вода, дыхание, прогулка.', 'Мне нужно 20 минут, и я вернусь к разговору.'),
  Article('Справедливость и вклад', 'Быт', 'Почему «я же помогаю» не всегда ощущается как равенство.', 'Вклад — это не только количество дел, но и невидимая работа: планирование, напоминания, контроль сроков. Составьте список всей работы и обсудите, кто за что отвечает целиком. Ясные зоны снижают ощущение долга и обиды.', 'Кто отвечает за задачу целиком — от плана до результата?'),
  Article('Совместные ритуалы', 'Близость', 'Маленькие повторяющиеся действия сильнее больших обещаний.', 'Ритуал — это то, что случается регулярно и не требует каждый раз заново договариваться. 15 минут без телефонов, прогулка в четверг или вопрос «что тебя сегодня порадовало?» создают предсказуемое тепло. Главное — чтобы ритуал был посильным.', 'Какой 15-минутный ритуал мы можем попробовать?'),
];

List<Article> searchKnowledge(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return knowledgeBase;
  return knowledgeBase.where((a) => '${a.title} ${a.category} ${a.summary} ${a.body}'.toLowerCase().contains(q)).toList();
}

String aiQuestionOfDay(Profile a, Profile b) {
  final pool = [
    'Что тебя сегодня порадовало в нас — даже если это было что-то совсем маленькое?',
    'В какой момент за последнюю неделю ты чувствовал, что мы — команда?',
    'О чём тебе хотелось бы поговорить без спешки, когда будет время?',
    'Что помогает тебе быстрее вернуться к контакту после небольшой ссоры?',
    'Какой маленький жест партнёра ты до сих пор вспоминаешь с теплом?',
  ];
  final seed = (a.name.length + b.name.length + DateTime.now().day) % pool.length;
  return pool[seed];
}

