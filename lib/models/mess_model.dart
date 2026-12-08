class MealMenu {
  final String breakfast;
  final String lunch;
  final String snacks;
  final String dinner;

  MealMenu({
    required this.breakfast,
    required this.lunch,
    required this.snacks,
    required this.dinner,
  });
}

class MessModel {
  double monthlyFee;
  MealMenu todayMenu;
  bool isSubscribed;
  double dueAmount;

  MessModel({
    required this.monthlyFee,
    required this.todayMenu,
    this.isSubscribed = true,
    this.dueAmount = 0.0,
  });
}
