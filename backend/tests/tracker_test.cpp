#include "nutrio/nutrition_tracker.hpp"

#include <cassert>
#include <stdexcept>

int main() {
  nutrio::NutritionTracker tracker(2000);
  assert(tracker.daily_target() == 2000);
  assert(tracker.calories_consumed() == 0);
  assert(tracker.calories_remaining() == 2000);

  tracker.add_meal("Breakfast", 450);
  tracker.add_meal("Lunch", 700);
  assert(tracker.calories_consumed() == 1150);
  assert(tracker.calories_remaining() == 850);
  assert(tracker.meals().size() == 2);

  tracker.add_meal("Dinner", 1200);
  assert(tracker.calories_consumed() == 2350);
  assert(tracker.calories_remaining() == 0);

  bool rejected_invalid_meal = false;
  try {
    tracker.add_meal("", 100);
  } catch (const std::invalid_argument&) {
    rejected_invalid_meal = true;
  }
  assert(rejected_invalid_meal);

  bool rejected_invalid_target = false;
  try {
    nutrio::NutritionTracker invalid(0);
  } catch (const std::invalid_argument&) {
    rejected_invalid_target = true;
  }
  assert(rejected_invalid_target);
}
