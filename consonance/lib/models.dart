enum Partner { a, b }

extension PartnerX on Partner {
  String get key => name;
  Partner get other => this == Partner.a ? Partner.b : Partner.a;
}

String _s(Object? v) => v is String ? v : '';
List<String> _l(Object? v) => v is List ? v.whereType<String>().toList() : [];
DateTime _d(Object? v) => DateTime.tryParse(_s(v)) ?? DateTime.now();
DateTime? _dn(Object? v) => v == null ? null : _d(v);

String lowerFirst(String s) => s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);

String joinRu(List<String> items) {
  if (items.isEmpty) return '';
  if (items.length == 1) return items.first;
  return '${items.sublist(0, items.length - 1).join(', ')} и ${items.last}';
}

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  return parts.take(2).map((e) => e[0].toUpperCase()).join();
}

String plural(int n, String one, String few, String many) {
  final m10 = n % 10, m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

const _months = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
const _monthsShort = ['янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'];

String fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';
String fmtDateShort(DateTime d) => '${d.day} ${_monthsShort[d.month - 1]}';
String fmtTime(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String fmtRelative(DateTime d) {
  final now = DateTime.now();
  final a = DateTime(now.year, now.month, now.day);
  final b = DateTime(d.year, d.month, d.day);
  final n = b.difference(a).inDays;
  if (n == 0) return 'сегодня';
  if (n == 1) return 'завтра';
  if (n == -1) return 'вчера';
  if (n > 1) return 'через $n ${plural(n, 'день', 'дня', 'дней')}';
  final k = -n;
  return '$k ${plural(k, 'день', 'дня', 'дней')} назад';
}

String fmtWhen(DateTime d) => '${fmtRelative(d)}, ${fmtTime(d)}';

String fmtTogether(DateTime since) {
  final now = DateTime.now();
  var months = (now.year - since.year) * 12 + now.month - since.month;
  if (now.day < since.day) months--;
  if (months <= 0) return 'только начинаете путь';
  final years = months ~/ 12, rest = months % 12;
  if (years == 0) return 'вместе $months ${plural(months, 'месяц', 'месяца', 'месяцев')}';
  if (rest == 0) return 'вместе $years ${plural(years, 'год', 'года', 'лет')}';
  return 'вместе $years ${plural(years, 'год', 'года', 'лет')} и $rest ${plural(rest, 'месяц', 'месяца', 'месяцев')}';
}

String excerpt(String text, [int max = 110]) {
  final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  return t.length <= max ? t : '${t.substring(0, max).trimRight()}…';
}

class Profile {
  const Profile({required this.name, this.values = const [], this.feelings = const [], this.needs = const [], this.feelingsNote = '', this.needsNote = '', this.experience = '', this.story = '', this.updatedAt});

  final String name;
  final List<String> values;
  final List<String> feelings;
  final List<String> needs;
  final String feelingsNote;
  final String needsNote;
  final String experience;
  final String story;
  final DateTime? updatedAt;

  bool get ready => story.trim().isNotEmpty;

  Profile copyWith({String? name, List<String>? values, List<String>? feelings, List<String>? needs, String? feelingsNote, String? needsNote, String? experience, String? story, DateTime? updatedAt}) => Profile(
        name: name ?? this.name,
        values: values ?? this.values,
        feelings: feelings ?? this.feelings,
        needs: needs ?? this.needs,
        feelingsNote: feelingsNote ?? this.feelingsNote,
        needsNote: needsNote ?? this.needsNote,
        experience: experience ?? this.experience,
        story: story ?? this.story,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'values': values,
        'feelings': feelings,
        'needs': needs,
        'feelingsNote': feelingsNote,
        'needsNote': needsNote,
        'experience': experience,
        'story': story,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        name: _s(j['name']),
        values: _l(j['values']),
        feelings: _l(j['feelings']),
        needs: _l(j['needs']),
        feelingsNote: _s(j['feelingsNote']),
        needsNote: _s(j['needsNote']),
        experience: _s(j['experience']),
        story: _s(j['story']),
        updatedAt: _dn(j['updatedAt']),
      );
}

class Reflection {
  const Reflection({this.resonate = '', this.clarify = '', this.insight = '', this.done = false, this.updatedAt});

  final String resonate;
  final String clarify;
  final String insight;
  final bool done;
  final DateTime? updatedAt;

  bool get hasText => resonate.trim().isNotEmpty || clarify.trim().isNotEmpty || insight.trim().isNotEmpty;

  Reflection copyWith({String? resonate, String? clarify, String? insight, bool? done, DateTime? updatedAt}) => Reflection(
        resonate: resonate ?? this.resonate,
        clarify: clarify ?? this.clarify,
        insight: insight ?? this.insight,
        done: done ?? this.done,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {'resonate': resonate, 'clarify': clarify, 'insight': insight, 'done': done, 'updatedAt': updatedAt?.toIso8601String()};

  factory Reflection.fromJson(Map<String, dynamic> j) => Reflection(
        resonate: _s(j['resonate']),
        clarify: _s(j['clarify']),
        insight: _s(j['insight']),
        done: j['done'] == true,
        updatedAt: _dn(j['updatedAt']),
      );
}

enum TopicStage { base, reflection, analysis, talk, done }

extension TopicStageX on TopicStage {
  String get label => switch (this) {
        TopicStage.base => 'Общая основа',
        TopicStage.reflection => 'Рефлексия',
        TopicStage.analysis => 'ИИ-анализ',
        TopicStage.talk => 'Живой разговор',
        TopicStage.done => 'Договорённость',
      };

  String get shortLabel => switch (this) {
        TopicStage.base => 'Основа',
        TopicStage.reflection => 'Рефлексия',
        TopicStage.analysis => 'Анализ',
        TopicStage.talk => 'Разговор',
        TopicStage.done => 'Итог',
      };
}

class Cause {
  const Cause(this.title, this.text);
  final String title;
  final String text;
  Map<String, dynamic> toJson() => {'title': title, 'text': text};
  factory Cause.fromJson(Map<String, dynamic> j) => Cause(_s(j['title']), _s(j['text']));
}

class Solution {
  const Solution(this.title, this.text, this.forA, this.forB);
  final String title;
  final String text;
  final String forA;
  final String forB;
  Map<String, dynamic> toJson() => {'title': title, 'text': text, 'forA': forA, 'forB': forB};
  factory Solution.fromJson(Map<String, dynamic> j) => Solution(_s(j['title']), _s(j['text']), _s(j['forA']), _s(j['forB']));
}

class Analysis {
  const Analysis({required this.harmony, required this.summary, required this.common, required this.causes, required this.solutions, required this.questions, required this.sources, required this.createdAt});

  final int harmony;
  final String summary;
  final List<String> common;
  final List<Cause> causes;
  final List<Solution> solutions;
  final List<String> questions;
  final List<String> sources;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'harmony': harmony,
        'summary': summary,
        'common': common,
        'causes': causes.map((e) => e.toJson()).toList(),
        'solutions': solutions.map((e) => e.toJson()).toList(),
        'questions': questions,
        'sources': sources,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Analysis.fromJson(Map<String, dynamic> j) => Analysis(
        harmony: (j['harmony'] as num?)?.toInt() ?? 60,
        summary: _s(j['summary']),
        common: _l(j['common']),
        causes: (j['causes'] as List? ?? []).whereType<Map>().map((e) => Cause.fromJson(Map<String, dynamic>.from(e))).toList(),
        solutions: (j['solutions'] as List? ?? []).whereType<Map>().map((e) => Solution.fromJson(Map<String, dynamic>.from(e))).toList(),
        questions: _l(j['questions']),
        sources: _l(j['sources']),
        createdAt: _d(j['createdAt']),
      );
}

class Topic {
  const Topic({required this.id, required this.title, required this.category, this.note = '', required this.createdAt, this.slots = const [], this.chosenSlot, this.confirmedBy = const [], this.stage = TopicStage.base, this.reflections = const {}, this.analysis});

  final String id;
  final String title;
  final String category;
  final String note;
  final DateTime createdAt;
  final List<DateTime> slots;
  final int? chosenSlot;
  final List<String> confirmedBy;
  final TopicStage stage;
  final Map<String, Reflection> reflections;
  final Analysis? analysis;

  DateTime? get agreedAt => chosenSlot == null || chosenSlot! >= slots.length ? null : slots[chosenSlot!];
  bool get timeConfirmed => agreedAt != null && confirmedBy.contains('a') && confirmedBy.contains('b');
  bool get reflectionsDone => (reflections['a']?.done ?? false) && (reflections['b']?.done ?? false);
  Reflection reflection(Partner p) => reflections[p.key] ?? const Reflection();
  bool confirmed(Partner p) => confirmedBy.contains(p.key);

  Topic copyWith({String? title, String? category, String? note, List<DateTime>? slots, int? chosenSlot, List<String>? confirmedBy, TopicStage? stage, Map<String, Reflection>? reflections, Analysis? analysis}) => Topic(
        id: id,
        title: title ?? this.title,
        category: category ?? this.category,
        note: note ?? this.note,
        createdAt: createdAt,
        slots: slots ?? this.slots,
        chosenSlot: chosenSlot ?? this.chosenSlot,
        confirmedBy: confirmedBy ?? this.confirmedBy,
        stage: stage ?? this.stage,
        reflections: reflections ?? this.reflections,
        analysis: analysis ?? this.analysis,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
        'slots': slots.map((e) => e.toIso8601String()).toList(),
        'chosenSlot': chosenSlot,
        'confirmedBy': confirmedBy,
        'stage': stage.name,
        'reflections': reflections.map((k, v) => MapEntry(k, v.toJson())),
        'analysis': analysis?.toJson(),
      };

  factory Topic.fromJson(Map<String, dynamic> j) => Topic(
        id: _s(j['id']),
        title: _s(j['title']),
        category: _s(j['category']),
        note: _s(j['note']),
        createdAt: _d(j['createdAt']),
        slots: (j['slots'] as List? ?? []).map(_d).toList(),
        chosenSlot: (j['chosenSlot'] as num?)?.toInt(),
        confirmedBy: _l(j['confirmedBy']),
        stage: TopicStage.values.firstWhere((e) => e.name == j['stage'], orElse: () => TopicStage.base),
        reflections: (j['reflections'] as Map? ?? {}).map((k, v) => MapEntry(k.toString(), Reflection.fromJson(Map<String, dynamic>.from(v as Map)))),
        analysis: j['analysis'] == null ? null : Analysis.fromJson(Map<String, dynamic>.from(j['analysis'] as Map)),
      );
}

enum AgreementStatus { active, done }

class Agreement {
  const Agreement({required this.id, required this.topicId, required this.topicTitle, required this.category, required this.decision, this.details = '', required this.createdAt, required this.reviewAt, this.confirmedBy = const ['a', 'b'], this.status = AgreementStatus.active, this.outcome = ''});

  final String id;
  final String topicId;
  final String topicTitle;
  final String category;
  final String decision;
  final String details;
  final DateTime createdAt;
  final DateTime reviewAt;
  final List<String> confirmedBy;
  final AgreementStatus status;
  final String outcome;

  Agreement copyWith({AgreementStatus? status, String? outcome}) => Agreement(
        id: id,
        topicId: topicId,
        topicTitle: topicTitle,
        category: category,
        decision: decision,
        details: details,
        createdAt: createdAt,
        reviewAt: reviewAt,
        confirmedBy: confirmedBy,
        status: status ?? this.status,
        outcome: outcome ?? this.outcome,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'topicId': topicId,
        'topicTitle': topicTitle,
        'category': category,
        'decision': decision,
        'details': details,
        'createdAt': createdAt.toIso8601String(),
        'reviewAt': reviewAt.toIso8601String(),
        'confirmedBy': confirmedBy,
        'status': status.name,
        'outcome': outcome,
      };

  factory Agreement.fromJson(Map<String, dynamic> j) => Agreement(
        id: _s(j['id']),
        topicId: _s(j['topicId']),
        topicTitle: _s(j['topicTitle']),
        category: _s(j['category']),
        decision: _s(j['decision']),
        details: _s(j['details']),
        createdAt: _d(j['createdAt']),
        reviewAt: _d(j['reviewAt']),
        confirmedBy: _l(j['confirmedBy']),
        status: AgreementStatus.values.firstWhere((e) => e.name == j['status'], orElse: () => AgreementStatus.active),
        outcome: _s(j['outcome']),
      );
}

class AppData {
  AppData({required this.a, required this.b, this.topics = const [], this.agreements = const [], required this.since, this.demo = false, this.coupleCode = 'СЗВ-742', this.partnerJoined = true});

  Profile a;
  Profile b;
  List<Topic> topics;
  List<Agreement> agreements;
  DateTime since;
  bool demo;
  String coupleCode;
  bool partnerJoined;

  Profile profile(Partner p) => p == Partner.a ? a : b;

  void setProfile(Partner p, Profile v) {
    if (p == Partner.a) {
      a = v;
    } else {
      b = v;
    }
  }

  Topic? topic(String id) {
    for (final t in topics) {
      if (t.id == id) return t;
    }
    return null;
  }

  Topic? get activeTopic {
    final list = topics.where((t) => t.stage != TopicStage.done).toList();
    if (list.isEmpty) return null;
    list.sort((x, y) {
      final xb = x.stage == TopicStage.base ? 1 : 0, yb = y.stage == TopicStage.base ? 1 : 0;
      if (xb != yb) return xb.compareTo(yb);
      return y.createdAt.compareTo(x.createdAt);
    });
    return list.first;
  }

  Agreement? agreementFor(String topicId) {
    for (final a in agreements) {
      if (a.topicId == topicId) return a;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'a': a.toJson(),
        'b': b.toJson(),
        'topics': topics.map((e) => e.toJson()).toList(),
        'agreements': agreements.map((e) => e.toJson()).toList(),
        'since': since.toIso8601String(),
        'demo': demo,
        'coupleCode': coupleCode,
        'partnerJoined': partnerJoined,
      };

  factory AppData.fromJson(Map<String, dynamic> j) => AppData(
        a: Profile.fromJson(Map<String, dynamic>.from(j['a'] as Map)),
        b: Profile.fromJson(Map<String, dynamic>.from(j['b'] as Map)),
        topics: (j['topics'] as List? ?? []).whereType<Map>().map((e) => Topic.fromJson(Map<String, dynamic>.from(e))).toList(),
        agreements: (j['agreements'] as List? ?? []).whereType<Map>().map((e) => Agreement.fromJson(Map<String, dynamic>.from(e))).toList(),
        since: _d(j['since']),
        demo: j['demo'] == true,
        coupleCode: _s(j['coupleCode']).isEmpty ? 'СЗВ-742' : _s(j['coupleCode']),
        partnerJoined: j['partnerJoined'] != false,
      );
}
