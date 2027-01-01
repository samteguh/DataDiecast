import 'package:flutter/foundation.dart';
import '../pages/home_page.dart';

class AppState {
  static final ValueNotifier<List<DiecastItem>> itemsNotifier =
      ValueNotifier<List<DiecastItem>>([]);

  static void addItem(DiecastItem item) {
    itemsNotifier.value = [...itemsNotifier.value, item];
  }

  static void updateItem(int index, DiecastItem item) {
    final list = [...itemsNotifier.value];
    if (index >= 0 && index < list.length) {
      list[index] = item;
      itemsNotifier.value = list;
    }
  }

  static void deleteItem(int index) {
    final list = [...itemsNotifier.value];
    if (index >= 0 && index < list.length) {
      list.removeAt(index);
      itemsNotifier.value = list;
    }
  }
}