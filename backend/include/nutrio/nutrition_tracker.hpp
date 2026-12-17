#pragma once

#include <string>
#include <vector>

namespace nutrio {

struct Meal {
  std::string name;
  int calories;
};

class NutritionTracker {
 public:
  explicit NutritionTracker(int daily_target);

  void add_meal(std::string name, int calories);
  int daily_target() const noexcept;
  int calories_consumed() const noexcept;
  int calories_remaining() const noexcept;
  const std::vector<Meal>& meals() const noexcept;

 private:
  int daily_target_;
  int calories_consumed_ = 0;
  std::vector<Meal> meals_;
};

}  // namespace nutrio
