import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ai.dart';
import 'demo.dart';
import 'models.dart';

String _genCode() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final r = math.Random();
  String pick(int n) => List.generate(n, (_) => chars[r.nextInt(chars.length)]).join();
  return '${pick(3)}-${pick(3)}';
}

class AppStore extends ChangeNotifier {
  AppStore._(this._prefs, this.data, this.active, this.tab);

  static const _dataKey = 'consonance_data_v1';
  static const _activeKey = 'consonance_active_v1';

  final SharedPreferences _prefs;
  AppData? data;
  Partner active;
  int tab;
  bool aiBusy = false;
  String aiStatus = '';

  static Future<AppStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    AppData? data;
    final raw = prefs.getString(_dataKey);
    if (raw != null) {
      try {
        data = AppData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        data = null;
      }
    }
    final active = Partner.values.firstWhere((p) => p.key == prefs.getString(_activeKey), orElse: () => Partner.a);
    return AppStore._(prefs, data, active, 0);
  }

  bool get hasData => data != null;
  AppData get d => data!;
  Profile get me => d.profile(active);
  Profile get partner => d.profile(active.other);
  Profile profile(Partner p) => d.profile(p);
  String name(Partner p) => d.profile(p).name;
  String get otherName => name(active.other);

  int get harmony {
    final t = d.activeTopic;
    return t?.analysis?.harmony ?? quickHarmony(d.a, d.b);
  }

  List<Agreement> get sortedAgreements => [...d.agreements]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Future<void> _persist() async {
    if (data == null) {
      await _prefs.remove(_dataKey);
    } else {
      await _prefs.setString(_dataKey, jsonEncode(data!.toJson()));
    }
    await _prefs.setString(_activeKey, active.key);
  }

  void _commit() {
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> createAccount(String myName, {String partnerName = ''}) async {
    final pName = partnerName.trim().isEmpty ? 'Партнёр' : partnerName.trim();
    data = AppData(
      a: Profile(name: myName.trim()),
      b: Profile(name: pName),
      since: DateTime.now(),
      coupleCode: _genCode(),
      partnerJoined: false,
    );
    active = Partner.a;
    tab = 0;
    _commit();
  }

  Future<void> joinCouple(String myName, String code) async {
    final clean = code.trim().toUpperCase();
    data = AppData(
      a: const Profile(name: 'Партнёр'),
      b: Profile(name: myName.trim()),
      since: DateTime.now(),
      coupleCode: clean.isEmpty ? _genCode() : clean,
      partnerJoined: true,
    );
    active = Partner.b;
    tab = 0;
    _commit();
  }

  String exportSyncCode() => base64UrlEncode(utf8.encode(jsonEncode(d.toJson())));

  bool importSyncCode(String raw) {
    try {
      final decoded = jsonDecode(utf8.decode(base64Url.decode(raw.trim()))) as Map<String, dynamic>;
      final incoming = AppData.fromJson(decoded);
      final other = active.other;
      d.setProfile(other, incoming.profile(other));
      d.partnerJoined = true;
      final byId = {for (final t in d.topics) t.id: t};
      for (final inc in incoming.topics) {
        final cur = byId[inc.id];
        if (cur == null) {
          byId[inc.id] = inc;
        } else {
          final mergedConf = {...cur.confirmedBy, ...inc.confirmedBy}.toList();
          final mergedRef = {...cur.reflections, if (inc.reflections[other.key] != null) other.key: inc.reflections[other.key]!};
          final stage = inc.stage.index > cur.stage.index ? inc.stage : cur.stage;
          byId[inc.id] = cur.copyWith(confirmedBy: mergedConf, reflections: mergedRef, stage: stage, analysis: cur.analysis ?? inc.analysis);
        }
      }
      d.topics = byId.values.toList()..sort((x, y) => y.createdAt.compareTo(x.createdAt));
      final agrIds = d.agreements.map((e) => e.id).toSet();
      for (final a in incoming.agreements) {
        if (agrIds.add(a.id)) d.agreements = [a, ...d.agreements];
      }
      _commit();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> loadDemo() async {
    data = demoData();
    active = Partner.a;
    tab = 0;
    _commit();
  }

  Future<void> reset() async {
    data = null;
    active = Partner.a;
    tab = 0;
    _commit();
  }

  void goTab(int i) {
    if (tab == i) return;
    tab = i;
    notifyListeners();
  }

  Topic _topic(String id) => d.topic(id)!;

  void _replaceTopic(String id, Topic Function(Topic) fn) {
    d.topics = [for (final t in d.topics) if (t.id == id) fn(t) else t];
  }

  Future<String> completeInterview(Partner p, {required List<String> values, required List<String> feelings, required List<String> needs, String feelingsNote = '', String needsNote = '', String experience = ''}) async {
    aiBusy = true;
    aiStatus = 'Собираю историю…';
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 450));
    final old = d.profile(p);
    final story = composeStory(name: old.name, values: values, feelings: feelings, needs: needs, feelingsNote: feelingsNote, needsNote: needsNote, experience: experience);
    d.setProfile(p, old.copyWith(values: values, feelings: feelings, needs: needs, feelingsNote: feelingsNote, needsNote: needsNote, experience: experience, story: story, updatedAt: DateTime.now()));
    aiBusy = false;
    aiStatus = '';
    _commit();
    return story;
  }

  Future<void> deepenProfile(Partner p) async {
    aiBusy = true;
    aiStatus = 'Углубляю историю…';
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 450));
    final old = d.profile(p);
    d.setProfile(p, old.copyWith(story: deepenStory(old), updatedAt: DateTime.now()));
    aiBusy = false;
    aiStatus = '';
    _commit();
  }

  void supplementProfile(Partner p, String insight) {
    d.setProfile(p, enrichProfile(d.profile(p), insight));
    _commit();
  }

  Topic addTopic({required String title, required String category, required String note, required List<DateTime> slots, required int chosenSlot}) {
    final topic = Topic(id: DateTime.now().microsecondsSinceEpoch.toString(), title: title.trim(), category: category, note: note.trim(), createdAt: DateTime.now(), slots: slots, chosenSlot: chosenSlot, confirmedBy: [active.key]);
    d.topics = [topic, ...d.topics];
    _commit();
    return topic;
  }

  void confirmTime(String topicId, int slot) {
    _replaceTopic(topicId, (t) {
      final same = t.chosenSlot == slot;
      final confirmed = same ? {...t.confirmedBy, active.key}.toList() : [active.key];
      return t.copyWith(chosenSlot: slot, confirmedBy: confirmed);
    });
    _commit();
  }

  void setStage(String topicId, TopicStage stage) {
    _replaceTopic(topicId, (t) => t.copyWith(stage: stage));
    _commit();
  }

  void saveReflection(String topicId, Partner p, Reflection r) {
    _replaceTopic(topicId, (t) {
      final map = {...t.reflections, p.key: r.copyWith(done: true, updatedAt: DateTime.now())};
      final both = (map['a']?.done ?? false) && (map['b']?.done ?? false);
      return t.copyWith(reflections: map, stage: both && t.stage.index < TopicStage.analysis.index ? TopicStage.analysis : t.stage);
    });
    _commit();
  }

  Future<Reflection> aiReflection(String topicId, Partner p) async {
    aiBusy = true;
    aiStatus = 'ИИ подбирает слова…';
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 450));
    final draft = suggestReflection(_topic(topicId), d.profile(p), d.profile(p.other));
    aiBusy = false;
    aiStatus = '';
    notifyListeners();
    return draft;
  }

  Future<void> generateAnalysis(String topicId) async {
    aiBusy = true;
    aiStatus = 'Сопоставляю истории и ищу точки созвучия…';
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 650));
    final topic = _topic(topicId);
    final analysis = analyzeTopic(topic, d.a, d.b, sortedAgreements);
    _replaceTopic(topicId, (t) => t.copyWith(analysis: analysis, stage: t.stage == TopicStage.done ? TopicStage.done : TopicStage.analysis));
    aiBusy = false;
    aiStatus = '';
    _commit();
  }

  void startTalk(String topicId) {
    _replaceTopic(topicId, (t) => t.copyWith(stage: TopicStage.talk));
    _commit();
  }

  Agreement saveAgreement({required String topicId, required String decision, required String details, required DateTime reviewAt, required List<String> confirmedBy}) {
    final topic = _topic(topicId);
    final agreement = Agreement(id: DateTime.now().microsecondsSinceEpoch.toString(), topicId: topic.id, topicTitle: topic.title, category: topic.category, decision: decision.trim(), details: details.trim(), createdAt: DateTime.now(), reviewAt: reviewAt, confirmedBy: confirmedBy);
    d.agreements = [agreement, ...d.agreements];
    _replaceTopic(topicId, (t) => t.copyWith(stage: TopicStage.done));
    _commit();
    return agreement;
  }

  void completeAgreement(String id, String outcome) {
    d.agreements = [for (final a in d.agreements) if (a.id == id) a.copyWith(status: AgreementStatus.done, outcome: outcome.trim()) else a];
    _commit();
  }

  TopicSuggestion suggestTopic() => suggestTopicFor(d.a, d.b);
}

class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({super.key, required AppStore store, required super.child}) : super(notifier: store);

  static AppStore of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppStore read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
