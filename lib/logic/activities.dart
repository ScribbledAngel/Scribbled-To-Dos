import '../model/app_data.dart';

/// What sort of thing it is. Chores and fun take turns.
enum Kind { chore, chain, project, fun }

class Activity {
  const Activity(
    this.id,
    this.title, {
    required this.kind,
    required this.minutes,
    required this.coins,
    this.gap,
    this.hours = const [(8, 20)],
    this.places = const {Place.home},
    this.group = 'House',
    this.effort,
    this.thinky = false,
  });

  final String id;
  final String title;
  final Kind kind;
  final int minutes;
  final int coins;

  /// Usual number of days between doing it. Null for steps in a chain.
  final double? gap;

  /// Times of day it makes sense, as (from, to) hours.
  final List<(num, num)> hours;
  final Set<Place> places;
  final String group;
  final int? effort;

  /// Needs decisions or concentration, so it waits when your brain's full.
  final bool thinky;

  /// 0 is gentle, 2 is hard going. Guessed from the length unless set.
  int get work =>
      effort ??
      (minutes <= 10
          ? 0
          : minutes < 30
          ? 1
          : 2);

  Area get area => switch (group) {
    'Mochi' => Area.mochi,
    'Garden' => Area.garden,
    'TikTokmas' || 'Hobbies' => Area.creative,
    'Fun and rest' => Area.wellbeing,
    _ => Area.home,
  };

  bool fits(DateTime now) {
    final h = now.hour + now.minute / 60;
    return hours.any((r) => h >= r.$1 && h < r.$2);
  }
}

const _homeOrOut = {Place.home, Place.out};
const quick = 5, medium = 10, big = 20;

