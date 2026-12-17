#include "nutrio/nutrition_tracker.hpp"

#include <stdexcept>
#include <utility>

namespace nutrio {

NutritionTracker::NutritionTracker(int daily_target) : daily_target_(daily_target) {
  if (daily_target <= 0) {
    throw std::invalid_argument("Daily calorie target must be positive");
  }
}

void NutritionTracker::add_meal(std::string name, int calories) {
  if (name.empty()) {
    throw std::invalid_argument("Meal name must not be empty");
  }
  if (calories <= 0) {
    throw std::invalid_argument("Meal calories must be positive");
  }
  if (calories > 2147483647 - calories_consumed_) {
    throw std::overflow_error("Daily calorie total is too large");
  }

  meals_.push_back({std::move(name), calories});
  calories_consumed_ += calories;
}

int NutritionTracker::daily_target() const noexcept { return daily_target_; }

int NutritionTracker::calories_consumed() const noexcept {
  return calories_consumed_;
}

int NutritionTracker::calories_remaining() const noexcept {
  const int remaining = daily_target_ - calories_consumed_;
  return remaining > 0 ? remaining : 0;
}

const std::vector<Meal>& NutritionTracker::meals() const noexcept {
  return meals_;
}

}  // namespace nutrio
