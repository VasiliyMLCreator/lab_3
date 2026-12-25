import 'ai.dart';
import 'models.dart';

DateTime _at(DateTime base, int days, int hour, [int minute = 0]) {
  final d = base.add(Duration(days: days));
  return DateTime(d.year, d.month, d.day, hour, minute);
}

AppData demoData() {
  final now = DateTime.now();
  final a = Profile(
    name: 'Аня',
    values: const ['Честность', 'Близость', 'Развитие', 'Уважение'],
    feelings: const ['Тепло', 'Нежность', 'Тревога', 'Усталость'],
    needs: const ['Ясность', 'Поддержка', 'Равный вклад', 'Признание'],
    feelingsNote: 'Я замыкаюсь и начинаю всё анализировать, хотя очень хочу просто поговорить.',
    needsNote: 'Мне важно слышать, что меня понимают, до того как мне начнут давать советы.',
    experience: 'Раньше мне было проще промолчать, чтобы не спорить. Теперь я хочу говорить о важном раньше, пока обида не стала стеной.',
    updatedAt: now.subtract(const Duration(hours: 3)),
  );
  final b = Profile(
    name: 'Максим',
    values: const ['Свобода', 'Честность', 'Стабильность', 'Развитие'],
    feelings: const ['Вдохновение', 'Тепло', 'Усталость', 'Растерянность'],
    needs: const ['Пространство', 'Доверие', 'Ясность', 'Спонтанность'],
    feelingsNote: 'Я могу долго не показывать, что устал, а потом резко закрыться. Мне нужно время, чтобы понять, что я чувствую.',
    needsNote: 'Мне важно, чтобы у меня было своё пространство без чувства вины — и чтобы можно было вернуться к разговору, когда я готов.',
    experience: 'В прошлом я часто брал ответственность за всё сам, а потом чувствовал, что меня не слышат. Хочу учиться просить о помощи и не ждать, что все догадаются.',
    updatedAt: now.subtract(const Duration(hours: 2)),
  );
  final pa = a.copyWith(story: composeStory(name: a.name, values: a.values, feelings: a.feelings, needs: a.needs, feelingsNote: a.feelingsNote, needsNote: a.needsNote, experience: a.experience));
  final pb = b.copyWith(story: composeStory(name: b.name, values: b.values, feelings: b.feelings, needs: b.needs, feelingsNote: b.feelingsNote, needsNote: b.needsNote, experience: b.experience));

  final agreements = [
    Agreement(
      id: 'demo-agr-1',
      topicId: 'demo-past-1',
      topicTitle: 'Вечера без телефонов',
      category: 'Близость',
      decision: 'Среда и пятница — время только для нас',
      details: 'По средам и пятницам после 20:00 убираем телефоны на час. Готовим что-то простое вместе или гуляем. Если кто-то устал — переносим, но не отменяем.',
      createdAt: now.subtract(const Duration(days: 12)),
      reviewAt: now.add(const Duration(days: 2)),
      confirmedBy: const ['a', 'b'],
    ),
    Agreement(
      id: 'demo-agr-2',
      topicId: 'demo-past-2',
      topicTitle: 'Личное пространство',
      category: 'Границы',
      decision: 'Право на паузу без объяснений',
      details: 'Если разговор становится горячим, любой может сказать: «Мне нужно 20 минут». Второй не догоняет и не обижается, а через 20 минут возвращается к разговору.',
      createdAt: now.subtract(const Duration(days: 21)),
      reviewAt: now.add(const Duration(days: 9)),
      confirmedBy: const ['a', 'b'],
    ),
    Agreement(
      id: 'demo-agr-3',
      topicId: 'demo-topic-3',
      topicTitle: 'Как говорить о деньгах без напряжения',
      category: 'Деньги',
      decision: 'Три кошелька и общая цель',
      details: 'Общие расходы — с общей карты. У каждого личная сумма без отчёта. Откладываем на путешествие 15% дохода и сверяемся в первое воскресенье месяца.',
      createdAt: now.subtract(const Duration(days: 30)),
      reviewAt: now.subtract(const Duration(days: 2)),
      confirmedBy: const ['a', 'b'],
      status: AgreementStatus.done,
      outcome: 'Сработало: тревога о деньгах снизилась, а личные траты больше не вызывают споров. На следующей сверке хотим увеличить взнос на путешествие.',
    ),
  ];

  final topic1 = Topic(
    id: 'demo-topic-1',
    title: 'Как делить быт и не терять лёгкость',
    category: 'Быт',
    note: 'Хочу обсудить, как распределять домашние дела, чтобы никто не чувствовал себя в долгу и у каждого оставалось время на себя.',
    createdAt: now.subtract(const Duration(days: 2)),
    slots: [_at(now, 1, 19, 30), _at(now, 2, 12), _at(now, 4, 18)],
    chosenSlot: 0,
    confirmedBy: const ['a', 'b'],
    stage: TopicStage.analysis,
    reflections: {
      'a': Reflection(
        resonate: 'Мне откликается, что Максим не хочет превращать дом в ещё одну работу. Я тоже устаю от ощущения, что всё держится на мне.',
        clarify: 'Хочу прояснить, как Максим видит «свою зону»: что именно он готов делать без напоминаний и где ему нужна свобода.',
        insight: 'Я замечаю, что мне важна не идеальная чистота, а ощущение, что мы в одной команде. Мне легче просить о помощи, когда я говорю прямо, а не жду, что он заметит.',
        done: true,
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      'b': Reflection(
        resonate: 'Мне близко, что Аня хочет ясности — я тоже не люблю недосказанность. Но мне важно, чтобы договорённости не превращались в контроль.',
        clarify: 'Хочу понять, что для Ани значит «равный вклад»: конкретный список дел или ощущение, что она может на меня опереться.',
        insight: 'Я замечаю, что закрываюсь, когда чувствую, что меня оценивают. Мне нужно пространство, чтобы самому включиться, — и тогда я готов делать больше, чем от меня ждут.',
        done: true,
        updatedAt: now.subtract(const Duration(hours: 20)),
      ),
    },
  );
  final topic1WithAnalysis = topic1.copyWith(analysis: analyzeTopic(topic1, pa, pb, agreements, at: now.subtract(const Duration(minutes: 40))));

  final topic2 = Topic(
    id: 'demo-topic-2',
    title: 'Весна вдвоём: большое путешествие или тишина дома?',
    category: 'Планы',
    note: 'Хочу заранее понять, какой отдых нужен каждому, чтобы не решать в последний момент и не обижаться.',
    createdAt: now.subtract(const Duration(hours: 6)),
    slots: [_at(now, 3, 19), _at(now, 5, 11)],
    chosenSlot: 0,
    confirmedBy: const ['a'],
    stage: TopicStage.base,
  );

  final topic3 = Topic(
    id: 'demo-topic-3',
    title: 'Как говорить о деньгах без напряжения',
    category: 'Деньги',
    note: 'Хотим договориться, как вести общий бюджет и личные траты.',
    createdAt: now.subtract(const Duration(days: 34)),
    slots: [_at(now, -30, 19)],
    chosenSlot: 0,
    confirmedBy: const ['a', 'b'],
    stage: TopicStage.done,
    reflections: {
      'a': Reflection(
        resonate: 'Мне важно, чтобы общие цели не отменяли маленькие личные радости.',
        clarify: 'Хочу понять, сколько каждый готов откладывать и что для нас «крупная трата».',
        insight: 'Я замечаю, что тревожусь о будущем сильнее, когда не понимаю цифр. Мне помогает не контроль, а прозрачность.',
        done: true,
        updatedAt: now.subtract(const Duration(days: 32)),
      ),
      'b': Reflection(
        resonate: 'Я тоже хочу, чтобы деньги работали на нашу свободу, а не на тревогу.',
        clarify: 'Хочу, чтобы личные траты не нужно было согласовывать по мелочам.',
        insight: 'Я замечаю, что начинаю защищаться, когда чувствую, что меня проверяют. Мне важно доверие и понятные правила.',
        done: true,
        updatedAt: now.subtract(const Duration(days: 32)),
      ),
    },
  );
  final topic3WithAnalysis = topic3.copyWith(analysis: analyzeTopic(topic3, pa, pb, agreements.sublist(2), at: now.subtract(const Duration(days: 31))));

  return AppData(
    a: pa,
    b: pb,
    topics: [topic1WithAnalysis, topic2, topic3WithAnalysis],
    agreements: agreements,
    since: now.subtract(const Duration(days: 820)),
    demo: true,
  );
}
