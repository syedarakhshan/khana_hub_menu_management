import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_food_app/models/order_model.dart';

void main() {
  test('OrderItem keeps its data after map conversion', () {
    final item = OrderItem(
        name: 'Biryani', category: 'Main', price: 350, quantity: 2);
    final copy = OrderItem.fromMap(item.toMap());

    expect(copy.name, 'Biryani');
    expect(copy.price, 350);
    expect(copy.quantity, 2);
  });
}