class MealMenu {
  String breakfast;
  String lunch;
  String snacks;
  String dinner;

  MealMenu({
    required this.breakfast,
    required this.lunch,
    this.snacks = 'Samosa & Tea',
    required this.dinner,
  });

  Map<String, dynamic> toJson() => {
        'breakfast': breakfast,
        'lunch': lunch,
        'snacks': snacks,
        'dinner': dinner,
      };

  factory MealMenu.fromJson(Map<String, dynamic> json) => MealMenu(
        breakfast: json['breakfast'] as String? ?? 'Upma & Tea',
        lunch: json['lunch'] as String? ?? 'Dal Fry, Rice, Roti',
        snacks: json['snacks'] as String? ?? 'Samosa & Tea',
        dinner: json['dinner'] as String? ?? 'Mix Veg, Chapati, Kheer',
      );
}

class MessModel {
  double monthlyFee;
  Map<String, MealMenu> weeklyMenu;
  bool isSubscribed;
  double dueAmount;

  MessModel({
    required this.monthlyFee,
    required this.weeklyMenu,
    this.isSubscribed = true,
    this.dueAmount = 0.0,
  });

  MealMenu getMenuForDay(String dayName) {
    return weeklyMenu[dayName] ?? MealMenu(
      breakfast: 'Poha, Upma & Tea/Coffee',
      lunch: 'Paneer Butter Masala, Dal Fry, Roti & Rice',
      snacks: 'Samosa & Tea',
      dinner: 'Jeera Rice, Dal Tadka, Chapati & Kheer',
    );
  }

  MealMenu getTodayMenu() {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final todayIndex = DateTime.now().weekday - 1;
    final todayName = days[todayIndex.clamp(0, 6)];
    return getMenuForDay(todayName);
  }

  Map<String, dynamic> toJson() => {
        'monthlyFee': monthlyFee,
        'isSubscribed': isSubscribed,
        'dueAmount': dueAmount,
        'weeklyMenu': weeklyMenu.map((k, v) => MapEntry(k, v.toJson())),
      };

  factory MessModel.fromJson(Map<String, dynamic> json) {
    final rawWeekly = json['weeklyMenu'] as Map<String, dynamic>? ?? {};
    final map = <String, MealMenu>{};
    rawWeekly.forEach((k, v) {
      map[k] = MealMenu.fromJson(Map<String, dynamic>.from(v as Map));
    });

    return MessModel(
      monthlyFee: (json['monthlyFee'] as num?)?.toDouble() ?? 3500.0,
      isSubscribed: json['isSubscribed'] as bool? ?? true,
      dueAmount: (json['dueAmount'] as num?)?.toDouble() ?? 0.0,
      weeklyMenu: map.isNotEmpty ? map : getDefaultWeeklyMenu(),
    );
  }

  static Map<String, MealMenu> getDefaultWeeklyMenu() {
    return {
      'Monday': MealMenu(
        breakfast: 'Vada Pav, Upma, Tea & Coffee (7:00 AM - 9:15 AM)',
        lunch: 'Dal Tadka, Aloo Gobhi, Jeera Rice, Chapati & Salad (12:00 PM - 2:15 PM)',
        snacks: 'Samosa, Veg Sandwich & Tea',
        dinner: 'Paneer Butter Masala, Dal Fry, Roti, Rice & Gulab Jamun (8:00 PM - 10:15 PM)',
      ),
      'Tuesday': MealMenu(
        breakfast: 'Idli Sambhar, Coconut Chutney & Tea (7:00 AM - 9:15 AM)',
        lunch: 'Rajma Masala, Steamed Rice, Roti, Curd & Salad (12:00 PM - 2:15 PM)',
        snacks: 'Bread Pakora & Tea',
        dinner: 'Mix Veg Curry, Dal Makhani, Phulka & Halwa (8:00 PM - 10:15 PM)',
      ),
      'Wednesday': MealMenu(
        breakfast: 'Masala Dosa, Sambhar & Coffee (7:00 AM - 9:15 AM)',
        lunch: 'Chole Bhature, Veg Pulao, Boondi Raita & Salad (12:00 PM - 2:15 PM)',
        snacks: 'Pattice & Tea',
        dinner: 'Kadhi Pakoda, Aloo Jeera, Chapati & Rice (8:00 PM - 10:15 PM)',
      ),
      'Thursday': MealMenu(
        breakfast: 'Aloo Paratha, Curd, Butter & Tea (7:00 AM - 9:15 AM)',
        lunch: 'Baingan Bharta, Dal Yellow, Matar Pulao, Roti & Salad (12:00 PM - 2:15 PM)',
        snacks: 'Kachori & Tea',
        dinner: 'Shahi Paneer, Dal Fry, Butter Roti, Rice & Kheer (8:00 PM - 10:15 PM)',
      ),
      'Friday': MealMenu(
        breakfast: 'Poha with Sev, Sprouts & Coffee (7:00 AM - 9:15 AM)',
        lunch: 'Veg Biryani, Mirchi Ka Salan, Raita & Papad (12:00 PM - 2:15 PM)',
        snacks: 'Veg Roll & Tea',
        dinner: 'Bhindi Masala, Dal Tadka, Chapati, Rice & Sweet (8:00 PM - 10:15 PM)',
      ),
      'Saturday': MealMenu(
        breakfast: 'Pav Bhaji, Fruit Salad & Tea (7:00 AM - 9:15 AM)',
        lunch: 'Kadhi Chawal, Dum Aloo, Chapati & Salad (12:00 PM - 2:15 PM)',
        snacks: 'Biscuit & Coffee',
        dinner: 'Matar Paneer, Dal Makhani, Naan, Rice & Rasgulla (8:00 PM - 10:15 PM)',
      ),
      'Sunday': MealMenu(
        breakfast: 'Chole Kulche, Jalebi & Coffee (7:00 AM - 9:15 AM)',
        lunch: 'Special Veg Thali: Shahi Paneer, Dal Makhani, Veg Pulao, Butter Naan & Ice Cream (12:00 PM - 2:15 PM)',
        snacks: 'Cookies & Tea',
        dinner: 'Light Khichdi, Kadhi, Papad, Pickle & Fruit Custard (8:00 PM - 10:15 PM)',
      ),
    };
  }
}
