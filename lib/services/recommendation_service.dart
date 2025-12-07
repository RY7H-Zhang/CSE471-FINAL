import '../models/app_user.dart';
import '../models/event.dart';

class RecommendationService {
  ///+2 if event targets your major,
  ///+1 for each matching hobby/tag.
  int scoreEvent(AppUser user, Event event) {
    int score = 0;
    if (event.majors.contains(user.major)) {
      score += 2;
    }
    for (final h in user.hobbies) {
      if (event.tags.contains(h.toLowerCase())) {
        score += 1;
      }
    }
    return score;
  }

  List<Event> rankEvents(AppUser user, List<Event> events) {
    final withScore = events
        .map((e) => MapEntry(e, scoreEvent(user, e)))
        .where((e) => e.value > 0)
        .toList();

    withScore.sort((a, b) => b.value.compareTo(a.value));

    return withScore.map((e) => e.key).toList();
  }
}