/// Everything Pip can suggest. Gaps are starting guesses; Pip learns the rest.
const activities = <Activity>[
  // House
  Activity(
    'benches',
    'Wipe down the benches',
    kind: Kind.chore,
    minutes: 5,
    coins: quick,
    gap: 2,
    hours: [(8, 21)],
  ),
  Activity(
    'tidy',
    'Ten-minute tidy',
    kind: Kind.chore,
    minutes: 10,
    coins: medium,
    gap: 3,
    hours: [(9, 21)],
  ),
  Activity(
    'vacuum',
    'Vacuum the floors',
    kind: Kind.chore,
    minutes: 20,
    coins: medium,
    gap: 7,
    hours: [(9, 19)],
  ),
  Activity(
    'mop',
    'Mop the floors',
    kind: Kind.chore,
    minutes: 20,
    coins: medium,
    gap: 14,
    hours: [(9, 19)],
  ),
  Activity(
    'toilet',
    'Clean the toilet',
    kind: Kind.chore,
    minutes: 5,
    coins: quick,
    gap: 7,
    hours: [(8, 21)],
  ),
  Activity(
    'bathroom',
    'Clean the bathroom',
    kind: Kind.chore,
    minutes: 30,
    coins: big,
    gap: 10,
    hours: [(9, 19)],
  ),
  Activity(
    'bins',
    'Empty the bins',
    kind: Kind.chore,
    minutes: 5,
    coins: quick,
    gap: 4,
    hours: [(7, 21)],
  ),
  Activity(
    'dust',
    'Dust the surfaces',
    kind: Kind.chore,
    minutes: 15,
    coins: medium,
    gap: 21,
  ),
  Activity(
    'fridge',
    'Clear out the fridge',
    kind: Kind.chore,
    minutes: 15,
    coins: medium,
    gap: 14,
    hours: [(9, 20)],
  ),
  Activity(
    'towels',
    'Swap the towels',
    kind: Kind.chore,
    minutes: 5,
    coins: quick,
    gap: 7,
  ),
  Activity(
    'houseplants',
    'Water the houseplants',
    kind: Kind.chore,
    minutes: 5,
    coins: quick,
    gap: 7,
    hours: [(7, 21)],
  ),

  Activity(
    'shelf',
    'Organise one shelf',
    kind: Kind.chore,
    minutes: 15,
    coins: medium,
    gap: 14,
    hours: [(9, 20)],
    thinky: true,
  ),

  // Washing and sheets
  Activity(
    'wash',
    'Put a wash on',
    kind: Kind.chain,
    minutes: 5,
    coins: quick,
    gap: 5,
    hours: [(7, 19)],
    group: 'Laundry',
  ),
  Activity(
    'wash_hang',
    'Hang the washing',
    kind: Kind.chain,
    minutes: 10,
    coins: medium,
    hours: [(6, 23)],
    group: 'Laundry',
  ),
  Activity(
    'wash_fold',
    'Bring the washing in and fold it',
    kind: Kind.chain,
    minutes: 15,
    coins: medium,
    hours: [(7, 22)],
    group: 'Laundry',
  ),
  Activity(
    'sheets',
    'Strip the bed and wash the sheets',
    kind: Kind.chain,
    minutes: 10,
    coins: medium,
    gap: 14,
    hours: [(7, 14)],
    group: 'Laundry',
  ),
  Activity(
    'sheets_hang',
    'Hang the sheets',
    kind: Kind.chain,
    minutes: 5,
    coins: quick,
    hours: [(6, 23)],
    group: 'Laundry',
  ),
  Activity(
    'sheets_bed',
    'Make the bed',
    kind: Kind.chain,
    minutes: 10,
    coins: medium,
    hours: [(7, 24), (0, 4)],
    group: 'Laundry',
  ),

  // Dinner
  Activity(
    'protein',
    'Get the protein out',
    kind: Kind.chain,
    minutes: 5,
    coins: quick,
    hours: [(6, 24)],
    group: 'Dinner',
  ),
  Activity(
    'shop',
    'Go to the shop',
    kind: Kind.chain,
    minutes: 30,
    coins: medium,
    hours: [(7, 21)],
    places: _homeOrOut,
    group: 'Dinner',
  ),
  Activity(
    'leftovers',
    'Heat up the leftovers',
    kind: Kind.chain,
    minutes: 10,
    coins: quick,
    hours: [(0, 24)],
    group: 'Dinner',
  ),
  Activity(
    'cook',
    'Cook dinner',
    kind: Kind.chain,
    minutes: 40,
    coins: big,
    hours: [(0, 24)],
    group: 'Dinner',
  ),
  Activity(
    'dishes',
    'Do the dishes',
    kind: Kind.chain,
    minutes: 15,
    coins: medium,
    hours: [(17, 24), (0, 4)],
    group: 'Dinner',
  ),

  // Garden
  Activity(
    'g_water',
    'Water the garden',
    kind: Kind.project,
    minutes: 10,
    coins: quick,
    gap: 2,
    hours: [(6, 10), (17.5, 20.5)],
    group: 'Garden',
  ),
  Activity(
    'g_pick',
    "Pick whatever's ready",
    kind: Kind.project,
    minutes: 10,
    coins: quick,
    gap: 4,
    hours: [(7, 20)],
    group: 'Garden',
  ),
  Activity(
    'g_weed',
    'Weed one bed',
    kind: Kind.project,
    minutes: 20,
    coins: medium,
    gap: 10,
    hours: [(7, 19)],
    group: 'Garden',
  ),
  Activity(
    'g_feed',
    'Feed the plants',
    kind: Kind.project,
    minutes: 10,
    coins: quick,
    gap: 14,
    hours: [(7, 19)],
    group: 'Garden',
  ),
  Activity(
    'g_plant',
    'Plant something',
    kind: Kind.project,
    minutes: 30,
    coins: medium,
    gap: 21,
    hours: [(8, 18)],
    group: 'Garden',
    thinky: true,
  ),

  // TikTokmas. The gaps for film and edit come from the countdown.
  Activity(
    't_idea',
    'Jot down a video idea',
    kind: Kind.project,
    minutes: 5,
    coins: quick,
    gap: 3,
    hours: [(7, 23)],
    places: _homeOrOut,
    group: 'TikTokmas',
    thinky: true,
  ),
  Activity(
    't_film',
    'Film a video',
    kind: Kind.project,
    minutes: 40,
    coins: big,
    gap: 10,
    hours: [(9, 19)],
    places: _homeOrOut,
    group: 'TikTokmas',
    thinky: true,
  ),
  Activity(
    't_edit',
    'Edit a video',
    kind: Kind.project,
    minutes: 45,
    coins: big,
    gap: 10,
    hours: [(16, 23)],
    group: 'TikTokmas',
    thinky: true,
  ),
  Activity(
    't_post',
    "Post today's video",
    kind: Kind.project,
    minutes: 5,
    coins: medium,
    gap: 1,
    hours: [(7, 22)],
    places: _homeOrOut,
    group: 'TikTokmas',
  ),

  // Other things you make
  Activity(
    'c_print',
    'Do a bit of 3D printing',
    kind: Kind.project,
    minutes: 30,
    coins: medium,
    gap: 7,
    hours: [(9, 22)],
    group: 'Hobbies',
    effort: 1,
    thinky: true,
  ),
  Activity(
    'c_crochet',
    'Crochet a section',
    kind: Kind.project,
    minutes: 30,
    coins: medium,
    gap: 5,
    hours: [(10, 23)],
    places: _homeOrOut,
    group: 'Hobbies',
    effort: 0,
  ),
  Activity(
    'c_photo',
    'Take three themed photos',
    kind: Kind.project,
    minutes: 20,
    coins: medium,
    gap: 7,
    hours: [(8, 19)],
    places: _homeOrOut,
    group: 'Hobbies',
    effort: 0,
  ),

  // Mochi, the dog
  Activity(
    'm_treats',
    'Hide five treats for Mochi to find',
    kind: Kind.fun,
    minutes: 5,
    coins: quick,
    gap: 2,
    hours: [(8, 20.5)],
    group: 'Mochi',
  ),
  Activity(
    'm_walk',
    'Take Mochi for a sniff walk',
    kind: Kind.fun,
    minutes: 30,
    coins: medium,
    gap: 1,
    hours: [(6, 10), (16, 20)],
    places: _homeOrOut,
    group: 'Mochi',
    effort: 1,
  ),
  Activity(
    'm_play',
    'Play with Mochi',
    kind: Kind.fun,
    minutes: 10,
    coins: quick,
    gap: 1,
    hours: [(7, 21)],
    places: _homeOrOut,
    group: 'Mochi',
  ),
  Activity(
    'm_recall',
    'Practise recall with Mochi',
    kind: Kind.fun,
    minutes: 5,
    coins: quick,
    gap: 2,
    hours: [(7, 20)],
    places: _homeOrOut,
    group: 'Mochi',
  ),
  Activity(
    'm_settle',
    'Practise settling on the mat',
    kind: Kind.fun,
    minutes: 5,
    coins: quick,
    gap: 3,
    hours: [(8, 21)],
    group: 'Mochi',
  ),
  Activity(
    'm_visitor',
    'Practise noises and visitors',
    kind: Kind.fun,
    minutes: 10,
    coins: medium,
    gap: 5,
    hours: [(9, 18)],
    group: 'Mochi',
    effort: 1,
    thinky: true,
  ),
  Activity(
    'm_alone',
    'Practise a little alone time',
    kind: Kind.fun,
    minutes: 10,
    coins: quick,
    gap: 4,
    hours: [(9, 19)],
    group: 'Mochi',
  ),
  Activity(
    'm_buttons',
    'Play the button game with Mochi',
    kind: Kind.fun,
    minutes: 5,
    coins: quick,
    gap: 3,
    hours: [(8, 21)],
    group: 'Mochi',
  ),
  Activity(
    'm_groom',
    'Brush Mochi',
    kind: Kind.fun,
    minutes: 15,
    coins: medium,
    gap: 7,
    hours: [(8, 20)],
    group: 'Mochi',
    effort: 0,
  ),
  Activity(
    'm_new',
    'Take Mochi somewhere new',
    kind: Kind.fun,
    minutes: 45,
    coins: big,
    gap: 14,
    hours: [(8, 17)],
    places: _homeOrOut,
    group: 'Mochi',
    thinky: true,
  ),

  // Not everything is a job
  Activity(
    'workout',
    'Do a workout',
    kind: Kind.fun,
    minutes: 30,
    coins: medium,
    gap: 3,
    hours: [(6, 20)],
    places: _homeOrOut,
    group: 'Fun and rest',
  ),
  Activity(
    'yoga',
    'Do some gentle yoga',
    kind: Kind.fun,
    minutes: 20,
    coins: medium,
    gap: 4,
    hours: [(6, 22)],
    group: 'Fun and rest',
    effort: 0,
  ),
  Activity(
    'read',
    'Read for a bit',
    kind: Kind.fun,
    minutes: 20,
    coins: quick,
    gap: 3,
    hours: [(10, 23)],
    places: _homeOrOut,
    group: 'Fun and rest',
    effort: 0,
  ),
  Activity(
    'adventure',
    'Plan a small adventure',
    kind: Kind.fun,
    minutes: 10,
    coins: quick,
    gap: 14,
    hours: [(9, 21)],
    places: _homeOrOut,
    group: 'Fun and rest',
    thinky: true,
  ),
  Activity(
    'rest',
    'Sit down and do nothing',
    kind: Kind.fun,
    minutes: 20,
    coins: quick,
    gap: 0.5,
    hours: [(10, 24), (0, 4)],
    group: 'Fun and rest',
  ),
  Activity(
    'friend',
    'Message a friend',
    kind: Kind.fun,
    minutes: 5,
    coins: quick,
    gap: 4,
    hours: [(9, 21)],
    places: _homeOrOut,
    group: 'Fun and rest',
  ),
  Activity(
    'walk',
    'Go for a wander',
    kind: Kind.fun,
    minutes: 20,
    coins: quick,
    gap: 3,
    hours: [(7, 19)],
    places: _homeOrOut,
    group: 'Fun and rest',
  ),
];

final _byId = {for (final a in activities) a.id: a};

Activity activity(String id) => _byId[id]!;
