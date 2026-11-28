class CartManager {
  static List<Map<String, dynamic>> cartItems = [];

  static void addToCart(Map<String, dynamic> product, int quantity) {
    int index = cartItems.indexWhere((item) => item['product']['id'] == product['id']);
    if (index != -1) {
      cartItems[index]['quantity'] += quantity;
    } else {
      cartItems.add({'product': product, 'quantity': quantity});
    }
  }

  static void removeFromCart(int index) => cartItems.removeAt(index);
  
  // FUNGSI BARU: Hapus cuma barang yang dicentang (setelah checkout)
  static void removeSelectedItems(List<int> productIds) {
    cartItems.removeWhere((item) => productIds.contains(item['product']['id']));
  }

  static void clearCart() => cartItems.clear();
  
  static double getTotalPrice() {
    double total = 0;
    for (var item in cartItems) {
      double price = double.tryParse(item['product']['price'].toString()) ?? 0;
      total += price * item['quantity'];
    }
    return total;
  }
}