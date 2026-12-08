# Warm-ups — plan and reference

How to do each one: `flutter create warmupN_name` → timer 20:00 → two minutes reading and **saying the plan out loud** → narrate while typing → **run after every change** → at 20:00 commit whatever state it is in.
The reference code below is for studying **after** an attempt. Do not copy it into the timed folder.

---

## Warm-up 1 — Counter + ChangeNotifier + second screen

**Plan (say it in the first 2 minutes):**
"One `CounterModel extends ChangeNotifier` with `count` and `increment()`. `ChangeNotifierProvider` above `MaterialApp`. Screen A and screen B both `watch` the count in `build` and `read` the model in `onPressed`. Screen A pushes screen B."

**Steps, running after each one:**
1. `flutter pub add provider`, then run the default counter once.
2. `CounterModel` → wrap `MaterialApp` in `ChangeNotifierProvider` → run.
3. Screen A: `Text('${context.watch<CounterModel>().count}')` and a button calling `context.read<CounterModel>().increment()` → run, tap.
4. Screen B with the same two lines, and a push from A → run, tap on B, go back and check that A shows the same number.

```dart
class CounterModel extends ChangeNotifier {
  int count = 0;
  void increment() {
    count++;
    notifyListeners();
  }
}

void main() => runApp(
  ChangeNotifierProvider(create: (_) => CounterModel(), child: const MyApp()),
);

class CountText extends StatelessWidget {
  const CountText({super.key});
  @override
  Widget build(BuildContext context) =>
      Text('${context.watch<CounterModel>().count}', style: const TextStyle(fontSize: 48));
}
// Screen A and Screen B: Scaffold(body: Center(child: CountText()),
//   floatingActionButton: FloatingActionButton(
//     onPressed: () => context.read<CounterModel>().increment(), child: Icon(Icons.add)))
// Screen A also has a button: Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ScreenB()))
```

**Minute 18:** "Both screens share one model, so the count is the same. Next I would write a unit test: `increment()` makes `count` equal to 1 and notifies listeners — want me to start?"

---

## Warm-up 2 — A list from a fake repository that fails on demand

**Plan:**
"An interface `ItemRepository` with `Future<List<String>> fetch()`. A `FakeItemRepository({this.fail = false})`. An `ItemsModel(this._repo)`, a ChangeNotifier with `loading`, `error`, `items`, and `load()` in try/catch/finally; the model has no BuildContext, so no `mounted`. The screen has one `switch` with four branches: loading, error with Retry, empty, data."

**Steps:**
1. Interface + fake (with `Future.delayed(500 ms)`) → run nothing yet, just compile.
2. Model with `load()` → provider above MaterialApp with `..load()` → run, data shows.
3. `fail: true` → run, the error branch with Retry shows.
4. An empty list from the fake → run, the empty branch shows.

```dart
abstract interface class ItemRepository {
  Future<List<String>> fetch();
}

class FakeItemRepository implements ItemRepository {
  FakeItemRepository({this.fail = false, this.empty = false});
  final bool fail, empty;
  @override
  Future<List<String>> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (fail) throw Exception('no connection');
    return empty ? [] : ['Apple', 'Banana', 'Cherry'];
  }
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo);
  final ItemRepository _repo;
  bool loading = false;
  Object? error;
  List<String> items = const [];

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repo.fetch();
    } catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}

// In build:
final m = context.watch<ItemsModel>();
final body = switch (m) {
  ItemsModel(loading: true) => const Center(child: CircularProgressIndicator()),
  ItemsModel(error: final e?) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Error: $e'),
        FilledButton(onPressed: m.load, child: const Text('Retry')),
      ])),
  ItemsModel(items: []) => const Center(child: Text('Nothing here')),
  _ => ListView(children: [for (final i in m.items) ListTile(title: Text(i))]),
};
```

**Minute 18:** "The model takes the repository through its constructor, so I can test the error branch with `FakeItemRepository(fail: true)` and no network — want me to write that test?"

---

## Warm-up 3 — A form with two fields + a unit-tested validator

**Plan:**
"A StatefulWidget. Two `TextEditingController`s created once in the State and disposed in `dispose`. `Form` with a `GlobalKey<FormState>`, two `TextFormField`s with validators, and a Submit button that calls `validate()`. The email rule is a plain top-level function, so I unit-test it without a widget."

**Steps:**
1. The validation function + its test first → `flutter test` green.
2. The form screen with the controllers and `dispose` → run.
3. Wire the validators → submit empty and check the messages → submit valid and check the SnackBar.

```dart
String? validateEmail(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Required';
  if (!s.contains('@') || !s.contains('.')) return 'Not an email';
  return null;
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Hello, ${_name.text}')));
  }
  // build: Form(key: _formKey, child: Column(children: [
  //   TextFormField(controller: _name, validator: (v) => (v ?? '').trim().length < 2 ? 'Too short' : null),
  //   TextFormField(controller: _email, validator: validateEmail),
  //   FilledButton(onPressed: _submit, child: const Text('Submit')),
  // ]))
}

// test/validate_email_test.dart
void main() {
  test('empty is required', () => expect(validateEmail(''), 'Required'));
  test('no @ is not an email', () => expect(validateEmail('abc'), 'Not an email'));
  test('valid email passes', () => expect(validateEmail('a@b.kz'), isNull));
}
```

**Minute 18:** "The rule is a plain function with three tests. Next I'd add a widget test: tap Submit on an empty form and expect 'Required' — want me to start?"
