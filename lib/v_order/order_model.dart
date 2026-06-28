// lib/v_order/order_model.dart
// Model bersama yang dipakai oleh cart_page, shipping_page, dan payment_page

class OrderItem {
  final String nama;
  final String foto;
  final int harga;
  final int quantity;
  final int berat;

  const OrderItem({
    required this.nama,
    required this.foto,
    required this.harga,
    required this.quantity,
    required this.berat,
  });
}

class Order {
  final List<OrderItem> items;
  final int biayaOngkir;
  final String kurir;
  final String layananOngkir;
  final String estimasiOngkir;
  // 'cart' | 'pending' | 'paid'
  final String status;

  const Order({
    required this.items,
    required this.biayaOngkir,
    required this.kurir,
    required this.layananOngkir,
    required this.estimasiOngkir,
    this.status = 'cart',
  });
}
